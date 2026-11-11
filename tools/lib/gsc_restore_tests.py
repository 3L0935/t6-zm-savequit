"""Restore replay and capture suites, executed through the actual GSC sources.

The shared harness lives in gsc_testkit; the storage contract stays in
gsc_storage_tests.
"""
import json
import os
import subprocess
import unittest

from savequit_contract import ROWS, declarations, decode_token, identity_key
from gsc_testkit import (nuketown_machines, GSCRunner, ROOT, expected_capture, restore_state,
                         restore_world, state, world)

# A stock-valid Die Rise draw: QR on its forced anchor, Who's Who and Speed Cola
# on the other two green elevators, the four blue ids shuffled over bldg3*
# (zm_highrise_elevators.gsc:746-821). Fixture values, not a measured draw.
HIGHRISE_FRESH = {
    'specialty_quickrevive': 'bldg1c',
    'specialty_finalstand': 'bldg1b',
    'specialty_fastreload': 'bldg1d',
    'specialty_additionalprimaryweapon': 'bldg3',
    'specialty_armorvest': 'bldg3d',
    'specialty_rof': 'bldg3b',
    'specialty_weapupgrade': 'bldg3c',
}
# Another valid draw of the same map: the green pair swapped, the blue four
# rotated. QR keeps its forced anchor.
HIGHRISE_OTHER = {
    'specialty_quickrevive': 'bldg1c',
    'specialty_finalstand': 'bldg1d',
    'specialty_fastreload': 'bldg1b',
    'specialty_additionalprimaryweapon': 'bldg3d',
    'specialty_armorvest': 'bldg3b',
    'specialty_rof': 'bldg3c',
    'specialty_weapupgrade': 'bldg3',
}


