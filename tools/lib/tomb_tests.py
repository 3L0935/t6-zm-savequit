"""Origins (zm_tomb): tomb.world v2, capture refusals, generator and world replay.

Designs (read in place, not restated): research/tomb-generators-staffs.md
(generators, task t_f1614089, tests T1-T16 of its §8) and
research/tomb-staffs-s2.md (the world half, task t_1426f1e7: §4 records, door,
gramophone, chamber zone, discs; §7 Panzer cadence; §11 the v2 payload; §12 the
refusals). These tests execute the real registry, adapter
(mod/_savequit_tomb.gsc), format (_savequit_tomb_format.gsc), generator replay
(_savequit_tomb_power.gsc), world replay (_savequit_tomb_world.gsc) and the core
restore through the offline runner, on the tombWorld fixture of
tools/lib/gsc_offline.js: the six zones and their stock transition, the staff
registry, the gramophone pieces with the stock door and portal threads reduced
to their listening states, the crypt discs and the Panzer tracker. They are not
device acceptance: the device experiments of both designs remain to be run.

Guarantees, each with its mutants (SQ_OFFLINE_MUTATION, TombMutationTests):
- tomb.world v2 has one declaration: every generator mask round-trips byte
  identical, the parser refuses every broken rule by name, a v1 save still
  parses as pristine defaults (TombFormatTests);
- every generator in both stable states is captured and replayed
  (TombGeneratorTests);
- each named capture refusal is reachable and names itself; the transient
  chamber states are refused, the stable ones (records, door, gramophone,
  discs) are captured (TombRefusalTests, TombWorldCaptureTests);
- the world replay drives only stock channels and reads back what was saved:
  records, door, gramophone held/door/portal, chamber zone, discs and the
  Panzer cadence (TombWorldReplayTests);
- generator replay order, no double, terminal readbacks (TombReplayTests);
- the generic-path defects of design §7 cannot happen on Origins
  (TombDefectTests).
"""
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile

from gsc_testkit import GSCRunner, restore_state, restore_world

ROOT = Path(__file__).resolve().parents[2]
ADAPTER = '_savequit_tomb.gsc'
FORMAT = '_savequit_tomb_format.gsc'
POWER = '_savequit_tomb_power.gsc'
WORLD = '_savequit_tomb_world.gsc'

# Registration order, O/zm_tomb_capture_zones.gsc:330-345.
NAMES = ('generator_start_bunker', 'generator_tank_trench', 'generator_mid_trench',
         'generator_nml_right', 'generator_nml_left', 'generator_church')
ELEMENTS = ('fire', 'air', 'lightning', 'water')
PUZZLES = {'fire': 'fire', 'air': 'air', 'lightning': 'electric', 'water': 'ice'}
# Stock piece names of the records, in records() order of
# _savequit_tomb_format (bit i of staffs.g[2]; O/zm_tomb_craftables.gsc:293-298).
PIECES = ('vinyl_player', 'vinyl_master', 'vinyl_air', 'vinyl_ice', 'vinyl_fire', 'vinyl_elec')
# Portal n -> the record it waits for (main_quest:213-226).
PORTAL_PIECE = {1: 'vinyl_fire', 2: 'vinyl_air', 3: 'vinyl_elec', 4: 'vinyl_ice'}
DOOR = ['vinyl_player', 'vinyl_master']
LAUNCH = {'asset': 'zm_tomb', 'mode': 'zclassic', 'location': 'tomb'}
KEYS = {'sq_ready': '1', 'mapname': 'zm_tomb'}
DVARS = {'ui_gametype': 'zclassic', 'ui_zm_mapstartlocation': 'tomb'}
SAVED_DOOR = 'OnGasDoorGar@-483500_-749300_-1500'


def mask_of(items, order):
    return sum(1 << order.index(x) for x in items)


def g_of(door=0, gramo=0, records=(), chamber=0, discs=(0, 0, 0, 0)):
    return [door, gramo, mask_of(records, PIECES), chamber, *discs]


def payload(generators=(), lost=False, mechz=(0, 0), g=None):
    """tomb.world v2 as _savequit_tomb_format::build writes it, staffs pristine
    except the world slots `g`."""
    return {'model': 'tomb.world', 'version': 2,
            'data': {'gen': mask_of(generators, NAMES), 'lost': lost, 'mechz': list(mechz),
                     'staffs': {'g': list(g) if g is not None else [0] * 8,
                                'e': [[0] * 10 for _ in range(4)], 'r': [], 'i': [0, 0, 0]}}}


def payload_v1(generators=(), lost=False):
    return {'model': 'tomb.world', 'version': 1,
            'data': {'generators': list(generators), 'lost': lost, 'staffs': 'pristine'}}


def generic(state):
    return {'model': 'generic.switch', 'version': 1, 'data': {'state': state}}


def saved_state(generators=(), lost=False, power=None, **changes):
    saved = restore_state(map='zm_tomb', launch=dict(LAUNCH),
                          power=power if power is not None else payload(generators, lost),
                          craftables={}, wonder_quest={},
                          buildables={'tables': [], 'carried': []}, deployed={'items': []})
    saved['weapons'][0]['upgrade'] = 0
    saved.update(changes)
    return saved


def tomb_world(**cfg):
    value = restore_world()
    value['map'] = 'zm_tomb'
    value['primary_ids'] = ['ak74u_zm', 'm1911_zm']
    value['level']['zombie_equipment_list'] = {'riotshield_zm': 1}
    value['player']['held'] = ['knife_zm']
    player = cfg.pop('player', None)
    if player:
        value['player'].update(player)
    value['tomb'] = cfg
    return value


def named(out, name):
    return [c for c in out['calls'] if c[0] == name]


def code(name):
    return '\n'.join(line.split('//', 1)[0] for line in (ROOT / 'mod' / name).read_text().splitlines())


class TombCase(GSCRunner):
    def capture(self, phase='round_boundary', **cfg):
        return self.run_gsc(op='tomb_capture', world=tomb_world(**cfg), phase=phase,
                            keys=dict(KEYS), launch_dvars=dict(DVARS))['result']

    def transaction(self, saved, **cfg):
        publish = cfg.pop('publish', None)
        request = dict(op='transaction', world=tomb_world(**cfg), state=saved,
                       keys=dict(KEYS, sq_intent='resume'), launch_dvars=dict(DVARS))
        if publish:
            request['publish'] = True
        return self.run_gsc(**request)

    # A capture that wrote tomb.world with exactly these generators and world.
    def check_captured(self, out, generators, lost=False, mechz=(0, 0), g=None):
        self.assertEqual(out['error'], '', out)
        self.assertEqual(out['extension_id'], 'tomb')
        self.assertEqual(out['state']['power'], payload(generators, lost, mechz, g), out['state']['power'])

    # A capture refused with exactly this label, nothing written.
    def check_refused(self, out, label):
        self.assertIsNone(out['state'], out)
        self.assertEqual(out['error'], 'origins: ' + label)

    # A restore that replayed exactly `generators`, read back, and never
    # touched the stock power primitive. Raises AssertionError otherwise, so a
    # mutant can show that this very check turns red.
    def check_replayed(self, out, generators, lost=False):
        self.assertEqual(out['steps'][0], ['map_start', 1], out.get('failure_error') or out['error'])
        self.assertEqual(out['extension_id'], 'tomb')
        self.assertEqual(named(out, 'generic_power_on'), [])
        self.assertEqual([c[1] for c in named(out, 'tomb_set_player_controlled_area')], list(generators))
        tomb = out['tomb']
        self.assertEqual(tomb['held'], list(generators))
        for name in NAMES:
            zone = tomb['zones'][name]
            if name in generators:
                self.assertEqual((zone['progress'], zone['last'], zone['state'], zone['bar']), (100, 100, 2, 1), name)
                self.assertEqual(set(zone['locked']), {0}, name)
            else:
                self.assertEqual((zone['progress'], zone['state']), (0, 0), name)
                self.assertEqual(set(zone['locked']), {1}, name)
        self.assertEqual(tomb['packapunch_anim'], len(generators))
        self.assertEqual(tomb['flags']['generator_lost_to_recapture_zombies'], 1 if lost else 0)
        six = len(generators) == 6
        self.assertEqual(tomb['flags']['all_zones_captured'], 1 if six else 0)
        self.assertEqual(tomb['flags']['power_on'], 1 if six else 0)
        self.assertEqual(len(named(out, 'tomb_pap_enable')), 1 if six else 0)
        self.assertIn('power', out['report']['restored'])
        self.assertFalse([k for k in out['report']['skipped'] if k.startswith('tomb-')], out['report'])

    # Refused before the first mutation: no score, weapon, flag or transition
    # write; only the read-only stock lookup may appear.
    # failure_error is level.sq_error right after the gate; the harness's
    # closing capture may overwrite level.sq_error with its own refusal.
    def check_untouched(self, out, label):
        self.assertEqual(out['steps'][:1], [['map_start', 0]], out)
        self.assertIn('origins: ' + label, out['failure_error'])
        self.assertEqual(out['initial'], out['after'])
        self.assertEqual([c for c in out['calls'] if c[0] != 'getfunction'], [])
        self.assertFalse(out['exits'])

    # Capture `cfg`, check the payload carries `g`, replay it on a fresh map
    # (world readback included) and return the transaction.
    def capture_and_replay(self, g, mechz=(0, 0), replay=None, **cfg):
        out = self.capture(**cfg)
        self.check_captured(out, [], mechz=mechz, g=g)
        result = self.transaction(saved_state(power=out['state']['power']), **(replay or {}))
        self.check_replayed(result, [])
        return result

    # Run one request against the mod source carrying one mutation. A runner
    # that died mid-request is not an excuse: its error line is kept as the
    # evidence (EmulatedPerksMutationTests.mutated), because on a device that
    # death is the script error a guard removal makes visible.
    def mutated(self, file, old, new, request):
        self.assertEqual((ROOT / 'mod' / file).read_text().count(old), 1, 'mutation fragment drifted: ' + old)
        env = dict(os.environ, SQ_OFFLINE_MUTATION=json.dumps({'file': file, 'old': old, 'new': new}))
        stderr = tempfile.TemporaryFile(mode='w+')
        previous = self.node
        self.node = subprocess.Popen(['node', str(ROOT / 'tools/lib/gsc_offline.js')],
                                     stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=stderr, text=True,
                                     env=env)
        try:
            try:
                return request()
            except (AssertionError, BrokenPipeError, json.JSONDecodeError):
                if self.node.wait(timeout=10) == 0:
                    raise  # a genuine assertion failure, not a dead runner
                stderr.seek(0)
                return {'crashed': '\n'.join(line for line in stderr.read().splitlines() if 'Error' in line)}
        finally:
            stderr.close()
            if self.node.stdin and not self.node.stdin.closed:
                try:
                    self.node.stdin.close()
                except BrokenPipeError:
                    pass
            self.node.wait(timeout=10)
            self.node.stdout.close()
            self.node = previous


