"""Schema v8 `emulated_perks`: B2W capture and replay, named refusals, DLC5 checks.

Design and evidence: research/emulated-perks.md (card t_3a5b4b1d). Every GSC
assertion runs the real mod sources through the offline oracle
(tools/lib/gsc_offline.js, b2wWorld): the map's waw_perk_emulated, waw_setperk
and purchase-tail bodies are mocked as read in the decompiled conversions.
They are not device acceptance (research §5 lists the device experiments).

Refusals (research §3.1, card t_893f691d):
  R1 emulated-perk-drift:<id>                     map no longer emulates the id
  R2 emulated-perks-no-b2w-marker                 saved ids, no B1 marker live
  R3 emulated-perk-vending-unresolved:<fn>:<id>   a purchase-tail step unresolved
  R4 emulated-perk-not-carried:<id>               capture: table the row cannot carry
Omission: emulated-perks-unknown (a v6/v7 save resumed on a B2W map).

EmulatedPerksMutationTests removes each guard from the mod source
(SQ_OFFLINE_MUTATION) and shows that its own case then changes.
"""
import copy
import json
import os
from pathlib import Path
import subprocess
import tempfile

from savequit_contract import (REPLAYABLE, ROWS, SCHEMA, V7_ROWS, V7_SCHEMA, V8_ROWS, V8_SCHEMA, V9_SCHEMA, VERSION, Store,
                               deserialize, dump, serialize)
from gsc_testkit import GSCRunner, restore_state, restore_world, state, tokens

ROOT = Path(__file__).resolve().parents[2]
FIXTURE = ROOT / 'tools/lib/fixtures/save-v7-ccube-u-device-2026-11-10.json'
# Fingerprint of the v7 registry as it shipped, read from the device save of
# 2026-11-10 (FIXTURE): a v8 change that touches any v7 row orphans every v7 save.
FROZEN_V7_SCHEMA = 'cba161470b9f5e6c264c92624d352eb0ff72cceaa346e9c89628f0a541e82646'

# THE CHEESE CUBE (zm_ccube_waw): Dr Dagger and Double-Dew are sold by
# zombie_vending_black_ops (mapents :1064-1082) and kept in the script table.
CCUBE_WAW = {'asset': 'zm_ccube_waw', 'mode': 'zclassic', 'location': 'default'}
# Cheese Cube Unlimited (zm_ccube_u_waw): Who's Who from a zombie_vending
# (mapents :813-817); the `ccube` power extension owns this tuple.
CCUBE_U = {'asset': 'zm_ccube_u_waw', 'mode': 'zclassic', 'location': 'default'}
MOON = {'asset': 'zm_moon', 'mode': 'zclassic', 'location': 'default'}
BLACK_OPS = {'zombie_vending': ['specialty_armorvest'],
             'zombie_vending_black_ops': ['specialty_leadfoot', 'specialty_boost', 'specialty_longersprint']}
DAGGER, DEW, SHADES = 'specialty_leadfoot', 'specialty_boost', 'specialty_shades'
EMULATED = '_savequit_emulated_perks.gsc'
ALL_EMULATED = (DAGGER, DEW, SHADES)


def b2w_world(launch=CCUBE_WAW, **b2w):
    value = restore_world()
    value['map'] = launch['asset']
    value['primary_ids'] = ['ak74u_zm', 'm1911_zm']
    value['level']['zombie_equipment_list'] = {'riotshield_zm': 1}
    value['player']['held'] = ['knife_zm']
    value['doors'] = []
    value['debris'] = []
    spec = {'vending': copy.deepcopy(BLACK_OPS)}
    spec.update(b2w)
    value['b2w'] = spec
    return value


def ccube_u_world(**b2w):
    """The ccube extension's map: its power fixture plus the B2W perk layer."""
    b2w.setdefault('vending', {'zombie_vending': [SHADES, 'specialty_armorvest']})
    value = b2w_world(CCUBE_U, **b2w)
    value['ccube'] = {}
    return value


def saved(emulated, launch=CCUBE_WAW, **changes):
    value = restore_state(map=launch['asset'], launch=launch, doors=[], debris=[],
                          power={}, craftables={}, wonder_quest={},
                          buildables={'tables': [], 'carried': []}, deployed={'items': []},
                          emulated_perks=emulated)
    value['weapons'][0]['upgrade'] = 0
    value.update(changes)
    return value


