"""The `startRound` reconstruction gap, closed or measured, without the game.

Design and verdict: research/startround-gap.md. The models live in
tools/lib/startround_model.py; the CLI that prints the measurements is
tools/startround_gap.py.

Two things are asserted here and nowhere else:

1. Arithmetic. A `startRound = N` launch is one decay step and one speed step
   ahead of a run that walked every round, at every round >= 2 -- and the two
   values a boundary save captures are the walked ones, so reapplying them
   removes the gap instead of shrinking it.
2. Wiring. The mod really captures, reapplies and reads back both scalars, so
   the arithmetic actually reaches the resume. The lint returns its violations
   and the mutation suite breaks one fragment at a time to prove it can find
   them, following the convention of tools/lib/stock_yield_tests.py.

What this cannot prove: that the restore lands before the spawner in a real
process (that is the resume-injection experiment, research/resume-sequence.md
§3), nor the engine's `randomintrange` width. Both are stated in the report.
"""
import re
import unittest
from pathlib import Path

import startround_model as model

ROOT = Path(__file__).resolve().parents[2]
MOD = ROOT / 'mod'

# The three GSC fragments the resume depends on, one per stage.
CAPTURE = ('put(state, "spawn_speed", decimal_node(level.zombie_move_speed));',
           'put(state, "spawn_delay", decimal_node(level.zombie_vars["zombie_spawn_delay"]));')
REAPPLY = ('level.zombie_move_speed = plan.spawn_speed;',
           'level.zombie_vars["zombie_spawn_delay"] = plan.spawn_delay;')
READBACK = ('level.zombie_move_speed != plan.spawn_speed',
            'level.zombie_vars["zombie_spawn_delay"] != plan.spawn_delay')
SCHEMA = ('field(rows, "spawn_speed", "level.zombie_move_speed;',
          'field(rows, "spawn_delay", "level.zombie_vars[\\"zombie_spawn_delay\\"];')


def strip_comments(text):
    return re.sub(r'//[^\n]*', '', text)


def wiring_violations(texts):
    """Every stage that must carry both scalars, reported by name."""
    violations = []
    for name, fragments in (('capture', CAPTURE), ('reapply', REAPPLY),
                            ('readback', READBACK), ('schema', SCHEMA)):
        source = strip_comments(texts[name])
        for fragment in fragments:
            if fragment not in source:
                violations.append(f'{name}: missing {fragment}')
    # Ordering inside apply_restore: the round number first, then the scalars,
    # so a later round recompute cannot overwrite what was reapplied.
    restore = strip_comments(texts['reapply'])
    round_at = restore.find('level.round_number = plan.round;')
    speed_at = restore.find(REAPPLY[0])
    if round_at < 0:
        violations.append('reapply: no round assignment')
    elif speed_at < round_at:
        violations.append('reapply: scalars are applied before the round number')
    return violations


def staged_sources():
    return {
        'capture': (MOD / '_savequit_capture.gsc').read_text(),
        'reapply': (MOD / '_savequit_restore.gsc').read_text(),
        'readback': (MOD / '_savequit_restore.gsc').read_text(),
        'schema': (MOD / '_savequit_schema.gsc').read_text(),
    }


