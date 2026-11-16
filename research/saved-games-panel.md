# Saved Games panel in GSC

2026-10-29, task 41237448.

> Superseded note: the Lua LUI recommendation in
> [frontend-menu.md](frontend-menu.md) predates the measured frontend closure
> and does not apply to this panel. The port loads no frontend Lua outside its
> zones (SPEC §3.1), so the panel is drawn in game by GSC. `frontend-menu.md`
> stays as the record of why the frontend route is closed, not as a design.

## Rendering audit, 2026-11-01

This section supersedes the older column and fixed-pool descriptions below.
The renderer allocates **one retained pool of 23 elements** per player, backdrop
included, on the first open and reuses it in both modes: backdrop 1, title 1,
heading 1, message 1, seven rows, two prompts, inventory heading 1, inventory
text 1, eight perk slots. What is *drawn* per mode is smaller — at most 12
elements in list mode (backdrop, title, status/message, two prompts, up to
seven rows) and at most 9 in the choice (backdrop, title, "ACTIONS" heading,
three rows, status, two prompts, plus the inventory when the provider supplies
it). The eight perk slots are drawn only for the choice surface's loadout and
are hidden by alpha elsewhere. Those numbers are asserted, not read off prose:
`tools/lib/panel_tests.py` checks `allocations == 23` and the per-mode counts,
and `hud_lint` checks the pool arithmetic against the guest copy ceiling. These
counts exclude stock HUD occupancy; the shared per-category limit is discussed in
[panel-hud-static-audit.md](panel-hud-static-audit.md). Rows are reallocated
only when the visible count changes, not on a polling tick. All text written
by the adapter goes through `text_elem`, which sets alpha to zero for empty
text and restores the requested alpha otherwise. `release` does not destroy the
pool: it clears every text and alpha and leaves the elements allocated, because
`destroy()` residue on the port is unmeasured; `discard_elem`/`destroy()` is
still used for the two standalone elements (boundary notice, phase banner).

The list uses a centred title at y=-160, left-anchored rows at x=40 and
 y=-80..100 in steps of 30, a combined status at y=128 and prompts at y=188
and 212. Choice uses a centred title at -150, rows at -70/-5/60 and combined
status/prompts at 188 (see the composition revision below). Coordinates and separations are measured from the real
GSC constants by the offline tests, not from rendered glyphs. The backdrop uses
fullscreen anchoring. Stock PC scripts and both builtin tables supporting these
fields and methods are cited in `panel-hud-static-audit.md` sections 1 and 2;
`make` assigns `font = "default"`, `fontscale`, `alignx`, `aligny`, `horzalign`
and `vertalign`, and calls `newclienthudelem` and `settext`. Field assignment
and registration do not establish actual Android font metrics or available font
assets. The geometry budget in `hud-provider.md` is explicitly hypothetical.

### Unverified

No frame or device was used in this task. Glyph dimensions, clipping, resolution
scaling, flicker and shared HUD occupancy are not established by these coordinate
checks; no clean Android rendering or absence of an engine crash is claimed.
Next experiments: (1) capture the probe's list, scroll and choice on PC at two
resolutions, including empty and long text; (2) repeat on Android and record font
metrics, clipping and pool occupancy; (3) close and die with each surface open,
then inspect residual elements and server responsiveness. The probe builds without
integration but writes synthetic saves, so its disposable-profile protocol applies.

## Where the panel exists

Only in a **hosted match**: a live player, the gameplay HUD and script time are
all required. There is no separate pre-host lobby surface and no hosted waiting
room to target. The two surfaces are:

1. the short choice asked at map start when a save exists for that map
   (resume / new game replacing the save / new game without saving);
2. the scrolling consultation list, opened from the same in-world entry in a
   running round (SPEC §3.3/§3.5).

Entry points are integration, not panel work: the map-start question and the
in-world entry belong to task 36ccef6d. The panel exposes open, close, navigate
and select; it installs no hook and knows nothing about the pause menu. The
pause menu is not a surface: it is LUI and no script thread runs while the
server frame is paused (`research/gsc-input-and-pause.md` §3.1, §4.1), and the
pilot's 2026-10-29 arbitration moved both surfaces out of it.

## What was built

