#!/usr/bin/env python3
"""Turn a pulled players/config_zm.cfg into the install-seamless verdict.

    check.py --stage 1 --after config-after-launch1.cfg [--before config-before.cfg]
    check.py --stage 2 --after config-after-launch2.cfg [--before config-before.cfg]

Stage 1 answers "did the drop-in declare the keys with no config edit?".
Stage 2 answers "did a fresh process read them back?".

Exit codes:
    0  PASS          the stage succeeded
    1  FAIL          the route failed; the message says which half
    2  INCONCLUSIVE  the run is unusable (dirty pre-state, wrong stage order)
"""
import argparse
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import gen_cfg  # noqa: E402

NONCE = 'dp7x-seamless-v1'
CAPACITY = 1020
LINE = re.compile(r'^\s*seta\s+([A-Za-z0-9_]+)\s+"(.*)"\s*(?://[^\r\n]*)?$')


def values(data):
    result = {}
    for line in data.decode('latin-1').splitlines():
        match = LINE.match(line)
        if match:
            result[match[1]] = match[2]
    return result


def expected(index):
    if index == 1:
        value = NONCE
        while len(value) + 10 <= CAPACITY:
            value += 'abcdefghij'
        return value + 'z' * (CAPACITY - len(value))
    return '%s-%d' % (NONCE, index)


def probe_keys(cfg):
    return sorted(k for k in cfg if k.startswith(gen_cfg.PREFIX))


def check(stage, after, before=None):
    """Return (exit_code, verdict, detail lines)."""
    lines = ['  probe keys in config: %d (declared by the drop-in file: %d)'
             % (len(probe_keys(after)), len(gen_cfg.declared_keys()))]
    if before is not None and probe_keys(before):
        return 2, 'INCONCLUSIVE', lines + [
            '  pre-state is not clean: the config already holds sq_dp_* keys;',
            '  restore the backup taken before the first launch.']
    if gen_cfg.VOLATILE_KEY in after:
        return 1, 'FAIL', lines + [
            '  %s reached the config: setdvar archived an unknown name, which'
            % gen_cfg.VOLATILE_KEY,
            '  contradicts GScr_SetDvar 0x79dc98; re-read the static finding.']

    ready = after.get(gen_cfg.READY_KEY)
    if ready is None:
        return 1, 'FAIL', lines + [
            '  sq_dp_ready absent: the exec never ran (file not found on the search',
            '  path, cmdexec dropped, or the probe never started). Read SQDP lines',
            '  in games_mp.log: "exec timeout" means cmdexec/exec failed.']
    if ready == gen_cfg.PENDING:
        return 1, 'FAIL', lines + [
            '  sq_dp_ready is "d": the file was executed but the probe never',
            '  flipped it; the writes did not reach the config before exit.']

    missing = [k for k in gen_cfg.declared_keys() if k not in after]
    if missing:
        return 1, 'FAIL', lines + ['  %d declared keys missing, first %s'
                                   % (len(missing), missing[0])]
    wrong = [i for i in range(gen_cfg.pool_size())
             if after.get(gen_cfg.pool_key(i)) != expected(i)]
    if wrong:
        return 1, 'FAIL', lines + ['  %d values differ from the launch-1 write, first %s'
                                   % (len(wrong), gen_cfg.pool_key(wrong[0]))]
    lines.append('  exec latency: %s ms' % after.get(gen_cfg.PREFIX + 'exec_ms', '?'))

    if stage == 1:
        if after.get(gen_cfg.PREFIX + 'phase') != 'w':
            return 2, 'INCONCLUSIVE', lines + [
                '  phase is %r, not "w": this is not a launch-1 config.'
                % after.get(gen_cfg.PREFIX + 'phase')]
        return 0, 'PASS', lines + [
            '  stage 1: %d keys declared by one exec and written by setdvar,'
            % gen_cfg.pool_size(),
            '  no config edit. Run launch 2, then --stage 2.']

    if after.get(gen_cfg.PREFIX + 'phase') != 'r':
        return 2, 'INCONCLUSIVE', lines + [
            '  phase is %r, not "r": the reader launch did not complete.'
            % after.get(gen_cfg.PREFIX + 'phase')]
    verdict = after.get(gen_cfg.PREFIX + 'verdict', '')
    if verdict != 'PASS':
        return 1, 'FAIL', lines + ['  reader reported %r after the relaunch.' % verdict]
    if after.get(gen_cfg.PREFIX + 'biglen') != str(CAPACITY):
        return 1, 'FAIL', lines + ['  the %d-character value came back as %r characters.'
                                   % (CAPACITY, after.get(gen_cfg.PREFIX + 'biglen'))]
    return 0, 'PASS', lines + [
        '  stage 2: a fresh process read back all %d values, including %d characters.'
        % (gen_cfg.pool_size(), CAPACITY)]


def main():
    parser = argparse.ArgumentParser(description='install-seamless probe verdict')
    parser.add_argument('--stage', type=int, choices=(1, 2), required=True)
    parser.add_argument('--after', type=Path, required=True)
    parser.add_argument('--before', type=Path)
    args = parser.parse_args()
    before = values(args.before.read_bytes()) if args.before else None
    code, verdict, lines = check(args.stage, values(args.after.read_bytes()), before)
    print(verdict)
    print('\n'.join(lines))
    return code


if __name__ == '__main__':
    sys.exit(main())
