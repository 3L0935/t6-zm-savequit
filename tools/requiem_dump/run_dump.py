#!/usr/bin/env python3
"""Extract and decompile a T6Requiem APK into durable, indexed local artifacts."""
from __future__ import annotations

import argparse
from concurrent.futures import ThreadPoolExecutor, as_completed
import csv
import hashlib
import os
from pathlib import Path, PurePosixPath
import shutil
import subprocess
import sys
import time
import zipfile

ROOT = Path(__file__).resolve().parents[2]
SCRIPTS = ROOT / 'tools' / 'requiem_dump'
sys.path.insert(0, str(ROOT / 'tools' / 'lib'))
from local_paths import local_path  # noqa: E402

ANALYZE = Path(local_path('GHIDRA_HEADLESS', shutil.which('analyzeHeadless') or 'analyzeHeadless'))
JADX = Path(local_path('JADX_BIN', str(Path.home() / '.local/share/t6-savequit/tools/jadx/bin/jadx')))
TARGETS = [
    'assets/guest/t6zm_guest.elf',
    'assets/guest/t6mp_guest.elf',
    'lib/arm64-v8a/libt6host.so',
    'lib/arm64-v8a/libt6gsc.so',
    'lib/arm64-v8a/libt6android.so',
    'lib/arm64-v8a/libmain_hook.so',
    'lib/arm64-v8a/libhook_impl.so',
    'lib/arm64-v8a/libfile_redirect_hook.so',
    'lib/arm64-v8a/libgsl_alloc_hook.so',
]


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open('rb') as handle:
        for block in iter(lambda: handle.read(1024 * 1024), b''):
            digest.update(block)
    return digest.hexdigest()


def extract_apk(apk: Path, destination: Path) -> None:
    destination.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(apk) as archive:
        for info in archive.infolist():
            relative = PurePosixPath(info.filename)
            if relative.is_absolute() or '..' in relative.parts:
                raise RuntimeError(f'unsafe APK member: {info.filename}')
            target = destination.joinpath(*relative.parts)
            if info.is_dir():
                target.mkdir(parents=True, exist_ok=True)
                continue
            target.parent.mkdir(parents=True, exist_ok=True)
            with archive.open(info) as source, target.open('wb') as output:
                shutil.copyfileobj(source, output)


def run_logged(command: list[str], log: Path, env: dict[str, str] | None = None) -> int:
    log.parent.mkdir(parents=True, exist_ok=True)
    with log.open('w', encoding='utf-8') as handle:
        handle.write('COMMAND: ' + ' '.join(command) + '\n\n')
        handle.flush()
        result = subprocess.run(command, stdout=handle, stderr=subprocess.STDOUT, env=env, check=False)
        handle.write(f'\nEXIT: {result.returncode}\n')
        return result.returncode


def summary_values(directory: Path) -> dict[str, str]:
    result = {}
    for line in (directory / '_SUMMARY.tsv').read_text(encoding='utf-8').splitlines():
        key, value = line.split('\t', 1)
        result[key] = value
    return result


