# Saved Games panel: model, HUD rendering, text scale, input, startup choice

The in-game Saved Games panel drawn in GSC: its model, the HUD static audit, text scale on the port, input blockers, the HUD pool probe, the startup ask-before-restore choice, and the earlier frontend (LUI) feasibility study.

This file merges former standalone research documents, one part each. Section numbers carry the part letter (`§B.3` is section 3 of part B); a bare `§n` inside a part refers to that part. Short aliases defined in a part preamble (for example **AF**, **AL**) keep pointing at the part they name.

| Part | Former file | Subject |
|---|---|---|
| A | `saved-games-panel.md` | Saved Games panel in GSC |
| B | `panel-hud-static-audit.md` | Saved Games HUD: static audit and acceptance runbook |
| C | `panel-text-scale.md` | Panel text scale, anchors and residue: what the port's HUD renderer does |
| D | `panel-input-blocker.md` | Android startup panel blocker audit (2026-11-03) |
| E | `startup-panel-input.md` | Startup panel input audit (2026-11-03) |
| F | `android-hud-pool-probe.md` | Android HUD pool observation preparation |
| G | `ask-before-restore.md` | Startup choice before restoration — review and device handoff |
| H | `frontend-menu.md` | T6 Saved Games frontend feasibility |

## Part A: Saved Games panel in GSC


2026-10-29, task 41237448.