| File | Role |
| --- | --- |
| `mod/_savequit_index.gsc` | metadata-only index, generation recheck, `find()` helper |
| `mod/_savequit_panel.gsc` | pure model, window, texts, UTC date, map truncation, opacity |
| `mod/_savequit_input.gsc` | single binding table, debounce and open-state seeding |
| `mod/_savequit_hud.gsc` | HUD elements, layers, button polling, think loop |
| `tools/lib/panel_tests.py` | offline acceptance for index/model/input |
| `tools/lib/hud_lint.py` | engine-call lint against both builtin tables |
| `tools/probe/panel/` + `tools/probe/panel.sh` | in-game rendering probe (not shipped) |

Public surface (`scripts\zm\_savequit_hud`):

```c
open_list( player, on_select, on_close )          // consultation list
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

The layout is anchored the way the stock scripts anchor, not with absolute
coordinates. The 640x480 HUD space spans **-320..320** horizontally and
**-240..240** vertically (largest stock x seen: `_zm_sidequests.gsc:712`,
x = 320). The MAP column uses `horzalign = "left"` + `x = 40`, following
`_zm_timer.gsc:26-30` (left + `x = 10`); ROUND is centred at `x = 0`; DATE uses
`horzalign = "right"` + `x = -40`, the mirror of the left anchor (a positive x
from a right anchor would sit outside the safe area). The footer ends at
y = 212, inside the bottom edge, instead of straddling it: stock anchors the
footer by the bottom edge (`_zm_laststand.gsc:495-496`, `vertalign = "bottom"`,
`y = -170`).

Layers are explicit, because two elements at the same `sort` have no defined
draw order. Nothing in the extracted scripts hides the gameplay HUD, so the
panel has to clear it rather than share its range. Observed stock sorts, checked
in the local decompilation on 2026-10-29:

| sort | element | evidence |
| --- | --- | --- |
| -3 | backdrop of a hud frame | `_hud_util.gsc:490`, `_hud_util.gsc:545` |
| -2 | bar of the same frame | `_hud_util.gsc:441`, `_hud_util.gsc:506` |
| -1 | frame border | `_hud_util.gsc:464`, `_hud_util.gsc:525` |
| 0 | fade-to-black | `_zm_gametype.gsc:950` |
| 1 | `create_simple_hud`, team icons | `_zm_utility.gsc:329` (`hud.sort = 1;`), `_zm_gametype.gsc:733/1162` |
| 2 | chrono, last-stand get-up bar | `_zm_timer.gsc:31`, `_zm_laststand.gsc:1256` |
| 3 | chrono glass | `_zm_timer.gsc:39` |
| 20 | sidequest stage text | `_zm_sidequests.gsc:711` |
| 21 | effect element | `_createfx.gsc` |
| 50 | default fade-to-black duration helper | `_hud.gsc:109` |
| 100 | game-over background | `_zm.gsc:4784` |
| 1001 | match-start banner, waiting-for-players | `_hostmigration.gsc:232/239`, `_hud_message.gsc:1229` |

The map-start choice is opened exactly when the 1001 banner can be on screen, so
the panel starts above it: backdrop `sort = 1002` (shape from
`_zm_gametype.gsc:946/950`), body text `1003`, status lines (message, empty-list
caption) `1004`. Two elements at the same `sort` have no defined order, so the
three layers never share a value.

The element pool is fixed at open, so drawing also switches alpha:
`_savequit_panel::opacity()` returns 1 for a non-empty string and 0 otherwise,
and `draw()` applies it to the empty-list caption, the message and the scroll
label. Without that, the "NO SAVED GAMES" caption (created at alpha 0) would
never appear, and a cleared message would keep the previous text painted.

Map keys are truncated: `_savequit_store::map_valid` accepts up to 64
characters and modded maps are in scope, so the MAP cell renders at most 16
characters (`getsubstr(0, 13)` + `...`) to keep the ROUND and DATE columns
readable. ASCII dots rather than U+2026, whose glyph is not proven in the game
font.

Element field names and calls are copied from PC stock scripts: `_zm.gsc:4588`
(`newclienthudelem`, `alignx`, `aligny`, `horzalign`, `vertalign`, `y`,
`foreground`, `fontscale`, `alpha`, `color`, `hidewheninmenu`, `settext`),
`_zm_gametype.gsc:946/950` (fullscreen `black` shader) and
`_zm_utility.gsc:313`.

Input goes through one table, `mod/_savequit_input.gsc::bindings()`, and those
are the only rows: `aim` = up, `attack` = down, `use` and `melee` = confirm,
`frag` = back, with press edge, 8-tick delay and 3-tick repeat on a frame
counter. That counter, not `gettime()`, drives the repeat so a paused clock
cannot freeze the debounce. The button-to-event mapping is **not** repeated in
this document or in `mod/README.md`: it drifted before (this section and the
probe README still named `actionslotone`/`actionslotthree` two revisions after
the table changed), so the table is the single source and `hud_lint` fails if a
bound name stops being a real button read.

What grounds the table (`research/gsc-input-and-pause.md` §1.1-§1.5, both
builds): the input surface is 16 real `*buttonpressed` reads, each testing bits
of the current *and* previous button word and returning one bool, plus a
`buttonpressed` hard-wired to `0` (`0x83`; guest `0xa15b3c`, PC `0x857ff0`), three
shared stubs (`getnormalizedmovement`, `getnormalizedcameramovement`,
`getcontrollertype`; guest `0x3941cc`, PC `0xa30d90`) and five `press*` writers
that inject bot input. No name in either binary contains `dpad`, `axis`, `stick`,
`thumb`, `mouse` or `input`, so a panel can be drawn by GSC but driven only by
bit reads.

`tools/lib/hud_lint.py` enforces that surface, not just registration:

- no mod file may call `buttonpressed`, the three stubs or a `press*` writer;
- every button reached by `pressed()` must be one of the 16 real reads, and the
  set of 16 is *derived* from both inventories (a table that gains or loses a row
  fails the count instead of moving the mapping silently);
- the binding table is one bit per button (no button bound twice), its event
  vocabulary equals the one `_savequit_panel::action()` implements, all four
  events are reachable, and `pressed()` dispatches every bound name.

Runtime grounding exists for three of the five buttons: E3 on PC
(`research/input-probes.md`) measured press/release edges for `use`
(`+activate`/E), `melee` (Q) and `ads` (right mouse) with a hudelem panel on
screen, including inside `freezecontrols(1)`. `attack` and `frag` are registered
on both builds but have no observed press, and nothing at all was measured on the
port, so which physical control each name is there remains open
(`notes/STATUS.md`, Android E3 blocked).


The debounce is seeded at open: `open()` reads the buttons once and passes that
vector to `input::state(rows, down)`, which marks them held and suppressed
(`next = -1`) until they are released. A `use` already held when the panel
appears therefore cannot confirm an intent by itself, which matters most on the
map-start choice where the first entry is "resume" and the second replaces the
save. A released-to-pressed transition is required, as in `_zm_devgui.gsc`.

Each think tick re-checks `is_open(self)` and the session token
(`panel::live`) **before every event**, not only around the loop. A confirm or a
back closes the panel and may invoke a callback that opens another one; an event
queued in the same frame would otherwise reach `action(undefined, …)` or act on
the new panel's model. The test harness exercises the predicate directly
(`op = guard`) because the loop itself is engine-only.

The panel never pauses, never calls `setmatchflag` and never touches the native
pause menu. The loop runs at 20 Hz, yields on every iteration and leaves on
close, death or disconnect; `release()` destroys every element it created and is
idempotent. A disconnect kills the thread (`endon`) and the client is gone, so
nothing needs restoring. Death is different: the loop ends with the panel still
open, so the tail reads `was_open` and `sq_panel_back` **before** `release()`
clears them, and when the session token still matches, it releases the HUD and
calls `on_close`. Without that, a player who died with the panel open would never
get the controls and trigger back. The predicate is `panel::restore_back()`, kept
out of the engine file so the harness can execute it
(`test_restore_back_only_fires_for_an_undecided_panel`).

## Evidence

Offline, 2026-10-29 (iteration 3):

```
timeout 600 tools/test_roundtrip        -> Ran 62 tests, OK
timeout 600 tools/build_mod.sh --compile-gsc --output /tmp/opencode/sq-build-it3
                                        -> mod.ff   c7261de15b6faa3cc40ccc00f3b335736070c7ee9e711e809d80509b423ee69d
                                           mod.iwd   4a634f1e050dfc18e78cd8fad83b3be7c1265b47e828d0914b6a0ceadd7027ff
