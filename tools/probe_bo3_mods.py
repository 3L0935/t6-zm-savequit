#!/usr/bin/env python3
"""Read-only T7 FF probes and offset-bearing plaintext persistence leads.

No decompressor is implemented here. A failed Unlinker probe is evidence of
that tool's limitation, never evidence that a mod has no scripts or saves.
Outputs must be in a new directory under this checkout's ignored artifacts/.
"""
import argparse
import hashlib
import json
import re
import subprocess
import struct
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent / 'lib'))
from local_paths import local_path  # noqa: E402

IDS = ('3694474709', '3035353403', '3667377161', '2942053577')
PATTERN = re.compile(
    r'save|quit|persist|writefile|readfile|openfile|fopen|fwrite|fread|'
    r'io[.:]|setdvar|getdvar|uem[_/\\]|reforged[_/\\]|'
    r'\.(?:gsc|csc|lua|cfg|sav|dat|json)\b', re.I)


def run(argv, cwd):
    try:
        p = subprocess.run([str(a) for a in argv], cwd=cwd, capture_output=True,
                           text=True, errors='replace', timeout=60)
        return {'argv': [str(a) for a in argv], 'exit': p.returncode,
                'stdout': p.stdout, 'stderr': p.stderr}
    except subprocess.TimeoutExpired:
        return {'argv': [str(a) for a in argv], 'timeout_seconds': 60}


def scan(data):
    # GNU strings-like printable runs, plus aligned and unaligned UTF-16LE.
    for encoding, regex in (
        ('ascii', rb'[\x20-\x7e]{4,}'),
        ('utf-16le', rb'(?:[\x20-\x7e]\x00){4,}'),
    ):
        for match in re.finditer(regex, data):
            value = match.group().decode(encoding)
            if PATTERN.search(value):
                yield {'offset': hex(match.start()), 'encoding': encoding,
                       'text': value}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    workshop = local_path('T6_BO3_WORKSHOP')
    parser.add_argument('--workshop', type=Path, required=workshop is None,
                        default=Path(workshop) if workshop else None,
                        help='BO3 workshop content/311210 (or T6_BO3_WORKSHOP)')
    parser.add_argument('--tools', type=Path, default=Path.home() /
                        '.local/share/t6-savequit/tools')
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    repo = Path(__file__).resolve().parents[1]
    output = args.output.resolve()
    if not output.is_relative_to(repo / 'artifacts'):
        parser.error('output must be under this checkout/artifacts/')
    roots = [(args.workshop / item).resolve(strict=True) for item in IDS]
    if any(output.is_relative_to(root) or root.is_relative_to(output) for root in roots):
        parser.error('output overlaps a read-only input root')
    output.mkdir(parents=True, exist_ok=False)
    unlinker = (args.tools / 'oat/Unlinker').resolve(strict=True)
    gsc = (args.tools / 'gsc/gsc-tool').resolve(strict=True)
    result = {'tools': {}, 'files': [], 'probes': []}
    for name, tool in [('unlinker', unlinker), ('gsc', gsc)]:
        result['tools'][name] = {'path': str(tool),
            'sha256': hashlib.sha256(tool.read_bytes()).hexdigest(),
            'version': run([tool, '--version'], output),
            'help': run([tool, '--help'], output)}
    for root in roots:
        # Includes all localized FFs, nested JSON, and config/dvar sidecars.
        for path in sorted(root.rglob('*')):
            if not path.is_file() or path.suffix.lower() not in ('.ff', '.json', '.cfg', '.txt'):
                continue
            data = path.read_bytes()
            record = {'path': str(path), 'size': len(data),
                      'sha256': hashlib.sha256(data).hexdigest(),
                      'head32_hex': data[:32].hex(), 'matches': list(scan(data))}
            if data[:2] == b'MZ' and len(data) >= 64:
                pe = struct.unpack_from('<I', data, 0x3c)[0]
                if pe + 24 <= len(data) and data[pe:pe + 4] == b'PE\0\0':
                    record['pe_header'] = {'offset': hex(pe),
                        'machine': hex(struct.unpack_from('<H', data, pe + 4)[0]),
                        'characteristics': hex(struct.unpack_from('<H', data, pe + 22)[0])}
            result['files'].append(record)
        # Separate calls: Unlinker exits at its first unsupported input.
        for name in ('core_mod.ff', 'zm_mod.ff', 'T7Overcharged.ff'):
            path = root / name
            if not path.is_file():
                continue
            for mode in ('list', 'extract'):
                dest = output / root.name / path.stem / mode
                dest.mkdir(parents=True)
                argv = [unlinker, '--no-color', '--verbose', '--output-folder', dest]
                if mode == 'list':
                    argv.append('--list')
                probe = run(argv + [path], output)
                probe.update(item=root.name, asset=name, mode=mode,
                             produced=[str(p.relative_to(output)) for p in dest.rglob('*') if p.is_file()])
                result['probes'].append(probe)
    # A direct container probe distinguishes the advertised T7 bytecode support
    # from FF extraction. Dry mode; no generated/decompiled game content kept.
    result['gsc_container_probe'] = run([
        gsc, '-m', 'decomp', '-g', 't7', '-s', 'pc', '-y',
        roots[0] / 'zm_mod.ff'], output)
    for record in result['files']:
        record['sha256_after'] = hashlib.sha256(Path(record['path']).read_bytes()).hexdigest()
        if record['sha256_after'] != record['sha256']:
            raise RuntimeError('input changed during probe: ' + record['path'])
    (output / 'report.json').write_text(json.dumps(result, indent=2) + '\n')
    print(f"Scanned {len(result['files'])} files; {len(result['probes'])} OAT calls")
    print(output / 'report.json')


if __name__ == '__main__':
    main()
