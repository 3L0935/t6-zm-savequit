#!/usr/bin/env python3
"""Fail-closed guard: every global function the mod calls must exist on the port.

The analysis lives in `tools/lib/mod_builtins.py`; this file is its test suite
and command line. Run it after any change to `mod/*.gsc`:

    tools/test_mod_builtins.py [-v] [--stock-source DIR]

It fails when a bare global call is neither a guest builtin, a guest extension
row, a mod function in the file's `#include` closure, nor a declared exception;
when a qualified stock reference is not declared in
`tools/lib/mod_stock_refs.tsv`; when a `::name` function pointer is not defined
in the file or its `#include` closure; when a declared row (exception or stock
reference) is unused; and when a method name is absent from the guest server
method tables. `--stock-source` re-verifies the declared stock pairs against the
extracted PC tree; without it the default tree is used when it exists.
"""
import argparse
from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parent / 'lib'))
from mod_builtins import (DEFAULT_MAP_PATCHES, DEFAULT_STOCK, EXCEPTIONS, GUEST_EXTENSIONS,
                          GUEST_TABLE, MOD, PC_TABLE, STOCK_REFS, analyse, calls,
                          check_repository, map_patch_lookup, read_exceptions,
                          read_extension_table, read_stock_refs, read_table)

class ScannerTests(unittest.TestCase):
    """The guard must have caught the get_players incident on its own."""

    @classmethod
    def setUpClass(cls):
        cls.guest, cls.methods = read_table(GUEST_TABLE)
        cls.extension, cls.extension_methods = read_extension_table(GUEST_EXTENSIONS)
        cls.pc_globals, cls.pc_methods = read_table(PC_TABLE)
        cls.exceptions = read_exceptions(EXCEPTIONS)

    def analyse(self, files, exceptions=None, stock_names=None, stock_refs=None,
                stock_lookup=None):
        # Fixtures declare no exception unless a test passes one explicitly.
        return analyse(files, self.guest, self.methods, self.pc_globals,
                       {} if exceptions is None else exceptions,
                       stock_lookup,
                       stock_names=stock_names,
                       guest_extension=self.extension,
                       extension_methods=self.extension_methods,
                       pc_names=self.pc_globals | self.pc_methods,
                       stock_refs=stock_refs)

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
                              {'cmdexec': ('language', 'unused')})
        self.assertFalse(report.ok)
        self.assertIn('not used', report.failures[0])

    def test_a_plutonium_exception_kind_is_rejected(self):
        # A name absent from the guest may kill the whole file there, so a
        # `plutonium` allowlist row would re-open the incident class.
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / 'exceptions.tsv'
            path.write_text('get_players\tplutonium\tPC-only helper\n')
            with self.assertRaises(ValueError) as raised:
                read_exceptions(path)
        self.assertIn('cannot be justified offline', str(raised.exception))

    def test_relative_pointer_to_an_undefined_function_is_a_failure(self):
        report = self.analyse({'boundary.gsc':
                               'arm() { level.cb = ::sq_round_chang; }\n'
                               'sq_round_change() { return 1; }\n'})
        self.assertFalse(report.ok)
        self.assertIn('relative function pointer', report.failures[0])
        self.assertIn('::sq_round_chang', report.failures[0])

    def test_relative_pointer_to_a_local_function_passes(self):
        report = self.analyse({'boundary.gsc':
                               'arm() { level.cb = ::sq_round_change; }\n'
                               'sq_round_change() { return 1; }\n'})
        self.assertTrue(report.ok, report.failures)
        self.assertEqual(report.resolved.get('::sq_round_change'), 'mod')

    def test_relative_pointer_to_an_included_function_passes(self):
        report = self.analyse({
            'boundary.gsc': '#include scripts\\zm\\helper;\n'
                            'arm() { level.cb = ::helper; }\n',
            'helper.gsc': 'helper() { return 1; }\n',
        })
        self.assertTrue(report.ok, report.failures)
        self.assertEqual(report.resolved.get('::helper'), 'mod')

    def test_a_qualified_path_is_not_read_as_a_relative_pointer(self):
        found = calls('arm() { player maps\\mp\\zombies\\_zm::round_one_up(); }',
                      'probe.gsc')
        self.assertEqual([(call.kind, call.name) for call in found],
                         [('qualified', 'maps\\mp\\zombies\\_zm::round_one_up')])

    def test_undeclared_stock_reference_is_a_failure(self):
        # The incident shape: a stock helper name that no builtin table holds.
        # Without a declared pair the guard must fail in the default
        # environment, where the extracted tree is absent.
        report = self.analyse({'restore.gsc':
                               'arm()\n{\n'
                               '    player maps\\mp\\zombies\\_zm_perks::give_perk'
                               '(perk, 0);\n}\n'})
        self.assertFalse(report.ok)
        self.assertIn('not declared', report.failures[0])
        self.assertIn('mod_stock_refs.tsv', report.failures[0])

    def test_declared_stock_reference_is_verified_against_the_tree(self):
        name = 'maps\\mp\\zombies\\_zm_perks::give_perk'
        report = self.analyse(
            {'restore.gsc': f'arm() {{ player {name}(perk, 0); }}\n'},
            stock_refs={name: 'grant a saved perk'},
            stock_lookup=lambda target, function: True)
        self.assertTrue(report.ok, report.failures)
        self.assertEqual(report.resolved[name], 'stock-verified')

    def test_declared_stock_reference_absent_from_the_tree_is_a_failure(self):
        name = 'maps\\mp\\zombies\\_zm_perks::give_perkk'
        report = self.analyse(
            {'restore.gsc': f'arm() {{ player {name}(perk, 0); }}\n'},
            stock_refs={name: 'typo'},
            stock_lookup=lambda target, function: False)
        self.assertFalse(report.ok)
        self.assertIn('does not define it', report.failures[0])

    def test_declared_stock_reference_is_unverified_without_the_tree(self):
        name = 'maps\\mp\\zombies\\_zm_perks::give_perk'
        report = self.analyse(
            {'restore.gsc': f'arm() {{ player {name}(perk, 0); }}\n'},
            stock_refs={name: 'grant a saved perk'},
            stock_lookup=None)
        self.assertTrue(report.ok, report.failures)
        self.assertEqual(report.resolved[name], 'stock-declared')
        self.assertIn('unverified', report.notes[0])

    def test_stale_stock_reference_is_a_failure(self):
        report = self.analyse(
            {'probe.gsc': 'arm() { return 1; }\n'},
            stock_refs={'maps\\mp\\zombies\\_zm::round_one_up': 'unused'})
        self.assertFalse(report.ok)
        self.assertIn('not used', report.failures[0])


