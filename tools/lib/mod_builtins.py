"""Fail-closed call-surface model: every global function the mod calls exists.

This module holds the analysis; `tools/test_mod_builtins.py` holds the tests
and the command line. The incident that motivated it:

`mod/_savequit_entry.gsc` used to call `get_players()`. That is not a builtin: it
is a stock *script* helper (`maps/mp/_utility.gsc`, `players = getplayers()`).
The Android guest image has no `get_players` row, so on the phone the name is an
unresolved external and the entry never runs; PC hides the bug because it ships
that stock helper. The same class of mistake can hide in any module, so this
test generalises the check instead of patching one call site.

Rules, applied to every `mod/*.gsc` call site:

* bare global call  -> the name is defined in the same file or in one of its
                       `#include`d mod files, or it is a `functions` /
                       `common_functions` row of the Android guest table, or a
                       `pluto_functions` row of the guest extension dump, or it
                       is declared with a reason in
                       `tools/lib/mod_builtins_exceptions.tsv`;
* `path::name`      -> a mod module must define `name`; a stock module must be
                       declared in `tools/lib/mod_stock_refs.tsv` and, when the
                       extracted PC source tree is present, must define `name`
                       there (the port loads the same PC game data). A row
                       marked `map-patch` names a script that ships in each
                       map patch instead of `patch_zm`: it is verified against
                       every extracted map-patch tree that carries the file,
                       which must all define `name` and be byte-identical. A stock
                       reference that is not declared fails, and so does a
                       declared row no call uses;
* `::name`          -> a relative function pointer, with or without `(`: the
                       current file or its `#include` closure must define
                       `name`; a typo or a rename that leaves the pointer
                       behind fails here (the compiler accepts an unknown name
                       in a function pointer, so it is not a build error);
* `receiver name()` -> the method name must occur in a guest server method
                       table. Client method tables are not read: a method that
                       only the client resolver knows is reported as a failure,
                       which is the conservative direction for a server-side
                       script set.

The check is name existence. It does not prove argument counts, entity-class
ownership or runtime behaviour; a registered name can still fail in game.

Tables: research/evidence/guest-server-builtins.tsv and
research/evidence/guest-pluto-builtins.json (Android guest; the second holds
the extension resolver rows, e.g. `cmdexec`), and
research/evidence/pc-builtins.tsv (Plutonium PC, used for diagnostics).
No dependency outside the Python standard library.
"""
from dataclasses import dataclass, field
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parent.parent.parent
MOD = ROOT / 'mod'
EVIDENCE = ROOT / 'research' / 'evidence'
GUEST_TABLE = EVIDENCE / 'guest-server-builtins.tsv'
GUEST_EXTENSIONS = EVIDENCE / 'guest-pluto-builtins.json'
PC_TABLE = EVIDENCE / 'pc-builtins.tsv'
EXCEPTIONS = ROOT / 'tools' / 'lib' / 'mod_builtins_exceptions.tsv'
STOCK_REFS = ROOT / 'tools' / 'lib' / 'mod_stock_refs.tsv'
DEFAULT_STOCK = ROOT / 'artifacts' / 'pc-round-source-recovered' / 'source'
# Extracted per-map patch zones (`<map>_patch/`): scripts the stock loads from
# the map's own patch, not from patch_zm (e.g. _zm_weap_claymore).
DEFAULT_MAP_PATCHES = (ROOT / 'artifacts' / 'map-compatibility' / 'source',
                       ROOT / 'artifacts' / 'deployed-replay-transit' / 'source')
STOCK_TREES = ('patch_zm', 'map-patch')

GLOBAL_TABLES = {'functions', 'common_functions'}
# A name absent from the guest cannot be justified: an exception row may only
# document a VM intrinsic or opcode that the bytecode emits without a name
# lookup. A `plutonium` row used to be accepted and would have allowed exactly
# the incident (a PC-only name silently killing the file on the port).
EXCEPTION_KINDS = {'language', 'opcode'}

# Statement keywords may be followed by `(` without being calls.
STATEMENT_KEYWORDS = {
    'if', 'else', 'for', 'while', 'do', 'switch', 'case', 'default', 'return',
    'break', 'continue', 'wait', 'waittill', 'waittillmatch', 'thread',
    'childthread', 'endon', 'notify', 'assert', 'breakpoint', 'in', 'undefined',
}
CONDITION_KEYWORDS = {'if', 'while', 'for', 'switch'}

