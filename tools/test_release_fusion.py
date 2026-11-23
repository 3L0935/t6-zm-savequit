#!/usr/bin/env python3
"""The fused release must be the sources, file for file under the 64 cap.

`tools/build_mod.sh` packages the release files declared in `mod/bundles.json`
(fused by tools/lib/release_fusion.py), not the 55 split modules. This suite
checks, without the game:

- no function is lost or added: the `module::function` set of mod/ (read by the
  fusion parser AND by the independent mod_builtins parser) equals the set read
  back from the `sq-origin` markers of the release files;
- every function body is the same after fusion, references resolved to the same
  targets (`release_fusion.verify`), and a renamed definition or an edited body
  is caught (mutations);
- the release passes the Android builtin guard (tools/lib/mod_builtins.py);
- the budget on the 2026-11-10 device listing: zm_transit and zm_moon under 64
  with every file the as-installed tree had refused now loaded;
- with gsc-tool installed, every release file compiles (`-m comp -g t6 -s pc`).

    tools/test_release_fusion.py [-v]
"""
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / 'tools' / 'lib'))
from cap_model import CAP, collect, parse_listing, replace_ours  # noqa: E402
from mod_builtins import check_repository, definitions  # noqa: E402
from release_fusion import (BundleError, Fusion, engine_builtins, load_plan, release_symbols,  # noqa: E402
                            source_symbols, verify)

MOD = ROOT / 'mod'
EVIDENCE = ROOT / 'research' / 'evidence' / 'script-cap'
LISTING = EVIDENCE / 'device-gsc-sha256-2026-11-10.txt'
LOG = EVIDENCE / 'loader-log-1255-excerpt.txt'
OURS = re.compile(r'^scripts/zm/(main|_savequit_[a-z0-9_]+|zzz_sq_[a-z0-9_]+|sq_[a-z0-9_]+)\.gsc$')
GSC_TOOL = os.environ.get('GSC_TOOL') or shutil.which('gsc-tool') or \
    str(Path.home() / '.local/share/t6-savequit/tools/gsc/gsc-tool')


class ReleaseFusionTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.plan = load_plan(MOD)
        cls.files = Fusion(MOD).emit_all()

    def test_plan_covers_every_module_once_and_ships_no_probe(self):
        listed = sorted(f for files in self.plan.values() for f in files)
        self.assertEqual(listed, sorted(p.name for p in MOD.glob('*.gsc')))
        self.assertEqual(sorted(self.files), sorted(self.plan))
        # Six release files whatever the number of modules: a new module joins
        # one of them (bundles.json), it never adds a slot.
        self.assertEqual(len(self.files), 6)
        self.assertFalse(any(name.startswith('zzz_') for name in self.files))

    def test_bundles_follow_the_map_families(self):
        # research/family-bundles.md §1: stock BO2 extensions (TranZit and its
        # buildables, Nuketown, Die Rise, Origins, Mob of the Dead and the shared
        # _zm_craftables layer, research/craftables-shared.md) in sq_maps, the waw2bo2 conversion
        # layer and the DLC5 adapter (research/dlc5-adapter.md, AF closed
        # question 2: third-party versioned map packages) in sq_b2w, generic
        # core and registry in sq_runtime.
        self.assertEqual(sorted(self.plan), ['sq_b2w.gsc', 'sq_interface.gsc', 'sq_maps.gsc',
                                             'sq_restore.gsc', 'sq_runtime.gsc', 'sq_storage.gsc'])
        self.assertEqual(self.plan['sq_b2w.gsc'], ['_savequit_ccube.gsc', '_savequit_ccube_format.gsc',
                                                   '_savequit_ccube_power.gsc', '_savequit_dlc5.gsc',
                                                   '_savequit_dlc5_rows.gsc',
                                                   '_savequit_emulated_perks.gsc'])
        stock = ('_savequit_transit', '_savequit_buildables_', '_savequit_nuketown',
                 '_savequit_highrise', '_savequit_anchor_layout', '_savequit_tomb',
                 '_savequit_prison', '_savequit_craft')
        self.assertEqual([m for m in self.plan['sq_maps.gsc'] if not m.startswith(stock)], [])
        everywhere_else = [m for name, files in self.plan.items() if name != 'sq_maps.gsc' for m in files]
        self.assertEqual([m for m in everywhere_else if m.startswith(stock)], [])
        for core in ('_savequit_registry.gsc', '_savequit_generic.gsc', '_savequit_adapters.gsc'):
            self.assertIn(core, self.plan['sq_runtime.gsc'])

    def test_no_function_lost_or_added(self):
        before = source_symbols(MOD, self.plan)
        # Independent extraction: the builtin guard's own definition parser.
        independent = {f'{p.name}::{name}'.lower()
                       for p in MOD.glob('*.gsc') for name in definitions(p.read_text())}
        self.assertEqual(before, independent)
        after = set(release_symbols(self.files))
        self.assertEqual(before, after)
        self.assertGreater(len(after), 600)

    def test_bodies_are_the_sources(self):
        report = verify(MOD, self.files)
        self.assertEqual(report['functions'], len(source_symbols(MOD, self.plan)))
        self.assertEqual(report['modules'], len(list(MOD.glob('*.gsc'))))

    def test_only_the_runtime_file_has_autoexec_exports(self):
        for name, text in self.files.items():
            heads = set(re.findall(r'^(main|init)\(\)', text, re.M))
            with self.subTest(file=name):
                self.assertEqual(heads, {'main', 'init'} if name == 'sq_runtime.gsc' else set())

    def test_no_reference_to_a_split_module_survives(self):
        for name, text in self.files.items():
            code = '\n'.join(line.split('//', 1)[0] for line in text.splitlines())
            with self.subTest(file=name):
                self.assertNotIn('_savequit_', code)
                self.assertNotIn('#include', code)

    def test_a_renamed_definition_is_caught(self):
        files = dict(self.files)
        files['sq_runtime.gsc'] = files['sq_runtime.gsc'].replace(
            '\nsq_gate_rechain()\n', '\nsq_gate_rechainx()\n', 1)
        self.assertNotEqual(files['sq_runtime.gsc'], self.files['sq_runtime.gsc'])
        with self.assertRaises(BundleError):
            verify(MOD, files)

    def test_an_edited_body_is_caught(self):
        files = dict(self.files)
        old = 'level.initial_round_wait_func = ::sq_map_start_hold;'
        self.assertEqual(files['sq_runtime.gsc'].count(old), 2)
        files['sq_runtime.gsc'] = files['sq_runtime.gsc'].replace(
            old, 'level.initial_round_wait_func = level.sq_previous_round_wait;', 1)
        with self.assertRaises(BundleError):
            verify(MOD, files)

    def test_release_passes_the_android_builtin_guard(self):
        report = check_repository(files=self.files)
        self.assertTrue(report.ok, '\n'.join(report.failures))
        self.assertGreater(report.calls, 400)

    def test_no_release_function_shadows_a_global_builtin(self):
        # Device run 2026-11-23 (T6Requiem 2.4): the fused panel::line() was
        # linked to GScr_line, so the choice rows rendered empty
        # (research/fusion-builtin-shadowing.md). Any release definition named
        # after a global builtin is the same bug on another surface.
        globals_ = engine_builtins(methods=False)
        self.assertIn('line', globals_)
        for name, text in self.files.items():
            defined = {d.lower() for d in definitions(text)}
            with self.subTest(file=name):
                self.assertEqual(sorted(defined & globals_), [])
        self.assertIn('\npanel_line(', self.files['sq_interface.gsc'])
        self.assertIn('text = panel_line( m, pos )'.replace(' ', ''),
                      self.files['sq_interface.gsc'].replace(' ', ''))

    @unittest.skipUnless(Path(GSC_TOOL).is_file(), 'gsc-tool not installed')
    def test_every_release_file_compiles(self):
        with tempfile.TemporaryDirectory() as work:
            for name, text in self.files.items():
                (Path(work) / name).write_text(text)
                out = subprocess.run([GSC_TOOL, '-m', 'comp', '-g', 't6', '-s', 'pc', name],
                                     cwd=work, capture_output=True, text=True)
                with self.subTest(file=name):
                    self.assertEqual(out.returncode, 0, out.stdout + out.stderr)
                    self.assertTrue((Path(work) / 'compiled/t6' / name).is_file())


