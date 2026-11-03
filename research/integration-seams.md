# Integration seams: `main.gsc` wiring

Owner: forge, task `36ccef6d`. This document owns the runtime wiring: how the
engine lifecycle reaches the storage core, which entry point each lifecycle
moment uses, and what happens when nothing is installed. Capture and restore
adapters (the field getters/setters) and the HUD panel are other tasks'
deliverables; this task installs the hooks, ships the in-world save entry and
freezes their contract.

No game was launched, no install or profile was written. Everything below is
source-level evidence plus offline execution of the project's own GSC.

## 1. Files and split

| File | Responsibility | Lines |
|---|---|---|
| `mod/main.gsc` | The engine entry point: `init()` calls `arm()`, then starts the three loops. Owns the engine loops; the adapter abort also yields on terminal failure. | 48 |
| `mod/_savequit_main.gsc` | `arm()`: installer gate, callback chaining, intent dvar consumption, PC flusher. Plus the bodies the loops call. Contains no VM construct, so the harness executes it. | 76 |
| `mod/_savequit_integration.gsc` | `install()`, the intent contract, map key, `active()`, and one entry point per seam. No `wait`, `thread` or `notify`. | 454 |
| `mod/_savequit_adapters.gsc` | The adapter/panel/flusher registry and the calls into it, including restore rollback and terminal failure. The public extension API. | 115 |
| `mod/_savequit_entry.gsc` | In-world save entry: `trigger_radius_use` volume, debounced `usebuttonpressed()`, confirmation open/confirm/close. | 133 |
| `mod/_savequit_listing.gsc` | Read side for the panel (`saves()`, `status()`), no side effect. | 71 |
| `mod/_savequit_diag.gsc` | `note()`, `fail()`, `trace()`: the 8-entry ring, never a developer print. Holds the second `fail()` (returns `0`); `_savequit_json` holds the other (returns `undefined`) — a script graph never includes both, enforced by `test_gsc_json_and_diag_fail_are_never_in_one_script`. | 49 |
| `mod/_savequit_store.gsc` | Unchanged contract; `raw()`, `locate()` and `reserved()` tolerate a platform that reports an undeclared dvar as undefined. | 320 |

`main()` stays empty. Installation happens in `init()`, and only when the
installer marker is present. `init()` is the right place because the official
Plutonium contract puts a custom script's `init()` after gametype start and
before the round driver's first wait (`research/plutonium-gsc-api.md` §"What
Plutonium documents adding"). That ordering is documented upstream, not
re-verified here (see §9).

**The hooks are installed whether or not an intent is set.** SPEC §3.2 asks the
three intents *at map start, in game*; the panel therefore decides after `init()`
and calls `integration::set_intent()` (§4). Each seam re-checks `active()` at call
time, so an undecided level still writes nothing and restores nothing.

## 2. Seams

Every seam has exactly one entry point. Callers — `main.gsc` today, a `_zm.gsc`
replacement or the panel later — call it without knowing the storage details. No
seam contains a map-specific branch; map specifics enter through a registered
adapter (§5).

### 2.1 `round_boundary()` — inter-round boundary

- **Binding**: `level waittill( "between_round_over" )` in
  `sq_watch_round_boundary()`.
- **Exact moment**: `_zm.gsc:3527-3528` — `round_over()` returns, then
  `level notify( "between_round_over" )`. The round increment happened at
  `_zm.gsc:3508`, and the next round's setup and spawner (`_zm.gsc:3459`) only run
  after the notification.
- **What it is not**: a notification has no synchronous hold. A capture taken
  here is post-increment and pre-round-setup, and the adapter must normalise
  pending end-of-round effects itself (`research/resume-sequence.md` §3).
- **Coherent variant**: a `_zm.gsc` replacement may call the same entry point
  synchronously before `_zm.gsc:3527`; nothing in the module changes, and the
  adapter receives `phase == "round_boundary"` either way.
- **Effect**: capture, validate, write committed (the first boundary of a
  replacing run is the end of round 1, which is the promotion point), flush, then
  re-arm the in-world entry at the player's position (§2.4).

### 2.2 `map_start()` — read a save and apply the resume

