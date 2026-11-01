# HUD provider: wiring the panel to the integration seams

2026-11-01, task f1034dff. Owner of this file: this task. It does not restate
[saved-games-panel.md](saved-games-panel.md) (panel model, HUD, input mapping)
or [integration-seams.md](integration-seams.md) (seams and lifecycle); it covers
the piece that connected them.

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
the chained callback (the only `wait` in the mod outside `main.gsc`); the HUD
thread closes the panel on selection, back or death, and the hold ends.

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
| perk icons | one element per perk, material from the table below |

The model gained an optional `header` (`panel::title()` returns it for the
choice); the HUD gained `set_header()` and `show_inventory()`, the latter
released with the rest of the elements. Layers stay 1002/1003/1004, the choice
rows are two-line labels at fontscale 1.5, and the inventory sits between the
rows and the footer (text rows 66/88/110, icons centred at 140, footer at 188).
Texts are English only; no `PrintLine`.

## Perk icon materials

The perk ids in the save are the `specialty_*` names. The stock machine setup in
`_zm_perks.gsc` (patch_zm, decompiled with gsc-tool 1.6.2.364) precaches the
`_zombies` artwork for the perk it sells, and the map zones contain those
materials:

| Perk id | Material | Evidence |
| --- | --- | --- |
| `specialty_armorvest` | `specialty_juggernaut_zombies` | `_zm_perks.gsc:184`, zm_transit.ff |
| `specialty_deadshot` | `specialty_ads_zombies` | `:156`, zm_prison.ff / zm_tomb.ff |
| `specialty_rof` | `specialty_doubletap_zombies` | `:170`, all three map zones |
| `specialty_longersprint` | `specialty_marathon_zombies` | `:198`, zm_transit.ff / zm_tomb.ff |
| `specialty_quickrevive` | `specialty_quickrevive_zombies` | `:212`, all three map zones |
| `specialty_fastreload` | `specialty_fastreload_zombies` | `:227`, all three map zones |
| `specialty_additionalprimaryweapon` | `specialty_additionalprimaryweapon_zombies` | `:142`, zm_tomb.ff |
| `specialty_scavenger` | `specialty_tombstone_zombies` | `:241`, zm_transit.ff |
| `specialty_grenadepulldeath` | `specialty_electric_cherry_zombie` | zm_prison.ff / zm_tomb.ff, registered in `_zm_perk_electric_cherry.gsc:14` |
| `specialty_zomblood` | `specialty_zomblood_zombies` | zm_tomb.ff |

Any other id — a modded perk, `specialty_finalstand`, `specialty_flakjacket` —
draws its name as text instead. The provider never calls `setshader` with an
unproven name, so an unavailable material cannot render as a white square. No
icon is loaded from a file.

The exact listings and the FF sha256 are in
[evidence/hud-provider/perk-materials.txt](evidence/hud-provider/perk-materials.txt).

## Evidence

Offline, 2026-11-01 (this worktree):

```
timeout 600 tools/test_roundtrip                    -> Ran 186 tests, OK
timeout 600 tools/build_mod.sh --compile-gsc        -> 24 scripts, 0 warnings, 0 errors
                                                       mod.iwd 0c8b8838…1859
timeout 600 tools/test_build_mod.sh                 -> PASS
timeout 600 python3 tools/test_install_savequit.py  -> 22 tests, OK
```

`tools/lib/provider_tests.py` executes the real provider, HUD renderer (mock
elements), integration seam and store reader through
`tools/lib/gsc_offline.js` (`op = provider`). It asserts: opening returns 1 and
carries the header and the three two-line rows; no save, another map's save and a
missing `sq_ready` do not open; each key sets its intent and fully releases the
HUD; back and death close with intent `none` and no write; the timeout closes
with `choice timed out`; a selection delivered during the hold is in force before
the gate; a post-gate selection is refused; `end_game` shutdown releases the
panel; weapons/ammo/equipment render, the equipment line is dropped with three
weapons, known perks carry their material, unknown ones fall back to text, and a
64-character modded map key keeps the header bounded.

Retained output: [evidence/hud-provider/offline.txt](evidence/hud-provider/offline.txt).

## Unverified

- **No in-game frame exists yet.** The provider has never drawn on PC or on the
  phone: that a HUD element is visible during the held
  `initial_round_wait_func` (the Android gate holds the intro blackscreen there,
  `round-gate-android.md` §"Architectural consequence"), that gameplay buttons
  reach the script during that hold, and that the `_zombies` materials read as
  perk icons are all runtime questions.
- `usebuttonpressed()` was reported false on the phone while held; if that is
  still true at map start, the question opens and times out with no decision.
  The offline tests do not make the input surface work.
- The exact geometry (two-line rows at 1.5, inventory rows, icon spacing) has no
  screenshot; the values follow the HUD's existing anchors, not a measurement.
- The consultation list opened by the in-world entry is read-only: its selection
  closes and reports, and `entry::confirm()` is not bound to it. Save & Quit
  from the entry remains the integration task's open item.

### Why this mission could not take the runtime frame (2026-11-01)

- **Android lab SM-F971B**, connected over adb: `hinge_angle` last value `0.00`
  (folded). Both display viewports are reported, the internal
  `local:4630947004648141459` shows `mState=ON`, but
  `screencap -d 4630947004648141459` returns a 2448×1848 image whose bounding box
  is empty (fully black), while the live capture is the 1248×1972 cover display.
  The game renders on the internal panel, which is physically off while the
  device is folded; the panel cannot be unfolded from adb. This is exactly the
  case the lab note forbids using as evidence, so no phone frame was taken. The
  installed save on the phone was also written by an older v1 schema whose
  fingerprint (`988bcf9c…`) is not the frozen v1 one (`e1646bbf…`) and is
  correctly not listed, so it could not have opened the question anyway.
- **PC**: a live KDE Wayland session exists (`wayland-1`, Xwayland `:1`), but
  this mission is unattended. Driving the game would take over the user's mouse
  and keyboard, which the lab rules forbid without asking. No PC run was made.

## Next experiments

1. PC, disposable profile, a committed TranZit save: launch the map, screenshot
   the panel at map start, choose RESUME, prove the restored round/loadout and
   the next boundary write. Then repeat choosing NEW GAME WITHOUT SAVING and
   check no key was written.
2. Same run with no save and with a save for another map: no panel must appear.
3. Android, same build (compiled bytecode in `scripts/zm/`): screenshot the panel
   during the intro hold, then one selection with each input the player has
   (touch overlay buttons, controller, keyboard) and record which one produced
   the intent. If none does, the result is a timeout with `intent none` and the
   input surface has to be attacked separately.
