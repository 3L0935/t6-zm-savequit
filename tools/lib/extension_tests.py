"""Stage 5: TranZit and Nuketown are registered extensions, not core branches.

Design authority: research/generic-core-design.md sections 2, 3.1, 6 and 7
stage 5. These tests execute the real GSC registry, extensions and planner
through the offline runner. They are not device acceptance.

The matrix under test:
  * the same saved fixture gains ONLY the extension's capabilities when its
    measured tuple owns a row;
  * an absent extension keeps every map-owned payload opaque and mutates
    nothing;
  * a payload revision conflict is refused before the first mutation;
  * power has exactly one owner on both paths;
  * every measured tuple (Green Run bus, Town, Farm, Bus Depot, Nuketown)
    still selects its extension, so the migration cannot silently drop one.
"""
from gsc_testkit import GSCRunner, restore_state, restore_world, nuketown_machines

DOOR = 'OnGasDoorGar@-483500_-749300_-1500'

TRANSIT = {'asset': 'zm_transit', 'mode': 'zclassic', 'location': 'transit'}
TRANSIT_SURVIVAL = [
    {'asset': 'zm_transit', 'mode': 'zstandard', 'location': 'transit'},
    {'asset': 'zm_transit', 'mode': 'zstandard', 'location': 'town'},
    {'asset': 'zm_transit', 'mode': 'zstandard', 'location': 'farm'},
]
DINER = {'asset': 'zm_transit', 'mode': 'zstandard', 'location': 'diner'}
NUKETOWN = {'asset': 'zm_nuked', 'mode': 'zstandard', 'location': 'nuked'}


def transit_world():
    value = restore_world()
    value['primary_ids'] = ['ak74u_zm', 'm1911_zm']
    value['level']['zombie_equipment_list'] = {'riotshield_zm': 1}
    value['player']['held'] = ['knife_zm']
    value['power_lab'] = True
    return value


def survival_world():
    value = transit_world()
    value.pop('power_lab')
    value['gametype'] = 'zstandard'
    value['level']['flag'] = {'power_on': 1}
    # Any power observation here is a bug: survival power is not replayed.
    value['forbid_power_access'] = True
    return value


def survival_state(launch):
    saved = restore_state(launch=launch, buildables={'tables': [], 'carried': []},
                          power={'model': 'transit.always_on', 'version': 1,
                                 'data': {'state': 'on'}},
                          craftables={}, wonder_quest={}, deployed={'items': []},
                          doors=[], debris=[])
    saved['weapons'][0]['upgrade'] = 0
    return saved


def nuketown_state(**changes):
    fields = dict(map='zm_nuked', launch=NUKETOWN,
                  buildables={'tables': [], 'carried': []}, power={},
                  doors=[], debris=[])
    fields.update(changes)
    saved = restore_state(**fields)
    saved['weapons'][0]['upgrade'] = 0
    return saved


def nuketown_world(debris=None):
    value = restore_world()
    value['map'] = 'zm_nuked'
    value['gametype'] = 'zstandard'
    value['primary_ids'] = ['ak74u_zm', 'm1911_zm']
    value['level']['zombie_weapons'] = {'ak74u_zm': 1, 'm1911_zm': 1}
    value['level']['zombie_melee_weapon_list'] = {
        'knife_zm': 'knife_zm', 'bowie_knife_zm': 'bowie_knife_zm',
        'tazer_knuckles_zm': 'tazer_knuckles_zm'}
    value['level']['zombie_melee_weapon_player_init'] = 'knife_zm'
    value['level']['zombie_equipment_list'] = {'riotshield_zm': 1}
    if debris is not None:
        value['debris'] = debris
    value['nuketown'] = nuketown_machines()
    return value


