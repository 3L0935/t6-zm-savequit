import re
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path.insert(0, str(ROOT / 'tools/lib'))
import savequit_contract as contract

INSTALL = ROOT / 'tools/install_save_keys.py'
SOURCE = HERE / 'zzz_sq_replacefunc.gsc'
README = HERE / 'README.md'
MODES = ('control', 'qual_nodelegate', 'qual_saved', 'getfn_saved', 'utility', 'missing')

# Extracted stock trees (git-ignored, linked as artifacts/ in a worktree).
STOCK_TREES = (
    ROOT / 'artifacts/map-compatibility/source',
    ROOT / 'artifacts/pc-round-source-recovered/source',
)


def run(path, *args):
    return subprocess.run([sys.executable, str(INSTALL), '--config', str(path), *args],
                          text=True, capture_output=True)


def function_span(text, name):
    """Return (start, end) offsets of `name(...) { ... }`, or None."""
    match = re.search(r'(?m)^' + re.escape(name) + r'\s*\([^)]*\)\s*\n\{', text)
    if not match:
        return None
    depth = 0
    for index in range(match.end() - 1, len(text)):
        if text[index] == '{':
            depth += 1
        elif text[index] == '}':
            depth -= 1
            if depth == 0:
                return match.start(), index
    return None


def line_of(text, offset):
    return text.count('\n', 0, offset) + 1


class Declarations(unittest.TestCase):
    def test_declared_once_reset_and_missing_key(self):
        keys = contract.REPLACEFUNC_PROBE_KEYS
        self.assertEqual(len(keys), len(set(keys)))
        self.assertFalse(set(keys) & set(contract.install_declarations()))
        with tempfile.TemporaryDirectory() as tmp:
            config = Path(tmp) / 'config.cfg'
            config.write_text('seta unrelated "preserve"\n')
            self.assertEqual(run(config, '--replacefunc-probe').returncode, 0)
            declared = config.read_text()
            for key in keys:
                self.assertEqual(declared.count(f'seta {key} "'), 1)
            # Idempotent, and --verify accepts the complete set.
            self.assertEqual(run(config, '--replacefunc-probe').returncode, 0)
            self.assertEqual(config.read_text(), declared)
            self.assertEqual(run(config, '--replacefunc-probe', '--verify').returncode, 0)
            # Reset refuses and leaves the file untouched when one key is gone.
            broken = declared.replace('seta sq_rf_delegate ""\n', '')
            config.write_text(broken)
            self.assertNotEqual(run(config, '--replacefunc-reset').returncode, 0)
            self.assertEqual(config.read_text(), broken)
            # A complete set is cleared, keeps unrelated lines, stamps the token.
            config.write_text(declared.replace('""', '"old"'))
            self.assertEqual(run(config, '--replacefunc-reset').returncode, 0)
            reset = config.read_text()
            self.assertIn('seta unrelated "preserve"', reset)
            for key in keys:
                if key != 'sq_rf_run':
                    self.assertIn(f'seta {key} ""', reset)
            self.assertRegex(reset, r'seta sq_rf_run "\d{8}T\d{12}Z"')


