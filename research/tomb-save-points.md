# Origins (`zm_tomb`): save points, what is saved, what is refused

Owner: task t_e05f45cf. Supersedes the staff refusal R8 of
`research/tomb-generators-staffs.md` §3.2. Stage design and stock analysis:
`research/tomb-staffs-s2.md` (§2 stages, §3 one-shot threads, §6-§8 owner,
charger, ammo, §11 payload); this file is the map of the state as the shipped
code treats it, and the answer to "where can a solo Origins run be saved".

Sources: `O/` = `artifacts/map-compatibility/source/zm_tomb_patch/maps/mp/`,
`OZ/` = `O/zombies/`, `C/` = the recovered `common_scripts/utility.gsc`
(`artifacts/pc-round-source-recovered/source/patch_zm/`). All findings are
from the decompiled PC scripts (32-bit T6); the Android guest runs the same
`zm_tomb_patch` GSC. Code: `mod/_savequit_tomb*.gsc`. Tests (offline, no game):
`tools/lib/tomb_tests.py`, `tools/lib/tomb_staffs_tests.py` on the stock model
`tools/lib/tomb_staffs_fixture.js`.

## 1. Short answer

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

## 2. Payload (`tomb.world` v2, unchanged shape)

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

## 3. Mechanics, one by one

Columns: **stock carrier** (where the state lives) / **at the boundary** /
**replay primitive** / **readback** / **otherwise**.

### 3.1 Staff parts (3 per element, 12 total)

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

### 3.2 Gems (1 per element) and plinths

* Carrier: gem piece (not shared): `player.current_craftable_piece`
  (`OZ:696-700`), `.crafted`; plinth entity `crystal_plinth<n>` height vs
  `v_start` (`main_quest:557-576`).
* Boundary: on its plinth, held, or crafted. A gem dropped elsewhere (down,
  `player_drop_piece` `OZ:648-665`) is refused `tomb-staff-gem-dropped:<e>`.
* Replay: `level notify("player_teleported", player, n)` raises the plinth
  (:567-576), then `player_take_piece`. Held gem taken last.
* Residual: `tomb-gem-lookat` (raised plinth, gem untaken: the look-at loop
  :581-592 is not forced).

### 3.3 Workbench (craft)

* Carrier: `level.craftables_crafted["elemental_staff_<e>"]`,
  `level.n_staffs_crafted`, `staff_fullycrafted` with its `inused` guard
  (`craftables:776-798`), pedestal model `craftable_staff_<e>_zm`.
* Boundary: crafted or not; a craft hold in progress (`crafting`,
  `OZ:1317-1332`) is refused `tomb-staff-crafting:<e>`.
* Replay: stock `player_craft` (`OZ:1461-1541`) on the pedestal
  craftablespawn, which runs `onfullycrafted` once.
* Readback: stage ≥ 1 by the classifier.

### 3.4 Staff upgrade: milestones, charger, upgraded staff ("the current step")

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

### 3.5 Held staff and ammo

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

### 3.6 Water dig odds

`num_misses` of the three water parts (`main_quest:842-864`); the village part
starts at 2 (:902). Saved in `staffs.i`, written back only when > 0 (0 is the
stock start). Readback `water:misses`.

### 3.7 Gramophone, records, chamber door, portals, crypt discs

Shipped before this task (`_savequit_tomb_world.gsc`, design s2 §4): six record
bits, gramophone code (world / held / door / portal n), door, chamber zone,
discs. Transients refused: `tomb-chamber-door-opening`,
`tomb-portal-building:<n>`, `tomb-player-teleporting`,
`tomb-gramophone-placement`, `tomb-disc-rotating`. Residual
`tomb-record-respawn` (untaken records re-roll at load, `craftables:17-35`).

### 3.8 Generators and Panzer cadence

