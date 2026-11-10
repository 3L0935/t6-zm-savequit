"""Generic position replay: read-only probe, verified teleport, rollback.

Design authority: research/position-restore-design.md (card t_99bba55e),
sections 4 (checks K1-K6), 5 (teleport and failure contract), 6 (report
names) and 7 (offline cases). The collision world in tools/lib/gsc_offline.js
(positionWorld) models the design's trace HYPOTHESIS; these tests prove the
DECISION the real mod/_savequit_position.gsc takes on it, not the engine.
"""
import unittest

from gsc_testkit import ROOT, GSCRunner, restore_state, restore_world
from session_guard_tests import ask, close, runner

CUSTOM = {'asset': 'zm_custom_test', 'mode': 'zclassic', 'location': 'transit'}
P = [100, 200, 0]          # saved origin, on the floor top (z = 0)
A = [0, 90, 0]             # saved angles
S = [1000, 1000, 0]        # live engine spawn
Q = [P[0], P[1], P[2] + 1]  # setorigin lifts z by exactly 1.0
FLOOR = {'min': [-2000, -2000, -50], 'max': [2000, 2000, 0]}
ZONE_A = {'kind': 'player_volume', 'targetname': 'zone_a',
          'min': [-1500, -1500, -10], 'max': [1500, 1500, 300]}
REFUSED = 'position-unproven:'
# Low solid cutting the hull at Q but not at Q + (0, 0, U): a curb or step.
CURB = {'min': [80, 180, 0], 'max': [120, 220, 5]}
CEILING = {'min': [0, 100, 75], 'max': [200, 300, 90]}
POSITION = 'mod/_savequit_position.gsc'
TRACES = ('playerphysicstrace', 'groundtrace', 'positionwouldtelefrag')


def geometry(**changes):
    spec = {'solids': [dict(FLOOR)], 'volumes': [dict(ZONE_A)],
            'zones': {'zone_a': {'is_enabled': 1}}}
    spec.update(changes)
    return spec


class PositionCase:
    """Shared request builder; mixed into the runner-backed test classes."""

    def saved(self, **changes):
        fields = dict(map='zm_custom_test', launch=CUSTOM, origin=list(P), angles=list(A),
                      doors=[], debris=[], zone='')
        fields.update(changes)
        return restore_state(**fields)

    def live(self, position, **player):
        value = restore_world()
        value['map'] = 'zm_custom_test'
        # The saved loadout must be grantable, or the player readback refuses
        # the whole resume before the position step.
        value['primary_ids'] = ['ak74u_zm', 'm1911_zm']
        value['player']['held'] = ['knife_zm']
        value['level']['zombie_equipment_list'] = {'riotshield_zm': 1}
        value['player']['origin'] = list(player.pop('origin', S))
        value['player']['angles'] = [0, 0, 0]
        value['player'].update(player)
        value['position'] = position
        return value

    def request(self, position, mode='2', saved=None, **player):
        saved = saved or self.saved()
        world = self.live(position, **player)
        keys = {'sq_ready': '1', 'sq_intent': 'resume', 'mapname': world['map']}
        if mode is not None:
            keys['sq_pos_probe'] = mode
        return dict(op='transaction', world=world, state=saved, keys=keys,
                    launch_dvars={'ui_gametype': CUSTOM['mode'],
                                  'ui_zm_mapstartlocation': CUSTOM['location']})


def position_entries(report):
    return [x for x in report['unsupported'] if x.startswith('position-')]