class GSCRestoreTests(GSCRunner):
    def restore(self, state=None, world_value=None, **request):
        request.setdefault('state', state if state is not None else restore_state())
        request.setdefault('world', world_value if world_value is not None else restore_world())
        result = self.run_gsc(op='restore', **request)
        return result

    def test_quickrevive_repeated_replay_preserves_both_counters(self):
        for given, lives in ((0, 0), (1, 1), (1, 0), (2, 1), (2, 0), (3, 1), (3, 0)):
            for held in (False, True):
                for free in (None, 0, 1):
                    saved = restore_state(solo_lives=lives, solo_lives_given=given,
                                          solo_free_quickrevive=free,
                                          perks=['specialty_quickrevive'] if held else [])
                    for replay in range(3):
                        with self.subTest(given=given, lives=lives, held=held, free=free, replay=replay):
                            payload = self.run_gsc(op='codec', state=saved)['result']
                            decoded = self.run_gsc(op='deserialize', payload=payload)['result']
                            self.assertEqual(decoded, saved)
                            out = self.restore(state=decoded)
                            self.assertEqual(out['error'], '')
                            actual_lives = out['result']['player']['lives']
                            actual_given = out['result']['level']['solo_lives_given']
                            self.assertEqual((actual_given, actual_lives), (given, lives))
                            self.assertEqual(out['result']['level'].get('solo_game_free_player_quickrevive'), free)
                            self.assertLessEqual(max(0, 3-actual_given), max(0, 3-given))
                            trigger_calls = [c for c in out['calls'] if c[0] == 'stock_quickrevive_triggers']
                            self.assertEqual(len(trigger_calls), int(held or given >= 3))
                            if given >= 3:
                                self.assertEqual(trigger_calls[0][2], given)
                            if not held:
                                self.assertFalse([c for c in out['calls'] if c[0] == 'give_perk'])
                            saved.update(solo_lives=actual_lives, solo_lives_given=actual_given,
                                         solo_free_quickrevive=out['result']['level'].get('solo_game_free_player_quickrevive'))

    def test_quickrevive_capture_preserves_absence_and_defined_zero(self):
        for free in (None, 0, 1):
            live = world()
            live['player']['lives'] = 1
            live['level']['solo_lives_given'] = 2
            if free is not None:
                live['level']['solo_game_free_player_quickrevive'] = free
            out = self.run_gsc(op='capture', world=live)
            self.assertEqual(out['error'], '')
            self.assertEqual([out['result'][k] for k in ('solo_lives', 'solo_lives_given', 'solo_free_quickrevive')], [1, 2, free])

    def test_quickrevive_exhaustion_failure_forbids_rollback(self):
        out = self.transaction(saved=restore_state(solo_lives=0, solo_lives_given=3, perks=[]),
                               fail_position_once=True)
        self.assertTrue(out['suspended'])
        self.assertEqual(out['exits'], ['exitlevel'])
        self.assertIn('rollback forbidden', '\n'.join(out['trace']))

    def test_quickrevive_power_reenable_does_not_refund_saved_counters(self):
        saved = restore_state(solo_lives=1, solo_lives_given=2,
                              perks=['specialty_quickrevive'])
        out = self.restore(state=saved, adapter={'name': 'fake', 'known': [],
                                                'reenable_quickrevive': True})
        self.assertIn(['adapter_power'], out['calls'])
        self.assertEqual(out['result']['player']['lives'], 1)
        self.assertEqual(out['result']['level']['solo_lives_given'], 2)

    def test_quickrevive_unknown_history_refuses_before_writes(self):
        for field in ('solo_lives', 'solo_lives_given', 'solo_free_quickrevive'):
            saved = restore_state()
            saved.pop(field)
            out = self.restore(state=saved)
            self.assertIsNone(out['result']['report'])
            self.assertTrue(out['error'])
            self.assertEqual(out['calls'], [])
        out = self.restore(state=restore_state(solo_lives=None, solo_lives_given=None))
        self.assertIn('v1/v2', out['error'])
        self.assertEqual(out['calls'], [])

    def transaction(self, saved=None, **changes):
        value = restore_world()
        value['primary_ids'] = ['ak74u_zm', 'm1911_zm']
        value['level']['zombie_equipment_list'] = {'riotshield_zm': 1, 'equip_turbine_zm': 1}
        value['player'].update(primaries=['m1911_zm'], ammo={'m1911_zm': [5, 19]},
                               perks=['specialty_fastreload'])
        value['player']['held'] = ['knife_zm', 'm1911_zm', 'equip_turbine_zm']
        value['player']['current_melee_weapon'] = 'knife_zm'
        value['power_lab'] = True
        value.update(changes)
        desired = restore_state(spawn_delay=1.197)
        if saved: desired.update(saved)
        desired['weapons'][0]['upgrade'] = 0
        return self.run_gsc(op='transaction', world=value, state=desired,
                            keys={'sq_ready': '1', 'sq_intent': 'resume',
                                  'mapname': 'zm_transit'}, publish=True)

    def test_transaction_player_operation_order(self):
        out = self.transaction()
        operations = out['operations']
        start = operations.index('restore__sync_perks')
        self.assertEqual(operations[start:start + 6], [
            'restore__sync_perks', 'restore__apply_restore', 'restore__verify_player',
            'transit_power__replay', 'restore__apply_irreversible', 'restore__verify_player'])

    def test_transaction_unknown_craftable_skips(self):
        out = self.transaction(saved={'craftables': {'unknown_buildable': True, 'powerswitch': True}})
        self.assertEqual(out['steps'][0], ['map_start', 1])
        self.assertIn('craftable:unknown_buildable', out['warning'])
        self.assertIn('buildable-table:missing', out['warning'])
        self.assertNotIn('craftable:powerswitch', out['warning'])

    def test_transit_power_three_states_capture_and_conforming_restore(self):
        for state_name, built, on in (('unbuilt', 0, 0), ('built_off', 1, 0),
                                      ('built_on', 1, 1)):
            with self.subTest(state=state_name):
                envelope = {'model': 'transit.switch', 'version': 1,
                            'data': {'state': state_name}}
                live = restore_world()['level']
                live.update(zombie_equipment_list={'riotshield_zm': 1, 'equip_turbine_zm': 1},
                            buildables_built={'powerswitch': built},
                            flag={'power_on': on})
                captured = self.run_gsc(op='capture',
                    world=dict(restore_world(), level=live))
                self.assertEqual(captured['result']['power'], envelope)
                out = self.transaction(saved={'power': envelope}, level=live)
                self.assertEqual(out['steps'][0], ['map_start', 1])
                self.assertEqual(out['after']['power'], envelope)
                self.assertEqual(out['live_power_on'], on)
                self.assertEqual(out['steps'][2][1]['power'], envelope)
                self.assertNotIn('power', out['report']['unsupported'])
                self.assertFalse(out['exits'])

    def test_transit_power_replays_fresh_world_and_publishes_off_intent(self):
        for desired in ('built_off', 'built_on'):
            with self.subTest(desired=desired):
                power = {'model': 'transit.switch', 'version': 1,
                         'data': {'state': desired}}
                out = self.transaction(saved={'power': power,
                    'craftables': {'powerswitch': True}})
                self.assertEqual(out['steps'][0], ['map_start', 1], out)
                self.assertEqual(out['after']['power'], power)
                self.assertEqual(out['steps'][2][1]['power'], power)
                self.assertEqual(bool(out['live_power_on']), desired == 'built_on')
                names = [c[0] for c in out['calls']]
                self.assertEqual(names.count('stock_player_build'), 3)
                self.assertEqual(names.count('stock_place_callback'), 3)
                self.assertEqual(names.count('stock_power_trigger'), int(desired == 'built_on'))
                self.assertLess(names.index('stock_player_build'), names.index('trigger_off'))
                if desired == 'built_on':
                    self.assertLess(max(i for i,n in enumerate(names) if n == 'stock_player_build'),
                                    names.index('stock_power_trigger'))
                    self.assertIn('transit: power replayed built_on', out['trace'])
                self.assertNotIn('not replayable', out['error'])
                self.assertNotIn('power', out['report']['unsupported'])
                self.assertFalse(out['exits'])
                # Resume the published off snapshot into another virgin world.
                if desired == 'built_off':
                    again = self.transaction(saved=out['steps'][2][1])
                    self.assertEqual(again['steps'][0], ['map_start', 1])
                    self.assertEqual(again['after']['power'], power)
                    self.assertFalse(again['live_power_on'])
                    self.assertFalse([c for c in again['calls'] if c[0] == 'stock_power_trigger'])

    def test_transit_late_listener_precedes_craft_and_off_stays_usable(self):
        for desired in ('built_off', 'built_on'):
            out = self.transaction(saved={'power': {
                'model': 'transit.switch', 'version': 1,
                'data': {'state': desired}}}, power_listener_at=1.5,
                manual_power_after_restore=(desired == 'built_off'))
            self.assertEqual(out['steps'][0], ['map_start', 1], out)
            notifications = [c for c in out['calls'] if c[0] == 'stock_built_notify']
            self.assertEqual(len(notifications), 1)
            self.assertGreaterEqual(notifications[0][1], 1.5)
            self.assertTrue(notifications[0][2])
            self.assertEqual(out['after']['power']['data']['state'], desired)
            if desired == 'built_off':
                self.assertEqual(out['manual_power_on'], 1)

    def test_transit_listener_timeout_refuses_without_mutation(self):
        for desired in ('built_off', 'built_on'):
            out = self.transaction(saved={'power': {
                'model': 'transit.switch', 'version': 1,
                'data': {'state': desired}}}, power_listener_at=10)
            self.assertEqual(out['steps'][0], ['map_start', 0], out)
            self.assertEqual(out['initial'], out['after'])
            self.assertEqual(out['calls'], [])
            self.assertIn('power build listener not ready', out['error'])

    def test_transit_built_off_switches_live_on_world_off(self):
        live = restore_world()['level']
        live.update(zombie_equipment_list={'riotshield_zm': 1, 'equip_turbine_zm': 1},
                    buildables_built={'powerswitch': 1}, flag={'power_on': 1})
        out = self.transaction(saved={'power': {
            'model': 'transit.switch', 'version': 1,
            'data': {'state': 'built_off'}}}, level=live)
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertFalse(out['live_power_on'])
        self.assertEqual(sum(c[0] == 'stock_power_trigger' for c in out['calls']), 1)
        self.assertFalse([c for c in out['calls'] if c[0] == 'stock_player_build'])

    def test_transit_missing_craft_primitive_refuses_before_mutation(self):
        out = self.transaction(saved={'power': {
            'model': 'transit.switch', 'version': 1, 'data': {'state': 'built_on'}}},
            power_lab=False)
        self.assertEqual(out['initial'], out['after'])
        self.assertEqual(out['steps'][0], ['map_start', 0])
        self.assertIn('missing powerswitch buildablezone', out['error'])
        self.assertEqual(out['calls'], [])

    def test_transit_missing_power_entities_refuse_without_world_mutation(self):
        for missing in ('powerswitch_p6_zm_buildable_pswitch_hand',
                        'powerswitch_buildable_trigger_power'):
            with self.subTest(missing=missing):
                out = self.transaction(saved={'power': {
                    'model': 'transit.switch', 'version': 1,
                    'data': {'state': 'built_on'}}}, missing_power_entity=missing)
                self.assertEqual(out['steps'][0], ['map_start', 0])
                self.assertEqual(out['initial'], out['after'])
                self.assertIn('missing', out['error'])
                self.assertEqual(out['calls'], [])

    def test_transit_failed_power_replay_exits_and_holds_gate(self):
        for failure in ('fail_power_craft', 'fail_power_switch'):
            with self.subTest(failure=failure):
                out = self.transaction(saved={'power': {
                    'model': 'transit.switch', 'version': 1,
                    'data': {'state': 'built_on'}}}, **{failure: True})
                self.assertEqual(out['exits'], ['exitlevel'])
                self.assertTrue(out['suspended'])
                self.assertEqual(out['retry'], 0)
                self.assertIn('power replay:', out['failure_error'])
                self.assertFalse([c for c in out['calls'] if c[0] == 'trigger_off'])

    def test_transaction_unknown_world_identities_skip(self):
        out = self.transaction(saved={'doors': ['missing@0_0_0'],
                                      'debris': ['missing@0_0_0']})
        self.assertEqual(out['steps'][0], ['map_start', 1])
        self.assertIn('door:missing@0_0_0', out['warning'])
        self.assertIn('debris:missing@0_0_0', out['warning'])
        self.assertFalse(out['exits'])

    def test_transaction_foreign_power_refuses_before_mutation(self):
        envelope = {'model': 'other.generators', 'version': 3,
                    'data': {'generators': [True, False], 'required': 2}}
        out = self.transaction(saved={'power': envelope})
        self.assertEqual(out['steps'][0], ['map_start', 0])
        self.assertIn('buildable-table:power-model-mismatch', out['error'])
        self.assertEqual(out['calls'], [])
        self.assertFalse(out['exits'])

    def test_power_envelope_rejects_malformed_metadata_before_mutation(self):
        for power in ({'model': 'transit.switch', 'data': {}},
                      {'model': 'transit.switch', 'version': 0, 'data': {}},
                      {'model': 'transit.switch', 'version': 1, 'data': []},
                      {'model': 'transit.switch', 'version': 1,
                       'data': {'state': 'maybe_on'}}):
            with self.subTest(power=power):
                out = self.transaction(saved={'power': power})
                self.assertEqual(out['initial'], out['after'])
                self.assertEqual(out['steps'][0], ['map_start', 0])
                self.assertFalse([c for c in out['calls'] if c[0] in
                    ('takeallweapons', 'trigger_off', 'notify', 'setorigin')])

    def test_power_capture_refuses_transition(self):
        value = restore_world()
        value['level']['power_event_in_progress'] = 1
        out = self.run_gsc(op='capture', world=value)
        self.assertIsNone(out['result'])
        self.assertTrue(out['error'])

    def test_transaction_already_open_door_succeeds(self):
        doors = restore_world()['doors']
        doors[0]['_door_open'] = 1
        out = self.transaction(doors=doors)
        self.assertEqual(out['steps'][0], ['map_start', 1])
        self.assertFalse(out['exits'])
        self.assertEqual(out['report']['skipped'], [])
        self.assertEqual(out['error'], '')
        self.assertFalse([c for c in out['calls'] if c[0] == 'trigger_off'])

    def test_transaction_pre_world_failure_restores_independent_snapshot(self):
        out = self.transaction(fail_position_once=True)
        self.assertFalse(out['suspended'])
        self.assertEqual(out['exits'], [])
        self.assertEqual(out['initial'], out['after'])
        self.assertEqual(out['first_round'], 1)
        self.assertFalse([c for c in out['calls'] if c[0] in ('trigger_off', 'notify')])
        self.assertIn('rollback succeeded', '\n'.join(out['trace']))

    def test_transaction_world_failure_exits_holds_gate_and_refuses_retry(self):
        out = self.transaction(fail_debris=True)
        self.assertTrue(out['suspended'])
        self.assertEqual(out['exits'], ['exitlevel'])
        self.assertEqual(out['retry'], 0)
        self.assertEqual(out['steps'], [])
        self.assertIn('rollback forbidden', '\n'.join(out['trace']))
        self.assertEqual(sum(c[0] == 'takeallweapons' for c in out['calls']), 1)

    def test_transaction_nominal_reaches_publication_and_readback(self):
        out = self.transaction()
        self.assertFalse(out['suspended'])
        self.assertEqual(out['exits'], [])
        self.assertEqual(out['steps'][0], ['map_start', 1])
        self.assertEqual(out['steps'][1], ['boundary', 1])
        saved = out['steps'][2][1]
        self.assertEqual(saved, out['after'])
        expected = restore_state(timestamp=1000, spawn_delay=1.197, doors=['OnGasDoorGar@-483500_-749300_-1500', 'OnGasDoorGar@-483600_-749300_-1500'])
        expected['weapons'][0]['upgrade'] = 0
        expected['buildables'] = {'tables': [{'id': 'powerswitch@0_0_0', 'state': 'none', 'counts': {}}], 'carried': []}
        self.assertEqual(saved, expected)
        trace = '\n'.join(out['trace'])
        for tag in ('reversible verified', 'irreversible entered', 'world verified',
                    'map_start: restored', 'boundary: saved round 10'):
            self.assertIn(tag, trace)

    def test_capture_and_restore_three_primaries_in_order(self):
        live = world()
        live['player']['primaries'].append('third_zm')
        live['player']['ammo']['third_zm'] = [7, 89]
        captured = self.run_gsc(op='capture', world=live)
        self.assertEqual(captured['error'], '')
        saved = captured['result']
        self.assertEqual([w['id'] for w in saved['weapons']], live['player']['primaries'])
        # Loadout-only fixture has no power construction world.
        out = self.restore(state=dict(saved, buildables=None, power={}))
        self.assertEqual(out['error'], '')
        calls = out['calls']
        previous = calls.index(['giveweapon', saved['melee']])
        for w in saved['weapons']:
            for call in (['giveweapon', w['id']], ['setweaponammoclip', w['id'], w['clip']],
                         ['setweaponammostock', w['id'], w['reserve']]):
                index = calls.index(call)
                self.assertGreater(index, previous)
                previous = index
        self.assertGreater(calls.index(['switchtoweaponimmediate', saved['weapons'][0]['id']]), previous)

    def test_restore_replays_in_order_and_reasserts_score(self):
        result = self.restore()
        self.assertEqual(result['error'], '')
        report = result['result']['report']
        # Without a world planner the core never prepares bench data; this
        # fixture records none (legacy null), so nothing is named for it.
        self.assertEqual(report['unsupported'], ['power', 'character'])
        self.assertEqual(report['skipped'], [])
        for entry in ('round', 'scoreboard', 'weapons', 'perks', 'equipment',
                      'doors', 'debris', 'position'):
            self.assertIn(entry, report['restored'])

        calls = result['calls']
        names = [call[0] for call in calls]
        self.assertLess(names.index('takeallweapons'), names.index('giveweapon'))
        # The saved melee weapon removed by takeallweapons is granted again,
        # not replaced by the stock knife.
        self.assertIn(['giveweapon', 'bowie_knife_zm'], calls)
        self.assertNotIn(['giveweapon', 'knife_zm'], calls)
        self.assertLess(names.index('takeallweapons'),
                        min(i for i, call in enumerate(calls)
                            if call == ['giveweapon', 'bowie_knife_zm']))
        self.assertLess(names.index('setweaponammostock'), names.index('give_perk'))
        self.assertLess(names.index('give_perk'), names.index('trigger_off'))
        self.assertLess(names.index('trigger_off'), names.index('notify'))
        self.assertLess(names.index('setorigin'), names.index('trigger_off'))

        # Weapons: the saved slot was re-given with its own ammo.
        self.assertIn(['giveweapon', 'ak74u_zm'], calls)
        self.assertIn(['setweaponammoclip', 'ak74u_zm', 17], calls)
        self.assertIn(['setweaponammostock', 'ak74u_zm', 123], calls)
        self.assertIn(['switchtoweaponimmediate', 'ak74u_zm'], calls)

        # Both triggers are disabled before flags; the leaf is activated once.
        self.assertEqual([c[1] for c in calls if c[0] == 'trigger_off'], ['g1', 'g1'])
        self.assertLess(max(i for i, c in enumerate(calls) if c[0] == 'trigger_off'),
                        min(i for i, c in enumerate(calls) if c[0] == 'flag_set'))
        self.assertLess(names.index('notsolid'), names.index('connectpaths'))
        self.assertEqual([c[1] for c in calls if c[0] == 'moveto'], ['leaf'])
        self.assertTrue(any(c[0] == 'notify' and c[1] == 'debris' and c[2] == 'junk' for c in calls))

        level = result['result']['level']
        self.assertEqual(level['round_number'], 10)
        self.assertEqual(level['first_round'], 0)
        self.assertAlmostEqual(level['zombie_move_speed'], 1.15, places=6)
        self.assertAlmostEqual(level['zombie_vars']['zombie_spawn_delay'], 1.197474, places=6)

        player = result['result']['player']
        self.assertEqual(player['score'], 5400)
        self.assertEqual(player['kills'], 120)
        self.assertEqual(player['downs'], 1)
        self.assertEqual(player['headshots'], 30)
        self.assertEqual(player['origin'], [-4835.125, -7493.5, -15])
        self.assertEqual(player['angles'], [0, 179.875, 0])
        # The world replay charged the debris cost before the final re-assert.
        scores = [call[1] for call in calls if call[0] == 'score']
        self.assertGreater(len(scores), 1)
        self.assertEqual(scores[-1], 5400)
        self.assertLess(scores.index(6150), len(scores) - 1)

    def test_trigger_off_preserves_original_position_once(self):
        out = self.run_gsc(op='trigger_off_repeat', world=restore_world())
        first, second = out['result']
        self.assertEqual(first, second)
        self.assertEqual(first['realorigin'], [-4835, -7493, -15])
        self.assertEqual(first['origin'], [-4835, -7493, -10015])
        self.assertEqual(first['trigger_off'], 1)

    def test_open_publish_and_resolve_on_fresh_world(self):
        out = self.transaction()
        self.assertFalse(out['suspended'])
        published = next(value for name, value in out['steps'] if name == 'readback')
        self.assertEqual(published['doors'], [
            'OnGasDoorGar@-483500_-749300_-1500',
            'OnGasDoorGar@-483600_-749300_-1500'])
        again = self.restore(state=dict(published, buildables=None))
        self.assertFalse(any(item.startswith('door:') for item in again['result']['report']['skipped']))
        self.assertEqual([c[1] for c in again['calls'] if c[0] == 'moveto'], ['leaf'])

    def test_legacy_door_resolves_replays_and_publishes_clean_id(self):
        legacy = 'OnGasDoorGar@-483500_-749300_-1001500'
        out = self.transaction(saved={'doors': [legacy]})
        self.assertFalse(out['suspended'])
        self.assertNotIn('door:' + legacy, out['report']['skipped'])
        self.assertEqual([c[1] for c in out['calls'] if c[0] == 'moveto'], ['leaf'])
        published = next(value for name, value in out['steps'] if name == 'readback')
        self.assertIn('OnGasDoorGar@-483500_-749300_-1500', published['doors'])
        self.assertNotIn(legacy, published['doors'])

    def test_exact_door_identity_wins_over_shifted_candidate(self):
        value = restore_world()
        value['doors'][0]['origin'][2] = -10015
        value['doors'].append({'script_flag': 'OnGasDoorGar', 'target': 'other',
                               'origin': [-4835, -7493, -15], '_door_open': 0,
                               'doors': [{'id': 'other_leaf', 'classname': 'script_model',
                                          'script_string': 'rotate', 'script_angles': [0, 90, 0]}]})
        saved = restore_state(doors=['OnGasDoorGar@-483500_-749300_-1001500'], debris=[])
        out = self.restore(state=saved, world_value=value)
        self.assertEqual([c[1] for c in out['calls'] if c[0] == 'notsolid'], ['leaf'])
        self.assertNotIn('door:' + saved['doors'][0], out['result']['report']['skipped'])

    def test_missing_legacy_door_skips_without_door_mutation(self):
        legacy = 'missing@1_2_-1001500'
        out = self.restore(state=restore_state(doors=[legacy], debris=[]))
        self.assertIn('door:' + legacy, out['result']['report']['skipped'])
        self.assertFalse(any(c[0] in ('trigger_off', 'notsolid', 'moveto', 'rotateto')
                             for c in out['calls']))

    def test_door_multiple_models_and_unsupported_are_reported(self):
        value = restore_world()
        models = value['doors'][0]['doors']
        models.append({'id': 'second', 'classname': 'script_model', 'script_string': 'rotate',
                       'script_angles': [0, 90, 0]})
        out = self.restore(world_value=value)
        calls = out['calls']
        self.assertEqual([c[1] for c in calls if c[0] == 'notsolid'], ['leaf', 'second'])
        self.assertEqual([c[1] for c in calls if c[0] == 'rotateto'], ['second'])
        value = restore_world()
        value['doors'][0]['doors'][0]['script_string'] = 'unknown'
        out = self.restore(world_value=value)
        self.assertTrue(any('door-model-unsupported:' in x and x.endswith(':unknown')
                            for x in out['result']['report']['skipped']))
        self.assertFalse(any(c[0] in ('trigger_off', 'notsolid', 'moveto') for c in out['calls']))

    def test_restore_falls_back_to_the_map_melee_when_none_was_saved(self):
        world_value = restore_world()
        world_value['level']['zombie_melee_weapon_player_init'] = 'bowie_knife_zm'
        result = self.restore(state=restore_state(melee=''), world_value=world_value)
        calls = result['calls']
        self.assertIn(['giveweapon', 'bowie_knife_zm'], calls)
        self.assertNotIn(['giveweapon', 'knife_zm'], calls)

    def test_restore_reports_unknown_ids_without_aborting(self):
        state = restore_state(doors=['OnGasDoorGar@-483500_-749300_-1500', 'gone@1_2_3'],
                              debris=['junk@100_100_100', 'gone@4_5_6'])
        result = self.restore(state=state)
        self.assertEqual(result['error'], '')
        self.assertIsNotNone(result['result']['report'])
        self.assertIn('door:gone@1_2_3', result['result']['report']['skipped'])
        self.assertIn('debris:gone@4_5_6', result['result']['report']['skipped'])
        self.assertEqual(result['result']['level']['round_number'], 10)

    def test_restore_clamped_position_is_reported(self):
        world_value = restore_world()
        world_value['player']['clamped'] = 1
        world_value['player']['origin'] = [0, 0, 0]
        result = self.restore(world_value=world_value)
        # The mock keeps the stock origin when the saved spot is refused.
        self.assertIn('position', result['result']['report']['skipped'])

    def test_restore_refuses_plan_and_writes_nothing(self):
        bad = {
            'no round': restore_state(round=0),
            'round too high': restore_state(round=256),
            'negative points': restore_state(points=-1),
            'short origin': restore_state(origin=[1, 2]),
            'non-numeric angle': restore_state(angles=['a', 0, 0]),
            'negative speed': restore_state(spawn_speed=-1),
            'missing spawn delay': {k: v for k, v in restore_state().items()
                                    if k != 'spawn_delay'},
            'bad weapons': restore_state(weapons=[None]),
            'bad perks': restore_state(perks=[1]),
        }
        for label, state in bad.items():
            with self.subTest(label):
                result = self.restore(state=state)
                self.assertIsNone(result['result']['report'], result)
                self.assertTrue(result['error'], result)
                self.assertEqual(result['calls'], [])
                self.assertEqual(result['writes'], [])
                self.assertEqual(result['result']['level']['round_number'], 1)

    def test_default_planner_names_but_never_prepares_map_world(self):
        # Stage 5: benches and deployed items belong to the extension that
        # plans them. Without a world planner the core names them retained and
        # opaque, and makes no bench/deployed call.
        state = restore_state(buildables={'tables': [{'id': 'turbine@0_0_0', 'state': 'complete',
                                                      'counts': {'part': 1}}], 'carried': []},
                              deployed={'items': [{'equipment': 'equip_turbine_zm', 'owner': '2',
                                                   'zone': 'z', 'origin': [1, 2, 3],
                                                   'angles': [0, 0, 0], 'parent': 'world'}]})
        out = self.restore(state=state)
        self.assertEqual(out['error'], '')
        report = out['result']['report']
        for key in ('buildables', 'deployed'):
            self.assertIn(key, report['unsupported'])
            self.assertIn(key, report['retained'])
        self.assertFalse([c for c in out['calls'] if c[0] in ('build', 'place', 'take', 'built_notify')])

    def test_restore_routes_map_state_through_an_adapter(self):
        state = restore_state(power={'model': 'transit.switch', 'version': 1, 'data': {'state': 'unbuilt'}},
                              craftables={'turbine': True, 'jetgun_zm': True})
        without = self.restore(state=state)
        self.assertEqual(without['result']['report']['unsupported'],
                         ['power', 'craftable:turbine', 'craftable:jetgun_zm', 'character'])
        self.assertFalse([call for call in without['calls']
                          if call[0].startswith('adapter_') or call[0] == 'craftable_known'])

        with_adapter = self.restore(state=state,
                                    adapter={'name': 'fake',
                                             'known': ['turbine', 'jetgun_zm']})
        self.assertEqual(with_adapter['result']['report']['unsupported'], ['character'])
        calls = with_adapter['calls']
        self.assertIn(['adapter_power'], calls)
        self.assertIn(['adapter_craftables', ['turbine', 'jetgun_zm']], calls)
        self.assertEqual([call for call in calls if call[0] == 'craftable_known'],
                         [['craftable_known', 'turbine'],
                          ['craftable_known', 'jetgun_zm']])

    def test_restore_reports_unknown_craftable_and_replays_known_items(self):
        state = restore_state(craftables={'mystery': True, 'turbine': True})
        result = self.restore(state=state, adapter={'name': 'fake', 'known': ['turbine']})
        self.assertIn('craftable:mystery', result['result']['report']['unsupported'])
        self.assertIn(['adapter_craftables', ['turbine']], result['calls'])

    def test_restore_already_open_door_is_not_toggled_closed(self):
        world_value = restore_world()
        world_value['doors'][0]['_door_open'] = 1
        result = self.restore(world_value=world_value)
        self.assertFalse([call for call in result['calls'] if call[0] == 'trigger_off'])
        self.assertTrue(any(entry.startswith('door-already-open:')
                            for entry in result['result']['report']['restored']))

    def test_debris_snapshot_recovers_deleted_triggers(self):
        captured = self.run_gsc(op='capture', world=restore_world(), snapshot=True)
        self.assertEqual(captured['result']['debris'], [])
        # The snapshot is taken at init; an opened debris deletes its trigger
        # afterwards, so capture recovers it from the difference.
        captured = self.run_gsc(op='capture', world=restore_world(), snapshot=True,
                                open_debris=['junk'])
        self.assertEqual(captured['result']['debris'], ['junk@100_100_100'])

    def test_debris_opened_by_retained_script_flag(self):
        # A map-level custom_debris_function keeps the trigger and sets the
        # script_flag it declared at init (generic restore re-derives the same
        # ids), so capture counts the debris as opened with no deletion. This
        # is also the whole runtime path over the flag registry: it must never
        # touch a struct the guest VM would index ("struct is not an array",
        # zm_ccube_u_waw 2026-11-10) — see snapshot_debris.
        world = restore_world()
        world['level']['flag'] = {'junk': 1}
        captured = self.run_gsc(op='capture', world=world, snapshot=True)
        self.assertEqual(captured['result']['debris'], ['junk@100_100_100'])
        self.assertEqual(captured['skipped'], 0)
        # A cleared flag closes the same debris again: presence plus flag state,
        # not entity deletion, is the source of truth here.
        world['level']['flag'] = {}
        captured = self.run_gsc(op='capture', world=world, snapshot=True)
        self.assertEqual(captured['result']['debris'], [])

    def test_unresolvable_debris_identities_refuse_the_save(self):
        # An identity init cannot derive means the debris set is not
        # trustworthy on this map: opened debris would replay wrong. The
        # capture refuses loudly instead of writing a half state, through
        # capture's own failure channel (level.sq_error, which the store write
        # would reset on entry - here the write never runs).
        world = restore_world()
        world['debris'] = [{'script_flag': 'junk', 'zombie_cost': 750},
                           {'script_flag': 'solid', 'zombie_cost': 750}]
        captured = self.run_gsc(op='capture', world=world, snapshot=True)
        self.assertIsNone(captured['result'])
        self.assertEqual(captured['error'],
                         'capture: 2 debris identities unresolvable')


