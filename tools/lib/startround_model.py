"""Stock round-transition arithmetic, replayed offline (no game, no fastfile).

What this models: the two path-dependent scalars a Zombies round starts with,
`level.zombie_vars["zombie_spawn_delay"]` and `level.zombie_move_speed`, and
the two path-INdependent ones, zombie health and spawn budget.

Source of truth: the decompiled PC x86 T6 `maps/mp/zombies/_zm.gsc` (patch_zm.ff)
and `maps/mp/zombies/_zm_utility.gsc`, both extracted with OAT 0.34.0 and
gsc-tool 1.6.2.364 (research/gsc-sources.md). Line numbers below are those of
the 5,425-line decompilation.

Two paths reach the same round number:

  * walked   -- a run that started at round 1 and cleared every round;
  * jump     -- a run whose `startRound` gametype setting was N, so
                `init_levelvars()` replays N decay steps instead of N-1.

`walked(round)` reproduces what the save boundary captures. `jump(round)` is
what `startRound` alone reconstructs. The difference is exactly one step on
both scalars at every round >= 2 -- see research/startround-gap.md.

Not modelled here: the engine's own `randomintrange` width (35 or 36 integer
values), the per-spawner timers, and anything a map script overrides before the
round starts. `set_zombie_var` table defaults are the stock ones only.
"""

DELAY_BASE = 2.0            # _zm.gsc:863  set_zombie_var("zombie_spawn_delay", 2.0, 1, column)
DELAY_FACTOR = 0.95         # _zm.gsc:918 (init loop) and 3499 (end of round)
DELAY_FLOOR = 0.08          # _zm.gsc:923 and 3501, the clamped minimum
SPEED_MULT = 8              # _zm.gsc:865  "zombie_move_speed_multiplier"
SPEED_MULT_EASY = 2         # _zm.gsc:866  "zombie_move_speed_multiplier_easy"
HEALTH_START = 150          # _zm.gsc:862  "zombie_health_start"
HEALTH_STEP = 100           # _zm.gsc:860  "zombie_health_increase"
HEALTH_RATE = 0.1           # _zm.gsc:861  "zombie_health_increase_multiplier"
AI_MAX = 24                 # _zm.gsc:867  "zombie_max_ai"
AI_PER_PLAYER = 6           # _zm.gsc:868  "zombie_ai_per_player"

# set_run_speed(): _zm_utility.gsc:215-234. The engine call is
# randomintrange(floor, floor + 35): walk when the roll <= 35, run when <= 70,
# sprint above. Width 36 is the inclusive reading, which the coin-flip call
# `randomintrange(0, 1) == 0` (_zm.gsc:4132) implies; the array-index calls
# (`randomintrange(0, players.size)`, _zm.gsc:3339) imply an exclusive upper
# bound, i.e. width 35. Both are reported: the verdict does not depend on it.
WALK_CEIL = 35
RUN_CEIL = 70
RANGE_WIDTH = 36
RANGE_WIDTH_ALTERNATIVE = 35


def delay_step(timer):
    """One decay step, exactly as both stock call sites spell it."""
    if timer > DELAY_FLOOR:
        return timer * DELAY_FACTOR
    if timer < DELAY_FLOOR:
        return DELAY_FLOOR
    return timer


def delay_walked(round_number):
    """Spawn delay at the first spawn of `round_number`, run started at 1.

    `init_levelvars()` assigns the base 2.0 and, at round 1, skips the loop
    entirely (_zm.gsc:908-910); each end of round then applies one step
    (_zm.gsc:3496-3501).
    """
    if round_number < 1:
        raise ValueError('round must be >= 1')
    timer = DELAY_BASE
    if round_number == 1:
        return timer
    for _ in range(round_number - 1):
        timer = delay_step(timer)
    return timer


def delay_jump(round_number):
    """Spawn delay `startRound = round_number` reconstructs.

    The init loop is `for (i = 1; i <= level.round_number; i++)`
    (_zm.gsc:912-925): one step more than the walked path.
    """
    if round_number < 1:
        raise ValueError('round must be >= 1')
    timer = DELAY_BASE
    if round_number == 1:
        return timer
    for _ in range(round_number):
        timer = delay_step(timer)
    return timer


