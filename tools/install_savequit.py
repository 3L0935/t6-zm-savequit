#!/usr/bin/env python3
"""Install loose compiled scripts, without occupying the game's mod slot."""
import argparse
import base64
import hashlib
import json
import os
from pathlib import Path
import re
import sys
import tempfile
import zipfile

MAGIC = bytes.fromhex('804753430d0a0006')
STATE = '.savequit-install'


# Runtime readiness marker; savequit_contract is the single source when the
# repository is present, these values keep a standalone ZIP equivalent.
READY_KEY = 'sq_ready'
READY_VALUE = '1'


def keys():
    bundled = Path(__file__).with_name('savequit-keys.json')
    if bundled.exists():
        return json.loads(bundled.read_text())
    sys.path.insert(0, str(Path(__file__).resolve().parent / 'lib'))
    from savequit_contract import declarations as pool
    return pool()


def declarations():
    """Name -> declared value for the managed config block."""
    try:
        sys.path.insert(0, str(Path(__file__).resolve().parent / 'lib'))
        from savequit_contract import install_declarations
        return install_declarations()
    except ImportError:
        block = {name: '' for name in keys()}
        block[READY_KEY] = READY_VALUE
        block["sq_intent"] = ""
        return block


def payload(path):
    with zipfile.ZipFile(path) as archive:
        result = {}
        for name in archive.namelist():
            if not name.startswith('scripts/zm/') or not name.endswith('.gsc'):
                continue
            if any(p in ('', '.', '..') for p in name.split('/')) or '\\' in name:
                raise ValueError('unsafe script path: ' + name)
            data = archive.read(name)
            if not data.startswith(MAGIC):
                raise ValueError('not compiled T6 PC bytecode: ' + name)
            if name in result:
                raise ValueError('duplicate script: ' + name)
            result[name] = data
        if not result:
            raise ValueError('no compiled scripts in package')
        return result


def digest(data):
    return hashlib.sha256(data).hexdigest()


def declaration(line):
    match = re.match(rb'^\s*seta\s+([A-Za-z0-9_]+)\s+"[^"\r\n]*"\s*(?://[^\r\n]*)?(?:\r?\n)?$', line)
    return match[1].decode() if match else None


def present(data):
    return {declaration(line) for line in data.splitlines(keepends=True)}


def safe(root, relative):
    path = root / relative
    # Refuse symlinks, even when they point inside the root: never alter a link target.
    if Path(relative).is_absolute() or '..' in Path(relative).parts:
        raise ValueError('unsafe destination')
    for part in [path, *path.parents]:
        if part == root.parent:
            break
        if part.is_symlink():
            raise ValueError('symlink destination: ' + str(part))
    return path


def validate_config_destination(root, config, scripts):
    """Keep config writes separate from scripts and all recovery state."""
    cfg = safe(root, config)
    state = safe(root, STATE)
    for reserved in [state, safe(root, STATE + "/manifest.json"),
                     *(safe(root, name) for name in scripts)]:
        if (cfg == reserved or cfg in reserved.parents or reserved in cfg.parents
                or (cfg.exists() and reserved.exists() and cfg.samefile(reserved))):
            raise ValueError('config collides with script or installer state: ' + config)


def write_atomic(path, data):
    """Replace a destination without touching an inode shared with another path.

    A hardlink at the destination means the shared inode may belong to a file
    outside our root: truncating it in place would rewrite that third file. A
    temporary sibling renamed over the destination leaves any other link
    untouched, and still gives the same rollback guarantees.
    """
    handle, temporary = tempfile.mkstemp(dir=str(path.parent), prefix='.savequit-')
    try:
        with os.fdopen(handle, 'wb') as stream:
            stream.write(data)
        os.replace(temporary, path)
    except BaseException:
        Path(temporary).unlink(missing_ok=True)
        raise


def apply(root, changes, state):
    """Snapshot every affected file before writing; retain snapshots after uninstall."""
    folder = safe(root, STATE)
    folder.mkdir(parents=True, exist_ok=True)
    import tempfile
    backup = Path(tempfile.mkdtemp(prefix='backup-', dir=folder))
    originals = {}
    tracked = set(changes)
    if state is not None and 'baseline' not in state:
        tracked.update(state['scripts'])
        tracked.add(state['config'])
    for relative in [*sorted(tracked), STATE + '/manifest.json']:
        path = safe(root, relative)
        originals[relative] = path.read_bytes() if path.exists() else None
    (backup / 'files.json').write_text(json.dumps({
        name: None if data is None else base64.b64encode(data).decode()
        for name, data in originals.items()}, indent=2) + '\n')
    changes = dict(changes)
    if state is not None:
        state.setdefault('baseline', backup.name + '/files.json')
        state = (json.dumps(state, indent=2, sort_keys=True) + '\n').encode()
    changes[STATE + '/manifest.json'] = state
    try:
        for relative, data in changes.items():
            path = safe(root, relative)
            path.parent.mkdir(parents=True, exist_ok=True)
            if data is None:
                path.unlink(missing_ok=True)
            else:
                write_atomic(path, data)
    except OSError:
        for relative, data in originals.items():
            path = safe(root, relative)
            if data is None:
                path.unlink(missing_ok=True)
            else:
                write_atomic(path, data)
        raise
    print('backup: ' + str(backup))


