"""Route R3 (drop-in declaration): the rendered cfg and the one-exec runtime.

research/release-packaging.md §A.2, §A.5. The build renders players/t6sq_declare.cfg
from the contract (tools/render_declare_cfg.py); _savequit_declare.gsc execs it
once on the first launch, only when sq_ready is neither "1" nor "d" (the
data-loss invariant: in that state no save can exist).
"""
import json
import re
import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / 'tools'))
sys.path.insert(0, str(ROOT / 'tools' / 'lib'))

import render_declare_cfg  # noqa: E402
from savequit_contract import READY_KEY, install_declarations  # noqa: E402
from session_guard_tests import ask, close, runner  # noqa: E402

DECLARE = '_savequit_declare.gsc'
SETA = re.compile(r'^seta ([A-Za-z0-9_]+) "([^"]*)"$')


def code(text):
    """Source without // comments (prose quotes the command too)."""
    return '\n'.join(line.split('//', 1)[0] for line in text.splitlines())


def parse(data):
    rows = []
    for line in data.decode('ascii').splitlines():
        match = SETA.match(line)
        assert match, line
        rows.append(match.groups())
    return rows


class DeclareCfgRoundTripTests(unittest.TestCase):
    """The shipped file is the contract, line for line."""

    def test_rendered_cfg_round_trips_to_install_declarations(self):
        rows = parse(render_declare_cfg.render())
        contract = install_declarations()
        self.assertEqual(len(rows), len(contract))
        self.assertEqual(len(rows), 320)
        self.assertEqual(len({key for key, _ in rows}), len(rows), 'duplicate key')
        self.assertEqual([key for key, _ in rows][:-1],
                         [key for key in contract if key != READY_KEY])
        expected = dict(contract, **{READY_KEY: 'd'})
        self.assertEqual(dict(rows), expected)

    def test_ready_is_the_last_line_and_pending(self):
        rows = parse(render_declare_cfg.render())
        self.assertEqual(rows[-1], (READY_KEY, 'd'))
        self.assertNotIn(READY_KEY, [key for key, _ in rows[:-1]])

    def test_only_plain_seta_lines(self):
        data = render_declare_cfg.render()
        self.assertTrue(data.endswith(b'\n'))
        self.assertNotIn(b';', data)
        self.assertNotIn(b'//', data)
        self.assertNotIn(b'\r', data)
        for line in data.decode('ascii').splitlines():
            self.assertTrue(line.startswith('seta '), line)

    def test_names_match_the_runtime_command(self):
        self.assertEqual(render_declare_cfg.RELATIVE, 'players/t6sq_declare.cfg')
        self.assertEqual(render_declare_cfg.EXEC_NAME, 't6sq_declare')

    def test_built_file_is_the_rendering(self):
        built = ROOT / 'build' / 'mod' / render_declare_cfg.RELATIVE
        if not built.is_file():
            self.skipTest('no build/mod; run tools/build_mod.sh --compile-gsc')
        self.assertEqual(built.read_bytes(), render_declare_cfg.render())


class DeclareSourceTests(unittest.TestCase):
    """Shape of the runtime: one literal exec, wired before arm, bundled."""

    def setUp(self):
        self.source = code((ROOT / 'mod' / DECLARE).read_text())

    def test_single_cmdexec_with_the_literal_command(self):
        calls = re.findall(r'\bcmdexec\s*\(\s*"([^"]*)"\s*\)', self.source)
        self.assertEqual(calls, ['exec ' + render_declare_cfg.EXEC_NAME])
        self.assertEqual(len(re.findall(r'\bcmdexec\s*\(', self.source)), 1)

    def test_exec_sits_in_the_exec_branch_only(self):
        body = self.source[self.source.index('declare_run()\n{'):]
        body = body[:body.index('\n}\n')]
        branch = body.index('if (action == "exec")')
        self.assertLess(body.index('if (action == "none") return 1;'), branch)
        self.assertLess(branch, body.index('cmdexec('))

    def test_poll_bound_is_ten_seconds(self):
        self.assertIn('return 200;', self.source)
        self.assertIn('wait 0.05;', self.source)

    def test_no_print_family(self):
        self.assertNotRegex(self.source, r'\b(?:PrintLine|println|iprintln|iprintlnbold)\s*\(')

    def test_bundled_into_the_runtime_file(self):
        bundles = json.loads((ROOT / 'mod' / 'bundles.json').read_text())['bundles']
        owners = [name for name, files in bundles.items() if DECLARE in files]
        self.assertEqual(owners, ['sq_runtime.gsc'])

    def test_main_declares_before_arming(self):
        main = code((ROOT / 'mod' / 'main.gsc').read_text())
        init = re.search(r'^init\(\)\s*\{(.*?)^\}', main, re.M | re.S).group(1)
        self.assertLess(init.index('_savequit_declare::declare_pending()'), init.index('::arm()'))
        later = re.search(r'^sq_declare_then_init\(\)\s*\{(.*?)^\}', main, re.M | re.S).group(1)
        self.assertEqual(later.split(), [
            'scripts\\zm\\_savequit_declare::declare_run();',
            'if', '(scripts\\zm\\_savequit_declare::declare_pending())', 'return;',
            'init();'])

    def test_no_other_module_execs_the_file(self):
        for path in (ROOT / 'mod').glob('*.gsc'):
            if path.name == DECLARE:
                continue
            self.assertNotIn('t6sq_declare', code(path.read_text()), path.name)


