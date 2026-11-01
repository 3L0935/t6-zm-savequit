#!/usr/bin/env python3
"""Fail-closed guard: every global function the mod calls must exist on the port.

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
* `path::name`      -> a mod module must define `name`; a stock module must
                       define it in the extracted PC source tree when that tree
                       is present (the port loads the same PC game data);
* `receiver name()` -> the method name must occur in some guest method table.

The check is name existence. It does not prove argument counts, entity-class
ownership or runtime behaviour; a registered name can still fail in game.

Tables: research/evidence/guest-server-builtins.tsv and
research/evidence/guest-pluto-builtins.json (Android guest; the second holds
the extension resolver rows, e.g. `cmdexec`), and
research/evidence/pc-builtins.tsv (Plutonium PC, used for diagnostics).
No dependency outside the Python standard library.

Usage: tools/test_mod_builtins.py [-v] [--stock-source DIR]
"""
import argparse
from dataclasses import dataclass, field
import json
from pathlib import Path
import re
import sys
import unittest

ROOT = Path(__file__).resolve().parent.parent
MOD = ROOT / 'mod'
EVIDENCE = ROOT / 'research' / 'evidence'
GUEST_TABLE = EVIDENCE / 'guest-server-builtins.tsv'
GUEST_EXTENSIONS = EVIDENCE / 'guest-pluto-builtins.json'
PC_TABLE = EVIDENCE / 'pc-builtins.tsv'
EXCEPTIONS = ROOT / 'tools' / 'lib' / 'mod_builtins_exceptions.tsv'
DEFAULT_STOCK = ROOT / 'artifacts' / 'pc-round-source-recovered' / 'source'

GLOBAL_TABLES = {'functions', 'common_functions'}
EXCEPTION_KINDS = {'language', 'opcode', 'plutonium'}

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
    kind: str   # "global", "qualified", "method"
    name: str


@dataclass
class Report:
    """Outcome of one analysis. `failures` is the verdict."""

    failures: list = field(default_factory=list)
    notes: list = field(default_factory=list)
    resolved: dict = field(default_factory=dict)
    used_exceptions: set = field(default_factory=set)
    exceptions: dict = field(default_factory=dict)
    calls: int = 0
    stock_verified: bool = False

    @property
    def ok(self):
        return not self.failures

    def stale_exceptions(self):
        return sorted(set(self.exceptions) - self.used_exceptions)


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
    """Mod scripts pulled in by `#include scripts\\zm\\<name>;`."""
    return [m.group(1) + '.gsc'
            for m in re.finditer(r'#include\s+scripts\\zm\\(\w+)\s*;', source)]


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
        if kind not in EXCEPTION_KINDS:
            raise ValueError(f'{path}:{number}: unknown kind {kind!r}')
        if not reason:
            raise ValueError(f'{path}:{number}: {name} has no reason')
        rows[name] = (kind, reason)
    return rows


def analyse(files, guest, methods, pc_globals, exceptions, stock_lookup=None,
            stock_names=None, guest_extension=frozenset(),
            extension_methods=frozenset(), pc_names=None):
    """Check a set of scripts. `files` maps a bare filename to its source.

    `guest`/`methods` are the conventional guest tables (global, method names);
    `guest_extension`/`extension_methods` are the guest Plutonium extension rows.
    `stock_lookup(path, function)` returns True/False, or None when the stock
    source tree is unavailable; `stock_names` is the set of functions the
    extracted PC stock tree defines, used only to sharpen a failure message.
    Returns a populated Report.
    """
    report = Report(exceptions=exceptions)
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

    for path in sorted(files):
        for target in includes(files[path]):
            if target not in files:
                report.failures.append(
                    f'{path}: #include {target} is not a file under mod/')
        for call in calls(files[path], path):
            report.calls += 1
            if call.kind == 'global':
                local = set()
                for member in scope(path):
                    local |= defined[member]
                if call.name in local:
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
                verified = stock_lookup(target, function) if stock_lookup else None
                if verified is False:
                    report.failures.append(
                        f'{call.path}:{call.line}: {call.name} is not defined in the '
                        'extracted stock source tree')
                elif verified is None:
                    report.notes.append(
                        f'{call.path}:{call.line}: {call.name} unverified '
                        '(stock source tree absent)')
                report.resolved[call.name] = 'stock'
            else:
                if call.name in methods:
                    report.resolved[call.name] = 'method'
                    continue
                report.failures.append(
                    f'{call.path}:{call.line}: method {call.name} is not registered '
                    'in any Android guest method table')

    for name in report.stale_exceptions():
        report.failures.append(
            f'{EXCEPTIONS.name}: exception {name} is not used by mod/*.gsc; '
            'remove the stale row')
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


# Set by --stock-source before the tests run.
STOCK_SOURCE = None


def check_repository(stock_source=None):
    files = {path.name: path.read_text() for path in sorted(MOD.glob('*.gsc'))}
    guest, methods = read_table(GUEST_TABLE)
    extension, extension_methods = read_extension_table(GUEST_EXTENSIONS)
    pc_globals, pc_methods = read_table(PC_TABLE)
    if stock_source is None:
        stock_source = STOCK_SOURCE
    if stock_source is None and DEFAULT_STOCK.is_dir():
        stock_source = DEFAULT_STOCK
    lookup = stock_source_lookup(stock_source)
    stock_names = stock_function_index(stock_source) if lookup is not None else None
    report = analyse(files, guest, methods, pc_globals, read_exceptions(EXCEPTIONS),
                     lookup, stock_names, extension, extension_methods,
                     pc_names=pc_globals | pc_methods)
    report.stock_verified = lookup is not None
    return report


