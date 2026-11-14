#!/usr/bin/env python3
"""Offline checks on the GSC source pipeline's failure contract.

`tools/gsc_sources.py` promises, in its own `--help` epilog and in
`research/gsc-sources.md`, that logs and `manifest.json` survive a failure. The
cheap way to break that promise is a script asset that carries the T6 v6 magic
but an unusable export table: `exports()` raised, the exception escaped `main()`
and the manifest of the zone being processed was lost.

No game data and no real OAT/gsc-tool are needed here: a fake Unlinker writes
fixture bytecode and a fake gsc-tool writes the disassembly/decompilation, so
the test exercises the real script end to end.

    tools/test_gsc_sources.py [-v]
"""
import json
import os
from pathlib import Path
import struct
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parent.parent
SCRIPT = ROOT / 'tools' / 'gsc_sources.py'
MAGIC = bytes.fromhex('804753430d0a0006')

FAKE_UNLINKER = '''#!/usr/bin/env python3
"""Stand-in for OAT Unlinker: --list from a spec, extraction by file copy."""
import json
import shutil
import sys
from pathlib import Path

spec = json.loads(Path(sys.argv[1]).read_text())
args = sys.argv[2:]
if "--list" in args:
    print("material, materials/noise.iwi")
    for relative in spec["scripts"]:
        print("script, " + relative)
    sys.exit(0)
folder = Path(args[args.index("--output-folder") + 1])
(folder / "zone_source").mkdir(parents=True, exist_ok=True)
(folder / "zone_source" / "ignored.gsc").write_text("ignored by the inventory")
for relative, source in spec["scripts"].items():
    destination = folder / relative
    destination.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(source, destination)
    if relative in spec.get("unreadable", []):
        destination.chmod(0)
sys.exit(0)
'''

FAKE_GSC_TOOL = '''#!/usr/bin/env python3
"""Stand-in for xensik gsc-tool: writes below cwd, as the real one does."""
import sys
from pathlib import Path

args = sys.argv[1:]
if "--version" in args:
    print("gsc-tool fake")
    sys.exit(0)
mode = args[args.index("-m") + 1]
stem = Path(args[-1]).name.split(".")[0]
if mode == "disasm":
    destination = Path("disassembled") / "t6" / (stem + ".gscasm")
    body = "sub:main 0 0\\n"
else:
    destination = Path("decompiled") / "t6" / (stem + ".gsc")
    body = "main()\\n{\\n}\\n"
destination.parent.mkdir(parents=True, exist_ok=True)
destination.write_text(body)
sys.exit(0)
'''


def bytecode(export_table=True, length=0x80, count=1, start=0x60):
    """A T6 PC v6 buffer: magic at 0, export offset at 0x1c, count at 0x34."""
    data = bytearray(length)
    data[:8] = MAGIC
    struct.pack_into('<I', data, 0x1c, start)
    struct.pack_into('<H', data, 0x34, count)
    if export_table and start + 12 <= length:
        struct.pack_into('<IIHBB', data, start, 0, 0, start + 0x10, 0, 0)
        data[start + 0x10:start + 0x15] = b'main\0'
    return bytes(data)


