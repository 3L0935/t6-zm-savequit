#!/usr/bin/env python3
"""Regression checks for evidence preservation; no game data required."""
from pathlib import Path
import subprocess
import tempfile
import unittest

TOOLS = Path(__file__).resolve().parent
NAMES = ('zm_transit', 'zm_prison', 'zm_tomb')


def snapshot(root):
    return {str(p.relative_to(root)): ('dir' if p.is_dir() else p.read_bytes())
            for p in root.rglob('*')}


class EvidenceSafety(unittest.TestCase):
    def test_extraction_refuses_existing_targets_before_running(self):
        for name in NAMES:
            for kind in ('log', 'directory'):
                with self.subTest(name=name, kind=kind), tempfile.TemporaryDirectory() as temp:
                    root = Path(temp)
                    target = (root / 'logs' / f'mapents-{name}.extract.txt'
                              if kind == 'log' else root / 'mapents' / name)
                    target.parent.mkdir(parents=True)
                    if kind == 'log':
                        target.write_bytes(b'preserve evidence\n')
                    else:
                        target.mkdir()
                        (target / 'sentinel').write_bytes(b'preserve dump\n')
                    before = snapshot(root)
                    result = subprocess.run(
                        ['python3', str(TOOLS / 'extract_stock_mapents.py'),
                         '--unlinker', '/bin/false', '--zone-dir', temp, '--output', temp],
                        capture_output=True)
                    self.assertNotEqual(result.returncode, 0)
                    self.assertIn(b'target must be absent', result.stderr)
                    self.assertEqual(snapshot(root), before)

    def test_index_refuses_existing_file_or_directory(self):
        for kind in ('file', 'directory'):
            with self.subTest(kind=kind), tempfile.TemporaryDirectory() as temp:
                root = Path(temp)
                (root / 'sample.ents').write_text('{\n"classname" "worldspawn"\n}\n')
                target = root / 'index.json'
                if kind == 'file':
                    target.write_bytes(b'preserve index\n')
                else:
                    target.mkdir()
                    (target / 'sentinel').write_bytes(b'preserve directory\n')
                before = snapshot(root)
                result = subprocess.run(
                    ['python3', str(TOOLS / 'index_mapents.py'), '--root', temp,
                     '--output', str(target)], capture_output=True)
                self.assertNotEqual(result.returncode, 0)
                self.assertIn(b'output must be absent', result.stderr)
                self.assertEqual(snapshot(root), before)

    def test_extraction_refuses_symlinked_intermediates(self):
        for name in ('logs', 'mapents'):
            with self.subTest(name=name), tempfile.TemporaryDirectory() as temp, \
                    tempfile.TemporaryDirectory() as outside:
                root = Path(temp) / 'out'
                root.mkdir()
                external = Path(outside)
                (root / name).symlink_to(external, target_is_directory=True)
                before_tree = snapshot(Path(temp))
                before_outside = snapshot(external)
                result = subprocess.run(
                    ['python3', str(TOOLS / 'extract_stock_mapents.py'),
                     '--unlinker', '/bin/false', '--zone-dir', temp, '--output', str(root)],
                    capture_output=True)
                self.assertNotEqual(result.returncode, 0)
                self.assertIn(b'refusing symlinked', result.stderr)
                self.assertEqual(snapshot(Path(temp)), before_tree)
                self.assertEqual(snapshot(external), before_outside)

    def test_index_refuses_symlinked_parent(self):
        with tempfile.TemporaryDirectory() as temp, \
                tempfile.TemporaryDirectory() as outside:
            root = Path(temp)
            (root / 'sample.ents').write_text('{\n"classname" "worldspawn"\n}\n')
            link = root / 'evidence'
            link.symlink_to(Path(outside), target_is_directory=True)
            before_tree = snapshot(root)
            before_outside = snapshot(Path(outside))
            result = subprocess.run(
                ['python3', str(TOOLS / 'index_mapents.py'), '--root', temp,
                 '--output', str(link / 'index.json')], capture_output=True)
            self.assertNotEqual(result.returncode, 0)
            self.assertIn(b'refusing symlinked parent', result.stderr)
            self.assertEqual(snapshot(root), before_tree)
            self.assertEqual(snapshot(Path(outside)), before_outside)


if __name__ == '__main__':
    unittest.main()