timeout 600 tools/test_build_mod.sh     -> PASS
timeout 600 tools/probe/panel.sh --build-only
                                        -> probe mod.iwd 43a3c0f953ac29cbd3ca3ca80e47430bac1192a5e1b8e9e4bdb104f5235eb79d
```

Iteration 2 result, for the record: `Ran 60 tests, OK`, `mod.iwd
1b2163cf…`. `mod.ff` is unchanged because the scripts travel in the IWD.

The panel tests execute the real `_savequit_index`, `_savequit_panel` and
`_savequit_input` sources through `tools/lib/gsc_offline.js`. They assert: index
matches the Python `Store.list_saves` metadata for 12 saves; no `_c*` dvar is
read while listing; corrupt metadata, incompatible version, pending-only and
destroyed slots are not listed; 12 rows scroll to `2-8 / 12` with the right
window and wrap to row 12 going up; a short list does not scroll; confirm/back
actions; the 3-entry choice reuses the model; UTC dates match Python at 0, 1,
`1793300000` and `2147483647`; press/repeat/release/debounce ticks; recheck
rejects a replaced generation and a destroyed save without reading payload.

Iteration 2 added: the empty list renders `NO SAVED GAMES` with
`opacity(empty) = 1` while the message and scroll label are at 0, and a filled
list flips all three the other way; a 64-character modded map key renders as 16
characters ending in `...` and never reaches the ROUND column; `panel::live`
rejects a closed panel and a replaced session token; a button held at open
produces no event until it is released and pressed again; `find()` returns the
row for a known map and null otherwise; and `hud_lint` verifies every engine
call of `_savequit_hud.gsc` against both builtin tables, plus that every button
in `bindings()` has a polling branch in `pressed()`. Because the HUD file cannot
run offline, four source-shape guards cover what the review found by reading:
the per-event loop checks `live(is_open, token, session)` before `handle`; the
loop tail reads `was_open` and `sq_panel_back` before `release()` and calls the
callback only through `restore_back`; every layer sits above 1001; and `draw()`
sets the alpha of the empty caption, message and scroll label from
`panel::opacity()`.

Iteration 3 fixed what review 2 found. The layers moved from 0/2/3 to
1002/1003/1004 after checking the real stock sort range (the table above): the
old values were inside the gameplay HUD, so the chrono, team icons and last-stand
bar would have drawn over the backdrop, and body/status shared sorts with stock
elements. The probe no longer seeds over a real store: it refuses when any slot
is engaged, snapshots the 304 keys and restores them, and its README requires a
disposable profile and names the interruption risk. A death exit now calls
`on_close`, tested through `panel::restore_back` (`Ran 62 tests, OK`). Five false
citations were corrected: `create_simple_hud` is `sort = 1`, not 2
(`_zm_utility.gsc:329`); sort 2 is the chrono at `_zm_timer.gsc:31`; and in
`_hud_util.gsc` the backdrop is 490/545 (`-3`), the bar 441/506 (`-2`), the frame
464/525 (`-1`).

`_savequit_hud.gsc` itself stays engine-only (HUD, buttons, threads, `[[ ]]`)
and is excluded from the source runner; gsc-tool compiles it.

## Expected interface from the integration task (36ccef6d)

Not implemented here, so the contract is explicit:

```c
// in-world entry (SPEC §3.3/§3.5): the consultation list.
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
integration covered (the in-world trigger, the controls it froze). It now fires
on back, when a callback replaces the panel, and **on an undecided exit (death)**,
so it is the single restore point. Nothing else from the integration is assumed:
no global name, no level field, no main.gsc include.