class GSCDebrisStructSubscriptMutationTests(unittest.TestCase):
    """Reintroduce a struct registry in snapshot_debris: the oracle must raise.

    gsc-tool 1.6.2.364 compiles every subscript to OP_EvalArray, whatever the
    key (`s["lit"]`, `s[name]`, `s[name + ""]`); only `s.field` compiles to
    OP_EvalFieldVariable. The guest raises "struct is not an array" on
    OP_EvalArray over a struct (zm_ccube_u_waw 2026-11-10, research/RECON.md).
    Each mutation keeps the parallel-array registry intact and only adds the
    struct access, so a red here is the struct subscript and nothing else.
    """

    ANCHOR_INIT = 'level.sq_debris_unresolved = 0;'
    ANCHOR_WRITE = 'level.sq_debris_flag_ids[level.sq_debris_flag_ids.size] = name;'
    KEYS = ('name', 'name + ""', '"junk@100_100_100"')

    @staticmethod
    def request():
        value = restore_world()
        value['level']['flag'] = {'junk': 1}
        return {'op': 'capture', 'world': value, 'snapshot': True}

    def fragment(self):
        source = (ROOT / 'mod' / '_savequit_capture.gsc').read_text()
        start = source.index(self.ANCHOR_INIT)
        end = source.index(self.ANCHOR_WRITE, start) + len(self.ANCHOR_WRITE)
        return source[start:end]

    def mutated(self, statement):
        old = self.fragment()
        new = old.replace(self.ANCHOR_INIT,
                          self.ANCHOR_INIT + '\n    level.sq_debris_flags = spawnstruct();')
        new = new.replace(self.ANCHOR_WRITE, statement + '\n        ' + self.ANCHOR_WRITE)
        return {'file': '_savequit_capture.gsc', 'old': old, 'new': new}

    @staticmethod
    def run_once(mutation=None):
        env = dict(os.environ)
        env.pop('SQ_OFFLINE_MUTATION', None)
        if mutation:
            env['SQ_OFFLINE_MUTATION'] = json.dumps(mutation)
        return subprocess.run(['node', str(ROOT / 'tools/lib/gsc_offline.js')],
                              input=json.dumps(GSCDebrisStructSubscriptMutationTests.request()) + '\n',
                              capture_output=True, text=True, env=env, timeout=60)

    def test_fragment_is_unique_in_the_source(self):
        source = (ROOT / 'mod' / '_savequit_capture.gsc').read_text()
        self.assertEqual(source.count(self.fragment()), 1)

    def test_unmutated_capture_counts_the_flagged_debris(self):
        # Control: the request itself is valid, so the reds below are not a
        # broken fixture.
        out = self.run_once()
        self.assertEqual(out.returncode, 0, out.stderr)
        self.assertEqual(json.loads(out.stdout)['result']['debris'], ['junk@100_100_100'])

    def test_struct_field_access_is_not_a_subscript(self):
        # OP_EvalFieldVariable: a named field on the same struct stays legal.
        out = self.run_once(self.mutated('level.sq_debris_flags.probe = ents[i].script_flag;'))
        self.assertEqual(out.returncode, 0, out.stderr)
        self.assertEqual(json.loads(out.stdout)['result']['debris'], ['junk@100_100_100'])

    def test_struct_subscript_raises_for_every_key_shape(self):
        for key in self.KEYS:
            for statement in ('if (isdefined(level.sq_debris_flags[%s])) continue;' % key,
                              'level.sq_debris_flags[%s] = ents[i].script_flag;' % key):
                with self.subTest(statement=statement):
                    out = self.run_once(self.mutated(statement))
                    self.assertNotEqual(out.returncode, 0, 'oracle stayed green: ' + statement)
                    self.assertIn('struct is not an array', out.stderr)


