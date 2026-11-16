"""Offline acceptance tests for the HUD provider (map-start intent question).

The provider, the real HUD renderer (with mock elements), the integration seam
and the storage reader all execute from their real sources through
tools/lib/gsc_offline.js. Only the VM is absent: a selection is delivered by
calling the same callback the HUD thread calls after it closed its elements,
and raw-button frames can execute the real polling loop up to its wait.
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


def provider_limit(name):
    """A numeric line budget of the real provider, never a copy of it.

    The inventory band is decided in `_savequit_provider.gsc`: three weapon
    lines normally, two when a perk has to be drawn as text. The tests read the
    value instead of restating it, so a change to the budget cannot silently
    pass here.
    """
    source = (ROOT / 'mod/_savequit_provider.gsc').read_text()
    match = re.search(rf'\n{name}\(\) \{{ return (\d+); \}}', source)
    if not match:
        raise AssertionError(f'{name}() not found in _savequit_provider.gsc')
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


def state(map_key='zm_transit', **changes):
    value = {key: json.loads(default) for key, source, kind, default in ROWS}
    value.update(launch={'asset': map_key, 'mode': 'zclassic', 'location': 'transit'})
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

    def provider(self, keys, actions, map_key='zm_transit', round_number=1):
        request = dict(op='provider', keys=keys, actions=actions, map=map_key,
                       round=round_number)
        return self.run_gsc(**request)['result']

    def seeded(self, map_key='zm_transit', **changes):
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
        self.assertEqual(opened['header'], 'TRANZIT - ROUND 23')
        self.assertEqual(opened['title'], 'TRANZIT - ROUND 23')
        labels = [row['label'] for row in opened['rows']]
        self.assertEqual([row['key'] for row in opened['rows']],
                         ['resume', 'new_replace', 'new_nosave'])
        self.assertTrue(labels[0].startswith('RESUME\n'))
        self.assertIn('ROUND 23', labels[0])
        self.assertIn('REPLACE THE SAVE', labels[1])
        self.assertIn('NO SAVING', labels[2])

    def test_choice_header_names_each_zone_from_the_stored_identity(self):
        # The header reads the same stored identity as the list label: the asset
        # is zm_transit in every case, only mode and location tell them apart.
        # Unknown combinations fall back to the old asset display.
        cases = [
            ({'asset': 'zm_transit', 'mode': 'zclassic', 'location': 'transit'}, 'TRANZIT'),
            ({'asset': 'zm_transit', 'mode': 'zstandard', 'location': 'transit'}, 'BUS DEPOT'),
            ({'asset': 'zm_transit', 'mode': 'zstandard', 'location': 'town'}, 'TOWN'),
            ({'asset': 'zm_transit', 'mode': 'zstandard', 'location': 'farm'}, 'FARM'),
            ({'asset': 'zm_transit', 'mode': 'zstandard', 'location': 'diner'}, 'DINER'),
            ({'asset': 'zm_transit', 'mode': 'zcustom', 'location': 'town'}, 'TRANSIT'),
        ]
        for launch, expected in cases:
            with self.subTest(launch=launch):
                keys = self.seeded(launch['asset'], launch=launch)
                out = self.run_gsc(op='provider', keys=keys, actions=['arm', 'open'],
                                   map=launch['asset'], round=1,
                                   launch_dvars={'ui_gametype': launch['mode'],
                                                 'ui_zm_mapstartlocation': launch['location']})['result']
                opened = out['steps'][-1]
                self.assertEqual(opened['open'], 1)
                self.assertEqual(opened['header'], expected + ' - ROUND 23')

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

    def test_mid_round_panel_opens_the_read_only_list(self):
        # After the gate the same provider serves the consultation list the
        # in-world entry reaches; the question is no longer offered.
        out = self.provider(self.seeded(), ['arm', 'gate', 'open'])
        opened = out['steps'][-1]
        self.assertEqual(opened['value'], 1)
        self.assertEqual(opened['mode'], 'list')
        self.assertEqual(opened['title'], 'SAVED GAMES')
        self.assertTrue(any('TRANZIT' in text and 'ROUND 23' in text
                            for text in opened['texts']))
        closed = self.provider(self.seeded(), ['arm', 'gate', 'open', 'close'])
        self.assertEqual(closed['steps'][-1]['value'], 1)
        self.assertEqual(closed['steps'][-1]['open'], 0)
        self.assertEqual(closed['intent'], 'none')

    def test_gate_refreshes_factory_identity_before_opening_menu(self):
        launch = {'asset': 'zm_factory', 'mode': 'zclassic', 'location': 'factory'}
        for stale in (dict(launch, location='rooftop'),
                      dict(launch, asset='zm_highrise', location='rooftop'), launch):
            out = self.run_gsc(op='provider', keys=self.seeded('zm_factory', launch=launch),
                map='zm_factory', launch_dvars={'ui_zm_mapstartlocation': 'factory'},
                gate_fixture=state('zm_factory', launch=launch), gate_answer='resume',
                actions=['arm', {'op': 'launch_cache', 'value': stale}, 'hold'])['result']
            first = next((event for event in out['gateEvents'] if isinstance(event, dict)), None)
            self.assertIsNotNone(first, 'the stale cache must not bypass the startup menu')
            self.assertEqual(first['open'], 1)
            self.assertEqual(first['entered'], 0)
            self.assertEqual(out['intent'], 'resume')
            self.assertEqual(out['gateEvents'].count('restore'), 1)

    def test_gate_asks_before_replay_and_applies_only_resume(self):
        for answer in ('resume', 'new_replace', 'new_nosave', None):
            with self.subTest(answer=answer):
                out = self.run_gsc(op='provider', keys=self.seeded(), map='zm_transit',
                    round=1, gate_fixture=state('zm_transit'), gate_answer=answer,
                    actions=['arm', 'hold', 'startup', 'startup'])['result']
                first = next(event for event in out['gateEvents'] if isinstance(event, dict))
                self.assertEqual(first['open'], 1)
                self.assertEqual(first['entered'], 0)
                self.assertEqual(first['restored'], 0)
                self.assertEqual(first['writes'], [['sq_intent', '']])
                self.assertEqual(out['intent'], answer or 'resume')
                self.assertEqual(out['entered'], 1)
                self.assertEqual(out['previous_calls'], 1)
                events = out['gateEvents']
                self.assertLess(events.index('question'), events.index('choice_complete'))
                self.assertLess(events.index('choice_complete'), events.index('previous'))
                self.assertEqual(out['gateEvents'].count('read_restore'),
                                 int(answer in ('resume', None)))
                self.assertEqual(out['gateEvents'].count('restore'),
                                 int(answer in ('resume', None)))
                self.assertEqual(out['gateTicks'], 1800 if answer is None else 1)
                self.assertEqual(out['gateEvents'].count('map_start'), 0)
                if answer in ('resume', None):
                    self.assertLess(out['gateEvents'].index('previous'), out['gateEvents'].index('restore'))
                self.assertEqual(out['gateEvents'].count('pre_restore'), int(answer in ('resume', None)))
                self.assertEqual(out['trace'].count('provider: choice open'), 1)
                self.assertEqual(out['steps'][-1]['value'], 0)
                self.assertEqual(out['keys'].get('sq_intent'), '')
                self.assertFalse(out['steps'][-1]['open'])
        source = (ROOT / 'mod/_savequit_main.gsc').read_text()
        self.assertLess(source.index('::hold_choice()'), source.index('::map_start();'))
        # The question must come before the map's own wait callback, so the
        # intro blackscreen is not dead time in front of the panel.
        gate = source[source.index('sq_map_start_hold()'):]
        self.assertLess(gate.index('::hold_choice()'),
                        gate.index('[[previous]]();'))
        for file in ('_savequit_main.gsc', '_savequit_provider.gsc', '_savequit_resume.gsc'):
            self.assertNotIn('map_restart', (ROOT / 'mod' / file).read_text())

    def test_startup_order_and_retry_after_open_failure(self):
        out = self.run_gsc(op='provider', keys=self.seeded(), map='zm_transit',
            round=1, gate_fixture=state('zm_transit'), open_failures=1,
            gate_answer='resume', actions=['arm', 'hold', 'startup'])['result']
        self.assertEqual(out['order'], ['arm', 'choice', 'choice', 'map_start', 'startup_tick'])
        self.assertEqual(out['gateTicks'], 2)
        self.assertEqual(out['gateEvents'].count('restore'), 1)
        self.assertEqual(out['trace'].count('provider: choice open'), 1)

    # --- D2, gate-bypass guard (research/zombie-spawn-hold.md §4) -----------

    def test_choice_never_opens_once_the_round_driver_passed_without_the_gate(self):
        # (a) The stock driver stamped level.round_start_time (`_zm.gsc:3454`)
        # and no `hold` ran: the spawner is live, so the choice must not open.
        for keys in (self.seeded(), {'sq_ready': '1'}):
            with self.subTest(saved=len(keys) > 1):
                out = self.run_gsc(op='provider', keys=keys, map='zm_transit', round=1,
                                   round_start_time=12000,
                                   actions=['arm', 'open', 'close', 'open', 'close', 'open'])['result']
                for step in out['steps'][1:]:
                    self.assertNotEqual(step.get('mode'), 'choice')
                opened = out['steps'][1]
                self.assertTrue(opened['value'] == 0 or opened['mode'] == 'list')
                self.assertEqual(out['intent'], 'none')
                self.assertEqual(out['entered'], 0)
                self.assertEqual(out['order'].count('choice'), 0)
                # One note per level, not one per reopen (latch on rt.provider).
                self.assertEqual(out['trace'].count('provider: gate bypassed'), 1)
        out = self.run_gsc(op='provider', keys=self.seeded(), map='zm_transit', round=1,
                           round_start_time=12000, actions=['arm', 'open'])['result']
        self.assertEqual(out['steps'][-1]['mode'], 'list')
        self.assertEqual(out['steps'][-1]['open'], 1)

    def test_driver_stamp_arriving_later_closes_the_choice_route(self):
        # The stamp lands while the level runs: the first open still asks, a
        # reopen after the stamp serves the list.
        out = self.provider(self.seeded(), ['arm', 'open',
                                            {'op': 'round_start', 'value': 5000},
                                            'close', 'open'])
        self.assertEqual(out['steps'][1]['mode'], 'choice')
        self.assertEqual(out['steps'][-1]['mode'], 'list')
        self.assertEqual(out['trace'].count('provider: gate bypassed'), 1)

    def test_choice_still_opens_before_the_gate_when_the_driver_is_at_zero(self):
        # (b) `_zm.gsc:840` zeroes the stamp: the driver has not reached the
        # spawner, so the map-start question is still the right surface.
        out = self.run_gsc(op='provider', keys=self.seeded(), map='zm_transit', round=1,
                           round_start_time=0, actions=['arm', 'open'])['result']
        opened = out['steps'][-1]
        self.assertEqual(opened['value'], 1)
        self.assertEqual(opened['mode'], 'choice')
        self.assertEqual(out['entered'], 0)
        self.assertNotIn('provider: gate bypassed', out['trace'])

    def test_gate_that_ran_is_not_reported_as_bypassed(self):
        # The gate ran (map_start marked rt.entered, the hold set
        # sq_map_start_complete), then the driver stamped: list, no bypass note.
        out = self.run_gsc(op='provider', keys=self.seeded(), map='zm_transit', round=1,
                           gate_fixture=state('zm_transit'), gate_answer='resume',
                           actions=['arm', 'hold', {'op': 'round_start', 'value': 9000},
                                    'open'])['result']
        self.assertEqual(out['entered'], 1)
        self.assertNotEqual(out['steps'][-1].get('mode'), 'choice')
        self.assertNotIn('provider: gate bypassed', out['trace'])

    def test_android_restore_probe_observes_canonical_gate(self):
        resume = (ROOT / 'mod/_savequit_resume.gsc').read_text()
        reader = (ROOT / 'tools/probe/restore-android/reader/zzz_sq_restore.gsc').read_text()
        self.assertIn('::set_intent( "resume" )', resume)
        self.assertLess(resume.index('::arm()'), resume.index('::set_intent('))
        self.assertIn('if (!scripts\\zm\\_savequit_resume::install("resume"))', reader)
        self.assertIn('level.sq_runtime.restored', reader)
        self.assertIn('level.sq_map_start_complete', reader)
        self.assertIn('SQ FAIL restore refused: ', reader)
        self.assertIn('level.sq_restore_report', reader)
        self.assertNotIn('level.sq_restored', reader)
        self.assertNotIn('level.sq_restore_error', reader)

    def test_android_restore_probe_waits_for_gate_completion(self):
        for success, final in ((True, 'restored'), (False, 'refused')):
            with self.subTest(success=success):
                result = self.run_gsc(op='restore_probe_gate', success=success)['result']
                self.assertEqual(result['observed'], ['waiting', 'waiting', final])
                self.assertEqual(result['value'], int(success))

    def test_warning_reading_refreshes_the_startup_timeout(self):
        out = self.run_gsc(op='provider', keys=self.seeded(), map='zm_transit',
            round=1, gate_fixture=state('zm_transit'), warning_tick=1780,
            actions=['arm', 'hold'])['result']
        self.assertEqual(out['gateTicks'], 3580)
        self.assertEqual(out['gateEvents'].count('restore'), 1)
        self.assertIn('provider: startup timeout resume', out['trace'])

    def test_explicit_new_game_launch_does_not_ask(self):
        for intent in ('new_replace', 'new_nosave'):
            out = self.provider(dict(self.seeded(), sq_intent=intent), ['arm', 'hold', 'startup'])
            self.assertEqual(out['intent'], intent)
            self.assertEqual(out['entered'], 1)
            self.assertNotIn('provider: choice open', out['trace'])

    def test_unreadable_inventory_does_not_prevent_gate_question(self):
        keys = self.seeded()
        for key in keys:
            if re.search(r'_c[0-9]+$', key):
                keys[key] = 'corrupt'
        out = self.run_gsc(op='provider', keys=keys, map='zm_transit', round=1,
            gate_answer='new_nosave', actions=['arm', 'hold', 'startup'])['result']
        self.assertEqual(next(event for event in out['gateEvents'] if isinstance(event, dict))['open'], 1)
        self.assertEqual(out['intent'], 'new_nosave')
        self.assertTrue(any('save unreadable' in tag for tag in out['trace']))

    def test_startup_without_save_is_inert(self):
        out = self.provider({'sq_ready': '1'}, ['arm', 'hold', 'startup'])
        self.assertEqual(out['steps'][-1]['value'], 0)
        self.assertNotIn('provider: choice open', out['trace'])

    def test_raw_input_works_before_gate_return(self):
        # entered remains false: the panel loop must not depend on a round
        # callback returning, elapsed time, or a boundary notification.
        for button, intent in [('use', 'new_replace'), ('melee', 'new_replace'),
                               ('frag', 'none')]:
            with self.subTest(button=button):
                out = self.provider(self.seeded(), ['arm', 'open',
                    {'op': 'buttons', 'down': ['attack']},
                    {'op': 'buttons', 'down': []},
                    {'op': 'buttons', 'down': ['aim']},
                    {'op': 'buttons', 'down': []},
                    {'op': 'buttons', 'down': ['attack']},
                    {'op': 'buttons', 'down': []},
                    {'op': 'buttons', 'down': [button]}])
                self.assertEqual(out['entered'], 0)
                self.assertEqual(out['intent'], intent)
                self.assertEqual(out['steps'][-1]['open'], 0)
                self.assertIn('panel: polling 1', out['trace'])
                self.assertIn('panel: input up', out['trace'])
                self.assertIn('panel: input down', out['trace'])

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
        self.assertIn('TRANZIT - ROUND 23', opened['texts'])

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

    # --- the text fallback owns the third inventory line -------------------

    def weapon_column(self, opened):
        """The inventory text element: the block that starts with a weapon."""
        inventory = [e for e in opened['elements'] if 'AK74U' in (e.get('text') or '')]
        self.assertEqual(len(inventory), 1, [e.get('text') for e in opened['elements']])
        return inventory[0]

    def test_text_fallback_owns_the_third_weapon_line(self):
        # TranZit holds the Juggernog icon but not Mule Kick's, so the perk is a
        # label: the panel keeps two weapon lines and drops the equipment line.
        # The saved third weapon is the documented cost of that trade
        # (notes/BACKLOG.md, "Panel: third weapon under a text fallback").
        three = [{'id': 'ak74u_zm', 'clip': 20, 'reserve': 120, 'upgrade': 0},
                 {'id': 'galil_zm', 'clip': 30, 'reserve': 150, 'upgrade': 1},
                 {'id': 'ray_gun_zm', 'clip': 3, 'reserve': 9, 'upgrade': 0}]
        opened = self.provider(self.seeded('zm_transit', weapons=three,
                                           equipment=['frag_grenade_zm'],
                                           perks=['specialty_armorvest',
                                                  'specialty_additionalprimaryweapon']),
                               ['arm', 'open'], map_key='zm_transit')['steps'][-1]
        lines = '\n'.join(opened['texts']).split('\n')
        # one perk still has its icon; the other one is the text that owns the line
        self.assertIn('specialty_juggernaut_zombies', opened['materials'])
        self.assertIn('MULE KICK', lines)
        inventory = self.weapon_column(opened)
        self.assertEqual(len(inventory['text'].split('\n')), provider_limit('fallback_weapon_max'))
        self.assertEqual(inventory['text'], 'AK74U  20/120\nGALIL  30/150  UP')
        self.assertNotIn('RAY GUN  3/9', inventory['text'])
        self.assertNotIn('FRAG GRENADE', lines)

    def test_icon_perks_keep_three_weapons_and_the_equipment_line(self):
        # The control case: zm_tomb precaches Mule Kick's material, so every
        # perk is an icon and the extra line stays a weapon's.
        three = [{'id': 'ak74u_zm', 'clip': 20, 'reserve': 120, 'upgrade': 0},
                 {'id': 'galil_zm', 'clip': 30, 'reserve': 150, 'upgrade': 1},
                 {'id': 'ray_gun_zm', 'clip': 3, 'reserve': 9, 'upgrade': 0}]
        opened = self.provider(self.seeded('zm_tomb', weapons=three,
                                           equipment=['frag_grenade_zm'],
                                           perks=['specialty_additionalprimaryweapon']),
                               ['arm', 'open'], map_key='zm_tomb')['steps'][-1]
        self.assertEqual([m for m in opened['materials'] if m != 'black'],
                         ['specialty_additionalprimaryweapon_zombies'])
        inventory = self.weapon_column(opened)
        self.assertEqual(len(inventory['text'].split('\n')), provider_limit('weapon_max'))
        self.assertIn('RAY GUN  3/9', inventory['text'])
        self.assertIn('FRAG GRENADE', '\n'.join(opened['texts']))

    def test_a_save_without_perks_keeps_the_full_inventory(self):
        # No perk, so nothing is drawn as text and no line is reserved.
        three = [{'id': 'ak74u_zm', 'clip': 20, 'reserve': 120, 'upgrade': 0},
                 {'id': 'galil_zm', 'clip': 30, 'reserve': 150, 'upgrade': 0},
                 {'id': 'ray_gun_zm', 'clip': 3, 'reserve': 9, 'upgrade': 0}]
        opened = self.provider(self.seeded('zm_modded_map', weapons=three,
                                           equipment=['frag_grenade_zm'], perks=[]),
                               ['arm', 'open'], map_key='zm_modded_map')['steps'][-1]
        inventory = self.weapon_column(opened)
        self.assertEqual(len(inventory['text'].split('\n')), provider_limit('weapon_max'))
        self.assertIn('FRAG GRENADE', '\n'.join(opened['texts']))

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
        key = 'zm_' + 'm' * 30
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
        # Eight text labels: the third weapon line and the equipment line are
        # the text block's, as recorded by test_text_fallback_owns_the_third_weapon_line.
        joined = '\n'.join(texts)
        self.assertTrue(any('GALIL' in text for text in texts))
        self.assertNotIn('RAY GUN', joined)
        self.assertNotIn('FRAG GRENADE', joined)
        self.assertTrue(all(e.get('alpha') == 0 for e in opened['elements'] if e.get('text') == ''))

    def test_startup_choice_uses_centered_bounded_columns(self):
        opened = self.provider(self.seeded(),
                               ['arm', 'open'])['steps'][-1]
        rows = [e for e in opened['elements'] if e.get('text') and
                ('NEW GAME' in e['text'] or 'RESUME\nROUND ' in e['text'])]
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
            ['arm', 'open'], map_key='zm_modded_map')['steps'][-1]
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
                               ['arm', 'open'],
                               map_key='zm_modded_map')['steps'][-1]
        lines = '\n'.join(opened['texts']).split('\n')
        self.assertIn('ROUND 2147483647', lines)
        self.assertTrue(any(line.endswith(' - ROUND 2147483647') for line in lines))
        # A modded map has no proven perk material, so the text fallback keeps
        # two weapon lines and no equipment line (provider_limit below).
        limit = provider_limit('fallback_weapon_max')
        self.assertEqual(lines.count('RAY GUN'), limit)
        self.assertEqual(lines.count('2147483647/2147483647 UP'), limit)
        self.assertNotIn('FRAG GRENADE', lines)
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
