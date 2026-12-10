"""DLC5 (Zombies Declassified): one adapter, nine table rows.

Design (read in place, not restated): research/dlc5.md; the per-map
switch bodies are those cited by each row of mod/_savequit_dlc5_rows.gsc
(research/map-families.md §A.2.2). These tests execute the real registry,
adapter, planner and power slot through the offline runner, on a fixture of
each map's switch, listener chain and tail targets (tools/lib/gsc_offline.js,
dlc5World). They are not device acceptance: the levers, the perk machines and
the zones on screen remain to be checked by a real run.

Three guarantees, each with its mutants (SQ_OFFLINE_MUTATION):
- every row's own work is tested: removing a row's post-switch work (its tail,
  or the automatic ownership of a switchless map) makes that map's own check
  fail (Dlc5RowBiteTests);
- no row doubles the stock primitive the base already runs: after the restore
  and a player pressing every switch still alive, each map counts exactly one
  primitive call, the mod's and the map's together (Dlc5NoDoubleTests);
- what no row covers is named: a DLC5 asset under a tuple no row matches gets
  the generic core and `refused:dlc5:<asset>`, a row that cannot run its own
  mechanism or tail names why (Dlc5RefusalTests).
"""
import json
import os
from pathlib import Path
import re
import subprocess

from gsc_testkit import GSCRunner, restore_state, restore_world

ROOT = Path(__file__).resolve().parents[2]
ROWS_GSC = '_savequit_dlc5_rows.gsc'
ADAPTER_GSC = '_savequit_dlc5.gsc'

# research/map-families.md §A.1.2 rows 1-9.
ASSETS = ('zm_prototype', 'zm_asylum', 'zm_sumpf', 'zm_factory', 'zm_theater',
          'zm_pentagon', 'zm_cosmodrome', 'zm_temple', 'zm_moon')
AUTO = ('zm_prototype', 'zm_sumpf')
# Rows with a nonempty `cosmetic` list (lever, sparks, sound, voice...).
COSMETIC = ('zm_asylum', 'zm_factory', 'zm_cosmodrome', 'zm_temple', 'zm_moon')
# How many times the MOD calls the stock primitive on a saved ON: once on a
# "primitive" row, never on a "flags" row (the map's listener does it) or on an
# "auto" row (the map does it at start_zombie_round_logic).
MOD_PRIMITIVE = {'zm_asylum': 1, 'zm_factory': 1, 'zm_theater': 1, 'zm_cosmodrome': 1,
                 'zm_moon': 1, 'zm_pentagon': 0, 'zm_temple': 0, 'zm_prototype': 0, 'zm_sumpf': 0}
FAILURES = ('dlc5-tail-', 'dlc5-power-not-ready', 'dlc5-power-live-on', 'refused:',
            'power-generic-flag', 'power-flag-readback-failed', 'power-unobserved')


def launch(asset, mode='zclassic', location=None):
    if location is None:
        location = 'factory' if asset == 'zm_factory' else asset[3:]
    return {'asset': asset, 'mode': mode, 'location': location}


def generic(state):
    return {'model': 'generic.switch', 'version': 1, 'data': {'state': state}}


def saved_state(asset, power='on', **launch_changes):
    tuple_ = launch(asset, **launch_changes)
    saved = restore_state(map=asset, launch=tuple_, doors=[], debris=[], power=generic(power),
                          craftables={}, wonder_quest={},
                          buildables={'tables': [], 'carried': []}, deployed={'items': []})
    saved['weapons'][0]['upgrade'] = 0
    return saved


def dlc5_world(asset, **cfg):
    value = restore_world()
    value['map'] = asset
    value['primary_ids'] = ['ak74u_zm', 'm1911_zm']
    value['level']['zombie_equipment_list'] = {'riotshield_zm': 1}
    value['player']['held'] = ['knife_zm']
    value['doors'] = []
    value['debris'] = []
    value['dlc5'] = cfg
    return value


def named(out, name):
    return [c for c in out['calls'] if c[0] == name]