def calls_named(out, *names):
    return [c for c in out['calls'] if c[0] in names]


def tail(out):
    """The purchase-tail calls the replay made, in order."""
    return [c for c in out['calls'] if c[0] in ('waw_setperk', 'perk_hud_create', 'perk_think')]


def unsupported(out):
    """The restore report, or the planning one when the restore failed."""
    report = out.get('report') or out['plan']['report']
    return report['unsupported']


def emulated_names(out):
    return [k for k in unsupported(out) if k.startswith('emulated-')]


class B2WCase(GSCRunner):
    def transaction(self, value, world, **extra):
        launch = value['launch']
        request = dict(op='transaction', world=world, state=value,
                       keys={'sq_ready': '1', 'sq_intent': 'resume', 'mapname': world['map']},
                       launch_dvars={'ui_gametype': launch['mode'],
                                     'ui_zm_mapstartlocation': launch['location']})
        request.update(extra)
        return self.run_gsc(**request)

    def capture(self, world, launch=CCUBE_WAW, op='capture'):
        return self.run_gsc(op=op, world=world, keys={'sq_ready': '1'},
                            launch_dvars={'ui_gametype': launch['mode'],
                                          'ui_zm_mapstartlocation': launch['location']})

    def assert_resumed(self, out):
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertFalse(out['exits'], out)
        self.assertEqual(out['failure_error'], '', out)

    def assert_nothing_replayed(self, out, table=()):
        self.assertEqual(tail(out), [], out)
        self.assertEqual(calls_named(out, 'unknown_perk'), [], out)
        self.assertEqual([c for c in calls_named(out, 'give_perk', 'setperk') if c[1] in ALL_EMULATED], [], out)
        self.assertEqual(sorted(out['b2w']['table']), sorted(table), out)
        self.assertNotIn('emulated-perks', out['report']['restored'])

    def assert_refused(self, out, name, table=()):
        """Named during planning, by this refusal only, with nothing replayed."""
        self.assert_resumed(out)
        for report in (out['plan']['report'], out['report']):
            self.assertEqual([k for k in report['unsupported'] if k.startswith('emulated-')], [name], out)
        self.assertEqual(out['plan']['emulated'], [], out)
        self.assert_nothing_replayed(out, table)


# --- contract ----------------------------------------------------------------

class EmulatedPerksCodecTests(GSCRunner):
    def test_v8_adds_one_optional_ids_row_last(self):
        # v9 (research/prison.md §A.8) appends `afterlife`, v10 `pacing`.
        self.assertEqual(VERSION, 10)
        self.assertEqual(V8_ROWS[-1][0], 'emulated_perks')
        self.assertEqual((V8_ROWS[-1][2], V8_ROWS[-1][3]), ('optional_ids', 'null'))
        self.assertEqual(V8_ROWS[:-1], V7_ROWS)
        self.assertEqual(REPLAYABLE, (6, 7, 8, 9, 10))

    def test_v7_fingerprint_is_frozen_in_both_implementations(self):
        self.assertEqual(V7_SCHEMA, FROZEN_V7_SCHEMA)
        self.assertEqual(self.run_gsc(op='fingerprint', revision=7)['result'], FROZEN_V7_SCHEMA)
        self.assertEqual(self.run_gsc(op='fingerprint', revision=8)['result'], V8_SCHEMA)
        self.assertEqual(self.run_gsc(op='fingerprint', revision=9)['result'], V9_SCHEMA)
        self.assertEqual(self.run_gsc(op='fingerprint', revision=10)['result'], SCHEMA)
        self.assertNotEqual(SCHEMA, FROZEN_V7_SCHEMA)

    def test_null_empty_and_ids_roundtrip_in_both_codecs(self):
        for emulated in (None, [], [SHADES], [DAGGER, DEW]):
            with self.subTest(emulated=emulated):
                value = state(emulated_perks=emulated)
                payload = serialize(value).decode()
                self.assertEqual(deserialize(payload), value)
                self.assertEqual(self.run_gsc(op='codec', state=value)['result'], payload)
                self.assertEqual(self.run_gsc(op='deserialize', payload=payload)['result'], value)

    def test_invalid_rows_are_refused_by_both_codecs(self):
        for emulated in ([DEW, DEW], [''], [1], {}, 'specialty_boost', [None], ['x' * 129], [True]):
            with self.subTest(emulated=emulated):
                with self.assertRaises(ValueError):
                    serialize(state(emulated_perks=emulated))
                self.assertIsNone(self.run_gsc(op='codec', state=state(emulated_perks=emulated))['result'])