class PositionProbeTests(PositionCase, GSCRunner):
    def run_case(self, position, **kwargs):
        out = self.run_gsc(**self.request(position, **kwargs))
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(out['error'], '', out)
        # Design §6.1: never "retained" on the generic path, and the probe
        # entity is gone on every path (case 13).
        self.assertNotIn('position', out['report']['retained'])
        self.assertEqual(out['live_probe_entities'], 0, out)
        return out

    def setorigins(self, out):
        return [c[1] for c in out['calls'] if c[0] == 'setorigin']

    def assert_refused(self, out, reason):
        self.assertEqual(position_entries(out['report']), [REFUSED + reason], out['report'])
        self.assertNotIn('position', out['report']['restored'])
        self.assertEqual(self.setorigins(out), [], 'a refused probe moved the player')
        self.assertEqual(out['after']['origin'], S)
        self.assertIn('verdict=' + reason, out['position_diag'])

    # Branch 1: safe probe -> teleport, readback conforms.
    def test_open_floor_teleports_and_reads_back(self):
        out = self.run_case(geometry())
        self.assertIn('position', out['report']['restored'])
        self.assertEqual(position_entries(out['report']), [])
        self.assertEqual(self.setorigins(out), [P])
        self.assertIn(['setplayerangles', A], out['calls'])
        self.assertIn(['setvelocity', [0, 0, 0]], out['calls'])
        # Every probe call happens before the only move.
        move = out['calls'].index(['setorigin', P])
        probes = [i for i, c in enumerate(out['calls']) if c[0] in TRACES]
        self.assertEqual(len(probes), 5, out['calls'])
        self.assertLess(max(probes), move)
        # Controls frozen for the move, then put back as they were.
        freezes = [c[1] for c in out['calls'] if c[0] == 'freezecontrols']
        self.assertEqual(freezes, [1, 0])
        self.assertEqual(out['frozen'], 0)
        # The settled player stands on the saved spot, facing the saved yaw,
        # and the next capture records that live origin.
        self.assertEqual(out['after']['origin'], P)
        self.assertEqual(out['after']['angles'], A)
        self.assertEqual(out['probe_entities'], 1)
        self.assertIn('verdict=restored', out['position_diag'])
        self.assertIn('zone_touched=zone_a/', out['position_diag'])
        # Archived dvar: no quote or `;`, and within the dvar budget.
        for bad in ('"', ';'):
            self.assertNotIn(bad, out['position_diag'])
        self.assertLessEqual(len(out['position_diag']), 1024)
        self.assertIn('position: restored', out['trace'])

    def test_frozen_controls_stay_frozen(self):
        out = self.run_case(geometry(), frozen=1)
        self.assertIn('position', out['report']['restored'])
        self.assertEqual([c[1] for c in out['calls'] if c[0] == 'freezecontrols'], [1, 1])
        self.assertEqual(out['frozen'], 1)

    # Branch 2: uncertain probe -> spawn kept, named unsupported.
    def test_closed_door_through_the_hull_is_refused(self):
        door = {'min': [80, 180, 0], 'max': [120, 220, 110], 'entity': 'zombie_door'}
        self.assert_refused(self.run_case(geometry(solids=[FLOOR, door])), 'hull')

    def test_low_solid_inside_the_hull_is_refused_by_the_down_sweep(self):
        out = self.run_case(geometry(solids=[FLOOR, CURB]))
        self.assert_refused(out, 'hull')
        # The up sweep starts inside and leaves: only the down sweep proves it.
        self.assertIn('u=100,200,9', out['position_diag'])

    def test_thick_solid_around_both_sweep_ends_is_refused(self):
        rock = {'min': [0, 100, -50], 'max': [200, 300, 500]}
        out = self.run_case(geometry(solids=[rock]))
        self.assert_refused(out, 'hull')

    def test_low_ceiling_above_the_hull_is_refused_by_the_up_sweep(self):
        out = self.run_case(geometry(solids=[FLOOR, CEILING]))
        self.assert_refused(out, 'hull')
        # The down sweep alone passes here: only the up sweep proves it.
        self.assertIn('d=' + ','.join(str(x) for x in Q), out['position_diag'])

    def test_no_ground_within_one_step_is_refused(self):
        out = self.run_case(geometry(), saved=self.saved(origin=[100, 200, 100]))
        self.assert_refused(out, 'ground')

    def test_brush_model_ground_is_refused(self):
        lift = dict(FLOOR, entity='elevator')
        self.assert_refused(self.run_case(geometry(solids=[lift])), 'ground-entity')

    def test_disabled_zone_is_refused_after_the_bounded_poll(self):
        out = self.run_case(geometry(zones={'zone_a': {'is_enabled': 0}}))
        self.assert_refused(out, 'zone-disabled')
        self.assertIn('polls=20', out['position_diag'])
        # Read-only: no trace once the zone failed.
        self.assertFalse([c for c in out['calls'] if c[0] in TRACES])

    def test_zone_enabled_during_the_poll_passes(self):
        out = self.run_case(geometry(zones={'zone_a': {'is_enabled': 0, 'enable_after': 0.15}}))
        self.assertIn('position', out['report']['restored'])
        polls = int(out['position_diag'].split('polls=')[1].split()[0])
        self.assertTrue(0 < polls < 20, out['position_diag'])

    def test_saved_zone_must_be_touched(self):
        out = self.run_case(geometry(), saved=self.saved(zone='zone_b'))
        self.assert_refused(out, 'zone-mismatch')
        out = self.run_case(geometry(), saved=self.saved(zone='zone_a'))
        self.assertIn('position', out['report']['restored'])

    def test_no_playable_volume_is_refused(self):
        self.assert_refused(self.run_case(geometry(volumes=[])), 'zone-none')

    def test_kill_brush_without_life_brush_is_refused(self):
        kill = {'kind': 'kill_brush', 'min': [0, 100, -10], 'max': [200, 300, 200]}
        self.assert_refused(self.run_case(geometry(volumes=[ZONE_A, kill])), 'kill-brush')
        life = dict(kill, kind='life_brush')
        out = self.run_case(geometry(volumes=[ZONE_A, kill, life]))
        self.assertIn('position', out['report']['restored'])

    def test_body_at_the_spot_is_refused(self):
        self.assert_refused(self.run_case(geometry(bodies=[[110, 200, 0]])), 'occupied')

    def test_player_hull_near_the_spot_is_refused(self):
        near = [120, 200, 0]
        out = self.run_case(geometry(), origin=near)
        self.assertEqual(position_entries(out['report']), [REFUSED + 'self-overlap'])
        self.assertEqual(self.setorigins(out), [])
        self.assertEqual(out['after']['origin'], near)
        # Refused before any entity or trace.
        self.assertEqual(out['probe_entities'], 0)
        self.assertFalse([c for c in out['calls'] if c[0] in TRACES])

    # Branch 3: deviation after the teleport -> back to the spawn.
    def assert_rolled_back(self, out, failure):
        self.assertEqual(position_entries(out['report']), [REFUSED + 'settle'], out['report'])
        self.assertNotIn('position', out['report']['restored'])
        self.assertEqual(self.setorigins(out), [P, S])
        self.assertIn(['setplayerangles', [0, 0, 0]], out['calls'])
        # setorigin lifts by 1.0; the rollback readback allows 2 units.
        self.assertLessEqual(sum((a - b) ** 2 for a, b in zip(out['after']['origin'], S)), 4)
        self.assertEqual(out['after']['angles'], [0, 0, 0])
        self.assertEqual(out['frozen'], 0)
        self.assertIn('fail=' + failure, out['position_diag'])
        self.assertIn('verdict=settle', out['position_diag'])

    def test_write_landing_elsewhere_rolls_back(self):
        out = self.run_case(geometry(teleport_error=[0, 0, 40]))
        self.assert_rolled_back(out, 'readback')

    def test_angles_landing_elsewhere_rolls_back(self):
        out = self.run_case(geometry(angles_error=[0, 5, 0]))
        self.assert_rolled_back(out, 'readback')

    def test_not_on_ground_after_settle_rolls_back(self):
        self.assert_rolled_back(self.run_case(geometry(onground=False)), 'ground')

    def test_drift_after_settle_rolls_back(self):
        self.assert_rolled_back(self.run_case(geometry(drift=[0, 0, -30])), 'drift')

    def test_kill_brush_touching_only_the_hull_rolls_back(self):
        # K2 tests a point (Q + 40) while the stock monitor tests the player
        # entity (_zm.gsc:1493 in_kill_brush). This brush starts 10 units off
        # P on x: the point is outside, the 15-unit half hull is inside. Only
        # the post-settle zone verdict on the player itself can catch it.
        kill = {'kind': 'kill_brush', 'min': [110, 100, -10], 'max': [300, 300, 200]}
        out = self.run_case(geometry(volumes=[ZONE_A, kill]))
        # K1-K6 all passed: the zone poll saw no kill brush and all five
        # probe traces ran before the move.
        self.assertEqual(len([c for c in out['calls'] if c[0] in TRACES]), 5, out['calls'])
        self.assertIn('zone_touched=zone_a/', out['position_diag'])
        self.assert_rolled_back(out, 'zone:kill-brush')

    def test_unverifiable_rollback_is_terminal(self):
        out = self.run_gsc(**self.request(geometry(origin_errors=[[0, 0, 40], [0, 0, 40]])))
        self.assertTrue(out['suspended'])
        self.assertEqual(out['exits'], ['exitlevel'])
        self.assertIn('position: rollback readback failed', out['trace'])
        self.assertIn('verdict=rollback-failed', out['position_diag'])
        self.assertEqual(out['frozen'], 0)

    # Modes and prerequisites (design §5, case 12).
    def test_mode_off_runs_no_probe(self):
        out = self.run_case(geometry(), mode='0')
        self.assertEqual(position_entries(out['report']), ['position-world-unproven'])
        self.assertFalse([c for c in out['calls'] if c[0] in TRACES])
        self.assertEqual(self.setorigins(out), [])
        self.assertEqual(out['probe_entities'], 0)
        self.assertIn('probe=off', out['position_diag'])

    def test_dry_run_is_the_default_and_never_moves(self):
        for mode in (None, '', '1', 'bogus'):
            with self.subTest(mode=mode):
                out = self.run_case(geometry(), mode=mode)
                self.assertEqual(position_entries(out['report']), ['position-dryrun:pass'])
                self.assertEqual(len([c for c in out['calls'] if c[0] in TRACES]), 5)
                self.assertEqual(self.setorigins(out), [])
                self.assertNotIn('freezecontrols', [c[0] for c in out['calls']])
                self.assertEqual(out['after']['origin'], S)

    def test_dry_run_names_the_refusal(self):
        out = self.run_case(geometry(volumes=[]), mode='1')
        self.assert_refused(out, 'zone-none')

    def test_unreplayed_debris_protocol_skips_the_probe(self):
        world = self.live(geometry())
        world['level']['custom_debris_function'] = 'custom_debris'
        req = self.request(geometry(), saved=self.saved(debris=['junk@100_100_100']))
        req['world'] = world
        out = self.run_gsc(**req)
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(position_entries(out['report']), ['position-world-unproven'])
        self.assertFalse([c for c in out['calls'] if c[0] in TRACES])
        self.assertIn('prereq=debris-protocol', out['position_diag'])

    def test_planning_skip_runs_no_probe(self):
        # A saved door the live map does not have is skipped at planning: the
        # zone layout is unknown, so design §5 forbids any probe or move.
        saved = self.saved(doors=['NoSuchDoor@1_2_3'])
        out = self.run_case(geometry(), saved=saved)
        self.assertIn('door:NoSuchDoor@1_2_3', out['report']['skipped'])
        self.assertEqual(position_entries(out['report']), ['position-world-unproven'])
        self.assertNotIn('position', out['report']['restored'])
        self.assertFalse([c for c in out['calls'] if c[0] in TRACES])
        self.assertEqual(self.setorigins(out), [])
        self.assertEqual(out['probe_entities'], 0)
        self.assertEqual(out['after']['origin'], S)
        self.assertIn('prereq=skipped:door:NoSuchDoor@1_2_3', out['position_diag'])

    def test_disabled_saved_zone_is_refused_under_an_enabled_neighbour(self):
        # The saved zone is touched but disabled; an overlapping enabled zone
        # must not stand in for it.
        zone_b = dict(ZONE_A, targetname='zone_b')
        spec = geometry(volumes=[ZONE_A, zone_b],
                        zones={'zone_a': {'is_enabled': 0}, 'zone_b': {'is_enabled': 1}})
        out = self.run_case(spec, saved=self.saved(zone='zone_a'))
        self.assert_refused(out, 'zone-disabled')
        self.assertIn('zone_enabled=zone_b/', out['position_diag'])