def primitives(out):
    """(mod calls, map calls) of the stock primitive in one request."""
    return len(named(out, 'generic_power_on')), len(named(out, 'dlc5_map_primitive'))


def code(name):
    return '\n'.join(line.split('//', 1)[0] for line in (ROOT / 'mod' / name).read_text().splitlines())


class Dlc5Case(GSCRunner):
    def transaction(self, asset, power='on', saved=None, **cfg):
        saved = saved or saved_state(asset, power)
        tuple_ = saved['launch']
        return self.run_gsc(op='transaction', world=dlc5_world(asset, **cfg), state=saved,
                            keys={'sq_ready': '1', 'sq_intent': 'resume', 'mapname': asset},
                            launch_dvars={'ui_gametype': tuple_['mode'],
                                          'ui_zm_mapstartlocation': tuple_['location']})

    # One check per map: the row's own effect is in the world, the base ran
    # exactly once, and nothing failed. Raises AssertionError otherwise, so a
    # mutant can show that this very check turns red.
    def check(self, asset, out):
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(out['extension_id'], 'dlc5', out)
        unsupported = out['report']['unsupported']
        self.assertEqual([k for k in unsupported if k.startswith(FAILURES)], [], unsupported)
        mod, game = primitives(out)
        self.assertEqual(mod, MOD_PRIMITIVE[asset], out['calls'])
        self.assertEqual(mod + game, 1, out['calls'])
        world = out['dlc5']
        self.assertEqual(world['power_on'], 1)
        # Switch dressing the row does not replay is named once power ran.
        self.assertEqual('dlc5-cosmetic-not-replayed:' + asset in unsupported, asset in COSMETIC, unsupported)
        if asset in AUTO:
            self.assertIn('dlc5-power-automatic:' + asset, unsupported)
            self.assertNotIn('power', out['report']['restored'])
            self.assertEqual(world['entities'], {})
            return
        self.assertIn('power', out['report']['restored'])
        self.assertTrue(set(world['entities'].values()) == {'deleted'}, world)
        getattr(self, 'tail_' + asset, lambda out: None)(out)

    def tail_zm_asylum(self, out):
        world = out['dlc5']
        self.assertEqual(world['flags'], {'electric_switch_used': 1})
        self.assertEqual(world['traps'], [1, 1])
        self.assertEqual(world['bumps'], [['switch_door_trig', 0], ['switch_door_trig', 0], ['other_door', 1]])
        notifies = [c[1] for c in named(out, 'level_notify')]
        self.assertEqual(notifies, ['switch_flipped', 'master_switch_activated', 'sleight_on',
                                    'revive_on', 'doubletap_on', 'juggernog_on'])
        self.assertIn(['exploder', 101], out['calls'])

    def tail_zm_factory(self, out):
        zones = out['dlc5']['zones']
        for name in ('outside_east_zone', 'outside_west_zone', 'outside_south_zone'):
            self.assertEqual(zones[name]['enabled'], 1, name)
        self.assertEqual(zones['outside_east_zone']['adjacent'], {'outside_south_zone': 1})
        self.assertEqual(zones['outside_south_zone']['adjacent'], {'outside_east_zone': 1})
        # One way, as the map: the south zone does not lead back west.
        self.assertEqual(zones['outside_west_zone']['adjacent'], {'outside_south_zone': 1})
        self.assertIn(['exploder', 600], out['calls'])

    def tail_zm_temple(self, out):
        self.assertEqual(out['dlc5']['flags'], {'left_switch_pulled': 1, 'right_switch_pulled': 1,
                                                'left_switch_done': 1, 'right_switch_done': 1})
        self.assertEqual(named(out, 'dlc5_map_primitive'), [['dlc5_map_primitive', 'chain']])

    def tail_zm_pentagon(self, out):
        self.assertEqual(out['calls'].count(['flag_set', 'power_on']), 1)
        self.assertEqual(named(out, 'dlc5_map_primitive'), [['dlc5_map_primitive', 'listener']])

    # Five with its power_on listener dead: no primitive ran, so the readback
    # names the field only the primitive writes and power is not claimed.
    def check_dead_five(self, out):
        self.assertEqual(primitives(out), (0, 0), out['calls'])
        self.assertIn('dlc5-tail-readback-failed:zm_pentagon:power_local_doors_globally',
                      out['report']['unsupported'])
        self.assertNotIn('power', out['report']['restored'])

    def mutated(self, file, old, new, request):
        self.assertEqual((ROOT / 'mod' / file).read_text().count(old), 1, 'mutation fragment drifted: ' + old)
        env = dict(os.environ, SQ_OFFLINE_MUTATION=json.dumps({'file': file, 'old': old, 'new': new}))
        previous = self.node
        self.node = subprocess.Popen(['node', str(ROOT / 'tools/lib/gsc_offline.js')],
                                     stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True, env=env)
        try:
            return request()
        finally:
            self.node.stdin.close()
            self.node.wait(timeout=10)
            self.node.stdout.close()
            self.node = previous


