"""The startup latency probe stays opt-in and its keys stay out of the save pool."""
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path.insert(0, str(HERE.parents[1] / 'lib'))
import savequit_contract as contract

# The writer split is declared once in the contract: the mod helper emits one
# clock per point, the standalone probe its own start and the sampled counters.
MOD_POINTS = set(contract.LATENCY_MOD_POINTS)
PROBE_ONLY = set(contract.LATENCY_PROBE_POINTS)


def function_bodies(source):
    """Map function name -> body, for the flat GSC files used here."""
    import re
    return {match.group(1): match.group(2) for match in
            re.finditer(r'^([a-z_]\w*)\(\)\s*\n\{(.*?)^\}', source, re.S | re.M)}


class LatencyProbeDeclarationTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.probe = (HERE / 'zzz_sq_latency.gsc').read_text()
        cls.helper = (ROOT / 'mod/_savequit_latency.gsc').read_text()
        cls.readme = (HERE / 'README.md').read_text()

    def test_lab_keys_are_declared_and_outside_the_pool(self):
        lab = contract.latency_probe_declarations()
        self.assertEqual(sorted(lab), sorted(contract.LATENCY_PROBE_KEYS))
        production = contract.install_declarations()
        for key in lab:
            self.assertNotIn(key, production, f'{key} leaked into the save pool')

    def test_every_key_is_declared_empty_in_the_readme(self):
        for key in contract.LATENCY_PROBE_KEYS:
            self.assertIn(f'seta {key} "', self.readme,
                          f'{key} is not in the README protocol')

    def test_the_two_writers_split_the_keys_exactly(self):
        import re
        probe_names = set(re.findall(r'\b(?:setdvar|getdvar)\s*\(\s*"([^"]+)"', self.probe))
        helper_names = set(re.findall(r'\bsetdvar\s*\(\s*"([^"]+)"', self.helper))
        self.assertEqual(probe_names, PROBE_ONLY | {'sq_latency_gate'})
        self.assertEqual(helper_names, MOD_POINTS)
        self.assertEqual(probe_names | helper_names, set(contract.LATENCY_PROBE_KEYS))

    def test_every_mod_stamp_is_armed_by_the_probe_gate(self):
        bodies = function_bodies(self.helper)
        self.assertTrue(any('setdvar' in body for body in bodies.values()))
        for name, body in bodies.items():
            if 'setdvar(' in body:
                self.assertIn('!armed()', body,
                              f'{name} writes a dvar without the armed() guard')
        self.assertIn('getdvar("sq_latency_gate") != "arm"', bodies['armed'])

    def test_the_probe_is_inert_without_the_gate(self):
        init = function_bodies(self.probe)['init']
        self.assertIn('getdvar("sq_latency_gate") != "arm"', init)
        self.assertLess(init.index('getdvar('), init.index('setdvar('),
                        'the probe must test the gate before its first write')
        self.assertNotRegex(self.probe.lower(), r'\b(?:printline|println|iprintln|logprint)\b')

    def test_all_eight_points_are_wired_in_the_mod(self):
        call_sites = {
            'mod/_savequit_main.gsc': (
                '::arm()', '::gate_enter()', '::restore_end()', '::gate_exit()'),
            'mod/_savequit_hud.gsc': (
                '::panel_request()', '::panel_first_tick()', '::panel_first_input()'),
            'mod/main.gsc': ('::entry_tick()',),
        }
        for relative, calls in call_sites.items():
            source = (ROOT / relative).read_text()
            for call in calls:
                self.assertIn('_savequit_latency' + call, source,
                              f'{relative} does not call {call}')

    def test_installer_option_declares_only_the_lab_keys(self):
        with tempfile.TemporaryDirectory() as directory:
            config = Path(directory) / 'config_zm.cfg'
            config.write_text('seta unrelated "1"\n')
            result = subprocess.run(
                [sys.executable, str(ROOT / 'tools/install_save_keys.py'),
                 '--config', str(config), '--latency-probe', '--dry-run'],
                capture_output=True, text=True, check=False)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertIn(f'would add {len(contract.LATENCY_PROBE_KEYS)} declarations',
                          result.stdout)


if __name__ == '__main__':
    unittest.main()
