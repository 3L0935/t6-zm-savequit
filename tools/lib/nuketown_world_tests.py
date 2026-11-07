"""Nuketown step 2: nuketown.world capture, parking, level B location, recall, schedule.

Executed through the real mod/*.gsc sources (gsc_offline.js) on a stock-shaped
world (research/nuketown-perk-arrival.md; NP = zm_nuked_perks.gsc): five
machines lifted 8000 units with their use trigger off, one blocker per
location, the delivery lock perk_vehicle_bringing_in_perk, and the two draw
pools measured in the map entities (solo revive 1..4, the others 5..10). The
fixture computes the stock landing offset itself (radians, NP:183-209), so the
mod's degree-based copy is checked against an independent implementation.
Coordinates are fixture values; assertions name location keys.
"""
import json
import os
import subprocess

from gsc_testkit import (GSCRunner, NUKETOWN_DRAW, NUKETOWN_PERKS, ROOT, nuketown_machines,
                         nuketown_payload)
# Imported as a module: a TestCase class bound at module level would be
# collected and run a second time with this file.
import gsc_restore_tests

FLAG = 'perk_vehicle_bringing_in_perk'
REVIVE, SLEIGHT, DOUBLETAP, JUGG, PAP = NUKETOWN_PERKS
LIGHTS = {REVIVE: 'revive_light', SLEIGHT: 'sleight_light', DOUBLETAP: 'doubletap_light'}
NOTIFY = {REVIVE: 'revive_on', SLEIGHT: 'sleight_on', DOUBLETAP: 'doubletap_on',
          JUGG: 'juggernog_on', PAP: 'Pack_A_Punch_on'}
# NP:185-209 with the jugg quirk: vending_jugg does not contain "jugger".
OFFSETS = {REVIVE: 10, SLEIGHT: 5, DOUBLETAP: 20, JUGG: 0, PAP: 0}
KEYS = {'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_nuked'}
LAUNCH = {'ui_gametype': 'zstandard', 'ui_zm_mapstartlocation': 'nuked'}
# The solo counters once the Quick Revive quota is spent: give_perk raises flag
# solo_revive at solo_lives_given == 3 (_zm_perks.gsc:2017-2030).
EXHAUSTED = {'given': 3, 'flag': True}


def saved_rows(landed=(), locs=None):
    locs = dict(NUKETOWN_DRAW, **(locs or {}))
    return {perk: (1 if perk in landed else 0, locs[perk]) for perk in NUKETOWN_PERKS}


class NuketownFormatTests(GSCRunner):
    def fmt(self, **request):
        return self.run_gsc(op='nuketown_format', **request)['result']

    def test_builder_and_parser_roundtrip(self):
        rows = [{'perk': p, 'landed': i % 2, 'loc': [2, 6, 5, 10, 9][i]} for i, p in enumerate(NUKETOWN_PERKS)]
        built = self.fmt(build=list(reversed(rows)))['built']
        # Written in the declared order whatever the input order.
        self.assertEqual([m['perk'] for m in built['data']['machines']], NUKETOWN_PERKS)
        self.assertEqual(built, nuketown_payload({r['perk']: (r['landed'], r['loc']) for r in rows}))
        out = self.fmt(node=built)
        self.assertEqual(out['error'], '')
        self.assertEqual(out['parsed'], rows)

    def test_every_refusal_is_named(self):
        good = nuketown_payload()
        machines = good['data']['machines']

        def variant(fn):
            value = nuketown_payload()
            fn(value)
            return value

        def row(i, **changes):
            return lambda v: v['data']['machines'][i].update(changes)
        cases = [
            (variant(lambda v: v.update(model='highrise.world')), 'model'),
            (variant(lambda v: v.update(version=2)), 'version'),
            (variant(lambda v: v.update(extra=1)), 'envelope keys'),
            (variant(lambda v: v['data'].update(extra=1)), 'data keys'),
            (variant(lambda v: v['data'].update(machines={})), 'machines'),
            (variant(lambda v: v['data']['machines'].pop()), 'machine count'),
            (variant(lambda v: v['data']['machines'].append(dict(machines[0]))), 'machine count'),
            (variant(lambda v: v['data']['machines'][0].update(extra=1)), 'machine 0'),
            (variant(lambda v: v['data']['machines'][1].pop('loc')), 'machine 1'),
            (variant(row(1, perk='specialty_deadshot')), 'unknown perk specialty_deadshot'),
            (variant(row(1, perk=REVIVE)), 'duplicate perk ' + REVIVE),
            (variant(row(2, perk=7)), 'perk 2'),
            (variant(row(0, landed=2)), 'landed ' + REVIVE),
            (variant(row(0, landed=True)), 'landed ' + REVIVE),
            (variant(row(0, landed='1')), 'landed ' + REVIVE),
            (variant(row(3, loc=0)), 'loc ' + JUGG),
            (variant(row(3, loc=11)), 'loc ' + JUGG),
            (variant(row(3, loc=-1)), 'loc ' + JUGG),
            (variant(row(3, loc=1.5)), 'loc ' + JUGG),
            (variant(row(3, loc='7')), 'loc ' + JUGG),
            (variant(row(3, loc=5)), 'duplicate loc 5'),
        ]
        for node, rule in cases:
            with self.subTest(rule=rule, node=node):
                out = self.fmt(node=node)
                self.assertIsNone(out['parsed'])
                self.assertEqual(out['error'], 'nuketown: invalid nuketown.world ' + rule)


