"""Offline acceptance tests for the HUD provider (map-start intent question).

The provider, the real HUD renderer (with mock elements), the integration seam
and the storage reader all execute from their real sources through
tools/lib/gsc_offline.js. Only the VM is absent: a selection is delivered by
calling the same callback the HUD thread calls after it closed its elements,
and the map-start hold runs with a no-op wait so its bounded timeout can be
observed.
"""
import json
from pathlib import Path
import re
import subprocess
import unittest

from savequit_contract import Store, ROWS, write_call

ROOT = Path(__file__).resolve().parents[2]


def perk_table():
    """The label column of the GSC perk table.

    Read from the provider so the test never restates a label: one table, one
    place (the id -> material -> zone rows are asserted through behaviour).
    """
    source = (ROOT / 'mod/_savequit_provider.gsc').read_text()
    return dict(re.findall(r'push_perk\(\s*table,\s*"([^"]+)",\s*"([^"]*)"', source))


def perk_label_max():
    """The provider's label budget for the text fallback block."""
    source = (ROOT / 'mod/_savequit_provider.gsc').read_text()
    match = re.search(r'perk_text_max\(\) \{ return (\d+); \}', source)
    if not match:
        raise AssertionError('perk_text_max() not found in _savequit_provider.gsc')
    return int(match.group(1))


def hud_number(name):
    """A numeric layout constant of the real HUD, never a copy of it."""
    source = (ROOT / 'mod/_savequit_hud.gsc').read_text()
    match = re.search(rf'\n{name}\(\) \{{ return ([0-9.]+); \}}', source)
    if not match:
        raise AssertionError(f'{name}() not found in _savequit_hud.gsc')
    return float(match.group(1))


# Declared layout hypothesis (research/hud-provider.md, "Text fallback block"),
# not a measurement: the default font advances ~8 units per character at
# fontscale 1 and a line is ~15 units high. The safe area keeps a 40-unit
# margin, so an element may reach +-280 horizontally.
GLYPH_ADVANCE = 8
LINE_HEIGHT = 15
SAFE_X = 280


def label_shown(label, texts):
    """True when the panel drew `label` under the fallback budget.

    A shortened label is the original prefix (cut on a word boundary) plus
    `...`; the budget is the provider's own, so the test cannot drift from it.
    """
    limit = perk_label_max()
    for text in '\n'.join(texts).split('\n'):
        if not text or len(text) > limit:
            continue
        if label == text or (text.endswith('...') and label.startswith(text[:-3])):
            return True
    return False


def state(map_key='zm_test', **changes):
    value = {key: json.loads(default) for key, source, kind, default in ROWS}
    value.update(map=map_key, round=23, timestamp=1793300000, character='test_character',
                 points=12540, perks=['specialty_armorvest', 'specialty_quickrevive'],
                 equipment=['frag_grenade_zm'],
                 weapons=[{'id': 'ak74u_zm', 'clip': 20, 'reserve': 120, 'upgrade': 0},
                          None, None],
                 origin=[-123.125, 2048.5, 72], angles=[0, 179.875, 0],
                 doors=['d'], power={'model': 'transit.switch', 'version': 1,
                                     'data': {'state': 'built_on'}},
                 craftables={'c': False})
    value.update(changes)
    return value


def tokens(store):
    return {key: write_call(key, value)[2] for key, value in store.keys.items()}


