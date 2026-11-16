"""Storage contract executed through the actual GSC sources.

Kept separate from the restore/capture suites (gsc_restore_tests) because each
module must stay readable; the harness lives in gsc_testkit.
"""
import base64
import copy
import hashlib
import json
import re

from savequit_contract import (CAPACITY_ERROR, MAX_CHUNKS, ROWS, SCHEMA, VERSION, SLOTS, Store, deserialize, decode_token,
                               declarations, dump, serialize, slot_key, write_call)
from gsc_testkit import GSCRunner, ROOT, declarations, restore_world, state, tokens, world

# Stock reaches the round gate with every client connected (_zm.gsc:291-340):
# a solo game has exactly one there, which the session guard requires.
SOLO = [{'origin': [0, 0, 0]}]


def frozen_v4_keys(value=None, revision=4):
    """Committed store keys holding a valid revision-4 payload.

    Historical payloads have no launch block and retain the map-only slot key.
    Built from the frozen v4 registry so the load gate is tested against a real
    pre-v5 envelope, not a hand-written dict.
    """
    from savequit_contract import LEGACY_CHUNK_SIZE, V4_ROWS, V4_SCHEMA, V5_ROWS, V5_SCHEMA, layout1_chunk
    rows, schema = (V4_ROWS, V4_SCHEMA) if revision == 4 else (V5_ROWS, V5_SCHEMA)
    value = dict(value or state())
    if revision == 4:
        value.pop('deployed', None)
    payload = dump({'version': revision, 'schema': schema,
                    'fields': [[r[0], value[r[0]]] for r in rows]}).encode()
    # Pre-layout-2 builds wrote these saves: layout-1 chunks, no "layout" key.
    chunks = [payload[i:i + LEGACY_CHUNK_SIZE] for i in range(0, len(payload), LEGACY_CHUNK_SIZE)]
    keys = {
        'sq_slot00_id': 'zm_test',
        'sq_slot00_meta': dump({'0': {'map': 'zm_test', 'round': 23,
                                      'timestamp': 1793300000,
                                      'character': 'test_character', 'generation': 1}}),
        'sq_slot00_gen': dump({'state': 'committed', 'version': revision, 'schema': schema,
                               'generation': 1, 'bank': 0, 'count': len(chunks),
                               'digest': hashlib.sha256(payload).hexdigest()}),
    }
    for i in range(MAX_CHUNKS):
        keys[f'sq_slot00_c{i}'] = layout1_chunk(1, chunks[i]) if i < len(chunks) else ''
    return keys



def fixture_key(name):
    from savequit_contract import launch_key
    return launch_key({'asset': name, 'mode': 'zclassic', 'location': 'transit'})