**The panel does not consume game input.** `usebuttonpressed` /
`fragbuttonpressed` / the two action-slot methods are read-only polls: the same
press still reaches the player underneath (weapon swap, reload, interaction)
while the panel is open. The integration must freeze the player's controls at
`open_list` / `open_choice` and thaw them in `on_close`; the mechanism (client
dvar, input lock, script flag) belongs to the integration, not to the panel. The
E3 acceptance run must show that the panel's polling still works while those
controls are frozen, otherwise the freeze either does not cover the mapped
inputs or kills the panel. The integration can ask whether a save exists for the map it is
starting with
`scripts\zm\_savequit_index::find(scripts\zm\_savequit_index::scan(), map)` and
still has to recheck the returned row before resuming.

`open_list`/`open_choice` return 0 and draw nothing when the player or the rows
are missing, and the choice refuses more than three entries. Opening while a
panel is already open closes the old one first and bumps the session token, so
the old loop cannot release the new HUD.

## In-game proof

`tools/probe/panel.sh` assembles the probe from `mod/*.gsc` (the shipped
library) plus `tools/probe/panel/`. It seeds two committed saves from
`_savequit_schema::fields()` fallbacks (map/round/timestamp only), opens the
list at map start, then the three-intent choice at the next `start_of_round`,
destroys the seeds and restores its snapshot afterwards. Seeding now refuses
when any slot is engaged (non-empty identity, committed marker, pending
wrapper), because `store::write` would otherwise reuse a real save's slot or
evict the oldest save (`_savequit_store.gsc:181-198`); the 19 keys of the 16
slots are snapshotted as exact dvar strings and restored at the end. A run
interrupted before the restore still leaves the two fabricated rows, which is
why `tools/probe/panel/README.md` requires a disposable profile and lists the
risk. No pause menu is involved. Progress goes to
one `logprint` line per surface (`t6sq_panel_list`, `t6sq_panel_choice`,
`t6sq_panel_done`), which is registered on both builds and proven on the port by
`tools/probe/android-gate`; `cmdexec` is not in either table and is not used.
Run protocol: `tools/probe/panel/README.md`.