def validate_root(root, target, allow_blank):
    if allow_blank:
        return
    markers = ('players', 'raw') if target == 'pc' else ('zone', 'sound')
    if not root.is_dir() or not all(safe(root, name).is_dir() for name in markers):
        raise ValueError('unrecognized ' + target + ' root; expected directories: '
                         + ', '.join(markers) + '; blank tests require --allow-blank-root')


def validate_record(root, record, target, config, scripts=None):
    """Cross-check ownership and recovery bytes against the first snapshot."""
    try:
        if not isinstance(record, dict):
            raise ValueError('expected object')
        if set(record) != {'version', 'target', 'config', 'config_existed',
                           'added_keys', 'initial_keys', 'scripts', 'baseline'}:
            raise ValueError('unexpected fields')
        if type(record['version']) is not int or record['version'] != 2:
            raise ValueError('unsupported version; recover legacy installation manually')
        if record['target'] != target or record['config'] != config:
            raise ValueError('target/config mismatch')
        if type(record['config_existed']) is not bool:
            raise ValueError('invalid config_existed')
        validate_config_destination(root, config, record['scripts'])
        baseline = record['baseline']
        if not isinstance(baseline, str) or not re.fullmatch(
                r'backup-[A-Za-z0-9_-]+/files.json', baseline):
            raise ValueError('invalid baseline path')
        snapshot = json.loads(safe(root, STATE + '/' + baseline).read_text())
        def original(name):
            value = snapshot[name]
            return None if value is None else base64.b64decode(value, validate=True)
        initial_config = original(config)
        if record['config_existed'] != (initial_config is not None):
            raise ValueError('config origin mismatch')
        initial_keys = sorted(set(declarations()) & present(initial_config or b''))
        if record['initial_keys'] != initial_keys:
            raise ValueError('initial key ownership mismatch')
        if record['added_keys'] != sorted(set(declarations()) - set(initial_keys)):
            raise ValueError('added key ownership mismatch')
        if not isinstance(record['scripts'], dict) or not record['scripts']:
            raise ValueError('empty script set')
        if set(snapshot) != {config, STATE + '/manifest.json', *record['scripts']}:
            raise ValueError('baseline script set mismatch')
        if snapshot[STATE + '/manifest.json'] is not None:
            raise ValueError('baseline is not the first installation snapshot')
        if scripts is not None and set(scripts) != set(record['scripts']):
            raise ValueError('package script set mismatch')
        prefix = 'raw/scripts/zm/' if target == 'pc' else 'scripts/zm/'
        for relative, item in record['scripts'].items():
            safe(root, relative)
            if not relative.startswith(prefix) or not relative.endswith('.gsc'):
                raise ValueError('invalid script path')
            if set(item) != {'original', 'sha256'} or not re.fullmatch(
                    r'[0-9a-f]{64}', item['sha256']):
                raise ValueError('invalid script metadata')
            data = None if item['original'] is None else base64.b64decode(
                item['original'], validate=True)
            if data != original(relative):
                raise ValueError('script original differs from baseline')
            if scripts is not None and item['sha256'] != digest(scripts[relative]):
                raise ValueError('package script hash mismatch')
    except (KeyError, TypeError, AttributeError, OSError, ValueError) as error:
        raise ValueError('invalid installation manifest: ' + str(error)) from error