class GSCCaptureTests(GSCRunner):
    def capture(self, world_value=None, **request):
        request.setdefault('world', world_value if world_value is not None else world())
        return self.run_gsc(op='capture', **request)

    def test_capture_fills_every_schema_field(self):
        result = self.capture()
        self.assertEqual(result['error'], '')
        self.assertEqual(result['result'], expected_capture())
        self.assertEqual(set(result['result']), {row[0] for row in ROWS})
        self.assertEqual(result['skipped'], 1)

    def test_capture_write_then_read_matches(self):
        captured = self.run_gsc(op='capture_write', world=world())
        self.assertEqual(captured['error'], '')
        self.assertEqual(captured['result'], {'state': expected_capture(), 'write': 1})
        self.assertTrue(captured['writes'])
        for key, value in captured['writes']:
            self.assertIn(key, declarations())
            decode_token(value)
        read = self.sequence([{'op': 'read', 'map': identity_key(expected_capture()['launch'])}], captured['keys'])
        self.assertEqual(read['result'][0]['value'], expected_capture())

    def test_capture_skips_duplicate_and_unidentifiable_entities(self):
        value = world()
        value['doors'] = value['doors'][:1] + [
            {'script_flag': 'OnGasDoorGar', 'origin': [-4835, -7493, -15], '_door_open': 1},
            {'script_flag': 'NoOrigin', '_door_open': 1},
            {'script_flag': 'Closed', 'origin': [9, 9, 9], '_door_open': 0},
        ]
        captured = self.capture(value)
        self.assertEqual(captured['error'], '')
        self.assertEqual(captured['result']['doors'], ['OnGasDoorGar@-483500_-749300_-1500'])
        self.assertEqual(captured['skipped'], 2)

    def test_capture_aborts_on_required_field_errors(self):
        cases = {
            'no map': lambda w: w.update(map=''),
            'bad map': lambda w: w.update(map='zm transit'),
            'no round': lambda w: w['level'].pop('round_number'),
            'round zero': lambda w: w['level'].update(round_number=0),
            'no score': lambda w: w['player'].pop('score'),
            'no character': lambda w: w['player'].pop('characterindex'),
            'no origin': lambda w: w['player'].pop('origin'),
            'no angles': lambda w: w['player'].pop('angles'),
            'negative clip': lambda w: w['player']['ammo'].update(ak74u_zm=[-1, 123]),
            'short origin': lambda w: w['player'].update(origin=[1, 2]),
            'no ammo entry': lambda w: w['player']['ammo'].pop('ak74u_zm'),
            'non-array perks': lambda w: w['player'].update(perks=7),
            'non-array primaries': lambda w: w['player'].update(primaries='ak74u_zm'),
            'no spawn speed': lambda w: w['level'].pop('zombie_move_speed'),
            'no spawn delay': lambda w: w['level'].pop('zombie_vars'),
            'negative spawn speed': lambda w: w['level'].update(zombie_move_speed=-1),
        }
        for label, mutate in cases.items():
            with self.subTest(label):
                value = world()
                mutate(value)
                captured = self.run_gsc(op='capture_write', world=value)
                self.assertIsNone(captured['result']['state'], captured)
                self.assertIsNone(captured['result']['write'], captured)
                self.assertTrue(captured['error'], captured)
                self.assertEqual(captured['writes'], [])

    def test_capture_rejects_four_primaries(self):
        value = world()
        value['player']['primaries'] = ['ak74u_zm', 'pnz_zm_up', 'third_zm', 'fourth_zm']
        value['player']['ammo']['third_zm'] = [1, 2]
        captured = self.run_gsc(op='capture_write', world=value)
        self.assertIsNone(captured['result']['state'])
        self.assertIn('more than three primaries', captured['error'])
        self.assertEqual(captured['writes'], [])

    def test_capture_minimal_world(self):
        value = {'map': 'zm_test', 'time': 1,
                 'player': {'lives': 0, 'characterindex': 0, 'score': 0, 'kills': 0, 'downs': 0,
                            'headshots': 0, 'origin': [0, 0, 0], 'angles': [0, 0, 0],
                            'perks': [], 'primaries': [], 'ammo': {}, 'held': []},
                 'level': {'solo_lives_given': 0, 'round_number': 1, 'zombie_move_speed': 1,
                           'zombie_vars': {'zombie_spawn_delay': 2}}}
        captured = self.capture(value)
        self.assertEqual(captured['error'], '')
        empty = expected_capture()
        empty.update(launch={'asset': 'zm_test', 'mode': 'zclassic', 'location': 'transit'}, map='zm_test', round=1, timestamp=1, character='0',
                     points=0, kills=0, downs=0, headshots=0, perks=[], equipment=[],
                     weapons=[None, None, None], melee='', origin=[0, 0, 0], angles=[0, 0, 0],
                     doors=[], power={"model": "generic.switch", "version": 1, "data": {"state": "unknown"}}, craftables={}, spawn_speed=1, spawn_delay=2)
        self.assertEqual(captured['result'], empty)
        self.assertEqual(captured['skipped'], 0)

    def test_capture_equipment_in_slot_is_not_duplicated(self):
        value = world()
        value['player']['primaries'] = ['riotshield_zm', 'ak74u_zm']
        value['player']['ammo']['riotshield_zm'] = [0, 0]
        captured = self.capture(value)
        self.assertEqual(captured['error'], '')
        self.assertEqual(captured['result']['equipment'], [])
        self.assertEqual(captured['result']['weapons'][0]['id'], 'riotshield_zm')

    def test_capture_deduplicates_perks(self):
        value = world()
        value['player']['perks'] = ['specialty_armorvest', 'specialty_armorvest',
                                    'specialty_fastreload']
        captured = self.capture(value)
        self.assertEqual(captured['error'], '')
        self.assertEqual(captured['result']['perks'],
                         ['specialty_armorvest', 'specialty_fastreload'])

    def test_capture_skips_unrepresentable_craftable_key(self):
        oversized = 'x' * 129
        value = world()
        value['level']['buildables_built'][oversized] = 1
        captured = self.capture(value)
        self.assertEqual(captured['error'], '')
        self.assertEqual(captured['result']['craftables'],
                         {'turbine': True, 'jetgun_zm': True})
        # One unidentifiable door plus the oversized key, skipped individually.
        self.assertEqual(captured['skipped'], 2)

    def test_capture_rejects_out_of_range_decimal(self):
        value = world()
        value['player']['origin'] = [1e39, 0, 0]
        captured = self.run_gsc(op='capture_write', world=value)
        self.assertIsNone(captured['result']['state'])
        self.assertIn('out of range', captured['error'])
        self.assertEqual(captured['writes'], [])

    def test_capture_never_measures_a_vector(self):
        """A vector has no size on the T6 VM: measuring one kills the caller."""
        source = (ROOT / 'mod/_savequit_capture.gsc').read_text()
        for name in ('origin', 'angles', 'value'):
            self.assertNotRegex(source, rf'\b{name}\.size')

    def test_capture_decimal_representation(self):
        value = world()
        value['player']['origin'] = [0.0004, -12345.6789, 12345.6789]
        value['player']['angles'] = [-179.9999, 179.9994, 0.0004]
        captured = self.capture(value)
        self.assertEqual(captured['error'], '')
        self.assertEqual(captured['result']['origin'], [0, -12345.679, 12345.679])
        self.assertEqual(captured['result']['angles'], [-180, 179.999, 0])


class GSCBuildableCaptureTests(GSCRunner):
    def test_preflight_rejects_unrepresentable_counts_before_replay(self):
        table = {'equipname': 'table', 'buildablezone': {'pieces': [
            {'modelname': 'a', 'buildablename': 'table'},
            {'modelname': 'a', 'buildablename': 'table'},
            {'modelname': 'b', 'buildablename': 'table'}]}}
        for counts, state_name, accepted in [
            ({}, 'none', True), ({'a': 2}, 'partial', True),
            ({'a': 2, 'b': 1}, 'complete', True),
            ({'a': 1}, 'partial', False), ({'missing': 1}, 'partial', False),
            ({'a': 2}, 'complete', False)]:
            with self.subTest(counts=counts, state=state_name):
                out = self.run_gsc(op='buildables_preflight', table=table,
                                   row={'counts': counts, 'state': state_name})
                self.assertEqual(out['result'] == 1, accepted)
                if not accepted:
                    self.assertTrue(out['error'])

    def test_counts_and_carried(self):
        pieces = [{'modelname': 'a', 'built': 1}, {'modelname': 'a', 'built': 1},
                  {'modelname': 'b', 'built': 0}]
        tables = [{'equipname': 'table', 'origin': [-1.6, 2.4, 0],
                   'buildablezone': {'pieces': pieces}}]
        out = self.run_gsc(op='buildables_snapshot', tables=tables,
                           carried={'default': {'modelname': 'b', 'buildablename': 'table'}})
        self.assertEqual(out['result'], {'tables': [{'id': 'table@-2_2_0',
            'state': 'partial', 'counts': {'a': 2}}], 'carried': [{'slot': 'default', 'buildable': 'table', 'model': 'b'}]})

    def test_empty_complete_and_duplicate_identity(self):
        for built, expected in [(0, 'none'), (1, 'complete')]:
            table = {'equipname': 'table', 'origin': [0, 0, 0],
                     'buildablezone': {'pieces': [{'modelname': 'a', 'built': built}]}}
            out = self.run_gsc(op='buildables_snapshot', tables=[table], carried=[])
            self.assertEqual(out['result']['tables'][0]['state'], expected)
            out = self.run_gsc(op='buildables_snapshot', tables=[table, table], carried=[])
            self.assertIsNone(out['result'])
            self.assertIn('duplicate table id', out['error'])

