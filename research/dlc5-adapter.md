# DLC5 in one adapter: nine table rows

Owner: card `t_fafc736b` (coder), 2026-11-11. This file owns the name
`research/dlc5-adapter.md`. It applies `research/adapter-families.md` §2.2
(cited **AF**) and `research/dlc5-inventory.md` §4; it cites them, it does not
restate them. Code: `mod/_savequit_dlc5_rows.gsc` (the table),
`mod/_savequit_dlc5.gsc` (the interpreter), shipped in `sq_b2w.gsc` (AF closed
question 2: third-party versioned map packages; no new slot).

## 1. The table [pc-bc]

One row per map. `power` says how the map's own switch reaches `power_on`;
the row never repeats what the stock `turn_power_on_and_open_doors` (the base)
already does.

| Map | Power | Tail replayed after the base | Machines | Named private state |
|---|---|---|---|---|
| Nacht `zm_prototype` | auto (map calls the primitive at `start_zombie_round_logic`) | none; the row keeps the core from calling the primitive | fixed | cabinet |
| Verrückt `zm_asylum` | primitive | notify `switch_flipped`, bump `switch_door_trig` off, flag `electric_switch_used`, delete `use_master_switch`, `gas_access.is_available = 1`, notify `master_switch_activated`, the four perk notifies, exploder 101 | tail | box location |
| Shi No Numa `zm_sumpf` | auto | none | random (named) | zipline, hut reveal |
| Der Riese `zm_factory` | primitive | frame, exploder 600, delete `use_power_switch`, `connect_zones` east→south (two-way), west→south (one-way) | fixed (producer NE) | teleporters, pack door |
| Kino `zm_theater` | primitive | delete `use_elec_switch` | listener | teleporter |
| Five `zm_pentagon` | flags `power_on` (its listener calls the primitive) | delete `use_elec_switch` | listener | elevators, thief rounds, DEFCON, trap pieces |
| Ascension `zm_cosmodrome` | primitive | delete `use_elec_switch` | listener | landers, rocket, power cells |
| Shangri-La `zm_temple` | flags `left/right_switch_pulled` (its chain calls the primitive) | delete both `power_trigger_*` | random (named) | minecart, geysers, maze |
| Moon `zm_moon` | primitive | delete `use_elec_switch` | random (A51, named) | airlocks, excavators, NML |

Line citations per row are in the comments of `mod/_savequit_dlc5_rows.gsc`.
Two findings beyond AF §2.2: **Five** and **Shangri-La** call the primitive
from their own listener (`zm_pentagon.gsc:306`, `zm_temple_power.gsc:79-85`),
so the generic switch doubled it there; their rows set the switch flags
instead. Deleting a switch trigger closes the other doubling path: a live Kino
switch pressed after a resume runs the primitive a second time.

A `flags` row sets the flags it then reads back (Five's is `power_on` itself),
so its readback also requires `level.power_local_doors_globally`: the stock
primitive is its only writer (`_zm_game_module.gsc:122`; no other writer in
`patch_zm` or the DLC5 sources, its one reader is `_zm_power.gsc:90`). A dead
listener is then `dlc5-tail-readback-failed:<asset>:power_local_doors_globally`,
not a restored `power`.

## 2. Labels

Success: `power` in `restored`, plus `dlc5-cosmetic-not-replayed:<asset>` when
the switch thread had lever/FX/voice dressing. Always:
`map-private-state-unobserved:<asset>`, `dlc5-private-state-unobserved:<asset>:<entity>`,
`dlc5-machine-layout-redrawn:<asset>` (random rows), `dlc5-power-automatic:<asset>`
(auto rows). Refusals: `dlc5-power-live-on`, `dlc5-power-not-ready:<asset>:<what>`
(then the named generic switch), `dlc5-tail-not-ready:<asset>:<op>` (whole tail
skipped, power kept), `dlc5-tail-readback-failed:<asset>:<what>`. Not covered by
any row: a DLC5 asset under another tuple (Grief/Turned, another location for
the measured factory row) gets the generic core and `refused:dlc5:<asset>`.

## 3. Measurements [offline]

- `tools/test_roundtrip`: 770 OK, 0 skip (main `cb184a4`: 744). New
  `tools/lib/dlc5_tests.py`, 26 tests: 9 whole-row mutants and 17 single-op
  mutants turn their map's own check red; 4 doubling mutants (Five and
  Shangri-La forced to `primitive`, Nacht forced to `primitive`, Kino tail
  removed) and a direct stock call in the adapter count two primitives; with
  the `flags` readback disabled (`if (0)`) a dead Five listener is claimed
  restored, and without the cosmetic label the Moon check turns red.
- `bash tools/build_mod.sh --compile-gsc`: 6 parsed, 0 errors; `sq_b2w`
  19 137 bytes (was 10 667), `sq_runtime` 34 058 (was 32 954).
- `tools/script_budget.py --listing research/evidence/script-cap/device-gsc-sha256-2026-11-10.txt --fs-game mods/DLC5 --release build/mod/scripts`:
  margin 37 on prototype, sumpf, factory, theater, pentagon, temple; 36 on
  asylum, cosmodrome; **35 on moon** (worst); 39 on transit + DLC5; 57 on
  ccube, octagonal and stock without fs_game. Unchanged: six files.

## Unverified

- Every effect on the device: perk machines lighting after the notifies (D4
  timing), zones usable, traps usable. Only the offline fixture ran.
- Location of 8 of 9 tuples (only `zm_factory/zclassic/factory` is measured);
  their rows key the location as `*`.
- That deleting a trigger kills the switch thread parked on it (harmless
  either way: a deleted trigger cannot fire).
- Der Riese machine power producer (not in the recovered main).

## Next three experiments

1. Device, `zm_asylum`: save at round end with power on, resume, read every
   `zombie_vending` `.power_on` and `gas_access.is_available` (AF experiment 1).
2. Device, `zm_temple` and `zm_pentagon`: resume, count primitive calls via a
   logprint in a probe (expect one), check both levers rotated.
3. Device, the eight unmeasured maps: read `ui_zm_mapstartlocation` with
   `tools/probe/android-map-identity`, then pin each registry row.