def changed(good, path, value):
    node = json.loads(json.dumps(good))
    target = node
    for key in path[:-1]:
        target = target[key]
    if value is KeyError:
        del target[path[-1]]
    else:
        target[path[-1]] = value
    return node


class TombFormatTests(TombCase):
    """T1, T2 and design §11: the one declaration of tomb.world v2."""

    def format(self, **request):
        return self.run_gsc(op='tomb_format', **request)['result']

    def test_every_generator_mask_roundtrips_byte_identical(self):
        sizes = set()
        for mask in range(64):
            generators = [n for i, n in enumerate(NAMES) if mask & (1 << i)]
            for lost in (False, True):
                built = self.format(build={'generators': generators, 'lost': lost})
                self.assertEqual(built['built'], payload(generators, lost))
                parsed = self.format(node=built['built'])['parsed']
                self.assertEqual((parsed['version'], parsed['gen'], parsed['generators'], parsed['lost']),
                                 (2, mask, generators, lost), parsed)
                # Byte-identical: the parsed payload rebuilds the same bytes.
                again = self.format(build={'generators': parsed['generators'], 'lost': parsed['lost'],
                                           'mechz': parsed['mechz'],
                                           'staffs': {k: parsed[k] for k in 'geri'}})
                self.assertEqual(again['built'], built['built'])
                self.assertEqual(again['size'], built['size'])
                sizes.add(built['size'])
        # Measured, not estimated: `gen` is a number, so the size only moves
        # with its digit count and `lost`.
        self.assertEqual(sorted(sizes), MEASURED['gen_sizes'])

    def test_world_slots_and_mechz_roundtrip(self):
        cases = {'pristine': ([0] * 8, [0, 0]),
                 'gramophone at the door': (g_of(1, 2, DOOR, 0, (2, 3, 0, 1)), [12, 2]),
                 'portal 4, chamber': (g_of(1, 6, PIECES, 1, (3, 3, 3, 3)), [99999, 99999]),
                 'held, door closed': (g_of(0, 1, ('vinyl_player', 'vinyl_air')), [9, 1])}
        for label, (g, mechz) in cases.items():
            with self.subTest(label):
                built = self.format(build={'generators': list(NAMES), 'lost': True, 'mechz': mechz,
                                           'staffs': {'g': g}})
                self.assertEqual(built['built'], payload(NAMES, True, mechz, g))
                parsed = self.format(node=built['built'])['parsed']
                self.assertEqual((parsed['g'], parsed['mechz']), (g, mechz), parsed)
        # The largest world payload the capture can write (six generators,
        # lost, every record, portal 4, chamber, discs, a five-digit cadence):
        # measured, and well under the 2048-byte slot budget.
        largest = self.format(build={'generators': list(NAMES), 'lost': True, 'mechz': [99999, 99999],
                                     'staffs': {'g': g_of(1, 6, PIECES, 1, (3, 3, 3, 3))}})
        self.assertEqual(largest['size'], MEASURED['largest'])
        self.assertLessEqual(largest['size'], 2048)

    def test_a_v1_save_parses_as_pristine_defaults(self):
        for generators, lost in (((), False), (NAMES, True), (('generator_mid_trench', 'generator_church'), False)):
            with self.subTest(held=len(generators)):
                parsed = self.format(node=payload_v1(generators, lost))['parsed']
                self.assertEqual(parsed, {'version': 1, 'generators': list(generators),
                                          'gen': mask_of(generators, NAMES), 'lost': lost, 'mechz': [0, 0],
                                          'g': [0] * 8, 'e': [[0] * 10 for _ in range(4)], 'r': [],
                                          'i': [0, 0, 0]})

    def test_v1_parser_still_refuses_its_broken_rules(self):
        good = payload_v1(['generator_start_bunker', 'generator_church'])
        cases = {'unknown name': (['data', 'generators'], ['generator_unknown'], 'generator name'),
                 'duplicate': (['data', 'generators'], ['generator_church', 'generator_church'], 'generator order'),
                 'wrong order': (['data', 'generators'], ['generator_church', 'generator_start_bunker'],
                                 'generator order'),
                 'fourth key': (['data', 'extra'], 1, 'data keys'),
                 'staffs value': (['data', 'staffs'], 'crafted', 'staffs'),
                 'lost type': (['data', 'lost'], 1, 'lost'),
                 'generator type': (['data', 'generators'], [1], 'generator type')}
        for label, (path, value, rule) in cases.items():
            with self.subTest(label):
                out = self.format(node=changed(good, path, value))
                self.assertIsNone(out['parsed'], out)
                self.assertTrue(out['error'].startswith('origins: invalid tomb.world ' + rule), out['error'])

    def test_v2_parser_refuses_every_broken_rule(self):
        good = payload(['generator_start_bunker', 'generator_church'], mechz=(12, 2),
                       g=g_of(1, 2, DOOR, 0, (1, 2, 3, 0)))
        e = ['data', 'staffs', 'e']
        g = ['data', 'staffs', 'g']
        cases = {
            'model': (['model'], 'highrise.world', 'model'),
            'version 3': (['version'], 3, 'version'),
            'envelope key': (['extra'], 1, 'envelope keys'),
            'fifth data key': (['data', 'extra'], 1, 'data keys'),
            'lost missing': (['data', 'lost'], KeyError, 'data keys'),
            'gen 64': (['data', 'gen'], 64, 'gen'),
            'gen negative': (['data', 'gen'], -1, 'gen'),
            'gen names': (['data', 'gen'], ['generator_church'], 'gen'),
            'lost type': (['data', 'lost'], 1, 'lost'),
            'mechz short': (['data', 'mechz'], [12], 'mechz'),
            'mechz negative': (['data', 'mechz'], [-1, 0], 'mechz'),
            'mechz null': (['data', 'mechz'], None, 'mechz'),
            'staffs v1': (['data', 'staffs'], 'pristine', 'staffs keys'),
            'staffs key': (['data', 'staffs', 'x'], 1, 'staffs keys'),
            'g short': (g, [0] * 7, 'staffs.g'),
            'g door 2': (g, [2, 2, 3, 0, 0, 0, 0, 0], 'staffs.g slot 0'),
            'g gramo 7': (g, [1, 7, 3, 0, 0, 0, 0, 0], 'staffs.g slot 1'),
            'g gramo transient': (g, [1, -1, 3, 0, 0, 0, 0, 0], 'staffs.g'),
            'g records 64': (g, [1, 2, 64, 0, 0, 0, 0, 0], 'staffs.g'),
            'g chamber 2': (g, [1, 2, 3, 2, 0, 0, 0, 0], 'staffs.g slot 3'),
            'g disc 4': (g, [1, 2, 3, 0, 0, 4, 0, 0], 'staffs.g slot 5'),
            'e rows': (e, [[0] * 10] * 3, 'staffs.e'),
            'e length': (e, [[0] * 11] + [[0] * 10] * 3, 'staffs.e length'),
            'e stage': (e, [[8] + [0] * 9] + [[0] * 10] * 3, 'staffs.e stage'),
            'r unrevealed': (['data', 'staffs', 'r'], [[0, 0, 1, 2, 3]], 'staffs.r unrevealed'),
            'i short': (['data', 'staffs', 'i'], [0, 0], 'staffs.i'),
            # The chamber slots against each other (g_consistent).
            'gramophone without its record': (g, [0, 1, 0, 0, 0, 0, 0, 0], 'staffs.g gramophone record'),
            'door without master': (g, [1, 2, 1, 0, 0, 0, 0, 0], 'staffs.g door records'),
            'at the door, door closed': (g, [0, 2, 3, 0, 0, 0, 0, 0], 'staffs.g gramophone door'),
            'portal without its record': (g, [0, 3, 1, 0, 0, 0, 0, 0], 'staffs.g portal record'),
            'discs turned, door closed': (g, [0, 0, 0, 0, 1, 0, 0, 0], 'staffs.g discs'),
        }
        self.assertIsNotNone(self.format(node=good)['parsed'])
        for label, (path, value, rule) in cases.items():
            with self.subTest(label):
                out = self.format(node=changed(good, path, value))
                self.assertIsNone(out['parsed'], out)
                self.assertTrue(out['error'].startswith('origins: invalid tomb.world ' + rule), out['error'])

    def test_each_portal_names_its_own_record(self):
        for n, piece in PORTAL_PIECE.items():
            with self.subTest(portal=n):
                ok = payload(g=g_of(0, 2 + n, ('vinyl_player', piece)))
                self.assertIsNotNone(self.format(node=ok)['parsed'], n)
                other = next(p for p in PORTAL_PIECE.values() if p != piece)
                out = self.format(node=payload(g=g_of(0, 2 + n, ('vinyl_player', other))))
                self.assertIsNone(out['parsed'])
                self.assertEqual(out['error'], 'origins: invalid tomb.world staffs.g portal record')