class MapPatchTreeTests(unittest.TestCase):
    """A `map-patch` row is verified against every map patch that ships it."""

    CLAYMORE = 'maps\\mp\\zombies\\_zm_weap_claymore'
    BODY = 'claymore_setup()\n{\n    self giveweapon( "claymore_zm" );\n}\n'

    def tree(self, root, zones):
        for zone, body in zones.items():
            path = Path(root) / zone / 'maps/mp/zombies/_zm_weap_claymore.gsc'
            path.parent.mkdir(parents=True)
            path.write_text(body)
        return map_patch_lookup([root])

    def test_identical_copies_defining_the_function_verify(self):
        with tempfile.TemporaryDirectory() as root:
            lookup = self.tree(root, {'zm_a_patch': self.BODY, 'zm_b_patch': self.BODY})
            self.assertIs(lookup(self.CLAYMORE, 'claymore_setup'), True)
            self.assertIs(lookup(self.CLAYMORE, 'claymore_setupp'), False)

    def test_divergent_copies_are_a_failure_detail(self):
        with tempfile.TemporaryDirectory() as root:
            lookup = self.tree(root, {'zm_a_patch': self.BODY, 'zm_b_patch': self.BODY + '\n'})
            detail = lookup(self.CLAYMORE, 'claymore_setup')
            self.assertIsInstance(detail, str)
            self.assertIn('differ', detail)
            self.assertIn('zm_b_patch', detail)

    def test_script_absent_from_every_patch_fails(self):
        with tempfile.TemporaryDirectory() as root:
            lookup = self.tree(root, {'zm_a_patch': self.BODY})
            self.assertIs(lookup('maps\\mp\\zombies\\_zm_weap_nothing', 'x'), False)

    def test_no_extracted_patch_is_unverified(self):
        self.assertIsNone(map_patch_lookup(['/nonexistent-map-patch']))

    def test_the_row_uses_the_map_patch_lookup_not_patch_zm(self):
        name = self.CLAYMORE + '::claymore_setup'
        files = {'offhand.gsc': f'give() {{ player {name}(); }}\n'}
        guest, methods = read_table(GUEST_TABLE)
        for verdict, ok, kind in ((True, True, 'stock-verified'), (None, True, 'stock-declared'),
                                  (False, False, 'stock-declared'),
                                  ('its copies differ', False, 'stock-declared')):
            with self.subTest(verdict=verdict):
                report = analyse(files, guest, methods, set(), {},
                                 stock_lookup=lambda target, function: False,
                                 stock_refs={name: 'claymore'},
                                 stock_trees={name: 'map-patch'},
                                 map_patch_lookup=lambda target, function, v=verdict: v)
                self.assertEqual(report.ok, ok, report.failures)
                self.assertEqual(report.resolved[name], kind)

    def test_the_tree_column_is_parsed_and_checked(self):
        with tempfile.TemporaryDirectory() as root:
            path = Path(root) / 'refs.tsv'
            path.write_text('a\\b\tf\treason\na\\c\tg\treason\tmap-patch\n')
            trees = {}
            read_stock_refs(path, trees)
            self.assertEqual(trees, {'a\\b::f': 'patch_zm', 'a\\c::g': 'map-patch'})
            path.write_text('a\\b\tf\treason\tsomewhere\n')
            with self.assertRaises(ValueError):
                read_stock_refs(path)


