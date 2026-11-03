#!/usr/bin/env python3
"""Read one armed startup-latency run from a pulled `config_zm.cfg`.

The probe writes archived dvars; this reader is the only supported way to turn
them into a timeline. It refuses anything short of a complete, fresh run:

  exit 2  the config does not declare every latency key (installer not applied)
  exit 1  armed but no run (gate empty, run token absent, probe refused,
          token mismatch) or a run that stopped before every point was stamped
  exit 0  complete timeline, deltas printed

A missing key is printed by name: the reader never substitutes 0, so an
incomplete second run cannot pass for a measurement of zero delay.

Usage:
  tools/probe/android-latency/read_latency.py --config config_zm.cfg
"""
import argparse
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1] / 'lib'))
from savequit_contract import (LATENCY_MOD_POINTS, LATENCY_PROBE_KEYS,
                               LATENCY_PROBE_POINTS)

# Every point the brief asks for, plus the two liveness counters and the
# sampler window. `sq_lat_probe_done` is not required: the window only closes
# after 10 minutes and a complete startup timeline does not need it.
REQUIRED = tuple(LATENCY_MOD_POINTS) + (
    'sq_lat_probe_init', 'sq_lat_probe_mod',
    'sq_lat_gate_ready', 'sq_lat_probe_ticks', 'sq_lat_probe_ms',
    'sq_lat_entry_ticks', 'sq_lat_panel_ticks')

DELTAS = (
    ('sq_lat_mod_init', 'sq_lat_gate_enter',
     'script init -> round gate (map load + loading-screen VM time)'),
    ('sq_lat_gate_enter', 'sq_lat_gate_ready',
     'gate body before the question (player lookup, origin/protection, clock)'),
    ('sq_lat_gate_ready', 'sq_lat_panel_request',
     'gate body up to the accepted panel open (save read, model build)'),
    ('sq_lat_panel_request', 'sq_lat_panel_first_tick',
     'panel requested -> first panel_loop iteration observed'),
    ('sq_lat_panel_first_tick', 'sq_lat_panel_first_input',
     'first panel iteration -> first non-empty input event'),
    ('sq_lat_panel_first_input', 'sq_lat_restore_end',
     'first input -> integration::map_start() returned (includes the map wait callback)'),
    ('sq_lat_restore_end', 'sq_lat_gate_exit',
     'post-restore bookkeeping before the gate returns'),
    ('sq_lat_gate_exit', 'sq_lat_entry_first_tick',
     'gate returned -> first entry-loop iteration observed'),
)


def parse_config(text):
    """Latency key -> archived value, in file order. Other keys are ignored."""
    values = {}
    for match in re.finditer(r'^seta\s+(\S+)\s+"([^"]*)"\s*$', text, re.M):
        key, value = match.group(1), match.group(2)
        if key in LATENCY_PROBE_KEYS:
            values[key] = value
    return values


def integer(values, key):
    raw = values[key]
    if not re.fullmatch(r'[0-9]{1,12}', raw):
        raise ValueError(f'{key} is not a millisecond stamp: {raw!r}')
    return int(raw)


def report(values):
    absent = [key for key in LATENCY_PROBE_KEYS if key not in values]
    if absent:
        print('DECLARATIONS MISSING: ' + ', '.join(absent), file=sys.stderr)
        print('run tools/install_save_keys.py --latency-probe first', file=sys.stderr)
        return 2

    gate = values['sq_latency_gate']
    if gate != 'arm':
        print('NOT ARMED: sq_latency_gate is '
              f'{gate!r}; this config holds no armed run', file=sys.stderr)
        return 1

    if values.get('sq_lat_probe_repeat') == '1':
        print('PROBE REFUSED: the probe found a non-empty timeline at init and did '
              'not overwrite it. Either --latency-reset was skipped (these stamps '
              'predate the launch) or a second level loaded in the same launch '
              '(the probe refused it and the mod helper stayed inert, so these '
              'stamps are the first level\'s). Check sq_lat_run below.',
              file=sys.stderr)
        print(f"sq_lat_run = {values.get('sq_lat_run')!r}", file=sys.stderr)
        return 1

    token = values.get('sq_lat_run', '')
    probe_token = values.get('sq_lat_probe_run', '')
    if not token:
        print('NO RUN TOKEN: sq_lat_run is empty, so --latency-reset was skipped; '
              'these values cannot be dated', file=sys.stderr)
        return 1
    if not probe_token:
        print(f'NO RUN: the reset token {token} is present but sq_lat_probe_run is '
              'empty, so the probe never initialised in this run (the level did '
              'not load, or the loose script is not deployed)', file=sys.stderr)
        return 1
    if token != probe_token:
        print(f'STALE RUN: sq_lat_run={token!r} but the probe copied '
              f'{probe_token!r}; reset and run again', file=sys.stderr)
        return 1

    missing = [key for key in REQUIRED if not values.get(key)]
    if missing:
        print('INCOMPLETE RUN: no value for ' + ', '.join(missing), file=sys.stderr)
        print(f'run token {token}; the run stopped before these points', file=sys.stderr)
        return 1

    try:
        stamps = {key: integer(values, key) for key in REQUIRED}
    except ValueError as exc:
        print('CORRUPT RUN: ' + str(exc), file=sys.stderr)
        return 1

    if values.get('sq_lat_probe_mod') != '1':
        print('INCOMPLETE RUN: sq_lat_probe_mod is not 1: the mod build that ran '
              'has no _savequit_latency helper, so no mod stamp is trustworthy',
              file=sys.stderr)
        return 1

    backwards = [(a, b) for a, b, _ in DELTAS if stamps[b] < stamps[a]]
    if backwards:
        print('INCONSISTENT RUN: ' + ', '.join(f'{b} < {a}' for a, b in backwards)
              + ' — gettime() is monotonic within a level', file=sys.stderr)
        return 1

    print(f'run token {token} (UTC, written by --latency-reset)')
    print(f'sampler: {values["sq_lat_probe_ticks"]} iterations, '
          f'{values["sq_lat_probe_ms"]} ms of game time'
          + (', window closed' if values.get('sq_lat_probe_done') == '1' else ''))
    print('')
    print('point stamps (ms, level-relative):')
    for key in REQUIRED:
        print(f'  {key:<30} {stamps[key]}')
    print('')
    print('intervals (ms):')
    for before, after, label in DELTAS:
        print(f'  {after} - {before}: {stamps[after] - stamps[before]:>8}  {label}')
    print('')
    window = int(values['sq_lat_probe_ms'])
    if window > 0:
        print(f'entry-loop iterations per second of sampler time (average): '
              f'{int(values["sq_lat_entry_ticks"]) / (window / 1000):.2f}')
    print(f'panel_loop tick counter, maximum sampled: '
          f'{values["sq_lat_panel_ticks"]} (0 = never observed)')
    return 0


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--config', type=Path, required=True)
    args = parser.parse_args()
    return report(parse_config(args.config.read_text()))


if __name__ == '__main__':
    raise SystemExit(main())