class NuketownMachineTests(GSCRunner):
    def drive(self, steps, world=None, **request):
        value = gsc_restore_tests.GSCLaunchIdentityTests.nuketown_world(self)
        value['nuketown'] = world if world is not None else nuketown_machines()
        return self.run_gsc(op='nuketown_machines', world=value, steps=steps, **request)['result']

    def last(self, out):
        return out['steps'][-1]

    # --- capture ------------------------------------------------------------

    def test_capture_reads_arrival_and_location_of_each_identity(self):
        out = self.drive([{'do': 'capture'}], nuketown_machines(landed=[REVIVE, JUGG]))
        step = self.last(out)
        self.assertEqual(step['error'], '')
        self.assertEqual(step['value'], nuketown_payload(saved_rows(landed=(REVIVE, JUGG))))
        # Read-only: nothing changed in the world, no stock call.
        self.assertEqual(step['calls'], [])

    def test_capture_refuses_a_missing_duplicate_or_unknown_identity(self):
        cases = [(dict(missing=DOUBLETAP), 'missing machine ' + DOUBLETAP),
                 (dict(duplicate=True), 'duplicate machine ' + REVIVE),
                 (dict(rename={SLEIGHT: 'specialty_deadshot'}), 'unknown machine specialty_deadshot'),
                 (dict(no_machine=JUGG), 'machine of ' + JUGG),
                 (dict(no_loc=PAP), 'location of ' + PAP)]
        for change, detail in cases:
            with self.subTest(change=change):
                step = self.last(self.drive([{'do': 'capture'}], nuketown_machines(**change)))
                self.assertIsNone(step['value'])
                self.assertEqual(step['error'], 'nuketown: machines-unreadable (' + detail + ')')

    def test_capture_postpones_a_delivery_in_flight_without_waiting(self):
        # Short or long, a foreign delivery is refused at once: capture never
        # yields, so nothing can move between its snapshot reads.
        for seconds in (2, 100):
            with self.subTest(in_flight_seconds=seconds):
                out = self.drive([{'do': 'capture'}], nuketown_machines(in_flight_seconds=seconds))
                step = self.last(out)
                self.assertIsNone(step['value'])
                self.assertEqual(step['error'], 'nuketown: perk-delivery-in-flight (save postponed)')
                self.assertTrue(any('|postpone|' in line for line in out['logs']), out['logs'])
                self.assertEqual(step['time'], 1000)
                self.assertEqual(step['calls'], [])

    def test_capture_after_the_delivery_landed_saves_it_landed(self):
        out = self.drive([{'do': 'advance', 'seconds': 3}, {'do': 'capture'}],
                         nuketown_machines(in_flight_seconds=2))
        step = self.last(out)
        self.assertEqual(step['error'], '')
        self.assertEqual(step['value'], nuketown_payload(saved_rows(landed=(REVIVE,))))

    def test_our_own_parking_is_not_a_delivery_in_flight(self):
        out = self.drive([{'do': 'park'}, {'do': 'capture'}])
        self.assertEqual(out['steps'][0]['value'], 1)
        self.assertEqual(self.last(out)['error'], '')
        self.assertEqual(self.last(out)['value'], nuketown_payload())

    # --- recall -------------------------------------------------------------

    def test_recall_reproduces_the_landed_end_state_of_each_identity(self):
        for perk in NUKETOWN_PERKS:
            with self.subTest(perk=perk):
                out = self.drive([{'do': 'recall', 'perk': perk}])
                step = self.last(out)
                self.assertEqual(step['value'], 1)
                m = step['world']['machines'][perk]
                # The fixture computes bring_perk's offset independently.
                self.assertEqual((m['pose'], m['landed'], m['angles']), ('landed', True, True), m)
                self.assertEqual(m['loc'], NUKETOWN_DRAW[perk])
                calls = step['calls']
                loc = NUKETOWN_DRAW[perk]
                if perk == REVIVE:
                    self.assertIn(['blocker_hide', 'blocker_1'], calls)
                    self.assertEqual(step['world']['revive_machine_spawned'], 1)
                    self.assertIsNotNone(step['world']['quick_revive_final_pos'])
                else:
                    self.assertIn(['blocker_delete', 'blocker_%d' % loc], calls)
                    self.assertIsNone(step['world']['revive_machine_spawned'])
                    self.assertIsNone(step['world']['quick_revive_final_pos'])
                self.assertIn(['trigger_on', perk], calls)
                self.assertIn(['machine_notify', perk, NOTIFY[perk]], calls)
                self.assertIn(['level_notify', NOTIFY[perk]], calls)
                fx = [c for c in calls if c[0] == 'perk_fx']
                expected = [['perk_fx', perk, None, 1]]
                if perk in LIGHTS: expected.append(['perk_fx', perk, LIGHTS[perk], None])
                self.assertEqual(fx, expected)
                # No landing: no stock landing, no damage, no flag change.
                self.assertFalse([c for c in calls if c[0] in ('stock_landing', 'flag_set', 'flag_clear')], calls)
                self.assertTrue(any('|recall|' in line and '|%s loc=' % perk in line for line in out['logs']), out['logs'])

    def test_recall_offsets_follow_bring_perk(self):
        # Horizontal distance from the location key to the landed machine:
        # doubletap 20, sleight 5, revive 10, jugg 0 (quirk), PaP 0.
        for perk in NUKETOWN_PERKS:
            with self.subTest(perk=perk):
                step = self.last(self.drive([{'do': 'recall', 'perk': perk}]))
                self.assertAlmostEqual(step['world']['machines'][perk]['offset'], OFFSETS[perk], places=6)

    def test_recall_is_idempotent(self):
        out = self.drive([{'do': 'recall', 'perk': SLEIGHT}, {'do': 'recall', 'perk': SLEIGHT},
                          {'do': 'recall', 'perk': REVIVE}, {'do': 'recall', 'perk': REVIVE}])
        first, second, third, fourth = out['steps']
        self.assertEqual(second['value'], 1)
        # A second delete of the blocker would raise in the fixture (a VM error).
        self.assertEqual(second['calls'], [])
        self.assertEqual(fourth['calls'], [])
        self.assertEqual(second['world']['machines'][SLEIGHT], first['world']['machines'][SLEIGHT])

    def test_recall_never_races_the_stock_lift(self):
        out = self.drive([{'do': 'recall', 'perk': JUGG}], nuketown_machines(lifting=[JUGG], lift_seconds=3))
        step = self.last(out)
        self.assertEqual(step['value'], 0)
        self.assertEqual(step['calls'], [])
        self.assertFalse(step['world']['machines'][JUGG]['landed'])

    # --- parking ------------------------------------------------------------

    def test_park_raises_the_lock_and_release_gives_it_back(self):
        out = self.drive([{'do': 'park'}, {'do': 'park'}, {'do': 'release'}])
        park, again, release = out['steps']
        self.assertEqual((park['value'], park['world']['flag']), (1, 1))
        self.assertEqual(park['calls'], [['flag_set', FLAG]])
        self.assertEqual((again['value'], again['calls']), (1, []))
        self.assertEqual((release['value'], release['world']['flag']), (1, 0))
        self.assertEqual(release['calls'], [['flag_clear', FLAG]])

    def test_park_refuses_an_undeclared_lock_and_a_stock_delivery_in_flight(self):
        out = self.drive([{'do': 'park'}], nuketown_machines(flag_undeclared=True))
        self.assertEqual((self.last(out)['value'], self.last(out)['calls']), (0, []))
        out = self.drive([{'do': 'park'}], nuketown_machines(in_flight_seconds=5))
        self.assertEqual((self.last(out)['value'], self.last(out)['calls']), (0, []))
        self.assertEqual(self.last(out)['parked'], None)

    def test_release_after_ownership_is_refused(self):
        payload = nuketown_payload(saved_rows(landed=(REVIVE,)))
        out = self.drive([{'do': 'resume', 'payload': payload}, {'do': 'release'}])
        self.assertEqual(self.last(out)['value'], 0)
        self.assertEqual(self.last(out)['world']['flag'], 1)

    # --- resume: recall and level B ----------------------------------------

    def resume(self, payload, world=None, **request):
        out = self.drive([{'do': 'resume', 'payload': payload}], world, **request)
        return out, self.last(out)

    def placed(self, step):
        """perk -> location key, checked consistent across every part of the bundle."""
        out = {}
        for perk, m in step['world']['machines'].items():
            for part in ('trigger', 'clip', 'bump'):
                self.assertEqual(m[part], m['loc'], (perk, part, m))
            self.assertEqual(m['blocker'], 'blocker_%d' % m['loc'], (perk, m))
            self.assertTrue(m['angles'], (perk, m))
            # 'ground': the exhausted revive, back on its pose, use trigger off.
            self.assertIn(m['pose'], ('sky', 'landed', 'ground', 'poofed'), (perk, m))
            if m['pose'] == 'sky': self.assertTrue(m['trigger_hidden'], (perk, m))
            if m['pose'] in ('ground', 'poofed'): self.assertEqual(perk, REVIVE, m)
            out[perk] = m['loc']
        return out

    def test_resume_recalls_the_landed_machines_on_the_same_draw(self):
        landed = (REVIVE, SLEIGHT, PAP)
        out, step = self.resume(nuketown_payload(saved_rows(landed=landed)))
        result = step['value']
        self.assertEqual(result['value'], 1)
        self.assertIn('machines', result['restored'])
        self.assertEqual(result['unsupported'], [])
        self.assertEqual((result['irreversible'], result['owned']), (1, 1))
        self.assertEqual(self.placed(step), NUKETOWN_DRAW)
        for perk in NUKETOWN_PERKS:
            self.assertEqual(step['world']['machines'][perk]['landed'], perk in landed, perk)
        # Parked: the stock queue stays on its lock.
        self.assertEqual(step['world']['flag'], 1)
        self.assertFalse([c for c in step['calls'] if c[0] in ('stock_landing', 'connectpaths')])

    def test_level_b_exchanges_two_locations_of_the_same_pool(self):
        locs = {SLEIGHT: 6, DOUBLETAP: 5}
        out, step = self.resume(nuketown_payload(saved_rows(landed=(REVIVE, SLEIGHT, DOUBLETAP), locs=locs)))
        self.assertEqual(step['value']['unsupported'], [])
        self.assertIn('machines', step['value']['restored'])
        self.assertEqual(self.placed(step), dict(NUKETOWN_DRAW, **locs))
        machines = step['world']['machines']
        self.assertEqual((machines[SLEIGHT]['pose'], machines[DOUBLETAP]['pose']), ('landed', 'landed'))
        # Paths reopened at both old positions, then closed at both new ones.
        kinds = [c[0] for c in step['calls'] if c[0].endswith('connectpaths')]
        self.assertEqual(kinds, ['connectpaths', 'connectpaths', 'disconnectpaths', 'disconnectpaths'])
        self.assertTrue(any('|swap|' in line for line in out['logs']), out['logs'])

    def test_level_b_also_places_machines_still_due(self):
        # Not landed at save time, but their drawn location is saved too: the
        # later arrival happens there. A three-machine cycle on the drawn keys
        # 5, 7, 8 settles in two exchanges.
        locs = {JUGG: 8, PAP: 5, SLEIGHT: 7}
        out, step = self.resume(nuketown_payload(saved_rows(landed=(REVIVE,), locs=locs)))
        self.assertEqual(step['value']['unsupported'], [])
        self.assertEqual(self.placed(step), dict(NUKETOWN_DRAW, **locs))
        self.assertEqual([p for p, m in step['world']['machines'].items() if m['landed']], [REVIVE])

    # Inverted from the level-A spec (formerly
    # test_level_a_when_the_saved_location_is_not_drawn): a saved key that this
    # load did not draw is free, so the machine moves onto it.
    def test_level_b_when_the_saved_location_is_not_drawn(self):
        # Six keys for four machines (NP:79-81): key 9 is free on this draw.
        out, step = self.resume(nuketown_payload(saved_rows(landed=(REVIVE, JUGG), locs={JUGG: 9})))
        self.assertEqual(step['value']['unsupported'], [])
        self.assertIn('machines', step['value']['restored'])
        self.assertEqual(self.placed(step), dict(NUKETOWN_DRAW, **{JUGG: 9}))
        self.assertEqual(step['world']['machines'][JUGG]['pose'], 'landed')
        self.assertFalse([n for n in out['trace'] if n.startswith('nuketown: location ')], out['trace'])

    # Inverted from the level-A spec (formerly test_level_a_for_the_solo_revive_pool):
    # the solo revive is alone in its pool, its saved key is free on 3 loads in 4.
    def test_level_b_for_the_solo_revive_pool(self):
        out, step = self.resume(nuketown_payload(saved_rows(landed=(REVIVE,), locs={REVIVE: 3})))
        self.assertEqual(step['value']['unsupported'], [])
        self.assertEqual(self.placed(step)[REVIVE], 3)
        self.assertEqual(step['world']['machines'][REVIVE]['pose'], 'landed')

    def test_revive_returns_to_its_saved_undrawn_key(self):
        # The device run of 2026-11-06: arrived on key 2, this load drew key 4.
        world = nuketown_machines(draw=dict(NUKETOWN_DRAW, **{REVIVE: 4}))
        out, step = self.resume(nuketown_payload(saved_rows(landed=(REVIVE,), locs={REVIVE: 2})), world)
        self.assertEqual(step['value']['unsupported'], [])
        self.assertIn('machines', step['value']['restored'])
        self.assertEqual(self.placed(step)[REVIVE], 2)
        machine = step['world']['machines'][REVIVE]
        self.assertEqual((machine['pose'], machine['hidden']), ('landed', False), machine)
        blockers = step['world']['blockers']
        # The saved key's crate pile is hidden by the recall; the drawn key's
        # stays shown, never hidden nor deleted: a key without a machine.
        self.assertEqual(blockers['2'], {'hidden': 1, 'deleted': 0})
        self.assertEqual(blockers['4'], {'hidden': 0, 'deleted': 0})
        calls = step['calls']
        self.assertFalse([c for c in calls if c[0].startswith('blocker_') and c[1] == 'blocker_4'], calls)
        # Moved, never destroyed: no stock machine hide or replacement.
        self.assertNotIn(['machine_hide', REVIVE], calls)
        # Paths reopened at the drawn key, then closed at the saved one.
        opened = calls.index(['connectpaths', REVIVE, [400, 200, 0]])
        closed = calls.index(['disconnectpaths', REVIVE, [200, 100, 0]])
        self.assertLess(opened, closed)
        kinds = [line.split('|')[3] for line in out['logs']]
        relocate = kinds.index('relocate')
        self.assertIn(REVIVE + ' from=4 loc=2', out['logs'][relocate])
        recall = [i for i, line in enumerate(out['logs'])
                  if '|recall|' in line and '|%s loc=2 at=' % REVIVE in line]
        self.assertEqual(len(recall), 1, out['logs'])
        self.assertLess(relocate, recall[0])

    def test_non_revive_returns_to_its_saved_undrawn_key(self):
        # Jugg saved on key 9, drawn on key 7.
        out, step = self.resume(nuketown_payload(saved_rows(landed=(JUGG,), locs={JUGG: 9})))
        self.assertEqual(step['value']['unsupported'], [])
        self.assertIn('machines', step['value']['restored'])
        self.assertEqual(self.placed(step), dict(NUKETOWN_DRAW, **{JUGG: 9}))
        self.assertEqual(step['world']['machines'][JUGG]['pose'], 'landed')
        blockers = step['world']['blockers']
        self.assertEqual(blockers['9'], {'hidden': 0, 'deleted': 1})
        self.assertEqual(blockers['7'], {'hidden': 0, 'deleted': 0})
        calls = step['calls']
        self.assertLess(calls.index(['connectpaths', JUGG, [700, 350, 0]]),
                        calls.index(['disconnectpaths', JUGG, [900, 450, 0]]))
        self.assertTrue(any('|relocate|' in line and line.endswith('|%s from=7 loc=9\n' % JUGG)
                            for line in out['logs']), out['logs'])

    def test_level_b_chains_an_exchange_and_a_relocation(self):
        # Sleight saved on jugg's drawn key 7, jugg on the free key 9: the
        # exchange leaves jugg on 5, then jugg moves onto 9.
        locs = {SLEIGHT: 7, JUGG: 9}
        out, step = self.resume(nuketown_payload(saved_rows(landed=(SLEIGHT, JUGG), locs=locs)))
        self.assertEqual(step['value']['unsupported'], [])
        self.assertEqual(self.placed(step), dict(NUKETOWN_DRAW, **locs))
        blockers = step['world']['blockers']
        self.assertEqual(blockers['5'], {'hidden': 0, 'deleted': 0})
        self.assertEqual((blockers['7']['deleted'], blockers['9']['deleted']), (1, 1))

    def test_level_a_for_an_undrawn_cross_pool_key(self):
        # Key 2 is free on this draw but belongs to the solo revive pool.
        out, step = self.resume(nuketown_payload(saved_rows(landed=(JUGG,), locs={JUGG: 2})))
        self.assertEqual(step['value']['unsupported'], ['nuketown-machine-location'])
        self.assertEqual(self.placed(step), NUKETOWN_DRAW)
        self.assertIn('nuketown: location %s cross-pool 2' % JUGG, out['trace'])
        self.assertFalse([c for c in step['calls'] if c[0] == 'connectpaths'])
        self.assertFalse([line for line in out['logs'] if '|relocate|' in line], out['logs'])
        self.assertEqual(step['world']['blockers']['2'], {'hidden': 0, 'deleted': 0})

    def test_level_a_when_the_free_saved_key_cannot_take_the_machine(self):
        payload = nuketown_payload(saved_rows(landed=(JUGG, PAP), locs={JUGG: 9, PAP: 10}))
        cases = [(nuketown_machines(pools_unreadable=True), JUGG, 'pools unreadable'),
                 # Landed by the stock before the lock: never moved again.
                 (nuketown_machines(landed=[JUGG]), JUGG, 'location 9 not drawn, machine not movable'),
                 (nuketown_machines(untargeted=[9]), JUGG, 'location 9 not drawn, struct unreadable'),
                 (nuketown_machines(pap_flag=True), PAP, 'location 10 not drawn, machine not movable')]
        for world, perk, reason in cases:
            with self.subTest(reason=reason, world=world):
                out, step = self.resume(payload, world)
                self.assertIn('nuketown-machine-location', step['value']['unsupported'])
                self.assertIn('nuketown: location %s %s' % (perk, reason), out['trace'])
                self.assertEqual(step['world']['machines'][perk]['loc'], NUKETOWN_DRAW[perk])
                self.assertFalse([line for line in out['logs'] if '|relocate|' in line and '|%s from=' % perk in line],
                                 out['logs'])

    def test_relocated_exhausted_revive_capture_keeps_the_saved_key(self):
        # Relocated 4 -> 2, then the quota is spent in this session: the stock
        # replaces the machine by a copy without script_int (ZP:1124-1136), so
        # the capture reads the key from the module, not from the draw.
        world = nuketown_machines(draw=dict(NUKETOWN_DRAW, **{REVIVE: 4}))
        payload = nuketown_payload(saved_rows(landed=(REVIVE,), locs={REVIVE: 2}))
        steps = [{'do': 'resume', 'payload': payload}, {'do': 'exhaust'},
                 {'do': 'advance', 'seconds': 5}, {'do': 'capture'}]
        out = self.drive(steps, world)
        resume, exhaust, advance, capture = out['steps']
        self.assertEqual(resume['value']['unsupported'], [])
        self.assertTrue(capture['world']['machines'][REVIVE]['replaced'], capture['world'])
        self.assertEqual(capture['error'], '')
        self.assertEqual(capture['value'], payload)
        # Stock disabled state on the saved key: relocate() restarted
        # revive_solo_fx with this key's blocker (it is an argument of the
        # thread, ZP:1112, 1204-1205), so the departure shows it again.
        self.assertEqual(capture['world']['blockers']['2'], {'hidden': 0, 'deleted': 0})
        self.assertEqual(capture['world']['blockers']['4'], {'hidden': 0, 'deleted': 0})

    # F1 (review t_9404d3d9): turn_revive_on threads revive_solo_fx with the
    # drawn key's blocker before resume() runs, and the thread never reads
    # trigger.blocker_model again (ZP:1104-1105, 1112, 1204-1205).
    def test_stock_solo_fx_shows_the_blocker_it_was_started_with(self):
        # The location move without the thread restart: the stock exhaustion
        # shows key 4's pile (already shown) and leaves key 2 empty.
        world = nuketown_machines(draw=dict(NUKETOWN_DRAW, **{REVIVE: 4}))
        steps = [{'do': 'write_bundle', 'perk': REVIVE, 'loc': 2}, {'do': 'recall', 'perk': REVIVE},
                 {'do': 'exhaust'}, {'do': 'advance', 'seconds': 5}]
        out = self.drive(steps, world)
        move, recall, exhaust, advance = out['steps']
        self.assertEqual(recall['value'], 1)
        self.assertEqual(recall['world']['blockers']['2'], {'hidden': 1, 'deleted': 0})
        self.assertIn(['stock_revive_poof'], advance['calls'])
        self.assertIn(['blocker_show', 'blocker_4'], advance['calls'])
        self.assertEqual(advance['world']['blockers']['2'], {'hidden': 1, 'deleted': 0})
        self.assertFalse([c for c in out['steps'][0]['calls'] if c[0] == 'stock_revive_solo_fx'])

    def test_relocated_revive_departure_leaves_the_saved_key_its_crate_pile(self):
        world = nuketown_machines(draw=dict(NUKETOWN_DRAW, **{REVIVE: 4}))
        payload = nuketown_payload(saved_rows(landed=(REVIVE,), locs={REVIVE: 2}))
        steps = [{'do': 'resume', 'payload': payload}, {'do': 'exhaust'}, {'do': 'advance', 'seconds': 5}]
        out = self.drive(steps, world)
        resume, exhaust, advance = out['steps']
        self.assertEqual(resume['value']['unsupported'], [])
        self.assertEqual(advance['world']['blockers']['2'], {'hidden': 0, 'deleted': 0})
        self.assertEqual(advance['world']['blockers']['4'], {'hidden': 0, 'deleted': 0})
        # The old thread is ended (level notify, ZP:1155-1156) and a new one
        # holds key 2's blocker, before the recall hides that blocker.
        calls = resume['calls']
        restart = calls.index(['stock_revive_solo_fx', 'blocker_2'])
        self.assertLess(calls.index(['level_notify', 'revive_solo_fx']), restart)
        self.assertLess(calls.index(['disconnectpaths', REVIVE, [200, 100, 0]]), restart)
        self.assertLess(restart, calls.index(['blocker_hide', 'blocker_2']))
        kinds = [line.split('|')[3] for line in out['logs']]
        self.assertEqual(kinds.index('solo-fx'), kinds.index('relocate') + 1)
        self.assertTrue(out['logs'][kinds.index('solo-fx')].endswith('|%s loc=2\n' % REVIVE), out['logs'])
        self.assertEqual(resume['world']['blockers']['2'], {'hidden': 1, 'deleted': 0})
        # Departure on the saved key: its clip off (ZP:1200-1201; the sim logs
        # connectpaths at the moved-down origin), its pile shown again, the
        # drawn key's pile never touched.
        self.assertIn(['connectpaths', REVIVE, [200, 100, -10000]], advance['calls'])
        self.assertIn(['blocker_show', 'blocker_2'], advance['calls'])
        self.assertNotIn(['blocker_show', 'blocker_4'], advance['calls'])
        machine = advance['world']['machines'][REVIVE]
        self.assertEqual((machine['pose'], machine['clip'], machine['clip_off']), ('poofed', 2, True), machine)

    def test_no_solo_fx_restart_without_a_relocated_solo_revive(self):
        # Same draw: no relocation, the stock thread already holds the right
        # blocker. Co-op: turn_revive_on never started it (ZP:1111).
        cases = [(nuketown_machines(), saved_rows(landed=(REVIVE,))),
                 (nuketown_machines(draw=dict(NUKETOWN_DRAW, **{REVIVE: 4}), solo=False),
                  saved_rows(landed=(REVIVE,), locs={REVIVE: 2}))]
        for world, rows in cases:
            with self.subTest(world=world):
                out, step = self.resume(nuketown_payload(rows), world)
                self.assertEqual(step['value']['unsupported'], [])
                self.assertFalse([c for c in step['calls'] if c[0] == 'stock_revive_solo_fx'], step['calls'])
                self.assertNotIn(['level_notify', 'revive_solo_fx'], step['calls'])
                self.assertFalse([line for line in out['logs'] if '|solo-fx|' in line], out['logs'])

    def test_no_exchange_across_pools(self):
        locs = {REVIVE: 5, SLEIGHT: 1}
        out, step = self.resume(nuketown_payload(saved_rows(landed=(REVIVE, SLEIGHT), locs=locs)))
        self.assertEqual(step['value']['unsupported'], ['nuketown-machine-location'])
        self.assertEqual(self.placed(step), NUKETOWN_DRAW)
        self.assertFalse([c for c in step['calls'] if c[0] == 'connectpaths'])
        self.assertIn('nuketown: location %s cross-pool 5' % REVIVE, out['trace'])

    def test_no_exchange_without_readable_pools_or_with_a_landed_holder(self):
        locs = {SLEIGHT: 6, DOUBLETAP: 5}
        payload = nuketown_payload(saved_rows(landed=(SLEIGHT, DOUBLETAP), locs=locs))
        for world in (nuketown_machines(pools_unreadable=True),
                      nuketown_machines(landed=[DOUBLETAP]),
                      nuketown_machines(lifting=[DOUBLETAP], lift_seconds=60)):
            with self.subTest(world=world):
                out, step = self.resume(payload, world)
                self.assertIn('nuketown-machine-location', step['value']['unsupported'])
                self.assertFalse([c for c in step['calls'] if c[0] == 'connectpaths'])
                # A machine still mid-lift is neither in the sky nor landed:
                # read the location key alone.
                self.assertEqual(step['world']['machines'][SLEIGHT]['loc'], 5)

    def test_a_pack_a_punch_flag_never_moves(self):
        locs = {PAP: 7, JUGG: 8}
        out, step = self.resume(nuketown_payload(saved_rows(landed=(PAP,), locs=locs)),
                                nuketown_machines(pap_flag=True))
        self.assertEqual(step['value']['unsupported'], ['nuketown-machine-location'])
        self.assertEqual(self.placed(step)[PAP], 8)

    def test_resume_waits_for_the_lift_before_recalling(self):
        out, step = self.resume(nuketown_payload(saved_rows(landed=(JUGG,))),
                                nuketown_machines(lifting=[JUGG], lift_seconds=3))
        self.assertEqual(step['value']['unsupported'], [])
        self.assertEqual(step['world']['machines'][JUGG]['pose'], 'landed')
        self.assertGreaterEqual(step['time'] - 1000, 3000)

    def test_a_lift_that_never_settles_keeps_the_named_omission(self):
        out, step = self.resume(nuketown_payload(saved_rows(landed=(JUGG,))),
                                nuketown_machines(lifting=[JUGG], lift_seconds=600))
        self.assertIn('nuketown-machines', step['value']['unsupported'])
        self.assertNotIn('machines', step['value']['restored'])
        self.assertFalse(step['world']['machines'][JUGG]['landed'])

    def test_inverse_order_recalls_and_says_so(self):
        # The stock revive landed before the lock could be raised.
        out, step = self.resume(nuketown_payload(saved_rows(landed=(REVIVE, SLEIGHT))),
                                nuketown_machines(landed=[REVIVE]))
        result = step['value']
        self.assertEqual(result['unsupported'], ['nuketown-machines-late'])
        self.assertIn('machines', result['restored'])
        self.assertEqual(step['world']['machines'][SLEIGHT]['pose'], 'landed')
        self.assertEqual(step['world']['flag'], 1)

    def test_a_delivery_in_flight_at_resume_lands_then_parks(self):
        out, step = self.resume(nuketown_payload(saved_rows(landed=(REVIVE, PAP))),
                                nuketown_machines(in_flight_seconds=4))
        result = step['value']
        self.assertEqual(result['unsupported'], ['nuketown-machines-late'])
        self.assertEqual(step['world']['flag'], 1)
        self.assertEqual(step['world']['machines'][PAP]['pose'], 'landed')
        self.assertIn(['stock_landing', REVIVE], step['calls'])

    def test_an_undeclared_lock_never_recalls(self):
        # Recalling without the lock would let the stock queue deliver a
        # machine a second time (bring_perk on a deleted blocker, NP:212).
        out, step = self.resume(nuketown_payload(saved_rows(landed=(REVIVE, SLEIGHT))),
                                nuketown_machines(flag_undeclared=True))
        self.assertEqual(step['value']['unsupported'], ['nuketown-machines'])
        self.assertEqual(step['value']['owned'], None)
        self.assertFalse([c for c in step['calls'] if c[0] in ('trigger_on', 'blocker_delete', 'blocker_hide')])

    # --- schedule -----------------------------------------------------------

    def ticks(self, landed, rounds, world=None, random='low'):
        """Resume, then tick once per (round, seconds) pair; returns the deliveries."""
        steps = [{'do': 'resume', 'payload': nuketown_payload(saved_rows(landed=landed))}]
        for wave, seconds in rounds:
            steps.append({'do': 'tick', 'round': wave, 'advance': seconds})
        out = self.drive(steps, world, random=random)
        deliveries = []
        for step in out['steps'][1:]:
            for call in step['calls']:
                if call[0] == 'trigger_on': deliveries.append((step['time'], call[1]))
        return out, deliveries

    def test_schedule_delivers_each_machine_once_from_the_next_window(self):
        rounds = [(r, 20) for r in range(1, 27) for _ in range(8)]
        out, deliveries = self.ticks((REVIVE,), rounds)
        delivered = [p for _, p in deliveries]
        self.assertEqual(sorted(delivered), sorted([SLEIGHT, DOUBLETAP, JUGG, PAP]))
        self.assertEqual(len(delivered), len(set(delivered)))
        self.assertFalse([c for s in out['steps'] for c in s['calls'] if c[0] == 'stock_landing'])
        self.assertTrue(all('|deliver|' in l for l in out['logs'] if '|deliver|' in l))

    def test_schedule_starts_at_the_window_of_the_landed_count(self):
        # Windows of NP:370-384: round drawn in [3,5), [6,9), [10,14), [15,19), [20,25).
        firsts = {0: 3, 1: 6, 2: 10, 3: 15}
        others = [SLEIGHT, DOUBLETAP, JUGG, PAP]
        for done, first_round in firsts.items():
            for random in ('low', 'high'):
                with self.subTest(done=done, random=random):
                    landed = (REVIVE,) + tuple(others[:done])
                    steps = [(r, 30) for r in range(1, 27) for _ in range(5)]
                    out, deliveries = self.ticks(landed, steps, random=random)
                    self.assertEqual(sorted(p for _, p in deliveries), sorted(others[done:]))
                    # Low draw: the window's first round; high draw: its last.
                    drawn = first_round if random == 'low' else {3: 4, 6: 8, 10: 13, 15: 18}[first_round]
                    wave = [line for line in out['logs'] if '|deliver|' in line][0].split('|')[4]
                    self.assertEqual(int(wave.split('=')[1]), drawn)

    def test_schedule_never_delivers_before_its_round_and_wait(self):
        out, deliveries = self.ticks((REVIVE,), [(2, 600), (3, 10), (3, 10), (3, 10), (3, 9), (3, 1)])
        # Round 3 reached (low draw), then the 30 s wall-clock wait.
        self.assertEqual([p for _, p in deliveries], [SLEIGHT])
        times = [s['time'] for s in out['steps']]
        self.assertEqual(deliveries[0][0], times[-1])

    def test_schedule_delivers_a_pending_revive_first(self):
        out, deliveries = self.ticks((), [(1, 5), (1, 3), (1, 1.5), (3, 1)])
        # Low draw: 5 s + 4 s after the resume (NP:357-368).
        self.assertEqual([p for _, p in deliveries], [REVIVE])
        self.assertEqual(out['steps'][3]['world']['machines'][REVIVE]['pose'], 'landed')

    def test_nothing_is_scheduled_when_everything_landed(self):
        out, deliveries = self.ticks(tuple(NUKETOWN_PERKS), [(r, 120) for r in range(1, 27)])
        self.assertEqual(deliveries, [])

    # --- exhausted solo Quick Revive ------------------------------------------
    # Stock (_zm_perks.gsc, PC x86 GSC): the third purchase raises flag
    # solo_revive (2017-2030); solo_revive_buy_trigger_move_trigger turns the
    # revive USE trigger off for good (1937-1949); revive_solo_fx flies the
    # machine away and turn_perk_off replaces it by a hidden copy (1141-1206,
    # 1124-1136, 1496-1509). trigger_off is then "arrived, disabled", not "due".

    def assert_disabled(self, step, pose='ground'):
        m = step['world']['machines'][REVIVE]
        self.assertEqual((m['landed'], m['pose'], m['hidden']), (False, pose, True), m)
        self.assertTrue(m['clip_off'], m)
        self.assertEqual(step['world']['blockers'][str(m['loc'])], {'hidden': 0, 'deleted': 0})

    def test_capture_reads_an_exhausted_revive_as_arrived(self):
        # Mid-departure (the machine still referenced) and after turn_perk_off
        # replaced it (the trigger's machine is gone): the QR held after the
        # third purchase and every life spent leave the same level state.
        for keep in (True, False):
            with self.subTest(keep_machine=keep):
                world = nuketown_machines(qr_exhausted=dict(EXHAUSTED), keep_machine=keep, landed=[JUGG])
                step = self.last(self.drive([{'do': 'capture'}], world))
                self.assertEqual(step['error'], '')
                self.assertEqual(step['value'], nuketown_payload(saved_rows(landed=(REVIVE, JUGG))))
                self.assertEqual(step['world']['machines'][REVIVE]['replaced'], not keep)

    def test_a_revive_trigger_off_below_the_quota_is_still_due(self):
        # Two lives given, flag down: the off trigger is the stock lift's.
        world = nuketown_machines(counters={'given': 2, 'flag': False})
        step = self.last(self.drive([{'do': 'capture'}], world))
        self.assertEqual(step['value'], nuketown_payload())

    def test_resume_recalls_an_exhausted_revive_disabled(self):
        # Saved arrived (the capture above) or, from an older payload, saved
        # due: the restored counters prove the arrival either way.
        for landed in ((REVIVE, SLEIGHT), (SLEIGHT,)):
            with self.subTest(saved_landed=landed):
                out, step = self.resume(nuketown_payload(saved_rows(landed=landed)),
                                        nuketown_machines(counters=dict(EXHAUSTED)))
                result = step['value']
                self.assertEqual(result['unsupported'], [])
                self.assertIn('machines', result['restored'])
                self.assert_disabled(step)
                self.assertEqual(self.placed(step), NUKETOWN_DRAW)
                self.assertEqual(step['world']['machines'][SLEIGHT]['pose'], 'landed')
                calls = step['calls']
                # Never turned on, never notified, never lit, never flown.
                self.assertNotIn(['trigger_on', REVIVE], calls)
                self.assertFalse([c for c in calls if c[0] in ('machine_notify', 'perk_fx') and c[1] == REVIVE], calls)
                self.assertFalse([c for c in calls if c == ['level_notify', 'revive_on']], calls)
                self.assertIn(['machine_hide', REVIVE], calls)
                self.assertNotIn(['blocker_hide', 'blocker_1'], calls)
                self.assertEqual(step['world']['revive_machine_spawned'], 1)
                self.assertIsNotNone(step['world']['quick_revive_final_pos'])
                self.assertTrue(any('|recall-disabled|' in l for l in out['logs']), out['logs'])

    def test_disabled_recall_is_idempotent_and_survives_the_stock_departure(self):
        steps = [{'do': 'resume', 'payload': nuketown_payload(saved_rows(landed=(REVIVE,)))},
                 {'do': 'recall', 'perk': REVIVE},
                 # revive_solo_fx reacts to the restored flag: departure, then
                 # turn_perk_off replaces the machine.
                 {'do': 'tick', 'advance': 5},
                 {'do': 'recall', 'perk': REVIVE},
                 {'do': 'capture'}]
        out = self.drive(steps, nuketown_machines(counters=dict(EXHAUSTED)))
        resume, again, tick, after, capture = out['steps']
        self.assertEqual((again['value'], again['calls']), (1, []))
        self.assert_disabled(tick, pose='poofed')
        self.assertTrue(tick['world']['machines'][REVIVE]['replaced'])
        self.assertEqual((after['value'], after['calls']), (1, []))
        self.assertEqual(capture['value'], nuketown_payload(saved_rows(landed=(REVIVE,))))

    def test_an_exhausted_revive_is_never_queued_and_others_arrive(self):
        rounds = [(r, 20) for r in range(1, 27) for _ in range(8)]
        steps = [{'do': 'resume', 'payload': nuketown_payload(saved_rows(landed=(REVIVE, SLEIGHT)))}]
        steps += [{'do': 'tick', 'round': wave, 'advance': seconds} for wave, seconds in rounds]
        steps.append({'do': 'capture'})
        out = self.drive(steps, nuketown_machines(counters=dict(EXHAUSTED)))
        on = [c[1] for s in out['steps'][1:] for c in s['calls'] if c[0] == 'trigger_on']
        self.assertEqual(sorted(on), sorted([DOUBLETAP, JUGG, PAP]))
        self.assertFalse([l for l in out['logs'] if '|deliver|' + REVIVE in l or '|skip|' in l], out['logs'])
        # Window of the landed count: one non-revive machine already landed,
        # so the first delivery waits for the [6, 9) window.
        first = [l for l in out['logs'] if '|deliver|' in l][0]
        self.assertEqual(first.split('|')[4], 'round=6')
        # Second save: every machine arrived, the revive still disabled.
        capture = self.last(out)
        self.assertEqual(capture['value'], nuketown_payload(saved_rows(landed=tuple(NUKETOWN_PERKS))))
        self.assert_disabled(capture, pose='poofed')

    def test_a_revive_that_cannot_be_recalled_never_starves_the_others(self):
        # A pending revive whose machine never settles: stock-impossible, but
        # the schedule must still deliver the four other machines.
        rounds = [(r, 20) for r in range(1, 27) for _ in range(8)]
        steps = [{'do': 'resume', 'payload': nuketown_payload(saved_rows())}]
        steps += [{'do': 'tick', 'round': wave, 'advance': seconds} for wave, seconds in rounds]
        out = self.drive(steps, nuketown_machines(lifting=[REVIVE], lift_seconds=100000))
        on = [c[1] for s in out['steps'][1:] for c in s['calls'] if c[0] == 'trigger_on']
        self.assertEqual(sorted(on), sorted([SLEIGHT, DOUBLETAP, JUGG, PAP]))
        self.assertFalse(out['steps'][-1]['world']['machines'][REVIVE]['landed'])

    # --- probe --------------------------------------------------------------

    def test_probe_journals_gate_blackscreen_and_arrivals_once(self):
        steps = [{'do': 'park'}, {'do': 'tick'}, {'do': 'gate'}, {'do': 'tick'}, {'do': 'tick'},
                 {'do': 'blackscreen'}, {'do': 'tick'}, {'do': 'release'}, {'do': 'tick', 'advance': 12},
                 {'do': 'tick'}]
        world = nuketown_machines(blackscreen=0, stock_revive_at=10)
        out = self.drive(steps, world)
        kinds = [line.split('|')[3] for line in out['logs']]
        self.assertEqual(kinds, ['park', 'observe', 'gate', 'blackscreen', 'release', 'arrive'])
        for line in out['logs']:
            fields = line.rstrip('\n').split('|')
            self.assertEqual(fields[0], 'sq_nk')
            self.assertTrue(fields[2].isdigit(), line)
            self.assertTrue(fields[5].startswith('off='), line)
        self.assertIn('off=01111', out['logs'][-1])
        self.assertIn(REVIVE + ' loc=1', out['logs'][-1])
        self.assertEqual([line.split('|')[1] for line in out['logs']], [str(i) for i in range(1, 7)])


