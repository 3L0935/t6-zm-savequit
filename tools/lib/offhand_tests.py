"""Schema v7 offhand row: codec, v6 migration, capture, plan, restore, readback.

Design and evidence: research/offhand-capture.md. Every GSC assertion runs the
real mod sources through the offline oracle (gsc_offline.js); the stock
helpers the restore calls are mocked from their read bodies.
"""
import copy
import hashlib

from savequit_contract import (LEGACY_CHUNK_SIZE, MAX_CHUNKS, layout1_chunk, V6_ROWS, V6_SCHEMA, deserialize,
                               dump, serialize)
from gsc_testkit import EMPTY_OFFHAND, GSCRunner, restore_world, state, tokens

# Fingerprint of the v6 registry as it shipped (main before the v7 bump). A v7
# change that touches any v6 row would orphan every existing v6 save.
FROZEN_V6_SCHEMA = 'a8c84803dfcb7abc21aeb00ebf95465dd8e70d9576e33afe19c856332a2140c4'

SLOT_STICKY = {'id': 'sticky_grenade_zm', 'held': True, 'clip': 3, 'reserve': 0}
SLOT_MONKEY = {'id': 'cymbal_monkey_zm', 'held': True, 'clip': 1, 'reserve': 0}
SLOT_CLAYMORE = {'id': 'claymore_zm', 'held': True, 'clip': 2, 'reserve': 0}
FULL = {'lethal': SLOT_STICKY, 'tactical': SLOT_MONKEY, 'mine': SLOT_CLAYMORE}

# Stock registrations of a BO2 map (zm_transit.gsc:1836-1838, zm_nuked.gsc:833-835):
# frag + semtex lethal, monkey + EMP tactical, claymore mine.
REGISTRIES = {
    'zombie_lethal_grenade_list': {'frag_grenade_zm': 'frag_grenade_zm',
                                   'sticky_grenade_zm': 'sticky_grenade_zm'},
    'zombie_tactical_grenade_list': {'cymbal_monkey_zm': 'cymbal_monkey_zm',
                                     'emp_grenade_zm': 'emp_grenade_zm'},
    'zombie_placeable_mine_list': {'claymore_zm': 'claymore_zm'},
}


def v6_keys(value):
    """Committed store keys holding a real revision-6 payload (frozen registry)."""
    value = dict(value)
    value.pop('offhand', None)
    payload = dump({'version': 6, 'schema': V6_SCHEMA,
                    'fields': [[r[0], value[r[0]]] for r in V6_ROWS]}).encode()
    # Written by a pre-layout-2 build: layout-1 chunks, no "layout" key.
    chunks = [payload[i:i + LEGACY_CHUNK_SIZE] for i in range(0, len(payload), LEGACY_CHUNK_SIZE)]
    from savequit_contract import launch_key
    key = launch_key(value['launch'])
    keys = {
        'sq_slot00_id': key,
        'sq_slot00_meta': dump({'0': {'map': value['map'], 'key': key, 'round': value['round'],
                                      'timestamp': value['timestamp'],
                                      'character': value['character'], 'generation': 1}}),
        'sq_slot00_gen': dump({'state': 'committed', 'version': 6, 'schema': V6_SCHEMA,
                               'generation': 1, 'bank': 0, 'count': len(chunks),
                               'digest': hashlib.sha256(payload).hexdigest()}),
    }
    for i in range(MAX_CHUNKS):
        keys[f'sq_slot00_c{i}'] = layout1_chunk(1, chunks[i]) if i < len(chunks) else ''
    return keys, key


def live_world(**player):
    """A boundary-time player on a map with the stock registries."""
    value = restore_world()
    value['map'] = 'zm_custom_test'
    value['level'].update(copy.deepcopy(REGISTRIES))
    value['level']['round_number'] = 10
    value['player'].update(player)
    return value