# Each guard removed in turn: the case that names it must stop refusing.
MUTATIONS = {
    'self-overlap': ('if (self_overlap(probe.live_origin, q))', 'if (0)'),
    'zone': ('if (isdefined(zone.reason))\n        return refuse(probe, zone.reason);', ''),
    'occupied': ('if (occupied) return refuse(probe, "occupied");', ''),
    'hull-down': ('distance(d, q) > endpoint_eps() || ', ''),
    'hull-up': (' || distance(u, above) > endpoint_eps())', ')'),
    'ground': ('|| q[2] - g[2] > step_height() + 1)', ')'),
    'ground-entity': ('if (on_entity) return refuse(probe, "ground-entity");', ''),
    'settle': ('if (!isdefined(failure))\n    {', 'failure = undefined;\n    if (!isdefined(failure))\n    {'),
    'dry-run': ('if (m == 1)\n        return finish', 'if (0)\n        return finish'),
    'settle-zone': ('if (isdefined(zone.reason)) failure = "zone:" + zone.reason;', ''),
    'planning-skip': ('if (plan.report.skipped.size) return', 'if (0) return'),
    'saved-zone-disabled': ('(saved.size && !saved_enabled) || !enabled', '!enabled'),
}


class PositionProbeMutationTests(PositionCase, unittest.TestCase):
    """Remove each guard in turn: the case it refuses must now move the player.

    Each request runs a fresh offline runner with SQ_OFFLINE_MUTATION, which
    rewrites one exact fragment of mod/_savequit_position.gsc before
    translation; an absent fragment is an error, so no mutation is vacuous.
    """

    def mutated(self, case, position, **kwargs):
        old, new = MUTATIONS[case]
        node = runner({'file': '_savequit_position.gsc', 'old': old, 'new': new})
        try:
            return ask(node, self.request(position, **kwargs))
        finally:
            close(node)

    def test_every_fragment_exists_once(self):
        source = (ROOT / POSITION).read_text()
        for case, (old, _) in MUTATIONS.items():
            with self.subTest(case=case):
                self.assertEqual(source.count(old), 1)

    def assert_moved(self, out, target, case):
        moved = [c[1] for c in out['calls'] if c[0] == 'setorigin']
        self.assertIn(target, moved, case + ': the refusal does not depend on its guard')

    def test_removing_a_probe_guard_lets_the_player_move(self):
        door = {'min': [80, 180, 0], 'max': [120, 220, 110], 'entity': 'zombie_door'}
        cases = {
            'self-overlap': (geometry(), {'origin': [120, 200, 0]}, P),
            'zone': (geometry(volumes=[]), {}, P),
            'occupied': (geometry(bodies=[[110, 200, 0]]), {}, P),
            'hull-down': (geometry(solids=[FLOOR, CURB]), {}, P),
            'hull-up': (geometry(solids=[FLOOR, CEILING]), {}, P),
            'ground-entity': (geometry(solids=[dict(FLOOR, entity='elevator')]), {}, P),
            'ground': (geometry(), {'saved': self.saved(origin=[100, 200, 100])}, [100, 200, 100]),
        }
        for case, (position, extra, target) in cases.items():
            with self.subTest(case=case):
                self.assert_moved(self.mutated(case, position, **extra), target, case)
        # The door case needs both sweeps removed: either one alone refuses it.
        for case in ('hull-down', 'hull-up'):
            out = self.mutated(case, geometry(solids=[FLOOR, door]))
            self.assertEqual([c for c in out['calls'] if c[0] == 'setorigin'], [], case)

    def test_removing_the_settle_guard_keeps_a_deviated_player(self):
        out = self.mutated('settle', geometry(teleport_error=[0, 0, 40]))
        self.assertEqual([c[1] for c in out['calls'] if c[0] == 'setorigin'], [P])
        self.assertIn('position', out['report']['restored'])

    def test_removing_the_dry_run_guard_moves_in_mode_1(self):
        self.assert_moved(self.mutated('dry-run', geometry(), mode='1'), P, 'dry-run')

    def test_removing_the_settle_zone_guard_leaves_the_hull_in_a_kill_brush(self):
        kill = {'kind': 'kill_brush', 'min': [110, 100, -10], 'max': [300, 300, 200]}
        out = self.mutated('settle-zone', geometry(volumes=[ZONE_A, kill]))
        self.assertEqual([c[1] for c in out['calls'] if c[0] == 'setorigin'], [P])
        self.assertIn('position', out['report']['restored'])

    def test_removing_the_planning_skip_guard_teleports_past_a_skipped_door(self):
        out = self.mutated('planning-skip', geometry(),
                           saved=self.saved(doors=['NoSuchDoor@1_2_3']))
        self.assert_moved(out, P, 'planning-skip')

    def test_removing_the_saved_zone_guard_accepts_a_disabled_saved_zone(self):
        zone_b = dict(ZONE_A, targetname='zone_b')
        spec = geometry(volumes=[ZONE_A, zone_b],
                        zones={'zone_a': {'is_enabled': 0}, 'zone_b': {'is_enabled': 1}})
        out = self.mutated('saved-zone-disabled', spec, saved=self.saved(zone='zone_a'))
        self.assert_moved(out, P, 'saved-zone-disabled')