class Dlc5TableTests(Dlc5Case):
    VERBS = {'delete': 2, 'notify': 2, 'flag': 2, 'frame': 1, 'exploder': 2, 'connect': 4,
             'available': 2, 'unbump': 2}

    def rows(self):
        return self.run_gsc(op='dlc5_rows')['result']

    def test_one_row_per_dlc5_map(self):
        rows = self.rows()
        self.assertEqual(sorted(r['asset'] for r in rows), sorted(ASSETS))
        for row in rows:
            with self.subTest(asset=row['asset']):
                self.assertIn(row['power'], ('auto', 'primitive', 'flags'))
                self.assertEqual(bool(row['flags']), row['power'] == 'flags')
                # A switchless map has no tail; every switch has one.
                self.assertEqual(not row['tail'], row['power'] == 'auto', row)
                self.assertEqual(row['asset'] in AUTO, row['power'] == 'auto')
                self.assertIn(row['machines'], ('listener', 'tail', 'fixed', 'random'))
                self.assertTrue(row['entities'], 'every row names its own state')
                for op in row['tail']:
                    words = op.split(' ')
                    self.assertEqual(len(words), self.VERBS.get(words[0]), op)

    def test_no_row_sets_power_by_itself(self):
        # The base is the stock primitive (or a switch's own flag on a "flags"
        # row); a tail op that set power_on would be a second application.
        for row in self.rows():
            for op in row['tail']:
                self.assertNotIn('power_on', op, row['asset'])
            if row['power'] == 'flags':
                self.assertEqual(row['flags'] == ['power_on'], row['asset'] == 'zm_pentagon')

    def test_registry_routes_the_nine_assets_to_the_one_extension(self):
        source = code('_savequit_registry.gsc')
        routed = re.findall(r'entry\(rows, "dlc5", "([^"]+)", "zclassic", "([^"]+)", '
                            r'scripts\\zm\\_savequit_dlc5::register\);', source)
        standard = re.findall(r'entry\(rows, "dlc5", "([^"]+)", "zstandard", "([^"]+)", '
                              r'scripts\\zm\\_savequit_dlc5::register\);', source)
        # T6Requiem 2.4+ launches DLC5 in zstandard: every asset, location open.
        self.assertEqual(sorted(standard), sorted((a, '*') for a in ASSETS))
        self.assertEqual(sorted(a for a, _ in routed), sorted(ASSETS))
        # Only the measured tuple pins its location (dlc5.md).
        self.assertEqual([a for a, loc in routed if loc != '*'], ['zm_factory'])
        self.assertEqual(dict(routed)['zm_factory'], 'factory')
        family = re.findall(r'family\(rows, "dlc5", "([^"]+)", ([01])\);', source)
        self.assertEqual(sorted(family), sorted((a, '1') for a in ASSETS))

    def test_only_the_power_module_names_the_stock_primitive(self):
        hits = {p.name: code(p.name).count('turn_power_on_and_open_doors')
                for p in (ROOT / 'mod').glob('*.gsc')}
        self.assertEqual({k: v for k, v in hits.items() if v}, {'_savequit_power.gsc': 1})
        self.assertEqual(code(ADAPTER_GSC).count('scripts\\zm\\_savequit_power::primitive()'), 1)
        for token in ('_savequit_power::', 'turn_power_on', 'flag_set'):
            self.assertNotIn(token, code(ROWS_GSC))


