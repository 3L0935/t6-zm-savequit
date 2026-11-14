#!/usr/bin/env python3
"""Declare the persistence probe keys in a copy of players/config_zm.cfg.

The probe writes only dvars that already exist with the archive bit: on the port
an undeclared dvar is never archived (probe key `t6sq_ghost` never appeared in
the config), so the six `t6sq_p_*` keys have to be declared in the config the
game reads at boot, exactly like the production installer does for `sq_slotNN_*`.

Usage:
    prepare.py --config config_zm.cfg --output lab-config.cfg
    prepare.py --check lab-config.cfg        # exit 0 when the lab copy is clean

It only ever *adds* bare `seta <key> ""` lines for the six keys; every original
byte is preserved, the newline style follows the file, and an existing probe key
that already carries a value is refused instead of silently overwritten (a dirty
lab copy would confound the verdict).
"""
import argparse
import re
from pathlib import Path
import sys

# Keep in sync with zzz_sq_persist.gsc; tests.py asserts both directions.
KEYS = ("t6sq_p_phase", "t6sq_p_nonce", "t6sq_p_big",
        "t6sq_p_stamp", "t6sq_p_reply", "t6sq_p_biglen")

LINE = re.compile(r'^\s*seta\s+([A-Za-z0-9_]+)\s+"(.*)"\s*(?://[^\r\n]*)?$')


def values(data):
    """Key -> value as the engine would end up with it (last assignment wins)."""
    result = {}
    for line in data.decode('latin-1').splitlines():
        match = LINE.match(line)
        if match:
            result[match[1]] = match[2]
    return result


def prepared(current):
    """Return the lab config bytes: the six declarations prepended once."""
    have = values(current)
    dirty = sorted(key for key in KEYS if have.get(key, ''))
    if dirty:
        raise ValueError('probe keys already carry a value: ' + ', '.join(dirty)
                         + '; start from a clean copy of the config')
    missing = [key for key in KEYS if key not in have]
    if not missing:
        return current
    newline = b'\r\n' if b'\r\n' in current else b'\n'
    block = b''.join(b'seta ' + key.encode() + b' ""' + newline for key in missing)
    return block + current


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--config', type=Path, help='config pulled from the phone')
    parser.add_argument('--output', type=Path, help='lab copy to write')
    parser.add_argument('--check', type=Path, help='verify an existing lab copy')
    args = parser.parse_args(argv)

    try:
        if args.check:
            data = args.check.read_bytes()
            have = values(data)
            missing = [key for key in KEYS if key not in have]
            dirty = sorted(key for key in KEYS if have.get(key, ''))
            if missing or dirty:
                if missing:
                    print('missing: ' + ' '.join(missing), file=sys.stderr)
                if dirty:
                    print('non-empty: ' + ' '.join(dirty), file=sys.stderr)
                return 1
            print('ok: six probe keys declared and empty in ' + str(args.check))
            return 0
        if not args.config or not args.output:
            parser.error('either --check, or both --config and --output')
        current = args.config.read_bytes()
        lab = prepared(current)
        args.output.write_bytes(lab)
        added = [key for key in KEYS if key not in values(current)]
        print('wrote ' + str(args.output) + ' (' + str(len(lab)) + ' bytes, '
              + str(len(added)) + ' declarations added)')
        for key in added:
            print('  + seta ' + key + ' ""')
        print('original bytes preserved: ' + str(len(current)))
        return 0
    except (OSError, ValueError) as error:
        print('error: ' + str(error), file=sys.stderr)
        return 1


if __name__ == '__main__':
    sys.exit(main())