class Source(unittest.TestCase):
    def setUp(self):
        self.source = SOURCE.read_text()
        self.readme = README.read_text()

    def test_every_written_key_is_declared(self):
        written = set(re.findall(r'setdvar\(\s*"(sq_rf_[a-z_]+)"', self.source))
        # gate/when/mode/run are read by the probe, never written by it.
        self.assertEqual(written, set(contract.REPLACEFUNC_PROBE_KEYS)
                         - {'sq_rf_gate', 'sq_rf_when', 'sq_rf_mode', 'sq_rf_run'})

    def test_gate_and_fresh_run_precede_any_write(self):
        main = self.source.split('main()\n{', 1)[1].split('\n}\n', 1)[0]
        init = self.source.split('init()\n{', 1)[1].split('\n}\n', 1)[0]
        for body in (main, init):
            self.assertLess(body.index('getdvar("sq_rf_gate") != "arm"'),
                            body.index('setdvar('))
        # probe_run is only copied after the freshness guard in each path.
        self.assertLess(main.index('sq_rf_fresh()'), main.index('setdvar("sq_rf_probe_run"'))
        init_guard = init.index('if (!sq_rf_fresh())')
        self.assertLess(init_guard, init.index('setdvar("sq_rf_probe_run"'))
        fresh = self.source.split('sq_rf_fresh()\n{', 1)[1].split('\n}\n', 1)[0]
        # Every result key of the monitor must be part of the freshness reset.
        monitor = self.source.split('sq_rf_monitor()\n{', 1)[1].split('\n}\n', 1)[0]
        for key in re.findall(r'setdvar\(\s*"(sq_rf_[a-z_]+)"', monitor):
            self.assertIn(f'keys[keys.size] = "{key[len("sq_rf_"):]}"', fresh, key)
        self.assertIn('getdvar("sq_rf_probe_run") != ""', fresh)

    def test_cases_are_covered_exactly(self):
        for mode in MODES:
            self.assertIn(f'mode == "{mode}"', self.source)
            self.assertIn(f'`{mode}`', self.readme)
        self.assertIn('replacefunc( maps\\mp\\zm_nuked_perks::turn_perks_on', self.source)
        self.assertIn('replacefunc( original, ::sq_rf_replacement )', self.source)
        self.assertIn('replacefunc( common_scripts\\utility::flag_set', self.source)

    def test_recursion_guard_and_delegation_scope(self):
        self.assertIn('if (level.sq_rf_calls > 2)', self.source)
        self.assertIn('setdvar("sq_rf_recursion", "1")', self.source)
        self.assertIn('[[ level.sq_rf_original ]]()', self.source)
        # Only the two saved-original cases delegate; a literal-reference case
        # must never call an original it never captured.
        self.assertIn('if (mode != "qual_saved" && mode != "getfn_saved") return;',
                      self.source)

    def test_monitor_reads_the_discriminating_observable(self):
        monitor = self.source.split('sq_rf_monitor()\n{', 1)[1].split('\n}\n', 1)[0]
        self.assertIn('level.local_doors_stay_open', monitor)
        self.assertIn('level.power_local_doors_globally', monitor)
        self.assertIn('setdvar("sq_rf_doors"', monitor)
        # power_on stays published, but only as the documented secondary key.
        self.assertIn('setdvar("sq_rf_power"', monitor)
        self.assertIn('zm_nuked_standard.gsc:21', self.source)

    def test_no_forbidden_output(self):
        self.assertNotRegex(self.source.lower(), r'\b(?:printline|println|iprintln)\s*\(')


class StockObservable(unittest.TestCase):
    """The probe's observable must remain the one unique to the stock body.

    Fails (never skips) when the extracted stock trees are absent: a guard that
    silently passes on a worktree without artifacts/ is worse than no guard.
    """

    def setUp(self):
        missing = [str(path) for path in STOCK_TREES if not path.is_dir()]
        if missing:
            self.fail('extracted stock source tree missing: ' + ', '.join(missing)
                      + ' — link artifacts/ (git-ignored) into this worktree; '
                        'this guard must not be skipped')

    def assignments(self, field, tree):
        """Every `level.<field> = <value>;` site in one extracted tree."""
        pattern = re.compile(r'(?m)^\s*level\.' + field + r'\s*=\s*([^;]+);')
        sites = []
        for path in sorted(tree.rglob('*.gsc')):
            text = path.read_text(errors='replace')
            for match in pattern.finditer(text):
                sites.append((path, line_of(text, match.start()),
                              match.group(1).strip()))
        return sites

    def test_observable_fields_have_a_single_setter(self):
        # The two extracted trees are mirrors of the same stock sources, so the
        # guard counts per tree and then checks that both agree on the path.
        for field in ('local_doors_stay_open', 'power_local_doors_globally'):
            seen = []
            for tree in STOCK_TREES:
                sites = self.assignments(field, tree)
                self.assertEqual(len(sites), 1,
                                 f'level.{field} must have exactly one setter in '
                                 f'{tree}: {[(p.name, l) for p, l, _ in sites]}')
                path, _line, value = sites[0]
                self.assertEqual(path.name, '_zm_game_module.gsc')
                self.assertEqual(value, '1')
                text = path.read_text()
                span = function_span(text, 'turn_power_on_and_open_doors')
                self.assertIsNotNone(
                    span, 'setter is not inside turn_power_on_and_open_doors')
                self.assertIn(f'level.{field} = 1;', text[span[0]:span[1]])
                seen.append(path.relative_to(tree).parts[-4:])
            self.assertEqual(seen[0], seen[1],
                             'the two stock trees disagree on the setter path')

    def test_the_two_door_fields_are_set_together(self):
        for tree in STOCK_TREES:
            first = self.assignments('local_doors_stay_open', tree)[0]
            second = self.assignments('power_local_doors_globally', tree)[0]
            self.assertEqual(first[0], second[0])
            self.assertEqual(second[1] - first[1], 1)

    def test_nuketown_has_one_caller_inside_turn_perks_on(self):
        patch = STOCK_TREES[0] / 'zm_nuked_patch'
        self.assertTrue(patch.is_dir(), f'missing Nuketown patch: {patch}')
        callers = []
        for path in sorted(patch.rglob('*.gsc')):
            text = path.read_text(errors='replace')
            for match in re.finditer(r'turn_power_on_and_open_doors', text):
                callers.append((path, line_of(text, match.start()), text))
        self.assertEqual(len(callers), 1,
                         f'Nuketown must call it exactly once: '
                         f'{[(p.name, l) for p, l, _ in callers]}')
        path, line, text = callers[0]
        self.assertEqual(path.name, 'zm_nuked_perks.gsc')
        span = function_span(text, 'turn_perks_on')
        self.assertIsNotNone(span)
        self.assertTrue(line_of(text, span[0]) <= line <= line_of(text, span[1]),
                        'the only caller is not inside turn_perks_on')

    def test_delivery_chain_is_still_the_documented_one(self):
        base = STOCK_TREES[0] / 'zm_nuked_patch/maps/mp'
        nuked = (base / 'zm_nuked.gsc').read_text()
        self.assertIn('level thread maps\\mp\\zm_nuked_perks::perks_from_the_sky();',
                      nuked)
        perks = (base / 'zm_nuked_perks.gsc').read_text()
        span = function_span(perks, 'perks_from_the_sky')
        self.assertIsNotNone(span)
        self.assertRegex(perks[span[0]:span[1]],
                         r'\{\s*level thread turn_perks_on\(\);')
        turn = function_span(perks, 'turn_perks_on')
        self.assertIsNotNone(turn)
        body = perks[turn[0]:turn[1]]
        self.assertIn('wait 3;', body)
        self.assertIn('turn_power_on_and_open_doors', body)

    def test_power_on_is_not_discriminating(self):
        # The rejected observable is documented as reachable without the body:
        # the Nuketown gamemode sets it in map main, outside turn_perks_on.
        standard = (STOCK_TREES[0]
                    / 'zm_nuked_patch/maps/mp/zm_nuked_standard.gsc').read_text()
        main = function_span(standard, 'main')
        self.assertIsNotNone(main)
        self.assertIn('flag_set( "power_on" );', standard[main[0]:main[1]])
        self.assertNotIn('turn_perks_on', standard)
        module = (STOCK_TREES[0]
                  / 'zm_transit_dr_patch/maps/mp/zombies/_zm_game_module.gsc').read_text()
        span = function_span(module, 'turn_power_on_and_open_doors')
        self.assertIsNotNone(span)
        self.assertIn('flag_set( "power_on" );', module[span[0]:span[1]])


