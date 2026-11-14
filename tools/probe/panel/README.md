# Saved Games panel rendering probe

Proves the two panel surfaces **in game**, on the shipped library, without the
integration task and without the pause menu. It builds `tools/probe/panel.sh`
from `mod/*.gsc` plus `main.gsc` and `zzz_sq_panel.gsc` from this directory; the
probe is never part of the release.

## Use a disposable profile

The probe writes into the **real** 16-slot store, because proving the list
needs rows the shipped index can read. Two safeguards, and one limit:

- It refuses to seed if any slot is engaged: a non-empty identity, a committed
  marker or a pending wrapper. Otherwise `store::write` would reuse the slot of
  a real save of the same map or, with a full pool, evict the oldest save
  (`mod/_savequit_store.gsc:181-198`). A refused run logs
  `t6sq_panel_seed_refused slot N …` and stops before opening anything.
- On the complete path it snapshots the 19 keys (`id`, `gen`, `meta`, `c0..c15`)
  of all 16 slots as exact dvar strings, and restores them at the end.
- A run interrupted before that restore (quit, crash, disconnect) **leaves eight
  fabricated committed rows behind**. The snapshot only covers the happy path.

So: use a profile with no saves, or back up its config first with
`tools/install_savequit.py`'s snapshot path or a plain copy, and do not run this
probe on a profile whose saves matter. Do not run it against a live Plutonium
installation you share.

## What it does

1. Waits for a connected player to spawn.
2. Refuses (logged) when a slot is engaged; otherwise snapshots all slot keys.
3. Seeds eight committed saves (distinct maps/slots, rounds 12..19) from
   `_savequit_schema::fields()` fallbacks, so the list has real rows without a
   capture adapter. Only identity, round and timestamp are supplied by the probe.
4. Opens the consultation list. Scroll it, then select or go back.
5. Waits for the next `start_of_round` (the round boundary) and opens the
   three-intent choice. Move, confirm, go back.
6. Destroys all eight seeded saves, then restores the snapshot.

The pause menu is not involved: `research/gsc-input-and-pause.md` proves it is
LUI, that no script runs while the server frame is paused, and that no GSC hook
exists on its Quit. SPEC §3.5 puts both surfaces on the in-world entry.

## Deploy and run

```sh
tools/probe/panel.sh                 # build (compiled bytecode) and deploy
tools/probe/panel.sh --build-only    # build only, no write
```

Then, with the game **closed** before the deploy:

1. Launch BO2 Zombies solo on any map (the probe's maps are its own rows; the
   surface under test is map-independent).
2. Wait for spawn plus ~2 s: seven rows appear, ordered `zm_transit`,
   `zm_prison`, `zm_tomb`, `zm_buried`, `zm_highrise`, `zm_nuked`, `zm_probe_06`.
   Timestamps start at `2026-10-29 18:53` UTC and decrease one hour per row.
   The initial range is `1-7 / 8`, selection on `zm_transit`, round 12.
3. Controls come from `mod/_savequit_input.gsc::bindings()` and nowhere else —
   that table is the single source, so read it before the run rather than
   trusting this list. Today it is `aim` = up, `attack` = down, `use` and
   `melee` = confirm, `frag` = back; on the stock PC binds that should be right
   mouse / left mouse / F (`+activate`) / Q / G for confirm-on-melee. Only
   `use`, `melee` and `aim` have an observed press (E3,
   `research/input-probes.md`); `attack` and `frag` never have. Record which
   physical input actually moved the marker, for each of the five, because the
   action semantics are unverified on the port (`mod/README.md`). There is no
   mouse path.
4. Minimal scroll sequence: tap/release DOWN seven times (expected left mouse,
   `attack`), avoiding auto-repeat. Capture `2-8 / 8`, first row `zm_prison`,
   last row
   `>  zm_probe_07 | ROUND 19 | 2026-10-29 11:53 | SAVED` in amber. This is
   actual scrolling: the first row has left the window. Tap/release UP once:
   range remains `2-8 / 8`, selection moves to `zm_probe_06`. Then BACK or SELECT
   closes the list. A selection only logs; it never loads a fabricated save.
5. Play to round 2. At the boundary the three-intent choice appears:
   `RESUME SAVED GAME`, `NEW GAME, REPLACE SAVE`, `NEW GAME, WITHOUT SAVING`.
   Move, confirm one, and the run ends.
6. Capture screenshots of: the initial seven-row list, the list scrolled/selected,
   the choice with three rows. Check on each one that no stock counter, chrono,
   get-up bar or match-start banner draws over the panel.

## Reading the audit trail

No `PrintLine` is used (it is reported to crash the port). Each surface writes
one `logprint` line, so the trace lands in the game's script log:
`players/mods/panel-probe/games_mp.log` on Android (the round-gate probe proved
that path) and the PC console log.

```
t6sq_panel_list seeded 8|list_open|select zm_probe_06 1
t6sq_panel_choice ...|choice_open|intent resume
t6sq_panel_done ...|restored
```

`t6sq_panel_seed_refused slot N …` means the probe touched nothing: use a
disposable profile. A `seed_failed <level.sq_error>` trace means the seeded save
did not validate and the list will show its empty state instead — attach that
text to the report. `cmdexec` is not used: it is registered in neither builtin
table, it is a Plutonium runtime addition proven on PC only.

## Limits

- PC first, then Android compiled build. `getdvar` is a dedicated guest VM
  operation, established in `research/panel-hud-static-audit.md`; its absence
  from the conventional builtin table is not a missing-call blocker.
- The default PC profile is `elo` (corrected from `steamuser`). Explicitly set
  `T6_MODS_DIR` and `T6_STORAGE_ROOT` for the authorized disposable profile.
  This task did not deploy or launch anything.
- A list closes at `between_round_over`; finish the scroll capture before it.
  Choice survives that event. The probe opens choice four seconds after
  `start_of_round`, so it does not itself prove same-tick map-start ordering.
- Stock category occupancy remains unknown. The 23-element retained pool (12
  drawn in list mode, 9 in the choice) leaves at most 8 slots of the shared
  31-per-category client copy for the stock HUD, which is deliberate margin and
  not proof that the stock total fits; `hud_lint` fails if the pool grows past
  that margin (`research/panel-hud-static-audit.md`, budget supersession).
- The probe does not install the real save lifecycle: a seeded save is a
  schema-valid row, not a captured game state. Loading it is out of scope.
- A screenshot proves the rendering; it does not prove TV readability at
  distance or that a controller and a keyboard can reach the mapped buttons
  beyond the inputs used for the run.
- The snapshot restores the probe's own writes only on the complete path. An
  interrupted run leaves the eight fabricated rows; re-running on the same
  profile then refuses, and the profile must be reset.
