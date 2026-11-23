"""Fuse the split mod/ sources into the few release files the 64-slot loader allows.

The T6Requiem 2.3 loader gives every file under `scripts/zm/` one of 64 slots
shared with DLC5 and the map, whatever the file exports
(research/script-cap-fusion.md). The sources stay one file per concern; this
module rewrites them into the release files declared in `mod/bundles.json`:

- `#include scripts\\zm\\_savequit_*;` lines are dropped and every reference
  they served is made explicit, resolved the way the source resolves it (the
  module's own functions first, then its direct includes);
- a reference into the same release file becomes a local call `f(` or a local
  pointer `::f`; a reference into another one becomes
  `scripts\\zm\\<release>::f`;
- a function name defined by two modules of one release file, called as a
  builtin by another module of that file, or equal to a global engine builtin
  (a bare call to it links to the builtin on the port), is renamed
  `<module>_<name>` together with all of its references (GSC names are unique
  and case-insensitive per file); `main` and `init` are never renamed;
- each definition is preceded by `// sq-origin: <module>::<name>`.

`verify()` then re-reads the release files on their own (markers, local
definitions, qualified targets) and requires, for every source function, the
same token stream with every reference pointing at the same original function.
It does not trust the rename table that produced the files.
"""
from dataclasses import dataclass, field
import json
from pathlib import Path
import re

ORIGIN = '// sq-origin: '
OWN = re.compile(r'^scripts\\zm\\(_savequit_\w+|main)::(\w+)$', re.I)
RELEASE = re.compile(r'^scripts\\zm\\(\w+)::(\w+)$', re.I)
INCLUDE = re.compile(r'^\s*#include\s+scripts\\zm\\(\w+)\s*;\s*$', re.I)
KEYWORDS = {
    'if', 'else', 'for', 'while', 'do', 'switch', 'case', 'default', 'return',
    'break', 'continue', 'wait', 'waittill', 'waittillmatch', 'waittillframeend',
    'thread', 'childthread', 'endon', 'notify', 'assert', 'breakpoint', 'in',
    'undefined', 'foreach', 'isdefined',
}
# Exports the loader calls by name (`main yes, init yes`).
ENTRY_POINTS = {'main', 'init'}

TOKEN = re.compile(r'''
    (?P<space>\s+)
  | (?P<comment>//[^\n]*|/\*.*?\*/)
  | (?P<directive>^[ \t]*\#[^\n]*)
  | (?P<string>"(?:\\.|[^"\\])*")
  | (?P<qualified>[A-Za-z_]\w*(?:\\[A-Za-z_]\w*)+::[A-Za-z_]\w*)
  | (?P<relative>::[A-Za-z_]\w*)
  | (?P<name>[A-Za-z_]\w*)
  | (?P<number>\d+(?:\.\d*)?|\.\d+)
  | (?P<operator>.)
''', re.S | re.X | re.M)


class BundleError(Exception):
    pass


BUILTIN_TABLES = (Path(__file__).resolve().parents[2] / 'research' / 'evidence'
                  / 'guest-server-builtins.tsv',)


def engine_builtins(methods=True):
    """Builtin names of the Android guest server VM (lowercase).

    methods=False keeps the global tables only (`functions`, `common_functions`,
    ...), the ones a bare `name(...)` call can reach.
    """
    names = set()
    for table in BUILTIN_TABLES:
        for line in table.read_text().splitlines()[1:]:
            columns = line.split('\t')
            if len(columns) >= 3 and (methods or not columns[0].startswith('methods')):
                names.add(columns[2].lower())
    return names


@dataclass
class Tok:
    kind: str
    text: str


def tokenize(source, path='<source>'):
    if re.search(r'(?m)^\s*/#|#/\s*$', source):
        raise BundleError(f'{path}: developer blocks /# #/ are not supported by the bundler')
    out, pos = [], 0
    for match in TOKEN.finditer(source):
        if match.start() != pos:
            raise BundleError(f'{path}: tokenizer gap at offset {pos}')
        out.append(Tok(match.lastgroup, match.group()))
        pos = match.end()
    if pos != len(source):
        raise BundleError(f'{path}: tokenizer stopped at offset {pos}')
    return out


