# HUD provider: wiring the panel to the integration seams

2026-11-01, task f1034dff. Owner of this file: this task. It does not restate
[saved-games-panel.md](saved-games-panel.md) (panel model, HUD, input mapping)
or [integration-seams.md](integration-seams.md) (seams and lifecycle); it covers
the piece that connected them.

Revision 2026-11-14 (card `t_9a503c31`): "Text fallback block" and the evidence
list were corrected against the code as it stands. The banded layout table, the
14-character label budget and two test names it cited described an earlier HUD
that no longer exists; the current anchors, the implemented line rule and what is
measured versus declared are now stated there. The wiring sections are unchanged.

## Why it was missing

`integration::panel(open)` forwarded to the last function registered with
`_savequit_adapters::register_panel()`. Nothing ever registered one, so
`rt.panels` stayed empty and `panel(1)` returned 0. The panel library existed and
was tested, but nothing drew it, so the three intents could never be asked and a
save could never be captured.

The phone run also showed that the in-world entry could not be relied on to open
the question: `usebuttonpressed()` stayed false while the player held Use. The
map-start question therefore has to open without any press.

## What was built

`mod/_savequit_provider.gsc`, registered from `_savequit_main::arm()`:

```c
provider_panel( open )      // 1 only when the HUD really opened or closed
map_start_choice()          // auto-open, bounded hold, no press required
provider_shutdown()         // close on end_game
```

`sq_map_start_hold()` calls `map_start_choice()` **before**
`integration::map_start()`. That ordering is the whole point: `map_start()`
marks `rt.entered = 1`, after which `set_intent()` refuses a decision, so the
question must be asked while the gate is still open. The provider waits inside
the chained callback — the only `wait` this path adds; the HUD poll loop and the
restore replay have their own frame budgets — and the HUD thread closes the panel
on selection, back or death, so the hold always ends.

The player lookup is shared: the provider calls
`_savequit_players::sq_first_player()` like the entry, the resume hook and the
transit adapter, and that file is the only one calling `getplayers()`. The stock
helper `get_players()` is not registered on the Android guest, which was the
incident (`android-call-surface.md`). With that, the provider's whole engine
surface is `getsubstr`, `spawnstruct` and `toupper`, asserted as an exact set in
`tools/lib/hud_lint.py` so it cannot grow unnoticed.

Selection calls `integration::set_intent()` and returns. `map_start()` then runs
in the same synchronous callback with the decided intent: `resume` reads and
replays the committed save, `new_replace` writes the round-1 pending marker,
`new_nosave` disables the mod for the level. A timeout (1 800 ticks at 20 Hz,
90 s, overridable through `level.sq_provider_timeout` for a lab run) closes the
panel, leaves the intent `none` and writes nothing; the round starts as stock and
the previous save is untouched. Back and death do the same.

Content, per the 2026-11-01 request:

| Element | Source |
| --- | --- |
| header `MAP - ROUND N` | committed row from `_savequit_index::scan()`; `zm_` stripped, ASCII only |
| three choices with one sentence each | `_savequit_provider::choice_rows()` |
| weapons with clip/reserve and `UP` | `_savequit_store::read(map)` → `weapons` |
| equipment line | same state, only while three weapon lines leave room |
| perk icons | one element per perk, from the single table below |

The model gained an optional `header` (`panel::title()` returns it for the
choice); the HUD gained `set_header()` and `show_inventory()`, the latter
released with the rest of the elements. Layers stay 1002/1003/1004, the choice
rows are two-line labels at fontscale 1.5, and the inventory sits between the
rows and the footer. Texts are English only; no `PrintLine`.

`provider_panel(0)` returns what `_savequit_hud::close()` returned, so a panel
that was already gone (death, boundary watcher) reports 0 instead of claiming a
close it did not perform. The provider also releases the in-world entry's latch
(`rt.entry_open`) whenever it closes a list itself; see "Entry latch" below.

## Text fallback block

A perk without a proven material is text, and a text label is far wider than the
icon step: dropped onto that step it overlaps the next icon or label. The labels
therefore have their own grid under the loadout column, and the panel is
budgeted in characters and lines rather than eyeballed.

The layout below is the one in `mod/_savequit_hud.gsc` (functions named, so a
constant can be found without trusting this table). It replaces the earlier
banded table of this document (weapons at y 70/90/110, icons at 114/140, labels
at 138/154), which described a layout the HUD no longer uses; the accepted
anchors were re-measured against device frames in
[panel-text-scale.md](panel-text-scale.md) §1-§2.

