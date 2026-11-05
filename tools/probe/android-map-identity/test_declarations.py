import importlib.util
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import unittest

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
spec = importlib.util.spec_from_file_location('identity_config', HERE / 'configure.py')
config = importlib.util.module_from_spec(spec)
spec.loader.exec_module(config)
sys.path.insert(0, str(ROOT / 'tools/lib'))
import savequit_contract


def run(path, action):
    return subprocess.run([sys.executable, str(HERE / 'configure.py'), action,
                           '--config', str(path)], capture_output=True, text=True)


class IdentityProbeTest(unittest.TestCase):
    def test_declare_reset_and_missing(self):
        self.assertEqual(len(config.KEYS), len(set(config.KEYS)))
        self.assertFalse(set(config.KEYS) & set(savequit_contract.install_declarations()))
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / 'config.cfg'
            path.write_text('seta unrelated "preserve"\n')
            self.assertEqual(run(path, 'declare').returncode, 0)
            declared = path.read_text()
            for key in config.KEYS:
                self.assertIn(f'seta {key} ""', declared)
            self.assertEqual(run(path, 'declare').returncode, 0)
            self.assertEqual(path.read_text(), declared)
            path.write_text(declared.replace('seta sq_mi_round_group ""\n', ''))
            before = path.read_text()
            self.assertNotEqual(run(path, 'reset').returncode, 0)
            self.assertEqual(path.read_text(), before)
            path.write_text(declared.replace('""', '"old"'))
            self.assertEqual(run(path, 'reset').returncode, 0)
            reset = path.read_text()
            self.assertIn('seta unrelated "preserve"', reset)
            for key in config.KEYS:
                if key != 'sq_mi_run':
                    self.assertIn(f'seta {key} ""', reset)
            self.assertRegex(reset, r'seta sq_mi_run "\d{8}T\d{12}Z"')

    def test_source_contract(self):
        source = (HERE / 'zzz_sq_map_identity.gsc').read_text()
        init = source.split('init()\n{', 1)[1].split('\n}', 1)[0]
        self.assertLess(init.index('if (getdvar("sq_mi_gate") != "arm") return;'), init.index('level.sq_mi_started = 1'))
        self.assertLess(init.index('!sq_mi_fresh()'), init.index('setdvar("sq_mi_probe_run"'))
        fresh = source.split('sq_mi_fresh()\n{', 1)[1].split('\n}', 1)[0]
        expected = set(config.KEYS) - {'sq_mi_gate', 'sq_mi_run'}
        self.assertEqual({'sq_mi_' + s for s in re.findall(r'keys\[keys.size\] = "([^"]+)"', fresh)}, expected)
        self.assertIn('level waittill("start_of_round")', source)
        self.assertIn('level.round_number != 1', source)
        self.assertLess(source.index('sq_mi_snapshot("round")'), source.index('setdvar("sq_mi_round_done"'))
        self.assertNotRegex(source.lower(), r'\b(?:printline|println|iprintln)\s*\(')
        for field in config.FIELDS:
            self.assertIn('"_' + field + '"', source)


if __name__ == '__main__':
    unittest.main()
