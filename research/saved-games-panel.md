# Saved Games panel in GSC

2026-10-29, task 41237448.

> Superseded note: the Lua LUI recommendation in
> [frontend-menu.md](frontend-menu.md) predates the measured frontend closure
> and does not apply to this panel. The port loads no frontend Lua outside its
> zones (SPEC §3.1), so the panel is drawn in game by GSC. `frontend-menu.md`
> stays as the record of why the frontend route is closed, not as a design.

## Where the panel exists

Only in a **hosted match**: a live player, the gameplay HUD and script time are
all required. There is no separate pre-host lobby surface and no hosted waiting
room to target. The two surfaces are:

1. the short choice asked at map start when a save exists for that map
   (resume / new game replacing the save / new game without saving);
2. the scrolling list opened from the pause context.

Entry points are integration, not panel work: the map-start question and the
pause entry belong to task 36ccef6d and c374c500. The panel exposes open, close,
navigate and select; it installs no hook and knows nothing about pause.

## What was built

| File | Role |
| --- | --- |
| `mod/_savequit_index.gsc` | metadata-only index and generation recheck |
| `mod/_savequit_panel.gsc` | pure model, window, texts, UTC date |
| `mod/_savequit_input.gsc` | single binding table and debounce |
| `mod/_savequit_hud.gsc` | HUD elements, button polling, think loop |
| `tools/lib/panel_tests.py` | offline acceptance for index/model/input |

Public surface (`scripts\zm\_savequit_hud`):

```c
open_list( player, on_select, on_close )          // pause list
open_choice( player, entries, on_select, on_close ) // three intents
close( player )
is_open( player )
```

Callbacks: `on_select( player, map, generation )` for a list row,
`on_select( player, key )` for a choice entry, `on_close( player )` on back.
They run after the panel destroyed its own HUD, so the caller owns the next
screen. Choice entries are `{key, label}` structs.

## Index read path

`scan()` iterates the 16 physical slots and reads only `_id`, `_gen` and
`_meta`. A row is accepted when the identity is a valid map key, the marker is
`committed`, version and schema fingerprint match the compiled contract,
generation is at least 1, bank is 0 or 1, and the bank-indexed metadata matches
the marker generation and the identity, with a positive round and a
non-negative timestamp. No chunk is read, nothing is repaired or written, and
`level.sq_error` (owned by writers) is saved and restored. An inconsistent slot
is skipped, counted in `level.sq_index_corrupt` and explained in
`level.sq_index_diag`; the rest of the list stays usable.

Rows are sorted newest first by timestamp, unknown timestamps last, slot number
breaking ties. No string comparison is used, so the order is identical on both
builds.

Confirmation never trusts the displayed row: `recheck()` rebuilds it from the
marker only. A replaced or destroyed save fails the check, the panel shows
`SAVE NO LONGER AVAILABLE`, re-scans and stays open. It never resumes a stale
generation and never half-applies one.

## Rendering and input

Centred safe-area layout: dimmed full-screen backdrop, title, three columns
(map, round, date), 7 rows of 34 px, scroll label (`2-8 / 12`), message line and
two footer lines. The selected row is amber and prefixed `>  `. The choice
surface reuses the same renderer with 3 rows and one column. Font scales 1.5 for
rows, 2.2 for the title, 1.1 for prompts. Element field names and calls are
copied from PC stock scripts: `_zm.gsc:4588` (`newclienthudelem`, `alignx`,
`aligny`, `horzalign`, `vertalign`, `y`, `foreground`, `fontscale`, `alpha`,
`color`, `hidewheninmenu`, `settext`), `_zm_game_module.gsc:373` (fullscreen
`black` shader) and `_zm_utility.gsc:313`.

Input goes through one table: `actionslotone` = up, `actionslotthree` = down,
`use` = confirm, `frag` = back, with press edge, 8-tick delay and 3-tick repeat
on a frame counter. That counter, not `gettime()`, drives the repeat so a paused
clock cannot freeze the debounce. The polling primitives are proven on PC stock
scripts (`_zm_devgui.gsc:387` polls an action slot with exactly this
press-then-wait-while-held pattern; `_zm_utility.gsc:448` waits on the use
button). The mapping is a deliberate fallback: no directional or axis builtin is
registered on either build, and nothing proves these four actions are the d-pad
on the port. Replacing `bindings()` is the only change a proven mapping needs.

