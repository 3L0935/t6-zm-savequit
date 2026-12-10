"""Schema v10 `pacing` row: Mystery Box, power-up drops, dog rounds.

Offline only. Stock bodies the row mirrors (PC patch_zm, oracle tree
artifacts/pc-round-source-recovered): _zm_magicbox.gsc treasure_chest_init
(shuffled level.chests), init_starting_chest_location, hide_chest/show_chest;
_zm_powerups.gsc get_next_powerup and watch_for_drop; _zm_ai_dogs.gsc
dog_round_tracker; zm_highrise _zm_ai_leaper.gsc:540-565. Contract: docs/SPEC-v1.md §5.6.
"""
import copy
import unittest

from gsc_testkit import EMPTY_PACING, GSCRunner, restore_state, restore_world, state
from savequit_contract import V9_ROWS, V9_SCHEMA, deserialize, dump, serialize


def chest(name, x):
    return {'script_noteworthy': name, 'origin': [x, 0, 0], 'zbarrier': {}, 'unitrigger_stub': {}, 'hidden': 1}


def chests():
    out = [chest('start_chest', 100), chest('chest2', 200), chest('chest3', 300)]
    out[0]['hidden'] = 0
    return out


START, CHEST3 = 'start_chest@10000_0_0', 'chest3@30000_0_0'
BAG = ['nuke', 'full_ammo', 'insta_kill', 'double_points']
SAVED = {'box': {'chest': CHEST3, 'moves': 2, 'accessed': 1, 'ray': 4, 'tesla': None},
         'drops': {'increment': 4887, 'index': 2, 'order': ['insta_kill', 'double_points', 'nuke', 'full_ammo']},
         'dogs': {'next': 13, 'count': 2}, 'leapers': None}


def stock_level(**changes):
    """A fresh map at the resume seam: the box drawn at its start chest, the
    drop bag freshly shuffled, the dog tracker armed."""
    level = {'chests': chests(), 'chest_index': 0, 'chest_moves': 0, 'chest_accessed': 0,
             'pulls_since_last_ray_gun': 0, 'zombie_powerup_array': list(BAG), 'zombie_powerup_index': 0,
             'next_dog_round': 6, 'dog_round_count': 1}
    level.update(changes)
    return level


def world(**changes):
    value = restore_world()
    value['level']['zombie_vars']['zombie_powerup_drop_increment'] = 2000
    value['level'].update(stock_level(**changes))
    return value


def capture_world(**changes):
    value = {'map': 'zm_test', 'time': 1,
             'player': {'lives': 0, 'characterindex': 0, 'score': 0, 'kills': 0, 'downs': 0,
                        'headshots': 0, 'origin': [0, 0, 0], 'angles': [0, 0, 0],
                        'perks': [], 'primaries': [], 'ammo': {}, 'held': []},
             'level': {'solo_lives_given': 0, 'round_number': 10, 'zombie_move_speed': 1,
                       'zombie_vars': {'zombie_spawn_delay': 2, 'zombie_powerup_drop_increment': 4887.36}}}
    value['level'].update(stock_level(chest_index=2, chest_moves=2, chest_accessed=1, pulls_since_last_ray_gun=4,
                                      zombie_powerup_array=list(SAVED['drops']['order']), zombie_powerup_index=2,
                                      next_dog_round=13, dog_round_count=2))
    value['level'].update(changes)
    return value


