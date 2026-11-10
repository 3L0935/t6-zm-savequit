#!/usr/bin/env python3
"""The 64-script budget model must reproduce the measured loader logs.

`tools/lib/script_budget.py` is only trusted because it reproduces, on the
2026-11-10 device listing, what T6Requiem 2.3 logged on that device:

- zm_transit + mods/DLC5 (`t6requiem_log-1255.txt`, excerpt committed in
  research/evidence/script-cap/loader-log-1255-excerpt.txt): 64 found, the same
  15 DLC5 files refused, and the server-VM load order, file for file;
- zm_ccube_u_waw + mods/zm_ccube_u_waw (`t6-savequit-2026-11-10` log line 5342):
  61 found, nothing refused.

The release checks then use the same model on the bundled tree.

    tools/test_script_budget.py [-v]
"""
from pathlib import Path
import re
import sys
import unittest

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / 'tools' / 'lib'))
from script_budget import CAP, collect, parse_listing, replace_ours  # noqa: E402

EVIDENCE = ROOT / 'research' / 'evidence' / 'script-cap'
LISTING = EVIDENCE / 'device-gsc-sha256-2026-11-10.txt'
LOG = EVIDENCE / 'loader-log-1255-excerpt.txt'

import importlib.util  # noqa: E402

# The command line owns the definition of "ours" (tools/script_budget.py OURS).
_spec = importlib.util.spec_from_file_location('script_budget_cli', ROOT / 'tools' / 'script_budget.py')
cli = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(cli)

DLC5_MAPS = ('zm_prototype', 'zm_asylum', 'zm_sumpf', 'zm_factory', 'zm_theater',
             'zm_cosmodrome', 'zm_pentagon', 'zm_temple', 'zm_moon')


def device_path(log_path):
    """`C:\\t6zm\\mods\\DLC5\\scripts\\zm\\x.gsc` -> `mods/DLC5/scripts/zm/x.gsc`."""
    return log_path.split('C:\\t6zm\\', 1)[1].replace('\\', '/')


class LoaderLogReplayTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.paths = parse_listing(LISTING.read_text())
        cls.log = LOG.read_text()

    def test_transit_refusals_are_the_logged_ones(self):
        logged = [device_path(m.group(1)) for m in
                  re.finditer(r'more than 64 scripts; ignoring (\S+)', self.log)]
        self.assertEqual(len(logged), 15)
        budget = collect(self.paths, 'zm_transit', 'mods/DLC5')
        self.assertEqual([e.path for e in budget.refused], logged)
        self.assertEqual(len(budget.loaded), CAP)
        self.assertIn('[mods] 64 autoexec script(s) found for zm / zm_transit', self.log)

    def test_transit_load_order_is_the_logged_one(self):
        # Every collected file is either `loaded` or `NOT loaded` in the log,
        # in collection order (the server VM lines, not `[mods/csc]`).
        logged = []
        for line in self.log.splitlines():
            m = re.search(r'\[mods\] loaded (\S+) as ', line) or \
                re.search(r'\[mods\] (\S+): NOT loaded', line)
            if m:
                logged.append(device_path(m.group(1)))
        budget = collect(self.paths, 'zm_transit', 'mods/DLC5')
        self.assertEqual([e.path for e in budget.loaded], logged)

    def test_ccube_run_found_61(self):
        budget = collect(self.paths, 'zm_ccube_u_waw', 'mods/zm_ccube_u_waw')
        self.assertEqual(budget.demanded, 61)
        self.assertEqual(budget.refused, [])

    def test_inventory_counts(self):
        transit = collect(self.paths, 'zm_transit', 'mods/DLC5')
        moon = collect(self.paths, 'zm_moon', 'mods/DLC5')
        self.assertEqual((transit.demanded, transit.count(lambda e: cli.ours(e.path))), (79, 60))
        self.assertEqual((moon.demanded, moon.count(lambda e: cli.ours(e.path))), (83, 60))
        for mapname in DLC5_MAPS:
            with self.subTest(map=mapname):
                budget = collect(self.paths, mapname, 'mods/DLC5')
                third = budget.demanded - budget.count(lambda e: cli.ours(e.path))
                self.assertLessEqual(third, 23)

    def test_duplicates_are_third_party_only(self):
        digests = {}
        for line in LISTING.read_text().splitlines():
            digest, path = line.split()
            digests.setdefault(digest, []).append(path)
        duplicated = {d: p for d, p in digests.items() if len(p) > 1}
        names = {Path(p).name for paths in duplicated.values() for p in paths}
        self.assertEqual(names, {'zzz_protoround.gsc', 'zzz_zm_roundfix.gsc'})
        self.assertTrue(all(not cli.ours(p) for paths in duplicated.values() for p in paths))


class ModelTests(unittest.TestCase):
    def test_case_insensitive_order_and_cap(self):
        paths = [f'scripts/zm/f{i:02d}.gsc' for i in range(70)] + ['scripts/zm/A.gsc']
        budget = collect(paths, 'zm_x')
        self.assertEqual(budget.loaded[0].path, 'scripts/zm/A.gsc')
        self.assertEqual(len(budget.refused), 7)

    def test_pass_before_root(self):
        paths = ['mods/M/scripts/zm/b.gsc', 'scripts/zm/zm_x/a.gsc', 'usermaps/zm_x/scripts/zm/c.gsc']
        budget = collect(paths, 'zm_x', 'mods/M')
        self.assertEqual([e.path for e in budget.loaded],
                         ['mods/M/scripts/zm/b.gsc', 'usermaps/zm_x/scripts/zm/c.gsc',
                          'scripts/zm/zm_x/a.gsc'])

    def test_same_canonical_name_is_skipped(self):
        budget = collect(['scripts/zm/a.gsc', 'mods/M/scripts/zm/A.gsc'], 'zm_x', 'mods/M')
        self.assertEqual(len(budget.loaded), 1)
        self.assertEqual(len(budget.skipped), 1)

    def test_replace_ours(self):
        paths = ['scripts/zm/main.gsc', 'scripts/zm/_savequit_x.gsc', 'scripts/zm/zzz_sq_p.gsc',
                 'scripts/zm/reviveIconFIX.gsc', 'scripts/zm/zm_moon/zzz_protoround.gsc']
        after = replace_ours(paths, cli.ours, ['scripts/zm/sq_runtime.gsc'])
        self.assertEqual(sorted(after), ['scripts/zm/reviveIconFIX.gsc', 'scripts/zm/sq_runtime.gsc',
                                         'scripts/zm/zm_moon/zzz_protoround.gsc'])

    def test_zone_scripts_take_slots_after_the_pass(self):
        budget = collect(['scripts/zm/a.gsc', 'scripts/zm/zm_x/b.gsc'], 'zm_x',
                         zone_scripts={'scripts/zm/': 2})
        self.assertEqual([e.root for e in budget.loaded], ['game', 'zone', 'zone', 'game'])


if __name__ == '__main__':
    unittest.main(verbosity=2)
