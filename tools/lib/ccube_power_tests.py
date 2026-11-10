"""zm_ccube_u_waw power: the per-map extension `ccube.power/1` and the generic readback.

Design authority (read in place): research/power-replay-generic.md, card
t_d4da7f85, Q3 and Q4. These tests execute the real GSC registry, adapter,
planner and replay through the offline runner, on a fixture of the map's power
build (tools/lib/gsc_offline.js, ccubeWorld). Entity names and the state each
map step leaves come from the decompiled map; coordinates are fixture values.
They are not device acceptance: the build replayed on screen, the lever and
the Iron Man arm trigger usable in game remain to be checked by a real run.

Every refusal has its own case, and CcubeRefusalMutationTests removes each
refusal from the mod source (SQ_OFFLINE_MUTATION) and shows that the same case
then stops naming it: a refusal no test notices is not tested. The classifier
has one guard per line and one isolated case per guard (CcubePowerTests.PARTIAL,
exactly one field away from fresh or complete), so removing any single guard
turns its own case into a replay, a silent fresh, or another name.
"""
import json
import os
from pathlib import Path
import subprocess

from gsc_testkit import GSCRunner, restore_state, restore_world

ROOT = Path(__file__).resolve().parents[2]
ASSET = 'zm_ccube_u_waw'
CCUBE = {'asset': ASSET, 'mode': 'zclassic', 'location': 'default'}
CUSTOM = {'asset': 'zm_custom_test', 'mode': 'zclassic', 'location': 'default'}
PARTS = ('panel', 'handle', 'wire')
# Fixture lever (ccubeWorld CCUBE_LEVER) and its 9-unit pull (power_ready 53).
LEVER_UP = [205, 246, 40]
LEVER_PULLED = [205, 246, 31]
POWER_GSC = '_savequit_ccube_power.gsc'


def payload(**data):
    """ccube.power v1; default: the fully built and pulled end state."""
    value = {'counter': 3, 'parts': {p: 'placed' for p in PARTS}, 'switch': 'pulled',
             'lever': list(LEVER_PULLED), 'cage': 0, 'arm': 'open',
             'electricity_on': 1, 'power_on': 1}
    value.update(data)
    return {'model': 'ccube.power', 'version': 1, 'data': value}


FRESH = payload(counter=0, parts={p: 'floor' for p in PARTS}, switch='locked',
                lever=list(LEVER_UP), cage=1, arm='locked', electricity_on=0, power_on=0)
COMPLETE = payload()


def generic(state):
    return {'model': 'generic.switch', 'version': 1, 'data': {'state': state}}


def saved_state(power, launch=CCUBE):
    saved = restore_state(map=launch['asset'], launch=launch, doors=[], debris=[],
                          power=power, craftables={}, wonder_quest={},
                          buildables={'tables': [], 'carried': []}, deployed={'items': []})
    saved['weapons'][0]['upgrade'] = 0
    return saved


def ccube_world(map=ASSET, **cfg):
    value = restore_world()
    value['map'] = map
    value['primary_ids'] = ['ak74u_zm', 'm1911_zm']
    value['level']['zombie_equipment_list'] = {'riotshield_zm': 1}
    value['player']['held'] = ['knife_zm']
    value['doors'] = []
    value['debris'] = []
    value['ccube'] = cfg
    return value


def complete_world(**cfg):
    spec = dict(parts={p: 'placed' for p in PARTS}, switch='pulled', arm='open')
    spec.update(cfg)
    return ccube_world(**spec)


def custom_world(**extra):
    """An unregistered map with a plain power_on flag and no build."""
    value = ccube_world(map=CUSTOM['asset'])
    value.pop('ccube')
    value['level']['flag'] = {'power_on': 0}
    value.update(extra)
    return value


def calls_named(out, name):
    return [c for c in out['calls'] if c[0] == name]


