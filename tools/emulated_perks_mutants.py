#!/usr/bin/env python3
"""Kill check for the schema v8 emulated-perk guards (card t_893f691d).

Applies each EmulatedPerksMutationTests.MUTATIONS fragment to mod/ for real,
runs the non-mutation emulated suites (tools/lib/emulated_perks_tests.py),
prints how many tests turn red, and restores the file. A mutant with 0 red
is a guard no test notices. Run from the repo root: python3 tools/emulated_perks_mutants.py

It rewrites mod/*.gsc IN PLACE (restored in a finally, but a kill -9 leaves a
mutant behind), so it refuses to run unless SQ_OFFLINE_MUTATION=1 is set. Run
it in a scratch copy of the repo, never in a checkout you commit from:

    S="$TMPDIR/sq-mut"; mkdir -p "$S" && cp -a mod tools "$S"/ && \\
        ln -s "$PWD/artifacts" "$S"/artifacts && cd "$S" && \\
        SQ_OFFLINE_MUTATION=1 python3 tools/emulated_perks_mutants.py
"""
import os, sys, unittest, io
from pathlib import Path
if os.environ.get('SQ_OFFLINE_MUTATION') != '1':
    sys.exit('refused: this script rewrites mod/*.gsc in place. Copy the repo to a '
             'scratch directory (copy mod/ and tools/, symlink artifacts/; see the '
             'docstring) and run it there with '
             'SQ_OFFLINE_MUTATION=1.')
# The same variable carries a JSON fragment to tools/lib/gsc_offline.js; the
# suites set it per call, so the gate value must not leak into their children.
del os.environ['SQ_OFFLINE_MUTATION']
ROOT = Path('.').resolve()
sys.path.insert(0, 'tools/lib')
import emulated_perks_tests as m
classes = [m.EmulatedPerksCodecTests, m.EmulatedPerksV7CompatibilityTests, m.EmulatedPerksCaptureTests,
           m.EmulatedPerksReplayTests, m.EmulatedPerksRefusalTests, m.HiddenPerksTests]
rows = []
for key, (file, old, new) in m.EmulatedPerksMutationTests.MUTATIONS.items():
    path = ROOT / 'mod' / file
    original = path.read_text()
    assert original.count(old) == 1, key
    path.write_text(original.replace(old, new))
    try:
        suite = unittest.TestSuite(unittest.defaultTestLoader.loadTestsFromTestCase(c) for c in classes)
        r = unittest.TextTestRunner(stream=io.StringIO(), verbosity=0).run(suite)
        failed = sorted({t.id().split('.')[-1] for t, _ in r.failures + r.errors})
        rows.append((key, len(r.failures) + len(r.errors), failed))
    finally:
        path.write_text(original)
for key, n, failed in rows:
    print(f'{key:18} red={n:2}  ' + ', '.join(failed))
print('surviving mutants:', [k for k, n, _ in rows if n == 0])