| Element | Where | Anchors |
| --- | --- | --- |
| `ACTIONS` / `LOADOUT` | `build`, `show_inventory` | x `choice_x()` -105, y `choice_head_y()` -110, fontscale 1.0; the equipment line is the heading's **second line** |
| inventory (weapon lines) | `show_inventory` on `p.inv` | x `inv_x()` +105, y `inv_y()` -70, fontscale 1.0, at most `inv_max()` 4 rows, each row 2 lines at most (name, then counters) |
| perk icons / labels | `show_inventory` on `p.perks[i]` | x 60 and 150 (90-unit columns), y `perk_y()` 30 + `int(i / 2)` x 26, 20x20 icons, labels fontscale 1.0 |
| choice rows | `configure` | x -105, y -70/-20/+30, fontscale 1.0 |
| footer prompts | `configure` | y 188 and 212, fontscale 1.1 |

The band is 640x480 HUD units (-320..320 across, -240..240 down) and the port
maps it as `px = centre + coordinate x (surface / 640|480)`, measured — not
letterboxed, no safe-area inset (panel-text-scale.md §2.1).

Two numbers are **measurements** and one is still a **declared hypothesis**:

- **cap height ≈ 7.8 units per fontscale unit**, measured at 1.0, 1.1 and 1.8 on
  the phone frames (panel-text-scale.md §1.2). Multi-line text hangs **below** its
  anchor: the first line sits on `y`, the block grows down (§2.2). The line step
  is ≈ 1.53 x cap, measured on the oversized fallback population; at fontscale
  1.0 that extrapolates to ~11.9 units, so a multi-line block anchored near an
  edge must budget *below* `y`.
- **glyph advance is not measured.** The offline budget keeps the conservative
  declared 8 units per character at fontscale 1.0 (`tools/lib/provider_tests.py`,
  `GLYPH_ADVANCE`), which is why the label limit stays at 11 characters: at that
  advance an 11-character label is 88 units wide inside a 90-unit column. The only
  measurement available (~69 units for a 40+ character row at 1.0, derived from
  the rejected frames in §2.3) is a ratio, not a per-glyph reading, and the
  `gettextwidth` page that would settle it (P5, panel-text-scale.md §5.5) has not
  run. Until it does, the advance stays a bound, not a fact.

The label budget is enforced once, in `provider::perk_text_max()` (11 characters
at the time of writing, read by the tests from the source), and `shorten()` cuts
on a word boundary: `DOUBLE TAP ROOT BEER` becomes `DOUBLE TAP...`, never
`DOUBLE TAP ROOT B`. An unknown id keeps its own name (`specialty_custom` →
`CUSTOM`).

The line budget is the trade this section is named after, and it is implemented
in `provider::inventory()` with the two limits `weapon_max()` 3 and
`fallback_weapon_max()` 2:

- **every saved perk has a proven material** (or the save has no perk): three
  weapon lines, and the equipment line rides the `LOADOUT` heading;
- **one perk falls back to text**: two weapon lines, no equipment line. The third
  line is the text's, and the inventory keeps the first two slots — Mule Kick's
  weapon, normally the third slot, is the one that is not shown.

On TranZit that is exactly the Mule Kick case: the perk grants a third weapon and
the map precaches no `specialty_additionalprimaryweapon_zombies`. The cost is
explicit and documented, not a bug — `notes/BACKLOG.md` carries the decision and
`tools/lib/provider_tests.py` pins the behaviour
(`test_text_fallback_owns_the_third_weapon_line`, with the icon-only control in
`test_icon_perks_keep_three_weapons_and_the_equipment_line`).

A compact variant that keeps three weapons under a text fallback stays **closed**:
it needs a measured line height *and* glyph width per scale, and the second one
does not exist yet (above). Reopening it means running the P5 width page first,
then re-budgeting the column, not tightening these numbers by eye.

`tools/lib/provider_tests.py` asserts the budget against the real renderer: on
`zm_modded_map` with eight perks every label is drawn once, none on the icon
step, within 11 characters, and every element (weapons, icons, labels) stays
inside ±280 horizontally and above the footer band;
`test_rendered_choice_lines_fit_measured_canvas` checks the same against the
whole ±320 x ±240 field. A stock case (`zm_transit`, Juggernog icon + Mule Kick
label) asserts the icon stays on its own row and the label lands in the grid, so
text never shares the icon step.

