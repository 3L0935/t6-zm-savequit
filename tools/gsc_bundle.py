#!/usr/bin/env python3
"""Fuse mod/ into the release files of mod/bundles.json, and check the result.

    tools/gsc_bundle.py build   --source mod --output DIR   # write + verify
    tools/gsc_bundle.py verify  --source mod --release DIR  # re-check written files
    tools/gsc_bundle.py symbols --source mod                # functions before fusion
    tools/gsc_bundle.py symbols --release DIR               # functions after, from markers
    tools/gsc_bundle.py map     --source mod                # module::name -> release::name

`symbols` prints one lowercase `module::function` per line; the two forms must
be identical (`diff <(... --source mod) <(... --release DIR)` is empty).
See tools/lib/release_fusion.py for the rules and research/release-packaging.md.
"""
import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent / 'lib'))
from release_fusion import (BundleError, Fusion, load_plan, release_symbols,  # noqa: E402
                        source_symbols, verify)


def read_release(directory):
    directory = Path(directory)
    return {p.name: p.read_text() for p in sorted(directory.glob('*.gsc'))}


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split('\n\n')[0])
    parser.add_argument('command', choices=('build', 'verify', 'symbols', 'map'))
    parser.add_argument('--source', default='mod')
    parser.add_argument('--output')
    parser.add_argument('--release')
    args = parser.parse_args(argv)
    try:
        if args.command == 'build':
            if not args.output:
                parser.error('build needs --output')
            fusion = Fusion(args.source)
            files = fusion.emit_all()
            report = verify(args.source, files, fusion.plan)
            out = Path(args.output)
            out.mkdir(parents=True, exist_ok=True)
            for name, text in files.items():
                (out / name).write_text(text)
            print(f'fused {report["modules"]} modules, {report["functions"]} functions into '
                  f'{report["files"]} files ({report["renamed"]} renamed); verified')
        elif args.command == 'verify':
            if not args.release:
                parser.error('verify needs --release')
            report = verify(args.source, read_release(args.release))
            print(f'verified {report["files"]} files, {report["functions"]} functions')
        elif args.command == 'symbols':
            if args.release:
                names = release_symbols(read_release(args.release))
            else:
                names = source_symbols(args.source, load_plan(args.source))
            print('\n'.join(sorted(names)))
        else:
            print('\n'.join(Fusion(args.source).symbol_map()))
    except BundleError as error:
        print(f'error: {error}', file=sys.stderr)
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