TOKEN = re.compile(r'''
    (?P<space>\s+)
  | (?P<comment>//[^\n]*|/\*.*?\*/)
  | (?P<string>"(?:\\.|[^"\\])*"|\#"(?:\\.|[^"\\])*")
  | (?P<qualified>[A-Za-z_]\w*(?:\\[A-Za-z_]\w*)+::[A-Za-z_]\w*)
  | (?P<relative>::[A-Za-z_]\w*)
  | (?P<name>[A-Za-z_]\w*)
  | (?P<operator>::|[^\s])
''', re.S | re.X)


@dataclass(frozen=True)
class Token:
    kind: str
    value: str
    offset: int


@dataclass(frozen=True)
class Call:
    path: str
    line: int
    kind: str   # "global", "qualified", "relative", "method"
    name: str


@dataclass
class Report:
    """Outcome of one analysis. `failures` is the verdict."""

    failures: list = field(default_factory=list)
    notes: list = field(default_factory=list)
    resolved: dict = field(default_factory=dict)
    used_exceptions: set = field(default_factory=set)
    exceptions: dict = field(default_factory=dict)
    used_stock_refs: set = field(default_factory=set)
    stock_refs: dict = field(default_factory=dict)
    calls: int = 0
    stock_verified: bool = False

    @property
    def ok(self):
        return not self.failures

    def stale_exceptions(self):
        return sorted(set(self.exceptions) - self.used_exceptions)

    def stale_stock_refs(self):
        return sorted(set(self.stock_refs) - self.used_stock_refs)


def strip_directives(source):
    """Blank preprocessor lines (`#include`, `#using_animtree`, ...).

    Replaced by spaces of the same length so token offsets stay valid for line
    numbers.
    """
    return re.sub(r'(?m)^[ \t]*#[^\n]*', lambda match: ' ' * len(match.group(0)),
                  source)


def significant_tokens(source):
    return [Token(m.lastgroup, m.group(), m.start())
            for m in TOKEN.finditer(strip_directives(source))
            if m.lastgroup not in ('space', 'comment')]


def _definition_matches(source):
    return [match for match in re.finditer(r'^([A-Za-z_]\w*)\s*\(', source, re.M)
            if match.group(1) not in STATEMENT_KEYWORDS]


def definition_offsets(source):
    """Offsets of the top-level function names of one script."""
    return {match.start(1) for match in _definition_matches(source)}


def definitions(source):
    """Top-level functions of one script (the engine's export list)."""
    return {match.group(1) for match in _definition_matches(source)}


def includes(source):
    """Mod scripts pulled in by `#include scripts\\zm\\<name>;`.

    Line comments are not directives: a comment that quotes an include (the
    fused release files keep the sources' comments) pulls nothing in.
    """
    code = '\n'.join(line.split('//', 1)[0] for line in source.splitlines())
    return [m.group(1) + '.gsc'
            for m in re.finditer(r'#include\s+scripts\\zm\\(\w+)\s*;', code)]


def _opens_paren(tokens, close):
    """Index of the `(` matching the `)` at `close`, or None."""
    depth = 0
    while close >= 0:
        value = tokens[close].value
        if value == ')':
            depth += 1
        elif value == '(':
            depth -= 1
            if depth == 0:
                return close
        close -= 1
    return None


def _is_method(tokens, index):
    """True when `name(` is a receiver method, not a statement-call.

    GSC has no struct methods: a method call is `<entity> name(...)`. The
    receiver is an identifier, an index (`arr[i]`), or a call result. A `)`
    that closes an `if`/`while`/`for`/`switch` condition is *not* a receiver
    (`if (cond) put(...)` is a plain call).
    """
    if index == 0:
        return False
    previous = tokens[index - 1]
    if previous.kind == 'name' and previous.value not in STATEMENT_KEYWORDS:
        return True
    if previous.value == ']':
        return True
    if previous.value == ')':
        opening = _opens_paren(tokens, index - 1)
        if opening is None or opening == 0:
            return False
        before = tokens[opening - 1]
        return not (before.kind == 'name' and before.value in CONDITION_KEYWORDS)
    return False


