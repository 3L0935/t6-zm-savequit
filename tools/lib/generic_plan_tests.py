"""Core-only capability planning and the static extension registry.

Design authority: research/generic-core-design.md sections 3.1, 4, 5 and 7
stage 4. These tests execute the real GSC planner and adapters through the
offline runner; they are not device acceptance.
"""
from gsc_testkit import GSCRunner, restore_state, restore_world

def power(state):
    return {'model': 'generic.switch', 'version': 1, 'data': {'state': state}}


CUSTOM = {'asset': 'zm_custom_test', 'mode': 'zclassic', 'location': 'transit'}

DOOR = 'OnGasDoorGar@-483500_-749300_-1500'
DEBRIS = 'junk@100_100_100'


def buildable_stub():
    return {'equipname': 'custom_bench', 'origin': [0, 0, 0],
            'buildablezone': {'pieces': [{'modelname': 'custom_part', 'built': 1}]}}


def deployed_live():
    return {'registered': ['custom_turret_zm'], 'deployed': ['custom_turret_zm'],
            'models': [{'equipname': 'custom_turret_zm', 'origin': [1, 2, 3],
                        'angles': [0, 0, 0], 'owner': 'player'}]}


RETAINED = {
    'power': {'model': 'retained.sentinel', 'version': 1, 'data': {'state': 'on'}},
    'wonder_quest': {'retained_step': True},
    'craftables': {'retained_only': True},
    'buildables': {'tables': [{'id': 'retained_only@0_0_0', 'state': 'complete',
                               'counts': {'retained_part': 1}}], 'carried': []},
    'deployed': {'items': [{'equipment': 'retained_turret_zm', 'owner': '2', 'zone': '',
                            'origin': [9, 9, 9], 'angles': [0, 0, 0], 'parent': 'world'}]},
}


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
        self.assertIn('character', report['unsupported'])
        # Position: the default dry-run probe finds no playable volume in this
        # fixture and refuses by name; nothing is retained or relocated.
        self.assertIn('position-unproven:zone-none', report['unsupported'])
        self.assertNotIn('position-world-unproven', report['unsupported'])
        # Unobserved quest and unsupported world payloads are named; power is not retained.
        self.assertNotIn('power:custom.generator', report['retained'])
        self.assertIn('buildables', report['retained'])
        self.assertIn('deployed', report['retained'])
        self.assertIn('wonder-quest', report['retained'])
        self.assertNotIn('position', report['retained'])
        # The plan never takes ownership of a world capability on the core path.
        self.assertEqual(out['plan']['world'], [])
        self.assertEqual(out['plan']['has_craftables'], 0)
        self.assertEqual(out['plan']['has_power'], 0)
        self.assertEqual(out['plan']['replay_power'], 0)
        self.assertIsNone(out['plan']['craftables'])
        # The next capture only carries forward what the core cannot observe
        # (quest milestones). Power, buildables, deployed equipment and
        # craftables are observed through stock level fields, so the live
        # observation wins and a retained substitution would drop what the
        # player did during the resumed round.
        saved = self.saved()
        self.assertEqual(out['after']['power'], power('unknown'))
        self.assertEqual(out['after']['wonder_quest'], saved['wonder_quest'])
        self.assertEqual(out['after']['craftables'], {})
        self.assertEqual(out['after']['buildables'], {'tables': [], 'carried': []})
        self.assertEqual(out['after']['deployed'], {'items': []})
        # Only names the harness can really emit, plus the adapter calls that
        # would prove a core-only map took a world-replay path.
        forbidden = ('take', 'build', 'place', 'built_notify', 'stock_power_trigger',
                     'adapter_power', 'adapter_craftables')
        self.assertEqual([c for c in out['calls'] if c[0] in forbidden], [])
        # Supported player state actually applied.
        self.assertEqual(out['after']['points'], self.saved()['points'])
        self.assertEqual(out['after']['weapons'][0]['id'], 'custom_rifle_zm')
        self.assertEqual(out['after']['weapons'][0]['clip'], 9)
        self.assertIn('specialty_custom', out['after']['perks'])
        self.assertIn('custom_equip_zm', out['after']['equipment'])

    def test_custom_asset_ids_survive_beside_a_stock_registry(self):
        # Core replay keeps the saved id verbatim; it does not filter the
        # loadout against the map's stock weapon registry. A custom map may ship
        # that registry, or ship none at all.
        world = self.live()
        world['level']['zombie_weapons'] = {'ak74u_zm': 'ak74u_zm'}
        world['level']['zombie_weapons_upgraded'] = {'pnz_zm_up': 'pnz_zm'}
        out = self.transaction(world=world)
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(out['after']['weapons'][0]['id'], 'custom_rifle_zm')
        self.assertIn(['giveweapon', 'custom_rifle_zm'], out['calls'])

    def capture_retained(self, world_value, retained, **extra):
        # The capture op runs the real arming path, then seeds the tree a
        # core-only resume leaves on the runtime, before capture_state reads it.
        request = dict(op='capture', world=world_value, retained=retained,
                       keys={'sq_ready': '1'})
        request.update(extra)
        return self.run_gsc(**request)

    def test_extension_capture_ignores_the_retained_tree(self):
        # A map extension observes its own world; a retained tree from an older
        # core-only save must never resurrect over the live observation.
        value = restore_world()
        value['level']['buildables_built'] = {'custom_bench': 1}
        value['level']['buildable_stubs'] = [buildable_stub()]
        out = self.capture_retained(value, RETAINED)
        self.assertEqual(out['error'], '', out)
        captured = out['result']
        self.assertEqual(captured['power'], {'model': 'transit.switch', 'version': 1,
                                             'data': {'state': 'unbuilt'}})
        self.assertEqual(captured['buildables'], {
            'tables': [{'id': 'custom_bench@0_0_0', 'state': 'complete',
                        'counts': {'custom_part': 1}}], 'carried': []})
        self.assertEqual(captured['craftables'], {'custom_bench': True})
        self.assertEqual(captured['deployed'], {'items': []})
        self.assertEqual(captured['wonder_quest'], {})

    def test_core_only_capture_retains_only_quest(self):
        # The retained tree fills only the unobserved quest field. Everything else is the live (empty)
        # observation, not a retained substitution.
        out = self.capture_retained(self.live(), RETAINED)
        self.assertEqual(out['error'], '', out)
        captured = out['result']
        self.assertEqual(captured['power'], power('unknown'))
        self.assertEqual(captured['wonder_quest'], RETAINED['wonder_quest'])
        self.assertEqual(captured['craftables'], {})
        self.assertEqual(captured['buildables'], {'tables': [], 'carried': []})
        self.assertEqual(captured['deployed'], {'items': []})

    def test_core_only_capture_prefers_live_buildables_and_deployed(self):
        # A custom map still exposes the stock buildable/deployed/craftable
        # fields. What the player did during the resumed round must win over the
        # payload the resume could not apply.
        value = self.live()
        value['level']['buildables_built'] = {'custom_bench': 1}
        value['level']['buildable_stubs'] = [buildable_stub()]
        out = self.capture_retained(value, RETAINED, equipment=deployed_live())
        self.assertEqual(out['error'], '', out)
        captured = out['result']
        self.assertEqual(captured['craftables'], {'custom_bench': True})
        self.assertEqual(captured['buildables'], {
            'tables': [{'id': 'custom_bench@0_0_0', 'state': 'complete',
                        'counts': {'custom_part': 1}}], 'carried': []})
        self.assertEqual(captured['deployed'], {'items': [{
            'equipment': 'custom_turret_zm', 'owner': '2', 'zone': '',
            'origin': [1, 2, 3], 'angles': [0, 0, 0], 'parent': 'world'}]})
        # Power is observed (unknown here); only quest state is retained.
        self.assertEqual(captured['power'], power('unknown'))
        self.assertEqual(captured['wonder_quest'], RETAINED['wonder_quest'])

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
        self.assertNotIn('power:custom.generator', out['report']['retained'])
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
        # No row is not a final answer: a later tuple may still resolve one, so
        # the selection stays unresolved (null) instead of latching core-only.
        self.assertIsNone(out['extension_selected'])
        self.assertEqual([c for c in out['calls']
                          if c[0] in ('take', 'build', 'place', 'built_notify',
                                      'stock_power_trigger', 'adapter_power',
                                      'adapter_craftables')], [])
        self.assertEqual(out['plan']['world'], [])
        self.assertEqual(out['plan']['has_craftables'], 0)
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

    def test_position_on_unknown_map_keeps_the_spawn_without_proof(self):
        out = self.transaction()
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        # Named before the first mutation: until the probe runs, unproven.
        self.assertIn('position-world-unproven', out['plan']['report']['unsupported'])
        self.assertNotIn('position', out['plan']['report']['retained'])
        # The probe ran (default dry-run) and refused: no playable volume.
        self.assertIn('position-unproven:zone-none', out['report']['unsupported'])
        self.assertNotIn('position', out['report']['retained'])
        self.assertNotIn('position', out['report']['restored'])
        # The engine spawn is kept; the saved origin is never applied.
        self.assertEqual(out['after']['origin'], [10, 20, 30])
        self.assertEqual([c for c in out['calls'] if c[0] == 'setorigin'], [])

    def test_unknown_power_observation_is_named_even_when_empty(self):
        # A legacy save with no power observation carries `power: {}`.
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

    def test_unresolvable_debris_identities_decline_the_resume_at_pre_restore(self):
        # Pinned on purpose (review t_05794950 F3), not an accident of the
        # capture refusal: apply_restore takes capture("pre_restore") before
        # any mutation, and the generic capture refuses when init could not
        # derive every debris identity (_savequit_capture::debris_ids). The
        # rollback snapshot would carry the same untrustworthy debris set, so
        # the resume is declined by name instead of being applied without a
        # faithful rollback. The count is taken once at init from the map's
        # entities, so this build refuses the save on such a map too; the
        # resume path only meets it with a save from an older build or a map
        # whose debris changed under the save.
        world = self.live()
        world['debris'] = [{'script_flag': 'junk', 'zombie_cost': 750},
                           {'script_flag': 'solid', 'zombie_cost': 750}]
        out = self.transaction(world=world)
        reason = 'restore: capture: 2 debris identities unresolvable'
        self.assertEqual(out['steps'], [['map_start', 0]], out)
        self.assertEqual(out['error'], 'capture: 2 debris identities unresolvable')
        self.assertIn('map_start: restore declined: ' + reason, out['trace'])
        self.assertFalse(out['suspended'])
        self.assertEqual(out['exits'], [])
        # Declined before the first mutation: validation ran, nothing applied.
        self.assertEqual(out['operations'], ['restore__plan_restore'])
        self.assertEqual(out['calls'], [])
        self.assertTrue(any(key.startswith('sq_slot') for key in out['keys']))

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

    def test_init_debris_snapshot_survives_a_late_adapter_registration(self):
        # arm() ran while the launch tuple was unreadable, so the mandatory
        # generic fallback took the init debris snapshot. The first adapter use
        # at the boundary then resolves TranZit and registers its extension.
        # Retaking the snapshot there would lose an opened debris: its trigger
        # is already deleted, so the next save would write debris: [] and the
        # resume would restore it closed (README.md, research/state-capture.md).
        out = self.run_gsc(
            op='capture', world=restore_world(),
            keys={'sq_ready': '1'},
            absent_at_arm=['ui_gametype', 'ui_zm_mapstartlocation'],
            launch_dvars={'ui_gametype': 'zclassic',
                          'ui_zm_mapstartlocation': 'transit'},
            open_debris=['junk'])
        self.assertEqual(out['error'], '')
        self.assertEqual(out['result']['debris'], [DEBRIS])

    def test_a_stale_launch_tuple_does_not_latch_the_core_alone(self):
        # A previous game leaves a readable tuple that matches no row. Latching
        # core-only there would silently downgrade a map that owns an extension;
        # the first adapter use must re-read the tuple and adopt the real row.
        saved = restore_state()
        world = restore_world()
        world['primary_ids'] = ['ak74u_zm', 'm1911_zm']
        world['level']['zombie_equipment_list'] = {'riotshield_zm': 1}
        world['player']['held'] = ['knife_zm']
        out = self.transaction(
            saved=saved, world=world,
            stale_at_arm={'ui_gametype': 'zstandard',
                          'ui_zm_mapstartlocation': 'other'},
            launch_dvars={'ui_gametype': 'zclassic',
                          'ui_zm_mapstartlocation': 'transit'})
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(out['error'], '')
        self.assertEqual(out['extension_selected'], 1, out)
        self.assertNotIn('map-extension-absent:zm_transit', out['report']['unsupported'])
        self.assertIn('power-conformant', out['report']['restored'])

    def test_positive_rows_sharing_an_extension_still_name_tuple_disagreement(self):
        first = 'zm_transit/zclassic/transit'
        second = 'zm_transit/zstandard/town'
        out = self.transaction(
            saved=restore_state(), world=restore_world(), reselect_after_arm=True,
            stale_at_arm={'ui_gametype': 'zclassic',
                          'ui_zm_mapstartlocation': 'transit'},
            launch_dvars={'ui_gametype': 'zstandard',
                          'ui_zm_mapstartlocation': 'town'})
        self.assertEqual(out['extension_selected'], 1, out)
        self.assertEqual(out['extension_id'], 'transit', out)
        self.assertIn(first, out['extension_disagreement'] or '', out)
        self.assertIn(second, out['extension_disagreement'], out)
        self.assertEqual(out['extension_key'], first, out)
        conflicts = [line for line in out['trace'] if 'registry: disagreement' in line]
        self.assertEqual(len(conflicts), 1, out)
        self.assertIn(first + ' vs ' + second, conflicts[0])
        self.assertEqual(sum(line == 'registry: extension transit'
                             for line in out['trace']), 1, out)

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

    def test_generic_power_envelope_roundtrips_without_schema_change(self):
        from savequit_contract import serialize, deserialize, ROWS
        # Generic power rides in the existing envelope: the power row is the
        # same opaque map_state it was before (v7 only added the offhand row).
        self.assertEqual([r[2] for r in ROWS if r[0] == 'power'], ['map_state'])
        for state in ('on', 'off', 'unknown'):
            saved = self.saved(power=power(state))
            self.assertEqual(deserialize(serialize(saved)), saved)
            # The actual GSC codec/store is exercised by transaction() below.

    def test_generic_power_capture_flag_states(self):
        for flag, expected in [(1, 'on'), (0, 'off'), (None, 'unknown')]:
            value = self.live()
            value['level']['flag'] = {} if flag is None else {'power_on': flag}
            out = self.capture_retained(value, RETAINED)
            self.assertEqual(out['result']['power'], power(expected), out)

    def test_generic_power_restore_once_and_already_on(self):
        for live, count in [(0, 1), (1, 0)]:
            value = self.live()
            value['level']['flag'] = {'power_on': live}
            out = self.transaction(saved=self.saved(power=power('on')), world=value)
            self.assertEqual(out['steps'][0], ['map_start', 1], out)
            self.assertEqual(out['calls'].count(['generic_power_on']), count, out)
            for warning in ('power-generic-flag:', 'power-visual-not-replayed:'):
                self.assertEqual(warning + CUSTOM['asset'] in out['report']['unsupported'], bool(count))
            self.assertFalse([x for x in out['report']['retained'] if x.startswith('power')])
            self.assertNotIn('power', out['report']['restored'])
            self.assertEqual(out['after']['power'], power('on'))

    def test_generic_power_off_unknown_and_absent_flag(self):
        for saved, live in [('off', 1), ('off', 0), ('unknown', 0), ('on', None)]:
            value = self.live()
            value['level']['flag'] = {} if live is None else {'power_on': live}
            out = self.transaction(saved=self.saved(power=power(saved)), world=value)
            self.assertEqual(out['steps'][0], ['map_start', 1], out)
            self.assertNotIn(['generic_power_on'], out['calls'])
            expected = 'unknown' if live is None else ('on' if live else 'off')
            self.assertEqual(out['after']['power'], power(expected))
            if saved == 'unknown' or live is None:
                self.assertIn('power-unobserved:' + CUSTOM['asset'], out['report']['unsupported'])

    def test_power_extension_hooks_take_priority(self):
        value = self.live()
        value['level']['flag'] = {'power_on': 0}
        out = self.run_gsc(op='power_capability', world=value, power=power('on'),
                           capture_override=RETAINED['power'], restore_override=True)
        self.assertEqual(out['result']['captured'], RETAINED['power'], out)
        self.assertEqual(out['calls'].count(['extension_capture_power']), 1)
        self.assertEqual(out['calls'].count(['extension_restore_power']), 1)
        self.assertNotIn(['generic_power_on'], out['calls'])

    def test_power_nonempty_extension_plan_takes_priority(self):
        value = self.live()
        value['level']['flag'] = {'power_on': 0}
        out = self.run_gsc(op='power_capability', world=value, power=power('on'),
                           plan_override=RETAINED['power'])
        self.assertNotIn(['generic_power_on'], out['calls'])
        self.assertEqual(out['result']['report']['unsupported'], [])

    def test_power_apply_consumes_request_once(self):
        value = self.live()
        value['level']['flag'] = {'power_on': 0}
        out = self.run_gsc(op='power_capability', world=value, power=power('on'))
        self.assertEqual(out['calls'].count(['generic_power_on']), 1, out)

    # Map families (registry `families()`, research/family-bundles.md §3).
    # The launch tuples below are fixtures: family rows are keyed by asset and
    # select nothing, so no measured tuple is needed for them.
    OCTAGONAL = {'asset': 'zm_octagonal', 'mode': 'zstandard', 'location': 'zm_octagonal'}

    def on_map(self, launch, **level):
        saved = self.saved(map=launch['asset'], launch=launch)
        world = self.live(map=launch['asset'])
        world['level'].update(level)
        return self.transaction(saved=saved, world=world)

    @staticmethod
    def refusals(out):
        return [key for key in out['report']['unsupported'] if key.startswith('refused:')]

    def test_native_usermap_row_refuses_octagonal_by_name(self):
        out = self.on_map(self.OCTAGONAL)
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(self.refusals(out), ['refused:native-bo2-usermap:zm_octagonal'], out)
        # Refuse-only: still the generic core, no extension, no world replay.
        self.assertTrue(out['core_only'])
        self.assertIsNone(out['extension_selected'])
        self.assertIn('map-extension-absent:zm_octagonal', out['report']['unsupported'])
        self.assertEqual(out['plan']['world'], [])
        self.assertIn('refused:native-bo2-usermap:zm_octagonal', out['warning'])
        self.assertEqual(out['after']['points'], self.saved()['points'])

    def test_octagonal_refusal_additionally_names_script_spawned_debris(self):
        # research/adapter-families-b2w-sample.md §6: octagonal builds its 15
        # debris obstacles by script (15 add_debris_trigger calls,
        # debris_triggers.gsc:20-34) outside every stock scan, so no scan covers
        # them; the label sits next to the family refusal, it does not replace it.
        out = self.on_map(self.OCTAGONAL)
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertIn('doors-outside-stock-scan:script-spawned-debris',
                      out['report']['unsupported'])
        # Still a label only: the refusal itself keeps the report, no replay.
        self.assertEqual(self.refusals(out), ['refused:native-bo2-usermap:zm_octagonal'], out)
        # Same channel as the other refusals: the warning text carries the
        # measured count (15, debris_triggers.gsc:20-34).
        self.assertIn('doors-outside-stock-scan:script-spawned-debris: '
                      '15 script-spawned debris not replayed', out['warning'])
        # Only the measured map carries it: another map of the same family
        # (`_usermap` marker) is refused generically, with no debris label.
        plain = self.on_map(CUSTOM, _usermap=1)
        self.assertNotIn('doors-outside-stock-scan:script-spawned-debris',
                         plain['report']['unsupported'])

    def test_usermap_marker_refuses_an_unlisted_map_of_that_type(self):
        # `level._usermap = 1` is what `_zm_usermap::setup_zombie_defaults`
        # sets on every map built on that template (octagonal decompile,
        # `_zm_usermap.gsc:43`); the asset itself is in no row.
        out = self.on_map(CUSTOM, _usermap=1)
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(self.refusals(out), ['refused:native-bo2-usermap:zm_custom_test'], out)
        for marker in (None, 0):
            with self.subTest(marker=marker):
                level = {} if marker is None else {'_usermap': marker}
                plain = self.on_map(CUSTOM, **level)
                self.assertEqual(plain['steps'][0], ['map_start', 1], plain)
                self.assertEqual(self.refusals(plain), [], plain)

    def test_b2w_family_rows_change_nothing_on_the_generic_path(self):
        # One row per conversion; ccube_u also owns the `ccube` extension row.
        # The two generic-only conversions must plan exactly like an unlisted
        # custom map, even when a stray usermap marker is present.
        baseline = self.on_map(CUSTOM)
        expected = sorted(baseline['report']['unsupported'])
        for asset in ('zm_ccube_waw', 'zm_rancid_waw'):
            with self.subTest(asset=asset):
                out = self.on_map({'asset': asset, 'mode': 'zclassic', 'location': 'default'},
                                  _usermap=1)
                self.assertEqual(out['steps'][0], ['map_start', 1], out)
                self.assertEqual(self.refusals(out), [], out)
                self.assertEqual(sorted(out['report']['unsupported']),
                                 sorted(k.replace('zm_custom_test', asset) for k in expected))

    def test_family_table_has_one_row_per_known_custom_map(self):
        import re
        from pathlib import Path
        source = (Path(__file__).resolve().parents[2] / 'mod' / '_savequit_registry.gsc').read_text()
        body = source.split('\nfamilies()\n', 1)[1].split('\n}\n', 1)[0]
        rows = re.findall(r'family\(rows, ("[^"]+"|native_usermap_family\(\)), "([^"]+)", ([01])\);', body)
        self.assertEqual(rows, [('"b2w"', 'zm_ccube_u_waw', '0'), ('"b2w"', 'zm_ccube_waw', '0'),
                                ('"b2w"', 'zm_rancid_waw', '0'),
                                ('native_usermap_family()', 'zm_octagonal', '1')]
                         + [('"dlc5"', asset, '1') for asset in (
                             'zm_prototype', 'zm_asylum', 'zm_sumpf', 'zm_factory', 'zm_theater',
                             'zm_pentagon', 'zm_cosmodrome', 'zm_temple', 'zm_moon')])
        # The B2W extension stays a single tuple row, now shipped by sq_b2w.
        self.assertEqual(re.findall(r'entry\(rows, "ccube", "([^"]+)"', source), ['zm_ccube_u_waw'])