class EmulatedPerksV7CompatibilityTests(GSCRunner):
    """The real v7 device save of 2026-11-10 (Cheese Cube Unlimited) still reads."""

    def setUp(self):
        self.fixture = json.loads(FIXTURE.read_text())

    def test_the_device_payload_decodes_with_an_unknown_row(self):
        expected = dict((k, v) for k, v in json.loads(self.fixture['payload'])['fields'])
        expected['emulated_perks'] = None
        expected['afterlife'] = None  # v9 row, unknown on a v7 save
        expected['pacing'] = None  # v10 row, unknown on a v7 save
        self.assertEqual(deserialize(self.fixture['payload']), expected)
        self.assertEqual(self.run_gsc(op='deserialize', payload=self.fixture['payload'])['result'], expected)

    def test_the_device_keys_are_read_replayed_and_reindexed_unchanged(self):
        key = self.fixture['key']
        expected = deserialize(self.fixture['payload'])
        model = Store()
        model.keys = dict(self.fixture['keys'])
        self.assertEqual(model.read(key), expected)
        self.assertIn(key, model.list_saves())
        result = self.sequence([{'op': 'read_restore', 'map': key}, {'op': 'rebuild'},
                                {'op': 'index'}], tokens(self.fixture['keys']))
        self.assertEqual(result['result'][0]['error'], '', result)
        self.assertEqual(result['result'][0]['value'], expected)
        self.assertEqual(result['result'][1]['value'], 1, result)
        self.assertEqual(result['result'][2]['value'][0]['map'], 'zm_ccube_u_waw', result)
        # Reading never migrates the save: the index rebuild may rewrite the
        # slot's meta row, but only with the bytes it already held.
        before = tokens(self.fixture['keys'])
        for key, value in result['writes']:
            self.assertEqual(value, before[key], key)
        self.assertEqual({k: result['keys'][k] for k in before}, before)


# --- capture -----------------------------------------------------------------

class EmulatedPerksCaptureTests(B2WCase):
    def test_off_b2w_the_row_is_null(self):
        world = b2w_world()
        world.pop('b2w')
        out = self.capture(world)
        self.assertEqual(out['error'], '', out)
        self.assertIsNone(out['result']['emulated_perks'])

    def test_marker_and_empty_table_is_observed_none(self):
        out = self.capture(b2w_world())
        self.assertEqual(out['result']['emulated_perks'], [], out)

    def test_marker_and_table_is_captured_out_of_perks(self):
        world = b2w_world(table=[DAGGER, DEW])
        world['player']['perks'] = ['specialty_longersprint']
        out = self.capture(world)
        self.assertEqual(out['error'], '', out)
        self.assertEqual(sorted(out['result']['emulated_perks']), [DEW, DAGGER])
        self.assertEqual(out['result']['perks'], ['specialty_longersprint'])

    def test_guard_false_leaves_the_row_null(self):
        out = self.capture(b2w_world(marker=False))
        self.assertEqual(out['error'], '', out)
        self.assertIsNone(out['result']['emulated_perks'])

    def test_r4_a_table_the_row_cannot_carry_refuses_the_save(self):
        cases = {'no marker': b2w_world(marker=False, table=[DEW]),
                 'uncarried id': b2w_world(table=['specialty_' + 'x' * 130])}
        for label, world in cases.items():
            with self.subTest(case=label):
                out = self.capture(world, op='capture_write')
                self.assertIsNone(out['result']['write'], out)
                self.assertIsNone(out['result']['state'], out)
                self.assertIn('capture: emulated-perk-not-carried:', out['error'])
                self.assertEqual([w for w in out['writes'] if w[0].startswith('sq_slot')], [], out)


# --- replay ------------------------------------------------------------------