class Dlc5RowTests(Dlc5Case):
    def test_each_dlc5_tuple_selects_the_one_extension(self):
        for asset in ASSETS:
            with self.subTest(asset=asset):
                out = self.transaction(asset)
                self.assertEqual((out['extension_selected'], out['extension_id']), (1, 'dlc5'), out)
                location = 'factory' if asset == 'zm_factory' else '*'
                self.assertEqual(out['extension_key'], asset + '/zclassic/' + location)
                self.assertNotIn('map-extension-absent:' + asset, out['report']['unsupported'])
                self.assertTrue(out['core_only'])

    def test_each_dlc5_asset_in_zstandard_selects_the_one_extension(self):
        for asset in ASSETS:
            with self.subTest(asset=asset):
                out = self.transaction(asset, saved=saved_state(asset, mode='zstandard', location='default'))
                self.assertEqual((out['extension_selected'], out['extension_id']), (1, 'dlc5'), out)
                self.assertEqual(out['extension_key'], asset + '/zstandard/*')
                self.assertNotIn('map-extension-absent:' + asset, out['report']['unsupported'])
                self.check(asset, out)

    def test_each_row_completes_its_map(self):
        for asset in ASSETS:
            with self.subTest(asset=asset):
                self.check(asset, self.transaction(asset))

    def test_switchless_maps_replay_nothing_in_either_order(self):
        # Stock order: their thread ran 2 s before the gate. Unmeasured order
        # (research/map-families.md, Unverified): the gate comes first and
        # the map's own call lands after the restore. One call either way.
        for asset in AUTO:
            for early in (False, True):
                with self.subTest(asset=asset, early_gate=early):
                    self.check(asset, self.transaction(asset, early_gate=early))

    def test_each_row_names_its_private_state(self):
        expected = {
            'zm_prototype': ['cabinet'], 'zm_asylum': ['box-location'],
            'zm_sumpf': ['zipline', 'hut-reveal'], 'zm_factory': ['teleporters', 'pack-door'],
            'zm_theater': ['teleporter'], 'zm_pentagon': ['elevators', 'thief-rounds', 'defcon', 'trap-pieces'],
            'zm_cosmodrome': ['landers', 'rocket', 'power-cells'],
            'zm_temple': ['minecart', 'geysers', 'maze'], 'zm_moon': ['airlocks', 'excavators', 'no-mans-land']}
        random = {'zm_sumpf', 'zm_temple', 'zm_moon'}
        for asset in ASSETS:
            with self.subTest(asset=asset):
                out = self.transaction(asset)
                unsupported = out['report']['unsupported']
                prefix = 'dlc5-private-state-unobserved:' + asset + ':'
                self.assertEqual([k[len(prefix):] for k in unsupported if k.startswith(prefix)], expected[asset])
                self.assertEqual('dlc5-machine-layout-redrawn:' + asset in unsupported, asset in random)
                self.assertIn('map-private-state-unobserved:' + asset, unsupported)
                # Named before the first mutation, not patched in after apply.
                planned = out['plan']['report']['unsupported']
                self.assertTrue(set(k for k in unsupported if k.startswith(prefix)) <= set(planned))

    def test_saved_off_mutates_nothing(self):
        for asset in ASSETS:
            with self.subTest(asset=asset):
                out = self.transaction(asset, power='off')
                self.assertEqual(out['steps'][0], ['map_start', 1], out)
                self.assertEqual(named(out, 'generic_power_on'), [])
                self.assertEqual(named(out, 'dlc5_delete'), [])
                self.assertNotIn('power', out['report']['restored'])

    def test_capture_stays_the_generic_switch(self):
        for asset, live in (('zm_factory', 0), ('zm_moon', 1)):
            with self.subTest(asset=asset):
                tuple_ = launch(asset)
                out = self.run_gsc(op='capture', world=dlc5_world(asset, power_on=live), keys={'sq_ready': '1'},
                                   launch_dvars={'ui_gametype': tuple_['mode'],
                                                 'ui_zm_mapstartlocation': tuple_['location']})
                self.assertEqual(out['result']['power'], generic('on' if live else 'off'), out)