def spawn_world(**changes):
    """A fresh map after a resume, before the hold: the spawn left the initial
    lethal held with 0 (_zm.gsc:1306-1312)."""
    value = restore_world()
    value['map'] = 'zm_custom_test'
    value['level'].update(copy.deepcopy(REGISTRIES))
    value['player'].update(current_lethal_grenade='frag_grenade_zm',
                           held=['frag_grenade_zm'], ammo={'frag_grenade_zm': [0, 0]})
    value['primary_ids'] = ['ak74u_zm']
    value.update(changes)
    return value


def saved(offhand):
    return state(map='zm_custom_test', offhand=offhand,
                 launch={'asset': 'zm_custom_test', 'mode': 'zstandard', 'location': 'custom'},
                 perks=[], equipment=[], doors=[], debris=[], power={}, craftables={},
                 weapons=[{'id': 'ak74u_zm', 'clip': 17, 'reserve': 123, 'upgrade': 0}, None, None],
                 melee='', origin=[0, 0, 0], angles=[0, 0, 0], spawn_speed=1, spawn_delay=2,
                 round=10)


class OffhandCodecTests(GSCRunner):
    def test_v6_fingerprint_is_frozen_in_both_implementations(self):
        self.assertEqual(V6_SCHEMA, FROZEN_V6_SCHEMA)
        self.assertEqual(self.run_gsc(op='fingerprint', revision=6)['result'], FROZEN_V6_SCHEMA)
        self.assertNotEqual(self.run_gsc(op='fingerprint', revision=7)['result'], FROZEN_V6_SCHEMA)

    def test_v6_payload_decodes_with_unknown_offhand(self):
        value = state(offhand=FULL)
        value.pop('offhand')
        payload = dump({'version': 6, 'schema': V6_SCHEMA,
                        'fields': [[r[0], value[r[0]]] for r in V6_ROWS]})
        expected = dict(value, offhand=None)
        self.assertEqual(deserialize(payload), expected)
        self.assertEqual(self.run_gsc(op='deserialize', payload=payload)['result'], expected)

    def test_v7_payload_roundtrips(self):
        for offhand in (None, EMPTY_OFFHAND, FULL,
                        dict(EMPTY_OFFHAND, tactical={'id': 'emp_grenade_zm', 'held': False, 'clip': 0, 'reserve': 0}),
                        dict(FULL, lethal={'id': 'frag_grenade_zm', 'held': True, 'clip': 0, 'reserve': 0})):
            with self.subTest(offhand=offhand):
                value = state(offhand=offhand)
                payload = serialize(value).decode()
                self.assertEqual(deserialize(payload), value)
                self.assertEqual(self.run_gsc(op='codec', state=value)['result'], payload)
                self.assertEqual(self.run_gsc(op='deserialize', payload=payload)['result'], value)

    def test_invalid_shapes_are_refused_by_both_codecs(self):
        bad = [
            {}, [], 'x', {'lethal': None, 'tactical': None},
            dict(EMPTY_OFFHAND, extra=None),
            dict(EMPTY_OFFHAND, lethal={'id': '', 'held': True, 'clip': 0, 'reserve': 0}),
            dict(EMPTY_OFFHAND, lethal=dict(SLOT_STICKY, clip=-1)),
            dict(EMPTY_OFFHAND, lethal=dict(SLOT_STICKY, clip=1.5)),
            dict(EMPTY_OFFHAND, lethal=dict(SLOT_STICKY, reserve=True)),
            dict(EMPTY_OFFHAND, lethal=dict(SLOT_STICKY, held=1)),
            dict(EMPTY_OFFHAND, lethal=dict(SLOT_STICKY, held=False)),
            dict(EMPTY_OFFHAND, lethal={'id': 'frag_grenade_zm', 'held': False, 'clip': 0, 'reserve': 1}),
            dict(EMPTY_OFFHAND, lethal={'id': 'x', 'held': True, 'clip': 0}),
            dict(EMPTY_OFFHAND, lethal=dict(SLOT_STICKY, extra=0)),
            dict(EMPTY_OFFHAND, lethal=SLOT_STICKY, tactical=dict(SLOT_MONKEY, id='sticky_grenade_zm')),
            dict(EMPTY_OFFHAND, lethal=SLOT_CLAYMORE, mine=SLOT_CLAYMORE),
        ]
        for offhand in bad:
            with self.subTest(offhand=offhand):
                with self.assertRaises(ValueError):
                    serialize(state(offhand=offhand))
                self.assertIsNone(self.run_gsc(op='codec', state=state(offhand=offhand))['result'])

    def test_a_v6_save_is_replayable_and_reindexed(self):
        value = saved(None)
        keys, key = v6_keys(value)
        result = self.sequence([{'op': 'read_restore', 'map': key}, {'op': 'rebuild'},
                                {'op': 'index'}], tokens(keys))
        self.assertEqual(result['result'][0]['error'], '', result)
        self.assertEqual(result['result'][0]['value'], dict(value, offhand=None))
        self.assertEqual(result['result'][1]['value'], 1, result)