class EmulatedPerksReplayTests(B2WCase):
    def test_the_map_purchase_tail_replays_each_saved_perk(self):
        out = self.transaction(saved([DAGGER, DEW]), b2w_world())
        self.assert_resumed(out)
        self.assertEqual(tail(out), [
            ['waw_setperk', DAGGER], ['perk_hud_create', 'zombie_vending_black_ops', DAGGER],
            ['perk_think', 'zombie_vending_black_ops', DAGGER],
            ['waw_setperk', DEW], ['perk_hud_create', 'zombie_vending_black_ops', DEW],
            ['perk_think', 'zombie_vending_black_ops', DEW]])
        self.assertEqual(sorted(out['b2w']['table']), [DEW, DAGGER])
        self.assertEqual(sorted(out['b2w']['hud']), [DEW, DAGGER])
        # Never BO2 give_perk for an emulated id, never into the engine table.
        self.assertEqual([c for c in calls_named(out, 'give_perk', 'setperk') if c[1] in (DAGGER, DEW)], [])
        self.assertNotIn(DEW, out['live_perks'])
        self.assertIn('emulated-perks', out['report']['restored'])
        self.assertEqual(emulated_names(out), [], out)
        self.assertEqual(out['plan']['emulated'], [DAGGER, DEW])
        # Only modules a live trigger proves were looked up.
        self.assertEqual(calls_named(out, 'getfunction_unproven'), [], out)
        self.assertEqual(sorted(out['after']['emulated_perks']), [DEW, DAGGER])

    def test_the_ccube_extension_replays_through_the_zombie_vending_module(self):
        out = self.transaction(saved([SHADES], CCUBE_U, power={}), ccube_u_world())
        self.assert_resumed(out)
        self.assertEqual(out['extension_id'], 'ccube', out)
        self.assertEqual(tail(out), [['waw_setperk', SHADES], ['perk_hud_create', 'zombie_vending', SHADES],
                                     ['perk_think', 'zombie_vending', SHADES]])
        self.assertEqual(out['b2w']['table'], [SHADES])

    def test_a_perk_the_map_already_granted_is_never_doubled(self):
        out = self.transaction(saved([DAGGER, DEW]), b2w_world(table=[DEW]))
        self.assert_resumed(out)
        self.assertEqual([c for c in tail(out) if c[-1] == DEW], [], out)
        self.assertEqual(calls_named(out, 'perk_hud_overwritten'), [], out)
        self.assertEqual([c[0] for c in tail(out)], ['waw_setperk', 'perk_hud_create', 'perk_think'])
        self.assertEqual(sorted(out['b2w']['table']), [DEW, DAGGER])

    def test_observed_none_replays_nothing_and_reads_back_empty(self):
        out = self.transaction(saved([]), b2w_world())
        self.assert_resumed(out)
        self.assert_nothing_replayed(out)
        self.assertEqual(emulated_names(out), [])
        self.assertEqual(out['plan']['emulated_verify'], 1)

    def test_a_table_that_does_not_read_back_fails_the_restore(self):
        out = self.transaction(saved([DAGGER, DEW]), b2w_world(drop=[DEW]))
        # The map's waw_setperk did not record Double-Dew: one id only.
        self.assertTrue(out['exits'], out)
        self.assertIn('readback failed: emulated perk count', out['failure_error'] or out['error'], out)

    def test_a_substituted_member_that_keeps_the_count_fails_the_restore(self):
        # SHADES stands in for the dropped DEW: the live table keeps the saved
        # count while a saved member is missing, so only the member check can
        # catch it (_savequit_emulated_perks.gsc:239).
        out = self.transaction(saved([DAGGER, DEW]), b2w_world(table=[SHADES], drop=[DEW]))
        self.assertTrue(out['exits'], out)
        self.assertIn('readback failed: emulated perk', out['failure_error'] or out['error'], out)
        self.assertNotIn('emulated perk count', out['failure_error'] or out['error'], out)

    def test_off_b2w_a_null_row_is_silent(self):
        world = b2w_world()
        world.pop('b2w')
        out = self.transaction(saved(None), world)
        self.assert_resumed(out)
        self.assertEqual(emulated_names(out), [], out)

    def test_v8_roundtrip_capture_write_read_replay(self):
        world = b2w_world(table=[DAGGER, DEW])
        captured = self.capture(world)['result']
        self.assertEqual(sorted(captured['emulated_perks']), [DEW, DAGGER])
        payload = serialize(captured).decode()
        self.assertEqual(self.run_gsc(op='codec', state=captured)['result'], payload)
        decoded = self.run_gsc(op='deserialize', payload=payload)['result']
        self.assertEqual(decoded, deserialize(payload))
        out = self.transaction(decoded, b2w_world())
        self.assert_resumed(out)
        self.assertEqual(sorted(out['b2w']['table']), [DEW, DAGGER])
        self.assertEqual(sorted(out['after']['emulated_perks']), [DEW, DAGGER])


