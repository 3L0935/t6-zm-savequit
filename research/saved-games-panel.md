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
draw order. The backdrop is a full-screen `black` shader at `sort = 0`, the
value of the stock fade-to-black (`_zm_gametype.gsc:946/950`); body text starts
at `sort = 2`, the value of `create_simple_hud` (`_zm_utility.gsc:329`), and the
status lines (message, empty-list caption) use `sort = 3`. Stock examples of
increasing sort for stacked elements: `_zm_sidequests.gsc:711` (sort 20 for a
modal stage text) and `_hud_util.gsc:490/506/545` (backdrop/frame/bar at
-3/-2/-1).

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

Input goes through one table: `actionslotone` = up, `actionslotthree` = down,
`use` = confirm, `frag` = back, with press edge, 8-tick delay and 3-tick repeat
on a frame counter. That counter, not `gettime()`, drives the repeat so a paused
clock cannot freeze the debounce.

The four polling methods are **registered on both builds**, checked against the
extracted tables rather than inferred from stock scripts:

| Method | Guest (Android) | PC |
| --- | --- | --- |
| `actionslotonebuttonpressed` | 0x3089380, handler 0xa14590 | 0xc686f8, handler 0x44aa10 |
| `actionslotthreebuttonpressed` | 0x30893b0, handler 0xa146f0 | 0xc68728, handler 0x537090 |
| `usebuttonpressed` | `methods__00acc988` | `player_methods` |
| `fragbuttonpressed` | `methods__00acc988` | `player_methods` |

`tools/lib/hud_lint.py` re-checks every engine call in `_savequit_hud.gsc`
against `research/evidence/{guest,pc}-builtins.json`, so a call that exists on
only one build fails the offline suite. What stays unproven is the semantic
part: that these four actions are the d-pad or left stick on the port, and that
a keyboard can reach them. No directional or axis builtin is registered on
either build, so replacing `bindings()` is the only change a proven mapping
needs.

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
idempotent.

## Evidence

Offline, 2026-10-29 (iteration 2):

```
timeout 600 tools/test_roundtrip        -> Ran 60 tests, OK
timeout 600 tools/build_mod.sh --compile-gsc --output /tmp/opencode/sq-build-it2b
                                        -> mod.ff   c7261de15b6faa3cc40ccc00f3b335736070c7ee9e711e809d80509b423ee69d
                                           mod.iwd   1b2163cf5c7398261a3cf9168331d1de9ec676d53eba0c0f0b03cafdd86a573e
timeout 600 tools/test_build_mod.sh     -> PASS
```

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
run offline, three source-shape guards cover what the review found by reading:
the per-event loop checks `live(is_open, token, session)` before `handle`, the
backdrop layer stays at sort 0 below the body and front layers, and `draw()`
sets the alpha of the empty caption, message and scroll label from
`panel::opacity()`.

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
integration covered (the in-world trigger, the controls it froze). Nothing else
from the integration is assumed: no global name, no level field, no main.gsc
include. The integration can ask whether a save exists for the map it is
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
and destroys the seeds afterwards. No pause menu is involved. Progress goes to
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
- Whether `actionslotone`/`actionslotthree` are reachable with a controller and
  keyboard on PC and on the port, and whether they are the d-pad there; whether
  `usebuttonpressed()` is consumed by gameplay while the panel is open. The
  methods themselves are registered on both builds (table above), which is not
  the same fact. `research/gsc-input-and-pause.md` §5 E3 is the experiment.
- The exact geometry: the anchors, column positions and font scales follow the
  stock pattern, but no screenshot proves TV readability, that a 16-character
  map key and the centred ROUND column do not collide at the real glyph width,
  or that the backdrop alpha is right over a bright scene.
- Whether the sort values chosen for the text (2 and 3) sit above every stock
  HUD element drawn at the same time; no stock script was run to compare.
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