Status: the probe **builds and compiles** (gsc-tool, 2026-10-29, probe build
`mod.iwd` sha256 `906b3d98b43450ae8c120fa808bcab7114edbf49971d4c9f398793d370328290`)
but has not been launched. The screenshots are the remaining acceptance step,
and they need a game session on the host.

One portability limit found while wiring the probe: `_savequit_store::raw` reads
every key with `getdvar`, and `getdvar` is **not** in
`research/evidence/guest-builtins.json` (`setdvar` and `setdvarint` are). It works
on Plutonium PC (the persistence probe read a value across a restart), so this
is a port question owned by the storage core: if the port does not register it
at runtime, `open_list` cannot scan there at all, not even to show its empty
state. The first phone run answers it.

## Unverified

- No in-game screenshot or video exists yet: the probe above is built and
  deployed by a script but no run has been made. The panel has never been drawn
  by the engine.
- Whether any button is reachable with a controller and keyboard on PC and on
  the port, and which physical control each mapped name is there; whether
  `usebuttonpressed()` is consumed by gameplay while the panel is open. E3 on PC
  (`research/input-probes.md`) observed `use`, `melee` and `ads` edges under
  `freezecontrols(1)`; `attack` and `frag` have no observed press and nothing was
  measured on the port, so the mapping stays provisional (superseded claim: this
  bullet used to name `actionslotone`/`actionslotthree`).
- The exact geometry: the anchors, column positions and font scales follow the
  stock pattern, but no screenshot proves TV readability, that a 16-character
  map key and the centred ROUND column do not collide at the real glyph width,
  or that the backdrop alpha is right over a bright scene.
- Whether the layer sorts (`layer_back/body/front/notice/status` = 1002/1003/
  1004/1005/1006) sit above every stock HUD element drawn at the same time. The
  stock literals found in the recovered tree stop at 1001, and the layers are
  five distinct values; no stock script was run to compare at runtime.
  (Superseded claim: this bullet used to cite "2 and 3", the pre-2026-11-01
  layout, which sat inside the gameplay HUD range.)
- UTC date: the stored `timestamp` is still a schema TODO
  (`TODO:owl:restart-stable wall clock`); the panel treats it as epoch seconds
  and prints `--` for 0.
- Android compile/load/rendering path: the HUD calls are registered in the guest
  image, but no frame was ever drawn there. On the port the probe's seeded rows
  also depend on the storage core's dvar read path, which is unproven there.

## Superseded

The iteration-1 report claimed the four polling methods were "proven on PC stock
scripts". That was wrong for `actionslotonebuttonpressed` and
`actionslotthreebuttonpressed`: they do not appear anywhere in the recovered PC
source dump (only `actionslottwobuttonpressed`, inside a dev block, at
`_zm_devgui.gsc:387`). The evidence is the builtin tables in
`research/evidence/`, as cited above.

The "scrolling list opened from the pause context" of iteration 1 is also
superseded: `research/gsc-input-and-pause.md` proves the pause menu is LUI and
that no script runs during the pause, so SPEC §3.5 moved both surfaces to the
in-world entry.

## Next experiments

1. Run `tools/probe/panel.sh`, then the protocol in
   `tools/probe/panel/README.md` on PC: screenshot the populated list, scroll to
   the last row, select, go back, then screenshot the three-intent choice. Check
   `t6sq_panel_*` in the probe config against the screenshots.
2. Repeat on the Android port with the same probe build and a controller, then
   with a keyboard; attach the two screenshots and the trace.
3. With a proven input mapping (nothing today), replace `bindings()` and repeat
   experiment 1 with 9+ saves to force a second scroll window.

## Composition revision, 2026-11-01

The three-intent surface uses a 640 x 480 logical canvas. The existing default
font, white text, gold selection and black backdrop are retained from the existing
panel. The stock PC backdrop and HUD field sources are cited in the HUD source;
the exact selection colour is an existing panel choice, not a verified stock colour.
The geometry is a layout hypothesis, not a measured phone rendering.

