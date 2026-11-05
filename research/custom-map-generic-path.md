# Custom (DLC5 port) maps and the generic save path

Research date: 2026-11-05. Owner: orchestrator (no task id yet).
Status: **static audit only. No device run, no launch-identity measurement, no
replay claim.**

Scope: the nine DLC5 port maps installed on the Android device under
`usermaps/` (see `research/dlc5-inventory.md` for provenance), audited against
the **generic core path** delivered by the step 4/5 registry work
(`mod/_savequit_generic.gsc`, `mod/_savequit_registry.gsc`). The question is
narrow: does anything in these maps' own scripts make the generic path refuse
or misread a save, the way Die Rise's stock PaP marker, unbuilt buildable stubs
and spawn perks did?

## Method

Grep over the recovered bodies in `artifacts/dlc5/extraction-probe/`, which hold
five complete map mains (Nacht/prototype, Factory, Moon, Pentagon, Sumpf) and
partial bodies for the other four (Asylum, Cosmodrome, Temple, Theater):

```
grep -n "setperk|buildables_built|buildable_stubs|use_female_animations|
         lethal_grenade_player_init|register_equipment_for_level|
         include_equipment_for_level" <main>.gsc
grep -rl "set_player_is_female" maps/*-verified nacht-final
```

## Result: no stock-baseline grant found in any of the nine maps

- **No `setperk` at spawn** in any of the five complete mains (0 occurrences).
  Contrast with Die Rise, whose main `setperk`s `specialty_fastmantle` and whose
  character setup grants `specialty_gpsjammer`. The character-perk exclusion
  added to the shared core therefore has no local trigger here, but it is not
  what protects these maps.
- **No `set_player_is_female`** anywhere in the nine map trees, so the
  `specialty_gpsjammer` path is not exercised.
- **No `buildables_built` and no `buildable_stubs`** in any of the nine map
  trees: these maps do not use the T6 buildable framework, so the
  `strip_stock`/`state "none"` class of refusal cannot trigger either.
- Spawn lethals are the stock `level.zombie_lethal_grenade_player_init =
  "frag_grenade_zm"` (Factory:310, Moon:1136, Pentagon:795, Sumpf:315); Moon
  additionally registers `equip_gasmask_zm` and `equip_hacker_zm`
  (Moon:1145-1146). These are stock registries, which the generic path reads
  live, so equipment validation is expected to accept them.

## What this does NOT establish

1. **Launch identity on a usermap.** `_savequit_integration::live_launch()`
   requires `ui_gametype` **and** `ui_zm_mapstartlocation` to be defined.
   Nothing here shows the port sets `ui_zm_mapstartlocation` when loading a
   `usermaps/<name>` package. If it is empty, `launch_identity()` returns
   undefined, the capture fails with `capture: launch identity unavailable`, and
   **no custom map can save at all** — a single-point failure that no amount of
   generic-replay work fixes. This is the first thing to measure on device
   (identity probe, `tools/probe/android-map-identity`).
2. **Runtime behaviour of these ports.** Their mains are T6-mode bytecode but
   the package is a PC port of cancelled DLC5; Android execution parity is not
   established anywhere in this repository.
3. **Replay consequences per map** (box, PaP, quest state). The generic path
   does not replay those: it names them as omissions. **Power is the exception**
   since 2026-11-05: the core captures the `power_on` flag and, when the save says
   ON and the live flag is OFF, calls the stock
   `_zm_game_module::turn_power_on_and_open_doors()` once (named
   `power-generic-flag:<asset>`, plus `power-visual-not-replayed:<asset>`).

## Consequence for acceptance

If (1) holds, the cheapest custom-map acceptance is:

1. launch one of the five maps whose main is fully recovered (Factory is the
   simplest: no special equipment, no buildables);
2. let round 1 start, save with the usual gesture, quit, resume;
3. expected: player state replayed, `map-extension-absent:<asset>` named, power
   re-observed live, and — if the save says ON while the live flag is OFF — the
   stock power primitive called once and named `power-generic-flag:<asset>` plus
   `power-visual-not-replayed:<asset>`. Everything else map-owned is listed as
   retained; outside the player and that named power call, no mutation.

If (1) fails, the identity rule must be widened before any custom map can be
save-enabled, and that is a code change with its own review — not a doc fix.

## Android measurement: `zm_factory`, 2026-11-05

Probe `tools/probe/android-map-identity`, gate armed, run token
`20261105T155854452905Z`, device SM-F971B, app `com.t6requiem.bo2arm`, root
`/sdcard/Emu/pluto_t6_full_game`. One usermap launch (`zm_factory`, DLC5 port),
played to round 1 then quit. Two snapshots written (init and
`sq_mi_round_done = "1"`, `sq_mi_ticks = "43"`), identical on every field:

```
sq_mi_init_mapname      = "zm_factory"     sq_mi_round_mapname      = "zm_factory"
sq_mi_init_ui_gametype  = "zclassic"       sq_mi_round_ui_gametype  = "zclassic"
sq_mi_init_location     = "factory"        sq_mi_round_location     = "factory"
sq_mi_init_level_mode   = "zclassic"       sq_mi_round_level_mode   = "zclassic"
sq_mi_init_script       = "zm_factory"     sq_mi_round_script       = "zm_factory"
sq_mi_init_group        = ""               sq_mi_round_group        = ""
```

**The blocking unknown is resolved:** `ui_zm_mapstartlocation` is set to
`factory` for a usermap, so `live_launch()` produces a complete identity
`(zm_factory, zclassic, factory)` and the generic path can capture and store.
The identity is also distinct from every stock tuple, so no registry row can
capture it by accident.

Two further observations from the same run:

- The port loads the loose mod scripts on a usermap as well:
  `[mods] loaded C:\t6zm\scripts\zm\main.gsc as scripts/zm/main (main yes, init yes)`
  and the whole `_savequit_*` set (`main no, init no`). The DLC5 mod ships no
  `scripts/` directory (fastfiles, sound and `mod.json` only), so the two mods
  do not compete for the entry point.
- `sq_mi_round_done = "1"` proves the stock round machinery reaches its first
  `end_of_round` on this port, which is the hook the save prompt uses.

Not established here: an actual capture, write and resume on the usermap
(nothing was saved during this run), and any replay consequence per map.

## Acceptance protocol for a custom map

1. Launch the usermap, play one round.
2. At the round boundary use the usual save gesture, quit.
3. Relaunch, choose RESUME.
4. Expected: player state replayed, `map-extension-absent:<asset>` named among
   the omissions, power re-observed live (on/off/unknown) with the best-effort ON
   restore named `power-generic-flag:<asset>` and `power-visual-not-replayed:<asset>`.
   `power` no longer appears in `retained`; the other map-owned payloads still do
   (`buildables`, `deployed`, `craftables`, `position`), and only `wonder_quest` is
   carried forward into the next save. No mutation outside the player plus that
   named power call.