def operate(args):
    root = args.root.absolute()
    validate_root(root, args.target, args.allow_blank_root)
    config = args.config or ('players/plutonium_zm.cfg' if args.target == 'pc'
                             else 'players/config_zm.cfg')
    config = safe(root, config).relative_to(root).as_posix()
    validate_config_destination(root, config, [])
    scripts = {}
    if args.action != 'uninstall':
        destination = 'raw/' if args.target == 'pc' else ''
        scripts = {destination + name: data for name, data in payload(args.build).items()}
        validate_config_destination(root, config, scripts)
    cfg = safe(root, config)
    manifest = safe(root, STATE + '/manifest.json')
    record = json.loads(manifest.read_text()) if manifest.exists() else None
    if manifest.exists():
        validate_record(root, record, args.target, config)
    current = cfg.read_bytes() if cfg.exists() else b''
    if args.action == 'uninstall':
        if record is None:
            print('not installed; nothing to do')
            return 0
        changes = {}
        for relative, item in record['scripts'].items():
            path = safe(root, relative)
            if not path.exists() or digest(path.read_bytes()) != item['sha256']:
                raise ValueError('installed script changed or missing: ' + relative)
            changes[relative] = (None if item['original'] is None else
                                 base64.b64decode(item['original']))
        owned = set(record['added_keys'])
        cleaned = b''.join(line for line in current.splitlines(keepends=True)
                           if declaration(line) not in owned)
        changes[config] = None if not record['config_existed'] and not cleaned else cleaned
        apply(root, changes, None)
        print('uninstalled; pre-existing keys and player settings retained')
        return 0
    missing = sorted(set(declarations()) - present(current))
    if args.action == 'verify':
        if record is not None:
            validate_record(root, record, args.target, config, scripts)
        errors = ['missing archive declaration: ' + key for key in missing]
        for relative, data in scripts.items():
            path = safe(root, relative)
            if not path.exists() or path.read_bytes() != data:
                errors.append('script absent or differs: ' + relative)
        if record is None:
            errors.append('installation manifest missing')
        for error in errors:
            print(error, file=sys.stderr)
        if not errors:
            print('verified scripts, declarations and manifest')
        return int(bool(errors))
    if record and set(scripts) != set(record['scripts']):
        raise ValueError('script set changed; uninstall old package before installing')
    record = record or {
        'version': 2, 'target': args.target, 'config': config,
        'initial_keys': sorted(set(declarations()) & present(current)),
        'config_existed': cfg.exists(),
        'added_keys': sorted(set(declarations()) - present(current)), 'scripts': {}}
    changes = {}
    for relative, data in scripts.items():
        path = safe(root, relative)
        old = path.read_bytes() if path.exists() else None
        item = record['scripts'].get(relative)
        if item and (old is None or digest(old) != item['sha256']):
            raise ValueError('installed script changed: ' + relative)
        if not item:
            item = {'original': None if old is None else base64.b64encode(old).decode()}
            record['scripts'][relative] = item
        item['sha256'] = digest(data)
        if old != data:
            changes[relative] = data
    if missing:
        newline = b'\r\n' if b'\r\n' in current else b'\n'
        declared = declarations()
        # Prefixing preserves every original byte, including a final console command.
        changes[config] = b''.join(
            b'seta ' + key.encode() + b' "' + declared[key].encode() + b'"' + newline
            for key in missing) + current
    serialized = (json.dumps(record, indent=2, sort_keys=True) + '\n').encode()
    if changes or not manifest.exists() or manifest.read_bytes() != serialized:
        apply(root, changes, record)
    else:
        print('already installed; nothing to do')
    return 0


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('action', choices=['install', 'verify', 'uninstall', 'zip'])
    parser.add_argument('--target', choices=['pc', 'android'], default='android')
    parser.add_argument('--root', type=Path, help='PC storage/t6 or Android BO2 root')
    parser.add_argument('--allow-blank-root', action='store_true',
                        help='explicitly permit a blank filesystem test root')
    parser.add_argument('--config', help='relative config path override')
    parser.add_argument('--build', type=Path, default=Path(__file__).resolve().parent.parent / 'build/mod/mod.iwd')
    parser.add_argument('--output', type=Path)
    args = parser.parse_args()
    try:
        if args.action == 'zip':
            if not args.output:
                parser.error('zip requires --output')
            if (args.output.resolve() == args.build.resolve()
                    or (args.output.exists() and args.output.samefile(args.build))):
                raise ValueError('ZIP output aliases build input')
            if args.output.exists() or args.output.is_symlink():
                raise ValueError('ZIP output already exists: ' + str(args.output))
            scripts = payload(args.build)
            args.output.parent.mkdir(parents=True, exist_ok=True)
            with zipfile.ZipFile(args.output, 'x', zipfile.ZIP_DEFLATED) as archive:
                archive.write(__file__, 'tools/install_savequit.py')
                archive.writestr('tools/savequit-keys.json', json.dumps(keys()))
                # Keep the internal build container, never deploy it as a mod.
                import io
                stream = io.BytesIO()
                with zipfile.ZipFile(stream, 'w') as package:
                    for name, data in scripts.items():
                        package.writestr(name, data)
                archive.writestr('build/mod/mod.iwd', stream.getvalue())
                archive.writestr('INSTALL.txt', 'Extract outside BO2. Close game. Python 3 required.\n'
                    'python3 tools/install_savequit.py install --target android --root /path/to/BO2\n'
                    'Replace install with verify or uninstall for the other operations.\n'
                    'Do not copy mod.iwd into mods. Backups: BO2/.savequit-install/.\n')
            print(args.output)
            return 0
        if args.root is None:
            parser.error('--root is required')
        return operate(args)
    except (OSError, ValueError, zipfile.BadZipFile, KeyError) as error:
        print('error: ' + str(error), file=sys.stderr)
        return 1


if __name__ == '__main__':
    raise SystemExit(main())