```text
 y=-150                 MAP - ROUND
 y=-110       ACTIONS                 LOADOUT
 y= -70       RESUME                  WEAPON / AMMO
 y= -50                               WEAPON / AMMO
 y= -30                               WEAPON / AMMO
 y= -10       NEW GAME                EQUIPMENT
 y=  30                               PERK       PERK
 y=  56       NEW WITHOUT SAVING      PERK       PERK
 y=  82                               PERK       PERK
 y= 108                               PERK       PERK
 y= 188                  STATUS / CONTROLS
```

Actions occupy the left half and loadout the right half, with headings and
consistent rows. Each perk appears once, as a proven map material or as text.
Weapon and equipment names retain the existing identifier fallback: no verified
id-to-display-name table was located in the available project artifacts. The PC
and Android AArch64 builtin tables list `getweapondisplayname` (respectively
`research/evidence/pc-builtins.tsv` and `research/evidence/guest-server-builtins.tsv`),
but registration alone does not establish its output or safety for unknown IDs. The
layout budget uses the existing unmeasured 8-unit glyph advance and 15-unit line
height from `research/hud-provider.md`. The old fallback layout in that document
is superseded for this surface by this revision.

### Unverified

Offline geometry is not visual acceptance. On PC and Android, open both the
saved-games list and the three-intent panel against a bright scene; capture the
Android surfaces with `adb exec-out screencap -p`, inspect readability, clipping,
spacing, selection, empty equipment, three weapons and mixed icon/text perks.
Do not claim device acceptance until the new build is actually running in those
captures.

## 2026-11-01: rejected Android capture and next candidate

The supplied `research/evidence/panel-layout/android-2327-rejected.jpg` is a
900 x 679 JPEG; the reported source display was 2448 x 1848 (approximately
4:3). In that image the action text is cut at the left edge and overlaps the
loadout. Multiple oversized captions overlap. The capture alone does not prove
whether these captions are stale elements or simultaneous current elements.
The earlier 640 x 480 coordinate and font metrics are hypotheses, not a measured
mapping to device pixels.

Candidate: move the column centres from -145/+145 to -105/+105, reduce dynamic
row fontscale from 0.8 to 0.35 and fallback perk text likewise, and narrow the
perk column spacing to 90. Keep the stock default font and existing colours.
On every choice redraw discard the previous row elements before allocating new
ones; clear alpha before destroying any panel element. This tests a smaller
layout and explicit lifecycle cleanup, but neither renderer scale nor destruction
semantics have been measured on Android. The icon grid, header and footer retain
the previous positions. The assumptions require device calibration.

### Unverified

No new screenshot establishes readability, actual bounding boxes, cleanup, or
absence of clipping. Build and capture protocol: close the game and back up the
phone game root and profile first. Run `timeout 600 tools/build_mod.sh --compile-gsc`;
run `python3 tools/install_savequit.py zip --output build/panel-candidate.zip`,
then `adb push build/panel-candidate.zip /sdcard/Download/panel-candidate.zip`.
Extract outside the game folder on the phone and run the Android install and
verify commands in `tools/INSTALL_SAVEQUIT.md` against the actual BO2 root. With an existing committed TranZit save,
launch local solo and restore to open the three-intent surface; capture before
the 10-second timeout using `adb exec-out screencap -p > choice.png`. Navigate
between actions and capture again to inspect ghosting. Open Saved Games at the
boundary and capture `adb exec-out screencap -p > list.png`. Record device,
build hash (`sha256sum build/mod/mod.iwd`), both images and whether text clips,
overlaps or leaves residual glyphs. The installer preserves config and has
its own backup and verification; do not overwrite loose scripts with an
untracked push. PC visual verification remains open too.

## 2026-11-01: startup choice deadline

The post-restore startup choice expires after 10,000 ms of game time, sampled
by the existing 50 ms entry poll. `_savequit_provider.gsc::startup_tick` records
`gettime()` and the HUD session; `startup_timeout_tick` closes only that same
session through `provider_panel(0)`. The regular close releases the HUD pool and
entry latch. A decision, dismissal, death or replacement cancels ownership of the
old deadline. Expiry does not change the current intent or write `sq_intent`.
The separate legacy synchronous gate retains its own timeout.

The PC x86 input probe in `research/input-probes.md` E3 establishes readable
buttons during `freezecontrols(1)`, not protection from zombie damage. The
user's 2026-11-01 device observation reports that the in-world choice does not
pause the game and zombies can down the player. No damage protection is added;
10 seconds limits exposure but does not prevent it. The same probe documents
that a tight `waittillframeend` loop froze the PC server.

