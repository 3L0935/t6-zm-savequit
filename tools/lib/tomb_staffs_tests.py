"""Origins (zm_tomb) elemental staffs: capture, strict parse, replay, readback.

Map of the state and of every refusal: research/tomb-save-points.md (task
t_e05f45cf); stage design: research/tomb-staffs-s2.md §2, §6-§8, §11. These
tests run the real capture classifier (mod/_savequit_tomb_staffs.gsc), the
format (_savequit_tomb_format.gsc), the replay (_savequit_tomb_staffs_replay.gsc,
_savequit_tomb_staffs_charger.gsc) and the core restore through the offline
runner, on tools/lib/tomb_staffs_fixture.js: the stock staff threads and bodies
reduced to their observable effects, with every stock contract a replay could
break recorded as a violation. They are not device acceptance.

Contract checked by every round trip: the original run is driven through the
fixture's stock model, captured, replayed on a fresh map, and the replay must
(1) read back the exact saved staffs payload with the capture's own
classifier, (2) leave each element in the same stock state as the original
(pieces, gem, plinth, charger, owners, bookkeeping) and (3) break no stock
contract. A save never claims more than the replay rebuilds.
"""
import copy
import unittest

from tomb_tests import (DOOR, ELEMENTS, TombCase, captured, g_of, named, payload, saved_state,
                        tomb_world)

STAFFS = '_savequit_tomb_staffs.gsc'
REPLAY = '_savequit_tomb_staffs_replay.gsc'
CHARGER = '_savequit_tomb_staffs_charger.gsc'
FORMAT = '_savequit_tomb_format.gsc'
# The chamber door open with the gramophone at it: an unlocked staff needs it
# (the format's `unlocked` rule, the crypt puzzles sit behind the door).
DOOR_CFG = dict(records=list(DOOR), gramo='door')
# Element summary keys a replay must reproduce (the fixture's `current` weapon
# and the core's own grants are the core's business, not this lane's).
SAME = ('crafted', 'parts', 'gem', 'plinth', 'inserted', 'charged', 'charges', 'owner',
        'upgraded_owner', 'enabled', 'prev', 'revive_book', 'quest')


class TombStaffCase(TombCase):
    def live(self, spec, **cfg):
        """Drive the original run, capture it; returns the capture result."""
        staffs = dict(cfg.pop('staffs', {}))
        staffs['live'] = spec
        return self.capture(staffs=staffs, **cfg)

    def round_trip(self, spec, replay=None, **cfg):
        cap = self.live(spec, **cfg)
        self.assertEqual(cap['error'], '', cap)
        state = cap['state']
        saved = saved_state(power=state['power'], weapons=state['weapons'], melee=state['melee'])
        out = self.transaction(saved, publish=True, **(replay or {}))
        self.assertEqual(out['steps'][:1], [['map_start', 1]], out.get('failure_error') or out['trace'])
        readback = dict(out['steps'])['readback']['power']
        self.assertEqual(readback['data']['staffs'], state['power']['data']['staffs'])
        before = cap['tomb']['staffs']
        after = out['tomb']['staffs']
        for e in ELEMENTS:
            for key in SAME:
                self.assertEqual(after['elements'][e][key], before['elements'][e][key], (e, key))
        self.assertEqual(after['violations'], [], after['events'])
        self.assertEqual(before['violations'], [])
        # Staff weapons in hand: the same, with the same ammo.
        staff_held = lambda s: sorted(w for w in s['held'] if w.startswith('staff_'))
        self.assertEqual(staff_held(after), staff_held(before))
        for w in staff_held(before):
            self.assertEqual(after['ammo'].get(w), before['ammo'].get(w), w)
        return cap, out

    def e_row(self, cap, element):
        return cap['state']['power']['data']['staffs']['e'][ELEMENTS.index(element)]