class NuketownTransactionTests(GSCRunner):
    nuketown_world = gsc_restore_tests.GSCLaunchIdentityTests.nuketown_world
    nuketown_state = gsc_restore_tests.GSCLaunchIdentityTests.nuketown_state

    def transaction(self, power, machines=None, intent='resume', ticks=None, publish=True, **request):
        saved = self.nuketown_state(power=power)
        world = self.nuketown_world()
        world['nuketown'] = machines if machines is not None else nuketown_machines()
        keys = dict(KEYS, sq_intent=intent)
        return self.run_gsc(op='transaction', world=world, state=saved, publish=publish,
                            keys=keys, launch_dvars=LAUNCH, ticks=ticks or [], **request)

    def test_world_save_parks_at_init_and_resumes_the_machines(self):
        payload = nuketown_payload(saved_rows(landed=(REVIVE, DOUBLETAP), locs={DOUBLETAP: 7, JUGG: 6}))
        out = self.transaction(payload)
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(out['nuketown_park'], 'parked')
        self.assertIn('machines', out['report']['restored'])
        for key in ('nuketown-machines', 'nuketown-machine-location', 'nuketown-machines-late'):
            self.assertNotIn(key, out['report']['unsupported'])
        machines = out['nuketown']['machines']
        self.assertEqual({p: m['loc'] for p, m in machines.items()},
                         dict(NUKETOWN_DRAW, specialty_rof=7, specialty_armorvest=6))
        self.assertEqual({p for p, m in machines.items() if m['landed']}, {REVIVE, DOUBLETAP})
        self.assertEqual(out['nuketown']['flag'], 1)
        # The player first, then the machines (irreversible boundary).
        calls = [c[0] for c in out['calls']]
        self.assertLess(calls.index('give_perk'), calls.index('trigger_on'))
        self.assertFalse([c for c in out['calls'] if c[0] == 'stock_landing'])
        # The boundary after the resume writes the live machines back.
        readback = out['steps'][2][1]
        self.assertEqual(out['steps'][1][1], 1, out)
        self.assertEqual(readback['power'], payload)

    def test_device_replay_2026_11_06(self):
        # research/nuketown-quickrevive-resume.md section 2: the Quick Revive
        # arrived and was bought on key 2 (one life given, QR held); the
        # resumed load drew key 4 for the solo revive.
        payload = nuketown_payload(saved_rows(landed=(REVIVE,), locs={REVIVE: 2}))
        saved = self.nuketown_state(power=payload, perks=[REVIVE], solo_lives=1, solo_lives_given=1)
        world = self.nuketown_world()
        world['nuketown'] = nuketown_machines(draw=dict(NUKETOWN_DRAW, **{REVIVE: 4}))
        out = self.run_gsc(op='transaction', world=world, state=saved, publish=True, keys=KEYS,
                           launch_dvars=LAUNCH, ticks=[])
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(out['nuketown_park'], 'parked')
        self.assertIn('machines', out['report']['restored'])
        for key in ('nuketown-machines', 'nuketown-machine-location', 'nuketown-machines-late'):
            self.assertNotIn(key, out['report']['unsupported'])
        revive = out['nuketown']['machines'][REVIVE]
        self.assertEqual((revive['loc'], revive['landed'], revive['pose']), (2, True, 'landed'), revive)
        self.assertEqual(out['nuketown']['blockers']['4'], {'hidden': 0, 'deleted': 0})
        self.assertTrue(any('|relocate|' in line and line.endswith('|%s from=4 loc=2\n' % REVIVE)
                            for line in out['logs']), out['logs'])
        # The boundary after the resume saves key 2 again, not the draw.
        self.assertEqual(out['steps'][1][1], 1, out)
        readback = out['steps'][2][1]
        self.assertEqual(readback['power'], payload)
        self.assertEqual((readback['solo_lives_given'], readback['solo_lives']), (1, 1))

    def test_parking_holds_for_the_whole_resumed_session(self):
        payload = nuketown_payload(saved_rows(landed=tuple(NUKETOWN_PERKS)))
        machines = nuketown_machines(stock_revive_at=5)
        ticks = [{'round': r, 'advance': 60} for r in range(5, 12) for _ in range(3)]
        out = self.transaction(payload, machines, ticks=ticks)
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(out['nuketown']['flag'], 1)
        self.assertFalse([c for c in out['calls'] if c[0] in ('stock_landing', 'flag_clear')])

    def test_new_game_releases_the_parking_to_the_stock_delivery(self):
        payload = nuketown_payload(saved_rows(landed=(REVIVE,)))
        machines = nuketown_machines(stock_revive_at=20)
        ticks = [{'advance': 1}, {'advance': 25}]
        out = self.transaction(payload, machines, intent='new_replace', ticks=ticks, publish=False)
        self.assertEqual(out['nuketown_park'], 'parked')
        self.assertIn(['flag_clear', FLAG], out['calls'])
        self.assertEqual(out['nuketown']['flag'], 0)
        self.assertIn(['stock_landing', REVIVE], out['calls'])
        self.assertFalse([c for c in out['calls'] if c[0] == 'trigger_on'])

    def test_coop_seen_only_at_the_gate_hands_the_parking_back_silently(self):
        # SPEC §1.0, two phases: a second client connects after custom init,
        # so arm() admits the session and parks the stock queue for the saved
        # world; the round gate then sees two clients and refuses. The stock
        # queue must get its lock back (the co-op game keeps its Quick Revive)
        # and the journal must stop at the refusal line.
        payload = nuketown_payload(saved_rows(landed=(REVIVE,)))
        machines = nuketown_machines(stock_revive_at=20)
        ticks = [{'advance': 1}, {'advance': 25}]
        out = self.transaction(payload, machines, ticks=ticks, publish=False, clients_at_gate=2)
        self.assertEqual(out['steps'][0], ['map_start', 0], out)
        self.assertEqual(out['nuketown_park'], 'parked')
        self.assertIn(['flag_clear', FLAG], out['calls'])
        self.assertEqual(out['nuketown']['flag'], 0)
        self.assertIn(['stock_landing', REVIVE], out['calls'])
        self.assertFalse([c for c in out['calls'] if c[0] == 'trigger_on'])
        refusals = [i for i, line in enumerate(out['logs']) if line.startswith('sq_session|inert|gate')]
        self.assertEqual(len(refusals), 1, out['logs'])
        self.assertIn('gate: 2 clients', out['logs'][refusals[0]])
        self.assertEqual(out['logs'][refusals[0] + 1:], [], 'the mod keeps journaling after its refusal')

    def test_solo_seen_at_the_gate_still_resumes(self):
        # Same fixture, one client at the gate: the guard admits the session.
        payload = nuketown_payload(saved_rows(landed=(REVIVE,)))
        out = self.transaction(payload, nuketown_machines(stock_revive_at=20),
                               ticks=[{'advance': 1}, {'advance': 25}], publish=False, clients_at_gate=1)
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(out['nuketown']['flag'], 1)
        self.assertFalse([c for c in out['calls'] if c[0] in ('flag_clear', 'stock_landing')])
        self.assertFalse([line for line in out['logs'] if line.startswith('sq_session|')], out['logs'])

    def test_a_refused_resume_releases_the_parking(self):
        payload = nuketown_payload(saved_rows(landed=(REVIVE,)))
        saved = self.nuketown_state(power=payload, perks=['specialty_finalstand'])
        world = self.nuketown_world()
        world['nuketown'] = nuketown_machines()
        out = self.run_gsc(op='transaction', world=world, state=saved, keys=KEYS,
                           launch_dvars=LAUNCH, ticks=[{'advance': 1}])
        self.assertEqual(out['steps'][0], ['map_start', 0], out)
        self.assertIn('nuketown: unsupported player perk', out['error'])
        self.assertIn(['flag_clear', FLAG], out['calls'])
        self.assertFalse([c for c in out['calls'] if c[0] == 'trigger_on'])

    def test_legacy_save_keeps_the_stock_delivery_and_the_named_omission(self):
        # publish=False: the boundary after the resume plans again and would
        # replace the planning view this test reads.
        out = self.transaction({}, nuketown_machines(stock_revive_at=3), ticks=[{'advance': 5}], publish=False)
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(out['nuketown_park'], 'no-world-payload')
        self.assertIn('nuketown-machines', out['plan']['report']['unsupported'])
        self.assertIn('nuketown-machines', out['report']['unsupported'])
        self.assertNotIn('machines', out['report']['restored'])
        self.assertFalse([c for c in out['calls'] if c[0] in ('flag_set', 'flag_clear', 'trigger_on')])
        self.assertIn(['stock_landing', REVIVE], out['calls'])

    def test_boundary_during_a_foreign_delivery_publishes_nothing(self):
        # Full adapter path at the boundary, with the round and the player
        # advancing whenever the save path yields (sq_watch_entry is not a held
        # round driver). The delivery would land 2 s in: a capture that waited
        # for it would publish the old player/round with the later machines.
        machines = nuketown_machines(in_flight_seconds=2)
        out = self.transaction({}, machines, boundary_drift=True)
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(out['steps'][1], ['boundary', 0], out)
        self.assertEqual(out['boundary']['waits'], 0, out['boundary'])
        self.assertEqual(out['boundary']['elapsed_ms'], 0, out['boundary'])
        self.assertIn('nuketown: perk-delivery-in-flight (save postponed)', out['boundary']['error'])
        # Nothing published: the store still holds the save the run started from.
        saved = self.nuketown_state(power={})
        self.assertEqual(out['steps'][2][1]['round'], saved['round'], out['steps'][2][1])
        self.assertEqual(out['steps'][2][1]['power'], {})

    def test_invalid_world_payload_refuses_before_mutation(self):
        bad = nuketown_payload()
        bad['data']['machines'][0]['landed'] = 3
        out = self.transaction(bad)
        self.assertEqual(out['steps'][0], ['map_start', 0], out)
        self.assertIn('nuketown: invalid nuketown.world landed', out['error'])
        self.assertEqual(out['initial'], out['after'])
        self.assertFalse([c for c in out['calls'] if c[0] != 'flag_clear'])
        # The init-time decision refused it too: never parked.
        self.assertTrue(out['nuketown_park'].startswith('refused: '), out['nuketown_park'])

    def test_resume_then_schedule_delivers_the_rest(self):
        payload = nuketown_payload(saved_rows(landed=(REVIVE,)))
        ticks = [{'round': r, 'advance': 30} for r in range(10, 27) for _ in range(6)]
        out = self.transaction(payload, ticks=ticks, publish=False)
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual({p for p, m in out['nuketown']['machines'].items() if m['landed']}, set(NUKETOWN_PERKS))
        self.assertEqual(len([c for c in out['calls'] if c[0] == 'trigger_on']), 5)
        self.assertFalse([c for c in out['calls'] if c[0] == 'stock_landing'])


