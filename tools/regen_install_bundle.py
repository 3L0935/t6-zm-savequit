#!/usr/bin/env python3
"""Regenerate the install-bundle fingerprints, manifests and drop-in ZIP.

`tools/build_mod.sh --compile-gsc` writes `mod.ff`, `mod.iwd`, `mod.json` and
`scripts/` but nothing else, while `docs/INSTALL-BUNDLE.md` promises three more
artifacts next to them and a table of nine fingerprints. This tool is the
missing step, and it never touches `mod/`:

- `build/mod/MANIFEST.sha256` — plain `sha256sum` format, the three containers
  first then the drop-in files (`players/t6sq_declare.cfg` and the six release
  scripts) in path order, all relative to `build/mod` (the drop-in paths are the
  ones that resolve from the game root; the containers are what
  `--ignore-missing` skips). 860 bytes.
- `build/mod/mod.iwd.entries.sha256` — one line per IWD entry,
  `sha256   name   size   0x<crc32>` (three spaces, CRC-32 as `zipinfo -lv`
  prints it, `0x`-prefixed), read from the archive itself; the size is the
  uncompressed one, the sha256 is of the extracted bytes and must equal the disk
  file. 680 bytes.
- `build/mod/t6-savequit-drop-in.zip` — the same bytes as `players/` and
  `scripts/` plus `MANIFEST.sha256` at its root, deflated, with fixed 1980-01-01 timestamps so
  that two runs on one tree produce the same archive.

    python3 tools/regen_install_bundle.py           # after a build
    python3 tools/regen_install_bundle.py --check   # doc vs disk, exit 1 on drift
"""
import argparse
import hashlib
import re
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / 'tools'))

import render_declare_cfg  # noqa: E402

BUILD = ROOT / 'build' / 'mod'
DOC = ROOT / 'docs' / 'INSTALL-BUNDLE.md'
CONTAINERS = ('mod.ff', 'mod.iwd', 'mod.json')
SCRIPTS = tuple(sorted(p.name for p in (BUILD / 'scripts' / 'zm').glob('sq_*.gsc')))
# The R3 declaration file (research/release-packaging.md §A.2): it lands in the
# game root's players/ folder, next to the player's own config.
DECLARE = render_declare_cfg.RELATIVE
ZIP_NAME = 't6-savequit-drop-in.zip'
MANIFEST = 'MANIFEST.sha256'
ENTRIES = 'mod.iwd.entries.sha256'
FIXED_TIME = (1980, 1, 1, 0, 0, 0)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def require(condition, message):
    if not condition:
        raise SystemExit('error: ' + message)


def script_paths():
    return ['scripts/zm/' + name for name in SCRIPTS]


def dropin_paths():
    """Every file that goes into the game root, in path order."""
    return sorted([DECLARE] + script_paths())


def manifest_lines():
    """Containers first, then the drop-in files, both already in path order."""
    lines = []
    for name in CONTAINERS:
        lines.append('%s  %s' % (digest((BUILD / name).read_bytes()), name))
    for path in dropin_paths():
        lines.append('%s  %s' % (digest((BUILD / path).read_bytes()), path))
    return lines


def write_manifest():
    lines = manifest_lines()
    target = BUILD / MANIFEST
    target.write_text(''.join(line + '\n' for line in lines))
    return target


def entries_lines():
    """Read the IWD once; every entry must match the file the build left on disk."""
    lines = []
    with zipfile.ZipFile(BUILD / 'mod.iwd') as archive:
        for info in archive.infolist():
            data = archive.read(info)
            on_disk = BUILD / info.filename
            require(on_disk.is_file(), 'IWD entry without a disk file: ' + info.filename)
            require(on_disk.read_bytes() == data,
                    'IWD entry differs from disk: ' + info.filename)
            lines.append('%s   %s   %d   0x%08x'
                         % (digest(data), info.filename, info.file_size, info.CRC))
    require(lines, 'mod.iwd is empty')
    return lines


def write_entries():
    lines = entries_lines()
    target = BUILD / ENTRIES
    target.write_text(''.join(line + '\n' for line in lines))
    return target


def write_zip():
    target = BUILD / ZIP_NAME
    members = [(MANIFEST, (BUILD / MANIFEST).read_bytes())]
    members += [(path, (BUILD / path).read_bytes()) for path in dropin_paths()]
    with zipfile.ZipFile(target, 'w', zipfile.ZIP_DEFLATED) as archive:
        for name, data in members:
            info = zipfile.ZipInfo(name, FIXED_TIME)
            info.compress_type = zipfile.ZIP_DEFLATED
            info.external_attr = 0o644 << 16
            archive.writestr(info, data)
    return target


def regenerate():
    for name in CONTAINERS:
        require((BUILD / name).is_file(), 'missing build output: ' + name)
    require((BUILD / DECLARE).is_file(), 'missing build output: ' + DECLARE)
    require((BUILD / DECLARE).read_bytes() == render_declare_cfg.render(),
            DECLARE + ' differs from the contract rendering; rebuild')
    manifest = write_manifest()
    entries = write_entries()
    package = write_zip()
    print('wrote %s (%d bytes, %d lines)' % (manifest.name, manifest.stat().st_size,
                                             len(manifest.read_text().splitlines())))
    print('wrote %s (%d bytes, %d lines)' % (entries.name, entries.stat().st_size,
                                             len(entries.read_text().splitlines())))
    print('wrote %s (%d bytes)' % (package.name, package.stat().st_size))