class TombStaffRoundTripTests(TombStaffCase):
    """One round trip per stage and per element, and the partial builds."""

    def test_every_stage_of_every_element_round_trips(self):
        for e in ELEMENTS:
            for stage in range(1, 8):
                with self.subTest(element=e, stage=stage):
                    spec = {'stage': stage}
                    if stage == 3:
                        spec['charges'] = 7
                    cap, _ = self.round_trip({e: spec}, **(DOOR_CFG if stage >= 3 else {}))
                    row = self.e_row(cap, e)
                    self.assertEqual(row[0], stage)
                    self.assertEqual(row[2], 26)  # three parts taken (2*9+2*3+2)
                    self.assertEqual(row[3:5], [2, 1])
                    self.assertEqual(len(row), 12 if stage in (5, 6, 7) else 10)

    def test_each_part_alone_round_trips_through_its_own_thread(self):
        # fire lower (Panzer), fire middle (biplane), fire upper (church), the
        # water parts (dig), the others plain world pieces.
        for e in ELEMENTS:
            for slot in range(3):
                parts = [0, 0, 0]
                parts[slot] = 2
                with self.subTest(element=e, slot=slot):
                    cap, out = self.round_trip({e: {'parts': parts}})
                    self.assertEqual(self.e_row(cap, e)[2], 2 * 3 ** (2 - slot))

    def test_a_held_gem_round_trips(self):
        for e in ELEMENTS:
            with self.subTest(e):
                cap, out = self.round_trip({e: {'parts': [2, 0, 2], 'gem': 1}})
                self.assertEqual(self.e_row(cap, e)[3:5], [1, 1])

    def test_a_raised_plinth_alone_round_trips(self):
        cap, _ = self.round_trip({'air': {'tp': 1}})
        self.assertEqual(self.e_row(cap, 'air')[4], 1)

    def test_milestones_round_trip(self):
        for q in (1, 2, 3):
            with self.subTest(q=q):
                cap, out = self.round_trip({'lightning': {'stage': 1, 'q': q}}, **DOOR_CFG)
                self.assertEqual(self.e_row(cap, 'lightning')[1], q)

    def test_charges_are_restored_exactly(self):
        for charges in (0, 1, 19):
            with self.subTest(charges=charges):
                cap, _ = self.round_trip({'fire': {'stage': 3, 'charges': charges}}, **DOOR_CFG)
                self.assertEqual(self.e_row(cap, 'fire')[5], charges)

    def test_held_staff_ammo_and_bookkeeping_round_trip(self):
        cap, _ = self.round_trip({'air': {'stage': 2, 'held_ammo': {'staff_air_zm': [3, 17]}}})
        self.assertEqual(self.e_row(cap, 'air')[6:8], [3, 17])
        cap, _ = self.round_trip({'water': {'stage': 5, 'held_ammo': {'staff_water_upgraded_zm': [4, 33],
                                                                       'staff_revive_zm': [0, 2]}}}, **DOOR_CFG)
        self.assertEqual(self.e_row(cap, 'water')[8:12], [4, 33, 0, 2])
        book = {'base': {'prev_ammo_clip': 5, 'prev_ammo_stock': 41},
                'upgraded': {'prev_ammo_clip': 7, 'prev_ammo_stock': 61,
                             'revive_ammo_clip': 1, 'revive_ammo_stock': 1}}
        cap, _ = self.round_trip({'fire': {'stage': 7, 'book': book}}, **DOOR_CFG)
        self.assertEqual(self.e_row(cap, 'fire')[6:12], [5, 41, 7, 61, 1, 1])

    def test_water_dig_odds_round_trip(self):
        cap, _ = self.round_trip({}, staffs={'misses': [3, 1, 4]})
        self.assertEqual(cap['state']['power']['data']['staffs']['i'], [3, 1, 4])
        cap, _ = self.round_trip({'water': {'parts': [0, 0, 2]}}, staffs={'misses': [5, 2, None]})
        # lower taken (0), middle as saved, upper at the stock village start.
        self.assertEqual(cap['state']['power']['data']['staffs']['i'], [0, 2, 2])
        cap, _ = self.round_trip({'water': {'parts': [2, 0, 0]}}, staffs={'misses': [5, 2, 7]})
        self.assertEqual(cap['state']['power']['data']['staffs']['i'], [5, 2, 0])

    def test_four_staffs_at_once_with_generators(self):
        spec = {'fire': {'stage': 7}, 'air': {'stage': 4}, 'lightning': {'stage': 3, 'charges': 11},
                'water': {'stage': 5}}
        cap, out = self.round_trip(spec, held=['generator_church', 'generator_start_bunker'], **DOOR_CFG)
        self.assertEqual([r[0] for r in cap['state']['power']['data']['staffs']['e']], [7, 4, 3, 5])
        self.assertEqual(out['tomb']['held'], ['generator_start_bunker', 'generator_church'])

    def test_the_church_reward_is_world_state_while_the_church_is_held(self):
        # The generator replay refills the box (zone_captured_by_player).
        cap, out = self.round_trip({}, held=['generator_church'])
        self.assertEqual(self.e_row(cap, 'fire')[2], 0)
        self.assertEqual(cap['tomb']['staffs']['church_reward'], 1)
        self.assertEqual(out['tomb']['staffs']['church_reward'], 1)
        # Taken, the replay fires the one-shot thread first with the box
        # renamed: it finds no box, the later capture finds no thread.
        cap, out = self.round_trip({'fire': {'parts': [2, 0, 0]}}, held=['generator_church'])
        self.assertEqual(out['tomb']['staffs']['church_reward'], 0)
        self.assertEqual(out['tomb']['staffs']['church_box'], ['church_capture'])
        self.assertIn(['church_thread_no_box'], out['tomb']['staffs']['events'])

    def test_a_pristine_save_touches_no_staff(self):
        out = self.transaction(saved_state(power=captured()))
        self.assertEqual(out['steps'][:1], [['map_start', 1]])
        self.assertEqual(out['tomb']['staffs']['events'], [])

    def test_a_v2_save_without_staff_fields_still_replays(self):
        # The first v2 captures wrote all-zero e rows and i = [0, 0, 0].
        out = self.transaction(saved_state(power=payload(['generator_church'])))
        self.assertEqual(out['steps'][:1], [['map_start', 1]], out.get('failure_error'))


