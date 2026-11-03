"""The map_restart lab keys stay out of the production save pool."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / 'lib'))
import savequit_contract as contract


class RestartProbeDeclarationTests(unittest.TestCase):
    def test_lab_keys_are_declared_and_outside_the_pool(self):
        lab = contract.restart_probe_declarations()
        self.assertEqual(sorted(lab), sorted(contract.RESTART_PROBE_KEYS))
        production = contract.install_declarations()
        for key in lab:
            self.assertNotIn(key, production, f'{key} leaked into the save pool')

    def test_gate_is_the_only_non_empty_value(self):
        self.assertEqual(contract.restart_probe_declarations(),
                         {key: '' for key in contract.RESTART_PROBE_KEYS})


if __name__ == '__main__':
    unittest.main()
