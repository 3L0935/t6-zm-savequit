#!/usr/bin/env python3
"""Verify the stock round-driver seam the resume restore hooks into.

Claim under test (research/resume-injection-point.md): the only stock point that
runs before the round spawner and that a mod can occupy is the synchronous
`level.initial_round_wait_func` call inside `round_think`. `start_of_round` is
too late, and neither `flag_wait( "start_zombie_round_logic" )` at `_zm.gsc:933`
nor `flag_init` at `1130` gates the spawner.

The check reads an extracted T6 **PC x86** `patch_zm` tree (decompiled source,
optionally its disassembly). It launches nothing, writes nothing, and needs no
game install when the tree is already on disk.

    tools/check_resume_seam.py [--tree DIR] [--report]
    T6SQ_STOCK_TREE=DIR tools/check_resume_seam.py

Tree lookup order: `--tree`, then `T6SQ_STOCK_TREE`, then the default
extraction paths (`python3 tools/regen_stock_oracle.py` builds the first one).

Exit codes: 0 every invariant holds, 1 an invariant failed, 77 the tree is
absent (or has another digest), i.e. the claim was not tested here.
"""

import argparse
import hashlib
import os
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# Pinned artifact identity, from research/resume-sequence.md. A different tree
# means the line numbers below are not the ones this check asserts about.
ZM_SHA256 = 'eecd7660136b90c904ec25ae6dd4d01a1b96feb0e5aa1a497fe003d6e2e4f0ce'
ASM_SHA256 = 'ad4c953113cf5ec1ab2f21d64f5ac929275b12e2630617e45d7ab69a209c106f'
BYTECODE_SHA256 = 'ae9fa4952fbd43353a91eb75236d403ac0454163460670dacb88d00456391ddf'

DEFAULT_TREES = (
    'artifacts/pc-round-source-recovered/source/patch_zm',
    'artifacts/gsc-sources/source/patch_zm',
)
DEFAULT_ASM = (
    'artifacts/pc-round-source-recovered/assembly/patch_zm/maps/mp/zombies/_zm.gscasm',
    'artifacts/gsc-sources/assembly/patch_zm/maps/mp/zombies/_zm.gscasm',
)


def digest(path):
    with Path(path).open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


class Report:
    def __init__(self):
        self.failures = 0
        self.lines = []

    def say(self, text=''):
        self.lines.append(text)

    def check(self, ok, label, detail=''):
        self.say('%s  %s' % ('PASS' if ok else 'FAIL', label))
        if detail:
            self.say('      ' + detail.replace('\n', '\n      '))
        if not ok:
            self.failures += 1
        return ok

    def quote(self, rows):
        for number, text in rows:
            self.say('      %d|%s' % (number, text))


def enclosing(lines, index):
    """Name of the top-level function containing the 1-based line `index`."""
    for cursor in range(index - 1, 0, -1):
        match = re.match(r'^(\w+)\s*\(\s*[\w\s,]*\)\s*$', lines[cursor - 1])
        if match:
            return match.group(1), cursor
    return None, None


def grep(files, pattern):
    hits = []
    regex = re.compile(pattern)
    for path in files:
        for number, text in enumerate(path.read_text(errors='replace').splitlines(), 1):
            if regex.search(text):
                hits.append((path, number, text))
    return hits


