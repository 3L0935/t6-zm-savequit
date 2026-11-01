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
import subprocess
import unittest

from savequit_contract import Store, ROWS, write_call

ROOT = Path(__file__).resolve().parents[2]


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
        self.assertIn('REPLACE THE SAVE AFTER ROUND 1', labels[1])
        self.assertIn('WITHOUT WRITING ANY SAVE', labels[2])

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

    def test_dismiss_and_death_close_without_intent_and_write_nothing(self):
        for ending in ('dismiss', 'death'):
            with self.subTest(ending=ending):
                out = self.provider(self.seeded(), ['arm', 'open', ending])
                closed = out['steps'][-1]
                self.assertEqual(closed['value'], 1)
                self.assertEqual(closed['open'], 0)
                self.assertEqual(closed['count'], 0)
                self.assertEqual(out['intent'], 'none')
                # arm only clears the launch dvar; no save key was touched.
                self.assertEqual(out['writes'], [['sq_intent', '']])

    def test_timeout_closes_without_intent(self):
        out = self.provider(self.seeded(), ['arm', 'map_start_choice'], timeout=2)
        settled = out['steps'][-1]
        self.assertEqual(settled['value'], 1)                # the question was shown
        self.assertEqual(settled['open'], 0)                 # then closed
        self.assertEqual(settled['count'], 0)
        self.assertEqual(out['intent'], 'none')
        self.assertEqual(out['writes'], [['sq_intent', '']])
        self.assertIn('choice timed out', ' '.join(out['trace']))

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
        self.assertIn('choice settled resume', ' '.join(out['trace']))
        self.assertIn('intent resume', ' '.join(out['trace']))

    def test_map_start_choice_is_skipped_when_an_intent_already_exists(self):
        keys = dict(self.seeded(), sq_intent='resume')
        out = self.provider(keys, ['arm', 'map_start_choice'], timeout=2)
        self.assertEqual(out['steps'][-1]['value'], 0)
        self.assertEqual(out['steps'][-1]['count'], 0)
        self.assertEqual(out['intent'], 'resume')

    def test_shutdown_releases_an_open_panel(self):
        out = self.provider(self.seeded(), ['arm', 'open', 'shutdown'])
        ended = out['steps'][-1]
        self.assertEqual(ended['value'], 1)
        self.assertEqual(ended['open'], 0)
        self.assertEqual(ended['count'], 0)
        self.assertEqual(out['intent'], 'none')

    # --- content ----------------------------------------------------------

    def test_inventory_shows_weapons_ammo_equipment_and_perk_icons(self):
        opened = self.provider(self.seeded(), ['arm', 'open'])['steps'][-1]
        texts = ' | '.join(opened['texts'])
        self.assertIn('AK74U  20/120', texts)
        self.assertIn('FRAG GRENADE', texts)
        self.assertIn('specialty_juggernaut_zombies', opened['materials'])
        self.assertIn('specialty_quickrevive_zombies', opened['materials'])
        # the header and the choice rows are still text, never a bare icon square
        self.assertIn('TEST - ROUND 23', opened['texts'])

    def test_unknown_perk_falls_back_to_its_name(self):
        opened = self.provider(self.seeded(perks=['specialty_finalstand', 'specialty_custom']),
                               ['arm', 'open'])['steps'][-1]
        self.assertNotIn('specialty_finalstand', opened['materials'])
        texts = ' | '.join(opened['texts'])
        self.assertIn("WHO'S WHO", texts)
        self.assertIn('CUSTOM', texts)

    def test_equipment_is_dropped_when_three_weapons_are_saved(self):
        three = [{'id': 'ak74u_zm', 'clip': 20, 'reserve': 120, 'upgrade': 0},
                 {'id': 'galil_zm', 'clip': 30, 'reserve': 150, 'upgrade': 1},
                 {'id': 'ray_gun_zm', 'clip': 3, 'reserve': 9, 'upgrade': 0}]
        opened = self.provider(self.seeded(weapons=three,
                                           equipment=['frag_grenade_zm']),
                               ['arm', 'open'])['steps'][-1]
        texts = ' | '.join(opened['texts'])
        self.assertIn('AK74U  20/120', texts)
        self.assertIn('GALIL  30/150  UP', texts)
        self.assertIn('RAY GUN  3/9', texts)
        self.assertNotIn('FRAG GRENADE', texts)

    def test_long_modded_map_key_keeps_the_header_short(self):
        key = 'zm_' + 'm' * 60
        opened = self.provider(self.seeded(key), ['arm', 'open'],
                               map_key=key)['steps'][-1]
        header = opened['header']
        self.assertLessEqual(len(header), 24 + len(' - ROUND 23'))
        self.assertTrue(header.endswith('... - ROUND 23'))


if __name__ == '__main__':
    unittest.main(verbosity=2)