def calls(source, path):
    tokens = significant_tokens(source)
    declared = definition_offsets(source)
    found = []
    for index, token in enumerate(tokens):
        line = source.count('\n', 0, token.offset) + 1
        if token.offset in declared:
            continue
        if token.kind == 'qualified':
            # A qualified reference is resolved like a call even without `(`,
            # e.g. a function pointer passed to register_adapter().
            found.append(Call(path, line, 'qualified', token.value))
            continue
        if token.kind == 'relative':
            # `::name` is a function pointer to a function of this script set.
            # The compiler does not check it, so the guard must.
            found.append(Call(path, line, 'relative', token.value))
            continue
        if token.kind != 'name' or token.value in STATEMENT_KEYWORDS:
            continue
        if index + 1 >= len(tokens) or tokens[index + 1].value != '(':
            continue
        kind = 'method' if _is_method(tokens, index) else 'global'
        found.append(Call(path, line, kind, token.value))
    return found


def read_table(path):
    """(global names, method names) from one builtin TSV."""
    globals_, methods = set(), set()
    for line in path.read_text().splitlines()[1:]:
        if not line.strip():
            continue
        columns = line.split('\t')
        if len(columns) < 3:
            raise ValueError(f'{path}: malformed row: {line!r}')
        table, name = columns[0], columns[2]
        if table in GLOBAL_TABLES:
            globals_.add(name)
        else:
            methods.add(name)
    return globals_, methods


def read_extension_table(path):
    """(global names, method names) from the guest Plutonium extension dump."""
    globals_, methods = set(), set()
    for row in json.loads(path.read_text()):
        if row['table'] == 'pluto_functions':
            globals_.add(row['name'])
        elif row['table'] == 'pluto_methods':
            methods.add(row['name'])
        else:
            raise ValueError(f'{path}: unknown table {row["table"]!r}')
    return globals_, methods


def read_exceptions(path):
    rows = {}
    for number, line in enumerate(path.read_text().splitlines(), 1):
        if not line.strip() or line.lstrip().startswith('#'):
            continue
        columns = line.split('\t')
        if len(columns) != 3:
            raise ValueError(f'{path}:{number}: expected name, kind, reason')
        name, kind, reason = (column.strip() for column in columns)
        if kind == 'plutonium':
            raise ValueError(
                f'{path}:{number}: "plutonium" is not a valid kind: a name absent '
                'from the guest cannot be justified offline, because the guest '
                'may refuse the whole file over it; use a portable call instead')
        if kind not in EXCEPTION_KINDS:
            raise ValueError(f'{path}:{number}: unknown kind {kind!r}')
        if not reason:
            raise ValueError(f'{path}:{number}: {name} has no reason')
        rows[name] = (kind, reason)
    return rows


def read_stock_refs(path, trees=None):
    """{ 'path::function': reason } for the declared stock script references.

    An optional fourth column names the tree the row is verified against:
    `patch_zm` (the default) or `map-patch`. When `trees` is a dict it receives
    `path::function -> tree` for every row.
    """
    rows = {}
    for number, line in enumerate(path.read_text().splitlines(), 1):
        if not line.strip() or line.lstrip().startswith('#'):
            continue
        columns = line.split('\t')
        if len(columns) not in (3, 4):
            raise ValueError(f'{path}:{number}: expected path, function, reason[, tree]')
        tree = columns[3].strip() if len(columns) == 4 else 'patch_zm'
        if tree not in STOCK_TREES:
            raise ValueError(f'{path}:{number}: unknown stock tree {tree!r} '
                             f'(expected one of {", ".join(STOCK_TREES)})')
        target, function, reason = (column.strip() for column in columns[:3])
        if '::' in target or '\\' not in target:
            raise ValueError(f'{path}:{number}: {target!r} is not a qualified '
                             'script path (expected path\\to\\script)')
        if not function or not reason:
            raise ValueError(f'{path}:{number}: {target} needs a function and a '
                             'reason')
        name = f'{target}::{function}'
        if name in rows:
            raise ValueError(f'{path}:{number}: duplicate row {name}')
        rows[name] = reason
        if trees is not None:
            trees[name] = tree
    return rows


