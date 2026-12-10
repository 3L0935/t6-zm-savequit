#!/usr/bin/env python3
"""Rebuild the two extracted stock trees the offline oracle tests read, in one call.

    python3 tools/regen_stock_oracle.py            # build whatever is missing
    python3 tools/regen_stock_oracle.py --check    # exit 1 if a tree is missing

The trees are `artifacts/pc-round-source-recovered/source/patch_zm` (from
`patch_zm.ff`) and `artifacts/deployed-replay-transit/source/zm_transit_patch`
(from `zm_transit_patch.ff`). Each is a plain `tools/gsc_sources.py` run on one
fastfile; this wrapper only fixes the zone/output pairs and finds the tools.

A tree already present is left alone. An output directory that exists without
its `source/<zone>` tree (an interrupted run) is refused, never deleted: remove
it yourself and rerun. Reads the game's fastfiles, writes only below
`artifacts/` (gitignored); no game launch.

Tool discovery, in order: --unlinker/--gsc-tool, OAT_UNLINKER/GSC_TOOL, PATH,
then `$T6_MODTOOLS_DIR` (default `~/.local/share/t6-savequit/tools`)
`oat/Unlinker` and `gsc/gsc-tool`, the same root `tools/build_mod.sh` uses.
"""

import argparse
import os
from pathlib import Path
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / 'tools' / 'lib'))
from local_paths import game_zone_dir  # noqa: E402

# <BO2>/zone/all of your own install: T6_GAME_DATA_ROOT (environment or .t6paths).
ZONE_DIR = game_zone_dir()
# (zone, output directory relative to the repo). The tree each test needs is
# <output>/source/<zone>; keep in sync with tools/lib/gsc_testkit.py.
ORACLES = (('patch_zm', 'artifacts/pc-round-source-recovered'),
           ('zm_transit_patch', 'artifacts/deployed-replay-transit'))
COMMAND = 'python3 tools/regen_stock_oracle.py'


def tree(zone, output):
    return ROOT / output / 'source' / zone


def missing():
    return [str(tree(z, o).relative_to(ROOT)) for z, o in ORACLES if not tree(z, o).is_dir()]


def find_tool(explicit, env, name, subdir):
    for candidate in (explicit, os.getenv(env), shutil.which(name)):
        if candidate:
            return candidate
    root = Path(os.getenv('T6_MODTOOLS_DIR', Path.home() / '.local/share/t6-savequit/tools'))
    fallback = root / subdir / name
    if os.access(fallback, os.X_OK):
        return str(fallback)
    sys.exit(f'error: {name} not found; use --{name.lower()}, {env}, PATH or {fallback}')


def main():
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--check', action='store_true', help='report only; exit 1 if a tree is missing')
    parser.add_argument('--zone-dir', type=Path, default=ZONE_DIR)
    parser.add_argument('--unlinker')
    parser.add_argument('--gsc-tool')
    args = parser.parse_args()

    if args.check:
        absent = missing()
        for path in absent:
            print(f'missing: {path}')
        print('stock oracle trees: ' + ('incomplete; run ' + COMMAND if absent else 'present'))
        return 1 if absent else 0

    pending = []
    for zone, output in ORACLES:
        if tree(zone, output).is_dir():
            print(f'present: {tree(zone, output).relative_to(ROOT)}')
        elif (ROOT / output).exists():
            sys.exit(f'error: {output} exists without source/{zone} (interrupted run?); '
                     'remove it and rerun')
        else:
            pending.append((zone, output))
    if not pending:
        return 0
    if args.zone_dir is None:
        sys.exit('error: no zone folder; set T6_GAME_DATA_ROOT (environment or .t6paths) or pass --zone-dir')
    unlinker = find_tool(args.unlinker, 'OAT_UNLINKER', 'Unlinker', 'oat')
    gsc_tool = find_tool(args.gsc_tool, 'GSC_TOOL', 'gsc-tool', 'gsc')
    for zone, output in pending:
        ff = args.zone_dir / f'{zone}.ff'
        command = [sys.executable, str(ROOT / 'tools/gsc_sources.py'), str(ff),
                   '--output', str(ROOT / output), '--unlinker', unlinker, '--gsc-tool', gsc_tool]
        print('$ ' + ' '.join(command), flush=True)
        rc = subprocess.run(command, check=False).returncode
        if rc or not tree(zone, output).is_dir():
            sys.exit(f'error: gsc_sources.py failed for {zone} (exit {rc}); '
                     f'logs and manifest.json are under {output}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