class EmulatedPerksRefusalTests(B2WCase):
    def test_r1_an_id_the_live_map_no_longer_emulates(self):
        world = b2w_world(emulated=[DAGGER])
        out = self.transaction(saved([DAGGER, DEW]), world)
        self.assert_refused(out, 'emulated-perk-drift:' + DEW)

    def test_r2_saved_ids_without_the_b2w_marker(self):
        out = self.transaction(saved([DEW]), b2w_world(marker=False))
        self.assert_refused(out, 'emulated-perks-no-b2w-marker')
        self.assertEqual(calls_named(out, 'getfunction'), [], out)

    R3 = {
        'vending': dict(vending={'zombie_vending_black_ops': [DAGGER]}),
        'perk_hud_create': dict(absent=['maps/mp/waw/_zombiemode_perks_black_ops:perk_hud_create']),
        'perk_think': dict(absent=['maps/mp/waw/_zombiemode_perks_black_ops:perk_think']),
        'waw_setperk': dict(absent=['maps/mp/waw/_waw2bo2_compat:waw_setperk']),
        'waw_perk_emulated': dict(absent=['maps/mp/waw/_waw2bo2_compat:waw_perk_emulated']),
    }

    def test_r3_each_unresolved_step_is_named(self):
        for step, spec in self.R3.items():
            with self.subTest(step=step):
                out = self.transaction(saved([DEW]), b2w_world(**spec))
                self.assert_refused(out, 'emulated-perk-vending-unresolved:' + step + ':' + DEW)
                self.assertEqual(calls_named(out, 'getfunction_unproven'), [], out)

    def test_r4_is_the_capture_refusal(self):
        # Covered with the capture: a non-empty table is never written as null.
        out = self.capture(b2w_world(marker=False, table=[DEW]), op='capture_write')
        self.assertEqual(out['error'], 'capture: emulated-perk-not-carried:' + DEW, out)

    def test_v7_device_save_on_b2w_names_unknown_never_silence(self):
        fixture = json.loads(FIXTURE.read_text())
        value = deserialize(fixture['payload'])
        self.assertIsNone(value['emulated_perks'])
        world = ccube_u_world()
        world['primary_ids'].append('cz75')
        out = self.transaction(value, world)
        self.assert_resumed(out)
        self.assertEqual(emulated_names(out), ['emulated-perks-unknown'], out)
        self.assertIn('emulated-perks-unknown', out['plan']['report']['unsupported'])
        self.assert_nothing_replayed(out)
        self.assertIn('emulated-perks-unknown: this save predates', out['warning'] or '', out)

    def test_v6_save_on_b2w_names_unknown_too(self):
        value = saved(None)
        value['offhand'] = None
        out = self.transaction(value, b2w_world(table=[]))
        self.assert_resumed(out)
        self.assertIn('emulated-perks-unknown', emulated_names(out), out)


# --- DLC5 --------------------------------------------------------------------

