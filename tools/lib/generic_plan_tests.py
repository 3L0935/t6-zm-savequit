"""Core-only capability planning and the static extension registry.

Design authority: research/generic-core-design.md sections 3.1, 4, 5 and 7
stage 4. These tests execute the real GSC planner and adapters through the
offline runner; they are not device acceptance.
"""
from gsc_testkit import GSCRunner, restore_state, restore_world

CUSTOM = {'asset': 'zm_custom_test', 'mode': 'zclassic', 'location': 'transit'}

DOOR = 'OnGasDoorGar@-483500_-749300_-1500'
DEBRIS = 'junk@100_100_100'


class GenericPlanTests(GSCRunner):
    def saved(self, **changes):
        fields = dict(
            map='zm_custom_test', launch=CUSTOM,
            weapons=[{'id': 'custom_rifle_zm', 'clip': 9, 'reserve': 40, 'upgrade': 1},
                     None, None],
            perks=['specialty_custom'], equipment=['custom_equip_zm'],
            doors=[DOOR], debris=[DEBRIS],
            power={'model': 'custom.generator', 'version': 1,
                   'data': {'state': 'on'}},
            craftables={'custom_machine': True},
            buildables={'tables': [{'id': 'custom_bench@0_0_0', 'state': 'complete',
                                    'counts': {'custom_part': 1}}], 'carried': []},
            deployed={'items': [{'equipment': 'custom_turret_zm', 'owner': '2',
                                 'zone': 'custom_zone', 'origin': [1, 2, 3],
                                 'angles': [0, 0, 0], 'parent': 'world'}]},
            wonder_quest={'custom_step': True})
        fields.update(changes)
        return restore_state(**fields)

    def live(self, **changes):
        value = restore_world()
        value['map'] = 'zm_custom_test'
        value['primary_ids'] = ['custom_rifle_zm']
        value['level']['zombie_equipment_list'] = {'custom_equip_zm': 1}
        value['player']['origin'] = [10, 20, 30]
        value['player']['angles'] = [0, 0, 0]
        value.update(changes)
        return value

    def transaction(self, saved=None, world=None, intent='resume', **extra):
        launch = (saved or self.saved())['launch']
        request = dict(op='transaction', world=world or self.live(),
                       state=saved or self.saved(),
                       keys={'sq_ready': '1', 'sq_intent': intent,
                             'mapname': (world or self.live())['map']},
                       launch_dvars={'ui_gametype': launch['mode'],
                                     'ui_zm_mapstartlocation': launch['location']})
        request.update(extra)
        return self.run_gsc(**request)

    def test_unknown_map_restores_core_and_names_every_omission(self):
        out = self.transaction()
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(out['error'], '')
        self.assertFalse(out['exits'])
        report = out['report']
        for entry in ('round', 'scoreboard', 'weapons', 'perks', 'equipment'):
            self.assertIn(entry, report['restored'])
        self.assertIn('door:' + DOOR, report['restored'])
        self.assertIn('debris:' + DEBRIS, report['restored'])
        # Named capability omissions: nothing unsupported is mutated.
        self.assertIn('map-extension-absent:zm_custom_test', report['unsupported'])
        self.assertIn('power-unrecognized:custom.generator', report['unsupported'])
        self.assertIn('craftable:custom_machine', report['unsupported'])
        self.assertIn('position-world-unproven', report['unsupported'])
        self.assertIn('character', report['unsupported'])
        # The unsupported payloads stay in the report as retained data.
        self.assertIn('power:custom.generator', report['retained'])
        self.assertIn('buildables', report['retained'])
        self.assertIn('deployed', report['retained'])
        self.assertIn('wonder-quest', report['retained'])
        self.assertIn('position', report['retained'])
        # ...and the next capture carries that map-owned payload forward instead
        # of replacing it with the empty live observations of a core-only map.
        saved = self.saved()
        for field in ('power', 'craftables', 'buildables', 'deployed', 'wonder_quest'):
            self.assertEqual(out['after'][field], saved[field], field)
        forbidden = ('stock_power', 'stock_build', 'stock_place_callback',
                     'stock_take_piece', 'adapter_power', 'adapter_craftables')
        self.assertEqual([c for c in out['calls'] if c[0] in forbidden], [])
        # Supported player state actually applied.
        self.assertEqual(out['after']['points'], self.saved()['points'])
        self.assertEqual(out['after']['weapons'][0]['id'], 'custom_rifle_zm')
        self.assertEqual(out['after']['weapons'][0]['clip'], 9)
        self.assertIn('specialty_custom', out['after']['perks'])
        self.assertIn('custom_equip_zm', out['after']['equipment'])

    def test_missing_stock_registries_keep_custom_asset_ids(self):
        # A custom map need not ship level.zombie_weapons: core replay keeps the
        # saved id verbatim instead of requiring a stock allowlist.
        world = self.live()
        world['level'].pop('zombie_weapons', None)
        world['level'].pop('zombie_weapons_upgraded', None)
        out = self.transaction(world=world)
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(out['after']['weapons'][0]['id'], 'custom_rifle_zm')
        self.assertIn(['giveweapon', 'custom_rifle_zm'], out['calls'])

    def test_recognized_doors_and_debris_replay_once(self):
        out = self.transaction()
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual([c[1] for c in out['calls'] if c[0] == 'trigger_off'], ['g1', 'g1'])
        self.assertEqual(len([c for c in out['calls'] if c[0] == 'notify' and c[1] == 'debris']), 1)
        self.assertIn('door:' + DOOR, out['report']['restored'])
        self.assertIn('debris:' + DEBRIS, out['report']['restored'])

    def test_unknown_power_is_skipped_by_name_without_mutation(self):
        out = self.transaction()
        self.assertIn('power-unrecognized:custom.generator', out['report']['unsupported'])
        self.assertIn('power:custom.generator', out['report']['retained'])
        self.assertFalse([c for c in out['calls'] if 'power' in c[0]])

    def test_registry_absent_falls_back_to_core_without_map_mutation(self):
        launch = {'asset': 'zm_transit', 'mode': 'zclassic', 'location': 'transit'}
        saved = restore_state(launch=launch, doors=[], debris=[])
        world = restore_world()
        world['primary_ids'] = ['ak74u_zm', 'm1911_zm']
        world['player']['held'] = ['knife_zm']
        world['level']['zombie_equipment_list'] = {'riotshield_zm': 1}
        out = self.transaction(saved=saved, world=world, registry_absent=True)
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertIn('map-extension-absent:zm_transit', out['report']['unsupported'])
        self.assertIn('power-unrecognized:transit.switch', out['report']['unsupported'])
        self.assertEqual([c for c in out['calls']
                          if c[0] in ('stock_power', 'stock_build', 'stock_place_callback',
                                      'stock_take_piece', 'adapter_power')], [])
        self.assertEqual(out['after']['points'], saved['points'])

    def test_custom_debris_callback_is_retained_not_invoked(self):
        world = self.live()
        world['level']['custom_debris_function'] = 'custom_debris'
        out = self.transaction(world=world)
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertIn('debris-protocol-unsupported:' + DEBRIS, out['report']['unsupported'])
        self.assertIn('debris:' + DEBRIS, out['report']['retained'])
        self.assertNotIn('debris:' + DEBRIS, out['report']['restored'])
        self.assertEqual([c for c in out['calls'] if c[0] == 'notify' and c[1] == 'debris'], [])

    def test_position_on_unknown_map_retains_the_launch_position(self):
        out = self.transaction()
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertIn('position-world-unproven', out['report']['unsupported'])
        self.assertIn('position', out['report']['retained'])
        self.assertNotIn('position', out['report']['restored'])
        # The recorded launch position is kept; the saved origin is not applied.
        self.assertEqual(out['after']['origin'], [10, 20, 30])
        self.assertNotIn(['setorigin', [-4835.125, -7493.5, -15]], out['calls'])

    def test_unknown_power_observation_is_named_even_when_empty(self):
        # A save produced on a map with no power provider carries `power: {}`.
        # Unknown is not off: the report must still name the observation gap.
        out = self.transaction(saved=self.saved(power={}))
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertIn('power-unobserved:zm_custom_test', out['report']['unsupported'])
        self.assertNotIn('power:unknown', out['report']['retained'])
        self.assertFalse([c for c in out['calls'] if 'power' in c[0]])

    def test_debris_apply_failure_is_terminal_not_a_reported_restore(self):
        # A debris that refuses to clear at apply time is an unexpected failure:
        # the report must not claim it, and the level must not resume half-applied.
        world = self.live()
        world['fail_debris'] = True
        out = self.transaction(world=world)
        self.assertTrue(out['suspended'])
        self.assertEqual(out['exits'], ['exitlevel'])
        self.assertEqual(out['retry'], 0)
        self.assertEqual(out['steps'], [])
        self.assertIn('rollback forbidden', '\n'.join(out['trace']))
        self.assertNotIn('debris:' + DEBRIS, (out.get('report') or {}).get('restored', []))

    def test_door_readback_failure_is_terminal(self):
        # The trigger stays closed even after the script wrote the flag: only the
        # readback can notice, and it must abort instead of resuming.
        world = self.live()
        world['fail_door_open'] = True
        out = self.transaction(world=world)
        self.assertTrue(out['suspended'])
        self.assertEqual(out['exits'], ['exitlevel'])
        self.assertEqual(out['retry'], 0)
        self.assertEqual(out['steps'], [])
        self.assertIn('rollback forbidden', '\n'.join(out['trace']))
        self.assertNotIn('door:' + DOOR, (out.get('report') or {}).get('restored', []))

    def test_extension_selection_retries_when_launch_dvars_arrive_late(self):
        # `arm()` runs before ui_gametype/ui_zm_mapstartlocation may be readable
        # on the port. Selecting once there must not lose the extension: the
        # first adapter use retries and the map still gets its owned replay.
        saved = restore_state()
        world = restore_world()
        world['primary_ids'] = ['ak74u_zm', 'm1911_zm']
        world['level']['zombie_equipment_list'] = {'riotshield_zm': 1}
        world['player']['held'] = ['knife_zm']
        out = self.transaction(
            saved=saved, world=world,
            absent_at_arm=['ui_gametype', 'ui_zm_mapstartlocation'])
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(out['error'], '')
        self.assertNotIn('map-extension-absent:zm_transit', out['report']['unsupported'])
        self.assertIn('power-conformant', out['report']['restored'])

    def test_a_different_live_tuple_uses_no_other_save(self):
        saved = self.saved()
        world = self.live()
        launch = {'asset': 'zm_custom_test', 'mode': 'zstandard', 'location': 'other'}
        out = self.transaction(saved=saved, world=world,
                               launch_dvars={'ui_gametype': launch['mode'],
                                             'ui_zm_mapstartlocation': launch['location']})
        self.assertEqual(out['steps'][0], ['map_start', 0], out)
        self.assertIn('no committed save', out['error'])
        self.assertEqual(out['calls'], [])
        self.assertEqual(out['initial'], out['after'])
        self.assertFalse(out['exits'])
