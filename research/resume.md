# Resume: round lifecycle, injection point, spawn hold, gate release

The stock round lifecycle and where a resume is injected into it: the round driver, the injection seam, the startRound gap, holding zombie spawns while the choice panel is open, releasing the gate against stock invulnerable sequences, world-ready signals, and the Android round-gate and round-hook probes.

This file merges former standalone research documents, one part each. Section numbers carry the part letter (`§B.3` is section 3 of part B); a bare `§n` inside a part refers to that part. Short aliases defined in a part preamble (for example **AF**, **AL**) keep pointing at the part they name.

| Part | Former file | Subject |
|---|---|---|
| A | `resume-sequence.md` | Resume sequence in the PC T6 round driver |
| B | `resume-injection-point.md` | Resume injection point: the stock seam before the round spawner |
| C | `startround-gap.md` | The `startRound` reconstruction gap: spawn delay and run cycle |
| D | `zombie-spawn-hold.md` | Zombie spawn hold while the choice panel is open |
| E | `gate-release-stock-yield.md` | Window release vs. stock invulnerable sequences: yield or override |
| F | `world-ready-signal.md` | Android startup: can GSC observe “world ready”? |
| G | `round-gate-android.md` | Android round gate: Town runtime probe |
| H | `round-hook-attribution.md` | Round hook attribution verification (iteration 2) |

## Part A: Resume sequence in the PC T6 round driver


> **This document is the authority on the stock round lifecycle.** It supersedes
> the earlier standalone draft that lived in `research/engine-notes.md` under
> "Round lifecycle and consistent save point"; that draft is not merged and its
> promise of "future experiments" is closed here. `research/engine-notes.md` is
> reserved for structures, the builtin table and persistence candidates.

### Evidence and scope

Static analysis, 2026-10-29. `Z` below means the **5,425-line PC**
`source/patch_zm/maps/mp/zombies/_zm.gsc` in the supplied task artifact root:
`<WORKTREE>/artifacts/gsc-sources-v2/`.
`A` means its matching `assembly/patch_zm/maps/mp/zombies/_zm.gscasm`.
Local read-only evidence copies are in ignored `artifacts/resume-sequence/`.
Line references refer to these exact files, not the public comparison dump.

| Artifact | SHA-256 |
|---|---|
| Source `Z` | `eecd7660136b90c904ec25ae6dd4d01a1b96feb0e5aa1a497fe003d6e2e4f0ce` |
| Assembly `A` | `ad4c953113cf5ec1ab2f21d64f5ac929275b12e2630617e45d7ab69a209c106f` |
| Extracted bytecode | `ae9fa4952fbd43353a91eb75236d403ac0454163460670dacb88d00456391ddf` |
| Input `patch_zm.ff` (producer manifest) | `f5a27345a61de5fabd735f45f05b127e95ad9a488619bd7fbc96ac14c5ab4d47` |

No game was launched, no install/profile was modified, and no native REA session
was needed to read the supplied source/disassembly. This establishes PC script
control flow, not Android/Wii U parity or the runtime ordering of mod entrypoints.
The current checkout has no `research/engine-notes.md`; this report supersedes
round-lifecycle guesses without claiming to edit that absent file.

### A.1 The startup gate

**Corrections:** `init_levelvars()` does not wait on the gate. It starts
`init_player_levelvars()` as a thread at Z:900; the latter waits at Z:933.
Z:1130 is `flag_init`, not `flag_set`.

The order visible in this file is:

1. `init()` calls `init_levelvars()` (Z:122), then `init_flags()` (125).
   Thus round-derived initialization runs before the gate is initialized.
2. `init_flags()` initializes `start_zombie_round_logic` (1130), then other
   flags including `spawn_zombies` with initial value 1 (1135).
3. `init()` launches `post_all_players_connected()` (170), which blocks at
   its gate wait (552–554), and later `onallplayersready()` (190).
4. `onallplayersready()` waits for connected/playing players (291–308), calls
   `setinitialplayersconnected()` (310), and branches:
   - Normal solo: sets `solo_game`, clears lives and selects the default
     last-stand pistol (324–332); sets `initial_players_connected` (335);
     waits for textures (337–338); threads `start_zombie_logic_in_x_sec(3.0)`
     (340); runs intro fade (343).
   - Bot-enabled case: threads `add_bots()` and sets initial-connected (315–319).
5. `start_zombie_logic_in_x_sec()` waits the supplied duration then **sets**
   the gate (346–350). `add_bots()` instead waits for host, waits four seconds,
   spawns a bot, waits for two players, unfreezes controls, then **sets** it
   (488–513). These are alternative producers, not three sequential setters.
6. After the gate, `post_all_players_connected()` launches the round-end
   monitor and, if `!level.zombie_anim_intro` and the pointer exists, threads
   `level._round_start_func` (558–564). The pointer's assignment and the
   animation-intro alternate launch route are not established by this file.

Other consumers include `startunitriggers()` (200–203, accepts either startup
flag), `zombie_intro_screen()` (1240–1242), `player_monitor_time_played()`
(1656–1661), and `setup_player_navcard_hud()` (5317–5320). This is a multi-system
gate, not a world pause.

Comparison-only helper evidence: public dump
`artifacts/gsc/public/t6-scripts/ZM/Core/common_scripts/utility.gsc`,
`flag_init` 672–704 defaults the flag to 0, `flag_set` 706–712 stores 1 and
notifies, `flag_wait` 731–737 waits while false. This helper body has **not**
been independently matched to extracted bytecode here. A:1033–1043 confirms
the timer setter; A:3850 onward confirms the initializer calls in `init_flags`.

**Intervention conclusion (control-flow inference):** replacing/wrapping the
normal producer so it waits for restoration before its Z:349 `flag_set` can
hold the gate-dependent startup path. Merely declining to set it in an addon
cannot do so: the original timer still sets it. Clearing it after notification
cannot undo awakened work. Avoid pre-initializing it before Z:125, which runs
its own initialization. Preserve `initial_players_connected` and normal player
setup; restore after player/map readiness, before releasing the held producer.

**Can a mod.ff addon install this early enough?** Not proved. Z contains no
mod-loader entrypoint. Fastfile availability does not prove execution order or
replacement precedence. A concrete alternative hook exists *inside* the round
driver: `round_think()` synchronously calls `level.initial_round_wait_func`
(Z:3400–3401) before the loop and spawner. It can hold round spawning if
installed before that call, but it runs after the startup gate and does not
pause every subsystem. Preserve any map-provided callback rather than silently
replacing it. See the three experiments below.

### A.2 Fast-forward and the meaning of round 10

`init_levelvars()` reads the **gametype setting** `startRound` into
`level.start_round`, copies it into `level.round_number`, and sets starting
points to round × 500 (Z:835–839). A:2684–2694 confirms the setting call and
both assignments. Assigning either field *before* this function loses the
assignment. Setting an arbitrary dvar named `startRound` is not a demonstrated
substitute: this call reads a gametype setting, not `getdvar`.

| Quantity | Reconstruction and evidence |
|---|---|
| Health | `round_spawning()` calls `ai_calculate_health(level.round_number)` (2919). That function resets to base health then loops 2..N, adding 100 before round 10 and 10% with integer rounding from round 10, with overflow protection (3566–3586; defaults 860–862). It replays arithmetic, not earlier playable rounds. Default health at N=10 is 1,045. |
| Initial speed scalar | Difficulty selects N × 2 or N × 8 (901–906); N=1 overrides to 1 (908–909). These are level scalars, not proof of each spawned actor's animation speed. Late-round acceleration also exists in `zombie_speed_up()` (3138–3170), launched conditionally at 2954–2955. |
| Initial spawn delay | Base 2 seconds (863); for N>1, loop **1..N inclusive** applies ×0.95 while above 0.08, otherwise corrects values below 0.08 (908–925). The clamp is not an immediate `max(0.08, product)`. A:3075–3119, labels `loc_A2D7` through `loc_A332`, confirms inclusive comparison, multiplication, and increment/back-edge. |
| Spawn budget | `round_spawning()` derives a multiplier from N/5 with minimum 1, adds N×0.15 scaling at N>=10, then adjusts max for player count (2926–2940). It calls `level.max_zombie_func(max)` (2942–2948), defaulting to `default_max_zombie_func`, which applies early-round factors (2872–2893). Custom map callback and existing kill-counter total can override the default result (2942–2947). |

**Important counterexample to exact equivalence:** normal end-of-round logic
reduces delay once (3496–3501), computes speed using the **completed** round
(3503–3506), then increments the round (3508). Starting from round 1, the
beginning of round 10 therefore has nine delay reductions and the transition
speed scalar 9×multiplier; starting directly at 10 has ten reductions and
10×multiplier. For default settings these delays are approximately 1.260499 and
1.197474 seconds respectively. Assembly `loc_F052` → `loc_F085` confirms speed
assignment precedes `OP_Inc round_number`; this is not decompiler reordering.
Consequently startRound gives a genuine round-10 health/budget calculation,
but does not reproduce every progression-derived value. Save the actual delay
and speed scalar and restore them, rather than assuming N reconstructs all state.
`level.first_round` is also reset to 1 on initialization (834) and only cleared
after round wait (3476); retaining its cold-start semantics must be deliberate.

**Measured and decided 2026-11-14** (`research/resume.md` (part C), task
`t_c7f4c02e`): the difference is exactly one step of each, the "transition speed
scalar" is the floor of the walk/run/sprint dice roll rather than a velocity, and
its one-step gap is inert from round 10 on normal difficulty. The shipped route
assigns `level.round_number` late instead of launching at round N, so v1 carries
no tolerance; this section keeps owning *when* a resume injects.

**How to supply N:** the verified input is the gametype setting *before* Z:835.
No `setgametypesetting` call exists in the supplied v2 extracted source corpus;
its GSC availability, command syntax and allowed startRound range are not
proved here. Two explicit integration routes follow from the script:

- With a verified early settings API, set the gametype setting before
  `init_levelvars()` reads it. This still needs the loader/API experiment below.
- With a verified `_zm.gsc` replacement, replace the RHS at Z:835 with a
  validated mod-owned saved-round input, then let 836 onward run normally.
  This is an explicit script change, not an existing override hook.

A late hook can set `round_number` but must also restore/recalculate affected
fields; changing just the HUD round is insufficient (835–925, 2919–2955).
Do not rerun all `init_levelvars()` after restoring players: it clears arrays,
counts and other state (844–853).

### A.3 Save boundary and restore boundary

The default driver is `round_start()` (Z:3219–3266): prestart callback or delay
(3225–3235), base health (3237), optional game delay (3246–3247),
`begin_spawning` flag (3249), default spawn/wait/think pointers if absent
(3251–3263), then threaded think (3265).

`round_think()` performs this exact order:

1. On non-restart entry, synchronous initial-wait callback (3400–3401),
   player unfreeze/stat updates (3403–3419), then rounds-played (3422).
2. Each loop sets barrier cap and timers (3426–3433), custom round-change
   callback or music and `round_one_up()` (3435–3441), powerup round-start
   (3443), barrier reward reset (3445), and threaded survivor grenade award
   unless headshots-only/restart (3447–3448).
3. Sets round start time (3454), waits for an active spawn location (3456–3457),
   **threads the spawner** (3459), then notifies `start_of_round` (3460).
   Recording and zone bookkeeping follow (3461–3470), then the optional
   synchronous start callback (3472–3473).
4. Calls the selected round-wait callback synchronously (3475), clears
   `first_round` (3476), then notifies `end_of_round` (3477).
5. Starts end music, uploads stats, calls custom end logic (3478–3482),
   launches conditional revival/respawn (3486–3492), threads per-player
   persistent-upgrade round-end handling (3495), updates delay and speed
   (3496–3506), increments/clamps round to 255 (3508–3511), updates stats
   (3513–3524), checks quick revive (3526).
6. Calls `round_over()` (3527): records distance/zones and round end, then
   waits `zombie_between_round_time` (3358–3386, default 10 at 872).
   Notifies `between_round_over` (3528), clears restart (3529), loops back
   to the next round's setup and spawner.

A:12156 onward (`loc_EEF0`) confirms threaded spawner before `OP_Notify`;
A:12215 onward (`loc_EF61`) confirms synchronous wait before end notification;
A:12346 onward (`loc_F085`) confirms increment before round-over wait and
`between_round_over`. Labels are disassembler code-position labels, not native
PC/Android addresses.

**What end-of-round guarantees:** default `round_wait()` first waits one second,
then in the non-dog branch returns when no current zombies, no remaining spawn
budget and no intermission remain (Z:3705, 3718–3728). But `end_round_wait` can
force an early return (3730–3731); ghost-round callback, dog logic and a custom
`round_wait_func` change the condition (3707–3725, 3475). Validate the predicate
for a solo v1 save; the notification alone is not proof of an empty world.
The notification terminates default spawning and speed-up threads through their
`endon("end_of_round")` registrations (2898–2900, 3143–3145). There is no
unconditional corpse/world cleanup barrier around these notifications; the
visible `clear_all_corpses()` is in the actor-capacity spawn wait (2965–2968).

**Can scripts listen?** Yes: the driver itself uses
`level waittill("end_of_round")` in `round_end_monitor()` (4519–4527).
Extracted `_zm_pers_upgrades.gsc`:384,647,673 waits on `start_of_round`, and
`_zm_ai_dogs.gsc`:320 waits on `between_round_over`. Listeners must be armed
before notification. Listening does not hold the emitting driver or join other
listeners; no such handshake appears at Z:3460/3477/3528.