def dump_native(target: str, args: argparse.Namespace, apk_root: Path) -> dict[str, str | int]:
    name = Path(target).name
    binary = apk_root / target
    dump = args.out / 'decompiled' / name
    project_parent = args.out / 'projects' / name
    project_name = 't6requiem_' + args.version.replace('.', '_').replace('-', '_')
    log = args.out / 'logs' / f'{name}.ghidra.log'
    result: dict[str, str | int] = {'target': name, 'binary': str(binary), 'sha256': sha256(binary)}
    if args.resume and (dump / '_INDEX.tsv').is_file() and (dump / '_SUMMARY.tsv').is_file():
        print(f'SKIP {name}: indexed dump already exists', flush=True)
        result.update(status='existing', exit='0')
        return result
    if not binary.is_file():
        result.update(status='missing_input', exit='1')
        return result
    project_parent.mkdir(parents=True, exist_ok=True)
    dump.mkdir(parents=True, exist_ok=True)
    command = ['nice', '-n', '19', 'ionice', '-c', '3', str(ANALYZE),
               str(project_parent), project_name]
    if (project_parent / f'{project_name}.gpr').is_file():
        command += ['-process', binary.name, '-noanalysis']
    else:
        command += ['-import', str(binary), '-overwrite']
    command += ['-scriptPath', str(SCRIPTS), '-postScript', 'DumpFunctions', str(dump), str(args.timeout),
                '-log', str(log), '-scriptlog', str(args.out / 'logs' / f'{name}.script.log')]
    env = dict(os.environ)
    env['GHIDRA_HEADLESS_MAXMEM'] = '8G' if 'guest.elf' in name else '4G'
    print(f'START {name}: {log}', flush=True)
    started = time.monotonic()
    code = run_logged(command, log, env)
    if code == 0 and (dump / '_FUNCTIONS.tsv').is_file() and (dump / '_SUMMARY.tsv').is_file():
        code = run_logged([sys.executable, str(SCRIPTS / 'pack_chunks.py'), str(dump), '--binary', str(binary)],
                          args.out / 'logs' / f'{name}.pack.log')
    result.update(status='ok' if code == 0 else 'failed', exit=str(code),
                  seconds=f'{time.monotonic() - started:.1f}')
    print(f'END {name}: exit={code} seconds={result["seconds"]}', flush=True)
    return result