def significant(tokens):
    return [i for i, t in enumerate(tokens) if t.kind not in ('space', 'comment', 'directive')]


@dataclass
class Function:
    name: str      # spelling of the definition
    start: int     # token index of the name
    end: int       # token index of the closing brace


@dataclass
class Module:
    file: str
    source: str
    tokens: list
    functions: dict = field(default_factory=dict)   # lowercase name -> Function
    includes: list = field(default_factory=list)    # module files, in order

    @property
    def short(self):
        return self.file[:-4].replace('_savequit_', '', 1) if self.file.startswith('_savequit_') \
            else self.file[:-4]


def parse_module(file, source):
    tokens = tokenize(source, file)
    module = Module(file, source, tokens)
    for t in tokens:
        if t.kind == 'directive':
            m = INCLUDE.match(t.text)
            if not m:
                raise BundleError(f'{file}: unsupported directive {t.text.strip()!r}')
            module.includes.append(m.group(1) + '.gsc')
    sig = significant(tokens)
    depth, current = 0, None
    for j, i in enumerate(sig):
        t = tokens[i]
        if t.text == '{':
            depth += 1
        elif t.text == '}':
            depth -= 1
            if depth < 0:
                raise BundleError(f'{file}: unbalanced braces')
            if depth == 0 and current is not None:
                current.end = i
                current = None
        elif depth == 0 and t.kind == 'name' and j + 1 < len(sig) and tokens[sig[j + 1]].text == '(':
            key = t.text.lower()
            if key in module.functions:
                raise BundleError(f'{file}: {t.text} defined twice')
            current = Function(t.text, i, -1)
            module.functions[key] = current
    if depth != 0 or current is not None:
        raise BundleError(f'{file}: unbalanced braces')
    return module


def load_plan(source_dir):
    source_dir = Path(source_dir)
    data = json.loads((source_dir / 'bundles.json').read_text())
    plan = data['bundles']
    listed = [f for files in plan.values() for f in files]
    present = sorted(p.name for p in source_dir.glob('*.gsc'))
    duplicates = sorted({f for f in listed if listed.count(f) > 1})
    if duplicates:
        raise BundleError('bundles.json lists a module twice: ' + ', '.join(duplicates))
    missing = sorted(set(present) - set(listed))
    if missing:
        raise BundleError('mod/ module(s) not assigned to a release file in bundles.json: '
                          + ', '.join(missing))
    absent = sorted(set(listed) - set(present))
    if absent:
        raise BundleError('bundles.json names missing source(s): ' + ', '.join(absent))
    clash = sorted(set(plan) & set(present))
    if clash:
        raise BundleError('a release file reuses a source name: ' + ', '.join(clash))
    for name in plan:
        if not re.fullmatch(r'[a-z0-9_]+\.gsc', name):
            raise BundleError(f'bad release file name {name!r}')
    return plan