def main():
    parser = argparse.ArgumentParser(description=(__doc__ or '').splitlines()[0])
    parser.add_argument('--tree', type=Path, default=None,
                        help='extracted source/patch_zm directory')
    parser.add_argument('--asm', type=Path, default=None,
                        help='matching _zm.gscasm (skipped when absent)')
    parser.add_argument('--report', action='store_true',
                        help='print the full evidence block, not just verdicts')
    args = parser.parse_args()

    tree = args.tree
    if tree is None and os.environ.get('T6SQ_STOCK_TREE'):
        tree = Path(os.environ['T6SQ_STOCK_TREE'])
    if tree is None:
        for candidate in DEFAULT_TREES:
            if (ROOT / candidate).is_dir():
                tree = ROOT / candidate
                break
    if tree is None or not (tree / 'maps/mp/zombies/_zm.gsc').is_file():
        print('SKIP  no extracted patch_zm tree (pass --tree or set T6SQ_STOCK_TREE)')
        return 77

    zm = tree / 'maps/mp/zombies/_zm.gsc'
    source_sha = digest(zm)
    if source_sha != ZM_SHA256:
        print('SKIP  _zm.gsc digest %s is not the pinned %s' % (source_sha, ZM_SHA256))
        return 77

    asm = args.asm
    if asm is None:
        for candidate in DEFAULT_ASM:
            if (ROOT / candidate).is_file():
                asm = ROOT / candidate
                break
    bytecode = tree / 'maps/mp/zombies/_zm.gsc'
    raw = None
    for candidate in ('artifacts/pc-round-source-recovered/raw/patch_zm', 'artifacts/gsc-sources/raw/patch_zm'):
        path = ROOT / candidate / 'maps/mp/zombies/_zm.gsc'
        if path.is_file():
            raw = path
            break

    lines = zm.read_text(errors='replace').splitlines()
    report = Report()
    report.say('Resume injection point — stock seam check')
    report.say('tree: %s' % tree)
    report.say('_zm.gsc sha256: %s' % source_sha)
    if raw is not None:
        report.say('extracted bytecode sha256: %s' % digest(raw))
    if asm is not None:
        report.say('_zm.gscasm sha256: %s' % digest(asm))
    report.say()

    # I1: exactly one reader of the seam field in the whole stock tree.
    readers = grep(sorted(tree.rglob('*.gsc')), r'initial_round_wait_func')
    call_sites = [hit for hit in readers if '[[' in hit[2]]
    report.say('== I1 one reader of level.initial_round_wait_func')
    ok = report.check(len(readers) == 2 and len(call_sites) == 1,
                      'the field has one definition test and one call site',
                      'hits: %d, call sites: %d' % (len(readers), len(call_sites)))
    if ok:
        call_line = call_sites[0][1]
        report.quote([(call_sites[0][1] - 2, lines[call_sites[0][1] - 3]),
                      (call_sites[0][1] - 1, lines[call_sites[0][1] - 2]),
                      (call_sites[0][1], lines[call_sites[0][1] - 1])])
    else:
        call_line = None
        for path, number, text in readers:
            report.say('      %s:%d|%s' % (path.relative_to(tree), number, text))

    # I2: the call is synchronous and lives in round_think, under the restart guard.
    report.say()
    report.say('== I2 synchronous, inside round_think, skipped on restart')
    if call_line:
        owner, start = enclosing(lines, call_line)
        report.check(owner == 'round_think',
                      'the call site is in round_think()', 'enclosing: %s (line %s)' % (owner, start))
        statement = lines[call_line - 1]
        report.check('thread' not in statement,
                      'the call is synchronous (no `thread` keyword)', 'statement: ' + statement.strip())
        guard = [n for n in range(start or 1, call_line)
                 if re.search(r'if\s*\(\s*!\(\s*isdefined\(\s*restart\s*\)\s*&&\s*restart\s*\)\s*\)', lines[n - 1])]
        report.check(bool(guard),
                      'the call sits under `if ( !( isdefined( restart ) && restart ) )`',
                      'guard line: %s' % (guard[-1] if guard else 'absent'))

    # I3: the spawner is threaded after the callback, and start_of_round follows it.
    report.say()
    report.say('== I3 spawner threaded after the callback, start_of_round after the spawner')
    spawner = [(n, text) for n, text in enumerate(lines, 1)
               if re.search(r'level\s+thread\s+\[\[\s*level\.round_spawn_func\s*\]\]', text)]
    notify = [n for n, text in enumerate(lines, 1) if re.search(r'notify\(\s*"start_of_round"\s*\)', text)]
    report.check(len(spawner) == 1, 'exactly one round-spawner thread in _zm.gsc',
                 'lines: %s' % [n for n, _ in spawner])
    report.check(len(notify) == 1, 'exactly one start_of_round notification',
                 'lines: %s' % notify)
    if spawner and notify and call_line:
        report.check(spawner[0][0] > call_line and notify[0] > spawner[0][0],
                     'order is callback -> spawner thread -> notification',
                     'callback %d, spawner %d, notify %d' % (call_line, spawner[0][0], notify[0]))
        report.quote([(call_line, lines[call_line - 1]),
                      (spawner[0][0], spawner[0][1]),
                      (notify[0], lines[notify[0] - 1])])

    # I4: no stock code assigns the field, so the seam is free for a mod or a map.
    report.say()
    report.say('== I4 no stock assignment to the field')
    assignment = [hit for hit in readers if re.search(r'initial_round_wait_func\s*=\s*', hit[2])]
    report.check(not assignment, 'the extracted tree never assigns the field',
                 'assignments: %d' % len(assignment))

    # I5: the two red herrings are not holds on the spawner.
    report.say()
    report.say('== I5 the startup flag does not gate the spawner')
    flag_tree = sorted(tree.rglob('*.gsc'))
    init_line = [n for n, text in enumerate(lines, 1) if re.search(r'flag_init\(\s*"start_zombie_round_logic"', text)]
    waits = [(n, text) for n, text in enumerate(lines, 1) if re.search(r'flag_wait\(\s*"start_zombie_round_logic"', text)]
    report.check(len(init_line) == 1, 'flag_init( "start_zombie_round_logic" ) appears once',
                 'line: %s' % init_line)
    report.check(bool(waits), 'the flag has waiters', 'lines: %s' % [n for n, _ in waits])
    owners = {}
    for number, _ in waits:
        owner, _ = enclosing(lines, number)
        owners.setdefault(owner, []).append(number)
    report.say('      waiters by enclosing function: %s' % owners)
    report.check(owners.get('init_player_levelvars') == [933],
                 'the wait at 933 is in init_player_levelvars (player level vars, not a hold)',
                 'init_player_levelvars: %s' % owners.get('init_player_levelvars'))
    in_driver = [n for n in owners.get('round_think', []) + owners.get('round_start', [])
                 + owners.get('round_spawning', [])]
    report.check(not in_driver, 'no round-driver function waits on that flag',
                 'driver waiters: %s' % in_driver)
    spawn_func_line = [n for n, text in enumerate(lines, 1) if re.match(r'^round_spawning\(', text)]
    if spawn_func_line:
        end = next((n for n in range(spawn_func_line[0] + 1, len(lines) + 1)
                    if re.match(r'^\w+\s*\(', lines[n - 1])), len(lines))
        in_spawner = [n for n in range(spawn_func_line[0], end + 1)
                      if 'start_zombie_round_logic' in lines[n - 1]]
        report.check(not in_spawner, 'round_spawning() never mentions that flag',
                     'lines inside round_spawning: %s' % in_spawner)
    other = grep(flag_tree, r'flag_(set|init)\(\s*"start_zombie_round_logic"')
    report.say('      producers in the tree: %s' % ', '.join(
        '%s:%d' % (path.relative_to(tree), number) for path, number, _ in other))

    # I6: the disassembly says the same thing, in opcodes, at the same sites.
    report.say()
    report.say('== I6 disassembly agrees (synchronous pointer call, threaded spawner)')
    if asm is None or not Path(asm).is_file():
        report.say('      skipped: no _zm.gscasm (pass --asm)')
    elif digest(asm) != ASM_SHA256:
        report.check(False, 'the disassembly has the pinned digest',
                     'got %s' % digest(asm))
    else:
        asm_lines = Path(asm).read_text(errors='replace').splitlines()
        loads = [n for n, t in enumerate(asm_lines, 1)
                 if re.search(r'OP_EvalFieldVariable initial_round_wait_func', t)]
        sync_call = [n for n in range(loads[-1], loads[-1] + 6)
                     if 'OP_ScriptFunctionCallPointer' in asm_lines[n - 1]] if loads else []
        threaded = [n for n in range((sync_call[0] if sync_call else 1), len(asm_lines) + 1)
                    if 'OP_ScriptMethodThreadCallPointer' in asm_lines[n - 1]]
        notify = [n for n, t in enumerate(asm_lines, 1) if 'OP_GetString "start_of_round"' in t]
        report.check(bool(sync_call),
                     'OP_ScriptFunctionCallPointer (not the Thread variant) at the seam load',
                     'field loads: %s, synchronous call: %s' % (loads, sync_call))
        report.check(bool(threaded) and bool(sync_call) and threaded[0] > sync_call[0],
                     'OP_ScriptMethodThreadCallPointer (the spawner) comes after it',
                     'spawner thread call: %s' % (threaded[0] if threaded else None))
        report.check(bool(notify) and bool(threaded) and notify[0] > threaded[0],
                     'OP_GetString "start_of_round" + OP_Notify comes after the spawner',
                     'notify: %s' % notify)
        if args.report and sync_call and threaded and notify:
            report.say('      disassembly, callback site:')
            report.quote([(n, asm_lines[n - 1]) for n in range(loads[-1] - 5, sync_call[0] + 2)])
            report.say('      disassembly, spawner site:')
            report.quote([(n, asm_lines[n - 1]) for n in range(threaded[0] - 5, notify[0] + 6)])

    # I7: the other driver entry passes restart = 1, so it skips the seam.
    report.say()
    report.say('== I7 other round_think entries')
    restarts = []
    for path in sorted(tree.rglob('*.gsc')):
        for number, text in enumerate(path.read_text(errors='replace').splitlines(), 1):
            if re.search(r'round_think\(\s*1\s*\)', text):
                restarts.append('%s:%d  %s' % (path.relative_to(tree), number, text.strip()))
    report.say('      restart entries: %s' % (restarts or 'none'))
    report.say('      both skip the callback by design (I2 guard): a restart never restores.')

    print('\n'.join(report.lines))
    if report.failures:
        print('\nVERDICT: FAIL (%d invariant(s) broken)' % report.failures)
        return 1
    print('\nVERDICT: PASS (all invariants hold on %s)' % Path(zm).relative_to(ROOT)
          if str(zm).startswith(str(ROOT)) else '\nVERDICT: PASS')
    return 0


if __name__ == '__main__':
    sys.exit(main())
