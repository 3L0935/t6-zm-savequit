# The `startRound` reconstruction gap: spawn delay and run cycle

Measured and decided 2026-11-14 (task `t_c7f4c02e`), closing item 3 of
[notes/STATUS.md](../notes/STATUS.md) "Resume: two real limits found in
`_zm.gsc`".

Scope of the evidence: the **PC x86 T6** scripts, `patch_zm.ff` and
`common_zm.ff`, extracted with OAT Unlinker 0.34.0 and decompiled with
gsc-tool 1.6.2.364 (method and tool hashes: [gsc-sources.md](gsc-sources.md)).
Line numbers are those of the 5,425-line `_zm.gsc` decompilation. Nothing here
was measured on the Android guest, whose script corpus is the same Wii U one but
whose runtime is a recompilation.

`research/resume-sequence.md` §2 remains the owner of *when* a resume injects;
this file owns *what the reconstruction gets wrong and whether that is
acceptable*.

## 1. Verdict

The gap is **exactly one decay step and one speed step**, on every round from 2
to the clamp, and it is **already closed by the save format**, not tolerated:

| Quantity | Walked run | `startRound = N` | Verdict |
|---|---|---|---|
| `zombie_spawn_delay` | `2 · 0.95^(N-1)` | `2 · 0.95^N` | one step short: −5.0 % per spawn (round 10: 1.260499 s → 1.197474 s, −63 ms) |
| `zombie_move_speed` | `mult · (N-1)` (1 at round 1) | `mult · N` (1 at round 1) | one step high (`mult` = 8 normal, 2 easy) — **but see §4: it is a dice floor, not a velocity** |
| zombie health | `ai_calculate_health(N)` | same | identical, both are pure functions of N |
| zombie budget | `round_spawning()` from N and player count | same | identical |

So item 3's wording is right in substance and wrong in one emphasis. Delay and
speed *do* differ from a walked run; health and budget do not. But the speed
difference has **no behavioural effect at round ≥ 10 on normal difficulty**,
because both values are past the sprint ceiling of the dice roll. At round 10,
the only measurable deviation is the delay, and the save already carries the
walked value of both scalars.

**v1 decision: no tolerance has to be accepted, because the shipped route does
not reconstruct at all.** There are two ways to reach round N:

1. *Launch-time round* — the level is started with the `startRound` gametype
   setting at N (`research/resume-sequence.md` §2). This is the route with the
   gap measured above. It is not what the mod does: `setgametypesetting`
   appears nowhere in `mod/`, and the only getter in the tree is a probe
   (`tools/probe/android-gate/zzz_sq_gate.gsc:30`).
2. *Late round* — the level initializes normally and `apply_restore()` assigns
   `level.round_number = plan.round` (`mod/_savequit_restore.gsc:230`) plus the
   two saved scalars (`:251-253`), before the spawner computes health and budget
   from that round number (`round_spawning()`, `_zm.gsc:2919`, `:2926-2948`).
   Deviation on these four quantities: **zero**, up to the 0.5 ms text rounding
   of §6.