class Fusion:
    """Resolution and renaming over one source tree and one plan."""

    def __init__(self, source_dir, plan=None, engine_names=None, engine_globals=None):
        self.source_dir = Path(source_dir)
        self.engine_names = engine_builtins() if engine_names is None else set(engine_names)
        # Global builtins (not methods). Device-measured on T6Requiem 2.4
        # (artifacts/device-2026-11-23, research/fusion-builtin-shadowing.md): a
        # bare call to a name that is also a global builtin links to the
        # builtin even when the calling file defines that name, so the fused
        # `line(m, pos)` ran GScr_line and the choice rows came out empty.
        if engine_globals is None:
            engine_globals = engine_builtins(methods=False) if engine_names is None else ()
        self.engine_globals = set(engine_globals)
        self.plan = plan if plan is not None else load_plan(self.source_dir)
        self.modules = {}
        self.bundle_of = {}
        for bundle, files in self.plan.items():
            for file in files:
                self.modules[file] = parse_module(file, (self.source_dir / file).read_text())
                self.bundle_of[file] = bundle
        for module in self.modules.values():
            for inc in module.includes:
                if inc not in self.modules:
                    raise BundleError(f'{module.file}: #include of unknown module {inc}')
        self.rename = {}
        self._rename_all()

    # --- source resolution -------------------------------------------------
    def resolve(self, file, name):
        """(module, lowercase name) a bare reference in `file` designates, or None."""
        key = name.lower()
        module = self.modules[file]
        if key in module.functions:
            # The file's own function wins (engine link order, see references()).
            return (file, key)
        owners = [inc for inc in module.includes if key in self.modules[inc].functions]
        if len(owners) > 1:
            raise BundleError(f'{file}: {name} is ambiguous between {owners}')
        if owners:
            return (owners[0], key)
        return None

    def qualified_target(self, file, text):
        m = OWN.match(text)
        if not m:
            return None
        target = m.group(1) + '.gsc'
        target = next((f for f in self.modules if f.lower() == target.lower()), None)
        if target is None:
            raise BundleError(f'{file}: {text} names a script that is not in mod/')
        key = m.group(2).lower()
        if key not in self.modules[target].functions:
            raise BundleError(f'{file}: {text} is not defined in {target}')
        return (target, key)

    def references(self, file):
        """Yield (token index, kind, target) for every reference of `file`.

        kind: 'def', 'call', 'pointer', 'builtin' (unresolved bare call).
        """
        module = self.modules[file]
        tokens = module.tokens
        sig = significant(tokens)
        starts = {f.start for f in module.functions.values()}
        for j, i in enumerate(sig):
            t = tokens[i]
            nxt = tokens[sig[j + 1]].text if j + 1 < len(sig) else ''
            prev = tokens[sig[j - 1]].text if j else ''
            if i in starts:
                yield i, 'def', (file, t.text.lower())
            elif t.kind == 'qualified':
                target = self.qualified_target(file, t.text)
                if target:
                    yield i, 'call' if nxt == '(' else 'pointer', target
            elif t.kind == 'relative':
                target = self.resolve(file, t.text[2:])
                if target is None:
                    raise BundleError(f'{file}: {t.text} does not resolve')
                yield i, 'pointer', target
            elif t.kind == 'name' and nxt == '(' and prev != '.' and t.text.lower() not in KEYWORDS:
                # Includes are not transitive: `_savequit_hud.gsc` reaches
                # store::destroy only through index, and its `elem destroy()` is
                # the hudelem method (the panel is torn down on the device).
                # So an unresolved name stays the engine's, transitive or not.
                target = self.resolve(file, t.text)
                if target is None:
                    yield i, 'builtin', t.text.lower()
                else:
                    # T6 bytecode calls every bare name the same way
                    # (`OP_ScriptFunctionCall "" name`, gsc-tool 1.6.2 disasm) and
                    # the engine links a file's own function before a builtin
                    # (`_savequit_store.gsc` defines and calls destroy()). A name
                    # reached through an include that is also a builtin has no
                    # established winner: refuse to guess.
                    if target[0] != file and t.text.lower() in self.engine_names:
                        raise BundleError(f'{file}: {t.text} is both a function of {target[0]} '
                                          'and an engine builtin; the include-vs-builtin '
                                          'link order is not established')
                    yield i, 'call', target

    # --- renaming ------------------------------------------------------------
    def _rename_all(self):
        for bundle, files in self.plan.items():
            owners = {}
            for file in files:
                for key in self.modules[file].functions:
                    owners.setdefault(key, []).append(file)
            builtins = set()
            for file in files:
                for _, kind, target in self.references(file):
                    if kind == 'builtin':
                        builtins.add(target)
            taken = set(owners)
            for key, files_defining in sorted(owners.items()):
                if len(files_defining) == 1 and key not in builtins and key not in self.engine_globals:
                    continue
                if key in ENTRY_POINTS:
                    raise BundleError(f'{bundle}: entry point {key} would need a rename '
                                      f'({files_defining})')
                for file in files_defining:
                    new = f'{self.modules[file].short}_{self.modules[file].functions[key].name}'
                    if new.lower() in taken or new.lower() in builtins or new.lower() in self.engine_names:
                        raise BundleError(f'{bundle}: rename of {file}::{key} to {new} collides')
                    taken.add(new.lower())
                    self.rename[(file, key)] = new

    def final_name(self, target):
        file, key = target
        return self.rename.get(target, self.modules[file].functions[key].name)

    # --- emission ------------------------------------------------------------
    def emit(self, bundle):
        parts = [f'// T6 Save & Quit release file {bundle}: GENERATED by tools/gsc_bundle.py\n'
                 f'// from mod/ (see mod/bundles.json, research/script-cap-fusion.md). Do not edit.\n']
        for file in self.plan[bundle]:
            module = self.modules[file]
            out = [t.text for t in module.tokens]
            for i, t in enumerate(module.tokens):
                if t.kind == 'directive':
                    out[i] = ''
            for i, kind, target in self.references(file):
                if kind == 'builtin':
                    continue
                name = self.final_name(target)
                if kind == 'def':
                    out[i] = f'{ORIGIN}{file}::{module.functions[target[1]].name}\n{name}'
                    continue
                if self.bundle_of[target[0]] == bundle:
                    out[i] = name if kind == 'call' else '::' + name
                else:
                    out[i] = f'scripts\\zm\\{self.bundle_of[target[0]][:-4]}::{name}'
            parts.append(f'\n// ---- module {file} ----\n' + ''.join(out))
        return ''.join(parts)

    def emit_all(self):
        return {bundle: self.emit(bundle) for bundle in self.plan}

    def symbol_map(self):
        """Lines `module::name -> release::name_after`, sorted."""
        lines = []
        for file, module in self.modules.items():
            for key, fn in module.functions.items():
                after = self.final_name((file, key))
                lines.append(f'{file}::{fn.name} -> {self.bundle_of[file]}::{after}'
                             + ('  (renamed)' if (file, key) in self.rename else ''))
        return sorted(lines, key=str.lower)