class Pipeline(unittest.TestCase):
    """Runs tools/gsc_sources.py against a fixture fastfile and fake tools."""

    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory()
        self.root = Path(self.temporary.name)
        self.bin = self.root / 'bin'
        self.bin.mkdir()
        self.unlinker = self.bin / 'Unlinker'
        self.unlinker.write_text(FAKE_UNLINKER)
        self.unlinker.chmod(0o755)
        self.gsc_tool = self.bin / 'gsc-tool'
        self.gsc_tool.write_text(FAKE_GSC_TOOL)
        self.gsc_tool.chmod(0o755)
        self.fastfile = self.root / 'common_zm.ff'
        self.fastfile.write_bytes(b'fixture fastfile, never parsed')
        self.sources = self.root / 'sources'
        self.sources.mkdir()

    def tearDown(self):
        self.temporary.cleanup()

    def asset(self, name, data):
        source = self.sources / name
        source.write_bytes(data)
        return source

    def run_pipeline(self, scripts, output=None, unreadable=()):
        spec = self.root / 'spec.json'
        spec.write_text(json.dumps({'scripts': scripts,
                                    'unreadable': list(unreadable)}))
        # The fake Unlinker reads its spec as argv[1]; --unlinker is a path, so
        # wrap it in a two-line shell shim instead of teaching the fixture
        # argument parsing it does not need.
        shim = self.bin / 'UnlinkerSpec'
        shim.write_text(f'#!/bin/sh\nexec "{self.unlinker}" "{spec}" "$@"\n')
        shim.chmod(0o755)
        self.output = output or (self.root / 'artifacts')
        return subprocess.run(
            [sys.executable, str(SCRIPT), '--unlinker', str(shim),
             '--gsc-tool', str(self.gsc_tool), '--output', str(self.output),
             str(self.fastfile)],
            capture_output=True, text=True, timeout=180, cwd=self.root)

    def manifest(self):
        path = self.output / 'manifest.json'
        self.assertTrue(path.is_file(), f'manifest lost: {path}')
        return json.loads(path.read_text())

    def test_clean_run_records_every_asset(self):
        good = self.asset('good.gsc', bytecode())
        result = self.run_pipeline({'maps/mp/zombies/good.gsc': str(good)})
        self.assertEqual(result.returncode, 0, result.stderr)
        manifest = self.manifest()
        self.assertEqual(manifest['errors'], [])
        self.assertEqual([r['asset'] for r in manifest['scripts']],
                         ['maps/mp/zombies/good.gsc'])
        record = manifest['scripts'][0]
        self.assertEqual([e['name'] for e in record['exports']], ['main'])
        self.assertTrue((self.output / record['decompiled']).is_file())

    def test_malformed_export_table_keeps_the_manifest(self):
        good = self.asset('good.gsc', bytecode())
        short = self.asset('short.gsc', MAGIC + bytes(8))
        outside = self.asset('outside.gsc', bytecode(export_table=False, length=0x40,
                                                     count=8, start=0x20))
        result = self.run_pipeline({
            'maps/mp/zombies/good.gsc': str(good),
            'maps/mp/zombies/short.gsc': str(short),
            'maps/mp/zombies/outside.gsc': str(outside)})
        # A malformed export table is zone data, not a harness crash: nonzero
        # exit and a retained manifest, no escaped traceback.
        self.assertNotEqual(result.returncode, 0)
        self.assertNotIn('Traceback', result.stderr)
        manifest = self.manifest()
        malformed = [e for e in manifest['errors'] if e.startswith('malformed export table')]
        self.assertEqual(len(malformed), 2, manifest['errors'])
        self.assertIn('short.gsc', malformed[0] + malformed[1])
        self.assertIn('outside.gsc', malformed[0] + malformed[1])
        self.assertIn('not a T6 PC v6 script header', ' '.join(malformed))
        self.assertIn('export table outside script', ' '.join(malformed))
        assets = {r['asset']: r for r in manifest['scripts']}
        self.assertEqual(set(assets), {'maps/mp/zombies/good.gsc',
                                       'maps/mp/zombies/short.gsc',
                                       'maps/mp/zombies/outside.gsc'})
        # Raw bytes and digests survive for the assets that have no usable
        # export table; the decompiler still gets a chance at them.
        for name in ('maps/mp/zombies/short.gsc', 'maps/mp/zombies/outside.gsc'):
            self.assertTrue((self.output / assets[name]['raw']).is_file())
            self.assertEqual(len(assets[name]['sha256']), 64)
            self.assertNotIn('exports', assets[name])
        self.assertTrue((self.output / assets['maps/mp/zombies/good.gsc']['decompiled']).is_file())

    @unittest.skipIf(os.geteuid() == 0, 'root reads mode-0 files')
    def test_unexpected_failure_still_flushes_the_manifest(self):
        good = self.asset('good.gsc', bytecode())
        unreadable = self.asset('unreadable.gsc', bytecode())
        # The fake Unlinker extracts it readably then drops the mode bits, so the
        # pipeline's own digest(asset) is the first thing to fail.
        result = self.run_pipeline({'maps/mp/zombies/good.gsc': str(good),
                                    'maps/mp/zombies/unreadable.gsc': str(unreadable)},
                                   unreadable=['maps/mp/zombies/unreadable.gsc'])
        self.assertNotEqual(result.returncode, 0)
        # The run aborted on an OSError, well after the listing manifest write:
        # what must not happen is an empty or absent manifest.
        manifest = self.manifest()
        self.assertEqual(manifest['fastfiles'][0]['zone'], 'common_zm')
        self.assertEqual([r['asset'] for r in manifest['scripts']],
                         ['maps/mp/zombies/good.gsc'])


if __name__ == '__main__':
    unittest.main()
