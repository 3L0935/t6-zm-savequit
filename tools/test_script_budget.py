#!/usr/bin/env python3
"""The script budget model and the loader-log reader must reproduce the measured logs.

`tools/lib/cap_model.py` is only trusted because it reproduces, on the
2026-11-10 device listing, what T6Requiem 2.3 logged on that device:

- zm_transit + mods/DLC5 (`t6requiem_log-1255.txt`, excerpt committed in
  research/evidence/script-cap/loader-log-1255-excerpt.txt): 64 found, the same
  15 DLC5 files refused, and the server-VM load order, file for file;
- zm_ccube_u_waw + mods/zm_ccube_u_waw (`t6-savequit-2026-11-10` log line 5342):
  61 found, nothing refused.

The release checks then use the same model on the bundled tree.

Since 2.4 the loader has no binding cap (research/t6requiem-2.4.1-delta.md §2):
the model keeps the collection order, checked here against the 2026-11-23 2.4
log (excerpt research/evidence/script-cap/loader-log-2.4-2026-11-23-excerpt.txt),
and the device log becomes the measurement (tools/lib/loader_log.py,
tools/load_audit.py), tested on both excerpts.

    tools/test_script_budget.py [-v]
"""
import contextlib
import io
from pathlib import Path
import re
import sys
import unittest

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / 'tools' / 'lib'))
from cap_model import CAP, collect, parse_listing, replace_ours  # noqa: E402
import loader_log  # noqa: E402

EVIDENCE = ROOT / 'research' / 'evidence' / 'script-cap'
LISTING = EVIDENCE / 'device-gsc-sha256-2026-11-10.txt'
LOG = EVIDENCE / 'loader-log-1255-excerpt.txt'
LOG_24 = EVIDENCE / 'loader-log-2.4-2026-11-23-excerpt.txt'

import importlib.util  # noqa: E402

# The command line owns the definition of "ours" (tools/script_budget.py OURS).
_spec = importlib.util.spec_from_file_location('script_budget_cli', ROOT / 'tools' / 'script_budget.py')
cli = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(cli)
_audit_spec = importlib.util.spec_from_file_location('load_audit_cli', ROOT / 'tools' / 'load_audit.py')
audit = importlib.util.module_from_spec(_audit_spec)
_audit_spec.loader.exec_module(audit)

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


class Port24ModelTests(unittest.TestCase):
    def test_no_loader_cap_binds(self):
        paths = [f'scripts/zm/f{i:02d}.gsc' for i in range(90)]
        budget = collect(paths, 'zm_x', port='2.4')
        self.assertEqual((len(budget.loaded), budget.refused, budget.margin, budget.cap), (90, [], None, None))
        self.assertEqual(len(collect(paths, 'zm_x').refused), 90 - CAP)

    def test_unknown_port_is_refused(self):
        with self.assertRaises(ValueError):
            collect([], 'zm_x', port='9.9')

    def test_theater_load_order_is_the_logged_one(self):
        # The 2.4 log loaded 27 files for zm_theater + mods/DLC5: the model,
        # run on exactly those files, reproduces the logged order (game root
        # before mods/, scripts/zm/ before scripts/zm/<map>/).
        log = loader_log.parse(LOG_24.read_text())
        theater = [s for s in log.sessions if s.map == 'zm_theater' and s.vm == 'server'][0]
        logged = [e.path for e in theater.loaded]
        budget = collect(logged, 'zm_theater', 'mods/DLC5', port='2.4')
        self.assertEqual([e.path for e in budget.loaded], logged)
        self.assertEqual(budget.skipped, [])


class LoaderLogTests(unittest.TestCase):
    def test_23_excerpt(self):
        log = loader_log.parse(LOG.read_text())
        self.assertEqual(log.port, '2.3')
        server = [s for s in log.sessions if s.vm == 'server']
        self.assertEqual(len(server), 1)
        transit = server[0]
        self.assertEqual((transit.map, transit.found, transit.cap, transit.summary), ('zm_transit', 64, 64, (63, 64)))
        capped = [path for path, reason in transit.refused if reason == 'more than 64 scripts']
        model = collect(parse_listing(LISTING.read_text()), 'zm_transit', 'mods/DLC5')
        self.assertEqual(capped, [e.path for e in model.refused])
        unresolved = [r for p, r in transit.refused if p.endswith('zzz_sq_replacefunc.gsc')]
        self.assertEqual(len(unresolved), 1)
        self.assertTrue(unresolved[0].startswith('NOT loaded: unresolved'))
        self.assertEqual([s.found for s in log.sessions if s.vm == 'client'], [4])

    def test_24_excerpt(self):
        log = loader_log.parse(LOG_24.read_text())
        self.assertEqual(log.port, '2.4')
        self.assertEqual([(s.vm, s.map, s.found, len(s.loaded), s.summary) for s in log.sessions],
                         [('server', 'zm_transit', 7, 7, (7, 7)), ('server', 'zm_theater', 27, 27, (27, 27)),
                          ('client', 'zm_theater', 4, 4, (4, 4))])
        self.assertTrue(all(not s.refused and s.cap is None for s in log.sessions))
        self.assertEqual(len(log.errors), 10)
        first = log.errors[0]
        self.assertEqual((first.vm, first.file, first.function, first.offset), ('server', 'sq_interface', 'draw', 313))


class LoadAuditTests(unittest.TestCase):
    NAMES = audit.release_names()

    def run_audit(self, text):
        log = loader_log.parse(text)
        return audit.report(log, self.NAMES)

    def block(self, runtime='main yes, init yes', skip=None):
        lines = [f'[mods] {len(self.NAMES)} autoexec script(s) found for zm / zm_transit']
        for name in self.NAMES:
            if name == skip:
                continue
            flags = runtime if name == 'sq_runtime' else 'main no, init no'
            lines.append(f'[mods] loaded C:\\t6zm\\scripts\\zm\\{name}.gsc as scripts/zm/{name} ({flags})')
        lines.append(f'[mods] {len(lines) - 1} of {len(self.NAMES)} script(s) loaded')
        return '\n'.join(lines)

    def test_release_names_are_the_six_bundles(self):
        self.assertEqual(self.NAMES, ['sq_b2w', 'sq_interface', 'sq_maps', 'sq_restore', 'sq_runtime', 'sq_storage'])

    def test_clean_launch_passes(self):
        text, failed, any_session = self.run_audit(self.block())
        self.assertEqual((failed, any_session), (False, True), text)

    def test_missing_release_file_fails(self):
        text, failed, _ = self.run_audit(self.block(skip='sq_maps'))
        self.assertTrue(failed)
        self.assertIn('OURS: sq_maps: not loaded', text)

    def test_runtime_without_init_fails(self):
        text, failed, _ = self.run_audit(self.block(runtime='main yes, init no'))
        self.assertTrue(failed)
        self.assertIn('sq_runtime: main yes, init no', text)

    def test_runtime_errors_fail_the_measured_24_excerpt(self):
        text, failed, _ = self.run_audit(LOG_24.read_text())
        self.assertTrue(failed)
        self.assertIn('sq_interface::draw +313: type int is not a vector', text)
        self.assertEqual(text.count('ours: 6/6 loaded'), 2)

    def test_no_block_is_exit_2(self):
        path = ROOT / 'build' / 'load_audit_empty.txt'
        path.parent.mkdir(exist_ok=True)
        path.write_text('nothing here\n')
        try:
            with contextlib.redirect_stdout(io.StringIO()):
                self.assertEqual(audit.main([str(path)]), 2)
        finally:
            path.unlink()


if __name__ == '__main__':
    unittest.main(verbosity=2)