def analyse(files, guest, methods, pc_globals, exceptions, stock_lookup=None,
            stock_names=None, guest_extension=frozenset(),
            extension_methods=frozenset(), pc_names=None, stock_refs=None,
            stock_trees=None, map_patch_lookup=None):
    """Check a set of scripts. `files` maps a bare filename to its source.

    `guest`/`methods` are the conventional guest tables (global, method names);
    `guest_extension`/`extension_methods` are the guest Plutonium extension rows.
    `stock_lookup(path, function)` returns True/False, or None when the stock
    source tree is unavailable; `stock_names` is the set of functions the
    extracted PC stock tree defines, used only to sharpen a failure message;
    `stock_refs` maps `path::function` to a reason for every declared stock
    script reference (empty means every stock reference is undeclared).
    `stock_trees` maps a declared reference to its tree; a `map-patch` row is
    checked with `map_patch_lookup(path, function)` instead, which returns
    True, None (no map-patch tree extracted), False, or a failure detail.
    Returns a populated Report.
    """
    report = Report(exceptions=exceptions, stock_refs=stock_refs or {})
    methods = methods | extension_methods
    pc_names = pc_globals if pc_names is None else pc_names
    defined = {name: definitions(source) for name, source in files.items()}
    scopes = {}

    def scope(name):
        if name in scopes:
            return scopes[name]
        seen, pending = set(), [name]
        while pending:
            current = pending.pop()
            if current in seen or current not in files:
                continue
            seen.add(current)
            pending.extend(includes(files[current]))
        scopes[name] = seen
        return seen

    def local_definitions(path):
        local = set()
        for member in scope(path):
            local |= defined[member]
        return local

    for path in sorted(files):
        for target in includes(files[path]):
            if target not in files:
                report.failures.append(
                    f'{path}: #include {target} is not a file under mod/')
        for call in calls(files[path], path):
            report.calls += 1
            if call.kind == 'global':
                if call.name in local_definitions(path):
                    report.resolved[call.name] = 'mod'
                    continue
                if call.name in guest:
                    if pc_globals is not None and call.name not in pc_globals:
                        report.failures.append(
                            f'{call.path}:{call.line}: {call.name} is in the guest '
                            'table but not in the PC table; the evidence files '
                            'disagree')
                    report.resolved[call.name] = 'guest'
                    continue
                if call.name in guest_extension:
                    report.resolved[call.name] = 'guest-extension'
                    continue
                if call.name in exceptions:
                    report.resolved[call.name] = 'exception'
                    report.used_exceptions.add(call.name)
                    continue
                report.failures.append(_missing_message(call, defined, methods,
                                                        pc_names, stock_names))
            elif call.kind == 'qualified':
                target, function = call.name.split('::')
                module = target.rsplit('\\', 1)[-1] + '.gsc'
                if module in files:
                    if function not in defined[module]:
                        report.failures.append(
                            f'{call.path}:{call.line}: {call.name} is not defined in '
                            f'mod/{module}')
                    report.resolved[call.name] = 'mod'
                    continue
                if call.name not in report.stock_refs:
                    report.failures.append(
                        f'{call.path}:{call.line}: {call.name} is a stock script '
                        f'reference that is not declared in {STOCK_REFS.name}; '
                        'read the stock body and add the path::function pair, or '
                        'use a portable call')
                    continue
                report.used_stock_refs.add(call.name)
                lookup = stock_lookup
                if (stock_trees or {}).get(call.name) == 'map-patch':
                    lookup = map_patch_lookup
                verified = lookup(target, function) if lookup else None
                if isinstance(verified, str):
                    report.failures.append(
                        f'{call.path}:{call.line}: {call.name} is declared in '
                        f'{STOCK_REFS.name} as map-patch but {verified}')
                    report.resolved[call.name] = 'stock-declared'
                elif verified is False:
                    report.failures.append(
                        f'{call.path}:{call.line}: {call.name} is declared in '
                        f'{STOCK_REFS.name} but the extracted stock source tree '
                        'does not define it')
                    report.resolved[call.name] = 'stock-declared'
                elif verified is None:
                    report.notes.append(
                        f'{call.path}:{call.line}: {call.name} is declared but '
                        'unverified (stock source tree absent)')
                    report.resolved[call.name] = 'stock-declared'
                else:
                    report.resolved[call.name] = 'stock-verified'
            elif call.kind == 'relative':
                function = call.name[2:]
                if function in local_definitions(path):
                    report.resolved[call.name] = 'mod'
                    continue
                report.failures.append(
                    f'{call.path}:{call.line}: relative function pointer '
                    f'{call.name} is not defined in this file or its #include '
                    'closure')
            else:
                if call.name in methods:
                    report.resolved[call.name] = 'method'
                    continue
                report.failures.append(
                    f'{call.path}:{call.line}: method {call.name} is not registered '
                    'in any Android guest server method table')

    for name in report.stale_exceptions():
        report.failures.append(
            f'{EXCEPTIONS.name}: exception {name} is not used by mod/*.gsc; '
            'remove the stale row')
    for name in report.stale_stock_refs():
        report.failures.append(
            f'{STOCK_REFS.name}: stock reference {name} is not used by '
            'mod/*.gsc; remove the stale row')
    return report


