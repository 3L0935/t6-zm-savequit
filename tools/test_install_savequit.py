#!/usr/bin/env python3
"""Offline deployment lifecycle tests; never writes into a real game profile."""
import contextlib
import io
import json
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
                                    action='install', build=self.build)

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
        original_write = Path.write_bytes
        failed = False

        def fail_once(path, data):
            nonlocal failed
            if path == cfg and not failed:
                failed = True
                raise OSError('simulated disk error')
            return original_write(path, data)

        with mock.patch.object(Path, 'write_bytes', fail_once):
            with self.assertRaisesRegex(OSError, 'simulated'):
                self.run_action('install')
        self.assertEqual(cfg.read_bytes(), b'player settings')
        self.assertFalse((self.root / 'scripts/zm/main.gsc').exists())
        self.assertFalse((self.root / installer.STATE / 'manifest.json').exists())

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
            subprocess.run(standalone + [action, '--root', str(self.root)],
                           check=True, capture_output=True, cwd=self.base)


if __name__ == '__main__':
    unittest.main()