- **Binding**: `level.initial_round_wait_func`, chained in `arm()`; the wrapper
  calls the map's previous callback first, then `map_start()`.
- **Exact moment**: `_zm.gsc:3397-3401` — the synchronous initial-wait callback,
  entered on the non-restart path before the round loop, before
  `round_spawning()` recomputes health at `_zm.gsc:2919` and before the spawner
  at `_zm.gsc:3459`.
- **Android evidence**: a custom callback installed at custom-init time is
  entered at t=2050 ms while the round driver is held; writing
  `level.round_number = 10` there yields HUD 10 and actor health 1045 but leaves
  `zombie_move_speed = 1` and `zombie_spawn_delay = 2`, i.e. the restore must also
  write the saved scalars before returning
  (`research/round-gate-android.md`, `research/evidence/android-gate/markers.log`).
- **Effect by intent**: `resume` reads the committed save and calls the adapter's
  restore; `new_replace` writes a pending marker when a committed save exists
  (old save untouched) and does not restore. One entry per level.
- **Gate bookkeeping**: `map_start()` marks `rt.entered` *before* deciding, so a
  later `set_intent()` is refused rather than restoring into a running round (§4).
- **Restore transaction** (SPEC §4.2): mandatory mutation-free `validate()`,
  then an independent `capture("pre_restore")` snapshot before any restore call.
  Failed application restores that snapshot once; failed rollback is terminal.
  See §4.2 for the residual failure contract.

### 2.3 `final_death()` — a real game over, never a quit

- **Binding**: `level waittill( "end_game" )` in `sq_watch_end_game()`.
- **`end_game` is emitted by both paths.** Real game over: `_zm.gsc:4282-4312`
  (solo death without a Quick Revive charge, preceded by `pre_end_game` at
  4289/4302), `_zm.gsc:1283-1284` (`checkforalldead`), `_zm.gsc:1517-1518` (solo
  out of playable area). The notification at `_zm.gsc:5423` is a server
  player-cap guard, not a solo game-over path. Stock menu quit:
  `_zm_gametype.gsc:1659-1672` (`menuresponse == "endround"` — `gamehistoryplayerquit`,
  `add_weighted_down`, `host_ended_game = 1` at `:1669`, `freeze_players( 1 )`,
  `notify( "end_game" )` at `:1671`). The `"endgame"` branch (`:1625-1640`) does the
  same but only inside `if ( self issplitscreen() )`, so a solo non-splitscreen
  host never takes it.
- **The discriminator**: the `"endround"` branch sets `level.host_ended_game = 1`
  immediately before notifying (`_zm_gametype.gsc:1669`); no real game-over path
  sets it (verified by reading the regenerated PC source, `tools/gsc_sources.py`,
  `patch_zm` tree). Stock scripts themselves use that flag as "the host ended the
  match" (`_zm.gsc:252`, `:1297`, `:3345`, `:3403`, `_zm_game_module.gsc:234`).
- **Effect**:
  - `host_ended_game` set, or our own confirmed quit (`rt.quitting`): the save is
    **kept**. During round 1 of a replacing run the pending marker is discarded
    and the old committed save survives (SPEC §4: *that run never existed*).
  - otherwise: the save is **destroyed** (tombstone), except for a replacing run
    in round 1, where the pending marker is discarded and the old save survives.
- **Why a down is not a death**: with a Quick Revive charge left,
  `_zm.gsc:4296-4298` returns `finaldamage` without notifying `end_game`; the down
  path at `_zm.gsc:4266-4269` only starts last stand. A revive therefore never
  reaches this seam.

### 2.4 In-world save entry — `_savequit_entry.gsc`

Arbitration of 2026-10-29 (`research/gsc-input-and-pause.md` §4, SPEC §3.3): the
pause menu's Quit has **no** script hook, and server script time is frozen while
the native pause is up, so the save entry is an in-world interaction instead.