Device protocol, PC then Android: with a committed save, launch solo and allow
restore to open the startup choice. Make no selection for 10 seconds; verify
that the panel disappears, gameplay continues, and the restored round remains
active. Repeat, select a deferred new-game choice before expiry, then relaunch
and verify the selected `sq_intent` is applied. Record platform, build, timing,
and video or logs. Separately test death and opening the consultation after a
choice to check that no stale timeout closes it.

### Unverified

The deadline, cleanup and deferred choice require the device protocol above;
o PC or Android runtime result is claimed by the offline tests. No protection
against zombie attacks during the panel is established.


## 2026-11-02: scale and shared retained HUD pool

> Pool size correction (2026-11-14): this section describes the 17-element
> candidate of that day. The current renderer keeps a **23-element** pool (the
> eight perk slots of the loadout were added with the choice inventory); the
> arithmetic is in the rendering audit above and asserted by
> `tools/lib/panel_tests.py` (`allocations == 23`) and `hud_lint`.

The candidate uses a single 17-element pool per player, backdrop included,
allocated on first open and reused in both modes. Perks use text only. Text uses
fontscale at least 1.0; the measured mapping and column anchors remain unchanged
(`panel-text-scale.md` §4). Text is bounded using an eight-unit glyph estimate;
multiline blocks extend down from their anchors. Retention mitigates residue; it
does not establish its cause or repair `destroy()`. The Android AArch64 client
copy ceiling is 31 elements per category, shared with the stock HUD
(`panel-hud-static-audit.md` §2); a 17-element mod pool does not prove the stock
and mod total fits.

### Unverified

Live stock occupancy, actual glyph widths and spacing, hiding and residue, and
rendering on PC and Android remain unverified. No device or deployment was used.
The offline layout uses estimated glyph advances and line heights.

### Single-run capture procedure

Using the established disposable-profile backup and deployment procedure, build
the candidate and materialize the probe from `panel-text-scale.md` §5.2 with a
20-second initial delay. In one local solo run record the startup choice, all
three selections and a full loadout, then record the probe pages and repeatedly
open, navigate and close the saved-games list. Retain the original frames,
resolution and build hash. Accept only if text fits both columns and the screen,
all labels are identifiable, no lines overlap and no old text survives a redraw,
mode switch or close. Reject on any failure. Repeat on PC and Android; neither
offline tests nor this procedure establishes the engine cause of residue.

### 2026-11-02: full-range round and weapon counters

> Pool size correction (2026-11-14): read "17 elements" below as the candidate of
> that day; the shipped pool is 23.

The choice header reserves space for the complete round before shortening the
map name, and the resume row uses `ROUND` followed by the complete value.
Weapon names and counters share a line when they fit; otherwise the counters and
upgrade marker move to a second line. Equipment moves below the LOADOUT heading,
leaving room for three two-line weapons above the perks. The shared pool remains
17 elements including the backdrop, with no icon shaders. The offline runner
checks the actual displayed text at round 2147483647 and three upgraded weapons
with both counters at 2147483647, as well as the estimated layout and pool
cycles. The Android AArch64 31-per-category limit remains shared with stock
HUD elements (see [panel-hud-static-audit.md](panel-hud-static-audit.md) §2).

#### Unverified

Actual glyph widths, stock occupancy, residue and rendering on PC and Android
remain unverified. In the single-run capture procedure above, include a save
with the maximum round and three upgraded weapons with maximum counters; reject
the candidate if any full counter, upgrade marker, equipment label or round is
missing, clipped or overlaps another line. Capture the scale probe in that same
run. No device, deployment or game launch was used for this revision.

## 2026-11-14: the mapping is grounded and enforced, the frame is still missing

Task `t_d410a63a` (Panneau Saved Games rendu en GSC). No gameplay, no device: the
acceptance that matters — a frame drawn by the engine — could not be produced,
and this section says exactly why and what is left.

### What changed

- **`mod/_savequit_input.gsc`: an unsourced claim removed.** The file stated
  "Measured on the port with a gamepad: the d-pad reads as actionslotone /
  actionslotthree but only partially (up and left)". No such run exists: E3 on
  Android is still blocked (`notes/STATUS.md`, `research/input-probes.md` verdict
  table), so the sentence presented a measurement nobody made. The header now
  cites only measured facts (the four address groups of
  `research/gsc-input-and-pause.md` §1.1/§1.4, the PC E3 edges of
  `research/input-probes.md`) and lists what is *not* proven: the physical
  identity of each name on the port, and whether `attack`/`frag` ever report an
  edge. The binding table itself is unchanged — `aim`/`attack` = up/down,
  `use`/`melee` = confirm, `frag` = back — so no behaviour moved.
