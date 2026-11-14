#!/usr/bin/env python3
"""Read the two-launch verdict out of players/config_zm.cfg.

The probe (zzz_sq_persist.gsc) writes a fixed nonce in the first launch and, in
the second, records what it reads after the app restart. This script turns the
pulled config into a verdict, so no one has to eyeball 800 `seta` lines.

    check.py --after config-after.cfg [--before lab-config.cfg]

Exit codes:
    0  PASS  the nonce written before the restart was read back after it, and a
             1020-character value came back whole
    1  FAIL  the route did not carry the value across the relaunch (the message
             says which half failed)
    2  INCONCLUSIVE  the run itself is unusable (reader never ran, lab copy was
             dirty, config not pulled after the second launch)
"""
import argparse
import re
import sys
from pathlib import Path

KEYS = ("t6sq_p_phase", "t6sq_p_nonce", "t6sq_p_big",
        "t6sq_p_stamp", "t6sq_p_reply", "t6sq_p_biglen")
NONCE = 'k9w3-persist-v1'
CAPACITY = 1020

LINE = re.compile(r'^\s*seta\s+([A-Za-z0-9_]+)\s+"(.*)"\s*(?://[^\r\n]*)?$')


def values(data):
    result = {}
    for line in data.decode('latin-1').splitlines():
        match = LINE.match(line)
        if match:
            result[match[1]] = match[2]
    return result


def check(before, after):
    """Return (exit_code, verdict, detail lines)."""
    lines = []
    for key in KEYS:
        value = after.get(key)
        if value is None:
            lines.append('  %-14s (not declared)' % key)
            continue
        lines.append('  %-14s %5d chars  %s' % (key, len(value), preview(value)))

    # A lab copy that already holds the answer cannot prove anything.
    if before is not None:
        if before.get('t6sq_p_reply', '') or before.get('t6sq_p_phase', ''):
            return 2, 'INCONCLUSIVE', lines + [
                '  pre-state is not clean: the lab copy already carries a phase/reply.']
    if after.get('t6sq_p_phase') != 'r':
        return 2, 'INCONCLUSIVE', lines + [
            '  phase is %r, not "r": the reader launch did not complete a write,'
            % after.get('t6sq_p_phase'),
            '  so nothing can be concluded about the read side.']

    if after.get('t6sq_p_nonce', '') != NONCE:
        return 1, 'FAIL', lines + [
            '  write side: %r never reached the config (expected %r).'
            % (after.get('t6sq_p_nonce', ''), NONCE)]

    reply = after.get('t6sq_p_reply', '')
    if reply == 'MISSING':
        return 1, 'FAIL', lines + [
            '  write side: the nonce was in the file before the relaunch but the'
            ' reader saw nothing: the config is written, never reloaded.']
    if reply != 'MATCH':
        return 1, 'FAIL', lines + ['  read side: reader reported %r, expected "MATCH".' % reply]

    biglen = after.get('t6sq_p_biglen', '')
    if biglen != str(CAPACITY):
        return 1, 'FAIL', lines + [
            '  capacity: the %d-character value came back as %r: truncated or lost.'
            % (CAPACITY, biglen)]

    return 0, 'PASS', lines + [
        '  the nonce written before the app restart was read back after it,',
        '  and a %d-character value survived intact.' % CAPACITY]


def preview(value):
    text = value if len(value) <= 24 else value[:12] + '...' + value[-6:]
    return repr(text) if text else '""'


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--after', type=Path, required=True,
                        help='config pulled after the reader launch')
    parser.add_argument('--before', type=Path,
                        help='lab config pushed before the writer launch')
    args = parser.parse_args(argv)
    try:
        after = values(args.after.read_bytes())
        before = values(args.before.read_bytes()) if args.before else None
    except OSError as error:
        print('error: ' + str(error), file=sys.stderr)
        return 2
    code, verdict, lines = check(before, after)
    print('\n'.join(lines))
    print('VERDICT: ' + verdict)
    return code


if __name__ == '__main__':
    sys.exit(main())
