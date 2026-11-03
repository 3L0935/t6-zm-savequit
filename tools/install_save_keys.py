#!/usr/bin/env python3
"""Declare the save dvar pool once in a Call of Duty config file.

The port writes saves with `setdvar`, and a dvar only reaches the config if it
already exists there with the archive bit. So every key of the pool is declared
once, empty, by this installer; runtime only updates values.

Idempotent: keys already present are left untouched, and a second run changes
nothing. Never rewrites or reorders the player's own lines.

Usage:
  tools/install_save_keys.py --config players/config_zm.cfg [--dry-run]
"""
import argparse
from pathlib import Path
import re
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent / 'lib'))
from savequit_contract import (install_declarations, getfunction_probe_declarations,
                               restart_probe_declarations, panel_probe_declarations,
                               zombie_probe_declarations, latency_probe_declarations)

MARKER = '// t6-zm-savequit: declared save keys, managed by install_save_keys.py'


def key_present(text, key):
    return re.search(r'^seta ' + re.escape(key) + r' "', text, re.M) is not None


def insert_block(text, keys, marker=MARKER):
    """Append the missing declarations, keeping the file's last line last.

    `keys` maps name -> declared value; the runtime readiness marker needs a
    non-empty value, every storage key is declared empty. The config ends with a
    trailing console line rather than a seta line; the block goes before it so
    nothing depends on the order of the tail.
    """
    lines = text.splitlines()
    if lines and not lines[-1].startswith(('seta ', '//')):
        tail = [lines.pop()]
    else:
        tail = []
    lines.append(marker)
    lines.extend(f'seta {key} "{value}"' for key, value in keys.items())
    lines.extend(tail)
    return '\n'.join(lines) + '\n'


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--config', type=Path, required=True)
    parser.add_argument('--dry-run', action='store_true')
    parser.add_argument('--verify', action='store_true',
                        help='only report missing declarations')
    parser.add_argument('--getfunction-probe', action='store_true',
                        help='declare only the opt-in getfunction lab keys')
    parser.add_argument('--restart-probe', action='store_true',
                        help='declare only the opt-in map_restart lab keys')
    parser.add_argument('--panel-probe', action='store_true',
                        help='declare only the opt-in panel-input lab keys')
    parser.add_argument('--zombie-probe', action='store_true',
                        help='declare only the opt-in zombie lab keys')
    parser.add_argument('--latency-probe', action='store_true',
                        help='declare only the opt-in startup latency lab keys')
    args = parser.parse_args()

    text = args.config.read_text()
    if args.getfunction_probe:
        declared = getfunction_probe_declarations()
    elif args.restart_probe:
        declared = restart_probe_declarations()
    elif args.panel_probe:
        declared = panel_probe_declarations()
    elif args.zombie_probe:
        declared = zombie_probe_declarations()
    elif args.latency_probe:
        declared = latency_probe_declarations()
    else:
        declared = install_declarations()
    missing = {key: value for key, value in declared.items() if not key_present(text, key)}

    if args.verify:
        print(f'{len(missing)} missing of {len(declared)}')
        return 1 if missing else 0

    if not missing:
        print('all declarations present; nothing to do')
        return 0

    if args.dry_run:
        print(f'would add {len(missing)} declarations to {args.config}')
        print('\n'.join(f'seta {k} "{v}"' for k, v in list(missing.items())[:5]), '...')
        return 0

    before = args.config.stat().st_size
    args.config.write_text(insert_block(text, missing))
    after = args.config.stat().st_size
    print(f'added {len(missing)} declarations to {args.config} '
          f'({before} -> {after} bytes)')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