# Measured with the offline runner on the real builder (json::encode length):
# a v2 payload with pristine staffs is 223-225 bytes whatever the generators
# (v1 measured 225 with six names), the largest world payload 233.
MEASURED = {'gen_sizes': [223, 224, 225], 'largest': 233}


def _generator_test(name, held):
    def test(self):
        # Capture: the live map holds `name` only (held) or every generator
        # but `name` (off); the payload names exactly what is held.
        if held:
            live = [name]
        else:
            live = [n for n in NAMES if n != name]
        out = self.capture(held=live)
        self.check_captured(out, live)
        self.assertEqual(out['tomb']['held'], live)
        # Replay of that very payload on a fresh map.
        saved = saved_state(power=out['state']['power'])
        self.check_replayed(self.transaction(saved), live)
    test.__name__ = f'test_{name}_{"held" if held else "off"}_is_captured_and_replayed'
    return test


class TombGeneratorTests(TombCase):
    """One case per generator and per stable state (design §1.3)."""

    def test_none_and_six_held(self):
        for live in ([], list(NAMES)):
            with self.subTest(held=len(live)):
                out = self.capture(held=live)
                self.check_captured(out, live)
                self.check_replayed(self.transaction(saved_state(power=out['state']['power'])), live)

    def test_lost_generator_with_the_shutdown_tail_is_captured_off(self):
        # state 4 is the one-animation tail of a loss (:1902-1912).
        out = self.capture(held=['generator_church'], zones={'generator_mid_trench': {}},
                           fields={'state_generator_mid_trench': 4},
                           flags={'generator_lost_to_recapture_zombies': 1})
        self.check_captured(out, ['generator_church'], lost=True)
        self.check_replayed(self.transaction(saved_state(power=out['state']['power'])),
                            ['generator_church'], lost=True)

    def test_a_v1_save_replays_its_generators(self):
        # Compat: a v1 payload restores its generators and leaves the world
        # pristine (no record, door, disc or cadence write).
        out = self.transaction(saved_state(power=payload_v1(['generator_tank_trench', 'generator_church'], True)))
        self.check_replayed(out, ['generator_tank_trench', 'generator_church'], lost=True)
        self.assertEqual(out['tomb']['chamber']['takes'], [])
        self.assertEqual(out['tomb']['chamber']['moves'], [])


for _name in NAMES:
    for _held in (True, False):
        _test = _generator_test(_name, _held)
        setattr(TombGeneratorTests, _test.__name__, _test)


class TombRefusalTests(TombCase):
    """The named capture refusals (designs §3.2 and §12): each reachable, each
    naming itself, none a blanket ban on a stable map."""

    def test_r1_capture_in_progress(self):
        self.check_refused(self.capture(flags={'zone_capture_in_progress': 1}), 'tomb-capture-in-progress')
        for name in NAMES:
            with self.subTest(name):
                out = self.capture(zones={name: {'ent_flag': {'zone_contested': 1}}})
                self.check_refused(out, 'tomb-capture-in-progress')

    def test_r2_recapture_in_progress(self):
        cases = {'event flag': dict(flags={'recapture_event_in_progress': 1}),
                 'under attack': dict(flags={'generator_under_attack': 1}),
                 'attacked zone': dict(held=['generator_church'],
                                       zones={'generator_church': {'ent_flag': {'attacked_by_recapture_zombies': 1}}}),
                 'target zone': dict(held=['generator_church'],
                                     zones={'generator_church': {'ent_flag': {'current_recapture_target_zone': 1}}}),
                 'target defined': dict(held=['generator_church'], recapture_target='generator_church')}
        for name, cfg in cases.items():
            with self.subTest(name):
                self.check_refused(self.capture(**cfg), 'tomb-recapture-in-progress')

    def test_r3_generator_midstate(self):
        name = 'generator_nml_left'
        cases = {'held at 50': dict(held=[name], zones={name: {'n_current_progress': 50}}),
                 'held state 1': dict(held=[name], fields={'state_' + name: 1}),
                 'off at 100': dict(zones={name: {'n_current_progress': 100}}),
                 'off at 30': dict(zones={name: {'n_current_progress': 30}})}
        for state in (1, 2, 3, 5):
            cases[f'off state {state}'] = dict(fields={'state_' + name: state})
        for label, cfg in cases.items():
            with self.subTest(label):
                self.check_refused(self.capture(**cfg), 'tomb-generator-midstate:' + name)

    def test_r4_zones_unreadable(self):
        for registry in ('missing', 'five', 'extra', 'renamed', 'no_flags'):
            with self.subTest(registry):
                self.check_refused(self.capture(registry=registry), 'tomb-zones-unreadable')

    def test_r5_pap_in_use(self):
        self.check_refused(self.capture(held=list(NAMES), flags={'pack_machine_in_use': 1}), 'tomb-pap-in-use')

    def test_r6_mechz_alive(self):
        self.check_refused(self.capture(ai=[{'is_mechz': 0}, {'is_mechz': 1}]), 'tomb-mechz-alive')
        # A dead Panzer and plain zombies are not a refusal.
        self.check_captured(self.capture(ai=[{'is_mechz': 1, 'alive': 0}, {}]), [])

    def test_r7_mechz_pending(self):
        self.check_refused(self.capture(mechz_left_to_spawn=1), 'tomb-mechz-pending')

    def test_r8_staff_progress_names_its_element(self):
        for e in ELEMENTS:
            n = ELEMENTS.index(e) + 1
            cases = {'crafted': dict(craftables_crafted={'elemental_staff_' + e: 1}),
                     'picked': dict(num_staffpieces_picked_up={'elemental_staff_' + e: 1}),
                     'quest without record': dict(fields={f'quest_state{n}': 1}),
                     'gem quest': dict(fields={f'quest_state{n}': 2, f'piece_record_zm_vinyl_{e}': 1}),
                     'puzzle 1': dict(flags={PUZZLES[e] + '_puzzle_1_complete': 1}),
                     'puzzle 2': dict(flags={PUZZLES[e] + '_puzzle_2_complete': 1}),
                     'unlocked': dict(flags={f'staff_{e}_zm_upgrade_unlocked': 1}),
                     'owner': dict(fields={'staff_player1': n}),
                     'held': dict(player={'primaries': [f'staff_{e}_zm'], 'ammo': {f'staff_{e}_zm': [9, 90]}}),
                     'upgraded': dict(player={'primaries': [f'staff_{e}_upgraded_zm'],
                                              'ammo': {f'staff_{e}_upgraded_zm': [12, 120]}}),
                     'melee': dict(player={'held': ['knife_zm', f'staff_{e}_melee_zm']})}
            for part in ('gem', 'ustaff', 'mstaff', 'lstaff'):
                cases['piece ' + part] = dict(fields={f'piece_staff_zm_{part}_{e}': 1})
            for label, cfg in cases.items():
                with self.subTest(element=e, signal=label):
                    self.check_refused(self.capture(**cfg), 'tomb-staff-progress:' + e)

    def test_r8_a_taken_record_alone_is_not_staff_progress(self):
        # watch_part_pickup writes quest_state<n> = 1 with the element record
        # (O/zm_tomb_craftables.gsc:295-298): world state, captured.
        for piece in ('vinyl_fire', 'vinyl_air', 'vinyl_elec', 'vinyl_ice'):
            with self.subTest(piece):
                out = self.capture(records=['vinyl_player', piece])
                self.check_captured(out, [], g=g_of(0, 1, ('vinyl_player', piece)))
                self.assertEqual(sorted(out['tomb']['chamber']['quest']), [0, 0, 0, 1])

    def test_r8_staffs_unreadable_names_the_missing_dependency(self):
        cases = {'struct': 'struct:fire', 'pieces': 'pieces:air', 'spawn': 'spawn:water.2', 'ledger': 'ledger'}
        for knob, detail in cases.items():
            with self.subTest(knob):
                self.check_refused(self.capture(staffs_unreadable=knob), 'tomb-staffs-unreadable:' + detail)

    def test_chamber_transients_are_refused(self):
        # The stable chamber states are captured (TombWorldCaptureTests);
        # only the ones mid-sequence are refused (design §12).
        cases = {'door opening': (dict(records=DOOR, gramo='door_opening'), 'tomb-chamber-door-opening'),
                 'portal building': (dict(records=['vinyl_player', 'vinyl_air'], gramo='portal2_building'),
                                     'tomb-portal-building:2'),
                 'teleporting': (dict(teleporting=1), 'tomb-player-teleporting'),
                 'placement in transit': (dict(records=DOOR, gramo='transit'), 'tomb-gramophone-placement'),
                 'discs rotating': (dict(flags={'disc_rotation_active': 1}), 'tomb-disc-rotating')}
        for label, (cfg, refusal) in cases.items():
            with self.subTest(label):
                self.check_refused(self.capture(**cfg), refusal)

    def test_r10_ee_past_its_automatic_prefix(self):
        for cfg in (dict(ee_stage='step_3'), dict(ee_stage='step_8'), dict(ee_planted=1)):
            with self.subTest(**{k: str(v) for k, v in cfg.items()}):
                self.check_refused(self.capture(**cfg), 'tomb-ee-progress')

    def test_r10_the_automatic_prefix_is_captured(self):
        # R10 corrected: step_0..step_2 re-derive from the replayed flags, and
        # n_ee_step / ee_all_staffs_crafted are not a refusal on their own.
        for cfg in (dict(ee_stage='step_0'), dict(ee_stage='step_1', n_ee_step=1),
                    dict(ee_stage='step_2', n_ee_step=1), dict(flags={'ee_all_staffs_crafted': 1})):
            with self.subTest(**{k: str(v) for k, v in cfg.items()}):
                self.check_captured(self.capture(**cfg), [])

    def test_r11_save_predates_generators(self):
        for power in (generic('on'), generic('off'), generic('unknown'), {}):
            with self.subTest(power=power):
                out = self.transaction(saved_state(power=power))
                self.check_untouched(out, 'tomb-save-predates-generators')
                self.assertEqual(named(out, 'generic_power_on'), [])

    def test_a_clean_boundary_is_not_refused(self):
        # No refusal fires on a stable map: the rules are not a blanket ban.
        self.check_captured(self.capture(held=['generator_tank_trench', 'generator_church']),
                            ['generator_tank_trench', 'generator_church'])