class DeclareRunTests(unittest.TestCase):
    """declare_run() executed offline, the exec modelled from the real cfg."""

    @classmethod
    def setUpClass(cls):
        cls.node = runner()
        cls.cfg = render_declare_cfg.render().decode('ascii')

    @classmethod
    def tearDownClass(cls):
        close(cls.node)

    def run_declare(self, ready, exec_mode='apply', node=None, **extra):
        keys = {} if ready is None else {'sq_ready': ready}
        request = dict(op='declare', keys=keys, exec=exec_mode, cfg=self.cfg,
                       players=[{'origin': [0, 0, 0]}], **extra)
        return ask(node or self.node, request)['result']

    def test_ready_one_never_execs_and_writes_nothing(self):
        out = self.run_declare('1')
        self.assertEqual(out['value'], 1)
        self.assertEqual(out['flushes'], [])
        self.assertEqual(out['writes'], [])
        self.assertEqual(out['pending'], 0)

    def test_ready_d_flips_without_exec(self):
        out = self.run_declare('d')
        self.assertEqual(out['value'], 1)
        self.assertEqual(out['flushes'], [])
        self.assertEqual(out['writes'], [['sq_ready', '1']])
        self.assertEqual(out['keys']['sq_ready'], '1')
        self.assertEqual(out['available'], 1)

    def test_undeclared_profile_execs_once_and_declares_the_contract(self):
        for ready in (None, '', '0', 'x'):
            with self.subTest(ready=ready):
                out = self.run_declare(ready)
                self.assertEqual(out['flushes'], ['exec t6sq_declare'])
                self.assertEqual(out['value'], 1)
                self.assertEqual(out['pending'], 0)
                self.assertEqual(out['available'], 1)
                expected = dict(install_declarations())
                self.assertEqual({k: out['keys'][k] for k in expected}, expected)
                self.assertEqual(out['writes'], [['sq_ready', '1']])
                self.assertIn('sq_declare|applied|0\n', out['logs'])
                self.assertEqual(out['hud'], [])

    def test_refresh_lifts_a_cached_unavailable_runtime(self):
        out = self.run_declare('', preinstall=True)
        self.assertEqual(out['before'], 0)
        self.assertEqual(out['available'], 1)

    def test_lost_exec_times_out_inert_and_asks_for_a_relaunch(self):
        out = self.run_declare('', exec_mode='drop')
        self.assertEqual(out['value'], 0)
        self.assertEqual(out['pending'], 1)
        self.assertEqual(out['flushes'], ['exec t6sq_declare'])
        self.assertEqual(out['writes'], [])
        self.assertEqual(out['keys'], {'sq_ready': ''})
        self.assertTrue(any(line.startswith('sq_declare|timeout|') for line in out['logs']))
        self.assertEqual(out['hud'][0][0], 'status')
        self.assertIn('RELAUNCH THE GAME ONCE', out['hud'][0][1])
        self.assertEqual(out['hud'][-1], ['clear'])

    def test_refused_session_never_execs(self):
        for ready in ('', 'd'):
            with self.subTest(ready=ready):
                out = self.run_declare(ready, session={'online': 1})
                self.assertEqual(out['value'], 0)
                self.assertEqual(out['flushes'], [])
                self.assertEqual(out['writes'], [])


class DeclareMutationTests(unittest.TestCase):
    """Each guard of the invariant is load-bearing."""

    MUTATIONS = {
        'one_is_declared': ('    if (value == "1") return "none";\n', ''),
        'd_flips': ('    if (value == "d") return "flip";\n', ''),
    }

    def test_every_fragment_exists(self):
        source = (ROOT / 'mod' / DECLARE).read_text()
        for old, _ in self.MUTATIONS.values():
            self.assertEqual(source.count(old), 1)

    def test_removing_a_guard_execs_over_a_declared_profile(self):
        cfg = render_declare_cfg.render().decode('ascii')
        for case, ready in (('one_is_declared', '1'), ('d_flips', 'd')):
            old, new = self.MUTATIONS[case]
            node = runner({'file': DECLARE, 'old': old, 'new': new})
            try:
                out = ask(node, dict(op='declare', keys={'sq_ready': ready}, exec='apply',
                                     cfg=cfg, players=[{'origin': [0, 0, 0]}]))['result']
            finally:
                close(node)
            with self.subTest(case=case):
                self.assertEqual(out['flushes'], ['exec t6sq_declare'],
                                 case + ': the guard does not stop the exec')


if __name__ == '__main__':
    unittest.main(verbosity=2)