class NuketownGateRefusalMutationTests(GSCRunner):
    """Remove each half of the gate-refusal hand-back: the co-op case must fail.

    Same fixture as
    NuketownTransactionTests.test_coop_seen_only_at_the_gate_hands_the_parking_back_silently,
    run on a runner whose mod source carries one mutation (SQ_OFFLINE_MUTATION).
    """
    nuketown_world = NuketownTransactionTests.nuketown_world
    nuketown_state = NuketownTransactionTests.nuketown_state
    transaction = NuketownTransactionTests.transaction

    # The completion flag the refused gate sets (_savequit_main.gsc,
    # sq_map_start_refused); the solo gate sets its own, before gate_exit().
    COMPLETION = ('_savequit_main.gsc',
                  '    level.sq_map_start_complete = 1;\n    return 0;\n', '    return 0;\n')
    # The refusal branch of the Nuketown tick (_savequit_nuketown_schedule.gsc).
    TICK_GUARD = ('_savequit_nuketown_schedule.gsc',
                  '    if (scripts\\zm\\_savequit_session::refused())\n    {\n',
                  '    if (0)\n    {\n')

    @classmethod
    def setUpClass(cls):
        cls.node = None

    @classmethod
    def tearDownClass(cls):
        pass

    def coop_at_gate(self, mutation):
        file, old, new = mutation
        self.assertEqual((ROOT / 'mod' / file).read_text().count(old), 1, 'mutation fragment drifted')
        env = dict(os.environ, SQ_OFFLINE_MUTATION=json.dumps({'file': file, 'old': old, 'new': new}))
        self.node = subprocess.Popen(['node', str(ROOT / 'tools/lib/gsc_offline.js')],
                                     stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True, env=env)
        try:
            payload = nuketown_payload(saved_rows(landed=(REVIVE,)))
            return self.transaction(payload, nuketown_machines(stock_revive_at=20),
                                    ticks=[{'advance': 1}, {'advance': 25}], publish=False,
                                    clients_at_gate=2)
        finally:
            self.node.stdin.close()
            self.node.wait(timeout=10)
            self.node.stdout.close()

    def test_without_the_completion_flag_the_coop_game_loses_its_revive(self):
        out = self.coop_at_gate(self.COMPLETION)
        self.assertEqual(out['steps'][0], ['map_start', 0], out)
        self.assertEqual(out['nuketown']['flag'], 1, 'the parking is handed back without the flag')
        self.assertNotIn(['flag_clear', FLAG], out['calls'])
        self.assertNotIn(['stock_landing', REVIVE], out['calls'])

    def test_without_the_tick_guard_the_journal_continues(self):
        out = self.coop_at_gate(self.TICK_GUARD)
        self.assertEqual(out['steps'][0], ['map_start', 0], out)
        refusal = [i for i, line in enumerate(out['logs']) if line.startswith('sq_session|inert|gate')][0]
        after = out['logs'][refusal + 1:]
        self.assertTrue(after, 'the tick guard is not what silences the journal')
        self.assertTrue(all(line.startswith('sq_nk|') for line in after), after)