class OffhandCaptureTests(GSCRunner):
    def capture(self, value):
        out = self.run_gsc(op='capture', world=value)
        self.assertEqual(out['error'], '', out)
        return out

    def test_three_classes_present(self):
        value = live_world(current_lethal_grenade='sticky_grenade_zm',
                           current_tactical_grenade='cymbal_monkey_zm',
                           current_placeable_mine='claymore_zm',
                           held=['sticky_grenade_zm', 'cymbal_monkey_zm', 'claymore_zm'],
                           ammo={'sticky_grenade_zm': [3, 0], 'cymbal_monkey_zm': [1, 0],
                                 'claymore_zm': [2, 0]})
        out = self.capture(value)
        self.assertEqual(out['result']['offhand'], FULL)
        self.assertEqual(out['skipped'], 0)

    def test_identity_without_weapon_is_saved_not_held_and_zero_count_is_kept(self):
        value = live_world(current_lethal_grenade='frag_grenade_zm',
                           current_tactical_grenade='cymbal_monkey_zm',
                           held=['cymbal_monkey_zm'], ammo={'cymbal_monkey_zm': [0, 0],
                                                            'frag_grenade_zm': [5, 5]})
        offhand = self.capture(value)['result']['offhand']
        self.assertEqual(offhand['lethal'], {'id': 'frag_grenade_zm', 'held': False, 'clip': 0, 'reserve': 0})
        # A 0-count monkey is still possessed: the box will not offer it.
        self.assertEqual(offhand['tactical'], {'id': 'cymbal_monkey_zm', 'held': True, 'clip': 0, 'reserve': 0})
        self.assertIsNone(offhand['mine'])

    def test_undefined_or_empty_identity_is_null(self):
        for fields in ({}, {'current_lethal_grenade': '', 'current_tactical_grenade': ''}):
            with self.subTest(fields=fields):
                self.assertEqual(self.capture(live_world(**fields))['result']['offhand'], EMPTY_OFFHAND)

    def test_unrepresentable_identity_is_a_counted_skip(self):
        value = live_world(current_lethal_grenade='x' * 129, held=['x' * 129],
                           current_placeable_mine='claymore_zm')
        out = self.capture(value)
        self.assertIsNone(out['result']['offhand']['lethal'])
        self.assertEqual(out['result']['offhand']['mine']['id'], 'claymore_zm')
        # The unrepresentable identity, then the same weapon as an unclaimed held record.
        self.assertEqual(out['skipped'], 2)

    def test_same_identity_in_two_classes_skips_the_second(self):
        value = live_world(current_lethal_grenade='frag_grenade_zm',
                           current_tactical_grenade='frag_grenade_zm',
                           held=['frag_grenade_zm'], ammo={'frag_grenade_zm': [2, 0]})
        out = self.capture(value)
        self.assertEqual(out['result']['offhand']['lethal']['id'], 'frag_grenade_zm')
        self.assertIsNone(out['result']['offhand']['tactical'])
        self.assertEqual(out['skipped'], 1)

    def test_unclaimed_held_weapon_is_never_captured_but_counted(self):
        # death_throe_zm is granted inside the death animation and registered in
        # no offhand list (HR/zm_highrise.gsc:700,759-760).
        value = live_world(current_lethal_grenade='frag_grenade_zm',
                           held=['frag_grenade_zm', 'death_throe_zm'],
                           ammo={'frag_grenade_zm': [2, 0]}, primaries=[])
        out = self.capture(value)
        self.assertNotIn('death_throe_zm', str(out['result']))
        self.assertEqual(out['skipped'], 1)

    def test_claimed_records_are_not_counted(self):
        value = live_world(current_lethal_grenade='frag_grenade_zm', current_melee_weapon='knife_zm',
                           primaries=['ak74u_zm'], held=['frag_grenade_zm', 'knife_zm', 'riotshield_zm'],
                           ammo={'frag_grenade_zm': [2, 0], 'ak74u_zm': [1, 1]})
        value['level']['zombie_equipment_list'] = {'riotshield_zm': 'riotshield_zm'}
        value['level']['zombie_melee_weapon_list'] = {'knife_zm': 'knife_zm'}
        out = self.capture(value)
        self.assertEqual(out['result']['equipment'], ['riotshield_zm'])
        self.assertEqual(out['skipped'], 0)

    def test_capture_is_read_only(self):
        out = self.capture(live_world(current_lethal_grenade='sticky_grenade_zm',
                                      held=['sticky_grenade_zm'], ammo={'sticky_grenade_zm': [3, 0]}))
        self.assertEqual(out['calls'], [])