class ReleaseBudgetTests(unittest.TestCase):
    """The 64 cap on the measured device listing, before and after the release."""

    @classmethod
    def setUpClass(cls):
        cls.before = parse_listing(LISTING.read_text())
        release = sorted('scripts/zm/' + name for name in load_plan(MOD))
        cls.after = replace_ours(cls.before, OURS.match, release)

    def budget(self, paths, mapname):
        return collect(paths, mapname, 'mods/DLC5')

    def test_transit_and_moon_fit_with_their_margin(self):
        for mapname, demanded, third in (('zm_transit', 25, 19), ('zm_moon', 29, 23)):
            with self.subTest(map=mapname):
                b = self.budget(self.after, mapname)
                ours = b.count(lambda e: bool(OURS.match(e.path)))
                self.assertEqual((b.demanded, ours, b.demanded - ours), (demanded, 6, third))
                self.assertEqual(b.refused, [])
                self.assertEqual(b.margin, CAP - demanded)

    def test_conversions_and_native_usermap_fit_with_their_margin(self):
        # Their scripts are in their FFs: the listing holds no loose file under
        # mods/<map>/, so only reviveIconFIX.gsc is third party. Octagonal's six
        # in-FF scripts/zm/ files are counted as zone scripts in the second
        # case (counted or not is unverified on the device).
        for mapname, zones, demanded in (('zm_ccube_u_waw', {}, 7), ('zm_ccube_waw', {}, 7),
                                         ('zm_rancid_waw', {}, 7), ('zm_octagonal', {}, 7),
                                         ('zm_octagonal', {'scripts/zm/': 6}, 13)):
            with self.subTest(map=mapname, zones=zones):
                b = collect(self.after, mapname, 'mods/' + mapname, zones)
                ours = b.count(lambda e: bool(OURS.match(e.path)))
                self.assertEqual((b.demanded, ours), (demanded, 6))
                self.assertEqual(b.refused, [])
                self.assertEqual(b.margin, CAP - demanded)

    def test_every_previously_refused_file_now_loads(self):
        logged = [m.group(1).split('C:\\t6zm\\', 1)[1].replace('\\', '/')
                  for m in re.finditer(r'more than 64 scripts; ignoring (\S+)', LOG.read_text())]
        self.assertEqual(len(logged), 15)
        for mapname in ('zm_transit', 'zm_moon'):
            with self.subTest(map=mapname):
                refused = [e.path for e in self.budget(self.before, mapname).refused]
                self.assertTrue(refused)
                loaded = {e.path for e in self.budget(self.after, mapname).loaded}
                self.assertEqual([p for p in refused if p not in loaded], [])
                if mapname == 'zm_transit':
                    self.assertEqual(refused, logged)
                self.assertEqual([p for p in logged if p not in loaded], [])


if __name__ == '__main__':
    unittest.main(verbosity=2)
