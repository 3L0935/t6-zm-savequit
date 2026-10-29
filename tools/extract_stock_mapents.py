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
    parser.add_argument('--output', type=Path, default=Path('artifacts/stock-maps'))
    args = parser.parse_args()
    unlinker = executable(args.unlinker)
    output = guarded_output(args.output)
    logs = output / 'logs'
    logs.mkdir(parents=True, exist_ok=True)
    for name in ('zm_transit', 'zm_prison', 'zm_tomb'):
        command = [str(unlinker), '--no-color', '--include-assets', 'mapents',
                   '--output-folder', str(output / 'mapents' / name),
                   str((args.zone_dir / (name + '.ff')).resolve())]
        with (logs / f'mapents-{name}.extract.txt').open('w') as stream:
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