class ReplacementModel(unittest.TestCase):
    """Simulation of sq_rf_replacement, driven by the source's own constants.

    The threshold and the delegating modes are parsed from the GSC, so the
    simulation fails if the probe's control flow moves away from what the
    documented outcomes describe.
    """

    @classmethod
    def setUpClass(cls):
        source = SOURCE.read_text()
        threshold = re.search(r'if \(level\.sq_rf_calls > (\d+)\)', source)
        gate = re.search(r'if \(mode != "(\w+)" && mode != "(\w+)"\) return;', source)
        if not threshold or not gate:
            raise AssertionError('replacement guard not found in the probe source')
        cls.threshold = int(threshold.group(1))
        cls.delegating_modes = frozenset(gate.groups())

    def simulate(self, mode, delegation):
        """Run the replacement as written; return the keys it would publish.

        `delegation` is None (no saved original), "body" (the saved value runs
        turn_power_on_and_open_doors) or "detour" (the saved value points back
        at the replacement).
        """
        state = {'calls': 0, 'delegate': '', 'recursion': '', 'doors': 0}

        def body():
            state['doors'] = 1

        def replacement():
            state['calls'] += 1
            if state['calls'] > self.threshold:
                state['recursion'] = '1'
                return
            if mode not in self.delegating_modes:
                return
            if delegation is None:
                state['delegate'] = 'no_original'
                return
            state['delegate'] = 'entered'
            (body if delegation == 'body' else replacement)()
            state['delegate'] = 'returned'

        replacement()
        return state

    def test_intercept_without_delegation_leaves_the_body_unrun(self):
        state = self.simulate('qual_nodelegate', None)
        self.assertEqual(state['calls'], 1)
        self.assertEqual(state['delegate'], '')
        self.assertEqual(state['doors'], 0)

    def test_saved_value_reaches_the_original_body_once(self):
        state = self.simulate('qual_saved', 'body')
        self.assertEqual(state['calls'], 1)
        self.assertEqual(state['delegate'], 'returned')
        self.assertEqual(state['recursion'], '')
        self.assertEqual(state['doors'], 1)

    def test_detour_address_recurses_to_the_guard(self):
        state = self.simulate('qual_saved', 'detour')
        self.assertEqual(state['calls'], self.threshold + 1)
        self.assertEqual(state['recursion'], '1')
        # No invocation ever reached the original body.
        self.assertEqual(state['doors'], 0)

    def test_guard_threshold_matches_the_table(self):
        self.assertEqual(self.threshold, 2)
        self.assertEqual(self.delegating_modes, {'qual_saved', 'getfn_saved'})


if __name__ == '__main__':
    unittest.main()
