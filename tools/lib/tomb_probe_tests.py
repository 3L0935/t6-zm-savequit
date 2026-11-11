"""Origins device probe (mod/_savequit_tomb_probe.gsc) and its save fixtures.

Owner document: research/tomb-device-probe.md. The probe is engine-only (its
loops need a VM, tools/lib/gsc_offline.js ENGINE_ONLY), so these tests are
static over its source plus a read-back of the fixtures:
- the probe calls no write builtin, every logprint line carries the sq_tomb_
  prefix, it references no map script directly and is fused into sq_maps
  (TombProbeLintTests); each lint is shown to bite on a mutated copy;
- tools/lib/fixtures/tomb/*.json are byte-identical to what
  tools/tomb_fixtures.py generates, and each fixture's dvar tokens read back
  to its state through the Python contract and through the real mod/*.gsc
  store (TombFixtureTests).
"""
import json
from pathlib import Path
import re
import subprocess
import sys
import unittest

from gsc_testkit import GSCRunner
from savequit_contract import Store, decode_token, declarations, state_key

ROOT = Path(__file__).resolve().parents[2]
PROBE = ROOT / 'mod/_savequit_tomb_probe.gsc'
FIXTURES = ROOT / 'tools/lib/fixtures/tomb'
FIXTURE_NAMES = ('e2-six', 'e2-six-lost', 'e4-v2-fire-upgraded', 'e5-v2-pieces-taken')

# Builtins and statements that change game state. The probe may only read;
# its one write is its own level.sq_tomb journal struct.
WRITE_CALLS = ('setdvar', 'cmdexec', 'flag_set', 'flag_clear', 'set_world_clientfield',
               'setclientfield', 'giveweapon', 'takeweapon', 'setweaponammoclip',
               'setweaponammostock', 'trigger_on', 'trigger_off', 'delete', 'setmodel',
               'ent_flag_set', 'ent_flag_clear', 'givemaxammo', 'switchtoweapon',
               'setorigin', 'setplayerangles', 'playsound')


def code_of(text):
    """Source without comments, so the lint judges calls, not their naming."""
    lines = []
    for line in text.splitlines():
        if line.strip().startswith('#'):
            continue
        lines.append(line.split('//', 1)[0])
    return '\n'.join(lines)


def lint(text):
    """Names of the read-only rules a probe source breaks (empty = clean)."""
    code = code_of(text)
    broken = []
    for name in WRITE_CALLS:
        if re.search(r'\b' + name + r'\s*\(', code, re.I):
            broken.append('write:' + name)
    for chain in re.findall(r'\blevel((?:\.\w+|\[[^\]]*\])+)\s*(?:\+\+|--|[+\-*/]?=(?!=))', code):
        if not re.match(r'\.sq_tomb\b', chain):
            broken.append('assign:level')
    if re.search(r'\bnotify\s*\(', code):
        broken.append('notify')
    for call in re.findall(r'logprint\s*\((.*)\);', code):
        if not call.strip().startswith('"sq_tomb_"'):
            broken.append('prefix')
    if re.search(r'\bmaps\\', code):
        broken.append('map_reference')
    return broken


class TombProbeLintTests(unittest.TestCase):
    def setUp(self):
        self.text = PROBE.read_text()

    def test_probe_source_is_read_only_and_prefixed(self):
        self.assertEqual(lint(self.text), [])
        self.assertEqual(len(re.findall(r'logprint\s*\(', code_of(self.text))), 1)

    def test_each_lint_bites(self):
        anchor = '    p.seq++;\n'
        self.assertIn(anchor, self.text)
        for injected, rule in (('    setdvar("sq_x", "1");\n', 'write:setdvar'),
                               ('    flag_set("power_on");\n', 'write:flag_set'),
                               ('    level notify("power_on");\n', 'notify'),
                               ('    level.round_number = 3;\n', 'assign:level'),
                               ('    logprint("x\\n");\n', 'prefix'),
                               ('    maps\\mp\\zm_tomb_utility::x();\n', 'map_reference')):
            with self.subTest(rule=rule):
                self.assertIn(rule, lint(self.text.replace(anchor, injected + anchor, 1)))

    def test_probe_is_fused_into_sq_maps_and_threaded_once(self):
        bundles = json.loads((ROOT / 'mod/bundles.json').read_text())
        homes = [name for name, files in bundles['bundles'].items()
                 if isinstance(files, list) and '_savequit_tomb_probe.gsc' in files]
        self.assertEqual(homes, ['sq_maps.gsc'])
        entry = (ROOT / 'mod/main.gsc').read_text()
        self.assertEqual(entry.count('_savequit_tomb_probe::'), 1)
        self.assertIn('level thread scripts\\zm\\_savequit_tomb_probe::tp_start();', entry)
        # Off zm_tomb the thread returns before its first wait.
        start = self.text[self.text.index('tp_start()\n{'):]
        self.assertTrue(start.split('\n')[2].strip().startswith('if (!tp_active()) return 0;'))


class TombFixtureTests(GSCRunner):
    def fixtures(self):
        return {name: json.loads((FIXTURES / f'{name}.json').read_text()) for name in FIXTURE_NAMES}

    def test_fixtures_match_their_generator(self):
        run = subprocess.run([sys.executable, str(ROOT / 'tools/tomb_fixtures.py'), '--check'],
                             capture_output=True, text=True)
        self.assertEqual(run.returncode, 0, run.stdout + run.stderr)
        self.assertIn('OK: 4 fixtures byte-identical', run.stdout)
        self.assertEqual(sorted(p.stem for p in FIXTURES.glob('*.json')), sorted(FIXTURE_NAMES))

    def test_fixture_tokens_read_back_through_contract_and_gsc_store(self):
        for name, doc in self.fixtures().items():
            with self.subTest(fixture=name):
                self.assertEqual(doc['key'], state_key(doc['state']))
                self.assertEqual(doc['state']['launch'],
                                 {'asset': 'zm_tomb', 'mode': 'zclassic', 'location': 'tomb'})
                self.assertLessEqual(set(doc['tokens']), set(declarations()))
                store = Store()
                store.keys = {k: decode_token(v) for k, v in doc['tokens'].items()}
                self.assertEqual(store.read(doc['key']), doc['state'])
                out = self.sequence([{'op': 'read', 'map': doc['key']}], doc['tokens'])
                self.assertEqual(out['result'][0]['error'], '')
                self.assertEqual(out['result'][0]['value'], doc['state'])

    def test_fixture_power_payloads(self):
        docs = self.fixtures()
        six = ['generator_start_bunker', 'generator_tank_trench', 'generator_mid_trench',
               'generator_nml_right', 'generator_nml_left', 'generator_church']
        self.assertEqual(docs['e2-six']['state']['power'],
                         {'model': 'tomb.world', 'version': 1,
                          'data': {'generators': six, 'lost': False, 'staffs': 'pristine'}})
        self.assertTrue(docs['e2-six-lost']['state']['power']['data']['lost'])
        for name in ('e4-v2-fire-upgraded', 'e5-v2-pieces-taken'):
            self.assertEqual(docs[name]['state']['power']['model'], 'tomb.world')
            self.assertEqual(docs[name]['state']['power']['version'], 2)


if __name__ == '__main__':
    unittest.main()
