#!/usr/bin/env python3
"""Audit what the T6Requiem loader did with our release, from a device log.

The answer to "did Save & Quit load on the phone" for any port version: reads
t6requiem_log.txt (pulled first thing after a device run, it is rewritten at
every app launch) and reports, per map launch and VM:

- the loader generation, read from its own wording (2.3 cap message, 2.4+
  closing line or ceiling message), and the cap it printed if it refused;
- every refused script with the loader's reason;
- whether each of our release files (mod/bundles.json) loaded, and whether
  sq_runtime registered both its main and its init;
- every runtime `script error in sq_*` (2.4+), grouped by function and offset,
  ready for `gsc-tool -m disasm` on the files pulled from the phone.

    tools/load_audit.py artifacts/device-<date>/t6requiem_log.txt [--map zm_theater]

Exit 0 when every server-VM launch loaded all our files with sq_runtime main
and init and no sq_* runtime error was logged; 1 otherwise; 2 when the log
holds no loader block at all.
"""
import argparse
from collections import Counter
import json
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / 'tools' / 'lib'))
import loader_log  # noqa: E402

ENTRY = 'sq_runtime'


def release_names():
    """Stems of the release files, from the bundle plan (mod/bundles.json)."""
    plan = json.loads((ROOT / 'mod' / 'bundles.json').read_text())
    return sorted(Path(name).stem for name in plan['bundles'])


def ours(path, names):
    return Path(path).parent.as_posix().endswith('scripts/zm') and Path(path).stem.lower() in names


def audit_session(session, names):
    """List of problems for one server-VM session ([] when clean)."""
    problems = []
    loaded = {Path(e.path).stem.lower(): e for e in session.loaded if ours(e.path, names)}
    for name in names:
        if name not in loaded:
            refused = [r for p, r in session.refused if Path(p).stem.lower() == name]
            problems.append(f'{name}: not loaded' + (f' ({refused[0]})' if refused else ''))
    entry = loaded.get(ENTRY)
    if entry is not None and not (entry.main and entry.init):
        problems.append(f'{ENTRY}: main {"yes" if entry.main else "no"}, '
                        f'init {"yes" if entry.init else "no"} (want both)')
    return problems


def report(log, names, only_map=None):
    lines = [f'loader generation: {log.port or "unknown (no generation-specific line)"}']
    failed = False
    sessions = [s for s in log.sessions if only_map is None or s.map == only_map]
    for s in sessions:
        summary = f', {s.summary[0]} of {s.summary[1]} loaded' if s.summary else ''
        lines.append(f'== line {s.line}: {s.vm} VM, {s.mode} / {s.map}: found {s.found}, '
                     f'loaded {len(s.loaded)}, refused {len(s.refused)}{summary}')
        if s.cap is not None:
            lines.append(f'   loader cap printed: {s.cap}')
        for path, reason in s.refused:
            lines.append(f'   refused: {path}: {reason}')
        if s.vm == 'server':
            problems = audit_session(s, names)
            for problem in problems:
                lines.append(f'   OURS: {problem}')
            if not problems:
                lines.append(f'   ours: {len(names)}/{len(names)} loaded, {ENTRY} main+init')
            failed = failed or bool(problems)
    errors = [e for e in log.errors if e.file.startswith('sq_')]
    if errors:
        failed = True
        lines.append(f'== {len(errors)} runtime script error(s) in our files')
        grouped = Counter((e.vm, e.file, e.function, e.offset, e.message) for e in errors)
        first = {}
        for e in errors:
            first.setdefault((e.vm, e.file, e.function, e.offset, e.message), e.line)
        for key, count in sorted(grouped.items(), key=lambda item: first[item[0]]):
            vm, file, function, offset, message = key
            times = f' x{count}' if count > 1 else ''
            lines.append(f'   line {first[key]}: {vm} {file}::{function} +{offset}: {message}{times}')
    others = len(log.errors) - len(errors)
    if others:
        lines.append(f'({others} runtime script error(s) in third-party files, not ours)')
    return '\n'.join(lines), failed, bool(sessions)


def main(argv=None):
    parser = argparse.ArgumentParser(description=(__doc__ or '').split('\n\n')[0])
    parser.add_argument('log', help='t6requiem_log.txt (or an excerpt of it)')
    parser.add_argument('--map', help='only report launches of this mapname')
    args = parser.parse_args(argv)
    log = loader_log.parse(Path(args.log).read_text(errors='replace'))
    text, failed, any_session = report(log, release_names(), args.map)
    print(text)
    if not any_session:
        print('no loader block found: wrong file, or the log of a launch that never reached a map')
        return 2
    return 1 if failed else 0


if __name__ == '__main__':
    sys.exit(main())