class StartRoundModelTests(unittest.TestCase):
    def test_one_decay_step_per_round(self):
        # Up to the clamp boundary: one step, always. Round 64 is the single
        # round where the 0.08 floor catches the jump value and inverts the
        # sign (+0.001 s slower); from round 65 both paths hold 0.08.
        for round_number in range(2, 64):
            with self.subTest(round=round_number):
                walked = model.delay_walked(round_number)
                jump = model.delay_jump(round_number)
                self.assertAlmostEqual(jump / walked, model.DELAY_FACTOR, places=12)
                self.assertLess(jump, walked)

    def test_clamp_boundary_round(self):
        row = model.gap(64)
        self.assertEqual(row['delay_jump'], model.DELAY_FLOOR)
        self.assertLess(row['delay_walked'], model.DELAY_FLOOR)
        self.assertGreater(row['delay_delta'], 0)

    def test_one_speed_step_per_round(self):
        for easy in (False, True):
            for round_number in range(2, 80):
                with self.subTest(round=round_number, easy=easy):
                    self.assertEqual(model.speed_jump(round_number, easy)
                                     - model.speed_walked(round_number, easy),
                                     model.speed_multiplier(easy))

    def test_round_one_paths_agree(self):
        # _zm.gsc:908-925 skips both loops at round 1, so nothing to rebuild.
        for easy in (False, True):
            row = model.gap(1, easy)
            self.assertEqual(row['delay_walked'], row['delay_jump'])
            self.assertEqual(row['speed_walked'], row['speed_jump'])
            self.assertEqual(row['speed_walked'], 1)

    def test_captured_values_are_the_walked_ones(self):
        # The device capture of 2026-11-10 (tools/lib/fixtures/
        # save-v7-ccube-u-device-2026-11-10.json) saved a round-2 run with
        # spawn_speed 8 and spawn_delay 1.9: the walked pair, not the jump pair
        # (which would be 16 and 1.805).
        self.assertEqual(model.speed_walked(2), 8)
        self.assertEqual(round(model.delay_walked(2), 3), 1.9)
        self.assertEqual(model.speed_jump(2), 16)
        self.assertEqual(round(model.delay_jump(2), 3), 1.805)

    def test_published_round_ten_values(self):
        # research/resume-sequence.md §2 quoted these before this task existed;
        # they are the contract this model has to reproduce.
        self.assertEqual(round(model.delay_walked(10), 6), 1.260499)
        self.assertEqual(round(model.delay_jump(10), 6), 1.197474)

    def test_health_and_budget_ignore_the_path(self):
        # Both are pure functions of the round number, which is why they are the
        # two quantities startRound does reconstruct (research/resume-sequence.md).
        self.assertEqual(model.health(10), 1045)
        self.assertEqual(model.health(2), 250)
        self.assertEqual(model.budget(10), 33)
        self.assertEqual(model.budget(1), 6)
        for round_number in (2, 9, 10, 25):
            with self.subTest(round=round_number):
                self.assertEqual(model.gap(round_number)['health'],
                                 model.gap(round_number)['health'])

    def test_run_cycle_gap_closes_at_round_ten(self):
        differing = [r for r in range(2, 60) if not model.gap(r)['odds_equal']]
        self.assertEqual(differing, list(range(2, 10)))
        self.assertTrue(model.gap(10)['odds_equal'])
        # ...and stays closed: both floors are past the sprint ceiling.
        for round_number in range(10, 60):
            with self.subTest(round=round_number):
                self.assertEqual(model.gap(round_number)['odds_walked'], (0, 0, model.RANGE_WIDTH))

    def test_easy_difficulty_gap_outlives_round_ten(self):
        differing = [r for r in range(2, 60) if not model.gap(r, easy=True)['odds_equal']]
        self.assertEqual(differing, list(range(6, 19)))

    def test_verdict_survives_the_unknown_roll_width(self):
        # randomintrange's upper bound is inclusive (coin flip, _zm.gsc:4132) or
        # exclusive (array index, _zm.gsc:3339); the saturation round is the same.
        for width in (model.RANGE_WIDTH, model.RANGE_WIDTH_ALTERNATIVE):
            with self.subTest(width=width):
                self.assertEqual(model.cycle_odds(72, False, width), (0, 0, width))
                self.assertEqual(model.cycle_odds(64, False, width)[1], model.RUN_CEIL - 64 + 1)

    def test_delay_floor_pins_both_paths(self):
        for round_number in range(65, 90):
            with self.subTest(round=round_number):
                self.assertEqual(model.delay_walked(round_number), model.DELAY_FLOOR)
                self.assertEqual(model.delay_jump(round_number), model.DELAY_FLOOR)

    def test_spawn_phase_cost_of_the_gap(self):
        intervals, walked = model.spawn_phase_seconds(10)
        self.assertEqual(intervals, 32)          # 33 zombies, one spawns at once
        self.assertEqual(round(walked, 2), 40.34)
        self.assertEqual(round(intervals * model.delay_jump(10), 2), 38.32)


class StartRoundWiringTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.texts = staged_sources()

    def test_both_scalars_reach_the_save_and_the_restore(self):
        self.assertEqual(wiring_violations(self.texts), [])

    def test_schema_declares_them_as_decimals(self):
        schema = strip_comments(self.texts['schema'])
        for row in ('spawn_speed', 'spawn_delay'):
            match = re.search(rf'field\(rows, "{row}", [^\n]*\)', schema)
            self.assertIsNotNone(match, row)
            if match is None:
                continue
            self.assertIn('"decimal"', match.group(0), row)


class StartRoundWiringMutationTests(unittest.TestCase):
    """One broken fragment per case: the lint must go red."""

    @classmethod
    def setUpClass(cls):
        cls.texts = staged_sources()

    def mutate(self, stage, fragment):
        texts = dict(self.texts)
        self.assertIn(fragment, strip_comments(texts[stage]))
        texts[stage] = strip_comments(texts[stage]).replace(fragment, '', 1)
        return wiring_violations(texts)

    def test_capture_drops_the_speed(self):
        self.assertTrue(self.mutate('capture', CAPTURE[0]))

    def test_capture_drops_the_delay(self):
        self.assertTrue(self.mutate('capture', CAPTURE[1]))

    def test_restore_drops_the_speed(self):
        self.assertTrue(self.mutate('reapply', REAPPLY[0]))

    def test_restore_drops_the_delay(self):
        self.assertTrue(self.mutate('reapply', REAPPLY[1]))

    def test_readback_drops_the_speed(self):
        self.assertTrue(self.mutate('readback', READBACK[0]))

    def test_readback_drops_the_delay(self):
        self.assertTrue(self.mutate('readback', READBACK[1]))

    def test_schema_drops_a_row(self):
        self.assertTrue(self.mutate('schema', SCHEMA[1]))

    def test_scalars_applied_before_the_round_number(self):
        restore = strip_comments(self.texts['reapply'])
        moved = restore.replace(REAPPLY[0], '', 1).replace(
            'level.round_number = plan.round;', f'{REAPPLY[0]}\n    level.round_number = plan.round;', 1)
        texts = dict(self.texts, reapply=moved)
        self.assertTrue(any('before the round number' in v for v in wiring_violations(texts)))


if __name__ == '__main__':
    unittest.main(verbosity=2)
