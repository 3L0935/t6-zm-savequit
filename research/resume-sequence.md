# Resume sequence in the PC T6 round driver

> **This document is the authority on the stock round lifecycle.** It supersedes
> the earlier standalone draft that lived in `research/engine-notes.md` under
> "Round lifecycle and consistent save point"; that draft is not merged and its
> promise of "future experiments" is closed here. `research/engine-notes.md` is
> reserved for structures, the builtin table and persistence candidates.

## Evidence and scope

Static analysis, 2026-10-29. `Z` below means the **5,425-line PC**
`source/patch_zm/maps/mp/zombies/_zm.gsc` in the supplied task artifact root:
`/home/elo/.timon/worktrees/4d4a9f94-b21a-49db-a754-d1662d439dbe/artifacts/gsc-sources-v2/`.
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

## 1. The startup gate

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

## 2. Fast-forward and the meaning of round 10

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

**Measured and decided 2026-11-14** (`research/startround-gap.md`, task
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

## 3. Save boundary and restore boundary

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

## Unverified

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

## Concrete mod resume sequence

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
