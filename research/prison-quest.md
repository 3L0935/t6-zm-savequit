# Mob of the Dead: quest, special gates, flight and transport at the inter-round boundary

Owner: coder, task t_ec683509, 2026-11-16. This file owns the name
`research/prison-quest.md`. Static work only (decompiled stock sources), plus
the offline harness of this repo. No game launch, no write to the game, the
prefix or a device.

This document turns the half of [map-compatibility.md](map-compatibility.md)
§Mob of the Dead that the Mob adapter still named
`map-private-state-unobserved:zm_prison` (rows "Wonder weapons / quests",
"Doors / debris" special gates, "Position / spawn" flight, "Round /
counters", "Transits") into: one state machine read from the sources (§2-§3),
one verdict per mechanic (§4), the part that is implemented (`prison.world`
v2 `quest`, §5), and what Mob still cannot save (§6). It does not repeat
[prison-afterlife.md](prison-afterlife.md) (**AL**: ghost refusal, lives,
perk shockboxes, trip iteration) nor [prison-craftables.md](prison-craftables.md)
(**CR**: the 17 pieces, the plane build, the key and its five doors, the fuel
projection); it cites them.

## 0. Executive summary

1. **Four mechanics are saved and replayed now** (`prison.world` v2, data key
   `quest`): the **generator overload** (warden fence), the **soul catchers**
   (Hell's Retriever wolves), the **gondola power**, and the **Brutus schedule
   and health scaling**. Each is a plain level value at the boundary, replayed
   through the stock reaction (shockbox damage, wolf poll) or written back
   (Brutus ints), then read back; refusals are decided before any mutation.
2. **The final flight is solo-impossible**: `final_flight_trigger` drops the
   trigger with fewer than two players (`P/zm_prison_sq_final.gsc:386-387`),
   and stage two only turns the trigger on with two players and Arlington
   (`:263-292`). In solo the final quest stops after the audio tour; AL's C5
   (`final_flight_activated`) can only be reached through the devgui
   (`P/zm_alcatraz_sq.gsc:290`).
3. **The plane trip is never saved**: every frame between boarding and the
   first boundary after the reset is covered by AL C7/C8, G and CR C6
   (`plane_is_away` is cleared only by `prep_for_new_quest` at the next
   `start_of_round`, `sq:1332,1404`).
4. **Not saved, named** (§6): docks gates, dryer cycle, nixie code, the
   Blundergat macguffins, spoon/spork, the Retriever/Redeemer upgrade, the
   final quest audio tour, the cells' doors, the gondola location (resumes at
   the roof), the Brutus box alarm odds.
5. **Next measurements** (§8): the three generator panels' `script_string` and
   model at round 1; the soul catcher struct order across two loads; the
   gondola roof power on the device, timed.

## 1. Evidence and notation

`P/` = `artifacts/map-compatibility/source/zm_prison_patch/maps/mp/` (PC x86
decompile of the stock `zm_prison_patch` fast file, gsc-tool 1.6.2.364; the
Android port runs the same compiled scripts, CR §1 "Android parity").
`C/` = `patch_zm/maps/mp/` of the recovered common zone
(`.worktrees/t_8565ac16/artifacts/gsc-sources/source/patch_zm/maps/mp/`,
`_zm.gsc` sha256 `eecd7660…f0ce`, the file CR cites). All findings below are
from the PC decompile; none is measured on a device.

| Artifact | SHA-256 |
|---|---|
| `P/zm_alcatraz_sq.gsc` (2156 lines) | `0ca5459b7b09ab61a6f10ca8289710a43db14ff5f17291b9548cc86c37e541fb` |
| `P/zm_prison_sq_final.gsc` (994) | `220d87cee754fde56d37a2ddf0b32f2da01a64903de92ca2980ace23890f8451` |
| `P/zm_prison_sq_bg.gsc` (284) | `9c70194c94464499ac47f49ce6cdc0ce00512cec07ac477b2d853910d0f2ccd5` |
| `P/zm_prison_sq_fc.gsc` (160) | `9c78b3044d819faced3fb44f72a5d702663ed017d195a1feeca625af990aa13c` |
| `P/zm_prison_sq_wth.gsc` (112) | `68ddc1f22efdebb8f611c8af39a9e9f6e36f72e2f85ba35755b3d869dcb80967` |
| `P/zm_prison_spoon.gsc` (292) | `2e0e9b749ebc6aec3246ca9a3f9d15f5557db4c2755cc856de0756d3332af935` |
| `P/zm_alcatraz_weap_quest.gsc` (643) | `c0b96d2b319ce9f45c01d956b294aa97e00bc20182b62af64b4447480c1d4c6a` |
| `P/zm_alcatraz_travel.gsc` (901) | `75e5506e66651845247265cec75ee0f5d9a1b7ee2824c09ff219d239ef9a63eb` |
| `P/zm_alcatraz_sq_nixie.gsc` (560) | `94f4ae69d585a4d040ffbaf434c228393868e8042f355e9ba6d1ea3d9d829287` |
| `P/zm_alcatraz_classic.gsc` (304) | `e638e5c54d984f3133e4493edf464156c91f6a9acee43b44a8c0bf0679474a6a` |
| `P/zm_prison.gsc` (1249) | `c3a21139ad4aed9e041ba9ca5d7165026f65886cd9c6df90a7bb1fa3d8a07247` |
| `P/zombies/_zm_ai_brutus.gsc` (2731) | `83e312fb0c483a3a0bf757f5e177f23d7601b2deb4e1284f25e602fbe97d67cc` |
| `P/zombies/_zm_afterlife.gsc` (2150) | (AL §1) |
| `P/zombies/_zm_weap_tomahawk.gsc` (631) | (read, lines cited) |

**Where the boundary sits.** `round_think` increments `round_number`
(`C/zombies/_zm.gsc:3508`), notifies `between_round_over` (`:3528`), loops,
and notifies `start_of_round` (`:3460`). The mod captures between the two (CR
§5.2). Any stock thread that wakes on `between_round_over` has already run its
synchronous part; any thread parked on `start_of_round` has not.

## 2. The sidequest state machine, as the source writes it

`start_alcatraz_sidequest` waits `start_zombie_round_logic`
(`P/zm_alcatraz_sq.gsc:89`), then initialises `n_quest_iteration_count = 1`,
`n_plane_fuel_count = 5`, `n_plane_pieces_found = 0`,
`final_flight_activated = 0`, `characters_in_nml = []` (`:93-99`), runs
`setup_key_doors`, `setup_puzzles` (key pulley, dryer, generator, nixie, docks
gate, `:617-624`), `setup_quest_triggers`, and threads the electric chairs,
the plane flight and `track_quest_status_thread` (`:102-130`).
`final_flight_setup` is only armed when `level.gamedifficulty != 0`
(`:107-108`); on easy, stage one, the Blundergat quest and the spoon clean
themselves up (`sq_final:27-31`, `sq_bg:13-17`, `spoon:15-19`).

```
           build plane (CR)          board (sq:1183)       chair (sq:1837)
 P1 ──────────────────────────► ready ───────► away ─────────► bridge ─────► reward
 iter=1, fuel N, fly trig off   fly on        plane_is_away    alive,        bestow:
 (sq:1152-1154)                 fuel==5       characters_in_nml in_nml,      iter+1
                                (sq:1162)     on_a_plane       brutus bridge (sq:1345)
                                                                              │
     ┌────────────────────── start_of_round ── prep_for_new_quest ◄─ ghost ───┘
     ▼                        (sq:1332)        (sq:1358-1405):    (sq:1940-1943)
 P2 iter≥2, fuel spawned F/H/C, fly off until refuelled (sq:1338-1341),
 plane_is_away cleared last (sq:1404) after a story VO (sq:1403)
     iter==4 → quest_completed_thrice (sq:1354-1355) → final quest stage one
```

### 2.1 The plane, its pieces and the workbench

All piece, table and fly-trigger state is CR's (§2.2 there): five shared
pieces in forever-solo (`P/zm_alcatraz_craftables.gsc:76-88`), the
`plane_craftable_trigger` stub, `waittill_crafted("plane")` then the Brutus
lock state build→fly and the fly trigger on (`sq:1152-1154`). Reveals:
cloth by the dryer (`sq:794-797`), steering by key door 5 (`sq:589-604`),
rigging on the nixie elevator (`sq_nixie:22-24`, dropped by the solved
puzzle `:428-450`). Implemented by CR; not changed here.

### 2.2 Fuel and "energy"

The source has no energy meter: the plane is gated by **one integer**,
`level.n_plane_fuel_count`, initialised to 5 (`sq:94`), required to be 5 by
the fly trigger (`sq:1162`), zeroed after each flight (`sq:1497`) and
incremented per fuel can crafted (CR §2.2, `craftables.gsc:694`). The cans
spawn only at `prep_for_new_quest` (`spawn_fuel_tanks`, `sq:1368-1370`).
"Power" on Mob is the shockboxes (AL §5); the plane uses none. Implemented by
CR as the P2 projection (`prison-craft:fuel-cycle-projected`).

### 2.3 The Warden's key, its doors and the cells

* **Key**: piece `quest_key1`, hidden until the pulley box is shocked in
  afterlife (`sq:656-712`, `key_pulley`), side chosen at random
  (`level.is_master_key_west`, `sq:639`); never consumed (CR §2.2).
* **Key doors 1-5**: unitrigger stubs with `master_key_door_opened`
  (`sq:472-532`), opened by `open_custom_door_master_key` (`sq:534-606`).
  **Door 2 is invisible until the generator challenge completes**
  (`key_door_trigger_visibility`, `sq:492`). Replayed by CR (keydoors bits).
* **Generator challenge** (the "warden fence"): three panels
  `generator_panel_1..3`, each with `afterlife_interact_object_think`
  (`sq:1000`), waiting `generator_panel_<n>_afterlife` (`sq:1002`), then
  `n_generator_panels_active++` and model `p6_zm_al_power_station_panels_03`
  (`sq:1007-1008`); the main thread polls every 0.1 s and sets
  `generator_challenge_completed` at 3 (`sq:969-977`), then deletes the fence
  hurt trigger `warden_fence_damage` and sets clientfield `warden_fence_down`
  (`sq:984-987`).
* **Cells**: the intro cell and cells 1-2 are shockbox doors
  (`classic:222-256`): a level notify opens the door (`movex`, `opened = 1`);
  the intro cell also waits `intro_powerup_restored` and then drops an
  infinite powerup (`classic:231-233`). AL names these ids in `others`.
* **Afterlife doors**: three `zombie_door` with `script_noteworthy
  afterlife_door` whose box only reacts to a **player** with lightning hands
  (`P/zm_prison.gsc:1073-1135`, test at `:1117`, no `attacker == level` branch, unlike
  `afterlife_interact_object_think`); the generic door replay opens the door
  but not its box (AL §7).

### 2.4 The bridge and the final flight

* **Bridge trip** (any difficulty): boarding sets `plane_is_away`,
  `characters_in_nml`, `on_a_plane`, links the player to the plane
  (`sq:1183-1211`); the flight thread drives the vehicle through four
  flags (`sq:1407-1498`); at the bridge `spawn_zombies` is cleared for ~15 s
  (`sq:1264-1287`); bridge Brutuses spawn per round while the bridge is
  occupied (`sq:1510-1553`); the electric chair sets
  `plane_trip_to_nml_successful` (`sq:1837`) and sends the player into
  afterlife (`sq:1940-1943`); the reward and the reset follow (§2 diagram).
  `player_death_watcher` re-adds anyone still on the bridge at each
  `start_of_round` (`sq:2102-2114`).
* **Final quest** (not easy): stage one waits `quest_completed_thrice`,
  `spoon_obtained` and `warden_blundergat_obtained` (`sq_final:34-36`), then
  the nixie codes 386-481-101-872 (`:54-65`) and the audio tour
  (`stage_two`, `:234-257`). The final flight trigger
  `plane_fly_afterlife_trigger` then turns on **only with more than one player
  and Arlington present** (`:263-292`), and the trigger handler itself
  refuses fewer than two players (`:384-387`). **In solo the final flight is
  unreachable**; the final battle code (`final_flight_player_thread`,
  `:422-470`) runs only from the devgui (`sq:277-298`).

### 2.5 Wonder-weapon quests

* **Soul catchers** (Hell's Retriever): three structs `wolf_position`, each
  `souls_received` 0..6, `is_eating`, `is_charged` (`weap_quest:31-56`). A
  kill in a wolf's volume feeds it: the first feed notifies
  `first_zombie_killed_in_zone` (the wolf appears, `:285-288`, `:103`), the
  soul counts after ~3 s of eating (`:310-314`). `soul_catcher_check` polls
  0.05 s and charges the wolf at 6 (`:366-381`); `soul_catchers_charged` polls
  1 s and sets the flag at 3 (`:398-411`), which opens the tomahawk room and
  spawns the pickup (`_zm_weap_tomahawk.gsc:448-481`). The pickup grants the
  tomahawk alive (`:520-548`); the **upgraded** one is taken in afterlife
  (`:492-517`).
* **Redeemer upgrade**: per player, 15 tomahawk kills, then a full round on
  the bridge at round ≥ 10 killing only with the tomahawk, then the hellhole,
  then the next `end_of_round` (`weap_quest:471-546`). All state is in
  `self.tomahawk_upgrade_kills`, an ent flag and a parked thread.
* **Blundergat macguffins** (not easy): wait `bouncing_tomahawk_zm_aquired`
  (`sq_bg:38`), spawn the skulls, each shot in afterlife and caught by a
  tomahawk (`:62-129`); all collected → reward pickup (`:161-231`), which sets
  `warden_blundergat_obtained` (`:261`).
* **Spoon / spork** (not easy): bridge visited and wolves charged
  (`spoon:105-108`), poster, zap in afterlife (`:142-153`), tomahawk catch
  (`:161-185`, `spoon_obtained`), tub, 50 Blundersplat kills in the showers
  (`:77-97`), two more tub uses (`:239-271`).
* **`sq_fc`** ("don't move" game over) and **`sq_wth`** (the face on the
  roof): cosmetic; `sq_fc` is invalidated by any input after `al_all_setup`
  (`sq_fc:21-44`), so it is already invalid at any round boundary.

### 2.6 Transport: the gondola

`init_alcatraz_zipline` (`travel:13-98`): gondola at the roof (`:24,28`),
unpowered; it waits either gondola shockbox (`:81`). The roof box opens the
roof doors in place (`:83-87`); the docks box **moves** the gondola to the
docks (`move_gondola(1)`, `:88-91`; 10 s ride `:403`, `location` flips after
the doors and 1 s, `:425-440`). Either way the opposite box is damaged by the
map with `attacker == level` (`:100-112`) and `gondola_initialized` is set
(`:94`), then the move/call triggers start (`:96-97`). After that a ride
costs 750 from the inside, a call costs 0 (`:209`, `:273`).

### 2.7 Brutus at a round boundary

* **Schedule**: `brutus_round_tracker` draws `next_brutus_round = round + 4..6`
  at map init (`_zm_ai_brutus.gsc:757-759`; `init` runs in the gametype init,
  `classic:45`, `brutus:118`); on each `between_round_over` it skips solo rounds
  below 9 (`:768-769`), defers if the whole team is on the bridge
  (`:772-776`), else waits 10-60 s and spawns (`:778-786`). Box alarms also
  spawn him (`:797-830`).
* **Scaling**: `brutus_health_increases` raises `brutus_round_count` once per
  round and sets health `1000 × count`, capped 5000 in solo (`:468-490`). A
  fresh world has 0 (`:76`).
* **Locks**: perk machines, tables, box and the plane ramp (`is_locked`,
  `:1364-1453`; the plane trigger state moves through
  `transfer_plane_trigger`, `:2701`); unlock costs 2000 (`:142-175`).
* **Gates on a boundary**: a live Brutus (`brutus_count > 0`, `:331,407,643`)
  is an AI no row carries; a round-start draw (`next ≤ round`) has already
  begun its 10-60 s wait at the capture (`:765-778` vs `_zm.gsc:3528,3460`).

### 2.8 Afterlife interaction, mechanic by mechanic

| Mechanic | Needs afterlife | Where |
|---|---|---|
| perk, gondola, laundry, tower, cell, docks boxes | yes (lightning hands) or `attacker == level` | `afterlife:1773-1781` |
| afterlife doors (3) | yes, player only | `zm_prison:1115-1135` |
| key pulley | yes | `sq:675` |
| generator panels | yes, or `attacker == level` | `sq:1000`, `afterlife:1773` |
| nixie clue digits | visible only to ghosts | `sq_nixie:46-48` |
| macguffin skulls | shot in afterlife | `sq_bg:74` |
| spoon zap | lightning hands | `spoon:147` |
| upgraded tomahawk pickup | yes | `_zm_weap_tomahawk:494` |
| bridge return | the chair makes the player a ghost | `sq:1940-1943` |
| final flight | every passenger becomes a ghost | `sq_final:432-441` |
| soul catchers, gondola ride, Brutus, fuel, plane build | no | — |

A ghost is never saved (AL G), so every "yes" above is a step that ends before
a savable boundary; its **result** is what the save must carry.

## 3. Boundary observability, mechanic by mechanic

(Short form; the verdict is §4.)

* **Generator**: `n_generator_panels_active` 0-3 and the flag are plain level
  values; the only transient is the 0.1 s poll between the third panel and
  the flag (`sq:969-977`).
* **Soul catchers**: `souls_received` per struct is exact; transients are a
  wolf eating (`is_eating`, ~3+ s), a count of 6 not yet charged (0.05 s
  poll), the level counter or flag not yet caught up (1 s poll).
* **Gondola**: `gondola_initialized`, `gondola_in_motion`, `e_gondola.location`
  and `is_moving`; transients are a ride and the power-up door move (a box lit
  before the flag).
* **Brutus**: three level ints and `brutus_count`.
* **Docks gates**: flags `docks_outer_gate_open`, `docks_inner_gate_open`,
  `docks_gates_remain_open` (`sq:59-62,1083,1131`); replay is a **toggle**
  through the docks panel whose current direction depends on the flags and on
  `docks_gates_remain_open`, which the plane piece pickup sets (CR §2.2).
* **Dryer**: `dryer_stage` clientfield 1-3 and `dryer_cycle_active`
  (`sq:723,750,766,781,791`); the cycle is 30 s of forced zombie teleports
  (`sq:813-845`) with a stale-model consumer at its end (CR §2.3, E3).
* **Nixie**: `a_nixie_tube_solution` is re-randomised on every load
  (`sq_nixie:111-150`); solved state is `nixie_puzzle_completed` plus an
  elevator moved 768 units and a gate rotated (`sq_nixie:428-480`).
* **Macguffins / spoon / Redeemer**: per-entity and per-player fields, parked
  threads and ent flags (`sq_bg:39-56`, `spoon:28-31,246-249`,
  `weap_quest:477-546`).
* **Plane trip**: never at a boundary in a savable state (§0 item 3).

## 4. Verdict: savable cleanly / not savable

| Mechanic | Observable at the boundary | Stock replay primitive | Readback that proves it | Verdict, name |
|---|---|---|---|---|
| Generator overload | yes: count + flag | `panel notify("damage", 1, level)` → stock panel and main threads (`afterlife:1773-1781`, `sq:1002-1012,969-977`) | count == saved, flag ⇔ 3 | **saved**: `quest.generator`; transient → `refuse:prison-quest-in-motion`; panel identity not kept → `prison-quest:generator-panel-order` |
| Soul catchers | yes: three counts | write `souls_received` + stock first-feed notify; stock polls charge and flag (`weap_quest:285-288,366-411`) | counts, `is_charged`, level counter, flag | **saved**: `quest.wolves`; eating/poll pending → `refuse:prison-quest-in-motion`; all charged → `prison-quest:tomahawk-pickup-again` |
| Gondola power | yes | roof box `notify("damage", 1, level)` (`travel:81-94`, the map's own call `:109`) | `gondola_initialized`, location roof | **saved**: `quest.gondola`; ride/power-up → `refuse:prison-quest-in-motion`; docks → `prison:gondola-docks-resumed-at-roof` |
| Brutus schedule + scaling | yes: three ints, live count | none exists: written back (precedent: AL's iteration) | the three ints | **saved**: `quest.brutus`; Brutus alive → `refuse:prison-brutus-alive`; draw for the saved round → `prison:brutus-round-deferred` |
| Plane build, key, key doors, fuel | yes | CR | CR | saved by CR (`prison.world.craft`) |
| Perk boxes, trip iteration | yes | AL | AL | saved by AL (`prison.world.perk`) |
| Plane trip / bridge | no state between boarding and the reset is savable | — | — | refused: AL C7/C8, G, CR C6 |
| Final flight | unreachable in solo (`sq_final:384-387`) | — | — | refused if ever reached: AL C5 `refuse:prison-final-flight` |
| Final quest stage one/two | flags + parked threads + nixie codes | none (the nixie input is re-generated per load) | — | **not saved**: `refuse:prison-quest:quest_completed_thrice` (AL, at iteration ≥ 4) |
| Docks gates | yes (flags) | docks panel damage is a toggle whose direction depends on CR's plane pickups | flags | **not saved**: named via AL `prison:shockbox-unreplayed:cable_puzzle_gate_afterlife` when lit; `map-private-state-unobserved` otherwise |
| Dryer cycle / cloth reveal | yes | re-running the dryer hits a stale model (CR E3) | — | not saved: CR `prison-craft:reveal-not-replayed:cloth`, `prison-craft:dryer-rerun-hazard` |
| Nixie / rigging reveal | flags | none (solution re-randomised) | — | not saved: CR `prison-craft:reveal-not-replayed:rigging` |
| Cells (intro, 1, 2) | box model, `door.opened` | box damage would work (`classic:236-256`) | `opened` | **not saved**: a fresh world re-drops the three cell powerups at load (`classic:70,167-185`) behind the closed doors (grab check `classic:187-219`); replaying a door would hand the saved run a free re-grab of a powerup it may have taken. Kept behind the stock gate → AL `prison:shockbox-unreplayed:<cell>` |
| Afterlife doors' boxes | box model | none: player-only damage (`zm_prison:1117`) | — | not saved: AL §7 |
| Tomahawk held | weapon | map-owned offhand | — | not granted: offhand named omission; the room reopens with the wolves (`prison-quest:tomahawk-pickup-again`) |
| Redeemer progress | per-player fields + parked thread | none | — | not saved: `map-private-state-unobserved:zm_prison` |
| Blundergat macguffins | spawned models after a level notify | none | — | not saved: `map-private-state-unobserved:zm_prison` |
| Spoon / spork progress | flags + player fields + threads | none | — | not saved; the melee weapon itself is the core's `melee` row |
| Brutus locks | `is_locked` per stub | none | — | perk locks named: AL `prison:brutus-lock:<perk>`; the table lock is still not emitted (mod/README.md "Named omission deferred", SPEC §5.5 "Deferred") |
| Brutus box-alarm odds | two level ints (`brutus.gsc:802-827`) | — | — | not saved (minor, not named) |
| `sq_fc`, `sq_wth` | — | — | — | cosmetic, not saved |

## 5. Implementation (prison.world v2, `quest`)

### 5.1 Format

`mod/_savequit_prison_format.gsc` (builder `build_quest`, strict parser
`parse_quest`), carried by `mod/_savequit_prison_world.gsc` v2:

```json
"power": { "model": "prison.world", "version": 2,
  "data": { "perk": {…AL…}, "craft": {…CR…},
            "quest": { "generator": 0, "wolves": "000", "gondola": 0,
                       "brutus": [0, 0, 5] } } }
```

* `generator` 0-3; `wolves` three digits 0-6 in `level.soul_catchers` order;
  `gondola` 0 unpowered, 1 roof, 2 docks; `brutus` `[round_count,
  last_spawn_round, next_round]` with `count == 0 ⇔ last == 0`,
  `last ≤ saved round`, `next ≥ 1`.
* Version rule: the shape changed, so the version is 2. v1 `{perk, craft}`
  and the pre-merge v1 `{craft}` stay readable; a v1 world resumes without
  the part and names `prison-quest:save-predates-quest`. Version 3, 0 or a
  string is `craft-bad-shape:prison.world version`; v2 without `quest` is
  `… data keys`. The `power` row text is unchanged (no fingerprint change).
* Size: the part adds 67 bytes (`"quest":{"generator":0,"wolves":"000","gondola":0,"brutus":[0,0,5]}`,
  measured with `wc -c`) to the `power` envelope.

### 5.2 Capture (after AL C5, C7, C8, C10; before the generic rows)

| Name | Rule |
|---|---|
| `refuse:prison-quest-unobservable` | generator count/flag/panels, wolf set (≠ 3) or fields, wolf counter/flag, gondola location/flags/boxes, Brutus tracker or ints unreadable |
| `refuse:prison-brutus-alive` | `level.brutus_count > 0` |
| `refuse:prison-quest-in-motion` | generator flag ≠ (count == 3); a wolf eating, a count of 6 uncharged, the counter or flag behind; gondola riding, `is_moving`, or a gondola box lit before `gondola_initialized` |

### 5.3 Restore

Planning (read-only, `plan_world` after the craft plan):
`refuse:prison-quest-bad-shape` (strict parser) and
`refuse:prison-quest-live-not-fresh` (live generator, wolves, gondola or
Brutus already moved, or the Brutus tracker not running). Named omissions:
`prison-quest:save-predates-quest`, `prison-quest:generator-panel-order`
(1-2 panels: the first n panels are lit), `prison-quest:tomahawk-pickup-again`,
`prison:gondola-docks-resumed-at-roof`, `prison:brutus-round-deferred`. On a
v2 world the machines planner stops naming the two gondola boxes (the quest
part owns them); on v1 it still names them.

Replay (Mob power slot, after the perk boxes and the craftables, irreversible):
generator panels 1..n (0.1 s apart, +0.2 s for the flag), wolves (count +
notify, 0.1 s for the charge, +1.1 s for the level flag), gondola (roof box,
≤ 3 s for the flag), Brutus (three writes). Any readback mismatch is terminal
`restore: prison quest readback (<detail>)`. Files:
`_savequit_prison_quest.gsc` (part, generator, wolves, order),
`_savequit_prison_transport.gsc` (gondola), `_savequit_prison_brutus.gsc`
(Brutus), all bundled in `sq_maps`. No qualified `maps\mp\zm_prison_*` call,
no `getfunction`.

## 6. What Mob still does not save, and why

1. **Docks gates**: the panel is a toggle (`sq:1053-1093`) whose effect
   depends on `docks_gates_remain_open`, which CR's plane-piece replay can
   set; replaying it needs the toggle order proven against CR's order.
2. **Final quest** (nixie codes, audio tour): the nixie input is regenerated
   per load and the stage threads are parked on level notifies; the final
   flight itself is solo-unreachable.
3. **Blundergat macguffins, spoon/spork, Redeemer**: per-entity models and
   per-player threads with no stock re-entry point; the tomahawk itself is a
   map-owned offhand.
4. **Cells and the intro cell**: replayable by box damage, but a fresh world
   re-drops their powerups at load (`classic:70,167-185`); opening the doors
   would hand back a powerup the run may already have taken.
5. **Gondola at the docks**: resumes at the roof (the docks box would cost an
   11 s ride inside the restore).
6. **Brutus box-alarm odds and locks**: the odds are minor; the perk locks
   are named, the table lock is still not emitted (SPEC §5.5 "Deferred").

## 7. Tests (offline, `tools/lib/prison_quest_tests.py`)

Fixture: `prisonQuestWorld` in `tools/lib/gsc_offline.js` (the panels and
their stock threads, the three wolves and their polls, the gondola and its
boxes, the Brutus ints; each with a `stuck` knob that drops the stock
reaction). 34 tests: one round-trip per field (format and live capture →
restore), one refusal per rule (format rules, each capture name, each restore
name, each readback as terminal), v1 compatibility, and six mutants that must
change the outcome (a save written, a mutation reached, a soft resume).

## 8. Next three experiments (runnable, no write until a run card plans them)

1. **E-Q1 generator panels on the device** (Android, then PC): a lab script
   at round 1 logs, for `generator_panel_1..3`, `script_string`, `script_int`
   and `model`, and `level.afterlife_interact_dist`; then
   `panel notify("damage", 1, level)` on panel 1 and logs
   `n_generator_panels_active` after 0.2 s. Expected:
   `generator_panel_<n>_afterlife`, a model other than `…_03`, count 1. A
   different `script_string` keeps the readback terminal (the plan should then
   refuse instead: add it to `live_error`).
2. **E-Q2 soul catcher order and replay**: load Mob twice, log
   `level.soul_catchers[i].script_noteworthy` for i = 0..2; on the second load
   set `souls_received = 6` on wolf 0 and notify `first_zombie_killed_in_zone`,
   then log `is_charged`, `level.soul_catchers_charged` after 0.2 s and the
   wolf clientfield sequence. Expected: same order both loads, charged, the
   intro then outro clientfields (`weap_quest:119-147`).
3. **E-Q3 gondola roof power, timed**: in a fresh Mob world call the roof box
   with `notify("damage", 1, level)` and log the time to
   `gondola_initialized`, both box models and whether the call triggers show
   their hint. Expected: ≤ 1.5 s, both boxes `_on`, call trigger usable.

## Verified (artifact cited)

The state machine of §2 and every line cited there; the solo impossibility
of the final flight (`sq_final:263-292,384-387`); the boundary position
between `between_round_over` and `start_of_round` (`C/_zm.gsc:3508-3528,3460`);
the offline behaviour of §5 (`python3 tools/test_roundtrip`, 1096 tests OK of which 34 quest tests
plus the updated prison and craft suites, and `bash tools/build_mod.sh
--compile-gsc`, both green on this branch).

## Unverified

* U1. The generator panels' `script_string` is `generator_panel_<n>_afterlife`
  and their initial model is not `…_03` (inferred from `sq:1001-1008` and the
  hint branch `afterlife:1751`; mapents not re-read here) → E-Q1.
* U2. `level.soul_catchers` keeps the same order across loads (it is a
  `getstructarray` of the same BSP, `weap_quest:31-37`) → E-Q2.
* U3. A struct receives `notify` and wakes its waiter as an entity would
  (the stock waits on the struct, `weap_quest:103`) → E-Q2.
* U4. The roof power completes in about 1 s on the device (door moves of
  0.5 s, `travel:532-552`) → E-Q3.
* U5. Whether the player's original grab of a cell powerup is observable at
  the boundary (the powerups are infinite drops, `classic:258-268`; their
  pickup was not traced), which a future cell replay would need.
* U6. A Brutus that survives the round end keeps `brutus_count > 0` at the
  boundary (`:331,407,643` read; whether the round can end with him alive is
  not traced) — the refusal is safe either way.
* U7. Whether the core's start-of-round path ever notifies
  `between_round_over` before the resumed round (if it did, a deferred Brutus
  draw would spawn in the resumed round, and `prison:brutus-round-deferred`
  would be pessimistic).
