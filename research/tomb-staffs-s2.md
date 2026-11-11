# Origins (`zm_tomb`) staffs, phase S2: pieces, craft, held, charger, upgraded

Owner: researcher, task t_1426f1e7. Date: 2026-11-11. Read-only work: decompiled
PC sources, the OAT weapon dump of the S1 task, one new OAT `mapents` dump into
the researcher scratch dir. No game launch, no device access, no `mod/` change.

This file owns the Origins staff design **after** phase S1. It replaces
[tomb-generators-staffs.md](tomb-generators-staffs.md) §5 (staff table, S1
pristine predicate, S2 prerequisites), the staff rows R8/R9/R10 of its §3.2 and
the `"pristine"` literal of its §3.1/§6. Everything else of that document
(generators, R1-R7, R11, §4 generator replay) stays valid and is not copied.
It also supersedes the "Wonder weapons / quests" and the gramophone part of the
"Position / spawn" rows of [map-compatibility.md](map-compatibility.md) §Origins.
The "Map-owned state" entry of [notes/BACKLOG.md](../notes/BACKLOG.md)
(§"Deferred by the capture task") remains the home of what §12 leaves out.

## Sources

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

## Executive summary (five lines)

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

## 1. Corrections to S1 found by this audit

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

## 2. Element state model (per staff)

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

## 3. Prerequisite (a): the one-shot threads, one by one

Method common to all: the S2 replay **wakes** a thread with the exact event it
waits for, or makes its dereferences harmless, **before** taking the piece with
`player_take_piece` (`OZ/_zm_craftables.gsc:667-703`). No thread is killed (none
has an `endon` we can fire, and GSC has no thread handle).

Guest fact used below: a runtime error is logged and execution continues in the
same function (RECON 2026-11-10 "struct is not an array": 16 errors, both
`+133` and `+195` reached per entity). The design never relies on it; it only
bounds the damage of an unforeseen dereference.

### 3.1 Panzer (fire lower), `main_quest:624-644`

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

### 3.2 Biplane (fire middle), `main_quest:696-751`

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

### 3.3 Zone capture (fire upper), `main_quest:782-816`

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

### 3.4 Dig (water x3), `main_quest:888-903` and `:872-886`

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

### 3.5 Gem plinth, `main_quest:551-612`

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

### 3.6 Ice: the GSC-only case

Covered by §3.4: `arrayremovevalue(level.ice_staff_pieces, piece)` is the exact
stock statement, applied after the index assignment.

### 3.7 Pieces without a thread

Air (3) and lightning (3) parts: static spawns, no drop thread (`grep` of
`piecespawn` in `O/`), direct `player_take_piece`. Lightning `staff_part_count`
gates the tank powerups (`zm_tomb_tank.gsc:115`) and is maintained by the stock
`watch_staff_pickup` on the `pickup` notify (`craftables:749-754`).

---

## 4. Prerequisite (b): chamber door, gramophone, records, portals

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

## 5. Prerequisite (c): craft through the stock place-think path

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

## 6. Prerequisite (d): owner and accessories before any `weapon_change`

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

## 7. Prerequisite (e): charger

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

## 8. Held staff and ammo (item 6)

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

## 9. Replay table and ordered pipeline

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

## 10. Solo phase: all pieces at once (item 7)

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

## 11. Schema prerequisite (f): `tomb.world` v2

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
[script-cap-fusion.md](script-cap-fusion.md) line 220). Condition: no static
reference to a tomb-only or craftables-only script, because an unresolved
qualified reference rejects the whole file on other maps (RECON 2026-11-06).
`maps\mp\zm_tomb_*` **and** `maps\mp\zombies\_zm_craftables` (absent from
TranZit/Die Rise/Nuketown) are resolved with `getfunction(path, name)`,
measured working on the guest ([android-getfunction-probe.md](android-getfunction-probe.md),
`sq_gf_stock = 1`), called only once the map key is `zm_tomb` (missing-module
lookups are unmeasured). Common `_zm_unitrigger`, `_zm_zonemgr`,
`_zm_weapons` may stay static. Lines: estimated 900-1300 GSC in 4 files
(`_savequit_tomb_format`, `_tomb_staffs_capture`, `_tomb_staffs_replay`,
`_tomb_staffs_neutralise`), by measured analogues: Die Rise 4 files 972 lines,
Nuketown 4 files 1361 lines; `sq_maps` today 20 files, 3825 lines, 169 256 bytes.
The estimate is not a measurement.

---

## 12. Remaining refusals and named residuals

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

## 13. Tests that must bite (offline, `tools/`)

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

## 14. Device experiments before writing the replay code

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

## 15. Closed questions for elo

* **Q1** Accept `tomb-stat-reincrement` (stock `player_craft`), or inline the craft
  without stats (exact counters, less stock)? Recommendation: accept.
* **Q2** q=3 crypt chain: visual residual (recommended) or exact fast-forward
  costing ~15-25 s per element at resume?
* **Q3** Make gems shared as a separate gameplay option (BACKLOG)? yes/no.
* **Q4** Ship S1+S2 together as `tomb.world` v1 with this object? yes/no.
* **Q5** EE past step 2: keep `tomb-ee-progress`, or save and drop EE progress
  (planted staffs returned to the player)? Recommendation: keep, open an EE card.

---

## 16. Verified / Unverified

### Verified (artifact cited)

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

### Unverified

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