class CcubeCase(GSCRunner):
    def transaction(self, saved, world, launch=None, **extra):
        launch = launch or saved['launch']
        request = dict(op='transaction', world=world, state=saved,
                       keys={'sq_ready': '1', 'sq_intent': 'resume', 'mapname': world['map']},
                       launch_dvars={'ui_gametype': launch['mode'],
                                     'ui_zm_mapstartlocation': launch['location']})
        request.update(extra)
        return self.run_gsc(**request)

    def capture(self, world, launch=CCUBE):
        return self.run_gsc(op='capture', world=world, keys={'sq_ready': '1'},
                            launch_dvars={'ui_gametype': launch['mode'],
                                          'ui_zm_mapstartlocation': launch['location']})

    def fresh_summary(self):
        """The ccube world a fresh load leaves, read through the same runner."""
        out = self.transaction(saved_state(FRESH), ccube_world())
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        return out['ccube']

    def assert_build_untouched(self, out):
        self.assertEqual(out['ccube'], self.fresh_summary(), out)
        self.assertNotIn(['flag_set', 'electricity_on'], out['calls'])
        for name in ('ccube_delete', 'ccube_show', 'ccube_enable_trigger'):
            self.assertEqual(calls_named(out, name), [], out)

    def assert_replayed(self, out):
        world = out['ccube']
        for part in PARTS:
            for gone in ('_pick', '_pick_trig', '_build_trig'):
                self.assertEqual(world['entities'][part + gone], 'deleted', part + gone)
            self.assertFalse(world['entities'][part + '_build']['hidden'], part)
        self.assertEqual(world['entities']['turn_power_on'], 'deleted')
        self.assertEqual(world['entities']['handle_build']['origin'], LEVER_PULLED)
        self.assertEqual(world['cages'], 0)
        arm = world['entities']['pick_arm_r_trig']
        self.assertEqual(arm['disabled'], 0)
        self.assertEqual(arm['origin'], [-37, -295, 60])
        self.assertFalse(arm['hidden'])
        self.assertEqual((world['counter'], world['electricity_on'], world['power_on']), (3, 1, 1))