class TombStaffRefusalTests(TombStaffCase):
    """Each capture refusal of the staff lane, reachable and naming itself."""

    CASES = {
        'piece in flight': (dict(in_flight=1), 'tomb-staff-piece-in-flight:fire'),
        'crafting': (dict(crafting='air'), 'tomb-staff-crafting:air'),
        'charge tick': (dict(live={'lightning': {'stage': 3}}, charge_tick='lightning'),
                        'tomb-staff-charge-tick:lightning'),
        'transit': (dict(live={'water': {'stage': 1}}, transit='water'), 'tomb-staff-in-transit:water'),
        'alt mode': (dict(alt_mode='fire'), 'tomb-staff-alt-mode:fire'),
        'gem dropped': (dict(live={'air': {'tp': 1}}, gem_dropped='air'), 'tomb-staff-gem-dropped:air'),
        'revealed fire lower': (dict(revealed=['fire_lower']), 'tomb-staff-part-revealed:fire'),
        'revealed fire middle': (dict(revealed=['fire_middle']), 'tomb-staff-part-revealed:fire'),
        'revealed fire upper, church lost': (dict(revealed=['fire_upper']), 'tomb-staff-part-revealed:fire'),
        'revealed water': (dict(revealed=['water_middle_staff']), 'tomb-staff-part-revealed:water'),
    }

    def test_each_capture_refusal(self):
        for label, (staffs, refusal) in self.CASES.items():
            with self.subTest(label):
                staffs = copy.deepcopy(staffs)
                live = staffs.pop('live', {})
                out = self.live(live, staffs=staffs)
                self.check_refused(out, refusal)

    def test_two_staffs_in_hand_are_refused(self):
        out = self.live({'fire': {'stage': 1}, 'air': {'stage': 1}}, staffs={'held_twice': ['fire', 'air']})
        self.check_refused(out, 'tomb-staff-held-twice')

    def test_an_upgraded_staff_dropped_before_its_bookkeeping_tick(self):
        # Stage 7 reached inside one 0.5 s tick: no revive book yet.
        cap = self.live({'air': {'stage': 7, 'book': {'upgraded': {'revive_ammo_clip': None}}}}, **DOOR_CFG)
        self.check_refused(cap, 'tomb-staff-in-transit:air')

    def test_the_church_box_is_world_state_only_while_held(self):
        self.check_captured(self.capture(held=['generator_church']), ['generator_church'])