class NuketownExhaustedReviveTransactionTests(GSCRunner):
    """Full adapter path with the stock solo counters of a spent Quick Revive.

    Held: the third purchase with QR held (solo_lives 1, perk held). Spent:
    every life used without QR (solo_lives 0, no QR). Both are given 3
    (_zm_perks.gsc:2017-2030), the restore raises flag solo_revive through
    give_perk or flag_set, and the stock buy-trigger thread turns the revive
    use trigger off (1937-1949).
    """
    nuketown_world = gsc_restore_tests.GSCLaunchIdentityTests.nuketown_world
    nuketown_state = gsc_restore_tests.GSCLaunchIdentityTests.nuketown_state
    CASES = {'held': dict(perks=['specialty_armorvest', REVIVE], solo_lives=1, solo_lives_given=3),
             'spent': dict(perks=['specialty_armorvest'], solo_lives=0, solo_lives_given=3)}

    def run_case(self, saved, ticks, **request):
        world = self.nuketown_world()
        world['nuketown'] = nuketown_machines()
        return self.run_gsc(op='transaction', world=world, state=saved, publish=True, keys=KEYS,
                            launch_dvars=LAUNCH, ticks=ticks, boundary_after_ticks=True, **request)

    def check(self, out, landed):
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(out['nuketown_park'], 'parked')
        for key in ('nuketown-machines', 'nuketown-machines-late'):
            self.assertNotIn(key, out['report']['unsupported'])
        self.assertIn('machines', out['report']['restored'])
        revive = out['nuketown']['machines'][REVIVE]
        self.assertFalse(revive['landed'], revive)
        self.assertTrue(revive['hidden'], revive)
        self.assertEqual(revive['loc'], NUKETOWN_DRAW[REVIVE])
        self.assertNotIn(['trigger_on', REVIVE], out['calls'])
        self.assertEqual({p for p, m in out['nuketown']['machines'].items() if m['landed']}, set(landed) - {REVIVE})
        self.assertFalse([c for c in out['calls'] if c[0] == 'stock_landing'])

    def test_exhausted_revive_survives_two_save_reload_cycles(self):
        # Doubletap landed; sleight, jugg and PaP still due. The second window
        # opens at round 6 (one non-revive arrival already done).
        ticks = [{'round': r, 'advance': 30} for r in range(5, 10) for _ in range(6)]
        for name, player in self.CASES.items():
            with self.subTest(case=name):
                payload = nuketown_payload(saved_rows(landed=(REVIVE, DOUBLETAP)))
                saved = self.nuketown_state(power=payload, **player)
                out = self.run_case(saved, ticks)
                first = [s for s in out['steps'] if s[0] == 'readback'][0][1]
                second = [s for s in out['steps'] if s[0] == 'readback_after_ticks'][0][1]
                # First boundary right after the resume: the same machines.
                self.assertEqual(first['power'], payload)
                self.assertEqual((first['solo_lives_given'], first['solo_lives']),
                                 (3, player['solo_lives']))
                # Second boundary: one more machine arrived, the revive is still
                # saved arrived, never as a delivery due.
                rows = {m['perk']: m for m in second['power']['data']['machines']}
                self.assertEqual(rows[REVIVE]['landed'], 1)
                arrived = {p for p, m in rows.items() if m['landed']}
                self.assertEqual(len(arrived), 3, rows)
                self.assertIn(DOUBLETAP, arrived)
                self.check(out, arrived)
                # Reload of the second save: same outcome, still disabled.
                again = self.run_case(second, [{'round': second['round'], 'advance': 30}])
                self.check(again, arrived)
                self.assertEqual([s for s in again['steps'] if s[0] == 'readback'][0][1]['power'],
                                 second['power'])
