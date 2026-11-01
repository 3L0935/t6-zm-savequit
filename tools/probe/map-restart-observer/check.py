#!/usr/bin/env python3
"""Fail closed unless the complete probe source is the reviewed standalone script."""
from pathlib import Path
import sys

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
runbook = (root / 'README.md').read_text()
if runbook.count('seta t6sq_map_entry_marker "sq_probe_initial"') != 1:
    sys.exit('FAIL: expected exactly one lab marker declaration in runbook')
print('PASS: lab marker declared; exactly one reviewed standalone GSC; no restart or command execution path')