class GSCSurvivalPowerTests(GSCRunner):
    def test_always_on_provider_capture_and_conforming_resume(self):
        value = restore_world()
        value['primary_ids'] = ['ak74u_zm', 'm1911_zm']
        value['level']['zombie_equipment_list'] = {'riotshield_zm': 1}
        value['gametype'] = 'zstandard'
        value['level']['flag'] = {'power_on': 1}
        captured = self.run_gsc(op='capture', world=value)
        self.assertEqual(captured['error'], '', captured)
        self.assertEqual(captured['result']['power'], {
            'model': 'transit.always_on', 'version': 1, 'data': {'state': 'on'}})
        saved = restore_state(power=captured['result']['power'], buildables={'tables': [], 'carried': []})
        out = self.run_gsc(op='transaction', world=value, state=saved,
                           keys={'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_transit'})
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertFalse([c for c in out['calls'] if c[0].startswith('stock_')])

    def test_switch_envelope_on_survival_refuses_without_mutation(self):
        value = restore_world()
        value['primary_ids'] = ['ak74u_zm', 'm1911_zm']
        value['level']['zombie_equipment_list'] = {'riotshield_zm': 1}
        value['gametype'] = 'zstandard'
        value['level']['flag'] = {'power_on': 1}
        out = self.run_gsc(op='transaction', world=value,
                           state=restore_state(power={'model': 'transit.switch', 'version': 1,
                                                      'data': {'state': 'built_on'}}),
                           keys={'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_transit'})
        self.assertEqual(out['steps'][0], ['map_start', 0], out)
        self.assertIn('power-model-mismatch', out['error'])
        self.assertEqual(out['calls'], [])

    def test_v4_power_table_replay_reads_back_before_world(self):
        counts = {'p6_zm_buildable_pswitch_' + part: 1 for part in ('hand', 'body', 'lever')}
        tables = {'tables': [{'id': 'powerswitch@0_0_0', 'state': 'complete', 'counts': counts}], 'carried': []}
        out = GSCRestoreTests.transaction(self, saved={
            'power': {'model': 'transit.switch', 'version': 1, 'data': {'state': 'built_on'}},
            'buildables': tables})
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertIn('buildable-table:approximate', out['report']['unsupported'])
        calls = out['calls']
        self.assertLess(next(i for i, c in enumerate(calls) if c[0] == 'stock_power_trigger'),
                        next(i for i, c in enumerate(calls) if c[0] == 'trigger_off'))
        self.assertEqual(out['after']['buildables'], tables)

    def test_v4_power_table_disagreement_and_partial_unbuilt_refuse_without_mutation(self):
        for state, counts, power in [('none', {}, 'built_on'),
                                     ('partial', {'p6_zm_buildable_pswitch_hand': 1}, 'unbuilt')]:
            tables = {'tables': [{'id': 'powerswitch@0_0_0', 'state': state, 'counts': counts}], 'carried': []}
            out = GSCRestoreTests.transaction(self, saved={
                'power': {'model': 'transit.switch', 'version': 1, 'data': {'state': power}},
                'buildables': tables})
            self.assertEqual(out['steps'][0], ['map_start', 0], out)
            self.assertIn('power-conflict', out['error'])
            self.assertEqual(out['calls'], [])