- **Primitives**: `spawn( "trigger_radius_use", origin, spawnflags, radius, height )` places
  the volume. It is **not** an exclusive runtime classname: the regenerated PC
  `patch_zm` tree contains **nine** `spawn( "trigger_radius_use", … )` sites. Six use
  the five-argument form above — `_zm_unitrigger.gsc:557` (the generic
  `unitrigger_radius_use` generator that buildables, equipment, perks and sidequests
  route through), `_zm_sidequests.gsc:548`, `_zm_utility.gsc:4601` (navcard),
  `_zm_perks.gsc:2887` (vending machines), `_zm_equip_hacker.gsc:220`, `:620` — one
  passes four arguments (`maps/mp/gametypes_zm/_weaponobjects.gsc:1118`) and two pass
  only the classname and origin (`:1834`, `:1857`).
  `_load.gsc:146-147` lists the map-placed `trigger_use` classname.
  **The volume does not carry our interaction.** The stock sites configure the
  entity and consume it: navcards set `setcursorhint`/`sethintstring` and
  `waittill( "trigger" )` (`_zm_utility.gsc:4601-4604`, `:4611`), vending machines
  set `targetname`/`script_noteworthy` then `triggerignoreteam()`
  (`_zm_perks.gsc:2887-2891`), and the unitrigger stub applies
  `onspawnfunc`/`cursor_hint` then `triggerignoreteam()` after spawning
  (`_zm_unitrigger.gsc:566-583`). `entry::arm()` does none of that: it places the
  volume as an invisible anchor (the panel provider draws the prompt) at the player's position, and `entry::poll()` reads
  the press globally with `usebuttonpressed()` and measures `distance()` to the
  recorded origin. So the radius that gates the press is `entry_radius()`, not the
  spawn argument; the stock trigger prompt never appears and the volume's own
  `"trigger"` notification is unused. The press itself is a real gameplay-button
  builtin (`research/gsc-input-and-pause.md` §1.1).
- **When it is armed**: `round_boundary()` calls `entry::arm( map )` after a
  successful write, placing the volume where the player stands and remembering
  that origin. `arm()` is idempotent and removes the previous volume.
- **Reading the press**: `entry::poll()` runs from `sq_watch_entry()` every 50 ms.
  It opens the confirmation once per press: the builtin OR-s the current and the
  previous button word, so a held button stays true for at least two frames
  (`research/gsc-input-and-pause.md` §1.4) and the seam consumes a press only on
  the release edge. Out of the volume radius, or with no player, it does nothing.
- **What it opens**: `integration::panel( 1 )` — the HUD provider owns the
  confirmation dialog (panel task). With no provider the entry returns 0.
- **Confirming**: `entry::confirm()` calls `integration::keep_save()` and closes
  the panel. It does **not** leave the match and does **not** set `rt.quitting`, so
  a later real game over still destroys the save. A panel that wants the actual
  Save & Quit calls `integration::voluntary_quit()` afterwards (§2.5).
- **Cancelling**: `entry::close()` closes the panel and keeps the volume usable.
- **Degradation**: no installer, no map key or no player means `arm()` returns 0
  and no entity is spawned.

### 2.5 `keep_save()` / `voluntary_quit()` — keep the run, or leave the match

- **Effect of `keep_save()`**: make the last boundary write durable (flush), end a
  replacing run that never left round 1 (discard pending), and keep playing. v1
  stores at the inter-round boundary only, so it never invents a mid-round
  snapshot (`tools/lib/savequit_contract.py::Store.event`, covered by
  `test_down_revive_quit_kill_and_without_saving_do_not_write`). It honours the
  result of `discard_pending()` and sets `level.sq_error` on failure.
- **Effect of `voluntary_quit()`**: `keep_save()`, set `rt.quitting = 1` (so a
  racing `end_game` cannot destroy the save), then `exit_to_menu()`.
- **Return to menu**: `exitlevel( 0 )` is the engine's own leave-match call
  (`_zm.gsc:4709` after the game-over intermission,
  `maps/mp/gametypes_zm/_callbacksetup.gsc:204` in `abortlevel`); an adapter `exit`
  hook may replace it. Whether it skips the summary screen is unverified (§9).
- **Never called by a seam on its own**: the panel decides. The stock pause-menu
  Quit is untouched and remains the stock quit.

### 2.6 `panel( open )` — HUD panel without blocking

