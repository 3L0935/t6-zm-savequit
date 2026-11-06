# Zombie spawn hold while the choice panel is open

2026-11-06, task `t_b5c89cce`. Offline research: no device, no game launch,
no deployment. Single owner of this file. Design input for the parked card
`t_5146ca8e`. That card stays parked and is not modified here.

Every claim about stock behaviour comes from the **PC x86** decompiled
GSC listed below. The Android port loads the same T6 PC bytecode
(`research/android-port.md`). That shares the scripts, not the engine:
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

## 0. Verdict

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
  seconds"; described in `research/gsc-input-and-pause.md` §"deferred in-world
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

## 1. Producers of `start_zombie_round_logic` (PC x86 stock tree)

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

**Android evidence (aarch64 port, Town).** `research/round-gate-android.md:61-67`:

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

## 2. Interception candidates, ranked

"Async robustness" asks whether the hold survives a producer that runs on
its own thread and its own timer.

| Rank | Candidate | Mechanism | Held by mod today | Async robustness | Verdict |
|---|---|---|---|---|---|
| C1 | `level.initial_round_wait_func` | Synchronous callback inside `round_think` (`Z:3400-3401`), before the spawner thread (`Z:3459`). Chained, never replaced (`mod/_savequit_main.gsc:52-53`). Holds the panel (`:88`), then the map's callback (`:89-90`), then the restore (`:91`). | **Yes** | There is no async producer: the spawner is created *by* the held thread. Android Town showed 0 actors across a 25 s hold (`round-gate-android.md:63`). | **Retained, already in place.** The only stock seam between round start and the first spawn. |
| C2 | Stock flag `spawn_zombies` | Init to 1 (`Z:1135`). The spawner waits on it every iteration (`Z:2971`), the screecher too (`SC:86-87`). Stock pause idiom: host migration saves, clears, restores (`HM:164-167,193`); TranZit refcounted pause (`TU:80-101`); Nuketown (`zm_nuked.gsc:1456,1463`); Mob (`zm_alcatraz_sq.gsc:1264,1287`). | No | Holds against the round spawner, because the spawner *waits* on it. Leaky in three ways: Buried's ghost loop forces it back on every 0.1 s whenever the player is outside the ghost zone (`BG:1656,2011-2012`); dog rounds do not wait on it (`DG:86`, no `spawn_zombies` reference in `DG`); TranZit's refcount (`TU:89-101`) can re-set it. Every leak fails **open**. | **Retained as switched-off option** (§4 D3), only for a surface open while the spawner runs. Never inside the gate. |
| C3 | `start_zombie_round_logic` | Clear it after P1 sets it, or set it ourselves. | No | P1 is a bare timer thread with no indirection (`Z:346-350`). Setting it early releases the waiters early. Clearing it after P1 re-notifies (`CU:760-771`): it can re-park only the waiters that have not resumed yet, and the scheduling order is unknown. It does not gate the spawner anyway (§1). It *does* gate the perks, power and unitriggers that the restore needs: Nuketown's `turn_revive_on` (`ZP:1042`) is what `mod/_savequit_nuketown_machines.gsc:440` relies on. | **Rejected.** Wrong target, and it would break the restore. |
| C4 | `level.round_prestart_func` | Called before `round_think` (`Z:3225-3226`). | No | Synchronous, but it runs before the gate, possibly before the player exists. Mob owns it (`_zm_afterlife.gsc:67`). | **Rejected.** Duplicates C1 with less evidence and a map collision. |
| C5 | Wrap `level.round_spawn_func` | Wrapper waits, then calls the stock spawner. | No | Dog and leaper rounds save, swap and restore the pointer (`DG:329-341`, `_zm_ai_leaper.gsc:555-562`). Buried assigns it (`zm_buried_classic.gsc:988`). The wrapper's survival depends on ordering. | **Rejected.** Fragile, and C1 already covers round 1. |
| C6 | `zombie_vars["game_start_delay"]` / `round_pause` | Fixed timed pause (`Z:874`, `Z:3246-3247`). | No | Fixed duration, before the panel, cannot be released on a choice. | **Rejected.** |
| C7 | `level.zombie_total = 0` | The spawner idles at `Z:2962`. | No | `round_wait` ends the round once the count and the total are both 0 (`Z:3725`): round progression is corrupted. | **Rejected.** |
| C8 | `level.zombie_ai_limit = 0` | Spawner idles at `Z:2962`. | No | Not a stock pause idiom. Read elsewhere (`_zm_utility.gsc:166`, Buried time bomb, Origins capture zones). Origins changes it at runtime with `--`/`++` (`zm_tomb_ee_main_step_5.gsc:21,37`). | **Rejected** in favour of C2. |
| C9 | Builtin `disablezombies(1)` | Freezes existing actors. Host migration pairs it with invulnerability (`HM:57-67`). | No | PC `0x858760` writes a global (`0x2df942c`=0), and `enablezombies` at `0x858770` writes 1. Readers at `0x46cafb` and `0x51b995` push an entity time field (+50 ms) forward when it is 0, which looks like suspending actor thinking. That reading is unverified. Android guest has `GScr_DisableZombies` `0x77f680` (`research/evidence/guest-server-builtins.tsv:255`). | **Rejected for v1.** Semantics unproven on both platforms. Only listed as a future complement to invulnerability for map actors. |
| C10 | Dvar `ai_disableSpawn` | String present in PC `t6zm.exe` at file offset `0x7f5730`. | No | Registration, cheat flags and behaviour unknown. Not checked on the port. | **Rejected.** No evidence. |

## 3. Mandatory fail-open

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

## 4. Minimal design (no implementation in this task)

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

## 5. What only the device can confirm (ordered by test cost)

1. **No deploy, current build** (phone aligned with `main`, audit `t_c9561423`).
   On TranZit or Town with a save:
   - Leave the choice panel open for ≥ 60 s of wall time while recording the
     screen. Expect no zombie, no damage and no lobby return.
   - Then choose. Expect zombies within a few seconds.
   This tests C1 and the 90 s gate on the port. It also resolves the
   unarchived "waiting in the callback returned to the lobby" report
   (`research/gsc-input-and-pause.md:517-519`).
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

## Unverified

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

## Summary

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