## Entry latch and close reporting

`entry::poll()` sets `rt.entry_open` after the panel seam returned 1 and clears
it only in `entry::close()`. The provider closes its own list on a selection, a
back, a death and the round boundary; the entry never sees those, so before this
iteration the latch stayed set and `entry::poll()` refused to open the list again
for the rest of the round. `provider::release_entry()` clears it in every close
path (harmless for the map-start choice, where the entry never set it), and
`test_provider_close_releases_the_entry_latch` drives the real `entry::arm()`,
`entry::poll()` and `panel(0)` sequence: open, close, release the press, reopen.


Long names are shortened on a word boundary (`provider::shorten()`): the last
space before the ellipsis wins, and only a single unbroken token is cut at the
limit. The rule needs one engine fact that was open until now: GSC's
`getsubstr( string, start, end )` takes an **exclusive end index**, not a length.
Proven on the PC client, `t6zm.exe 0x840150` (`Scr_GetSubStr`, PC builtin table):
the third argument is read into `ebp` (`0x7fffffff` when omitted) and the copy
loop's condition is `esi < ebp` on the source index, so `getsubstr( s, 5, 6 )`
is one character. The offline mock (`tools/lib/gsc_offline.js`,
`s.substring(a, b)`) already models that; it is now cited instead of assumed.

## Perk content: one table

| Perk id | Label (uppercased from the stock hint) | Material | Maps whose fastfile holds it |
| --- | --- | --- | --- |
| `specialty_armorvest` | JUGGER-NOG | `specialty_juggernaut_zombies` | transit, prison, tomb, buried, highrise, nuked |
| `specialty_quickrevive` | REVIVE | `specialty_quickrevive_zombies` | all six |
| `specialty_fastreload` | SPEED COLA | `specialty_fastreload_zombies` | all six |
| `specialty_rof` | DOUBLE TAP ROOT BEER | `specialty_doubletap_zombies` | all six |
| `specialty_longersprint` | STAMIN-UP | `specialty_marathon_zombies` | transit, tomb, buried |
| `specialty_deadshot` | DEADSHOT DAIQUIRI | `specialty_ads_zombies` | prison, tomb |
| `specialty_additionalprimaryweapon` | MULE KICK | `specialty_additionalprimaryweapon_zombies` | tomb, buried, highrise |
| `specialty_scavenger` | TOMBSTONE | `specialty_tombstone_zombies` | transit |
| `specialty_finalstand` | WHO'S WHO | — (none proven) | — |
| `specialty_grenadepulldeath` | ELECTRIC CHERRY | `specialty_electric_cherry_zombie` | prison, tomb |

Every label is the localized string the stock machine prints, reached through
`_zm_perks.gsc::reset_vending_hint_string` (`:1602-1640`) or, for Electric
Cherry, `_zm_perk_electric_cherry.gsc:14`. The string keys and their English
values, with line numbers, are in
[evidence/hud-provider/perk-materials.txt](evidence/hud-provider/perk-materials.txt);
the table in `mod/_savequit_provider.gsc` repeats the `file:line` of each label
next to its row.

`specialty_zomblood` and `specialty_flakjacket` are deliberately absent: the
Vulture-Aid hint string exists (`en_patch_zm.str:5551`) but no extracted script
binds it to that perk id, and `specialty_flakjacket` does not appear in
`reset_vending_hint_string` at all. Neither gets an invented name: both fall back
to the id-derived text (`ZOMBLOOD`, `FLAKJACKET`).

## Perk icon materials and per-map availability

The stock HUD does not draw these icons itself in zombies: the perk strip is the
engine call `setperks()` on a HUD element (`_hud_util.gsc:899-913`), which takes
the live player. The panel cannot use it — the player it describes is the one
that would exist *after* a restore — so it draws each icon with `setshader()` on
a proven material and keeps a text label when there is none.

`setshader` with a name the loaded zones do not hold renders as a placeholder,
so availability is decided per map from the zone listings
(`Unlinker --list <zone.ff> | grep '^material, specialty'`), not assumed from the
perk name. TranZit, for instance, has no Mule Kick
(`specialty_additionalprimaryweapon_zombies`) and no Deadshot
(`specialty_ads_zombies`) material; on those maps the panel shows `MULE KICK` and
`DEADSHOT DAIQUIRI` as text. Buried precaches `specialty_vulture_zombies`, whose
binding to `specialty_zomblood` is unproven, so nothing is drawn for it. Modded
maps are in no row: unknown zone content means text for every perk.

