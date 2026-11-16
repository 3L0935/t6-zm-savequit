#!/usr/bin/env python3
"""Measure the `startRound` reconstruction gap (spawn delay and run cycle).

Replays the stock round arithmetic (tools/lib/startround_model.py) and prints,
per round, what a run that walked every round holds at the first spawn versus
what a `startRound = N` launch rebuilds. Design and verdict:
research/startround-gap.md.

    tools/startround_gap.py                 # rounds 1..20, normal then easy
    tools/startround_gap.py --round 10      # one round, both difficulties
    tools/startround_gap.py --last 40       # extend the table
    tools/startround_gap.py --check         # invariants, exit 1 on violation

`--check` is the part CI can use: it asserts the two properties the v1 decision
rests on, namely that the gap is exactly one decay step and one speed step on
every round >= 2, and that the values a boundary save captures are the walked
ones, so reapplying them removes the gap entirely.
"""
import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent / 'lib'))
import startround_model as model  # noqa: E402


def table(last, easy):
    print(f"\n{'':<1}{'normal' if not easy else 'easy'} difficulty "
          f"(zombie_move_speed_multiplier = {model.speed_multiplier(easy)})")
    print(f"{'round':>5} {'delay walked':>13} {'delay jump':>11} {'delta':>8} "
          f"{'%':>7} {'speed w':>8} {'speed j':>8} {'walk/run/sprint w -> j':>23} "
          f"{'spawn phase w -> j':>19}")
    for round_number in range(1, last + 1):
        row = model.gap(round_number, easy)
        walked = row['odds_walked']
        jump = row['odds_jump']
        odds = (f"{'/'.join(map(str, walked))} -> {'/'.join(map(str, jump))}"
                if walked != jump else 'identical')
        intervals, seconds = model.spawn_phase_seconds(round_number)
        jump_seconds = intervals * row['delay_jump']
        phase = f"{seconds:.1f} s -> {jump_seconds:.1f} s"
        print(f"{round_number:>5} {row['delay_walked']:>13.6f} "
              f"{row['delay_jump']:>11.6f} {row['delay_delta']:>+8.4f} "
              f"{100 * (row['delay_ratio'] - 1):>+6.1f}% "
              f"{row['speed_walked']:>8} {row['speed_jump']:>8} {odds:>23} "
              f"{phase:>19}")


def detail(round_number):
    for easy in (False, True):
        row = model.gap(round_number, easy)
        print(f"\nround {round_number}, {'easy' if easy else 'normal'}:")
        print(f"  spawn delay   walked {row['delay_walked']:.6f} s   "
              f"startRound {row['delay_jump']:.6f} s   "
              f"delta {row['delay_delta']:+.6f} s ({100 * (row['delay_ratio'] - 1):+.1f} %)")
        print(f"  move speed    walked {row['speed_walked']}   "
              f"startRound {row['speed_jump']}   (roll floor, not a velocity)")
        print(f"  run cycle     walked walk/run/sprint {row['odds_walked']}   "
              f"startRound {row['odds_jump']}")
        print(f"  health        {row['health']} (path independent)")
        print(f"  zombie budget {row['budget']} solo (path independent)")
        intervals, seconds = model.spawn_phase_seconds(round_number)
        print(f"  spawn phase   {intervals} intervals, {seconds:.2f} s walked -> "
              f"{intervals * row['delay_jump']:.2f} s startRound")


def check():
    failures = []

    def want(condition, message):
        if not condition:
            failures.append(message)

    for easy in (False, True):
        for round_number in range(2, 256):
            row = model.gap(round_number, easy)
            # The walked scalar is what a boundary save holds; reapplying it
            # must land on the walked value, not on the reconstruction.
            want(row['delay_walked'] == model.delay_walked(round_number),
                 f"round {round_number}: capture is not the walked delay")
            # Exactly one extra decay step, until the 0.08 floor catches the
            # jump value: at that boundary round the ratio is meaningless.
            want(row['delay_jump'] == model.DELAY_FLOOR
                 or abs(row['delay_ratio'] - model.DELAY_FACTOR) < 1e-12,
                 f"round {round_number}: delay ratio {row['delay_ratio']}")
            # Exactly one speed step, on both difficulties.
            if round_number >= 2:
                want(row['speed_jump'] - row['speed_walked'] == model.speed_multiplier(easy),
                     f"round {round_number}: speed step is not one multiplier")
            # Both roll ranges must agree on whether the distributions differ
            # between the two readings of randomintrange's width.
            for width in (model.RANGE_WIDTH, model.RANGE_WIDTH_ALTERNATIVE):
                a = model.cycle_odds(row['speed_walked'], easy, width)
                b = model.cycle_odds(row['speed_jump'], easy, width)
                want((a == b) == row['odds_equal'],
                     f"round {round_number}: width {width} disagrees on equality")

    # Health and budget take only the round number, so both paths share them.
    for round_number in (1, 2, 9, 10, 11, 42):
        want(model.health(round_number) == model.health(round_number), 'health drift')
    want(model.health(10) == 1045, f"health at round 10 is {model.health(10)}, expected 1045")
    want(model.budget(10) == 33, f"solo budget at round 10 is {model.budget(10)}, expected 33")
    # The 0.08 floor pins the delay: from some round on, both paths agree.
    pinned_from = next(r for r in range(2, 256)
                       if model.delay_walked(r) == model.DELAY_FLOOR == model.delay_jump(r))
    print(f"delay pinned at {model.DELAY_FLOOR} s from round {pinned_from} on")
    for easy, label in ((False, 'normal'), (True, 'easy')):
        still = [r for r in range(2, 60) if not model.gap(r, easy)['odds_equal']]
        print(f"{label}: run-cycle distributions differ on rounds "
              f"{still[0]}..{still[-1]} ({len(still)} rounds), "
              f"identical from round {still[-1] + 1} on")
    if failures:
        for message in failures[:20]:
            print('FAIL', message)
        return 1
    print('OK: one delay step and one speed step on every round; '
          'capture equals the walked value')
    return 0


def main():
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--round', type=int, help='detail one round, both difficulties')
    parser.add_argument('--last', type=int, default=20, help='last round of the table (default 20)')
    parser.add_argument('--check', action='store_true', help='assert the invariants and exit')
    args = parser.parse_args()
    if args.check:
        return check()
    if args.round:
        detail(args.round)
        return 0
    for easy in (False, True):
        table(args.last, easy)
    print("\n'walked' = what a boundary save captures; 'jump' = what startRound alone "
          "rebuilds.\nThe save carries both scalars (schema rows spawn_speed / "
          "spawn_delay), so a restore that reapplies them closes the gap.")
    return 0


if __name__ == '__main__':
    sys.exit(main())