The panel never pauses, never calls `setmatchflag` and never touches the native
pause menu. The loop runs at 20 Hz, yields on every iteration and leaves on
close, death or disconnect; `release()` destroys every element it created and is
idempotent.

## Evidence

Offline, 2026-10-29:

```
timeout 600 tools/test_roundtrip        -> Ran 50 tests, OK
timeout 600 tools/build_mod.sh --compile-gsc --output /tmp/opencode/sq-build
                                        -> mod.ff   c7261de15b6faa3cc40ccc00f3b335736070c7ee9e711e809d80509b423ee69d
                                           mod.iwd  0642a5151a8641514e62d0b2fdc31cd28e628b69581aa386bf2a082fe612609e
                                           scripts in the IWD start with 80 47 53 43 (compiled GSC)
timeout 600 tools/test_build_mod.sh     -> PASS
```

The 12 panel tests execute the real `_savequit_index`, `_savequit_panel` and
`_savequit_input` sources through `tools/lib/gsc_offline.js`. They assert: index
matches the Python `Store.list_saves` metadata for 12 saves; no `_c*` dvar is
read while listing; corrupt metadata, incompatible version, pending-only and
destroyed slots are not listed; 12 rows scroll to `2-8 / 12` with the right
window and wrap to row 12 going up; a short list does not scroll; confirm/back
actions; the 3-entry choice reuses the model; UTC dates match Python at 0, 1,
`1793300000` and `2147483647`; press/repeat/release/debounce ticks; recheck
rejects a replaced generation and a destroyed save without reading payload.
`_savequit_hud.gsc` is engine-only (HUD, buttons, threads, `[[ ]]`) and is
excluded from the source runner; gsc-tool compiles it.

## Expected interface from the integration task (36ccef6d)

Not implemented here, so the contract is explicit:

```c
// pause context: one entry labelled "Saved Games" opens the list.
scripts\zm\_savequit_hud::open_list( player, ::savequit_on_select, ::savequit_on_close );

// map start with an existing save: ask the three intents.
entries = [];
e = spawnstruct(); e.key = "resume";        e.label = "RESUME SAVED GAME";        entries[entries.size] = e;
e = spawnstruct(); e.key = "new_replace";   e.label = "NEW GAME, REPLACE SAVE";   entries[entries.size] = e;
e = spawnstruct(); e.key = "new_nosave";    e.label = "NEW GAME, WITHOUT SAVING"; entries[entries.size] = e;
scripts\zm\_savequit_hud::open_choice( player, entries, ::savequit_on_intent, ::savequit_on_close );
```

`savequit_on_select( player, map, generation )` hands the loader a map and the
generation the panel rechecked; the loader must read that generation and refuse
if it moved again. `savequit_on_close( player )` must restore whatever the
integration covered (the pause menu stays a LUI surface; reopening it from GSC is
not this task's claim). Nothing else from the integration is assumed: no global
name, no level field, no main.gsc include.

## Unverified

- No in-game screenshot or video was produced: there is no entry hook yet
  (36ccef6d is blocked on the Codex quota until 2026-10-30 03:40) and no pause
  input owner. The panel has never been drawn by the engine.
- Whether script time and script input keep running while the native pause menu
  is open; whether `hidewheninmenu = 0` keeps the panel visible over it.
- Whether `actionslotone`/`actionslotthree` are reachable with a controller and
  keyboard on PC and on the port; whether `usebuttonpressed()` is consumed by
  gameplay while the panel is open.
- The exact geometry: `alignx`/`x` anchoring, column positions, font scales and
  TV readability are a reading of stock scripts, not a screenshot.
- UTC date: the stored `timestamp` is still a schema TODO
  (`TODO:owl:restart-stable wall clock`); the panel treats it as epoch seconds
  and prints `--` for 0.
- Android compile/load/rendering path.

## Next experiments

1. Once 36ccef6d lands, open the list from its pause seam on PC with two real
   saves and one corrupt index: screenshot the list, scroll to the last row,
   select, go back, reopen. Capture the log and the element count.
2. Repeat a single-row list in the pause menu and check whether the think loop
   advances while paused; if it does not, drive navigation from the pause
   surface's own input path instead of the 20 Hz poll.
3. With task b8406a41's input evidence, replace `bindings()` with the proven
   directional mapping and repeat experiment 1 on the Android port with a
   controller and a keyboard, then with 9+ saves to force scrolling.
