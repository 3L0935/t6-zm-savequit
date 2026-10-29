# Saved Games panel rendering probe

Proves the two panel surfaces **in game**, on the shipped library, without the
integration task and without the pause menu. It builds `tools/probe/panel.sh`
from `mod/*.gsc` plus `main.gsc` and `zzz_sq_panel.gsc` from this directory; the
probe is never part of the release.

## What it does

1. Waits for a connected player to spawn.
2. Seeds two committed saves (`zm_transit` round 12, `zm_prison` round 7) from
   `_savequit_schema::fields()` fallbacks, so the list has real rows without a
   capture adapter. Only identity, round and timestamp are supplied by the probe.
3. Opens the consultation list. Scroll it, select a row, go back.
4. Waits for the next `start_of_round` (the round boundary) and opens the
   three-intent choice. Move, confirm, go back.
5. Destroys both seeded saves.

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
2. Wait for the spawn, then ~2 s: the list appears with two rows, `ROUND 12` /
   `ROUND 7` and the dates `2026-10-29 18:53` / `2026-10-28 15:06` (UTC).
3. Controls (default bindings): `1` = up, `3` = down, `F` = select, `G` = back.
   There is no mouse path. Move down once (amber marker follows), select a row
   (the panel closes; the loader callback gets the map and generation), then the
   probe reopens nothing: press nothing more.
4. Play to round 2. At the boundary the three-intent choice appears:
   `RESUME SAVED GAME`, `NEW GAME, REPLACE SAVE`, `NEW GAME, WITHOUT SAVING`.
   Move, confirm one, and the run ends.
5. Capture screenshots of: the list with two rows, the list scrolled/selected,
   the choice with three rows.

## Reading the audit trail

No `PrintLine` is used (it is reported to crash the port). Each surface writes
one `logprint` line, so the trace lands in the game's script log:
`players/mods/panel-probe/games_mp.log` on Android (the round-gate probe proved
that path) and the PC console log.

```
t6sq_panel_list seeded 2|list_open|select zm_transit 1|close
t6sq_panel_choice choice_open|intent resume|close
t6sq_panel_done done
```

A `seed_failed <level.sq_error>` trace means the seeded save did not validate
and the list will show its empty state instead — attach that text to the
report. `cmdexec` is not used: it is registered in neither builtin table, it is
a Plutonium runtime addition proven on PC only.

## Limits

- PC first (source scripts load), then the port with the compiled build. On the
  port the seeded saves and the list itself depend on `_savequit_store::raw`,
  which reads every key with `getdvar`; `getdvar` is **not** in the extracted
  guest builtin table (`setdvar` is). If the port does not register it at
  runtime, `open_list` cannot even show its empty state there. That is a storage
  core question, not a panel one, and the first phone run answers it: a
  `seed_failed` line or an aborted thread means the read path needs a different
  accessor before the populated list can be accepted on Android.
- The probe does not install the real save lifecycle: a seeded save is a
  schema-valid row, not a captured game state. Loading it is out of scope.
- A screenshot proves the rendering; it does not prove TV readability at
  distance or controller/keyboard reachability of the mapped buttons beyond the
  one controller used for the run.
