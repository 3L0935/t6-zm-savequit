#!/usr/bin/env python3
"""Check fixture structure only; this is not a loader simulation."""
from pathlib import Path
import re

root = Path(__file__).resolve().parent
core = (root / 'core/zzz_sq_loader_core.gsc').read_text()
ext = (root / 'extension/sq_ext_probe.gsc').read_text()
assert not re.search(r'scripts\\zm\\sq_ext_', core), 'core has an optional module dependency'
assert 'scripts\\zm\\zzz_sq_loader_core::install' in ext
for marker in ('barrier count=', 'continued count=', 'reject=late', 'reject=api', 'reject=conflict'):
    assert marker in core, marker
for trial in ('extension-first', 'core-first', 'late', 'api', 'duplicate', 'conflict'):
    assert trial in core + ext, trial
print('fixture structure OK; no runtime behavior tested')
