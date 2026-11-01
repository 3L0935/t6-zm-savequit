#!/usr/bin/env python3
"""Fail closed unless the complete probe source is the reviewed standalone script."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "lib"))
from savequit_contract import install_declarations

root = Path(__file__).resolve().parent
expected = '''// Standalone lab probe. One read and one test-only write per map entry.
main() {}

init()
{
    marker = getdvar( "t6sq_map_entry_marker" );
    logprint( "SQMAPENTRY before=[" + marker + "]\\n" );
    setdvar( "t6sq_map_entry_marker", "sq_probe_written" );
    logprint( "SQMAPENTRY wrote=sq_probe_written\\n" );
}
'''
files = sorted(root.rglob('*.gsc'))
if len(files) != 1 or files[0].parent != root or files[0].name != 'zzz_sq_restart_observer.gsc':
    sys.exit('FAIL: unexpected or missing probe GSC files')
if files[0].read_text() != expected:
    sys.exit('FAIL: probe source differs from the reviewed standalone script')
if 't6sq_map_entry_marker' not in install_declarations():
    sys.exit('FAIL: marker is not declared by installer')
print('PASS: marker declared; exactly one reviewed standalone GSC; no restart or command execution path')