v1 keeps route 2 and must keep the two scalars as schema rows. Route 1 stays on
the table only if some level-init code has to see the round before the restore
can run; if it is ever taken as the primary route, §3 is the price, and the
fallback judgement in §7 applies. What remains open is the *ordering* proof
(that the reapply lands before the spawner's first wait), which is the
injection-point task, not this one.

## 2. Why the two paths differ (exact stock code)

`init_levelvars()` is the only writer at level start:

- `level.zombie_spawn_delay` is seeded from the difficulty table at 2.0 s
  (`_zm.gsc:863`), `level.zombie_move_speed` from the multiplier (8 normal
  `:865`, 2 easy `:866`).
- At round 1 both loops are skipped: the speed is forced to 1 and the delay is
  left at 2.0 s (`_zm.gsc:908-910`).
- Otherwise the delay decays in `for ( i = 1; i <= level.round_number; i++ )`
  (`_zm.gsc:912-925`), i.e. **N** multiplications by 0.95 (`:918`) with a 0.08
  clamp (`:923`), and the speed is `round_number · multiplier` (`:904-906`).

The round loop then advances the same two scalars **once per cleared round**,
before the increment:

- delay: one step, `_zm.gsc:3496-3501`;
- speed: recomputed from the **completed** round, `_zm.gsc:3503-3506`;
- `level.round_number++`, `_zm.gsc:3508`.

A run that walked from round 1 therefore arrives at round N holding the value
for N−1 plus one step, while `startRound = N` starts from N steps at once. The
off-by-one is structural, not a rounding artefact, and it exists at every round,
not only at 10.

The same two values are what a boundary save captures: the save hook runs at
`level.zombie_round_change_custom` (`_zm.gsc:3435-3436`), which the driver calls
at the top of each round — after the increment of the previous round, after the
delay/speed update, and before `level.round_spawn_func` is threaded
(`_zm.gsc:3459`, with `start_of_round` at `:3460`). That is exactly the state the
round is about to spawn with.

## 3. Measurements

`tools/startround_gap.py` replays the stock arithmetic
(`tools/lib/startround_model.py`). Numbers below are its output: the normal
table is round 1..12 verbatim, the easy table is excerpted to the rows that
change (rounds 1..5 and 19+ are identical in both paths); `--last 40` and
`--round N` print more.

```
 normal difficulty (zombie_move_speed_multiplier = 8)
round  delay walked  delay jump    delta       %  speed w  speed j  walk/run/sprint w -> j  spawn phase w -> j
    1      2.000000    2.000000  +0.0000   +0.0%        1        1               identical    10.0 s -> 10.0 s
    2      1.900000    1.805000  -0.0950   -5.0%        8       16       28/8/0 -> 20/16/0    13.3 s -> 12.6 s
    3      1.805000    1.714750  -0.0903   -5.0%       16       24      20/16/0 -> 12/24/0    21.7 s -> 20.6 s
    4      1.714750    1.629012  -0.0857   -5.0%       24       32       12/24/0 -> 4/32/0    29.2 s -> 27.7 s
    5      1.629012    1.547562  -0.0815   -5.0%       32       40        4/32/0 -> 0/31/5    37.5 s -> 35.6 s
    6      1.547562    1.470184  -0.0774   -5.0%       40       48       0/31/5 -> 0/23/13    40.2 s -> 38.2 s
    7      1.470184    1.396675  -0.0735   -5.0%       48       56      0/23/13 -> 0/15/21    38.2 s -> 36.3 s
    8      1.396675    1.326841  -0.0698   -5.0%       56       64       0/15/21 -> 0/7/29    36.3 s -> 34.5 s
    9      1.326841    1.260499  -0.0663   -5.0%       64       72        0/7/29 -> 0/0/36    34.5 s -> 32.8 s
   10      1.260499    1.197474  -0.0630   -5.0%       72       80               identical    40.3 s -> 38.3 s
   11      1.197474    1.137600  -0.0599   -5.0%       80       88               identical    38.3 s -> 36.4 s
   12      1.137600    1.080720  -0.0569   -5.0%       88       96               identical    37.5 s -> 35.7 s

 easy difficulty (zombie_move_speed_multiplier = 2)
round  delay walked  delay jump    delta       %  speed w  speed j  walk/run/sprint w -> j  spawn phase w -> j
    5      1.629012    1.547562  -0.0815   -5.0%        8       10               identical    37.5 s -> 35.6 s
    6      1.547562    1.470184  -0.0774   -5.0%       10       12        26/0/0 -> 24/2/0    40.2 s -> 38.2 s
    9      1.326841    1.260499  -0.0663   -5.0%       16       18        20/6/0 -> 18/8/0    34.5 s -> 32.8 s
   10      1.260499    1.197474  -0.0630   -5.0%       18       20       18/8/0 -> 16/10/0    40.3 s -> 38.3 s
   12      1.137600    1.080720  -0.0569   -5.0%       22       24      14/12/0 -> 12/14/0    37.5 s -> 35.7 s
```

`walked` is what a boundary save holds; `jump` is what `startRound` alone
rebuilds. "spawn phase" is the wall clock between the first and the last spawn
of the round: the budget is 33 zombies at round 10, one spawns immediately and
the remaining 32 are spaced by the delay (`_zm.gsc:3065-3066`).

Checks that a reviewer can rerun: `tools/startround_gap.py --check` (invariants,
exit code) and `python3 tools/test_roundtrip -k StartRound` (22 tests, no game,
no fastfile).

Independent witnesses that the model is the right one:

- `tools/lib/fixtures/save-v7-ccube-u-device-2026-11-10.json` — a real device
  capture of a round-2 run: `spawn_speed 8`, `spawn_delay 1.9`. The walked pair
  is (8, 1.900000); the jump pair would be (16, 1.805000).
- `tools/tomb_fixtures.py:113-115` already encoded
  `spawn_delay = 2 · 0.95^(round-1)` before this measurement existed.
- The two round-10 numbers (1.260499 / 1.197474) were published in
  `resume-sequence.md` §2 and are reproduced exactly.

## 4. What `level.zombie_move_speed` actually is

This is the finding that changes the reading of item 3. Within the 199
`patch_zm` scripts, `level.zombie_move_speed` is **written** in `_zm.gsc`
(904, 906, 909, 3504, 3506) and **read** in exactly two places, both in
`_zm_utility.gsc`:

```
set_run_speed()        rand = randomintrange( level.zombie_move_speed, level.zombie_move_speed + 35 )   # :216
set_run_speed_easy()   rand = randomintrange( level.zombie_move_speed, level.zombie_move_speed + 25 )   # :228
```

with `walk` for a roll ≤ 35, `run` for ≤ 70, `sprint` above (`:214-234`). The
value is therefore the **floor of a dice roll over the walk/run/sprint cycle**,
not a velocity in units per second. A zombie's actual `self.zombie_move_speed`
is the string the roll produced; nothing else consumes the level scalar.

Consequences, all visible in the table:

- Normal difficulty: the floor already exceeds 70 at round 9 (`startRound`) or
  round 10 (walked), so from round 10 on **every** zombie spawns sprinting in
  both paths — the one-step gap is inert. Rounds 2..9 are where it bites, e.g.
  round 5: 4/35 of the round's zombies would walk in a walked run and none in a
  jump run (they become sprinters at spawn).
- Easy difficulty: the roll window is ten values narrower, so the gap survives
  to round 18 — a 2/26 ≈ 7.7 pp shift from walk to run at round 10.

`zombie_speed_up()` (`_zm.gsc:3138-3170`, threaded when
`level.round_number < 10 || level.speed_change_max > 0`, `:2954-2955`) forces the
last survivors to sprint and does not read the level scalar at all.

## 5. What even a restored pair does not rebuild

`init_levelvars()` rebuilds the whole level state, so a jump launch also loses
anything a walked run accumulated outside the two scalars:

| State | Walked run at round N | Jump launch | Status |
|---|---|---|---|
| `level.first_round` | 0 (cleared after the first round wait, `_zm.gsc:3476`) | 1 (`:834`) | the mod sets it to 0 when `plan.round > 1` (`mod/_savequit_restore.gsc:231`); otherwise the round-1 intro vox replays (`round_one_up`, `:3324`) |
| `level.speed_change_max` / `_num` | whatever the map drove through `change_zombie_run_cycle()` (`_zm_utility.gsc:179-197`) | 0 / 0 (`_zm.gsc:927-928`) | inert on stock maps: no script in the extracted zones sets `level.speed_change_round`, so `init_zombie_run_cycle()` never leaves its fallback. Custom maps that use it are a **backlog** item, not a v1 one |
| `level.total_zombies_killed`, `level.zombie_total` | accumulated | 0 | recomputed per round by `round_spawning()` (`_zm.gsc:2926-2948`); the kill counter is HUD/stat only |
| `setroundsplayed`, per-player `rounds` / `weighted_rounds_played` | real history | N at load | stats only; already the mod's documented policy (`mod/_savequit_restore.gsc`, save-format stats rows) |
| `level.round_start_time`, `level.pro_tips_start_time` | current round | reset to 0 | the driver sets both at every round anyway (`_zm.gsc:3432`, `:3454`) |

The `zombie_vars` table itself is rebuilt by `init_levelvars()` from the same
difficulty column (`_zm.gsc:853-895`), so the delay is restored *on top of* a
fresh table default — hence the schema note "reapply before releasing the
initial-round hold".

## 6. Precision of the stored values

`decimal_text()` encodes three decimals (milliseconds) through a `+0.5`
integer rounding (`mod/_savequit_capture.gsc:152-180`). `spawn_speed` is an
integer multiple on stock maps, so it is exact; `spawn_delay` loses at most
0.5 ms per save (1.260499 → `1.260`). Repeated save/resume cycles round the same
value again rather than accumulating drift relative to the formula, because the
restored number is the one that is stored. 0.5 ms on a ≥1.1 s interval is 0.04 %
— not a v1 concern, and it is the price of the text encoding, not of the gap.

## 7. Decision record

- **v1 keeps the late-round route** (`level.round_number` assigned at restore,
  §1 route 2) and accepts no deviation on these two scalars: resume reads
  `spawn_speed` / `spawn_delay` from the save, and health/budget are recomputed
  by the spawner from the restored round number. `startRound` is *not* part of
  the shipped path.
- **Acceptance test** (in-game, once the injection point exists): after the
  reapply and before the spawner's first `wait(zombie_spawn_delay)`, the readback
  in `verify_player()` compares both scalars against the save and rolls back on
  mismatch. That check already exists (`mod/_savequit_restore.gsc:340`); what is
  missing is a run that proves it fires before the spawner.
- **If route 1 is ever needed** (a launch-time round, e.g. because a map seeds
  state in level init): the deviation is the §3 table — 5 % shorter spawn
  interval, one dice step. Judged acceptable at round ≥ 10 on normal difficulty
  (speed inert, 2.0 s over a 40.3 s spawn phase) and **not** acceptable as the
  primary route on easy difficulty or for rounds 2..9, where the walk/run mix
  visibly shifts. Route 1 must then reapply the two saved scalars anyway; it only
  saves the round number assignment.
- **Fallback for a save without those rows**: the same §3 numbers. It would
  only be reachable for saves written before the rows existed, and the load gate
  already refuses pre-v6 revisions for replay (`mod/_savequit_schema.gsc:replayable`),
  so no v1 save is in that state.
- **Out of scope, written down rather than coded**: `speed_change_*` replay for
  custom maps that define `level.speed_change_round`.

## 8. Next experiments

1. **Ordering.** Log `level.zombie_vars["zombie_spawn_delay"]` and
   `level.zombie_move_speed` at the first iteration of `round_spawning()` on a
   resumed round 10, next to the same lines from a walked round 10. Equal log
   lines settle both the reapply ordering and this report's fallback claim.
2. **Dice distribution.** On normal difficulty at round 10, record
   `self.zombie_move_speed` for the first ten spawns of a walked run and of a
   `startRound = 10` run: both must be `sprint`. Repeat at round 5, where the
   table predicts 4/35 walking versus 0/35.
3. **`zmDifficulty` default.** The setting comes from the gametype setting table
   (`getgametypesetting`, `_zm.gsc:901`), not from any extracted script, and the
   PC client exe is not present on this host. Until it is read from the binary or
   observed in game, both difficulty branches stay in the model — the wiring
   verdict does not depend on it, only the *fallback* judgement does.

## Unverified

- **`zmDifficulty` default** (0 = easy vs 1 = normal). No extracted script
  registers the default; `research/` never established it. §3 reports both.
- **`randomintrange` width.** `randomintrange( 0, 1 ) == 0` (`_zm.gsc:4132`) reads
  as an inclusive upper bound; `randomintrange( 0, players.size )` used as an
  array index (`_zm.gsc:3339`, `:5172`) reads as exclusive. The model computes
  both and asserts the saturation round is the same for 35 and 36 values; the
  per-round percentages would move by ≤ 1/36.
- **Map scripts outside `patch_zm` / `common_zm`.** Only those two zones were
  extracted here (199 + 10 scripts). A map FF could write or read
  `level.zombie_move_speed` or set `level.speed_change_round`; the "inert on
  stock maps" claim in §5 covers the extracted zones only.
- **Android guest.** The arithmetic is in script, so the same formula should
  hold on the port, but no runtime observation exists and the guest VM's
  `randomintrange`, `int()` and float formatting are not proven identical.