class Dlc5RefusalTests(Dlc5Case):
    def test_an_unmatched_tuple_falls_back_to_the_generic_core_and_is_named(self):
        for asset, tuple_ in (('zm_factory', dict(mode='zgrief')),
                              ('zm_factory', dict(location='other')),
                              ('zm_moon', dict(mode='zgrief'))):
            with self.subTest(asset=asset, tuple=tuple_):
                out = self.transaction(asset, saved=saved_state(asset, **tuple_))
                self.assertEqual(out['steps'][0], ['map_start', 1], out)
                self.assertIsNone(out['extension_selected'])
                unsupported = out['report']['unsupported']
                self.assertEqual([k for k in unsupported if k.startswith('refused:')], ['refused:dlc5:' + asset])
                self.assertIn('map-extension-absent:' + asset, unsupported)
                # The generic switch: the base alone, named as such; no tail.
                self.assertEqual(primitives(out)[0], 1)
                self.assertIn('power-generic-flag:' + asset, unsupported)
                self.assertEqual(named(out, 'dlc5_delete'), [])
                self.assertFalse([k for k in unsupported if k.startswith('dlc5-')], unsupported)

    def test_a_map_outside_the_table_is_not_refused_as_dlc5(self):
        out = self.run_gsc(op='transaction', world=dict(dlc5_world('zm_factory'), map='zm_custom_test', dlc5=None),
                           state=saved_state('zm_custom_test', location='default'),
                           keys={'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_custom_test'},
                           launch_dvars={'ui_gametype': 'zclassic', 'ui_zm_mapstartlocation': 'default'})
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertFalse([k for k in out['report']['unsupported'] if 'dlc5' in k], out['report'])

    def test_a_missing_tail_target_skips_the_whole_tail_and_keeps_power(self):
        out = self.transaction('zm_factory', missing=['use_power_switch'])
        unsupported = out['report']['unsupported']
        self.assertIn('dlc5-tail-not-ready:zm_factory:delete use_power_switch', unsupported)
        self.assertEqual(primitives(out), (1, 0))
        self.assertEqual(named(out, 'connect_zones'), [])
        self.assertNotIn(['exploder', 600], out['calls'])
        self.assertNotIn('power', out['report']['restored'])
        out = self.transaction('zm_factory', no_zones=True)
        self.assertIn('dlc5-tail-not-ready:zm_factory:connect outside_east_zone outside_south_zone 0',
                      out['report']['unsupported'])
        out = self.transaction('zm_asylum', no_flags=['electric_switch_used'])
        self.assertIn('dlc5-tail-not-ready:zm_asylum:flag electric_switch_used', out['report']['unsupported'])
        self.assertEqual(named(out, 'level_notify'), [])

    def test_a_missing_switch_flag_falls_back_to_the_named_generic_switch(self):
        out = self.transaction('zm_temple', no_flags=['left_switch_pulled'])
        unsupported = out['report']['unsupported']
        self.assertIn('dlc5-power-not-ready:zm_temple:flag left_switch_pulled', unsupported)
        self.assertIn('power-generic-flag:zm_temple', unsupported)
        self.assertEqual(named(out, 'dlc5_delete'), [])

    def test_power_already_on_is_named_and_not_completed(self):
        out = self.transaction('zm_theater', power_on=1)
        self.assertIn('dlc5-power-live-on:zm_theater', out['report']['unsupported'])
        self.assertEqual(primitives(out), (0, 0))
        self.assertEqual(out['dlc5']['entities'], {'use_elec_switch': 'live'})
        self.assertNotIn('power', out['report']['restored'])

    def test_a_listener_that_never_raises_power_is_a_named_readback_failure(self):
        out = self.transaction('zm_temple', chain_dead=True)
        self.assertIn('dlc5-tail-readback-failed:zm_temple:power_on', out['report']['unsupported'])
        self.assertNotIn('power', out['report']['restored'])

    def test_a_five_listener_that_never_runs_the_primitive_is_a_named_readback_failure(self):
        # Five's row sets power_on itself, so power_on proves nothing: the
        # readback needs the field only the stock primitive writes.
        self.check_dead_five(self.transaction('zm_pentagon', chain_dead=True))
        # The listener alive, the same readback is green.
        self.check('zm_pentagon', self.transaction('zm_pentagon'))