class GSCStorageTests(GSCRunner):
    def notice(self, count, destroyed, text='', shown=False):
        """State of the boundary-notice HUD after one poll, as the harness reports it."""
        return {'count': count, 'destroyed': destroyed, 'text': text,
                'sort': 1005 if shown else None, 'y': 90 if shown else None}

    def test_boundary_confirmation_replacement_and_expiry(self):
        result = self.run_gsc(op='confirmation', events=[
            {'ok': 1, 'now': 100}, {'now': 1099}, {'now': 1100},
            {'now': 3599}, {'now': 3600}, {'ok': 0, 'now': 3700},
            {'now': 6199}, {'now': 6200}])['result']
        self.assertEqual(result[0], self.notice(0, 0))
        self.assertEqual(result[1], result[0])
        self.assertEqual(result[2], self.notice(1, 0, 'ROUND 23 SAVED', shown=True))
        self.assertEqual(result[3], result[2])
        self.assertEqual(result[4], self.notice(1, 1))
        self.assertEqual(result[5], self.notice(2, 1, 'ROUND 23 NOT SAVED', shown=True))
        self.assertEqual(result[6], result[5])
        self.assertEqual(result[7], self.notice(2, 2))

    def test_boundary_notice_yields_to_the_panel_and_returns_after_close(self):
        # The entry volume is armed in the same call as the notice, so a panel can
        # be open for the whole window. The line must not be drawn over the list.
        result = self.run_gsc(op='confirmation', events=[
            {'ok': 1, 'now': 0}, {'now': 1000, 'panel': 1},
            {'now': 1100, 'panel': 1}, {'now': 2000, 'panel': 0},
            {'now': 3499, 'panel': 0}, {'now': 3500, 'panel': 0}])['result']
        self.assertEqual(result[1], self.notice(0, 0))
        self.assertEqual(result[2], result[1])
        self.assertEqual(result[3], self.notice(1, 0, 'ROUND 23 SAVED', shown=True))
        self.assertEqual(result[4], result[3])
        self.assertEqual(result[5], self.notice(1, 1))

    def test_boundary_notice_sets_its_text_once_per_change(self):
        # perf-audit T1: the 50 ms tick redraws the live notice; settext runs
        # only when the string changes, including after the panel dropped it.
        result = self.run_gsc(op='confirmation', count_settext=True, events=[
            {'ok': 1, 'now': 0}, {'now': 1000}, {'now': 1050}, {'now': 1100},
            {'ok': 0, 'now': 1150}, {'now': 1200}, {'now': 1250, 'panel': 1},
            {'now': 1300, 'panel': 0}, {'now': 1350}])['result']
        self.assertEqual([r['settexts'] for r in result], [0, 1, 1, 1, 2, 2, 2, 3, 3])
        self.assertEqual([r['text'] for r in result],
                         [''] + ['ROUND 23 SAVED'] * 3 + ['ROUND 23 NOT SAVED'] * 2
                         + [''] + ['ROUND 23 NOT SAVED'] * 2)
        self.assertEqual([r['count'] for r in result], [0, 1, 1, 1, 1, 1, 1, 2, 2])

    def test_boundary_notice_does_not_reappear_after_its_window(self):
        result = self.run_gsc(op='confirmation', events=[
            {'ok': 1, 'now': 0}, {'now': 1000, 'panel': 1},
            {'now': 4000, 'panel': 0}])['result']
        self.assertEqual(result[1], self.notice(0, 0))
        self.assertEqual(result[2], self.notice(0, 0))

    def status_line(self, kind, text, until):
        # The mock's GSC tuple literal collapses to its last component, so the
        # colour is asserted on the source by hud_lint, not here.
        return {'shown': True, 'text': text, 'sort': 1006, 'y': -70,
                'kind': kind, 'until': until}

    def status_hidden(self):
        return {'shown': False, 'text': '', 'sort': None, 'y': None,
                'kind': None, 'until': None}

    def test_loading_banner_survives_the_freeze_and_ends_with_loaded(self):
        # LOADED follows the gate's completion (level.sq_map_start_complete),
        # not a deadline counted from the choice (research/hud-status-accuracy.md).
        result = self.run_gsc(op='status', events=[
            {'text': 'LOADING...', 'kind': 'loading', 'until': 60000, 'now': 0},
            # The engine is frozen: game time does not advance, the banner stays.
            {'now': 0}, {'now': 15999},
            # The old sixteen-second deadline no longer ends it.
            {'now': 16000},
            {'now': 17000, 'complete': True}, {'now': 18999}, {'now': 19000}])['result']
        for row in result[:4]:
            self.assertEqual(row, self.status_line('loading', 'LOADING...', 60000))
        self.assertEqual(result[4], self.status_line('loaded', 'LOADED', 19000))
        self.assertEqual(result[5], self.status_line('loaded', 'LOADED', 19000))
        self.assertEqual(result[6], self.status_hidden())

    def test_loading_banner_ignores_gameplay_input(self):
        # Defect E1: the confirming press (and any later one) used to end
        # LOADING before the map callback and the restore had even started.
        result = self.run_gsc(op='status', events=[
            {'text': 'LOADING...', 'kind': 'loading', 'until': 60000, 'now': 0},
            {'now': 50, 'press': 1}, {'now': 500, 'press': 1},
            {'now': 2499}, {'now': 2500, 'press': 1}])['result']
        for row in result:
            self.assertEqual(row, self.status_line('loading', 'LOADING...', 60000))

    def test_saving_banner_ignores_input_and_expires_on_its_deadline(self):
        result = self.run_gsc(op='status', events=[
            {'text': 'SAVING...', 'kind': 'saving', 'until': 3000, 'now': 0},
            # Gameplay input during the write must not drop the phase banner, and
            # a save does not turn into the green confirmation.
            {'now': 500, 'press': 1},
            {'now': 2999}, {'now': 3000}])['result']
        self.assertEqual(result[0], self.status_line('saving', 'SAVING...', 3000))
        self.assertEqual(result[1], self.status_line('saving', 'SAVING...', 3000))
        self.assertEqual(result[2], self.status_line('saving', 'SAVING...', 3000))
        self.assertEqual(result[3], self.status_hidden())

    def test_status_never_draws_over_an_open_panel(self):
        result = self.run_gsc(op='status', events=[
            {'text': 'SAVING...', 'kind': 'saving', 'until': 9000, 'now': 0, 'panel': 1},
            {'now': 100, 'panel': 0}])['result']
        self.assertEqual(result[0], self.status_hidden())
        self.assertFalse(result[1]['shown'])
        live = self.run_gsc(op='status', events=[
            {'text': 'LOADING...', 'kind': 'loading', 'until': 9000, 'now': 0},
            {'now': 100, 'panel': 1}])['result']
        self.assertTrue(live[0]['shown'])
        self.assertFalse(live[1]['shown'])

    def test_prompt_banner_expires_without_a_confirmation(self):
        # The inter-round invitation is a phase banner like the others: it must
        # survive its own window and disappear at the deadline, never turn into
        # the green "LOADED" hand-over.
        result = self.run_gsc(op='status', events=[
            {'text': 'AIM + MELEE TO SAVE', 'kind': 'prompt', 'until': 10000, 'now': 0},
            {'now': 9999}, {'now': 10000}, {'now': 10001}])['result']
        self.assertEqual(result[0], self.status_line('prompt', 'AIM + MELEE TO SAVE', 10000))
        self.assertEqual(result[1], result[0])
        self.assertEqual(result[2], self.status_hidden())
        self.assertEqual(result[3], self.status_hidden())

    def test_boundary_confirmation_requires_capture_and_publication(self):
        keys = {'sq_ready': '1', 'sq_intent': 'new_replace', 'mapname': 'zm_test'}
        for adapters, flush, ok in [([], 1, 0), ([{'capture': 'ok'}], 0, 1),
                                     ([{'capture': 'ok'}], 1, 1)]:
            result = self.seams(keys, ['round_boundary'], adapters=adapters, flush_result=flush)
            notice = result['confirmation']
            self.assertEqual(notice['ok'], ok)
            # A success waits for the phase banner to finish; a refusal shows now.
            self.assertEqual(notice['starts'], 10000 if ok else 0)
            self.assertEqual(notice['expires'] - notice['starts'], 2500)
            if not ok:
                self.assertTrue(result['error'])

    def test_failed_replacement_does_not_arm_exit_for_old_save(self):
        old = state()
        seed = self.sequence([{'op': 'write', 'state': old}])
        keys = dict(seed['keys'], sq_ready='1', sq_intent='new_replace', mapname='zm_test')
        invalid = state()
        del invalid['points']
        result = self.seams(keys, ['map_start', 'round_boundary', 'entry_poll',
                                   'entry_confirm'],
                            round_number=2, panel='ok', players=[{'origin': [0, 0, 0]}],
                            buttons=[1], adapters=[{'capture': 'ok'}], value=invalid, status=True)
        self.assertEqual(result['result'], [0, 0, 0, 0])
        self.assertEqual(result['spawned'], 0)
        self.assertFalse(result['quitting'])
        self.assertEqual(result['exits'], [])
        restored = self.run_gsc(op='sequence', keys=result['keys'],
                                actions=[{'op': 'read', 'map': fixture_key('zm_test')}])
        self.assertEqual(restored['result'][0]['value'], old)

    def test_boundary_profile_compares_consecutive_payloads(self):
        keys = {'sq_ready': '1', 'sq_intent': 'new_replace', 'mapname': 'zm_test'}
        result = self.seams(keys, ['round_boundary', 'round_boundary'],
                            adapters=[{'capture': 'ok'}], value=state())
        self.assertEqual(result['result'], [1, 1])
        self.assertEqual(result['keys']['sq_diag_identical'], result['keys']['sq_diag_chunks'])
        self.assertEqual(result['keys']['sq_diag_json_ms'], '0')
        self.assertGreater(int(result['keys']['sq_diag_keys']), 0)
        resumed = self.run_gsc(op='sequence', keys=result['keys'],
                               actions=[{'op': 'read', 'map': fixture_key('zm_test')}])
        self.assertEqual(resumed['result'][0]['value'], state())

    def test_boundary_log_profile_is_opt_in_and_preserves_publication(self):
        keys = {'sq_ready': '1', 'sq_intent': 'new_replace', 'mapname': 'zm_test'}
        normal = self.seams(keys, ['round_boundary'], adapters=[{'capture': 'ok'}], value=state())
        profiled = self.seams(dict(keys, sq_diag_keys='-1'), ['round_boundary', 'round_boundary'],
                              adapters=[{'capture': 'ok'}], value=state())
        self.assertEqual(normal['logs'], [])
        logs = profiled['logs']
        self.assertEqual(sum('SQPROF capture_before ' in line for line in logs), 1)
        for phase in ('capture', 'json', 'plan', 'encode_chunk', 'encode_b64',
                      'write', 'flush', 'diag', 'notice', 'arm'):
            self.assertTrue(any('SQPROF ' + phase + '_before ' in line for line in logs), phase)
            self.assertTrue(any('SQPROF ' + phase + '_after ' in line for line in logs), phase)
        writes = [key for key, _ in normal['writes'] if key.startswith('sq_slot')]
        marked = [line.split()[1][6:-7] for line in logs if line.startswith('SQPROF write_sq_slot') and '_before ' in line]
        self.assertEqual(marked, writes)
        self.assertTrue(writes[-1].endswith('_gen'))
        self.assertEqual(profiled['result'], [1, 1])
        self.assertEqual(self.run_gsc(op='sequence', keys=profiled['keys'],
                         actions=[{'op': 'read', 'map': fixture_key('zm_test')}])['result'][0]['value'], state())

    def test_skip_write_captures_and_notices_without_touching_existing_save(self):
        store = Store()
        old = state(round=7)
        store.write(old)
        keys = dict(tokens(store.keys), sq_ready='1', sq_intent='resume',
                    mapname='zm_test', sq_skip_write='1', sq_diag_keys='-1')
        result = self.seams(keys, ['round_boundary'], adapters=[{'capture': 'ok'}],
                            value=state(round=9))
        self.assertEqual(result['result'], [1])
        self.assertEqual(result['captured'], ['round_boundary'])
        self.assertEqual(result['writes'], [])
        self.assertEqual(result['flushes'], [])
        self.assertEqual(result['keys'], keys)
        self.assertEqual(result['confirmation']['text'], 'ROUND 9 SAVED')
        restored = self.run_gsc(op='sequence', keys=result['keys'],
                                actions=[{'op': 'read', 'map': fixture_key('zm_test')}])
        self.assertEqual(restored['result'][0]['value'], old)
        markers = [line.split()[0] for line in result['logs'] if line.startswith('sq_diag_')]
        self.assertEqual(markers, ['sq_diag_boundary', 'sq_diag_capture_done',
                                   'sq_diag_write_skipped'])

    def test_skip_zero_preserves_default_and_marks_profiled_write(self):
        keys = {'sq_ready': '1', 'sq_intent': 'new_replace', 'mapname': 'zm_test'}
        default = self.seams(keys, ['round_boundary'], adapters=[{'capture': 'ok'}])
        explicit = self.seams(dict(keys, sq_skip_write='0'), ['round_boundary'],
                              adapters=[{'capture': 'ok'}])
        for field in ('result', 'writes', 'flushes', 'confirmation', 'captured', 'logs'):
            self.assertEqual(default[field], explicit[field], field)
        profiled = self.seams(dict(keys, sq_skip_write='0', sq_diag_keys='-1'),
                              ['round_boundary'], adapters=[{'capture': 'ok'}])
        markers = [line.split()[0] for line in profiled['logs'] if line.startswith('sq_diag_')]
        self.assertEqual(markers, ['sq_diag_boundary', 'sq_diag_capture_done',
                                   'sq_diag_write_done'])
        self.assertTrue(profiled['writes'])

    def test_boundary_confirmation_uses_the_serialized_resume_round(self):
        keys = {'sq_ready': '1', 'sq_intent': 'new_replace', 'mapname': 'zm_test'}
        saved = state()
        saved['round'] = 9
        result = self.seams(keys, ['round_boundary'], adapters=[{'capture': 'ok'}],
                            value=saved, round=8)
        self.assertEqual(result['result'], [1])
        self.assertEqual(result['confirmation']['text'], 'ROUND 9 SAVED')
        self.assertEqual(self.run_gsc(op='sequence', keys=result['keys'],
                                      actions=[{'op': 'read', 'map': fixture_key('zm_test')}])['result'][0]['value']['round'], 9)

    def test_boundary_capture_refusal_names_the_missing_reason(self):
        # capture() leaves level.sq_error unset when no adapter is registered, so
        # the message must name that case itself instead of echoing a stale error.
        keys = {'sq_ready': '1', 'sq_intent': 'new_replace', 'mapname': 'zm_test'}
        for adapters, extra in [([], {}),
                                ([{'capture': 'fail'}], {}),
                                ([], {'stale_error': 'left over from an earlier seam'})]:
            with self.subTest(adapters=adapters, extra=extra):
                result = self.seams(keys, ['round_boundary'], adapters=adapters, **extra)
                self.assertEqual(result['result'], [0])
                self.assertEqual(result['error'],
                                 'round_boundary: capture failed: unspecified')
                self.assertEqual(result['confirmation']['text'], 'ROUND 2 NOT SAVED')
                self.assertEqual(result['writes'], [])

    def test_boundary_publication_refusal_shows_failure(self):
        keys = {'sq_ready': '1', 'sq_intent': 'new_replace', 'mapname': 'zm_test'}
        invalid = state()
        del invalid['points']
        result = self.seams(keys, ['round_boundary'], adapters=[{'capture': 'ok'}], value=invalid)
        self.assertEqual(result['result'], [0])
        self.assertEqual(result['confirmation']['text'], 'ROUND 2 NOT SAVED')
        self.assertEqual(result['confirmation']['starts'], 0)
        self.assertTrue(result['error'])
        self.assertEqual(result['flushes'], [])

    def test_boundary_confirmation_replaces_pending_success(self):
        result = self.run_gsc(op='confirmation', events=[
            {'ok': 1, 'now': 0}, {'now': 1000}, {'ok': 0, 'now': 1100},
            {'now': 3599}, {'now': 3600}])['result']
        self.assertEqual(result[1]['text'], 'ROUND 23 SAVED')
        self.assertEqual(result[2]['text'], 'ROUND 23 NOT SAVED')
        self.assertEqual(result[2]['count'], 1)
        self.assertEqual(result[3], result[2])
        self.assertEqual(result[4], self.notice(1, 1))

    def test_v2_reads_with_unknown_quickrevive_history_and_refuses_restore(self):
        from savequit_contract import V2_ROWS, V2_SCHEMA
        value = state()
        payload = dump({'version': 2, 'schema': V2_SCHEMA,
                        'fields': [[r[0], value[r[0]]] for r in V2_ROWS]})
        expected = dict(value, solo_lives=None, solo_lives_given=None, solo_free_quickrevive=None, launch=None,
                        buildables=None, deployed=None, offhand=None)
        self.assertEqual(deserialize(payload), expected)
        self.assertEqual(self.run_gsc(op='deserialize', payload=payload)['result'], expected)
        out = self.run_gsc(op='restore', state=expected, world=restore_world())
        self.assertIn('v1/v2', out['error'])
        self.assertEqual(out['calls'], [])

    def test_v1_two_weapons_compatibility(self):
        fixture = json.loads((ROOT / 'tools/lib/fixtures/save-v1-two-weapons.json').read_text())
        expected = copy.deepcopy(fixture['state'])
        expected['weapons'].append(None)
        expected.update({r[0]: None for r in ROWS if r[0].startswith('solo_') or r[0] in ('buildables', 'deployed', 'launch', 'offhand', 'emulated_perks', 'afterlife')})
        model = Store(); model.keys = fixture['keys']
        self.assertEqual(model.read('zm_test'), expected)
        self.assertIn('zm_test', model.list_saves())
        result = self.sequence([{'op': 'index'}, {'op': 'read', 'map': 'zm_test'},
                                {'op': 'write', 'state': expected},
                                {'op': 'read', 'map': 'zm_test'}], tokens(fixture['keys']))
        self.assertEqual(result['result'][0]['value'][0]['map'], 'zm_test')
        self.assertEqual(result['result'][1]['value'], expected)
        self.assertEqual(result['result'][3]['value'], expected)
        # Frozen v1 payload must match both decoders; malformed v1 must fail.
        marker = json.loads(fixture['keys']['sq_slot00_gen'])
        payload = b''.join(bytes.fromhex(json.loads(fixture['keys'][f'sq_slot00_c{i}'])[1])
                           for i in range(marker['count'])).decode()
        self.assertEqual(deserialize(payload), expected)
        self.assertEqual(self.run_gsc(op='deserialize', payload=payload)['result'], expected)
        envelope = json.loads(payload)
        for slots in ([None], [None, None, None], [{}, None]):
            bad = copy.deepcopy(envelope)
            next(pair for pair in bad['fields'] if pair[0] == 'weapons')[1] = slots
            with self.assertRaises(ValueError): deserialize(dump(bad))
            self.assertIsNone(self.run_gsc(op='deserialize', payload=dump(bad))['result'])
        bad = dict(envelope, schema=SCHEMA)
        with self.assertRaises(ValueError): deserialize(dump(bad))
        self.assertIsNone(self.run_gsc(op='deserialize', payload=dump(bad))['result'])

    def test_two_and_three_weapons_roundtrip(self):
        weapon = state()['weapons'][0]
        for slots in ([weapon, dict(weapon, id='second'), None],
                      [weapon, dict(weapon, id='second'), dict(weapon, id='third', clip=2)]):
            value = state(weapons=slots)
            payload = serialize(value).decode()
            self.assertEqual(deserialize(payload), value)
            self.assertEqual(self.run_gsc(op='codec', state=value)['result'], payload)
            self.assertEqual(self.run_gsc(op='deserialize', payload=payload)['result'], value)
            result = self.sequence([{'op': 'write', 'state': value}, {'op': 'read', 'map': fixture_key('zm_test')}])
            self.assertEqual(result['result'][-1]['value'], value)

    def seams(self, keys, actions, round_number=2, adapters=None, panel=None,
              status=False, value=None, **extra):
        request = dict(op='seams', keys=keys, actions=actions, round=round_number,
                       adapters=adapters or [], panel=panel,
                       state=value or state(), status=status)
        request.update(extra)
        return self.run_gsc(**request)

    def test_frozen_historical_fingerprints_and_v4_buildables(self):
        from savequit_contract import (LEGACY_SCHEMA, V2_SCHEMA, V3_SCHEMA, V3_ROWS,
                                       V4_SCHEMA, V4_ROWS)
        self.assertEqual(LEGACY_SCHEMA, 'e1646bbfccbe3fc28228b105f0bc1e3ce9b3eb0b617ce89495d47b0280d5314e')
        self.assertEqual(V2_SCHEMA, '736cdc28c3c3ad02b3a1658575e92bd7f529a8fbbec0c93db9e7f712dccfca61')
        self.assertEqual(V3_SCHEMA, '7e2b995665eef1ce513edaff7ec1ef4012ad272fb4595fb670d4dbb0f2a8eb55')
        # v4 is the registry that shipped with the count-only buildable tables.
        self.assertEqual(V4_SCHEMA, 'd9a58b92b92dea5fae46a4204c08f300270d6ccb5d0670d54d786601ee981d2b')
        legacy = dump({'version': 3, 'schema': V3_SCHEMA,
                       'fields': [[r[0], state()[r[0]]] for r in V3_ROWS]})
        legacy_expected = dict(state(), deployed=None, launch=None, offhand=None)
        self.assertEqual(deserialize(legacy), legacy_expected)
        self.assertEqual(self.run_gsc(op='deserialize', payload=legacy)['result'], legacy_expected)
        value = state(buildables={'tables': [{'id': 'bench@0_0_0', 'state': 'partial', 'counts': {'m': 1}}],
                                  'carried': []})
        v4 = dump({'version': 4, 'schema': V4_SCHEMA,
                   'fields': [[r[0], value[r[0]]] for r in V4_ROWS]})
        expected = dict(value, deployed=None, launch=None, offhand=None)
        self.assertEqual(deserialize(v4), expected)
        self.assertEqual(self.run_gsc(op='deserialize', payload=v4)['result'], expected)
        for status, counts in [('none', {}), ('partial', {'m': 1}), ('complete', {'m': 2})]:
            value = state(buildables={'tables': [{'id': 'bench@0_0_0', 'state': status, 'counts': counts}],
                                      'carried': [{'slot': 'default', 'buildable': 'bench', 'model': 'm'}]})
            payload = serialize(value).decode()
            self.assertEqual(deserialize(payload), value)
            self.assertEqual(self.run_gsc(op='deserialize', payload=payload)['result'], value)
            self.assertEqual(self.run_gsc(op='codec', state=value)['result'], payload)
        for bad in ({}, {'tables': [], 'carried': {}},
                    {'tables': [{'id': 'x', 'state': 'partial', 'counts': {'m': 0}}], 'carried': []}):
            with self.assertRaises(ValueError): serialize(state(buildables=bad))
            self.assertIsNone(self.run_gsc(op='codec', state=state(buildables=bad))['result'])

    def test_buildables_overflow_keeps_committed_generation(self):
        original = state()
        oversized = state(buildables={'tables': [{'id': 'bench@0_0_0', 'state': 'partial',
                              'counts': {('model_' + str(i)): 1 for i in range(600)}}], 'carried': []})
        model = Store(); model.write(original)
        before = dict(model.keys)
        with self.assertRaisesRegex(ValueError, re.escape(CAPACITY_ERROR)): model.write(oversized)
        self.assertEqual(model.keys, before)
        out = self.sequence([{'op': 'write', 'state': original},
                             {'op': 'write', 'state': oversized},
                             {'op': 'read', 'map': fixture_key(original['map'])}])
        self.assertIsNone(out['result'][1]['value'])
        self.assertEqual(out['result'][1]['error'], CAPACITY_ERROR)
        self.assertEqual(out['result'][2]['value'], original)

    def test_gsc_sha_and_schema(self):
        self.assertEqual(self.run_gsc(op='fingerprint')['result'], SCHEMA)
        for text in ('', 'abc', 'x' * 55, 'x' * 56, 'x' * 64, 'x' * 2048):
            self.assertEqual(self.run_gsc(op='hash', text=text)['result'],
                             hashlib.sha256(text.encode()).hexdigest())

    def test_char_lookup_tables_match_linear_scans_and_python(self):
        # perf-audit P1: table lookups, the linear fallback (self-test failed)
        # and the reference encodings agree byte for byte, absent keys included.
        printable = ''.join(chr(c) for c in range(32, 127))
        text = printable + '{"k":"v\\"}' + 'x' * 300
        probes = list(printable) + ['\t', '', 'ab', 'g', 'G', '+', '/', '=']
        runs = {mode: self.run_gsc(op='char_primitives', text=text, **flags)['result']
                for mode, flags in (('table', {}), ('linear', {'linear': True}),
                                    ('failed', {'selftest_fails': True}))}
        self.assertEqual(runs['table']['ok'], 1)
        self.assertEqual(runs['linear']['ok'], 0)
        self.assertEqual(runs['failed']['ok'], 0)
        self.assertEqual(runs['table']['logs'], [])
        self.assertEqual(runs['failed']['logs'], ['sq_lookup_fallback linear scans\n'])
        expected_ord = [ord(c) if len(c) == 1 and 32 <= ord(c) <= 126 else -1 for c in probes]
        expected_hex = [int(c, 16) if len(c) == 1 and c in '0123456789abcdefABCDEF' else -1
                        for c in probes]
        raw = text.encode()
        for mode, r in runs.items():
            with self.subTest(mode=mode):
                self.assertEqual(r['ord'], expected_ord)
                self.assertEqual(r['hex_digit'], expected_hex)
                self.assertEqual(r['hex'], raw.hex())
                self.assertEqual(r['unhex'], text)
                self.assertEqual(r['unhex_upper'], text)
                self.assertEqual(r['b64'], base64.urlsafe_b64encode(raw).decode().rstrip('='))
                self.assertEqual(r['unb64'], text)
                self.assertIsNone(r['unb64_bad'])
                self.assertEqual(r['sha256'], hashlib.sha256(raw).hexdigest())

    def test_char_lookup_selftest_rejects_case_folded_tables(self):
        verdicts = self.run_gsc(op='char_selftest')['result']
        self.assertEqual(verdicts, {'built': 1, 'ord_folded': 0, 'b64_folded': 0,
                                    # "a" and "A" carry the same hex value: harmless.
                                    'hex_folded': 1, 'hex_extra': 0,
                                    'ord_missing': 0, 'b64_missing': 0})

    def test_gsc_all_fields_and_null_weapons(self):
        for weapons in ([None, None, None], [None, None, state()['weapons'][0]], state()['weapons']):
            value = state(weapons=weapons, character='quote" slash\\ ;',
                          wonder_quest={'z': False, 'a': True})
            self.assertEqual(self.run_gsc(op='codec', state=value)['result'], serialize(value).decode())
            result = self.sequence([{'op': 'write', 'state': value}, {'op': 'read', 'map': fixture_key(value['map'])}])
            self.assertEqual(result['result'][-1]['value'], value)
            model = Store(); model.write(value)
            self.assertEqual(result['keys'], tokens(model.keys))
        for key, *_ in ROWS:
            value = state(); del value[key]
            result = self.sequence([{'op': 'write', 'state': value}])
            self.assertIsNone(result['result'][0]['value'])
            self.assertEqual(result['writes'], [])

    def test_gsc_strict_payload_rejection(self):
        envelope = json.loads(serialize(state()))
        bads = ['{', 'null', '[]', '{"version":1,"version":1}', serialize(state()).decode()[:-1]]
        for key, value in [('version', VERSION + 1), ('schema', 'wrong')]:
            bad = dict(envelope, **{key: value}); bads.append(dump(bad))
        bad = copy.deepcopy(envelope); bad['fields'].reverse(); bads.append(dump(bad))
        bad = copy.deepcopy(envelope); bad['fields'][0] = ['map']; bads.append(dump(bad))
        for bad in bads:
            self.assertIsNone(self.run_gsc(op='deserialize', payload=bad)['result'])
        for key, value in [('round', 0), ('points', True), ('points', 2147483648),
                           ('perks', ['x', 'x']), ('power', {'x': 1}), ('weapons', [{}]),
                           ('origin', [1e39, 0, 0]), ('character', '\n')]:
            result = self.sequence([{'op': 'write', 'state': state(**{key: value})}])
            self.assertIsNone(result['result'][0]['value'])
            self.assertFalse(result['writes'])
        # Over the 6016-byte bank: refused by name, nothing written.
        result = self.sequence([{'op': 'write', 'state': state(doors=['x'*120+str(i) for i in range(60)])}])
        self.assertFalse(result['writes'])
        self.assertEqual(result['result'][0]['error'], CAPACITY_ERROR)

    def test_gsc_pending_promotion_discard_tombstone(self):
        model = Store(); keys = {}
        actions = [('write', state(), False), ('write', state(round=1), True),
                   ('discard_pending', None, None), ('write', state(round=1), True),
                   ('promote', state(round=2), None), ('destroy', None, None),
                   ('write', state(round=3), False)]
        for op, value, pending in actions:
            action = dict(op=op, map=fixture_key('zm_test'))
            if value: action.update(state=value, pending=pending)
            if op == 'write': model.write(value, pending)
            elif op == 'promote': model.promote(value)
            else: getattr(model, op)(fixture_key('zm_test'))
            result = self.sequence([action], keys)
            self.assertIsNotNone(result['result'][0]['value'], result['error'])
            keys = result['keys']
            self.assertEqual(keys, tokens(model.keys))
        # A pending-only new run disappears without publishing a committed head.
        result = self.sequence([{'op':'write','state':state(),'pending':True},
                                {'op':'read','map':fixture_key('zm_test')},
                                {'op':'discard_pending','map':fixture_key('zm_test')}])
        self.assertIsNone(result['result'][1]['value'])
        model = Store(); model.write(state(), True); model.discard_pending(fixture_key('zm_test'))
        self.assertEqual(result['keys'], tokens(model.keys))

    def test_gsc_publication_and_destruction_cuts(self):
        model = Store(); model.write(state())
        for pending in (False, True):
            new = state(round=24)
            result = self.sequence([{'op':'plan', 'state':new, 'pending':pending}], tokens(model.keys))
            plan = [(x['key'], x['value']) for x in result['result'][0]['value']]
            self.assertEqual(plan, [(k,write_call(k,v)[2]) for k,v in model.plan(new,pending)])
            for cut in range(len(plan)+1):
                keys = tokens(model.keys); keys.update(plan[:cut])
                read = self.sequence([{'op':'read','map':fixture_key('zm_test')}], keys)
                self.assertEqual(read['result'][0]['value'], new if cut == len(plan) and not pending else state())
        destroyed = self.sequence([{'op':'destroy','map':fixture_key('zm_test')}],tokens(model.keys))
        for cut in range(len(destroyed['writes'])+1):
            keys = tokens(model.keys); keys.update(destroyed['writes'][:cut])
            read = self.sequence([{'op':'read','map':fixture_key('zm_test')}],keys)
            self.assertEqual(read['result'][0]['value'], None if cut else state())
        # Reuse after an interrupted burial must not leak a slot.
        keys = tokens(model.keys); keys.update(destroyed['writes'][:1])
        result = self.sequence([{'op':'write','state':state('replacement')}], keys)
        self.assertEqual(decode_token(result['keys'][slot_key(0,'id')]), fixture_key('replacement'))

    def test_gsc_marker_chunk_digest_and_transport_corruption(self):
        model = Store(); model.write(state())
        for field, value in [('version', VERSION + 1), ('schema','bad'), ('generation',0),
                             ('generation',True), ('bank',2), ('count',9), ('digest','bad')]:
            keys = dict(model.keys); h = json.loads(keys[slot_key(0,'gen')]); h[field] = value
            keys[slot_key(0,'gen')] = dump(h)
            self.assertIsNone(self.sequence([{'op':'read','map':fixture_key('zm_test')}],tokens(keys))['result'][0]['value'])
        for value in ('', '[0,"00"]', '[1,"xx"]', '[1,"20"]'):
            keys = dict(model.keys); keys[slot_key(0,'c0')] = value
            self.assertIsNone(self.sequence([{'op':'read','map':fixture_key('zm_test')}],tokens(keys))['result'][0]['value'])
        for token in ('!', 'a', 'A'*1025, 'Zh'):
            keys = tokens(model.keys); keys[slot_key(0,'gen')] = token
            self.assertIsNone(self.sequence([{'op':'read','map':fixture_key('zm_test')}], keys)['result'][0]['value'])

    def test_gsc_full_pool_repair_oldest_and_prune(self):
        model = Store()
        for i in range(SLOTS): model.write(state('m_'+str(i),timestamp=i))
        for unreadable in (False, True):
            m = copy.deepcopy(model); m.keys[slot_key(1,'meta')] = '{'
            if unreadable: m.keys[slot_key(1,'c0')] = ''
            keys = tokens(m.keys)
            result = self.sequence([{'op':'write','state':state('extra',timestamp=100)}],keys)
            m.write(state('extra',timestamp=100))
            self.assertEqual(result['keys'],tokens(m.keys))
            result = self.sequence([{'op':'prune','installed':['extra']}],result['keys'])
            m.prune(installed={'extra'})
            self.assertEqual(result['keys'], tokens(m.keys))

    def test_gsc_numeric_edges_and_generation_exhaustion(self):
        for value in (3.4028235e38, -3.4028235e38, 1e-40, -0.0):
            value_state = state(origin=[value, 0, 0])
            # Node JSON.stringify erases negative zero; feed the Python wire
            # directly to test the lossless GSC number representation.
            payload = serialize(value_state).decode()
            result = self.run_gsc(op='deserialize', payload=payload)
            self.assertEqual(result['result'], value_state)
        for value in (3.40282351e38, -3.40282351e38):
            result = self.sequence([{'op':'write','state':state(origin=[value,0,0])}])
            self.assertFalse(result['writes'])
        model = Store(); model.write(state())
        h = model.head(fixture_key('zm_test')); h['generation'] = 2147483647
        model.keys[slot_key(0,'gen')] = dump(h)
        original = tokens(model.keys)
        result = self.sequence([{'op':'write','state':state(round=24)}],original)
        self.assertFalse(result['writes'])
        self.assertEqual(result['keys'], original)

    def test_gsc_pending_only_full_pool_and_repeated_pending(self):
        model = Store()
        actions = []
        for i in range(SLOTS):
            value = state('p_'+str(i)); model.write(value,True)
            actions.append({'op':'write','state':value,'pending':True})
        result = self.sequence(actions)
        self.assertEqual(result['keys'],tokens(model.keys))
        failed = self.sequence([{'op':'write','state':state('extra')}],result['keys'])
        self.assertIsNone(failed['result'][0]['value'])
        self.assertEqual(failed['keys'],result['keys'])
        model = Store(); model.write(state()); model.write(state(round=1),True)
        new = state(round=1,points=500)
        result = self.sequence([{'op':'plan','state':new,'pending':True}],tokens(model.keys))
        plan = [(x['key'],x['value']) for x in result['result'][0]['value']]
        for cut in range(len(plan)+1):
            keys = tokens(model.keys); keys.update(plan[:cut])
            result = self.sequence([{'op':'read','map':fixture_key('zm_test')}],keys)
            self.assertEqual(result['result'][0]['value'],state())

    def test_gsc_key_pool_matches_installer_and_only_setdvar(self):
        from savequit_contract import LATENCY_MOD_POINTS, PROFILE_KEYS
        self.assertEqual(set(self.run_gsc(op='keyset')['result']),set(declarations()))
        actions = []
        for i in range(SLOTS+3):
            actions += [{'op':'write','state':state('custom_'+str(i))},
                        {'op':'destroy','map':fixture_key('custom_'+str(i))}]
        result = self.sequence(actions)
        self.assertEqual(len(result['keys']),3+2*MAX_CHUNKS)
        # Storage, two intent sites, and the explicitly declared diagnostics.
        # One console command site, the PC flush. The opt-in latency timeline is
        # a separate diagnostic writer: every one of its keys is a lab dvar
        # declared by install_save_keys.py --latency-probe, never a save key.
        latency = (ROOT / 'mod/_savequit_latency.gsc').read_text()
        # The helper stamps through one first-wins function: the point keys are
        # the arguments of stamp(), and stamp() itself writes the value it is
        # given, so no key is written anywhere else in the file.
        latency_writes = re.findall(r'\bstamp\(\s*"([^"]+)"', latency)
        self.assertEqual(sorted(latency_writes), sorted(LATENCY_MOD_POINTS))
        self.assertEqual(latency.count('setdvar('), 1,
                         'a latency point writes outside the first-wins helper')
        self.assertNotIn('println(', latency.lower())
        sources = '\n'.join(p.read_text() for p in (ROOT/'mod').glob('_savequit_*.gsc')
                            if p.name != '_savequit_latency.gsc')
        self.assertNotIn('println(',sources.lower())
        # +1: the position probe's one diagnostic line (POSITION_DIAG_KEY).
        # +1: the drop-in declaration's readiness flip (sq_ready "d" -> "1").
        self.assertEqual(sources.count('setdvar('), 3 + len(PROFILE_KEYS) + 1 + 1)
        declare = (ROOT / 'mod/_savequit_declare.gsc').read_text()
        self.assertEqual(declare.count('setdvar('), 1)
        self.assertIn('setdvar( "sq_ready", "1" )', declare)
        position = (ROOT / 'mod/_savequit_position.gsc').read_text()
        self.assertEqual(position.count('setdvar('), 1)
        self.assertIn('setdvar("sq_diag_position",', position)
        profile = (ROOT / 'mod/_savequit_store.gsc').read_text()
        for key in PROFILE_KEYS:
            self.assertIn(f'setdvar("{key}",', profile)
        self.assertIn('setdvar( "sq_intent", key )', (ROOT/'mod/_savequit_provider.gsc').read_text())
        # The PC flush, plus the drop-in declaration's one `exec t6sq_declare`.
        self.assertEqual(sources.count('cmdexec('),2)
        self.assertIn('cmdexec( "exec t6sq_declare" )', declare)
        runtime = (ROOT/'mod/_savequit_main.gsc').read_text()
        self.assertIn('setdvar( "sq_intent", "" )',runtime)
        self.assertIn('cmdexec( "writeconfig" )',runtime)

    # --- integration seams -------------------------------------------------

    def test_gsc_installer_declares_the_launch_intent(self):
        """The deferred in-world choice writes sq_intent for the next launch.

        The port only flushes declared archived dvars, so an undeclared
        sq_intent would silently drop the answer on Android while working on
        PC. It belongs to the installer block, not to the slot pool.
        """
        from savequit_contract import install_declarations, declarations, INTENT_KEY
        block = install_declarations()
        self.assertIn(INTENT_KEY, block)
        self.assertEqual(block[INTENT_KEY], '')
        self.assertNotIn(INTENT_KEY, declarations())
        source = (ROOT / 'mod/_savequit_integration.gsc').read_text()
        self.assertIn('getdvar( "' + INTENT_KEY + '" )', source)

    def test_gsc_installer_marker_matches_runtime(self):
        from savequit_contract import install_declarations, READY_KEY, READY_VALUE
        block = install_declarations()
        self.assertEqual(block[READY_KEY], READY_VALUE)
        self.assertTrue(READY_VALUE)
        self.assertNotIn(READY_KEY, declarations())
        source = (ROOT / 'mod/_savequit_integration.gsc').read_text()
        self.assertIn('getdvar( "' + READY_KEY + '" )', source)
        self.assertIn('"' + READY_VALUE + '"', source)

    def test_gsc_json_and_diag_fail_are_never_in_one_script(self):
        """json::fail returns undefined, diag::fail returns 0; both are load-bearing."""
        import re
        sources = {p.stem: p.read_text() for p in sorted((ROOT / 'mod').glob('*.gsc'))}
        includes = {}
        for name, text in sources.items():
            includes[name] = [m.rsplit('\\', 1)[-1].rsplit('/', 1)[-1]
                              for m in re.findall(r'#include\s+(\S+);', text)]
        for name in sources:
            seen, todo = set(), [name]
            while todo:
                current = todo.pop()
                for child in includes.get(current, []):
                    if child not in seen:
                        seen.add(child)
                        todo.append(child)
            self.assertFalse({'_savequit_json', '_savequit_diag'} <= seen,
                             name + ' pulls in both fail() definitions')

    def test_gsc_sources_emit_no_developer_prints(self):
        # Strip comments: the ban is on calls, not on naming the constraint.
        code = ''
        for path in sorted((ROOT / 'mod').glob('*.gsc')):
            for line in path.read_text().splitlines():
                stripped = line.strip()
                if stripped.startswith('#') or stripped.startswith('/*'):
                    continue
                code += line.split('//', 1)[0] + '\n'
        lowered = code.lower()
        for banned in ('println(', 'printline', 'iprintln', 'printf(', 'bbprint('):
            self.assertNotIn(banned, lowered)
        # Storage writes share one site; diagnostics have declared dvars.
        # Wiring owns the intent and the PC flush. The opt-in latency timeline
        # is the only other writer, and its lab keys were pinned by
        # test_gsc_key_pool_matches_installer_and_only_setdvar.
        storage = '\n'.join(p.read_text() for p in (ROOT / 'mod').glob('_savequit_*.gsc')
                            if p.name != '_savequit_latency.gsc')
        self.assertNotIn('println(', (ROOT / 'mod/_savequit_latency.gsc').read_text().lower())
        from savequit_contract import PROFILE_KEYS
        # +1: the declared position diagnostic (savequit_contract.POSITION_DIAG_KEY).
        # +1: the drop-in declaration's readiness flip (_savequit_declare.gsc).
        self.assertEqual(storage.count('setdvar('), 3 + len(PROFILE_KEYS) + 1 + 1)
        self.assertIn('setdvar( "sq_intent", key )', (ROOT / 'mod/_savequit_provider.gsc').read_text())
        wiring = (ROOT / 'mod/_savequit_main.gsc').read_text()
        self.assertEqual(wiring.count('setdvar('), 1)
        # Two console command sites: the PC flush, and the drop-in declaration's
        # one `exec t6sq_declare` (pinned by install_declare_tests).
        self.assertEqual(storage.count('cmdexec('), 2)
        self.assertEqual((ROOT / 'mod/_savequit_declare.gsc').read_text().count('cmdexec('), 1)
        self.assertEqual(wiring.count('cmdexec('), 1)
        self.assertIn('cmdexec( "writeconfig" )', wiring)
        entry = (ROOT / 'mod/main.gsc').read_text()
        self.assertNotIn('setdvar(', entry)
        self.assertNotIn('cmdexec(', entry)
        # Five watchers (prompt and diagnostic are exclusive) plus the one-shot
        # gate re-chain after the init frame (research/script-cap-fusion.md §2.4),
        # plus the Origins device probe, which returns before its first wait off
        # zm_tomb (research/tomb-device-probe.md; pinned by tomb_probe_tests),
        # plus the drop-in declaration thread of a first launch, which arms
        # through init() once done (research/install-seamless.md §5; pinned by
        # install_declare_tests).
        self.assertEqual(entry.count('level thread '), 8)
        self.assertEqual(entry.count('level thread sq_declare_then_init();'), 1)
        self.assertEqual(entry.count('level thread scripts\\zm\\_savequit_tomb_probe::tp_start();'), 1)
        self.assertIn('if (getdvar("sq_skip_write") == "1" || getdvar("sq_diag_keys") == "-1")\n        level thread sq_watch_diag_round();', entry)

    def test_gsc_integration_seams_are_inert_without_installer(self):
        result = self.seams({'mapname': 'zm_test'},
                            ['install', 'map_start', 'round_boundary', 'final_death',
                             'voluntary_quit', 'panel_open'],
                            adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'ok'}], panel='ok')
        self.assertEqual(result['result'], [1, 0, 0, 0, 0, 1])
        self.assertEqual(result['writes'], [])
        self.assertEqual(result['captured'], [])
        # The panel seam stays callable so its provider can say "not installed";
        # it is the provider's job to read available().
        self.assertEqual(result['panel'], [1])
        # Save & Quit must not leave on failed confirmation; stock Quit is untouched.
        self.assertEqual(result['exits'], [])

    def test_gsc_integration_seams_are_inert_without_intent(self):
        # An unanswered intent must not overwrite a save that already exists.
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', mapname='zm_test')
        result = self.seams(keys, ['map_start', 'round_boundary', 'final_death'],
                            adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'ok'}])
        self.assertEqual(result['result'], [0, 0, 0])
        self.assertEqual(result['writes'], [])
        self.assertEqual(result['captured'], [])

    def test_gsc_first_save_needs_no_intent(self):
        # The deadlock guard: with no save for this map there is nothing to
        # protect, so the first boundary writes without asking anything.
        keys = {'sq_ready': '1', 'mapname': 'zm_test'}
        result = self.seams(keys, ['round_boundary'], round_number=1,
                            adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'ok'}])
        self.assertEqual(result['result'], [1])
        self.assertTrue(result['writes'])
        self.assertEqual(result['captured'], ['round_boundary'])

    def test_gsc_a_fresh_run_keeps_saving_without_an_intent(self):
        # The unanswered-intent guard protects a save that pre-existed the level,
        # not the one this run wrote. A fresh map never asks, so its intent stays
        # "none"; if that gagged the later boundaries, the first run would stop at
        # round 2 and the inter-round window would never arm again.
        keys = {'sq_ready': '1', 'mapname': 'zm_test'}
        result = self.seams(keys, ['round_boundary', 'round_boundary', 'round_boundary'],
                            round_number=1,
                            adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'ok'}])
        self.assertEqual(result['result'], [1, 1, 1])
        self.assertEqual(result['captured'], ['round_boundary'] * 3)
        self.assertTrue(result['writes'])
        # The same level still refuses to overwrite a save it did not write.
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        foreign = self.seams(dict(seeded['keys'], sq_ready='1', mapname='zm_test'),
                             ['round_boundary'], adapters=[{'capture': 'ok'}])
        self.assertEqual(foreign['result'], [0])
        self.assertEqual(foreign['writes'], [])

    def test_gsc_integration_unknown_intent_is_inert(self):
        keys = {'sq_ready': '1', 'sq_intent': 'bogus', 'mapname': 'zm_test'}
        result = self.seams(keys, ['map_start', 'round_boundary'])
        self.assertEqual(result['result'], [0, 0])
        self.assertEqual(result['writes'], [])

    def test_gsc_integration_without_saving_preserves_an_existing_save(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', sq_intent='new_nosave', mapname='zm_test')
        result = self.seams(keys, ['map_start', 'round_boundary', 'final_death'])
        self.assertEqual(result['result'], [0, 0, 0])
        self.assertEqual(result['writes'], [])
        read = self.sequence([{'op': 'read', 'map': fixture_key('zm_test')}], keys)
        self.assertEqual(read['result'][0]['value'], state())

    def test_initialized_gate_refreshes_stale_launch_and_finds_choice(self):
        # zm_factory now owns the dlc5 extension (research/dlc5-adapter.md);
        # this case needs a usermap identity outside every registry row.
        launch = {'asset': 'zm_custom_test', 'mode': 'zclassic', 'location': 'default'}
        saved = state('zm_custom_test', launch=launch)
        seeded = self.sequence([{'op': 'write', 'state': saved}])
        keys = dict(seeded['keys'], sq_ready='1', mapname='zm_custom_test', sq_intent='resume')
        for stale in (dict(launch, location='rooftop'),
                      dict(launch, asset='zm_highrise', location='rooftop'), launch):
            result = self.run_gsc(op='seams', keys=keys, raw_launch=True, state=saved,
                                 launch_dvars={'ui_zm_mapstartlocation': 'default'},
                                 adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'ok'}],
                                 actions=[{'op': 'launch_cache', 'value': stale},
                                          'refresh_launch', 'slot_key', 'save_row', 'map_start'])
            self.assertEqual(result['result'][1], launch)
            self.assertEqual(result['result'][2], '14_zm_custom_test_8_zclassic_7_default')
            self.assertIsNotNone(result['result'][3], 'the choice must find the saved row')
            self.assertEqual(result['result'][4], 1)
            self.assertEqual(result['restored'], [saved])

    def test_map_start_itself_replaces_early_same_asset_tuple(self):
        # zm_factory now owns the dlc5 extension (research/dlc5-adapter.md);
        # this case needs a usermap identity outside every registry row.
        launch = {'asset': 'zm_custom_test', 'mode': 'zclassic', 'location': 'default'}
        saved = state('zm_custom_test', launch=launch)
        seeded = self.sequence([{'op': 'write', 'state': saved}])
        result = self.run_gsc(op='seams', raw_launch=True, state=saved,
                             keys=dict(seeded['keys'], sq_ready='1', sq_intent='resume', mapname='zm_custom_test'),
                             launch_dvars={'ui_zm_mapstartlocation': 'default'},
                             adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'ok'}],
                             actions=[{'op': 'launch_cache', 'value': dict(launch, location='rooftop')},
                                      'map_start', 'slot_key'])
        self.assertEqual(result['result'][1:], [1, '14_zm_custom_test_8_zclassic_7_default'])
        self.assertEqual(result['restored'], [saved])

    def test_foreign_asset_cache_is_rejected_by_slot_key(self):
        result = self.run_gsc(op='seams', raw_launch=True,
                             keys={'sq_ready': '1', 'mapname': 'zm_factory'},
                             launch_dvars={'ui_zm_mapstartlocation': 'factory'},
                             actions=[{'op': 'launch_cache', 'value': {
                                 'asset': 'zm_highrise', 'mode': 'zclassic', 'location': 'rooftop'}}, 'slot_key'])
        self.assertEqual(result['result'][1], '10_zm_factory_8_zclassic_7_factory')

    def test_gsc_integration_resume_restore_save_destroy(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', sq_intent='resume', mapname='zm_test')
        result = self.seams(keys, ['map_start', 'round_boundary', 'saves', 'final_death'],
                            round_number=24, status=True,
                            adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'ok'}])
        self.assertEqual(result['result'][0], 1)
        self.assertEqual(result['restored'], [state()])
        self.assertEqual(result['result'][2][0]['map'], fixture_key('zm_test'))
        self.assertEqual(result['result'][2][0]['round'], 23)
        self.assertTrue(result['status']['restored'])
        self.assertEqual(result['result'][3], 1)
        read = self.sequence([{'op': 'read', 'map': fixture_key('zm_test')}], result['keys'])
        self.assertIsNone(read['result'][0]['value'])

    def test_gsc_integration_resume_without_save_does_not_restore(self):
        keys = {'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_test'}
        result = self.seams(keys, ['map_start'], adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'ok'}])
        self.assertEqual(result['result'], [0])
        self.assertEqual(result['restored'], [])
        self.assertEqual(result['writes'], [])
        self.assertIn('no committed save', result['error'])

    def test_new_game_start_and_death_leave_old_save_untouched(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        for intent in ('new_replace', 'new_nosave'):
            for end in ([], ['final_death']):
                with self.subTest(intent=intent, end=end):
                    keys = dict(seeded['keys'], sq_ready='1', sq_intent=intent, mapname='zm_test')
                    result = self.seams(keys, ['map_start'] + end, round_number=1,
                                        adapters=[{'capture': 'ok', 'restore': 'ok'}])
                    self.assertEqual(result['captured'], [])
                    self.assertEqual(result['restored'], [])
                    self.assertEqual(result['flushes'], [])
                    self.assertEqual(result['payloadWrites'], 0)
                    self.assertEqual(result['writes'], [])
                    read = self.sequence([{'op': 'read', 'map': fixture_key('zm_test')}], result['keys'])
                    self.assertEqual(read['result'][0]['value'], state())

    def test_replacing_run_first_boundary_replaces_generation_once(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', sq_intent='new_replace', mapname='zm_test')
        fresh = state(round=2, points=500)
        saved = self.seams(keys, ['map_start', 'round_boundary', 'saves'], round_number=2,
                           adapters=[{'capture': 'ok'}], value=fresh)
        self.assertEqual(saved['result'][:2], [0, 1])
        self.assertEqual(saved['payloadWrites'], 1)
        self.assertEqual(saved['storeEvents'], ['write'])
        normal_keys = dict(seeded['keys'], sq_ready='1', sq_intent='resume', mapname='zm_test')
        normal = self.seams(normal_keys, ['round_boundary'], round_number=2,
                            adapters=[{'capture': 'ok'}], value=fresh)
        self.assertEqual(len(saved['writes']), len(normal['writes']))
        self.assertEqual(saved['writes'], normal['writes'])
        invalid = state()
        del invalid['points']
        failed = self.seams(keys, ['map_start', 'round_boundary'], round_number=2,
                            adapters=[{'capture': 'ok'}], value=invalid)
        self.assertEqual(failed['result'], [0, 0])
        self.assertEqual(self.sequence([{'op': 'read', 'map': fixture_key('zm_test')}],
                                       failed['keys'])['result'][0]['value'], state())
        self.assertEqual(len(saved['result'][2]), 1)
        read = self.sequence([{'op': 'read', 'map': fixture_key('zm_test')}], saved['keys'])
        self.assertEqual(read['result'][0]['value'], fresh)

    def test_gsc_integration_voluntary_quit_flushes_without_writing(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', sq_intent='resume', mapname='zm_test')
        result = self.seams(keys, ['voluntary_quit'], round_number=5,
                            adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'ok'}])
        self.assertEqual(result['result'], [1])
        self.assertEqual(result['writes'], [])
        self.assertEqual(result['captured'], [])
        self.assertEqual(result['flushes'], ['flush'])
        self.assertEqual(result['exits'], ['exitlevel'])
        read = self.sequence([{'op': 'read', 'map': fixture_key('zm_test')}], keys)
        self.assertEqual(read['result'][0]['value'], state())

    def test_gsc_integration_panel_provider_receives_state(self):
        keys = {'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_test'}
        result = self.seams(keys, ['panel_open', 'panel_close'], panel='ok')
        self.assertEqual(result['result'], [1, 1])
        self.assertEqual(result['panel'], [1, 0])
        self.assertEqual(self.seams(keys, ['panel_open'])['result'], [0])

    # --- wiring (main.gsc / _savequit_main.gsc) -------------------------

    def test_gsc_arm_installs_nothing_without_installer(self):
        result = self.seams({}, ['arm', 'arm'], round_number=1, previous_wait=True)
        self.assertEqual(result['result'], [0, 0])
        self.assertEqual(result['writes'], [])
        self.assertEqual(result['previous_calls'], 0)
        self.assertEqual(result['keys'], {})
        self.assertEqual(result['flushes'], [])

    def test_gsc_arm_chains_the_wait_callback_once(self):
        keys = {'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_test'}
        result = self.seams(keys, ['arm', 'arm', 'map_start_hold', 'flusher'],
                            round_number=5, previous_wait=True, players=SOLO,
                            adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'ok'}])
        self.assertEqual(result['result'][0], 1)
        self.assertEqual(result['result'][1], 1)     # idempotent, second arming
        self.assertEqual(result['previous_calls'], 1)
        self.assertEqual(result['writes'], [['sq_intent', '']])
        self.assertEqual(result['flushes'], ['writeconfig'])
        self.assertEqual(result['spawned'], 0)

    def test_gsc_port_has_no_console_flush(self):
        keys = {'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_test',
                't6r_modspath': '/sdcard/BO2'}
        result = self.seams(keys, ['arm', 'flusher'], round_number=2)
        self.assertEqual(result['result'], [1, 0])
        self.assertEqual(result['flushes'], [])

    # --- match end: stock quit vs game over ------------------------------

    def test_gsc_stock_menu_quit_keeps_the_save(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', sq_intent='resume',
                    mapname='zm_test')
        result = self.seams(keys, ['final_death'], round_number=5, host_ended=1)
        self.assertEqual(result['result'], [0])
        self.assertEqual(result['keys'], keys)
        self.assertEqual(result['error'], '')
        read = self.sequence([{'op': 'read', 'map': fixture_key('zm_test')}], keys)
        self.assertEqual(read['result'][0]['value'], state())
        self.assertIn('voluntary end', ' '.join(result['trace']))

    def test_gsc_game_over_still_destroys_the_save(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', sq_intent='resume',
                    mapname='zm_test')
        result = self.seams(keys, ['final_death'], round_number=5)
        self.assertEqual(result['result'], [1])
        read = self.sequence([{'op': 'read', 'map': fixture_key('zm_test')}], result['keys'])
        self.assertIsNone(read['result'][0]['value'])

    def test_fresh_run_game_over_destroys_its_written_save(self):
        keys = {'sq_ready': '1', 'sq_intent': 'none', 'mapname': 'zm_test'}
        result = self.seams(keys, ['round_boundary', 'final_death'], round_number=5,
                            adapters=[{'capture': 'ok'}], value=state(round=5))
        self.assertEqual(result['result'], [1, 1])
        read = self.sequence([{'op': 'read', 'map': fixture_key('zm_test')}], result['keys'])
        self.assertIsNone(read['result'][0]['value'])

    def test_lifecycle_down_revive_and_process_kill_have_no_storage_hook(self):
        # A wiring check, not a simulation of engine notifications: only match
        # end reaches final_death. Down/revive and OS termination install none.
        source = (ROOT / 'mod/main.gsc').read_text()
        code = '\n'.join(line.split('//', 1)[0] for line in source.splitlines())
        self.assertEqual(code.count('::sq_on_end_game()'), 1)
        self.assertIn('level waittill( "end_game" );', code)
        for event in ('player_downed', 'revive', 'disconnect', 'killed_player'):
            self.assertNotIn('waittill( "' + event + '"', code)
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', sq_intent='resume', mapname='zm_test')
        idle = self.seams(keys, ['install', 'active'])
        self.assertEqual(idle['keys'], keys)
        self.assertEqual(idle['writes'], [])

    def test_lifecycle_false_host_flag_and_keep_do_not_protect_real_death(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', sq_intent='resume', mapname='zm_test')
        for flag in (0, False):
            result = self.seams(keys, ['keep_save', 'on_end_game', 'saves'],
                                host_ended=flag, round_number=23)
            self.assertEqual(result['result'], [1, 1, []])
            self.assertIn('death: save destroyed', result['trace'])

    def test_lifecycle_confirmed_quit_survives_end_game_and_restart(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', sq_intent='resume', mapname='zm_test')
        for actions, extra in ((['voluntary_quit', 'on_end_game'], {}),
                               (['on_end_game'], {'host_ended': 1})):
            result = self.seams(keys, actions, **extra)
            self.assertEqual(result['writes'], [])
            restarted = self.sequence([{'op': 'read', 'map': fixture_key('zm_test')}], result['keys'])
            self.assertEqual(restarted['result'][0]['value'], state())

    def test_lifecycle_failed_quit_does_not_protect_subsequent_game_over(self):
        keys = {'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_test'}
        result = self.seams(keys, ['voluntary_quit', 'on_end_game'])
        self.assertEqual(result['result'][0], 0)
        self.assertEqual(result['exits'], [])
        self.assertIn('death: save destroyed', result['trace'])
        self.assertNotIn('death: voluntary end, save kept', result['trace'])

    def test_lifecycle_corrupt_boundary_refuses_confirmation_and_exit(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', sq_intent='resume', mapname='zm_test')
        keys['sq_slot00_c0'] = ''
        result = self.seams(keys, ['entry_arm', 'entry_poll', 'entry_confirm', 'voluntary_quit'],
                            panel='ok', players=[{'origin': [0, 0, 0]}], buttons=[1], status=True)
        self.assertEqual(result['result'], [1, 1, 0, 0])
        self.assertTrue(result['status']['entry_open'])
        self.assertEqual(result['panel'], [1])
        self.assertEqual(result['exits'], [])
        self.assertIn('boundary save unreadable', result['error'])

    def test_lifecycle_round_one_replace_requires_new_boundary_save(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        for previous in ('missing', 'corrupt', 'valid'):
            with self.subTest(previous=previous):
                keys = {} if previous == 'missing' else dict(seeded['keys'])
                if previous == 'corrupt':
                    keys['sq_slot00_c0'] = ''
                keys.update(sq_ready='1', sq_intent='new_replace', mapname='zm_test')
                result = self.seams(keys, ['map_start', 'entry_arm', 'entry_poll',
                                          'entry_confirm', 'voluntary_quit'],
                                    round_number=1, panel='ok', status=True,
                                    players=[{'origin': [0, 0, 0]}], buttons=[1],
                                    adapters=[{'capture': 'ok'}])
                allowed = previous == 'valid'
                self.assertEqual(result['result'][-2:], [int(allowed)] * 2)
                self.assertEqual(bool(result['quitting']), allowed)
                self.assertEqual(result['exits'], ['exitlevel'] if allowed else [])
                self.assertEqual(bool(result['status']['entry_open']), not allowed)
                self.assertEqual(result['panel'], [1, 0] if allowed else [1])
                if allowed:
                    read = self.sequence([{'op': 'read', 'map': fixture_key('zm_test')}], result['keys'])
                    self.assertEqual(read['result'][0]['value'], state())
                else:
                    self.assertIn('boundary save unreadable', result['error'])
                    self.assertEqual(result['flushes'], [])

    # --- intent decided in game (SPEC §3.2) ------------------------------

    def test_gsc_panel_can_set_the_intent_before_the_gate(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', mapname='zm_test')
        result = self.seams(keys, ['install', {'op': 'set_intent', 'value': 'resume'},
                                   'map_start'], round_number=5,
                            adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'ok'}])
        self.assertEqual(result['result'], [1, 1, 1])
        self.assertEqual(result['restored'], [state()])

    def test_gsc_intent_after_the_gate_is_refused(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', mapname='zm_test')
        result = self.seams(keys, ['map_start',
                                   {'op': 'set_intent', 'value': 'new_replace'},
                                   'round_boundary', 'saves'],
                            round_number=1, status=True,
                            adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'ok'}])
        self.assertEqual(result['result'][:3], [0, 0, 0])
        self.assertEqual(len(result['result'][3]), 1, 'the seeded save is listed')
        self.assertEqual(result['writes'], [])
        self.assertFalse(result['status']['late'])
        self.assertEqual(result['status']['intent'], 'none')
        self.assertFalse(result['status']['intent_decidable'])

    def test_gsc_unknown_intent_value_is_refused(self):
        keys = {'sq_ready': '1', 'mapname': 'zm_test'}
        result = self.seams(keys, [{'op': 'set_intent', 'value': 'bogus'}])
        self.assertEqual(result['result'], [0])
        self.assertIn('unknown value', result['error'])

    # --- map key ---------------------------------------------------------

    def test_gsc_map_key_falls_back_to_level_script(self):
        keys = {'sq_ready': '1', 'sq_intent': 'resume'}
        result = self.seams(keys, ['map_start'], round_number=3, status=True,
                            script='ZM_Test')
        self.assertEqual(result['status']['map'], 'zm_test')

    def test_gsc_empty_or_invalid_map_key_leaves_the_level_stock(self):
        for mapname, script in (('', None), ('x;quit', None), ('', 'not a map')):
            with self.subTest(mapname=mapname, script=script):
                keys = {'sq_ready': '1', 'sq_intent': 'resume'}
                if mapname:
                    keys['mapname'] = mapname
                result = self.seams(keys, ['map_start', 'round_boundary'],
                                    round_number=3, script=script,
                                    adapters=[{'capture': 'ok'}])
                self.assertEqual(result['result'], [0, 0])
                self.assertEqual(result['writes'], [])
                self.assertEqual(result['status'] if result['status'] else None,
                                 None)

    def test_gsc_store_with_undefined_identity_is_inert(self):
        keys = {'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_test'}
        result = self.seams(keys, ['map_start', 'round_boundary'], round_number=3,
                            status=True, undefined_keys=['sq_slot00_id'])
        self.assertEqual(result['result'], [0, 0])
        self.assertFalse(result['status']['available'])
        self.assertEqual(result['writes'], [])

    # --- restore is all or nothing ---------------------------------------

    def test_gsc_restore_refusal_writes_nothing(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', sq_intent='resume',
                    mapname='zm_test')
        refused = self.seams(keys, ['map_start'], round_number=5,
                             adapters=[{'validate': 'fail', 'restore': 'ok'}])
        self.assertEqual(refused['result'], [0])
        self.assertEqual(refused['restored'], [])
        self.assertIn('validation', refused['error'])
        self.assertEqual(refused['world'], state())

    def test_gsc_late_intent_preserves_active_lifecycle(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', mapname='zm_test')
        result = self.seams(keys, [
            {'op': 'set_intent', 'value': 'resume'}, 'map_start',
            {'op': 'set_intent', 'value': 'new_nosave'}, 'active',
            'round_boundary', 'final_death', 'saves'], round_number=5,
            status=True, adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'ok'}])
        self.assertEqual(result['result'], [1, 1, 0, 1, 1, 1, []])
        self.assertEqual(result['status']['intent'], 'resume')
        self.assertFalse(result['status']['disabled'])
        self.assertFalse(result['status']['late'])
        read = self.sequence([{'op': 'read', 'map': fixture_key('zm_test')}], result['keys'])
        self.assertIsNone(read['result'][0]['value'])

    def test_gsc_restore_rolls_back_world_mutation(self):
        before = state(points=42, round=5)
        result = self.seams({'sq_ready': '1', 'mapname': 'zm_test'},
                            ['apply_restore'], restore_world=before,
                            adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'partial'}])
        self.assertEqual(result['result'], [0])
        self.assertEqual(result['world'], before)
        self.assertEqual(result['restored'], [state(), before])
        self.assertIn('apply exploded; rollback succeeded', result['error'])
        self.assertEqual(result['writes'], [])

    def test_gsc_restore_requires_validation_and_snapshot(self):
        for spec, diagnostic in (
                ({'capture': 'ok', 'restore': 'partial'}, 'validation required'),
                ({'validate': 'ok', 'restore': 'partial'}, 'capture required'),
                ({'capture': 'ok', 'pre_restore': 'absent', 'validate': 'ok',
                  'restore': 'partial'}, 'snapshot absent')):
            with self.subTest(spec=spec):
                before = state(points=42)
                result = self.seams({'sq_ready': '1', 'mapname': 'zm_test'},
                                    ['apply_restore'], restore_world=before, adapters=[spec])
                self.assertEqual(result['result'], [0])
                self.assertEqual(result['world'], before)
                self.assertEqual(result['restored'], [])
                self.assertIn(diagnostic, result['error'])

    def test_gsc_failed_rollback_is_terminal_and_disarms_entry(self):
        keys = {'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_test'}
        result = self.seams(keys, [
            {'op': 'entry_arm', 'map': 'zm_test'}, 'entry_poll',
            'apply_restore', 'active', 'round_boundary', 'apply_restore',
            {'op': 'entry_arm', 'map': 'zm_test'}],
            restore_world=state(points=42), status=True, panel='ok',
            players=[{'origin': [0, 0, 0]}], buttons=[1],
            adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'rollback_fail'}])
        self.assertEqual(result['result'], [1, 1])
        self.assertTrue(result['suspended'])
        self.assertEqual(result['exits'], ['exitlevel'])
        self.assertTrue(result['status']['restore_failed'])
        self.assertEqual(len(result['restored']), 2)
        self.assertIn('apply exploded; rollback failed: rollback exploded; unrecoverable',
                      ' '.join(result['trace']))
        self.assertFalse(result['status']['entry_armed'])
        self.assertEqual(result['panel'], [1, 0])
        self.assertEqual(result['writes'], [])

    def test_gsc_successful_rollback_releases_gate_only_with_initial_world(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', sq_intent='resume',
                    mapname='zm_test')
        before = state(points=42)
        result = self.seams(keys, ['arm', 'map_start_hold'],
                            restore_world=before, status=True, players=SOLO,
                            adapters=[{'capture': 'ok', 'validate': 'ok',
                                       'restore': 'partial'}])
        self.assertEqual(result['world'], before)
        self.assertEqual(result['result'], [1, 0])
        self.assertFalse(result['suspended'])
        self.assertEqual(result['exits'], [])
        self.assertIn('rollback succeeded', result['error'])
        self.assertFalse(result['status']['restored'])

    def test_gsc_failed_rollback_never_releases_map_start_gate(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', sq_intent='resume',
                    mapname='zm_test')
        before = state(points=42)
        result = self.seams(keys, ['arm', 'map_start_hold', 'round_boundary'],
                            restore_world=before, status=True, players=SOLO,
                            adapters=[{'capture': 'ok', 'validate': 'ok',
                                       'restore': 'rollback_fail', 'exit': 'ok'}])
        self.assertNotEqual(result['world'], before)
        self.assertEqual(result['result'], [1])  # Gate never returned.
        self.assertTrue(result['suspended'])
        self.assertEqual(result['exits'], ['exitlevel'])  # No adapter override.
        self.assertEqual(result['writes'], [['sq_intent', '']])
        self.assertIn('exiting level; round gate held', result['error'])
        self.assertFalse(result['status']['restored'])

    # --- in-world save entry (SPEC §3.3) ----------------------------------

    def test_gsc_entry_is_armed_at_the_boundary_and_debounces_the_press(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', sq_intent='resume',
                    mapname='zm_test')
        result = self.seams(keys, ['map_start', 'round_boundary', 'entry_poll',
                                   'entry_poll', 'entry_poll', 'entry_poll'],
                            round_number=5, panel='ok',
                            players=[{'origin': [0, 0, 0]}],
                            buttons=[1, 1, 0, 1],
                            adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'ok'}])
        self.assertEqual(result['result'][0], 1)      # map_start restores
        self.assertEqual(result['result'][1], 1)      # boundary writes
        self.assertEqual(result['spawned'], 1)
        self.assertEqual(result['result'][2:], [1, 0, 0, 0])
        self.assertEqual(result['panel'], [1])
        self.assertEqual(result['status'] if result['status'] else None, None)

    def test_gsc_entry_does_nothing_without_a_player_or_a_provider(self):
        keys = {'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_test'}
        no_player = self.seams(keys, ['round_boundary', 'entry_poll'],
                                round_number=2, adapters=[{'capture': 'ok'}])
        self.assertEqual(no_player['result'], [1, 0])
        self.assertEqual(no_player['spawned'], 0)
        no_provider = self.seams(keys, ['round_boundary', 'entry_poll'],
                                 round_number=2, players=[{'origin': [0, 0, 0]}],
                                 buttons=[1], status=True,
                                 adapters=[{'capture': 'ok'}])
        self.assertEqual(no_provider['result'], [1, 0])
        self.assertEqual(no_provider['spawned'], 1)
        self.assertEqual(no_provider['panel'], [])
        self.assertEqual(no_provider['status']['entry_open'], 0)

    def test_gsc_entry_confirm_requires_release_before_reopening(self):
        keys = {'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_test'}
        result = self.seams(keys, ['round_boundary', 'entry_poll', 'entry_confirm',
                                  'entry_poll', 'entry_poll', 'entry_poll'],
                            panel='ok', players=[{'origin': [0, 0, 0]}],
                            buttons=[1, 1, 0, 1], adapters=[{'capture': 'ok'}])
        self.assertEqual(result['result'], [1, 1, 1, 0, 0, 1])
        self.assertEqual(result['panel'], [1, 0, 1])

    def test_gsc_entry_rearm_closes_provider(self):
        keys = {'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_test'}
        result = self.seams(keys, ['round_boundary', 'entry_poll',
                                  {'op': 'entry_arm', 'map': 'zm_test'}],
                            panel='ok', players=[{'origin': [0, 0, 0]}],
                            buttons=[1], adapters=[{'capture': 'ok'}], status=True)
        self.assertEqual(result['panel'], [1, 0])
        self.assertEqual(result['status']['entry_open'], 0)

    def test_gsc_entry_confirm_keeps_the_save_and_stays_in_game(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', sq_intent='resume',
                    mapname='zm_test')
        result = self.seams(keys, ['map_start', 'round_boundary', 'entry_confirm'],
                            round_number=6, panel='ok',
                            players=[{'origin': [0, 0, 0]}],
                            adapters=[{'capture': 'ok', 'validate': 'ok', 'restore': 'ok'}],
                            status=True)
        self.assertEqual(result['result'][-1], 1)
        self.assertEqual(result['flushes'], ['flush', 'flush'])
        self.assertEqual(result['exits'], [])
        self.assertEqual(result['panel'], [0])
        self.assertFalse(result['status']['entry_open'])
        read = self.sequence([{'op': 'read', 'map': fixture_key('zm_test')}], result['keys'])
        self.assertEqual(read['result'][0]['value']['map'], 'zm_test')

    def test_gsc_status_exposes_the_trace_and_the_intent_window(self):
        keys = {'sq_ready': '1', 'mapname': 'zm_test'}
        result = self.seams(keys, ['install', 'map_start'], round_number=2,
                            status=True)
        self.assertTrue(result['status']['trace'])
        self.assertFalse(result['status']['intent_decidable'])
        self.assertIn('install: pc zm_test none', result['status']['trace'][0])

    def test_gsc_integration_listing_isolates_a_stale_index(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        keys = dict(seeded['keys'], sq_ready='1', sq_intent='resume', mapname='zm_test')
        # The committed marker points at bank 0; index it under bank 1 instead.
        keys['sq_slot00_meta'] = write_call('sq_slot00_meta', json.dumps({
            '1': {'map': fixture_key('zm_test'), 'round': 23, 'timestamp': 0, 'character': '',
                  'generation': 1}}))[2]
        result = self.seams(keys, ['saves'])
        self.assertEqual(result['result'], [[]])

    def test_gsc_integration_listing_rejects_wrong_map(self):
        store = Store()
        store.write(state())
        meta = json.loads(store.keys['sq_slot00_meta'])
        meta['0']['key'] = 'zm_other'
        meta['0']['round'] = 23
        store.keys['sq_slot00_meta'] = dump(meta)
        result = self.seams(dict(tokens(store.keys), sq_ready='1'), ['saves'])
        self.assertEqual(result['result'], [[]])

    def test_frozen_v4_payload_decodes_but_is_refused_before_mutation(self):
        keys = dict(tokens(frozen_v4_keys()), sq_ready='1', sq_intent='resume', mapname='zm_test')
        # Historical decoding stays available for inspection; the replay gate is
        # separate and refuses before a payload is applied.
        read = self.sequence([{'op': 'read', 'map': 'zm_test'},
                              {'op': 'read_restore', 'map': 'zm_test'}], keys)
        self.assertIsNotNone(read['result'][0]['value'])
        self.assertEqual(read['result'][0]['error'], '')
        self.assertIsNone(read['result'][1]['value'])
        self.assertIn('revision 4', read['result'][1]['error'])
        self.assertIn('schema v9', read['result'][1]['error'])
        self.assertIn('fresh run', read['result'][1]['error'])
        # The map-start gate refuses with zero mutations: no adapter snapshot, no
        # restore call, no store write and an unchanged world.
        before = restore_world()
        out = self.run_gsc(op='seams', keys=keys, actions=['map_start'], restore_world=before)
        self.assertEqual(out['result'][0], 0)
        self.assertIn('no committed save', out['error'])
        self.assertEqual(out['writes'], [])
        self.assertEqual(out['calls'], [])
        self.assertEqual(out['world'], before)
        self.assertEqual(out['restored'], [])

    def test_v5_save_is_refused_before_mutation(self):
        keys = dict(tokens(frozen_v4_keys(revision=5)), sq_ready='1', sq_intent='resume', mapname='zm_test')
        result = self.sequence([{'op': 'read_restore', 'map': 'zm_test'}], keys)
        self.assertIsNone(result['result'][0]['value'])
        self.assertIn('revision 5 is not replayable by schema v9', result['result'][0]['error'])
        before = state()
        out = self.run_gsc(op='seams', keys=keys, actions=['map_start'], restore_world=before)
        self.assertEqual(out['result'][0], 0)
        self.assertEqual(out['world'], before)
        self.assertEqual(out['calls'], [])
        self.assertEqual(out['writes'], [])

    def test_legacy_committed_saves_are_listed_selectable_and_refuse_without_mutation(self):
        for name in ('save-v1-two-weapons.json', 'save-v2-three-weapons.json'):
            with self.subTest(fixture=name):
                fixture = json.loads((ROOT / 'tools/lib/fixtures' / name).read_text())
                keys = dict(tokens(fixture['keys']), sq_ready='1', mapname='zm_test')
                listed = self.seams(keys, ['saves'])
                self.assertEqual([r['map'] for r in listed['result'][0]], ['zm_test'])
                self.assertEqual(listed['writes'], [])
                self.assertEqual(listed['keys'], keys)
                panel = self.run_gsc(op='panel', keys=keys, events=['confirm'])
                selected = panel['result']['states'][0]
                self.assertEqual(selected['action'], 'confirm')
                self.assertEqual(selected['selected']['map'], 'zm_test')
                self.assertEqual(panel['writes'], [])
                loaded = self.sequence([{'op': 'read', 'map': selected['selected']['map']}], keys)
                saved = loaded['result'][0]['value']
                self.assertIsNotNone(saved)
                self.assertEqual(saved['solo_lives'], None)
                self.assertEqual(loaded['writes'], [])
                before = restore_world()
                refused = self.run_gsc(op='restore', state=saved, world=before, keys=keys)
                self.assertIn('Quick Revive history unavailable', refused['error'])
                self.assertIn('v1/v2', refused['error'])
                self.assertEqual(refused['calls'], [])
                self.assertEqual(refused['writes'], [])
                self.assertEqual(refused['keys'], keys)
                self.assertEqual(refused['result']['player'],
                                 {k: before['player'][k] for k in refused['result']['player']})
                # level.sq_lookup is the per-level character-table memo built by
                # the decode itself (json::char_tables, perf-audit P1): it holds
                # no save state. It is excluded by name and pinned to its shape,
                # so nothing else can hide under the exclusion.
                level = dict(refused['result']['level'])
                lookup = level.pop('sq_lookup', None)
                if lookup is not None:
                    self.assertEqual(sorted(lookup), ['b64', 'hex', 'ok', 'ord'])
                    self.assertEqual(lookup['ok'], 1)
                self.assertNotIn('sq_lookup', before['level'])
                self.assertEqual({k: v for k, v in level.items()
                                  if k != 'sq_error'}, before['level'])

    def test_gsc_integration_listing_rejects_invalid_version_fingerprint_pair(self):
        store = Store()
        store.write(state())
        head = json.loads(store.keys['sq_slot00_gen'])
        head['schema'] = 'old-schema'
        store.keys['sq_slot00_gen'] = dump(head)
        result = self.seams(dict(tokens(store.keys), sq_ready='1'), ['saves'])
        self.assertEqual(result['result'], [[]])


class InterRoundPromptTests(GSCRunner):
    """The boundary arms a window; only aim + a melee edge runs the write.

    Driven through the real `_savequit_main` seams with a mocked one-bit pad, so
    the decision under test is the shipped one. `main.gsc`'s loop shape is
    guarded separately by hud_lint (this oracle cannot schedule a thread).
    """

    keys = {'sq_ready': '1', 'sq_intent': 'new_replace', 'mapname': 'zm_test'}

    def prompt(self, events, **extra):
        request = dict(op='boundary_prompt', keys=dict(self.keys), events=events,
                       adapters=[{'capture': 'ok'}], state=state())
        request.update(extra)
        return self.run_gsc(**request)

    def test_prompt_uses_gate_cache_without_store_reads(self):
        seeded = self.sequence([{'op': 'write', 'state': state()}])
        for exists in (False, True):
            for intent in ('', 'new_replace'):
                keys = dict(seeded['keys'] if exists else {}, sq_ready='1',
                            mapname='zm_test', sq_intent=intent)
                result = self.prompt([{'arm': 1}, {'tick': 1, 'now': 15000}], keys=keys)
                self.assertEqual(result['steps'][0]['arm'], int(not exists or bool(intent)))
                self.assertEqual(result['steps'][0]['arm_reads'], [])
                self.assertFalse(result['steps'][1]['window'])

    def test_first_write_updates_cache_and_next_prompt_reads_no_store(self):
        result = self.prompt([
            {'arm': 1},
            {'tick': 1, 'now': 500, 'aim': 1, 'melee': 1, 'write': 1},
            {'arm': 1, 'now': 20000, 'melee': 0}],
            keys=dict(self.keys, sq_intent=''))
        self.assertEqual(result['steps'][1]['saved'], 1)
        self.assertEqual(result['steps'][0]['save_known'], 0)
        self.assertEqual(result['steps'][1]['save_known'], 1)
        self.assertEqual(result['steps'][2]['arm'], 1)
        self.assertEqual(result['steps'][2]['arm_reads'], [])

    def test_window_expires_without_a_gesture_and_writes_nothing(self):
        result = self.prompt([
            {'arm': 1, 'now': 0},
            {'tick': 1, 'now': 9999},
            {'tick': 1, 'now': 15000},
            {'tick': 1, 'now': 15500}])
        steps = result['steps']
        self.assertEqual(steps[0]['arm'], 1)
        self.assertTrue(steps[0]['window'])
        self.assertEqual(steps[0]['status'], 'prompt')
        self.assertEqual(steps[0]['text'], 'AIM + MELEE TO SAVE')
        self.assertEqual(steps[0]['until'], 15000)
        self.assertEqual(steps[1]['tick'], 0)
        self.assertTrue(steps[1]['window'])
        self.assertEqual(steps[2]['tick'], -1)
        self.assertFalse(steps[2]['window'])
        self.assertFalse(steps[2]['panel'])
        self.assertEqual(steps[2]['status'], None)
        self.assertEqual(steps[2]['text'], '')
        self.assertEqual(steps[3]['tick'], 0, 'a disarmed window stays inert')
        for step in steps:
            self.assertEqual(step['writes'], 0)
            self.assertEqual(step['armed'], 0, 'no write arms the entry')
            self.assertEqual(step['invulnerable'], 0,
                             'the protection belongs to the real write only')
        self.assertEqual(result['writes'], [])
        self.assertIsNone(result['confirmation'])

    def test_confirmed_gesture_runs_the_write_exactly_once(self):
        result = self.prompt([
            {'arm': 1, 'now': 0},
            {'tick': 1, 'now': 500, 'aim': 1, 'melee': 1, 'write': 1},
            {'tick': 1, 'now': 600, 'aim': 1, 'melee': 1, 'write': 1},
            {'tick': 1, 'now': 700, 'aim': 1, 'melee': 1, 'write': 1}])
        steps = result['steps']
        self.assertEqual(steps[1]['tick'], 1)
        self.assertEqual(steps[1]['saved'], 1)
        self.assertGreater(steps[1]['writes'], 0)
        self.assertEqual(steps[1]['armed'], 1, 'a published save arms the entry')
        self.assertEqual(steps[1]['invulnerable'], 1,
                         'the write path still protects the player')
        confirmation = result['confirmation']
        self.assertEqual(confirmation['ok'], 1)
        self.assertEqual(confirmation['text'], 'ROUND 23 SAVED')
        self.assertEqual(confirmation['starts'], 10500,
                         'the notice waits for the ten-second save banner')
        published = steps[1]['writes']
        for step in steps[2:]:
            self.assertEqual(step['tick'], 0, 'the window is gone after the confirm')
            self.assertIsNone(step['saved'])
            self.assertEqual(step['writes'], published)
        self.assertEqual(len([row for row in result['writes']
                              if str(row[0]).startswith('sq_slot')]), published)

    def test_aim_alone_never_confirms(self):
        result = self.prompt([
            {'arm': 1, 'now': 0},
            {'tick': 1, 'now': 100, 'aim': 1, 'write': 1},
            {'tick': 1, 'now': 200, 'aim': 1, 'write': 1},
            {'tick': 1, 'now': 300, 'aim': 0, 'write': 1}])
        self.assertEqual([step['tick'] for step in result['steps'][1:]], [0, 0, 0])
        self.assertEqual(result['writes'], [])
        self.assertIsNone(result['confirmation'])

    def test_melee_alone_never_confirms(self):
        result = self.prompt([
            {'arm': 1, 'now': 0},
            {'tick': 1, 'now': 100, 'melee': 1, 'write': 1},
            {'tick': 1, 'now': 200, 'write': 1}])
        self.assertEqual([step['tick'] for step in result['steps'][1:]], [0, 0])
        self.assertEqual(result['writes'], [])

    def test_a_button_already_held_at_open_is_not_an_edge(self):
        result = self.prompt([
            # The melee is down when the boundary arrives: no edge, no save.
            {'arm': 1, 'now': 0, 'melee': 1},
            {'tick': 1, 'now': 100, 'aim': 1},
            {'tick': 1, 'now': 200, 'aim': 1, 'melee': 0},
            {'tick': 1, 'now': 300, 'aim': 1, 'melee': 1, 'write': 1}])
        steps = result['steps']
        self.assertEqual(steps[0]['arm'], 1)
        self.assertEqual(steps[1]['tick'], 0, 'held at open: suppressed until released')
        self.assertEqual(steps[2]['tick'], 0)
        self.assertEqual(steps[3]['tick'], 1, 'a fresh press confirms')
        self.assertTrue(steps[3]['writes'] > 0)

    def test_an_open_panel_suppresses_the_invitation(self):
        at_open = self.prompt([{'arm': 1, 'now': 0, 'panel': 1}])
        step = at_open['steps'][0]
        self.assertEqual(step['arm'], 0)
        self.assertFalse(step['window'])
        self.assertEqual(step['text'], '')
        self.assertEqual(step['allocations'], 0, 'no banner exists to steal the panel line')
        during = self.prompt([
            {'arm': 1, 'now': 0},
            {'tick': 1, 'now': 100, 'panel': 1, 'aim': 1, 'melee': 1, 'write': 1},
            {'tick': 1, 'now': 200, 'panel': 1, 'aim': 1, 'melee': 1, 'write': 1}])
        steps = during['steps']
        self.assertEqual(steps[0]['arm'], 1)
        self.assertEqual(steps[1]['tick'], -1)
        self.assertFalse(steps[1]['window'])
        self.assertEqual(steps[1]['text'], '')
        self.assertIsNone(steps[1]['saved'])
        self.assertEqual(during['writes'], [])

    def test_death_or_a_down_cancels_without_writing(self):
        dead = self.prompt([
            {'arm': 1, 'now': 0},
            {'tick': 1, 'now': 100, 'alive': 0, 'aim': 1, 'melee': 1, 'write': 1},
            {'tick': 1, 'now': 200, 'aim': 1, 'melee': 1, 'write': 1}])
        self.assertEqual(dead['steps'][1]['tick'], -1)
        self.assertFalse(dead['steps'][1]['window'])
        self.assertEqual(dead['steps'][2]['tick'], 0)
        self.assertEqual(dead['writes'], [])
        downed = self.prompt([
            {'arm': 1, 'now': 0},
            {'tick': 1, 'now': 100, 'downed': 1, 'aim': 1, 'melee': 1, 'write': 1}])
        self.assertEqual(downed['steps'][1]['tick'], -1)
        self.assertEqual(downed['writes'], [])
        already = self.prompt([{'arm': 1, 'now': 0, 'downed': 1}])
        self.assertEqual(already['steps'][0]['arm'], 0,
                         'a window is never armed on a downed player')

    def test_end_game_drops_the_window_and_the_next_tick_is_inert(self):
        # main.gsc's end_game watcher runs this disarm; the source wiring is
        # guarded by hud_lint.
        result = self.prompt([
            {'arm': 1, 'now': 0},
            {'disarm': 1, 'now': 100},
            {'tick': 1, 'now': 200, 'aim': 1, 'melee': 1, 'write': 1}])
        self.assertEqual(result['steps'][1]['text'], '')
        self.assertFalse(result['steps'][1]['window'])
        self.assertEqual(result['steps'][2]['tick'], 0)
        self.assertEqual(result['writes'], [])

    def test_a_new_boundary_replaces_the_live_window(self):
        result = self.prompt([
            {'arm': 1, 'now': 0},
            {'tick': 1, 'now': 5000},
            {'arm': 1, 'now': 6000},
            {'tick': 1, 'now': 15999},
            {'tick': 1, 'now': 21000}])
        steps = result['steps']
        self.assertEqual(steps[2]['arm'], 1)
        self.assertEqual(steps[2]['until'], 21000)
        self.assertEqual(steps[3]['tick'], 0, 'the old deadline does not fire')
        self.assertTrue(steps[3]['window'])
        self.assertEqual(steps[4]['tick'], -1)
        self.assertFalse(steps[4]['window'])

    def test_an_inert_level_arms_nothing(self):
        result = self.prompt([{'arm': 1, 'now': 0}],
                             keys={'sq_ready': '1', 'sq_intent': 'new_nosave',
                                   'mapname': 'zm_test'})
        self.assertEqual(result['steps'][0]['arm'], 0)
        self.assertFalse(result['steps'][0]['window'])
        self.assertEqual(result['writes'], [])

    def test_diagnostics_keep_the_eager_boundary(self):
        self.assertEqual(self.prompt([{'auto': 1}])['steps'][0]['auto'], 0)
        for key, value in (('sq_skip_write', '1'), ('sq_diag_keys', '-1')):
            with self.subTest(dvar=key):
                keys = dict(self.keys, **{key: value})
                result = self.prompt([{'auto': 1}], keys=keys)
                self.assertEqual(result['steps'][0]['auto'], 1)
