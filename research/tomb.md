# Origins (zm_tomb): save points, staffs, generators, device probe

Origins design and evidence: what the shipped code saves and refuses, the staff design (phase S2), the generator and staff design (phase S1), and the E1-E7 device probe protocol.

This file merges former standalone research documents, one part each. Section numbers carry the part letter (`§B.3` is section 3 of part B); a bare `§n` inside a part refers to that part. Short aliases defined in a part preamble (for example **AF**, **AL**) keep pointing at the part they name.

| Part | Former file | Subject |
|---|---|---|
| A | `tomb-save-points.md` | Origins (`zm_tomb`): save points, what is saved, what is refused |
| B | `tomb-staffs-s2.md` | Origins (`zm_tomb`) staffs, phase S2: pieces, craft, held, charger, upgraded |
| C | `tomb-generators-staffs.md` | Origins (`zm_tomb`): capture and replay design for the six generators and the staffs |
| D | `tomb-device-probe.md` | Origins: probe E1-E7, fixtures and a nine-launch protocol |

## Part A: Origins (`zm_tomb`): save points, what is saved, what is refused


Owner: task t_e05f45cf. Supersedes the staff refusal R8 of
`research/tomb.md` §C.3.2. Stage design and stock analysis:
`research/tomb.md` (part B) (§2 stages, §3 one-shot threads, §6-§8 owner,
charger, ammo, §11 payload); this file is the map of the state as the shipped
code treats it, and the answer to "where can a solo Origins run be saved".

Sources: `O/` = `artifacts/map-compatibility/source/zm_tomb_patch/maps/mp/`,
`OZ/` = `O/zombies/`, `C/` = the recovered `common_scripts/utility.gsc`
(`artifacts/pc-round-source-recovered/source/patch_zm/`). All findings are
from the decompiled PC scripts (32-bit T6); the Android guest runs the same
`zm_tomb_patch` GSC. Code: `mod/_savequit_tomb*.gsc`. Tests (offline, no game):
`tools/lib/tomb_tests.py`, `tools/lib/tomb_staffs_tests.py` on the stock model
`tools/lib/tomb_staffs_fixture.js`.

### A.1 Short answer

A solo Origins run can be saved at any round boundary where nothing is
**moving**: no generator mid-capture or under recapture, no Panzer alive or
pending, no staff piece in flight, no craft hold, no staff between two stock
ticks, no door/portal/teleport animation, no disc rotating, and the Easter egg
not past its two automatic steps. Everything else a normal run produces is
captured in `tomb.world` v2 and replayed through stock channels with a named
readback:

* the six generators, the `lost` achievement guard, the Panzer cadence;
* the six records, the gramophone (held / at the door / at a portal), the
  chamber door, the chamber zone, the four crypt discs;
* **all four elemental staffs**, every stage from "pieces in the world" to
  "upgraded staff back on its pedestal": parts, gems, plinths, craft, puzzle
  milestones, charger souls, upgraded pickup, refill, held staff and its ammo,
  the ammo bookkeeping of a staff not in hand, the revive staff, the water
  dig odds.

The price: what a staff save costs at resume is time (stock pickups and
charger ticks, about 2 s per upgraded staff offline), re-incremented
persistent stats, and a few named visual/thread-local residuals (§5). What is
still refused or not restored is listed in §6.

### A.2 Payload (`tomb.world` v2, unchanged shape)

`staffs.e[4]` (fire, air, lightning, water) rows of 10 or 12 integers:
`[stage, q, parts, gem, tp, charges, base_clip, base_stock, up_clip, up_stock(,
revive_clip, revive_stock)]`. `staffs.r` stays `[]` (a revealed part is
refused, §4). `staffs.i` = water `num_misses` in stock array order lower,
middle, upper. No version bump: the v2 shape already declared these fields
(`_savequit_tomb_format.gsc`); the first v2 captures wrote zero rows, which
parse as "no staff progress" and replay as before. v1 stays readable.

New parser rules (each a named `invalid tomb.world ...` error, tested in
`TombStaffFormatTests`): stage ≥1 needs parts 26 and gem 2; stage ≥3 needs
q = 3 and the chamber door open; stage 3 has < 20 charges, stage ≥4 has ≥ 20;
stage 6/7 carry the revive pair (12 slots), stage < 4 never; a held gem
needs its plinth raised; a crafted gem needs stage ≥1; one held gem; one
held staff.

### A.3 Mechanics, one by one

Columns: **stock carrier** (where the state lives) / **at the boundary** /
**replay primitive** / **readback** / **otherwise**.

#### A.3.1 Staff parts (3 per element, 12 total)

* Carrier: piece stubs of `elemental_staff_<e>` (`O/zm_tomb_craftables.gsc:222-326`),
  `piecespawn.in_shared_inventory` (carried, shared) and `.crafted`
  (`OZ/_zm_craftables.gsc:1286-1315`); world clientfield
  `piece_staff_zm_<u|m|l>staff_<e>`.
* Boundary: stable once taken or still at spawn. Revealed but untaken
  (Panzer drop `canmove` `O/zm_tomb_main_quest.gsc:624-644`, biplane drop
  back home `:747-749`, dug water part `:872-886`) is stable but **refused**
  (`tomb-staff-part-revealed:<e>`): the player picks it up first.
* Replay: `player_take_piece` (`OZ/_zm_craftables.gsc:667-703`) via getfunction,
  after waking or disarming the part's one-shot thread:
  fire lower `level notify("mechz_killed", origin)` (:624-644, the thread
  otherwise dereferences a deleted model on the next real Panzer kill);
  fire middle a ghosted `tag_origin` sentinel model where the biplane thread
  will `show`/`movez` (:696-751); fire upper the `church_capture` box renamed
  while `zone_captured_by_player` reaches the thread (:782-816), so it finds no
  box and never rewards twice; water `arrayremovevalue(level.ice_staff_pieces)`
  after the dig index exists (:888-903).
* Readback: the capture classifier itself (`_savequit_tomb_staffs::parts_of`).
* Church special case: a fire upper part waiting in the church box is world
  state **while the church generator is held**: the generator replay's
  `set_player_controlled_zone` notifies `zone_captured_by_player`
  (`O/zm_tomb_capture_zones.gsc:1362-1365`, `:1425`) and the thread fills the
  same box again. A reward left in the box of a church lost since is refused.

#### A.3.2 Gems (1 per element) and plinths

* Carrier: gem piece (not shared): `player.current_craftable_piece`
  (`OZ:696-700`), `.crafted`; plinth entity `crystal_plinth<n>` height vs
  `v_start` (`main_quest:557-576`).
* Boundary: on its plinth, held, or crafted. A gem dropped elsewhere (down,
  `player_drop_piece` `OZ:648-665`) is refused `tomb-staff-gem-dropped:<e>`.
* Replay: `level notify("player_teleported", player, n)` raises the plinth
  (:567-576), then `player_take_piece`. Held gem taken last.
* Residual: `tomb-gem-lookat` (raised plinth, gem untaken: the look-at loop
  :581-592 is not forced).

#### A.3.3 Workbench (craft)

* Carrier: `level.craftables_crafted["elemental_staff_<e>"]`,
  `level.n_staffs_crafted`, `staff_fullycrafted` with its `inused` guard
  (`craftables:776-798`), pedestal model `craftable_staff_<e>_zm`.
* Boundary: crafted or not; a craft hold in progress (`crafting`,
  `OZ:1317-1332`) is refused `tomb-staff-crafting:<e>`.
* Replay: stock `player_craft` (`OZ:1461-1541`) on the pedestal
  craftablespawn, which runs `onfullycrafted` once.
* Readback: stage ≥ 1 by the classifier.

#### A.3.4 Staff upgrade: milestones, charger, upgraded staff ("the current step")

"The current step" of an upgrade is the pair (q, stage) plus the charger's
soul count:

| stage | meaning | carrier |
|---|---|---|
| 0 | pieces | not crafted |
| 1 | on pedestal | crafted, not held/inserted/charged |
| 2 | base staff held | primaries, `s.e_owner` |
| 3 | base staff in charger, collecting souls | `charger.is_inserted`, `charges_received` 0-19 |
| 4 | charged, upgraded staff waiting on the charger | `is_charged`, `is_inserted`, no `upgrade.owner` |
| 5 | upgraded staff held (+ `staff_revive_zm`, staff melee) | primaries |
| 6 | upgraded staff in the charger for a refill | `is_charged`, `is_inserted`, `upgrade.owner` |
| 7 | upgraded staff back on its pedestal | `is_charged`, `staff_<e>_zm_enabled` |

`q`: 1 `<p>_puzzle_1_complete`, 2 `<p>_puzzle_2_complete`, 3
`staff_<e>_zm_upgrade_unlocked` (`quest_<x>.gsc:14-17`, `quest_crypt.gsc:17-20`);
the progress **inside** a puzzle is thread-local and not saved.

* Replay (`_savequit_tomb_staffs_charger.gsc`), every step through a stock body:
  flags in order (the quest threads advance, the unlock runs
  `place_staff_in_charger`, `main_quest:419-429`, `:965-979`); stage ≥2 the
  pedestal claim of `tomb_check_crafted_weapon_persistence`
  (`craftables:1147-1166`: `track_crafted_staff_trigger`,
  `track_staff_weapon_respawn`, `set_player_staff`); stage ≥3 the charger
  unitrigger notified like a use (`waittill_staff_inserted` :1007-1041) then
  `charges_received` = saved; stage ≥4 the stock `staff_charger_check` tick
  charges it (:1111-1137, `spawn_upgraded_staff_triggers` :1162-1188); stage ≥5
  the upgraded pickup stub notified (`watch_for_player_pickup_staff`
  :479-518), stage 6 the refill stub, stage 7 the staff taken back so both
  respawn loops end and re-enable the pedestal (`craftables:1303-1330`).
  Other primaries are parked during a pass-through pickup (stage 6/7):
  the stock pickup takes the current weapon when the limit is full (:490-499).
* Readback: the classifier row equals the saved row
  (`origins: tomb-staff-readback:<e>:<field>`, terminal after mutation).
* Refused transients: `tomb-staff-charge-tick:<e>` (≥20 souls, 0.5-1.5 s
  before `is_charged`), `tomb-staff-in-transit:<e>` (a dropped staff whose
  0.5 s respawn loop has not ended, or an upgraded staff that left the player
  before the loop wrote its revive bookkeeping), `tomb-staff-alt-mode:<e>`
  (`staff_<e>_upgraded2_zm` in hand), `tomb-staff-held-twice`.
* Residuals: `tomb-crypt-orb-reshoot` (q=2), `tomb-crypt-orb-visual` (q=3),
  `tomb-refill-soul-lost` (stage 6), `tomb-puzzle-partial-reset`.

#### A.3.5 Held staff and ammo

* Carrier: live weapon ammo; for a staff not in hand `s.prev_ammo_*`,
  `s.upgrade.prev_ammo_*`, `s.upgrade.revive_ammo_*`, written every 0.5 s by
  `track_staff_weapon_respawn` (`craftables:1261-1285`) and handed out by the
  pedestal and the charger.
* Replay: the staff slots leave the core's raw weapon replay (`strip`) and come
  back through the stock pickups; ammo revive first, staff last; the
  bookkeeping fields written to the saved values. The core weapon readback
  sees them again (`unstrip`).
* Plan-time refusal: `tomb-staff-loadout-mismatch:<id>` when the saved weapon
  slots and the staff rows disagree (a staff in the loadout the rows do not
  put in hand, different ammo, a staff melee without its upgraded staff).
  This also closes the generic-core defect of a raw `giveweapon` staff.

#### A.3.6 Water dig odds

`num_misses` of the three water parts (`main_quest:842-864`); the village part
starts at 2 (:902). Saved in `staffs.i`, written back only when > 0 (0 is the
stock start). Readback `water:misses`.

#### A.3.7 Gramophone, records, chamber door, portals, crypt discs

Shipped before this task (`_savequit_tomb_world.gsc`, design s2 §4): six record
bits, gramophone code (world / held / door / portal n), door, chamber zone,
discs. Transients refused: `tomb-chamber-door-opening`,
`tomb-portal-building:<n>`, `tomb-player-teleporting`,
`tomb-gramophone-placement`, `tomb-disc-rotating`. Residual
`tomb-record-respawn` (untaken records re-roll at load, `craftables:17-35`).

#### A.3.8 Generators and Panzer cadence

Shipped (S1): six generators replayed through `set_player_controlled_area`
(`O/zm_tomb_capture_zones.gsc:1362`); refusals R1-R7, R11. Panzer: entity and
armed spawn refused (`tomb-mechz-alive`, `tomb-mechz-pending`), cadence
`level.next_mechz_round` / `level.mechz_round_count` restored
(`OZ/_zm_ai_mechz.gsc:346-384`); residuals `tomb-recapture-schedule-reset`,
`tomb-mechz-schedule-unread`.

#### A.3.9 Tank

* Carrier: `level.vh_tank` ent flags `tank_moving`, `tank_activated`,
  `tank_cooldown` (`O/zm_tomb_tank.gsc:248-250`), `str_location_current`
  (:594, :622), a vehicle on a node path (`follow_path` :750).
* Not saved. A moving tank cannot be put back on its path by any stock call
  short of riding it; the resumed map starts the tank at its stock station.
  Covered by the generic `map-private-state-unobserved:zm_tomb` warning.
  No refusal: a tank in motion at the boundary just restarts at the station.

#### A.3.10 Giant robots and Odyssey (robot heads)

* Carrier: `robot_cycling` (`O/zm_tomb_giant_robot.gsc:177-252`), random
  robot choice each cycle, `three_robot_round` flag (round % 4), a player
  inside a head (`robot_head_entered`).
* Not saved: the cycle is a random walk restarted at load; a player inside a
  head at the boundary is position state the core restores to the saved
  origin only. Same generic warning. The EE use of the heads is refused (3.13).

#### A.3.11 Buildables: shield, Maxis drone, gramophone table

`tomb_shield_zm`, `equip_dieseldrone_zm`, gramophone craftables
(`O/zm_tomb_craftables.gsc:48-53`) use the shared `_zm_craftables` layer.
Origins has no craft rows yet (`_savequit_craft_rows.gsc` holds Mob only), so
the generic plan names each `craftable:<name>` unsupported and retains it
(`_savequit_generic.gsc` `plan_payloads`): parts and builds of these are lost
at resume, the next capture carries the payload forward. A shield in hand is a
core equipment slot. Follow-up: Origins rows in the craft layer.

#### A.3.12 G-Strike (`beacon_zm`) and challenge rewards

The G-Strike is a tactical offhand; `_savequit_offhand.gsc` routes it as
map-owned (not restored). Challenge box rewards (`O/zm_tomb_challenges.gsc`:
`reward_beacon` :357, `reward_one_inch_punch` :325, double tap :290, packed
weapon :189) are per-player stats/flags read at the box; not saved. Not
refused: the player keeps the stats-backed unlocks only where the stock
re-derives them from persistent stats (unverified, §8).

#### A.3.13 Easter egg counter

`level.n_ee_robot_staffs_planted` (`O/zm_tomb_ee_main.gsc:73`) and the stage
name. Steps 1-2 are automatic (`ee_all_staffs_crafted` /
`ee_all_staffs_upgraded`, raised by the craft and charge replays themselves);
anything past them is refused `tomb-ee-progress` (R10).

### A.4 Capture refusals (complete list, staff lane)

| Label | Signal | Window |
|---|---|---|
| `tomb-staffs-unreadable:<detail>` | registry incomplete (struct, pieces, spawn, ledger, charger, weapname, plinth, piece, biplane) | load only |
| `tomb-staff-piece-in-flight:fire` | biplane `e_fx` | 5 s |
| `tomb-staff-crafting:<e>` | craft hold | 3 s |
| `tomb-staff-charge-tick:<e>` | ≥ 20 souls, not yet charged | ≤ 1.5 s |
| `tomb-staff-in-transit:<e>` | staff between two respawn ticks | ≤ 0.5 s |
| `tomb-staff-part-revealed:<e>` | part out of its spawn, not taken | until picked up |
| `tomb-staff-gem-dropped:<e>` | gem off its plinth after a down | until picked up |
| `tomb-staff-alt-mode:<e>` | `staff_<e>_upgraded2_zm` in hand | until switched |
| `tomb-staff-held-twice` | two staffs in hand | impossible in stock |

