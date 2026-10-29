# Integration seams: `main.gsc` wiring

Owner: forge, task `36ccef6d`. This document owns the runtime wiring: how the
engine lifecycle reaches the storage core, which entry point each lifecycle
moment uses, and what happens when nothing is installed. Capture and restore
adapters (the field getters/setters) and the HUD panel are other tasks'
deliverables; this task installs the hooks and freezes their contract.

No game was launched, no install or profile was written. Everything below is
source-level evidence plus offline execution of the project's own GSC.

## 1. Files and split

| File | Responsibility |
|---|---|
| `mod/main.gsc` | Installs the engine hooks. Chained wait callback, two watcher threads, PC flush. Contains no decision. |
| `mod/_savequit_integration.gsc` | One entry point per seam, adapter registry, intent handling, degradation, diagnostics. Contains no `wait`, `thread` or `notify`, so a seam cannot hold the game. |
| `mod/_savequit_store.gsc` | Unchanged contract; `raw()`, `locate()` and `reserved()` tolerate a platform that reports an undeclared dvar as undefined instead of reaching `unb64(undefined)` or comparing it. |

`main()` stays empty. Installation happens in `init()` and only when the
installer marker is present **and** the launch intent is `resume` or
`new_replace`; with no intent or with `new_nosave`, no callback is chained and
no thread is started, so the level is the stock one. `init()` is the right place
because the official Plutonium contract puts a custom script's `init()` after
gametype start and before the round driver's first wait
(`research/plutonium-gsc-api.md` §"What Plutonium documents adding"). That
ordering is documented upstream, not re-verified here (see §9).

## 2. Seams

Every seam has exactly one entry point. Callers — `main.gsc` today, a `_zm.gsc`
replacement or the panel later — call it without knowing the storage details.
No seam contains a map-specific branch; map specifics enter through a registered
adapter (§5).

### 2.1 `round_boundary()` — inter-round boundary

- **Binding**: `level waittill( "between_round_over" )` in `sq_watch_round_boundary()`.
- **Exact moment**: `_zm.gsc:3527-3528` — `round_over()` returns, then
  `level notify( "between_round_over" )`. The round increment happened at
  `_zm.gsc:3508`, the spawn-delay decay and speed scalar were recomputed at
  `_zm.gsc:3496-3506`, and the next round's setup and spawner
  (`_zm.gsc:3459`) only run after the notification.
- **What it is not**: a notification has no synchronous hold. A capture taken
  here is post-increment and pre-round-setup, and the adapter must normalise
  pending end-of-round effects itself (`research/resume-sequence.md` §3).
- **Coherent variant**: a `_zm.gsc` replacement may call the same entry point
  synchronously before `_zm.gsc:3527`; nothing in the module changes, and the
  adapter receives `phase == "round_boundary"` either way.
- **Effect**: capture, validate, write committed (the first boundary of a
  replacing run is the end of round 1, which is the promotion point), flush.

### 2.2 `map_start()` — read a save and apply the resume

- **Binding**: `level.initial_round_wait_func`, chained in `init()`; the wrapper
  calls the map's previous callback first, then `map_start()`.
- **Exact moment**: `_zm.gsc:3397-3401` — the synchronous initial-wait callback,
  entered on the non-restart path before the round loop, before
  `round_spawning()` recomputes health at `_zm.gsc:2919` and before the spawner
  at `_zm.gsc:3459`.
- **Android evidence**: a custom callback installed at custom-init time is
  entered at t=2050 ms while the round driver is held; writing
  `level.round_number = 10` there yields HUD 10 and actor health 1045 but leaves
  `zombie_move_speed = 1` and `zombie_spawn_delay = 2`, i.e. the restore must
  also write the saved scalars before returning
  (`research/round-gate-android.md`, `research/evidence/android-gate/markers.log`).
- **Effect by intent**: `resume` reads the committed save and calls the
  adapter's restore; `new_replace` writes a pending marker when a committed
  save exists (old save untouched) and does not restore. One entry per level.

### 2.3 `final_death()` — the only event that destroys a save

- **Binding**: `level waittill( "end_game" )` in `sq_watch_end_game()`.
- **Exact moment**: `end_game` is the match-ending notification:
  `_zm.gsc:4282-4312` (solo death without a Quick Revive charge, preceded by
  `pre_end_game` at 4289/4302), `_zm.gsc:1283-1284` (`checkforalldead`),
  `_zm.gsc:1517-1518` (solo out of playable area), `_zm.gsc:5423` (player cap).
  `_zm.gsc:4530-4535` is the listener that starts the game-over sequence.
- **Why a down is not a death**: with a Quick Revive charge left,
  `_zm.gsc:4296-4298` returns `finaldamage` without notifying `end_game`; the
  down path at `_zm.gsc:4266-4269` only starts last stand. A revive therefore
  never reaches this seam.
- **Effect**: destroy the committed save, except for a replacing run in round 1
  (its pending marker is discarded and the old save survives — the run never
  existed, `docs/SPEC-v1.md` §4).

### 2.4 `voluntary_quit()` — flush and leave for the menu

