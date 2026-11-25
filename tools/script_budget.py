#!/usr/bin/env python3
"""Count the custom GSC scripts T6Requiem collects for one map.

Reads a game-root listing (see tools/lib/cap_model.py), optionally replaces
our files by a release tree, and prints the per pass x root demand and the
slot order. With `--port 2.3` (default, the 64-slot loader) it also predicts
the refusals and the margin. With `--port 2.4` (any port since 2.4) no loader
cap binds and the real limit is the engine's, which a listing cannot predict:
the report says so, and whether the scripts loaded is read from the device
log with tools/load_audit.py.

Reproduce the 2026-11-10 inventory (device listing, DLC5 active):

    tools/script_budget.py --listing research/evidence/script-cap/device-gsc-sha256-2026-11-10.txt \
        --map zm_moon --fs-game mods/DLC5

and the same map after installing the bundled release:

    tools/script_budget.py --listing research/evidence/script-cap/device-gsc-sha256-2026-11-10.txt \
        --map zm_moon --fs-game mods/DLC5 --release build/mod/scripts

Read a live device listing instead (read-only):

    adb shell 'cd /sdcard/Emu/pluto_t6_full_game && find scripts raw mods usermaps -iname "*.gsc"' > listing.txt
"""
import argparse
from pathlib import Path
import re
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent / 'lib'))
from cap_model import PORTS, TABLE_2_4, collect, parse_listing, replace_ours, table  # noqa: E402

# Files of this project in the game root: the bundled release (`sq_*.gsc`), the
# pre-bundle release (`main.gsc` + `_savequit_*.gsc`) and the device probes
# (`zzz_sq_*.gsc`). Nothing in a sub-folder and nothing in another root is ours.
OURS = re.compile(r'^scripts/zm/(main|_savequit_[a-z0-9_]+|zzz_sq_[a-z0-9_]+|sq_[a-z0-9_]+)\.gsc$')


def ours(path):
    return bool(OURS.match(path))


def release_paths(directory):
    """`<dir>` is the `scripts/` folder of a release; paths relative to the game root."""
    base = Path(directory)
    if base.name != 'scripts':
        raise SystemExit(f'error: --release must be a scripts/ folder, got {directory}')
    return sorted('scripts/' + p.relative_to(base).as_posix()
                  for p in base.rglob('*') if p.is_file() and p.suffix.lower() == '.gsc')


def report(budget, title):
    lines = [f'== {title}: map {budget.map}, fs_game {budget.fs_game or "(none)"}']
    lines.append(f'{"pass":<24}{"root":<10}{"ours":>6}{"third":>7}')
    for pass_dir, root, mine, theirs in table(budget, ours):
        lines.append(f'{pass_dir:<24}{root:<10}{mine:>6}{theirs:>7}')
    mine = budget.count(lambda e: ours(e.path))
    if budget.cap is None:
        lines.append(f'demanded {budget.demanded} (ours {mine}, third party {budget.demanded - mine}), '
                     f'port {budget.port}: no loader cap binds (growable table, {TABLE_2_4} entries)')
        lines.append('real limit: engine (script variables, strings, memory), not predictable from a '
                     'listing; check the device log: tools/load_audit.py <t6requiem_log.txt>')
    else:
        lines.append(f'demanded {budget.demanded} (ours {mine}, third party {budget.demanded - mine}), '
                     f'port {budget.port} cap {budget.cap}, loaded {len(budget.loaded)}, '
                     f'refused {len(budget.refused)}, margin {budget.margin}')
    if not budget.zone_scripts:
        lines.append('zone scripts: none counted (invisible in a listing; see --zone)')
    for entry in budget.refused:
        lines.append(f'refused: {entry.path}')
    for entry, first in budget.skipped:
        lines.append(f'skipped duplicate: {entry.path} (already {first.path})')
    return '\n'.join(lines)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split('\n\n')[0])
    parser.add_argument('--listing', required=True, help='game-root listing file')
    parser.add_argument('--map', required=True, action='append', help='mapname (repeatable)')
    parser.add_argument('--fs-game', default='', help="active mod root, e.g. mods/DLC5")
    parser.add_argument('--release', help='scripts/ folder replacing our files in the listing')
    parser.add_argument('--zone', action='append', default=[], metavar='PASS=N',
                        help='add N zone scripts to a pass, e.g. scripts/zm/=2')
    parser.add_argument('--order', action='store_true', help='print the slot order')
    parser.add_argument('--port', choices=sorted(PORTS), default='2.3',
                        help='loader version: 2.3 (64-slot cap) or 2.4 (any port since 2.4)')
    args = parser.parse_args(argv)

    paths = parse_listing(Path(args.listing).read_text())
    title = 'listing as found'
    if args.release:
        paths = replace_ours(paths, ours, release_paths(args.release))
        title = 'listing with our files replaced by ' + args.release
    zones = {}
    for item in args.zone:
        key, _, value = item.partition('=')
        zones[key] = int(value)
    worst = 0
    for mapname in args.map:
        budget = collect(paths, mapname, args.fs_game, zones, port=args.port)
        print(report(budget, title))
        if args.order:
            for index, entry in enumerate(budget.loaded, 1):
                print(f'{index:>3} {entry.path}')
        worst = max(worst, len(budget.refused))
    return 1 if worst else 0


if __name__ == '__main__':
    sys.exit(main())