Any other id also draws its name as text. The provider never calls `setshader`
with an unproven name, so an unavailable material cannot render as a white
square. No icon is loaded from a file.

The exact listings, with the FF sha256 of every zone, are in
[evidence/hud-provider/perk-materials.txt](evidence/hud-provider/perk-materials.txt).

## Evidence

Offline, review iteration 3, 2026-11-01 (this worktree):

```
timeout 600 tools/test_roundtrip                    -> Ran 210 tests, OK
timeout 600 tools/build_mod.sh --compile-gsc        -> 24 scripts, 0 warnings, 0 errors
timeout 600 tools/test_build_mod.sh                 -> PASS
timeout 600 python3 tools/test_install_savequit.py  -> 22 tests, OK
```

`tools/lib/provider_tests.py` executes the real provider, HUD renderer (mock
elements), integration seam and store reader through
`tools/lib/gsc_offline.js` (`op = provider`). It asserts: opening returns 1 and
carries the header and the three two-line rows; no save, another map's save and a
missing `sq_ready` do not open; each key sets its intent and fully releases the
HUD; back closes with intent `none` and no write; the timeout closes with
`choice timed out`; a selection delivered during the hold is in force before the
gate; a post-gate selection is refused; `end_game` shutdown releases the panel;
weapons/ammo render, the equipment line is dropped as soon as one perk falls back
to text, known perks carry their material, an unknown map and an unknown perk fall
back to text, an upgraded id shares its base row, and the header shortening ends
on a word boundary.

The fallback-block cases were re-cut when the layout changed (card t_9a503c31,
2026-11-14) — the names below are the ones in the file today:

- `test_choice_zones_and_perks_do_not_overlap` renders eight perks and three
  weapons on a modded map (every perk is text) and checks the whole block: every
  label drawn once, within 11 characters, every element inside ±280 horizontally
  and clear of the footer band, and no two element boxes intersecting. `elements`
  in the harness exposes x, y, fontscale and shader size for that.
- `test_text_fallback_owns_the_third_weapon_line` is the stock mixed case
  (`zm_transit`, Juggernog icon + `MULE KICK` label): two weapon lines, no
  equipment line, the label kept.
