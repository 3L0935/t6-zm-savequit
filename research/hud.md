# HUD provider, phase banner, invulnerability indicator and perk icons

The HUD lines fed by the integration seams: the provider wiring, the phase banner accuracy and the INVINCIBLE indicator, when that indicator is true map by map, and why perk icons cannot be drawn on converted maps.

This file merges former standalone research documents, one part each. Section numbers carry the part letter (`§B.3` is section 3 of part B); a bare `§n` inside a part refers to that part. Short aliases defined in a part preamble (for example **AF**, **AL**) keep pointing at the part they name.

| Part | Former file | Subject |
|---|---|---|
| A | `hud-provider.md` | HUD provider: wiring the panel to the integration seams |
| B | `hud-status-accuracy.md` | Phase banner accuracy and an invulnerability indicator |
| C | `invulnerability-paths.md` | When the INVINCIBLE mention is true, map by map |
| D | `perk-hud-materials.md` | Perk HUD icons: where the `specialty_*` materials live, and why a converted map cannot draw them |

## Part A: HUD provider: wiring the panel to the integration seams


2026-11-01, task f1034dff. It does not restate
[panel.md](panel.md#part-a-saved-games-panel-in-gsc) (panel model, HUD, input mapping)
or [integration-seams.md](integration-seams.md) (seams and lifecycle); it covers
the piece that connected them.

Revision 2026-11-14 (card `t_9a503c31`): "Text fallback block" and the evidence
list were corrected against the code as it stands. The banded layout table, the
14-character label budget and two test names it cited described an earlier HUD
that no longer exists; the current anchors, the implemented line rule and what is
measured versus declared are now stated there. The wiring sections are unchanged.

### Why it was missing

`integration::panel(open)` forwarded to the last function registered with
`_savequit_adapters::register_panel()`. Nothing ever registered one, so
`rt.panels` stayed empty and `panel(1)` returned 0. The panel library existed and
was tested, but nothing drew it, so the three intents could never be asked and a
save could never be captured.

The phone run also showed that the in-world entry could not be relied on to open
the question: `usebuttonpressed()` stayed false while the player held Use. The
map-start question therefore has to open without any press.

### What was built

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
incident (`android-guest-gsc.md` (part A)). With that, the provider's whole engine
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

### Text fallback block

A perk without a proven material is text, and a text label is far wider than the
icon step: dropped onto that step it overlaps the next icon or label. The labels
therefore have their own grid under the loadout column, and the panel is
budgeted in characters and lines rather than eyeballed.

The layout below is the one in `mod/_savequit_hud.gsc` (functions named, so a
constant can be found without trusting this table). It replaces the earlier
banded table of this document (weapons at y 70/90/110, icons at 114/140, labels
at 138/154), which described a layout the HUD no longer uses; the accepted
anchors were re-measured against device frames in
[panel.md](panel.md) §C.1-§C.2.

| Element | Where | Anchors |
| --- | --- | --- |
| `ACTIONS` / `LOADOUT` | `build`, `show_inventory` | x `choice_x()` -105, y `choice_head_y()` -110, fontscale 1.0; the equipment line is the heading's **second line** |
| inventory (weapon lines) | `show_inventory` on `p.inv` | x `inv_x()` +105, y `inv_y()` -70, fontscale 1.0, at most `inv_max()` 4 rows, each row 2 lines at most (name, then counters) |
| perk icons / labels | `show_inventory` on `p.perks[i]` | x 60 and 150 (90-unit columns), y `perk_y()` 30 + `int(i / 2)` x 26, 20x20 icons, labels fontscale 1.0 |
| choice rows | `configure` | x -105, y -70/-20/+30, fontscale 1.0 |
| footer prompts | `configure` | y 188 and 212, fontscale 1.1 |

The band is 640x480 HUD units (-320..320 across, -240..240 down) and the port
maps it as `px = centre + coordinate x (surface / 640|480)`, measured — not
letterboxed, no safe-area inset (panel.md §C.2.1).

Two numbers are **measurements** and one is still a **declared hypothesis**:

- **cap height ≈ 7.8 units per fontscale unit**, measured at 1.0, 1.1 and 1.8 on
  the phone frames (panel.md §C.1.2). Multi-line text hangs **below** its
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
  `gettextwidth` page that would settle it (P5, panel.md §C.5.5) has not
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

### Entry latch and close reporting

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

### Perk content: one table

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

### Perk icon materials and per-map availability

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

### Evidence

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

### Unverified

- **No in-game frame exists.** Nothing in this task ran in the game, on PC or on
  the phone, so the offline suite is not acceptance. Still open: that a HUD
  element is visible during the held `initial_round_wait_func` (the Android gate
  holds the intro blackscreen there, `resume.md` (part G)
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
  re-read from the two rejected device frames (`panel.md` §C.1.2/§2.1).
  The glyph advance is still a declared bound, so the offline budget and the
  renderer can disagree without the suite noticing; the lowest label is the first
  element to reach the footer if the real advance is larger.
- The fallback grid is capped at eight labels (2 x 4). A save listing more than
  eight perks (only a modded/cheat state could) draws the first eight; no stock
  character owns more than eight.
- The consultation list opened by the in-world entry is read-only: its selection
  closes and reports, and `entry::confirm()` is not bound to it. Save & Quit
  from the entry remains the integration task's open item.

#### Runtime acceptance: not claimed, exact procedure for elo (2026-11-01)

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
       --root <PLUTONIUM>/storage/t6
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

### Next experiments

1. Execute the runtime procedure above (elo) and attach `frame1.png`,
   `frame2.png` and `sq-dvars.txt`. Then repeat choosing NEW GAME WITHOUT SAVING
   and check no key was written.
2. Same run with no save and with a save for another map: no panel must appear.
3. Android, same build (compiled bytecode in `scripts/zm/`): screenshot the panel
   during the intro hold, then one selection with each input the player has
   (touch overlay buttons, controller, keyboard) and record which one produced
   the intent. If none does, the result is a timeout with `intent none` and the
   input surface has to be attacked separately.

## Part B: Phase banner accuracy and an invulnerability indicator


Owner: task t_29322312 (2026-11-10). Research and design only: no code changed,
nothing deployed, no game launched. Baseline: `main` at `14d4e9e`. The code card
that follows takes section 7 as its input.

Request (elo, 2026-11-10): the LOADING / LOADED banner "sometimes appears too
early, too late, not accurate"; add a clean indicator of whether the player is
invulnerable, "a text like loading/loaded with (invincible) below it".

### B.1 Decision

1. **LOADING ends on the gate's completion, not on the first button press.**
   The end condition becomes `isdefined(level.sq_map_start_complete)`, set by
   `mod/_savequit_main.gsc:127` right after `map_start()` returned (`:107`), in
   the frame where stock gives the controls back (`_zm.gsc:3400-3411`). The
   input test `interacted()` and the 16 s deadline stop being end conditions. A
   60 s fail-open bound clears the line **without** saying LOADED.
2. **The invulnerability state cannot be read from the engine** on either build
   (section 4). The indicator displays the state the mod holds
   (`level.sq_gate_protected*`, `level.sq_boundary_protected*`), and it only
   says "(invincible)" while no observable event can have revoked it. When in
   doubt it says nothing. It may under-report. It must never over-report.
3. **One HUD element, reused.** The existing phase element
   (`mod/_savequit_hud.gsc:554`) carries a composed text: the phase line, plus
   a second line `(invincible)` while the claim holds, or `INVINCIBLE` alone
   when no phase is live. Zero new elements: the per-client owned maximum stays
   25 of the 31-slot category (section 6.1).

### B.2 Phase banner: what each line measures today

#### B.2.1 Every call site

| Site | Text / kind | Deadline passed | Ends on | What it really measures |
|---|---|---|---|---|
| `mod/_savequit_provider.gsc:185` (`hold_choice`, after the panel closed at `:174`) | `LOADING...` / `loading` | `gettime() + 16000` | `hud.gsc:579`: deadline **or** first press of attack/aim/use/frag/melee (`hud.gsc:601-609`) | "16 s of game time since the intent was decided, or a button was down". Neither the map callback (`main.gsc:106`) nor the restore (`main.gsc:107`) is consulted. |
| `mod/_savequit_hud.gsc:581` (`status_tick`) | `LOADED` / `loaded` | `now + 2000` | `hud.gsc:584-588` deadline | "The LOADING rule above fired", not "the restore is done". |
| `mod/_savequit_main.gsc:225` (`sq_boundary_prompt_arm`) | `AIM + MELEE TO SAVE` / `prompt` | `level.sq_boundary_until` (15 s, `:197`, `:220`) | deadline, or `sq_boundary_prompt_disarm` `:260-269` | Accurate: the banner and the window share one deadline and one disarm. |
| `mod/_savequit_main.gsc:308` (`sq_on_round_boundary_begin`) | `SAVING...` / `saving` | `gettime() + 600000`, replaced after the write by `gettime() + save_hold_ms()` = 10 s (`:318-319`, `integration.gsc:604`) | deadline; cleared at once on a refused save (`:322`) | Accurate by construction: raised one frame before the synchronous write (`main.gsc:77-80`), re-armed when it returns. |

`hud.gsc:552` and `:568-571` drop any line while the panel is open (`is_open`).
`status()` can therefore not be blocked at `provider.gsc:185`: the panel closes
before its select callback runs (`hud.gsc:289-295`).

#### B.2.2 The defects, with the exact line

**Too early, E1 (main cause): `mod/_savequit_hud.gsc:579`, `interacted(player)`.**
Any of the five buttons ends LOADING, whatever the gate is doing.
- The choice itself is a press of USE or MELEE (`_savequit_input.gsc:42,44`),
  emitted on the rising edge (`_savequit_input.gsc:94-99`). The read OR-s the
  current and the previous button word (`_savequit_entry.gsc:19-21`), so a tap
  stays true for at least two frames.
- `hold_choice` wakes at most one 50 ms wait after the intent changed
  (`provider.gsc:165-172`), raises LOADING (`:185`), and the entry loop ticks
  `status_tick` every 50 ms in parallel (`mod/main.gsc:60-91`, `:85`). The
  confirming press is therefore likely still down on the first tick: LOADING
  turns into LOADED before the map callback (`main.gsc:106`) and the restore
  (`:107`) have even started. Likely, not measured: experiment 1.
- Any later press during the callback or the restore does the same. Freezing
  does not stop it: the buttons stay readable under `freezecontrols(1)`
  (`research/input-and-quit.md:426-427`, PC runtime in `input-and-quit.md` (part B)).
- The offline test `tools/lib/gsc_storage_tests.py:133-140`
  (`test_loading_banner_yields_to_the_first_input_before_its_deadline`)
  encodes this behaviour as intended; it passes on `14d4e9e` (run 2026-11-10,
  5/5 status tests OK).

**Too early, E2 (rare): `mod/_savequit_provider.gsc:185`, deadline counted from
the choice.** If the map callback plus the restore take more than 16 s of game
time, `hud.gsc:574,579` shows LOADED while `map_start()` is still running.
The one measured timeline has 1150 ms from the first panel input to the gate
exit (`research/RECON.md:1635-1638`), so this branch is not the usual one.

**Too late, L1 (main cause): the same 16 s deadline, `provider.gsc:185` with
`hud.gsc:574`.** Without one of the five buttons, LOADING stays 16 s after the
choice, long after the restore ended. Moving or looking does not count: no
axis or direction read exists on either build (`_savequit_input.gsc:16-18`),
and walking is the most natural first action.
- Measured run (`RECON.md:1635-1638`): gate exit 1150 ms after the input, so
  about 14.85 s of LOADING over a game the player already controls.
- Port, Nuketown, 2026-11-10 campaign
  (`<EVIDENCE>/t6-savequit-2026-11-10-campagne/dlc5_games_mp.log:71532-71595`):
  gate entered at 2050, `initial_blackscreen_passed` seen at 7300, the
  adapter's replay (`sq_nk|12|7350|resume`, emitted inside `map_start`,
  `_savequit_nuketown_machines.gsc:683`) at 7350. The choice is between 2050
  and 7350, so the banner deadline is between 18050 and 23350: 10.7 to 16 s of
  LOADING after the replay, without input.

**Missing, G1: no LOADING when the intent was decided before the gate.**
`hold_choice` returns 0 at `provider.gsc:158` when `rt.intent != "none"`, so
a launch that arrives with an intent restores with no banner at all.

**Stale, G2: `mod/main.gsc:50-56`.** `end_game` clears the prompt banner (only
kind `prompt`, `main.gsc:266-268`) and the notice, but not a LOADING, LOADED or
SAVING line. The entry loop dies on `end_game` (`main.gsc:62`), so such a line
can no longer expire. Minor for the phases, blocking for the indicator.

Cosmetic: the comment at `hud.gsc:76` says "30 units above the centre" for
`status_y() = -70`.

#### B.2.3 The freeze

The comment at `hud.gsc:546-548` says game time does not advance while the
engine is frozen. `RECON.md:1633-1634` states the same for the latency run; the
mechanism (no server frame, no `level.time` step, no script resume:
`input-and-quit.md:457-458`) is structural, not measured. Consequences:

- During a stall nothing in GSC runs, so no rule can end or update a line
  there. The last drawn frame stays (`hud.gsc:540-544`). That is the only
  reason the banner "survives" the freeze; it is not a measurement of it.
- A deadline-based LOADING cannot measure a stall either: it only shifts. Under
  the new rule (section 1) LOADING no longer depends on a deadline, except the
  fail-open bound.
- Open: whether the server catches up `level.time` after a long stall (section
  9). If it does, a deadline expires right after the stall. The new design only
  keeps deadlines where the clock also drives the thing being shown (LOADED's
  2 s, the 20 s and 10 s protection windows), so the line and the release stay
  consistent either way.

### B.3 What can say "the player has the game back"

Every name below was looked up in both builtin tables. Line numbers:
`G` = `research/evidence/guest-server-builtins.tsv` (Android aarch64 guest),
`P` = `research/evidence/pc-builtins.tsv` (PC i386), with the JSON line in
`guest-builtins.json` / `pc-builtins.json`.

| Candidate | Registration | Pure GSC? | What it proves | Verdict |
|---|---|---|---|---|
| `level.sq_map_start_complete` | mod field, `main.gsc:127` (`:141` on a refused gate) | yes | `map_start()` returned (`:107`), so the restore, including any adapter yield, is over; in the same thread and frame, stock unfreezes the controls (`_zm.gsc:3400-3411`). Already read by `_savequit_latency.gsc:106` and `_savequit_nuketown_schedule.gsc:146,153`. | **Adopted** as the LOADED trigger. |
| `level.flag["initial_blackscreen_passed"]` | stock flag, set at `_zm.gsc:276` after the intro fade and the unfreeze at `:265` | yes (field read, as `_savequit_nuketown_schedule.gsc:224`) | Intro over. Observed on the port at 7300 ms (campaign log `:68187`, `:71090`). Not a restore signal. | Not needed: on TranZit the callback waits for it before the restore (`resume.md:1640`). Kept as a diagnostic. |
| `arecontrolsfrozen` | `G:932` `PlayerCmd_AreControlsFrozen 0x862cd0`, json 17799; `P:932` `0x8270f0`, json 13128 | yes, if its return means what its name says | Would read the engine's frozen bit set by `freezecontrols` (`G:930`, `P:930`). No stock script uses it in the extracted trees (grep, 0 hits); handler body not inspected. | Candidate for experiment 3, not adopted. |
| `isswitchingweapons` | `G:825` `0x87302c`, json 9175/16301; `P:825`, json 11630 | yes | Unknown coverage of the weapon raise (`resume.md:1644`). | Rejected. |
| `aretexturesloaded` | `G:81` routed to `Scr_isPC() 0x4d3410`, json 1111; `P:81`, json 1214 | yes | Shared handler, return semantics unknown (`resume.md:1638`). | Rejected. |
| First gameplay input (`interacted`) | `usebuttonpressed` and co. (`_savequit_input.gsc:4-14`) | yes | Only that a finger is down, also while frozen. | **Removed** as an end condition (defect E1). |
| Client presentation done (second weapon raise, streaming) | none found | no | Would need a client-load handshake; none is registered (`resume.md:1576-1581`, `:146-148`). | Out of reach in GSC. LOADED means "the restore is done and the server gave control back", not "the client finished streaming". |

### B.4 Can the invulnerability be read?

No, on either build.

- **No getter.** Searching `invulner|godmode|demigod|takedamage` in both JSON
  tables finds only the two setters: `enableinvulnerability` (`G:1050`
  `PlayerCmd_EnableInvulnerability 0x86c28c`, json 19451; `P:1050` `0x828b00`,
  json 14780) and `disableinvulnerability` (`G:1051` `0x86b410`, json 19465;
  `P:1051` `0x828b70`, json 14794).
- **`isgodmode` is a release stub.** It is registered (`G:429`, json 5983;
  `P:429`, json 6086), but its handler is shared with `is_ps3`, `is_xenon`,
  `is_wiiu`, `ispregameenabled` and `shouldmonitorai` on both builds (`G:429-439`
  handler `0xa15b3c`, named `PlayerCmd_buttonPressedDEVONLY`; `P:429-439`
  handler `0x857ff0`). A handler shared with `is_xenon` on PC cannot return a
  per-player invulnerability state. Its stock callers test the dev god cheat
  (`zm_transit_bus.gsc:1527`, `zm_moon_teleporter.gsc:27`).
- **No entity or client field.** `guest-entity-fields.json` has `health` (line
  4) and `maxhealth` (18); `guest-client-fields.json` has `maxhealth` (49).
  Nothing about invulnerability or `takedamage`.
- **Stock HUD consumes nothing.** The stock flag `player_is_invulnerable`
  (`_zm_playerhealth.gsc:112-116`, `:248-286`) is the regeneration shield
  timer set by `playerinvul()`; no `enableinvulnerability` call touches it.
  Using it would show a different concept.

Consequence: the indicator shows the mod's own bookkeeping, and the design must
make that bookkeeping impossible to over-claim.

### B.5 Every path that sets or ends the protection

#### B.5.1 Mod paths (complete: `grep -n invulnerab mod/` finds only these)

| # | Path | Engine call | Mod state | Indicator must |
|---|---|---|---|---|
| S1 | Gate entry with a player, `main.gsc:84-96` | `enableinvulnerability` `:94` | `sq_gate_protected = 1` `:95`, no `until` | claim (hidden anyway while the panel is open, `hud.gsc:568`) |
| S2 | Resume decided, `main.gsc:113-116` | none | `sq_gate_protected_until = now + 20000` | claim until `until` |
| S3 | Boundary save, `main.gsc:299-304`, only when neither flag is set | `enableinvulnerability` `:301` | `sq_boundary_protected = 1`; `until = now + 10000` after the write `:317` | claim until `until` |
| R1 | Gate ends with any other intent (`new_replace`, `new_nosave`, `none`), `main.gsc:117-122` | `disableinvulnerability` `:120` | `sq_gate_protected` undefined | stop, same frame |
| R2 | Gate window over, `main.gsc:160-167` | `disableinvulnerability` `:164` | both gate fields undefined | stop, same tick |
| R3 | Boundary window over, `main.gsc:172-180` | `disableinvulnerability` `:176` | both boundary fields undefined | stop, same tick |

Every engine call is paired with its field write in the same function, and no
field is cleared without the call. The refused session never reaches S1/S3:
init refusal arms nothing (`main.gsc:32-38`), gate refusal returns before `:94`
(`:81-82`), boundary begin returns at `:296`. No player at the gate means no S1
(`:85`).

#### B.5.2 Paths the mod does not see

| Path | Reachable in solo classic? | Effect on truth | Rule |
|---|---|---|---|
| Out of playable area, `_zm.gsc:1521`: `disableinvulnerability`, then `dodamage(health + 1000)` | yes | engine no longer invulnerable while the mod flag is set | the down/death that follows in the same frame is observable: latch `void` |
| Who's Who, `_zm_chugabud.gsc:384` enable, `:433` (`chugabud_fake_revive`) disable | Die Rise, Buried | `:433` strips the mod's protection | entered from `chugabud_laststand` (`:35-44`), i.e. a down: latch `void` |
| Map fake deaths (`zm_nuked.gsc:352`, `zm_highrise.gsc:699`, `zm_buried.gsc:975`, `zm_prison.gsc:626`, `zm_transit.gsc:2098`), `player_fake_death` `_zm.gsc:4770` | yes | stock enables, then the game ends | `end_game` clears the line (G2 fix) |
| Turned (`_zm_turned.gsc:149,224`), Meat (`zmeat.gsc:210`), host migration (`_hostmigration.gsc:66,208`) | no (refused or not solo, SPEC §6) | n/a | none |
| Death | solo death is `end_game` (`main.gsc:13-15`) | game over | clear on `end_game` |
| Map change / restart | level struct and HUD die with the level (`HudElem_DestroyAll` from `G_ShutdownGame`, `panel.md:867-871`) | fresh level, flags undefined | none |
| Entry loop dead (`resume.md:949-951`) | only on a script error | R2/R3 never run: the player stays invulnerable; the indicator stops updating and keeps showing the claim | the frozen claim is true: release and indicator share the loop |

`resume.md:949-951` still describes the code correctly: R2 and R3
have a single caller, `mod/main.gsc:66`, inside `sq_watch_entry`. Its line
references (`:101-106`, `:128-139`) are stale; the current ones are
`main.gsc:113-123` and `:156-182`. That file belongs to another task and is not
edited here.

Side effect noted for `notes/BACKLOG.md`, not part of this design: R2/R3 call
`disableinvulnerability` blindly, so a mod window ending inside a stock
invulnerable sequence (Who's Who revive, a fake death) removes the stock
protection too.

#### B.5.3 Failure direction

The indicator says `(invincible)` only when all of these hold, else it says
nothing:

1. a mod window is open: `sq_gate_protected` or `sq_boundary_protected` is
   defined, and its `until` is undefined or `now < until`;
2. the window has not been voided: no tick since S1/S3 saw the player dead or
   in last stand (`player.laststand`, the stock flag already read by
   `main.gsc:275-279`). The latch is never cleared inside a window: after a
   solo Quick Revive self-revive, the stock path that caused the down may have
   removed the invulnerability, so the claim does not come back;
3. the player is alive and not in last stand now;
4. the panel is closed (the panel owns the screen; hiding is the safe side);
5. `end_game` has not fired.

Rejected alternative: re-calling `enableinvulnerability` every tick to make
the claim true by force. That changes gameplay (it would fight the stock kill
in 5.2) for a HUD feature.

### B.6 Indicator design

#### B.6.1 Budget

Owned elements per client today: the panel pool, built once at the first open
and kept with alpha 0 afterwards (`hud.gsc:111`, `:466-481`), is
`pool_limit() = 15 + perk_slots() = 23` (`hud.gsc:330`, `:331-345`); the notice
1 (`hud.gsc:516`); the phase line 1 (`hud.gsc:554`). Maximum 25 of the 31 per
category per client (`panel.md:834-845`; stock occupancy
unknown, `:188`). The copy filter reports owner, client state, category and
mask tests, no alpha test (`panel.md:2001-2008`), so the hidden
pool probably counts (inference).

- Reuse (chosen): +0, stays at 25.
- A separate `(invincible)` element: +1, 26, leaving 5 for stock and the map.
  It would allow a smaller font, but costs budget for nothing measurable.

#### B.6.2 Text and colour (closed set, 9 strings)

| Phase | Claim | Text | Colour |
|---|---|---|---|
| `loading` | 0 / 1 | `LOADING...` / `LOADING...\n(invincible)` | amber `(1, 0.82, 0.35)` |
| `loaded` | 0 / 1 | `LOADED` / `LOADED\n(invincible)` | green `(0.35, 1, 0.45)` |
| `saving` | 0 / 1 | `SAVING...` / `SAVING...\n(invincible)` | amber |
| `prompt` | 0 / 1 | `AIM + MELEE TO SAVE` / same + `\n(invincible)` | amber |
| none | 1 | `INVINCIBLE` | light blue `(0.55, 0.85, 1)` (proposed) |
| none | 0 | element destroyed | |

- Multi-line text is already used in shipped HUD (`provider.gsc:229-230`).
  The first line sits on the anchor and the block extends downward
  (`panel.md:1210-1219`), so LOADING/LOADED do not move when the
  second line appears. At fontscale 1.5 the second line lands near y = -47
  (15 units per line at scale 1, a declared input, `hud.md:109`); the
  stock match-start banner title is at -40 (`hud.gsc:69-72`). Whether both are
  ever on screen together is checked in experiment 2.
- No countdown: every distinct `settext` string may take an engine string slot
  (`HECmd_SetText` `G:782 0x7adac4`, body not inspected). The set above is
  constant.
- No `PrintLine` / `println` / `iprintln` (SPEC §1.1, `mod/main.gsc:8`).

#### B.6.3 State machine (pure, offline-testable)

Phase step, evaluated each tick (`now`, `complete = isdefined(level.sq_map_start_complete)`):

```
loading:  complete                    -> loaded, until = now + 2000
          now - started >= 60000      -> none   (fail-open, never says LOADED)
          else                        -> loading
other:    defined(until) && now >= until -> none
          else                        -> unchanged
```

Claim: section 5.3, computed from `level.sq_gate_protected(_until)`,
`level.sq_boundary_protected(_until)`, `level.sq_guard_void`, `isalive`,
`player.laststand`, `is_open`.

Raising LOADING: keep `provider.gsc:185` (every intent decided at the panel,
since the line now ends at the real gate exit); add one raise in
`sq_map_start_hold` after `hold_choice()` when it returned 0 and
`rt.intent == "resume"` (fixes G1). `started = gettime()` at the raise.

#### B.6.4 No flicker, no stuck line

- One element for the whole sequence: created when the composed text is not
  empty, destroyed only when it becomes empty. LOADED -> INVINCIBLE is a text
  change, not a destroy/create.
- `settext` only when the text changes (as `confirmation_tick`, `hud.gsc:520-526`).
- Tick order: `sq_gate_release_tick` is the first call of the loop
  (`main.gsc:66`) and the HUD tick comes later with the same `now`
  (`main.gsc:71`, `:85`). The tick that calls `disableinvulnerability` is the
  tick that drops `(invincible)`. The order must stay that way.
- Freeze: nothing runs, the last frame stays. Damage is not processed by a
  frozen server either, so a frozen `(invincible)` is not a false promise.
- `end_game`: `sq_watch_end_game` clears the line (G2).

### B.7 Input for the code card

Files and ordered steps, each with its check:

1. `mod/_savequit_status.gsc` (new, pure, no engine call): `phase_step`,
   `guard_claim`, `compose`, constants `loading_bound_ms() = 60000`,
   `loaded_hold_ms() = 2000`. Check: offline tests of section 8.1 pass.
2. `mod/_savequit_main.gsc`: set `level.sq_guard_void = undefined` at `:95` and
   `:302`; latch it at the top of `sq_gate_release_tick` when a window is open
   and the first player is dead or `laststand`. Raise LOADING for a pre-decided
   resume after `hold_choice()` (G1). Check: `session_guard_tests.py` and the
   boundary tests (`gsc_storage_tests.py:1417+`) still pass; new latch test.
3. `mod/_savequit_hud.gsc`: `status_tick` uses `phase_step` + `guard_claim` +
   `compose`; remove `interacted()` (`:601-609`) and its use at `:579`; record
   `level.sq_status_started` in `status()`. Check: `hud_lint.py` updated,
   14 tests plus new ones pass.
4. `mod/main.gsc:50-56`: `status_clear` on `end_game`. Check: lint asserts the
   call is present.
5. `tools/lib/gsc_storage_tests.py`: replace `:133-140` (it encodes E1) with
   the tests of 8.1; adapt `:119-131` (LOADED now follows completion).
6. `tools/lib/gsc_offline.js` `op === 'status'` (`:1217-1235`): add
   `complete`, `gate`, `boundary`, `alive`, `laststand` event fields and a
   `use`/`melee` press, return `text`.
7. `notes/BACKLOG.md`: the blind-disable side effect of 5.2.
8. Build (`tools/build_mod.sh`), then the in-game check of 8.2.

### B.8 Verification plan

#### B.8.1 Offline (no engine)

Through the existing `op: 'status'` harness (`gsc_offline.js:1217`) and the
gate harness (`gsc_offline.js:1480-1495` already returns `invulnerable`):

1. A press of USE, MELEE or attack during LOADING keeps `LOADING...` (E1 gone).
2. LOADING without completion stays LOADING past 16 s and clears at 60 s with
   no `LOADED` step (E2/L1 gone, fail-open).
3. Completion at tick t gives `LOADED` at t and none at t + 2000, whatever the
   presses.
4. Resume path: `invulnerable` and `(invincible)` are equal on every tick from
   gate entry to release; at the release tick both drop together.
5. NEW GAME path: no `(invincible)` after the gate tick (R1).
6. `laststand = 1` for one tick inside the window: `(invincible)` disappears and
   does not return when `laststand` goes back to 0, while `invulnerable` (mock)
   may still be 1 (under-report allowed, over-report never).
7. Boundary save: `SAVING...\n(invincible)`, then `INVINCIBLE` alone, then
   nothing at write + 10 s.
8. Panel open: nothing drawn; closed again: the claim comes back if still valid.
9. `end_game`: element destroyed.
10. Text set: every produced text belongs to the 9 strings of 6.2; `settext`
    is called once per text change.

Invariant asserted over every generated step: `claim == 1` implies
`invulnerable == 1` in the mock.

#### B.8.2 In game (Android, after the code card)

Gesture for elo, Nuketown solo, a save at round >= 2:

1. Launch, choose RESUME by **holding** USE for about one second.
   Expected: `LOADING...\n(invincible)` until the moment the player can move,
   then `LOADED\n(invincible)` for 2 s, then `INVINCIBLE` alone, gone about
   20 s later. Holding the button must not turn LOADING into LOADED earlier.
2. Same launch, choose with a tap, then only walk (no button).
   Expected: LOADED appears when movement is possible, not 16 s after the tap.
3. Finish the round, AIM + MELEE to save.
   Expected: `SAVING...\n(invincible)`, then `INVINCIBLE`, gone 10 s after the
   freeze ends.
4. A NEW GAME launch: never `(invincible)` after the panel closes.

Capture: screen recording, plus `mods/DLC5/games_mp.log` and
`players/config_zm.cfg` pulled read-only.

### B.9 Evidence

- Mod source at `14d4e9e`: `mod/_savequit_hud.gsc:39-42,76-82,111,330-345,466-481,500-609`;
  `mod/_savequit_main.gsc:77-130,156-182,211-324`; `mod/main.gsc:8,27-91`;
  `mod/_savequit_provider.gsc:153-187,272-290`; `mod/_savequit_input.gsc:16-18,40-44,94-99`;
  `mod/_savequit_entry.gsc:19-21`; `mod/_savequit_integration.gsc:167-193,604`;
  `mod/_savequit_nuketown_schedule.gsc:146-153,224`; `mod/_savequit_nuketown_machines.gsc:683`.
- PC stock source (`artifacts/pc-round-source-recovered/source/patch_zm/`,
  `_zm.gsc` SHA-256 `eecd7660…e4f0ce`): `_zm.gsc:220-276` (intro, unfreeze at
  265, flag at 276), `:298` (freeze), `:343`, `:1521`, `:3399-3411`, `:4770`;
  `_zm_chugabud.gsc:35-44,384,433`; `_zm_playerhealth.gsc:112-116,248-286`;
  `gametypes_zm/_hostmigration.gsc:66,208`.
- Map sources: `artifacts/map-compatibility/source/*/maps/mp/zm_*.gsc` fake
  deaths cited in 5.2; `artifacts/deployed-replay-transit/source/zm_transit_patch/maps/mp/zm_transit_bus.gsc:1527`.
- Builtin tables: `research/evidence/guest-server-builtins.tsv` rows 81, 429-439,
  782, 825, 930, 932, 1050, 1051; `research/evidence/pc-builtins.tsv` same
  rows; `guest-builtins.json` lines 1111, 5983, 9175, 16301, 17771, 17799,
  19451, 19465; `pc-builtins.json` lines 1214, 6086, 11630, 13100, 13128,
  14780, 14794; `guest-entity-fields.json:4,18`; `guest-client-fields.json:49`.
- Runtime: `research/RECON.md:1632-1640` (latency run `20261105T104321Z`);
  `<EVIDENCE>/t6-savequit-2026-11-10-campagne/dlc5_games_mp.log`
  lines 68132, 68187, 68733, 71035, 71090, 71194, 71532, 71587, 71595.
- Offline baseline, 2026-11-10 on `14d4e9e`: `cd tools/lib && python3 -m unittest`
  on the five `GSCStorageTests` status tests: 5 OK; `python3 -m unittest hud_lint`: 14 OK.

### B.10 Unverified

- That the confirming tap is still read on the first `status_tick` after
  `provider.gsc:185` (E1 by the choice press itself). The mechanism is proven
  in code, the timing is not. Experiment 1.
- Whether the server catches up `level.time` after a long engine stall
  (section 2.3). Experiment 3.
- The return semantics of `arecontrolsfrozen` and `isgodmode` (handlers not
  inspected; the `isgodmode` rejection rests on its shared handler only).
- That `enableinvulnerability` makes a down impossible, which is what makes a
  down inside a window a sign of revocation. If false, the latch only hides
  the indicator more often (safe side).
- Whether the hidden panel pool counts toward the 31-slot copy (6.1).
- Overlap of the second line (y about -47) with any stock banner (6.2).
- Whether a script error kills `sq_watch_entry` on this port (5.2, last row).

### B.11 Next three experiments

1. **Confirm the diagnosis on the current build (no code change).** Phone, the
   installed build, Nuketown solo with a save. Run A: choose RESUME by holding
   USE about 1 s. Run B: choose with a short tap, then only move the stick for
   20 s. Record the screen (`adb -s 192.168.1.134:40805 shell screenrecord
   /sdcard/sq_banner.mp4`, pulled afterwards). Expected on `14d4e9e`: in A,
   LOADED within about 0.1 s of the choice, before the Quick Revive
   recall/arrival (`sq_nk|...|resume` and `arrive` lines in
   `mods/DLC5/games_mp.log`); in B, LOADING about 16 s after the tap, while the
   player already walks. Either result contradicting this changes section 2.2.
2. **Code card verification.** After steps 1-8 of section 7: the 10 offline
   tests of 8.1 (`cd tools/lib && python3 -m unittest gsc_storage_tests hud_lint
   -v`), then the four gestures of 8.2 with a screen recording. Expected:
   LOADED on the first tick after the gate exit, `(invincible)` gone exactly
   when the window ends (20 s / 10 s of game time), never shown after a NEW
   GAME, no overlap of the second line with a stock banner on the recording.
3. **Clock and frozen-bit probe (diagnostic only).** A probe file under
   `tools/probe/hud-status/` (opt-in dvar, `logprint` to
   `mods/DLC5/games_mp.log`, no developer print) logging per entry tick
   `gettime()`, `player arecontrolsfrozen()`, `isdefined(level.sq_map_start_complete)`
   and `level.flag["initial_blackscreen_passed"]` from gate entry to 30 s
   after, and `gettime()` on both sides of a boundary save. Expected:
   `arecontrolsfrozen` 1 before the intro end and 0 after the gate exit; across
   the save freeze, a `gettime()` step of about one tick (no catch-up) or of the
   freeze length (catch-up). Decides whether `arecontrolsfrozen` can join the
   LOADED trigger and whether the 2 s / 20 s / 10 s windows lose time after a
   freeze.

### B.12 Closed questions for elo

1. When LOADED has faded and the window is still open: `INVINCIBLE` alone
   (default) or `(invincible)` alone?
2. Show `(invincible)` during the save window too (default yes), or only after
   a resume?
3. Colour of the `INVINCIBLE`-only line: light blue (default), or the same
   green as LOADED?

## Part C: When the INVINCIBLE mention is true, map by map


Owner: researcher, task t_f917cc28 (2026-11-10). Input for the HUD lane
(t_353e1f64, branch wt/t_32e7cd5b). Read-only audit: no mod code, no deploy, no
game launch. The phone was only read (`adb shell ls/sha256sum`, `adb pull`).

This document does not repeat the indicator design
([hud.md](hud.md#part-b-phase-banner-accuracy-and-an-invulnerability-indicator) on wt/t_29322312, §4 "no
getter, isgodmode is a stub", §5 mod windows S1/S3, void latch) nor the review
findings (t_d3bf97ca comment, F1; t_90456440 comment 61 for the kill-brush
monitor `_zm.gsc:1493`). It answers one question: which stock script paths
remove the player's invulnerability **without** a death or a last stand that
the existing void latch (`_savequit_main.gsc:167-171` on wt/t_32e7cd5b: `!isalive
|| player.laststand`) would see.

### Executive summary

1. Today the mention is true on **8 maps**: TranZit (`zm_transit`), Nuketown
   (`zm_nuked`), and six DLC5 maps (Nacht, Verrückt, Shi No Numa, Der Riese,
   Kino, Five); Die Rise is **not** in that list (see 3).
2. It is false on **Buried, Mob of the Dead, Origins, Moon, Shangri-La,
   Ascension**: each has a reachable stock `disableinvulnerability` with no
   down, and each one except Moon exposes a script field or flag that brackets
   the path, so a per-map latch can bring the mention back later.
3. Until the INCERTAIN maps are settled (Die Rise and any map where Who's Who
   can be owned, custom maps, `zm_coast`, non-`zclassic` modes), the code must
   stay silent there: allowlist the 8 maps, silence everywhere else, and add
   the per-map latches of §3 only with a test each.

### C.1 Method and coverage

Sources, all PC x86 T6 bytecode decompiled with gsc-tool 1.6.2.364:

| Label | Path (ignored `artifacts/`) | Content |
|---|---|---|
| B | `.worktrees/t_f917cc28/artifacts/invuln-audit/source/<zone>/` | **New this run**: `zm_transit`, `zm_transit_patch`, `zm_nuked`, `zm_highrise`, `zm_buried` (0 scripts), `zm_prison`, `zm_tomb`, `zm_transit_dr`, `patch_zm`, `common_zm`. 467 scripts, 0 errors (`tools/gsc_sources.py`, `manifest.json` beside it). |
| P | `artifacts/map-compatibility/source/<zone>_patch/` | Buried, Die Rise, Nuketown, Mob, Origins, Diner patch zones (stock-maps.md (part B)). |
| C | `artifacts/pc-round-source-recovered/source/patch_zm/` | Core `_zm*.gsc` (gsc-sources.md (part A)). |
| D | `artifacts/dlc5/extraction-probe/maps/zm_<map>-verified/source/` + `nacht-final/` + `reextraction/source/` | DLC5 map FFs (dlc5.md (part B), dlc5.md (part C)). |
| O | `.worktrees/t_f917cc28/artifacts/invuln-audit/device-dlc5/`, `device-usermaps/` | **Pulled this run** from the phone: `mods/DLC5/{scripts,maps}` (plain-text overlays, 2 compiled) and `usermaps/{zm_asylum,zm_moon}/scripts`. |

Identity with the Android build:

- All 15 BO2 zombies fastfiles that carry scripts (`patch_zm`, `common_zm`, the
  7 map FFs, the 6 patch FFs) hash **identically** on PC and on the phone
  (`research/evidence/invulnerability-paths/pc-zone-all.sha256` and
  `device-zone-all.sha256`, same 15 digests). The script bytes are the ones the
  port runs.
- DLC5 map FFs were already proved identical (dlc5.md §C.1).
  `mods/DLC5/mod.ff` (sha256 `1fc40a2e…2c80`, same on device and pulled copy)
  lists **no script asset** (OAT `--list`: xanim, image, material, …, two
  `vision` rawfiles). The loose overlays O are what the port adds on top.

Search: `disableinvulnerability|enableinvulnerability` over B, P, C, D, O and
the decompiled DLC5 `mods.iwd` overlays (plain text, 143 files, 0 hits); plus
`invulnerab|godmode|magic_bullet_shield` for side channels. The builtin tables
have no other setter or getter (hud.md §B.4), so a stock
`disableinvulnerability` call is the only script way to end the protection.

Scope of the mod window (wt/t_32e7cd5b, `_savequit_main.gsc`): S1 opens at the
round gate (`:94`, inside `initial_round_wait_func`) and lasts until gate exit
+20 s on a resume (`:119`); S3 opens at the boundary save (`:314`) and lasts
until write +10 s (`:331`). The player is free to move during both, except
inside the gate.

### C.2 Table per map

Verdict = can the mod's window be removed by stock code with no death/last
stand, in solo `zclassic`? "Same-frame down" = the disable is followed by
`dodamage(health+1000)` in the same frame: the latch sees it (accepted by the
design, §5.2).

| Map | Stock paths that disable (file:line) | Breaks without down? | Observable the mod can read | Verdict |
|---|---|---|---|---|
| TranZit `zm_transit` | C `_zm.gsc:1521` (kill brush, same-frame down). B `zm_transit.gsc:2098` is fake death, enable only. `zmeat.gsc:210`, `_zm_turned.gsc:149/224` belong to Grief/Turned only. | No | void latch (existing) | **MENTION VRAIE** |
| Nuketown `zm_nuked` | C `_zm.gsc:1521`. P `zm_nuked.gsc:352` fake death, enable only. Base FF B: 0 hits. | No | void latch | **MENTION VRAIE** |
| Die Rise `zm_highrise` | C `_zm_chugabud.gsc:433` (Who's Who, see E1). C `_zm.gsc:1521`. P `zm_highrise.gsc:699` fake death. | **Yes, if Who's Who triggers in the window**: no `laststand` is set | `hasperk("specialty_finalstand")` (gate of the path, E1); no field that brackets the 4 s sequence was proved | **INCERTAIN** |
| Buried `zm_buried` | P `_zm_weap_time_bomb.gsc:1314` → `:1342` (E2). Fake death `zm_buried.gsc:975`. Turned/Meat: `zcleansed.gsc:1079`, `zmeat.gsc:210`. | Yes | `level.flag["time_bomb_restore_active"]` set at `:697`, ≥ 4 s before the disable | **MENTION FAUSSE** |
| Mob `zm_prison` | P `_zm_afterlife.gsc:548` and `:584` (afterlife, E3), `zm_alcatraz_sq.gsc:1277` (plane, E4), `:1941` (electric chair → afterlife). | Yes | `player.afterlife`, `player.afterlife_revived`, `player.on_a_plane` | **MENTION FAUSSE** |
| Origins `zm_tomb` | P `zm_tomb_giant_robot.gsc:1234` (head eject, E5). `zm_tomb_tank.gsc:667` same-frame down. `_zm_ai_quadrotor.gsc:1105` dead code (no caller). | Yes | `player.giant_robot_transition`, `player.in_giant_robot_head` | **MENTION FAUSSE** |
| Moon `zm_moon` | D `zm_moon_teleporter.gsc:319` via `:60` (pad abort), `:88` (teleport), `zm_moon_wasteland.gsc:57` (game start, E6). | Yes | no field; `istouching` on `getent("generator_teleporter"/"nml_teleporter","targetname")` | **MENTION FAUSSE** |
| Shangri-La `zm_temple` | D `zm_temple_minecart.gsc:772` (2 s after crash, E7), `zm_temple_pack_a_punch.gsc:818` (PaP flush). | Yes | `player.minecart_splash_time` (`:734`), `player.flushed` (`:769`/`:817`) | **MENTION FAUSSE** |
| Ascension `zm_cosmodrome` | D `zm_cosmodrome_lander.gsc:810` (`unlock_players`, intro and every ride, E8). | Yes | `player.lander` (set to 1 in `lock_players` and `lock_players_intro` `:773-801`, back to 0 after the disable in `unlock_players` `:803-814`) | **MENTION FAUSSE** |
| Five `zm_pentagon` | D `zm_pentagon_elevators.gsc:1010` inside `unlock_players`, which has **no caller** in the map sources or assembly. | No (dead code) | void latch | **MENTION VRAIE** |
| Nacht, Verrückt, Shi No Numa, Der Riese, Kino | none in D, O, iwd (Verrückt main: assembly complete, decompile 48/70, 0 hits in the assembly). Sumpf zipline `magic_bullet_shield` on players only sets `attackeraccuracy` (C `_zm_utility.gsc:2733-2760`). | No | void latch | **MENTION VRAIE** |
| Call of the Dead `zm_coast` | Not shipped: absent from `usermaps/` on the phone (9 maps) and from the PC zone. Only a name in the roundfix guard. | n/a | n/a | **INCERTAIN** (no map to audit) |
| Custom / generic maps (e.g. `zm_ccube_u_waw`) | Unaudited by definition. | unknown | none | **INCERTAIN** |
| Non-`zclassic` modes (Grief `zgrief`, Turned `zcleansed`) | `zmeat.gsc:210`, `zcleansed.gsc:1079`, `_zm_turned.gsc:149/224`; device overlays O carry the same calls (`_zm_turned.gsc:169/247`, `zcleansed.gsc:1086`, `zmeat.gsc:211`). The session guard admits any gametype starting with `z` (`_savequit_session.gsc:71`). | Yes | `getdvar("g_gametype")` | **MENTION FAUSSE** |

### C.3 Display rule, one line per map

| Map | Rule |
|---|---|
| `zm_transit`, `zm_nuked` | Display (existing void latch). |
| `zm_pentagon`, `zm_prototype`, `zm_asylum`, `zm_sumpf`, `zm_factory`, `zm_theater` | Display (existing void latch). |
| `zm_highrise` | Silent. Later: display only while `hasperk("specialty_finalstand")` is 0 on every tick of the window (needs a builtin proof, `hasperk` is not on the mod's call surface today). |
| `zm_buried` | Silent. Later: void the window when `level.flag["time_bomb_restore_active"]` is seen set on any tick, **or** was last seen less than 3 s before the window opened (the disable lands 2 s after the flag clears, E2). |
| `zm_prison` | Silent. Later: void when `player.afterlife` or `player.afterlife_revived` or `player.on_a_plane` is true on any tick, including the first. |
| `zm_tomb` | Silent. Later: void when `player.giant_robot_transition` is 1 or `player.in_giant_robot_head` is defined on any tick. |
| `zm_temple` | Silent. Later: void when `player.flushed` is 1 on any tick, or `player.minecart_splash_time >= window_open - 100`. |
| `zm_cosmodrome` | Silent. Later: void when `player.lander` is 1 on any tick (covers the intro race of E8). |
| `zm_moon` | Silent (S1 is also exposed to the start-of-game disable, E6, ordering unproved). |
| `zm_coast`, custom maps, any unknown `mapname` | Silent. |
| `g_gametype` other than `zclassic` / `zstandard` | Silent. |

All "Later" rules read script fields or `level.flag`, which are plain GSC
reads; none needs `isgodmode` or a new getter. Each must ship with a test that
reproduces the path (`stock_disable` without down, as in the review's sim
scenario) and a mutation that removes the latch.

### C.4 Evidence

All line numbers refer to the sources of §1.

**E1. Who's Who does not go through last stand.** C `_zm.gsc:4229-4235`:

```
if ( self.lives > 0 && self hasperk( "specialty_finalstand" ) )
{   self.lives--;
    if ( isdefined( level.chugabud_laststand_func ) )
    {   self thread [[ level.chugabud_laststand_func ]]();
        return 0; } }
```

`chugabud_laststand` (C `_zm_chugabud.gsc:35-44`) calls `chugabud_fake_death`
(`enableinvulnerability` `:384`), then `chugabud_fake_revive` ends with `wait 1;
self disableinvulnerability();` (`:432-433`). `self.laststand = 1` is only
written in `playerlaststand` (C `_zm_laststand.gsc:172`), which this branch
returns before. So the latch premise "Who's Who downs the player"
(hud.md §B.5.2) does not hold. Reaching it inside the window
needs lethal damage while the mod's invulnerability is on (Unverified U1).

**E2. Buried time bomb.** P `_zm_weap_time_bomb.gsc:696-697`
`n_time_start = gettime(); flag_set( "time_bomb_restore_active" );`, overlay
enables all players (`:1283`), `_time_bomb_hide_overlay` waits until 4 s after
the start (`:1295-1302`) and threads `_disable_invulnerability` (`:1314`):

```
wait 2;
if ( !self maps\mp\zombies\_zm_laststand::player_is_in_laststand() )
{ ... self disableinvulnerability(); }
```

The flag is cleared at `:730`, right after the hide, so the disable lands about
2 s after the clear. `timebomb_change_to_round` (`:1190-1219`) notifies
`end_of_round`, which is the mod's prompt seam (`main.gsc:45`). Callers:
`:242`, `:666`, `zm_buried_sq_tpo.gsc:276`; `zm_buried_classic.gsc:989` passes
`b_show_fx = 0` and skips both overlay calls.

**E3. Mob afterlife.** Every player starts the game in afterlife
(P `zm_alcatraz_classic.gsc:85-108`, `fake_kill_player` → `afterlife_laststand`).
A lethal hit with a life left goes to afterlife, not last stand
(`_zm_afterlife.gsc:350-354`), and the kill points send a standing player there
on use (`:1697-1703`). Inside `afterlife_laststand`:

```
self disableinvulnerability();                     // :548
self.e_afterlife_corpse waittill( "player_revived", e_reviver );
self enableinvulnerability(); self.afterlife_revived = 1;   // :552-553
```

then `afterlife_revive_invincible`: `wait 2; self disableinvulnerability(); ...
self.afterlife_revived = undefined;` (`:582-586`). `self.afterlife = 1` is set
before every entry (`:353`, `:1700`, `zm_alcatraz_classic.gsc:106`,
`zm_alcatraz_sq.gsc:1942`) and cleared in `afterlife_leave` (`:479`), after
`afterlife_revived = 1`: the two fields bracket the whole sequence.
Start-of-game timing: `afterlife_start_zombie_logic` is `round_prestart_func`
(`:67`), runs inside `round_start` before `round_think` (C `_zm.gsc:3225`,
`:3265`) and returns ≥ 2.5 s after every player left afterlife
(`:136-150`), while the `:584` disable lands 2 s after the revive. The S1
enable therefore comes after it, by a 0.5 s margin (Unverified U3).

**E4. Mob plane.** P `zm_alcatraz_sq.gsc:1201` `self.on_a_plane = 1;`, `:1209`
`self enableinvulnerability();`, `:1276-1278` `wait( n_shellshock_duration );
self disableinvulnerability(); self.on_a_plane = 0;`.

**E5. Origins robot head eject.** P `zm_tomb_giant_robot.gsc:1177`
enable, `:1188` `self.giant_robot_transition = 1;`, `:1234`
`self disableinvulnerability();`, `:1240` `self.in_giant_robot_head = undefined;`,
`:1249` `self.giant_robot_transition = 0;`. No wait between `:1234` and `:1249`.
Tank: `zm_tomb_tank.gsc:665-668` disables then `dodamage( self.health + 1000 )`.
Quadrotor: `_zm_ai_quadrotor.gsc:1073 quadrotor_self_destruct()` has no
reference in the Origins sources.

**E6. Moon.** `teleporter_function` polls every 0.5 s (D
`zm_moon_teleporter.gsc:101`). From "Teleport Countdown", a player leaving the
pad calls `teleporter_ending( teleporter, 1 )` (`:57-60`), which runs
`player disableinvulnerability()` for every valid player (`:310-320`) with no
prior enable. A completed teleport enables at `:220` and disables at `:88` →
`:319`. Game start: `zm_moon_wasteland.gsc:52-57`, `flag_wait(
"begin_spawning" ); ... teleporter_ending( teleporter, 0 );`, and
`begin_spawning` is set in `round_start` (C `_zm.gsc:3249`) a few lines before
`level thread round_think` (`:3265`), i.e. the same frame as the S1 enable.
Device overlay O `maps/mp/zm_moon_gravity.gsc:434` only tests `isgodmode`
(stub).

**E7. Shangri-La.** Minecart crash, D `zm_temple_minecart.gsc:734`
`player.minecart_splash_time = gettime() + 2000;`, `:740` enable, `:741`
`player delay_thread( 2.0, ::minecart_remove_invulnerable );` → `:772`
`self disableinvulnerability();`. The field is zeroed by the splash trigger
(`:1016-1020`), so a latch must keep its own copy. PaP flush,
`zm_temple_pack_a_punch.gsc:758` enable, `:769` `self.flushed = 1;`, `:817-818`
`self.flushed = 0; self disableinvulnerability();`.

**E8. Ascension lander.** D `zm_cosmodrome_lander.gsc:773-801`
`playerlinkto(...); enableinvulnerability(); self.lander = 1` in
`lock_players_intro`; `unlock_players` (`:803-814`) runs
`disableinvulnerability()` then `players[i].lander = 0`. Intro:
`new_lander_intro` sets `lander_intro_done` 6 s after launch (`:502`) but
unlocks after the 8 s move (`:499`, `:513`), and `round_start_delayed` starts
the round on `lander_intro_done` (D `reextraction/source/zm_cosmodrome.gsc:194-197`).
The S1 enable can therefore land before or after the intro disable; the
`lander` field covers both orders.

**E9. Five.** `unlock_players` (D `zm_pentagon_elevators.gsc:1001-1016`) is
the only player disable; `grep -rn unlock_players` over the Pentagon sources
and assembly finds only its definition and `sub:/end:` labels.

**E10. Device overlays.** O holds 40 pulled files
(`research/evidence/invulnerability-paths/device-dlc5-pulled.sha256`). Hits:
`zzz_dlc5_deathfall.gsc:96` (fake death, enable only), the Turned/Grief files
of the table, `zm_temple_ai_monkey.gsc:751` (`magic_bullet_shield` on the
monkey). `verr_fix.gsc` and `zzz_zm_moonroundhud.gsc`: 0 hits.

### C.5 Unverified

- **U1.** Whether `enableinvulnerability` stops the player damage callback
  (`level.overrideplayerdamage` chain) on PC and on the port. If it does, the
  lethal-hit entries of E1 (Who's Who) and E3 (afterlife) cannot start inside
  a window, and Die Rise becomes MENTION VRAIE. The stock pattern of
  disabling before `dodamage` (`_zm.gsc:1521`, `zm_tomb_tank.gsc:667`)
  suggests that `dodamage` is blocked; it says nothing about the callback.
- **U2.** Which BO2 maps let the player own `specialty_finalstand` in
  `zclassic`. Only Die Rise is assumed here; Buried was not checked.
- **U3.** The 0.5 s margin of the Mob start (E3) and the Moon/Ascension start
  orderings (E6, E8). Whether a `waittill` resumes inside `notify` is not
  established in this project (nuketown.md, §A.5 end).
- **U4.** `zm_coast` presence on any future build.
- **U5.** Engine-side resets of the godmode flag outside script (respawn,
  `spawnplayer`). No script path respawns a solo player in `zclassic`, but the
  engine side was not disassembled.
- **U6.** Verrückt main decompiles 48/70 functions; the 0-hit result rests on
  the complete assembly (dlc5.md (part C)).

### C.6 Next three experiments

1. **U1, damage callback under invulnerability (PC first, then Android).**
   Die Rise, solo, Who's Who bought, `sq_` resume to open S1, then stand in
   zombies for the 20 s window.
   Command after the run: `grep -n "whos_who\|chugabud\|sq_session" games_mp.log`
   plus the HUD line. Expected if the callback is blocked: no Who's Who
   sequence (no clone, perk kept) during the window, so Die Rise moves to
   MENTION VRAIE. Any clone during the window keeps it silent.
2. **U3, notify ordering.** On Ascension, a resume with a one-line probe
   `logprint("sq_probe|" + gettime() + "|lander=" + player.lander + "\n")` at
   the S1 enable and on each tick of the window (probe card, not the shipped
   mod). Expected: the log shows whether `lander` is still 1 at the enable. If
   it is, the latch rule of §3 is required; if it is always 0, Ascension S1 is
   clean and only rides matter.
3. **Per-map latch on Mob, offline then device.** In the sim (`op:status`),
   play `afterlife=1` for 1 s, then `afterlife=0, afterlife_revived=1`, then a
   `stock_disable` without down. Expected: the claim disappears at the first
   tick with `afterlife=1` and never returns; removing the latch turns the
   test red. Then on the phone, a kill point in afterlife during a boundary
   window: `INVINCIBLE` must vanish when the ghost appears.

## Part D: Perk HUD icons: where the `specialty_*` materials live, and why a converted map cannot draw them


Owner: scout, task t_3f15c488. Bounded recon, 2026-11-10. No mod code, no game
data and no tool was modified. This file is the deliverable of that task; it
does not restate [hud.md](hud.md#part-a-hud-provider-wiring-the-panel-to-the-integration-seams) (panel icon/text policy) or
[evidence/hud-provider/perk-materials.txt](evidence/hud-provider/perk-materials.txt)
(per-map Unlinker listings), it cites them.

Labels: **PROVED** = read in the bytes/log lines cited here; **DEDUCTION** =
follows from proved facts but was not observed; **HYPOTHESIS** = to be tested.

Run under analysis: the 2026-11-10 save & quit test on `zm_ccube_u_waw`
(WaW to BO2 conversion), engine log
`<EVIDENCE>/t6-savequit-2026-11-10/t6requiem_log.txt`
("the log" below), context in `evidence-cheese-resume.md` beside it.

### D.1 Inventory of the missing materials

All names below are exactly what the engine tried to resolve and failed
(`Error: Could not load material "<name>"`). Three registration passes repeat
the same list during the run: 4.545-4.628 s (HUD init), 14.443-14.449 s and
28.284-28.357 s (map load, second copy prefixed `^1`). Line numbers are for the
first pass.

**Perk icons, 12 + 1 glow** (log 1740-1764):

```
specialty_additionalprimaryweapon_zombies   specialty_ads_zombies
specialty_divetonuke_zombies                specialty_doubletap_zombies
specialty_juggernaut_zombies                specialty_marathon_zombies
specialty_quickrevive_zombies               specialty_fastreload_zombies
specialty_tombstone_zombies                 specialty_chugabud_zombies
specialty_electric_cherry_zombie            (singular "zombie", not "_zombies")
specialty_vulture_zombies
zm_hud_stink_perk_glow
```

**Powerup icons, 7** (log 1766-1778): `specialty_instakill_zombies`,
`specialty_doublepoints_zombies`, `specialty_doublepoints_zombies_blue`,
`specialty_firesale_zombies`, `zom_icon_bonfire`, `zom_icon_minigun`,
`specialty_zomblood_zombies`. The Vulture meter also fails later:
`zm_hud_stink_ani_black`, `zm_hud_stink_ani_green` (log 60.47/60.49).

**Buildable and quest icons, 52** (log 1622-1730): `zm_hud_icon_battery`,
`_dolly`, `_cardoor`, `_arm`, `_panel`, `_lever`, `_papbody`, `_chairleg`,
`_fan`, `_rudder`, `_mannequin`, `_turrethead`, `_lawnmower`, `_ammobox`,
`_coil`, `_tvtube`, `_jetgun_wires`, `_jetgun_engine`, `_jetgun_gauges`,
`_jetgun_handles`, `_plow`, `_hatch`, `_ladder`, `_sq_powerbox`, `_sq_meteor`,
`_sq_scafold`, `_sq_tranceiver`, `_spool`, `_sq_keycard`;
`zom_hud_trample_steam_screen`, `_bellow`, `_compressor`, `_whistle`;
`zom_hud_icon_buildable_slip_ext`, `_cooker`, `_foot`, `_handle`;
`zom_hud_icon_epod_key`;
`zom_hud_icon_buildable_woof_speaker`, `_motor`, `_frame`, `_chains`;
`zom_hud_icon_buildable_chop_a`, `_b`, `_c`, `_d`;
`zom_hud_icon_buildable_sloth_booze`, `_candy`, `_key`;
`zom_hud_icon_buildable_weap_chalk`, `zom_hud_icon_buildable_gen_lamp`;
`zom_hud_icon_buildable_tower_vacuum`, `_crystal`, `_satellite`, `_antenna`.

**D-pad HUD, 4** (log 1732-1738): `hud_dpad_blood`, `hud_lui_dpad_circle`,
`hud_lui_arrow_global`, `hud_dpad_xenon`.

**Frontend** (log 4.628, 14.367/14.368, 28.357): `loadscreen_zm_transit_zclassic_`,
`menu_mp_lobby_customgame`, `loadscreen_zm_ccube_u_waw_zclassic_default`, plus
the content line `[content] mod zm_ccube_u_waw: 0 images for its missing
frontend materials`.

Out of scope but same root cause: a fourth pass at 59.8-60.4 s (menu/endgame)
fails on a mixed MP/ZM list (`compassping_*`, `killicon*`, `hud_dpad_arrow`,
`zombie_stopwatch*`, `minimap_icon_mystery_box`, `score_bar_bg`, ...), and the
2.07 s pass on engine-internal names (`streaming_temp_image_*`, `$lineargray`,
`lui_leftshadow`, ...). Nothing points at a perk-specific defect in any of it.

### D.2 Display chain: who asks for these names

**PROVED.** The in-game perk icon is drawn by the LUI widget table in
`ui_mp/t6/zombie/hudperkszombie.lua`, a `rawfile` of **`patch_zm.ff`** (listing
`artifacts/pc-round-source-recovered/logs/patch_zm.list.txt:437`). Extracted
read-only with:

```sh
Unlinker --no-color --include-assets rawfile -o <scratch> \
  <BO2>/zone/all/patch_zm.ff
```

It is Lua 5.1 bytecode, sha256
`e02a00cfd828979e80175abe0ccd0b53fd7350fe6bccdde4f096abf169094d9d`.
Its string table holds a `ClientFieldNames` list of `clientFieldName` /
`material` pairs and a `RegisterMaterial` call per material. Byte offsets of
the material literals in the file:

| Client field | Material literal (offset in hudperkszombie.lua) |
| --- | --- |
| `perk_additional_primary_weapon` | `specialty_additionalprimaryweapon_zombies` (1962) |
| `perk_dead_shot` | `specialty_ads_zombies` (2029) |
| `perk_dive_to_nuke` | `specialty_divetonuke_zombies` (2079) |
| `perk_double_tap` | `specialty_doubletap_zombies` (2139) |
| `perk_juggernaut` | `specialty_juggernaut_zombies` (2198) |
| `perk_marathon` | `specialty_marathon_zombies` (2256) |
| `perk_quick_revive` | `specialty_quickrevive_zombies` (2316) |
| `perk_sleight_of_hand` | `specialty_fastreload_zombies` (2377) |
| `perk_tombstone` | `specialty_tombstone_zombies` (2436) |
| `perk_chugabud` | `specialty_chugabud_zombies` (2493) |
| `perk_electric_cherry` | `specialty_electric_cherry_zombie` (2556) |
| `perk_vulture` | `specialty_vulture_zombies` (2617) |

plus `glowMaterial` = `zm_hud_stink_perk_glow`, widget type `UIImage`
(`perkIcon`), container `PerksArea`, states `STATE_OWNED` / `STATE_PAUSED`.
**The material name the HUD demands for Quick Revive is exactly
`specialty_quickrevive_zombies`.**

The same fingerprint attributes the other failing groups (same order as the
log, same `RegisterMaterial` string tables):

| File (sha256) | Group |
| --- | --- |
| `hudbuildableszombie.lua` (`bec6addd…53674`) | the 52 buildable/quest icons (offsets 9907-10638 in log order) |
| `hudpowerupszombie.lua` (`68ab4842…6fa0ad1`) | the 7 powerup icons (offsets 1745-2082 in log order) |
| `huddpadareazombie.lua` (`d937fd13…85c718e`) | `hud_dpad_blood` (1135), `hud_lui_dpad_circle` (1185), `hud_lui_arrow_global` (1229), `hud_dpad_ps` (1338), `hud_dpad_xenon` (1356) |

`hud_dpad_ps` is in the table but has no error line (not requested on this
build, or resolved). `basezombie.lua`
(`ec64e82f…356c8b234`) is the HUD shell the log registers at 4.519-4.532 s
right before the batch; it contains no material name itself. These four files
sit beside `basezombie.lua` under `ui_mp/t6/zombie/` in `patch_zm.ff`.

Full server-to-widget chain for one perk (PROVED at every cited step):

1. `_zm_perks.gsc::give_perk( perk, bought )` (`:1982-2062`, PC decompilation
   cited in [gsc-sources.md](gsc-sources.md#part-a-t6-zombies-gsc-sources)) calls `set_perk_clientfield(
   perk, 1 )` at `:2045`.
2. `set_perk_clientfield` (`:2216-2249`) maps `specialty_quickrevive` to
   `self setclientfieldtoplayer( "perk_quick_revive", state )` (`:2238-2239`).
3. The client field is registered in
   `clientscripts/mp/zombies/_zm_perks.csc:35-36` with callback
   `level.zombies_global_perk_client_callback`, and wired to code callbacks at
   `:83-84` (`setupclientfieldcodecallbacks`).
4. `hudperkszombie.lua` receives `perk_quick_revive` and draws `UIImage`
   `perkIcon` with the paired material (table above).

Our restore grants the perk through this same stock path
(`_savequit_restore.gsc:436-442`, see
[nuketown.md](nuketown.md#part-b-nuketown-quick-revive-absent-after-resuming-a-v7-save-2026-11-06) §"What the
restored perk implies"), so the icon request after a resume is identical to a
purchase. Secondary requesters of the same names: the per-machine
`precacheShader( "specialty_*_zombies" )` in `_zm_perks.gsc:142-256` (gated by
`level.zombiemode_using_*_perk`), and the panel table of
[hud.md](hud.md#part-a-hud-provider-wiring-the-panel-to-the-integration-seams) (`setshader` on a per-map proven set).

#### The "text instead of icon" observation: not attributed yet

**PROVED negative:** it is not our mod. The only `settext` in `mod/` is the
panel text helper `_savequit_hud.gsc:461-465`, and the panel closes at the
map-start choice. `hudperkszombie.lua`'s string table contains no label text.

Candidates (**HYPOTHESIS**): (a) the engine draws a missing-material fallback
that includes the name; (b) the spawn loadout row of
`_hud_util.gsc::showperk()` (`:916-953`), which draws `level.perknames[perk]`
as text beside the icon through `showloadoutattribute()` (`:864-879`, `:946`)
and is driven by `_gv_actions.gsc::displayperk` (`:683-707`) when
`scr_showperksonspawn` is 1; with the icon material gone only the text would be
readable. The exact string on screen decides between them, so the manual check
below asks for a screenshot with the text verbatim.

### D.3 Where these materials normally live

**PROVED: in each map's own fastfile, as `image, <name>` + `material, <name>`
pairs.** The Unlinker listing of `zm_transit.ff` shows both rows for every perk
icon (`artifacts/deployed-replay-transit/logs/zm_transit.list.txt:564-693`,
e.g. `image, specialty_quickrevive_zombies` + `material, specialty_quickrevive_zombies`
at `:645-646`). The per-map material sets of the six official maps, with FF
sha256, are in
[evidence/hud-provider/perk-materials.txt](evidence/hud-provider/perk-materials.txt)
(Unlinker v0.34.0, `--list | grep '^material, specialty'`). Each map ships only
its own perk set (TranZit has no `specialty_ads_zombies`; Nuketown has
`specialty_quickrevive_zombies`, `specialty_juggernaut_zombies`,
`specialty_doubletap_zombies`, `specialty_fastreload_zombies` and the `_pro`
variants plus `specialty_firesale_zombies`).

`patch_zm.ff` carries only `zm_hud_icon_sq_keycard_2` and
`zm_hud_icon_sq_keycard_buried`
(`artifacts/pc-round-source-recovered/logs/patch_zm.list.txt:144,146`).
`common_zm.ff`, `code_post_gfx_zm.ff` and `code_pre_gfx_zm.ff` carry none
(Unlinker listings, 2026-11-10).

**PROVED: not in the DLC5 packages.** The complete listings of the two shared
FFs (read to the end, exit 0) contain zero `specialty_`, `zm_hud_icon` or
`hud_dpad` materials (`artifacts/dlc5/shared-scripts/logs/mod_load.list.txt`,
`mod_patch.list.txt`; `mod_patch.ff` has 214 materials, all weapon/fx/menu
ones). The nine DLC5 map listings also show zero
(`artifacts/dlc5/logs/zm_*.list.txt`), but those listings are partial (OAT
rejects the nine mains, [dlc5.md](dlc5.md) §C.2), so
absence there is a weak negative.

**PROVED: not in the converted map bundle on this run.** The engine's material
lookup ran over exactly the loaded set (the `zm_ccube_u_waw` bundle plus the
common zones) and failed on every name in §1, at three separate passes. That is
the proof of absence. (A raw `grep` over a `.ff` proves nothing either way:
asset names live in compressed string tables.) The bundle itself
(`mods/zm_ccube_u_waw/`, device listing 2026-11-10) is `mod.ff` (244 MB),
`mod_load.ff`, `zm_ccube_u_waw.ff` (42 MB), `zm_ccube_u_waw.ipak` (173 MB),
`zm_ccube_u_waw_mod.ipak` (44 MB) and `.sabs/.sabl` audio.

**Loose-image mechanism (DEDUCTION).** The phone game root has an `images/`
directory with 21 loose `.iwi` files, all from DLC5
(`loadscreen_dlc5_asylum.iwi`, `menu_dlc5_moon_select.iwi`, ...). The engine
line `[content] mod zm_ccube_u_waw: 0 images for its missing frontend
materials` (log 1997) shows the port counting such images per mod to fill
missing materials. A mod can therefore supply a missing material as a loose
`images/<name>.iwi` at least for frontend materials; whether the same rule
covers HUD materials is untested (see experiments).

### D.4 Does a stock map lose the icon too?

**Expected answer: no, the icon should appear on Nuketown.**

- **PROVED:** `zm_nuked.ff` contains `specialty_quickrevive_zombies` as
  image + material (Unlinker listing,
  [evidence/hud-provider/perk-materials.txt](evidence/hud-provider/perk-materials.txt)
  §`zm_nuked.ff`).
- **PROVED:** the device copy is byte-identical to the listed PC file:
  `adb shell sha256sum /sdcard/Emu/pluto_t6_full_game/zone/all/zm_nuked.ff` =
  `c23854d5e39d2905f5df5d87ac4a9a16dabb379fb0ef337dabd2d5f556545cbf`, equal to
  the PC digest in that evidence file (measured 2026-11-10). The stock map's
  zone therefore holds the icon on the phone.
- **DEDUCTION:** the missing icons on `zm_ccube_u_waw` are a content gap of the
  converted bundle, not a port-wide inability to load these materials.
- **HYPOTHESIS (the residual risk):** the Wii U derived guest and its LUI patch
  layer could still fail to render a resolved material. No retained log covers
  material errors of a stock-map run, so this stays open until the check below.

#### Manual check for elo (exact)

1. Launch **Nuketown Zombies, solo**, with no map conversion active (the
   `zm_ccube_u_waw` mod must not be the loaded map). Play until a perk machine
   is buyable. Quick Revive is the solo machine at one of four spots (table in
   [nuketown.md](nuketown.md) §B.1); if it
   is not in yet, **any** perk answers the same question (Juggernog is enough).
2. Buy the perk. Look at the perk HUD area (the `PerksArea` icon strip).
   - Expected: the perk icon appears.
   - Artifact: **screenshot** (`frame-perk-stock.png`).
3. If instead some text shows where the icon should be, screenshot it too and
   report the text **verbatim** (`frame-perk-text.png`); the exact string
   decides between the two fallback candidates of §2.
4. Pull the engine log of that run and grep it:

   ```sh
   adb -s 192.168.1.134:40805 pull /sdcard/Emu/pluto_t6_full_game/t6requiem_log.txt nuketown-perk-run.log
   grep -c 'Could not load material "specialty' nuketown-perk-run.log
   ```

   - Expected: `0` (no `specialty_*` load failure on a stock map).
   - If it is non-zero and lists `specialty_quickrevive_zombies`, the gap is
     port-wide: even stock maps cannot resolve icon materials, and the fix must
     ship images (§5, option B) on every map.

### D.5 Verdict and cheapest fixes

**Verdict (one sentence):** not a bug of our mod and not a port hole: a WaW
conversion ships no BO2 perk HUD assets (they are per-map fastfile content), so
the LUI HUD cannot draw the icon and the restore itself is functionally correct.

Fixes, cheapest first:

- **A. Document the limit (this file).** Zero cost; converted maps show the
  text fallback instead of perk icons until their bundle grows the assets.
- **B. Experiment: drop the icons as loose images.** Copy or generate
  `images/specialty_quickrevive_zombies.iwi` (and the few perks a map needs) in
  the mod or game `images/` directory, following the DLC5 loadscreen precedent
  of §3. One icon first: if it draws, both the LUI HUD and our panel resolve.
  Cost: one test run plus an IWI encode. Unknown whether the loose-image rule
  covers HUD materials (experiment 2 below).
- **C. Ship the icons in the map bundle.** Add the `image, X` + `material, X`
  pairs to `zm_ccube_u_waw.ff`/ipak at conversion time. Right long-term answer
  for a converter, out of scope for us.
- **D. Draw our own element with our own material** is only reachable through B
  or C: a `setshader` needs the same loadable material. Our panel already
  degrades to text (hud.md (part A) §"Text fallback block"), which is what the
  map-start choice shows on unknown maps.

### Unverified

- What exactly renders the observed text (§2 candidates). No screenshot was
  captured on the 2026-11-10 run.
- Whether `images/<name>.iwi` resolves a HUD material or only frontend
  materials (the engine line names "frontend materials" only).
- Whether the port renders resolved icon materials correctly (stock-map check,
  §4).
- `hudperkszombie.lua` behaviour details (icon size, `STATE_PAUSED` alpha,
  `IsDLCMap` layout branches): only its string table was read, the bytecode was
  not decompiled.

Next three experiments:

1. The stock-map manual check of §4 (elo), with the two screenshots and the
   grepped log. Decides port-wide versus converted-map-only in one run.
2. Loose-image probe: put one `specialty_quickrevive_zombies.iwi` in
   `images/` on a converted map load and look at (a) the engine log line about
   "missing frontend materials", (b) the perk icon after a Quick Revive
   purchase or resume. Decides fix B.
3. If (2) works, list the minimal icon set a converted map needs (the 12 perk
   materials of §1 are an upper bound; a map with 4 machines needs 4) and turn
   it into a converter checklist entry in `notes/BACKLOG.md`.