class GSCLaunchIdentityTests(GSCRunner):
    def test_identity_gate_before_mutation(self):
        base = {'ui_gametype': 'zclassic', 'ui_zm_mapstartlocation': 'transit'}
        for live, accepted in [(base, True),
                ({**base, 'ui_zm_mapstartlocation': 'town'}, False),
                ({**base, 'ui_gametype': 'zstandard'}, False),
                ({**base, 'ui_zm_mapstartlocation': 'diner'}, False)]:
            with self.subTest(live=live):
                value = restore_world()
                value['primary_ids'] = ['ak74u_zm', 'm1911_zm']
                value['level']['zombie_equipment_list'] = {'riotshield_zm': 1}
                out = self.run_gsc(op='transaction', world=value, state=restore_state(),
                    keys={'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_transit'}, launch_dvars=live)
                if not accepted:
                    self.assertEqual(out['steps'][0], ['map_start', 0], out)
                    self.assertIn('no committed save', out['error'])
                    self.assertEqual(out['calls'], [])
                    self.assertEqual(out['initial'], out['after'])
                    self.assertFalse(out['exits'])
                else:
                    self.assertEqual(out['steps'][0], ['map_start', 1], out)

    def test_equal_unknown_tuple_resumes_core_only(self):
        # The tuple is well formed and equal to the live one, so it is data, not
        # a support decision. No extension owns it: the core restores the player
        # and names the world it does not touch.
        launch = {'asset': 'zm_transit', 'mode': 'zstandard', 'location': 'diner'}
        saved = restore_state(launch=launch)
        value = restore_world()
        value['primary_ids'] = ['ak74u_zm', 'm1911_zm']
        value['level']['zombie_equipment_list'] = {'riotshield_zm': 1}
        out = self.run_gsc(op='transaction', world=value, state=saved,
            keys={'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_transit'},
            launch_dvars={'ui_gametype': 'zstandard', 'ui_zm_mapstartlocation': 'diner'})
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertIn('map-extension-absent:zm_transit', out['report']['unsupported'])
        self.assertIn('power-unrecognized:transit.switch', out['report']['unsupported'])
        self.assertEqual([c for c in out['calls'] if 'power' in c[0]], [])
        self.assertFalse(out['exits'])

    def survival_transaction(self, **changes):
        saved = restore_state(launch={'asset': 'zm_transit', 'mode': 'zstandard', 'location': 'town'},
                              buildables={'tables': [], 'carried': []}, **changes)
        value = restore_world()
        saved['weapons'][0]['upgrade'] = 0
        value['gametype'] = 'zstandard'
        value['forbid_power_access'] = True
        value['primary_ids'] = ['ak74u_zm', 'm1911_zm']
        value['level']['zombie_equipment_list'] = {'riotshield_zm': 1}
        return self.run_gsc(op='transaction', world=value, state=saved,
            keys={'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_transit'},
            launch_dvars={'ui_gametype': 'zstandard', 'ui_zm_mapstartlocation': 'town'})

    def test_town_player_replay_without_power(self):
        out = self.survival_transaction()
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        expected = restore_state(); expected['weapons'][0]['upgrade'] = 0
        for field in ('round', 'points', 'kills', 'downs', 'headshots', 'weapons', 'perks', 'equipment', 'origin', 'angles'):
            self.assertEqual(out['after'][field], expected[field], field)
        self.assertFalse([c for c in out['calls'] if 'power' in c[0]])
        self.assertFalse(out['exits'])

    def test_town_unrepresentable_refuses_before_mutation(self):
        out = self.survival_transaction(craftables={'unknown': True})
        self.assertIn('survival: unsupported craftable', out['error'])
        self.assertEqual(out['initial'], out['after'])
        self.assertEqual(out['calls'], [])
        self.assertFalse(out['exits'])

    def nuketown_state(self, launch=None, **changes):
        launch = launch or {'asset': 'zm_nuked', 'mode': 'zstandard', 'location': 'nuked'}
        fields = dict(map='zm_nuked', launch=launch,
                      buildables={'tables': [], 'carried': []}, power={}, doors=[], debris=[])
        fields.update(changes)
        saved = restore_state(**fields)
        saved['weapons'][0]['upgrade'] = 0
        return saved

    def nuketown_world(self, debris=None, level_flag=None):
        value = restore_world(); value['map'] = 'zm_nuked'; value['gametype'] = 'zstandard'
        value['primary_ids'] = ['ak74u_zm', 'm1911_zm']
        value['level']['zombie_weapons'] = {'ak74u_zm': 1, 'm1911_zm': 1}
        # `zm_nuked.gsc:840-843`: register_melee_weapon_for_level stores each
        # name as a key of level.zombie_melee_weapon_list; the map declares
        # knife_zm as the initial melee. The fixture carries that real table
        # shape so validation is actually exercised, not bypassed.
        value['level']['zombie_melee_weapon_list'] = {
            'knife_zm': 'knife_zm', 'bowie_knife_zm': 'bowie_knife_zm',
            'tazer_knuckles_zm': 'tazer_knuckles_zm'}
        value['level']['zombie_melee_weapon_player_init'] = 'knife_zm'
        value['level']['zombie_equipment_list'] = {'riotshield_zm': 1}
        if debris is not None: value['debris'] = debris
        if level_flag is not None: value['level']['flag'] = level_flag
        # The five stock machines (zm_nuked_perks.gsc:327-356): a boundary
        # capture reads them into nuketown.world.
        value['nuketown'] = nuketown_machines()
        return value

    def nuketown_transaction(self, launch=None, world=None, **changes):
        launch = launch or {'asset': 'zm_nuked', 'mode': 'zstandard', 'location': 'nuked'}
        saved = self.nuketown_state(launch=launch, **changes)
        value = world if world is not None else self.nuketown_world()
        return self.run_gsc(op='transaction', world=value, state=saved, publish=True,
            keys={'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_nuked'},
            launch_dvars={'ui_gametype': launch['mode'], 'ui_zm_mapstartlocation': launch['location']})

    def test_nuketown_player_operation_order(self):
        out = self.nuketown_transaction()
        operations = out['operations']
        start = operations.index('restore__sync_perks')
        self.assertEqual(operations[start:start + 3], [
            'restore__sync_perks', 'restore__apply_restore', 'restore__verify_player'])
        # The extension declares its world omissions during planning, before the
        # first mutation, not as a patch after the readback.
        self.assertLess(operations.index('nuketown__report_world'), start)

    def test_nuketown_extension_is_selected_by_the_measured_tuple(self):
        accepted = {'asset': 'zm_nuked', 'mode': 'zstandard', 'location': 'nuked'}
        for launch in (accepted,
                       {**accepted, 'mode': 'zclassic'},
                       {**accepted, 'location': 'town'},
                       {**accepted, 'location': 'transit'}):
            with self.subTest(launch=launch):
                out = self.nuketown_transaction(launch=launch)
                # A well-formed unequal tuple is accepted as an unknown identity
                # and gets the core alone; only the measured tuple selects the
                # Nuketown extension.
                self.assertEqual(out['steps'][0], ['map_start', 1], out)
                if launch == accepted:
                    self.assertIn('nuketown-machines', out['report']['unsupported'])
                    self.assertNotIn('map-extension-absent:zm_nuked', out['report']['unsupported'])
                else:
                    self.assertIn('map-extension-absent:zm_nuked', out['report']['unsupported'])
                    self.assertNotIn('nuketown-machines', out['report']['unsupported'])
                self.assertFalse(out['exits'])

    def test_nuketown_player_replay_and_warning(self):
        out = self.nuketown_transaction()
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        expected = restore_state(); expected['weapons'][0]['upgrade'] = 0
        for field in ('round', 'points', 'kills', 'downs', 'headshots', 'weapons', 'perks', 'equipment', 'origin', 'angles'):
            self.assertEqual(out['after'][field], expected[field], field)
        self.assertIn('nuketown-machines', out['report']['unsupported'])
        self.assertIn('nuketown-machines: perk machines and Pack-a-Punch not restored', out['warning'])
        self.assertNotIn('nuketown-doors', out['report']['unsupported'])
        self.assertNotIn('nuketown-debris', out['report']['unsupported'])
        self.assertFalse(out['exits'])
        # The round boundary after the resume runs the adapter's own capture and
        # writes it: the player-only state must round-trip through the store.
        self.assertEqual([step[0] for step in out['steps']], ['map_start', 'boundary', 'readback'], out)
        self.assertEqual(out['steps'][1][1], 1, out)
        self.assertEqual(out['steps'][2][1]['round'], expected['round'], out)

    def test_nuketown_opened_debris_keeps_its_trigger(self):
        # Nuketown's custom_debris_function sets the trigger's script_flag and
        # breaks without deleting the trigger (zm_nuked.gsc:1048-1162). Capture
        # must read that flag; the generic "snapshot minus still present" diff
        # would report nothing here.
        world_value = self.nuketown_world(
            debris=[{'script_flag': 'nuked_junk', 'origin': [1, 1, 1],
                     'zombie_cost': 1000}],
            level_flag={'nuked_junk': 1})
        captured = self.run_gsc(op='capture', world=world_value, snapshot=True,
            launch_dvars={'ui_gametype': 'zstandard', 'ui_zm_mapstartlocation': 'nuked'})
        self.assertEqual(captured['error'], '')
        self.assertEqual(captured['result']['debris'], ['nuked_junk@100_100_100'])

    def test_nuketown_captured_debris_is_named_on_resume(self):
        # End-to-end: the saved state produced by capture carries the opened
        # debris, and resuming from it names `nuketown-debris` instead of
        # silently dropping the world element.
        world_value = self.nuketown_world(
            debris=[{'script_flag': 'nuked_junk', 'origin': [1, 1, 1],
                     'zombie_cost': 1000}],
            level_flag={'nuked_junk': 1})
        launch_dvars = {'ui_gametype': 'zstandard',
                        'ui_zm_mapstartlocation': 'nuked'}
        captured = self.run_gsc(op='capture', world=world_value, snapshot=True,
                                launch_dvars=launch_dvars)
        self.assertEqual(captured['error'], '')
        saved = captured['result']
        self.assertEqual(saved['debris'], ['nuked_junk@100_100_100'])
        out = self.run_gsc(op='transaction', world=self.nuketown_world(),
            state=saved, publish=True,
            keys={'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_nuked'},
            launch_dvars=launch_dvars)
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertIn('nuketown-debris', out['report']['unsupported'])
        self.assertIn('nuketown-debris: cleared debris not restored', out['warning'])
        self.assertFalse(out['exits'])

    def test_nuketown_boundary_capture_recovers_surviving_debris(self):
        # The adapter register takes the init snapshot itself. Without that call
        # level.sq_debris_all is absent, the boundary save writes debris: [] and
        # an opened Nuketown debris would vanish with no warning.
        world_value = self.nuketown_world(
            debris=[{'script_flag': 'nuked_junk', 'origin': [1, 1, 1],
                     'zombie_cost': 1000}],
            level_flag={'nuked_junk': 1})
        out = self.nuketown_transaction(world=world_value,
                                        debris=['nuked_junk@100_100_100'])
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(out['steps'][-1][1]['debris'],
                         ['nuked_junk@100_100_100'], out)
        self.assertIn('nuketown-debris', out['report']['unsupported'])
        self.assertIn('nuketown-debris: cleared debris not restored', out['warning'])
        self.assertFalse(out['exits'])

    def test_nuketown_world_rows_are_named_not_dropped(self):
        out = self.nuketown_transaction(doors=['OnGasDoorGar@-483500_-749300_-1500'],
                                        debris=['junk@100_100_100'])
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertIn('nuketown-doors', out['report']['unsupported'])
        self.assertIn('nuketown-debris', out['report']['unsupported'])
        self.assertIn('nuketown-doors: open doors not restored', out['warning'])
        self.assertIn('nuketown-debris: cleared debris not restored', out['warning'])
        self.assertFalse(out['exits'])

    def test_nuketown_perk_without_a_machine_refuses_without_mutation(self):
        # specialty_finalstand has an HUD icon row for zm_nuked but the map ships
        # no Who's Who machine. The provider's zones column is material
        # availability, not the machine list, so it cannot be the gate.
        out = self.nuketown_transaction(perks=['specialty_finalstand'])
        self.assertEqual(out['steps'][0], ['map_start', 0], out)
        self.assertIn('nuketown: unsupported player perk', out['error'])
        self.assertEqual(out['initial'], out['after'])
        self.assertEqual(out['calls'], [])
        self.assertFalse(out['exits'])

    def test_nuketown_unknown_player_perk_refuses_without_mutation(self):
        out = self.nuketown_transaction(perks=['unknown_perk'])
        self.assertIn('nuketown: unsupported player perk', out['error'])
        self.assertEqual(out['initial'], out['after'])
        self.assertEqual(out['calls'], [])
        self.assertFalse(out['exits'])

    def test_nuketown_unknown_loadout_refuses_without_mutation(self):
        cases = [(dict(equipment=['equip_turbine_zm']), 'nuketown: unsupported player equipment'),
                 (dict(weapons=[{'id': 'unknown_weapon_zm', 'clip': 1, 'reserve': 1, 'upgrade': 0}, None, None]),
                  'nuketown: unsupported player weapon')]
        for change, expected in cases:
            with self.subTest(expected=expected):
                out = self.nuketown_transaction(**change)
                self.assertEqual(out['steps'][0], ['map_start', 0], out)
                self.assertIn(expected, out['error'])
                self.assertEqual(out['initial'], out['after'])
                self.assertEqual(out['calls'], [])
                self.assertFalse(out['exits'])

    def test_nuketown_unknown_melee_refuses_without_mutation(self):
        # takeallweapons() runs before the melee grant, so an unregistered id
        # must be refused by validate() while the player is still untouched.
        out = self.nuketown_transaction(melee='unknown_melee_zm')
        self.assertEqual(out['steps'][0], ['map_start', 0], out)
        self.assertIn('nuketown: unsupported player melee unknown_melee_zm', out['error'])
        self.assertEqual(out['initial'], out['after'])
        self.assertEqual(out['calls'], [])
        self.assertIsNone(out.get('report'))
        self.assertFalse(out['exits'])

    def test_nuketown_registered_melees_replay(self):
        for melee in ('knife_zm', 'bowie_knife_zm', 'tazer_knuckles_zm'):
            with self.subTest(melee=melee):
                out = self.nuketown_transaction(melee=melee)
                self.assertEqual(out['steps'][0], ['map_start', 1], out)
                self.assertIn(['giveweapon', melee], out['calls'])
                self.assertEqual(out['after']['melee'], melee, out)
                self.assertFalse(out['exits'])

    def test_nuketown_empty_melee_uses_the_map_default(self):
        cases = (('knife_zm', 'knife_zm'), ('bowie_knife_zm', 'bowie_knife_zm'))
        for declared, granted in cases:
            with self.subTest(declared=declared):
                value = self.nuketown_world()
                value['level']['zombie_melee_weapon_player_init'] = declared
                out = self.nuketown_transaction(melee='', world=value)
                self.assertEqual(out['steps'][0], ['map_start', 1], out)
                self.assertIn(['giveweapon', granted], out['calls'])
                self.assertEqual(out['after']['melee'], granted, out)
                self.assertFalse(out['exits'])

    def test_nuketown_unrepresentable_default_refuses_without_mutation(self):
        # An empty saved melee falls back to the map's declared initial melee;
        # that default must itself be in the registry, not trusted blindly.
        for setup in ('unregistered default', 'missing registry'):
            with self.subTest(setup=setup):
                value = self.nuketown_world()
                if setup == 'unregistered default':
                    value['level']['zombie_melee_weapon_player_init'] = 'unknown_melee_zm'
                else:
                    del value['level']['zombie_melee_weapon_list']
                out = self.nuketown_transaction(melee='', world=value)
                self.assertEqual(out['steps'][0], ['map_start', 0], out)
                self.assertIn('nuketown: unsupported player melee', out['error'])
                self.assertEqual(out['initial'], out['after'])
                self.assertEqual(out['calls'], [])
                self.assertFalse(out['exits'])

    def test_nuketown_progression_refuses_without_mutation(self):
        cases = [dict(craftables={'turbine': True}),
                 dict(power={'model': 'transit.always_on', 'version': 1, 'data': {'state': 'on'}}),
                 dict(wonder_quest={'step': True}),
                 dict(buildables={'tables': [{'id': 'powerswitch@0_0_0', 'state': 'partial',
                                              'counts': {'p6_zm_buildable_pswitch_hand': 1}}], 'carried': []}),
                 dict(deployed={'items': [{'equipment': 'equip_turbine_zm', 'owner': '2', 'zone': '',
                                            'origin': [0, 0, 0], 'angles': [0, 0, 0], 'parent': 'world'}]})]
        for change in cases:
            with self.subTest(change=change):
                out = self.nuketown_transaction(**change)
                self.assertEqual(out['steps'][0], ['map_start', 0], out)
                self.assertIn('nuketown: map progression is not restorable', out['error'])
                self.assertEqual(out['initial'], out['after'])
                self.assertEqual(out['calls'], [])
                self.assertFalse(out['exits'])

    def test_highrise_measured_launch_selects_extension(self):
        out = self.highrise_foundation()
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(out['extension_id'], 'highrise')
        self.assertFalse(out['core_only'])
        self.assertEqual(out['extension_key'], 'zm_highrise/zclassic/rooftop')
        self.assertNotIn('map-extension-absent:zm_highrise', out['report']['unsupported'])
        # The boundary writes the map-owned world payload of the live draw.
        self.assertEqual(out['steps'][2][1]['power'], self.highrise_world_payload())

    def test_highrise_registry_uses_tuple_in_both_row_orders(self):
        actual = dict(id='highrise', entrypoint='highrise', asset='zm_highrise',
                      mode='zclassic', location='rooftop')
        other = dict(actual, id='other-location', location='other')
        for rows in ([other, actual], [actual, other]):
            for location, expected in [('rooftop', 'highrise'), ('other', 'other-location')]:
                with self.subTest(rows=rows, location=location):
                    saved = self.highrise_saved()
                    saved['launch']['location'] = location
                    out = self.run_gsc(op='transaction', world=self.highrise_world(),
                        state=saved, registry_rows=rows,
                        keys={'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_highrise'},
                        launch_dvars={'ui_gametype': 'zclassic',
                                      'ui_zm_mapstartlocation': location})
                    self.assertEqual(out['steps'][0], ['map_start', 1], out)
                    self.assertEqual(out['extension_id'], expected)
                    self.assertEqual(out['extension_key'], 'zm_highrise/zclassic/' + location)
                    self.assertNotIn('map-extension-absent:zm_highrise', out['report']['unsupported'])

    def highrise_profile(self):
        # The adapter's own builder, so the fixture cannot drift from capture.
        out = self.run_gsc(op='highrise_profile')
        self.assertEqual(out['error'], '')
        return out['result']

    def highrise_world_payload(self, layout=None, power='off', bought=False):
        # Built by the extension's own format module, never by hand.
        out = self.run_gsc(op='highrise_format', build={
            'machines': layout or HIGHRISE_FRESH, 'power': power, 'bought': bought})
        self.assertEqual(out['error'], '')
        return out['result']['built']

    def test_highrise_profile_is_declared_once(self):
        self.assertEqual(self.highrise_profile(),
                         {'model': 'highrise.player', 'version': 1, 'data': {}})

    def highrise_world(self):
        # Stock-shaped Die Rise, not a relabelled Nuketown:
        #  * level.buildables_built["pap"] = 1 is written unconditionally by the
        #    zclassic/rooftop main (zm_highrise_classic.gsc:38);
        #  * every registered trigger gets a level.buildable_stubs row with
        #    state "none" until a piece is built (_zm_buildables.gsc:1259,
        #    1342-1424; triggers in zm_highrise_buildables.gsc:88-141);
        #  * the map registers equip_springpad_zm (zm_highrise.gsc:797) and only
        #    springpad/slipgun are equipment (zm_highrise.gsc:982-994);
        #  * the connect callback setperks specialty_fastmantle
        #    (zm_highrise_classic.gsc:113,124-128), so player getperks() always
        #    reports it. setperk installs no perk_think, hence
        #    perks_without_think: a "<perk>_stop" notify must not remove it.
        # Without this socle the stock/progression split is never exercised and
        # a green suite proves nothing.
        value = self.nuketown_world()
        # Die Rise has no Nuketown sky machines: its own machine world follows.
        del value['nuketown']
        value['map'] = 'zm_highrise'; value['gametype'] = 'zclassic'
        value['player']['perks'] = ['specialty_fastmantle']
        value['player']['perks_without_think'] = ['specialty_fastmantle']
        value['level']['buildables_built'] = {'pap': 1}
        value['level']['buildable_stubs'] = [{
            'equipname': 'springpad_zm', 'origin': [0, 0, 0], 'built': 0,
            'buildablezone': {'pieces': [
                {'buildablename': 'springpad_zm',
                 'modelname': 'p6_zm_buildable_tramplesteam_door', 'built': 0},
                {'buildablename': 'springpad_zm',
                 'modelname': 'p6_zm_buildable_tramplesteam_bellows', 'built': 0},
            ]},
        }]
        # The Sliquifier bench registers its own stub too
        # (zm_highrise_buildables.gsc:91-101); capture reads its stock
        # stub.bought (_zm_buildables.gsc:2089).
        value['level']['buildable_stubs'].append({
            'equipname': 'slipgun_zm', 'origin': [10, 0, 0], 'built': 0,
            'buildablezone': {'pieces': [
                {'buildablename': 'slipgun_zm',
                 'modelname': 'p6_zm_buildable_slipgun_extinguisher', 'built': 0},
            ]},
        })
        value['level']['zombie_equipment_list'] = {'equip_springpad_zm': 'equip_springpad_zm'}
        # Seven perk anchors, elevators and machines spawned but not yet linked,
        # the switch thread waiting and power off: the fresh map at custom init
        # (research/die-rise-step2-design.md Q6). The stock linkage runs after
        # arm() in the oracle.
        value['highrise'] = {'layout': dict(HIGHRISE_FRESH), 'power_on': 0}
        return value

    def highrise_farmgirl_world(self):
        # The farmgirl draw. survival_init sets level.use_female_animations
        # (zm_highrise.gsc:52-58); case 2 calls set_player_is_female(1)
        # (:1178-1186), which setperks specialty_gpsjammer
        # (_zm_utility.gsc:4679-4686). Solo draws the character index at random
        # (:1231-1245), so one match in four plays it. setperk installs no
        # perk_think, like the map's fastmantle.
        value = self.highrise_world()
        value['player']['perks'] = ['specialty_fastmantle', 'specialty_gpsjammer']
        value['player']['perks_without_think'] = ['specialty_fastmantle',
                                                  'specialty_gpsjammer']
        return value

    def highrise_saved(self, **changes):
        launch = {'asset': 'zm_highrise', 'mode': 'zclassic', 'location': 'rooftop'}
        # A real Die Rise save always carries the map's stock perk: capture reads
        # player getperks() after the connect callback granted it
        # (zm_highrise_classic.gsc:113). The default save models that.
        fields = dict(perks=['specialty_fastmantle', 'specialty_armorvest'],
                      power=self.highrise_profile(), equipment=['equip_springpad_zm'])
        fields.update(changes)
        return self.nuketown_state(launch=launch, map='zm_highrise', **fields)

    def highrise_transaction(self, saved, world=None):
        value = world if world is not None else self.highrise_world()
        return self.run_gsc(op='transaction', world=value, state=saved, publish=True,
            keys={'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_highrise'},
            launch_dvars={'ui_gametype': 'zclassic', 'ui_zm_mapstartlocation': 'rooftop'})

    def highrise_foundation(self, **changes):
        return self.highrise_transaction(self.highrise_saved(**changes))

    def test_highrise_foundation_replays_and_reports_omissions(self):
        out = self.highrise_foundation()
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        expected = restore_state(); expected['weapons'][0]['upgrade'] = 0
        expected['equipment'] = ['equip_springpad_zm']
        # The map grants specialty_fastmantle at connect (zm_highrise_classic.gsc
        # :113); the resume keeps it and adds nothing else.
        expected['perks'] = ['specialty_fastmantle', 'specialty_armorvest']
        for field in ('round', 'points', 'kills', 'downs', 'headshots', 'weapons', 'perks', 'equipment', 'origin', 'angles'):
            self.assertEqual(out['after'][field], expected[field], field)
        self.assertEqual([step[0] for step in out['steps']], ['map_start', 'boundary', 'readback'], out)
        self.assertEqual(out['steps'][1][1], 1, out)
        # The boundary re-captures through the adapter; the readback proves the
        # writer used the single highrise.world declaration and dropped the map
        # socle instead of publishing it as player progression.
        written = out['steps'][2][1]
        self.assertEqual(written['power'], self.highrise_world_payload())
        self.assertEqual(written['craftables'], {}, out)
        self.assertEqual(written['buildables'], {'tables': [], 'carried': []}, out)
        sentences = {
            'machines': 'die-rise-machines: perk machines and Pack-a-Punch assignments not restored (stock elevators redraw them)',
            'power': 'die-rise-power: power switch not restored',
            'buildables': 'die-rise-buildables: buildables and carried pieces not restored',
            'pap': 'die-rise-pap: Pack-a-Punch weapon processing not restored',
            'quest-state': 'die-rise-quest-state: quest milestones not restored',
            'escape-pod': 'die-rise-escape-pod: escape pod state not restored',
            'elevator-phase': 'die-rise-elevator-phase: elevator floors and travel phase restart on stock routes',
        }
        for key, sentence in sentences.items():
            self.assertIn('die-rise-' + key, out['report']['unsupported'])
            self.assertIn(sentence, out['warning'])
        # Doors and debris are conditional, like Nuketown: this save holds none.
        self.assertNotIn('die-rise-doors', out['report']['unsupported'])
        self.assertNotIn('die-rise-debris', out['report']['unsupported'])
        self.assertNotIn('die-rise-doors:', out['warning'])
        self.assertNotIn('die-rise-debris:', out['warning'])

    def test_highrise_open_door_and_debris_are_reported_when_saved(self):
        # The conditional report must still name what the save actually holds.
        out = self.highrise_foundation(doors=['OnGasDoorGar@-483500_-749300_-1500'],
                                       debris=['junk@100_100_100'])
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertIn('die-rise-doors', out['report']['unsupported'])
        self.assertIn('die-rise-debris', out['report']['unsupported'])
        self.assertIn('die-rise-doors: open doors not restored', out['warning'])
        self.assertIn('die-rise-debris: cleared debris not restored', out['warning'])

    def test_highrise_capture_and_restore_agree_on_the_measured_tuple(self):
        # Step 3 captures unknown tuples; for Die Rise the measured tuple is in
        # the registry, so boundary capture and the load gate must agree.
        out = self.highrise_foundation()
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        written = out['steps'][2][1]
        self.assertEqual(written['launch'],
                         {'asset': 'zm_highrise', 'mode': 'zclassic', 'location': 'rooftop'})
        self.assertEqual(written['power'], self.highrise_world_payload())
        replay = self.run_gsc(op='transaction', world=self.highrise_world(), state=written,
            keys={'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_highrise'},
            launch_dvars={'ui_gametype': 'zclassic', 'ui_zm_mapstartlocation': 'rooftop'})
        self.assertEqual(replay['steps'][0], ['map_start', 1], replay)

    def test_highrise_fixture_carries_the_real_stock_socle(self):
        # Guard the guard: if the fixture loses its stock socle again, the
        # boundary test becomes green without proving the split it exists for.
        world = self.highrise_world()
        self.assertEqual(world['level']['buildables_built'], {'pap': 1})
        stubs = world['level']['buildable_stubs']
        self.assertEqual([stub['equipname'] for stub in stubs], ['springpad_zm', 'slipgun_zm'])
        for stub in stubs:
            self.assertTrue(stub['buildablezone']['pieces'])
            self.assertFalse(any(piece['built'] for piece in stub['buildablezone']['pieces']))
            self.assertNotIn('bought', stub)
        # Seven unlinked machines on a stock-valid draw, power off.
        self.assertEqual(world['highrise'], {'layout': HIGHRISE_FRESH, 'power_on': 0})
        self.assertEqual(world['level']['zombie_equipment_list'],
                         {'equip_springpad_zm': 'equip_springpad_zm'})
        self.assertEqual(world['player']['perks'], ['specialty_fastmantle'])
        self.assertEqual(world['player']['perks_without_think'], ['specialty_fastmantle'])

    def test_highrise_stock_socle_saves_at_the_boundary(self):
        # (a) The stock world must save: level.buildables_built["pap"] = 1
        # (zm_highrise_classic.gsc:38) and one "none" springpad row
        # (_zm_buildables.gsc:1259,1342-1424) are the map, not the player.
        out = self.highrise_foundation()
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(out['steps'][1], ['boundary', 1], out)
        written = out['steps'][2][1]
        self.assertEqual(written['craftables'], {}, out)
        self.assertEqual(written['buildables'], {'tables': [], 'carried': []}, out)
        self.assertIn('die-rise-machines', out['report']['unsupported'])
        self.assertEqual(out['after']['round'], restore_state()['round'])
        self.assertFalse(out['exits'])

    def test_highrise_stock_perk_saves_at_the_boundary(self):
        # (a) The map setperks specialty_fastmantle at connect
        # (zm_highrise_classic.gsc:113,124-128), so player getperks() always
        # reports it and every honest boundary capture carries it. It is map
        # socle: no provider row, no elevator machine, not progression.
        out = self.highrise_foundation()
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(out['steps'][1], ['boundary', 1], out)
        written = out['steps'][2][1]
        self.assertIn('specialty_fastmantle', written['perks'], out)
        self.assertFalse(out['exits'])

    def test_highrise_resume_keeps_the_stock_and_machine_perks(self):
        # (b) A resume in the stock world keeps the map's own perk and the
        # machine perk the save holds. The stock perk has no provider row or
        # machine, so the machine allowlist alone would refuse every Die Rise
        # save.
        out = self.highrise_foundation()
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertIn('specialty_fastmantle', out['after']['perks'], out)
        self.assertIn('specialty_armorvest', out['after']['perks'], out)
        self.assertNotIn(['give_perk', 'specialty_fastmantle'], out['calls'])
        self.assertFalse(out['exits'])

    def test_highrise_stock_only_save_resumes_and_regrants_with_setperk(self):
        # (c) A save whose only perk is the map's stock perk resumes. When the
        # live player lost it, restore re-gives it with setperk, never
        # give_perk: give_perk starts perk_think (_zm_perks.gsc:2062,2152-2176)
        # and a later <perk>_stop notify would remove a perk nobody bought.
        out = self.highrise_foundation(perks=['specialty_fastmantle'])
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(out['after']['perks'], ['specialty_fastmantle'], out)
        world = self.highrise_world()
        world['player']['perks'] = []
        out = self.highrise_transaction(
            self.highrise_saved(perks=['specialty_fastmantle']), world)
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertIn(['setperk', 'specialty_fastmantle'], out['calls'])
        self.assertNotIn(['give_perk', 'specialty_fastmantle'], out['calls'])
        self.assertEqual(out['after']['perks'], ['specialty_fastmantle'], out)
        self.assertFalse(out['exits'])

    def test_highrise_unknown_player_perk_refuses_without_mutation(self):
        # (d) The stock allowlist must not widen the gate to an unknown id.
        out = self.highrise_foundation(
            perks=['specialty_fastmantle', 'unknown_perk'])
        self.assertEqual(out['steps'][0], ['map_start', 0], out)
        self.assertIn('die-rise: unsupported player perk unknown_perk',
                      out['error'])
        self.assertEqual(out['initial'], out['after'])
        self.assertEqual(out['calls'], [])
        self.assertFalse(out['exits'])

    def test_highrise_save_missing_the_stock_perk_fails_loud(self):
        # The harness now models perk_think: a perk granted by setperk (the
        # map's fastmantle) cannot be removed by "<perk>_stop"
        # (_zm_perks.gsc:2062,2152-2176). A save that contradicts the map socle
        # therefore fails the perk readback instead of silently dropping the
        # map's own perk; the rollback reinstates the pre-restore state.
        out = self.highrise_foundation(perks=['specialty_armorvest'])
        self.assertEqual(out['steps'][0], ['map_start', 0], out)
        self.assertIn(['player_notify', 'specialty_fastmantle_stop'], out['calls'])
        self.assertIn('perk count', out['error'])
        self.assertIn('rollback succeeded', out['error'])
        self.assertEqual(out['after']['perks'], ['specialty_fastmantle'], out)
        self.assertFalse(out['exits'])

    def test_highrise_legacy_stock_payload_is_accepted(self):
        # Payloads written before the socle was stripped carry the stock marker
        # and a "none" table. They must still resume; only real progression is
        # refused.
        saved = self.highrise_saved()
        saved['craftables'] = {'pap': True}
        saved['buildables'] = {'tables': [
            {'id': 'springpad_zm@0_0_0', 'state': 'none', 'counts': {}}], 'carried': []}
        out = self.highrise_transaction(saved)
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(out['after']['round'], saved['round'])
        self.assertIn('die-rise-machines', out['report']['unsupported'])
        self.assertFalse(out['exits'])

    def test_highrise_legacy_stock_tables_report_as_buildables(self):
        # Die Rise has no plan_world: the compat planner (plan_world_default)
        # owns the map. The stock "none" rows a pre-strip payload carries are
        # therefore reported once, by the socle, as buildables unsupported and
        # retained. Pins that report vocabulary: the socle names the payload
        # category, never a per-table buildable-table:* entry, and nothing is
        # prepared or applied from it.
        saved = self.highrise_saved()
        saved['craftables'] = {'pap': True}
        saved['buildables'] = {'tables': [
            {'id': 'springpad_zm@0_0_0', 'state': 'none', 'counts': {}}], 'carried': []}
        out = self.highrise_transaction(saved)
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertIn('buildables', out['report']['unsupported'])
        self.assertIn('buildables', out['report']['retained'])
        self.assertFalse(any(key.startswith('buildable-table')
                             for key in out['report']['unsupported']))
        self.assertFalse([c for c in out['calls']
                          if c[0] in ('build', 'place', 'take', 'built_notify')])
        self.assertFalse(out['exits'])

    def test_highrise_built_table_refuses_before_mutation(self):
        # (b) An honest captured payload from a world with one springpad piece
        # built must be refused before any mutation.
        world = self.highrise_world()
        world['level']['buildable_stubs'][0]['buildablezone']['pieces'][0]['built'] = 1
        captured = self.run_gsc(op='capture', world=world,
            launch_dvars={'ui_gametype': 'zclassic', 'ui_zm_mapstartlocation': 'rooftop'})
        self.assertEqual(captured['error'], '', captured)
        saved = captured['result']
        self.assertEqual(saved['craftables'], {'pap': True}, saved['craftables'])
        self.assertEqual(saved['buildables']['tables'][0]['state'], 'partial')
        out = self.highrise_transaction(saved)
        self.assertEqual(out['steps'][0], ['map_start', 0], out)
        self.assertIn('die-rise: map progression is not restorable in this version',
                      out['error'])
        self.assertEqual(out['initial'], out['after'])
        self.assertEqual(out['calls'], [])
        self.assertFalse(out['exits'])

    def test_highrise_carried_piece_refuses_before_mutation(self):
        # (b) A piece in hand is real progression, captured through the stock
        # player.current_buildable_pieces field.
        world = self.highrise_world()
        world['player']['current_buildable_pieces'] = {'default': {
            'buildablename': 'springpad_zm', 'modelname': 'p6_zm_buildable_tramplesteam_door'}}
        captured = self.run_gsc(op='capture', world=world,
            launch_dvars={'ui_gametype': 'zclassic', 'ui_zm_mapstartlocation': 'rooftop'})
        self.assertEqual(captured['error'], '', captured)
        saved = captured['result']
        self.assertEqual(len(saved['buildables']['carried']), 1, saved['buildables'])
        out = self.highrise_transaction(saved)
        self.assertEqual(out['steps'][0], ['map_start', 0], out)
        self.assertIn('die-rise: map progression is not restorable in this version',
                      out['error'])
        self.assertEqual(out['initial'], out['after'])
        self.assertEqual(out['calls'], [])
        self.assertFalse(out['exits'])

    def test_highrise_progression_refuses_without_mutation(self):
        profile = self.highrise_profile()
        cases = [
            ('craftables', dict(craftables={'slipgun_zm': True})),
            ('power model', dict(power=dict(profile, model='transit.switch'))),
            ('power version', dict(power=dict(profile, version=2))),
            ('power data', dict(power=dict(profile, data={'state': 'on'}))),
            ('wonder quest', dict(wonder_quest={'step': True})),
            ('buildable tables', dict(buildables={'tables': [
                {'id': 'powerswitch@0_0_0', 'state': 'partial',
                 'counts': {'p6_zm_buildable_pswitch_hand': 1}}], 'carried': []})),
            ('carried pieces', dict(buildables={'tables': [], 'carried': [
                {'slot': 'default', 'buildable': 'slipgun',
                 'model': 'p6_zm_buildable_slipgun_1'}]})),
            ('deployed items', dict(deployed={'items': [
                {'equipment': 'equip_springpad_zm', 'owner': '2', 'zone': '',
                 'origin': [0, 0, 0], 'angles': [0, 0, 0], 'parent': 'world'}]})),
        ]
        for name, change in cases:
            with self.subTest(name):
                out = self.highrise_foundation(**change)
                self.assertEqual(out['steps'][0], ['map_start', 0], out)
                self.assertIn('die-rise: map progression is not restorable in this version',
                              out['error'])
                self.assertEqual(out['initial'], out['after'])
                self.assertEqual(out['calls'], [])
                self.assertFalse(out['exits'])

    def test_highrise_foundation_refuses_unknown_weapon_without_mutation(self):
        saved = restore_state()['weapons']
        saved[0]['id'] = 'not_registered_zm'
        out = self.highrise_foundation(weapons=saved)
        self.assertIn('die-rise: unsupported player weapon', out['error'])
        self.assertEqual(out['initial'], out['after'])
        self.assertEqual(out['calls'], [])

    def test_highrise_farmgirl_world_saves_at_the_boundary(self):
        # (i) Before this fix a farmgirl match could never save: capture wrote
        # specialty_gpsjammer (a character grant, _zm_utility.gsc:4679-4686) and
        # validate refused it as an unsupported player perk. The perk belongs to
        # the live character, so the boundary must save and the payload must not
        # carry it.
        out = self.highrise_transaction(
            self.highrise_saved(perks=['specialty_fastmantle']),
            self.highrise_farmgirl_world())
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertEqual(out['steps'][1], ['boundary', 1], out)
        written = out['steps'][2][1]
        self.assertNotIn('specialty_gpsjammer', written['perks'], out)
        self.assertIn('specialty_fastmantle', written['perks'], out)
        self.assertIn('specialty_gpsjammer', out['live_perks'], out)
        self.assertFalse(out['exits'])

    def test_highrise_male_save_resumes_on_a_farmgirl_draw(self):
        # (ii) The saved perks have no gpsjammer; the live female draw has it.
        # The count used to differ by one and the resume rolled back. It must
        # succeed, keep the live character perk, and grant it to nobody.
        male_save = self.highrise_saved()
        self.assertNotIn('specialty_gpsjammer', male_save['perks'])
        out = self.highrise_transaction(male_save, self.highrise_farmgirl_world())
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertIn('specialty_gpsjammer', out['live_perks'], out)
        self.assertNotIn(['give_perk', 'specialty_gpsjammer'], out['calls'])
        self.assertNotIn(['player_notify', 'specialty_gpsjammer_stop'], out['calls'])
        # A male draw on the same save never receives it either.
        male = self.highrise_transaction(male_save, self.highrise_world())
        self.assertEqual(male['steps'][0], ['map_start', 1], male)
        self.assertNotIn('specialty_gpsjammer', male['live_perks'], male)
        self.assertNotIn(['give_perk', 'specialty_gpsjammer'], male['calls'])
        self.assertFalse(out['exits'])
        self.assertFalse(male['exits'])

    def test_highrise_farmgirl_save_resumes_on_a_male_draw(self):
        # (iii) A real farmgirl save (captured at the boundary, therefore
        # without the character perk) resumes on a male draw: nothing fails and
        # the perk is not invented.
        captured = self.highrise_transaction(
            self.highrise_saved(perks=['specialty_fastmantle']),
            self.highrise_farmgirl_world())
        self.assertEqual(captured['steps'][1], ['boundary', 1], captured)
        saved = captured['steps'][2][1]
        self.assertNotIn('specialty_gpsjammer', saved['perks'], captured)
        out = self.highrise_transaction(saved, self.highrise_world())
        self.assertEqual(out['steps'][0], ['map_start', 1], out)
        self.assertNotIn('specialty_gpsjammer', out['live_perks'], out)
        self.assertNotIn(['give_perk', 'specialty_gpsjammer'], out['calls'])
        self.assertFalse(out['exits'])

    def test_unregistered_dlc_map_resumes_core_only_with_named_omissions(self):
        # zm_tomb left this list with its registry row (tomb / zm_tomb /
        # zclassic / *, task t_6c62d048): a transit.switch save there is now
        # refused by R11 (tools/lib/tomb_tests.py, TombRefusalTests). zm_prison
        # stays: its one registry row (prison / zm_prison / zclassic / prison,
        # mod/_savequit_registry.gsc) carries the location "prison", so a
        # zm_prison launch in location transit is still unregistered. This
        # case pins that location: a "*" row would register it.
        for asset in ('zm_highrise', 'zm_buried', 'zm_prison'):
            with self.subTest(asset=asset):
                launch = {'asset': asset, 'mode': 'zclassic', 'location': 'transit'}
                saved = restore_state(map=asset, launch=launch)
                value = restore_world(); value['map'] = asset
                value['primary_ids'] = ['ak74u_zm', 'm1911_zm']
                value['level']['zombie_equipment_list'] = {'riotshield_zm': 1}
                out = self.run_gsc(op='transaction', world=value, state=saved,
                    keys={'sq_ready': '1', 'sq_intent': 'resume', 'mapname': asset})
                self.assertEqual(out['steps'][0], ['map_start', 1], out)
                self.assertTrue(out['core_only'])
                self.assertIn('map-extension-absent:' + asset, out['report']['unsupported'])
                self.assertIn('power-unrecognized:transit.switch', out['report']['unsupported'])
                self.assertEqual([c for c in out['calls'] if 'power' in c[0]], [])
                self.assertFalse(out['exits'])

    def test_missing_launch_rejected(self):
        value = restore_state()
        del value['launch']
        self.assertIsNone(self.run_gsc(op='codec', state=value)['result'])


