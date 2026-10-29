#!/usr/bin/env python3
"""Offline deployment lifecycle tests; never writes into a real game profile."""
import contextlib
import io
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
from types import SimpleNamespace
import unittest
from unittest import mock
import zipfile

import install_savequit as installer


class InstallerTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.base = Path(self.temp.name)
        self.root = self.base / 'BO2'
        self.build = self.base / 'compiled.iwd'
        with zipfile.ZipFile(self.build, 'w') as archive:
            archive.writestr('scripts/zm/main.gsc', installer.MAGIC + b'fixture')
            archive.writestr('mod.json', '{}')
        self.args = SimpleNamespace(root=self.root, target='android', config=None,
                                    action='install', build=self.build, allow_blank_root=True)

    def run_action(self, action):
        self.args.action = action
        with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
            return installer.operate(self.args)

    def config(self, data):
        cfg = self.root / 'players/config_zm.cfg'
        cfg.parent.mkdir(parents=True, exist_ok=True)
        cfg.write_bytes(data)
        return cfg

    def test_empty_lifecycle(self):
        self.assertEqual(self.run_action('install'), 0)
        self.assertEqual(self.run_action('verify'), 0)
        self.assertEqual(self.run_action('uninstall'), 0)
        self.assertFalse((self.root / 'players/config_zm.cfg').exists())
        self.assertFalse((self.root / 'scripts/zm/main.gsc').exists())
        self.assertEqual(self.run_action('uninstall'), 0)

    def test_preserves_bytes_and_existing_keys(self):
        original = b'// player\r\nseta\tsq_slot00_id "keep"\r\nseta name "\xff"\r\nconsole_tail'
        cfg = self.config(original)
        self.run_action('install')
        self.assertTrue(cfg.read_bytes().endswith(original))
        self.assertEqual(cfg.read_bytes().count(b'sq_slot00_id'), 1)
        snapshot = {str(p): p.read_bytes() for p in self.root.rglob('*') if p.is_file()}
        self.run_action('install')
        self.assertEqual(snapshot, {str(p): p.read_bytes() for p in self.root.rglob('*') if p.is_file()})
        self.run_action('uninstall')
        self.assertEqual(cfg.read_bytes(), original)

    def test_keeps_player_edits_and_removes_runtime_save_values(self):
        cfg = self.config(b'seta name "before"\n')
        self.run_action('install')
        cfg.write_bytes(cfg.read_bytes().replace(b'seta name "before"', b'seta name "after"')
                        .replace(b'seta sq_slot00_id ""', b'seta sq_slot00_id "runtime"'))
        self.run_action('uninstall')
        self.assertEqual(cfg.read_bytes(), b'seta name "after"\n')

    def test_script_backup_restore_and_upgrade(self):
        script = self.root / 'scripts/zm/main.gsc'
        script.parent.mkdir(parents=True)
        script.write_bytes(b'original script')
        self.run_action('install')
        with zipfile.ZipFile(self.build, 'w') as archive:
            archive.writestr('scripts/zm/main.gsc', installer.MAGIC + b'upgrade')
        self.run_action('install')
        self.assertEqual(self.run_action('verify'), 0)
        self.run_action('uninstall')
        self.assertEqual(script.read_bytes(), b'original script')
        self.assertTrue(list((self.root / installer.STATE).glob('backup-*/files.json')))

    def test_refuses_modified_script_before_uninstall(self):
        self.run_action('install')
        script = self.root / 'scripts/zm/main.gsc'
        script.write_bytes(b'player edit')
        with self.assertRaisesRegex(ValueError, 'changed'):
            self.run_action('uninstall')
        self.assertEqual(script.read_bytes(), b'player edit')
        self.assertEqual(self.run_action('verify'), 1)

    def test_verify_detects_missing_key(self):
        self.run_action('install')
        cfg = self.root / 'players/config_zm.cfg'
        cfg.write_bytes(b'')
        self.assertEqual(self.run_action('verify'), 1)

    def test_declares_runtime_marker_for_the_mod(self):
        self.run_action('install')
        cfg = self.root / 'players/config_zm.cfg'
        self.assertIn(b'seta sq_ready "1"\n', cfg.read_bytes())
        self.assertEqual(self.run_action('verify'), 0)
        self.run_action('uninstall')
        self.assertFalse(cfg.exists())

    def test_pc_layout(self):
        self.args.target = 'pc'
        self.run_action('install')
        self.assertTrue((self.root / 'raw/scripts/zm/main.gsc').exists())
        self.assertTrue((self.root / 'players/plutonium_zm.cfg').exists())
        self.assertEqual(self.run_action('verify'), 0)
        self.run_action('uninstall')

    def test_refuses_source_and_traversal(self):
        for name, data in [('scripts/zm/main.gsc', b'main() {}'),
                           ('scripts/zm/../../../escape.gsc', installer.MAGIC)]:
            with zipfile.ZipFile(self.build, 'w') as archive:
                archive.writestr(name, data)
            with self.assertRaises(ValueError):
                self.run_action('install')
            self.assertFalse(self.root.exists())

    def test_refuses_symlink(self):
        self.root.mkdir()
        outside = self.base / 'outside'
        outside.mkdir()
        (self.root / 'scripts').symlink_to(outside, target_is_directory=True)
        with self.assertRaisesRegex(ValueError, 'symlink'):
            self.run_action('install')
        self.assertEqual(list(outside.iterdir()), [])

    def test_write_error_rolls_back_all_files(self):
        cfg = self.config(b'player settings')
        original_write = installer.write_atomic
        failed = False

        def fail_once(path, data):
            nonlocal failed
            if path == cfg and not failed:
                failed = True
                raise OSError('simulated disk error')
            return original_write(path, data)

        with mock.patch.object(installer, 'write_atomic', fail_once):
            with self.assertRaisesRegex(OSError, 'simulated'):
                self.run_action('install')
        self.assertEqual(cfg.read_bytes(), b'player settings')
        self.assertFalse((self.root / 'scripts/zm/main.gsc').exists())
        self.assertFalse((self.root / installer.STATE / 'manifest.json').exists())

    def test_initial_key_ownership_survives_removal_and_reinstall(self):
        cfg = self.config(b'seta sq_slot00_id "original"\n')
        self.run_action('install')
        cfg.write_bytes(b''.join(line for line in cfg.read_bytes().splitlines(True)
                                 if installer.declaration(line) != 'sq_slot00_id'))
        self.run_action('install')
        self.assertEqual(self.run_action('verify'), 0)
        self.run_action('uninstall')
        self.assertEqual(cfg.read_bytes(), b'seta sq_slot00_id ""\n')

    def test_manifest_tampering_rejected_without_mutation(self):
        self.run_action('install')
        manifest = self.root / installer.STATE / 'manifest.json'
        saved = manifest.read_bytes()
        mutations = [
            lambda r: r.update(version=99),
            lambda r: r.update(config_existed=True),
            lambda r: r.update(added_keys=[]),
            lambda r: r.update(initial_keys=['sq_slot00_id']),
            lambda r: r.update(scripts={}),
            lambda r: r.update(baseline='../files.json'),
            lambda r: r['scripts']['scripts/zm/main.gsc'].update(sha256='0' * 64),
            lambda r: r['scripts']['scripts/zm/main.gsc'].update(original='ZGlmZmVyZW50'),
            lambda r: r['scripts']['scripts/zm/main.gsc'].update(original='not base64!'),
            lambda r: r['scripts'].update({'scripts/zm/extra.gsc':
                                         r['scripts']['scripts/zm/main.gsc']}),
        ]
        for mutate in mutations:
            with self.subTest(mutation=mutate):
                record = json.loads(saved)
                mutate(record)
                manifest.write_text(json.dumps(record))
                before = {str(p): p.read_bytes() for p in self.root.rglob('*') if p.is_file()}
                with self.assertRaisesRegex(ValueError, 'manifest'):
                    self.run_action('verify')
                self.assertEqual(before, {str(p): p.read_bytes() for p in self.root.rglob('*')
                                          if p.is_file()})
        manifest.write_bytes(saved)
        self.assertEqual(self.run_action('verify'), 0)

    def test_refuses_missing_wrong_and_wrong_target_roots(self):
        self.args.allow_blank_root = False
        with self.assertRaisesRegex(ValueError, 'unrecognized'):
            self.run_action('install')
        self.assertFalse(self.root.exists())
        self.root.mkdir()
        (self.root / 'unrelated.txt').write_text('keep')
        with self.assertRaisesRegex(ValueError, 'unrecognized'):
            self.run_action('install')
        (self.root / 'players').mkdir()
        (self.root / 'raw').mkdir()
        with self.assertRaisesRegex(ValueError, 'unrecognized android'):
            self.run_action('install')
        self.args.target = 'pc'
        self.assertEqual(self.run_action('install'), 0)
        self.assertEqual(self.run_action('verify'), 0)

    def test_rejects_non_object_manifest(self):
        self.run_action('install')
        manifest = self.root / installer.STATE / 'manifest.json'
        for value in (None, [], 1):
            manifest.write_text(json.dumps(value))
            with self.assertRaisesRegex(ValueError, 'manifest'):
                self.run_action('install')

    def test_snapshot_includes_unchanged_preexisting_files(self):
        cfg = self.config(b''.join(b'seta ' + key.encode() + b' "keep"\n'
                                  for key in installer.keys()))
        original = cfg.read_bytes()
        script = self.root / 'scripts/zm/main.gsc'
        script.parent.mkdir(parents=True)
        script.write_bytes(installer.MAGIC + b'fixture')
        self.run_action('install')
        self.assertEqual(self.run_action('verify'), 0)
        self.run_action('uninstall')
        self.assertEqual(cfg.read_bytes(), original)
        self.assertEqual(script.read_bytes(), installer.MAGIC + b'fixture')

    def test_recognizes_android_root(self):
        self.args.allow_blank_root = False
        (self.root / 'zone').mkdir(parents=True)
        (self.root / 'sound').mkdir()
        self.assertEqual(self.run_action('install'), 0)
        self.assertEqual(self.run_action('verify'), 0)

    def tree(self):
        return {str(p.relative_to(self.base)): (p.read_bytes() if p.is_file() else None)
                for p in self.base.rglob('*')}

    def test_config_collisions_refused_without_any_writes(self):
        for target, prefix in [('android', ''), ('pc', 'raw/')]:
            self.args.target = target
            script = self.root / (prefix + 'scripts/zm/main.gsc')
            script.parent.mkdir(parents=True, exist_ok=True)
            script.write_bytes(b'original script')
            for config in [prefix + 'scripts/zm/main.gsc',
                           './' + prefix + 'scripts/zm/./main.gsc',
                           prefix + 'scripts/zm',
                           '.savequit-install/manifest.json',
                           './.savequit-install/./manifest.json',
                           '.savequit-install/backup-test/files.json', '.']:
                for action in ['install', 'verify', 'uninstall']:
                    # Uninstall has no package input: it must still reserve state.
                    if action == 'uninstall' and 'scripts' in config:
                        continue
                    with self.subTest(target=target, config=config, action=action):
                        self.args.config = config
                        before = self.tree()
                        with self.assertRaisesRegex(ValueError, 'collides'):
                            self.run_action(action)
                        self.assertEqual(before, self.tree())

    def test_config_hardlink_to_script_refused_without_writes(self):
        self.run_action('install')
        alias = self.root / 'alias.cfg'
        alias.hardlink_to(self.root / 'scripts/zm/main.gsc')
        self.args.config = 'alias.cfg'
        before = self.tree()
        with self.assertRaisesRegex(ValueError, 'collides'):
            self.run_action('install')
        self.assertEqual(before, self.tree())

    def test_zip_refuses_existing_output_and_input_aliases(self):
        output = self.base / 'existing.zip'
        output.write_bytes(b'keep existing package')
        alias = self.base / 'alias.iwd'
        alias.hardlink_to(self.build)
        for path in [output, self.build, self.base / '.' / self.build.name, alias]:
            with self.subTest(output=path):
                before = self.tree()
                result = subprocess.run(
                    [sys.executable, installer.__file__, 'zip', '--build', str(self.build),
                     '--output', str(path)], capture_output=True)
                self.assertEqual(result.returncode, 1)
                self.assertEqual(before, self.tree())

    def test_zip_runs_without_repository(self):
        bundle = self.base / 'installer.zip'
        command = [sys.executable, str(Path(installer.__file__).resolve())]
        subprocess.run(command + ['zip', '--build', str(self.build), '--output', str(bundle)],
                       check=True, capture_output=True)
        extracted = self.base / 'extracted'
        with zipfile.ZipFile(bundle) as archive:
            archive.extractall(extracted)
        standalone = [sys.executable, str(extracted / 'tools/install_savequit.py')]
        for action in ['install', 'verify', 'uninstall']:
            subprocess.run(standalone + [action, '--root', str(self.root), '--allow-blank-root'],
                           check=True, capture_output=True, cwd=self.base)

    def test_hardlinked_destination_never_rewrites_the_third_file(self):
        """A hardlink shares an inode: the install must not truncate it in place."""
        outside = self.base / 'other-player-file'
        outside.write_bytes(b'third party content\n')
        script = self.root / 'scripts/zm/main.gsc'
        script.parent.mkdir(parents=True, exist_ok=True)
        os.link(outside, script)
        cfg = self.config(b'seta keep "1"\n')

        self.assertEqual(self.run_action('install'), 0)
        self.assertEqual(outside.read_bytes(), b'third party content\n')
        self.assertEqual(script.read_bytes()[:8], installer.MAGIC[:8])
        self.assertIn(b'seta keep "1"', cfg.read_bytes())

        self.assertEqual(self.run_action('uninstall'), 0)
        self.assertEqual(outside.read_bytes(), b'third party content\n')


if __name__ == '__main__':
    unittest.main()