class ProviderTests(unittest.TestCase):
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

    def provider(self, keys, actions, map_key='zm_test', round_number=1,
                 timeout=None, select_on_wait=None):
        request = dict(op='provider', keys=keys, actions=actions, map=map_key,
                       round=round_number)
        if timeout is not None:
            request['timeout'] = timeout
        if select_on_wait is not None:
            request['select_on_wait'] = select_on_wait
        return self.run_gsc(**request)['result']

    def seeded(self, map_key='zm_test', **changes):
        store = Store()
        store.write(state(map_key, **changes))
        return dict(tokens(store), sq_ready='1')

    # --- opening ----------------------------------------------------------

    def test_choice_opens_for_a_committed_save_and_reports_one(self):
        out = self.provider(self.seeded(), ['arm', 'open'])
        opened = out['steps'][-1]
        self.assertEqual(out['steps'][0]['value'], 1)       # arm armed the hooks
        self.assertEqual(opened['value'], 1)                # panel(1) really opened
        self.assertEqual(opened['open'], 1)
        self.assertEqual(opened['mode'], 'choice')
        self.assertEqual(opened['header'], 'TEST - ROUND 23')
        self.assertEqual(opened['title'], 'TEST - ROUND 23')
        labels = [row['label'] for row in opened['rows']]
        self.assertEqual([row['key'] for row in opened['rows']],
                         ['resume', 'new_replace', 'new_nosave'])
        self.assertTrue(labels[0].startswith('RESUME\n'))
        self.assertIn('ROUND 23', labels[0])
        self.assertIn('REPLACE THE SAVE', labels[1])
        self.assertIn('NO SAVING', labels[2])

    def test_no_save_or_another_map_does_not_open(self):
        for keys in ({'sq_ready': '1'}, self.seeded('zm_other')):
            with self.subTest(keys=sorted(keys)[:3]):
                out = self.provider(keys, ['arm', 'open'])
                self.assertEqual(out['steps'][-1]['value'], 0)
                self.assertEqual(out['steps'][-1]['open'], 0)
                self.assertEqual(out['steps'][-1]['count'], 0)

    def test_installed_marker_is_required(self):
        store = Store()
        store.write(state())
        out = self.provider(tokens(store), ['arm', 'open'])
        self.assertEqual(out['steps'][-1]['value'], 0)
        self.assertEqual(out['steps'][-1]['count'], 0)

    # --- selection --------------------------------------------------------

    def test_each_choice_sets_its_intent_and_closes(self):
        for key in ('resume', 'new_replace', 'new_nosave'):
            with self.subTest(key=key):
                out = self.provider(self.seeded(), ['arm', 'open',
                                                    {'op': 'select', 'key': key}])
                chosen = out['steps'][-1]
                self.assertEqual(chosen['value'], 1)
                self.assertEqual(out['intent'], key)
                self.assertEqual(chosen['open'], 0)
                self.assertEqual(chosen['count'], 0)        # HUD fully released

    def test_default_selection_is_resume(self):
        out = self.provider(self.seeded(), ['arm', 'open'])
        self.assertEqual(out['steps'][-1]['rows'][0]['key'], 'resume')

    def test_selection_after_the_gate_is_refused(self):
        # map_start has passed the gate: a late decision must not apply, so the
        # intent stays "none" and the panel still closes.
        out = self.provider(self.seeded(), ['arm', 'open', 'gate',
                                            {'op': 'select', 'key': 'resume'}])
        self.assertEqual(out['steps'][2]['value'], 0)        # map_start refuses
        self.assertEqual(out['steps'][-1]['value'], 0)       # set_intent refused
        self.assertEqual(out['intent'], 'none')
        self.assertEqual(out['steps'][-1]['open'], 0)

    # --- clean close ------------------------------------------------------

    def test_dismiss_closes_without_intent_and_writes_nothing(self):
        out = self.provider(self.seeded(), ['arm', 'open', 'dismiss'])
        closed = out['steps'][-1]
        self.assertEqual(closed['value'], 1)
        self.assertEqual(closed['open'], 0)
        self.assertEqual(closed['count'], 0)
        self.assertEqual(out['intent'], 'none')
        # arm only clears the launch dvar; no save key was touched.
        self.assertEqual(out['writes'], [['sq_intent', '']])

    def test_death_runs_the_hud_loop_tail_and_the_provider_forgets_the_panel(self):
        # The real panel_loop executes with isalive false: its tail calls
        # restore_back, close and the provider's on_close. The HUD is released,
        # the intent stays "none", nothing is written, and the provider no longer
        # believes a panel is open (the follow-up panel(0) returns 0).
        out = self.provider(self.seeded(), ['arm', 'open', 'die'])
        died = out['steps'][-1]
        self.assertEqual(died['value'], 0)          # provider had nothing left to close
        self.assertEqual(died['open'], 0)
        self.assertEqual(died['count'], 0)          # every element destroyed
        self.assertEqual(out['intent'], 'none')
        self.assertEqual(out['writes'], [['sq_intent', '']])
        self.assertIn('provider: dismissed', ' '.join(out['trace']))
        self.assertNotIn('choice settled', ' '.join(out['trace']))

    def test_timeout_defaults_to_resume_instead_of_stranding_the_player(self):
        # The call holds the map start: returning without an intent left the
        # round driver waiting until the engine dumped the player to the lobby.
        # The safe answer is the save that is on screen.
        out = self.provider(self.seeded(), ['arm', 'map_start_choice'], timeout=2)
        settled = out['steps'][-1]
        self.assertEqual(settled['value'], 1)                # the question was shown
        self.assertEqual(settled['open'], 0)                 # then closed
        self.assertEqual(settled['count'], 0)
        self.assertEqual(out['intent'], 'resume')
        self.assertIn('defaulted to resume', ' '.join(out['trace']))

    def test_mid_round_panel_opens_the_read_only_list(self):
        # After the gate the same provider serves the consultation list the
        # in-world entry reaches; the question is no longer offered.
        out = self.provider(self.seeded(), ['arm', 'gate', 'open'])
        opened = out['steps'][-1]
        self.assertEqual(opened['value'], 1)
        self.assertEqual(opened['mode'], 'list')
        self.assertEqual(opened['title'], 'SAVED GAMES')
        self.assertTrue(any('zm_test' in text and 'ROUND 23' in text
                            for text in opened['texts']))
        closed = self.provider(self.seeded(), ['arm', 'gate', 'open', 'close'])
        self.assertEqual(closed['steps'][-1]['value'], 1)
        self.assertEqual(closed['steps'][-1]['open'], 0)
        self.assertEqual(closed['intent'], 'none')

    def test_map_start_hold_applies_the_selection_before_the_gate(self):
        # The HUD thread selects during the first yield of the hold. The intent
        # must already be in force when map_start_choice returns, i.e. before
        # integration::map_start() marks the gate as passed.
        out = self.provider(self.seeded(), ['arm', 'map_start_choice'],
                            timeout=5, select_on_wait='resume')
        settled = out['steps'][-1]
        self.assertEqual(settled['value'], 1)          # the question was shown
        self.assertEqual(settled['open'], 0)           # and the HUD released
        self.assertEqual(out['intent'], 'resume')
        self.assertEqual(out['entered'], 0)            # nothing passed the gate yet
        self.assertIn('choice settled resume', ' '.join(out['trace']))
        self.assertIn('intent resume', ' '.join(out['trace']))

    def test_chained_hold_resumes_without_asking(self):
        # The engine calls main::sq_map_start_hold synchronously, inside the round
        # driver. Asking there and waiting made the port abort the load and drop
        # the player to the lobby, so the hold must answer without waiting: the
        # map's own callback first, then a silent resume when a save exists, then
        # integration::map_start().
        out = self.provider(self.seeded(), ['arm', 'hold'], timeout=5)
        self.assertEqual(out['previous_calls'], 1)     # the map callback ran once
        self.assertEqual(out['intent'], 'resume')      # answered without a question
        self.assertEqual(out['entered'], 1)            # map_start() then closed the gate
        trace = out['trace']
        resumed = next(i for i, tag in enumerate(trace) if tag.startswith('provider: auto resume'))
        entered = next(i for i, tag in enumerate(trace) if tag.startswith('map_start'))
        self.assertLess(resumed, entered,
                        'the intent must exist before map_start passes the gate')
        self.assertNotIn('provider: choice open', trace,
                         'the hold must never draw or wait for an answer')

    def test_map_start_choice_is_skipped_when_an_intent_already_exists(self):
        keys = dict(self.seeded(), sq_intent='resume')
        out = self.provider(keys, ['arm', 'map_start_choice'], timeout=2)
        self.assertEqual(out['steps'][-1]['value'], 0)
        self.assertEqual(out['steps'][-1]['count'], 0)
        self.assertEqual(out['intent'], 'resume')

    def test_startup_choices_are_deferred_after_auto_resume(self):
        for key in ('resume', 'new_replace', 'new_nosave'):
            with self.subTest(key=key):
                out = self.provider(self.seeded(), ['arm', 'hold', 'restored_fixture', 'startup',
                                    {'op': 'select', 'key': key}])
                self.assertEqual(out['steps'][3]['mode'], 'choice')
                self.assertEqual(out['intent'], 'resume')
                self.assertEqual(out['keys'].get('sq_intent'), '' if key == 'resume' else key)
                self.assertEqual(out['steps'][-1]['open'], 0)

    def test_startup_only_after_success_and_not_with_launch_intent(self):
        out = self.provider(self.seeded(), ['arm', 'hold', 'startup'])
        self.assertEqual(out['steps'][-1]['value'], 0)
        for key in ('resume', 'new_replace', 'new_nosave'):
            out = self.provider(dict(self.seeded(), sq_intent=key),
                                ['arm', 'hold', 'restored_fixture', 'startup'])
            self.assertEqual(out['steps'][-1]['value'], 0)

    def test_startup_waits_for_restore_and_opens_once(self):
        out = self.provider(self.seeded(), ['arm', 'hold', 'startup',
                            'restored_fixture', 'startup', 'startup'])
        self.assertEqual(out['steps'][2]['value'], 0)
        self.assertEqual(out['steps'][4]['value'], 1)
        self.assertEqual(out['steps'][4]['mode'], 'choice')
        self.assertEqual(out['steps'][5]['value'], 0)
        self.assertEqual(out['trace'].count('provider: choice open'), 1)

    def test_startup_discards_request_on_definitive_failure(self):
        for failure in ('restore_failed_fixture', 'disabled_fixture'):
            with self.subTest(failure=failure):
                out = self.provider(self.seeded(), ['arm', 'hold', failure, 'startup',
                                    'clear_failure_fixture', 'restored_fixture', 'startup'])
                self.assertEqual(out['steps'][3]['value'], 0)
                self.assertEqual(out['steps'][6]['value'], 0)
                self.assertNotIn('provider: choice open', out['trace'])

    def test_startup_dismiss_death_timeout_and_existing_panel(self):
        for end in ('dismiss', 'die', 'startup_timeout'):
            out = self.provider(self.seeded(), ['arm', 'hold', 'restored_fixture', 'startup',
                                                {'op': 'advance', 'ms': 10000}, end])
            self.assertEqual(out['steps'][-1]['open'], 0)
            self.assertEqual(out['intent'], 'resume')
            self.assertEqual(out['keys'].get('sq_intent'), '')
        out = self.provider(self.seeded(), ['arm', 'hold', 'open', 'restored_fixture', 'startup'])
        self.assertEqual(out['steps'][-1]['value'], 0)
        self.assertEqual(out['steps'][-1]['mode'], 'list')

    def test_startup_deadline_closes_once_without_changing_intent(self):
        out = self.provider(self.seeded(), ['arm', 'hold', 'restored_fixture', 'startup',
                            {'op': 'advance', 'ms': 9999}, 'startup_timeout',
                            {'op': 'advance', 'ms': 1}, 'startup_timeout',
                            'startup_timeout', 'startup'])
        self.assertEqual(out['steps'][5]['open'], 1)
        self.assertEqual(out['steps'][7]['value'], 1)
        self.assertEqual(out['steps'][7]['count'], 0)
        self.assertEqual(out['steps'][7]['entry_open'], 0)
        self.assertEqual(out['steps'][8]['value'], 0)
        self.assertEqual(out['steps'][9]['value'], 0)
        self.assertEqual(out['intent'], 'resume')
        self.assertEqual(out['keys'].get('sq_intent'), '')
        self.assertEqual(out['trace'].count('provider: closed'), 1)

    def test_startup_decision_or_death_cancels_deadline(self):
        for end in ({'op': 'select', 'key': 'new_replace'}, 'die'):
            with self.subTest(end=end):
                out = self.provider(self.seeded(), ['arm', 'hold', 'restored_fixture', 'startup',
                                    end, {'op': 'advance', 'ms': 10000}, 'startup_timeout'])
                self.assertEqual(out['steps'][-1]['value'], 0)
                self.assertEqual(out['steps'][-1]['count'], 0)
                self.assertEqual(out['intent'], 'resume')
                self.assertEqual(out['keys'].get('sq_intent'),
                                 'new_replace' if isinstance(end, dict) else '')
                self.assertNotIn('provider: startup timeout resume', out['trace'])

    def test_old_startup_deadline_does_not_close_consultation(self):
        out = self.provider(self.seeded(), ['arm', 'hold', 'restored_fixture', 'startup',
                            'dismiss', 'open', {'op': 'advance', 'ms': 10000},
                            'startup_timeout'])
        self.assertEqual(out['steps'][-1]['value'], 0)
        self.assertEqual(out['steps'][-1]['mode'], 'list')
        self.assertGreater(out['steps'][-1]['count'], 0)
        # Also replace the HUD directly, before the provider sees a dismissal.
        out = self.provider(self.seeded(), ['arm', 'hold', 'restored_fixture', 'startup',
                            'replace_hud', {'op': 'advance', 'ms': 10000},
                            'startup_timeout'])
        self.assertEqual(out['steps'][-1]['value'], 0)
        self.assertEqual(out['steps'][-1]['mode'], 'list')
        self.assertGreater(out['steps'][-1]['count'], 0)

    def test_startup_without_save_is_inert(self):
        out = self.provider({'sq_ready': '1'}, ['arm', 'hold', 'restored_fixture', 'startup'])
        self.assertEqual(out['steps'][-1]['value'], 0)

    def test_shutdown_releases_an_open_panel(self):
        out = self.provider(self.seeded(), ['arm', 'open', 'shutdown'])
        ended = out['steps'][-1]
        self.assertEqual(ended['value'], 1)
        self.assertEqual(ended['open'], 0)
        self.assertEqual(ended['count'], 0)
        self.assertEqual(out['intent'], 'none')

    # --- content ----------------------------------------------------------

    def test_inventory_shows_weapons_ammo_equipment_and_perk_text(self):
        # Known TranZit materials are rendered as icons.
        opened = self.provider(self.seeded('zm_transit'), ['arm', 'open'],
                               map_key='zm_transit')['steps'][-1]
        texts = ' | '.join(opened['texts'])
        self.assertIn('AK74U  20/120', texts)
        self.assertIn('FRAG GRENADE', texts)
        self.assertIn('specialty_juggernaut_zombies', opened['materials'])
        self.assertIn('specialty_quickrevive_zombies', opened['materials'])
        # the header and the choice rows are still text, never a bare icon square
        self.assertIn('TRANSIT - ROUND 23', opened['texts'])

    def test_perk_text_is_used_for_each_map_zone(self):
        # The provider resolves materials only for maps that contain them.
        for map_key, perk, material in (('zm_transit', 'specialty_additionalprimaryweapon', ''),
                                        ('zm_tomb', 'specialty_additionalprimaryweapon',
                                         'specialty_additionalprimaryweapon_zombies'),
                                        ('zm_transit', 'specialty_deadshot', ''),
                                        ('zm_prison', 'specialty_deadshot', 'specialty_ads_zombies')):
            with self.subTest(map_key=map_key, perk=perk):
                opened = self.provider(self.seeded(map_key, perks=[perk]), ['arm', 'open'],
                                       map_key=map_key)['steps'][-1]
                icons = [m for m in opened['materials'] if m != 'black']
                self.assertEqual(icons, [material] if material else [])
                if not material:
                    self.assertTrue(label_shown(perk_table()[perk], opened['texts']))

    def test_an_unknown_map_never_draws_a_material(self):
        # A modded map's zone content is unknown: every perk falls back to text
        # rather than resolving a shader that may not be there.
        opened = self.provider(self.seeded('zm_modded_map',
                                           perks=['specialty_armorvest', 'specialty_quickrevive']),
                               ['arm', 'open'], map_key='zm_modded_map')['steps'][-1]
        self.assertEqual([m for m in opened['materials'] if m != 'black'], [])
        texts = ' | '.join(opened['texts'])
        self.assertIn('JUGGER-NOG', texts)
        self.assertIn('REVIVE', texts)

    def test_upgraded_perk_shares_its_base_row(self):
        opened = self.provider(self.seeded('zm_transit', perks=['specialty_armorvest_upgrade']),
                               ['arm', 'open'], map_key='zm_transit')['steps'][-1]
        self.assertEqual(opened['materials'].count('specialty_juggernaut_zombies'), 1)

    def test_unknown_perk_falls_back_to_its_name(self):
        opened = self.provider(self.seeded(perks=['specialty_finalstand', 'specialty_custom']),
                               ['arm', 'open'])['steps'][-1]
        self.assertNotIn('specialty_finalstand', opened['materials'])
        texts = ' | '.join(opened['texts'])
        self.assertIn("WHO'S WHO", texts)
        self.assertIn('CUSTOM', texts)

    def test_equipment_is_shown_with_three_weapons(self):
        # TranZit draws both saved perks as icons, so the inventory keeps the
        # three weapon lines and the equipment line is the one that yields.
        three = [{'id': 'ak74u_zm', 'clip': 20, 'reserve': 120, 'upgrade': 0},
                 {'id': 'galil_zm', 'clip': 30, 'reserve': 150, 'upgrade': 1},
                 {'id': 'ray_gun_zm', 'clip': 3, 'reserve': 9, 'upgrade': 0}]
        opened = self.provider(self.seeded('zm_transit', weapons=three,
                                           equipment=['frag_grenade_zm']),
                               ['arm', 'open'], map_key='zm_transit')['steps'][-1]
        texts = ' | '.join(opened['texts'])
        self.assertIn('AK74U  20/120', texts)
        self.assertIn('GALIL  30/150  UP', texts)
        self.assertIn('RAY GUN  3/9', texts)
        self.assertIn('FRAG GRENADE', texts)

    def test_long_multi_word_key_is_cut_on_a_word_boundary(self):
        # A modded map named with words must lose whole words, never half of one.
        key = 'zm_alpha_bravo_charlie_delta_echo'
        opened = self.provider(self.seeded(key), ['arm', 'open'],
                               map_key=key)['steps'][-1]
        header = opened['header']
        self.assertLessEqual(len(header), 24 + len(' - ROUND 23'))
        self.assertTrue(header.startswith('ALPHA BRAVO CHARLIE...'),
                        header)
        self.assertTrue(header.endswith(' - ROUND 23'), header)
        self.assertNotIn('CHARL...', header)

    def test_single_long_token_has_no_boundary_and_is_cut_at_the_limit(self):
        # One unbroken token offers no word boundary; the cut is the only option
        # and still respects the 24-character budget before the suffix.
        key = 'zm_' + 'm' * 60
        opened = self.provider(self.seeded(key), ['arm', 'open'],
                               map_key=key)['steps'][-1]
        header = opened['header']
        self.assertEqual(header, 'M' * 21 + '...' + ' - ROUND 23')


    # --- layout budget ----------------------------------------------------

    def test_choice_zones_and_perks_do_not_overlap(self):
        perks = list(perk_table())[:8]
        weapons = [{'id': name, 'clip': 20, 'reserve': 120, 'upgrade': 0}
                   for name in ('ak74u_zm', 'galil_zm', 'ray_gun_zm')]
        opened = self.provider(self.seeded('zm_modded_map', perks=perks, weapons=weapons,
                                           equipment=['frag_grenade_zm']),
                               ['arm', 'open'], map_key='zm_modded_map')['steps'][-1]
        elements = [e for e in opened['elements'] if e.get('text') or
                    (e.get('material') and e['material'] != 'black')]
        boxes = []
        for e in elements:
            text = e.get('text')
            if text:
                lines = text.split('\n')
                w = max(map(len, lines)) * GLYPH_ADVANCE * e['fontscale']
                h = len(lines) * LINE_HEIGHT * e['fontscale']
            else:
                w, h = e['width'], e['height']
            x, y = e['x'], e['y']
            box = (x-w/2, y-LINE_HEIGHT*e['fontscale']/2, x+w/2,
                   y+h-LINE_HEIGHT*e['fontscale']/2)
            self.assertGreaterEqual(box[0], -SAFE_X, text)
            self.assertLessEqual(box[2], SAFE_X, text)
            for previous, other in boxes:
                overlap = box[0] < previous[2] and box[2] > previous[0] and box[1] < previous[3] and box[3] > previous[1]
                self.assertFalse(overlap, f'{text or e.get("material")} overlaps {other}')
            boxes.append((box, text or e.get('material')))
        texts = opened['texts']
        for label in (perk_table()[perk] for perk in perks):
            self.assertTrue(label_shown(label, texts), label)
        self.assertTrue(any('RAY GUN' in text for text in texts))
        self.assertTrue(any('FRAG GRENADE' in text for text in texts))
        self.assertTrue(all(e.get('alpha') == 0 for e in opened['elements'] if e.get('text') == ''))

    def test_startup_choice_uses_centered_bounded_columns(self):
        opened = self.provider(self.seeded(),
                               ['arm', 'hold', 'restored_fixture', 'startup'])['steps'][-1]
        rows = [e for e in opened['elements'] if e.get('text') and
                ('NEXT LAUNCH' in e['text'] or 'RESUME\nROUND ' in e['text'])]
        self.assertEqual(len(rows), 3)
        for e in rows:
            self.assertEqual(e['alignx'], 'center')
            self.assertEqual(e['horzalign'], 'center')
            width = max(map(len, e['text'].split('\n'))) * GLYPH_ADVANCE * e['fontscale']
            self.assertGreaterEqual(e['x'] - width / 2, -SAFE_X)
            self.assertLessEqual(e['x'] + width / 2, 0)

    def test_choice_redraw_replaces_rows_and_hides_destroyed_elements(self):
        steps = self.provider(self.seeded(), ['arm', 'open', 'down', 'down', 'close'])['steps']
        opened, first, second, closed = steps[1:]
        self.assertEqual(first['count'], opened['count'])
        self.assertEqual(second['count'], opened['count'])
        self.assertEqual(first['destroyed'] - opened['destroyed'], 0)
        self.assertEqual(second['destroyed'] - first['destroyed'], 0)
        self.assertTrue(all(alpha == 0 for alpha in closed['destroyedAlphas']))
        self.assertEqual(closed['count'], 0)
        self.assertEqual(sum(text.startswith('>  ') for text in first['texts']), 1)

    def test_pool_stays_stable_across_repeated_open_close(self):
        actions = ['arm'] + ['open', 'down', 'close'] * 20
        steps = self.provider(self.seeded(), actions)['steps']
        opened = [step for step in steps if step['open']]
        self.assertTrue(opened)
        self.assertEqual(len({step['allocations'] for step in opened}), 1)
        closed = steps[3::3]
        self.assertTrue(all(step['count'] == 0 for step in closed))
        self.assertTrue(all(step['hidden'] and all(not e['text'] for e in step['hidden']) for step in closed))
        self.assertTrue(all(step['destroyed'] == 0 for step in steps))

    def test_rendered_choice_lines_fit_measured_canvas(self):
        opened = self.provider(self.seeded('zm_modded_map',
            perks=list(perk_table())[:8],
            weapons=[{'id': 'x' * 60, 'clip': 2147483647, 'reserve': 2147483647, 'upgrade': 1}, None, None]),
            ['arm', 'hold', 'restored_fixture', 'startup'], map_key='zm_modded_map')['steps'][-1]
        elements = [e for e in opened['elements'] if e.get('text')]
        self.assertGreaterEqual(len(elements), 10)
        for e in elements:
            lines = e['text'].split('\n')
            scale = e['fontscale']
            self.assertGreaterEqual(scale, 1.0)
            width = max(map(len, lines)) * GLYPH_ADVANCE * scale
            self.assertGreaterEqual(e['x'] - width / 2, -320, e['text'])
            self.assertLessEqual(e['x'] + width / 2, 320, e['text'])
            self.assertGreaterEqual(e['y'] - LINE_HEIGHT * scale / 2, -240, e['text'])
            self.assertLessEqual(e['y'] + (len(lines) - 0.5) * LINE_HEIGHT * scale, 240, e['text'])
            if abs(e['x']) == 105 and e['y'] >= -110:
                self.assertLessEqual(width, 210, e['text'])
            if e['x'] in (60, 150) and e['y'] >= 30:
                self.assertLessEqual(width, 90, e['text'])

    def test_extreme_round_and_upgraded_weapon_are_rendered_in_full(self):
        maximum = 2147483647
        weapon = {'id': 'ray_gun_zm', 'clip': maximum, 'reserve': maximum, 'upgrade': 1}
        opened = self.provider(self.seeded('zm_modded_map', round=maximum,
                                           weapons=[weapon, weapon, weapon]),
                               ['arm', 'hold', 'restored_fixture', 'startup'],
                               map_key='zm_modded_map')['steps'][-1]
        lines = '\n'.join(opened['texts']).split('\n')
        self.assertIn('ROUND 2147483647', lines)
        self.assertTrue(any(line.endswith(' - ROUND 2147483647') for line in lines))
        self.assertEqual(lines.count('RAY GUN'), 3)
        self.assertEqual(lines.count('2147483647/2147483647 UP'), 3)
        self.assertIn('FRAG GRENADE', lines)
        inventory = next(e for e in opened['elements'] if '2147483647/2147483647 UP' in (e.get('text') or ''))
        self.assertTrue(all(len(line) * GLYPH_ADVANCE <= 210 for line in inventory['text'].split('\n')))
        self.assertLessEqual(inventory['y'] + (len(inventory['text'].split('\n')) - 0.5) * LINE_HEIGHT,
                             30 - LINE_HEIGHT / 2)

    def test_mixed_perks_appear_once(self):
        opened = self.provider(self.seeded('zm_transit', perks=['specialty_armorvest',
                               'specialty_additionalprimaryweapon']), ['arm', 'open'],
                               map_key='zm_transit')['steps'][-1]
        self.assertEqual(opened['materials'].count('specialty_juggernaut_zombies'), 1)
        self.assertEqual('\n'.join(opened['texts']).split('\n').count('MULE KICK'), 1)

    # --- entry latch and HUD result ---------------------------------------

    def test_close_reports_what_the_hud_did(self):
        # panel(0) must forward the HUD's answer: when the panel is already gone
        # (death, boundary watcher) there was nothing to close and 0 is the truth.
        out = self.provider(self.seeded(), ['arm', 'open', 'hudclose', 'close'])
        self.assertEqual(out['steps'][2]['value'], 1)   # the HUD closed it
        self.assertEqual(out['steps'][3]['value'], 0)   # the provider had nothing left
        self.assertEqual(out['steps'][3]['open'], 0)

    def test_confirm_from_the_hud_key_handler_sets_the_default_intent(self):
        out = self.provider(self.seeded(), ['arm', 'open', 'confirm'])
        chosen = out['steps'][-1]
        self.assertEqual(chosen['intent'], 'resume')
        self.assertEqual(out['intent'], 'resume')
        self.assertEqual(chosen['open'], 0)
        self.assertEqual(chosen['count'], 0)
        self.assertIn('provider: intent resume', ' '.join(out['trace']))

    def test_confirm_after_navigation_selects_the_next_choice(self):
        out = self.provider(self.seeded(), ['arm', 'open', 'down', 'confirm'])
        self.assertEqual(out['intent'], 'new_replace')
        self.assertEqual(out['steps'][-1]['open'], 0)
        self.assertEqual(out['steps'][-1]['count'], 0)

    def test_provider_close_releases_the_entry_latch(self):
        # The in-world entry opens the read-only list through the panel seam and
        # sets its own latch; the provider closes that list on selection/back/
        # death/boundary without the entry ever seeing it. If the latch survived,
        # entry::poll() would refuse to open anything for the rest of the round.
        out = self.provider(self.seeded(),
                            ['arm', 'gate', 'entry_arm', 'entry', 'close', 'entry_release'])
        values = [step['value'] for step in out['steps']]
        self.assertEqual(values, [1, 0, 1, 1, 1, 1])
        self.assertEqual(out['steps'][3]['mode'], 'list')
        self.assertEqual(out['steps'][3]['entry_open'], 1)
        self.assertEqual(out['steps'][4]['value'], 1)      # the HUD really closed
        self.assertEqual(out['steps'][4]['entry_open'], 0)  # latch released
        self.assertEqual(out['steps'][5]['open'], 1)       # and it can reopen
        self.assertEqual(out['steps'][5]['entry_open'], 1)


if __name__ == '__main__':
    unittest.main(verbosity=2)