def _missing_message(call, defined, methods, pc_names, stock_names):
    detail = 'not a guest builtin and not defined in the included mod scripts'
    if call.name in pc_names:
        detail = ('PC-only: present in pc-builtins.tsv but absent from the guest '
                  'table (Plutonium/PC build only)')
    elif stock_names and call.name in stock_names:
        detail = ('a stock script function, not a builtin: PC loads the stock '
                  'helper, the guest does not resolve it from mod/')
    elif call.name in methods:
        detail = 'registered as an entity method, not a global function'
    else:
        elsewhere = sorted(name for name, names in defined.items()
                           if call.name in names)
        if elsewhere:
            detail = ('defined in ' + ', '.join(elsewhere) +
                      ' but not #included by ' + call.path)
    return (f'{call.path}:{call.line}: {call.name} is {detail}; '
            'add the portable call or declare an exception with a reason')


def stock_function_index(root):
    """Every function name defined by the extracted PC stock source tree."""
    names = set()
    for path in Path(root).rglob('*.gsc'):
        names |= definitions(path.read_text())
    return names


def stock_source_lookup(root):
    """Look up `path\\to\\script::function` in the extracted PC stock tree."""
    if root is None:
        return None
    root = Path(root)
    if not root.is_dir():
        return None
    cache = {}

    def lookup(path, function):
        relative = path.replace('\\', '/') + '.gsc'
        if relative not in cache:
            matches = [zone for zone in root.iterdir()
                       if zone.is_dir() and (zone / relative).is_file()]
            cache[relative] = matches
        matches = cache[relative]
        if not matches:
            return False
        return any(function in definitions((zone / relative).read_text())
                   for zone in matches)

    return lookup


def map_patch_lookup(roots):
    """Verify `path::function` against every extracted `<map>_patch` zone.

    None when no root exists (nothing extracted). Otherwise every zone that
    ships the script must define the function, and all copies must be
    byte-identical: one reference then means the same body on every map.
    """
    roots = [Path(root) for root in roots if Path(root).is_dir()]
    if not roots:
        return None
    zones = sorted(zone for root in roots for zone in root.iterdir()
                   if zone.is_dir() and zone.name.endswith('_patch'))

    def lookup(path, function):
        relative = path.replace('\\', '/') + '.gsc'
        copies = [zone / relative for zone in zones if (zone / relative).is_file()]
        if not copies:
            return False
        if len({copy.read_bytes() for copy in copies}) != 1:
            return ('its copies differ between map patches ('
                    + ', '.join(copy.parts[-len(Path(relative).parts) - 1] for copy in copies) + ')')
        return function in definitions(copies[0].read_text())

    return lookup


def check_repository(stock_source=None, files=None, map_patch_sources=None):
    if files is None:
        files = {path.name: path.read_text() for path in sorted(MOD.glob('*.gsc'))}
    guest, methods = read_table(GUEST_TABLE)
    extension, extension_methods = read_extension_table(GUEST_EXTENSIONS)
    pc_globals, pc_methods = read_table(PC_TABLE)
    if stock_source is None and DEFAULT_STOCK.is_dir():
        stock_source = DEFAULT_STOCK
    lookup = stock_source_lookup(stock_source)
    stock_names = stock_function_index(stock_source) if lookup is not None else None
    trees = {}
    refs = read_stock_refs(STOCK_REFS, trees)
    report = analyse(files, guest, methods, pc_globals, read_exceptions(EXCEPTIONS),
                     lookup, stock_names, extension, extension_methods,
                     pc_names=pc_globals | pc_methods,
                     stock_refs=refs, stock_trees=trees,
                     map_patch_lookup=map_patch_lookup(
                         DEFAULT_MAP_PATCHES if map_patch_sources is None else map_patch_sources))
    report.stock_verified = lookup is not None
    return report