class TombWorldCaptureTests(TombCase):
    """Design §4, §7: the stable chamber states and the Panzer cadence are
    captured into staffs.g and mechz (R9 is gone)."""

    def test_each_record_is_captured(self):
        for piece in PIECES:
            with self.subTest(piece):
                taken = [piece] if piece == 'vinyl_player' else ['vinyl_player', piece]
                # The player record is the gramophone itself, carried.
                self.check_captured(self.capture(records=taken), [], g=g_of(0, 1, taken))
        # An element record without the gramophone: no gramophone code.
        self.check_captured(self.capture(records=['vinyl_master']), [], g=g_of(0, 0, ['vinyl_master']))

    def test_gramophone_locations(self):
        cases = {'held, door closed': (dict(records=['vinyl_player'], gramo='held'), g_of(0, 1, ['vinyl_player'])),
                 'at the door': (dict(records=DOOR, gramo='door', discs=[2, 3, 0, 1]),
                                 g_of(1, 2, DOOR, 0, (2, 3, 0, 1))),
                 'held after the door': (dict(records=DOOR, gramo='door_held'), g_of(1, 1, DOOR, 0, (1, 2, 3, 0)))}
        for n, piece in PORTAL_PIECE.items():
            cases[f'portal {n}'] = (dict(records=['vinyl_player', piece], gramo=f'portal{n}'),
                                    g_of(0, 2 + n, ['vinyl_player', piece], 1))
        cases['portal 3 after the door'] = (dict(records=DOOR + ['vinyl_elec'], gramo='portal3', door_first=1,
                                                 discs=[3, 0, 1, 2]),
                                            g_of(1, 5, DOOR + ['vinyl_elec'], 1, (3, 0, 1, 2)))
        for label, (cfg, g) in cases.items():
            with self.subTest(label):
                self.check_captured(self.capture(**cfg), [], g=g)

    def test_the_player_record_bit_survives_a_placed_gramophone(self):
        # Placed, its clientfield is 0 (main_quest:285, :364) but it is taken.
        out = self.capture(records=DOOR, gramo='door')
        self.assertEqual(out['tomb']['chamber']['records']['piece_record_zm_player'], 0)
        self.assertEqual(out['state']['power']['data']['staffs']['g'][2], 3)

    def test_mechz_cadence_is_captured(self):
        self.check_captured(self.capture(mechz_next=12, mechz_count=2), [], mechz=(12, 2))
        # Not published yet (round < 8): 0/0.
        self.check_captured(self.capture(), [], mechz=(0, 0))