class RepositoryTests(unittest.TestCase):
    # Set by --stock-source before the tests run.
    stock_source = None

    @classmethod
    def setUpClass(cls):
        cls.report = check_repository(stock_source=cls.stock_source)

    def test_every_mod_call_resolves_on_the_android_guest(self):
        self.assertTrue(self.report.ok, '\n'.join(self.report.failures))
        self.assertGreater(self.report.calls, 400)

    def test_the_entry_has_no_stock_helper_dependency(self):
        found = calls((MOD / '_savequit_entry.gsc').read_text(), '_savequit_entry.gsc')
        names = {call.name for call in found}
        self.assertNotIn('get_players', names)
        self.assertNotIn('getplayers', names)
        self.assertIn('sq_first_player', names)
        players = calls((MOD / '_savequit_players.gsc').read_text(),
                        '_savequit_players.gsc')
        self.assertIn('getplayers', {call.name for call in players})
        self.assertEqual(self.report.resolved.get('getplayers'), 'guest')
        self.assertEqual(self.report.resolved.get('sq_first_player'), 'mod')

    def test_the_function_pointers_resolve_to_their_own_module(self):
        # The compiler accepts an unknown `::name`; only this guard checks it.
        self.assertEqual(self.report.resolved.get('::sq_round_change'), 'mod')

    def test_a_relative_pointer_typo_fails(self):
        files = {path.name: path.read_text() for path in sorted(MOD.glob('*.gsc'))}
        self.assertIn('::sq_round_change', files['_savequit_boundary.gsc'])
        files['_savequit_boundary.gsc'] = files['_savequit_boundary.gsc'].replace(
            '::sq_round_change', '::sq_round_chang')
        report = check_repository(stock_source=Path('/nonexistent-stock-tree'),
                                  files=files)
        self.assertFalse(report.ok)
        self.assertTrue(any('::sq_round_chang' in failure
                            for failure in report.failures), report.failures)

    def test_the_exception_list_is_short_and_used(self):
        self.assertLessEqual(len(self.report.exceptions), 4)
        self.assertEqual(self.report.used_exceptions,
                         set(self.report.exceptions))

    def test_every_stock_reference_is_declared_and_used(self):
        self.assertEqual(self.report.stale_stock_refs(), [])
        self.assertEqual(set(self.report.stock_refs),
                         self.report.used_stock_refs)
        resolved = {name for name, kind in self.report.resolved.items()
                    if kind.startswith('stock')}
        self.assertEqual(resolved, set(self.report.stock_refs))
        # Absent tree: declared but unverified. Present tree: verified.
        kinds = {kind for name, kind in self.report.resolved.items()
                 if kind.startswith('stock')}
        self.assertIn(kinds,
                      ({'stock-declared'}, {'stock-verified'}))

    def test_the_claymore_row_is_a_map_patch_reference(self):
        trees = {}
        read_stock_refs(STOCK_REFS, trees)
        name = 'maps\\mp\\zombies\\_zm_weap_claymore::claymore_setup'
        self.assertEqual(trees[name], 'map-patch')
        self.assertIn(name, self.report.used_stock_refs)

    def test_a_missing_map_patch_tree_next_to_the_stock_tree_fails_loudly(self):
        # Half the evidence is not evidence: with patch_zm extracted but no
        # map patch, the claymore row stays unverified next to verified rows,
        # and the all-or-nothing kind check above must refuse that mix.
        report = check_repository(stock_source=self.stock_source,
                                  map_patch_sources=['/nonexistent-map-patch'])
        name = 'maps\\mp\\zombies\\_zm_weap_claymore::claymore_setup'
        self.assertEqual(report.resolved[name], 'stock-declared')
        kinds = {kind for name, kind in report.resolved.items() if kind.startswith('stock')}
        self.assertNotIn(kinds, ({'stock-verified'},))
        if (self.stock_source or DEFAULT_STOCK).is_dir():
            self.assertEqual(kinds, {'stock-declared', 'stock-verified'})

    def test_the_pc_flush_extension_is_registered_on_the_guest(self):
        # cmdexec is absent from the conventional table but present in the
        # guest's Plutonium extension resolver; it must not be allowlisted.
        self.assertEqual(self.report.resolved.get('cmdexec'), 'guest-extension')

    def test_a_qualified_stock_typo_fails_without_the_stock_tree(self):
        # The reviewer's example: one character in a stock reference, in the
        # worktree where the extracted tree is absent. It must not stay green.
        files = {path.name: path.read_text() for path in sorted(MOD.glob('*.gsc'))}
        self.assertIn('_zm_perks::give_perk', files['_savequit_restore.gsc'])
        files['_savequit_restore.gsc'] = files['_savequit_restore.gsc'].replace(
            '_zm_perks::give_perk', '_zm_perks::give_perkk')
        report = check_repository(stock_source=Path('/nonexistent-stock-tree'),
                                  files=files)
        self.assertFalse(report.ok)
        self.assertTrue(any('give_perkk' in failure and 'not declared' in failure
                            for failure in report.failures), report.failures)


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
    stock_source = options.stock_source
    RepositoryTests.stock_source = stock_source
    if not any(Path(root).is_dir() for root in DEFAULT_MAP_PATCHES):
        print('note: no extracted map-patch tree '
              f'({", ".join(str(root) for root in DEFAULT_MAP_PATCHES)}); '
              'map-patch stock references are not re-verified')
    if not (stock_source or DEFAULT_STOCK).is_dir():
        declared = ', '.join(sorted(read_stock_refs(STOCK_REFS)))
        print(f'note: stock source tree absent ({stock_source or DEFAULT_STOCK}); '
              'these declared stock references are not re-verified against the '
              f'game data: {declared}')
    run = unittest.TextTestRunner(verbosity=2 if options.verbose else 1).run(
        unittest.TestLoader().loadTestsFromModule(sys.modules[__name__]))
    raise SystemExit(0 if run.wasSuccessful() else 1)