def speed_multiplier(easy):
    return SPEED_MULT_EASY if easy else SPEED_MULT


def speed_walked(round_number, easy=False):
    """`level.zombie_move_speed` at the first spawn of `round_number`.

    Round 1 is forced to 1 (_zm.gsc:908-909). After every round the value is
    recomputed from the *completed* round, before the increment
    (_zm.gsc:3503-3508).
    """
    if round_number < 1:
        raise ValueError('round must be >= 1')
    if round_number == 1:
        return 1
    return speed_multiplier(easy) * (round_number - 1)


def speed_jump(round_number, easy=False):
    """`level.zombie_move_speed` a `startRound` launch reconstructs."""
    if round_number < 1:
        raise ValueError('round must be >= 1')
    if round_number == 1:
        return 1
    return speed_multiplier(easy) * round_number


def cycle_odds(floor, easy=False, width=RANGE_WIDTH):
    """(walk, run, sprint) integer counts out of `width` equally likely rolls.

    Mirrors set_run_speed()/set_run_speed_easy(): the roll spans
    [floor, floor + 35) on normal and [floor, floor + 25) on easy, i.e. ten
    values fewer, and the ceil comparisons are on the roll, not on the floor.
    """
    span = width - 10 if easy else width
    walk = run = sprint = 0
    for roll in range(floor, floor + span):
        if roll <= WALK_CEIL:
            walk += 1
        elif easy or roll <= RUN_CEIL:
            run += 1
        else:
            sprint += 1
    return walk, run, sprint


def health(round_number):
    """ai_calculate_health() (_zm.gsc:3566-3586): pure function of the round."""
    value = HEALTH_START
    for i in range(2, round_number + 1):
        if i >= 10:
            grown = value + int(value * HEALTH_RATE)
            if grown < value:
                return value
            value = grown
        else:
            value = int(value + HEALTH_STEP)
    return value


def budget(round_number, players=1):
    """round_spawning() zombie_total (_zm.gsc:2926-2948, 2872-2893).

    Integer division is modelled as GSC's `/` on two integers; at the stock
    defaults the result is identical either way, and the value never depends on
    the path, only on the round and the player count.
    """
    multiplier = int(round_number / 5)
    if multiplier < 1:
        multiplier = 1
    if round_number >= 10:
        multiplier = multiplier * (round_number * 0.15)
    if players == 1:
        total = AI_MAX + int(0.5 * AI_PER_PLAYER * multiplier)
    else:
        total = AI_MAX + int((players - 1) * AI_PER_PLAYER * multiplier)
    # default_max_zombie_func (_zm.gsc:2872-2893)
    if round_number < 2:
        return int(total * 0.25)
    if round_number < 3:
        return int(total * 0.3)
    if round_number < 4:
        return int(total * 0.5)
    if round_number < 5:
        return int(total * 0.7)
    if round_number < 6:
        return int(total * 0.9)
    return total


def spawn_phase_seconds(round_number, players=1):
    """Wall clock the stock spawner spends between the first and last spawn.

    round_spawning() spawns immediately and then `wait(delay)` after each spawn
    (_zm.gsc:3065-3066), so N-1 intervals cover the whole budget.
    """
    count = budget(round_number, players)
    return max(0, count - 1), max(0, count - 1) * delay_walked(round_number)


def gap(round_number, easy=False):
    """One row of the measurement: both paths, both scalars, both odds."""
    out = {
        'round': round_number,
        'delay_walked': delay_walked(round_number),
        'delay_jump': delay_jump(round_number),
        'speed_walked': speed_walked(round_number, easy),
        'speed_jump': speed_jump(round_number, easy),
        'health': health(round_number),
        'budget': budget(round_number),
        'easy': easy,
    }
    out['delay_delta'] = out['delay_jump'] - out['delay_walked']
    out['delay_ratio'] = out['delay_jump'] / out['delay_walked']
    out['odds_walked'] = cycle_odds(out['speed_walked'], easy)
    out['odds_jump'] = cycle_odds(out['speed_jump'], easy)
    out['odds_equal'] = out['odds_walked'] == out['odds_jump']
    return out