class OffhandRestoreTests(GSCRunner):
    def restore(self, offhand, value=None, **request):
        return self.run_gsc(op='generic_verify', world=value or spawn_world(),
                            state=saved(offhand), **request)

    def gives(self, out, name):
        return sum(1 for c in out['calls'] if c[:2] == ['giveweapon', name])

    def test_known_routes_restore_identity_and_ammo(self):
        value = spawn_world(give_ammo={'sticky_grenade_zm': [4, 0], 'cymbal_monkey_zm': [3, 0],
                                       'claymore_zm': [0, 0]})
        out = self.restore(FULL, value)
        result = out['result']
        self.assertEqual(result['verified'], 1, out)
        self.assertNotIn('offhand', result['unsupported'])
        self.assertIn('offhand', result['restored_entries'])
        self.assertEqual(result['offhand']['lethal'], 'sticky_grenade_zm')
        self.assertEqual(result['offhand']['tactical'], 'cymbal_monkey_zm')
        self.assertEqual(result['offhand']['mine'], 'claymore_zm')
        for slot in FULL.values():
            self.assertEqual(result['offhand']['ammo'][slot['id']], [slot['clip'], slot['reserve']])
        # The spawn's frag was taken by takeallweapons and never given back.
        self.assertNotIn('frag_grenade_zm', result['offhand']['held'])
        self.assertEqual(self.gives(out, 'sticky_grenade_zm'), 1)

    def test_monkey_and_claymore_go_through_their_stock_give(self):
        out = self.restore(FULL)
        calls = out['calls']
        self.assertEqual(calls.count(['stock_give_cymbal_monkey']), 1)
        self.assertEqual(calls.count(['stock_claymore_setup']), 1)
        self.assertEqual(self.gives(out, 'cymbal_monkey_zm'), 1)
        self.assertEqual(self.gives(out, 'claymore_zm'), 1)
        # The monkey give writes its own field: one tactical notify, not two.
        self.assertEqual(sum(1 for c in calls if c[:2] == ['player_notify', 'new_tactical_grenade']), 1)
        # The saved ammunition is written after claymore_setup's two claymores.
        setup = calls.index(['stock_claymore_setup'])
        self.assertLess(setup, calls.index(['setweaponammoclip', 'claymore_zm', 2]))
        self.assertLess(calls.index(['setweaponammostock', 'claymore_zm', 2]),
                        calls.index(['setweaponammostock', 'claymore_zm', 0]))
        self.assertEqual(out['result']['offhand']['ammo']['claymore_zm'], [2, 0])

    def test_offhand_follows_weapons_and_equipment(self):
        out = self.restore(FULL)
        calls = out['calls']
        take = calls.index(['takeallweapons'])
        primary = calls.index(['giveweapon', 'ak74u_zm'])
        self.assertLess(take, primary)
        self.assertLess(primary, calls.index(['giveweapon', 'sticky_grenade_zm']))

    def test_emp_raw_grant_writes_the_field_with_its_notify(self):
        emp = {'id': 'emp_grenade_zm', 'held': True, 'clip': 2, 'reserve': 0}
        out = self.restore(dict(EMPTY_OFFHAND, lethal=SLOT_STICKY, tactical=emp))
        self.assertEqual(out['result']['verified'], 1, out)
        self.assertIn(['player_notify', 'new_tactical_grenade', 'emp_grenade_zm'], out['calls'])
        self.assertEqual(self.gives(out, 'emp_grenade_zm'), 1)
        self.assertEqual(out['result']['offhand']['ammo']['emp_grenade_zm'], [2, 0])

    def test_identity_not_held_writes_the_field_only(self):
        lethal = {'id': 'sticky_grenade_zm', 'held': False, 'clip': 0, 'reserve': 0}
        out = self.restore(dict(EMPTY_OFFHAND, lethal=lethal))
        self.assertEqual(out['result']['verified'], 1, out)
        self.assertEqual(self.gives(out, 'sticky_grenade_zm'), 0)
        self.assertEqual(out['result']['offhand']['lethal'], 'sticky_grenade_zm')

    def test_null_slots_clear_the_spawn_identity(self):
        out = self.restore(EMPTY_OFFHAND)
        self.assertEqual(out['result']['verified'], 1, out)
        self.assertIsNone(out['result']['offhand']['lethal'])
        self.assertFalse([key for key in out['result']['unsupported'] if key.startswith('offhand')])

    def test_map_owned_or_unregistered_identity_is_a_named_omission(self):
        value = spawn_world()
        value['level']['zombie_tactical_grenade_list'].update(
            time_bomb_zm='time_bomb_zm', beacon_zm='beacon_zm', bouncing_tomahawk_zm='bouncing_tomahawk_zm')
        value['level']['zombie_placeable_mine_list']['mine_bouncing_betty'] = 'mine_bouncing_betty'
        for group, ident in (('tactical', 'time_bomb_zm'), ('tactical', 'beacon_zm'),
                             ('tactical', 'bouncing_tomahawk_zm'), ('mine', 'mine_bouncing_betty'),
                             ('lethal', 'not_registered_zm'), ('tactical', 'zombie_black_hole_bomb')):
            with self.subTest(ident=ident):
                slot = {'id': ident, 'held': True, 'clip': 1, 'reserve': 0}
                out = self.restore(dict(EMPTY_OFFHAND, **{group: slot}), copy.deepcopy(value))
                self.assertEqual(out['result']['verified'], 1, out)
                self.assertIn(f'offhand:{group}:{ident}', out['result']['unsupported'])
                self.assertEqual(self.gives(out, ident), 0)

    def test_map_without_registry_names_every_recorded_slot(self):
        value = spawn_world()
        for name in REGISTRIES:
            del value['level'][name]
        out = self.restore(FULL, value)
        self.assertEqual(out['result']['verified'], 1, out)
        for group, slot in FULL.items():
            self.assertIn(f'offhand:{group}:{slot["id"]}', out['result']['unsupported'])
        self.assertFalse([c for c in out['calls'] if c[0].startswith('stock_')])
        for slot in FULL.values():
            self.assertEqual(self.gives(out, slot['id']), 0)

    def test_moon_bomb_goes_through_the_map_give_hook(self):
        value = spawn_world(offhand_override=True)
        value['level']['zombie_tactical_grenade_list']['zombie_black_hole_bomb'] = 'zombie_black_hole_bomb'
        bomb = {'id': 'zombie_black_hole_bomb', 'held': True, 'clip': 1, 'reserve': 0}
        out = self.restore(dict(EMPTY_OFFHAND, tactical=bomb), value)
        self.assertEqual(out['result']['verified'], 1, out)
        self.assertEqual(out['calls'].count(['map_offhand_override', 'zombie_black_hole_bomb']), 1)
        self.assertEqual(out['result']['offhand']['ammo']['zombie_black_hole_bomb'], [1, 0])

    def test_pre_v7_save_names_the_omission_and_leaves_the_offhand_alone(self):
        out = self.restore(None)
        result = out['result']
        self.assertEqual(result['verified'], 1, out)
        self.assertIn('offhand', result['unsupported'])
        self.assertNotIn('offhand', result['restored_entries'])
        # The spawn identity is not rewritten and no offhand is granted; the
        # stock award gives the frag back at round start (Q7 current behaviour).
        self.assertEqual(result['offhand']['lethal'], 'frag_grenade_zm')
        self.assertFalse([c for c in out['calls'] if c[0].startswith('stock_') or c[:2] == ['player_notify', 'new_tactical_grenade']])
        for name in ('frag_grenade_zm', 'sticky_grenade_zm', 'cymbal_monkey_zm', 'claymore_zm'):
            self.assertEqual(self.gives(out, name), 0)

    def test_v6_save_from_the_store_resumes_with_the_named_omission(self):
        keys, key = v6_keys(saved(None))
        read = self.sequence([{'op': 'read_restore', 'map': key}], tokens(keys))
        decoded = read['result'][0]['value']
        self.assertIsNotNone(decoded, read)
        out = self.run_gsc(op='generic_verify', world=spawn_world(), state=decoded)
        self.assertEqual(out['result']['verified'], 1, out)
        self.assertIn('offhand', out['result']['unsupported'])

    def test_warning_names_the_offhand_omissions(self):
        value = spawn_world()
        value['level']['zombie_tactical_grenade_list']['time_bomb_zm'] = 'time_bomb_zm'
        slot = {'id': 'time_bomb_zm', 'held': True, 'clip': 1, 'reserve': 0}
        out = self.restore(dict(EMPTY_OFFHAND, tactical=slot), value)
        self.assertIn('offhand:tactical:time_bomb_zm: offhand item not restorable on this map',
                      out['result']['warning'])
        legacy = self.restore(None)
        self.assertIn('offhand: offhand not recorded in this save', legacy['result']['warning'])