**Coherent serialization contract (design derived from this order):** use a
synchronous hold in the driver after end processing and after increment, before
next-round setup. A replacement can place it immediately before `round_over()`
(Z:3527), with explicit completion acknowledgements for state-changing threaded
callbacks relevant to the schema. Capture target round N=the incremented round,
actual speed/delay, player and supported map state. Freeze player interaction
while capturing. A simple end notification listener may capture a *pre-end*
snapshot, but must label next round as min(completed+1,255), define how pending
end effects are normalized, and cannot claim a post-transition atomic snapshot.
`between_round_over` is later but still provides no synchronous hold.

**Coherent restoration:** hold before next-round setup/spawn, e.g. in the
synchronous initial-wait callback (3400–3401), restore map/player state after
readiness, and restore round-derived values before returning. Round-start
powerup resets and grenade awards occur afterward (3443–3448), so normalize
saved inventory to that pre-setup contract or add a second synchronous hook
immediately before Z:3459 to apply exact final inventory. Neither
`start_of_round` nor `round_start_custom_func` is early enough to guarantee
restoration before the spawner: both follow Z:3459. Holding the initial gate
also requires checking post-gate initialization that could overwrite fields
(e.g. base health reset at 3237); the initial-wait callback runs after that reset.

### Unverified

The script questions are answered above; executable installation remains partial.
Next three bounded experiments, in order:

1. **Loader and gate:** on one explicitly planned PC solo test, log addon entry,
   `_zm::init` before 122/125, setter before 349, `_round_start_func` assignment
   and call, and initial-wait entry. Verify replacement asset precedence from
   `mod.ff`, with a held producer and a release handshake. Success: no round
   spawner before release, player readiness remains reachable. Trace the
   animation-intro path on the selected stock map as well.
2. **Settings and parity of scalars:** prove the concrete supported settings
   setter and accepted values via builtin/command evidence or instrumented
   logs; read back `getgametypesetting("startRound")` before 835. Compare a
   direct start at 10 with nine normal transitions: health, budget, speed,
   delay, first-round/map special scheduling. Do not assume a dvar alias.
3. **Snapshot handshake:** instrument default end wait, end callbacks and their
   completion, 3508, save hold, initial-wait hold, grenade award and 3459.
   Save/reload one supported map with non-default inventory and an opened
   door. Success: exactly one first spawner, matching snapshot fields after
   start setup, and no pending callback overwrites. Repeat separately on
   Android before making any parity claim.

### Concrete mod resume sequence

This is an implementation sequence using the proven driver positions, conditional
on experiment 1 establishing installation. It is not a tested addon recipe.

1. On save request, arm a one-shot synchronous end-transition hold for the next
   naturally completed solo round; reject forced/non-empty completion (3705–3733).
2. Let the normal end bookkeeping run; acknowledge relevant threaded mutations,
   freeze interaction, and hold before Z:3527. Serialize the incremented target
   round plus actual derived/player/map fields under the pre-round-setup contract
   above. Persist successfully before quitting.
3. Load the same supported map with the mod's driver intervention installed.
   Supply N before Z:835 via a proven settings API or explicit RHS replacement;
   retain normal initialization. Install/preserve a chained initial-wait callback
   before Z:3400. If the broad startup gate is needed, replace its timer producer
   with a readiness/restore handshake instead of racing a flag clear.
4. Allow required player/map initialization. Release the broad gate only when
   its consumers can safely run; keep the synchronous initial-wait hook held.
   At that hook restore supported map state and player state, N and saved
   speed/delay, with readiness acknowledgements. Health is recomputed at 2919;
   budget is computed at 2947, subject to the map callback.
5. Return from initial-wait, run normal round-start preparation once. Apply any
   exact inventory correction at a synchronous pre-spawner hook before 3459,
   after relevant grenade-award completion. Release that hook and player hold.
6. Let the original spawner launch exactly once (3459). Use `start_of_round`
   (3460) for observation/validation only. Do not manually notify it or simulate
   earlier rounds to advance the counter.

## Part B: Resume injection point: the stock seam before the round spawner


2026-11-14, task `t_8565ac16`. Offline analysis of the **PC x86** scripts, plus
the Android runtime observation already on file. No game launch, no device, no
install or profile write in this task. This file owns the *injection point*
claim; it does not own the round lifecycle (`resume.md` (part A)) nor the
candidate ranking (`resume.md` (part D)), and it does not re-litigate them.