class Dlc5NoDoubleTests(Dlc5Case):
    def test_restore_plus_every_live_switch_pressed_runs_the_primitive_once(self):
        for asset in ASSETS:
            for early in ((False, True) if asset in AUTO else (False,)):
                with self.subTest(asset=asset, early_gate=early):
                    out = self.transaction(asset, press=True, early_gate=early)
                    self.check(asset, out)
                    self.assertEqual(named(out, 'dlc5_press'), [], 'a switch survived the restore')


def mutant_rows():
    """Per map: (fragment of the table that IS the row's own work, the same
    row without it). A switch row loses its tail, a switchless row its
    automatic ownership of power."""
    lines = (ROOT / 'mod' / ROWS_GSC).read_text().splitlines()
    out = {}
    for asset, start in (('zm_asylum', 'r.tail = "notify switch_flipped;'),
                         ('zm_factory', 'r.tail = "frame;exploder 600;'),
                         ('zm_temple', 'r.tail = "delete power_trigger_left;')):
        line = next(x for x in lines if x.strip().startswith(start))
        out[asset] = (line, '    r.tail = "";')
    for asset, name, power, flags in (('zm_theater', 'Kino der Toten', 'primitive', ''),
                                      ('zm_pentagon', 'Five', 'flags', 'power_on'),
                                      ('zm_cosmodrome', 'Ascension', 'primitive', ''),
                                      ('zm_moon', 'Moon', 'primitive', '')):
        frag = f'"{asset}", "{name}", "{power}", "{flags}");\n    r.tail = "delete use_elec_switch";'
        out[asset] = (frag, frag.replace('r.tail = "delete use_elec_switch";', 'r.tail = "";'))
    for asset, name in (('zm_prototype', 'Nacht der Untoten'), ('zm_sumpf', 'Shi No Numa')):
        frag = f'"{asset}", "{name}", "auto", "");'
        out[asset] = (frag, frag.replace('"auto"', '"primitive"'))
    return out