- **`tools/lib/hud_lint.py`: the one-bit surface is now a test, not a comment.**
  Four guards: no mod file may call `buttonpressed` (hard-wired to 0), the three
  shared stubs (`getnormalizedmovement`, `getnormalizedcameramovement`,
  `getcontrollertype`) or a `press*` bot-input writer; every button reached by
  `pressed()` must be one of the 16 real reads, derived from both inventories so
  the count is checked rather than trusted; the binding table is one bit per
  button with an event vocabulary equal to `_savequit_panel::action()`'s and all
  four events reachable; and the pool arithmetic (23 pooled, two standalone
  elements) must stay under the measured 31-per-category copy ceiling with at
  least six slots left for the stock HUD.
- **Documentation drift closed.** `mod/README.md`, `tools/probe/panel/README.md`
  and this file still described the pre-rework mapping
  (`actionslotone`/`actionslotthree`) and a 12/6 or 17-element budget. The table
  in `mod/_savequit_input.gsc` is now the single source; the prose points at it.

### What this proves, and what it does not

Proven offline on this host: `panel_tests` + `hud_lint` + `provider_tests`
execute the real `_savequit_panel`/`_savequit_input`/`_savequit_hud` sources
against the mocked HUD (23 allocations, per-mode counts, geometry, alpha
transitions, scroll windows, release, death callback) and pass; `gsc-tool`
1.6.2.364 fuses the 79 modules (1,068 functions) into 6 compiled scripts with 0
warnings and 0 errors
(`mod.ff c7261de15b6faa3cc40ccc00f3b335736070c7ee9e711e809d80509b423ee69d`), and
`mod.iwd` is **byte-identical before and after** the input edit
(`e7741373f5426cebb0c106c9f79864ed269307d36100bfd4a0c2252c4484809b`) — the source
change was a comment, so no behaviour moved. The in-game probe itself also
builds from the shipped library on this host — `tools/probe/panel.sh
--build-only`, 0 warnings, probe `mod.iwd`
`e7a84fdeab278dfabc6c8baf154038504873215e50e7b1578ba4e63983f38400` — so the only
missing step is a machine that can run the game and a pair of hands.

Not proven, and unchanged by this task: that the engine draws the panel. No frame
exists for PC or Android, and the three experiments at the top of this file are
still the acceptance path.

### Why the frame was not produced here

The environment has neither target:

```
$ lsblk -o NAME,MOUNTPOINT          # sdb (931.5G) and sdc (931.5G): no mountpoint
$ ls /home/elo/HDD                  # No such file or directory
$ find /home/elo/SSD2TB /home/elo/HDD -maxdepth 6 -name t6zm.exe   # nothing
$ adb devices                       # "List of devices attached" — no device
```

The Plutonium prefix and its `t6zm.exe` live on an unmounted disk, the extracted
game tree at `/home/elo/SSD2TB/Games/pluto_t6_full_game` has no executable, there
is no T6Requiem APK under `/home/elo` (`/tmp/opencode/t6` is gone), and no phone
is paired. `artifacts/` is absent as well, which is why the full
`tools/test_roundtrip` is red on this host independently of this task: 282 errors
come from the stock-oracle fixtures reading missing
`artifacts/.../_zm_craftables.gsc` files, not from the panel (the panel tests do
not touch them). Restoring `artifacts/` from a primary checkout is a prerequisite
for any claim about the whole suite.

### Next three experiments, in order

1. With a disposable Plutonium profile on a host that has the game:
   `tools/probe/panel.sh` (it rebuilds probe `mod.iwd`
   `e7a84fdeab278dfabc6c8baf154038504873215e50e7b1578ba4e63983f38400`), then the
   protocol of `tools/probe/panel/README.md`.
   Screenshot the seven-row list, the scroll window, and the three-intent choice;
   record which physical input moved the marker for each of the five bound
   buttons. `attack` and `frag` are the two that have never been observed.
2. Same probe build on the port, pad then keyboard, with `adb exec-out screencap
   -p`; count category occupancy before and during the panel
   (`HudElem_UpdateClient 0xa2b7b4`, ceiling 31) and check that no stock counter,
   chrono or get-up bar is dropped once the 23-element pool is live.
3. Only then replace `bindings()` with the measured mapping — `hud_lint` keeps
   the replacement honest — and re-run experiment 1 with nine or more saves to
   force a second scroll window.