class OffhandReadbackTests(GSCRunner):
    def restore(self, offhand, value=None, **request):
        return self.run_gsc(op='generic_verify', world=value or spawn_world(),
                            state=saved(offhand), **request)

    def test_refused_ammo_write_fails_the_readback(self):
        out = self.restore(FULL, spawn_world(offhand_clip_cap={'sticky_grenade_zm': 2}))
        self.assertEqual(out['result']['verified'], 0)
        self.assertIn('offhand lethal ammo', out['error'])

    def test_extra_lethal_left_by_the_map_fails_the_readback(self):
        out = self.restore(FULL, spawn_world(regrant_after_take=['frag_grenade_zm']))
        self.assertEqual(out['result']['verified'], 0)
        self.assertIn('offhand extra lethal frag_grenade_zm', out['error'])

    def test_identity_field_not_written_fails_the_readback(self):
        out = self.restore(FULL, mutant_no_offhand_fields=True)
        self.assertEqual(out['result']['verified'], 0)
        self.assertIn('offhand', out['error'])

    def test_map_regrant_of_the_saved_identity_is_not_given_twice(self):
        frag = {'id': 'frag_grenade_zm', 'held': True, 'clip': 3, 'reserve': 0}
        out = self.restore(dict(EMPTY_OFFHAND, lethal=frag),
                           spawn_world(regrant_after_take=['frag_grenade_zm']))
        self.assertEqual(out['result']['verified'], 1, out)
        self.assertEqual(sum(1 for c in out['calls'] if c[:2] == ['giveweapon', 'frag_grenade_zm']), 0)
        self.assertEqual(out['result']['offhand']['ammo']['frag_grenade_zm'], [3, 0])

    def test_map_regrant_of_the_saved_monkey_still_writes_the_identity(self):
        # The map handed the monkey back after the take: no second grant, but
        # the tactical identity (field + notify) must still be written, whether
        # the spawn left it undefined or stale.
        for stale in (None, 'emp_grenade_zm'):
            with self.subTest(stale=stale):
                value = spawn_world(regrant_after_take=['cymbal_monkey_zm'])
                if stale:
                    value['player']['current_tactical_grenade'] = stale
                out = self.restore(dict(EMPTY_OFFHAND, tactical=SLOT_MONKEY), value)
                calls = out['calls']
                self.assertEqual(out['result']['verified'], 1, out)
                self.assertEqual(out['result']['offhand']['tactical'], 'cymbal_monkey_zm')
                self.assertEqual(out['result']['offhand']['ammo']['cymbal_monkey_zm'],
                                 [SLOT_MONKEY['clip'], SLOT_MONKEY['reserve']])
                self.assertNotIn(['stock_give_cymbal_monkey'], calls)
                self.assertEqual(sum(1 for c in calls if c[:2] == ['giveweapon', 'cymbal_monkey_zm']), 0)
                self.assertEqual(calls.count(['player_notify', 'new_tactical_grenade', 'cymbal_monkey_zm']), 1)

    def test_full_offhand_with_regranted_monkey_reads_back(self):
        out = self.restore(FULL, spawn_world(regrant_after_take=['cymbal_monkey_zm']))
        self.assertEqual(out['result']['verified'], 1, out)
        self.assertEqual(out['result']['offhand']['tactical'], 'cymbal_monkey_zm')
        self.assertEqual(sum(1 for c in out['calls'] if c[:2] == ['giveweapon', 'cymbal_monkey_zm']), 0)

    def test_omitted_slot_is_excluded_on_both_sides(self):
        value = spawn_world()
        value['level']['zombie_tactical_grenade_list']['time_bomb_zm'] = 'time_bomb_zm'
        slot = {'id': 'time_bomb_zm', 'held': True, 'clip': 1, 'reserve': 0}
        out = self.restore(dict(FULL, tactical=slot), value)
        self.assertEqual(out['result']['verified'], 1, out)
        self.assertIsNone(out['result']['offhand']['tactical'])

    def test_capture_then_restore_reads_back_the_same_offhand(self):
        live = live_world(current_lethal_grenade='sticky_grenade_zm',
                          current_tactical_grenade='emp_grenade_zm',
                          current_placeable_mine='claymore_zm',
                          held=['sticky_grenade_zm', 'emp_grenade_zm', 'claymore_zm'],
                          ammo={'sticky_grenade_zm': [4, 0], 'emp_grenade_zm': [0, 0],
                                'claymore_zm': [1, 1]})
        captured = self.run_gsc(op='capture', world=live)['result']
        out = self.run_gsc(op='generic_verify', world=spawn_world(), state=captured)
        self.assertEqual(out['result']['verified'], 1, out)
        recaptured = self.run_gsc(op='capture', world=dict(
            live_world(), player=dict(live_world()['player'], held=out['result']['offhand']['held'],
                                      ammo=out['result']['offhand']['ammo'],
                                      current_lethal_grenade=out['result']['offhand']['lethal'],
                                      current_tactical_grenade=out['result']['offhand']['tactical'],
                                      current_placeable_mine=out['result']['offhand']['mine'])))['result']
        self.assertEqual(recaptured['offhand'], captured['offhand'])