Supersedes the open item 2 of `notes/STATUS.md` ("Prove the resume injection
point: before the spawner, not on `start_of_round`").

### B.0 Verdict

**`level.initial_round_wait_func` is the only stock point that runs before the
round spawner and that a mod can occupy.** It is a *synchronous* call inside
`round_think()` at `_zm.gsc:3400-3401`; the spawner is a *thread* created
sixteen statements later, at `_zm.gsc:3459`, and `start_of_round` is notified
right after it (`:3460`). A hook on the notification is therefore too late by
construction, and the two candidates named on the card are dead ends:

| Candidate on the card | What it really is | Why it cannot hold the spawner |
|---|---|---|
| the `wait` at `_zm.gsc:933` | `flag_wait( "start_zombie_round_logic" )` in `init_player_levelvars()`, threaded from `:900` | waits for the *startup* flag, not for the spawner; the round driver never waits on it |
| the gate at `_zm.gsc:1130` | `flag_init( "start_zombie_round_logic" )` in `init_flags()` (declaration, value 0) | declaration only; six waiters in the tree, none in `round_think` / `round_start` / `round_spawning` |

The proof is executable: `tools/check_resume_seam.py` re-checks seven
invariants on an extracted `patch_zm` tree and refuses to run on any tree other
than the pinned one. Evidence: [evidence/resume-injection/seam.txt](evidence/resume-injection/seam.txt).

### B.1 Artifact identity

Re-extracted for this task from the game's own fastfile on this host
(`tools/gsc_sources.py`, Unlinker v0.34.0 + gsc-tool 1.6.2.364). Every digest
below matches the table in `resume.md` (part A) §Evidence, so the line numbers
here are the same artifact and not a different dump.

| Artifact | SHA-256 |
|---|---|
| `patch_zm.ff` (input) | `f5a27345a61de5fabd735f45f05b127e95ad9a488619bd7fbc96ac14c5ab4d47` |
| `source/…/zombies/_zm.gsc` (5,425 lines) | `eecd7660136b90c904ec25ae6dd4d01a1b96feb0e5aa1a497fe003d6e2e4f0ce` |
| `assembly/…/zombies/_zm.gscasm` (19,049 lines) | `ad4c953113cf5ec1ab2f21d64f5ac929275b12e2630617e45d7ab69a209c106f` |
| `raw/…/zombies/_zm.gsc` (extracted bytecode) | `ae9fa4952fbd43353a91eb75236d403ac0454163460670dacb88d00456391ddf` |

199 scripts extracted, 0 errors (`artifacts/gsc-sources/manifest.json`).

### B.2 The exact ordering, in source and in opcodes

`round_start()` (`_zm.gsc:3219-3266`) is the driver entry: optional prestart
callback or a 2 s wait (`:3225-3235`), health reset to the base value (`:3237`),
`begin_spawning` (`:3249`), default pointers if absent (`:3251-3263`), then
`level thread [[ level.round_think_func ]]()` (`:3265`).

Inside `round_think( restart )` (`:3388`):

```text
3396    level endon( "end_round_think" );
3398    if ( !( isdefined( restart ) && restart ) )
3400        if ( isdefined( level.initial_round_wait_func ) )
3401            [[ level.initial_round_wait_func ]]();      <- the seam, synchronous
...
3424    for (;;)                                            <- the per-round loop
3454        level.round_start_time = gettime();
3456        while ( level.zombie_spawn_locations.size <= 0 ) wait 0.1;
3459        level thread [[ level.round_spawn_func ]]();    <- the spawner
3460        level notify( "start_of_round" );                <- observation only
```

The disassembly says the same thing at the same sites:

```text
11968   OP_EvalFieldVariable initial_round_wait_func
11969   OP_ScriptFunctionCallPointer 0                      <- called, not threaded
...
12160   OP_EvalFieldVariable round_spawn_func
12161   OP_ScriptMethodThreadCallPointer 0                  <- threaded
12164   OP_GetString "start_of_round"
12166   OP_Notify
```

Corpus-wide, on the whole extracted `patch_zm` tree (199 scripts):

- one and only one reader of the field — `_zm.gsc:3400-3401`;
- **no stock assignment** to it: the seam is free for a mod or a map script;
- one and only one spawner thread — `_zm.gsc:3459`;
- one and only one `start_of_round` notification — `_zm.gsc:3460`.

That last pair is what makes the claim structural rather than anecdotal: no
other code path in the tree reaches the round spawner, so "before the spawner"
and "before line 3459 in this thread" are the same statement.

### B.3 What the seam does and does not control

Semantics, all from the same file:

- **Once per driver invocation, not once per round.** The call sits above the
  `for (;;)` loop, so it runs on the first round only. Rounds 2..N reach `:3459`
  without it. A resume therefore restores *at load*, not between rounds — which
  is what v1 needs, and why the inter-round save uses the other seam
  (`between_round_over`, `:3527-3528`).
- **Skipped when `restart` is truthy.** The only caller that passes 1 is
  `_zm_game_module.gsc:248`, in `wait_for_team_death_and_round_end()` — the
  two-team Grief reset. Solo never takes it; a restore must not rely on the
  gate in a level that came through it.
- **It runs after the driver's own health reset.** `round_start` sets
  `level.zombie_health` to the base value at `:3237`, before the callback. A
  write of a saved health value there would be pointless anyway: `round_spawning`
  calls `ai_calculate_health( level.round_number )` at `:2919`, which recomputes
  and overwrites it (`:3566-3586`).
- **What survives the callback.** The spawner derives health (`:2919`) and the
  spawn budget (`:2926-2948`) from `level.round_number`, and reads
  `level.zombie_move_speed` and `level.zombie_vars["zombie_spawn_delay"]` as
  fields set once in `init_levelvars` (`:896-925`, `:908-925`). So a restore
  writes the round number plus the saved speed and delay, and lets the spawner
  compute health and budget — exactly the split the Android run measured
  (`health 1045` after `round_number = 10`, but `speed 1 / delay 2` when the
  scalars were not restored).
- **The player exists.** The gate is entered from `round_think`, after
  `post_all_players_connected` and after `onallplayersready`; `_savequit_main`
  reads `player.origin` there, and the Android probe entered at t=2050 ms with a
  live player.
- **Holding it holds the intro blackscreen too.** The stock map callback this
  seam chains is often a blackscreen wait, which is why the mod asks its
  question *before* calling the map's callback (`_savequit_main.gsc:116-118`).

### B.4 The mod occupies it correctly (offline)

`_savequit_main::arm()` chains and never replaces
(`mod/_savequit_main.gsc:64-65`), `sq_map_start_hold()` calls the map's own
callback first and then `integration::map_start()` (`:116-118`), and
`sq_gate_rechain()` keeps the gate on top when a loose script assigns the field
after our `init()` (DLC5 `zzz_protoround` on nine maps, `:190-209`).

Verified in this task:

- `tools/check_resume_seam.py` → every invariant PASS on the pinned tree
  (I1..I7, see the evidence file);
- `tools/lib/gate_rechain_tests.py` + `tools/lib/provider_tests.py` → 60 tests
  green (real `arm()`, `sq_gate_rechain()`, `sq_map_start_hold()`, real
  provider/HUD/store, mocked map callbacks);
- `tools/build_mod.sh --compile-gsc` → `mod.ff` + `mod.iwd`, exit 0.

The full `tools/test_roundtrip` cannot run as-is on this host: the offline
fixtures for the craftables/prison/world ops read extracted stock trees under
`artifacts/` that are gitignored and absent here. Those modules failed with
`ENOENT` before touching this task's claim; the count is in
`tools/lib/gsc_testkit.py::stock_oracle_missing`, which skips only the two
`STOCK_ORACLE_OPS`. Re-extracting those trees is a separate job, not evidence
against the seam.

### B.5 What is proven, and what is not

Proven:

1. **Statics (PC x86, bytecode + source):** the seam is a synchronous call
   inside the only driver thread that reaches the only round spawner, and it
   precedes that spawner and the `start_of_round` notification.
2. **Runtime (Android aarch64, Town, 2026-10-29):** a custom callback on that
   field is entered at t=2050 ms, held to t=27450 ms with **0 axis actors**, and
   the first `start_of_round` arrives at t=35700 ms, after release
   (`resume.md` (part G), `evidence/android-gate/markers.log`). That run used
   a bare probe script, not this mod.
3. **Offline:** the mod's chaining, re-chaining and restore-call order, and its
   compilation.

Not proven (and not claimed):

- the **mod's** gate — panel, then map callback, then restore — observed at
  runtime on PC or on the port; nothing has logged `sq_map_start_hold` entry
  against a first-actor sample yet;
- the **order between our `init()` and a later loose script's assignment** with
  the real loader and the real mod (the re-chain is modelled, not observed);
- that a restore of the saved scalars inside the gate reproduces a naturally
  progressed round (`resume.md` (part G) §Unverified 2);
- Android/PC parity of any of the above.

### B.6 Next three experiments, in order

1. **PC solo, 15 minutes, one map.** Install the built mod, launch TranZit solo
   with a save, and log at gate entry, gate exit, first `start_of_round`, and
   `getaiarray( "axis" ).size` at each. Success: the gate line precedes the
   first actor sample, no actor exists before release, exactly one
   `start_of_round`, and the restored round appears in the tally.
2. **Same on the port (Town), with the shipped build.** Same markers through
   `logprint` into `mods/<mod>/games_mp.log`, plus the 60 s panel-open check
   already specified in `resume.md` §D.5.1. Success: identical
   ordering, no zombie and no damage while the panel is open.
3. **A DLC5 map with `zzz_protoround`.** Success: `sq_gate|rechained|1` appears
   before the gate line, the panel still opens before round 1, and protoround's
   waiter runs inside the gate (its blackscreen wait does not swallow ours).

If experiment 1 fails, the failure is in the loader/init ordering, not in the
seam: the seam itself is settled by §2 and cannot move.

### How to re-run

```sh
# 1. extract once (needs the game data read-only; output is gitignored)
OAT_UNLINKER=$HOME/.local/share/t6-savequit/tools/oat/Unlinker \
GSC_TOOL=$HOME/.local/share/t6-savequit/tools/gsc/gsc-tool \
  tools/gsc_sources.py <BO2>/zone/all/patch_zm.ff

# 2. check the invariants (exit 0 pass, 1 fail, 77 tree absent/other digest)
tools/check_resume_seam.py --report

# 3. regenerate the committed evidence
tools/collect_resume_seam_evidence.sh > research/evidence/resume-injection/seam.txt
```

Host note: neither Unlinker nor gsc-tool was installed on this machine when the
task started. Both were installed to the paths `research/tooling.md` documents
(`$HOME/.local/share/t6-savequit/tools/{oat,gsc}`) from the 0.34.0 / 1.6.2.364
release archives whose SHA-256 that file records, and the reported versions
match. Without them the extraction — and therefore any re-verification of a
stock GSC claim — is impossible.

## Part C: The `startRound` reconstruction gap: spawn delay and run cycle


Measured and decided 2026-11-14 (task `t_c7f4c02e`), closing item 3 of
[notes/STATUS.md](../notes/STATUS.md) "Resume: two real limits found in
`_zm.gsc`".

Scope of the evidence: the **PC x86 T6** scripts, `patch_zm.ff` and
`common_zm.ff`, extracted with OAT Unlinker 0.34.0 and decompiled with
gsc-tool 1.6.2.364 (method and tool hashes: [gsc-sources.md](gsc-sources.md#part-a-t6-zombies-gsc-sources)).
Line numbers are those of the 5,425-line `_zm.gsc` decompilation. Nothing here
was measured on the Android guest, whose script corpus is the same Wii U one but
whose runtime is a recompilation.

`research/resume.md` §A.2 remains the owner of *when* a resume injects;
this file owns *what the reconstruction gets wrong and whether that is
acceptable*.

### C.1 Verdict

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
   setting at N (`research/resume.md` §A.2). This is the route with the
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

### C.2 Why the two paths differ (exact stock code)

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

### C.3 Measurements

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
  `resume.md` §A.2 and are reproduced exactly.

### C.4 What `level.zombie_move_speed` actually is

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

### C.5 What even a restored pair does not rebuild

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

### C.6 Precision of the stored values

`decimal_text()` encodes three decimals (milliseconds) through a `+0.5`
integer rounding (`mod/_savequit_capture.gsc:152-180`). `spawn_speed` is an
integer multiple on stock maps, so it is exact; `spawn_delay` loses at most
0.5 ms per save (1.260499 → `1.260`). Repeated save/resume cycles round the same
value again rather than accumulating drift relative to the formula, because the
restored number is the one that is stored. 0.5 ms on a ≥1.1 s interval is 0.04 %
— not a v1 concern, and it is the price of the text encoding, not of the gap.

### C.7 Decision record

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

### C.8 Next experiments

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

### Unverified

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

## Part D: Zombie spawn hold while the choice panel is open


2026-11-06, task `t_b5c89cce`. Offline research: no device, no game launch,
no deployment. Design input for the parked card
`t_5146ca8e`. That card stays parked and is not modified here.

Every claim about stock behaviour comes from the **PC x86** decompiled
GSC listed below. The Android port loads the same T6 PC bytecode
(`research/t6requiem-port.md` (part F)). That shares the scripts, not the engine:
any claim about Android behaviour cites Android evidence or sits in §5.

| Short | Path (repo-relative, gitignored `artifacts/`) | SHA-256 (prefix) |
|---|---|---|
| `Z` | `artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/zombies/_zm.gsc` | `eecd7660136b` |
| `GT` | `…/patch_zm/maps/mp/gametypes_zm/_zm_gametype.gsc` | `ebd151a6d98b` |
| `HM` | `…/patch_zm/maps/mp/gametypes_zm/_hostmigration.gsc` | `97ce05a11a2b` |
| `CU` | `…/patch_zm/common_scripts/utility.gsc` | `8eedb1f5ab1a` |
| `AB` | `…/patch_zm/maps/mp/zombies/_zm_ai_basic.gsc` | `7f61dc9c6aa4` |
| `DG` | `…/patch_zm/maps/mp/zombies/_zm_ai_dogs.gsc` | `dadfb3c467a2` |
| `ZP` | `…/patch_zm/maps/mp/zombies/_zm_perks.gsc` | `031034049434` |
| `TC` | `artifacts/deployed-replay-transit/source/zm_transit_patch/maps/mp/zm_transit_classic.gsc` | `d95115446e2b` |
| `TU` | `…/zm_transit_patch/maps/mp/zm_transit_utility.gsc` | `a789d677009a` |
| `TS` | `…/zm_transit_patch/maps/mp/gametypes_zm/zstandard.gsc` | `6747722df3c0` |
| `SC` | `…/zm_transit_patch/maps/mp/zombies/_zm_ai_screecher.gsc` | `03604802d58c` |
| `BG` | `artifacts/map-compatibility/source/zm_buried_patch/maps/mp/zombies/_zm_ai_ghost.gsc` | `4139851c87f7` |
| `PR` | `artifacts/dlc5/iwd/mods/dlc5/scripts/zm/zzz_protoround.gsc` | `e668ba53216c` |

Mod line numbers refer to `main` at `58f0d9a`.

### D.0 Verdict

**On current `main`, `start_zombie_round_logic` is the wrong lever, and the
round spawner is already held while the choice panel is open.**

- The round driver does not wait on that flag. It is started by the gametype
  (`GT:844-848`, `TS:44`). It pauses only in `round_start` (`Z:3225-3234`),
  then in the synchronous `level.initial_round_wait_func` (`Z:3400-3401`).
  It threads the spawner later (`Z:3459`).
- Since 2026-11-03 (commits `7993fbc`, `04b6dd2`, `4fda1b7`), the choice panel
  lives inside that callback: `sq_map_start_hold` calls `hold_choice()`
  (`mod/_savequit_main.gsc:88`), which loops until a choice is made or 90 s
  pass (`mod/_savequit_provider.gsc:27-31,156-164`). While that loop runs,
  `round_think` cannot reach `Z:3459`.
- The user's complaint (card created 2026-11-01 19:13) dates from the async
  deferred panel. That panel opened *after* the gate and the restore
  (`9c7effe`, 2026-11-01 19:10, "Close restored startup choice after ten
  seconds"; described in `research/input-and-quit.md` (part A) §"deferred in-world
  choice"). The round spawner was already running at that point. The parked
  card's "10 s" and "30-60 s" figures predate the current 90 s gate deadline.
- Two exposures remain. Neither one is the round spawner:
  1. **Map actors spawned outside the round driver.** Example: the TranZit
     inert zombies (`TC:95,409-434`), which wake on proximity, sprint or gunfire
     (`AB:376-418`). The gate's invulnerability already covers them
     (`mod/_savequit_main.gsc:74-80`, commit `ec66bf6`).
  2. **Gate bypass.** If a later loose script overwrites
     `level.initial_round_wait_func` without chaining it (`PR:10` does exactly
     that on nine DLC5 maps), `sq_map_start_hold` never runs. `rt.entered`
     then stays 0, so `intent_decidable()` stays true
     (`mod/_savequit_integration.gsc:187-193`). The in-world entry can then
     open the **choice** panel mid-round (`mod/_savequit_provider.gsc:86-91`),
     with the spawner running.

Recommendation: no new spawn hold for the startup panel. Close the bypass
hole on the provider side (§4 D2). The `spawn_zombies` hold (C2) is kept as a
designed, switched-off option for any surface open while the spawner runs.

### D.1 Producers of `start_zombie_round_logic` (PC x86 stock tree)

Declared once: `flag_init("start_zombie_round_logic")` at `Z:1130`, in
`init_flags()` (`Z:1127-1135`), which is called from `init()` at `Z:125`.

| # | Producer | Where | When / condition |
|---|---|---|---|
| P1 | `start_zombie_logic_in_x_sec(3.0)` → `flag_set` | thread at `Z:340`, body `Z:346-350` | In `onallplayersready()` (`Z:279`, threaded at `Z:190`). Runs once every expected player is connected and playing (`Z:291-307`), in the non-bot branch (`Z:320-341`). It first sets `solo_game` (`Z:326`) and `initial_players_connected` (`Z:335`), then waits for `aretexturesloaded()` (`Z:337-338`), then 3 s. No condition on the mod, no function pointer, no `level.*` indirection. |
| P2 | `add_bots()` → `flag_set` | `Z:488-514`, flag at `Z:513` | Only when `getnumconnectedplayers()==1` and `scr_zm_enable_bots==1` (`Z:315-318`). The dvar defaults to `"0"` (`Z:953-954`). Not a normal solo path. |

No other `flag_set("start_zombie_round_logic")` exists in the inspected
trees: the PC core above, the TranZit tree, the map-compatibility trees for
Nuketown, Die Rise, Mob, Buried, Origins and the TranZit DR patch, and the
DLC5 extraction trees. The only hits are the `_zm.gsc` copies at :349/:513.

The flag helpers are plain script (`CU:706-713` set, `CU:733-738` wait,
`CU:760-771` clear). `flag_set` writes `level.flag[name]=1` and notifies.
`flag_wait` loops `while (!level.flag[name]) level waittill(name)`. A waiter
re-checks the value after every notify.

**What waits on it.** None of these waiters spawns a round zombie:

- `post_all_players_connected` (`Z:551-564`): `round_end_monitor`, and
  `_round_start_func` only when `!zombie_anim_intro`. No inspected tree
  assigns `_round_start_func`; `Z:563` is its only reader.
- Unitriggers (`Z:200-204`), `init_player_levelvars` (`Z:931-933`, starting
  score), intro, time played, sidequest and navcard (`Z:1242,1661,5185,5319`).
- Perks: `turn_revive_on` `ZP:1042`, `vending_trigger_think` `ZP:1664`.
- Power `standard_powered_items` (`_zm_power.gsc:56`), traps `trap_init`
  (`_zm_traps.gsc:158`), powerups (`_zm_powerups.gsc:154,386`), box FX
  (`_zm_magicbox.gsc:349`), buildable unitriggers (`_zm_buildables.gsc:1259`).
- Gametype: `round_logic` (encounters, `GT:462-467`), the full-screen overlay
  (`GT:939-960`, 25 s timeout at `GT:955`), `wait_for_players` (`GT:1874-1881`).
- Buried ghosts (`BG:2348`).

**If nobody sets it:** perks never turn on and unitriggers never start, so
nothing can be bought or built. Powered items and powerups stay inert. The
gametype overlay waits its full 25 s. Meanwhile the round driver keeps going:
round 1 spawns, because the spawner does not depend on this flag. The mod
itself never waits on it. `mod/_savequit_main.gsc:52` saves the previous
callback, and a grep of `mod/` finds no waiter.

Two stale citations get corrected here:

- `notes/HANDOFF.md:163` places "a hold before the first spawn" at
  `_zm.gsc:933`. That line is in `init_player_levelvars` (`Z:931`), which sets
  up the starting score.
- The parked card's "the round driver waits for a flag before the first spawn"
  does not hold for this tree.

**Android evidence (aarch64 port, Town).** `research/resume.md:1780-1786`:

- The callback is entered at 2050 ms.
- `flag_wait("start_zombie_round_logic")` returns at 3850 ms *while the
  callback is still held*.
- At release (27450 ms) there are 0 axis actors. The first `start_of_round`
  comes after.

So on the port, the flag is set during the gate and the spawner still waits
for the callback.

**Round-driver chain** (the part that does gate spawning):

| Step | Location |
|---|---|
| Gametype starts the driver | `GT:844-848`, `TS:44` |
| `round_prestart_func`, or `wait 2` | `Z:3225-3234` |
| `game_start_delay` pause | `Z:3246-3247` |
| `begin_spawning` flag | `Z:3249` |
| Thread `round_think` | `Z:3265` |
| **`initial_round_wait_func`** (skipped on `restart`) | `Z:3400-3401` |
| Unfreeze controls | `Z:3403-3418` |
| `round_start_time` set | `Z:3454` (initialised to 0 at `Z:840`) |
| **Thread spawner** | `Z:3459` |
| `start_of_round` notify | `Z:3460` |
| Spawner budget wait | `Z:2962` |
| Spawner **`flag_wait("spawn_zombies")`** | `Z:2971` |
| `spawn_zombie` | `Z:3056` |

### D.2 Interception candidates, ranked

"Async robustness" asks whether the hold survives a producer that runs on
its own thread and its own timer.

| Rank | Candidate | Mechanism | Held by mod today | Async robustness | Verdict |
|---|---|---|---|---|---|
| C1 | `level.initial_round_wait_func` | Synchronous callback inside `round_think` (`Z:3400-3401`), before the spawner thread (`Z:3459`). Chained, never replaced (`mod/_savequit_main.gsc:52-53`). Holds the panel (`:88`), then the map's callback (`:89-90`), then the restore (`:91`). | **Yes** | There is no async producer: the spawner is created *by* the held thread. Android Town showed 0 actors across a 25 s hold (`resume.md:1782`). | **Retained, already in place.** The only stock seam between round start and the first spawn. |
| C2 | Stock flag `spawn_zombies` | Init to 1 (`Z:1135`). The spawner waits on it every iteration (`Z:2971`), the screecher too (`SC:86-87`). Stock pause idiom: host migration saves, clears, restores (`HM:164-167,193`); TranZit refcounted pause (`TU:80-101`); Nuketown (`zm_nuked.gsc:1456,1463`); Mob (`zm_alcatraz_sq.gsc:1264,1287`). | No | Holds against the round spawner, because the spawner *waits* on it. Leaky in three ways: Buried's ghost loop forces it back on every 0.1 s whenever the player is outside the ghost zone (`BG:1656,2011-2012`); dog rounds do not wait on it (`DG:86`, no `spawn_zombies` reference in `DG`); TranZit's refcount (`TU:89-101`) can re-set it. Every leak fails **open**. | **Retained as switched-off option** (§4 D3), only for a surface open while the spawner runs. Never inside the gate. |
| C3 | `start_zombie_round_logic` | Clear it after P1 sets it, or set it ourselves. | No | P1 is a bare timer thread with no indirection (`Z:346-350`). Setting it early releases the waiters early. Clearing it after P1 re-notifies (`CU:760-771`): it can re-park only the waiters that have not resumed yet, and the scheduling order is unknown. It does not gate the spawner anyway (§1). It *does* gate the perks, power and unitriggers that the restore needs: Nuketown's `turn_revive_on` (`ZP:1042`) is what `mod/_savequit_nuketown_machines.gsc:440` relies on. | **Rejected.** Wrong target, and it would break the restore. |
| C4 | `level.round_prestart_func` | Called before `round_think` (`Z:3225-3226`). | No | Synchronous, but it runs before the gate, possibly before the player exists. Mob owns it (`_zm_afterlife.gsc:67`). | **Rejected.** Duplicates C1 with less evidence and a map collision. |
| C5 | Wrap `level.round_spawn_func` | Wrapper waits, then calls the stock spawner. | No | Dog and leaper rounds save, swap and restore the pointer (`DG:329-341`, `_zm_ai_leaper.gsc:555-562`). Buried assigns it (`zm_buried_classic.gsc:988`). The wrapper's survival depends on ordering. | **Rejected.** Fragile, and C1 already covers round 1. |
| C6 | `zombie_vars["game_start_delay"]` / `round_pause` | Fixed timed pause (`Z:874`, `Z:3246-3247`). | No | Fixed duration, before the panel, cannot be released on a choice. | **Rejected.** |
| C7 | `level.zombie_total = 0` | The spawner idles at `Z:2962`. | No | `round_wait` ends the round once the count and the total are both 0 (`Z:3725`): round progression is corrupted. | **Rejected.** |
| C8 | `level.zombie_ai_limit = 0` | Spawner idles at `Z:2962`. | No | Not a stock pause idiom. Read elsewhere (`_zm_utility.gsc:166`, Buried time bomb, Origins capture zones). Origins changes it at runtime with `--`/`++` (`zm_tomb_ee_main_step_5.gsc:21,37`). | **Rejected** in favour of C2. |
| C9 | Builtin `disablezombies(1)` | Freezes existing actors. Host migration pairs it with invulnerability (`HM:57-67`). | No | PC `0x858760` writes a global (`0x2df942c`=0), and `enablezombies` at `0x858770` writes 1. Readers at `0x46cafb` and `0x51b995` push an entity time field (+50 ms) forward when it is 0, which looks like suspending actor thinking. That reading is unverified. Android guest has `GScr_DisableZombies` `0x77f680` (`research/evidence/guest-server-builtins.tsv:255`). | **Rejected for v1.** Semantics unproven on both platforms. Only listed as a future complement to invulnerability for map actors. |
| C10 | Dvar `ai_disableSpawn` | String present in PC `t6zm.exe` at file offset `0x7f5730`. | No | Registration, cheat flags and behaviour unknown. Not checked on the port. | **Rejected.** No evidence. |

### D.3 Mandatory fail-open

**C1 (in place).**

The exit condition is `rt.intent != "none"` or 90 s of game time
(`mod/_savequit_provider.gsc:156`). On timeout the intent becomes `resume`
(`:167-171`) and the gate continues to `map_start`.

- A panel that fails to open is retried every 50 ms inside the same bounded
  loop (`:158-163`).
- With no player there is no open and no hang: the deadline still applies.
- The invulnerability is released at once for a new game (`mod/_savequit_main.gsc:101-106`),
  or 20 s after a resume by the entry tick (`:128-139`, ticked from
  `mod/main.gsc:66`).

Worst cases:

1. **Game time is frozen** (app in background). The gate waits in wall time,
   but the world is frozen too, so nothing spawns.
2. **The entry loop dies** while the post-resume protection is active. The
   player stays invulnerable. That does not block the game, but it is wrong
   until `end_game`.
3. **The restore yields long after the panel.** That is not bounded by this
   deadline; it is a restore property, outside this note.

**C2 (if ever built).** The dangerous failure mode is this: `spawn_zombies`
stays 0 while `zombie_total > 0`. The spawner parks at `Z:2971`, `round_wait`
never returns (`Z:3725`), and the round never ends. That is an indefinite
stall and must be impossible. The release therefore needs several
independent exits:

- Panel close.
- Player death or down.
- `end_game` (`mod/main.gsc:50-58`).
- A hard deadline checked by the 50 ms entry loop.
- A second watchdog thread started at arm time in `mod/main.gsc`, which owns
  the threads. It releases at the deadline even if the entry loop is gone.

Release rule:

- Release only if the mod cleared the flag (`owned`) and it is still 0.
- If the stock code re-set it meanwhile (Buried, TranZit refcount), the hold
  is simply lost. That fails open.
- Never arm when the flag is undeclared or already 0. A stock pause is in
  force then, and taking it over would let the mod lift a pause it does not
  own.

**D2 (bypass guard).** Fail-open by construction. It only *removes* a
surface: the consultation list or nothing opens instead of the choice
panel. It never holds anything.

### D.4 Minimal design (no implementation in this task)

**D1, keep the gate exactly as is.** Order inside `sq_map_start_hold`:

1. Invulnerability (`:78`)
2. `refresh_launch` (`:87`)
3. `hold_choice` (`:88`)
4. Previous map callback (`:89-90`)
5. `map_start` restore (`:91`, sets `rt.entered` at
   `mod/_savequit_integration.gsc:408`)
6. Protection window (`:97-107`)
7. `sq_map_start_complete` (`:111`)

Nothing new goes into the gate. The 90 s deadline already exceeds the
30-60 s the user asked for: no timeout change is needed.

**D2, gate-bypass guard (recommended next code card).**

- Files: `mod/_savequit_integration.gsc` (a predicate next to
  `intent_decidable`, `:187-193`) and `mod/_savequit_provider.gsc`
  (choice branch `:86-91`).
- Rule: the choice surface opens only if the round driver has not passed the
  gate. Stock signal: `level.round_start_time` is 0 from `Z:840` until
  `Z:3454`, which runs right before the spawner.
- If `round_start_time > 0` and the gate never ran (`level.sq_map_start_complete`
  undefined, `rt.entered` 0), log `provider: gate bypassed` once and serve the
  list instead.
- Tests: `tools/lib/provider_tests.py` through the `provider` op in
  `tools/lib/gsc_offline.js` (`:1276-1380`):
  - (a) `level.round_start_time` set, no `hold` action: `open` gives the list
    or 0, never the choice;
  - (b) `round_start_time = 0`, before the gate: the choice still opens;
  - (c) the existing gate-order tests (`provider_tests.py:296-309`) stay green.

**D3, optional `spawn_zombies` hold, compiled off (`spawn_hold_enabled()
{ return 0; }`).**

- No new dvar, so no change to the config contract
  (`tools/lib/savequit_contract.py`).
- One concern per file: a new `mod/_savequit_spawn_hold.gsc` with `arm`,
  `tick` and `release`.
- Called from `scripts\zm\_savequit_main` functions ticked by
  `mod/main.gsc::sq_watch_entry`, plus one watchdog thread in `mod/main.gsc`.
- `arm` is allowed only when a surface opens with `round_start_time > 0`,
  never inside the gate. The gate's spawner is not running there, and an
  arm-before-spawner whose release is lost is exactly the stall in §3.
- Applies to the consultation list (`provider_open_list`, `:240-256`), the
  only surface that is open today while the spawner runs.
- Restore ordering is unaffected: the restore runs inside the gate, before
  any arm is possible.
- Offline tests with the flag mocks in `tools/lib/gsc_offline.js:994-1000`.
  Those mocks record `flag_set`/`flag_clear` and throw on an undeclared flag.
  Cases:
  1. Up, open, close: `clear` then `set`.
  2. Open, deadline, no close: `set` (fail-open).
  3. Flag already 0 at open: no call at all.
  4. Flag undeclared: no call and no throw.
  5. A stock `set` during the hold, then close: no second `set`.
  6. `end_game` during the hold: `set`.
  7. Open inside the gate: no arm.

### D.5 What only the device can confirm (ordered by test cost)

1. **No deploy, current build** (phone aligned with `main`, audit `t_c9561423`).
   On TranZit or Town with a save:
   - Leave the choice panel open for ≥ 60 s of wall time while recording the
     screen. Expect no zombie, no damage and no lobby return.
   - Then choose. Expect zombies within a few seconds.
   This tests C1 and the 90 s gate on the port. It also resolves the
   unarchived "waiting in the callback returned to the lobby" report
   (`research/input-and-quit.md:531-533`).
2. **Passive actor sampler probe.** Log `getaiarray("axis")` at gate entry,
   every 1 s, at gate exit and at the first `start_of_round`. The builtin is
   on the guest table (`guest-server-builtins.tsv:521`). Expect 0
   round-driver actors during the gate. TranZit's inert actors are present
   from the start, and the sampler must tell them apart from the spawner's.
3. **TranZit inert actors.** During the panel, sprint toward a sleeper near
   the start spawn. Confirm that `enableinvulnerability` holds on the port
   (handler `0x86c28c`, `guest-server-builtins.tsv:1050`; behaviour not
   observed in a controlled test) and that no down happens.
4. **DLC5 map with `zzz_protoround`.** Does the panel appear before round 1
   (chain preserved), or is the gate bypassed (`PR:10` runs after `arm()`)?
   This decides whether D2 is urgent. The relative order of loose-script
   `init()` calls on the port is unknown for these maps
   (`research/integration-seams.md:452-454`).
5. **Only if D3 is built.** On Android:
   - `flag_clear("spawn_zombies")` parks the spawner, and `flag_set`
     resumes it. The script path is already proven on the port by the
     Nuketown parking trace (`park … late=0`, comment on `t_c9561423`).
     The effect on the spawner is not.
   - The watchdog releases on time.
   - Whether a GSC runtime error kills the entry thread on the port.

### Unverified

- Semantics of `disablezombies`/`enablezombies`. On PC this is a reading of
  three stripped-binary sites (`0x858760`, `0x46cafb`, `0x51b995`). Android
  was not inspected.
- `ai_disableSpawn`: registration, flags and presence on the port.
- The order in which a woken `flag_wait` thread resumes relative to the
  notifier (relevant only to the rejected C3).
- The PC Plutonium runtime was not re-run for this note. PC acceptance of C1
  with the 90 s panel still has to be observed.
- Whether any modded map other than the DLC5 `zzz_protoround` / `zzz_zm_moonsplash`
  pair replaces `initial_round_wait_func` or `round_think_func`. Moonsplash
  chains to the stock `round_think` (`research/engine-notes.md:570-578`), so
  C1 survives it if the chain was installed first.

### Summary

The recommended mechanism is the existing synchronous gate
`level.initial_round_wait_func`. It holds the round spawner while the choice
panel is open, up to its 90 s fail-open deadline, and it needs a guard (D2) so
the choice panel can never open once the round driver has passed without the
gate. `start_zombie_round_logic` does not gate the spawner and must not be
touched. The main risk is a gate bypassed by a loose script that overwrites the
callback (DLC5 `zzz_protoround`), or map actors outside the round driver, which
the existing invulnerability covers. The cheapest in-game test needs no deploy:
on the installed build, leave the panel open 60 s on TranZit or Town, film it,
and check for no zombie, no damage and no lobby return, then zombies arriving
after the choice.

## Part E: Window release vs. stock invulnerable sequences: yield or override


Owner: researcher, task t_96e2f263 (2026-11-11). Read-only study: no mod code,
no build, no deploy, no game launch, no phone access needed (the bytecode
identity PC/phone is already established, see §1). Input for the code card
that would change `sq_gate_release_tick`.

This document does not repeat the audit of the stock paths
(`research/hud.md` (part C), branch `wt/t_f917cc28`, commit `7a5369c`,
§2 table, §3 display rule, §4 E1-E10) nor the indicator design
(`research/hud.md` (part B), branch `wt/t_29322312`, commit `ace6271`,
§4 "no getter", §5.2 "paths the mod does not see"). Both files are cited by
section; neither is on `main` at `fd75baa`, although the code on `main`
already cites them (`mod/_savequit_status.gsc:5,92`).

### Executive summary

1. Six maps carry a stock invulnerable sequence that a script field brackets
   exactly and that plain GSC can read: Buried, Mob of the Dead, Origins,
   Die Rise, Shangri-La, Ascension. One map, Moon, has no field **and needs
   none**: its stock protection lasts zero game frames (§2.7). The other eight
   audited maps have no stock invulnerable span outside the game-over fake
   death, which the mod can only overlap for at most 0.1 s, after the game is
   lost (§2.8).
2. The fields of the audit §3 were chosen for the claim, where a too-broad
   field only silences the HUD. Used as-is for a yield they leak the mod's
   protection in four proven cases (§3.1): Buried side-quest round (flag stuck
   up to 60 s), Mob final flight and afterlife ghost phase, Origins robot
   entry. Pure option (a) is rejected.
3. Recommendation: **yield, in the form of a sliding bound**. When a window
   reaches its end while a tight per-map predicate is true, its end moves by
   one tick, re-checked on every tick and capped at +15 s past the original
   bound. Enforcer, claim and release keep reading the same
   `windows_open(now)`, so the mention stays true by construction.
4. Cost: one new pure file (`mod/_savequit_stock_yield.gsc`, about 70 lines,
   fused into `sq_runtime.gsc`, 0 script slot), +8 lines in
   `_savequit_main.gsc`, about 10 lines of harness, 17 named tests and
   17 mutations (§5).
5. Left open and only measurable on a device: whether invulnerability stops the
   damage callback (U1 of the audit), which decides whether Who's Who and the
   afterlife-by-damage can start inside a window, and three span durations
   (plane flight, lander ride, time bomb restore) that the cap may cut (§6).

### E.1 Sources and platform

All stock line numbers are from gsc-tool decompiles of the **PC x86** T6
bytecode. The audit proved that the 15 BO2 zombies fastfiles carrying scripts
hash identically on PC and on the phone
(`research/evidence/invulnerability-paths/pc-zone-all.sha256` vs
`device-zone-all.sha256` on `wt/t_f917cc28`), and the DLC5 map FFs likewise
(`research/dlc5.md` §C.1). The device overlays pulled by the audit
(40 files, `device-dlc5-pulled.sha256`) **read** `is_on_minecart` and `lander`
(`zm_temple_ffotd.gsc:43`, `_zm_weap_spikemore.gsc:161`,
`_zm_weap_black_hole_bomb.gsc:794`) but write none of the fields used below
(grep re-run for this card). So the findings hold for the Android port as
bytecode; their runtime is not measured (§6).

| Label | Path (ignored `artifacts/`, main checkout) | sha256 (16) |
|---|---|---|
| C `_zm.gsc` | `artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/zombies/_zm.gsc` | `eecd7660136b90c9` |
| C `_zm_chugabud.gsc` | same dir | `70c64dc929286931` |
| C `_zm_laststand.gsc` | same dir | `9e6a1286808eb5ca` |
| C `_zm_utility.gsc` | same dir | `46b944a9798510df` |
| P Buried `_zm_weap_time_bomb.gsc` | `artifacts/map-compatibility/source/zm_buried_patch/maps/mp/zombies/` | `e346677e5fcb06c2` |
| P Buried `zm_buried_sq_tpo.gsc` | `.../zm_buried_patch/maps/mp/` | `0d7c37b13ff74888` |
| P Buried `zm_buried_classic.gsc` | same | `cde13a9c66706af3` |
| P Mob `_zm_afterlife.gsc` | `.../zm_prison_patch/maps/mp/zombies/` | `4ba0bf5421fa068a` |
| P Mob `zm_alcatraz_sq.gsc` | `.../zm_prison_patch/maps/mp/` | `0ca5459b7b09ab61` |
| P Mob `zm_prison_sq_final.gsc` | same | `220d87cee754fde5` |
| P Origins `zm_tomb_giant_robot.gsc` | `.../zm_tomb_patch/maps/mp/` | `695e38a2d04cc8b9` |
| P Die Rise `zm_highrise_classic.gsc` | `.../zm_highrise_patch/maps/mp/` | `da2e3746672e91c1` |
| D Shangri-La `zm_temple_minecart.gsc` | `artifacts/dlc5/extraction-probe/maps/zm_temple-verified/source/maps/mp/` | `2a94a3e1f5f96e89` |
| D Shangri-La `zm_temple_pack_a_punch.gsc` | same | `99def148466ea77b` |
| D Ascension `zm_cosmodrome_lander.gsc` | `.../zm_cosmodrome-verified/source/maps/mp/` | `d975e1bf48ee2773` |
| D Moon `zm_moon_teleporter.gsc` | `.../zm_moon-verified/source/maps/mp/` | `5c502b004e3fc521` |

Mod side, `main` at `fd75baa` (this branch is cut from it):

- enforcer `mod/_savequit_main.gsc:244-248` (enables every tick while
  `windows_open(now)`, alive, not downed);
- S1 release `:254-262`, unconditional `disableinvulnerability` at `:258`
  unless the other window is open;
- S3 release `:266-274`, same at `:270`;
- `windows_open` `mod/_savequit_status.gsc:58-62`; S1 end = gate return +20 s
  on a resume (`:73-77`); S3 end = later of SAVING hold and notice, +2 s
  (`:84-89`), 14.5 s in practice (`notes/BACKLOG.md`, "Open, not blocking");
- the entry loop dies on `end_game` (`mod/main.gsc:75`).

**Correction to the card.** `flushed` and `minecart_splash_time` are
Shangri-La (`zm_temple`) fields, not Die Rise (audit §2, E7). Die Rise's only
sequence is Who's Who, and its bracket is `ignore_insta_kill` (§2.4), a field
the audit did not list.

### E.2 Per map: field, when it is true, stock behaviour, our release today

"Span" = time between the stock `enableinvulnerability` and the stock
`disableinvulnerability` of the same sequence. "Cut" = what today's release
does when the window bound falls inside the span: it disables, so the player
loses the stock protection for the rest of the span (the later stock disable
is then a no-op). The enforcer is not the issue here: inside the window the
player is already invulnerable, so it changes nothing during a span.

| Map | Sequence | Tight predicate (plain GSC read) | Span, from code | Bracket quality | Today at the bound |
|---|---|---|---|---|---|
| Buried | time bomb overlay | `level.flag["time_bomb_restore_active"] && !level.flag["time_bomb_restore_done"]` | ≥ 4 s overlay + 2 s tail | exact on enable; stock disable 2 s after the predicate drops | cut |
| Mob | afterlife revive | `isdefined(p.afterlife_revived)` | 2 s | exact | cut |
| Mob | plane ride | `p.on_a_plane == 1 && p.afterlife != 1` | boarding + flight + 5 s | exact | cut |
| Mob | afterlife fake death, electric chair | none found | ≈ 1-3.5 s, ≈ 8 s | none | cut (residual) |
| Origins | robot head eject | `p.giant_robot_transition == 1` | ≈ 8 s (5 s on timeout) | exact; broader on two short non-invulnerable steps | cut |
| Die Rise | Who's Who | `isdefined(p.ignore_insta_kill)` | 5.0 s | exact, +0.1 s after | cut |
| Shangri-La | minecart ride + crash | `p.is_on_minecart == 1`, 1.5 s tail | ride + 2 s | exact on enable; stock disable 1.33 s after the field drops | cut |
| Shangri-La | PaP flush | `p.flushed == 1` | flush path | exact | cut |
| Ascension | lander ride, intro | `p.lander == 1` | 5-7 s move + doors | exact | cut |
| Moon | pad teleport | none | **0 frames** | n/a | nothing to cut |
| all maps | game-over fake death | none | until level end | n/a | ≤ 0.1 s overlap, game lost |

#### E.2.1 Buried, time bomb

- Readable: `level.flag[...]` is how `flag()` stores flags (C
  `common_scripts/utility.gsc:649-655`, `flag_init` `:672-678`), and the mod
  already reads it that way (`mod/_savequit_capture.gsc:457`,
  `_savequit_ccube_power.gsc:43`). Both flags exist only on Buried
  (`_zm_weap_time_bomb.gsc:84-85`); the predicate must test `isdefined`.
- When true: `time_bomb_restores_saved_data` sets `restore_active` (`:697`),
  `_time_bomb_show_overlay` clears `restore_done` (`:1275`) and enables every
  player (`:1283`) in the same frame; `_time_bomb_hide_overlay` waits until 4 s
  after the start (`:1295-1302`), sets `restore_done` (`:1309`) and threads
  `_disable_invulnerability`, which waits 2 s (`:1333`) and disables
  (`:1342`) unless the player is in last stand (`:1335`). `restore_active` is
  cleared at `:730`, right after the hide.
- Why not the audit's flag alone: with `level._time_bomb.functionality_override`
  set, `time_bomb_restores_saved_data` returns at `:699-700` **without**
  clearing `restore_active`. That is the side-quest path: `zm_buried_sq_tpo.gsc`
  sets the override (`:161`), enters the special round (`:123`), whose
  `fake_time_warp` (`:207`, `:257-264`) shows and hides the overlay without
  `n_time_start` (no 4 s wait), then hunts for up to 60 s
  (`start_item_hunt_with_timeout( 60 )`, `:125`) before `special_round_end`
  (`:266-276`) restores and clears. During those 60 s the flag is set and the
  stock protection is off. `restore_done` brackets the overlay on both paths.
- The other caller, `zm_buried_classic.gsc:989` (`b_show_fx = 0`, no overlay,
  no enable, no disable), has no caller of its own
  (`restore_worldstate_for_minigame`: definition `:979`, zero call sites in the
  Buried patch sources): dead code in these sources.
- Today: a bound inside the overlay disables while the player is frozen
  (`freezecontrols( 1 )`, `:1282`) among restored zombies.

#### E.2.2 Mob of the Dead, afterlife and plane

- Afterlife timeline (`_zm_afterlife.gsc`): entry sets `p.afterlife = 1`
  (`:353` lethal hit, `:1700` kill point, `zm_alcatraz_sq.gsc:1942` chair)
  then `afterlife_laststand`: fake death enables (`:1387`), waits 1-3.5 s
  (`:516-533`), spawns the corpse, `wait 0.5` (`:542`), **disables** (`:548`):
  the ghost phase is stock-vulnerable and can last until mana runs out
  (`:625-652`, then `afterlife_leave( 0 )` and `dodamage( 1000 )`, `:482-486`).
  On revive: enable (`:552`), `afterlife_revived = 1` (`:553`),
  `afterlife = 0` in `afterlife_leave` (`:479`), then
  `afterlife_revive_invincible`: `wait 2`, disable (`:584`),
  `afterlife_revived = undefined` (`:586`).
- So `afterlife_revived` brackets the 2 s revive span exactly, while
  `afterlife` (audit §3) is also true through the whole vulnerable ghost phase.
  The fake-death sub-phase (`:1387` → `:548`) has no field of its own:
  `ignoreme` (`:1386`, cleared by `afterlife_fake_revive` `:1413`) is generic.
- Plane (`zm_alcatraz_sq.gsc`): `on_a_plane = 1` (`:1201`), enable (`:1209`),
  no wait in between; after the crash, shellshock 5 s, disable (`:1277`) and
  `on_a_plane = 0` (`:1278`) in the same frame.
- Final flight (`zm_prison_sq_final.gsc`): `on_a_plane = 1` (`:425`) with **no
  stock enable**; the player is sent to afterlife in the same frame
  (`afterlife = 1` `:436`, `afterlife_laststand` `:437`, infinite mana `:441`)
  and `on_a_plane = 0` at `:504`. Hence `&& p.afterlife != 1` in the predicate.
- Electric chair: enable at trigger (`zm_alcatraz_sq.gsc:1834`) and in the
  player thread (`:1906`), effects 8.15 s (`:1821-1825`), disable (`:1941`)
  then `afterlife = 1`. Only `ignoreme`/`dontspeak` are set: no bracket.
- Start of game (resume included): every player starts in afterlife; the S1
  enable lands after it (audit E3, margin 0.5 s, its U3). S1 lasts 20 s, so no
  bound can fall inside the start sequence.
- Today: cut on revive (2 s, at the corpse, zombies possibly near) and on the
  plane (linked in the air, then at the bridge with `spawn_zombies` cleared,
  `:1264`).

#### E.2.3 Origins, robot head eject

- `giant_robot_head_player_eject_thread` (`zm_tomb_giant_robot.gsc:1167`):
  enable `:1177`, `giant_robot_transition = 1` `:1188`, no wait in between
  (`giant_robot_head_player_eject_start` is empty,
  `zm_tomb_giant_robot_ffotd.gsc:37-40`); waits `:1196` (3 s, skipped on
  timeout), `:1200`, `:1206`, `:1213`, `:1220`, `:1222`; disable `:1234` and
  `giant_robot_transition = 0` `:1249` with no wait in between.
- The same field is also 1 without stock protection in two short steps: head
  entry (`:1053` → `:1067`, `n_transition_time`) and the move to the eject tube
  (`:1520`, which flows into the eject). `in_giant_robot_head` (audit §3) is
  set for the whole stay in the head (`:805-818`) with no enable: unusable for
  a yield.
- Today: cut while ghosted and linked (`:1182-1184`), mostly in the air.

#### E.2.4 Die Rise, Who's Who

- Gate of the path: `_zm.gsc:4229-4235` (audit E1, no `laststand`).
  `chugabud_laststand`: `ignore_insta_kill = 1` (`_zm_chugabud.gsc:41`), fake
  death enables (`:384`), waits 0.1 + 0.9 (`:385-387`), `wait 3` (`:45`), fake
  revive teleports and disables after `wait 1` (`:432-433`), then `wait 0.1`
  and `ignore_insta_kill = undefined` (`:76-77`). Span 5.0 s; the field covers
  it plus 0.1 s.
- Other writer: `zm_highrise_classic.gsc:318-331` sets it before a
  `dodamage( self.health + 1000 )` for a Who's Who owner falling in an insta-kill
  volume. If that damage is absorbed by invulnerability (Unverified, U1 class),
  chugabud never runs and the field stays defined: a **stuck guard**, which
  the cap of §4 bounds.
- Kill brush (`_zm.gsc:1519-1524`) sets `lives = 0` before `dodamage`, so it
  cannot reach Who's Who (`self.lives > 0` at `:4229`).
- Can a span start inside a window? Only through lethal damage under the mod's
  invulnerability, which is exactly the audit's U1. A Who's Who running when S3
  opens (the prompt arms without `laststand`, `_savequit_main.gsc:313-314`)
  ends inside S3, since the span (5 s) is shorter than S3 (14.5 s).
- Today: cut during the fake death (frozen, `ignoreme = 1`) or the 1 s after
  the teleport to the spawn point.

#### E.2.5 Shangri-La, minecart and flush

- Ride: `player_minecart_ride` sets `is_on_minecart = 1`
  (`zm_temple_minecart.gsc:278`) and enables (`:293`/`:298`) in the same frame
  unless the player is in last stand (`:284-290`). Crash (`:698`):
  `minecart_splash_time = gettime() + 2000` (`:734`), enable (`:740`),
  `delay_thread( 2.0, ::minecart_remove_invulnerable )` (`:741`) → disable
  (`:772`). `minecart_unlink_passengers` (only caller `:757`, after
  `wait( 0.74 * 0.9 - 0.1 )` and `wait 0.1`, i.e. 0.666 s) clears
  `is_on_minecart` (`:356`). The stock disable therefore lands 1.33 s after the
  field drops: hence a 1.5 s tail. `minecart_splash_time` is zeroed by the
  splash trigger (`:1016-1020`), so it cannot carry the tail by itself. The ride
  always ends in the crash: `minecart_unlink_passengers` has no other caller.
- Flush (`zm_temple_pack_a_punch.gsc`): enable `:758`, `flushed = 1` `:769`
  with no wait between; `flushed = 0` `:817`, disable `:818`, same frame.
- Today: cut on a moving cart (zombies ride it too, `:265`) or in the splash.

#### E.2.6 Ascension, lander

- `lock_players` (`zm_cosmodrome_lander.gsc:745-747`) and
  `lock_players_intro` (`:796-798`): link, enable, `lander = 1` in one frame.
  `unlock_players` (`:803-814`): disable (`:810`), `lander = 0` (`:813`), same
  frame. Move 5-7 s (`movetime`, `:856-880`).
- S1 may open during the intro (audit E8) but lasts 20 s, longer than the
  intro: no bound inside it.
- Today: cut while linked in flight; the arrival disables anyway.

#### E.2.7 Moon, no field and none needed

`teleporter_function` runs `teleporter_starting` (enable, `:220`) at `:76`,
then the teleport loop (`:78-82`, `teleport_player_to_target` `:173-201` has
no wait), the state change and `level thread nml_dogs_init()`, then
`teleporter_ending` (disable, `:319`) at `:88`, all without a wait. The stock
protection begins and ends in the same frame; a bound cannot fall inside it.
The other Moon calls are disables only (pad abort `:60`, game start
`zm_moon_wasteland.gsc:57`), which the enforcer overrides inside the window
and which the release cannot "cut". No other `enableinvulnerability` exists in
the Moon sources nor in the pulled Moon overlays.

#### E.2.8 The fake deaths (every map)

`_zm.gsc:4761-4772` (`player_fake_death`, enable `:4770`) and the custom ones
(`zm_prison.gsc:620-631`, Buried `zm_buried.gsc:969-980`, DLC5
`zzz_dlc5_deathfall.gsc:96`) only run on the game-over branch: the player is
already put in last stand (`:4269` → `_zm_laststand.gsc:172`), then
`pre_end_game`, `wait_network_frame()` (solo: `wait 0.1`,
`_zm_utility.gsc:3717-3728`), `end_game` (`_zm.gsc:4289-4295`), which kills
the entry loop (`mod/main.gsc:75`). A release can overlap it for one tick at
most, after the game is lost. No guard: it would protect nothing.

### E.3 The two options of the card, costed

#### E.3.1 (a) Yield as stated: skip the disable when a stock field is true

Cost: about 20 lines (predicate + two conditions). Behaviour: the mod's
invulnerability stays on after the bound, and it is only removed if a later
stock disable happens. With the audit's fields, this leaks in these proven
cases (field true, stock protection off, no stock disable to follow soon):

| Case | Field | Evidence | Leak |
|---|---|---|---|
| Buried side-quest round | `restore_active` | `_zm_weap_time_bomb.gsc:699-700`, `zm_buried_sq_tpo.gsc:123-126` | up to 60 s of round-115 zombies (`zm_buried_sq_tpo.gsc:223-234`) |
| Mob final flight | `on_a_plane` | `zm_prison_sq_final.gsc:425-504`, no enable | whole flight, then afterlife |
| Mob ghost phase | `afterlife` | `_zm_afterlife.gsc:548`, `:625-652` | until revive; on mana out, `dodamage( 1000 )` (`:485`) lands on an invulnerable player (effect Unverified) |
| Origins head entry | `giant_robot_transition` | `zm_tomb_giant_robot.gsc:1053-1067` | until the next stock disable (the next eject) |
| Die Rise stuck field | `ignore_insta_kill` | `zm_highrise_classic.gsc:326-328` | permanent if the damage is absorbed (Unverified) |

Rejected: a yield must never hand the mod's protection to a stock sequence
that does not own one. That needs tight predicates **and** a mod-owned final
release, which is §4.

#### E.3.2 (b) Override: release at the bound (today)

Cost: 0 lines. Risk "invulnerable longer": none, the window is bounded by
construction. Risk "break a stock sequence": every span of §2 except Moon and
the fake death can be cut. For a cut, the stock enable must land in the last
`span` seconds of the window: the player triggers a lander, a kill point, a
time bomb, a robot or a minecart within 20 s of a resume or 14.5 s of a save.
Rare, not measured (§6). Severity per sequence, from what the stock does to
the player during the span:

| Sequence | Player during the span | Exposure after a cut |
|---|---|---|
| Buried time bomb | frozen (`:1282`), zombies restored around | moderate |
| Mob afterlife revive | free, at the corpse | moderate |
| Shangri-La minecart | linked, zombies on the cart, then thrown | moderate |
| Die Rise Who's Who | frozen, `ignoreme = 1`, then teleported | low to moderate |
| Shangri-La flush | linked to a mover | low |
| Mob plane, Ascension lander, Origins eject | linked in the air, ghosted (Origins) | low |
| Mob fake death sub-phase, chair | frozen or linked, `ignoreme = 1` | low |

#### E.3.3 Variant retained: (a′) sliding bound, tight predicates, capped

At the start of `sq_gate_release_tick`, before the enforcer: for each window
whose bound is reached (`now >= until`), if `stock_yield::busy(map, player,
now)` is true and `now < bound + cap`, set `until = now + 100` (two ticks, so
the enforcer of the next tick still sees the window). Otherwise leave it, and
the existing release runs unchanged (`:254-274`).

- Same function for all three readers: enforcer, claim and release keep
  calling `windows_open(now)`; the HUD says INVINCIBLE during the slide only
  while the enforcer makes it true.
- No leak beyond the predicate: when it drops (stock disable already done in
  the same frame for the exact brackets), the next tick releases; the release
  disable is then a no-op on the exact brackets and removes the mod's leftover
  on a misfire. Tails (Buried 2.1 s, minecart 1.5 s) cover the two sequences
  where the stock disable comes after the field drops; during a tail the
  enforcer re-enables for at most two ticks after the stock disable.
- Bounded: cap 15 s past the original bound (known spans: Who's Who 5.0 s,
  afterlife revive 2 s, robot eject ≈ 8 s, time bomb ≥ 6 s). A stuck field
  (Die Rise) costs at most the cap.
- Per-map: the predicate is selected by `mapname` once, like `claim_rule`
  (`_savequit_main.gsc:141-146`); another map's field never extends anything.
- Residual, still overridden: Mob fake-death sub-phase and electric chair
  (§2.2), spans longer than the cap (plane flight, possibly a long time bomb
  restore), and every sequence on an unknown or custom map.

### E.4 Recommendation

**Yield, as the sliding capped bound of §3.3.** Not the literal option (a)
(§3.1 leaks), and not the status quo (b): (b) removes the stock protection in
exactly the sequences where the stock deliberately protects a player who
cannot defend himself (frozen, linked, teleported), while (a′) gives the mod's
window a bounded extension during which the stock already wanted him
invulnerable.

Shape for the code card (a sketch, not code):

```
// mod/_savequit_stock_yield.gsc  (fused into sq_runtime.gsc)
cap_ms() { return 15000; }
busy(map, p, now)
  zm_buried     : flag_on("time_bomb_restore_active") && !flag_on("time_bomb_restore_done"), tail 2100
  zm_prison     : isdefined(p.afterlife_revived) || (p.on_a_plane == 1 && p.afterlife != 1)
  zm_tomb       : p.giant_robot_transition == 1
  zm_highrise   : isdefined(p.ignore_insta_kill)
  zm_temple     : p.is_on_minecart == 1 (tail 1500) || p.flushed == 1
  zm_cosmodrome : p.lander == 1
  anything else : 0
slide(window, now)  // records the original bound once, cleared on release
```

`flag_on` tests `isdefined(level.flag) && isdefined(level.flag[name])` first.
Every field read guards `isdefined` (a struct read of an absent field is
undefined, not an error, for `player.laststand` already, `_savequit_main.gsc:374`).
The tail needs one timestamp per guard (`level.sq_stock_busy_last`).

Closed questions for elo:

1. Accept that a window's end slides while a stock sequence holds the player,
   capped? yes / no (no = keep (b), today's code).
2. Cap: 10 s / **15 s** / 20 s.
3. Ship the Die Rise guard now (cap bounds the stuck case) or after U1? **now** / after U1.
4. Accept the Mob residual (fake-death sub-phase, chair) as overridden? **yes** / no.

### E.5 Tests that must bite

Harness: `window_run` ticks (`tools/lib/hud_status_tests.py:207-235`,
`tools/lib/gsc_offline.js:1866-1880`) gain `fields={...}` (player fields) and
`flags={...}` (`level.flag`) applied before the release tick, plus the
existing `stock_disable` (no down). New file `tools/lib/stock_yield_tests.py`.
Each map test runs twice, as subTests: S1 (resume window) and S3 (save
window).

| # | Test | Scenario | Must fail if |
|---|---|---|---|
| T1 | `test_buried_overlay_slides_the_bound_then_releases_after_the_tail` | active=1, done=0 at the bound; done=1 at +3000; `stock_disable` at +5000 | invulnerable=0 at the bound; or invulnerable=1 at +5150 |
| T2 | `test_buried_side_quest_round_does_not_slide` | active=1, done=1 at the bound | invulnerable=1 at the bound |
| T3 | `test_buried_before_any_time_bomb_does_not_slide` | active=0, done=0 | invulnerable=1 at the bound |
| T4 | `test_prison_afterlife_revive_slides_the_bound` | `afterlife_revived`=1; cleared with `stock_disable` at +2000 | 0 at the bound; 1 at +2100 |
| T5 | `test_prison_ghost_phase_does_not_slide` | afterlife=1, no revived | 1 at the bound |
| T6 | `test_prison_plane_slides_the_bound` | on_a_plane=1, afterlife=0; cleared with `stock_disable` at +6000 | 0 at the bound; 1 at +6100 |
| T7 | `test_prison_final_flight_does_not_slide` | on_a_plane=1, afterlife=1 | 1 at the bound |
| T8 | `test_tomb_robot_eject_slides_the_bound` | transition=1; cleared with `stock_disable` at +5000 | 0 at the bound; 1 at +5100 |
| T9 | `test_highrise_whos_who_slides_the_bound` | ignore_insta_kill=1; cleared at +4000, `stock_disable` at +3900 | 0 at the bound; 1 at +4100 |
| T10 | `test_temple_minecart_slides_through_the_crash_tail` | is_on_minecart=1; cleared at +3000; `stock_disable` at +4330 | 0 at the bound or at +3050; 1 at +4550 |
| T11 | `test_temple_flush_slides_the_bound` | flushed=1; cleared with `stock_disable` at +3000 | 0 at the bound; 1 at +3100 |
| T12 | `test_cosmodrome_lander_slides_the_bound` | lander=1; cleared with `stock_disable` at +6000 | 0 at the bound; 1 at +6100 |
| T13 | `test_moon_releases_at_the_bound` | any of the fields set on `zm_moon` | 1 at the bound |
| T14 | `test_a_guard_field_on_another_map_is_ignored` | every field set on `zm_transit` | 1 at the bound |
| T15 | `test_a_stuck_guard_is_cut_at_the_cap` | Die Rise, ignore_insta_kill stays 1 | 0 at bound + cap - 50; 1 at bound + cap; claim back later |
| T16 | `test_the_claim_follows_the_slide` | Buried T1 path, `zm_buried` rule "enforced" | claim absent while invulnerable during the slide, or present after the release |
| T17 | `test_a_downed_player_is_not_reasserted_during_the_slide` | lander=1, laststand=1 after the bound, `stock_disable` | enforcer re-enables the downed player |

Regression: every existing test of `hud_status_tests.py` (notably
`test_the_resume_window_holds_to_its_bound_and_not_past_it`, `:538`, and
`test_a_moving_player_stays_protected_and_claimed_until_the_bound`, `:553`)
stays green unchanged, since no field is set there.

Mutations (`SQ_OFFLINE_MUTATION`, one fragment each, `gsc_offline.js:23-34`):

| Mutation | Fragment removed or changed | Killed by |
|---|---|---|
| M1 buried-active | drop the `restore_active` clause | T3 |
| M2 buried-done | drop `!restore_done` | T2 |
| M3 buried-tail | tail 2100 → 0 | T1 |
| M4 prison-revived | drop the `afterlife_revived` clause | T4 |
| M5 prison-plane | drop the plane clause | T6 |
| M6 prison-final-flight | drop `&& p.afterlife != 1` | T7 |
| M7 prison-afterlife-broad | replace `afterlife_revived` by `afterlife` | T5 |
| M8 tomb | drop the robot clause | T8 |
| M9 highrise | drop the Who's Who clause | T9 |
| M10 temple-minecart | drop the minecart clause | T10 |
| M11 temple-tail | tail 1500 → 0 | T10 |
| M12 temple-flush | drop the flush clause | T11 |
| M13 cosmodrome | drop the lander clause | T12 |
| M14 map-key | evaluate every clause on every map | T13, T14 |
| M15 cap | cap removed | T15 |
| M16 gate-slide | S1 release ignores `busy` (today's code) | T1-T12, S1 subTests |
| M17 boundary-slide | S3 release ignores `busy` | T1-T12, S3 subTests |

### E.6 Verified / Unverified

| Claim | Status |
|---|---|
| Per-map spans, field writes and their ordering (§2), from the PC decompile | Verified (source reading, line cited) |
| Same bytecode on the phone | Verified by the audit (§1 hashes), not re-run here |
| No device overlay writes a guard field | Verified (grep over the 40 pulled files) |
| Moon's stock protection lasts zero frames | Verified (no wait between `:76` and `:88`) |
| Fake death overlaps a release for ≤ 0.1 s, game already lost | Verified (`_zm.gsc:4269-4295`, `_zm_utility.gsc:3717-3728`, `main.gsc:75`) |
| §3.1 leak cases exist in the code | Verified; their reachability in solo for the Mob final flight: Unverified |
| `restore_worldstate_for_minigame` is dead | Verified in the Buried patch sources only; the base `zm_buried` FF has 0 scripts (audit §1) |
| Field reads (`player.lander`, `level.flag[...]`) behave on the port as on PC | Unverified at runtime; same mechanism as reads the mod already ships (`player.laststand`, `level.flag`) |
| Whether invulnerability blocks the damage callback (Who's Who, afterlife by damage inside a window) | Unverified (audit U1) |
| Whether `dodamage` is absorbed under invulnerability (Die Rise stuck field, Mob mana-out `:485`) | Unverified |
| Durations of the plane flight, lander ride total, minecart ride, flush, time bomb restore upper bound | Unverified (vehicle paths and flag waits, not in script constants) |
| How often a bound falls inside a span in real play | Unverified (no measurement) |
| Who's Who ownable on Buried | Unverified (audit U2) |
| Engine-side resets of the godmode bit | Unverified (audit U5) |

Not verifiable off-device: the five Unverified runtime rows above (U1,
`dodamage`, durations, frequency, port field reads).

### E.7 Next three experiments

1. **U1 and the stuck field, Die Rise (PC, then phone).** Resume with Who's
   Who bought, drop into an elevator-shaft insta-kill volume inside S1, then a
   probe card logs `sq_probe|<t>|iik=<isdefined(ignore_insta_kill)>` every
   second for 30 s. Expected: either a Who's Who clone (callback runs; T9
   scenario is real) or no clone and `iik=1` persisting (stuck guard; the cap
   is load-bearing). Command: `grep -n "sq_probe\|chugabud" games_mp.log`.
2. **Buried time bomb timing.** Probe logging `restore_active`, `restore_done`
   transitions with `gettime()`, then a normal detonation. Expected: done set
   ≥ 4000 ms after active; confirms the 2.1 s tail and measures the restore
   upper bound against the cap.
3. **Mob plane duration.** Probe logging `on_a_plane` transitions on a solo
   plane ride. Expected: a span in seconds; if it exceeds the remaining window
   plus 15 s, raise question 2 (cap) with the number.

## Part F: Android startup: can GSC observe “world ready”?


2026-11-04. Research only: no mod changes, deployment, or device run.

### Recommendation

**No examined signal is established as an Android client/world-load barrier. Do
not change restore scheduling yet.** Measure the stock intro completion first,
with spawn-generation and replay-dependency observations alongside it. Keep the
initial round callback held during measurement; do not release it to obtain a
“ready” event that is itself downstream of that release. Do not select a fixed
delay, an arbitrary N-frame quiet window, or “the second weapon raise”.

The best *candidate to test*, not an accepted implementation, is the conjunction
of stock `initial_blackscreen_passed`, completion of the preserved map callback,
a current spawned/playing/alive player, and the concrete dependencies required
by the selected replay plan. These establish server-side prerequisites only.
If the later visible raise occurs after that conjunction, reject it as a client
readiness barrier. A stable player position can be a diagnostic but cannot prove
that no future stock/client work will overwrite restored state.

The task brief reports two weapon raises and an earlier TranZit position-readback
failure on Android. These are reported observations, not a new captured trace
here. They do not establish that the second raise is a second server spawn.

### Evidence boundary and reproducibility

All extracted script findings below are **PC stock T6 bytecode decompilations**;
they are not proof of identical Android script execution. Android acceptance is
T6Requiem's aarch64 guest, not the PC i386 executable. Existing Android runtime
coverage is [resume.md](resume.md#part-g-android-round-gate-town-runtime-probe) and
[evidence/android-gate/markers.log](evidence/android-gate/markers.log): callback
entry at 2050 ms, startup flag at 3850 ms while the callback remained blocked.
This directly disproves equating startup-flag availability with callback return.

Source abbreviations (local extracted files, ignored by git):

- `Z`: `artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/zombies/_zm.gsc`;
  SHA-256 `eecd7660136b90c904ec25ae6dd4d01a1b96feb0e5aa1a497fe003d6e2e4f0ce`.
- `S`: same root, `maps/mp/gametypes_zm/_globallogic_spawn.gsc`;
  `869ae412cd3a4002823ad6ab2637367ef14eab7c3f4fd53c16bb5e66827078a6`.
- `M`: same root, `maps/mp/zombies/_zm_zonemgr.gsc`;
  `4858b5a81fce516041506ab89c0d4045d4d5071d323f955561a35a5482c5873b`.
- `T`: `artifacts/deployed-replay-transit/source/zm_transit_patch/maps/mp/zm_transit.gsc`;
  `a672629acc0d02b0ff097cef824b8a1bba120f627f468052d3878740bc46f752`.
- `Town`: same root, `maps/mp/zm_transit_standard_town.gsc`;
  `d4c98633dea9f40e7bce31495fbfb2496d8c1e5908038a006348a27c09e15a8a`.
- `B`: [guest-server-builtins.tsv](evidence/guest-server-builtins.tsv), SHA-256
  `c63a26f99c6205484a3cad5d6d8a3131acd565b603a35aae6ce99b21645b616b`.
  See [inventory scope](evidence/guest-server-builtins.scope.md) for guest image
  reconstruction and ELF SHA-256. These are guest virtual addresses, not offsets.

No native REA analysis was needed for these source/table findings; no REA Evidence
ID is claimed. The previously extracted guest ELF path is absent on this host
at investigation time, so no handler body was inspected anew.

### Candidate audit: proven offline semantics and limits

Costs below are algorithmic estimates, not device timing measurements. “O(1)”
means a field/flag or one builtin query, excluding scheduling and dvar recording.

| Candidate | Source and established meaning | Stability / read cost | What it does not prove |
|---|---|---|---|
| Alive, playing, position/weapon unchanged for N samples | `S::spawnplayer`, 149–195 sets `sessionstate="playing"`, health and `hasspawned` during setup. `B`: `isalive` → `GScr_IsAlive` `0x78ae08`, `getvelocity` → `ScrCmd_GetVelocity` `0x4e44c0`, `getcurrentweapon` → `PlayerCmd_getCurrentWeapon` `0xa1697c`. | Snapshot only; respawn, movement, physics or weapon setup can invalidate it. O(1) per sample, O(N) observations. | Being alive/quiet is not client loading completion. Frozen controls manufacture apparent stability. No evidenced value of N makes it sufficient. |
| `level.inGame` | Case-insensitive word search `\bingame\b` in the two extracted source roots above returned no matches. | No producer or lifecycle established. Existence query O(1); treating undefined as false could wait forever. | No basis to use it as a stock barrier; a similarly named mod field would not establish stock semantics. Bounded search, not proof that no other asset defines it. |
| `spawned` / `player_spawned` | `S::spawnplayer` 149–157 notifies these **before** session/health setup. | Event, not latched readiness. O(1) observer; listener must exist before event. | End of spawn, client presentation, later reset. |
| `spawned_player` / end of spawn | `S::spawnplayer` 367–385 performs `waittillframeend`, then notifies at 369; perk max-health work still follows. `Z::spectator_respawn` 2599–2618 notifies and then starts post-respawn, melee/perk work. | Repeats on respawn; track generation and entity, not a one-time boolean. O(1) per event. | Completion of all threaded callbacks or weapon animation/render/streaming. Missing a notification is not a false state. |
| `initial_players_connected` | `Z::onallplayersready` 281–343 checks counts and playing state, sets flag at 335 **before** texture check and intro fade. | Latched startup fact in examined path. O(1). | Texture/intro/map completion. |
| `aretexturesloaded()` | `Z` 337–338 polls it. `B` row 81, entry `0x1ed87b0`, routes to `Scr_isPC()` `0x4d3410`. | Registered callable, O(1) call count; handler complexity/return semantics not established here. | The table name cannot establish actual texture readiness. Shared handler is a warning requiring body/run evidence, not proof it always returns true. |
| `initial_blackscreen_passed` / `passed_introscreen` | `Z::fade_out_intro_screen_zm` 220–276 sets intro alpha 0, waits, sets `passed_introscreen`, restores control/UI and finally sets the flag. | Startup latch in this body, O(1). | Fade scheduling is not a client acknowledgement. The stock time waits do not become a justified new restore delay. |
| Map initial callback returned | `T::initial_round_wait_func` 2035–2038 waits only on `initial_blackscreen_passed`. `Z::round_think` 3397–3401 calls callback synchronously. | O(1) wrapper marker, once per initial path. Preserve original callback. | On TranZit this is not independent corroboration of intro flag; it is the same condition. Android Town callback control was measured, not streaming. |
| No round transition / startup flag / `start_of_round` | `Z::round_think` 3454–3477 starts spawner at 3459 **before** notification at 3460. Startup flag producer `Z` 346–350 is a timer. | Event/counter observations O(1). “No event yet” is not readiness. | Cannot wait for `start_of_round` while holding the gate upstream, nor release it without allowing round work. No round transition says nothing about client loading. |
| `zones_initialized` | `M::manage_zones` 652–703 initializes/enables initial zones, installs flag waits, creates keys/newzones, then sets flag at 702, **before** `begin_spawning` wait and scanning loop. Old implementation also sets it at 867. | Initialization latch; zone membership/activity remains dynamic. O(1) flag, O(zones) full validation. | Current zone scan/occupancy, replay targets, physics or rendering completion. |
| Required entities/map state | `Town::main` 28–53 creates collision and chest state before intro flag, then turns on power/doors after flag and issues perk notifications later. Existing adapter `mod/_savequit_transit_power.gsc::preflight`, 20–47 checks powerswitch stub, buildablezone, pieces and trigger. | O(targets) field checks; entity searches may scan entities. Cache references only with validity checks. | A generic flag does not prove these asynchronous operations finished. Existing preflight is an example, not a complete readiness contract or Android proof. |
| `isswitchingweapons()` | `B` row 825 → `PlayerCmd_IsSwitchingWeapons` `0x87302c`. | O(1) calls; actual covered weapon states require body inspection. | Name/registration does not prove it covers raising or detects the second visible raise. No generic “all loading done” builtin is established by this bounded inventory audit. |

Important dependency: `Town` starts post-intro work on another script thread.
An intro flag and callback return can therefore coexist with unfinished map
work. Waiting on a flag is a prerequisite check, not a join of all its consumers.
Current addon `mod/_savequit_main.gsc::sq_map_start_hold` already preserves and
calls the previous callback before `map_start()`. Adding that same callback
wait again would not supply a new readiness guarantee.

### Device experiment for every candidate (proposal, not executed)

Use a separate diagnostic-only probe in a future authorized test. No TP, give/
take weapon, replay, config persistence, changed fade, or new delay. Observe stock
startup first, then repeat with the initial callback held to expose dependencies.
Record before the earliest spawn via the existing early init seam; report
`missed/undefined`, never infer that an unobserved event did not happen.

Each launch gets a nonce. Clear only `sq_wr_*` diagnostic dvars; write a small
fixed set of event records using `setdvar` (`B`: `GScr_SetDvar` `0x79a120`) and
`gettime` (`GScr_GetTime` `0x786a20`). Values carry
`nonce|event|first_time|last_time|count|spawn_generation|value`. Keep separate
first/last/count fields if values exceed the accepted size. Do not overwrite the
first occurrence when later spawn events arrive. Repeated launch nonce prevents
stale dvar readings from being mistaken for fresh evidence. Read dvars through
the already verified device config/console route; `setdvar` alone does not prove
disk persistence. Use the game log for detailed transition records and capture
video with visible diagnostic time for correlation: GSC time is not wall time.

| Candidate | Proposed dvar / when to write | What reading it would establish |
|---|---|---|
| Alive/stable | `sq_wr_player`: first alive/playing and every change to entity, health, origin, velocity, weapon; `sq_wr_quiet`: current consecutive unchanged sample count. Sample once per distinct server frame, not a tight same-frame loop. | Server observation interval and late resets. Compare quiet counts at both visual raises; no N is accepted in advance. |
| `level.inGame` | `sq_wr_ingame`: `undefined` at init, then any definedness/value change through visible completion. | Whether field exists on this map/build and its timing, not its semantics without a producer. |
| Spawn start/end | `sq_wr_spawn_begin` for `spawned`/`player_spawned`; `sq_wr_spawn_end` for each `spawned_player`, with generation and entity. | Whether the second raise correlates with another server spawn. No extra event means investigate client/weapon path, not add “wait for spawn #2”. |
| Connected | `sq_wr_connected`: initial state and first flag transition. | Position in actual startup order, particularly whether it precedes both raises. |
| Textures | `sq_wr_textures`: first value and every change, including first frame where callable. | Return-value chronology only. Constant true before visible loading finishes rejects this signal. |
| Intro completion | `sq_wr_intro`: separately timestamp `passed_introscreen` and `initial_blackscreen_passed`. | Whether intro completion precedes/follows late raise; a prior timestamp falsifies it as a sufficient barrier on that run. |
| Map callback | `sq_wr_callback`: entry and return of preserved callback, plus diagnostic hold entry/exit separately. | Callback duration and relationship to intro/second raise, without confusing wrapper completion with original callback return. |
| Round lifecycle | `sq_wr_round`: startup flag, gate entry/return, round number and `start_of_round`/`end_of_round` counts, registered early. | Whether proposed wait depends on releasing the gate or starts zombie work too early. |
| Zones | `sq_wr_zones`: first zones flag, key count and relevant zone definitions/activity changes. | Server graph versus scan availability; flag alone is insufficient. |
| Replay targets | `sq_wr_targets`: missing-mask and first all-present time for the exact saved-plan references, including collision model/doors/buildable stubs/zone/pieces/trigger as applicable. Only query; do not invoke replay callbacks. | Existence and identity of inspected prerequisites, not successful restoration. Later disappearance invalidates readiness. |
| Weapon transition | `sq_wr_weapon`: current weapon and switching boolean on every change, tied to generation. | Whether that builtin observes either visible raise. Unchanged values cannot identify a renderer-only transition. |

The probe must not wait for readiness before starting its observers. A timeout
may terminate diagnosis with a missing-condition report; it must never turn into
“timeout means ready”. Sampling cadence is measurement resolution, not a restore
delay. Run overhead should be measured against an uninstrumented control; avoid
per-frame dvar writes when no state changes. A finite trace cannot prove all
future overwrites absent; validate any accepted condition with later replay
readbacks in a separately authorized implementation test.

### Unverified

1. **First experiment: Android chronology without restoration.** Town and TranZit,
   cold process and warm map reload, repeated runs; correlate every candidate
   above with both visible raises. Pass for further study: no late spawn/reset
   after proposed readiness, and the signal remains reachable while the initial
   round callback is held. A single earlier readiness observation falsifies a
   universal barrier. No count of successes proves all maps.
2. **Second experiment: resolve texture/weapon semantics.** Recover the exact
   acceptance ELF and inspect `Scr_isPC` `0x4d3410` and
   `PlayerCmd_IsSwitchingWeapons` `0x87302c`; correlate their sampled outputs with
   the first experiment. If no server observable matches the late raise, trace
   the port/client completion path and seek an existing GSC-visible handshake.
   Do not justify a native patch until the data route blocker is established.
3. **Third experiment: prerequisite and overwrite audit.** With a candidate
   supported by experiments 1–2, record all targets used by real Town/TranZit
   plans, the final stock spawn generation and origin/weapon changes across the
   gate. Only then propose implementation and a separate device replay test
   checking position immediately and after the late startup activity. Preserve
   existing position tolerance/readback; never suppress the TranZit failure.

Still open: cause of the late raise, Android parity of each PC script body,
handler return semantics, complete per-map dependency sets, and any reliable
client-load handshake. No Android readiness acceptance is claimed.

## Part G: Android round gate: Town runtime probe


2026-10-29, T6Requiem 2.1.0-beta, Samsung SM-F971B, package
`com.t6requiem.bo2arm`, offline solo Town/Survival, Original difficulty,
starting round 1, active mod `probe-android`. This is Android runtime evidence,
not an inference of parity from the PC x86 driver. The port is the Wii U-derived
aarch64 recompilation described in t6requiem-port.md (part F).

### Verdict

The custom script reaches `flag_wait("start_zombie_round_logic")`. Waiting on
that flag does **not** hold its producer. A separate synchronous callback,
`level.initial_round_wait_func`, is installed early enough and holds the round
driver on this map. It is chained to the prior callback. Round 10 can be written
before first spawn health/budget calculation, but **after** initialization of
speed/delay. Merely writing `level.round_number` is therefore rejected as an
exact resume implementation: HUD and health become round 10, speed/delay remain
round 1. This does not reject the callback-based design with saved scalar restore.
No claim of all-map acceptance or complete Save & Quit is made.

### Reproduction and safety

Source: `tools/probe/android-gate/zzz_sq_gate.gsc`; build/install steps in its
README. Build uses gsc-tool T6 PC bytecode format, consumed by this Android port.
Only the new loose script was pushed to
`/sdcard/Emu/pluto_t6_full_game/scripts/zm/zzz_sq_gate.gsc`.
The existing `zzz_sq_cap.gsc` and `zzz_sq_vis.gsc` were backed up and left in
place. The config was backed up before launch because these probes can write it.
No PC install or prefix was modified.

Exact navigation on the 2448x1848 internal display using `adb shell input tap`:
launch `com.t6requiem.bo2arm/org.wiiucoop.bo2android.MenuActivity`, tap Zombies
(1810,850), Solo Play (960,770), Green Run (1224,850), Town (1290,690),
Survival heading (1660,575), Start Match (260,250). Wait for each screen to
settle; early taps can be ignored. Clicking the Town picture toggles its zoom,
whereas clicking the Survival heading enters the lobby. Starting round stayed 1.
Two full app launches were tested. First build measured hold/HUD/health; second
added speed/delay and budget observations. The committed script is the second.

Capture with `adb shell screencap -p /sdcard/sqgate.png`, then `adb pull`.
On this connection `adb exec-out screencap -p` produced PNG bytes that PIL
could not decode; shell file + pull worked. Read both the port's
`t6requiem_log.txt` and `mods/probe-android/games_mp.log`.
`logprint` markers go to the latter, **not** the former's `guest:` lines.
The full logs and compiler outputs are retained locally under ignored
`artifacts/android-gate/`; committed excerpts contain the experiment markers.

After capture, the app was force-stopped, the new loose script removed, and
config restored. Phone and backup SHA-256 both:
`d4e6b0b69b3c798a3f9d3bdc8a3e740870c591efde52461b3de418a4d1997f11`.
Existing probes were not removed. No native patch or gametype-setting change.

### Measured sequence

See [markers.log](evidence/android-gate/markers.log), two sessions separated by
the second `installed t=0` marker. Times below are GSC milliseconds:

| Event | Measurement, both runs unless stated |
|---|---|
| Custom init | t=0, callback installed synchronously |
| Callback enters | t=2050, round=1, getgametypesetting("startRound")=1 |
| Startup flag wait returns | t=3850, while callback is still blocked |
| Chained callback + explicit wait finish | t=27450, axis actors=0 |
| Round assignment/release | round=10; second run speed=1, delay=2 |
| First start_of_round observed | t=35700, round=10, level.zombie_health=1045 |
| Budget notification observed, second run | remaining=32, speed=1, delay=2 |
| Five seconds later | 3 axis actors, first sampled actor.health=1045 |

The explicit wait is 20 seconds **after** any prior callback returns; it is not
an assertion that callback entry to release is exactly 20 seconds.
[hold.png](evidence/android-gate/hold.png) shows the held blackscreen and the
startup flag marker. [round10.png](evidence/android-gate/round10.png) shows the
round-10 tally after release. [budget-speed.png](evidence/android-gate/budget-speed.png)
shows round 10, health 1045, remaining budget 32, speed 1 and delay 2.

Budget interpretation is bounded: the listener runs after a notification and
may observe the first spawn decrement. It measures **remaining 32**, not total
33 kills. Comparison-only PC evidence: freshly re-extracted `_zm.gsc`, SHA-256
`eecd7660136b90c904ec25ae6dd4d01a1b96feb0e5aa1a497fe003d6e2e4f0ce`,
`round_spawning` lines 2919–2955 and `default_max_zombie_func` 2872–2893,
computes nominal solo round-10 budget 33 from defaults 24/6 versus round-1
budget 6. See resume.md (part A) for the assembly-backed PC findings.
The Android observation is consistent with that round-10 budget, but the exact
initial total has not been sampled synchronously before any decrement.

### Architectural consequence

Do not use `start_of_round` to restore before spawning: it is an observation
point here. Install and preserve the synchronous callback before it is called.
Holding the initial-round callback can also hold the intro blackscreen, so this
is not yet a usable interactive restore UI. The startup flag itself releases
independently; no interception of its timer producer was implemented.

Restoring round number alone does not recompute speed/delay, and does not change
`getgametypesetting("startRound")`. A real saved snapshot must restore its own
speed and delay before callback return. Actor health is proven directly; actor
movement velocity/animation was not measured. A native intervention is not
justified by this result.

### Unverified

1. Repeat with target round 1 as a control and instrument a synchronous wrapper
   of the existing `zombie_total_set_func` or spawner to capture exact budget
   before the first decrement. Success: distinguish 6 from 33 at the source.
2. Restore saved `zombie_move_speed` and `zombie_vars["zombie_spawn_delay"]`
   inside the held callback, then measure actor movement and spawn intervals
   against a naturally progressed round 10. Success: eliminate the proven
   speed=1/delay=2 discrepancy without changing the gametype setting.
3. Repeat on a DLC5/modded map and one different stock map, recording callback
   entry/release and overwrites. Success: preserve each map's callback and show
   no pre-release actor spawning. This Town result does not prove generic coverage.

Not established: setting the gametype setting before init_levelvars, retaining
the startup flag producer itself, exact progression equivalence, player/map
restore, Android acceptance of the full save/load feature.

### Artifact verification

[guest-excerpt.log](evidence/android-gate/guest-excerpt.log) records loading the
loose script with both main/init present. [hashes.txt](evidence/android-gate/hashes.txt)
identifies source, deployed bytecode and full local logs. Fresh verification:
`timeout 600 tools/build_mod.sh --source tools/probe/android-gate --output
build/android-gate-verified --compile-gsc` passed, zero OAT warnings/errors;
`git diff --check` passed. These checks validate compilation, not open runtime
questions. No extracted/decompiled game source or bytecode is committed.

## Part H: Round hook attribution verification (iteration 2)


Read-only source/log comparison on 2026-10-29. No game run was performed.

Source root: `<PLUTONIUM>/storage/t6`.

### Artifact identity

- `usermaps/zm_moon/scripts/zm/zzz_protoround.gsc`: SHA-256 `e668ba53216c17f490bf4d2838f6935edd1fd11dac81ac7ecc30803fcb502632`.
- `usermaps/zm_moon/scripts/zm/zzz_zm_moonsplash.gsc`: SHA-256 `77d2661a9462e8f474e8ce64ee462661ef01935e06d92034b537f14908063366`.
- `mods/dlc5/console_zm.log`: SHA-256 `83e519ddf7f9e987a3799b73f21fc77bed7c7a03b92be94bd085b428403bc5ef`.

### Matched log lines

```text
4265: PROTOROUND >> initial_round_wait_func installed
4298: MOONSPLASH >> moon round driver wrapped at 0s - round 1 now waits for the blackscreen
4523: MOONSPLASH >> blackscreen passed at 8.05001s - releasing moon's round driver
```

Exact substring `PROTOROUND >> blackscreen passed`: 0 occurrences in this log.
This bounded absence does not prove the callback never runs in another session.

### Tool limitation

Historical limitation of the source iteration, not a probe of the current
mission: no REA MCP tools were advertised in that revision. `rea doctor --client codex
--json` reported that mission registration missing (`config_drift`).
No configuration was changed and no new REA Evidence was produced. Existing
native instruction findings are retained; this revision verifies script/log
attribution only.

### Unverified

These are PC/Plutonium Moon usermap observations, not Android runtime evidence.
MOONSPLASH wraps `level.round_think_func`; PROTOROUND installs a different
callback, `level.initial_round_wait_func`. The matched messages establish
MOONSPLASH wrapper entry and its print, not PROTOROUND callback execution,
first-spawn ordering, a save hook or round-N re-entry. Android/PC behavioral
parity remains unconfirmed. For the stock PC driver and its remaining runtime
experiments, [resume.md](resume.md#part-a-resume-sequence-in-the-pc-t6-round-driver) is authoritative.

### Additional usermap observations (ported from commits 3c1d6c9 / 4ab42db)

Folded from the superseded `round lifecycle` documentation rather than kept in a
second engine-notes file.

- `usermaps/zm_moon/scripts/zm/zzz_zm_roundfix.gsc:18-25` replaces
  `level._round_start_func` with a no-op; `console_zm.log:4313` records
  `ROUNDFIX >> map-side round driver no-opped (gametype driver remains)`.
  That field belongs to the map-side driver of these BO1-remaster usermaps and
  is not evidence that stock BO2 maps expose it.
- A rotated runtime log records `ROUNDWATCH >> round 0 -> 1 enemies=0 actors=0`
  at `console_zm.log.007:4288`: the probe can observe `level.round_number`, and
  the initial 0-to-1 transition was seen with no live enemy or actor at the
  sampling instant. It does not establish the ordering of later round-end
  cleanup, counter increment, inter-round wait and next spawn.

Neither observation extends the claims above: no stock save hook, no round-N
re-entry, no Android parity.