ROW = re.compile(r'^\|\s*`([^`]+)`\s*\|\s*(\d+)\s*\|\s*`([0-9a-f]{64})`\s*\|\s*$')
HEX = re.compile(r'`([0-9a-f]{64})`')


def cited_digest(text, bullet):
    """The 64-hex value of the bullet that starts at `bullet`, wherever it wraps."""
    lines = text.splitlines()
    for index, line in enumerate(lines):
        if line.startswith('- ') and bullet in line:
            block = [line]
            for following in lines[index + 1:]:
                if not following.strip() or following.startswith('- '):
                    break
                block.append(following)
            found = HEX.findall('\n'.join(block))
            return found[-1] if found else None
    return None


def check():
    """Every value the document states must reproduce from the artifacts on disk."""
    text = DOC.read_text()
    failures = []
    checks = 0

    def compare(label, stated, measured):
        nonlocal checks
        checks += 1
        if stated != measured:
            failures.append('%s: doc %r, disk %r' % (label, stated, measured))
            print('FAIL %s: doc %r, disk %r' % (label, stated, measured))
        else:
            print('ok   %s %s' % (label, measured))

    rows = []
    for line in text.splitlines():
        match = ROW.match(line)
        if match:
            rows.append(match.groups())
    expected = list(CONTAINERS) + dropin_paths()
    compare('table rows', len(rows), len(expected))
    seen = set()
    for path, size, sha in rows:
        target = BUILD / path
        if not target.is_file():
            failures.append('missing on disk: ' + path)
            print('FAIL missing on disk: ' + path)
            continue
        data = target.read_bytes()
        compare(path + ' bytes', int(size), len(data))
        compare(path + ' sha256', sha, digest(data))
        seen.add(path)
    compare('table covers the package', sorted(seen), sorted(expected))
    declare = BUILD / DECLARE
    compare(DECLARE + ' is the contract rendering', digest(render_declare_cfg.render()),
            digest(declare.read_bytes()) if declare.is_file() else None)

    lines = (BUILD / MANIFEST).read_text().splitlines()
    compare('manifest lines', len(lines), len(expected))
    compare('manifest paths', [line.split('  ', 1)[-1] for line in lines], expected)
    for line in lines:
        sha, path = line.split('  ', 1)
        checks += 1
        if len(sha) != 64 or not re.fullmatch(r'[0-9a-f]{64}', sha):
            failures.append('malformed manifest line: ' + line)
            print('FAIL malformed manifest line: ' + line)
            continue
        relative = path
        target = BUILD / relative
        if not target.is_file():
            failures.append('manifest path missing on disk: ' + path)
            print('FAIL manifest path missing on disk: ' + path)
            continue
        if digest(target.read_bytes()) != sha:
            failures.append('manifest digest mismatch: ' + path)
            print('FAIL manifest digest mismatch: ' + path)
        else:
            print('ok   manifest line %s' % path)

    for name, bullet in ((MANIFEST, '`build/mod/MANIFEST.sha256`'),
                         (ENTRIES, '`build/mod/mod.iwd.entries.sha256`')):
        compare(name + ' cited digest', cited_digest(text, bullet),
                digest((BUILD / name).read_bytes()))

    entries = (BUILD / ENTRIES).read_text().splitlines()
    with zipfile.ZipFile(BUILD / 'mod.iwd') as archive:
        compare('entries lines', len(entries), len(archive.infolist()))
        for line, info in zip(entries, archive.infolist()):
            checks += 1
            parts = line.split('   ')
            good = (len(parts) == 4 and parts[0] == digest(archive.read(info))
                    and parts[1] == info.filename and parts[2] == str(info.file_size)
                    and parts[3] == '0x%08x' % info.CRC)
            if good:
                print('ok   entries line %s' % info.filename)
            else:
                failures.append('entries line mismatch: ' + line)
                print('FAIL entries line mismatch: ' + line)

    package = BUILD / ZIP_NAME
    size = re.search(r'`build/mod/t6-savequit-drop-in\.zip`, (\d+) bytes,\s+`([0-9a-f]{64})`', text)
    compare('zip bytes', int(size.group(1)) if size else None, package.stat().st_size)
    compare('zip sha256', size.group(2) if size else None, digest(package.read_bytes()))
    with zipfile.ZipFile(package) as archive:
        names = archive.namelist()
        compare('zip members', names, [MANIFEST] + dropin_paths())
        for name in names:
            checks += 1
            if archive.read(name) != (BUILD / name).read_bytes():
                failures.append('zip member differs from disk: ' + name)
                print('FAIL zip member differs from disk: ' + name)
            else:
                print('ok   zip member %s' % name)

    print('%d checks, %d failure' % (checks, len(failures)))
    if failures:
        for failure in failures:
            print('  ' + failure, file=sys.stderr)
        return 1
    return 0


def main():
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--check', action='store_true',
                        help='compare docs/INSTALL-BUNDLE.md with build/mod, do not write')
    args = parser.parse_args()
    if args.check:
        return check()
    require(SCRIPTS, 'no built script in %s; run tools/build_mod.sh --compile-gsc first'
            % (BUILD / 'scripts' / 'zm'))
    regenerate()
    return 0


if __name__ == '__main__':
    sys.exit(main())