class TombWorldReplayTests(TombCase):
    """Design §4 steps 1-5 and §7: the world replay through stock channels,
    each case captured live, replayed on a fresh map and read back."""

    def test_records_are_taken_through_the_stock_pickup(self):
        for piece in PIECES[1:]:
            with self.subTest(piece):
                taken = ['vinyl_player', piece]
                out = self.capture_and_replay(g_of(0, 1, taken), records=taken)
                chamber = out['tomb']['chamber']
                self.assertEqual(chamber['takes'], taken)
                self.assertEqual(sorted(chamber['inventory']), sorted(taken))
                self.assertFalse(out['tomb']['flags']['chamber_entrance_opened'])

    def test_door_with_the_gramophone_left_there(self):
        out = self.capture_and_replay(g_of(1, 2, DOOR, 0, (2, 3, 0, 1)), records=DOOR, gramo='door',
                                      discs=[2, 3, 0, 1])
        tomb = out['tomb']
        self.assertEqual(tomb['flags']['chamber_entrance_opened'], 1)
        self.assertEqual(tomb['flags']['activate_zone_crypt'], 1)
        self.assertTrue(tomb['chamber']['door_model'])
        self.assertEqual(tomb['chamber']['lost'], [])
        self.assertEqual(tomb['chamber']['discs'], [2, 3, 0, 1])
        # Every disc turned by its own stock move, after the randomizer.
        self.assertEqual(tomb['chamber']['moves'], [[1, 2], [2, 3], [3, 0], [4, 1]])
        self.assertEqual(tomb['chamber']['racing'], [])
        self.assertEqual(tomb['flags']['disc_rotation_active'], 0)
        self.assertIn('door_opening', [c[0] for c in out['calls']])

    def test_discs_already_where_the_randomizer_put_them_are_not_turned(self):
        out = self.capture_and_replay(g_of(1, 2, DOOR, 0, (1, 2, 3, 0)), records=DOOR, gramo='door',
                                      replay=dict(disc_random=[1, 2, 0, 0]))
        self.assertEqual(out['tomb']['chamber']['moves'], [[3, 3]])
        self.assertEqual(out['tomb']['chamber']['discs'], [1, 2, 3, 0])

    def test_gramophone_carried_after_the_door(self):
        out = self.capture_and_replay(g_of(1, 1, DOOR, 0, (1, 2, 3, 0)), records=DOOR, gramo='door_held')
        chamber = out['tomb']['chamber']
        self.assertFalse(chamber['door_model'])
        self.assertFalse(chamber['door_entity'])
        self.assertFalse(chamber['door_trigger'])
        self.assertEqual(chamber['records']['piece_record_zm_player'], 1)
        self.assertEqual(chamber['lost'], [])

    def test_gramophone_on_each_portal(self):
        for n, piece in PORTAL_PIECE.items():
            with self.subTest(portal=n):
                taken = ['vinyl_player', piece]
                out = self.capture_and_replay(g_of(0, 2 + n, taken, 1), records=taken, gramo=f'portal{n}')
                tomb = out['tomb']
                self.assertEqual(tomb['chamber']['portal_model'], [n])
                self.assertEqual(tomb['flags']['activate_zone_chamber'], 1)
                self.assertEqual(tomb['flags']['gramophone_placed'], 1)
                self.assertEqual(tomb['chamber']['lost'], [])

    def test_portal_after_the_door_lifts_the_gramophone_off_the_door_first(self):
        taken = DOOR + ['vinyl_ice']
        out = self.capture_and_replay(g_of(1, 6, taken, 1, (3, 0, 1, 2)), records=taken, gramo='portal4',
                                      door_first=1, discs=[3, 0, 1, 2])
        tomb = out['tomb']
        self.assertEqual(tomb['chamber']['portal_model'], [4])
        self.assertFalse(tomb['chamber']['door_model'])
        self.assertEqual(tomb['chamber']['discs'], [3, 0, 1, 2])
        self.assertIn('door_gramophone_pickup', [c[0] for c in out['calls']])

    def test_chamber_zone_without_a_portal_is_set_directly(self):
        # Captured once the gramophone left portal 1: the zone flag stays (the
        # stock never clears it, main_quest:298-299).
        taken = ['vinyl_player', 'vinyl_fire']
        out = self.transaction(saved_state(power=payload(g=g_of(0, 1, taken, 1))))
        self.check_replayed(out, [])
        self.assertEqual(out['tomb']['flags']['activate_zone_chamber'], 1)
        self.assertIn(['flag_set', 'activate_zone_chamber'], out['calls'])

    def test_mechz_cadence_is_restored_over_the_stock_restart(self):
        out = self.capture_and_replay([0] * 8, mechz=(14, 3), mechz_next=14, mechz_count=3,
                                      replay=dict(mechz_next=8, mechz_count=1))
        self.assertEqual((out['tomb']['chamber']['mechz_next'], out['tomb']['chamber']['mechz_count']), (14, 3))
        # A tracker that publishes a moment later is still overwritten.
        out = self.transaction(saved_state(power=payload(mechz=(14, 3))), mechz_next=8, mechz_count=1,
                               mechz_delay=1.0)
        self.check_replayed(out, [])
        self.assertEqual(out['tomb']['chamber']['mechz_next'], 14)
        # One that never publishes (nml zone not open): nothing is written,
        # the gate is not held.
        out = self.transaction(saved_state(power=payload(mechz=(14, 3))))
        self.check_replayed(out, [])
        self.assertIsNone(out['tomb']['chamber']['mechz_next'])

    def test_record_respawn_is_named_while_a_record_is_untaken(self):
        # The stock re-rolls the six record spawns at load (craftables:17-35).
        for taken, named_ in ((['vinyl_player'], True), (list(PIECES), False)):
            with self.subTest(records=len(taken)):
                out = self.transaction(saved_state(power=payload(g=g_of(0, 1, taken))))
                self.check_replayed(out, [])
                self.assertEqual('tomb-record-respawn' in out['report']['unsupported'], named_)

    def test_a_missing_stock_pickup_is_terminal(self):
        out = self.transaction(saved_state(power=payload(g=g_of(0, 1, ['vinyl_player']))), take_absent=True)
        self.assertTrue(out['suspended'], out)
        self.assertEqual(out['exits'], ['exitlevel'])
        self.assertIn('origins: tomb-replay-readback:player_take_piece', out['trace'])

    def test_a_staff_in_the_loadout_is_refused_before_any_record_is_taken(self):
        saved = saved_state(power=payload(g=g_of(0, 1, ['vinyl_player'])))
        saved['weapons'][1] = {'id': 'staff_air_zm', 'clip': 9, 'reserve': 90, 'upgrade': 0}
        self.check_untouched(self.transaction(saved), 'tomb-staff-progress:air')


class TombReplayTests(TombCase):
    """T12, T13, T16 and the non-double guarantee (design §4.2-4.3)."""

    def test_replay_order_is_lost_generators_pap_machines_then_doors(self):
        out = self.transaction(saved_state(NAMES, lost=True))
        self.check_replayed(out, NAMES, lost=True)
        calls = out['calls']

        def first(pred):
            return next(i for i, c in enumerate(calls) if pred(c))

        def last(pred):
            return max(i for i, c in enumerate(calls) if pred(c))
        lost = first(lambda c: c == ['flag_set', 'generator_lost_to_recapture_zombies'])
        gen_first = first(lambda c: c[0] == 'tomb_set_player_controlled_area')
        gen_last = last(lambda c: c[0] == 'tomb_set_player_controlled_area')
        pap = first(lambda c: c[0] == 'tomb_pap_enable')
        door = first(lambda c: c[0] == 'notify' and c[1] == 'door')
        self.assertLess(lost, gen_first)
        self.assertLess(gen_last, pap)
        self.assertLess(pap, door)
        self.assertIn('doors', out['report']['restored'])

    def test_world_replay_runs_after_the_generators_and_before_the_doors(self):
        out = self.transaction(saved_state(power=payload(NAMES, g=g_of(0, 1, ['vinyl_player']))))
        self.check_replayed(out, NAMES)
        calls = out['calls']
        gen_last = max(i for i, c in enumerate(calls) if c[0] == 'tomb_set_player_controlled_area')
        take = next(i for i, c in enumerate(calls) if c[0] == 'take_piece')
        door = next(i for i, c in enumerate(calls) if c[0] == 'notify' and c[1] == 'door')
        self.assertLess(gen_last, take)
        self.assertLess(take, door)

    def test_lost_blocks_the_achievement_notify(self):
        for lost in (False, True):
            with self.subTest(lost=lost):
                out = self.transaction(saved_state(NAMES, lost=lost))
                self.check_replayed(out, NAMES, lost=lost)
                notified = [c for c in out['calls'] if c == ['level_notify', 'all_zones_captured_none_lost']]
                self.assertEqual(len(notified), 0 if lost else 1)

    def test_resume_doubles_neither_the_primitive_nor_a_door(self):
        out = self.transaction(saved_state(NAMES), publish=True)
        self.check_replayed(out, NAMES)
        self.assertEqual(named(out, 'generic_power_on'), [])
        for name in NAMES:
            self.assertEqual(out['calls'].count(['tomb_set_player_controlled_area', name]), 1, name)
        opened = [c[2] for c in out['calls'] if c[0] == 'notify' and c[1] == 'door']
        self.assertEqual(sorted(set(opened)), ['OnGasDoorGar'])
        # One opening per door entity of the saved id (the fixture has two
        # leaves under that id): never a second pass over the same door.
        self.assertEqual(len(opened), 2, out['calls'])
        # The next boundary captures exactly what was replayed.
        boundary = dict(out['steps'])['readback']
        self.assertEqual(boundary['power'], payload(NAMES))
        self.assertIn(SAVED_DOOR, boundary['doors'])
        self.assertEqual(boundary['doors'], out['after']['doors'])

    def test_a_replayed_world_is_captured_identically_at_the_next_boundary(self):
        for label, g in (('portal 4 after the door', g_of(1, 6, DOOR + ['vinyl_ice'], 1, (3, 0, 1, 2))),
                         ('at the door', g_of(1, 2, DOOR, 0, (2, 3, 0, 1)))):
            with self.subTest(label):
                power = payload(['generator_church'], mechz=(0, 0), g=g)
                out = self.transaction(saved_state(power=power), publish=True)
                self.check_replayed(out, ['generator_church'])
                self.assertEqual(dict(out['steps'])['readback']['power'], power)

    def test_a_locked_machine_after_replay_is_terminal(self):
        out = self.transaction(saved_state(['generator_mid_trench']), stuck_locked='generator_mid_trench')
        self.assertTrue(out['suspended'], out)
        self.assertEqual(out['exits'], ['exitlevel'])
        self.assertIn('irreversible phase entered; rollback forbidden', out['failure_error'])
        self.assertIn('origins: tomb-replay-readback:generator_mid_trench', out['trace'])

    def test_a_pap_that_never_wakes_is_terminal(self):
        out = self.transaction(saved_state(NAMES), pap_dead=True)
        self.assertTrue(out['suspended'], out)
        self.assertEqual(out['exits'], ['exitlevel'])
        self.assertIn('origins: tomb-replay-readback:pap', out['trace'])

    def test_zones_still_initialising_are_awaited(self):
        # The zone threads finish one network frame after the gate can open.
        self.check_replayed(self.transaction(saved_state(['generator_church']), init_delay=0.5),
                            ['generator_church'])

    def test_a_world_that_is_not_fresh_is_refused_before_mutation(self):
        cases = {'never initialised': (dict(init_delay=60), 'generator_start_bunker'),
                 'already held': (dict(held=['generator_nml_right']), 'generator_nml_right'),
                 'no stock transition': (dict(no_transition=True), 'set_player_controlled_area'),
                 'no registry': (dict(registry='five'), 'zones'),
                 'chamber already open': (dict(flags={'chamber_entrance_opened': 1}), 'chamber'),
                 'gramophone already placed': (dict(flags={'gramophone_placed': 1}), 'chamber')}
        for label, (cfg, detail) in cases.items():
            with self.subTest(label):
                out = self.transaction(saved_state(['generator_church']), **cfg)
                self.check_untouched(out, 'tomb-replay-world-not-fresh:' + detail)

    def test_residual_schedules_are_named(self):
        # (round, generators, mechz) -> the residuals the plan names.
        cases = ((10, NAMES[:4], (0, 0), {'tomb-recapture-schedule-reset', 'tomb-mechz-schedule-unread'}),
                 (10, NAMES[:3], (0, 0), {'tomb-mechz-schedule-unread'}),
                 (10, NAMES[:4], (12, 2), {'tomb-recapture-schedule-reset'}),
                 (8, NAMES[:4], (0, 0), {'tomb-mechz-schedule-unread'}),
                 (7, NAMES[:4], (0, 0), set()))
        for round_, generators, mechz, expected in cases:
            with self.subTest(round=round_, held=len(generators), mechz=mechz):
                out = self.transaction(saved_state(generators, round=round_,
                                                   power=payload(generators, mechz=mechz)))
                self.check_replayed(out, generators)
                named_ = {k for k in out['report']['unsupported'] if '-schedule-' in k}
                self.assertEqual(named_, expected)
                planned = set(out['plan']['report']['unsupported'])
                self.assertTrue(expected <= planned, 'named before the first mutation')

    def test_any_location_of_the_classic_mode_selects_the_extension(self):
        for location in ('tomb', 'default'):
            with self.subTest(location=location):
                saved = saved_state(['generator_church'], launch=dict(LAUNCH, location=location))
                out = self.run_gsc(op='transaction', world=tomb_world(), state=saved,
                                   keys=dict(KEYS, sq_intent='resume'),
                                   launch_dvars=dict(DVARS, ui_zm_mapstartlocation=location))
                self.assertEqual(out['extension_key'], 'zm_tomb/zclassic/*')
                self.check_replayed(out, ['generator_church'])


