#!/usr/bin/env python3
"""Read three owned PC fastfiles with OAT and journal mapents-only extraction."""
import argparse
import json
from pathlib import Path
import subprocess

from gsc_sources import executable, guarded_output


def guard_intermediate(path, parser, label):
    """Refuse a directory that would redirect writes out of the output root.

    Guarding the root is not enough: an existing symlink at logs/ or mapents/
    makes every later write land wherever the link points, including a
    protected game or prefix path. Canonicalise each intermediate through the
    shared guard and reject symlinked ones outright.
    """
    if path.is_symlink():
        parser.error(f'refusing symlinked {label} directory: {path}')
    try:
        return guarded_output(path)
    except ValueError as error:
        parser.error(f'refusing {label} directory {path}: {error}')


def require_inside(path, root, parser):
    if not path.resolve().is_relative_to(root):
        parser.error(f'refusing directory outside the output root: {path}')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--unlinker', required=True)
    parser.add_argument('--zone-dir', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    unlinker = executable(args.unlinker)
    output = guarded_output(args.output)
    logs = guard_intermediate(output / 'logs', parser, 'logs')
    mapents = guard_intermediate(output / 'mapents', parser, 'mapents')
    names = ('zm_transit', 'zm_prison', 'zm_tomb')
    # Check every target before touching any of them, including dangling links.
    for name in names:
        for target in (logs / f'mapents-{name}.extract.txt', mapents / name):
            if target.exists() or target.is_symlink():
                parser.error(f'target must be absent: {target}')
    logs.mkdir(parents=True, exist_ok=True)
    mapents.mkdir(parents=True, exist_ok=True)
    root = output.resolve()
    require_inside(logs, root, parser)
    require_inside(mapents, root, parser)
    for name in names:
        (mapents / name).mkdir(parents=True, exist_ok=False)
        require_inside(mapents / name, root, parser)
    for name in names:
        command = [str(unlinker), '--no-color', '--include-assets', 'mapents',
                   '--output-folder', str(mapents / name),
                   str((args.zone_dir / (name + '.ff')).resolve())]
        with (logs / f'mapents-{name}.extract.txt').open('x') as stream:
            stream.write('argv: ' + json.dumps(command) + '\n')
            stream.flush()
            result = subprocess.run(command, stdout=stream, stderr=subprocess.STDOUT,
                                    timeout=180, check=False)
            stream.write(f'\nexit_code: {result.returncode}\n')
        if result.returncode:
            raise SystemExit(result.returncode)
        print(f'{name}: extracted mapents; log in {logs}')


if __name__ == '__main__':
    main()