class TombStaffFormatTests(TombStaffCase):
    """The parser refuses every incoherent staff row by name."""

    def parse(self, e=None, g=None, i=None, r=None):
        return self.run_gsc(op='tomb_format', node=payload(g=g, e=e, i=i, r=r))['result']

    def row(self, stage=0, q=0, parts=0, gem=0, tp=0, charges=0, revive=False):
        out = [stage, q, parts, gem, tp, charges, 9, 90, 12, 120]
        return out + [1, 3] if revive else out

    def rows(self, **at):
        out = [self.row() for _ in ELEMENTS]
        for index, row in at.items():
            out[int(index[1:])] = row
        return out

    def test_valid_rows_parse(self):
        door = g_of(1, 2, DOOR, 0, (0, 0, 0, 0))
        for label, rows in {'pristine': self.rows(),
                            'partial': self.rows(e0=self.row(parts=20, gem=1, tp=1)),
                            'stage 7': self.rows(e1=self.row(7, 3, 26, 2, 1, 20, True))}.items():
            with self.subTest(label):
                out = self.parse(e=rows, g=door)
                self.assertEqual(out['error'], '', out)

    def test_each_rule_names_itself(self):
        door = g_of(1, 2, DOOR, 0, (0, 0, 0, 0))
        cases = {
            'parts': (self.rows(e0=self.row(1, 0, 20, 2, 1)), None, 'staffs.e 0 parts'),
            'gem': (self.rows(e1=self.row(1, 0, 26, 1, 1)), None, 'staffs.e 1 gem'),
            'gem stage 0': (self.rows(e1=self.row(0, 0, 0, 2, 1)), None, 'staffs.e 1 gem'),
            'unlocked': (self.rows(e2=self.row(3, 2, 26, 2, 1, 5)), door, 'staffs.e 2 unlocked'),
            'door': (self.rows(e2=self.row(3, 3, 26, 2, 1, 5)), None, 'staffs.e 2 unlocked'),
            'charges 3': (self.rows(e3=self.row(3, 3, 26, 2, 1, 20)), door, 'staffs.e 3 charges'),
            'charges 4': (self.rows(e3=self.row(4, 3, 26, 2, 1, 19)), door, 'staffs.e 3 charges'),
            'revive 6': (self.rows(e0=self.row(6, 3, 26, 2, 1, 20)), door, 'staffs.e 0 revive'),
            'revive 2': (self.rows(e0=self.row(2, 0, 26, 2, 1, 0, True)), None, 'staffs.e 0 revive'),
            'teleport': (self.rows(e0=self.row(0, 0, 0, 1, 0)), None, 'staffs.e 0 teleport'),
            'two gems': (self.rows(e0=self.row(0, 0, 0, 1, 1), e1=self.row(0, 0, 0, 1, 1)), None, 'two gems held'),
            'two staffs': (self.rows(e0=self.row(2, 0, 26, 2, 1), e1=self.row(2, 0, 26, 2, 1)), None,
                           'two staffs held'),
        }
        for label, (rows, g, error) in cases.items():
            with self.subTest(label):
                out = self.parse(e=rows, g=g)
                self.assertIsNone(out['parsed'], out)
                self.assertEqual(out['error'], 'origins: invalid tomb.world ' + error)