- `test_icon_perks_keep_three_weapons_and_the_equipment_line` is its control
  (`zm_tomb`, Mule Kick's own icon): three lines and the equipment line.
- `test_a_save_without_perks_keeps_the_full_inventory` is the no-perk case: no
  label exists, so no line is reserved.
- `test_close_reports_what_the_hud_did` closes the HUD behind the provider's back
  and asserts `panel(0)` returns 0, not a close that did not happen.
- `test_confirm_from_the_hud_key_handler_sets_the_default_intent` and
  `test_confirm_after_navigation_selects_the_next_choice` deliver `confirm`
  through `_savequit_hud::handle()` (the function the poll loop calls), not
  through the callback, so the default selection and one d-pad step both land.
- `test_provider_close_releases_the_entry_latch` runs `entry::arm()`,
  `entry::poll()`, `panel(0)` and the release-then-press reopen.

Two cases were added in iteration 2 because that version tested the provider in
isolation and never the two guarantees the task states:

- `test_chained_hold_runs_previous_then_the_question_then_map_start` calls
  `main::sq_map_start_hold` itself with a spy on `level.sq_previous_round_wait`.
  It proves the order the engine relies on: the map's callback runs once, the
  question opens and settles, `map_start()` then closes the gate (`rt.entered`),
  and the trace places `provider: choice settled resume` before the `map_start:`
  entry.
- `test_death_runs_the_hud_loop_tail_and_the_provider_forgets_the_panel` runs the
  real `_savequit_hud::panel_loop` with `isalive` false. The harness no longer
  strips that function, so its tail (`restore_back` → `close` → the provider's
  `choice_dismissed`) really executes: the HUD is fully released, the intent
  stays `none`, only `sq_intent ""` is written, and a following `panel(0)`
  returns 0 because the provider no longer believes a panel is open.

Retained output: [evidence/hud-provider/offline.txt](evidence/hud-provider/offline.txt).

## Unverified

- **No in-game frame exists.** Nothing in this task ran in the game, on PC or on
  the phone, so the offline suite is not acceptance. Still open: that a HUD
  element is visible during the held `initial_round_wait_func` (the Android gate
  holds the intro blackscreen there, `round-gate-android.md`
  §"Architectural consequence"), that gameplay buttons reach the script during
  that hold, and that the `_zombies` materials read as perk icons on either
  build.
- `usebuttonpressed()` was reported false on the phone while held; if that is
  still true at map start, the question opens and times out with no decision.
  The offline tests do not make the input surface work. This is why the question
  opens on its own and why the default selection is RESUME: a run with no input
  at all still shows the panel, and only the confirmation needs a press.
- The exact geometry has no accepted screenshot of this panel. The anchors above
  are declared constants of `_savequit_hud.gsc`; what is measured is the *size*
  (cap ≈ 7.8 units per fontscale unit, linear above 1.0) and the mapping, both
  re-read from the two rejected device frames (`panel-text-scale.md` §1.2/§2.1).
  The glyph advance is still a declared bound, so the offline budget and the
  renderer can disagree without the suite noticing; the lowest label is the first
  element to reach the footer if the real advance is larger.
- The fallback grid is capped at eight labels (2 x 4). A save listing more than
  eight perks (only a modded/cheat state could) draws the first eight; no stock
  character owns more than eight.
- The consultation list opened by the in-world entry is read-only: its selection
  closes and reports, and `entry::confirm()` is not bound to it. Save & Quit
  from the entry remains the integration task's open item.

### Runtime acceptance: not claimed, exact procedure for elo (2026-11-01)

The mission is unattended, so no input was driven and nothing was launched: a
game window plus `xdotool`-style input would take over the user's mouse and
keyboard, and the phone lab is folded (`hinge_angle 0.00`, internal panel
physically off, `screencap` black — the case the lab note forbids as evidence).
**The feature is therefore not accepted on this iteration.** What is missing is
one PC run; these are the steps, with the exact artifacts it must produce.

Prerequisites: a disposable Plutonium profile (or a backup of
`players/plutonium_zm.cfg`), the game closed before every install step.

1. Build and install the shipped scripts (never into a profile whose saves
   matter):

   ```sh
   bash tools/build_mod.sh --compile-gsc
   python3 tools/install_savequit.py install --target pc \
       --root /home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/storage/t6
   python3 tools/install_savequit.py verify  --target pc --root ...   # same root
   ```

2. Launch TranZit solo and play to round 2. The boundary write happens at the
   round 2 boundary (`between_round_over`), and the entry volume is armed there.
   The trace must contain `boundary: saved round 2`.

3. Quit through the stock pause menu. That sets `level.host_ended_game`, so the
   save is kept (`death: voluntary end, save kept`), not destroyed.

4. Relaunch TranZit. **No key press:** the panel must appear by itself during the
   intro hold, showing `TRANSIT - ROUND 2`, `RESUME` / `NEW GAME` / `NEW GAME
   WITHOUT SAVING` with their one-line explanations, the weapon line with
   clip/reserve, and the perk icons the zone holds.
   Artifact: a screenshot of the map-start panel (`frame1.png`).

5. Press USE (default selection is RESUME). The round must start at 2 with the
   saved loadout; the trace must contain `map_start: restored`.
   Artifact: a screenshot after the restore (`frame2.png`).

6. Re-read the save: `python3 tools/install_savequit.py verify` plus the `sq_*`
   dvars of the slot from `players/plutonium_zm.cfg` (map, round, timestamp).
   Artifact: `sq-dvars.txt`, which must still show `zm_transit`, round 2.

7. Negative control, same build: relaunch a map with no save. No panel may
   appear and the round must start as stock.

The trace ring is readable in game through the listing surface
(`_savequit_listing::status()`); without it, `level.sq_error` and the ring's last
eight tags are all that survives, so attach the whole ring if the panel does not
show.

Until those three artifacts exist, the honest status of this task is "wired and
offline-tested, runtime acceptance open".

## Next experiments

1. Execute the runtime procedure above (elo) and attach `frame1.png`,
   `frame2.png` and `sq-dvars.txt`. Then repeat choosing NEW GAME WITHOUT SAVING
   and check no key was written.
2. Same run with no save and with a save for another map: no panel must appear.
3. Android, same build (compiled bytecode in `scripts/zm/`): screenshot the panel
   during the intro hold, then one selection with each input the player has
   (touch overlay buttons, controller, keyboard) and record which one produced
   the intent. If none does, the result is a timeout with `intent none` and the
   input surface has to be attacked separately.