class TombDefectTests(TombCase):
    """Design §7: the two defects of the generic path on Origins (T14, T15)."""

    def test_a_saved_generic_switch_on_never_reaches_the_stock_primitive(self):
        # T14, the planner itself: the tomb adapter's restore_power keeps the
        # generic switch capability off, whatever the envelope says.
        out = self.run_gsc(op='tomb_power_plan', world=tomb_world(), power=generic('on'),
                           keys=dict(KEYS), launch_dvars=dict(DVARS))
        result = out['result']
        self.assertEqual(result['extension_id'], 'tomb')
        self.assertEqual(result['restore_power'], 1)
        self.assertEqual(result['generic_power'], 0)
        self.assertEqual(named(out, 'generic_power_on'), [])
        # And the whole resume: refused by R11 before any mutation.
        out = self.transaction(saved_state(power=generic('on')))
        self.check_untouched(out, 'tomb-save-predates-generators')
        self.assertEqual(named(out, 'generic_power_on'), [])

    def test_a_saved_staff_is_refused_not_given_back_as_a_weapon(self):
        for e in ELEMENTS:
            for weapon in (f'staff_{e}_zm', f'staff_{e}_upgraded_zm'):
                with self.subTest(weapon=weapon):
                    saved = saved_state(['generator_church'])
                    saved['weapons'][1] = {'id': weapon, 'clip': 9, 'reserve': 90, 'upgrade': 0}
                    out = self.transaction(saved)
                    self.check_untouched(out, 'tomb-staff-progress:' + e)
                    self.assertNotIn(['giveweapon', weapon], out['calls'])
        saved = saved_state(['generator_church'], melee='staff_air_melee_zm')
        self.check_untouched(self.transaction(saved), 'tomb-staff-progress:air')

    def test_the_raw_weapon_route_is_what_the_refusal_replaces(self):
        # Control: the same save on a map without the extension (generic core)
        # hands the staff back with giveweapon. That is defect 2; the Origins
        # refusal above is what closes it.
        saved = saved_state(power=generic('off'), map='zm_custom_test',
                            launch={'asset': 'zm_custom_test', 'mode': 'zclassic', 'location': 'default'})
        saved['weapons'][1] = {'id': 'staff_fire_zm', 'clip': 9, 'reserve': 90, 'upgrade': 0}
        world = dict(tomb_world(), map='zm_custom_test')
        world['primary_ids'] = ['ak74u_zm', 'm1911_zm', 'staff_fire_zm']
        out = self.run_gsc(op='transaction', world=world, state=saved,
                           keys={'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_custom_test'},
                           launch_dvars={'ui_gametype': 'zclassic', 'ui_zm_mapstartlocation': 'default'})
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertIn(['giveweapon', 'staff_fire_zm'], out['calls'])

    def test_no_qualified_tomb_reference_outside_a_tomb_file(self):
        # T15: a qualified maps\mp\zm_tomb_* reference rejects the whole file on
        # every other map. None exists at all; the stock lookups are string
        # paths, and only the tomb files carry them.
        for path in sorted((ROOT / 'mod').glob('*.gsc')):
            source = code(path.name)
            with self.subTest(path.name):
                self.assertNotRegex(source, r'maps\\mp\\zm_tomb')
                if not path.name.startswith('_savequit_tomb'):
                    self.assertNotIn('maps/mp/zm_tomb', source)
        self.assertIn('getfunction("maps/mp/zm_tomb_capture_zones", "set_player_controlled_area")', code(POWER))
        self.assertIn('stock_fn("maps/mp/zm_tomb_quest_crypt", "chamber_disc_move_to_position")', code(WORLD))

    def test_chamber_structs_are_read_as_structs(self):
        # The door position and the stargates are script structs (getstruct /
        # getstructarray, main_quest:189, :333): getent would return undefined
        # on the device and refuse every resume.
        source = code(ADAPTER)
        self.assertIn('getstruct("chamber_entrance_position", "targetname")', source)
        self.assertIn('getstructarray("stargate_gramophone_pos", "targetname")', source)
        self.assertNotIn('getent("chamber_entrance_position"', source)
        self.assertNotIn('getentarray("stargate_gramophone_pos"', source)

    def test_registry_routes_zm_tomb_to_the_extension(self):
        source = code('_savequit_registry.gsc')
        self.assertEqual(re.findall(r'entry\(rows, "tomb", "([^"]+)", "([^"]+)", "([^"]+)",', source),
                         [('zm_tomb', 'zclassic', '*')])

    def test_the_world_module_is_fused_into_sq_maps(self):
        self.assertIn(WORLD, (ROOT / 'mod/bundles.json').read_text())


# --- mutants: break one guard line, its own test must turn red --------------

def _r(label):
    return lambda self: self.check_refused(self.capture(**self.R_CASES[label]), self.R_LABELS[label])