class HiddenPerksTests(B2WCase):
    def moon_world(self, **player):
        world = b2w_world(MOON)
        world.pop('b2w')
        world['player'].update(player)
        return world

    def test_perma_perks_have_no_save_field(self):
        for key, source, kind, fallback in ROWS:
            self.assertNotIn('pers_upgrade', key + source)
        out = self.capture(self.moon_world(pers_upgrades_awarded={'pers_jugg': 1, 'pers_sniper': 0}), MOON)
        self.assertEqual(out['error'], '', out)
        self.assertNotIn('pers_jugg', json.dumps(out['result']))

    def test_perma_perks_are_left_to_the_map_and_noted_at_resume(self):
        world = self.moon_world(pers_upgrades_awarded={'pers_jugg': 1, 'pers_sniper': 0})
        out = self.transaction(saved(None, MOON), world)
        self.assert_resumed(out)
        self.assertIn('perma-perks resume: 1 pers_jugg', out['trace'], out)
        self.assertEqual([k for k in out['report']['unsupported'] if 'pers' in k], [], out)

    def test_retention_is_captured_as_a_wonder_quest_flag(self):
        out = self.capture(self.moon_world(_retain_perks=1), MOON)
        self.assertEqual(out['result']['wonder_quest'], {'retain_perks': True}, out)
        out = self.capture(self.moon_world(), MOON)
        self.assertEqual(out['result']['wonder_quest'], {}, out)

    def test_retention_is_named_not_replayed_not_refused(self):
        out = self.transaction(saved(None, MOON, wonder_quest={'retain_perks': True}), self.moon_world())
        self.assert_resumed(out)
        self.assertIn('perk-retention-not-replayed:zm_moon', out['plan']['report']['unsupported'], out)
        self.assertIn('perk-retention-not-replayed:zm_moon: Easter-egg perk retention not restored',
                      out['warning'] or '', out)
        # The core-only resume retains the flag for the next save, unchanged.
        self.assertEqual(out['after']['wonder_quest'], {'retain_perks': True}, out)

    def test_without_the_flag_nothing_is_named(self):
        out = self.transaction(saved(None, MOON), self.moon_world())
        self.assert_resumed(out)
        self.assertFalse([k for k in out['report']['unsupported'] if k.startswith('perk-retention')], out)


# --- mutations ---------------------------------------------------------------

class RunnerReuseTests(B2WCase):
    """Review t_b3c553af: the transit ops reset leaked injections, but their
    reset must reinstall the mock's thread-tracking default, not a stub that
    never marks a thread. A transit op followed by a B2W replay in the same
    offline runner (one node process per test class) must not turn the replay
    red with 'perk_think must run as a thread' although the mod threads it."""

    def test_transit_op_then_the_b2w_replay_threads_perk_think(self):
        for op in ('transit_gate', 'transit_stock', 'transit_runtime'):
            with self.subTest(op=op):
                self.run_gsc(op=op)
                out = self.transaction(saved([DAGGER, DEW]), b2w_world())
                self.assertEqual(out['failure_error'], '', out)
                self.assertEqual(calls_named(out, 'perk_think'),
                                 [['perk_think', 'zombie_vending_black_ops', DAGGER],
                                  ['perk_think', 'zombie_vending_black_ops', DEW]], out)


