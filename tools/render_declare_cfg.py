#!/usr/bin/env python3
"""Render the drop-in declaration file `players/t6sq_declare.cfg` (route R3).

`setdvar` on an unknown dvar never sets the archive bit (guest 2.3
`GScr_SetDvar 0x79dc98`), so the save keys can only be declared by a `seta`
line. The drop-in ships this file next to the scripts; on the first launch
`_savequit_declare.gsc` runs ONE `cmdexec("exec t6sq_declare")`, the engine
reads it from `players/` (Cmd_Exec_f 0x655548 -> Cmd_ExecFromDisk 0x655900)
and executes it line by line. Design: research/release-packaging.md §A.2, §A.5.

The file is the contract's `install_declarations()` (320 keys), one
`seta <key> "<value>"` per key in the contract's order, except the readiness
key: it is written LAST with the pending value "d", so seeing "d" proves every
earlier line ran, and the runtime turns "d" into "1" itself. No comment line and
no `;`: only plain `seta` commands.

    render_declare_cfg.py --output DIR   write DIR/players/t6sq_declare.cfg
    render_declare_cfg.py --check FILE   exit 1 unless FILE is the rendering
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent / 'lib'))

import savequit_contract  # noqa: E402

EXEC_NAME = 't6sq_declare'
RELATIVE = 'players/' + EXEC_NAME + '.cfg'
PENDING = 'd'
# A token the port's tokenizer reads the same way on every line: no quote, no
# separator, no comment marker can reach the file.
SAFE = re.compile(r'[A-Za-z0-9_]*')


def entries():
    """(key, value) in file order: the contract's keys, readiness last as "d"."""
    block = savequit_contract.install_declarations()
    ready = savequit_contract.READY_KEY
    if ready not in block:
        raise ValueError('install_declarations() lost the readiness key')
    rows = [(key, value) for key, value in block.items() if key != ready]
    rows.append((ready, PENDING))
    for key, value in rows:
        if not key or not SAFE.fullmatch(key) or not SAFE.fullmatch(value):
            raise ValueError('unsafe declaration: %r = %r' % (key, value))
    return rows


def render():
    lines = ['seta %s "%s"' % row for row in entries()]
    return ('\n'.join(lines) + '\n').encode('ascii')


def main():
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument('--output', type=Path, help='drop-in root; writes ' + RELATIVE)
    group.add_argument('--check', type=Path, help='rendered file to compare')
    args = parser.parse_args()
    data = render()
    if args.check:
        current = args.check.read_bytes() if args.check.is_file() else None
        if current != data:
            print('%s differs from the contract rendering' % args.check, file=sys.stderr)
            return 1
        print('%s up to date (%d keys)' % (args.check, len(entries())))
        return 0
    target = args.output / RELATIVE
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_bytes(data)
    print('wrote %s (%d keys, %d bytes)' % (target, len(entries()), len(data)))
    return 0


if __name__ == '__main__':
    sys.exit(main())
