#!/usr/bin/env python3
"""Index OAT .ents blocks without inventing runtime properties."""
import argparse
import hashlib
import json
from pathlib import Path
import re

from gsc_sources import guarded_output

PAIR = re.compile(r'\s*"((?:[^"\\]|\\.)*)"\s+"((?:[^"\\]|\\.)*)"\s*')


def parse_entities(text):
    entities = []
    props = None
    start = None
    for line, raw in enumerate(text.splitlines(), 1):
        value = raw.strip()
        if not value or value.startswith('//'):
            continue
        if value == '{' and props is None:
            props, start = {}, line
        elif value == '}' and props is not None:
            entities.append({'line': start, 'properties': props})
            props = None
        else:
            match = PAIR.fullmatch(raw)
            if props is None or not match:
                raise ValueError(f'unsupported entity syntax at line {line}: {raw!r}')
            key, value = match.groups()
            if key in props:
                raise ValueError(f'duplicate key {key!r} at line {line}')
            props[key] = value
    if props is not None:
        raise ValueError(f'unclosed entity at line {start}')
    return entities


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--root', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    requested = args.output
    if requested.parent.is_symlink():
        parser.error(f'refusing symlinked parent directory: {requested.parent}')
    if requested.exists() or requested.is_symlink():
        parser.error(f'output must be absent: {requested}')
    output = guarded_output(requested)
    files = sorted(args.root.rglob('*.ents'))
    if not files:
        parser.error('no .ents files found')
    records = {}
    for path in files:
        name = path.name.removesuffix('.d3dbsp.ents')
        if name in records:
            raise ValueError(f'duplicate map {name}')
        data = path.read_bytes()
        records[name] = {'file': path.relative_to(args.root).as_posix(),
                         'sha256': hashlib.sha256(data).hexdigest(),
                         'entities': parse_entities(data.decode('utf-8'))}
    parent = output.parent
    if parent.is_symlink():
        parser.error(f'refusing symlinked parent directory: {parent}')
    parent.mkdir(parents=True, exist_ok=True)
    with output.open('x') as stream:
        stream.write(json.dumps(records, indent=2) + '\n')
    print(f'Indexed {len(records)} maps into {output}')


if __name__ == '__main__':
    main()