Resume refusals before any mutation: `tomb-staff-part-revealed`,
`tomb-staff-loadout-mismatch:<id>`, `tomb-staffs-not-ready:<fn|pedestal|church_capture|ice_staff_pieces>`,
`tomb-replay-world-not-fresh:staff…`.

### A.5 Named residuals (save accepted, listed in the report)

`tomb-gem-lookat`, `tomb-crypt-orb-reshoot`, `tomb-crypt-orb-visual`,
`tomb-refill-soul-lost`, `tomb-biplane-reflight`, `tomb-puzzle-partial-reset`,
`tomb-stat-reincrement`, `tomb-record-respawn`, `tomb-recapture-schedule-reset`,
`tomb-mechz-schedule-unread`, `map-private-state-unobserved:zm_tomb`.

### A.6 What Origins still cannot save

1. Easter egg past step 2 (planted staffs, robot-head steps, Maxis drone
   steps): refused `tomb-ee-progress`.
2. Shield, Maxis drone and gramophone-table builds: not restored (retained).
3. Tank position/state, giant robot cycle: not restored (restart at stock).
4. G-Strike charges and challenge-box per-player rewards: not restored.
5. Progress inside a staff puzzle (partial fire cauldron souls, partial ice
   tiles, partial air/elec rings): reset (`tomb-puzzle-partial-reset`).
6. A revealed but untaken staff part or a dropped gem: refused until picked up.
7. Mid-animation states (door, portal, teleport, disc, biplane flight,
   charge tick, staff transit): refused for their few seconds.

### A.7 Next experiments (device, runnable)

1. **E5 neutralisers (Android)**: hand-built save with fire lower + middle
   taken, fire upper taken with church held, two water parts taken; resume,
   play to round N+2, kill a Panzer. Expect: no part reappears, no church box
   reward, one biplane pass, no script error in `t6requiem_log.txt`.
2. **E4 timeline + upgraded pickup (PC then Android)**: save with fire stage 5,
   air stage 6, lightning stage 7; resume and log each replay step time, the
   readback, `staff_revive_zm` ammo and melee. Expect < 30 s, readback OK.
3. **E7 alt mode list**: hold an upgraded staff in alternate fire, log
   `getweaponslistprimaries()` / `hasweapon("staff_<e>_upgraded2_zm")` to
   confirm or lift `tomb-staff-alt-mode` and settle E3 (revive ammo pool).

### A.8 Unverified

* All replay timings and the stub `notify("trigger", player)` path to the tomb
  unitriggers are from the decompiled bodies and the offline model, not from a
  device run.
* E3: whether the revive staff and the upgraded staff share an ammo pool.
* E7: the alternate-mode weapon name reported by the engine.
* That the church box `str_location` rename is not observed by any other
  thread during its 0.25 s window (only `main_quest:799` waits on
  `zone_captured_by_player` in the decompiled tree).
* Whether challenge rewards re-derive from persistent stats at load (§3.12).

## Part B: Origins (`zm_tomb`) staffs, phase S2: pieces, craft, held, charger, upgraded


Owner: researcher, task t_1426f1e7. Date: 2026-11-11. Read-only work: decompiled
PC sources, the OAT weapon dump of the S1 task, one new OAT `mapents` dump into
the researcher scratch dir. No game launch, no device access, no `mod/` change.

