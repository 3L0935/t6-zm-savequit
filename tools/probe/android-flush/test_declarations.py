#!/usr/bin/env python3
"""Check the isolated flush probe and its explicit lab declarations."""
from pathlib import Path
import re
import unittest

HERE = Path(__file__).resolve().parent

class ProbeDeclarations(unittest.TestCase):
    def test_probe_dvars_are_declared_in_lab_runbook(self):
        source = (HERE / "zzz_sq_flush.gsc").read_text()
        readme = (HERE / "README.md").read_text()
        names = re.findall(r"\b(?:setdvar|getdvar)\s*\(\s*\"([^\"]+)\"", source)
        self.assertEqual(set(names), {"sq_diag_probe_nonce", "sq_diag_probe_write"})
        for name in names:
            self.assertIn("seta " + name, readme)
        self.assertEqual(len(re.findall(r"\bsetdvar\s*\(", source)), 1)
        self.assertNotRegex(source, r"\b(?:map_restart|PrintLine|cmdexec)\s*\(")

if __name__ == "__main__":
    unittest.main()