> Superseded note: the Lua LUI recommendation in
> [panel.md](panel.md#part-h-t6-saved-games-frontend-feasibility) predates the measured frontend closure
> and does not apply to this panel. The port loads no frontend Lua outside its
> zones (SPEC §3.1), so the panel is drawn in game by GSC. `panel.md` (part H)
> stays as the record of why the frontend route is closed, not as a design.

### Rendering audit, 2026-11-01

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
[panel.md](panel.md#part-b-saved-games-hud-static-audit-and-acceptance-runbook). Rows are reallocated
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
fields and methods are cited in `panel.md` (part B) sections 1 and 2;
`make` assigns `font = "default"`, `fontscale`, `alignx`, `aligny`, `horzalign`
and `vertalign`, and calls `newclienthudelem` and `settext`. Field assignment
and registration do not establish actual Android font metrics or available font
assets. The geometry budget in `hud.md` (part A) is explicitly hypothetical.

#### Unverified

No frame or device was used in this task. Glyph dimensions, clipping, resolution
scaling, flicker and shared HUD occupancy are not established by these coordinate
checks; no clean Android rendering or absence of an engine crash is claimed.
Next experiments: (1) capture the probe's list, scroll and choice on PC at two
resolutions, including empty and long text; (2) repeat on Android and record font
metrics, clipping and pool occupancy; (3) close and die with each surface open,
then inspect residual elements and server responsiveness. The probe builds without
integration but writes synthetic saves, so its disposable-profile protocol applies.

### Where the panel exists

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
server frame is paused (`research/input-and-quit.md` §A.3.1, §A.4.1), and the
pilot's 2026-10-29 arbitration moved both surfaces out of it.

### What was built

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

### Index read path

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

### Rendering and input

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

What grounds the table (`research/input-and-quit.md` §A.1.1-§A.1.5, both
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
(`research/input-and-quit.md` (part B)) measured press/release edges for `use`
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

### Evidence

Offline, 2026-10-29 (iteration 3):

```
timeout 600 tools/test_roundtrip        -> Ran 62 tests, OK
timeout 600 tools/build_mod.sh --compile-gsc --output <SCRATCH>/sq-build-it3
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

### Expected interface from the integration task (36ccef6d)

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

### In-game proof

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

### Unverified

- No in-game screenshot or video exists yet: the probe above is built and
  deployed by a script but no run has been made. The panel has never been drawn
  by the engine.
- Whether any button is reachable with a controller and keyboard on PC and on
  the port, and which physical control each mapped name is there; whether
  `usebuttonpressed()` is consumed by gameplay while the panel is open. E3 on PC
  (`research/input-and-quit.md` (part B)) observed `use`, `melee` and `ads` edges under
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

### Superseded

The iteration-1 report claimed the four polling methods were "proven on PC stock
scripts". That was wrong for `actionslotonebuttonpressed` and
`actionslotthreebuttonpressed`: they do not appear anywhere in the recovered PC
source dump (only `actionslottwobuttonpressed`, inside a dev block, at
`_zm_devgui.gsc:387`). The evidence is the builtin tables in
`research/evidence/`, as cited above.

The "scrolling list opened from the pause context" of iteration 1 is also
superseded: `research/input-and-quit.md` (part A) proves the pause menu is LUI and
that no script runs during the pause, so SPEC §3.5 moved both surfaces to the
in-world entry.

### Next experiments

1. Run `tools/probe/panel.sh`, then the protocol in
   `tools/probe/panel/README.md` on PC: screenshot the populated list, scroll to
   the last row, select, go back, then screenshot the three-intent choice. Check
   `t6sq_panel_*` in the probe config against the screenshots.
2. Repeat on the Android port with the same probe build and a controller, then
   with a keyboard; attach the two screenshots and the trace.
3. With a proven input mapping (nothing today), replace `bindings()` and repeat
   experiment 1 with 9+ saves to force a second scroll window.

### Composition revision, 2026-11-01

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
height from `research/hud.md` (part A). The old fallback layout in that document
is superseded for this surface by this revision.

#### Unverified

Offline geometry is not visual acceptance. On PC and Android, open both the
saved-games list and the three-intent panel against a bright scene; capture the
Android surfaces with `adb exec-out screencap -p`, inspect readability, clipping,
spacing, selection, empty equipment, three weapons and mixed icon/text perks.
Do not claim device acceptance until the new build is actually running in those
captures.

### 2026-11-01: rejected Android capture and next candidate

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

#### Unverified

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

### 2026-11-01: startup choice deadline

The post-restore startup choice expires after 10,000 ms of game time, sampled
by the existing 50 ms entry poll. `_savequit_provider.gsc::startup_tick` records
`gettime()` and the HUD session; `startup_timeout_tick` closes only that same
session through `provider_panel(0)`. The regular close releases the HUD pool and
entry latch. A decision, dismissal, death or replacement cancels ownership of the
old deadline. Expiry does not change the current intent or write `sq_intent`.
The separate legacy synchronous gate retains its own timeout.

The PC x86 input probe in `research/input-and-quit.md` (part B) E3 establishes readable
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

#### Unverified

The deadline, cleanup and deferred choice require the device protocol above;
o PC or Android runtime result is claimed by the offline tests. No protection
against zombie attacks during the panel is established.


### 2026-11-02: scale and shared retained HUD pool

> Pool size correction (2026-11-14): this section describes the 17-element
> candidate of that day. The current renderer keeps a **23-element** pool (the
> eight perk slots of the loadout were added with the choice inventory); the
> arithmetic is in the rendering audit above and asserted by
> `tools/lib/panel_tests.py` (`allocations == 23`) and `hud_lint`.

The candidate uses a single 17-element pool per player, backdrop included,
allocated on first open and reused in both modes. Perks use text only. Text uses
fontscale at least 1.0; the measured mapping and column anchors remain unchanged
(`panel.md` §C.4). Text is bounded using an eight-unit glyph estimate;
multiline blocks extend down from their anchors. Retention mitigates residue; it
does not establish its cause or repair `destroy()`. The Android AArch64 client
copy ceiling is 31 elements per category, shared with the stock HUD
(`panel.md` §B.2); a 17-element mod pool does not prove the stock
and mod total fits.

#### Unverified

Live stock occupancy, actual glyph widths and spacing, hiding and residue, and
rendering on PC and Android remain unverified. No device or deployment was used.
The offline layout uses estimated glyph advances and line heights.

#### Single-run capture procedure

Using the established disposable-profile backup and deployment procedure, build
the candidate and materialize the probe from `panel.md` §C.5.2 with a
20-second initial delay. In one local solo run record the startup choice, all
three selections and a full loadout, then record the probe pages and repeatedly
open, navigate and close the saved-games list. Retain the original frames,
resolution and build hash. Accept only if text fits both columns and the screen,
all labels are identifiable, no lines overlap and no old text survives a redraw,
mode switch or close. Reject on any failure. Repeat on PC and Android; neither
offline tests nor this procedure establishes the engine cause of residue.

#### 2026-11-02: full-range round and weapon counters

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
HUD elements (see [panel.md](panel.md) §B.2).

##### Unverified

Actual glyph widths, stock occupancy, residue and rendering on PC and Android
remain unverified. In the single-run capture procedure above, include a save
with the maximum round and three upgraded weapons with maximum counters; reject
the candidate if any full counter, upgrade marker, equipment label or round is
missing, clipped or overlaps another line. Capture the scale probe in that same
run. No device, deployment or game launch was used for this revision.

### 2026-11-14: the mapping is grounded and enforced, the frame is still missing

Task  (Panneau Saved Games rendu en GSC). No gameplay, no device: the
acceptance that matters — a frame drawn by the engine — could not be produced,
and this section says exactly why and what is left.

#### What changed

- **`mod/_savequit_input.gsc`: an unsourced claim removed.** The file stated
  "Measured on the port with a gamepad: the d-pad reads as actionslotone /
  actionslotthree but only partially (up and left)". No such run exists: E3 on
  Android is still blocked (`notes/STATUS.md`, `research/input-and-quit.md` (part B) verdict
  table), so the sentence presented a measurement nobody made. The header now
  cites only measured facts (the four address groups of
  `research/input-and-quit.md` §A.1.1/§1.4, the PC E3 edges of
  `research/input-and-quit.md` (part B)) and lists what is *not* proven: the physical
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

#### What this proves, and what it does not

Proven offline on the development host: `panel_tests` + `hud_lint` + `provider_tests`
execute the real `_savequit_panel`/`_savequit_input`/`_savequit_hud` sources
against the mocked HUD (23 allocations, per-mode counts, geometry, alpha
transitions, scroll windows, release, death callback) and pass; `gsc-tool`
1.6.2.364 fuses the 79 modules (1,068 functions) into 6 compiled scripts with 0
warnings and 0 errors
(`mod.ff c7261de15b6faa3cc40ccc00f3b335736070c7ee9e711e809d80509b423ee69d`), and
`mod.iwd` is **byte-identical before and after** the input edit
(`e7741373f5426cebb0c106c9f79864ed269307d36100bfd4a0c2252c4484809b`) — the source
change was a comment, so no behaviour moved. The in-game probe itself also
builds from the shipped library on the development host — `tools/probe/panel.sh
--build-only`, 0 warnings, probe `mod.iwd`
`e7a84fdeab278dfabc6c8baf154038504873215e50e7b1578ba4e63983f38400` — so the only
missing step is a machine that can run the game and a pair of hands.

Not proven, and unchanged by this task: that the engine draws the panel. No frame
exists for PC or Android, and the three experiments at the top of this file are
still the acceptance path.

#### Why the frame was not produced here

The environment has neither target:

```
$ lsblk -o NAME,MOUNTPOINT          # sdb (931.5G) and sdc (931.5G): no mountpoint
$ ls <PLUTONIUM_DISK>                  # No such file or directory
$ find <GAMES_DISK> <PLUTONIUM_DISK> -maxdepth 6 -name t6zm.exe   # nothing
$ adb devices                       # "List of devices attached" — no device
```

The Plutonium prefix and its `t6zm.exe` live on an unmounted disk, the extracted
game tree at `<BO2>` has no executable, there
is no T6Requiem APK under `~` (`<T6_SCRATCH>` is gone), and no phone
is paired. `artifacts/` is absent as well, which is why the full
`tools/test_roundtrip` is red on the development host independently of this task: 282 errors
come from the stock-oracle fixtures reading missing
`artifacts/.../_zm_craftables.gsc` files, not from the panel (the panel tests do
not touch them). Restoring `artifacts/` from a primary checkout is a prerequisite
for any claim about the whole suite.

#### Next three experiments, in order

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

## Part B: Saved Games HUD: static audit and acceptance runbook


Scope: static inspection on 2026-10-30. No game, installation, deploy or in-game test. PC means x86; guest means Android aarch64. A source match is not evidence of rendering. Stock source below is the locally present, ignored `artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/` tree; it is a PC decompilation, not an Android script dump. Paths and recovery provenance: `research/gsc-sources.md` (part B). This document owns this audit.

### Stock citations

Line numbers below refer to that tree; paths are relative to its root. Each row checks the citation in `mod/_savequit_hud.gsc:12-31`.

| Citation | Actual line(s), observation | Match / layout consequence |
| --- | --- | --- |
| `_zm.gsc:4588` | `zombies/_zm.gsc:4588-4601`, creation and listed fields, settext | Match across block, not all at 4588. Supports field spelling, not appearance. |
| `_zm_gametype:946/950` | `gametypes_zm/_zm_gametype.gsc:946,950`, black shader 640×480, sort 0 | Match; backdrop shape and base layer. |
| `_zm_utility:313/329` | `zombies/_zm_utility.gsc:313` is closing brace; function starts 315, sort 329 | Line 313 is stale/off by two for function; 329 matches. No demonstrated layout defect. |
| `_zm_timer:26-30` | `zombies/_zm_timer.gsc:26-30`, top/left anchors and x | Match as block; left anchoring precedent. |
| `_zm_laststand:495-496` | `zombies/_zm_laststand.gsc:495-496`, bottom and y=-170 | Match; bottom-anchor precedent, not proof panel's centered footer is safe. |
| `_hud_util:490/545,506,464/525` | `gametypes_zm/_hud_util.gsc:490,545` -3; 506 -2; 464,525 -1 | Match; frame layers. |
| `_zm_gametype:950,733,1162` | same file at 950=0, 733/1162=1 | Match. |
| `_zm_utility:329` | `zombies/_zm_utility.gsc:329` =1 | Match. |
| `_zm_timer:31,39` | `zombies/_zm_timer.gsc:31` =2, 39=3 | Match. |
| `_zm_laststand:1256` | `zombies/_zm_laststand.gsc:1256` =2 | Match. |
| `_zm_sidequests:711` | `zombies/_zm_sidequests.gsc:711` =20 | Match. |
| `_createfx.gsc` | `_createfx.gsc:1935,2828` =21; 301=20; 322=20-p | Match for 21; citation lacked lines. Variable expression cannot be bounded from this assignment alone. |
| `_hud.gsc:109` | `gametypes_zm/_hud.gsc:109` sets `n_sort=50`; 126 assigns it | Match for default, not a bound on callers supplying a sort. |
| `_zm.gsc:4784` | `zombies/_zm.gsc:4784` =100 | Match. |
| `_hostmigration:232/239` | `gametypes_zm/_hostmigration.gsc:232,239` =1001 | Match. |
| `_hud_message:1229` | `gametypes_zm/_hud_message.gsc:1229` =1001 | Match. |

Searching literal numeric `.sort` assignments in this recovered `patch_zm` tree found no literal greater than 1001. Dynamic assignments, caller-supplied values, other zones, modded maps, native HUD and actual sort interpretation are not bounded. Therefore 1002/1003/1004 exceed the observed literal values, not all possible stock or modded sorts. Screen aspect, safe area, clipping and compositing require rendering evidence.

### Builtins and lifetime

Exact-name comparison against `research/evidence/guest-server-builtins.tsv` and `research/evidence/pc-builtins.tsv`: `spawnstruct` (line 11 in both), `newclienthudelem` (94), `isalive` (424), `settext` (782), `setshader` (784), HUD `destroy` (799), `usebuttonpressed` (860), `actionslotonebuttonpressed` (863), `actionslotthreebuttonpressed` (865), `fragbuttonpressed` (872) are present on both. `isdefined` is a GSC language intrinsic, not a table builtin; `endon`, `wait`, threading and indirect calls are script constructs. Fields are not builtins. No direct renderer builtin is missing from the guest table; registration does not establish semantics. Transitive `getdvar` is a dedicated VM operation, not a conventional registered builtin. Its absence from this TSV is not an Android startup blocker; see the guest engine inspection below. The older limitation in `tools/probe/panel/README.md` is superseded on this point.

Original audit baseline (superseded by the budget/lifecycle correction below):
`visible()` is 7 (`mod/_savequit_panel.gsc:11`). Both modes allocate **30** elements: backdrop 1, title 1, headers 3, cells 21, scroll 1, message 1, prompts 2, empty 1 (`mod/_savequit_hud.gsc:214-272`). Choice also allocates seven rows, including transparent unused cells. `release` enumerates all 30 (`mod/_savequit_hud.gsc:341-359`).

| Exit | Static path / conclusion |
| --- | --- |
| Confirm choice or valid save | `select` closes before callback (lines 165-190); all elements passed to destroy. |
| Back | `handle` closes before callback (lines 150-157); all passed to destroy. |
| Invalid/stale selection | Lines 178-184 redraw and stay open; no exit and no release expected. |
| Death | Loop ends on `isalive`, releases current session and calls back (lines 117-140); all passed to destroy if loop reaches cleanup. |
| Replacement | `open` closes existing session first (line 80); token prevents old loop from releasing the new pool (lines 135-140). |
| Round end | No round-end listener in renderer; no automatic release on that event. If player remains alive and no caller closes or replaces it, all 30 remain until another exit. This is a lifecycle gap, not evidence of a permanent engine leak. |
| Disconnect | `self endon("disconnect")` at 117 terminates the thread before its cleanup; all 30 lack explicit script destruction on this path. The guest engine frees client-owned elements in `HudElem_ClientDisconnect 0xa2b2a0`, called at `0xa0f528`; see below. This does not execute the renderer callback. |
| Failed allocation/script interruption | No guarded partial-build cleanup (lines 214-272); guest global-pool exhaustion raises a script error through `GScr_NewClientHudElem`; already allocated elements are not rolled back by that wrapper. Disconnect/shutdown cleanup still applies. |

### Guest engine inspection (2026-10-30)

Target: `<APK>/assets/guest/t6zm_guest.elf`, 32,187,732 bytes,
SHA-256 `6addeabea61ded13dc3b33a82197f287d29288e0a39549886530a50876925c71`.
These are static observations on the Android aarch64 recompilation, whose ELF
container uses ELF32 and 32-bit guest pointers. They do not assert PC parity or
observed gameplay. Bodies/instruction bytes are retained in
[evidence/guest-panel-engine.asm](evidence/guest-panel-engine.asm), reconstructed
memory bytes in [evidence/guest-panel-memory.txt](evidence/guest-panel-memory.txt).

Method: `nm -S -C`, `readelf -l`, `llvm-objdump -d --demangle`, and offline
reconstruction of initialization records. A focused `rea function ... 0xa2aaec
--provider ghidra` attempt hit its 330-second import deadline (`provider_timeout`);
no successful REA Evidence ID was returned. Its incomplete analysis is not used
as evidence. The failure and exact command are recorded in the memory evidence
file; all conclusions below are independently grounded in retained assembly/bytes.

#### B.1 `getdvar`: present as VM opcode, not a registration row

The TSV's addressing is correct for reconstructed guest memory. The tables
are initialized in the RW segment's memory-only tail by
`ghidra_copy_image_data 0x1000280`, not stored at a constant translated file
offset. The segment is VA `0x17e1000`, file offset `0x17d1000`, file size
`0x1485f8`, memory size `0x30fecb4`. Copy records at `0x17e2598` (46,357)
copy from blob `0x1231a10`; fixup records at `0x186bfd0` install guest pointers.
Existing `extract_guest_tables.py` reconstructs this. Detailed table bases,
row format and an actual name/handler pair are in
[evidence/guest-server-builtins.scope.md](evidence/guest-server-builtins.scope.md).
The TSV remains unchanged: inventing a conventional row for an opcode would
misrepresent the artifact.

Observed dispatch in `VM_Execute(int) 0x572248`:

| Operation | Opcode comparison / branch | VM case | Helper |
| --- | --- | --- | --- |
| string dvar read (`getdvar`) | `0x572770..0x572774`, byte `0x68` | `0x57c8ac`, calls wrapper `0x580570` at `0x57c8d4`; lambda `0x571924` calls helper at `0x571950` | `Scr_GetDvar 0x4cfb50` |
| integer dvar read | `0x572760..0x572764`, byte `0x69` | `0x57c8e4`, wrapper `0x580598`, lambda `0x57195c` | `Scr_GetDvarInt 0x4d0b7c` |
| float dvar read | `0x572750..0x572754`, byte `0x6a` | `0x57c91c`, wrapper `0x5805c0`, lambda `0x571994` | `Scr_GetDvarFloat 0x4d0928` |

Exact name bytes: pointer at reconstructed `0x1ef79f4` is `0x19e6c20`,
which reads `getdvar\0`; adjacent name pointers `0x1ef7a08` and `0x1ef7a0c`
read `getdvarfloat` (`0x1abf898`) and `getdvarint` (`0x1ab5ae8`). This name
array is **not** a table of callable handlers. No `getdvarstring\0` occurs
in the reconstructed image or source ELF (exact byte search). The string
returning operation is `getdvar` itself. The helper's own diagnostic at
`0x11a6f20`, `getdvar* expecting string or hash, given %s`, corroborates its
identity without relying on that name array alone.

`Scr_GetDvar` hashes a nonempty string at `0x4cfd48`, looks up the dvar at
`0x4cfb94`, and converts an existing value through `Dvar_ValueToString` at
`0x4cfc10`. Missing/empty names select the empty string at `0x11a6f18`
(`0x4cfd54..0x4cfd5c`); it tags the result as a string at `0x4cfd70..74`.
Invalid argument types invoke `Scr_ErrorInternal` at `0x4cfc94`. An absent
conventional registration therefore does not cause a missing-function error
for this opcode. Stock PC recovered bytecode also contains `OP_GetDvar`
(e.g. `artifacts/pc-round-source-recovered/assembly/patch_zm/maps/mp/_createfx.gscasm`),
but no new PC engine parity claim is made here.

#### B.2 Allocation pool versus per-client transmission ceiling

**Observed global allocation pool:** `g_hudelems` is symbol `0x281f1d0`, size
`0x250e0` bytes. GOT slot `0x1905e54` points there. `HudElem_Alloc 0xa2aaec`
searches in strides of `0x88` bytes, tests the active/type byte at element
`+0x70` (`0xa2ab10..30`), advances at `0xa2b268..27c`, and loops while byte
offset is at most `0x250df` (`0xa2b280..290`). Thus **1,116 global slots**,
shared across owners, not 1,023 slots per client. No per-client quota appears
in this allocator. Owner is stored at `+0x7c` (`0xa2b208..20c`); argument two
is stored at `+0x80` (`0xa2b234..238`). Exhaustion returns null at `0xa2b294`.
`GScr_NewClientHudElem 0xa2a584` calls it with the player's entity number and
zero at `0xa2a5dc..5e8`. Null invokes `Scr_SetErrorMessage` at `0xa2a608`
with `out of hudelems` (`0x11ebb70`), then `Scr_ErrorInternal` at `0xa2a61c`.
The wrapper has no rollback loop for earlier allocations.

**Observed per-client copy ceiling:** `HudElem_UpdateClient 0xa2b7b4`
initializes two counters to zero and destinations at client `+0xbfc` and
`+0x1b00` (`0xa2b7c8..7e8`). It filters owners to `1023` (global) or the
requested client (`0xa2b8d0..904`). Element `+0x80` selects a category
(`0xa2b908..91c`). For either category, count greater than `0x1e` (30)
skips the copy (`0xa2b930..938`, `0xa2b970..978`); otherwise it increments
and copies `0x1f` words, i.e. `0x7c` bytes. The four unrolled iterations
repeat these checks (`0xa2bb40/80`, `0xa2bd4c/8c`, `0xa2bf58/98`). Therefore
**31 elements per category per client**, not 31 new allocations. Extra
eligible elements remain allocated but are omitted from this client copy;
these branches do not throw an allocation error. Shared global elements
compete for the same capacity. There is no sort-based selection in this
copy path.

**Original baseline inference (superseded below):** all 30 elements use `newclienthudelem`, with the
same default category and no category change in the renderer. They leave
only one slot in that category for other eligible elements. This is a real
capacity risk with stock/map HUD. Which particular elements are omitted in
a running map is not established here, and no visual result is claimed.

#### B.3 Disconnect cleanup: freed by the engine

`ClientDisconnect 0xa0f29c` calls `HudElem_ClientDisconnect(gentity_t*)` at
`0xa0f528`. The latter scans the same `0x88`-stride pool, checks active/type
at `+0x70` and compares owner `+0x7c` to `entity->number` at entity `+0`
(`0xa2b2b4..300`). Matching elements receive `Scr_NotifyNum` at `0xa2b340`,
then `Scr_FreeHudElemConstStrings` at `0xa2b358`, `Scr_FreeEntityNum` at
`0xa2b388`, and have their type byte cleared at `0xa2b3a4`. Slots are reusable
by the allocator. This covers the panel's client-owned pool even though its
`endon("disconnect")` prevents script cleanup. Global owner `1023` does not
match a normal client number and is not destroyed by this filtered path.

`HudElem_DestroyAll 0xa2b3e0` is separate, unfiltered whole-pool teardown:
strings freed at `0xa2b4ec`, script entity freed at `0xa2b51c`, type cleared
at `0xa2b538`, then the whole `0x250e0` bytes zeroed at `0xa2b568..57c`.
Callers include `G_ShutdownGame(int)` at `0xa41c34` and `G_LoadGame(SaveGame*)`
at `0xa56d4c`. Disconnect does not need to wait for that global cleanup.

### Unverified

* Actual stock/map occupancy of the 31-slot category, and which panel/stock
  elements are omitted. Next experiment: inventory eligible elements and
  their pool order on a controlled Android map before/after panel creation.
* Visual sort, fullscreen coverage, glyph extents and physical bindings.
  Next experiment: the authorized PC then Android capture/input run below.
* Runtime execution of the exact compiled panel on Android, including error
  paths and lifecycle callbacks. Next experiment: deploy the compiled probe
  in a separately authorized session and retain logs for confirm/back/death,
  replacement, round end and disconnect. Static teardown is established;
  no runtime test was performed in this task.

### Budget and lifecycle correction (2026-10-30)

Owned by task 3f6543c7. No binary re-analysis or game run. Engine findings above
are unchanged. Original 30-element counts and round-end gap describe the prior
renderer, not the corrected source.

Current source `_savequit_hud.gsc::build/sync_rows/draw/release` allocates:

| Mode | Fixed elements | Actual row elements | Total ceiling |
| --- | --- | --- | --- |
| List | backdrop, title, shared scroll/error/empty status, two prompts = 5 | min(rows, 7), one composed text each | 12 |
| Choice | backdrop, title, shared status/prompts footer = 3 | rows, max 3 | 6 |

No header cells, invisible spare rows or transparent extra choice cells remain.
List scale is 1.1 to fit the composed map/round/date/committed-state line;
16-character map truncation, anchors and sorts are retained. The actual stock
occupancy N of the **shared 31/category/client** copy budget is unknown. Leaving
19 list / 25 choice places is deliberate margin, **not** proof that N fits.
Only in-game inspection can measure that occupancy, glyph widths and pool order.

`open` starts a list-only `between_round_over` watcher. `boundary` checks open
and token ownership plus list mode, then closes before calling `on_close`.
`close` invalidates the token and releases the pool. Confirm/back/boundary
orderings cannot release twice or run two callbacks for the same owned session.
Choice has no watcher; the helper also refuses it, including the opening tick.
Death uses the same invalidating close; disconnect engine findings above remain.

Verification output: `research/evidence/panel-budget-offline.txt` (121 tests,
compile/build/install checks all exit 0, plus build-only probe).

Evidence: `tools/lib/panel_tests.py` executes allocation, draw, boundary, handle
and release from the real GSC via `tools/lib/gsc_offline.js`, with mocked HUD
methods. Tests assert exact 5+min(rows,7) / 3+rows counts, full destruction,
list callback/token race orders and choice survival. VM thread/event scheduling
is excluded: source-level results are not runtime acceptance.

### Runbook for a separately authorized test session

Use a disposable empty profile, PC x86 then Android aarch64. No deployment is
authorized by this document. `tools/probe/panel.sh` defaults to the verified
`the maintainer` profile; explicitly point T6_MODS_DIR/T6_STORAGE_ROOT at the disposable
profile. `--build-only` does not deploy. The probe refuses engaged stores with
`t6sq_panel_seed_refused`, snapshots exact dvars and restores on the complete
path. Interruption leaves eight fabricated saves, requiring profile reset.

1. Capture the initial seven rows from eight committed distinct-map/slot saves.
   Follow `tools/probe/panel/README.md`: seven DOWN taps yield `2-8 / 8` with
   `zm_probe_07`, round 19 selected; one UP selects `zm_probe_06`. Retain captures
   and physical button mapping, resolution and safe-area settings.
2. In separate runs observe list closure at `between_round_over`, simultaneous
   confirm/back, death, replacement and disconnect. Verify controls are restored
   and callbacks once. Observe map-start choice survival at the opening boundary;
   the probe's delayed choice alone does not establish same-tick ordering.
3. Repeat on Android and inventory actual stock/global category occupancy before
   and during each surface. Retain pool-order/log evidence and captures, including
   no clipped text, lost stock counters or residual HUD after close.

### Unverified runtime acceptance

PC and Android rendering, physical input, live stock occupancy and VM event
ordering remain open. The static engine inspection establishes the ceiling and
disconnect cleanup; offline execution establishes only renderer source behavior.

### Budget supersession (2026-11-14)

Task . The "Budget and lifecycle correction (2026-10-30)" table above
— 5 + min(rows,7) = 12 for the list, 3 + rows = 6 for the choice — describes the
renderer of that day and is **superseded**, like the 30-element baseline it
replaced. The shipped renderer (`mod/_savequit_hud.gsc::build`) keeps one
retained pool per player:

| Surface | Pooled elements | Drawn at most |
| --- | --- | --- |
| list | 23 (shared pool) | 12: backdrop, title, status/message, two prompts, up to seven rows |
| choice | 23 (same pool) | 9 + inventory when supplied: backdrop, title, "ACTIONS", up to three rows, status, two prompts, inventory heading/text and up to eight perk slots |

Two standalone elements sit outside the pool and are only painted while the panel
is closed (each is dropped by `confirmation_tick` / `status_set` when
`is_open(player)`): the boundary notice and the phase banner. Worst case in the
measurable category is therefore the 23-element pool, not 25; the pool arithmetic
(23 pooled, ≥ 6 slots left of the 31 ceiling) is asserted by
`tools/lib/hud_lint.py::test_the_client_element_budget_leaves_room_for_the_stock_hud`
and the renderer's own count by `tools/lib/panel_tests.py` (`allocations == 23`).

Everything the 2026-10-30 section says about the ceiling itself (31 elements per
category per client, `HudElem_UpdateClient 0xa2b7b4`, extra eligible elements
silently omitted from the client copy, disconnect cleanup in
`HudElem_ClientDisconnect 0xa2b2a0`) is unchanged and still measured on the guest
image. What remains unmeasured is the stock occupancy N of that category: with 23
pooled elements, only 8 slots are left for the stock HUD, and nothing offline can
say whether the zombies HUD needs more. The runbook below is still the experiment
that answers it — step 3 now also asks for the occupancy count with the pool
live.

## Part C: Panel text scale, anchors and residue: what the port's HUD renderer does


2026-11-02, task `5845c5ea`. It answers the three
questions the panel rework needs after the two rejected device captures, and it
owns the single probe that settles what static evidence cannot.

This is research only. No game was launched, the phone was not touched, nothing
was deployed, `mod/` and the hand-off notes (unpublished) are untouched.

It does **not** restate [hud.md](hud.md#part-a-hud-provider-wiring-the-panel-to-the-integration-seams) (provider wiring),
[panel.md](panel.md#part-a-saved-games-panel-in-gsc) (model and HUD contract) or
[panel.md](panel.md#part-b-saved-games-hud-static-audit-and-acceptance-runbook) (element budget, pool
ceilings, stock citations). It corrects two of their layout assumptions and one
number in `research/evidence/panel-layout/README.md` (see §1.2 and §2.3).

### C.0 Artifacts, method, and one missing artifact

| Id | Artifact | Identity |
| --- | --- | --- |
| A | `research/evidence/panel-layout/android-2327-rejected.jpg` | 900x679 frame, downscale of a 2448x1848 surface, build `49cc2a5` |
| B | `research/evidence/panel-layout/android-2340-rejected-after-fix.jpg` | same surface, build `288c592` |
| C | `mod/_savequit_hud.gsc`, `mod/_savequit_panel.gsc`, `mod/_savequit_provider.gsc` | as of `7466a93` |
| D | `…/Plutonium/games/t6zm.exe` (PC, PE32 i386, stripped, sha256 `2aff340f…`) | present on disk, read-only |
| E | `research/evidence/guest-panel-engine.asm`, `guest-reader-audit.asm`, `guest-focused.asm`, `guest-builtins.json`, `guest-server-builtins.tsv` | port disassembly captured 2026-10-30 from `t6zm_guest.elf`, sha256 `6addeabea61ded13dc3b33a82197f287d29288e0a39549886530a50876925c71` |

**The guest ELF is no longer on disk.** `<SCRATCH>` is empty (the extraction
directory is marked disposable in `research/RECON.md` §1.2), there is no
`t6zm_guest.elf` anywhere on the host and no local copy of
`T6Requiem-2.1.0-beta.apk` (sha256 `5f49507c…`, RECON §1.2):

```
$ find / -xdev -name 't6zm_guest.elf'      # nothing
$ find ~ -iname 'T6Requiem*.apk'           # nothing
```

Consequence: port-side claims below that come from E are cited to the archived
addresses; the three questions E cannot answer (`HECmd_Destroy`'s body at
`0x7abc9c`, the field setter for `fontscale`, the client-side text draw) are
named in §1.5 and §3.5 and are what the probe measures. Re-extraction is one
unzip and is part of the next experiment list, not a blocker for the probe.

Method for measurements: A and B are the only accepted rendering proof we have,
and they stay what they are — **rejected frames**. Nothing below is new
rendering evidence. Every number is a re-read of those two artifacts, used only
to bound hypotheses, at 2448/900 = 2.72 device px per image px; 1 HUD unit is
`679/480 = 1.4146` image px vertically (§2 shows x uses a different, measured
factor).

### C.1 Text size — the port discards every `fontscale` below 1.0

#### C.1.1 What the panel asks for (source)

| Element | Created in | `fontscale` | x, y | Build |
| --- | --- | --- | --- | --- |
| choice title | `build` | 1.8 | 0, −150 | both |
| `ACTIONS` / `LOADOUT` | `build` / `show_inventory` | 1.0 | ∓105 (∓145) , −110 | both |
| choice message (3 lines) | `build` | 1.1 | 0, 188 | both |
| choice rows (2 lines each) | `sync_rows`, on every `draw` | 0.8 → **0.35** | −145 → −105, −70/−5/+60 | A → B |
| inventory rows | `show_inventory` | 0.8 → **0.35** | +145 → +105, −70…−10 | A → B |
| perk text labels | `show_inventory` | 0.8 → 0.35 | grid, y 30… | A → B |

Correction to the evidence README: the candidate change in `288c592` was **0.8 →
0.35** for choice rows, inventory rows and perk text (plus `choice_x` −145 → −105
and `inv_x` +145 → +105), not "1.1 → 0.35". `git show 288c592 -- mod/_savequit_hud.gsc`
carries both sides. The conclusion the README drew is unchanged and now stronger:
0.8 and 0.35 render the same size, so the value is not read at all.

#### C.1.2 OBSERVED — measured size of every population on screen

Cap height of the capital letters, image px, `÷1.4146` for HUD units:

| Element | `fontscale` | cap px | units | units ÷ `fontscale` |
| --- | --- | --- | --- | --- |
| title (1.8) | 1.8 | 19 | 13.4 | 7.5 |
| `ACTIONS` (1.0) | 1.0 | 11 | 7.8 | 7.8 |
| `LOADOUT` (1.0) | 1.0 | 11 | 7.8 | 7.8 |
| message line (1.1) | 1.1 | 12 | 8.5 | 7.7 |
| choice row A | **0.8** | 76 | 53.7 | 67 |
| choice row B | **0.35** | 73 | 51.6 | 147 |
| inventory row A / B | 0.8 / 0.35 | not isolated — white text of both columns shares the band | — | — |

Two facts follow, and they are the whole of §1:

1. **At or above 1.0 the size is linear and exact**: 19/11 = 1.73 against a
   declared 1.8, 12/11 = 1.09 against 1.1, i.e. `cap ≈ 7.8 × fontscale` units
   (±4 %, which is one pixel of band detection on a 679 px frame). `fontscale`
   *is* the lever — for those elements.
2. **Below 1.0 the value is discarded.** 0.8 and 0.35 — a factor 2.3 apart —
   render within 4 % of each other, at **6.6–6.9 × the 1.0 size**. No element
   with a sub-1 value is smaller than any element at 1.0; the smallest declared
   value produces the largest text on screen. That is the "a smaller value
   renders bigger" symptom, and it is not monotonic at all: every sub-1 value
   lands on the same large size.

`e.font = "default"` is set identically in `make()` for both populations
(C:383-398), so the split is not a font-name difference in the source.

Line step scales with the size, so it is not a second defect. The clean
measurement is the choice row: its two cap bands are 115–116 px apart at a
73–76 px cap, i.e. **step ≈ 1.53 × cap**. The footer's three lines are only
12 px tall and overlap, so band detection there is ambiguous (apparent spacing
15–22 px); it is not the basis of any claim below.

#### C.1.3 OBSERVED — the element fields both builds share (layout parity)

Port (E, `HudElem_Alloc 0xa2aaec`, `guest-panel-engine.asm:179-678`):

* stride `0x88` (`a2ad20..a2ad28`), pool `g_hudelems 0x281f1d0`, size `0x250e0`
  → **1116 slots**, address taken from GOT slot `0x1905e54`;
* active/type byte `+0x70` set to 1 (`a2b014..a2b018`), `+0x71..+0x73` cleared;
* **`fontScale` is the float at `+0xC`**, initialised from a static default
  (`a2b0b0..a2b0b4`, `ldr s31,[sp,#0x14]` / `str s31,[x0,#0xc]`, default loaded
  at `a2ab00` from GOT slot `0x1904840`);
* **font index is the halfword at `+0x64`**, zeroed on allocation
  (`a2ad58..a2ad64`, `strh wzr,[x0,#0x4]` with `x0 = base+0x60`);
* word `+0x84` set to 1 on allocation (`a2b0d0..a2b0e4`); the category word the
  client copy filters on is `+0x80`, written by `GScr_NewClientHudElem`
  (panel.md §B.2), and the owner `+0x7c` is written there too.

PC (D): same pool geometry and stride — `0x2196d40`, `imul …,0x88`, type byte
`+0x70` (`0x82d778`, `0x4e3fcf`). `gettextwidth 0x4e3fb0` reads **font index
`int16 [elem+0x64]`** (`0x4e3fff`) and **`fontScale float [elem+0xc]`**
(`0x4e4034`) before measuring, so the two offsets are confirmed from a *named*
GSC method on the reference build as well.

The GSC surface is identical on both: the 29-row hud method table is
name-for-name the same (`pc-builtins.tsv` rows 782-810 `hud_methods` at
`0xc6a0e8`; guest `methods__00acc670` at `0xacc670`), with the same builtin ids:
`settext 0x6df`, `setshader 0x6b6`, `destroy 0x119`, `gettextwidth 0x2e5`,
`changefontscaleovertime 0x9d`, `scaleovertime 0x583`. The port's
`HudElem_GetMethod 0xa2b58c` walks that table with stride `0x18` and a bound of
`0x2b7` (= 29 rows), matching the PC table size `0x2b8`.

Two consequences worth writing down for the rework:

* **There is no `setScale` / `setPoint` in T6.** They are BO3-era API. The only
  size levers in this engine are the `fontscale` field, the `font` field
  (`"default"`, `"small"`, `"big"` — stock uses all three,
  `_zm_equipment.gsc:450`, `_zm_laststand.gsc:1251`), `settext`, and the two
  animated methods (`scaleovertime` = shader scale, `changefontscaleovertime` =
  text scale, which takes **one** argument: the duration, PC `0x82e140`
  validating it as `0 < t <= 60` against `"scale time %g <= 0"` at `0xc37b70`
  and `"scale time %g > 60"` at `0xbf5d5c`).
* **The port's HUD helpers sit in one contiguous block**, `0xa2a584`
  (`GScr_NewClientHudElem`), `0xa2a908` (`gettextwidth`), `0xa2aaec`
  (`HudElem_Alloc`), `0xa2b2a0` (`HudElem_ClientDisconnect`), `0xa2b3e0`
  (`HudElem_DestroyAll`), `0xa2b7b4` (`HudElem_UpdateClient`), while the PC
  equivalents are spread over `0x4e3fb0`, `0x6186a0` and `0x82d7xx–0x82e7xx`.
  A port-specific HUD layer is where a sub-1.0 branch can diverge, and stock GSC
  never exercises it: the recovered stock tree uses `fontscale` 1.0…3.2 plus a
  single `0.01` at `gametypes_zm/_hud.gsc:81`, where `0.01` is the stock idiom
  for "shrink to invisible", not for small text.

#### C.1.4 INFERRED — three candidates for the sub-1.0 path

Ranked by how much of the observation they explain without extra assumptions.
None is established; each has a discriminator inside the probe (§5 P1/P5).

* **H1 — the sub-1 value never reaches `+0xC`.** If the field write for
  `fontscale` is rejected/rounded for values < 1, the element keeps whatever
  `+0xC` held. The port default is a static float (E `a2ab00`), and the observed
  size is a *constant* (~52 units cap both builds), which fits "the element is
  drawn from a default/other value, not from ours". A halfword or fixed-point
  store of `fontscale` would also produce this. Discriminator: P5's
  `gettextwidth` ladder — if the engine's own width for a sub-1 element equals
  that of a 1.0 element, the stored field is not ours; if it scales, the field
  is fine and the draw ignores it.
* **H2 — the renderer clamps/reclassifies below a threshold.** A separate draw
  branch for "small text" that does not read `+0xC` and uses a fixed large
  font. Discriminator: P1's ladder shows where the discontinuity is (0.99 vs
  1.00) and whether *any* sub-1 value differs from another.
* **H3 — the split is not the value but the element's lifetime.** The rows are
  the only elements the renderer destroys and recreates on every `draw`
  (`sync_rows`, C:345-366); the fixed elements are created once in `build`.
  If the client draws an element created after the last client-side copy from
  stale slot data, both the constant size and the residue in §3 come from one
  cause. Discriminator: P2's font page creates its rows at page start with a
  **1.0** fontscale *and* recreates one row mid-page at 1.0 — same value, two
  lifetimes; if they differ, H3 is the mechanism.

#### C.1.5 INCONNU

* Whether `fontscale` is stored as a float at `+0xC` **on the port when written
  from GSC** (the offset is certain in the allocator and on PC; the port's field
  setter is not in the archive).
* Which of H1/H2/H3 holds; the port's client-side text draw is not in the
  archive at all.
* Whether `font = "small"` and `font = "big"` work on the port. They are the only
  sub-1.0 alternative if H1/H2 hold (P2).

#### C.1.6 PC comparison

On PC the same field, method table and pool layout exist, and stock relies on
`0.01` being *tiny* (`_hud.gsc:81`). So the divergence is port-specific: the
reference build honours sub-1 values, the port collapses them to one large size.
That is why "compare with PC" cannot fix this by reading: PC's behaviour is the
one the source assumes.

### C.2 Anchors and geometry — correct, and not the cause

#### C.2.1 OBSERVED — the mapping, from known positions

Two builds place `ACTIONS`/`LOADOUT` at different x, so each frame is an
independent measurement of the horizontal factor:

| Frame | declared x | measured text centres | separation | px per unit |
| --- | --- | --- | --- | --- |
| A (`49cc2a5`) | ∓145 | 245.5 and 653.5 | 408.0 | **1.4069** |
| B (`288c592`) | ∓105 | 301.5 and 597.0 | 295.5 | **1.4071** |

`900/640 = 1.40625` matches to 0.06 %; `679/480 = 1.41458` is 0.5 % off and
excluded. Origin: `x = 0` puts the title's centre at 448.5–449.0 px against a
450 px half-width.

Vertical: title (y −150) at 127.0 px, `ACTIONS` (−110) at 184.0, message
(+188) at 606.0. `(606−127)/(188+150) = 1.417` against `679/480 = 1.41458`
(0.2 %, within band-detection error), origin 339.5 = the vertical centre.

So the port maps

```
px_x = W/2 + x · (W/640)        px_y = H/2 + y · (H/480)
```

— a **stretch-to-fill of the 640x480 space over the whole surface, origin at the
screen centre, no safe-area inset, no letterbox**. On the 2448x1848 panel this
is 3.825 px per unit horizontally and 3.850 vertically, i.e. a 0.65 %
anisotropy (glyphs 0.35 % taller than the design aspect). Nothing else.

#### C.2.2 OBSERVED — multi-line text hangs below the anchor

The message element is created at `y = 188` with `vertalign = "middle"` and
three lines; the **first** line's cap band is 599–613 px, centre 606, against a
predicted 605.4 for `y = 188` — the anchor sits on the first line, not on the
block's centre, and the remaining two lines fall below it (their bands overlap
at 12 px cap, so only the direction is claimed here). The choice row at `y = −70`
puts its first line centre at 241 px (predicted 239) and its second 116 px
lower. In both populations the **first line sits on the anchor and the block
extends downward**; `vertalign = "middle"` does not centre the block.

This contradicts the footer budget in `hud.md` (part A) ("the footer's three
lines centred at 188 start at 163"), which assumed a centred block. It is not a
visible defect for the current footer (188 + 2 steps = 214 < 240), but any
rework that anchors a multi-line label near the bottom edge must budget for the
block below `y`, not around it.

#### C.2.3 INFERRED — the 4:3-versus-16:9 theory is retired

Because x is `W/640` and y is `H/480`, the visible field is **±320 × ±240 units**
by construction: on this panel that is measured (§2.1), and the same formula on
another aspect would keep ±320/±240 while stretching glyphs instead of widening
the field. A 4:3 panel therefore does not shrink the horizontal room, and a 16:9
panel would not widen it. The evidence README's "the geometry note assumed 16:9
but the panel is 4:3" does not explain anything on screen, and neither does the
mod's ±280 budget being computed for 16:9.

What *does* explain the two geometric symptoms is the size in §1:

* **left clipping**: a row centred at x = −105 with a 470-unit-wide line spans
  −340…+130, so 20 units fall off the left edge, and the label's beginning —
  the part that identifies the action — is what disappears;
* **column overlap**: the rows are centred at −105 and the inventory at +105,
  210 units apart, while a line at the observed size is ~470 units wide, so the
  two columns share ~260 units. At `fontscale = 1.0` the same strings are ~69
  units wide and the two columns are 210 apart: the layout arithmetic in C is
  sound, the size is what breaks it.

#### C.2.4 INCONNU

* `horzalign`/`vertalign` values other than `center`/`middle` on the port
  (`left`, `right`, `top`, `bottom`, `user_*`, `fullscreen`): stock uses all of
  them, the panel uses only centre and two `"left"` `alignx`; not observed on
  device. P3 measures the four corners.
* Safe-area behaviour on a notched device: this panel is a 4:3 tablet with no
  inset, so nothing is proven for other devices.

### C.3 Destruction and residue — `destroy()` is the open end, not the GSC

#### C.3.1 OBSERVED — the script side is exhaustive

`release(player)` (C:440-460) discards the backdrop, title, heading, message,
every row cell, every prompt and every inventory element, then clears the
session fields; `sync_rows` discards the previous generation before recreating
choice rows (C:353-365); `discard_elem` sets alpha 0 then calls `destroy()`
(C:462-467). `tools/lib/panel_tests.py` asserts exact counts and full
destruction under the offline harness. There is no element the script creates
that `release` does not enumerate, so a residue cannot come from a forgotten
handle in the source as it stands.

#### C.3.2 OBSERVED — the engine's free path, and what the port archive is missing

PC `destroy` (`HECmd` `0x82d760`) calls the free helper `0x6186a0(elem)` and then
**clears the type byte**: `mov byte [elem+0x70],0` at `0x82d787`. The helper
computes the slot from the address (`(elem − 0x2196d40)/0x88`), calls
`0x664770(index, 1, <global 0x24b71cc>, 0)` — a generic send helper that funnels
into `0x48e050` / `0x4bc0d0`, called *before* the free and keyed on the slot
index, which is what a per-slot invalidate to the client looks like (not proven
to be one) — then `0x51f3e0(elem)` and `0x6b2670(0, index, 1)` to mark the slot
free.

Port: the same `+0x70` type byte is what `HudElem_Alloc` tests for a free slot
(`a2ab10..a2ab30`) and what the two bulk teardown paths clear —
`HudElem_DestroyAll 0xa2b3e0` (`Scr_NotifyId 0xa2b4d4`,
`Scr_FreeHudElemConstStrings 0xa2b4ec`, `Scr_FreeEntityNum 0xa2b51c`, type byte
cleared `a2b538`, `memset` of the pool `a2b57c`) and
`HudElem_ClientDisconnect 0xa2b2a0` (notify, free strings, free entity, clear
type). So a correctly destroyed element *is* reusable and disconnected clients
are cleaned by the engine even when `endon("disconnect")` skips `release`.

What the archive does **not** contain is `HECmd_Destroy`'s own body on the port
(`0x7abc9c`, from `guest-server-builtins.tsv` entry `0x3088d80`) — the handler
behind `e destroy()`. That single function decides §3: whether it replicates
PC's notify-then-free, or only clears a field.

#### C.3.3 OBSERVED — one frame cannot isolate "stale"

Both rejected frames show a *bounded* number of giant lines (a contiguous
205–485 px mass plus one line at 504–577 in B), which is what 3 choice rows × 2
lines **plus** 4 inventory rows at the size of §1 look like: they are concurrent,
not necessarily stale. The live observation recorded in the evidence README
("captions from earlier frames stay superimposed") cannot be confirmed or refuted
from a single frame, and at 6.6× size every generation lands on the same band,
so one extra generation is indistinguishable from a neighbour.

#### C.3.4 INFERRED

If the port's `destroy` skips the client notification that PC's helper performs,
the server slot frees and is reused while the client keeps drawing the stale
copy — which produces exactly the residue symptom, and would also explain why
the residue is confined to the elements that are destroyed and recreated in
`draw` (the rows), never to the fixed elements.

#### C.3.5 INCONNU

* The port's `HECmd_Destroy 0x7abc9c` body.
* The port's client copy/rebuild cadence for destroyed elements
  (`HudElem_UpdateClient 0xa2b7b4` rebuilds the per-client arrays and caps each
  category at 31 — panel.md §B.2 — but the archive does not show
  what the *draw* does with entries between updates).

### C.4 What the rework may rely on today

1. **Size**: `fontscale` is honoured and linear at and above 1.0 (1.0, 1.1, 1.8
   measured). Every value below 1.0 is discarded and renders at one large
   constant. Until P1 explains the boundary, a sub-1.0 fontscale is not a
   size control on this port.
2. **Geometry**: anchors, the 640x480 space, `alignx`-by-centre, the origin and
   the fill mapping are correct as measured; clipping and column overlap are
   consequences of (1), not separate layout bugs. Do not re-tune x/y before the
   size is fixed — the correct x for a 69-unit line at 1.0 is the current one.
3. **Residue**: the script releases everything. Do not add more `discard_elem`
   calls; the open question is engine-side (`destroy` notify) and is P4.

Order for the rework: fix size first (and re-measure one frame), then re-check
anchoring on the fixed-size layout, then treat residue only if it survives a
correct size.

### C.5 The single probe

One loose script, six pages (the last optional), one run on the phone, same file
on PC first. It answers §1.4's three candidates, §2.4's corners and §3.5's
destroy question, and it prints the engine's own width next to the drawn width so
a metric/renderer disagreement is visible without guessing.

#### C.5.1 Page map

| Page | 10 s | What it settles |
| --- | --- | --- |
| `P1 SIZE` | 12 rows, two columns, tokens `S0.01 … S6.00`, identical witness string | the sub-1.0 boundary and whether any sub-1 value differs from another |
| `P2 FONT` | `default`/`small`/`big` at 1.0, `small`+0.9, and one element created early vs recreated mid-page at the same 1.0 | the font lever (the only proven sub-1.0 alternative), and H3 (same value, two lifetimes) |
| `P3 ANCHOR` | 5 corner markers (`left/top`, `right/top`, `left/bottom`, `right/bottom`, `center/middle`) + 5 x-ticks at −300/−150/0/150/300 | anchor semantics, the ±320/±240 field, no safe-area inset |
| `P4 DESTROY` | `GEN1` → `destroy()` → `GEN2` → `settext("")` → `GEN4` on the same anchor | whether `destroy()` removes the element, and whether empty text keeps glyphs |
| `P5 WIDTH` | `gettextwidth` per scale written *into* the label of the same row, witness drawn next to it | whether the engine's metric follows fontscale when the glyphs do not (separates a field problem from a draw problem) |
| `P6 POOL` (optional) | 40 labelled elements in one category | whether the 31-per-category client cap actually drops elements on the port |

Every page carries `P<n> <name> <countdown>` at y = −230 so each screenshot
identifies itself, and the whole sequence loops: a missed shot is retaken by
waiting one cycle.

#### C.5.2 Listing — `zzz_sq_scale.gsc`

Loose script, no includes, no `PrintLine` (it crashes the port, per
`tools/probe/panel/README.md`). Everything is drawn.

The listing below ships verbatim at
`tools/probe/panel-scale/zzz_sq_scale.gsc` (materialised 2026-11-14, task
; the probe directory's `README.md` carries the build identity, the
page table and the operator protocol). The document and the file hash to the
same value, and the project pipeline reproduces both hashes below — this
supersedes the scratch-directory compile originally recorded here:

```
gsc-tool -m comp -g t6 -s pc -w . zzz_sq_scale.gsc
  → "compiled t6/zzz_sq_scale.gsc", exit 0, no warning
  source  sha256 c23abc658772998fccac2de50386bddd06b5387974f33a33e42b5f59d953439f
  bytecode sha256 c183504dac070ae3d1918573b9d1b5fe57fc4ba918cdb74c4114af81cd84fe9d
```

`tools/build_mod.sh --source tools/probe/panel-scale --output build/probe-panel-scale
--compile-gsc` builds with 0 warnings / 0 errors, ships one IWD member
(`scripts/zm/zzz_sq_scale.gsc`, 7 658 bytes, exactly the bytecode hash above),
and that bytecode decompiles back to the six pages. Invariant for any later edit
on either side — these two hashes must stay equal:

```sh
awk '/^```c$/{f=1;next} /^```$/{f=0} f' research/panel.md (part C) | sha256sum
sha256sum tools/probe/panel-scale/zzz_sq_scale.gsc
```

That proves syntax, the builtin names it calls and the shipped bytes, not that
the port loads it or that any page draws.

```c
// HUD text scale / anchor / destroy probe. Spec: research/panel.md (part C).
// Not part of mod/. Deployed as a loose scripts/zm/ script, compiled bytecode.

main()
{
}

init()
{
    level thread sq_scale();
}

edge()    { return -310; }
top()     { return -210; }
step()    { return 70; }
witness() { return "|XXXXXXXXXX|"; }

sq_player()
{
    players = getplayers();
    if (!isdefined( players ) || !players.size) return undefined;
    return players[0];
}

sq_elem(player, x, y, scale, ha, va, ax, sort)
{
    e = newclienthudelem( player );
    e.foreground = 1;
    e.sort = sort;
    e.font = "default";
    e.horzalign = ha;
    e.vertalign = va;
    e.alignx = ax;
    e.aligny = "middle";
    e.x = x;
    e.y = y;
    e.fontscale = scale;
    e.alpha = 1;
    e.color = (1, 1, 1);
    e.hidewheninmenu = 0;
    return e;
}

sq_status(player, text)
{
    e = sq_elem(player, 0, -230, 1.0, "center", "middle", "center", 1004);
    e.color = (1, 0.82, 0.35);
    e settext( text );
    return e;
}

sq_drop(list)
{
    for (i = 0; i < list.size; i++)
    {
        if (isdefined( list[i] ))
        {
            list[i].alpha = 0;
            list[i] destroy();
        }
    }
}

sq_scale()
{
    wait 2.0;
    while (1)
    {
        page_size();
        page_font();
        page_anchor();
        page_destroy();
        page_width();
        page_pool();
    }
}

// P1 — the ladder. Left column sub-1, right column >= 1, 70-unit rows so a
// 52-unit cap never touches its neighbour. Left-aligned: even an overflowing
// line keeps its token on screen.
page_size()
{
    player = sq_player();
    if (!isdefined( player )) { wait 1.0; return; }
    s = sq_status(player, "P1 SIZE 10");
    els = [];
    els[els.size] = sq_row(player, edge(), top() + 0 * step(), 0.01, "S0.01 ");
    els[els.size] = sq_row(player, edge(), top() + 1 * step(), 0.30, "S0.30 ");
    els[els.size] = sq_row(player, edge(), top() + 2 * step(), 0.60, "S0.60 ");
    els[els.size] = sq_row(player, edge(), top() + 3 * step(), 0.90, "S0.90 ");
    els[els.size] = sq_row(player, edge(), top() + 4 * step(), 0.99, "S0.99 ");
    els[els.size] = sq_row(player, edge(), top() + 5 * step(), 1.00, "S1.00 ");
    els[els.size] = sq_row(player, -10, top() + 0 * step(), 1.01, "S1.01 ");
    els[els.size] = sq_row(player, -10, top() + 1 * step(), 1.20, "S1.20 ");
    els[els.size] = sq_row(player, -10, top() + 2 * step(), 1.80, "S1.80 ");
    els[els.size] = sq_row(player, -10, top() + 3 * step(), 2.00, "S2.00 ");
    els[els.size] = sq_row(player, -10, top() + 4 * step(), 3.00, "S3.00 ");
    els[els.size] = sq_row(player, -10, top() + 5 * step(), 6.00, "S6.00 ");
    wait 7.0;
    s settext( "P1 SIZE 3" );
    wait 3.0;
    sq_drop( els );
    sq_drop_one( s );
}

sq_row(player, x, y, scale, token)
{
    e = sq_elem(player, x, y, scale, "left", "top", "left", 1003);
    e settext( token + witness() );
    e.color = (1, 1, 1);
    return e;
}

sq_drop_one(e)
{
    if (!isdefined( e )) return;
    e.alpha = 0;
    e destroy();
}

// P2 — font lever, and one row recreated mid-page at the same fontscale.
page_font()
{
    player = sq_player();
    if (!isdefined( player )) { wait 1.0; return; }
    s = sq_status(player, "P2 FONT 10");
    els = [];
    e = sq_elem(player, edge(), -180, 1.0, "left", "top", "left", 1003);
    e.font = "default"; e settext( "Fdefault WITNESS " + witness() ); els[els.size] = e;
    e = sq_elem(player, edge(), -120, 1.0, "left", "top", "left", 1003);
    e.font = "small";   e settext( "Fsmall   WITNESS " + witness() ); els[els.size] = e;
    e = sq_elem(player, edge(), -60, 1.0, "left", "top", "left", 1003);
    e.font = "big";     e settext( "Fbig     WITNESS " + witness() ); els[els.size] = e;
    e = sq_elem(player, edge(), 0, 0.9, "left", "top", "left", 1003);
    e.font = "small";   e settext( "Fsmall0.9 WITNESS " + witness() ); els[els.size] = e;
    // three alignx values on one x, two-line text: reveals per-line alignment
    e = sq_elem(player, 0, 70, 1.0, "center", "top", "left", 1003);
    e settext( "ALLEFT\nXXXXXXXX" ); els[els.size] = e;
    e = sq_elem(player, 0, 120, 1.0, "center", "top", "center", 1003);
    e settext( "ALCENTER\nXXXXXXXX" ); els[els.size] = e;
    e = sq_elem(player, 0, 170, 1.0, "center", "top", "right", 1003);
    e settext( "ALRIGHT\nXXXXXXXX" ); els[els.size] = e;
    // lifetime control: same fontscale 1.0, created early vs recreated mid-page
    m = sq_elem(player, -10, -210, 1.0, "left", "top", "left", 1003);
    m settext( "M1.0 EARLY " + witness() );
    wait 4.0;
    s settext( "P2 FONT 6" );
    m.alpha = 0;
    m destroy();
    m = sq_elem(player, -10, -210, 1.0, "left", "top", "left", 1003);
    m.color = (1, 0.82, 0.35);
    m settext( "M1.0 LATE " + witness() ); els[els.size] = m;
    wait 3.0;
    s settext( "P2 FONT 3" );
    wait 3.0;
    sq_drop( els );
    sq_drop_one( s );
}

// P3 — four corners + centre, then five ticks at known x.
page_anchor()
{
    player = sq_player();
    if (!isdefined( player )) { wait 1.0; return; }
    s = sq_status(player, "P3 ANCHOR 10");
    els = [];
    els[els.size] = sq_marker(player, "left",   "top",    20, 20, 2.0, "TL");
    els[els.size] = sq_marker(player, "right",  "top",    20, 20, 2.0, "TR");
    els[els.size] = sq_marker(player, "left",   "bottom", 20, 20, 2.0, "BL");
    els[els.size] = sq_marker(player, "right",  "bottom", 20, 20, 2.0, "BR");
    els[els.size] = sq_marker(player, "center", "middle",  0,  0, 2.0, "C");
    els[els.size] = sq_tick(player, -300);
    els[els.size] = sq_tick(player, -150);
    els[els.size] = sq_tick(player,    0);
    els[els.size] = sq_tick(player,  150);
    els[els.size] = sq_tick(player,  300);
    wait 7.0;
    s settext( "P3 ANCHOR 3" );
    wait 3.0;
    sq_drop( els );
    sq_drop_one( s );
}

sq_marker(player, ha, va, x, y, scale, text)
{
    e = sq_elem(player, x, y, scale, ha, va, "center", 1003);
    if (ha == "left")  e.alignx = "left";
    if (ha == "right") e.alignx = "right";
    e settext( text );
    e.color = (1, 0.82, 0.35);
    return e;
}

sq_tick(player, x)
{
    e = sq_elem(player, x, 200, 1.0, "center", "middle", "center", 1003);
    if (x < 0) e settext( "T" + x );
    else e settext( "T+" + x );
    return e;
}

// P4 — destroy, recreate on the same anchor, empty text, reuse.
page_destroy()
{
    player = sq_player();
    if (!isdefined( player )) { wait 1.0; return; }
    s = sq_status(player, "P4 DESTROY S1");
    a = sq_elem(player, 0, 120, 1.5, "center", "middle", "center", 1003);
    a settext( "GEN1 ALIVE" );
    wait 2.0;
    s settext( "P4 DESTROY S2" );
    a.alpha = 0;
    a destroy();
    b = sq_elem(player, 0, 120, 1.5, "center", "middle", "center", 1003);
    b.color = (1, 0.82, 0.35);
    b settext( "GEN2 AFTER DESTROY" );
    wait 2.0;
    s settext( "P4 DESTROY S3" );
    c = sq_elem(player, 0, 165, 1.5, "center", "middle", "center", 1003);
    c settext( "GEN3 THIRD" );
    wait 2.0;
    s settext( "P4 DESTROY S4" );
    b settext( "" );              // empty text must leave nothing painted
    wait 2.0;
    s settext( "P4 DESTROY S5" );
    d = sq_elem(player, 0, 120, 1.5, "center", "middle", "center", 1003);
    d.color = (1, 0.3, 0.3);
    d settext( "GEN4 REUSE" );
    wait 2.0;
    sq_drop_one( a );
    sq_drop_one( b );
    sq_drop_one( c );
    sq_drop_one( d );
    sq_drop_one( s );
}

// P5 — the engine's own metric next to the drawn glyphs.
page_width()
{
    player = sq_player();
    if (!isdefined( player )) { wait 1.0; return; }
    s = sq_status(player, "P5 WIDTH 10");
    els = [];
    els[els.size] = sq_width_row(player, top() + 0 * step(), 0.50, "W0.50 ");
    els[els.size] = sq_width_row(player, top() + 1 * step(), 1.00, "W1.00 ");
    els[els.size] = sq_width_row(player, top() + 2 * step(), 2.00, "W2.00 ");
    wait 7.0;
    s settext( "P5 WIDTH 3" );
    wait 3.0;
    sq_drop( els );
    sq_drop_one( s );
}

sq_width_row(player, y, scale, token)
{
    e = sq_elem(player, edge(), y, scale, "left", "top", "left", 1003);
    e settext( token + witness() );
    w = e gettextwidth();
    e settext( token + "W=" + w + " " + witness() );
    return e;
}

// P6 — 40 elements in one category: does the client cap drop any?
page_pool()
{
    player = sq_player();
    if (!isdefined( player )) { wait 1.0; return; }
    s = sq_status(player, "P6 POOL 10");
    els = [];
    for (i = 0; i < 40; i++)
    {
        x = -300 + (i % 10) * 66;
        y = -180 + int( i / 10 ) * 60;
        e = sq_elem(player, x, y, 1.0, "center", "middle", "center", 1003);
        e settext( "E" + i );
        els[els.size] = e;
    }
    wait 7.0;
    s settext( "P6 POOL 3" );
    wait 3.0;
    sq_drop( els );
    sq_drop_one( s );
}
```

Notes on the listing: `x = -300 + (i % 10) * 66` keeps 40 labels inside ±320;
`step()` 70 > the 52-unit cap measured in §1.2, so P1's rows cannot touch even if
a value is discarded; P1's tokens are left-aligned so an overflowing line still
shows which scale it *is*, which is what the rejected frames could not do.

#### C.5.3 Deploy and capture — Android

The listing ships at `tools/probe/panel-scale/zzz_sq_scale.gsc`, with its build
identity and this protocol repeated in `tools/probe/panel-scale/README.md`. One
file is enough: `tools/build_mod.sh` compiles every top-level `*.gsc` of
`--source`, and the `tools/probe/android-cap/` probe is a one-file precedent.
Not run on a device yet — the run below needs the operator.

```sh
# 0. the frame set and the surface size land here
mkdir -p artifacts/panel-text-scale

# 1. compile the loose script (same pipeline as tools/probe/input)
tools/build_mod.sh --source tools/probe/panel-scale --output build/probe-panel-scale --compile-gsc
unzip -p build/probe-panel-scale/mod.iwd scripts/zm/zzz_sq_scale.gsc > build/probe-panel-scale/zzz_sq_scale.gsc
sha256sum build/probe-panel-scale/zzz_sq_scale.gsc

# 2. deploy next to the stock scripts, nothing else touched
adb get-state
adb push build/probe-panel-scale/zzz_sq_scale.gsc /sdcard/Emu/pluto_t6_full_game/scripts/zm/zzz_sq_scale.gsc
adb shell "ls -l /sdcard/Emu/pluto_t6_full_game/scripts/zm/"

# 3. surface geometry, to convert every measurement later
adb shell wm size > artifacts/panel-text-scale/wm-size.txt

# 4. launch, then Zombies > Solo > Green Run > Town > Survival > Start Match
adb shell am start -n com.t6requiem.bo2arm/org.wiiucoop.bo2android.MenuActivity
# navigation coordinates (2448x1848), from research/resume.md (part G)
# "Reproduction and safety":
#   Zombies (1810,850)  Solo Play (960,770)  Green Run (1224,850)
#   Town (1290,690)     Survival heading (1660,575)  Start Match (260,250)

# 5. capture one full cycle: 6 pages x 10 s = 60 s, one shot every 2 s
for i in $(seq 1 35); do
  adb shell screencap -p /sdcard/sq_scale_$i.png
  adb pull /sdcard/sq_scale_$i.png artifacts/panel-text-scale/ > /dev/null
  sleep 2
done

# 6. cleanup: remove the loose script, nothing else
adb shell "rm /sdcard/Emu/pluto_t6_full_game/scripts/zm/zzz_sq_scale.gsc"
```

No dvar, no store, no mod swap, no profile write: the probe only draws. The
35-frame burst covers the 60 s cycle with overlap, so a page is never missed.

#### C.5.4 Same probe on PC first (reference, cheap)

```sh
tools/build_mod.sh --source tools/probe/panel-scale --output build/probe-panel-scale --compile-gsc
tools/deploy_mod.sh --build build/probe-panel-scale --destination "$T6_MODS_DIR/panel-scale" \
  --write --allow-storage-write
```

Launch a solo map with `panel-scale` enabled and screenshot the same six pages
(any desktop capture). PC is where the mapping *should* be proportional all the
way down; it costs ten minutes and removes the "is this port-specific" doubt
before the phone run.

#### C.5.5 What to read on each capture, and the verdict

Read the token at the left of each row (always visible), the cap height in
device px, and `units = px / (H_device/480)` with `H_device` from `wm size`.

| Page | Reading | Verdict |
| --- | --- | --- |
| P1 left | heights of `S0.01 … S0.99` vs `S1.00` | all equal to each other and ~6.6–6.9× `S1.00` → sub-1.0 discarded (reproduces §1.2, H1 or H2). Strictly proportional → the port honours sub-1.0 and the giant rows come from element identity, not the value (H3). Tiny/invisible → sub-1.0 truncates to 0. |
| P1 right | `S1.01 … S6.00` | linear in `fontscale` → confirms the ≥ 1.0 half of the rule; a plateau above some value gives the engine's clamp. |
| P2 | `Fdefault` / `Fsmall` / `Fbig` at 1.0 | different heights per font → `font` is a usable smaller-size lever; `Fsmall0.9` shows whether font + sub-1 combine. `M1.0 LATE` equal to `Fdefault` → lifetimes are not the cause (H3 out). |
| P2 alignx | the three two-line labels | per-line alignment differs → `alignx` works per line; identical → it aligns the block only, so a right-aligned column is not achievable this way. |
| P3 | corner marker pixels and ticks | corners land inside their quadrants at 20-unit insets, ticks on `W/2 + x·W/640` → anchors and the 640-wide field confirmed on device, no safe-area inset. Any corner outside its quadrant names the failing `horzalign`/`vertalign` value. |
| P4 | `GEN1 ALIVE` after S2 | gone → `destroy()` is honoured server and client. Still visible → `destroy()` does not reach the client (the §3.4 hypothesis, and the residue's cause). Reappears when `GEN4` is created → the freed slot's client copy is stale. `GEN2` still visible after S4 (`settext("")`) → empty text keeps glyphs, and the mod's alpha-to-0 rule is required. |
| P5 | `W=` next to the drawn witness | `W` scales with 0.50/1.00/2.00 while the glyphs do not → the metric reads `fontscale` but the draw does not: the defect is in the draw path, not the field (H2). `W` also constant for 0.50 → the field never holds our value (H1). |
| P6 | how many of `E0…E39` are on screen | 31 → the client cap is real and the panel's 12 elements must stay clear of stock's occupancy; 40 → no cap on the port. |

One run, six pages, and §1.4/§2.4/§3.5 are decided. The run also produces the
first accepted rendering evidence this feature needs: the frames become the
reference for the rework, and they replace nothing that exists today.

### Unverified

* Whether the port's `destroy()` notifies the client (§3.2/§3.4) — P4.
* The port body of the `fontscale` field setter and of the client text draw —
  needs the guest ELF, which is gone; re-extraction is one command:
  `unzip -p T6Requiem-2.1.0-beta.apk assets/guest/t6zm_guest.elf > <T6_SCRATCH>/t6zm_guest.elf`
  then verify `sha256sum` = `6addeabe…`, then
  `llvm-objdump -d --start-address=0x7abc90 --stop-address=0x7abe00` for
  `HECmd_Destroy`, and `--start-address=0xa2a8f0 --stop-address=0xa2aa40` for
  the port's `gettextwidth`.
* Whether the port honours `font = "small"` / `"big"` — P2.
* The 31-per-category client cap as observed at runtime — P6.
* Multi-line vertical layout on PC (first line on the anchor vs block centred):
  measured on the port (§2.2), not reproduced on PC.
* Anything on a device whose aspect is not 4:3; nothing here was measured off
  the 2448x1848 panel.

Next three experiments, in order: (1) PC run of the probe, same six pages, to
have the reference column; (2) the Android run above, six pages, frames kept
under `artifacts/panel-text-scale/`; (3) if P4 shows `GEN1` surviving, re-extract
the guest ELF and read `HECmd_Destroy` at `0x7abc9c` before touching `mod/`. Both
runs are executable as written: the probe ships compiled, and its two hashes and
the page table are in `tools/probe/panel-scale/README.md`.

## Part D: Android startup panel blocker audit (2026-11-03)


Baseline: `b24efde`; branch: `fix/panel-input`. No runtime code change,
deployment, phone access or runtime acceptance. This note owns this follow-up;
`panel.md` (part E) describes the earlier timeout-removal experiment.

### Verified project-source findings

These are shared GSC source findings, not Android aarch64 or PC x86 engine
findings. The supplied incident summaries are not locally inspected log files.

- **Correction (2026-11-16, audit §3.3):** `resume_if_saved()` had no caller in
  `mod/` and was deleted as dead code; nothing sets `startup_pending = 1` now.
  The bullet below is the state at the time of this note.
- `_savequit_provider.gsc:101-112`: only `resume_if_saved()` sets
  `startup_pending`. It requires availability, no disabled/failed flag, intent
  `none`, an undecided gate and a committed row. Explicit launch intent `resume`
  returns at line 105 without scheduling a panel. Existing
  `test_startup_only_after_success_and_not_with_launch_intent` covers this
  behaviour. It does not establish the affected launch's cached intent.
- `_savequit_provider.gsc:118-147`: pending, entered, successful restore and a
  living first player precede opening. Pending is consumed before checking an
  existing panel or looking up the save row. Those branches can also prevent
  opening. `main.gsc:44-53` must actually reach `startup_tick()` for any of this
  to run. The supplied restore-complete trace alone cannot distinguish these
  conditions or establish execution of the entry loop.
- `_savequit_hud.gsc:204-219`: ownership and liveness guard the polling loop;
  `read_buttons` (line 300) dispatches use/melee/frag/aim/attack to the five
  requested builtins. `_savequit_input.gsc:83-108` emits on a new press, clears
  held state on release, and repeats only navigation. A held-at-open button is
  suppressed until release. The source contains no round-gate predicate here.
- `_savequit_diag.gsc:15-34`: the trace retains only eight entries. Absence of
  an old opening tag alone is not proof the opening call never ran.
- `git diff 71ca664 b24efde -- mod/`: the input module and engine entry loop
  are unchanged; the HUD loop adds only two diagnostic notes. Startup's
  predicate chain is unchanged. These changes alone do not identify a new
  failed predicate in the reported later run.
- `_savequit_provider.gsc:30-34,151-166` retains a 30000 ms default timeout.
  `_savequit_hud.gsc:209` invokes `_savequit_panel::keep_warning_open`, which
  refreshes the timestamp while reading warnings. No deadline was removed.

### Offline coverage produced

The earlier deadline test checked source text and BACK, but never called the
actual timeout function. The harness now exposes `timeout` and a synthetic
warning fixture. Two behavioural tests execute the real provider/HUD/model:

- Still open at 29999 ms; closed at 30000 ms; current intent and persisted
  next-launch intent unchanged.
- Warning polling refreshes the deadline past the original expiry; BACK returns
  to choice; a fresh 30000 ms interval closes it without changing intent.

Existing tests exercise deferred opening after simulated restore success,
release/press navigation and confirmation before the gate returns, held-at-open
suppression, and BACK closing immediately. Button values, player liveness,
restore-complete fixture and VM scheduling remain mocked. These checks do not
reproduce either device incident or prove runtime input delivery.

### Unverified

Inspected Android log: `<SCRATCH>/logs/t6requiem_log.txt`, SHA-256
`9818c29d08d449230cb4bdf956f15e9ef93294eb919621c8c0b239187b002781`.
Lines 6168-6248 record module loading, including `main.gsc` with init and the
diag/flush/getfunction probes. No `sq_diag_trace`, `provider:`, `map_start:`,
`panel:` or `sq_intent` record was found. The file does not establish loaded
bytecode identity for either reported build or the cached launch intent.

Neither incident has an established root cause. In particular explicit launch
`resume`, stale ownership, missing metadata, stopped scheduling and zero raw
button reads are alternatives, not conclusions. No speculative runtime patch
was applied, as requested.

Next three experiments for a separately authorized device run:

1. Hash the loaded scripts against both source builds; capture cached intent,
   pending/entered/restored/disabled/restore_failed, first-player liveness,
   provider/HUD ownership and save-row existence on the first post-restore
   entry-loop iteration. Use a bounded one-shot `diag::note` record, not prints.
   This identifies the exact failing startup predicate or missing iteration.
2. On the visible-panel build, record one bounded sample of session/tick,
   bindings size and raw five-button values before/after release and press;
   compare with emitted events. Use the existing trace transport, preserving
   the eight-entry limit. This separates missing polling, absent engine reads
   and debounce suppression without changing the bindings speculatively.
3. After the evidenced correction, repeat a held-round scenario and successful
   restore, then measure 30-second expiry, warnings refresh and BACK on PC and
   Android. Capture the full trace before it rolls over and verify intent and
   save markers remain unchanged on expiry/BACK.

Validation output: `research/evidence/panel-input-blocker/`.
`tools/test_roundtrip`: 303 tests passed; `python3 tools/test_mod_builtins.py`:
27 passed; `tools/build_mod.sh --compile-gsc --output build/panel-input-audit`:
exit 0, 37 compiled sources (gsc-tool 1.6.2.364); `git diff --check`: clean.

## Part E: Startup panel input audit (2026-11-03)


Status: timeout removal implemented; Android silent-input bug **not reproduced or
fixed**. No phone deployment or runtime acceptance was performed. Source baseline
was main `11a33fb` (the requested `8bdbe5e` plus a lab-status documentation commit).
The concurrent restart-probe commit `f1c9029` advanced main during validation;
its files are outside this change.

### Verified source control flow

These are findings about the project GSC, shared by both targets, not proof of
Android aarch64 VM scheduling or PC x86 runtime behaviour:

- `mod/_savequit_main.gsc:54` (`sq_map_start_hold`) chains the previous callback,
  calls `resume_if_saved`, then `integration::map_start`. It does not call the
  legacy `resume::sq_initial_wait` or ask the player synchronously.
  **Correction (2026-11-16, audit §2.4/§3.3):** no longer true. The hold calls
  `provider::hold_choice()` / `loading_decided()` then `integration::map_start`;
  `resume_if_saved` had no caller in `mod/` and was deleted as dead code.
- `mod/_savequit_integration.gsc:386-394` sets `rt.restored = 1` only after
  `adapters::apply_restore` returns successfully. `rt.entered` alone, set at
  entry, is not a restoration-complete indicator.
- `mod/_savequit_provider.gsc:107-131` (`startup_tick`) requires `rt.restored`
  before opening the deferred choice. Thus the normal startup choice cannot be
  drawn while the same restore invocation is waiting in turbine completion.
- `mod/_savequit_buildables_replay.gsc:177-181` waits at most 20 iterations of
  0.05 seconds for `ticket.done`, then restores the callback and refuses failure.
  A yield here suspends this invocation; it does not itself set `rt.restored`.
- `mod/_savequit_hud.gsc:204` (`panel_loop`) tests panel/session ownership and
  `isalive`, reads buttons, calls the debounce and handles its events. It has
  no dependency on `rt.entered`, `rt.restored`, the round number, or a round
  notification. Its first-poll and delivered-event diagnostics now enter the
  existing eight-entry trace ring (`_savequit_diag.gsc::note`), never println.

Stock comparison evidence, **PC x86 only**, extracted bodies:
`artifacts/deployed-replay-transit/source/zm_transit_patch/maps/mp/zm_transit.gsc`
`buildable_build_custom_func:3259` only counts built parts and starts dialogue;
`zm_transit_sq.gsc::builable_built_custom_func:1114` handles the jetgun quest.
Neither body disables player input. The core
`artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/zombies/_zm_buildables.gsc`
`player_build:1535` threads the completion hook; `onuseplantobjectuts:2555`
invokes the map hook and notifies `bomb_planted`. These are not a confirmation
of the Android stock implementation.

The supplied symptom and log summary are user observations, not a locally
inspected `t6requiem_log.txt` artifact. Sleeping starting zombies alone do not
identify which script wait or actor state is holding them. No exact root-cause
file/line can be assigned from those observations and this source audit.

### Timeout change and escape routes

Removed the ten-second `startup_choice_timeout_ms` / `startup_timeout_tick`
path, its entry-loop call, deadline/session fields, and warning-page deadline
refresh. Also removed the unused, offline-only `map_start_choice` synchronous
waiting path with `provider_timeout_ticks`, its 1800-tick default and lab
override. It was not called by the production round callback. No unbounded
replacement wait was introduced.

The choice remains open until a selection, FRAG/BACK, death, explicit provider
close, or end-game cleanup. BACK from warnings returns to the choice; BACK on
the choice closes it. RESUME and BACK leave the current resume unchanged; the
two new-game choices set the next-launch intent. The panel itself never holds
the round callback while waiting for an answer. The stock pause menu/Quit is
unchanged (the supplied session summary reports it opening). These routes do
not prove that BACK currently reaches GSC on the affected device.

### Offline evidence

`ProviderTests.test_raw_input_works_before_gate_return` runs the actual
`hud::panel_loop` for individual raw-button frames (suspended at its wait),
with `rt.entered == 0` throughout. FIRE/AIM navigate; USE/MELEE select;
FRAG closes. Engine button returns are mocked. This extends the former harness,
which injected events directly into `handle` and could not detect a broken
`read_buttons`/debounce/loop connection. It does **not** emulate T6 thread scheduling
or reproduce the Android failure: the existing input code passes this scenario.

`test_startup_has_no_deadline_and_back_still_closes` advances the mock clock by
24 hours, verifies the startup choice remains open and FRAG still closes it;
it also checks removal of the old deadline paths. Existing tests retain
restore-readiness, session, death, boundary and warnings navigation coverage.

Validation results are recorded in `research/evidence/startup-panel-input/checks.txt`.

### Unverified

The root cause of Android silent input, the actual loaded bytecode identity,
and any difference between the deployed control flow and this checkout remain
open. Next three experiments, for the orchestrator's explicitly planned device run:

1. Record hashes of the installed GSC files versus the compiled package and
   source revision. Success: establish exactly which code opened this panel.
2. In the same session, capture entry/return of the round callback and
   `apply_restore`, plus HUD opening. Success: establish whether the callback
   really remains held with the choice visible, without inferring it from actors.
3. Read `sq_panel_tick`, `sq_panel_session`, open flag, raw button transitions
   and the trace ring while pressing/releasing AIM, FIRE, USE and FRAG; compare
   the same save with/without the complete turbine bench. Success: distinguish
   inactive polling, zero reads and debounce suppression, and identify the
   triggering state transition before changing restore scheduling. The new
   `panel: polling` and `panel: input <event>` ring tags support this; they are
   not engine log lines. Confirm indefinite reading and both BACK paths too.

## Part F: Android HUD pool observation preparation


Owner: task 25134b78. Protocol: `tools/probe/android-hud-pool/README.md`.
No device access or runtime measurement was performed. This observation asks
how many of the 31 per-category client-copy positions are occupied by eligible
stock and panel elements at each captured instant, and which pool indices the
static copy logic predicts will be omitted. It does not establish rendering or
an enduring icon budget.

The guest aarch64 ELF and static evidence are identified in
`research/panel.md` §B.2 and
`research/evidence/guest-panel-engine.asm`: allocation exhaustion is a distinct
global pool error, not a client-copy refusal. Saturation cannot measure this
budget and risks aborting cleanup.

The retained disassembly also qualifies the prior shorthand: the loop pointer
starts at `g_hudelems + 0x80` (`0xa2b7ec..7f8`), the word at that pointer is
filtered against client state (`0xa2b89c..8cc`), and the word four bytes later
selects category (`0xa2b908..91c`). Thus the fields are `+0x80` and `+0x84`
respectively, not category at `+0x80`. The state-9 exception checks flag
`0x20000` at `+0x4c` and another client's state (`0xa2b830..898`). Category
mask bits also gate copying (`0xa2b920..96c`). Owner alone cannot determine
eligibility. This finding is static, specific to the digest cited in the protocol.

### Unverified

Read-only access under actual device permissions, translation of guest virtual
addresses into process addresses, coherent captures, runtime filter inputs,
and all occupancy counts remain unknown. Next experiments, in a separately
planned device session:

1. Check authorized read-only process inspection and retain the permission result.
2. Resolve and validate guest mapping and GOT against known bytes and the pool;
   stop if unavailable or inconsistent.
3. Capture closed/list/choice/closed snapshots with client filter inputs and
   repeat stable captures; classify indices only after validating the complete
   runtime filters and retain raw evidence.

## Part G: Startup choice before restoration — review and device handoff


This document supersedes the earlier version of this report. The candidate is `4fda1b7513d66a049ef39f326fa701a6f1066a79`, merged
into main at `cfb847b`. Its `mod/` and `tools/` match the independently built
candidate `6170ba3a812a68ab60de3b1d995344d5de8fd983`; the two commits differ
only in `research/RECON.md`. The earlier main baseline `2b1d7d0` disables
`hold_choice` and must not be used for this experiment.
The candidate changes the shared GSC source for PC x86 and Android aarch64;
this is source evidence, not a finding about either engine binary.

`_savequit_main::sq_map_start_hold` snapshots the initial player transform,
invokes `provider::hold_choice`, then `integration::map_start`.
`hold_choice` bypasses the question when a launch intent is already set; with
an existing save and no intent it waits for a choice or 90-second timeout.
`_savequit_transit::restore` records gate elapsed time and transforms; its
readback refusal includes actual and expected position and angles. Diagnostics
are held in the eight-entry `level.sq_runtime.trace` ring and `level.sq_error`
(`mod/_savequit_diag.gsc`), not automatically printed to logcat.

### Build to deploy in a later authorized experiment

From a clean checkout of the exact candidate, with the repository's extracted
stock `artifacts/` available, run:

```sh
git rev-parse HEAD
tools/build_mod.sh --compile-gsc
sha256sum build/mod/mod.ff build/mod/mod.iwd build/mod/mod.json
```

On 2026-11-03 this candidate compiled with GSC Tool 1.6.2.364 and OAT with
zero warnings/errors. The resulting hashes were `mod.ff`
`c7261de15b6faa3cc40ccc00f3b335736070c7ee9e711e809d80509b423ee69d`,
`mod.iwd` `edf9d8a5f7d5629bd7fbf8330cd12d6f77e856920088d02cce9ce19eafdae3f2`,
and `mod.json` `0367b0f94d44800344e8d2166a44fd07754bac3102421e9bb75c326fca02e6da`.
Record actual hashes again; use the compiled scripts from that package. Follow
`mod/README.md` and `tools/probe/restore-android/README.md` for the existing
Android lab installation and backup procedure. Do not use the reader probe: it
forces resume and changes the experiment. No deployment was performed here.

### Controlled Android replay protocol

Use an isolated offline lab profile with one known committed TranZit save. Back
up the complete `players/config_zm.cfg`, loose scripts and installer state
before deployment; record the device identity, candidate SHA, package hashes,
save map/round and the saved origin/angles decoded from the backup. Preserve a
read-only master copy outside the device. Run each case from an identical copy
of that config and the same compiled scripts. Stop the app before restoring the
config between cases; do not overwrite the master. Avoid finishing a round,
game-over, Save & Quit, or any action that can publish or destroy the save;
stop the app after observations and restore the backup after all cases. Verify
backup hashes before and after. Do not mistake a destructive NEW GAME replace
or later round boundary for a read-only action.

For each case, start a fresh app process from that same baseline, record the
screen and times, and collect a separate logcat and config copy. For example,
with the device selected via `ANDROID_SERIAL` and the actual game root checked
first:

```sh
out=artifacts/ask-before-restore
mkdir -p "$out"
adb devices -l > "$out/device.txt"
adb logcat -d -v threadtime > "$out/before.log"
adb pull /sdcard/Emu/pluto_t6_full_game/players/config_zm.cfg "$out/master-config.cfg"
sha256sum "$out/master-config.cfg" > "$out/master-config.sha256"
# After each case, substitute direct-resume, delayed-resume, or new-game:
adb logcat -d -v threadtime > "$out/CASE-logcat.txt"
adb pull /sdcard/Emu/pluto_t6_full_game/players/config_zm.cfg "$out/CASE-config.cfg"
```

Logcat is supplementary: the diagnostic ring is not a logcat stream. For
actual ring observations, build a separate diagnostic package from the same
candidate plus `tools/probe/android-diag/zzz_sq_diag.gsc` using the throwaway
source-root recipe in `tools/probe/restore-android/README.md`. Record its
package hash separately. The probe samples `sq_diag_entered`,
`sq_diag_restored`, `sq_diag_intent`, `sq_diag_open`, `sq_diag_error`,
`sq_diag_count`, and `sq_diag_trace0` through `sq_diag_trace7` every 50 ms for
120 seconds. Capture their live values at each checkpoint through an available
device dvar inspection method, with timestamp, into `CASE-dvars.txt`; the probe
does not itself print them or guarantee config persistence. If no live dvar
reader exists, explicitly record that gap: neither logcat nor a pulled config
alone proves the ring values. Capture the screen to `CASE.mp4` with the lab's
recording method and note any lobby return or loss of input.

1. **Direct resume control:** set the declared `sq_intent` to `resume` in the
   restored lab config before process launch. Launch solo TranZit and record
   gate and restore observations. The explicit intent bypasses the choice;
   expect restored state if replay succeeds.
2. **Delayed RESUME:** restore the same master config, set `sq_intent` empty,
   relaunch the app and map, leave the startup choice open for a measured
   interval shorter than 90 seconds, then choose RESUME. Before the choice,
   expect `entered=0`, `restored=0`; after successful replay expect both 1.
   Compare gate duration and both transforms with the control and saved values.
3. **NEW GAME without restart:** restore the same master config, clear intent,
   relaunch, wait the same interval, then select NEW GAME **without saving**.
   Observe round 1 and continued play in the same launch, with no replay and
   `restored=0`; record whether the process/map restarts. This choice preserves
   the existing save by design. Pull the post-case config and compare the save
   fields with the master; do not claim preservation solely from the HUD.

Expected ring strings on a successful TranZit replay are
`provider: gate choice resume` for the choice path and
`transit: gate elapsed=<ms> origin=<initial> -> <before replay> angles=<initial> -> <before replay>`.
The direct intent bypasses `hold_choice`, so it need not emit the choice line.
Position refusal produces `transit: readback failed: position actual=<vector>
expected=<vector> delta2=<number> angles actual=<vector> expected=<vector>
delta2=<number> gate_ms=<ms> gate_origin=<vector> gate_angles=<vector>`;
other failures carry the relevant refusal field. Position squared error must
be at most 4 and angle squared error at most 0.01 for that readback
(`mod/_savequit_transit.gsc::verify` at the candidate). Success does not emit
actual-versus-expected position/angle values: absence of a refusal is not a
numeric measurement. The gate line is conditional on an initial player and
may be evicted from the eight-entry ring; sample promptly. NEW GAME does not
run the Transit replay and therefore should not emit its replay diagnostic.
Archive the three videos, timestamped dvar captures, logcats, configs, master
hash, build hashes and a short observation table under the output directory.

### Offline verification

On 2026-11-03, candidate `6170ba3` passed `tools/test_roundtrip` (301 tests),
`python3 tools/test_mod_builtins.py` (27 tests), and
`tools/build_mod.sh --compile-gsc` (zero OAT warnings/errors). The integrated
`4fda1b7` has identical `mod/` and `tools/` trees. These checks exercise
source-level behavior and compilation, not a T6 VM or Android acceptance.
An additional run on the integrated tree at `c96667d` completed
`tools/test_roundtrip` with 301 tests passing in 108.851 seconds (exit 0).

### Result: question before the map callback (2026-11-03)

`04134a7` moves `hold_choice()` ahead of the chained
`level.initial_round_wait_func`. TranZit's own callback is only
`flag_wait("initial_blackscreen_passed")` (`zm_transit.gsc:2035`), so the
question used to open after the intro blackscreen.

One armed Android run on the SM-F971B (T6Requiem, token `20261103T222251Z`,
mod stamps read from `config_zm.cfg` with `read_latency.py` unable to validate
the run, see below):

| Stamp | Before `04134a7` | After |
|---|---|---|
| gate entry | 2050 | 2050 |
| panel requested | 7450 | **2050** |
| first panel tick | 7450 | 2050 |
| first accepted input | 17550 | 8000 |
| `map_start()` returned | 19900 | **8200** |
| gate exit | 19900 | 8200 |

The panel opens 5.4 s earlier and the replay behind it costs 200 ms: the map
callback had already returned while the player read the question. Input time is
human and not comparable between runs.

Two limits are recorded, not resolved:

- `sq_lat_entry_ticks` stayed at 0 and `sq_lat_probe_mod` stayed empty, so
  `read_latency.py` refuses the run (`INCOMPLETE RUN`). The eight mod stamps are
  complete and internally ordered; the table above is read from the raw keys,
  not from the reader.
- The 5-10 s after the teleport before the weapons are usable remains outside
  the script window: the gate has returned at 8200 ms. A first-`start_of_round`
  stamp and a first-usable-weapon stamp are the next measurement; the round
  driver is held by the gate, so its post-callback setup is included in what
  the change moved earlier, not what it shortened.

### Unverified

The cause of the reported Android position readback failure is unverified; no
new device trace was supplied. Whether the wait, player movement, a transform,
or another factor accounts for it remains open. Device HUD/input readiness,
full replay and non-destructive same-launch NEW GAME also remain unverified.
The three controlled experiments above are the next evidence needed. Offline
checks do not establish Android acceptance and missing device traces do not
block code review.

## Part H: T6 Saved Games frontend feasibility


2026-10-29. Static investigation plus offline tool probes. No game launch,
phone interaction, profile write or installation change. PC means the x86
Plutonium executable/data; Android means the AArch64 recompiled guest, not
that PC executable. Product requirements: `docs/SPEC-v1.md`, sections 2, 3, 5.

### Verdict and single recommendation

**Use the existing Lua LUI frontend with `CoD.ListBox`, delivered as mod data.**
This is feasible with integration work and a mandatory Android runtime probe.
It is the only recommended path. No complete Saved Games flow is proven on
both platforms yet. In particular, reading the persistent save index before
hosting is still an unresolved dependency. A successful widget does not prove
persistence or launching/restoring arbitrary custom maps.

| Path | Verdict | Work / limitation |
|---|---|---|
| New compiled `.menu` through installed OAT 0.34.0 | Blocked with this tool version | T6 menu loaders are disabled; two local probes fail. Implement the T6 menu converter/loader or independently validate another compiler before pursuing it. |
| Existing-menu GSC `openmenu` / response | Feasible in a hosted player context, PC script and Android native evidence | Player/server transport exists; this does not establish a frontend GSC execution context. |
| Frontend entirely in GSC hudelems | Blocked as a demonstrated frontend solution | No frontend VM/player/input bridge established. Would require proving those first, then building list, focus, scrolling and styling. Not a substitute for the required pre-map UI. |
| Lua LUI frontend | Feasible with work | Existing PC mod source uses native list/style/events; Android has explicit mod-Lua read/load code. Must establish package precedence, frontend index access, controller behavior and launch handoff in game. |

### Evidence identities and boundaries

- Android guest: `<APK>/assets/guest/t6zm_guest.elf`, SHA-256
  `6addeabea61ded13dc3b33a82197f287d29288e0a39549886530a50876925c71`.
  Addresses below are ELF virtual addresses. `nm -S -C` and LLVM objdump
  supplied symbols and instruction bodies.
- PC executable identity: `research/RECON.md` section 1.1. No new PC handler
  address was established. Do not transfer Android addresses to PC.
- PC game data root: `<BO2>`.
  `zone/all/patch_zm.ff` SHA-256
  `f5a27345a61de5fabd735f45f05b127e95ad9a488619bd7fbc96ac14c5ab4d47`.
  `zone/all/ui_zm.ff` SHA-256
  `74c273336b22e1df9f23159b32bff3ea835e5939418326570c63ef9d3c47b8fc`.
- PC witness archive below Plutonium `storage/t6`:
  `mods/mod_to_launch_mp_maps_in_zombies/mod.iwd`, SHA-256
  `42f30e49ee1be42116b08a46f1cf7f4265afe0d580195f1808d12a0411303bf8`.
  Its presence/source is evidence, not a new observed launch.
- OAT Linker executable: `$HOME/.local/share/t6-savequit/tools/oat/Linker`,
  version 0.34.0, SHA-256
  `0e46f052ceb819e24656b45fcb3754c7c9a7ecd74de1e6095c8c67bb45a00896`.
  Release source tag resolves to `28b14ea0ee41844cfad9875176f9dc693db045cf`.
- Local untracked scratch/evidence is under ignored `build/frontend/`.
  Game Lua bytecode, archive members and native disassembly stay there.
  No extracted/decompiled game source is redistributed in this report.

REA GNU objdump could not disassemble this ELF32/AArch64 combination
(`UNKNOWN`, exit 1; Evidence
`ev_246534c376fc0e3f8eac30ee3039912f29b84097ca0fe9a01a91e05c6041f068`).
The usable disassemblies were produced with installed `llvm-objdump -d
--demangle --start-address=... --stop-address=...`; this is an explicitly
recorded provider limitation, not evidence that the functions are empty.

### H.1 Can a mod deliver a new .menu?

The engine has menu assets: OAT successfully inventories `menu, main`,
`menu, main_text`, `menu, live_flyout`, and others in PC `ui_zm.ff`.
That is distinct from having a source-to-asset compiler.

The exact pinned OAT source explains the failure:

- `src/ObjLoading/Game/T6/ObjLoaderT6.cpp:411-412` comments out
  `AssetLoaderMenuList` and `AssetLoaderMenu` registration.
- Its default creators and `GlobalAssetPoolsLoader` registration at
  lines 302-303 and 354-355 do not compile a new textual menu. Reusing an
  already loaded asset does not create the new Saved Games menu.
- `src/ObjWriting/Game/T6/ObjWriterT6.cpp:61-62` also disables menu dumpers.
- `docs/SupportedAssetTypes.md`, T6 table, marks MenuList dumping/loading
  unsupported. Generic `--menu-permissive` CLI help is not T6 support.

Primary source, pinned to the tested release:
<https://github.com/Laupetin/OpenAssetTools/blob/28b14ea0ee41844cfad9875176f9dc693db045cf/src/ObjLoading/Game/T6/ObjLoaderT6.cpp>.

Reproduction, entirely outside the game installation:

```sh
mkdir -p build/frontend/probe/zone_source
mkdir -p build/frontend/probe/zone_raw/menu_probe/ui
cat > build/frontend/probe/zone_raw/menu_probe/ui/savequit_probe.menu <<'EOF'
{ menuDef { name "savequit_probe" rect 0 0 640 480 visible 1 fullscreen 1 } }
EOF
cat > build/frontend/probe/zone_source/menu_probe.zone <<'EOF'
>game,T6
>name,menu_probe
menu,ui/savequit_probe.menu
EOF
$HOME/.local/share/t6-savequit/tools/oat/Linker --no-color \
  --base-folder build/frontend/probe \
  --output-folder build/frontend/probe/out menu_probe
```

Observed: `ERROR: Missing asset "ui/savequit_probe.menu" of type "menu"`,
`Failed with 0 warnings, 1 errors`. Replacing `menu,` by `menulist,` gives
that same missing-asset error for type `menulist`. Logs:
`build/frontend/menu-probe.log`, `menulist-probe.log`.
No working command for a new T6 `.menu` was found. No alternative compiler
was validated. This blocks this installed compilation path, not all possible
T6 modding tools or raw-menu runtime loaders.

#### Successful alternative packaging probe

A project-owned text Lua rawfile *does* compile and round-trip through OAT:

```sh
mkdir -p build/frontend/probe/zone_raw/menu_probe/ui_mp/t6/menus
cat > build/frontend/probe/zone_raw/menu_probe/ui_mp/t6/menus/savequit_probe.lua <<'EOF'
return { marker = "savequit_frontend_probe" }
EOF
cat > build/frontend/probe/zone_source/menu_probe.zone <<'EOF'
>game,T6
>name,menu_probe
rawfile,ui_mp/t6/menus/savequit_probe.lua
EOF
$HOME/.local/share/t6-savequit/tools/oat/Linker --no-color \
  --base-folder build/frontend/probe \
  --output-folder build/frontend/probe/out menu_probe
$HOME/.local/share/t6-savequit/tools/oat/Unlinker --no-color --list \
  build/frontend/probe/out/menu_probe.ff
```

Both commands exited 0. Linker reported zero warnings/errors; Unlinker listed
`rawfile, ui_mp/t6/menus/savequit_probe.lua`. FF SHA-256:
`84c538c61228a79cd2033ba8e67b04e839be4951a7c13e0fc2045e7671f1c45f`.
Extraction with Unlinker `--include-assets rawfile --output-folder
build/frontend/probe/extracted` and `cmp` against the input Lua also exited 0.
This is a packaging witness, not an auto-executing frontend or Android test.
The existing production build script emits only its marker rawfile, so it
would need an explicit Lua-asset build change to use this FF route.

### H.2 Open menu and receive a selection

Android instruction evidence:

| Handler | Address | Observed body |
|---|---:|---|
| `PlayerCmd_OpenMenu(scr_entref_t)` | `0x874b80` | Checks entity/client, gets argument 0 via `Scr_GetConstString` at `0x874ca0`, resolves `GScr_GetScriptMenuIndex` at `0x874cf0`, sends server commands at `0x874d2c` and `0x874d88`. Returns success/failure. |
| `PlayerCmd_OpenMenuNoMouse(scr_entref_t)` | `0x874de8` | Symbol identified; body not traced in this task. |
| `Cmd_MenuResponse_f(gentity_t*)` | `0xa1f818` | Parses command arguments, validates an integer against engine state at `0xa1f978-0xa1f99c`, adds two script strings at `0xa1fc14` and `0xa1fc24`, invokes an entity script thread with two arguments at `0xa1fc58`. |
| `LUI_CoD_LuaCall_SendMenuResponse` | `0x1091cd4` | Real non-weak symbol, distinct from its `_trap` at `0x10841bc`; body not traced here. |

Thus opening a named script menu and carrying two response arguments into
server script has a concrete implementation. It depends on an entity and
server context. PC data independently establishes the script side: extract `script` assets
from `patch_zm.ff`, then decompile `maps/mp/gametypes_zm/_menus.gsc` with
`gsc-tool -m decomp -g t6 -s pc`. Its `onplayerconnect` starts
`onmenuresponse` per connecting player (lines 51-57); `onmenuresponse`
waits for `"menuresponse", menu, response` at line 66, and lines 78/89
call `self openmenu(...)`. `init` precaches menu names at lines 28-44.
Raw script SHA-256:
`ee8d8a2574dcb476b1aac0d22da85291a05d22a8f448ce6af7c3c34f9c75ed4a`;
local decompilation SHA-256:
`5e53d9466007851e9822989da1f89f630b4b8dad087681366c21f8476b4afd6c`.
Local paths are `build/frontend/patch-scripts/maps/mp/gametypes_zm/_menus.gsc`
and `build/frontend/decompiled/t6/_menus.gsc`. This proves the PC event
contract; the downstream Android script callback still needs verification.
These handlers do not show that server GSC runs in the pre-host frontend.

LUI has a separate, direct choice mechanism: witness
`ui_mp/t6/menus/quicklaunch.lua:522-524` registers `listbox_focus_changed`
and `click`, reads `listBox:getFocussedIndex()`, then dispatches a selection.
Lines 915-923 wrap `LUI.createMenu.MainLobby`; lines 900-912 extend
`CoD.MainLobby.PopulateButtons`. This is the relevant frontend model.
The witness main file requires `T6.Menus.QuickLaunch` at line 34.

### H.3 Reusable list widget and Android loading route

**A stock list exists.** PC `patch_zm.ff` inventories rawfiles
`ui/t6/listbox.lua` and `ui/t6/listboxbutton.lua`. Extraction:

```sh
$HOME/.local/share/t6-savequit/tools/oat/Unlinker --no-color \
  --include-assets rawfile --output-folder build/frontend/patch-raw \
  <BO2>/zone/all/patch_zm.ff
```

`listbox.lua` is Lua bytecode, SHA-256
`e1f0aaf0db026880be2ceec7d818f709c9a0049c2cc924ca3bc4a4e19e602615`.
Byte offsets from `strings -t x`: `AddScrollBar` at `0x425`,
`SetTotalItems` at `0x46e`, `GetFocussedIndex` at `0x494`,
`listbox_focus_changed` at `0x1a9f`. These identify the asset's surface;
strings alone do not validate controller execution.

The installed mod provides readable usage: `quicklaunch.lua:513-529`
constructs `CoD.ListBox.new`, sets a fixed visible row count, attaches a
scrollbar when entries exceed rows, calls `setTotalItems` and `refresh`.
Lines 465-472 install select/back prompts and the back action. Reuse the
stock widget and theme rather than building a row navigation system.
Witness member hashes: `main.lua`
`cef36cc7eb9a8e15f6f03dfb9acb66aedbd2f7ce7b86b621c46f3712d8686dfb`;
`quicklaunch.lua`
`272c06bc3c4f0cbc83042a5be877dba23acab62c5f675593d3312ae6b388e15e`.

Android has more than generic menu strings:

- `hksL_loadfile_FastFile:0x1048cf0` first calls
  `hks_readModLuaFile:0x10485f0` at `0x1048d48`, then tries patch/raw/original/
  builtin fallbacks (`0x1048d70`, `0x1048dbc`, `0x1048ddc`, `0x1048e28`).
  At `0x1049028` it calls `hksi_lua_load` on the selected contents.
- `hks_readModLuaFile` lowercases the requested path and delegates at
  `0x1048688` to `HKS_Seam_ReadModLuaFile_NotRetail:0x103b234`.
- That seam requires a nonempty dvar string, opens the requested path using
  `FS_FOpenFileRead` at `0x103b2a8`, allocates, reads with `FS_Read` at
  `0x103b328`, closes at `0x103b330` and returns terminated contents.
  The identity of the gating dvar was not resolved in this task.
- `LUI_InjectMap_AddButtons:0x10c2938` uses `mapList`, `button_action` and
  a closure pointing to `LUI_InjectMap_Devmap:0x10c28b4`.
  The latter formats `devmap %s\n` (string VA `0x179da90`) and calls
  `Cbuf_AddText` at `0x10c2928`. This is a real port-specific LUI menu
  extension, not evidence that the save feature should launch with devmap.
- `LUI_CoD_LuaCall_Exec:0x10818a8` calls the controller-to-local-client seam
  then `LUI_CoD_Seam_CbufAddText` at `0x10819a4`. A launch command bridge
  exists statically, but exact solo/custom launch semantics need runtime proof.

These bodies justify prioritizing LUI without a new native patch. They do
not prove that our package is mounted before Zombies frontend construction.
Do not copy the PC witness's diagnostic `print` calls into shipped Android
code; the project's printing constraints still apply.

### H.4 Hudelems versus native UI

`GScr_NewHudElem:0xa2a6bc` calls `HudElem_Alloc(1023, 0)` at `0xa2a6cc`
and returns a script entity via `Scr_GetEntityId` / `Scr_AddObject` at
`0xa2a748` / `0xa2a758`. This establishes the gameplay HUD allocator,
not frontend drawing or frontend script execution.

| Route | Effort relative to requirement | Fidelity |
|---|---|---|
| `.menu` | Highest initial tooling cost here: implement/validate missing T6 converter plus feeder/index transport and frontend integration. | Native old-menu widgets, but the actual Zombies frontend witness is LUI; `.menu` alone does not deliver its theme/navigation. |
| GSC hudelems | Unbounded until frontend VM/input/render path is shown; then custom scrolling, focus, prompts and visuals. A menu after spawning violates the spec. | Requires reproducing native behavior and visuals manually; controller access before hosting is unproven. |
| LUI | Lowest demonstrated UI cost: stock list, button callbacks, prompts and MainLobby integration. Index IO and map launch remain substantive work. | Reuses the game's frontend elements; verify actual appearance/controller behavior on Android. |

No calendar estimate is defensible before the index IO and package probes.

### H.5 Map discovery, usermaps and DLC5

Keep two different datasets: **active saves** drive the Saved Games list;
**launchable maps** validate those rows. A map with no save needs no row.
Store the map asset key and launch context when saving, rather than trying
to infer them later from a translated label or mod folder.

Observed PC filesystem: `storage/t6/usermaps` currently has 28 directories;
examples `zm_theater/zm_theater.ff`, `zm_moon/zm_moon.ff` and
`zm_bridge/zm_bridge.ff`. The directory also holds localized FFs, so
listing every `.ff` would duplicate maps. DLC5 has `mods/dlc5/mod_load.ff`;
the folder name `dlc5` is not itself a map key. These are local PC conventions,
not an Android map manifest contract.

Observed Android surface: `LUI_CoD_LuaCall_GetMaps:0x108f5c4` creates a
Lua table and iterates in-memory entries with stride `0x70`; it sets fields
`loadName`, `name`, `mapPackTypeIndex` (strings VAs `0x1799e70`,
`0x1799e80`, `0x1799e88`). The body has no filesystem enumeration call.
`lui_local_GetMapsTableName_desc:0x1069ef8` returns
`zm/mapsTable.csv` at VA `0x1790108`.
This establishes a catalog surface, not that its upstream population includes
every custom map. `quicklaunch.lua:21-53` itself uses a hardcoded usermap
array, so that witness does not solve discovery either.

Proposed data route, still requiring tests:

1. Use the save index's keys and recorded launch context as the source of rows.
   Preserve separate `map`, game type and start location; witness
   `LaunchSolo:186-200` sets all three before `map`. Mod/package identity
   is also needed when an installed map depends on an enabled addon.
2. Compare against `Engine.GetMaps` / current Zombie map table on each target.
   Exercise a DLC5 map and a newly installed custom map, not only stock maps.
3. If custom maps are omitted, require an explicit addon/catalog contribution
   or a proven filesystem-list bridge on that platform. An external PC scan
   can generate a diagnostic catalog, but cannot satisfy Android startup on
   its own. No frontend Lua or GSC directory-list builtin is proven here.

Do not tombstone a save merely because this currently unproven catalog omits
its map. First prove absence detection; a disabled addon and an incomplete
catalog must not silently destroy the user's save.

### Unverified

- End-to-end frontend installation, custom Lua execution and controller
  navigation on either target in this task; Android visual acceptance remains open.
- Frontend read/rebuild of the persistent save index and cross-VM handoff;
  presence of engine filesystem functions does not grant Lua/GSC file access.
- Android downstream GSC menu-response callback/event and argument order; PC native handler addresses.
- Frontend GSC/CSC runtime and hudelem rendering/controller input before hosting.
- Alternative `.menu` compilers, runtime raw `.menu` loading, Wii U-compatible
  menu serialization and custom-map inclusion in `Engine.GetMaps`.
- Android mod mounting/gating dvar, initial load and hot-reload behavior of Lua;
  coexistence with DLC5 and other mods that replace the same frontend files.
- Stable launch keys and required context for every adapted Android custom map.

#### Next three experiments, in order

1. **One-session frontend discriminator, Android first.** In an explicitly
   planned isolated test deployment, enable a minimal mod whose own Lua adds
   a Saved Games button to the active Zombies lobby and a `CoD.ListBox` with
   20 synthetic map/round/date rows (more than the visible rows). Deliver text
   Lua via the proven rawfile FF path, requiring it from the actual lobby
   bootstrap. Capture a screenshot/video and loader logs. With a controller,
   reach row 20, select it, show its id in a LUI label, go back, reopen. No
   print or persistence dependency. Pass proves package loading, list and input
   in the frontend; failure must distinguish unmounted asset, missing require,
   Lua error or widget/input failure. Repeat same owned UI on PC afterward.
2. **Index and relaunch discriminator.** Replace synthetic data with a tiny
   index written through the project's separately validated storage route.
   Cold-start the frontend and read round/date plus one custom key before
   hosting. Select it, carry a bounded validated token into map startup, and
   verify the selected intent there. Fail closed on stale/malformed data.
   If no existing read/transport route works, record that precise data blocker
   before proposing a native bridge. Keep this separate from list rendering.
3. **Map catalog and coexistence discriminator.** Record `Engine.GetMaps`
   results through a LUI diagnostic page with stock, DLC5 and one new custom
   map enabled; repeat with the addon disabled. Compare actual launch keys,
   game type/start location and catalog membership on phone and PC. Launch
   each selection normally in solo. Only then implement absent-map pruning
   and freeze the catalog/adapter contract. Test coexistence with another
   frontend mod, since overwriting a full main file is a collision risk.