class EmulatedPerksMutationTests(B2WCase):
    """Each guard removed alone: its own case must change (a crash of the
    runner counts, it is the engine's script error on an undefined pointer)."""
    MUTATIONS = {
        'capture-guard': (EMULATED, '    if (!b2w_live())\n    {\n        // Guard false', '    if (0)\n    {\n        // Guard false'),
        'r4-no-marker': (EMULATED, '        if (live.size) return fail(', '        if (0) return fail('),
        'r4-uncarried': (EMULATED, '        if (!scripts\\zm\\_savequit_codec::text(str(live[i])) || !live[i].size)\n',
                         '        if (0)\n'),
        'r1': (EMULATED, '        if (!level [[emulated]](id))\n', '        if (0)\n'),
        'r2': (EMULATED, '    if (!b2w_live())\n    {\n        scripts', '    if (0)\n    {\n        scripts'),
        'r3-emulated': (EMULATED, '    if (!isdefined(emulated))\n', '    if (0)\n'),
        'r3-setperk': (EMULATED, '    if (!isdefined(setperk))\n', '    if (0)\n'),
        'r3-vending': (EMULATED, '        if (!isdefined(module))\n', '        if (0)\n'),
        'r3-hud': (EMULATED, '        if (!isdefined(hud))\n', '        if (0)\n'),
        'r3-think': (EMULATED, '        if (!isdefined(think))\n', '        if (0)\n'),
        'never-double': (EMULATED, '        if (scripts\\zm\\_savequit_ids::string_in(live, id)) continue;\n', ''),
        'readback': ('_savequit_generic.gsc', '    emulated = scripts\\zm\\_savequit_emulated_perks::verify(plan, who);\n',
                     '    emulated = "";\n'),
        'verify-members': (EMULATED, '        if (!scripts\\zm\\_savequit_ids::string_in(live, plan.emulated_saved[i])) return "emulated perk";',
                           '        if (0) return "emulated perk";'),
        'think-not-threaded': (EMULATED, '        player thread [[think]](id);\n', '        player [[think]](id);\n'),
        'unknown': (EMULATED, '        if (b2w_live()) scripts\\zm\\_savequit_generic::add_unsupported(plan, "emulated-perks-unknown");\n', ''),
        'optional-ids': ('_savequit_codec.gsc', 'if (kind == "optional_ids") return n.kind == "null" || valid("ids", n);',
                         'if (kind == "optional_ids") return 1;'),
        'replayable-v7': ('_savequit_schema.gsc', 'revision == 6 || revision == 7 ||', 'revision == 6 ||'),
        'compatible-v7': ('_savequit_codec.gsc', ' && revision != 7 && ', ' && '),
        'retention-plan': ('_savequit_restore.gsc', '    scripts\\zm\\_savequit_hidden_perks::plan_retention(plan, state);\n', ''),
        'retention-capture': ('_savequit_hidden_perks.gsc', '    if (!isdefined(player) || !isdefined(player._retain_perks) || !player._retain_perks) return quest;',
                              '    return quest;'),
    }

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
        stderr = tempfile.TemporaryFile(mode='w+')
        self.node = subprocess.Popen(['node', str(ROOT / 'tools/lib/gsc_offline.js')], stdin=subprocess.PIPE,
                                     stdout=subprocess.PIPE, stderr=stderr, text=True, env=env)
        try:
            try:
                return request()
            except (AssertionError, BrokenPipeError, json.JSONDecodeError):
                if self.node.wait(timeout=10) == 0:
                    raise
                stderr.seek(0)
                # The runner died: keep its error line as the evidence.
                return {'crashed': '\n'.join(l for l in stderr.read().splitlines() if 'Error' in l)}
        finally:
            stderr.close()
            if self.node.stdin and not self.node.stdin.closed:
                try:
                    self.node.stdin.close()
                except BrokenPipeError:
                    pass
            self.node.wait(timeout=10)
            self.node.stdout.close()
            self.node = None

    def test_every_mutation_fragment_is_unique(self):
        for key, (file, old, new) in self.MUTATIONS.items():
            with self.subTest(mutation=key):
                self.assertEqual((ROOT / 'mod' / file).read_text().count(old), 1)

    def test_without_the_capture_guard_an_unmarked_map_is_observed(self):
        out = self.mutated('capture-guard', lambda: self.capture(b2w_world(marker=False)))
        self.assertEqual(out['result']['emulated_perks'], [], out)

    def test_without_r4_an_unmarked_table_is_saved_as_null(self):
        out = self.mutated('r4-no-marker', lambda: self.capture(b2w_world(marker=False, table=[DEW]),
                                                                 op='capture_write'))
        self.assertIsNotNone(out['result']['write'], out)
        self.assertIsNone(out['result']['state']['emulated_perks'])

    def test_without_r4_an_uncarried_id_is_not_named(self):
        out = self.mutated('r4-uncarried', lambda: self.capture(
            b2w_world(table=['specialty_' + 'x' * 130]), op='capture_write'))
        self.assertNotIn('emulated-perk-not-carried', out['error'] or '', out)

    def test_without_r1_a_drifted_id_reaches_the_engine(self):
        out = self.mutated('r1', lambda: self.transaction(saved([DEW]), b2w_world(emulated=[DAGGER])))
        self.assertNotIn('emulated-perk-drift:' + DEW, unsupported(out), out)
        # The engine's `Unknown perk` script error, then a failed readback.
        self.assertIn(['unknown_perk', DEW], out['calls'])
        self.assertTrue(out['exits'], out)

    def test_without_r2_an_unmarked_map_is_looked_up(self):
        out = self.mutated('r2', lambda: self.transaction(saved([DEW]), b2w_world(marker=False)))
        self.assertNotIn('emulated-perks-no-b2w-marker', unsupported(out), out)
        self.assertTrue(calls_named(out, 'getfunction_unproven'), out)

    def test_without_each_r3_guard_its_case_is_not_named(self):
        for key, step in (('r3-emulated', 'waw_perk_emulated'), ('r3-setperk', 'waw_setperk'),
                          ('r3-vending', 'vending'), ('r3-hud', 'perk_hud_create'),
                          ('r3-think', 'perk_think')):
            with self.subTest(step=step):
                spec = EmulatedPerksRefusalTests.R3[step]
                out = self.mutated(key, lambda: self.transaction(saved([DEW]), b2w_world(**spec)))
                if out.get('crashed'):
                    # The replay reached the undefined pointer: the engine's
                    # script error, never a silent pass.
                    self.assertIn('is not a function', out['crashed'])
                    continue
                self.assertNotIn('emulated-perk-vending-unresolved:' + step + ':' + DEW,
                                 unsupported(out), out)

    def test_without_the_skip_a_granted_perk_is_doubled(self):
        out = self.mutated('never-double', lambda: self.transaction(saved([DAGGER, DEW]),
                                                                    b2w_world(table=[DEW])))
        self.assertIn(['waw_setperk', DEW], out['calls'])
        self.assertIn(['perk_hud_overwritten', DEW], out['calls'])

    def test_without_the_readback_a_lost_perk_reads_as_restored(self):
        out = self.mutated('readback', lambda: self.transaction(saved([DAGGER, DEW]), b2w_world(drop=[DEW])))
        self.assertFalse(out['exits'], out)
        self.assertEqual(out['failure_error'], '', out)

    def test_without_the_unknown_name_a_v7_save_is_silent(self):
        value = deserialize(json.loads(FIXTURE.read_text())['payload'])
        world = ccube_u_world()
        world['primary_ids'].append('cz75')
        out = self.mutated('unknown', lambda: self.transaction(value, world))
        self.assert_resumed(out)
        self.assertEqual(emulated_names(out), [], out)

    def test_without_the_optional_ids_rule_a_duplicate_is_encoded(self):
        out = self.mutated('optional-ids', lambda: self.run_gsc(op='codec', state=state(emulated_perks=[DEW, DEW])))
        self.assertIsNotNone(out['result'], out)

    def test_without_v7_replayable_the_device_save_is_refused(self):
        fixture = json.loads(FIXTURE.read_text())
        out = self.mutated('replayable-v7', lambda: self.sequence(
            [{'op': 'read_restore', 'map': fixture['key']}], tokens(fixture['keys'])))
        self.assertIn('revision 7 is not replayable', out['result'][0]['error'], out)

    def test_without_v7_compatibility_the_device_save_does_not_decode(self):
        payload = json.loads(FIXTURE.read_text())['payload']
        out = self.mutated('compatible-v7', lambda: self.run_gsc(op='deserialize', payload=payload))
        self.assertIsNone(out['result'], out)

    def test_without_the_retention_plan_the_reward_is_not_named(self):
        world = HiddenPerksTests.moon_world(self)
        out = self.mutated('retention-plan', lambda: self.transaction(
            saved(None, MOON, wonder_quest={'retain_perks': True}), world))
        self.assertNotIn('perk-retention-not-replayed:zm_moon', unsupported(out), out)

    def test_without_the_retention_capture_the_flag_is_lost(self):
        world = HiddenPerksTests.moon_world(self, _retain_perks=1)
        out = self.mutated('retention-capture', lambda: self.capture(world, MOON))
        self.assertEqual(out['result']['wonder_quest'], {}, out)

    def test_without_the_member_check_a_substituted_member_reads_back_ok(self):
        # The count matches (SHADES stands in for the dropped DEW), so without
        # the member loop the restore succeeds on a table that lost a saved id.
        out = self.mutated('verify-members', lambda: self.transaction(
            saved([DAGGER, DEW]), b2w_world(table=[SHADES], drop=[DEW])))
        self.assertFalse(out['exits'], out)
        self.assertEqual(out['failure_error'], '', out)

    def test_without_the_thread_perk_think_is_refused(self):
        # On the device perk_think is a spawned thread that waits for a down; a
        # synchronous call would park the restore on it. The oracle mock
        # refuses any call that did not go through `thread`.
        out = self.mutated('think-not-threaded', lambda: self.transaction(
            saved([DAGGER, DEW]), b2w_world()))
        self.assertIn('perk_think must run as a thread', out['crashed'])