class Dlc5RowBiteTests(Dlc5Case):
    """Remove one row's own work: that map's check must turn red."""

    def test_without_its_own_work_each_map_check_fails(self):
        mutants = mutant_rows()
        self.assertEqual(sorted(mutants), sorted(ASSETS))
        for asset, (old, new) in sorted(mutants.items()):
            with self.subTest(asset=asset):
                # The restore alone, no player: what the row left in place.
                early = asset in AUTO
                out = self.mutated(ROWS_GSC, old, new,
                                   lambda: self.transaction(asset, early_gate=early))
                with self.assertRaises(AssertionError):
                    self.check(asset, out)

    def test_without_any_single_op_the_map_check_fails(self):
        # Every op of a multi-op tail is observed by its map's check, except
        # `frame` (network-frame spacing, no readable effect). One-op tails are
        # the whole-tail case above.
        lines = (ROOT / 'mod' / ROWS_GSC).read_text().splitlines()
        rows = {r['asset']: r for r in self.run_gsc(op='dlc5_rows')['result']}
        count = 0
        for asset, row in sorted(rows.items()):
            if len(row['tail']) < 2:
                continue
            line = next(x for x in lines if x.strip() == 'r.tail = "' + ';'.join(row['tail']) + '";')
            for i, op in enumerate(row['tail']):
                if op == 'frame':
                    continue
                kept = row['tail'][:i] + row['tail'][i + 1:]
                with self.subTest(asset=asset, op=op):
                    out = self.mutated(ROWS_GSC, line, '    r.tail = "' + ';'.join(kept) + '";',
                                       lambda: self.transaction(asset))
                    with self.assertRaises(AssertionError):
                        self.check(asset, out)
                    count += 1
        # Verrueckt 11, Der Riese 4, Shangri-La 2.
        self.assertEqual(count, 17)

    def test_without_the_row_the_map_falls_back_and_is_named(self):
        old = 'r = row(t, "zm_theater", "Kino der Toten", "primitive", "");'
        out = self.mutated(ROWS_GSC, old, 'r = spawnstruct();', lambda: self.transaction('zm_theater'))
        self.assertIsNone(out['extension_selected'])
        self.assertIn('refused:dlc5:zm_theater', out['report']['unsupported'])

    def test_without_the_family_row_the_fallback_is_silent(self):
        old = '    family(rows, "dlc5", "zm_factory", 1);\n'
        out = self.mutated('_savequit_registry.gsc', old, '',
                           lambda: self.transaction('zm_factory', saved=saved_state('zm_factory', mode='zgrief')))
        self.assertNotIn('refused:dlc5:zm_factory', out['report']['unsupported'])

    def test_without_the_flags_readback_a_dead_five_listener_is_claimed_restored(self):
        # The readback of a "flags" row is what catches Five's dead listener.
        out = self.mutated(ADAPTER_GSC, '    if (row.power == "flags")\n', '    if (0)\n',
                           lambda: self.transaction('zm_pentagon', chain_dead=True))
        self.assertIn('power', out['report']['restored'])
        with self.assertRaises(AssertionError):
            self.check_dead_five(out)

    def test_without_the_cosmetic_label_the_map_check_fails(self):
        out = self.mutated(ADAPTER_GSC, '    if (row.cosmetic.size) unsupported', '    if (0) unsupported',
                           lambda: self.transaction('zm_moon'))
        with self.assertRaises(AssertionError):
            self.check('zm_moon', out)


class Dlc5NoDoubleMutationTests(Dlc5Case):
    """A row that doubled the base would show a second primitive call."""

    MUTANTS = {
        # Five's listener calls the primitive itself (zm_pentagon.gsc:306).
        'zm_pentagon': ('"zm_pentagon", "Five", "flags", "power_on");',
                        '"zm_pentagon", "Five", "primitive", "power_on");'),
        # Shangri-La's chain calls it once both levers are done (:79-85).
        'zm_temple': ('"zm_temple", "Shangri-La", "flags", "left_switch_pulled;right_switch_pulled");',
                      '"zm_temple", "Shangri-La", "primitive", "left_switch_pulled;right_switch_pulled");'),
        # Nacht's round-logic thread calls it (zm_prototype.gsc:68-70).
        'zm_prototype': ('"zm_prototype", "Nacht der Untoten", "auto", "");',
                         '"zm_prototype", "Nacht der Untoten", "primitive", "");'),
        # A Kino switch left alive: the player's press runs it a second time.
        'zm_theater': ('"zm_theater", "Kino der Toten", "primitive", "");\n    r.tail = "delete use_elec_switch";',
                       '"zm_theater", "Kino der Toten", "primitive", "");\n    r.tail = "";'),
    }

    def test_each_doubling_mutant_counts_two_primitives(self):
        for asset, (old, new) in self.MUTANTS.items():
            with self.subTest(asset=asset):
                out = self.mutated(ROWS_GSC, old, new,
                                   lambda: self.transaction(asset, press=True, early_gate=asset in AUTO))
                self.assertEqual(sum(primitives(out)), 2, out['calls'])

    def test_the_primitive_called_directly_by_the_adapter_is_caught(self):
        old = '        scripts\\zm\\_savequit_power::primitive();\n'
        new = old + '        maps\\mp\\zombies\\_zm_game_module::turn_power_on_and_open_doors();\n'
        out = self.mutated(ADAPTER_GSC, old, new, lambda: self.transaction('zm_moon'))
        self.assertEqual(primitives(out)[0], 2)
        with self.assertRaises(AssertionError):
            self.check('zm_moon', out)