class ExtensionMigrationTests(GSCRunner):
    def transaction(self, saved, world, launch=None, **extra):
        launch = launch or saved['launch']
        request = dict(op='transaction', world=world, state=saved,
                       keys={'sq_ready': '1', 'sq_intent': 'resume',
                             'mapname': world['map']},
                       launch_dvars={'ui_gametype': launch['mode'],
                                     'ui_zm_mapstartlocation': launch['location']})
        request.update(extra)
        return self.run_gsc(**request)

    def test_extension_adds_only_its_own_capabilities_to_the_same_fixture(self):
        # One saved fixture; only the launch tuple changes. On the measured
        # TranZit row the extension replays power; on the unregistered Diner
        # tuple the same save gets the mandatory core alone and names the
        # capability it will not touch. Every core-owned field is identical.
        ext_saved = restore_state(launch=TRANSIT, doors=[DOOR])
        core_saved = restore_state(launch=DINER, doors=[DOOR])
        for saved in (ext_saved, core_saved):
            saved['power'] = {'model': 'transit.switch', 'version': 1,
                              'data': {'state': 'built_on'}}
        extension = self.transaction(ext_saved, transit_world())
        core = self.transaction(core_saved, transit_world())
        world_origin = transit_world()['player']['origin']

        self.assertEqual(extension['steps'][0], ['map_start', 1], extension)
        self.assertEqual(core['steps'][0], ['map_start', 1], core)
        self.assertEqual(extension['extension_selected'], 1)
        self.assertEqual(extension['extension_id'], 'transit')
        self.assertIsNone(core['extension_selected'])

        # Core-owned player state is identical on both paths. Position is the
        # documented exception on the core-only path: the generic probe
        # (_savequit_position) finds no playable volume in this fixture and
        # keeps the engine spawn by name, while the extension relocates.
        for field in ('round', 'points', 'kills', 'downs', 'headshots',
                      'weapons', 'perks', 'equipment'):
            self.assertEqual(extension['after'][field], core['after'][field], field)
        self.assertIn('position-unproven:zone-none', core['report']['unsupported'])
        self.assertNotIn('position', core['report']['retained'])
        self.assertEqual(core['after']['origin'], world_origin)
        self.assertEqual(extension['after']['origin'], ext_saved['origin'])

        self.assertNotIn('map-extension-absent:zm_transit',
                         extension['report']['unsupported'])
        self.assertIn('map-extension-absent:zm_transit',
                      core['report']['unsupported'])
        # The extension's added capability is the stock power replay.
        self.assertIn('stock_power_trigger',
                      [call[0] for call in extension['calls']])
        self.assertNotIn('stock_power_trigger',
                         [call[0] for call in core['calls']])
        self.assertEqual(extension['live_power_on'], 1)
        self.assertEqual(core['live_power_on'], 0)
        # The planned world belongs to the extension on its row, to nobody on
        # the unknown tuple.
        self.assertIn('power', extension['plan']['world'])
        self.assertEqual(core['plan']['world'], [])

    def test_absent_extension_keeps_every_map_payload_opaque(self):
        saved = restore_state(launch=DINER, doors=[], debris=[],
                              craftables={'custom_machine': True},
                              buildables={'tables': [{
                                  'id': 'custom_bench@0_0_0', 'state': 'complete',
                                  'counts': {'custom_part': 1}}], 'carried': []},
                              deployed={'items': [{
                                  'equipment': 'custom_turret_zm', 'owner': '2',
                                  'zone': 'custom_zone', 'origin': [1, 2, 3],
                                  'angles': [0, 0, 0], 'parent': 'world'}]},
                              wonder_quest={'custom_step': True})
        out = self.transaction(saved, transit_world())
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(out['extension_selected'], None)
        report = out['report']
        for key in ('buildables', 'deployed', 'wonder-quest',
                    'craftable:custom_machine'):
            self.assertIn(key, report['retained'])
        for key in ('map-extension-absent:zm_transit',
                    'craftable:custom_machine', 'character'):
            self.assertIn(key, report['unsupported'])
        forbidden = ('take', 'build', 'place', 'built_notify',
                     'stock_power_trigger', 'adapter_power', 'adapter_craftables')
        self.assertEqual([c for c in out['calls'] if c[0] in forbidden], [])
        self.assertEqual(out['after']['points'], saved['points'])

    def test_payload_revision_conflict_is_refused_before_mutation(self):
        # A revision this provider cannot interpret must not be half-applied:
        # validation refuses it, and no player/world call has run.
        saved = restore_state(launch=TRANSIT)
        saved['power'] = {'model': 'transit.switch', 'version': 2,
                          'data': {'state': 'built_on'}}
        out = self.transaction(saved, transit_world())
        self.assertEqual(out['steps'][0], ['map_start', 0], out)
        self.assertIn('power-model-mismatch', out['error'])
        self.assertEqual(out['calls'], [])
        self.assertEqual(out['initial'], out['after'])
        self.assertFalse(out['exits'])

    def test_duplicate_registry_rows_register_the_first_once(self):
        # v1 allows one extension per tuple. Two rows for the same tuple are
        # resolved deterministically by the first positive match and registered
        # once; they never both run.
        saved = restore_state(launch=TRANSIT)
        rows = [{'id': 'transit', 'entrypoint': 'transit', **TRANSIT},
                {'id': 'transit-alias', 'entrypoint': 'transit', **TRANSIT}]
        out = self.transaction(saved, transit_world(), registry_rows=rows)
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(out['extension_selected'], 1)
        self.assertEqual(out['extension_id'], 'transit')
        self.assertEqual(sum(line == 'registry: extension transit'
                             for line in out['trace']), 1, out)
        self.assertNotIn('registry: disagreement', '\n'.join(out['trace']))

    def test_power_has_exactly_one_owner_on_both_paths(self):
        saved = restore_state(launch=TRANSIT)
        saved['power'] = {'model': 'transit.switch', 'version': 1,
                          'data': {'state': 'built_on'}}
        extension = self.transaction(saved, transit_world())
        self.assertEqual(extension['steps'][0], ['map_start', 1], extension)
        self.assertEqual(extension['calls'].count(['generic_power_on']), 0,
                         extension)
        for warning in ('power-generic-flag:', 'power-visual-not-replayed:'):
            self.assertFalse([x for x in extension['report']['unsupported']
                              if x.startswith(warning)], extension)
        self.assertEqual(extension['live_power_on'], 1)

        core_saved = restore_state(launch=DINER)
        core_saved['power'] = saved['power']
        core = self.transaction(core_saved, transit_world())
        self.assertEqual(core['calls'].count(['generic_power_on']), 0, core)
        self.assertIn('power-unrecognized:transit.switch',
                      core['report']['unsupported'])
        self.assertEqual(core['live_power_on'], 0)

    def test_measured_tuples_still_select_their_extension(self):
        cases = [(TRANSIT, 'transit', transit_world(), restore_state(launch=TRANSIT))]
        cases += [(launch, 'transit', survival_world(), survival_state(launch))
                  for launch in TRANSIT_SURVIVAL]
        cases.append((NUKETOWN, 'nuketown', nuketown_world(), nuketown_state()))
        for launch, expected, world, saved in cases:
            with self.subTest(launch=launch):
                out = self.transaction(saved, world, launch=launch)
                self.assertEqual(out['steps'][0], ['map_start', 1], out)
                self.assertEqual(out['extension_selected'], 1, out)
                self.assertEqual(out['extension_id'], expected, out)
                asset = launch['asset']
                self.assertNotIn('map-extension-absent:' + asset,
                                 out['report']['unsupported'], out)
                self.assertFalse(out['exits'], out)

    def test_nuketown_names_its_world_during_planning_not_after_apply(self):
        debris = [{'script_flag': 'nuked_junk', 'origin': [1, 1, 1],
                   'zombie_cost': 1000}]
        saved = nuketown_state(debris=['nuked_junk@100_100_100'])
        out = self.transaction(saved, nuketown_world(debris=debris))
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        planned = out['plan']['report']['unsupported']
        self.assertIn('nuketown-machines', planned)
        self.assertIn('nuketown-debris', planned)
        self.assertNotIn('map-extension-absent:zm_nuked', planned)
        operations = out['operations']
        planning = operations.index('nuketown__report_world')
        self.assertLess(planning, operations.index('restore__sync_perks'))
        self.assertLess(planning, operations.index('restore__apply_restore'))
        self.assertIn('nuketown-machines', out['report']['unsupported'])
        self.assertIn('nuketown-debris', out['report']['unsupported'])