- **Binding**: called by the Save & Quit path (panel/menu task). Not a
  notification.
- **Effect**: flush the last boundary save, end a replacing run that never left
  round 1 (discard pending), set the quitting flag so a racing `end_game` cannot
  destroy the save, then `exitlevel( 0 )`.
- **Why it does not capture**: v1 stores at the inter-round boundary only
  (`docs/SPEC-v1.md` §3.3). A mid-round capture cannot reconstruct the start of
  the round, and the reference lifecycle's `quit` event writes nothing
  (`tools/lib/savequit_contract.py::Store.event`, covered by
  `test_down_revive_quit_kill_and_without_saving_do_not_write`). The save that
  a quit preserves is the one the boundary wrote.
- **Return to menu**: `exitlevel( 0 )` is the engine's own leave-match call
  (`_zm.gsc:4709` after the game-over intermission,
  `maps/mp/gametypes_zm/_callbacksetup.gsc:204` in `abortlevel`). Whether it skips
  the summary screen is unverified (§9); an adapter `exit` hook can replace it.

### 2.5 `panel( open )` — HUD panel without blocking

- **Binding**: called by the panel task on open/close.
- **Effect**: forwards to the last registered provider and returns immediately.
  The seam never waits on input or on a frame, so opening the panel cannot block
  the game. With no provider it returns 0.
