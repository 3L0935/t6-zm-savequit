#!/usr/bin/env python3
"""Check that the opt-in probe installer cannot declare the save pool."""
import subprocess
import sys
import tempfile
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / 'tools/lib'))
from savequit_contract import declarations, getfunction_probe_declarations


class ProbeDeclarations(unittest.TestCase):
    def test_opt_in_is_idempotent_and_disjoint(self):
        keys = getfunction_probe_declarations()
        self.assertTrue(keys)
        self.assertFalse(set(keys) & set(declarations()))
        with tempfile.TemporaryDirectory() as tmp:
            config = Path(tmp) / 'config.cfg'
            config.write_text('seta unrelated "keep"\n')
            cmd = [sys.executable, str(ROOT / 'tools/install_save_keys.py'),
                   '--config', str(config), '--getfunction-probe']
            subprocess.run(cmd, check=True, capture_output=True)
            once = config.read_text()
            subprocess.run(cmd, check=True, capture_output=True)
            subprocess.run(cmd + ['--verify'], check=True, capture_output=True)
            self.assertEqual(once, config.read_text())
            self.assertEqual({line.split()[1] for line in once.splitlines()
                              if line.startswith('seta sq_')}, set(keys))


if __name__ == '__main__':
    unittest.main()
