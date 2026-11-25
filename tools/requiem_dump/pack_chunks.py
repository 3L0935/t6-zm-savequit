#!/usr/bin/env python3
"""Pack a DumpFunctions export into 400-function chunks and index every row."""
from __future__ import annotations

import argparse
import csv
from pathlib import Path
import shutil
import subprocess

FIELDS = ['entry', 'name', 'size', 'chunk', 'line', 'status', 'error', 'function_file']


def read_rows(directory: Path) -> list[dict[str, str]]:
    with (directory / '_FUNCTIONS.tsv').open(newline='', encoding='utf-8') as handle:
        rows = list(csv.DictReader(handle, delimiter='\t'))
    for row in rows:
        row['size'] = str(int(row['size']))
        if row['status'] == 'exported':
            source = directory / row['function_file']
            if not source.is_file() or source.stat().st_size == 0:
                raise RuntimeError(f'missing or empty export: {source}')
    return rows


def pack(directory: Path, rows: list[dict[str, str]], chunk_size: int) -> int:
    chunks = directory / 'chunks'
    chunks.mkdir(exist_ok=True)
    for old in chunks.glob('chunk_*.c'):
        old.unlink()
    output = None
    chunk_path = None
    line_number = 0
    chunk_index = -1
    exported_seen = 0
    try:
        for row in rows:
            row.update(chunk='', line='')
            if row['status'] != 'exported':
                continue
            if exported_seen % chunk_size == 0:
                if output is not None:
                    output.close()
                chunk_index += 1
                chunk_path = chunks / f'chunk_{chunk_index:04d}.c'
                output = chunk_path.open('w', encoding='utf-8', newline='\n')
                line_number = 0
            exported_seen += 1
            assert output is not None and chunk_path is not None
            relative_chunk = chunk_path.relative_to(directory).as_posix()
            marker = (f"\n/* ===== {row['entry']} {row['name']} "
                      f"({row['size']} addresses) ===== */\n")
            output.write(marker)
            line_number += marker.count('\n')
            row['chunk'] = relative_chunk
            row['line'] = str(line_number)
            source_text = (directory / row['function_file']).read_text(encoding='utf-8')
            if not source_text.endswith('\n'):
                source_text += '\n'
            output.write(source_text)
            line_number += source_text.count('\n')
    finally:
        if output is not None:
            output.close()
    return chunk_index + 1


def write_index(directory: Path, rows: list[dict[str, str]]) -> None:
    with (directory / '_INDEX.tsv').open('w', newline='', encoding='utf-8') as handle:
        writer = csv.DictWriter(handle, fieldnames=FIELDS, delimiter='\t', lineterminator='\n')
        writer.writeheader()
        writer.writerows({field: row.get(field, '') for field in FIELDS} for row in rows)


def write_retries(directory: Path, binary: Path | None, rows: list[dict[str, str]]) -> int:
    failures = [row for row in rows if row['status'] != 'exported' and int(row['size']) > 0]
    retry = directory / 'retry'
    retry.mkdir(exist_ok=True)
    tool = shutil.which('llvm-objdump')
    lines = ['# Decompilation failures', '',
             'Each non-empty body that Ghidra did not export gets an AArch64 objdump fallback.', '']
    if failures and binary is not None and tool is not None:
        for row in failures:
            start = int(row['entry'], 16)
            stop = start + int(row['size'])
            relative = f"{row['entry']}.asm"
            command = [tool, '-d', f'--start-address={start}', f'--stop-address={stop}', str(binary)]
            result = subprocess.run(command, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                    check=False)
            reproduce = ' '.join(command)
            header = (f"# Ghidra error: {row['error'] or row['status']}\n"
                      f"# Reproduce: {reproduce}\n# llvm-objdump exit: {result.returncode}\n")
            (retry / relative).write_text(header + result.stdout, encoding='utf-8')
            lines.append(f"| {row['entry']} | {row['size']} | {row['error'] or row['status']} | {relative} |")
    elif failures:
        lines.append('No fallback generated: pass the analysed binary with --binary and install llvm-objdump.')
    else:
        lines.append('No non-empty function body failed to export.')
    if failures and binary is not None and tool is not None:
        lines[4:4] = ['| Entry | Size | Ghidra error | Assembly |', '|---|---:|---|---|']
    (retry / 'README.md').write_text('\n'.join(lines) + '\n', encoding='utf-8')
    return len(failures)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('directory', type=Path)
    parser.add_argument('--binary', type=Path)
    parser.add_argument('--chunk-size', type=int, default=400)
    args = parser.parse_args()
    directory = args.directory.resolve()
    rows = read_rows(directory)
    chunks = pack(directory, rows, args.chunk_size)
    write_index(directory, rows)
    retries = write_retries(directory, args.binary.resolve() if args.binary else None, rows)
    exported = sum(row['status'] == 'exported' for row in rows)
    failed = sum(row['status'] == 'failed' for row in rows)
    no_body = sum(row['status'] == 'no_body' for row in rows)
    print(f'{directory}: rows={len(rows)} exported={exported} failed={failed} no_body={no_body} '
          f'chunks={chunks} retry_bodies={retries}')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