def write_inventory(args: argparse.Namespace, results: list[dict[str, str | int]]) -> None:
    lines = ['# Verification', '',
             f'APK: `{args.apk}`', f'APK SHA-256: `{sha256(args.apk)}`', '',
             'Detected is Ghidra function-manager count, including external declarations; walked is the internal export iterator count.', '',
             '| Target | SHA-256 | Detected | External | Walked | Exported | Failed | No body | Chunks | Dump bytes |',
             '|---|---|---:|---:|---:|---:|---:|---:|---:|---:|']
    for result in results:
        name = str(result['target'])
        dump = args.out / 'decompiled' / name
        if not (dump / '_SUMMARY.tsv').is_file():
            lines.append(f'| {name} | `{result["sha256"]}` | not produced | | | | | | | |')
            continue
        summary = summary_values(dump)
        with (dump / '_INDEX.tsv').open(newline='', encoding='utf-8') as handle:
            rows = list(csv.DictReader(handle, delimiter='\t'))
        chunks = len(list((dump / 'chunks').glob('chunk_*.c')))
        dump_bytes = sum(path.stat().st_size for path in dump.rglob('*') if path.is_file())
        lines.append(f'| {name} | `{result["sha256"]}` | {summary["detected"]} | {summary.get("external", "")} | {summary["walked"]} | '
                     f'{summary["exported"]} | {summary["failed"]} | {summary["no_body"]} | {chunks} | {dump_bytes} |')
    lines += ['', '## Not verified by this pass', '',
              '- Runtime behaviour, struct layouts, runtime values and argument orders.',
              '- Decompiled C is an approximation of the native code, not original source.',
              '- A named symbol can belong to third-party code; name provenance is not inferred.', '']
    (args.out / 'VERIFICATION.md').write_text('\n'.join(lines), encoding='utf-8')
    readme = f'''# T6Requiem {args.version} local decompilation

Input APK SHA-256: `{sha256(args.apk)}`.

- `input/T6Requiem.apk`: preserved input.
- `apk/`: every APK member, including resources and native binaries.
- `jadx/sources/`: launcher and UI Java sources.
- `jadx/resources/`: decoded Android resources, manifest and layouts.
- `decompiled/<binary>/_INDEX.tsv`: entry, name, size, chunk and line.
- `decompiled/<binary>/chunks/`: 400 functions per C file.
- `decompiled/<binary>/functions/`: one C file per exported function.
- `decompiled/<binary>/retry/`: assembly fallback for failed non-empty bodies.
- `projects/`: analysed Ghidra projects. Keep these for cheap later exports.
- `logs/`: exact headless, pack and JADX logs.
- `VERIFICATION.md`: measured counts and unverified claims.

Search from the repository root, for example:

    rg -n 'notifyonplayercommand|scrcustom_load' artifacts/t6requiem-{args.version}/decompiled

Re-run without redoing existing complete dumps:

    python3 tools/requiem_dump/run_dump.py --version {args.version} --apk "requiem app/T6Requiem.apk"

Use --force to re-export. An existing Ghidra project is processed with -noanalysis.
'''
    (args.out / 'README.md').write_text(readme, encoding='utf-8')


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--version', default='2.4.1')
    parser.add_argument('--apk', type=Path, default=ROOT / 'requiem app' / 'T6Requiem.apk')
    parser.add_argument('--out', type=Path)
    parser.add_argument('--jobs', type=int, default=2)
    parser.add_argument('--timeout', type=int, default=180, help='Per-function Ghidra timeout in seconds')
    parser.add_argument('--targets', help='Comma-separated APK paths; default: both guests and first-party native libs')
    parser.add_argument('--skip-jadx', action='store_true')
    parser.add_argument('--force', action='store_true')
    args = parser.parse_args()
    args.apk = args.apk.resolve()
    args.out = (args.out or ROOT / 'artifacts' / f't6requiem-{args.version}').resolve()
    args.resume = not args.force
    if args.jobs < 1 or args.jobs > 2:
        parser.error('--jobs must be 1 or 2 on this 32 GiB host')
    if not args.apk.is_file():
        parser.error(f'APK not found: {args.apk}')
    if not ANALYZE.is_file():
        parser.error(f'Ghidra headless not found: {ANALYZE}')
    args.out.mkdir(parents=True, exist_ok=True)
    preserved = args.out / 'input' / 'T6Requiem.apk'
    preserved.parent.mkdir(parents=True, exist_ok=True)
    if not preserved.exists() or sha256(preserved) != sha256(args.apk):
        shutil.copy2(args.apk, preserved)
    args.apk = preserved
    extract_apk(args.apk, args.out / 'apk')
    (args.out / 'input' / 'SHA256.txt').write_text(f'{sha256(args.apk)}  T6Requiem.apk\n', encoding='utf-8')

    failures = 0
    if not args.skip_jadx:
        jadx_out = args.out / 'jadx'
        if args.force or not (jadx_out / 'sources').is_dir():
            if not JADX.is_file():
                parser.error(f'JADX not found: {JADX}')
            print('START JADX launcher/UI decompile', flush=True)
            code = run_logged([str(JADX), '-j', '4', '--show-bad-code', '--add-debug-lines',
                               '-d', str(jadx_out), str(args.apk)], args.out / 'logs' / 'jadx.log')
            print(f'END JADX: exit={code}', flush=True)
            failures += code != 0

    selected = args.targets.split(',') if args.targets else TARGETS
    unknown = sorted(set(selected) - set(TARGETS))
    if unknown:
        parser.error(f'unknown targets: {unknown}; choose from {TARGETS}')
    results = []
    with ThreadPoolExecutor(max_workers=args.jobs) as pool:
        futures = [pool.submit(dump_native, target, args, args.out / 'apk') for target in selected]
        for future in as_completed(futures):
            result = future.result()
            results.append(result)
            failures += result['status'] == 'failed'
    results.sort(key=lambda row: str(row['target']))
    with (args.out / '_RUN.tsv').open('w', newline='', encoding='utf-8') as handle:
        writer = csv.DictWriter(handle, fieldnames=['target', 'binary', 'sha256', 'status', 'exit', 'seconds'],
                                delimiter='\t', lineterminator='\n')
        writer.writeheader()
        writer.writerows({key: row.get(key, '') for key in writer.fieldnames} for row in results)
    write_inventory(args, results)
    print(f'DUMP ROOT: {args.out}; failures={failures}', flush=True)
    return 1 if failures else 0


if __name__ == '__main__':
    raise SystemExit(main())