def source_symbols(source_dir, plan):
    """`module::name` of every function of the sources (lowercase), from the sources."""
    out = set()
    for files in plan.values():
        for file in files:
            module = parse_module(file, (Path(source_dir) / file).read_text())
            out |= {f'{file}::{key}' for key in module.functions}
    return out


def release_symbols(files):
    """Origin of every function of the release files, read from the files alone.

    `files` maps a release file name to its text. Returns {origin: (release,
    name)}; raises when a definition has no marker or a marker no definition.
    """
    out = {}
    for bundle, text in files.items():
        module = parse_module(bundle, text)
        lines = text.split('\n')
        markers = {}
        for number, line in enumerate(lines):
            if line.lstrip().startswith(ORIGIN):
                markers[number + 1] = line[len(ORIGIN):].strip()
        line_of = {}
        offset = 0
        for t in module.tokens:
            line_of[id(t)] = text.count('\n', 0, offset)
            offset += len(t.text)
        used = set()
        for key, fn in module.functions.items():
            line = line_of[id(module.tokens[fn.start])]
            origin = markers.get(line)
            if origin is None:
                raise BundleError(f'{bundle}: {fn.name} has no sq-origin marker')
            used.add(line)
            low = origin.lower()
            if low in out:
                raise BundleError(f'{bundle}: origin {origin} appears twice')
            out[low] = (bundle, key)
        if set(markers) - used:
            raise BundleError(f'{bundle}: sq-origin marker without a definition')
    return out