- **Binding**: called by the panel task on open/close, and by the entry.
- **Effect**: forwards to the last registered provider and returns immediately.
  The seam never waits on input or on a frame, so opening the panel cannot block
  the game. With no provider it returns 0. The provider returns 1 when it
  opened/closed the HUD, 0 otherwise. The entry marks itself open only after
  `panel(1)` returns 1; a failed opening still consumes the press.
- `listing::saves()` is the read side: identities, markers and bank-indexed
  metadata only, never chunks (the store's documented listing contract).
- `listing::status()` exposes target, availability, intent and whether it can
  still be decided, map, pending/restored flags, `level.sq_error`, the entry state
  and the `trace` ring — the panel never has to read `level.sq_runtime`.
  `ready` only means the runtime was allocated; `available` is the sole
  availability verdict.

## 3. Lifecycle mapping

The seams reproduce the reference lifecycle in
`tools/lib/savequit_contract.py::Store.event` rather than inventing a second one.
The rows describe what `round_boundary()` does once a write is requested; since
2026-11-04 the trigger is the inter-round gesture (held aim + melee edge, SPEC
§3.3), and only the diagnostic dvars keep the eager call. The store effects below
are unchanged:

| Situation | Intent | Round | Effect on the save |
|---|---|---|---|
| Inter-round boundary | `resume` | any | write committed |
| Inter-round boundary | `new_replace` | 1 | first boundary is the end of round 1: write committed |
| Inter-round boundary | `new_replace` | ≥2 | write committed |
| In-world entry confirmed | any active | any | flush the last boundary write, keep playing |
| Stock pause-menu quit (`host_ended_game`) | `resume` | any | flush, save kept |
| Stock pause-menu quit (`host_ended_game`) | `new_replace` | 1 | discard pending, old committed save survives |
| Stock pause-menu quit (`host_ended_game`) | `new_replace` | ≥2 | flush, save kept |
| Real game over (`end_game`, no flag) | `resume` | any | destroy |
| Real game over (`end_game`, no flag) | `new_replace` | 1 | discard pending, old committed save survives |
| Real game over (`end_game`, no flag) | `new_replace` | ≥2 | destroy |
| Any | `new_nosave` | any | nothing, ever |
| Any | absent / unknown | any | nothing |

`pending` is written at map start for `new_replace` when a committed save exists.
Promotion is not a separate operation: `store.promote(state)` is
`store.write(state)` in the reference, and the first boundary after round 1 is
exactly where that write happens.

## 4. Launch intent, in-game decision and readiness marker

Three dvars carry cross-level decisions. Only `sq_intent` and `sq_ready` are ours;
neither is part of the storage pool.

- **`sq_intent`** — `resume`, `new_replace`, `new_nosave`. Two writers:
  1. the pre-launch path (a Saved Games selection) writes it before the map
     starts; `install()` reads it once, and `arm()` clears it so a later manual
     launch from the stock menu cannot inherit it. The clear is best effort: if a
     target refuses the write the panel still overwrites the dvar on every launch,
     and `set_intent()` covers the in-game decision;
  2. the in-game panel (SPEC §3.2) calls `integration::set_intent( value )`.
- **`set_intent()` is accepted until the round gate has passed**:
  `map_start()` sets `rt.entered` before it decides, and `set_intent()` refuses
  itself afterwards before mutating `intent`, `disabled` or `late`. The active
  intent stays in force: boundaries keep writing and real game over still destroys
  the save. `late` remains a compatibility status field initialized to 0. The
  panel can read `integration::intent_decidable()` (also in `status()`) to know
  whether the question is still open.
  **Open UX risk**: SPEC §3.2 wants the question answered "before the round is
  released", and the gate is the only place that can hold. This task does not make
  a seam wait; a panel that needs to hold the driver must do so on its own side of
  the gate. §10 lists the experiment that settles it.
- **`sq_ready` = `"1"`** — written by the installer's managed block. It exists
  because `getdvar` cannot tell an undeclared key from a declared empty one: the
  guest resolves a missing dvar to `""` (§6.1). Without the marker the runtime is
  inert, so an uninstalled copy neither writes undeclared dvars nor hashes the
  schema. `tools/install_save_keys.py` and `tools/install_savequit.py` both
  declare it; `savequit_contract.install_declarations()` is the single source.

### 4.2 Restore rollback contract

`adapters::apply_restore()` requires a mutation-free `validate(state) == 1`.
Missing validation or a refusal returns 0 without calling `restore`. Next,
`capture("pre_restore")` must return an independent world snapshot covering all
fields that `restore` can mutate; missing capture or an undefined snapshot also
refuses before `restore` is called. The snapshot must not alias live world state.

If `restore(state) != 1`, the seam calls `restore(snapshot)` exactly once. A
successful rollback still returns 0, with the original failure and
`rollback succeeded` in `level.sq_error`. If rollback also fails, the diagnostic
contains both failures and declares the world `unrecoverable`. The runtime latches
`restore_failed`, disarms the entry (closing its panel), makes lifecycle seams
inert and refuses further restore or entry-arm attempts for this level. No silent
retry or rearm occurs. It records both messages with `exiting level; round gate
held`, calls engine `exitlevel(0)` directly (never the adapter exit hook), then
executes `for (;;) wait 0.05;`. Even if the engine exit returns before teardown,
this call cannot return to `map_start()` or `initial_round_wait_func`: the initial
round driver stays held instead of starting a round in an unknown world.
The engine leave call has PC x86 script evidence at `_zm.gsc:4709`; the synchronous
gate has Android aarch64 evidence in `round-gate-android.md`. The new abort path
still needs runtime acceptance on both targets; offline source execution and
compilation do not prove engine teardown. Atomic recovery of an arbitrary broken
adapter is not promised: a double failure aborts the level.

Offline regressions in `tools/lib/gsc_storage_tests.py` exercise a mutable world
in `tools/lib/gsc_offline.js`, including mutation-before-failure, successful rollback,
missing validation/snapshot and double failure through the actual chained gate.
The offline exit mock deliberately returns immediately; the wait suspends the
caller, and subsequent boundary actions cannot execute. These are source-level proofs,
not PC x86 or Android aarch64 VM acceptance; runtime acceptance remains open.


## 5. Adapter contract

Adapters are the only map-specific extension point. Registered with
`scripts\zm\_savequit_adapters::register_adapter( spec )`, selected by map key
with a generic fallback:

```c
spec = spawnstruct();
spec.map = "zm_transit";          // omit or "" for a generic adapter
spec.validate = ::my_validate;    // validate( state ) -> 1 | 0, before any write
spec.capture = ::my_capture;      // capture( phase ) -> state tree | undefined
spec.restore = ::my_restore;      // restore( state ) -> 1 | 0, all or nothing
spec.exit    = ::my_exit;         // exit() -> 1 if it returned to the menu
scripts\zm\_savequit_adapters::register_adapter( spec );
```

Phase strings: `"round_boundary"`, `"map_start"`, `"pre_restore"`. Validation is
mandatory and must not mutate the world. `pre_restore` captures an independent,
complete rollback snapshot. Missing validation/snapshot declines before restore;
failed restore rolls back once. Failed rollback is terminal (§4.2), not a clean
refusal that leaves stock state intact.

A panel provider is registered with `register_panel( fn )`; a platform flush with
`register_flusher( fn )` (used by `_savequit_main.gsc` for the PC route).

## 6. Evidence added by this task

### 6.1 A missing dvar reads as the empty string

Guest `Scr_GetDvar` at `0x004cfb50` (symbol from the unstripped guest ELF,
sha256 `6addeabe…5c71`) resolves `getdvar`'s argument: it hashes the name, calls
`Dvar_FindMalleableVar` (`0x6ee230`), and on a null result branches to
`0x4cfd54`, which loads the constant at `0x11a6f18`. Those bytes are all zero,
i.e. `""`; `0x4cfd70` then tags the result as a string. The adjacent string at
`0x11a6f20` is `getdvar* expecting string or hash, given %s`, which identifies
the helper. Consequence: `isdefined( getdvar( "sq_slot00_id" ) )` is not a
readiness test, and `setdvar` on an undeclared key stays in memory only (the port
probe's `t6sq_ghost` never reached the config, `research/android-port.md`).

`getdvar` is absent from both dumped builtin inventories (`gsc-input-and-pause.md`
§3.5), which is a property of the dumps, not of the language: the shipped bytecode
calls it at map start on both targets (§6.4). The `undefined` branch in
`install()` is therefore a PC-style guard, exercised offline, not the readiness
gate; `sq_ready` is the gate.

### 6.2 The `end_game` notification excludes a reviveable down

`_zm.gsc:4282-4312` notifies `end_game` only when no player is left standing;
`_zm.gsc:4296-4298` returns without notifying while a Quick Revive charge is
available. `player_downed` exists and fires on every down, which is exactly the
event the product rule forbids using.

### 6.3 The boundary and restore positions

`between_round_over` is the per-round notification the round driver emits
synchronously after the increment (`_zm.gsc:3508`) and before the next round's
setup (`3527-3528`); the neighbouring notifications do not bracket the same
moment — `end_of_round` (`:3477`) is emitted when `round_wait_func` returns, i.e.
*before* the increment, and `start_of_round` (`:3460`) belongs to the next
iteration's spawner, after the boundary. `initial_round_wait_func` is the only
synchronous hold before the spawner (`_zm.gsc:3397-3401`, Android-run
`research/round-gate-android.md`).

### 6.4 The map key is read at map start by stock code

- `_zm_ffotd.gsc:9` — `mapname = tolower( getdvar( #"mapname" ) );` in
  `main_start()`.
- `_zm_playerhealth.gsc:12` — `if ( !isdefined( level.script ) ) level.script =
  tolower( getdvar( #"mapname" ) );` in `init()`.

Both are in the PC bytecode the port ships and runs, so the read path exists on
both targets. `map_key()` prefers `getdvar( "mapname" )` — the asset name used as
slot identity — and falls back to `level.script` when the dvar is empty. An empty
or invalid key leaves the level inert (`test_gsc_empty_or_invalid_map_key_…`).

## 7. Degradation matrix

| Situation | Observed behaviour |
|---|---|
| No `sq_ready` (installer absent) | `arm()` chains nothing, starts no thread, writes no dvar; lifecycle seams return 0 |
| `sq_intent` absent and no `set_intent()` | hooks installed, lifecycle seams return 0, no write |
| `set_intent()` after the gate | refused without changing active intent; boundaries and game over remain operational |
| `new_nosave` | nothing, including at game over: an existing save is untouched |
| Save absent | `map_start` returns 0 and the game starts normally; nothing is written |
| Save unreadable/corrupt | `map_start` returns 0, `level.sq_error` names the failure |
| Adapter validation/snapshot absent or validation refuses | no restore call, world untouched, error recorded |
| Restore fails | rollback once; result 0 even when rollback succeeds; no save write |
| Rollback fails too | both errors recorded, world unrecoverable, entry disarmed, direct engine exit and non-returning round hold; no retry |
| No capture adapter | boundary and pending write do nothing; the entry is never armed |
| No panel provider | `panel()` returns 0 and the entry opens nothing |
| No player / out of range | entry does nothing |
| Real game over | save destroyed |
| Stock pause-menu quit | save kept (never destroyed) |
| Partial install (sibling scripts missing) | **not** covered: a call into a missing `scripts\zm\_savequit_*` module is a script load error. The installer copies and verifies the whole set atomically. |

The degradation rows above concern lifecycle seams: `voluntary_quit()` still
leaves the match and `panel()` still forwards to its provider, which reports
`available()` to the HUD.

## 8. Non-regression proof (nothing installed)

```
timeout 600 tools/test_roundtrip                    # 109 tests, OK
timeout 600 tools/build_mod.sh --compile-gsc        # 17 scripts, 0 warnings / 0 errors
timeout 600 tools/test_build_mod.sh                 # PASS
timeout 600 python3 tools/test_install_savequit.py  # 22 tests, OK
```

Retained output: `research/evidence/integration-seams-offline.txt`, regenerated
for the current tree by `tools/collect_integration_evidence.sh` (source digests,
test counts, build digests, the nothing-installed seam trace, the installer
marker applied to a throwaway config, the compiled package listing and the
bytecode disassembly of the entry scripts). The file states its generation
timestamp and the digests it was produced from; if those digests no longer match
`sha256sum` of the listed files, the evidence is stale.

What the offline harness actually executes (`tools/lib/gsc_offline.js`):

- `_savequit_main::arm()` twice (idempotent), `sq_map_start_hold()` with a stub
  previous callback, `sq_on_round_boundary()`, `sq_on_end_game()` and `sq_flush()`
  on both targets. Asserted: the previous callback runs exactly once, no hook and
  no `setdvar` without `sq_ready`, and `writeconfig` only for `target == "pc"`.
- every seam body, the adapter registry including `validate()`, the intent
  contract before and after the gate, the map-key fallbacks, the entry
  arm/poll/debounce/confirm path, `saves()` and `status()`.
- the include graph: no script pulls in both `_savequit_json` and `_savequit_diag`,
  whose `fail()` return values differ (`undefined` vs `0`) and are both
  load-bearing.

What it does **not** execute: the three loops in `main.gsc`
(`waittill`/`thread`/`wait` need a VM), the engine builtins themselves
(`usebuttonpressed`, `distance`, `spawn`, `get_players`), and any engine ordering.
The loops are three lines each and only verified by compilation. This is a
source-level oracle, not a T6 VM.

The build output ships compiled PC bytecode for all thirteen scripts (magic
`80 47 53 43 0d 0a 00 06`), which is what the Android port loads. The
disassembly of `_savequit_main.gsc` shows the two function references
(`sq_flush`, `sq_map_start_hold`) and the `OP_ScriptFunctionCallPointer` that
chains the map's previous wait callback.

## 9. Unverified

- **The port executes the dvar read path end to end**: stock bytecode calls
  `getdvar` at map start (§6.4) and the PC restart probe reads a value back, but no
  Android probe has yet written a store key and read it back after a relaunch.
  This is the first acceptance experiment of the whole feature, not only of the
  wiring.
- **PC flush through `setdvar`**: the proven PC route used
  `cmdexec("seta …")` + `cmdexec("writeconfig")`
  (`research/plutonium-gsc-api.md`). This task writes with `setdvar` and only
  adds `writeconfig`, assuming the installer's archive declaration is enough.
- **`exitlevel( 0 )` landing in the frontend without the summary screen**: both
  stock call sites run after the game-over intermission; the direct path is not
  measured.
- **`trigger_radius_use` spawn semantics on the port**: the argument list is the
  stock one, but a runtime-spawned use volume has not been observed on the phone,
  and whether the use prompt renders is unknown.
- **`usebuttonpressed()` while controls are frozen or a HUD panel is up**: the
  builtin has a real body, but its behaviour in our panel context is experiment E3
  in `gsc-input-and-pause.md`.
- **Notification-based capture coherence**: `between_round_over` is not a
  synchronous hold. A truly atomic snapshot needs the `_zm.gsc` replacement
  variant of the same entry point.
- **Custom-init ordering on the Android build**: the probe proves `init()`
  installs the callback early enough on Town; other maps and the PC loader are
  documented but not re-run here.
- **Map key stability for modded maps**: `mapname` is lowercased and must match
  `[a-zA-Z0-9_]{1,64}`, otherwise the level is inert.
- **VM cost** of the per-level schema fingerprint (one SHA-256 over the schema
  table per map start) and of the 50 ms entry poll are not measured.

## 10. Next three experiments

1. **PC lab run with a stub adapter** (backed-up profile): capture a constant
   state, verify one committed write per inter-round boundary, a stock pause-menu
   quit keeping the save, a real game over destroying it, and that the archived
   keys reach the mod's config after `writeconfig`. Success: the file contains the
   new generation after a full restart; the save survives the pause quit.
2. **Port: dvar read-back and the in-world entry**. Deploy the compiled scripts,
   play to the next boundary, press use in the volume, confirm with the panel
   stub, close the app, relaunch and read the save back. Success: markers show
   `entry: armed`, one `panel` open per press, and the save readable after the
   relaunch. This is the acceptance experiment of §9's first bullet.
3. **Intent timing**: measure how long the panel has between `init()` and the
   `initial_round_wait_func` gate on both targets. If the window is too short to
   answer, move the question into the gate (a bounded wait owned by the panel) and
   re-test that a late answer still cannot half-apply.