class PacingCodecTests(GSCRunner):
    def test_v10_row_roundtrips_in_both_codecs(self):
        for pacing in (None, EMPTY_PACING, SAVED,
                       dict(SAVED, box=dict(SAVED['box'], ray=None, tesla=7)),
                       dict(EMPTY_PACING, dogs={'next': 1, 'count': 0}),
                       dict(EMPTY_PACING, leapers={'next': 9, 'count': 1})):
            with self.subTest(pacing=pacing):
                value = state(pacing=pacing)
                payload = serialize(value).decode()
                self.assertEqual(deserialize(payload), value)
                self.assertEqual(self.run_gsc(op='codec', state=value)['result'], payload)
                self.assertEqual(self.run_gsc(op='deserialize', payload=payload)['result'], value)

    def test_invalid_shapes_are_refused_by_both_codecs(self):
        box, drops = SAVED['box'], SAVED['drops']
        bad = [
            {}, [], 'x', 0, dict(EMPTY_PACING, extra=None), {'box': None, 'drops': None},
            dict(EMPTY_PACING, box=dict(box, chest='')),
            dict(EMPTY_PACING, box=dict(box, moves=-1)),
            dict(EMPTY_PACING, box=dict(box, accessed=1.5)),
            dict(EMPTY_PACING, box={k: v for k, v in box.items() if k != 'tesla'}),
            dict(EMPTY_PACING, drops=dict(drops, index=4)),
            dict(EMPTY_PACING, drops=dict(drops, order=[])),
            dict(EMPTY_PACING, drops=dict(drops, order=['nuke', 'nuke'], index=0)),
            dict(EMPTY_PACING, drops=dict(drops, increment=-1)),
            dict(EMPTY_PACING, dogs={'next': 0, 'count': 0}),
            dict(EMPTY_PACING, dogs={'next': 5}),
            dict(EMPTY_PACING, leapers={'next': 0, 'count': 1}),
            {'box': None, 'drops': None, 'dogs': None},
        ]
        for pacing in bad:
            with self.subTest(pacing=pacing):
                with self.assertRaises(ValueError):
                    serialize(state(pacing=pacing))
                self.assertIsNone(self.run_gsc(op='codec', state=state(pacing=pacing))['result'])

    def test_a_v9_payload_decodes_with_pacing_unknown(self):
        value = state()
        payload = dump({'version': 9, 'schema': V9_SCHEMA, 'fields': [[r[0], value[r[0]]] for r in V9_ROWS]})
        expected = dict(value, pacing=None)
        self.assertEqual(deserialize(payload), expected)
        self.assertEqual(self.run_gsc(op='deserialize', payload=payload)['result'], expected)


class PacingCaptureTests(GSCRunner):
    def capture(self, value):
        out = self.run_gsc(op='capture', world=value)
        self.assertEqual(out['error'], '', out)
        return out['result']['pacing']

    def test_capture_reads_the_three_stock_systems(self):
        # The increment is stored whole: 4887.36 -> 4887.
        self.assertEqual(self.capture(capture_world()), SAVED)

    def test_box_is_unobserved_while_it_moves_or_when_it_cannot_move(self):
        moving = capture_world(flag={'moving_chest_now': 1})
        single = capture_world(chests=[chest('start_chest', 100)], chest_index=0)
        twins = capture_world(chests=[chest('a', 1), chest('a', 1), chest('b', 2)], chest_index=0)
        for value in (moving, single, twins):
            with self.subTest(level=value['level'].get('flag'), n=len(value['level']['chests'])):
                self.assertEqual(self.capture(value), dict(SAVED, box=None))

    def test_absent_systems_capture_null_parts(self):
        value = capture_world()
        for key in ('chests', 'chest_index', 'zombie_powerup_array', 'next_dog_round'):
            del value['level'][key]
        del value['level']['zombie_vars']['zombie_powerup_drop_increment']
        self.assertEqual(self.capture(value), EMPTY_PACING)

    def test_an_increment_past_the_int_range_keeps_the_stock_pacing(self):
        value = capture_world()
        value['level']['zombie_vars']['zombie_powerup_drop_increment'] = 3e9
        self.assertEqual(self.capture(value)['drops'], None)