def _canonical_source(fusion, file, key):
    module = fusion.modules[file]
    fn = module.functions[key]
    refs = {i: (kind, target) for i, kind, target in fusion.references(file)}
    out = []
    for i in range(fn.start, fn.end + 1):
        t = module.tokens[i]
        if t.kind in ('space', 'comment', 'directive'):
            continue
        if i in refs and refs[i][0] != 'builtin':
            kind, target = refs[i]
            out.append(f'@{target[0]}::{target[1]}'.lower())
        else:
            out.append(t.text.lower() if t.kind == 'name' else t.text)
    return out


def _canonical_release(modules, origins_by_bundle, bundle, key):
    module = modules[bundle]
    fn = module.functions[key]
    local = origins_by_bundle[bundle]
    tokens = module.tokens
    sig = significant(tokens)
    position = {i: j for j, i in enumerate(sig)}
    out = []
    for i in range(fn.start, fn.end + 1):
        t = tokens[i]
        if t.kind in ('space', 'comment', 'directive'):
            continue
        j = position[i]
        nxt = tokens[sig[j + 1]].text if j + 1 < len(sig) else ''
        prev = tokens[sig[j - 1]].text if j else ''
        if i == fn.start:
            out.append('@' + local[t.text.lower()])
        elif t.kind == 'qualified' and RELEASE.match(t.text) and \
                RELEASE.match(t.text).group(1).lower() + '.gsc' in modules:
            m = RELEASE.match(t.text)
            other = m.group(1).lower() + '.gsc'
            name = m.group(2).lower()
            if name not in origins_by_bundle[other]:
                raise BundleError(f'{bundle}: {t.text} is not defined in {other}')
            out.append('@' + origins_by_bundle[other][name])
        elif t.kind == 'relative':
            name = t.text[2:].lower()
            if name not in local:
                raise BundleError(f'{bundle}: {t.text} is not defined in {bundle}')
            out.append('@' + local[name])
        elif t.kind == 'name' and nxt == '(' and prev != '.' and t.text.lower() not in KEYWORDS \
                and t.text.lower() in local:
            out.append('@' + local[t.text.lower()])
        else:
            out.append(t.text.lower() if t.kind == 'name' else t.text)
    return out


def verify(source_dir, files, plan=None):
    """Check release `files` ({name: text}) against the sources. Returns a report dict."""
    fusion = Fusion(source_dir, plan)
    if set(files) != set(fusion.plan):
        raise BundleError(f'release files {sorted(files)} != plan {sorted(fusion.plan)}')
    before = source_symbols(source_dir, fusion.plan)
    origins = release_symbols(files)
    after = set(origins)
    if before != after:
        raise BundleError('symbol sets differ: lost ' + ', '.join(sorted(before - after)) +
                          '; extra ' + ', '.join(sorted(after - before)))
    modules = {bundle: parse_module(bundle, text) for bundle, text in files.items()}
    by_bundle = {bundle: {} for bundle in files}
    for origin, (bundle, key) in origins.items():
        by_bundle[bundle][key] = origin
    for bundle, module in modules.items():
        for directive in (t for t in module.tokens if t.kind == 'directive'):
            raise BundleError(f'{bundle}: directive left in a release file: {directive.text!r}')
        for t in module.tokens:
            if t.kind == 'qualified' and OWN.match(t.text):
                raise BundleError(f'{bundle}: reference to a source module {t.text}')
    mismatches = []
    for origin, (bundle, key) in sorted(origins.items()):
        file, _, name = origin.partition('::')
        file = next(f for f in fusion.modules if f.lower() == file)
        expected = _canonical_source(fusion, file, name)
        actual = _canonical_release(modules, by_bundle, bundle, key)
        if expected != actual:
            mismatches.append(origin)
    if mismatches:
        raise BundleError('function bodies differ after fusion: ' + ', '.join(mismatches[:20]))
    return {'functions': len(before), 'files': len(files),
            'renamed': len(fusion.rename), 'modules': len(fusion.modules)}
