"""Offline acceptance tests for the Saved Games panel model and index reader.

The panel model, the metadata index and the input mapping execute from
mod/_savequit_{index,panel,input}.gsc through the same source-level runner as
the storage tests. _savequit_hud.gsc is engine-only and is compiled by
gsc-tool; its allocation/draw/close functions run with mocked HUD elements here.
"""
import datetime
import json
from pathlib import Path
import re
import subprocess
import unittest

from savequit_contract import Store, ROWS, SLOTS, slot_key, write_call, decode_token

ROOT = Path(__file__).resolve().parents[2]


def sample(map_key='zm_test', **changes):
    value = {key: json.loads(default) for key, source, kind, default in ROWS}
    value.update(launch={'asset': map_key, 'mode': 'zclassic', 'location': 'transit'})
    value.update(map=map_key, round=23, timestamp=1793300000, character='test_character',
                 points=12540, perks=['p'], equipment=['e'],
                 weapons=[{'id': 'w', 'clip': 17, 'reserve': 123, 'upgrade': 1}, None, None],
                 origin=[-123.125, 2048.5, 72], angles=[0, 179.875, 0],
                 doors=['d'], power={'model': 'transit.switch', 'version': 1, 'data': {'state': 'built_on'}}, craftables={'c': False})
    value.update(changes)
    return value


def tokens(store):
    return {key: write_call(key, value)[2] for key, value in store.keys.items()}



def fixture_key(name):
    from savequit_contract import launch_key
    return launch_key({'asset': name, 'mode': 'zclassic', 'location': 'transit'})


class PanelTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.node = subprocess.Popen(['node', str(ROOT / 'tools/lib/gsc_offline.js')],
                                    stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                    text=True)

    @classmethod
    def tearDownClass(cls):
        cls.node.stdin.close()
        cls.node.wait(timeout=10)
        cls.node.stdout.close()
        if cls.node.returncode:
            raise AssertionError('GSC offline runner failed')

    def run_gsc(self, **request):
        self.node.stdin.write(json.dumps(request) + '\n')
        self.node.stdin.flush()
        line = self.node.stdout.readline()
        self.assertTrue(line, 'offline runner exited')
        return json.loads(line)

    def index(self, keys):
        result = self.run_gsc(op='index', keys=keys)
        self.assertFalse(any(re.search(r'_c[0-9]+$', key) for key in result['reads']),
                         'index read a payload chunk')
        return result['result']

    def test_probe_seeds_eight_distinct_committed_slots_and_restores(self):
        result = self.run_gsc(op='probe_seed', keys={slot_key(0, 'c0'): 'stale_payload', 'unrelated': 'keep'})['result']
        self.assertEqual(result['engaged'], '')
        self.assertGreaterEqual(len(result['rows']), 8)
        for field in ('map', 'slot'):
            self.assertEqual(len({row[field] for row in result['rows']}), len(result['rows']))
        self.assertTrue(result['restored'])
        for pending in (False, True):
            store = Store()
            store.write(sample(), pending=pending)
            keys = tokens(store)
            refused = self.run_gsc(op='probe_seed', keys=keys)
            self.assertTrue(refused['result']['engaged'])
            self.assertEqual(refused['writes'], [])
            self.assertEqual(refused['keys'], keys)

    def test_real_hud_budget_and_complete_release(self):
        for count in (0, 1, 3, 7, 8, 12):
            store = Store()
            for i in range(count):
                store.write(sample(f'zm_{i}', timestamp=1000 + i))
            result = self.run_gsc(op='hud', keys=tokens(store), mode='list', actions=['close'])['result']
            self.assertEqual(result['initial']['allocations'], 23)
            self.assertLessEqual(result['initial']['count'], 12)
            self.assertLessEqual(result['initial']['count'], 12)
            self.assertEqual(result['initial']['rows'], min(count, 7))
            self.assertEqual(result['destroyed'], 0)
            self.assertEqual(result['remaining'], 0)
        for count in range(4):
            labels = [{'key': str(i), 'label': f'CHOICE {i}'} for i in range(count)]
            result = self.run_gsc(op='hud', mode='choice', labels=labels, actions=['close'])['result']
            self.assertEqual(result['initial']['allocations'], 23)
            self.assertLessEqual(result['initial']['count'], 9)
            self.assertLessEqual(result['initial']['count'], 9)
            self.assertEqual(result['initial']['rows'], count)
            self.assertEqual(result['remaining'], 0)

    def test_shared_pool_survives_both_modes_and_reopen(self):
        store = Store()
        store.write(sample())
        steps = self.run_gsc(op='pool_cycles', keys=tokens(store))['result']
        self.assertEqual(len(steps), 120)
        self.assertTrue(all(s['allocations'] == 23 and s['destroyed'] == 0 for s in steps))
        for step in steps[1::2]:
            self.assertEqual(step['count'], 0)
            self.assertTrue(all(not e['text'] for e in step['hidden']))
            self.assertEqual([e['material'] for e in step['hidden'] if e['material']], ['black'])
        self.assertEqual([step['mode'] for step in steps[:6:2]], ['list', 'choice', 'list'])

    def test_list_geometry_and_empty_text_alpha(self):
        store = Store()
        for i in range(8):
            store.write(sample(f'zm_{i}', timestamp=1000 + i))
        result = self.run_gsc(op='hud', keys=tokens(store), mode='list')['result']
        elems = result['initial']['elements']
        rows = [e for e in elems if (e.get('text') or '').startswith(('>  ', '   '))]
        self.assertEqual([e['y'] for e in rows], [-80, -50, -20, 10, 40, 70, 100])
        self.assertTrue(all(e['horzalign'] == 'left' and e['x'] == 40 for e in rows))
        self.assertTrue(all(e['vertalign'] == 'middle' for e in rows))
        status = next(e for e in elems if e.get('text') == '1-7 / 8')
        self.assertEqual(status['y'], 128)
        self.assertLess(max(e['y'] for e in rows), status['y'])

    def test_list_renders_maximum_round_without_truncation(self):
        store = Store()
        store.write(sample('zm_' + 'x' * 20, round=2147483647))
        result = self.run_gsc(op='hud', keys=tokens(store), mode='list')['result']
        self.assertTrue(any('ROUND 2147483647' in (e.get('text') or '')
                            for e in result['initial']['elements']))

    def test_real_hud_empty_text_and_prompt_opacity_transitions(self):
        store = Store()
        store.write(sample())
        result = self.run_gsc(op='hud', keys=tokens(store), mode='list',
                              prompt_transitions=['PROMPT', '', 'PROMPT AGAIN'])['result']
        empty = [e for e in result['initial']['elements'] if e.get('text') == '']
        self.assertTrue(empty, 'the real adapter must produce at least one empty text element')
        for element in empty:
            self.assertEqual(element['alpha'], 0)
        self.assertEqual(result['promptTransitions'], [
            {'text': 'PROMPT', 'alpha': 0.7},
            {'text': '', 'alpha': 0},
            {'text': 'PROMPT AGAIN', 'alpha': 0.7},
        ])

    def test_warning_view_paginates_without_losing_text_and_returns(self):
        warning = ''.join(f'{i:02d}' + chr(65 + i) * 58 for i in range(14)) + 'THE END'
        labels = [{'key': 'resume', 'label': 'RESUME'}, {'key': 'new', 'label': 'NEW'},
                  {'key': 'other', 'label': 'OTHER'}]
        first = self.run_gsc(op='hud', mode='choice', labels=labels, warning=warning)['result']
        self.assertIn('Restore warnings: see VIEW WARNINGS', first['texts'])
        self.assertIn('VIEW WARNINGS', ' '.join(first['texts']))
        collected = set()
        for offset in range(15):
            view = self.run_gsc(op='hud', mode='choice', labels=labels, warning=warning,
                                actions=['up', 'confirm'] + ['down'] * offset)['result']
            self.assertTrue(view['open'])
            self.assertEqual(view['allocations'], 23)
            chunks = [t for t in view['texts'] if t and t in warning and len(t) == 60]
            collected.update(chunks)
            if offset == 14:
                self.assertIn('THE END', view['texts'])
        self.assertEqual(collected, {warning[i:i + 60] for i in range(0, 840, 60)})
        back = self.run_gsc(op='hud', mode='choice', labels=labels, warning=warning,
                            actions=['up', 'confirm', 'back'])['result']
        self.assertTrue(back['open'])
        self.assertEqual((back['backs'], back['selects']), (0, 0))
        self.assertIn('VIEW WARNINGS', ' '.join(back['texts']))
        empty = self.run_gsc(op='hud', mode='choice', labels=labels, warning='')['result']
        self.assertNotIn('VIEW WARNINGS', ' '.join(empty['texts']))
        for e in first['initial']['elements']:
            if e.get('text') and ('warnings:' in e['text'] or 'MOVE' in e['text'] or 'SELECT' in e['text']):
                self.assertLessEqual(e['y'], 212)
                self.assertNotIn('\n', e['text'])

    def test_list_warning_navigation_preserves_empty_and_paginated_lists(self):
        warning = ''.join(f'{i:02d}' + chr(65 + i) * 58 for i in range(14)) + 'THE END'
        for count in (0, 10):
            store = Store()
            for i in range(count):
                store.write(sample(f'zm_{i:02d}'))
            args = dict(op='hud', mode='list', keys=tokens(store), warning=warning)
            initial = self.run_gsc(**args, actions=['up'])['result']
            self.assertIn('VIEW WARNINGS', ' '.join(initial['texts']))
            seen = set()
            for offset in range(15):
                view = self.run_gsc(**args, actions=['up', 'confirm'] + ['down'] * offset)['result']
                seen.update(t for t in view['texts'] if t and t in warning)
            self.assertEqual(seen, {warning[i:i + 60] for i in range(0, len(warning), 60)})
            back = self.run_gsc(**args, actions=['up', 'confirm', 'down', 'back'])['result']
            self.assertEqual(back['texts'], initial['texts'])
            self.assertEqual((back['backs'], back['selects'], back['allocations']), (0, 0, 23))
            closed = self.run_gsc(**args, actions=['up', 'confirm', 'boundary'])['result']
            self.assertFalse(closed['open'])
            self.assertEqual(closed['backs'], 1)

    def test_choice_geometry_and_close_cleanup(self):
        labels = [{'key': str(i), 'label': f'CHOICE {i}'} for i in range(3)]
        result = self.run_gsc(op='hud', mode='choice', labels=labels, actions=['close'])['result']
        elems = result['initial']['elements']
        rows = [e for e in elems if 'CHOICE ' in (e.get('text') or '')]
        self.assertEqual([e['y'] for e in rows], [-70, -20, 30])
        self.assertTrue(all(e['horzalign'] == 'center' and e['vertalign'] == 'middle' for e in rows))
        self.assertEqual(result['remaining'], 0)
        self.assertEqual(result['destroyed'], 0)

    def test_boundary_invalidates_list_once_and_choice_survives(self):
        store = Store()
        store.write(sample())
        for actions in (['boundary', 'back', 'boundary'], ['back', 'boundary'],
                        ['confirm', 'boundary'], ['boundary', 'confirm']):
            result = self.run_gsc(op='hud', keys=tokens(store), mode='list', actions=actions)['result']
            self.assertEqual(result['backs'] + result['selects'], 1)
            self.assertEqual(result['remaining'], 0)
            self.assertGreater(result['current'], result['token'])
        result = self.run_gsc(op='hud', mode='choice', labels=[{'key': 'resume', 'label': 'RESUME'}],
                              actions=['boundary', 'boundary'])['result']
        self.assertTrue(result['open'])
        self.assertEqual(result['backs'], 0)
        self.assertEqual(result['destroyed'], 0)
        self.assertEqual(result['token'], result['current'])

    def test_confirmation_taps_are_consumed_once_and_old_loop_cannot_restore(self):
        labels = [{'key': 'resume', 'label': 'RESUME'}]
        for button in (2, 4):
            down = [0] * 5
            down[button] = 1
            actions = [{'frame': down}] * 3 + [{'frame': [0] * 5}, {'frame': down}, 'death_tail']
            result = self.run_gsc(op='hud', mode='choice', labels=labels, actions=actions)['result']
            self.assertEqual(result['selects'], 1)
            self.assertEqual(result['backs'], 0)
            self.assertFalse(result['open'])
            self.assertEqual(result['remaining'], 0)

    def test_undecided_death_restores_once(self):
        labels = [{'key': 'resume', 'label': 'RESUME'}]
        result = self.run_gsc(op='hud', mode='choice', labels=labels,
                              actions=['death_tail', 'death_tail'])['result']
        self.assertEqual((result['backs'], result['selects']), (1, 0))
        self.assertEqual(result['remaining'], 0)

    def test_composed_row_keeps_save_details_and_error(self):
        store = Store()
        store.write(sample())
        result = self.run_gsc(op='hud', keys=tokens(store), mode='list')['result']
        text = ' '.join(result['initial']['texts'])
        for part in ('TEST', 'ROUND 23', '2026-10-29 18:53', 'SAVED'):
            self.assertIn(part, text)

    def test_real_hud_scroll_and_stale_error_resize(self):
        store = Store()
        for i in range(8):
            store.write(sample(f'zm_{i}', timestamp=1000 - i))
        result = self.run_gsc(op='hud', keys=tokens(store), mode='list', actions=['down'] * 7)['result']
        self.assertEqual(result['remaining'], 12)
        self.assertIn('2-8 / 8', result['texts'])
        self.assertTrue(any(text.startswith('>  0 | ROUND 23') for text in result['texts']))
        store = Store()
        store.write(sample())
        result = self.run_gsc(op='hud', keys=tokens(store), mode='list',
                              actions=['destroy_selected', 'confirm'])['result']
        self.assertTrue(result['open'])
        self.assertEqual(result['rows'], 0)
        self.assertEqual(result['remaining'], 5)
        self.assertIn('SAVE NO LONGER AVAILABLE', result['texts'])
        self.assertEqual(result['selects'], 0)
        result = self.run_gsc(op='hud', keys=tokens(store), mode='list',
                              actions=['destroy_selected', 'confirm', 'back', 'boundary'])['result']
        self.assertEqual(result['backs'], 1)
        self.assertEqual(result['remaining'], 0)

    def test_paginated_list_keeps_its_diagnostic(self):
        store = Store()
        for i in range(8):
            store.write(sample(f'zm_{i}', timestamp=1000 - i))
        result = self.run_gsc(op='hud', keys=tokens(store), mode='list',
                              error='RESTORE REFUSED')['result']
        texts = result['texts']
        self.assertTrue(any(text.startswith('1-7 / 8') for text in texts),
                        'the pagination caption must still be drawn: %r' % (texts,))
        self.assertTrue(any('RESTORE REFUSED' in text for text in texts),
                        'a paginated list must not hide the restore diagnostic: %r' % (texts,))
        warning = self.run_gsc(op='hud', keys=tokens(store), mode='list',
                              warning='Skipped: power character')['result']
        self.assertTrue(any('Skipped: power character' in text for text in warning['texts']),
                        'a paginated list must not hide the restore warning: %r' % (warning['texts'],))

    def test_lifecycle_error_survives_cursor_movement(self):
        out = self.run_gsc(op='panel', mode='choice', labels=['Resume', 'New'],
                           message='hint', error='transit: power/craftables unsupported',
                           events=['down'])['result']
        self.assertEqual(out['diagnostic'], 'transit: power/craftables unsupported')
        clean = self.run_gsc(op='panel', mode='choice', labels=['Resume'],
                             message='hint')['result']
        self.assertEqual(clean['diagnostic'], 'hint')

    def test_skipped_power_warning_survives_cursor_movement(self):
        out = self.run_gsc(op='panel', mode='choice', labels=['Resume', 'New'],
                           message='hint', warning='Skipped: power character',
                           events=['down'])['result']
        self.assertEqual(out['diagnostic'], 'Restore warnings: see VIEW WARNINGS')
        out = self.run_gsc(op='panel', mode='choice', labels=['Resume'],
                           warning='Skipped: power', error='refused')['result']
        self.assertEqual(out['diagnostic'], 'refused')

    def test_index_orders_newest_first_without_reading_payload(self):
        store = Store()
        for i in range(12):
            store.write(dict(sample(f'zm_{i}'), timestamp=1000 + i, round=i + 1))
        result = self.index(tokens(store))
        rows = result['rows']
        self.assertEqual(result['corrupt'], 0)
        self.assertEqual([row['map'] for row in rows],
                         [f'zm_{i}' for i in range(11, -1, -1)])
        self.assertEqual({row['map']: (row['round'], row['timestamp']) for row in rows},
                         {key: (value['round'], value['timestamp'])
                          for value in store.list_saves().values() for key in [value['map']]})
        self.assertTrue(all(row['generation'] == 1 for row in rows))

    def test_index_skips_corrupt_and_incompatible_slots(self):
        store = Store()
        store.write(sample('zm_a'))
        store.write(dict(sample('zm_b'), timestamp=2))
        store.write(dict(sample('zm_c'), timestamp=3))
        keys = tokens(store)
        slot_b = store.locate(fixture_key('zm_b'))
        keys[slot_key(slot_b, 'meta')] = '{'
        result = self.index(keys)
        self.assertEqual([row['map'] for row in result['rows']], ['zm_c', 'zm_a'])
        self.assertEqual(result['corrupt'], 1)
        self.assertTrue(result['diag'])

        store = Store()
        store.write(sample('zm_a'))
        keys = tokens(store)
        marker_key = slot_key(store.locate(fixture_key('zm_a')), 'gen')
        marker = json.loads(decode_token(keys[marker_key]))
        marker['version'] = 99
        keys[marker_key] = write_call(marker_key, json.dumps(marker))[2]
        result = self.index(keys)
        self.assertEqual(result['rows'], [])
        self.assertEqual(result['corrupt'], 1)

        store = Store()
        store.write(sample('zm_a'), pending=True)
        self.assertEqual(self.index(tokens(store))['rows'], [])

    def test_pending_save_is_not_listed(self):
        store = Store()
        store.write(sample('zm_committed'))
        store.write(dict(sample('zm_pending'), timestamp=2), pending=True)
        self.assertEqual([row['map'] for row in self.index(tokens(store))['rows']],
                         ['zm_committed'])

    def test_scroll_window_wraps_and_marks_selection(self):
        store = Store()
        for i in range(12):
            store.write(dict(sample(f'zm_{i:02d}'), timestamp=1000 + i, round=i + 1))
        keys = tokens(store)
        result = self.run_gsc(op='panel', keys=keys, mode='list',
                              events=['down'] * 7)['result']
        self.assertEqual(result['visible'], 7)
        last = result['states'][-1]
        self.assertEqual((last['cursor'], last['top']), (7, 1))
        self.assertEqual(last['scroll'], '2-8 / 12')
        self.assertEqual(last['selected']['map'], 'zm_04')
        self.assertEqual(last['cells'][6][0], '>  04')
        self.assertEqual(last['cells'][6][1], 'ROUND 5')
        self.assertEqual(last['cells'][0][0].strip(), '10')
        self.assertEqual(last['cells'][0][1], 'ROUND 11')

        wrapped = self.run_gsc(op='panel', keys=keys, mode='list',
                               events=['up'])['result']['states'][-1]
        self.assertEqual((wrapped['cursor'], wrapped['top']), (11, 5))
        self.assertEqual(wrapped['scroll'], '6-12 / 12')
        self.assertEqual(wrapped['selected']['map'], 'zm_00')
        self.assertEqual(wrapped['cells'][6][0], '>  00')

    def test_short_list_does_not_scroll(self):
        store = Store()
        store.write(sample('zm_only'))
        result = self.run_gsc(op='panel', keys=tokens(store), mode='list',
                              events=['down', 'up'])['result']
        self.assertEqual(result['states'][0]['scroll'], '')
        self.assertEqual(result['states'][0]['cursor'], 0)

    def test_empty_list_shows_its_caption_and_hides_spare_lines(self):
        empty = self.run_gsc(op='panel', keys={}, mode='list',
                             events=['down'])['result']['states'][-1]
        self.assertEqual(empty['empty'], 'NO SAVED GAMES')
        self.assertEqual(empty['opacity'], {'scroll': 0, 'message': 0, 'empty': 1})
        self.assertEqual(empty['cells'], [['', '', '']] * 7)
        self.assertEqual(empty['cursor'], 0)

        store = Store()
        store.write(sample('zm_a'))
        filled = self.run_gsc(op='panel', keys=tokens(store), mode='list',
                              events=['down'])['result']['states'][-1]
        self.assertEqual(filled['empty'], '')
        self.assertEqual(filled['opacity'], {'scroll': 0, 'message': 0, 'empty': 0})

        for i in range(12):
            store.write(dict(sample(f'zm_{i}'), timestamp=1000 + i))
        scrolling = self.run_gsc(op='panel', keys=tokens(store), mode='list',
                                 events=['down'])['result']['states'][-1]
        self.assertEqual(scrolling['opacity'], {'scroll': 1, 'message': 0, 'empty': 0})

    def test_map_column_truncates_a_long_modded_key(self):
        key = 'm' * 35
        store = Store()
        store.write(sample(key))
        shown = self.run_gsc(op='panel', keys=tokens(store), mode='list',
                             events=['down'])['result']['states'][-1]['cells'][0]
        self.assertEqual(shown[0], '>  ' + 'M' * 13 + '...')
        self.assertEqual(len(shown[0]), 3 + 16)
        self.assertNotIn(key.upper(), ' '.join(shown))
        self.assertEqual(shown[1], 'ROUND 23')

    def test_map_column_names_each_zone_from_the_stored_identity(self):
        # Same asset, five distinct identities: the label must come from the
        # stored key, never from the asset alone. Unknown combinations keep the
        # old asset display instead of an invented zone name.
        cases = [
            ({'asset': 'zm_transit', 'mode': 'zclassic', 'location': 'transit'}, 'TRANZIT'),
            ({'asset': 'zm_transit', 'mode': 'zstandard', 'location': 'transit'}, 'BUS DEPOT'),
            ({'asset': 'zm_transit', 'mode': 'zstandard', 'location': 'town'}, 'TOWN'),
            ({'asset': 'zm_transit', 'mode': 'zstandard', 'location': 'farm'}, 'FARM'),
            ({'asset': 'zm_transit', 'mode': 'zstandard', 'location': 'diner'}, 'DINER'),
            ({'asset': 'zm_transit', 'mode': 'zcustom', 'location': 'town'}, 'TRANSIT'),
            ({'asset': 'zm_modded_map', 'mode': 'zclassic', 'location': 'transit'}, 'MODDED MAP'),
        ]
        for launch, expected in cases:
            with self.subTest(launch=launch):
                store = Store()
                store.write(sample(launch['asset'], launch=launch))
                shown = self.run_gsc(op='panel', keys=tokens(store), mode='list',
                                     events=['down'])['result']['states'][-1]['cells'][0]
                self.assertEqual(shown[0], '>  ' + expected)

    def test_guard_rejects_closed_panel_or_new_session(self):
        cases = [{'open': 1, 'token': 3, 'current': 3},
                 {'open': 0, 'token': 3, 'current': 3},
                 {'open': 1, 'token': 3, 'current': 4},
                 {'open': 1, 'token': 4, 'current': 4}]
        self.assertEqual(self.run_gsc(op='guard', cases=cases)['result'],
                         [1, 0, 0, 1])

    def test_restore_back_only_fires_for_an_undecided_panel(self):
        # The HUD loop calls this predicate with was_open read before release().
        # A panel already closed by confirm/back already ran the caller's hook;
        # a panel replaced by a callback belongs to another session.
        cases = [{'was_open': 1, 'token': 3, 'current': 3},
                 {'was_open': 0, 'token': 3, 'current': 3},
                 {'was_open': 1, 'token': 3, 'current': 4},
                 {'was_open': 0, 'token': 4, 'current': 4}]
        self.assertEqual(self.run_gsc(op='restore', cases=cases)['result'],
                         [1, 0, 0, 0])

    def test_find_is_the_integration_helper(self):
        store = Store()
        store.write(sample('zm_a'))
        found = self.run_gsc(op='sequence', keys=tokens(store), actions=[
            {'op': 'find', 'map': fixture_key('zm_a')},
            {'op': 'find', 'map': 'zm_missing'}])['result']
        self.assertEqual(found[0]['value']['map'], 'zm_a')
        self.assertEqual(found[0]['value']['generation'], 1)
        self.assertEqual(found[1]['value'], None)

    def test_confirm_and_back_actions(self):
        store = Store()
        store.write(sample('zm_a'))
        store.write(dict(sample('zm_b'), timestamp=2))
        result = self.run_gsc(op='panel', keys=tokens(store), mode='list',
                              events=['confirm', 'back'])['result']
        self.assertEqual([state['action'] for state in result['states']],
                         ['confirm', 'back'])
        self.assertEqual(result['states'][0]['selected']['map'], 'zm_b')

        empty_result = self.run_gsc(op='panel', keys={}, mode='list',
                                    events=['confirm', 'back'])['result']
        self.assertEqual([state['action'] for state in empty_result['states']],
                         ['', 'back'])

    def test_choice_model_uses_the_same_renderer(self):
        labels = [{'key': 'resume', 'label': 'RESUME SAVED GAME'},
                  {'key': 'new_replace', 'label': 'NEW GAME, REPLACE SAVE'},
                  {'key': 'new_nosave', 'label': 'NEW GAME, WITHOUT SAVING'}]
        result = self.run_gsc(op='panel', mode='choice', labels=labels,
                              events=['down', 'down', 'down', 'confirm'])['result']
        self.assertEqual(result['visible'], 3)
        final = result['states'][-1]
        self.assertEqual(final['action'], 'confirm')
        self.assertEqual(final['selected']['key'], 'resume')
        self.assertTrue(final['cells'][0][0].endswith('RESUME SAVED GAME'))
        self.assertEqual(final['cells'][0][1:], ['', ''])

    def test_message_and_replacement_are_shown(self):
        store = Store()
        store.write(sample('zm_a'))
        result = self.run_gsc(op='panel', keys=tokens(store), mode='list',
                              message='SAVE NO LONGER AVAILABLE',
                              events=['down'])['result']
        self.assertEqual(result['message'], 'SAVE NO LONGER AVAILABLE')
        self.assertEqual(result['states'][-1]['cells'][0][0], '>  A')

    def test_date_matches_utc_and_rejects_missing_clock(self):
        cases = {0: '--', 1: '1970-01-01 00:00', 1793300000: '2026-10-29 18:53',
                 2147483647: '2038-01-19 03:14'}
        for seconds, expected in cases.items():
            with self.subTest(seconds=seconds):
                self.assertEqual(self.run_gsc(op='date', seconds=seconds)['result'],
                                 expected)
        for seconds in (951782400, 1234567890, 1700000000):
            with self.subTest(seconds=seconds):
                expected = datetime.datetime.fromtimestamp(
                    seconds, datetime.UTC).strftime('%Y-%m-%d %H:%M')
                self.assertEqual(self.run_gsc(op='date', seconds=seconds)['result'],
                                 expected)

    def test_input_edge_repeat_and_debounce(self):
        rows = self.run_gsc(op='input', frames=[
            {'down': [1, 0, 0, 0], 'dt': 1},
            {'down': [1, 0, 0, 0], 'dt': 7},
            {'down': [1, 0, 0, 0], 'dt': 1},
            {'down': [0, 0, 0, 0], 'dt': 1},
            {'down': [1, 0, 0, 0], 'dt': 1},
            {'down': [0, 1, 0, 0], 'dt': 1},
            {'down': [0, 1, 0, 0], 'dt': 1},
            {'down': [0, 0, 1, 0], 'dt': 1},
            {'down': [0, 0, 1, 0], 'dt': 20},
        ])['result']
        self.assertEqual([frame['events'] for frame in rows],
                         [['up'], [], ['up'], [], ['up'], ['down'], [], ['confirm'], []])
        self.assertEqual([frame['tick'] for frame in rows],
                         [1, 8, 9, 10, 11, 12, 13, 14, 34])

    def test_input_held_at_open_only_fires_after_release(self):
        rows = self.run_gsc(op='input', initial_down=[1, 0, 1, 0], frames=[
            {'down': [1, 0, 1, 0], 'dt': 1},
            {'down': [1, 0, 1, 0], 'dt': 20},
            {'down': [0, 0, 0, 0], 'dt': 1},
            {'down': [1, 0, 1, 0], 'dt': 1},
        ])['result']
        self.assertEqual([frame['events'] for frame in rows],
                         [[], [], [], ['up', 'confirm']])

    def test_recheck_rejects_replaced_generation(self):
        store = Store()
        store.write(sample('zm_a'))
        row = self.index(tokens(store))['rows'][0]
        check = self.run_gsc(op='sequence', keys=tokens(store), actions=[
            {'op': 'recheck', 'slot': row['slot'], 'key': row['key'], 'map': row['map'],
             'generation': row['generation']}])
        self.assertEqual(check['result'][0]['value'], 1)

        store.write(dict(sample('zm_a'), round=24))
        stale = self.run_gsc(op='sequence', keys=tokens(store), actions=[
            {'op': 'recheck', 'slot': row['slot'], 'key': row['key'], 'map': row['map'],
             'generation': row['generation']},
            {'op': 'index'}])
        self.assertEqual(stale['result'][0]['value'], 0)
        fresh = stale['result'][1]['value'][0]
        self.assertEqual(fresh['generation'], row['generation'] + 1)
        self.assertEqual(fresh['round'], 24)
        self.assertFalse(any(re.search(r'_c[0-9]+$', key) for key in stale['reads']))

    def test_destroyed_save_is_not_listed_and_recheck_fails(self):
        store = Store()
        store.write(sample('zm_a'))
        row = self.index(tokens(store))['rows'][0]
        store.destroy(fixture_key('zm_a'))
        result = self.run_gsc(op='sequence', keys=tokens(store), actions=[
            {'op': 'index'},
            {'op': 'recheck', 'slot': row['slot'], 'key': row['key'], 'map': row['map'],
             'generation': row['generation']}])
        self.assertEqual(result['result'][0]['value'], [])
        self.assertEqual(result['result'][1]['value'], 0)


if __name__ == '__main__':
    unittest.main(verbosity=2)