Shipped (S1): six generators replayed through `set_player_controlled_area`
(`O/zm_tomb_capture_zones.gsc:1362`); refusals R1-R7, R11. Panzer: entity and
armed spawn refused (`tomb-mechz-alive`, `tomb-mechz-pending`), cadence
`level.next_mechz_round` / `level.mechz_round_count` restored
(`OZ/_zm_ai_mechz.gsc:346-384`); residuals `tomb-recapture-schedule-reset`,
`tomb-mechz-schedule-unread`.

### 3.9 Tank

* Carrier: `level.vh_tank` ent flags `tank_moving`, `tank_activated`,
  `tank_cooldown` (`O/zm_tomb_tank.gsc:248-250`), `str_location_current`
  (:594, :622), a vehicle on a node path (`follow_path` :750).
* Not saved. A moving tank cannot be put back on its path by any stock call
  short of riding it; the resumed map starts the tank at its stock station.
  Covered by the generic `map-private-state-unobserved:zm_tomb` warning.
  No refusal: a tank in motion at the boundary just restarts at the station.

### 3.10 Giant robots and Odyssey (robot heads)

* Carrier: `robot_cycling` (`O/zm_tomb_giant_robot.gsc:177-252`), random
  robot choice each cycle, `three_robot_round` flag (round % 4), a player
  inside a head (`robot_head_entered`).
* Not saved: the cycle is a random walk restarted at load; a player inside a
  head at the boundary is position state the core restores to the saved
  origin only. Same generic warning. The EE use of the heads is refused (3.13).

### 3.11 Buildables: shield, Maxis drone, gramophone table

`tomb_shield_zm`, `equip_dieseldrone_zm`, gramophone craftables
(`O/zm_tomb_craftables.gsc:48-53`) use the shared `_zm_craftables` layer.
Origins has no craft rows yet (`_savequit_craft_rows.gsc` holds Mob only), so
the generic plan names each `craftable:<name>` unsupported and retains it
(`_savequit_generic.gsc` `plan_payloads`): parts and builds of these are lost
at resume, the next capture carries the payload forward. A shield in hand is a
core equipment slot. Follow-up: Origins rows in the craft layer.

### 3.12 G-Strike (`beacon_zm`) and challenge rewards

The G-Strike is a tactical offhand; `_savequit_offhand.gsc` routes it as
map-owned (not restored). Challenge box rewards (`O/zm_tomb_challenges.gsc`:
`reward_beacon` :357, `reward_one_inch_punch` :325, double tap :290, packed
weapon :189) are per-player stats/flags read at the box; not saved. Not
refused: the player keeps the stats-backed unlocks only where the stock
re-derives them from persistent stats (unverified, §8).

### 3.13 Easter egg counter

`level.n_ee_robot_staffs_planted` (`O/zm_tomb_ee_main.gsc:73`) and the stage
name. Steps 1-2 are automatic (`ee_all_staffs_crafted` /
`ee_all_staffs_upgraded`, raised by the craft and charge replays themselves);
anything past them is refused `tomb-ee-progress` (R10).

## 4. Capture refusals (complete list, staff lane)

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

## 5. Named residuals (save accepted, listed in the report)

`tomb-gem-lookat`, `tomb-crypt-orb-reshoot`, `tomb-crypt-orb-visual`,
`tomb-refill-soul-lost`, `tomb-biplane-reflight`, `tomb-puzzle-partial-reset`,
`tomb-stat-reincrement`, `tomb-record-respawn`, `tomb-recapture-schedule-reset`,
`tomb-mechz-schedule-unread`, `map-private-state-unobserved:zm_tomb`.

## 6. What Origins still cannot save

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

## 7. Next experiments (device, runnable)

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

## 8. Unverified

* All replay timings and the stub `notify("trigger", player)` path to the tomb
  unitriggers are from the decompiled bodies and the offline model, not from a
  device run.
* E3: whether the revive staff and the upgraded staff share an ammo pool.
* E7: the alternate-mode weapon name reported by the engine.
* That the church box `str_location` rename is not observed by any other
  thread during its 0.25 s window (only `main_quest:799` waits on
  `zone_captured_by_player` in the decompiled tree).
* Whether challenge rewards re-derive from persistent stats at load (§3.12).
