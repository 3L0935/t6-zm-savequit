# Origins (`zm_tomb`): capture and replay design for the six generators and the staffs

Owner: researcher, task t_f1614089. Date: 2026-11-11. Read-only work: decompiled
PC sources, one OAT weapon dump into a scratch directory, and read-only `adb`
(`ls`, `sha256sum`). No game launch, no device write, no `mod/` change.

This file owns the Origins generator/staff design. It supersedes the Origins
"design required" lines of [map-compatibility.md](map-compatibility.md)
§Origins (rows Power, Wonder weapons, Perks/machine slots) and of
[stock-maps.md](stock-maps.md) §"Origins: generator power, craftables and quest
stages" for these two subsystems only; it does not copy them. The "Map-owned
state" entry of [notes/BACKLOG.md](../notes/BACKLOG.md) stays the backlog home
for everything this design refuses.

## Sources and platform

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
`/home/elo/SSD2TB/Games/pluto_t6_full_game/zone/all/` (both hashes also in
stock-maps.md fastfile table). `find` under `/sdcard/Emu/pluto_t6_full_game`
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

## Executive summary (five lines)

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

## 1. The six generators: where their state lives

### 1.1 Registry and identity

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

### 1.2 Per-generator table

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

### 1.3 Observable states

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

### 1.4 What stock does on a fresh load (the restored map)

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

## 2. Readability classification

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

## 3. Capture model

### 3.1 Payload `tomb.world` v1 (inside the `power` envelope)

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

### 3.2 Capture predicate (read-only, at `round_boundary`)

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

## 4. Replay

### 4.1 Preconditions (validate, read-only)

* `tomb.world` v1 parses strictly (format module, single declaration).
* Live map: six zones present, all zombie-held, progress 0 (fresh init done:
  flag `capture_zones_init_done`, `:142`). Otherwise `tomb-replay-world-not-fresh`.
* No generator is contested, no recapture flag (should hold on a fresh map).

### 4.2 Order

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

### 4.3 Not doubling the generic paths

* The tomb adapter declares `restore_power` and `capture_power`. Declaring
  `restore_power` is what disables the generic switch
  (`mod/_savequit_power.gsc:37-43`); without it a `generic.switch` "on" would
  call `turn_power_on_and_open_doors` on Origins (§7).
* Generators open no `zombie_door`. Door replay (`_savequit_restore_doors`)
  stays the only door writer; the bunker cleanup and price changes
  (`O/zm_tomb_utility.gsc:1432-1470`, stock-maps.md) are untouched.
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

### 4.4 Residuals (named, not refused)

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

## 5. Staffs

### 5.1 Table: state, read channel, replay channel, S1 verdict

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

### 5.2 S1 pristine predicate (per element e)

All of: `level.craftables_crafted["elemental_staff_<e>"]` not set; every piece
clientfield `piece_staff_zm_*_<e>` == 0; `level.num_staffpieces_picked_up["elemental_staff_<e>"]`
undefined or 0; `quest_state<n>` clientfield == 0; flags `<elem>_puzzle_1_complete`,
`<elem>_puzzle_2_complete`, `staff_<e>_zm_upgrade_unlocked` clear (names:
`fire`, `air`, `ice`, `electric` puzzle prefixes, `O/zm_tomb_quest_*.gsc` init);
no player holds a weapon whose name contains `staff` (except `staff_*_melee_zm`
is impossible without a staff); `staff_player1` == 0 for the solo player.
A failing element names itself: `tomb-staff-progress:fire`.

### 5.3 What S2 needs (not designed here, BACKLOG)

Each is a prerequisite, in this order: (a) a neutraliser for each one-shot piece
thread (ice: `arrayremovevalue(level.ice_staff_pieces, piece)` is pure GSC;
Panzer and biplane threads have no `endon`, so they need `replacefunc`, open
but unproven on the guest, RECON "replacefunc on the Android guest"); (b) chamber
door and gramophone/vinyl replay; (c) craft replay via the stock place-think
path; (d) owner/accessories via `set_player_staff` + `update_staff_accessories`
so `staff_revive_zm` exists before any `weapon_change`; (e) charger state;
(f) a `staffs` object replacing the `"pristine"` literal in `tomb.world` v2.

---

## 6. Schema decision

* **No new schema version.** `tomb.world` v1 lives in the existing `power`
  row (`map_state`, `mod/_savequit_schema.gsc:40`; codec `mod/_savequit_codec.gsc`
  `map_state` branch). The `power` row text is unchanged, so the fingerprint of
  every revision is unchanged. Precedent: `highrise.world` v1 shipped the same way
  ([die-rise-step2-design.md](die-rise-step2-design.md) §7). v8 stays owned by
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

## 7. Defects of today's generic path on Origins (found by this audit)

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

## 8. Tests that must bite (offline, `tools/`)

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

## 9. Next two device experiments (no write until planned by a run card)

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

## 10. Verified / Unverified

### Verified (artifact cited)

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

### Unverified

* That the guest VM executes the FF scripts with identical semantics (same
  standing caveat as map-compatibility.md §Unverified).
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