class ScannerTests(unittest.TestCase):
    """The guard must have caught the get_players incident on its own."""

    @classmethod
    def setUpClass(cls):
        cls.guest, cls.methods = read_table(GUEST_TABLE)
        cls.extension, cls.extension_methods = read_extension_table(GUEST_EXTENSIONS)
        cls.pc_globals, cls.pc_methods = read_table(PC_TABLE)
        cls.exceptions = read_exceptions(EXCEPTIONS)

    def analyse(self, files, exceptions=None, stock_names=None):
        # Fixtures declare no exception unless a test passes one explicitly.
        return analyse(files, self.guest, self.methods, self.pc_globals,
                       {} if exceptions is None else exceptions,
                       stock_names=stock_names,
                       guest_extension=self.extension,
                       extension_methods=self.extension_methods,
                       pc_names=self.pc_globals | self.pc_methods)

    def test_planted_get_players_is_a_failure(self):
        report = self.analyse({'entry.gsc':
                               'first_player()\n{\n    return get_players()[0];\n}\n'})
        self.assertFalse(report.ok)
        self.assertIn('get_players', report.failures[0])
        self.assertIn('not a guest builtin', report.failures[0])

    def test_planted_get_players_is_reported_as_a_stock_helper(self):
        report = self.analyse({'entry.gsc':
                               'first_player()\n{\n    return get_players()[0];\n}\n'},
                              stock_names={'get_players'})
        self.assertFalse(report.ok)
        self.assertIn('stock script function', report.failures[0])

    def test_portable_player_query_passes(self):
        report = self.analyse({'entry.gsc':
                               'first_player()\n{\n    players = getplayers();\n'
                               '    if (!players.size) return undefined;\n'
                               '    return players[0];\n}\n'})
        self.assertTrue(report.ok, report.failures)
        self.assertEqual(report.resolved.get('getplayers'), 'guest')

    def test_local_function_resolves_within_its_include(self):
        report = self.analyse({
            'entry.gsc': '#include scripts\\zm\\helper;\narm() { return helper(); }\n',
            'helper.gsc': 'helper() { return 1; }\n',
        })
        self.assertTrue(report.ok, report.failures)

    def test_bare_call_to_a_non_included_module_is_a_failure(self):
        report = self.analyse({
            'entry.gsc': 'arm() { return helper(); }\n',
            'helper.gsc': 'helper() { return 1; }\n',
        })
        self.assertFalse(report.ok)
        self.assertIn('not #included', report.failures[0])

    def test_methods_and_statement_if_are_not_global_calls(self):
        source = ('arm()\n{\n    if (isdefined(level)) put(1);\n'
                  '    player usebuttonpressed();\n}\n')
        found = calls(source, 'probe.gsc')
        self.assertEqual([(call.kind, call.name) for call in found],
                         [('global', 'isdefined'), ('global', 'put'),
                          ('method', 'usebuttonpressed')])

    def test_guest_extension_function_resolves(self):
        report = self.analyse({'flush.gsc': 'flush() { cmdexec("writeconfig"); }\n'})
        self.assertTrue(report.ok, report.failures)
        self.assertEqual(report.resolved.get('cmdexec'), 'guest-extension')

    def test_unknown_method_is_a_failure(self):
        report = self.analyse({'probe.gsc': 'arm() { player zzznotamethod(); }\n'})
        self.assertFalse(report.ok)
        self.assertIn('zzznotamethod', report.failures[0])

    def test_stale_exception_is_a_failure(self):
        report = self.analyse({'probe.gsc': 'arm() { return 1; }\n'},
                              {'cmdexec': ('plutonium', 'unused')})
        self.assertFalse(report.ok)
        self.assertIn('not used', report.failures[0])


class RepositoryTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.report = check_repository()

    def test_every_mod_call_resolves_on_the_android_guest(self):
        self.assertTrue(self.report.ok, '\n'.join(self.report.failures))
        self.assertGreater(self.report.calls, 400)

    def test_the_entry_has_no_stock_helper_dependency(self):
        found = calls((MOD / '_savequit_entry.gsc').read_text(), '_savequit_entry.gsc')
        names = {call.name for call in found}
        self.assertNotIn('get_players', names)
        self.assertIn('getplayers', names)
        self.assertEqual(self.report.resolved.get('getplayers'), 'guest')

    def test_the_exception_list_is_short_and_used(self):
        self.assertLessEqual(len(self.report.exceptions), 4)
        self.assertEqual(self.report.used_exceptions,
                         set(self.report.exceptions))

    def test_the_pc_flush_extension_is_registered_on_the_guest(self):
        # cmdexec is absent from the conventional table but present in the
        # guest's Plutonium extension resolver; it must not be allowlisted.
        self.assertEqual(self.report.resolved.get('cmdexec'), 'guest-extension')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(
        description='Check that every global call in mod/*.gsc resolves on the '
                    'Android guest build.')
    parser.add_argument('-v', '--verbose', action='store_true')
    parser.add_argument('--stock-source', type=Path, default=None,
                        help='extracted PC stock source tree '
                             f'(default: {DEFAULT_STOCK} when present)')
    options = parser.parse_args()
    if options.stock_source is not None and not options.stock_source.is_dir():
        parser.error(f'--stock-source is not a directory: {options.stock_source}')
    STOCK_SOURCE = options.stock_source
    if not (STOCK_SOURCE or DEFAULT_STOCK).is_dir():
        print(f'note: stock source tree absent ({STOCK_SOURCE or DEFAULT_STOCK}); '
              'qualified stock calls are unverified')
    run = unittest.TextTestRunner(verbosity=2 if options.verbose else 1).run(
        unittest.TestLoader().loadTestsFromModule(sys.modules[__name__]))
    raise SystemExit(0 if run.wasSuccessful() else 1)