class CoreHasNoMapDependencyTests(GSCRunner):
    # Stage 5 exit: no map-specific dependency survives in the core. The registry
    # is the one place allowed to name a tuple; everything else must route hooks.
    CORE = ('_savequit_core.gsc', '_savequit_generic.gsc', '_savequit_capture.gsc',
            '_savequit_restore.gsc', '_savequit_main.gsc', '_savequit_power.gsc')
    MAP_TOKENS = ('zm_transit', 'zm_nuked', 'zm_highrise', '_savequit_transit',
                  '_savequit_nuketown', '_savequit_highrise', 'transit_',
                  'zm_ccube', '_savequit_ccube', 'electricity_on',
                  'zm_prototype', 'zm_asylum', 'zm_sumpf', 'zm_factory', 'zm_theater',
                  'zm_pentagon', 'zm_cosmodrome', 'zm_temple', 'zm_moon', '_savequit_dlc5')
    # TranZit-owned world replay helpers: invoked only by their owner (design §2).
    OWNER_ONLY = ('_savequit_buildables_plan::', '_savequit_deployed::prepare',
                  '_savequit_deployed::apply', '_savequit_transit_power::')

    def code_lines(self, name):
        from gsc_testkit import ROOT
        path = ROOT / 'mod' / name
        self.assertTrue(path.is_file(), path)  # a missing core file must fail loudly
        return [line.split('//', 1)[0] for line in path.read_text().splitlines()]

    def test_core_code_names_no_map_and_invokes_no_owner_helper(self):
        for name in self.CORE:
            code = '\n'.join(self.code_lines(name))
            with self.subTest(name=name):
                for token in self.MAP_TOKENS + self.OWNER_ONLY:
                    self.assertNotIn(token, code, f'{name}: {token}')

    def test_registry_routes_both_migrated_extensions(self):
        code = '\n'.join(self.code_lines('_savequit_registry.gsc'))
        self.assertEqual(code.count('scripts\\zm\\_savequit_transit::register'), 4)
        self.assertEqual(code.count('scripts\\zm\\_savequit_nuketown::register'), 1)
        self.assertEqual(code.count('scripts\\zm\\_savequit_ccube::register'), 1)
        self.assertEqual(code.count('scripts\\zm\\_savequit_dlc5::register'), 18)

    def test_transit_owns_its_world_replay(self):
        code = '\n'.join(self.code_lines('_savequit_transit.gsc'))
        for helper in ('_savequit_buildables_plan::prepare', '_savequit_buildables_plan::apply',
                       '_savequit_deployed::prepare', '_savequit_deployed::apply',
                       '_savequit_transit_power::replay'):
            self.assertIn(helper, code)
