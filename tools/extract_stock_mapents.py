#!/usr/bin/env python3
"""Read three owned PC fastfiles with OAT and journal mapents-only extraction."""
import argparse
import json
from pathlib import Path
import subprocess

from gsc_sources import executable, guarded_output


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--unlinker', required=True)
    parser.add_argument('--zone-dir', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    unlinker = executable(args.unlinker)
    output = guarded_output(args.output)
    logs = output / 'logs'
    names = ('zm_transit', 'zm_prison', 'zm_tomb')
    # Check every target before touching any of them, including dangling links.
    for name in names:
        for target in (logs / f'mapents-{name}.extract.txt', output / 'mapents' / name):
            if target.exists() or target.is_symlink():
                parser.error(f'target must be absent: {target}')
    logs.mkdir(parents=True, exist_ok=True)
    for name in names:
        (output / 'mapents' / name).mkdir(parents=True, exist_ok=False)
    for name in names:
        command = [str(unlinker), '--no-color', '--include-assets', 'mapents',
                   '--output-folder', str(output / 'mapents' / name),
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
