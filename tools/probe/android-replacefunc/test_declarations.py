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


def run(path, *args):
    return subprocess.run([sys.executable, str(INSTALL), '--config', str(path), *args],
                          text=True, capture_output=True)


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
        self.assertIn('keys[keys.size] = "delegate"', fresh)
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

    def test_no_forbidden_output(self):
        self.assertNotRegex(self.source.lower(), r'\b(?:printline|println|iprintln)\s*\(')


class Model(unittest.TestCase):
    """Expected key patterns for the outcomes the probe must distinguish.

    A detoured saved address re-enters the replacement twice before the depth
    guard fires, so that outcome is three invocations and a recursion flag, not
    two: the pattern is what the operator matches against, not a simulation.
    """

    OUTCOMES = {
        # (mode, patch): (calls, delegate, recursion, power)
        ('control', 'none'): (0, '', 0, 1),
        ('qual_nodelegate', 'intercept'): (1, '', 0, 0),
        ('qual_saved', 'saved-value'): (1, 'returned', 0, 1),
        ('qual_saved', 'detour-address'): (3, 'returned', 1, 0),
        # late install: accepted after the call started, never invoked.
        ('qual_saved', 'none'): (0, '', 0, 1),
    }

    def test_distinguishable_outcomes(self):
        # `control` and a late install share the (0, '', 0, 1) pattern; the
        # discriminating key there is `stage` (control vs installed_qual).
        self.assertEqual(len(set(self.OUTCOMES.values())), 4)
        self.assertEqual(self.OUTCOMES[('control', 'none')], (0, '', 0, 1))
        self.assertEqual(self.OUTCOMES[('qual_nodelegate', 'intercept')], (1, '', 0, 0))
        self.assertEqual(self.OUTCOMES[('qual_saved', 'saved-value')], (1, 'returned', 0, 1))
        self.assertEqual(self.OUTCOMES[('qual_saved', 'detour-address')], (3, 'returned', 1, 0))
        self.assertEqual(self.OUTCOMES[('qual_saved', 'none')], (0, '', 0, 1))

    def test_guard_threshold_matches_the_table(self):
        source = (HERE / 'zzz_sq_replacefunc.gsc').read_text()
        self.assertIn('if (level.sq_rf_calls > 2)', source)
        self.assertEqual(self.OUTCOMES[('qual_saved', 'detour-address')][0], 3)


if __name__ == '__main__':
    unittest.main()