class OffhandDoubleGrantTests(GSCRunner):
    """Q7: restore the exact value, then let the stock award run once."""

    def lethals(self, view):
        return [name for name in view['held'] if name in REGISTRIES['zombie_lethal_grenade_list']]

    def test_award_after_restore_keeps_exactly_one_lethal(self):
        out = self.run_gsc(op='generic_verify', world=spawn_world(), state=saved(FULL), award=4)
        self.assertEqual(out['result']['verified'], 1, out)
        award = out['result']['award']
        self.assertEqual(self.lethals(award), ['sticky_grenade_zm'])
        # Clip 3 of 4 is above half: the stock award tops it up to 4.
        self.assertEqual(award['ammo']['sticky_grenade_zm'][0], 4)

    def test_mutant_without_the_identity_write_double_grants(self):
        out = self.run_gsc(op='generic_verify', world=spawn_world(), state=saved(FULL), award=4,
                           mutant_no_offhand_fields=True)
        self.assertEqual(sorted(self.lethals(out['result']['award'])),
                         ['frag_grenade_zm', 'sticky_grenade_zm'])

    def test_pre_v7_save_ends_with_the_initial_lethal_from_the_award(self):
        out = self.run_gsc(op='generic_verify', world=spawn_world(), state=saved(None), award=4)
        self.assertEqual(self.lethals(out['result']['award']), ['frag_grenade_zm'])
        self.assertEqual(out['result']['award']['ammo']['frag_grenade_zm'][0], 2)