class GSCCharacterPerkTests(GSCRunner):
    """(iv) The character-perk split is generic, not a Die Rise rule.

    These tests run the shared player tail with NO map extension: plan, apply,
    then the same readback an adapter calls. A simple custom map with a female
    model must survive a different character draw on both sides.
    """

    launch = {'ui_gametype': 'zstandard', 'ui_zm_mapstartlocation': 'custom'}

    def map_world(self, perks):
        # An unknown map (no adapter at all) with only the generic shape: no
        # buildables, no power switch, no doors. The launch identity is unknown
        # on purpose; this tail is what a generic adapter will call.
        value = restore_world()
        value['map'] = 'zm_custom_test'
        value['player']['perks'] = perks
        value['player']['perks_without_think'] = ['specialty_gpsjammer']
        return value

    def female_world(self):
        # A female draw: set_player_is_female(1) setperks specialty_gpsjammer
        # (the perk a male draw never receives).
        return self.map_world(['specialty_armorvest', 'specialty_gpsjammer'])

    def male_world(self):
        return self.map_world(['specialty_armorvest'])

    def capture(self, world_value):
        out = self.run_gsc(op='capture', world=world_value,
                           launch_dvars=dict(self.launch))
        self.assertEqual(out['error'], '', out)
        return out['result']

    def verify(self, saved, world_value):
        out = self.run_gsc(op='generic_verify', world=world_value, state=saved)
        self.assertEqual(out['result']['planned'], 1, out)
        return out

    def test_generic_capture_never_carries_a_character_perk(self):
        saved = self.capture(self.female_world())
        self.assertNotIn('specialty_gpsjammer', saved['perks'], saved)
        self.assertIn('specialty_armorvest', saved['perks'], saved)

    def test_generic_male_save_passes_readback_on_a_female_draw(self):
        # Before the fix: the live draw has one perk more than the save, so
        # verify_player failed on "perk count" and every feminine-map resume
        # from a male-draw save rolled back.
        saved = self.capture(self.male_world())
        self.assertNotIn('specialty_gpsjammer', saved['perks'], saved)
        out = self.verify(saved, self.female_world())
        self.assertEqual(out['result']['verified'], 1, out)
        self.assertIn('specialty_gpsjammer', out['result']['live_perks'], out)
        self.assertNotIn(['player_notify', 'specialty_gpsjammer_stop'], out['calls'])

    def test_generic_female_save_passes_readback_on_a_male_draw(self):
        saved = self.capture(self.female_world())
        out = self.verify(saved, self.male_world())
        self.assertEqual(out['result']['verified'], 1, out)
        self.assertNotIn('specialty_gpsjammer', out['result']['live_perks'], out)
        self.assertNotIn(['give_perk', 'specialty_gpsjammer'], out['calls'])