class TombStaffReplayRefusalTests(TombStaffCase):
    """Refused before the first mutation: plan time and freshness."""

    def saved(self, spec, **cfg):
        cap = self.live(spec, **cfg)
        self.assertEqual(cap['error'], '', cap)
        state = cap['state']
        return saved_state(power=state['power'], weapons=state['weapons'], melee=state['melee'])

    def test_a_missing_stock_body_refuses_before_any_mutation(self):
        saved = self.saved({'air': {'stage': 2}})
        for fn in ('player_craft', 'set_player_staff', 'track_crafted_staff_trigger', 'track_staff_weapon_respawn'):
            with self.subTest(fn):
                out = self.transaction(saved, staffs={'fn_absent': fn})
                self.check_untouched(out, 'tomb-staffs-not-ready:' + fn)

    def test_the_church_box_missing_refuses_a_taken_church_part(self):
        saved = self.saved({'fire': {'parts': [2, 0, 0]}})
        self.check_untouched(self.transaction(saved, staffs={'no_church_box': 1}),
                             'tomb-staffs-not-ready:church_capture')

    def test_an_unassigned_dig_array_is_awaited_then_refused(self):
        saved = self.saved({'water': {'parts': [2, 0, 0]}})
        out = self.transaction(saved, staffs={'ice_unassigned': 1})
        self.assertIn('tomb-staffs-not-ready:ice_staff_pieces', out['failure_error'])
        self.assertEqual(named(out, 'giveweapon'), [])

    def test_a_staff_loadout_that_disagrees_with_the_rows(self):
        saved = self.saved({'air': {'stage': 2}})
        saved['weapons'][0]['reserve'] = 1
        self.check_untouched(self.transaction(saved), 'tomb-staff-loadout-mismatch:staff_air_zm')

    def test_a_staffs_payload_on_a_used_map_is_refused(self):
        saved = self.saved({'lightning': {'stage': 1}})
        out = self.transaction(saved, staffs={'live': {'lightning': {'parts': [2, 0, 0]}}})
        self.assertIn('tomb-replay-world-not-fresh:', out['failure_error'])
        self.assertEqual(out['steps'][:1], [['map_start', 0]])


class TombStaffMutationTests(TombStaffCase):
    """One mutant per new guard: removing it turns its own case red."""

    def bites(self, file, old, new, request):
        out = self.mutated(file, old, new, request)
        return out

    def test_stage_4_stop_guard_bites(self):
        old = '    if (stage == 4) return 1;\n'
        out = self.bites(CHARGER, old, '', lambda: self.transaction(saved_state(
            power=self.live({'water': {'stage': 4}}, **DOOR_CFG)['state']['power'])))
        self.assertNotEqual(out.get('steps', [])[:1], [['map_start', 1]])

    def test_revive_book_refusal_bites(self):
        old = '        if ((stage == 6 || stage == 7) && !revive_book(element)) return "tomb-staff-in-transit:" + element;\n'
        out = self.mutated(STAFFS, old, '', lambda: self.live(
            {'air': {'stage': 7, 'book': {'upgraded': {'revive_ammo_clip': None}}}}, **DOOR_CFG))
        self.assertNotEqual(out.get('error'), 'origins: tomb-staff-in-transit:air')

    def test_church_held_rule_bites(self):
        old = ' && !church_held()) return 1;'
        out = self.mutated(STAFFS, old, ') return 1;', lambda: self.capture(held=['generator_church']))
        self.assertEqual(out.get('error'), 'origins: tomb-staff-part-revealed:fire')

    def test_misses_guard_bites(self):
        # Writing 0 over the stock village start (2) shifts the dig odds.
        old = '        if (world.i[i] > 0) stub.num_misses = world.i[i];\n'
        new = '        stub.num_misses = world.i[i];\n'
        state = self.live({'water': {'parts': [2, 0, 0]}})['state']
        saved = saved_state(power=state['power'])
        out = self.mutated(REPLAY, old, new, lambda: self.transaction(saved))
        self.assertNotEqual(out['tomb']['staffs']['misses'], [None, 0, 2])


if __name__ == '__main__':
    unittest.main()