class OffhandExtensionTests(GSCRunner):
    """The offhand rides the shared player tail: every extension replays it
    through the real gate, and the next boundary writes it back unchanged."""

    def with_registries(self, value):
        value['level'].update(copy.deepcopy(REGISTRIES))
        return value

    def test_transit_resume_restores_and_republishes_the_offhand(self):
        value = self.with_registries(restore_world())
        value['primary_ids'] = ['ak74u_zm', 'm1911_zm']
        value['level']['zombie_equipment_list'] = {'riotshield_zm': 1, 'equip_turbine_zm': 1}
        value['player'].update(primaries=['m1911_zm'], ammo={'m1911_zm': [5, 19], 'frag_grenade_zm': [0, 0]},
                               held=['knife_zm', 'm1911_zm', 'frag_grenade_zm'],
                               current_lethal_grenade='frag_grenade_zm',
                               current_melee_weapon='knife_zm')
        value['power_lab'] = True
        from gsc_testkit import restore_state
        desired = restore_state(spawn_delay=1.197, offhand=FULL)
        desired['weapons'][0]['upgrade'] = 0
        out = self.run_gsc(op='transaction', world=value, state=desired,
                           keys={'sq_ready': '1', 'sq_intent': 'resume', 'mapname': 'zm_transit'},
                           publish=True)
        self.assertEqual(out['steps'][0], ['map_start', 1], out['error'])
        self.assertIn('offhand', out['report']['restored'])
        self.assertEqual(out['steps'][2][1]['offhand'], FULL)

    def test_nuketown_resume_restores_and_republishes_the_offhand(self):
        import gsc_restore_tests
        import nuketown_world_tests as nk
        kit = gsc_restore_tests.GSCLaunchIdentityTests
        saved_state = kit.nuketown_state(self, offhand=FULL)
        value = self.with_registries(kit.nuketown_world(self))
        value['nuketown'] = nk.nuketown_machines()
        out = self.run_gsc(op='transaction', world=value, state=saved_state, publish=True,
                           keys=dict(nk.KEYS), launch_dvars=nk.LAUNCH, ticks=[])
        self.assertEqual(out['steps'][0], ['map_start', 1], out['error'])
        self.assertIn('offhand', out['report']['restored'])
        self.assertEqual(out['steps'][2][1]['offhand'], FULL)

    def test_nuketown_v6_style_save_resumes_with_the_named_omission(self):
        import gsc_restore_tests
        import nuketown_world_tests as nk
        kit = gsc_restore_tests.GSCLaunchIdentityTests
        saved_state = kit.nuketown_state(self, offhand=None)
        value = self.with_registries(kit.nuketown_world(self))
        value['nuketown'] = nk.nuketown_machines()
        out = self.run_gsc(op='transaction', world=value, state=saved_state, publish=False,
                           keys=dict(nk.KEYS), launch_dvars=nk.LAUNCH, ticks=[])
        self.assertEqual(out['steps'][0], ['map_start', 1], out['error'])
        self.assertIn('offhand', out['report']['unsupported'])
        self.assertIn('offhand not recorded in this save', out['warning'])