class CcubePowerTests(CcubeCase):
    # --- registry and capture -------------------------------------------------

    def test_measured_tuple_selects_the_power_only_extension(self):
        out = self.transaction(saved_state(FRESH), ccube_world())
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual((out['extension_selected'], out['extension_id']), (1, 'ccube'), out)
        self.assertEqual(out['extension_key'], 'zm_ccube_u_waw/zclassic/default')
        unsupported = out['report']['unsupported']
        self.assertNotIn('map-extension-absent:' + ASSET, unsupported)
        # Only power is owned: the rest of the map stays named. Position is the
        # core's whatever its contract (world-unproven on main, a probe verdict
        # with the position lane), so only its being named is asserted here.
        for key in ('map-private-state-unobserved:' + ASSET, 'character'):
            self.assertIn(key, unsupported)
        self.assertTrue([k for k in unsupported if k.startswith('position-')], unsupported)
        self.assertTrue(out['core_only'])

    def test_capture_writes_the_observed_build(self):
        cases = [
            (ccube_world(), FRESH),
            (complete_world(), COMPLETE),
            (ccube_world(parts={'panel': 'placed', 'handle': 'carried'}),
             payload(counter=1, parts={'panel': 'placed', 'handle': 'carried', 'wire': 'floor'},
                     switch='locked', lever=LEVER_UP, cage=1, arm='locked',
                     electricity_on=0, power_on=0)),
            (ccube_world(parts={p: 'placed' for p in PARTS}, switch='ready'),
             payload(switch='ready', lever=LEVER_UP, cage=1, arm='locked',
                     electricity_on=0, power_on=0)),
            (complete_world(arm='taken'), payload(arm='taken')),
        ]
        for world, expected in cases:
            with self.subTest(expected=expected['data']):
                out = self.capture(world)
                self.assertEqual(out['result']['power'], expected, out)

    def test_capture_falls_back_to_the_generic_switch_when_the_build_is_unobservable(self):
        for cfg in (dict(no_power_build=True), dict(missing=['handle_build'])):
            with self.subTest(cfg=cfg):
                out = self.capture(complete_world(**cfg))
                self.assertEqual(out['result']['power'], generic('on'), out)

    def test_the_payload_roundtrips_through_the_storage_contract(self):
        from savequit_contract import serialize, deserialize
        for power in (FRESH, COMPLETE, payload(arm='taken')):
            saved = saved_state(power)
            self.assertEqual(deserialize(serialize(saved)), saved)

    # --- the supported replay -------------------------------------------------

    def test_complete_capture_is_replayed_as_the_end_state(self):
        out = self.transaction(saved_state(COMPLETE), ccube_world())
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertFalse(out['exits'], out)
        self.assert_replayed(out)
        # The map's own flag, once; its bridge then sets power_on natively.
        self.assertEqual(out['calls'].count(['flag_set', 'electricity_on']), 1, out)
        self.assertIn(['ccube_bridge', 'power_on'], out['calls'])
        self.assertEqual(calls_named(out, 'generic_power_on'), [])
        self.assertIn('power', out['report']['restored'])
        self.assertEqual(out['plan']['replay_power'], 1)
        for key in out['report']['unsupported']:
            self.assertFalse(key.startswith('ccube-') or key.startswith('power-'), key)
        self.assertIn('ccube: power replayed', out['trace'])

    def test_captured_then_replayed_then_captured_again_is_stable(self):
        # The capture of a finished build is what the replay rebuilds: a resume
        # of a resumed game saves the same end state at the next boundary.
        captured = self.capture(complete_world())['result']['power']
        out = self.transaction(saved_state(captured), ccube_world(), publish=True)
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assert_replayed(out)
        readback = dict(out['steps'])['readback']
        self.assertEqual(readback['power'], COMPLETE, out['steps'])

    def test_late_listeners_are_awaited_before_the_replay(self):
        # lets_build runs after all_players_connected: the bounded wait parks
        # the replay until every build_part prologue has run.
        out = self.transaction(saved_state(COMPLETE), ccube_world(listener_at=1.0))
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assert_replayed(out)
        self.assertIn('power', out['report']['restored'])

    def test_fresh_build_is_left_alone(self):
        out = self.transaction(saved_state(FRESH), ccube_world())
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(calls_named(out, 'generic_power_on'), [])
        for name in ('ccube_delete', 'ccube_show', 'ccube_enable_trigger', 'flag_set'):
            self.assertEqual(calls_named(out, name), [], out)
        for key in out['report']['unsupported']:
            self.assertFalse(key.startswith('ccube-') or key.startswith('power-'), key)
        self.assertNotIn('power', out['report']['restored'])

    # --- refusals: one case each ----------------------------------------------

    # label -> (payload, the classify() guard that must name it). The cases
    # marked "one field" differ from FRESH or COMPLETE by that field only, so
    # the guard is the only thing standing between them and a fresh (silent)
    # or complete (replayed) classification.
    PARTIAL = {
        'one part placed': (payload(counter=1, parts={'panel': 'placed', 'handle': 'floor', 'wire': 'floor'},
                                    switch='locked', lever=LEVER_UP, cage=1, arm='locked',
                                    electricity_on=0, power_on=0), 'counter'),
        'built, lever not pulled': (payload(switch='ready', lever=LEVER_UP, cage=1, arm='locked',
                                            electricity_on=0, power_on=0), 'counter'),
        # Fresh branch, one field each.
        'counter 2, nothing placed': (dict(FRESH, data=dict(FRESH['data'], counter=2)), 'counter'),
        'part carried': (dict(FRESH, data=dict(FRESH['data'], parts=dict(FRESH['data']['parts'], panel='carried'))),
                         'parts'),
        'nothing built, switch ready': (dict(FRESH, data=dict(FRESH['data'], switch='ready')), 'switch'),
        'nothing built, cage gone': (dict(FRESH, data=dict(FRESH['data'], cage=0)), 'cage'),
        'nothing built, arm open': (dict(FRESH, data=dict(FRESH['data'], arm='open')), 'arm'),
        'template switch': (dict(FRESH, data=dict(FRESH['data'], electricity_on=1, power_on=1)), 'flags'),
        'electricity_on alone': (dict(FRESH, data=dict(FRESH['data'], electricity_on=1)), 'flags'),
        'power_on alone': (dict(FRESH, data=dict(FRESH['data'], power_on=1)), 'flags'),
        # Pulled branch, one field each, then the review's wire-on-the-floor mix.
        'pulled, counter 2': (payload(counter=2), 'counter'),
        'pulled, wire carried': (payload(parts={'panel': 'placed', 'handle': 'placed', 'wire': 'carried'}),
                                 'parts'),
        'pulled with a cage left': (payload(cage=1), 'cage'),
        'pulled, both flags off': (payload(electricity_on=0, power_on=0), 'flags'),
        'pulled, electricity_on off': (payload(electricity_on=0), 'flags'),
        'pulled, power_on off': (payload(power_on=0), 'flags'),
        'pulled with the arm locked': (payload(arm='locked'), 'arm'),
        'pulled, wire on the floor (counter 2)': (payload(counter=2, parts={'panel': 'placed', 'handle': 'placed',
                                                                            'wire': 'floor'}), 'counter'),
    }

    def assert_partial_refused(self, out, guard):
        """Named during planning (so the pre-apply warning carries it), by its
        own guard and only that one, with nothing of the build touched."""
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        name = 'ccube-power-partial:' + guard
        for report in (out['plan']['report'], out['report']):
            named = [k for k in report['unsupported'] if k.startswith('ccube-')]
            self.assertEqual(named, [name], out)
        self.assert_build_untouched(out)
        self.assertEqual(calls_named(out, 'generic_power_on'), [])
        self.assertNotIn('power', out['report']['restored'])
        self.assertTrue([t for t in out['trace'] if t.startswith('ccube: power partial (' + guard + '): ')], out)

    def test_partial_build_is_refused_by_name_before_any_mutation(self):
        for label, (power, guard) in self.PARTIAL.items():
            with self.subTest(label=label):
                self.assert_partial_refused(self.transaction(saved_state(power), ccube_world()), guard)

    def test_every_classifier_guard_has_an_isolated_case(self):
        # Exactly one field away from FRESH (switch not pulled) or COMPLETE.
        guards = set()
        for label, (power, guard) in self.PARTIAL.items():
            base = COMPLETE if power['data']['switch'] == 'pulled' else FRESH
            diff = [k for k in base['data'] if power['data'][k] != base['data'][k]]
            if len(diff) == 1 or set(diff) == {'electricity_on', 'power_on'}:
                guards.add((base is COMPLETE, guard))
        expected = {(True, g) for g in ('counter', 'parts', 'cage', 'flags', 'arm')}
        expected |= {(False, g) for g in ('counter', 'parts', 'switch', 'cage', 'arm', 'flags')}
        self.assertEqual(guards, expected)

    def test_taken_iron_man_arm_is_refused_by_name(self):
        out = self.transaction(saved_state(payload(arm='taken')), ccube_world())
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertIn('ccube-ironman-unobserved', out['plan']['report']['unsupported'], out)
        self.assertFalse([k for k in out['report']['unsupported'] if k.startswith('ccube-power-partial')], out)
        self.assert_build_untouched(out)
        self.assertEqual(calls_named(out, 'generic_power_on'), [])
        self.assertIn('ccube: power ironman: ' + 'counter 3, parts placed/placed/placed, switch pulled, cage 0, '
                      'arm taken, electricity_on 1, power_on 1', out['trace'])

    NOT_READY = {
        'listeners': dict(listener_at=None),
        'lever': dict(lever=[205, 246, 0]),
        'part panel': dict(missing=['panel_pick']),
        'switch': dict(switch='ready'),
    }

    def test_preflight_refusal_keeps_the_build_and_the_generic_flag(self):
        for reason, cfg in self.NOT_READY.items():
            with self.subTest(reason=reason):
                out = self.transaction(saved_state(COMPLETE), ccube_world(**cfg))
                self.assertEqual(out['steps'][0], ['map_start', 1], out)
                unsupported = out['report']['unsupported']
                self.assertIn('ccube-power-not-ready:' + reason, unsupported, out)
                # Nothing of the build was touched...
                for name in ('ccube_delete', 'ccube_show', 'ccube_enable_trigger'):
                    self.assertEqual(calls_named(out, name), [], out)
                self.assertNotIn(['flag_set', 'electricity_on'], out['calls'])
                # ...and the saved ON keeps today's functional flag.
                self.assertEqual(calls_named(out, 'generic_power_on'), [['generic_power_on']])
                self.assertIn('power-generic-flag:' + ASSET, unsupported)
                self.assertIn('power-visual-not-replayed:' + ASSET, unsupported)
                self.assertNotIn('power', out['report']['restored'])

    def test_preflight_refuses_a_live_power_already_on(self):
        out = self.transaction(saved_state(COMPLETE), ccube_world(electricity_on=1, power_on=1))
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertIn('ccube-power-not-ready:power-on', out['report']['unsupported'], out)
        self.assertEqual(calls_named(out, 'ccube_delete'), [])
        # Already on: the generic switch has nothing to do either.
        self.assertEqual(calls_named(out, 'generic_power_on'), [])

    def test_readback_failure_is_named_not_a_silent_success(self):
        # The map bridge never turns power_on: the replayed geometry stays,
        # the report names the field that did not read back.
        out = self.transaction(saved_state(COMPLETE), ccube_world(bridge=False))
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertIn('ccube-power-readback-failed:power_on', out['report']['unsupported'], out)
        self.assertNotIn('power', out['report']['restored'])
        self.assertTrue([t for t in out['trace'] if t.startswith('ccube: power readback failed')])

    def test_malformed_payload_is_refused_before_mutation(self):
        broken = {
            'version': dict(COMPLETE, version=2),
            'part panel': payload(parts={'panel': 'gone', 'handle': 'placed', 'wire': 'placed'}),
            'counter': payload(counter=4),
            'lever': payload(lever=[1, 2]),
            'data keys': {'model': 'ccube.power', 'version': 1, 'data': {'counter': 3}},
        }
        for rule, power in broken.items():
            with self.subTest(rule=rule):
                out = self.transaction(saved_state(power), ccube_world())
                self.assertEqual(out['steps'][0], ['map_start', 0], out)
                self.assertIn('ccube: invalid ccube.power ' + rule, out['error'])
                self.assertEqual(out['calls'], [])
                self.assertEqual(out['initial'], out['after'])
                self.assertFalse(out['exits'])

    # --- what stays exactly as before -----------------------------------------

    def test_a_pre_extension_save_still_uses_the_generic_switch(self):
        # The 2026-11-10 device save carries generic.switch on this map.
        out = self.transaction(saved_state(generic('on')), ccube_world())
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(calls_named(out, 'generic_power_on'), [['generic_power_on']])
        unsupported = out['report']['unsupported']
        self.assertIn('power-generic-flag:' + ASSET, unsupported)
        self.assertIn('power-visual-not-replayed:' + ASSET, unsupported)
        self.assertFalse([k for k in unsupported if k.startswith('ccube-')], unsupported)
        for name in ('ccube_delete', 'ccube_show', 'ccube_enable_trigger'):
            self.assertEqual(calls_named(out, name), [], out)

    def test_a_map_without_the_extension_is_unchanged(self):
        # The same world and the same ccube.power payload on an unregistered
        # tuple: the core alone, the payload named, nothing mutated.
        saved = saved_state(COMPLETE, launch=CUSTOM)
        out = self.transaction(saved, ccube_world(map=CUSTOM['asset']))
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertIsNone(out['extension_selected'])
        unsupported = out['report']['unsupported']
        self.assertIn('map-extension-absent:' + CUSTOM['asset'], unsupported)
        self.assertIn('power-unrecognized:ccube.power', unsupported)
        self.assertFalse([k for k in unsupported if k.startswith('ccube-')], unsupported)
        self.assertEqual(calls_named(out, 'generic_power_on'), [])
        for name in ('ccube_delete', 'ccube_show', 'ccube_enable_trigger', 'flag_set'):
            self.assertEqual(calls_named(out, name), [], out)
        # And its capture stays the generic switch: no ccube observation.
        captured = self.capture(complete_world(map=CUSTOM['asset']), launch=CUSTOM)
        self.assertEqual(captured['result']['power'], generic('on'), captured)

    def test_without_the_registry_row_this_map_is_core_only(self):
        out = self.transaction(saved_state(generic('on')), ccube_world(), registry_absent=True)
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertIsNone(out['extension_selected'])
        self.assertIn('map-extension-absent:' + ASSET, out['report']['unsupported'])
        self.assertEqual(calls_named(out, 'generic_power_on'), [['generic_power_on']])
        self.assertEqual(calls_named(out, 'ccube_delete'), [])