- `saves()` is the read side: identities, markers and bank-indexed metadata
  only, never chunks (the store's documented listing contract).
- `status()` exposes target, availability, intent, map, pending/restored flags
  and `level.sq_error` for the panel's header and error rows.

## 3. Lifecycle mapping

The seams reproduce the reference lifecycle in
`tools/lib/savequit_contract.py::Store.event` rather than inventing a second
one:

| Intent | Round | Boundary | Quit | Game over / match end |
|---|---|---|---|---|
| `resume` | any | write committed | flush, keep save | destroy |
| `new_replace` | 1 | end of round 1 is the first boundary: write committed | discard pending, old save survives | discard pending, old save survives |
| `new_replace` | ≥2 | write committed | flush, keep save | destroy |
| `new_nosave` | any | nothing | nothing | nothing |
| absent / unknown | any | nothing | leaves the match, no storage call | nothing |

`pending` is written at map start for `new_replace` when a committed save
exists. Promotion is not a separate operation: `store.promote(state)` is
`store.write(state)` in the reference, and the first boundary after round 1 is
exactly where that write happens.

## 4. Launch intent and readiness marker

Two dvars carry the cross-level decisions. Neither is part of the storage pool.

- **`sq_intent`** — `resume`, `new_replace`, `new_nosave`. Written by the panel
  before launching a map; read once by `install()`; cleared by `main.gsc` when
  it arms the hooks, so a later manual launch from the stock menu cannot inherit
  it. Unset or unknown leaves the mod inert for that level. It does not need a
  config declaration: it only has to survive the in-process map load. A launch
  that is abandoned before `init()` runs leaves the value set, so the panel must
  write it on every launch instead of relying on it being clear.
- **`sq_ready` = `"1"`** — written by the installer's managed block. It exists
  because `getdvar` cannot tell an undeclared key from a declared empty one:
  the guest resolves a missing dvar to `""` (§6.1). Without the marker the
  runtime is inert, so an uninstalled copy neither writes undeclared dvars (a
  save that silently does not persist) nor hashes the schema.
  `tools/install_save_keys.py` and `tools/install_savequit.py` both declare it;
  `savequit_contract.install_declarations()` is the single source.

## 5. Adapter contract

Adapters are the only map-specific extension point. Registered with
`register_adapter( spec )`, selected by map key with a generic fallback:

```c
spec = spawnstruct();
spec.map = "zm_transit";          // omit or "" for a generic adapter
spec.capture = ::my_capture;      // capture( phase ) -> state tree | undefined
spec.restore = ::my_restore;      // restore( state ) -> 1 | 0
spec.exit    = ::my_exit;         // exit() -> 1 if it returned to the menu
register_adapter( spec );
```

Phase strings: `"round_boundary"`, `"map_start"`. Returning `undefined` from
`capture` (or 0 from `restore`) declines cleanly: the seam logs to the trace and
the game continues. Adapters own field getters and setters, number conversion,
craftable identity validation and the decision that a map's callback can
produce a coherent snapshot.

A panel provider is registered with `register_panel( fn )`; a platform flush
with `register_flusher( fn )` (used by `main.gsc` for the PC route).

## 6. Evidence added by this task

### 6.1 A missing dvar reads as the empty string

Guest `Scr_GetDvar` at `0x004cfb50` (symbol from the unstripped guest ELF,
sha256 `6addeabe…5c71`) resolves `getdvar`'s argument: it hashes the name,
calls `Dvar_FindMalleableVar` (`0x6ee230`), and on a null result branches to
`0x4cfd54`, which loads the constant at `0x11a6f18`. Those bytes are all zero,
i.e. `""`; `0x4cfd70` then tags the result as a string. The adjacent string at
`0x11a6f20` is `getdvar* expecting string or hash, given %s`, which identifies
the helper. Consequence: `isdefined( getdvar( "sq_slot00_id" ) )` is not a
readiness test, and `setdvar` on an undeclared key stays in memory only (the
port probe's `t6sq_ghost` never reached the config,
`research/android-port.md`). PC was not re-checked; the readiness marker makes
the runtime independent of that difference.

### 6.2 The game-over notification excludes a reviveable down

`_zm.gsc:4282-4312` notifies `end_game` only when no player is left standing;
`_zm.gsc:4296-4298` returns without notifying while a Quick Revive charge is
available. `player_downed` exists and fires on every down, which is exactly the
event the product rule forbids using.

### 6.3 The boundary and restore positions

`between_round_over` is the only script-level per-round notification after the
increment (`_zm.gsc:3508`, `3527-3528`); `initial_round_wait_func` is the only
synchronous hold before the spawner (`_zm.gsc:3397-3401`, Android-run
`research/round-gate-android.md`).

## 7. Degradation matrix

| Situation | Observed behaviour of the seams |
|---|---|
| No `sq_ready` (installer absent) | `map_start`, `round_boundary`, `final_death` return 0; no dvar written; the quit seam still leaves the match |
| `sq_intent` absent or unknown | same; the level plays exactly as without the mod |
| `new_nosave` | same, including game over: an existing save is untouched |
| Save absent | `map_start` returns 0 and the game starts normally; nothing is written |
| Save unreadable/corrupt | `map_start` returns 0, `level.sq_error` names the failure, the game starts normally |
| No capture adapter | boundary does nothing; quit still flushes and exits |
| No restore adapter | save is read but not applied; nothing is written |
| No panel provider | `panel()` returns 0 |
| Partial install (sibling scripts missing) | **not** covered: a call into a missing `scripts\zm\_savequit_*` module is a script load error. The installer copies and verifies the whole set atomically. |

## 8. Non-regression proof (nothing installed)

```
timeout 600 tools/test_roundtrip          # 52 tests, OK
timeout 600 tools/build_mod.sh --compile-gsc   # 7 scripts parsed + compiled, 0 warnings/errors
timeout 600 tools/test_build_mod.sh       # PASS
timeout 600 python3 tools/test_install_savequit.py  # 22 tests, OK
```

The relevant cases are `test_gsc_integration_seams_are_inert_without_installer`,
`…_inert_without_intent`, `…_unknown_intent_is_inert`,
`…_without_saving_preserves_an_existing_save` and
`test_gsc_sources_emit_no_developer_prints`. They execute the actual GSC through
`tools/lib/gsc_offline.js` and assert zero `setdvar` writes, zero adapter calls,
and that the quit seam still records an exit. What this proves is the source
logic; it is not a T6 VM and does not prove runtime ordering, builtin behaviour
or that the phone loads the scripts.

The build output ships compiled PC bytecode for all seven scripts (magic
`80 47 53 43 0d 0a 00 06`), which is what the Android port loads.

## 9. Unverified

- **PC flush through `setdvar`**: the proven PC route used
  `cmdexec("seta …")` + `cmdexec("writeconfig")`
  (`research/plutonium-gsc-api.md`). This task writes with `setdvar` and only
  adds `writeconfig`, assuming the installer's archive declaration is enough.
  Unverified on PC.
- **`exitlevel( 0 )` landing in the frontend without the summary screen**: both
  stock call sites run after the game-over intermission; the direct path is not
  measured.
- **Whether a stock menu quit bypasses `end_game`**: assumed. Only our own exit
  path sets `rt.quitting`, so if the stock quit notifies `end_game`, a plain
  abandon during an active run would destroy the save.
- **Notification-based capture coherence**: `between_round_over` is not a
  synchronous hold. A truly atomic snapshot needs the `_zm.gsc` replacement
  variant of the same entry point.
- **Custom-init ordering on the Android build**: the probe proves `init()`
  installs the callback early enough on Town; other maps and the PC loader are
  documented but not re-run here.
- **Map key stability for modded maps**: `mapname` is lowercased and must match
  `[a-zA-Z0-9_]{1,64}`, otherwise the level is inert.
- **VM cost** of the per-level schema fingerprint (one SHA-256 over the schema
  table per map start) is not measured.

## 10. Next three experiments

1. **PC lab run with a stub adapter** (backed-up profile): capture a constant
   state, verify one committed write per inter-round boundary, `end_game`
   destroying it, quit preserving it, and that the archived keys reach the
   mod's config after `writeconfig`. Success: file contains the new generation
   after a full restart; no summary screen on the quit seam.
2. **Android run with the same stub**: confirm the chained callback still holds
   the driver, the restore point runs once per level, no developer print is
   reached, and the save survives an app restart. Success: markers show
   `map_start` before the first spawner and one boundary per round.
3. **Menu quit path**: prove whether the stock pause-menu quit emits `end_game`;
   if it does, either move destruction behind an explicit game-over callback or
   make the quit seam run first. Success: abandon preserves, death destroys,
   measured on both targets.