This file owns the Origins staff design **after** phase S1. It replaces
[tomb.md](tomb.md) §C.5 (staff table, S1
pristine predicate, S2 prerequisites), the staff rows R8/R9/R10 of its §3.2 and
the `"pristine"` literal of its §3.1/§6. Everything else of that document
(generators, R1-R7, R11, §4 generator replay) stays valid and is not copied.
It also supersedes the "Wonder weapons / quests" and the gramophone part of the
"Position / spawn" rows of [stock-maps.md](stock-maps.md#part-b-stock-bo2-compatibility-beyond-green-run) §Origins.
The "Map-owned state" entry of [notes/BACKLOG.md](../notes/BACKLOG.md)
(§"Deferred by the capture task") remains the home of what §12 leaves out.

### Sources

| Key | Artifact | Identity |
|---|---|---|
| `O/` | `artifacts/map-compatibility/source/zm_tomb_patch/maps/mp/` (gsc-tool decompilation, PC `zm_tomb_patch.ff`) | same tree as S1 |
| `OZ/` | `O/zombies/` (map-shipped `_zm_craftables`, staff weapons) | same tree as S1 |
| `C/` | `artifacts/map-compatibility/source/zm_transit_dr_patch/maps/mp/zombies/` (common `_zm_unitrigger`, `_zm_weapons`) | |
| `W/` | OAT dump of `zm_tomb.ff` weapons (scratch `tombff/out/weapons/`) | `staff_revive_zm` `0bc33b06…`, `staff_fire_zm` `d071854b…`, `staff_fire_upgraded_zm` `8ba16542…` |
| `E/` | `zm_tomb.d3dbsp.ents`, `Unlinker --include-assets mapents zone/all/zm_tomb.ff` (OAT 0.34.0, scratch `tomb-ents/`) | ents sha256 `3085e6c9c263fac2…69de9`; FF `663c2f6e…d0b5` (= device FF, S1 §Sources) |
| `M/` | this worktree's `mod/` at `270f7c9` | |

All `O/`, `OZ/`, `C/` lines are **PC x86 bytecode decompilations**. The device
runs the same FF bytes (S1 §Sources, adb `sha256sum`); identical guest VM
semantics stay Unverified as for every map.

---

### Executive summary (five lines)

1. **Every staff state a solo player reaches is replayable** except a running
   transient or the Easter egg past its automatic steps: 4 staffs x 8 stages
   (pieces, crafted, base held, base charging, upgraded waiting, upgraded held,
   upgraded refilling, upgraded back on its pedestal), plus records, chamber door,
   gramophone, portals, puzzle milestones and crypt discs; 6 transient refusals
   and 2 non-transient ones (EE planted staffs, gramophone table) remain (§12).
2. **Nothing requires `replacefunc`.** The six one-shot threads are woken by
   the event they wait for (`mechz_killed`, `zone_captured_by_player`,
   `player_teleported`), defused by a GSC array edit (ice), or fed a sentinel
   model (biplane). `replacefunc` stays unmeasured on the guest (RECON
   "replacefunc on the Android guest", probe `tools/probe/android-replacefunc`
   never produced a value) and could not reach an already running thread anyway.
3. Replay goes through **stock channels**: `player_take_piece`, `player_craft`,
   one direct `onfullycrafted` call (idempotent by its own `inused` guard), the
   stock unitrigger forwarding (`stub notify("trigger", player)`,
   `zm_tomb_utility.gsc:863-864`) for door, charger insertion and upgraded pickup,
   and the stock `staff_charger_check` tick for the charge. The upgraded pickup
   path gives `staff_revive_zm` in the same script block as the weapon
   (`main_quest:504-515`), so `watch_staff_usage` never sees a staff without it.
4. **S1 was wrong on ammo**: only upgraded fire/air/water and `staff_revive_zm`
   share `ammoName`/`clipName` `staff_gun`; lightning uses `staff_lightning`, base
   air/water have their own pools (`W/`). Writing order: revive first, staff last.
5. **Measure on the device before code** (§14): runtime-error tolerance and
   `notify("trigger")` driving on tomb stubs, shared-pool semantics of `staff_gun`,
   `getweaponslistprimaries` contents with an upgraded staff (item, alt modes),
   payload size against the 2048-byte cap, and E1/E2 of S1.

---

### B.1 Corrections to S1 found by this audit

| S1 claim | Correction | Evidence |
|---|---|---|
| "base, upgraded and revive staffs share `ammoName staff_gun`" (§5.1, §10 Unverified) | Per weapon `ammoName`/`clipName`: `staff_fire_zm` staff_gun; `staff_air_zm` staff_air; `staff_lightning_zm` and `staff_lightning_upgraded_zm` staff_lightning; `staff_water_zm` staff_water; `staff_{fire,air,water}_upgraded_zm`, their `upgraded2` alt modes and `staff_revive_zm` staff_gun. All `sharedAmmo 0`. | `W/` files, fields `ammoName`, `clipName` |
| R10 refuses on flag `ee_all_staffs_crafted` | That flag is set by crafting the 4th staff (`craftables:789-792`); `n_ee_step` becomes 1 by itself once `ee_all_staffs_crafted` and `all_zones_captured` hold (`O/zm_tomb_ee_main.gsc:79-81`), and step 1 completes by itself on `ee_all_staffs_upgraded` (`ee_main_step_1.gsc:24-26`). Refusing them refuses normal play. | cited lines |
| R9 refuses any record, `gramophone_placed`, `chamber_entrance_opened` | All replayable (§4) | §4 |
| "staffs: pristine or refuse" | Replaced by the `staffs` object (§11) | §11 |
| Plain pieces hold one at a time | Staff parts and records are **shared** (`is_shared = 1`, 15th argument of `generate_zombie_craftable_piece`, `craftables:225-227,241-243,260-262,276-278,713`); only the four gems are not (`craftables:224,240,259,275`, `is_shared = 0`) | §10 |

Base staffs' `prev_ammo_clip/stock` are initialised from the **last upgraded
staff of the loop** (`staff_upgraded` leaks out of the foreach,
`main_quest:137-138`, i.e. water upgraded 9/90). A stock quirk; the design saves
the live values and never relies on the defaults.

---

### B.2 Element state model (per staff)

Enum and order everywhere: fire=1, air=2, lightning=3, water=4
(`main_quest:67-70`). Base struct `s` = `level.a_elemental_staffs[i]`, upgraded
struct `s.upgrade`; both share **one** charger struct (`main_quest:106-109`).

**Stage** (mutually exclusive, all read in GSC):

| Stage | Definition | Read |
|---|---|---|
| 0 PIECES | not crafted | `level.craftables_crafted["elemental_staff_<e>"]` unset |
| 1 ON_PEDESTAL | crafted, base not held, not inserted, `!is_charged` | weapons + charger fields |
| 2 BASE_HELD | `staff_<e>_zm` in primaries | `getweaponslistprimaries` |
| 3 BASE_CHARGING | `is_inserted`, `!is_charged`, `charges_received` 0..19 | charger fields |
| 4 UP_ON_CHARGER | `is_charged`, `is_inserted`, `s.upgrade.owner` undefined | charger fields, `owner` (`main_quest:508`) |
| 5 UP_HELD | `staff_<e>_upgraded_zm` in primaries | primaries |
| 6 UP_REFILL | `is_charged`, `is_inserted`, `s.upgrade.owner` defined, not held | as above |
| 7 UP_ON_PEDESTAL | `is_charged`, `!is_inserted`, not held, flag `staff_<e>_zm_enabled` set | flag (`craftables:1323-1328`) |

**Quest milestone** `q` (independent of stage 0-2, required ≥3 for stage ≥3):
0 none, 1 `<p>_puzzle_1_complete`, 2 + `<p>_puzzle_2_complete`, 3 +
`staff_<e>_zm_upgrade_unlocked` (prefixes `fire`, `air`, `electric`, `ice`;
`quest_<x>.gsc:14-17`, `quest_crypt.gsc:17-20`).

**Pieces** (stage 0 only; stage ≥1 implies all crafted): parts upper/middle/lower,
each `world` / `revealed` / `taken` (`piecespawn.in_shared_inventory` or
`.crafted`); gem `world` / `held` (`player.current_craftable_piece == gem
piecespawn`) / `crafted`; `teleported` = gem plinth left `v_start`
(`crystal_plinth<n>` fields `v_start/v_crystal/v_staff`, `main_quest:558-565`).

`revealed` exists for three parts only: fire lower (Panzer, `piecespawn.canmove`
set at `main_quest:632`), fire middle (biplane, model back at
`staff_piece.origin`, `:747-748`) and the three water parts (dug,
`canmove` at `:876`).

Each piece has **exactly one** spawn struct (`E/`: one `elemental_staff_<e>_<part>`
struct per part, one gem struct per element), so an untaken piece reappears at
the same spot on the restored map. Records are randomised among original/alt
structs at load (`craftables:17-35`); an untaken record may move. Named residual
`tomb-record-respawn`, not a refusal (the player still finds it).

---

### B.3 Prerequisite (a): the one-shot threads, one by one

Method common to all: the S2 replay **wakes** a thread with the exact event it
waits for, or makes its dereferences harmless, **before** taking the piece with
`player_take_piece` (`OZ/_zm_craftables.gsc:667-703`). No thread is killed (none
has an `endon` we can fire, and GSC has no thread handle).

Guest fact used below: a runtime error is logged and execution continues in the
same function (RECON 2026-11-10 "struct is not an array": 16 errors, both
`+133` and `+195` reached per entity). The design never relies on it; it only
bounds the damage of an unforeseen dereference.

#### B.3.1 Panzer (fire lower), `main_quest:624-644`

Waits once on `level waittill("mechz_killed", origin)` (`:629-630`), then
dereferences `piecespawn.unitrigger` and `.model` (`:632-636`).
Listeners of `mechz_killed` in `O/`+`OZ/`+`C/`: this thread and the Samantha
clue watcher, which uses it as its end notify (`main_quest:158`,
`zm_tomb_vo.gsc:1971-1974`). Sender: `_zm_ai_mechz.gsc:768` only.

* **taken**: `level notify("mechz_killed", <model origin>)`; wait until
  `piecespawn.canmove == 1` then 0.2 s (`moveto` is 0.05 s, `:635`); then
  `player_take_piece`. The model is deleted and the now-dynamic unitrigger
  unregistered by `piece_unspawn` (`OZ:981-995`, `C/_zm_unitrigger.gsc:138-178`
  removes it from `dynamic_stubs`). A take during the move is also safe: stock
  guards `isdefined(model)` after the move (`:638`).
* **revealed**: same notify with `origin = saved - (0,0,32)` (the thread lands at
  `groundpos(origin+40)+32`, `:634-635`). Position equal within the ground snap
  (Unverified tolerance, §14 E5). `mechz_staff_piece_failsafe` restarts its 120 s.
* **world**: nothing. Side effect of the notify: the fire clue line stops, as in
  the saved run (a Panzer had died). **No `replacefunc`.**

#### B.3.2 Biplane (fire middle), `main_quest:696-751`

At spawn it stores `staff_piece.origin` and sinks the model by 500 (`:701-704`),
then waits `activate_zone_village_0`, **a round change**, spawns the vehicle and
waits `ent_flag biplane_down` (`:707-728`); afterwards it dereferences
`piecespawn.model` (`:747-749`). The round wait cannot be shortened, so the
thread will run at round N+1 whatever we do.

* **taken**: after `player_take_piece`, assign a **sentinel**:
  `piecespawn.model = spawn("script_model", staff_piece.origin)` with model
  `tag_origin`, ghosted. `:747-749` then `show`/`movez` an invisible entity.
  Safe because no other reader of `piecespawn.model` exists for a shared piece in
  inventory (readers: `piece_spawn_at/unspawn` on drop, which shared parts never
  do, `OZ:648-665`; gem-only plinth thread; dev cheats).
  Also at restore: `level notify("biplane_down")` ends the Samantha biplane clue
  watcher (`main_quest:159`, end notify). Optional: a tomb watcher that, after
  the round change, finds the spawned vehicle (`vehicletype == "biplane_zm"` with
  `ent_flag["biplane_down"]` defined, `:714-715`) and applies the body of the
  stock damage callback (`ent_flag_set("biplane_down"); level notify("biplane_down")`,
  `:755-758`). Residual `tomb-biplane-reflight`: a glowing biplane flies (or
  explodes once near `air_crystal_biplane_pos` 8102 3020 148, `E/`) at round N+1.
* **revealed**: let it be: model is back at `staff_piece.origin` only after the
  stock sequence; replay = wait for nothing, the restored map shows the part
  hidden until the next biplane is shot. Residual `tomb-biplane-redo` (the player
  shoots the biplane again), unless E5 shows the vehicle can be downed by the
  watcher, in which case the stock sequence reveals it.
* **in flight** (`staff_piece.e_fx` defined, 5 s window, `:733-746`): refuse
  `tomb-staff-piece-in-flight:fire` (transient).
* `replacefunc` would remove the residual only if installed in a custom
  `main()` before `include_craftables` launches the thread (PC contract,
  [plutonium-gsc-api.md](plutonium-gsc-api.md) lines 195-202). Guest: unmeasured.
  **Optional, not required.**

#### B.3.3 Zone capture (fire upper), `main_quest:782-816`

Waits `zone_captured_by_player` with its local `str_zone`
(`get_zone_from_position(model.origin, 1)`, `:786`), then opens the
`church_capture` UTS box with `reward_staff_piece` (`:807-814`), whose grab calls
`player_take_piece` on the same piecespawn (`:836`). Only listener of that notify
in the trees; sender `capture_zones:1425`.

* **taken**: before any generator replay (S1 §4.2 step 2 notifies it), rename the
  box: `box.str_location = "church_capture_sq"`, start a helper waiting
  `staff_piece_capture_complete`, send `level notify("zone_captured_by_player",
  get_zone_from_position(model.origin, 1))` (computed while the model exists),
  wait for the helper (bounded 1 s) plus 0.05 s, restore `str_location`. The
  thread finds no box and returns (`:807-815`, no wait after `:805`). Then take.
  The clue thread ends on `staff_piece_capture_complete` (`:766`).
* **world, church not held**: nothing. **world, church held** (box reward
  pending): the S1 generator replay reproduces it through the thread (exact).
* **No `replacefunc`.**

#### B.3.4 Dig (water x3), `main_quest:888-903` and `:872-886`

`staff_ice_dig_pieces` only fills `level.ice_staff_pieces` and assigns
`zone_substr` by index (`:899-902`); the dig handler picks from that array
(`zm_tomb_dig.gsc:318-322` → `main_quest:842-870`).

* Wait until `level.ice_staff_pieces[2].zone_substr` is defined (otherwise a
  removal before `:899` shifts the indexes).
* **taken**: `arrayremovevalue(level.ice_staff_pieces, stub)` (the stock line
  `:874`, pure GSC), then take.
* **revealed**: `stub maps\mp\zm_tomb_main_quest::show_ice_staff_piece(saved -
  (0,0,32))` (stock function: removes from the array, reveals, `:872-886`).
* Remaining pieces: restore `num_misses` (`:849-864`, readable ints) so the miss
  odds continue. **No `replacefunc`.**

#### B.3.5 Gem plinth, `main_quest:551-612`

Waits `player_teleported` for its enum (`:567-573`), raises the plinth, then
loops until a player looks at the plinth **or the model is gone** (`:581-592`),
then waits `charger_ready_<n>` and chamber occupancy (`:604-611`). Listeners of
`player_teleported`: this thread only (sender `zm_tomb_teleporter.gsc:273`, dev
`craftables:150`).

* **teleported**: `level notify("player_teleported", player, n)` (the dev
  autocraft does the same, `craftables:150`). Plinth rises (6 s, cosmetic).
* **gem held / crafted**: then `player_take_piece(gem)`; the model is deleted, the
  look loop exits (`:581`, `:585`), `:594` skips the show, the thread waits for
  `charger_ready_<n>` as in stock.
* **gem visible on plinth, not taken**: the look-at cannot be forced; residual
  `tomb-gem-lookat` (the player looks at the plinth for 1 s again). Replaying
  the show block ourselves is **forbidden**: the thread would later `movez(985)`
  a second time (`:596`).
* **No `replacefunc`.**

#### B.3.6 Ice: the GSC-only case

Covered by §3.4: `arrayremovevalue(level.ice_staff_pieces, piece)` is the exact
stock statement, applied after the index assignment.

#### B.3.7 Pieces without a thread

Air (3) and lightning (3) parts: static spawns, no drop thread (`grep` of
`piecespawn` in `O/`), direct `player_take_piece`. Lightning `staff_part_count`
gates the tank powerups (`zm_tomb_tank.gsc:115`) and is maintained by the stock
`watch_staff_pickup` on the `pickup` notify (`craftables:749-754`).

---

### B.4 Prerequisite (b): chamber door, gramophone, records, portals

**What stock requires before a craft** (proof by source):
`tomb_staff_update_prompt` needs `staff_part_count == 0` (3 parts held,
`craftables:448`); `craftable_can_use_shared_piece` with `need_all_pieces = 1`
(`add_zombie_craftable(..., 1)`, `craftables:54-60`) fails because the gem is
never shared (`OZ:1264-1273`), so `player_can_craft` requires the gem as
`current_craftable_piece` (`OZ:1411-1426`); the gem is pickable only after its
portal teleport (§3.5); the portal needs the gramophone plus that element's
record (`main_quest:258-315`); the pedestals sit in the crypt (`E/`
`staff_<e>_craftable_trigger` at z -722) behind the chamber door, which needs
the gramophone and the master record (`main_quest:330-405`).

**Replay** (all stock channels):

1. Records and gramophone: `player_take_piece` on each taken `gramophone` piece.
   `watch_part_pickup` notifies `gramophone_<piece>_picked_up` (`craftables:718-726`),
   which advances the door and portal threads (`main_quest:232-233,265,269,340,345`)
   and writes `quest_state<n> = 1` for element records.
2. Door opened: `getstruct("chamber_entrance_position","targetname").trigger
   notify("trigger", player)` (the stub stored at `:343`; tomb stubs receive
   `trigger` from `tomb_unitrigger_think`, `zm_tomb_utility.gsc:863-864`; the dev
   path does the same, `main_quest:325-326`). Wait for flag
   `chamber_entrance_opened` (set after 6 s + blocker, `:371-373`), bounded 20 s.
   This also sets `activate_zone_crypt` (`script_flag` of the position, `E/`)
   and runs `chamber_blocker`.
3. Gramophone location: `held` → wait for the door entity deletion (`:382`) then
   notify the door trigger again (pick-up branch `:392-399`); `door` → nothing;
   `portal n` → notify the teleporter stub found in
   `level._unitriggers.dynamic_stubs` by `origin ==` the stargate struct origin
   (`tomb_spawn_trigger_radius(self.origin, 60, 1)`, `:263`; registered dynamic,
   `zm_tomb_utility.gsc:850`); wait `teleporter_building_<n>` open (`:293-294`).
4. Chamber zone: if saved `activate_zone_chamber` and no gramophone on a portal,
   `flag_set("activate_zone_chamber")` (the portal's `script_flag`, `E/`,
   `:298-299`).
5. Crypt discs: after `chamber_discs_randomize` (runs on
   `chamber_entrance_opened`, `quest_crypt.gsc:45-46`), wait
   `disc_rotation_active` clear, then per disc `disc.position = saved;
   disc thread chamber_disc_move_to_position()` (`quest_crypt.gsc:205-216`).

Refusals: door sequence running (`trigger` off, gramophone model at the door,
flag not yet set) → `tomb-chamber-door-opening`; `teleporter_building_<n>` set →
`tomb-portal-building`; a player with `teleporting` → `tomb-player-teleporting`.

The `gramophone` craftable table (`gramophone_craftable_trigger`, `E/` 2716 5584
-328) can craft records (`craftables:515-519`); whether a player reaches it is
unknown. A crafted record piece refuses `tomb-gramophone-table` until E6 settles
reachability.

---

### B.5 Prerequisite (c): craft through the stock place-think path

`craftable_place_think` (`OZ:1970-2214`) does, after the 3 s hold:
`onuse` (dev print + `bomb_planted` notify, `OZ:2500-2511`) then
`player player_craft(craftablespawn)` (`OZ:2026`). When `stub.crafted` is set it
leaves its loop and calls `onfullycrafted` (`OZ:2033-2035`), then serves the
persistent pedestal (`OZ:2134-2185`, `level.zombie_craftable_persistent_weapon =
tomb_check_crafted_weapon_persistence`, `craftables:64`).

**Replay per crafted element**: take the 3 parts (§3), take the gem (it becomes
`current_craftable_piece`), then
`player maps\mp\zombies\_zm_craftables::player_craft(stub.craftablespawn)` where
`stub` is the entry of `level.a_uts_craftables` with `equipname ==
"elemental_staff_<e>"`. `player_craft` marks the gem and every shared part
crafted (`OZ:1286-1315`), destroys the carried gem (`OZ:1465-1466`) and calls
`player_finish_craftable` (`OZ:1521-1524`, `level.craftables_crafted`, `stub.crafted`).
Then call `stub [[stub.craftablestub.onfullycrafted]]()` **once** (the
statement `complete_craftable` uses, `OZ:1596-1597`, **without** its
`unregister_unitrigger`, `OZ:1594`). The stub stays registered: the pedestal
pickup and its persistence keep working.

**No double `onfullycrafted`**: stock already calls it on every respawn of the
per-player trigger, because the unitrigger system re-threads `trigger_func` each
time it builds a trigger (`C/_zm_unitrigger.gsc:317-330, 461-482`) and
`craftable_place_think` skips its loop when `stub.crafted` (`OZ:1975`). The
callback is idempotent for the counter: `staff_fullycrafted` increments
`level.n_staffs_crafted` and sets `ee_all_staffs_crafted` only when
`staff_model.inused` is undefined (`craftables:785-793`). Its non-idempotent
writes are cosmetic: `quest_progressed` VO notify and `quest_state<n> = 3`
(`:783,795-796`), the latter re-asserted by the replay's final step (§9 step 9).
The stinger plays once (`sndplaystaffstingeronce`, `:824-834`).

Craft hold in progress (`piecespawn.crafting`, `OZ:1317-1332`) → refuse
`tomb-staff-crafting:<e>` (transient).

Side effect: `player_take_piece`/`player_craft` increment persistent stats
(`track_craftable_piece_pickedup`, `track_craftables_crafted` with
`increment_client_stat("buildables_built")`, `OZ:2627-2700`). Named residual
`tomb-stat-reincrement`; the TranZit precedent (`mod/_savequit_transit_power.gsc:87-89`)
already accepts it. Closed question Q1 (§15).

---

### B.6 Prerequisite (d): owner and accessories before any `weapon_change`

`watch_staff_usage` (`zm_tomb_utility.gsc:611-672`, threaded per spawned player
by `_zm_weap_staff_air.gsc:42`, fire `:42`, lightning `:43`, water `:78`) takes
an upgraded staff on any `weapon_change` where the player has no
`staff_revive_zm` (`:648-652`; the `/# #/` override at `:643-646` is dev only).
`update_staff_accessories` gives the revive staff **only if an upgraded staff is
already in the primaries** (`:1690-1719`).

**Proof of the safe order, by the stock pickup bodies**:

* charger pickup `watch_for_player_pickup_staff`: `giveweapon` `:504`,
  `switchtoweapon` `:505`, `setweaponammoclip` `:507`, `set_player_staff` `:515`
  → `update_staff_accessories` (`craftables:1340`) → `giveweapon("staff_revive_zm")`
  (`utility:1710`); no `wait` between `:504` and `:515`;
* pedestal pickup `tomb_check_crafted_weapon_persistence`: `weapon_give`
  (`craftables:1147`, which calls `switchtoweapon` without waiting, `C/_zm_weapons.gsc:2327-2460`)
  … `set_player_staff` `:1166`, same block.

Stock therefore relies on `weapon_change` being delivered after the current
script block; a replay that gives the upgraded staff **through the same stock
body** inherits that ordering. Design rule:

* The tomb adapter **removes every `staff_*` id from `plan.weapons` before the
  core `restore_weapons`** (`M/_savequit_restore.gsc:429-451`, which would
  `giveweapon` + `switchtoweaponimmediate` an upgraded staff with no revive) and
  gives staffs only through §9 steps. Core `verify_player` compares the plan's
  weapons (`:377-388`), so the stripped plan is verified by the core and the
  staff by the tomb readback.
* Base staff (stage 2) and pedestal claim: replicate `craftables:1155-1166`
  minus `weapon_give`/`sethintstring` (the trigger entity is not available
  remotely): `player giveweapon(base)` + ammo, `stub.hint_string`, pedestal model
  `ghost`, `stub thread track_crafted_staff_trigger()`, `stub thread
  track_staff_weapon_respawn(player)`, `set_player_staff(base, player)`. Base has
  no `watch_staff_usage` hazard (`is_weapon_upgraded_staff`, `utility:597-609`).
* Upgraded (stage 5): only through the stock charger pickup (§7 step U).
* Charger state **before** `set_player_staff`: `update_staff_accessories` picks
  the upgraded melee only if `charger.is_charged` (`utility:1672-1674`); the
  stock route sets `is_charged` before the pickup exists (`main_quest:1123,1129`).

---

### B.7 Prerequisite (e): charger

Fields: `is_inserted`, `charges_received`, `is_charged`, `full` on the shared
charger struct (`main_quest:79-80,126-128,1113`); `level.staffs_charged`
(`:144,1130`); world clientfields `staff_charger` per staff model,
`quest_state<n>` (`craftables:373-376`); flag `charger_ready_<n>` (`:969`).
Threads: `staff_upgrade_watch` and `staff_charger_check` both wait
`staff_<e>_zm_upgrade_unlocked` (`:425-429,1111-1114`).

| Saved | Replay (stock channel) | Readback |
|---|---|---|
| q=1 | `flag_set("<p>_puzzle_1_complete")`; the quest `main()` runs cleanup and starts puzzle 2 (`quest_fire.gsc:27-31`, air `:25-28`, ice `:27-31`, elec `:28-31`); run threads end on their `endon` (e.g. `quest_fire.gsc:92,143`) | flag |
| q=2 | + `flag_set("<p>_puzzle_2_complete")` | flag |
| q=3 | + `flag_set("staff_<e>_zm_upgrade_unlocked")` → `place_staff_in_charger(base)` creates `s.charge_trigger` | `isdefined(s.charge_trigger)` within 2 s |
| stage 3 (n<20) | pedestal claim (§6), `player giveweapon(base)` (no switch), `s.charge_trigger notify("trigger", player)` → `waittill_staff_inserted` takes it, `is_inserted = 1`, clears owner, shows the staff (`:1007-1041`); then `charges_received = n` | `is_inserted == 1`, base not held, `charges_received == n` |
| stage 4 | stage 3 with `charges_received = saved (≥20)`; `staff_charger_check` fires once within 1.5 s (`:1118-1137`): `is_charged`, `quest_state = 4`, `staffs_charged++`, `spawn_upgraded_staff_triggers` | `is_charged == 1`, `s.upgrade.trigger` defined (`:1182`) |
| stage 5 (step U) | stage 4, then `s.upgrade.trigger notify("trigger", player)` → `watch_for_player_pickup_staff` (`:479-518`) → `staff_upgraded_reload_monitor` (`:1191-1201,1208-1230`) | upgraded held, `hasweapon("staff_revive_zm")`, `s.upgrade.owner == player` |
| stage 6 | stage 5, then `s.upgrade.charge_trigger notify("trigger", player)` (created by the monitor's `place_staff_in_charger`, `:1215`); then `s.upgrade.prev_ammo_*` = saved | `is_inserted == 1`, not held |
| stage 7 | stage 5, then `player takeweapon(upgraded)`; both `track_staff_weapon_respawn` loops end within 0.5 s and re-enable the pedestal (`craftables:1303-1330`) | flag `staff_<e>_zm_enabled` within 2 s |

`staff_charger_check` ends after firing (`:1136 break`), so it cannot fire
twice. Pickup weapon-limit proof: the pickup takes the current weapon only if
`primaries > limit - 1` or the current weapon is a staff (`:494-499`); with the
staff stripped from the plan, the player holds `saved - 1 ≤ limit - 1`
primaries (Mule Kick is restored in the player phase, before the world).

Crypt orb chain (`quest_crypt.gsc:108-200`, `utility:1167-1230`): one thread per
element, started at load, keyed on `crypt_gem_<e>.script_flag` = `"<p>_puzzle_1_complete
<p>_puzzle_2_complete"` (`E/`). After q≥1 the orb leaves the chamber by itself
when nobody is in its zone (`utility:1161-1162`); after q≥2 it descends to the
crypt and waits for a hit **by the base staff** (`quest_crypt.gsc:152-158`).
Replay sets the flags and leaves the chain there. Residuals:
`tomb-crypt-orb-reshoot` (q=2 saved with the orb already charged: shoot it again)
and `tomb-crypt-orb-visual` (q=3: an uncharged orb remains in the crypt and the
final plinth gem of `quest_crypt.gsc:193-198` is absent; stage ≥3 cannot shoot
it since the base staff is gone). The exact alternative (fake
`notify("damage", ..., base_weapname)` + aligned discs + `crypt_disc_rotation`)
costs tens of seconds per element and is kept as option Q2.

**Stays refused** (transient): `is_inserted && !is_charged &&
charges_received >= 20` (the 0.5-1.5 s window before `:1123`) →
`tomb-staff-charge-tick:<e>`. Souls in flight to a refilling staff
(`zombie_soul_to_charger`, 1.5 s, `:1104-1109`) are unreadable locals: at most
one 1/20 refill step lost, residual `tomb-refill-soul-lost`.
Partial puzzle progress inside a puzzle (fire braziers, ice tiles, rings, relays)
restarts from the puzzle start: residual `tomb-puzzle-partial-reset`.

EE (`ee_main.gsc:76-109`): accepted while `level.n_ee_robot_staffs_planted == 0`
and `level._cur_stage_name` ∈ {`step_0`,`step_1`,`step_2`}; stock re-derives
those steps from the replayed flags. Otherwise `tomb-ee-progress` (§12).

---

### B.8 Held staff and ammo (item 6)

| Weapon | ammoName / clipName (`W/`) | clip / max |
|---|---|---|
| `staff_fire_zm` | staff_gun / staff_gun | 9 / 90 |
| `staff_air_zm` | staff_air / staff_air | 3 / 40 |
| `staff_lightning_zm` | staff_lightning | 12 / 120 |
| `staff_water_zm` | staff_water | 6 / 60 |
| `staff_fire_upgraded_zm` | staff_gun | 12 / 120 |
| `staff_air_upgraded_zm` | staff_gun | 6 / 60 |
| `staff_lightning_upgraded_zm` | staff_lightning | 18 / 180 |
| `staff_water_upgraded_zm` | staff_gun | 9 / 90 |
| `staff_revive_zm` (`item`) | staff_gun | 1 / 3 |

Pairs that may share a pool when held together: upgraded fire/air/water with
revive (lightning upgraded does not). Whether T6 shares by `ammoName`/`clipName`
is engine behaviour: **Unverified** (E3).

Bookkeeping: `track_staff_weapon_respawn` copies live values every 0.5 s into
`s.prev_ammo_*` (base), `s.upgrade.prev_ammo_*` and `s.upgrade.revive_ammo_*`
(`craftables:1261-1285`). Consumers: pedestal give (`:1149-1153`), charger
pickup after refill (`main_quest:1220-1226`), revive give (`utility:1714-1718`).

**Write order** (correct under both hypotheses):

1. Pickup through the stock body (§7 step U): gives staff + revive.
2. `setweaponammostock("staff_revive_zm", rs)`, `setweaponammoclip(.., rc)`.
3. `setweaponammostock(upgraded, s)`, `setweaponammoclip(upgraded, c)` **last**:
   if pools are shared, the last write is the staff's (a revive write after it
   could clamp the shared pool to the revive max 3 / clip 1).
4. Bookkeeping: `s.upgrade.prev_ammo_* = (c, s)`, `revive_ammo_* = (rc, rs)`;
   for stages 1/6/7 these fields are the only ammo carrier, so they are written
   from the save; for stage 2 `s.prev_ammo_*` likewise.
5. Readback: staff clip/stock exact; revive exact against its saved values (under
   sharing the capture read the same pool for both, so saved values agree).
6. `switchtoweaponimmediate(saved first slot)` if the staff was not slot 0.

Capture rejects a saved state where a shared pair disagrees **and** E3 proved
sharing (rule armed only after E3), label `tomb-staff-ammo-inconsistent`.

---

### B.9 Replay table and ordered pipeline

| Element | Read (capture) | Replay channel | Verdict |
|---|---|---|---|
| part taken | `in_shared_inventory` / `crafted` | §3 neutraliser + `player_take_piece` | replay |
| part revealed | `canmove`, model origin | §3.1 / §3.4 stock reveal; §3.2 residual | replay (biplane: residual) |
| gem held | `current_craftable_piece` | teleport notify + `player_take_piece` | replay |
| gem on plinth | plinth position | teleport notify | replay + `tomb-gem-lookat` |
| crafted | `craftables_crafted` | `player_craft` + one `onfullycrafted` | replay |
| base held | primaries | pedestal claim + `set_player_staff` | replay |
| base charging | charger fields | stock insertion + `charges_received` | replay |
| upgraded waiting | `is_charged`, `owner` | stock `staff_charger_check` tick | replay |
| upgraded held | primaries + revive | stock pickup body | replay |
| upgraded refilling | `owner`, `is_inserted` | stock insertion of upgraded | replay |
| upgraded on pedestal | flag `_enabled` | take after pickup, stock loops | replay |
| ammo | live + bookkeeping | §8 order | replay |
| puzzles / unlock | flags | `flag_set` | replay (+ crypt residuals) |
| door / gramophone / records / portals / discs | flags, structs, positions | §4 | replay |

**Pipeline** (inside the tomb adapter `restore`, after S1 §4.2 step 1 and
before its step 2; `rt.restore_irreversible = 1` before step 3):

1. Readiness (bounded 10 s, no mutation): every staff, record and gem
   piecespawn defined; four `elemental_staff_*` stubs in `level.a_uts_craftables`;
   `level.ice_staff_pieces[2].zone_substr` defined; `level.a_uts_challenge_boxes`
   holds `church_capture`. Failure → `tomb-staffs-not-ready` (refused, nothing applied).
2. Player phase (core): plan without `staff_*` weapons.
3. Neutralisers for every taken/revealed piece (§3.1-3.4), **before generators**.
4. S1 generators (S1 §4.2 steps 3, 2, 4, 5).
5. Records, door, gramophone, chamber zone (§4 steps 1-4).
6. Per element in enum order: teleport notify; parts; gem; craft; quest flags;
   stage steps of §7; ammo §8. A held gem (stage 0) is taken **last** overall
   (taking a non-shared piece drops the current one, `OZ:672-678`).
7. Discs (§4 step 5).
8. Doors/debris, solo counters, score (S1 §4.2 step 6).
9. Final asserts: `quest_state<n>` = saved value (`level setclientfield`), then
   readback of every §7/§8 row; failure → `tomb-staff-readback:<e>:<field>`,
   terminal (irreversible phase).

Time budget (static): door 6 s + gramophone pickup after the 10 s door move,
plus ~2 s per charged element. Measured by E4.

---

### B.10 Solo phase: all pieces at once (item 7)

* **Already allowed by stock**, on PC and on the port (same FF bytes): the 12 staff
  parts and the 6 records are shared (`is_shared = 1`, §1), go to
  `in_shared_inventory` (`OZ:694-695`) and never drop on down/death (only
  `current_craftable_piece` drops, `OZ:308-342,633-646`). A solo player carries
  every part of every staff simultaneously, like the later TranZit/Die Rise/Buried
  shared buildables.
* **Not allowed by stock**: gems, one at a time (`current_craftable_piece`;
  taking another drops the first, `OZ:672-678`). Making gems shared would need
  `is_shared`/`client_field_id` changes plus the single `crystal_id` and
  `staff_player<n>` HUD value (`craftables:595-603,669-680`): a gameplay mod,
  out of save scope → BACKLOG proposal (Q3).
* Capture consequence: multiple parts per player are normal; capture never
  assumes "one piece held". At most one gem held is an invariant; two gems held
  is impossible in stock and is a capture error `tomb-staff-gem-duplicate`.
* Replay consequence: none for parts (any number of `player_take_piece`); gems
  in crafted order, held gem last.
* Measure on device (E6): 3 parts of two different staffs held at once, HUD
  bits `piece_staff_zm_*` lit for all, crafting with all parts.

---

### B.11 Schema prerequisite (f): `tomb.world` v2

**Budget constraint (measured)**: the whole save payload is capped at 2048
bytes (`M/_savequit_store.gsc:327`, `256 * chunks()` with `chunks() = 8`); the
heavy core state measures 1124 B at 0 doors and ~35 B per door
([perf-audit.md](perf-audit.md) §5.3). A named-key staff object measures
**1129 B** alone (Python `json.dumps(separators=(',',':'))` on the worst case):
refused on every late Origins save. Decision: **positional integer arrays**,
declared once in the format module with their index names.

```json
{ "model": "tomb.world", "version": 2,
  "data": { "gen": 63, "lost": false,
            "staffs": { "g": [door, gramo, records, chamber, d1, d2, d3, d4],
                        "e": [[stage, q, parts, gem, tp, charges, bc, bs, uc, us, rc, rs] x4],
                        "r": [[elem, part, x, y, z], ...],
                        "i": [m_lower, m_middle, m_upper] } } }
```

* `gen`: 6-bit mask in S1 registration order (replaces the name array, −160 B).
* `g`: door 0/1; gramophone 0 world, 1 held, 2 door, 3-6 portal 1-4; records
  6-bit mask (player, master, fire, air, lightning, water); chamber zone 0/1;
  disc positions 0..3 by disc `script_int` 1..4 (all 0 while the door is closed).
* `e`: four arrays in enum order. `parts` base 3 (upper, middle, lower; 0
  world, 1 revealed, 2 taken); `gem` 0 world, 1 held, 2 crafted; `tp` 0/1;
  `bc,bs` base `prev_ammo`, `uc,us` upgraded `prev_ammo`, or the live ammo of the
  held staff; `rc,rs` revive bookkeeping. **Length 10** = revive bookkeeping
  never defined, **length 12** = defined. No other length.
* `r`: one row per revealed part (fire lower, fire middle, water x3), `[]` when none.
* `i`: water `num_misses` per part, 0 for taken parts.
* **Null vs empty**: no `null` anywhere (S1 rule kept). `[]` = observed none.
  Unreadable state refuses at capture.
* Sizes (measured with the same Python serialisation): pristine 218 B, typical
  late run 260 B, worst case 359 B (S1 v1 with six names: 225 B).
* Consistency rules (parser, single declaration): stage ≥1 ⇒ parts = 26 and gem
  = 2; stage ≥3 ⇒ q = 3 and door = 1; stage 3 ⇒ charges < 20; stage ≥4 ⇒
  charges ≥ 20; `staffs_charged` = count(stage ≥4) (cross-check, not stored);
  gem held count ≤ 1; `r` rows only for parts coded 1.

**Compatibility**:

* S1 is a design (no `_savequit_tomb*` in `M/`). If S1 has not shipped when S2
  lands, ship this object as `tomb.world` **v1** and never write the `"pristine"`
  literal (Q4). Otherwise the parser accepts v1 and maps `"pristine"` to the
  all-zero object with default ammo (an S1 save was pristine by its predicate).
* Legacy v6/v7/v8 Origins saves: S1 R11 unchanged.
* A pre-S2 build reading v2: its strict v1 parser refuses → no resume (never a
  silent staff loss). Downgrade is not a supported flow.
* No core schema row, no codec type, no fingerprint change (envelope `power`,
  `M/_savequit_schema.gsc:41`).

**Script slots and lines**: tomb code lives in the `sq_maps` bundle
(`M/bundles.json`), **0 extra slot** (6 of ours today,
[release-packaging.md](release-packaging.md#part-c-64-script-cap-fusing-our-scripts-into-one-drop-in-scripts-folder) line 220). Condition: no static
reference to a tomb-only or craftables-only script, because an unresolved
qualified reference rejects the whole file on other maps (RECON 2026-11-06).
`maps\mp\zm_tomb_*` **and** `maps\mp\zombies\_zm_craftables` (absent from
TranZit/Die Rise/Nuketown) are resolved with `getfunction(path, name)`,
measured working on the guest ([android-guest-gsc.md](android-guest-gsc.md#part-d-android-guest-dynamic-function-probe),
`sq_gf_stock = 1`), called only once the map key is `zm_tomb` (missing-module
lookups are unmeasured). Common `_zm_unitrigger`, `_zm_zonemgr`,
`_zm_weapons` may stay static. Lines: estimated 900-1300 GSC in 4 files
(`_savequit_tomb_format`, `_tomb_staffs_capture`, `_tomb_staffs_replay`,
`_tomb_staffs_neutralise`), by measured analogues: Die Rise 4 files 972 lines,
Nuketown 4 files 1361 lines; `sq_maps` today 20 files, 3825 lines, 169 256 bytes.
The estimate is not a measurement.

---

### B.12 Remaining refusals and named residuals

Refusals (capture returns `undefined`, `level.sq_error = "origins: <label>"`):

| Label | Rule | Why kept | Reachable non-transient? |
|---|---|---|---|
| `tomb-staff-charge-tick:<e>` | §7 | 0.5-1.5 s window, local wait | no (transient) |
| `tomb-staff-crafting:<e>` | `crafting` | 3 s hold in progress | no |
| `tomb-staff-piece-in-flight:fire` | `e_fx` defined | 5 s biplane fx | no |
| `tomb-chamber-door-opening` | §4 | 6 s sequence | no |
| `tomb-portal-building` | `teleporter_building_<n>` | anim | no |
| `tomb-player-teleporting` | `player.teleporting` | realm transit | no |
| `tomb-ee-progress` | §7 EE rule | EE replay not designed (8 stages, robot heads) | **yes**: deliberate EE play; follow-up card proposed |
| `tomb-gramophone-table` | crafted record | reachability unknown (E6) | unknown; lift if E6 shows unreachable |
| `tomb-staffs-not-ready` (restore) | §9 step 1 | dependencies absent | no |
| `tomb-staff-gem-duplicate` | two gems held | impossible in stock | no |

S1 R1-R7 and R11 unchanged; R8, R9 deleted; R10 replaced by `tomb-ee-progress`.

Named residuals (save accepted, warning listed in the report):
`tomb-biplane-reflight`, `tomb-biplane-redo`, `tomb-gem-lookat`,
`tomb-crypt-orb-reshoot`, `tomb-crypt-orb-visual`, `tomb-puzzle-partial-reset`,
`tomb-refill-soul-lost`, `tomb-record-respawn`, `tomb-stat-reincrement`,
`tomb-staff-slot-order`, and VO/stinger replays of the stock completion paths.

---

### B.13 Tests that must bite (offline, `tools/`)

| Test | Guards | Mutation that must make it fail |
|---|---|---|
| S1 `tomb_format_roundtrip_v2` | §11 | any field dropped or reordered; worst-case size > 400 B |
| S2 `tomb_format_rejects_v2` | parser | length 11 element, `null`, parts 27, stage 8, charges ≥20 at stage 3, two held gems, `r` row for a non-revealed part accepted |
| S3 `tomb_v1_pristine_maps_to_defaults` | compat | v1 `"pristine"` yields any non-zero staff field |
| S4 `tomb_no_static_tomb_or_craftables_ref` | §11 slots | a `maps\mp\zm_tomb_` or `_zm_craftables::` literal appears in `mod/` |
| S5 `tomb_mechz_wake_before_take` | §3.1 | `player_take_piece` before `canmove`, or no notify |
| S6 `tomb_biplane_sentinel` | §3.2 | taken fire middle without sentinel model; sentinel not `tag_origin` |
| S7 `tomb_zonecap_box_renamed` | §3.3 | notify sent without rename, rename not restored, or notify after generators |
| S8 `tomb_ice_remove_after_index` | §3.4 | `arrayremovevalue` before `zone_substr[2]`, or revealed piece not via `show_ice_staff_piece` |
| S9 `tomb_gem_teleport_then_take` | §3.5 | gem taken without the teleport notify when `tp = 1`; show block replicated |
| S10 `tomb_craft_once_registered` | §5 | `complete_craftable` used; stub unregistered; `onfullycrafted` called twice raises `n_staffs_crafted` twice in the mock (guard removed) |
| S11 `tomb_staff_stripped_from_core` | §6 | core `restore_weapons` receives a `staff_*` id |
| S12 `tomb_upgraded_via_stock_pickup` | §6/§7 | a `weapon_change` in the mock precedes `staff_revive_zm` (mock drops the staff) |
| S13 `tomb_charge_tick_once` | §7 | stage 4 replay yields `staffs_charged` ≠ count of charged staffs |
| S14 `tomb_charge_tick_refused` | refusal | `charges ≥ 20 && !is_charged` yields a payload |
| S15 `tomb_ammo_order` | §8 | revive written after the staff, or readback skipped |
| S16 `tomb_held_gem_last` | §9 | a held gem taken before a craft of another element |
| S17 `tomb_neutralise_before_generators` | §9 | generator replay before step 3 |
| S18 one test per remaining refusal label | §12 | each signal alone yields a payload; label must name the element |
| S19 `tomb_readback_terminal` | §9 step 9 | a failed staff readback does not end in `terminal_failure` |
| S20 `tomb_no_struct_subscript` | guest | a struct subscript in the tomb files (RECON 2026-11-10 guest rule) |

---

### B.14 Device experiments before writing the replay code

* **E3 ammo pools**: hold upgraded fire + revive, set fire stock 50, read revive
  stock and clip; repeat with lightning. Decides §8 "sharing".
* **E4 timeline**: hand-built save, stage 5 fire + door + gramophone held;
  log each §9 step time and the readback. Expect < 30 s and no `NOT loaded`.
* **E5 neutralisers**: hand-built save with fire lower taken, fire middle taken,
  fire upper taken + church held, 2 water taken; play to round N+2, kill a
  Panzer; expect no piece reappearing, no box reward, a single biplane event
  and zero script errors in `t6requiem_log.txt`.
* **E6 solo phase and gramophone table**: carry 6 parts of 2 staffs at once,
  craft; try to use `gramophone_craftable_trigger`.
* **E7 list contents**: with an upgraded staff in alt mode, log
  `getweaponslistprimaries()` and `getweaponslist()`; decides whether
  `staff_*_upgraded2_zm` or `staff_revive_zm` can reach the core slots.
* Plus S1 E1/E2 (launch tuple, generator replay).

Commands as S1 §9: `adb -s 192.168.1.134:40805 shell grep sq_tomb_
/sdcard/Emu/pluto_t6_full_game/t6requiem_log.txt`. No write before a run card.

---

### B.15 Closed questions for elo

* **Q1** Accept `tomb-stat-reincrement` (stock `player_craft`), or inline the craft
  without stats (exact counters, less stock)? Recommendation: accept.
* **Q2** q=3 crypt chain: visual residual (recommended) or exact fast-forward
  costing ~15-25 s per element at resume?
* **Q3** Make gems shared as a separate gameplay option (BACKLOG)? yes/no.
* **Q4** Ship S1+S2 together as `tomb.world` v1 with this object? yes/no.
* **Q5** EE past step 2: keep `tomb-ee-progress`, or save and drop EE progress
  (planted staffs returned to the player)? Recommendation: keep, open an EE card.

---

### B.16 Verified / Unverified

#### Verified (artifact cited)

* Shared parts and records, non-shared gems (argument position, `craftables` lines).
* One spawn struct per staff piece and gem; crypt gem `script_flag` pairs;
  charger, plinth, pedestal positions (`E/`, sha256 above).
* Per-weapon `ammoName`/`clipName`/clip/max and `inventoryType item` for the revive staff (`W/`).
* Each one-shot thread body, its wait and dereference lines; listeners of
  `mechz_killed`, `zone_captured_by_player`, `player_teleported`, `biplane_down`
  (grep over `O/`, `OZ/`, `C/`).
* Tomb stubs receive `trigger` notifies from `tomb_unitrigger_think` (`utility:854-866`).
* Unitrigger re-threading and the `inused` guard (no double craft count).
* Stock pickup bodies give revive in the same block as the staff (no `wait`).
* `staff_charger_check` fires once and ends; insertion and pickup bodies.
* Payload cap 2048 B and core sizes (store source, perf-audit measurement);
  staff object sizes by Python serialisation.
* `getfunction` lookup working on the guest (probe measurement, 2026-11-02).
* Guest logs runtime errors and continues (RECON 2026-11-10).
* `replacefunc` never measured on the guest (RECON, AUDIT 2026-11-06).

#### Unverified

* Engine delivery of `weapon_change` after the current script block (inferred
  from stock working; E4).
* T6 ammo/clip sharing by name (E3).
* That a script `notify("trigger", player)` on tomb stubs behaves on the guest as
  the engine-forwarded one (E4/E5).
* `getweaponslistprimaries` excluding `item` and alt-mode weapons (E7).
* Panzer reveal position tolerance; biplane vehicle detection by `vehicletype`
  and the watcher downing it (E5).
* Reachability of the gramophone table (E6).
* Restore duration (E4) and the S1 Unverified list.
* Line estimate (§11): analogy, not measurement.

## Part C: Origins (`zm_tomb`): capture and replay design for the six generators and the staffs


Owner: researcher, task t_f1614089. Date: 2026-11-11. Read-only work: decompiled
PC sources, one OAT weapon dump into a scratch directory, and read-only `adb`
(`ls`, `sha256sum`). No game launch, no device write, no `mod/` change.

This file owns the Origins generator/staff design. It supersedes the Origins
"design required" lines of [stock-maps.md](stock-maps.md#part-b-stock-bo2-compatibility-beyond-green-run)
§Origins (rows Power, Wonder weapons, Perks/machine slots) and of
[stock-maps.md](stock-maps.md#part-a-stock-bo2-map-conventions-and-restore-boundaries) §"Origins: generator power, craftables and quest
stages" for these two subsystems only; it does not copy them. The "Map-owned
state" entry of [notes/BACKLOG.md](../notes/BACKLOG.md) stays the backlog home
for everything this design refuses.

### Sources and platform

| Key | Artifact |
|---|---|
| `O/` | `artifacts/map-compatibility/source/zm_tomb_patch/maps/mp/` (gsc-tool decompilation of the PC `zm_tomb_patch.ff`) |
| `OZ/` | `O/zombies/` (map-shipped `_zm_craftables`, `_zm_ai_mechz`, staff weapons) |
| `C/` | `artifacts/map-compatibility/source/zm_transit_dr_patch/maps/mp/zombies/` (common `_zm_*`) |
| `U/` | `artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/_utility.gsc` |
| `W/` | OAT `Unlinker --include-assets weapon` dump of `zm_tomb.ff` into the researcher scratch dir (not committed; hashes below) |

**Same bytes on the phone.** `adb -s 192.168.1.134:40805 shell sha256sum` on
`/sdcard/Emu/pluto_t6_full_game/zone/all/zm_tomb_patch.ff` = `770d8a2c…c2ca`
and `zm_tomb.ff` = `663c2f6e…d0b5`, identical to the PC files
`<BO2>/zone/all/` (both hashes also in
stock-maps.md (part A) fastfile table). `find` under `/sdcard/Emu/pluto_t6_full_game`
(excluding `zone/`) finds no `*tomb*`, `*capture_zones*` or `*main_quest*`
script override, only sound/video assets. So every `O/` line below describes
the script the guest runs, unless the guest VM itself diverges (Unverified, as
for every map).

**Load constraint.** A qualified reference to a map function that is not
loaded rejects the whole script file on the guest, per map
([RECON.md](RECON.md) "An unresolved qualified reference rejects the whole
script at load, per map", log line `t6requiem_log.txt:4447`). Every call into
`maps\mp\zm_tomb_*` below must therefore live in tomb-only files that are
loaded on `zm_tomb` only.

---

### Executive summary (five lines)

1. **All six generators are capturable** in their two stable states (held at
   progress 100, or zombie-held at progress 0); the payload is a set of up to six
   names plus one boolean, about 300 bytes, readable in pure GSC.
2. **Eleven named refusals** (R1-R11 below): five for generator transients
   (capture, recapture/attack, mid-state, unreadable registry, Pack-a-Punch in
   use), two for the Panzer, three for staffs, one for legacy saves.
3. **Staffs: phase S1 refuses any staff progress** (a piece, a gem, a craft, an
   upgrade step): each read channel exists in GSC, but the replay channels collide
   with one-shot stock threads that a fresh map re-arms (Panzer/biplane/
   zone-capture/dig piece drops, chamber door, gramophone portals) and with
   `watch_staff_usage`, which deletes a replayed upgraded staff.
4. **No v9.** The payload is a new model `tomb.world` v1 inside the existing
   `power` `map_state` envelope (Die Rise precedent), so the cost is zero schema
   rows, zero fingerprint changes, one format module and one tomb-only adapter.
5. Today's generic path on Origins is **already wrong** in two places (§7): it
   can call `turn_power_on_and_open_doors` from a saved `generic.switch` "on",
   and it hands staffs back as raw weapons. S1 closes both by refusal.

---

### C.1 The six generators: where their state lives

#### C.1.1 Registry and identity

* Discovery: `getstructarray("s_generator","targetname")` (`O/zm_tomb_capture_zones.gsc:97`),
  one thread per struct (`:120-121`), keyed by `script_noteworthy` into
  `level.zone_capture.zones` (`:532`). `script_int` is the HUD/objective index
  (`:526`).
* The six names are fixed by registration (`:330-345`):
  `generator_start_bunker`, `generator_tank_trench`, `generator_mid_trench`,
  `generator_nml_right`, `generator_nml_left`, `generator_church`.
* Each zone struct carries five entity flags initialised at `:527-531`
  (`attacked_by_recapture_zombies`, `current_recapture_target_zone`,
  `player_controlled`, `zone_contested`, `zone_initialized`), read as
  `self.ent_flag[name]` (`C/../_zm_utility.gsc` `ent_flag`, body: `if
  (!self.ent_flag[message]) return false`).
* Progress: `n_current_progress` / `n_last_progress`, 0..100 (`:521-522`,
  clamped `:1505`).

#### C.1.2 Per-generator table

| Generator (`script_noteworthy`) | Powers (`:330-345`) | State fields | Clientfields (world, `:108-112`) |
|---|---|---|---|
| `generator_start_bunker` | random perk `starting_bunker`, Quick Revive (`vending_revive`, fx gated by `revive_perk_fx_think` `:241-244`), box `bunker_start_chest` | `ent_flag["player_controlled"]`, `ent_flag["zone_contested"]`, `ent_flag["attacked_by_recapture_zombies"]`, `ent_flag["current_recapture_target_zone"]`, `n_current_progress` | `<name>` float 7 bits (progress/100), `state_<name>` int 3 bits, `zone_capture_hud_generator_<script_int>` 2 bits, `zone_capture_monolith_crystal_<script_int>` 1 bit, `zone_capture_perk_machine_smoke_fx_<script_int>` 1 bit |
| `generator_tank_trench` | random perk `trenches_right`, box `bunker_tank_chest` | same | same |
| `generator_mid_trench` | random perk `trenches_left`, Speed Cola (`vending_sleight`), box `bunker_cp_chest` | same | same |
| `generator_nml_right` | random perk `nml`, Juggernog (`vending_jugg`), box `nml_open_chest` | same | same |
| `generator_nml_left` | random perk `farmhouse`, Stamin-Up (`vending_marathon`), box `nml_farm_chest` | same | same |
| `generator_church` | random perk `church`, box `village_church_chest` | same | same |

Mule Kick is never generator-gated (`perk_machines_always_on`, `:263-266`,
checked by `check_perk_machine_valid` `:494-508`).

Level-wide state: flags `zone_capture_in_progress`, `recapture_event_in_progress`,
`capture_zones_init_done`, `recapture_zombies_cleared`, `generator_under_attack`,
`all_zones_captured`, `generator_lost_to_recapture_zombies` (`:31-37`);
`level.total_capture_zones` (`:1371`); `level.zone_capture.recapture_target`
(`:2239`); world clientfields `packapunch_anim` 3 bits (= held count, `:1449-1452`),
`zone_capture_hud_all_generators_captured` (`:314,323`).

#### C.1.3 Observable states

`state_<name>` values written by stock: 0 off (`:1914-1917`), 1 turning on
(`:1881-1885`), 2 powered up (`:1887-1890`), 3 powering down / 5 powering down
under attack (`:1892-1900`), 4 shutting off then 0 after the end anim
(`:1902-1912`). Level init writes 3 then 0 (`:1435-1440`).

| Observable state | Definition (all readable in GSC) | Verdict |
|---|---|---|
| **off** (zombie-held) | `!player_controlled`, `!zone_contested`, `n_current_progress == 0`, `state_` ∈ {0, 4} | capturable (4 is the 1-anim tail of a loss; see R3) |
| **capturing** | `zone_contested` set, or flag `zone_capture_in_progress` | refuse R1 |
| **captured** | `player_controlled`, `!zone_contested`, `n_current_progress == 100`, `state_ == 2` | capturable |
| **under recapture / attacked** | flag `recapture_event_in_progress` or `generator_under_attack`, or zone flag `attacked_by_recapture_zombies` / `current_recapture_target_zone` | refuse R2 |
| **lost** | was captured, now off; flag `generator_lost_to_recapture_zombies` set (`:1442-1443`) | capturable as "off" + `lost=true` |

#### C.1.4 What stock does on a fresh load (the restored map)

The restore lands on a fresh map. Stock then runs `init_capture_zone` per
struct: progress 0 (`:521`), flags cleared, `set_zombie_controlled_area(1)`
(`:533`) which writes HUD 0, crystal 1, smoke 0, locks every machine and box in
the zone (`:1454-1472`). `pack_a_punch_init` ghosts the PaP and leaves its
trigger off (`:286-296`); `pack_a_punch_think` waits for `all_zones_captured`
(`:298-307`). `recapture_round_tracker` restarts with its **thread-local**
`n_next_recapture_round = 10` (`:2141`). On `zm_tomb_classic` nothing sets
`power_on` at start (only `O/zm_tomb_standard.gsc:20` and
`pack_a_punch_enable` `:313` do; no `flag_clear("power_on")` exists in `O/`).

---

### C.2 Readability classification

| Element | Channel | Class |
|---|---|---|
| zone set and names | `level.zone_capture.zones`, `getarraykeys` | **GSC** |
| `player_controlled`, `zone_contested`, attack flags | `zone.ent_flag[...]` | **GSC** |
| `n_current_progress` | struct field | **GSC** |
| level flags (`all_zones_captured`, `generator_lost_to_recapture_zombies`, `recapture_event_in_progress`, ...) | `level.flag[...]` (the mod already reads it directly, `mod/_savequit_power.gsc:10-14`) | **GSC** |
| `state_<name>`, progress float, HUD clientfields | `level getclientfield` = `codegetworldclientfield` (`U:2592-2598`); builtin present on guest (`guest-server-builtins.tsv`, `codegetworldclientfield`) and PC (`pc-builtins.tsv` 0xd44ab8) | **GSC (builtin present)** |
| machine/box lock state | `trigger.is_locked`, `box.is_locked` fields | **GSC** |
| PaP in use | flag `pack_machine_in_use` (`:324`) | **GSC** |
| next recapture round | local `n_next_recapture_round` (`:2141,2156`) | **unreadable** |
| recapture target choice | `random(...)` at event time (`:2203`) | not state; nothing to read |
| Panzer cadence | `level.next_mechz_round`, `level.mechz_left_to_spawn`, `level.mechz_round_count` (`OZ/_zm_ai_mechz.gsc:67,91,336-386`); live Panzer = AI with `is_mechz` (`:350-357`) | **GSC** |

No element needs a builtin absent from the port. One element is unreadable
(the recapture schedule); it is handled as a named residual, not replayed (§4.4).

---

### C.3 Capture model

#### C.3.1 Payload `tomb.world` v1 (inside the `power` envelope)

```json
{ "model": "tomb.world", "version": 1,
  "data": { "generators": ["generator_start_bunker", "..."],
            "lost": false,
            "staffs": "pristine" } }
```

* `generators`: array of the held generator names, **subset of the six, no
  duplicate, stable order = the registration order above**. `[]` means observed
  and none held. Never `null`: an unreadable registry refuses (R4).
* `lost`: `level.flag["generator_lost_to_recapture_zombies"]`. Only consumer:
  the achievement notify `all_zones_captured_none_lost` (`:316-317`,
  `O/zm_tomb_achievement.gsc:71`). Kept so a replay never grants an achievement
  the run had lost.
* `staffs`: literal `"pristine"`, the only value S1 writes (§5); any other value
  is a parse error. This reserves the key for S2 without a format change.
* Size: about 300 bytes with six names (estimate; the store cap is 2048 bytes).
  Must be measured by the round-trip test T1.

Derived, never stored: progress (100 or 0 from membership), HUD/crystal/smoke
clientfields, machine/box locks, PaP, `all_zones_captured`, `power_on`
(all recomputed by the stock transition, §4).

#### C.3.2 Capture predicate (read-only, at `round_boundary`)

Capture returns `undefined` with `level.sq_error = "origins: <label>"` (adapter
contract, `mod/_savequit_adapters.gsc:8-15`) on the first failing rule:

| # | Label | Rule (all GSC reads) | Why |
|---|---|---|---|
| R1 | `tomb-capture-in-progress` | flag `zone_capture_in_progress`, or any zone `zone_contested` | progress is mid-ramp; capture refund pending (`:646-653`) |
| R2 | `tomb-recapture-in-progress` | flag `recapture_event_in_progress` or `generator_under_attack`, or any zone `attacked_by_recapture_zombies` / `current_recapture_target_zone`, or `level.zone_capture.recapture_target` defined | the recapture starts on the same `between_round_over` the boundary uses (`:2148-2157` vs `mod/main.gsc:37-46`); its zombies and target are live entities |
| R3 | `tomb-generator-midstate:<name>` | held but progress != 100 or `state_` != 2; or not held but progress != 0 or `state_` ∉ {0,4} | any intermediate value (paliers 1/3/5) is a transition, not a checkpoint |
| R4 | `tomb-zones-unreadable` | `level.zone_capture.zones` missing, size != 6, or a name outside the six | the registry is the identity; never guess |
| R5 | `tomb-pap-in-use` | flag `pack_machine_in_use` | a weapon is inside the PaP; `pack_a_punch_disable` waits on it (`:324`) |
| R6 | `tomb-mechz-alive` | any alive AI with `is_mechz` | Panzer entity cannot be replayed |
| R7 | `tomb-mechz-pending` | `level.mechz_left_to_spawn > 0` | a Panzer spawn is armed for this round (`OZ/_zm_ai_mechz.gsc:373,411-418`) |
| R8 | `tomb-staff-progress:<element>` | §5.2 predicate false | staff replay channels not safe in S1 |
| R9 | `tomb-gramophone-progress` | any `piece_record_zm_*` clientfield != 0, flag `gramophone_placed`, or flag `chamber_entrance_opened` | portals/chamber are staff prerequisites with no replay in S1 |
| R10 | `tomb-ee-progress` | `level.n_ee_step > 0` or flag `ee_all_staffs_crafted` | the eight-stage EE needs crafted staffs and generators (`O/zm_tomb_ee_main.gsc:78-81`) |

R11 is on the restore side (§6). Each label is a capture refusal: the boundary
reports `round_boundary: capture failed: origins: ...` and keeps the previous
save (`mod/_savequit_integration.gsc:359-368`).

---

### C.4 Replay

#### C.4.1 Preconditions (validate, read-only)

* `tomb.world` v1 parses strictly (format module, single declaration).
* Live map: six zones present, all zombie-held, progress 0 (fresh init done:
  flag `capture_zones_init_done`, `:142`). Otherwise `tomb-replay-world-not-fresh`.
* No generator is contested, no recapture flag (should hold on a fresh map).

#### C.4.2 Order

1. **Core player state** as today (`mod/_savequit_restore.gsc:220-251`): round,
   score, weapons, perks, equipment, offhand. Perks are granted by `give_perk`,
   not by machines, so they do not depend on generators.
2. **Generators**, one at a time, in payload order (tomb-only file):
   ```
   zone = level.zone_capture.zones[name];
   zone maps\mp\zm_tomb_capture_zones::set_player_controlled_area();   // :1362-1367
   zone.n_current_progress = 100;
   zone.n_last_progress = 100;
   level setclientfield("state_" + name, 2);                            // as :1887-1890
   level setclientfield(name, 1.0);                                     // as :1508
   wait_network_frame();
   ```
   This is the body of the dev-only `debug_set_generator_active` (`:1991-1999`,
   inside `/# #/`, absent from release) with the two setters inlined instead of
   calling it. `set_player_controlled_area` runs the stock transition: entity
   flag, HUD 1, crystal 0, smoke fx (respects `revive_perk_fx_think`),
   `update_captured_zone_count` (sets `all_zones_captured` at six), unlocks the
   zone's perk machines (`level notify(<perk>+"_on")`, `is_locked = 0`), random
   perk machines and boxes (`:1410-1426`), `packapunch_anim` = count (`:1366`).
   It does **not** touch `generator_lost_to_recapture_zombies` (only
   `set_zombie_controlled_area` sets it, `:1442-1443`). It does not charge or
   reward points (those live in `wait_for_capture_trigger` and
   `reward_players_in_capture_zone`, which are not called).
3. **`lost` flag**: if `lost == true`, `flag_set("generator_lost_to_recapture_zombies")`
   **before** step 2 completes the sixth generator, i.e. apply it first. Reason:
   `pack_a_punch_enable` notifies `all_zones_captured_none_lost` when the flag is
   clear (`:316-317`); setting it after would let a replay grant
   `ZM_DLC4_ALL_YOUR_BASE`. So the real order is 3 then 2.
4. **PaP readback** (when six): bounded loop, wait for `level.flag["power_on"]`
   and `level.flag["all_zones_captured"]` (set by `pack_a_punch_enable`
   `:309-318`, reached via the stock `pack_a_punch_think` thread). No direct
   `trigger_on`, no direct `flag_set("power_on")`.
5. **Machine readback**: for each replayed zone, every `perk_machines[k].is_locked
   == 0` and every `mystery_boxes[i].is_locked == 0`; for each non-replayed zone,
   still locked. Failure: `tomb-replay-readback:<name>` (terminal: the replay is
   irreversible from step 2, `rt.restore_irreversible = 1` before the first call).
6. **Doors/debris** (`apply_world`), then solo counters and score re-assert, as
   today (`mod/_savequit_restore.gsc:263-281`).

#### C.4.3 Not doubling the generic paths

* The tomb adapter declares `restore_power` and `capture_power`. Declaring
  `restore_power` is what disables the generic switch
  (`mod/_savequit_power.gsc:37-43`); without it a `generic.switch` "on" would
  call `turn_power_on_and_open_doors` on Origins (§7).
* Generators open no `zombie_door`. Door replay (`_savequit_restore_doors`)
  stays the only door writer; the bunker cleanup and price changes
  (`O/zm_tomb_utility.gsc:1432-1470`, stock-maps.md (part A)) are untouched.
* Quick Revive solo: `set_player_controlled_area` resets the revive hint
  through `reset_vending_hint_string`; the saved solo counters are re-asserted
  after the world (`restore_solo_counters`, `mod/_savequit_restore.gsc:278-280`),
  same rule as Die Rise.
* `zone_captured_by_player` is notified per replayed generator (`:1425`). Its
  only listener is the fire staff upper-piece unlock (`O/zm_tomb_main_quest.gsc:782-816`).
  S1 only accepts a pristine fire staff (R8), so that unlock replays exactly the
  stock sequence of the saved run (the box reward reappears if the piece was
  never taken). `zone_capture_powerup` (`O/zm_tomb_utility.gsc:1476-1500`) waits
  on `zone_capture_in_progress` toggling, which the replay never toggles: the
  one-time UTS powerup is not re-granted.

#### C.4.4 Residuals (named, not refused)

* `tomb-recapture-schedule-reset`: the next recapture is local to
  `recapture_round_tracker` (`:2141,2156`). After a restore at round ≥ 10 with
  ≥ 4 generators, the first recapture can fire at the end of the restored round
  instead of 3-5 rounds after the last one. Reported as a warning on every
  restore with ≥ 4 generators and round ≥ 10.
* `tomb-mechz-schedule-reset`: `mechz_round_tracker` restarts and sets
  `level.next_mechz_round = level.round_number` once `activate_zone_nml` is set
  and round ≥ 8 (`OZ/_zm_ai_mechz.gsc:327-336`). Readable but not replayed by
  this design (out of scope; BACKLOG). Reported when round ≥ 8.

---

### C.5 Staffs

#### C.5.1 Table: state, read channel, replay channel, S1 verdict

Elements: fire=1, air=2, lightning=3, water=4 (`O/zm_tomb_main_quest.gsc:67-70`).

| Property | Read channel (GSC) | Replay channel | Collision found | S1 |
|---|---|---|---|---|
| pieces held/crafted | piece clientfields `piece_staff_zm_{gem,ustaff,mstaff,lstaff}_<e>` (`O/zm_tomb_craftables.gsc:342-357`), `level.num_staffpieces_picked_up`, `level.staff_part_count` (`:654-663,728-754`), `piecespawn.crafted` (`OZ/_zm_craftables.gsc:1286-1315`) | `player_take_piece` (`OZ/_zm_craftables.gsc:667`) | one-shot drop threads re-armed in a fresh map: Panzer (`main_quest:624-644`, dereferences `piecespawn.model` at `:632-635`), biplane (`:696-751`), zone capture (`:782-816`), dig (`:888-903`); gem plinth (`:551-612`) | **refuse R8** |
| crafted | `level.craftables_crafted[elemental_staff_<e>]` (`OZ/_zm_craftables.gsc:1580`), `level.n_staffs_crafted` (`craftables:789`), `quest_state<n> == 3` (`:795-796`) | `player_finish_craftable` + `onfullycrafted` (`OZ/_zm_craftables.gsc:1577-1584,2033-2039`); `complete_craftable` unregisters the pedestal trigger (`:1586-1602`), unusable for a persistent staff | crafting requires the chamber door (`main_quest:330-405`) and gramophone/portals | **refuse R8** |
| held (owner) | weapon `staff_<e>_zm` in `getweaponslistprimaries`; `s_staff.e_owner`, `player.staff_enum`, clientfield `staff_player<entnum+1>` (`craftables:1333-1344`) | stock pedestal pickup `tomb_check_crafted_weapon_persistence` (`craftables:1133-1178`) starts `track_staff_weapon_respawn` and `set_player_staff` | needs crafted first | **refuse R8** |
| inserted in charger | `charger.is_inserted`, `charger.charges_received` (0..20) (`main_quest:79-80,1007-1041,1097`) | flag `staff_<e>_zm_upgrade_unlocked` wakes `place_staff_in_charger` (`:425-429,967-980`), then the charge trigger | unlock flag is the end of puzzle + orb + crypt-gem chains (`O/zm_tomb_quest_crypt.gsc:108-200`) | **refuse R8** |
| charged | `charger.is_charged`, `level.staffs_charged`, `quest_state<n> == 4` (`:1111-1141`) | `spawn_upgraded_staff_triggers` (`:1173-1206`) | same | **refuse R8** |
| upgraded held | `staff_<e>_upgraded_zm` in primaries; `staff_revive_zm` held | give + `update_staff_accessories` (`O/zm_tomb_utility.gsc:1639-1720`) | `watch_staff_usage` takes an upgraded staff when `staff_revive_zm` is missing (`utility:632-640`), running for every player (`OZ/_zm_weap_staff_air.gsc:42`, fire `:42`, water `:78`) | **refuse R8** |
| ammo | `getweaponammoclip/stock`; stock bookkeeping `prev_ammo_stock/clip`, `revive_ammo_stock/clip` (`craftables:1269-1284`) | `setweaponammoclip/stock` | base, upgraded and revive staffs share `ammoName staff_gun` (`W/staff_fire_zm`, `W/staff_fire_upgraded_zm`, `W/staff_revive_zm`) | **refuse R8** |
| EE use | `upgrade.ee_in_use` (`craftables:1257`, `O/zm_tomb_ee_main_step_2.gsc:138`) | none | EE | **refuse R10** |

**Weapon-file facts (W, OAT dump of `zm_tomb.ff`):** `staff_revive_zm`
`inventoryType item`, `maxAmmo 3`, `clipSize 1` (file sha256 `0bc33b06…2061`);
`staff_fire_zm` `primary`, 90/9 (`d071854b…88f3`); `staff_fire_upgraded_zm`
`primary`, 120/12, `altWeapon staff_fire_upgraded2_zm` (`8ba16542…673b`);
`staff_*_melee_zm` `inventoryType melee`. All `sharedAmmo 0`.

#### C.5.2 S1 pristine predicate (per element e)

All of: `level.craftables_crafted["elemental_staff_<e>"]` not set; every piece
clientfield `piece_staff_zm_*_<e>` == 0; `level.num_staffpieces_picked_up["elemental_staff_<e>"]`
undefined or 0; `quest_state<n>` clientfield == 0; flags `<elem>_puzzle_1_complete`,
`<elem>_puzzle_2_complete`, `staff_<e>_zm_upgrade_unlocked` clear (names:
`fire`, `air`, `ice`, `electric` puzzle prefixes, `O/zm_tomb_quest_*.gsc` init);
no player holds a weapon whose name contains `staff` (except `staff_*_melee_zm`
is impossible without a staff); `staff_player1` == 0 for the solo player.
A failing element names itself: `tomb-staff-progress:fire`.

#### C.5.3 What S2 needs (not designed here, BACKLOG)

Each is a prerequisite, in this order: (a) a neutraliser for each one-shot piece
thread (ice: `arrayremovevalue(level.ice_staff_pieces, piece)` is pure GSC;
Panzer and biplane threads have no `endon`, so they need `replacefunc`, open
but unproven on the guest, RECON "replacefunc on the Android guest"); (b) chamber
door and gramophone/vinyl replay; (c) craft replay via the stock place-think
path; (d) owner/accessories via `set_player_staff` + `update_staff_accessories`
so `staff_revive_zm` exists before any `weapon_change`; (e) charger state;
(f) a `staffs` object replacing the `"pristine"` literal in `tomb.world` v2.

---

### C.6 Schema decision

* **No new schema version.** `tomb.world` v1 lives in the existing `power`
  row (`map_state`, `mod/_savequit_schema.gsc:40`; codec `mod/_savequit_codec.gsc`
  `map_state` branch). The `power` row text is unchanged, so the fingerprint of
  every revision is unchanged. Precedent: `highrise.world` v1 shipped the same way
  ([die-rise.md](die-rise.md) §C.7). v8 stays owned by
  [emulated-perks.md](emulated-perks.md) §4 (branch `wt/t_893f691d`); this design
  needs neither v8 nor v9 and does not block them.
* Row names: none added. Keys inside `data`: `generators`, `lost`, `staffs`
  (exactly three; an extra key is a parse error).
* Null vs empty: `generators: []` = observed, none held. No `null` anywhere in
  `tomb.world`; unreadable state refuses at capture.
* Backward compatibility: v1-v5 stay inspect-only (`replayable`, unchanged). A
  v6/v7/v8 save on `zm_tomb` carries `generic.switch` or `{}` and no generator
  set: **R11 `tomb-save-predates-generators`** refuses its restore (a five-generator
  run and a zero-generator run are indistinguishable). Forward: a pre-tomb build
  reading `tomb.world` names `power-unrecognized:tomb.world`
  (`mod/_savequit_power.gsc:47-55`) and resumes without generators; accepted,
  since staffs are pristine by construction and downgrades are not a supported
  flow.
* Cost: 0 rows, 0 codec types, 1 format module (`_savequit_tomb_format.gsc`),
  1 tomb-only adapter (`_savequit_tomb.gsc`: register, capture predicate,
  validate, replay), 1 registry entry `zm_tomb / zclassic / tomb` (exact tuple to
  confirm, experiment E1), bundle placement that loads the tomb files on
  `zm_tomb` only.

---

### C.7 Defects of today's generic path on Origins (found by this audit)

1. `mod/_savequit_power.gsc:7-22` captures `generic.switch` from `power_on`. On
   Origins classic, `power_on` becomes true the first time all six are held and
   is never cleared (§1.4). A save after that replays `on` through
   `turn_power_on_and_open_doors` (`C/_zm_game_module.gsc:119-140`): `power_on`
   with zero generators, `zombie_power_on` clientfield, `electric_door` notifies.
   Consequence on device: Unverified.
2. `mod/_savequit_capture.gsc:159-200` saves `staff_*` as plain primaries and
   `mod/_savequit_restore.gsc:425-447` gives them back with `giveweapon`, with no
   owner, no `track_staff_weapon_respawn`, no crafted craftable and, for an
   upgraded staff, no `staff_revive_zm` (an `item`, absent from the primaries
   list), so `watch_staff_usage` removes it at the first weapon change
   (`O/zm_tomb_utility.gsc:632-640`). Device consequence: Unverified.

Both are closed by the tomb adapter (R8/R11 and the `restore_power` hook).

---

### C.8 Tests that must bite (offline, `tools/`)

| Test | Guards | Must fail when |
|---|---|---|
| T1 `tomb_format_roundtrip` | builder/parser single declaration | any subset of the six does not round-trip byte-identical, or size > 2048 |
| T2 `tomb_format_rejects` | strict parser | unknown name, duplicate, wrong order, 4th key, `staffs` != `"pristine"`, `lost` not bool, version != 1 are accepted |
| T3 `tomb_capture_refuses_capture_in_progress` | R1 | a contested zone or the flag yields a payload |
| T4 `tomb_capture_refuses_recapture` | R2 | each of the 5 recapture signals alone yields a payload |
| T5 `tomb_capture_refuses_midstate` | R3 | progress 50 held, progress 100 not held, `state_` 1/3/5 yields a payload |
| T6 `tomb_capture_refuses_unreadable_registry` | R4 | 5 zones or an unknown name yields a payload |
| T7 `tomb_capture_refuses_pap_in_use` | R5 | `pack_machine_in_use` yields a payload |
| T8 `tomb_capture_refuses_mechz` | R6, R7 | alive `is_mechz` AI or `mechz_left_to_spawn = 1` yields a payload |
| T9 `tomb_capture_refuses_staff_progress` | R8 | each signal of §5.2, per element, yields a payload; label must name the element |
| T10 `tomb_capture_refuses_gramophone_and_ee` | R9, R10 | any record clientfield, `gramophone_placed`, `chamber_entrance_opened`, `n_ee_step = 1` yields a payload |
| T11 `tomb_restore_refuses_legacy` | R11 | a v6/v7/v8 Origins fixture (`generic.switch` and `{}`) reaches mutation |
| T12 `tomb_replay_order` | §4.2 | `lost` is applied after a generator, readback runs before the last generator, or doors run before generators |
| T13 `tomb_lost_blocks_achievement_notify` | step 3 | six generators with `lost=true` emit `all_zones_captured_none_lost` in the mock |
| T14 `tomb_disables_generic_power` | §4.3 | the plan for `zm_tomb` keeps `plan.generic_power = 1` or calls `turn_power_on_and_open_doors` |
| T15 `tomb_qualified_refs_isolated` | load constraint | any non-tomb file references `maps\mp\zm_tomb_` |
| T16 `tomb_readback_terminal` | step 5 | a locked machine after replay does not end in `terminal_failure` |

---

### C.9 Next two device experiments (no write until planned by a run card)

**E1: live census of the capture fields (read-only probe).** Deploy a probe
build whose tomb file only logs, at each `between_round_over`, for the six
zones: `ent_flag` values, `n_current_progress`, `getclientfield("state_"+name)`,
level flags of §1.2, `getdvar("ui_gametype")`, `getdvar("ui_zm_mapstartlocation")`.
Play Origins solo, capture `generator_start_bunker`, reach the boundary.
Command: `adb -s 192.168.1.134:40805 shell grep sq_tomb_ /sdcard/Emu/pluto_t6_full_game/t6requiem_log.txt`.
Expected: one line per zone, `generator_start_bunker` `pc=1 progress=100
state=2`, the five others `pc=0 progress=0 state=0`, flags all 0 except
`capture_zones_init_done=1`, launch tuple `zclassic/tomb` (to confirm for the
registry). Any other value falsifies §1.3.

**E2: replay of six generators, readback only.** Restore a hand-built save
whose `tomb.world` holds the six names and `lost=false`, at round 5. Same log
command. Expected: `all_zones_captured=1`, `power_on=1`,
`packapunch_anim=6`, PaP trigger usable, every `vending_*` trigger
`is_locked=0`, no achievement line for `ZM_DLC4_ALL_YOUR_BASE` when `lost=true`
in the variant run, and no `NOT loaded` line for the tomb file. A missing key
fails the experiment.

---

### C.10 Verified / Unverified

#### Verified (artifact cited)

* Six generator names, their machines and boxes (`O/zm_tomb_capture_zones.gsc:330-345`).
* Per-zone flags, progress, clientfields and state values (§1.2-1.3 lines).
* Fresh-load behaviour (§1.4) and `power_on` set sites in `O/` (grep: only
  `zm_tomb_standard.gsc:20` and `capture_zones:313`; no `flag_clear("power_on")`).
* `n_next_recapture_round` is a local (`:2141,2156`).
* `debug_set_generator_active` is dev-only (`:1991-1999`, `/# #/`).
* `achievement` dependency on `generator_lost_to_recapture_zombies` (`:316-317`).
* Panzer fields and tracker (`OZ/_zm_ai_mechz.gsc:67,91,317-393`).
* Staff state fields and threads (§5.1 lines), `watch_staff_usage` take rule.
* Weapon types and ammo names (OAT dump, hashes in §5.1).
* Device FFs identical to PC FFs; no tomb script override on the phone (adb,
  2026-11-11).
* `codegetworldclientfield`/`codesetworldclientfield` present on guest and PC
  builtin tables.
* Generic capture/restore code paths of §7 (mod lines cited).

#### Unverified

* That the guest VM executes the FF scripts with identical semantics (same
  standing caveat as stock-maps.md (part B) §Unverified).
* `getweaponslistprimaries` excluding `item` weapons on both targets (standard
  T6 behaviour, not measured).
* Device consequences of the two §7 defects.
* Launch tuple of Origins solo on the port (`zclassic/tomb` assumed; E1).
* That `set_player_controlled_area` called from a mod thread produces the HUD,
  smoke and PaP outcome without the capture VO (E2).
* Whether base/upgraded/revive staffs sharing `ammoName staff_gun` couple their
  stocks (S2 concern only).
* Payload size (estimate ~300 bytes; T1 measures it).
* That no other listener of `zone_captured_by_player` exists outside `O/`
  (common scripts grep not exhaustive for DLC listeners).

## Part D: Origins: probe E1-E7, fixtures and a nine-launch protocol


Owner: coder, card t_f25f8235, 2026-11-11 (translated from the original French
protocol). This part owns the probe `mod/_savequit_tomb_probe.gsc`, the
generator `tools/tomb_fixtures.py` and `tools/lib/fixtures/tomb/*.json`.
Measurements: E1-E2 of [tomb.md](tomb.md) §C.9,
E3-E7 of [tomb.md](tomb.md) §B.14 (in main since `a47dbbf`,
blob identical to `95a6621`).

### D.1 The probe

* One source file fused into `sq_maps` (`mod/bundles.json`): **no slot
  added**, 6 files shipped. Started by `main.gsc` `init()`
  (`level thread scripts\zm\_savequit_tomb_probe::tp_start()`), it returns at once if
  `mapname != zm_tomb`, or if the dvar `sq_tomb_probe` is `"0"` (undeclared =
  `""` = active). It only starts if `_savequit_main::arm()` succeeded:
  `main.gsc:16` tests `arm()` before the probe thread. Without the installer,
  `arm()` logs `main: inert (no installer)` (`_savequit_main.gsc:47`) and
  `init()` returns: **the probe writes nothing**. Refused session: a single
  line `sq_session|inert|…` (`_savequit_session.gsc:103`), then
  silence. So "0 `sq_tomb_` lines" is not proof by itself: the grep of
  §3 on `sq_session|sq_tomb_` tells which of the three situations is observed
  (silent probe, refused session, probe absent).
* Read-only: no setter, no `flag_set`, no `notify`, no
  `setdvar`, no weapon given or taken; its only write is its own
  struct `level.sq_tomb`. Single channel: `logprint`, like the Nuketown journal
  (`_savequit_nuketown_schedule.gsc` `event()`), which lands in the
  `games_mp.log` of the active mod.
* Format: `sq_tomb_<topic>|<seq>|<gettime ms>|r=<round>|<payload>`.
* Moments: a census at start (`when=start`, after
  `capture_zones_init_done`) and at every `between_round_over` (`when=boundary`);
  a 0.5 s tick that logs only what changed; one listener per stock
  notify (`ev|<name>|a=|b=`).

Outside the criteria of the nine launches (review INFO, kept): `e1_level`
`mechz_left`/`next_mechz`/`ee_step`, `e6_held`, and the `ev`
`player_teleported`, `staff_piece_capture_complete`,
`zone_captured_by_player` feed no L1-L9 expectation nor any "falsified if"
criterion. They carry the "complete" variants of E4/E5 (S2 code) and
the later replays.

| Topic | Measure | Moment | Content |
|---|---|---|---|
| `e1_launch` | E1 | start, boundary | `mapname`, `ui_gametype`, `ui_zm_mapstartlocation`, `g_gametype`, registry key retained, extension id |
| `e1_zone` (x6) | E1 | start, boundary | per generator: `pc cont att tgt init` (ent_flags), `prog last`, clientfields `state bar hud crystal smoke` |
| `e1_level` | E1 | start, boundary | the 9 generator flags, `packapunch_anim`, `hud_all`, `total`, `rtarget`, `mechz_left`, `next_mechz`, `ee_step` |
| `e2_locks` (x6), `e2_pap` | E2 | boundary + change after restore | `is_locked` of each machine, random machine and box; PaP `trigger_off`, `power_on`, `all`, `lost`, `anim` |
| `e2_report`, `e2_err`, `e2_trace` | E2 | change | restore report (`restored/skipped/unsupported`), `level.sq_error`, the diag ring **in full**: `tp_join` of the last 8 notes — a note followed by others in the same frame (the case of "origins: generators replayed (N)") stays visible at report time |
| `ev` | E2, E5 | notify | `all_zones_captured_none_lost`, `zone_captured_by_player`, `mechz_killed` (origin), `player_teleported` (enum), `biplane_down`, `staff_piece_capture_complete` |
| `flag` | E2, E4 | change | ~50 flags (generators, door, gramophone, puzzles, unlock, `_enabled`, `charger_ready_n`, `teleporter_building_n`), timestamped |
| `e3_ammo` | E3 | change | current weapon + `clip/stock` of every held `staff*` weapon (including `staff_revive_zm`) |
| `e4_staff` (x4) | E4 | change | charger: `ins charges charged full`, `up_owner`, `staffs_charged` |
| `e5_piece` (x5) | E5, E6 | change | each piece of the 4 staffs and of the gramophone: `w` world, `r@origin` revealed, `t` taken, `h` held, `c` crafted |
| `e5_ice`, `e5_plane`, `e5_ready` | E5 | change | dig table (index, `zone_substr`, misses), biplane (`vehicletype biplane_zm`, `biplane_down`), entry gate of the S2 §9 step 1 pipeline |
| `e6_cf`, `e6_held`, `e6_table` | E6 | change | piece HUD bits + counters, discs, `quest_state1-4`, `staff_player1`; carried piece; player at the gramophone table + use key |
| `e7_list` | E7 | change | `getcurrentweapon`, `getweaponslistprimaries`, `getweaponslist` verbatim |

### D.2 Fixtures

`tools/tomb_fixtures.py` builds 4 complete saves (schema v9, bank
layout 2) with the store contract (`tools/lib/savequit_contract.py`). They
were v8 until `35108ee`; the merge of main `e733e41` (schema v9,
Mob afterlife, `b9690f7`) regenerated them (card t_a034ead9): `version 9`,
schema `817de792…ff33`, field `"afterlife": null` added, `power` unchanged.
`--check` regenerates and compares byte for byte. Spawn = struct
`initial_spawn_points` 1 of the mapents (`2752 5504 -340`, ents sha256
`3085e6c9…69de9`). Key: `7_zm_tomb_8_zclassic_4_tomb` (`--location` if E1
measures something other than `tomb`).

| Fixture | Measure | Payload | `power` | Chunks | Expected on the current build |
|---|---|---|---|---|---|
| `e2-six` | E2 | 1169 B | 225 B | 2 | replay of the six, PaP, notify `all_zones_captured_none_lost` |
| `e2-six-lost` | E2 | 1168 B | 224 B | 2 | replay of the six, **no** notify |
| `e4-v2-fire-upgraded` | E4 | 1202 B | 228 B | 2 | refusal before mutation: `origins: invalid tomb.world version` (the strict v1 parser refuses v2, `_savequit_tomb_format.gsc:79`) |
| `e5-v2-pieces-taken` | E5 | 1169 B | 224 B | 2 | same refusal |

Sizes read back from the output of `python3 tools/tomb_fixtures.py --check`
(`payload=…B power=…B chunks=2 layout=2`, digests `8a6cc30b…`, `c21a817b…`,
`0e4544f7…`, `8e58dd59…`).

**Build version vs fixture version** (measured offline on the real
GSC store, op `read_restore` of `tools/lib/gsc_offline.js`, t_a034ead9):

* v9 fixture on a build **older** than the merge (schema v8, including the
  `sq_maps` `2c7d38bf…` then on the phone, §6): refused at the replay
  gate, before any mutation, `save revision 9 is not replayable by schema
  v8; start a fresh run` (`_savequit_store.gsc:148`, diag note
  `map_start: no replayable save: …`). The save is kept, not
  buried (the reconciliation of that build skips a non-replayable revision,
  `_savequit_store.gsc:298` at `35108ee`). All four fixtures get the same refusal: L3-L6 would measure
  nothing. Hence step 0 of the install below.
* v8 fixture (a JSON from before `t_a034ead9`) on the v9 build: **no refusal**,
  the gate accepts it (`replayable` = 6, 7, 8, 9, `_savequit_schema.gsc:13`),
  `afterlife` is unknown and is only named on Mob
  (`afterlife:round-deaths-unknown`, `_savequit_prison_afterlife.gsc:182`).
  This case therefore has no refusal name on `zm_tomb`. It does not occur with
  the procedure below: `--install` regenerates the fixture in memory from
  the current generator (v9), it does not read the JSON files.

The v2 format follows S2 §11; the digit order of `parts` (top×9 + middle×3 +
bottom) is this author's reading, the S2 format module will fix it. **Complete E4 and E5
require the S2 code**: on this build, these fixtures measure the named refusal without
mutation (E4a/E5a), the probe measures in free play the preconditions of the
neutralisers and the stock durations (E4b/E5b).

Installing a fixture (app stopped, write approved by the owner). Commands
run from the root of a checkout that contains the merge of
main (schema v9):

```sh
R=/sdcard/Emu/pluto_t6_full_game; APP=com.t6requiem.bo2arm
# A="adb -s <serial>" is defined once, at the top of §3; reuse it as is
# 0. the phone must carry THIS build (schema v9), otherwise the four fixtures
#    are refused with "save revision 9 is not replayable by schema v8"
bash tools/build_mod.sh --compile-gsc
sha256sum build/mod/scripts/zm/sq_*.gsc
$A shell "cd $R/scripts/zm && sha256sum sq_*.gsc"   # the six digests must equal the local ones; otherwise repush (§6) first
$A shell am force-stop $APP
$A pull $R/players/config_zm.cfg cfg-before.cfg          # backup, keep it
python3 tools/tomb_fixtures.py --install cfg-before.cfg --fixture e2-six --out cfg-e2-six.cfg
# expected: "e2-six: key 7_zm_tomb_8_zclassic_4_tomb written to slot00 (11 keys), read back OK -> cfg-e2-six.cfg"
#           (slot00 if the bank is empty; otherwise the slot of the existing zm_tomb save, or the first free one)
$A push cfg-e2-six.cfg $R/players/config_zm.cfg          # WRITE
# rollback: $A push cfg-before.cfg $R/players/config_zm.cfg
```

`--install` builds the fixture in memory from the generator (same
`--location` as §2), so always in the schema version of the checkout;
the JSON files of `tools/lib/fixtures/tomb/` only serve the tests. Verified
offline (t_a034ead9) on a synthetic `config_zm.cfg` carrying the 304
declared keys: the four fixtures install into `slot00`, 11 keys, read-back
OK, marker `version 9`, `generation 1`, bank 0; installed over
the old v8 `e2-six` in the same slot, it writes the other bank (`generation
2`, bank 1, `version 9`).

### D.3 Reading the logs

```sh
# One device definition for §2, §3 and §4. The serial is the 1st column
# of `adb devices -l`; wireless debugging uses mDNS (the old IP:port
# refuses the connection).
adb devices -l
A="adb -s <serial>"
```

```sh
$A shell grep -E "sq_session|sq_tomb_" /sdcard/Emu/pluto_t6_full_game/mods/DLC5/games_mp.log
$A shell grep -E "sq_maps|NOT loaded|script error" /sdcard/Emu/pluto_t6_full_game/t6requiem_log.txt
```

`sq_session` is kept together with `sq_tomb_`: without the installer the probe stays silent
(§1), and a refused session writes only one `sq_session|inert|…` line.

Active mod read on 2026-11-11: `mods/active_mod.txt` = `DLC5`. Before each
launch, note `$A shell wc -l /sdcard/Emu/pluto_t6_full_game/mods/DLC5/games_mp.log`
(N): the lines of the launch come after N (`seq` restarts at 1 on each map).

### D.4 Nine launches, in order

0. **Prerequisite** (all): t6requiem_log contains `loaded` for the six `sq_*.gsc`
   and no `NOT loaded`, and the six digests on the phone are those
   of the local build (step 0 of §2). Falsified if: `sq_maps` absent or `NOT loaded` → stop,
   nothing else is measurable (sq_maps is 154,351 B since the merge of
   main, §5; the largest object seen loading on 2.3 is 38 KB).
1. **L1 E1** Origins, new game. Capture `generator_start_bunker`, finish
   the round, make the save gesture (aim + melee during the 15 s).
   Expected: `e1_launch` `mapname=zm_tomb|gametype=zclassic|location=tomb|...|registry=zm_tomb/zclassic/*|ext=tomb`;
   `e1_zone generator_start_bunker|pc=1|cont=0|att=0|tgt=0|init=1|prog=100|last=100|state=2|bar=1|hud=1|crystal=0|smoke=1`;
   the five others `pc=0 ... prog=0|state=0`; `e1_level` flags at 0 except
   `capture_zones_init_done=1`, `packapunch_anim=1`. Falsified if: `location`
   ≠ `tomb` (regenerate the fixtures with `--location`), a field differs,
   or `e2_err` shows `round_boundary: capture failed`.
2. **L2 E2 partial** relaunch Origins, answer RESUME (save of L1).
   Expected: `e2_report` with `power` in `restored` and no `tomb-*` in
   `skipped`; `e2_locks generator_start_bunker|pc=1` all at 0, the five others
   all at 1; `e2_pap trigger_off=1|power_on=0` (a PaP never cut reads
   `0`, not `u`: `tp_pap_text` returns 0 if the field is undefined and `u`
   only if the entity is absent, `_savequit_tomb_probe.gsc:309-317`).
   Falsified if: a non-replayed zone is unlocked, or `e2_err`
   is not empty.
3. **L3 E2 six** install `e2-six`, launch, RESUME. Expected: `ev|all_zones_captured_none_lost`,
   `flag|all_zones_captured=1`, `flag|power_on=1`, `e2_pap trigger_off=0|power_on=1|all=1|lost=0|anim=6|hud_all=1`,
   six `e2_locks pc=1` all at 0, and the `e2_trace` ring **contains**
   `origins: generators replayed (6)` (the note is followed in the same frame
   by the other restore notes; so search for a substring of the
   `tp_join`, not an exact line). Use the PaP once. Falsified if:
   one of these values is missing or differs.
4. **L4 E2 lost** install `e2-six-lost`, launch, RESUME. Expected: as L3
   but `lost=1`, `flag|generator_lost_to_recapture_zombies=1` **before**
   `flag|all_zones_captured=1`, and **no**
   `ev|all_zones_captured_none_lost` line. At equal `gettime`, the `seq` order follows
   `tp_flag_names` (`all_zones_captured` before `lost`,
   `_savequit_tomb_probe.gsc:206`) and is not significant: only
   the absence of `ev|all_zones_captured_none_lost` decides (as in L3, the
   `e2_trace` ring contains `origins: generators replayed (6)`). Falsified if:
   that `ev` line appears.
5. **L5 E4a** install `e4-v2-fire-upgraded`, launch, RESUME. Expected:
   `e2_err` containing `origins: invalid tomb.world version`, no generator
   held (`e1_zone ... pc=0` everywhere at the first boundary), no `staff` weapon
   in `e7_list`. Falsified if: a generator or a staff reappears
   (mutation despite the refusal).
6. **L6 E5a** install `e5-v2-pieces-taken`, RESUME. Expected: same refusal;
   then `e5_ready staff_stubs=4|unspawned=0|ice2=1|church_box=1` within the
   first minute (entry gate of S2 §9 step 1). Falsified if: `staff_stubs`
   ≠ 4, `ice2=0` after round 1, or `church_box=0`.
7. **L7 E5b + E6** new game, continuous session (a save is
   refused as soon as a staff progresses, R8). Carry 3 pieces of two staffs,
   dig the water, kill a Panzer, shoot down the biplane, go to the
   gramophone table and press use. Expected E6: `e5_piece` with 6 pieces `t`
   at the same time and `e6_cf` showing the bits lit; E5: `ev|mechz_killed|a=(x, y, z)`
   then `e5_piece elemental_staff_fire|...|lower_staff=r@(x, y, z')` with
   z' − z ≈ 32 (ground), `e5_plane biplanes=1|down=0` then `biplanes=0`,
   `ev|biplane_down`, `e5_ice` losing one index per piece found; E6 table:
   `e6_table near=1|use=1` and the `crafted` that follows. `down=1` is never
   observable: `main_quest` deletes the biplane in the frame of the
   `ent_flag_wait("biplane_down")` (`O/zm_tomb_main_quest.gsc:728-741`:
   the `ent_flag_wait` returns, then playsound, fx on the pieces and
   `delete` of the vehicle and of its tag follow without a wait); only the instantaneous
   notify `ev|biplane_down` and the vehicle's disappearance decide. Falsified if:
   a shared piece falls back to `w` after another one is taken, `vehicletype` never
   `biplane_zm`, z' − z outside 0..64, or `e6_table near=1|use=1` seen without
   a reaction of the stub (`crafted` unchanged) while the required pieces are
   held.
8. **L8 E3 + E4b + E7** staff session (fire preferably) up to the upgraded
   staff, fire, switch to alternate mode, then lightning if possible.
   Expected E3: `e3_ammo` with `staff_fire_upgraded_zm=c/s` and
   `staff_revive_zm=c/s`; shared pools if the revive stock exceeds 3 or
   moves with the staff's (fire/air/water), independent otherwise; lightning never
   coupled. E4b: `gettime` gaps between `flag|chamber_entrance_opened`,
   `staff_fire_zm_upgrade_unlocked`, `e4_staff fire|ins=1`, `charged=1`,
   `up_owner=1` (reference stock durations). E7: `e7_list` in alt mode.
   Falsified if (E3): `staff_revive_zm` is absent from `e3_ammo` while the
   upgraded staff is held (the stock pickup gives both), a value is
   `u`, or the revive moves with the upgraded lightning (ammoName coupled,
   S2 §8). Falsified if (E4b): one of the steps `chamber_entrance_opened` →
   `_upgrade_unlocked` → `ins=1` → `charged=1` → `up_owner=1` is missing or out
   of the order of S2 §7. Falsified if (E7): `staff_revive_zm` or
   `staff_*_upgraded2_zm` appears in
   `prim=` (it would reach the core's slots).
9. **L9 control** another map (TranZit). Expected: **zero** `sq_tomb_` line
   added. Falsified if: a line appears (the probe would not be confined).

### D.5 Checks made (2026-11-11)

* **After the merge of main `e733e41` (t_a034ead9, merge `83a4691`)**: schema
  v9 (Mob afterlife) and the craftables layer under the probe. Additive conflicts
  only (`mod/bundles.json`: probe after `_savequit_tomb_power.gsc` then
  the craft/prison block, 34 entries in `sq_maps`; imports of
  `tools/test_roundtrip`). Fixtures regenerated as v9 (§2), `--check` OK.
  Build `bash tools/build_mod.sh --compile-gsc`: 6 files parsed,
  `Finished with 0 warnings, 0 errors`, `fused 79 modules, 1068 functions
  into 6 files (193 renamed); verified`. `sq_maps.gsc` **154,351 B**
  `1ac00b74…7ed41`, `sq_runtime` 37,574 `08bd2d0c…9c28`; `sq_b2w` 22,917,
  `sq_interface` 35,014, `sq_restore` 51,168, `sq_storage` 43,478 identical to
  main `e733e41` (docs/INSTALL-BUNDLE.md). `sh tools/test_build_mod.sh
  --compile-gsc`: PASS. `tools/test_roundtrip`: 1037 OK, 0 skip (main 1031;
  test id lists compared: 0 lost, 6 added, those of `tomb_probe_tests`).
  `script_budget --map zm_tomb --release build/mod/scripts`, listings 11-10 and
  11-11: without fs_game `demanded 7 (ours 6, third party 1) … margin 57`, with
  `mods/DLC5` `demanded 25 (ours 6, third party 19) … margin 39`, refused 0;
  output identical (up to the `--release` path) to the same command on the
  release of main.
* Builtin guard `tools/test_mod_builtins.py` 35 OK; negative control: a
  `sq_bogus_builtin_probe()` call injected into the probe (copy) makes
  the guard fail on `_savequit_tomb_probe.gsc:50`.
* `tools/script_budget.py --listing research/evidence/script-cap/device-gsc-sha256-2026-11-10.txt
  --fs-game mods/DLC5 --release build/mod/scripts` on 13 maps: 0 refusals, margins
  35 (`zm_moon`), 36 (asylum, cosmodrome), 37 (factory, pentagon, prototype,
  sumpf, temple, theater), 39 (`zm_transit`, `zm_nuketown`, `zm_dierise`,
  `zm_tomb`): no slot added.
* `--release` replaces **all** our files, `zzz_sq_*` included: it therefore
  does not see a leftover probe on the phone. State modelled without
  `--release` (reference listing, our files replaced by the six of the
  release): `zm_tomb` 25 demanded, margin **39**; the same plus
  `scripts/zm/zzz_sq_diag.gsc`: 26 demanded, margin **38**. Removing
  `zzz_sq_diag.gsc` therefore gives the slot back.
* `GSCStorageTests.test_gsc_sources_emit_no_developer_prints` pinned
  `main.gsc` at 6 `level thread`: the pin moves to 7 and pins the exact
  probe line (failure reproduced at 7 ≠ 6 with the old test).
* `tools/tomb_fixtures.py --check`: 4 fixtures identical byte for byte,
  sizes of the §2 table read back.

### D.6 Deployment state (2026-11-11)

* The previous probe residue `scripts/zm/zzz_sq_diag.gsc` (7,494 B, v7 probe
  `SQDIAG7` of card t_51da119b, sha256 `efc08e9f…7e186`) was removed from the
  phone (`rm -f` rc 0, then `ls` → `No such file or directory`).
* After that, the phone carried a schema v8 build (`sq_maps` 109,943 B
  `2c7d38bf…b5ff`), which refuses the four v9 fixtures (§2). The release to
  push before any launch L1-L9 is the one of §5: five of the six files change
  (`sq_b2w` alone unchanged, `be2b0553…`). Commands:

```sh
R=/sdcard/Emu/pluto_t6_full_game   # $A: the definition of §3, nothing else
$A shell rm -f $R/scripts/zm/zzz_sq_diag.gsc   # no effect if absent
$A shell ls $R/scripts/zm/                  # expected: six sq_*.gsc + third-party files, no zzz_sq_*
for f in build/mod/scripts/zm/sq_*.gsc; do $A push "$f" $R/scripts/zm/; done
$A shell "cd $R/scripts/zm && ls -l sq_*.gsc && sha256sum sq_*.gsc"   # compare with the local build
$A shell grep -l sq_tomb_ $R/scripts/zm/*.gsc   # expected: sq_maps.gsc only
$A shell "cd $R && find scripts raw mods usermaps -iname '*.gsc' -exec sha256sum {} +" > listing-live.txt
python3 tools/script_budget.py --listing listing-live.txt --map zm_tomb --fs-game mods/DLC5
```

* Live listing on 2026-11-11 (66 files,
  `research/evidence/script-cap/device-gsc-sha256-2026-11-11.txt`):
  `--map zm_tomb --fs-game mods/DLC5` → `demanded 25 (ours 6, third party 19),
  cap 64, loaded 25, refused 0, margin 39`. The only `*sq_*` files besides
  ours are `mods/DLC5/maps/mp/zm_temple_sq_{oafc,std}.gsc` (the Shangri-La quest).

### Unverified

* That `sq_maps` at 154,351 B loads on
  T6Requiem 2.3 (prerequisite 0): the largest object proven to load is
  38 KB (`research/RECON.md`, Unverified).
* That reading `codegetworldclientfield` on the listed clientfields raises nothing
  on the guest (they are the ones the adapter already reads).
* The Panzer z tolerance (L7) and the biplane detection by `vehicletype`.
* That the probe costs no perceptible frame (0.5 s tick, lines on
  change only); not measured.
* No offline test runs the probe: its loops need a VM
  (`tools/lib/gsc_offline.js` ENGINE_ONLY). It is checked only by
  gsc-tool, the builtin guard and the static lint of
  `tools/lib/tomb_probe_tests.py` (no write builtin, no `notify`,
  no `level.*` assignment outside `level.sq_tomb`, prefix `sq_tomb_`, no
  `maps\` reference), each rule shown to bite on a mutated copy. The
  fixtures are read back by the Python contract **and** by the real GSC store;
  they are not replayed offline (v2 without implementation, v1 replay covered
  by `tools/lib/tomb_tests.py`).
* The game was not launched after the 2026-11-11 repush: the real loading of the
  six files and the first `sq_tomb_` line remain to be seen (launch 1).
