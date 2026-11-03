#!/usr/bin/env python3
"""The lab installer declares exactly the dvars used by the probe."""
import re
import subprocess
import sys
import tempfile
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / 'tools/lib'))
import savequit_contract as contract


class ZombieProbeDeclarations(unittest.TestCase):
    def test_isolated_idempotent_and_complete(self):
        source = (ROOT / 'tools/probe/android-zombie/zzz_sq_zombie.gsc').read_text()
        used = set(re.findall(r'(?:getdvar|setdvar)\("(sq_zombie_[a-z]+)"', source))
        keys = contract.zombie_probe_declarations()
        self.assertTrue(used)
        self.assertEqual(used, set(keys))
        self.assertFalse(set(keys) & set(contract.install_declarations()))
        with tempfile.TemporaryDirectory() as tmp:
            config = Path(tmp) / 'config.cfg'
            config.write_text('seta unrelated "keep"\n')
            cmd = [sys.executable, str(ROOT / 'tools/install_save_keys.py'),
                   '--config', str(config), '--zombie-probe']
            subprocess.run(cmd, check=True, capture_output=True)
            once = config.read_text()
            subprocess.run(cmd, check=True, capture_output=True)
            subprocess.run(cmd + ['--verify'], check=True, capture_output=True)
            self.assertEqual(once, config.read_text())
            self.assertEqual({line.split()[1] for line in once.splitlines()
                              if line.startswith('seta sq_')}, set(keys))


if __name__ == '__main__':
    unittest.main()
