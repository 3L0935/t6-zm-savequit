#!/usr/bin/env python3
"""Declare the save dvar pool once in a Call of Duty config file.

The port writes saves with `setdvar`, and a dvar only reaches the config if it
already exists there with the archive bit. So every key of the pool is declared
once, empty, by this installer; runtime only updates values.

Idempotent: keys already present are left untouched, and a second run changes
nothing. Never rewrites or reorders the player's own lines.

Usage:
  tools/install_save_keys.py --config players/config_zm.cfg [--dry-run]

Every probe option below declares only its own lab keys, never the save pool.
`--latency-reset` is different: it is not a declaration pass but the mandatory
pre-run step of the startup latency probe (see
tools/probe/android-latency/README.md). It runs with the app stopped and
rewrites every latency result key to empty, then stamps a fresh UTC run token.
The installer otherwise preserves existing values on purpose (idempotent
declaration), so without this reset a run that dies early would leave the
previous run's stamps in place and look valid.
"""
import argparse
from datetime import datetime, timezone
from pathlib import Path
import re
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent / 'lib'))
from savequit_contract import (install_declarations, getfunction_probe_declarations,
                               restart_probe_declarations, panel_probe_declarations,
                               zombie_probe_declarations, latency_probe_declarations,
                               replacefunc_probe_declarations,
                               LATENCY_PROBE_KEYS, NUKETOWN_PROBE_KEYS, nuketown_probe_declarations,
                               REPLACEFUNC_PROBE_KEYS)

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


def reset_probe_values(text, run_token, keys, token_key):
    """Clear every selected probe key and stamp the run token.

    Returns `(text, present, missing)`: `present` keys were rewritten, `missing`
    keys were not declared and the caller must refuse the whole reset rather
    than start a run with half a key set. Rewriting is line by line, so order,
    unrelated lines and the file's own line endings are preserved.
    """
    declared = set(keys)
    present = []
    lines = []
    for line in text.splitlines(keepends=True):
        body = line.rstrip('\r\n')
        ending = line[len(body):]
        match = re.fullmatch(r'seta[ \t]+([A-Za-z0-9_]+)[ \t]+"[^"]*"', body)
        key = match[1] if match else None
        if key in declared:
            present.append(key)
            value = run_token if key == token_key else ''
            lines.append(f'seta {key} "{value}"' + ending)
        else:
            lines.append(line)
    missing = [key for key in keys if key not in present]
    if missing:
        return text, present, missing
    return ''.join(lines), present, missing


def reset_latency_values(text, run_token):
    return reset_probe_values(text, run_token, LATENCY_PROBE_KEYS, 'sq_lat_run')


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
    parser.add_argument('--latency-reset', action='store_true',
                        help='clear every startup latency result key and stamp a '
                             'fresh run token (app must be stopped)')
    parser.add_argument('--nuketown-probe', action='store_true',
                        help='declare only the opt-in Nuketown census keys')
    parser.add_argument('--nuketown-reset', action='store_true',
                        help='clear Nuketown census keys and stamp a fresh token (app stopped)')
    parser.add_argument('--replacefunc-probe', action='store_true',
                        help='declare only the opt-in replacefunc lab keys')
    parser.add_argument('--replacefunc-reset', action='store_true',
                        help='clear every replacefunc result key and stamp a fresh run '
                             'token (app must be stopped)')
    args = parser.parse_args()

    if args.replacefunc_reset:
        # Same contract as the Nuketown reset: refuse rather than start a run
        # with half a key set, and never rewrite an unrelated line.
        with args.config.open(newline='') as handle:
            text = handle.read()
        token = datetime.now(timezone.utc).strftime('%Y%m%dT%H%M%S%fZ')
        reset, present, missing = reset_probe_values(
            text, token, REPLACEFUNC_PROBE_KEYS, 'sq_rf_run')
        if missing:
            print('reset refused: missing replacefunc keys: ' + ', '.join(missing),
                  file=sys.stderr)
            return 1
        if args.dry_run:
            print(f'would clear {len(present)} replacefunc keys and stamp {token}')
            return 0
        with args.config.open('w', newline='') as handle:
            handle.write(reset)
        print(f'cleared {len(present)} replacefunc keys, run token {token}')
        print('now set sq_rf_gate "arm", sq_rf_when and sq_rf_mode for the case')
        return 0

    if args.nuketown_reset:
        with args.config.open(newline='') as handle:
            text = handle.read()
        token = datetime.now(timezone.utc).strftime('%Y%m%dT%H%M%S%fZ')
        reset, present, missing = reset_probe_values(text, token, NUKETOWN_PROBE_KEYS, 'sq_nk_run')
        if missing:
            print('reset refused: missing Nuketown keys: ' + ', '.join(missing), file=sys.stderr)
            return 1
        if args.dry_run:
            print(f'would clear {len(present)} Nuketown keys and stamp {token}')
            return 0
        with args.config.open('w', newline='') as handle:
            handle.write(reset)
        print(f'cleared {len(present)} Nuketown keys, run token {token}')
        return 0

    if args.latency_reset:
        # Read and write without newline translation: a pulled config may be
        # CRLF and the reset must not rewrite the whole file's line endings.
        with args.config.open(newline='') as handle:
            text = handle.read()
        token = datetime.now(timezone.utc).strftime('%Y%m%dT%H%M%SZ')
        reset, present, missing = reset_latency_values(text, token)
        if missing:
            print('reset refused: ' + str(len(missing)) + ' latency keys are not '
                  'declared (' + ', '.join(missing) + '); run --latency-probe first',
                  file=sys.stderr)
            return 1
        if args.dry_run:
            print(f'would clear {len(present)} latency keys and set '
                  f'sq_lat_run "{token}" in {args.config}')
            return 0
        with args.config.open('w', newline='') as handle:
            handle.write(reset)
        print(f'cleared {len(present)} latency keys, run token {token}')
        print('now set sq_latency_gate to "arm" before launching the match')
        return 0

    text = args.config.read_text()
    if args.nuketown_probe:
        declared = nuketown_probe_declarations()
    elif args.replacefunc_probe:
        declared = replacefunc_probe_declarations()
    elif args.getfunction_probe:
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
