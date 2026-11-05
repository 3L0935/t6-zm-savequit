#!/usr/bin/env python3
"""Declare or reset only the map identity probe's archived laboratory keys."""
import argparse
from datetime import datetime, timezone
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / 'tools'))
from install_save_keys import insert_block, key_present, reset_probe_values

FIELDS = ('mapname', 'ui_gametype', 'location', 'gametype', 'level_mode', 'script', 'group')
KEYS = ('sq_mi_gate', 'sq_mi_run', 'sq_mi_probe_run', 'sq_mi_repeat',
        'sq_mi_ticks', 'sq_mi_round_done') + tuple(
            f'sq_mi_{stage}_{field}' for stage in ('init', 'round') for field in FIELDS)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('action', choices=('declare', 'reset'))
    parser.add_argument('--config', type=Path, required=True)
    args = parser.parse_args()
    with args.config.open(newline='') as handle:
        text = handle.read()
    if args.action == 'declare':
        missing = {key: '' for key in KEYS if not key_present(text, key)}
        result = insert_block(text, missing, '// map identity probe lab keys') if missing else text
    else:
        token = datetime.now(timezone.utc).strftime('%Y%m%dT%H%M%S%fZ')
        result, _, missing = reset_probe_values(text, token, KEYS, 'sq_mi_run')
        if missing:
            print('reset refused: missing declarations: ' + ', '.join(missing), file=sys.stderr)
            return 1
        print('run token: ' + token)
    with args.config.open('w', newline='') as handle:
        handle.write(result)
    return 0


if __name__ == '__main__':
    sys.exit(main())