class PacingRestoreTests(GSCRunner):
    def restore(self, pacing, value=None):
        out = self.run_gsc(op='restore', state=restore_state(pacing=pacing), world=value or world())
        self.assertEqual(out['error'], '', out)
        return out

    def test_restore_moves_the_box_and_sets_every_counter(self):
        out = self.restore(SAVED)
        level, report = out['result']['level'], out['result']['report']
        self.assertIn(['hide_chest', 'start_chest'], out['calls'])
        self.assertIn(['show_chest', 'chest3'], out['calls'])
        self.assertEqual((level['chest_index'], level['chest_moves'], level['chest_accessed']), (2, 2, 1))
        self.assertEqual(level['pulls_since_last_ray_gun'], 4)
        self.assertNotIn('pulls_since_last_tesla_gun', level)
        self.assertEqual(level['zombie_vars']['zombie_powerup_drop_increment'], 4887)
        self.assertEqual((level['zombie_powerup_array'], level['zombie_powerup_index']),
                         (SAVED['drops']['order'], 2))
        self.assertEqual((level['next_dog_round'], level['dog_round_count']), (13, 2))
        for name in ('pacing:box', 'pacing:drops', 'pacing:dogs'):
            self.assertIn(name, report['restored'])
        self.assertFalse([k for k in report['unsupported'] if k.startswith('pacing')], report)

    def test_the_box_already_in_place_is_not_moved(self):
        out = self.restore(dict(SAVED, box=dict(SAVED['box'], chest=START)))
        self.assertFalse([c for c in out['calls'] if c[0] in ('hide_chest', 'show_chest')])
        self.assertEqual(out['result']['level']['chest_moves'], 2)

    def test_each_part_that_cannot_apply_is_named_and_keeps_the_fresh_value(self):
        cases = [
            ('pacing:box-unresolved', dict(SAVED, box=dict(SAVED['box'], chest='gone@1_2_3')), world()),
            ('pacing:box-ambiguous', dict(SAVED, box=dict(SAVED['box'], chest='a@100_0_0')),
             world(chests=[chest('a', 1), chest('a', 1), chest('b', 2)])),
            ('pacing:box-absent', SAVED, world(chests=[chest('start_chest', 100)])),
            ('pacing:dogs-pending', dict(SAVED, dogs={'next': 10, 'count': 2}), world()),
            ('pacing:drops-bag-differs', SAVED, world(zombie_powerup_array=['nuke', 'full_ammo'])),
        ]
        for name, pacing, value in cases:
            with self.subTest(name=name):
                out = self.restore(pacing, copy.deepcopy(value))
                self.assertIn(name, out['result']['report']['unsupported'])
        out = self.restore(cases[0][1])
        self.assertFalse([c for c in out['calls'] if c[0] in ('hide_chest', 'show_chest')])
        self.assertEqual(out['result']['level']['chest_moves'], 0)
        out = self.restore(cases[3][1])
        self.assertEqual(out['result']['level']['next_dog_round'], 6)
        # A different bag keeps the fresh shuffle; the pacing itself still applies.
        out = self.restore(SAVED, world(zombie_powerup_array=['nuke', 'full_ammo']))
        level = out['result']['level']
        self.assertEqual((level['zombie_powerup_array'], level['zombie_powerup_index']), (['nuke', 'full_ammo'], 0))
        self.assertEqual(level['zombie_vars']['zombie_powerup_drop_increment'], 4887)

    def test_a_save_without_the_row_is_named_and_changes_nothing(self):
        out = self.restore(None)
        self.assertIn('pacing', out['result']['report']['unsupported'])
        level = out['result']['level']
        self.assertEqual((level['chest_index'], level['zombie_vars']['zombie_powerup_drop_increment'],
                          level['next_dog_round']), (0, 2000, 6))
        self.assertFalse([c for c in out['calls'] if c[0] in ('hide_chest', 'show_chest')])

    def test_die_rise_leaper_schedule_is_captured_and_replayed(self):
        # _zm_ai_leaper.gsc:540-565: the same tracker shape as the dogs.
        value = capture_world(next_leaper_round=14, leaper_round_count=2)
        del value['level']['next_dog_round'], value['level']['dog_round_count']
        captured = self.run_gsc(op='capture', world=value)['result']['pacing']
        self.assertEqual((captured['dogs'], captured['leapers']), (None, {'next': 14, 'count': 2}))
        live = world(next_leaper_round=12, leaper_round_count=1)
        out = self.restore(dict(SAVED, dogs=None, leapers={'next': 14, 'count': 2}), live)
        level = out['result']['level']
        self.assertEqual((level['next_leaper_round'], level['leaper_round_count']), (14, 2))
        self.assertIn('pacing:leapers', out['result']['report']['restored'])
        out = self.restore(dict(SAVED, dogs=None, leapers={'next': 10, 'count': 2}), world(next_leaper_round=12, leaper_round_count=1))
        self.assertIn('pacing:leapers-pending', out['result']['report']['unsupported'])
        self.assertEqual(out['result']['level']['next_leaper_round'], 12)
        out = self.restore(dict(SAVED, dogs=None, leapers={'next': 14, 'count': 2}))
        self.assertIn('pacing:leapers-absent', out['result']['report']['unsupported'])

    def test_empty_parts_name_nothing(self):
        out = self.restore(EMPTY_PACING)
        self.assertFalse([k for k in out['result']['report']['unsupported'] if k.startswith('pacing')])


if __name__ == '__main__':
    unittest.main()