class TombMutationTests(TombCase):
    """One mutant per guard. Each removes or inverts exactly one guard line
    and runs the case that guard exists for; the case must then fail: either
    the refusal no longer matches, or the capture dies in the threads that
    read what the guard no longer protects (the device's script error)."""

    R_CASES = {
        'r1_flag': dict(flags={'zone_capture_in_progress': 1}),
        'r1_zone': dict(zones={'generator_church': {'ent_flag': {'zone_contested': 1}}}),
        'r2_flags': dict(flags={'recapture_event_in_progress': 1}),
        'r2_target': dict(held=['generator_church'], recapture_target='generator_church'),
        'r2_zone': dict(held=['generator_church'],
                        zones={'generator_church': {'ent_flag': {'attacked_by_recapture_zombies': 1}}}),
        'r3_held': dict(held=['generator_church'], zones={'generator_church': {'n_current_progress': 50}}),
        'r3_off': dict(fields={'state_generator_church': 3}),
        'r4': dict(registry='extra'),
        'r4_name': dict(registry='renamed'),
        'r5': dict(flags={'pack_machine_in_use': 1}),
        'r6': dict(ai=[{'is_mechz': 1}]),
        'r7': dict(mechz_left_to_spawn=1),
        'r8_crafted': dict(craftables_crafted={'elemental_staff_fire': 1}),
        'r8_piece': dict(fields={'piece_staff_zm_gem_air': 1}),
        'r8_picked': dict(num_staffpieces_picked_up={'elemental_staff_water': 1}),
        'r8_quest': dict(fields={'quest_state3': 1}),
        'r8_puzzle': dict(flags={'ice_puzzle_1_complete': 1}),
        'r8_unlock': dict(flags={'staff_fire_zm_upgrade_unlocked': 1}),
        'r8_weapon': dict(player={'primaries': ['staff_air_zm'], 'ammo': {'staff_air_zm': [9, 90]}}),
        'r8_owner': dict(fields={'staff_player1': 2}),
        # The world transients that replaced R9 (design §12).
        'r9_door_opening': dict(records=DOOR, gramo='door_opening'),
        'r9_portal_building': dict(records=['vinyl_player', 'vinyl_fire'], gramo='portal1_building'),
        'r9_teleporting': dict(teleporting=1),
        'r9_transit': dict(records=DOOR, gramo='transit'),
        'r9_discs': dict(flags={'disc_rotation_active': 1}),
        # R10 as corrected: the stage name and the planted staffs.
        'r10_stage': dict(ee_stage='step_3'),
        'r10_planted': dict(ee_planted=1),
    }
    R_LABELS = {
        'r1_flag': 'tomb-capture-in-progress', 'r1_zone': 'tomb-capture-in-progress',
        'r2_flags': 'tomb-recapture-in-progress', 'r2_target': 'tomb-recapture-in-progress',
        'r2_zone': 'tomb-recapture-in-progress',
        'r3_held': 'tomb-generator-midstate:generator_church', 'r3_off': 'tomb-generator-midstate:generator_church',
        'r4': 'tomb-zones-unreadable', 'r4_name': 'tomb-zones-unreadable', 'r5': 'tomb-pap-in-use', 'r6': 'tomb-mechz-alive',
        'r7': 'tomb-mechz-pending',
        'r8_crafted': 'tomb-staff-progress:fire', 'r8_piece': 'tomb-staff-progress:air',
        'r8_picked': 'tomb-staff-progress:water', 'r8_quest': 'tomb-staff-progress:lightning',
        'r8_puzzle': 'tomb-staff-progress:water', 'r8_unlock': 'tomb-staff-progress:fire',
        'r8_weapon': 'tomb-staff-progress:air', 'r8_owner': 'tomb-staff-progress:air',
        'r9_door_opening': 'tomb-chamber-door-opening', 'r9_portal_building': 'tomb-portal-building:1',
        'r9_teleporting': 'tomb-player-teleporting', 'r9_transit': 'tomb-gramophone-placement',
        'r9_discs': 'tomb-disc-rotating',
        'r10_stage': 'tomb-ee-progress', 'r10_planted': 'tomb-ee-progress',
    }
    # guard -> (file, exact fragment, replacement)
    MUTANTS = {
        'r1_flag': (ADAPTER, '    if (flag_on("zone_capture_in_progress")) return "tomb-capture-in-progress";\n', ''),
        'r1_zone': (ADAPTER, '        if (ent_on(zone(names[i]), "zone_contested")) return "tomb-capture-in-progress";\n',
                    '        if (0) return "tomb-capture-in-progress";\n'),
        'r2_flags': (ADAPTER, '    if (flag_on("recapture_event_in_progress") || flag_on("generator_under_attack")) return "tomb-recapture-in-progress";\n', ''),
        'r2_target': (ADAPTER, '    if (isdefined(level.zone_capture.recapture_target)) return "tomb-recapture-in-progress";\n', ''),
        'r2_zone': (ADAPTER, '        if (ent_on(z, "attacked_by_recapture_zombies") || ent_on(z, "current_recapture_target_zone"))\n            return "tomb-recapture-in-progress";',
                    '        if (0)\n            return "tomb-recapture-in-progress";'),
        'r3_held': (ADAPTER, '            if (!isdefined(progress) || progress != 100 || state != 2) return "tomb-generator-midstate:" + names[i];',
                    '            if (0) return "tomb-generator-midstate:" + names[i];'),
        'r3_off': (ADAPTER, '        else if (!isdefined(progress) || progress != 0 || (state != 0 && state != 4))',
                   '        else if (0)'),
        'r4': (ADAPTER, '    if (zones_error().size) return "tomb-zones-unreadable";\n', ''),
        'r4_name': (ADAPTER, '        if (scripts\\zm\\_savequit_tomb_format::index_of(keys[i]) < 0) return "name";\n',
                    '        if (0) return "name";\n'),
        'r5': (ADAPTER, '    if (flag_on("pack_machine_in_use")) return "tomb-pap-in-use";\n', ''),
        'r6': (ADAPTER, 'if (isdefined(ai[i].is_mechz) && ai[i].is_mechz && isalive(ai[i])) return "tomb-mechz-alive";',
               'if (0) return "tomb-mechz-alive";'),
        'r7': (ADAPTER, '    if (isdefined(level.mechz_left_to_spawn) && level.mechz_left_to_spawn > 0) return "tomb-mechz-pending";\n', ''),
        'r8_crafted': (ADAPTER, '        if (isdefined(level.craftables_crafted[craftable]) && level.craftables_crafted[craftable]) return e[i];',
                       '        if (0) return e[i];'),
        'r8_piece': (ADAPTER, '            if (field("piece_staff_zm_" + parts[j] + "_" + e[i]) != 0) return e[i];',
                     '            if (0) return e[i];'),
        'r8_picked': (ADAPTER, '        if (isdefined(level.num_staffpieces_picked_up[craftable]) && level.num_staffpieces_picked_up[craftable] > 0) return e[i];',
                      '        if (0) return e[i];'),
        'r8_quest': (ADAPTER, '        if (quest > 1 || (quest == 1 && field("piece_record_zm_vinyl_" + e[i]) == 0)) return e[i];\n', ''),
        'r8_puzzle': (ADAPTER, '        if (flag_on(p[i] + "_puzzle_1_complete") || flag_on(p[i] + "_puzzle_2_complete")) return e[i];\n', ''),
        'r8_unlock': (ADAPTER, '        if (flag_on("staff_" + e[i] + "_zm_upgrade_unlocked")) return e[i];\n', ''),
        'r8_weapon': (ADAPTER, '            if (element.size) return element;\n        }\n    }\n    // Owner clientfield',
                      '        }\n    }\n    // Owner clientfield'),
        'r8_owner': (ADAPTER, '    if (owner != 0)\n', '    if (0)\n'),
        'r9_door_opening': (ADAPTER, '    if (door_opening()) return "tomb-chamber-door-opening";\n', ''),
        'r9_portal_building': (ADAPTER, '    if (n) return "tomb-portal-building:" + n;\n', ''),
        'r9_teleporting': (ADAPTER, '    if (player_teleporting(player)) return "tomb-player-teleporting";\n', ''),
        'r9_transit': (ADAPTER, '    if (gramophone_code() < 0) return "tomb-gramophone-placement";\n', ''),
        'r9_discs': (ADAPTER, '    if (flag_on("disc_rotation_active")) return "tomb-disc-rotating";\n', ''),
        'r10_stage': (ADAPTER, '    if (stage == "step_0" || stage == "step_1" || stage == "step_2") return 0;\n    return 1;\n',
                      '    return 0;\n'),
        'r10_planted': (ADAPTER, '    if (isdefined(level.n_ee_robot_staffs_planted) && level.n_ee_robot_staffs_planted > 0) return 1;\n', ''),
    }

    def test_each_capture_refusal_guard_bites(self):
        self.assertEqual(sorted(self.MUTANTS), sorted(self.R_CASES))
        for guard, (file, old, new) in sorted(self.MUTANTS.items()):
            with self.subTest(guard=guard):
                # Green on the real source...
                _r(guard)(self)
                # ...red once the guard line is broken. A red is either a
                # mismatching refusal or the runner dying: no mutant is
                # allowed to survive. The dead runner names its own reason,
                # so a crash the guard did not cause cannot pass silently.
                out = self.mutated(file, old, new, lambda: self.capture(**self.R_CASES[guard]))
                if out.get('crashed'):
                    self.assertIn("reading 'ent_flag'", out['crashed'])
                    continue
                with self.assertRaises(AssertionError):
                    self.check_refused(out, self.R_LABELS[guard])
                # That guard alone stood between the case and a written
                # payload: no other rule catches it in its place.
                self.assertIsNotNone(out['state'], (guard, out['error']))
                self.assertEqual(out['error'], '')

    def test_the_removed_r9_refused_every_stable_chamber_state(self):
        # The v1 R9 guard put back: the stable states it refused are exactly
        # the ones v2 captures and replays (why it was removed).
        old = '    if (door_opening()) return "tomb-chamber-door-opening";\n'
        r9 = ('    records = record_fields();\n'
              '    for (i = 0; i < records.size; i++)\n'
              '        if (field(records[i]) != 0) return "tomb-gramophone-progress";\n'
              '    if (flag_on("gramophone_placed") || flag_on("chamber_entrance_opened")) return "tomb-gramophone-progress";\n')
        for cfg in (dict(records=['vinyl_player']), dict(records=DOOR, gramo='door')):
            with self.subTest(**{k: str(v) for k, v in cfg.items()}):
                self.assertIsNotNone(self.capture(**cfg)['state'])
                out = self.mutated(ADAPTER, old, r9 + old, lambda: self.capture(**cfg))
                self.check_refused(out, 'tomb-gramophone-progress')

    def test_r11_guard_bites(self):
        old = '    if (!scripts\\zm\\_savequit_tomb_format::is_world(power))\n        return scripts\\zm\\_savequit_restore::restore_fail("origins: tomb-save-predates-generators");\n'
        out = self.mutated(ADAPTER, old, '', lambda: self.transaction(saved_state(power=generic('on'))))
        with self.assertRaises(AssertionError):
            self.check_untouched(out, 'tomb-save-predates-generators')

    def test_restore_power_declaration_guard_bites(self):
        # Defect 1: without the declaration the core plans the generic switch.
        old = '    a.restore_power = scripts\\zm\\_savequit_tomb_power::restore_power;\n'
        out = self.mutated(ADAPTER, old, '', lambda: self.run_gsc(
            op='tomb_power_plan', world=tomb_world(), power=generic('on'),
            keys=dict(KEYS), launch_dvars=dict(DVARS)))
        self.assertEqual(out['result']['generic_power'], 1)
        self.assertEqual(len(named(out, 'generic_power_on')), 1)

    def test_saved_staff_guard_bites(self):
        # Defect 2: without the restore-side R8 the staff is given back raw.
        old = '    element = saved_staff(plan);\n    if (element.size)\n'
        saved = saved_state(['generator_church'])
        saved['weapons'][1] = {'id': 'staff_fire_zm', 'clip': 9, 'reserve': 90, 'upgrade': 0}
        out = self.mutated(ADAPTER, old, '    element = saved_staff(plan);\n    if (0)\n',
                           lambda: self.transaction(saved))
        self.assertIn(['giveweapon', 'staff_fire_zm'], out['calls'])
        with self.assertRaises(AssertionError):
            self.check_untouched(out, 'tomb-staff-progress:fire')

    def test_lost_first_guard_bites(self):
        # Applying `lost` after the generators lets the PaP grant the
        # achievement a run had lost (T13).
        old = '    if (world.lost)\n    {\n        common_scripts\\utility::flag_set("generator_lost_to_recapture_zombies");\n    }\n'
        new_loop = ('    for (i = 0; i < world.generators.size; i++)\n'
                    '        replay_generator(world.generators[i], transition);\n')
        source = (ROOT / 'mod' / POWER).read_text()
        self.assertEqual(source.count(old + new_loop), 1)
        out = self.mutated(POWER, old + new_loop, new_loop + '    wait 0.1;\n' + old,
                           lambda: self.transaction(saved_state(NAMES, lost=True)))
        self.assertIn(['level_notify', 'all_zones_captured_none_lost'], out['calls'])

    def test_fresh_world_guard_bites(self):
        old = '    miss = fresh_error();\n    if (miss.size)\n'
        out = self.mutated(ADAPTER, old, '    miss = fresh_error();\n    if (0)\n',
                           lambda: self.transaction(saved_state(['generator_church']),
                                                    held=['generator_nml_right']))
        with self.assertRaises(AssertionError):
            self.check_untouched(out, 'tomb-replay-world-not-fresh:generator_nml_right')

    def test_fresh_wait_guard_bites(self):
        # Without the bounded wait, zones one frame from ready refuse a resume.
        out = self.mutated(ADAPTER, '    wait_fresh();\n', '',
                           lambda: self.transaction(saved_state(['generator_church']), init_delay=0.5))
        with self.assertRaises(AssertionError):
            self.check_replayed(out, ['generator_church'])
        self.assertIn('tomb-replay-world-not-fresh:generator_start_bunker', out['failure_error'])

    def test_machine_readback_guard_bites(self):
        old = '    miss = machines_error(world.generators);\n    if (miss.size)\n'
        out = self.mutated(POWER, old, '    miss = machines_error(world.generators);\n    if (0)\n',
                           lambda: self.transaction(saved_state(['generator_mid_trench']),
                                                    stuck_locked='generator_mid_trench'))
        self.assertEqual(out['exits'], [])
        self.assertNotIn('origins: tomb-replay-readback:generator_mid_trench', out['trace'])

    def test_pap_readback_guard_bites(self):
        old = '    if (world.generators.size == 6 && !wait_pap())\n'
        out = self.mutated(POWER, old, '    if (0)\n',
                           lambda: self.transaction(saved_state(NAMES), pap_dead=True))
        self.assertEqual(out['exits'], [])
        self.assertNotIn('origins: tomb-replay-readback:pap', out['trace'])

    def test_no_double_guard_bites(self):
        # A second pass over the saved generators (a replay reachable twice)
        # shows two transitions per generator.
        old = '    for (i = 0; i < world.generators.size; i++)\n        replay_generator(world.generators[i], transition);\n'
        out = self.mutated(POWER, old, old + old, lambda: self.transaction(saved_state(['generator_church'])))
        self.assertEqual(out['calls'].count(['tomb_set_player_controlled_area', 'generator_church']), 2)
        with self.assertRaises(AssertionError):
            self.check_replayed(out, ['generator_church'])

    # --- world replay guards ------------------------------------------------

    def test_world_replay_hook_bites(self):
        # Without the call from the generator replay nothing of the world is
        # replayed: the next boundary would write a pristine world.
        old = '    if (!scripts\\zm\\_savequit_tomb_world::apply_world_state(world, player)) return 0;\n'
        out = self.mutated(POWER, old, '', lambda: self.transaction(
            saved_state(power=payload(g=g_of(0, 1, ['vinyl_player'])))))
        self.assertEqual(out['tomb']['chamber']['takes'], [])

    def test_door_pickup_wait_bites(self):
        # A use sent before the door entity is gone is lost (the thread is in
        # its 16 s sequence): the carried gramophone never comes back.
        old = '        if (!isdefined(scripts\\zm\\_savequit_tomb::chamber_door()) && isdefined(t) && !isdefined(t.realorigin)) break;\n'
        saved = saved_state(power=payload(g=g_of(1, 1, DOOR, 0, (1, 2, 3, 0))))
        self.check_replayed(self.transaction(saved), [])
        out = self.mutated(WORLD, old, '        break;\n', lambda: self.transaction(saved))
        self.assertTrue(out['suspended'], out)
        self.assertIn('origins: tomb-replay-readback:gramophone held', out['trace'])
        self.assertTrue(out['tomb']['chamber']['lost'])

    def test_disc_rotation_wait_bites(self):
        # Turning the discs while the randomizer runs: its draw lands last and
        # the saved positions are lost.
        old = '        if (!on("disc_rotation_active")) break;\n'
        saved = saved_state(power=payload(g=g_of(1, 2, DOOR, 0, (2, 3, 0, 1))))
        self.assertEqual(self.transaction(saved)['tomb']['chamber']['racing'], [])
        out = self.mutated(WORLD, old, '        break;\n', lambda: self.transaction(saved))
        self.assertEqual(out['tomb']['chamber']['racing'], [1, 2, 4])

    def test_world_readback_guard_bites(self):
        # A disc that did not turn is caught by the readback (terminal).
        saved = saved_state(power=payload(g=g_of(1, 2, DOOR, 0, (2, 3, 0, 1))))
        out = self.mutated(WORLD, '        crypt[i].position = want;\n', '', lambda: self.transaction(saved))
        self.assertTrue(out['suspended'], out)
        self.assertIn('origins: tomb-replay-readback:disc 0', out['trace'])

    def test_mechz_restore_bites(self):
        saved = saved_state(power=payload(mechz=(14, 3)))
        out = self.mutated(WORLD, '    mechz_restore(world);\n', '',
                           lambda: self.transaction(saved, mechz_next=8, mechz_count=1))
        self.assertEqual(out['tomb']['chamber']['mechz_next'], 8)

    def test_player_record_bit_guard_bites(self):
        # Without the placed-gramophone rule, a gramophone at the door saves
        # the player record as untaken: a payload the parser then refuses.
        old = '    if (i == 0 && gramophone_code() != 0) return 1;\n'
        out = self.mutated(ADAPTER, old, '', lambda: self.capture(records=DOOR, gramo='door'))
        self.assertEqual(out['state']['power']['data']['staffs']['g'][2], 2)