class GenericPowerReadbackTests(CcubeCase):
    def test_flag_read_back_on_keeps_the_generic_marker(self):
        out = self.transaction(saved_state(generic('on'), launch=CUSTOM), custom_world())
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        unsupported = out['report']['unsupported']
        self.assertIn('power-generic-flag:' + CUSTOM['asset'], unsupported)
        self.assertNotIn('power-flag-readback-failed:' + CUSTOM['asset'], unsupported)
        self.assertEqual(out['live_power_on'], 1)

    def test_flag_read_back_off_is_named(self):
        out = self.transaction(saved_state(generic('on'), launch=CUSTOM),
                               custom_world(power_call_inert=True))
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        unsupported = out['report']['unsupported']
        self.assertIn('power-flag-readback-failed:' + CUSTOM['asset'], unsupported, out)
        self.assertNotIn('power-generic-flag:' + CUSTOM['asset'], unsupported)
        self.assertIn('power-visual-not-replayed:' + CUSTOM['asset'], unsupported)
        self.assertEqual(out['live_power_on'], 0)


class CcubeRefusalMutationTests(CcubeCase):
    """Remove each refusal from the mod source: its own case must stop naming it.

    Each mutation replaces exactly one fragment of one mod file before the
    runner translates it (SQ_OFFLINE_MUTATION); the fragment is checked to
    occur once, so a drifted source fails here instead of passing vacuously.
    """
    POWER = POWER_GSC
    # classify(): each guard removed alone. Value: (fragment, replacement,
    # its PARTIAL case, what the mutant does with it). "replayed": the case
    # is classified complete and the build is rebuilt; "silent": classified
    # fresh, nothing named; "misnamed": still refused, by another guard.
    CLASSIFY_GUARDS = {
        'pulled-counter': ('        if (o.counter != 3) return "counter";\n', '',
                           'pulled, counter 2', 'replayed'),
        'pulled-parts': ('        if (!all_parts(o, "placed")) return "parts";\n', '',
                         'pulled, wire carried', 'replayed'),
        'pulled-cage': ('        if (o.cage != 0) return "cage";\n', '', 'pulled with a cage left', 'replayed'),
        'pulled-flags': ('        if (!o.electricity_on || !o.power_on) return "flags";\n', '',
                         'pulled, both flags off', 'replayed'),
        'pulled-electricity_on': ('if (!o.electricity_on || !o.power_on)', 'if (!o.power_on)',
                                  'pulled, electricity_on off', 'replayed'),
        'pulled-power_on': ('if (!o.electricity_on || !o.power_on)', 'if (!o.electricity_on)',
                            'pulled, power_on off', 'replayed'),
        'pulled-arm': ('        return "arm";\n    }\n', '    }\n', 'pulled with the arm locked', 'misnamed'),
        'counter': ('    if (o.counter != 0) return "counter";\n', '', 'counter 2, nothing placed', 'silent'),
        'parts': ('    if (!all_parts(o, "floor")) return "parts";\n', '', 'part carried', 'silent'),
        'switch': ('    if (o.switch_state != "locked") return "switch";\n', '',
                   'nothing built, switch ready', 'silent'),
        'cage': ('    if (o.cage == 0) return "cage";\n', '', 'nothing built, cage gone', 'silent'),
        'arm': ('    if (o.arm != "locked") return "arm";\n', '', 'nothing built, arm open', 'silent'),
        'flags': ('    if (o.electricity_on || o.power_on) return "flags";\n', '', 'template switch', 'silent'),
        'electricity_on': ('    if (o.electricity_on || o.power_on)', '    if (o.power_on)',
                           'electricity_on alone', 'silent'),
        'power_on': ('    if (o.electricity_on || o.power_on)', '    if (o.electricity_on)',
                     'power_on alone', 'silent'),
    }
    MUTATIONS = {
        'partial': (POWER, '    if (kind == "complete")\n',
                    '    if (kind != "fresh" && kind != "ironman")\n'),
        'ironman': (POWER, '    if (kind == "complete")\n',
                    '    if (kind == "complete" || kind == "ironman")\n'),
        'listeners': (POWER, '    if (!listeners_ready()) return "listeners";\n', ''),
        'lever': (POWER, ' || distancesquared(lever.origin, o.lever) > 256', ''),
        'part': (POWER, '            return "part " + names[i];\n', '            continue;\n'),
        'switch': (POWER, '"ready") != "locked") return "switch";\n', '"ready") == "never") return "switch";\n'),
        'power-on': (POWER, '    if (level.flag["electricity_on"] || level.flag["power_on"]) return "power-on";\n', ''),
        'readback': (POWER, '    miss = readback(o);\n', '    miss = "";\n'),
        'malformed': ('_savequit_ccube_format.gsc', ' || revision.value != "1") return bad("version");',
                      ' || revision.value == "never") return bad("version");'),
        'generic-readback': ('_savequit_power.gsc', '    if (level.flag["power_on"])\n        scripts',
                             '    if (1)\n        scripts'),
    }
    MUTATIONS.update({'classify-' + k: (POWER_GSC, v[0], v[1]) for k, v in CLASSIFY_GUARDS.items()})

    @classmethod
    def setUpClass(cls):
        cls.node = None

    @classmethod
    def tearDownClass(cls):
        pass

    def mutated(self, key, request):
        file, old, new = self.MUTATIONS[key]
        self.assertEqual((ROOT / 'mod' / file).read_text().count(old), 1, 'mutation fragment drifted: ' + key)
        env = dict(os.environ, SQ_OFFLINE_MUTATION=json.dumps({'file': file, 'old': old, 'new': new}))
        self.node = subprocess.Popen(['node', str(ROOT / 'tools/lib/gsc_offline.js')],
                                     stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True, env=env)
        try:
            return request()
        finally:
            self.node.stdin.close()
            self.node.wait(timeout=10)
            self.node.stdout.close()
            self.node = None

    def test_without_the_partial_refusal_a_partial_build_is_mutated(self):
        power, _ = CcubePowerTests.PARTIAL['built, lever not pulled']
        out = self.mutated('partial', lambda: self.transaction(saved_state(power), ccube_world()))
        self.assertFalse([k for k in out['report']['unsupported'] if k.startswith('ccube-power-partial')], out)
        self.assertTrue(calls_named(out, 'ccube_delete'), 'the partial save reached the world')

    def test_without_each_classifier_guard_its_own_case_changes(self):
        for key, (_, _, label, effect) in self.CLASSIFY_GUARDS.items():
            with self.subTest(guard=key):
                power, guard = CcubePowerTests.PARTIAL[label]
                out = self.mutated('classify-' + key, lambda: self.transaction(saved_state(power), ccube_world()))
                self.assertEqual(out['steps'][0], ['map_start', 1], out)
                unsupported = out['report']['unsupported']
                self.assertNotIn('ccube-power-partial:' + guard, unsupported, out)
                named = [k for k in unsupported if k.startswith('ccube-')]
                if effect == 'replayed':
                    self.assertEqual(named, [], out)
                    self.assertIn(['flag_set', 'electricity_on'], out['calls'])
                    self.assertTrue(calls_named(out, 'ccube_delete'), out)
                elif effect == 'silent':
                    self.assertEqual(named, [], out)
                    self.assertEqual(calls_named(out, 'ccube_delete'), [], out)
                else:
                    self.assertEqual(len(named), 1, out)
                    self.assertTrue(named[0].startswith('ccube-power-partial:'), out)

    def test_without_the_ironman_refusal_the_taken_arm_is_replayed(self):
        out = self.mutated('ironman', lambda: self.transaction(
            saved_state(payload(arm='taken')), ccube_world()))
        self.assertNotIn('ccube-ironman-unobserved', out['report']['unsupported'], out)
        self.assertIn(['ccube_enable_trigger', 'pick_arm_r_trig'], out['calls'])

    def test_without_each_preflight_refusal_the_build_is_mutated(self):
        for key, reason in (('listeners', 'listeners'), ('lever', 'lever'),
                            ('part', 'part panel'), ('switch', 'switch')):
            with self.subTest(reason=reason):
                cfg = CcubePowerTests.NOT_READY[reason]
                out = self.mutated(key, lambda: self.transaction(saved_state(COMPLETE), ccube_world(**cfg)))
                self.assertNotIn('ccube-power-not-ready:' + reason, out['report']['unsupported'], out)
                self.assertIn(['flag_set', 'electricity_on'], out['calls'])

    def test_without_the_power_on_refusal_the_build_is_mutated(self):
        out = self.mutated('power-on', lambda: self.transaction(
            saved_state(COMPLETE), ccube_world(electricity_on=1, power_on=1)))
        self.assertNotIn('ccube-power-not-ready:power-on', out['report']['unsupported'], out)
        self.assertTrue(calls_named(out, 'ccube_delete'))

    def test_without_the_readback_a_failed_bridge_reads_as_restored(self):
        out = self.mutated('readback', lambda: self.transaction(
            saved_state(COMPLETE), ccube_world(bridge=False)))
        self.assertFalse([k for k in out['report']['unsupported']
                          if k.startswith('ccube-power-readback-failed')], out)
        self.assertIn('power', out['report']['restored'])

    def test_without_the_format_rule_a_foreign_revision_is_replayed(self):
        power = dict(COMPLETE, version=2)
        out = self.mutated('malformed', lambda: self.transaction(saved_state(power), ccube_world()))
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertNotIn('ccube: invalid ccube.power version', out['error'] or '', out)
        self.assertIn(['flag_set', 'electricity_on'], out['calls'])

    def test_without_the_generic_readback_an_inert_flag_reads_as_on(self):
        world = custom_world(power_call_inert=True)
        out = self.mutated('generic-readback', lambda: self.transaction(
            saved_state(generic('on'), launch=CUSTOM), world))
        self.assertNotIn('power-flag-readback-failed:' + CUSTOM['asset'], out['report']['unsupported'], out)
        self.assertIn('power-generic-flag:' + CUSTOM['asset'], out['report']['unsupported'])
