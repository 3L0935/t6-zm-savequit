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


def run(path, *args):
    return subprocess.run([sys.executable, str(INSTALL), '--config', str(path), *args],
                          text=True, capture_output=True)


class ProbeTests(unittest.TestCase):
    def test_declarations_reset_and_missing_key(self):
        keys = contract.NUKETOWN_PROBE_KEYS
        self.assertEqual(len(keys), len(set(keys)))
        self.assertFalse(set(keys) & set(contract.install_declarations()))
        with tempfile.TemporaryDirectory() as tmp:
            config = Path(tmp) / 'config.cfg'
            config.write_text('seta unrelated "preserve"\n')
            self.assertEqual(run(config, '--nuketown-probe').returncode, 0)
            declared = config.read_text()
            for key in keys:
                self.assertIn(f'seta {key} ""', declared)
            config.write_text(declared.replace('seta sq_nk_59_e ""\n', ''))
            before = config.read_text()
            self.assertNotEqual(run(config, '--nuketown-reset').returncode, 0)
            self.assertEqual(config.read_text(), before)
            config.write_text(declared.replace('""', '"old"'))
            self.assertEqual(run(config, '--nuketown-reset').returncode, 0)
            reset = config.read_text()
            self.assertIn('seta unrelated "preserve"', reset)
            for key in keys:
                if key != 'sq_nk_run':
                    self.assertIn(f'seta {key} ""', reset)
            self.assertRegex(reset, r'seta sq_nk_run "\d{8}T\d{12}Z"')

    def test_inert_and_freshness_before_any_write(self):
        source = (HERE / 'zzz_sq_nuketown.gsc').read_text()
        init = source.split('init()\n{', 1)[1].split('\n}', 1)[0]
        self.assertLess(init.index('if (getdvar("sq_nk_gate") != "arm") return;'), init.index('level.sq_nk_started = 1'))
        self.assertLess(init.index('!sq_nk_fresh()'), init.index('setdvar("sq_nk_probe_run"'))
        self.assertIn('i < 60', source)
        self.assertIn('wait 2;', source)
        self.assertNotRegex(source.lower(), r'\b(?:printline|println|iprintln)\s*\(')

if __name__ == '__main__':
    unittest.main()
