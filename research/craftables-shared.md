# Craftables on Mob of the Dead and Origins: one shared layer, one table of rows

Owner: researcher, task t_56da5a70, 2026-11-11. This file owns the name
`research/craftables-shared.md`. Static work only: extracted PC sources and
compiled script assets, the re-extracted stock mapents, the repo's offline
storage contract, and read-only `adb shell sha256sum` / `ls`. No game launch, no
write to the game, prefix or device, no `mod/` change.

**What this document does.** It defines the single craftables layer that both
maps use, and it is the layer that the two existing map designs plug into:

* **PC** = [prison-craftables.md](prison-craftables.md) (task t_9ffdb08e,
  branch `wt/t_9ffdb08e`, commit `0877950`). Its §5-§6 capture/replay machinery
  and §9.3 code layout are **superseded by §3 of this file** (the Mob behaviour is
  unchanged, the code becomes one interpreter plus Mob rows). Its Mob-only parts
  stay valid and owned there: key doors, plane away, fuel cycle, final quest,
  reveal gates, the Mob `prison.world` envelope and its 2048-byte finding.
* **S2** = [tomb-staffs-s2.md](tomb-staffs-s2.md) (task t_1426f1e7, branch
  `wt/t_1426f1e7`, commit `95a6621`). The staffs, their pieces, gems, chargers
  and the `staffs` object stay owned there and are **not** redefined here. Two
  S2 items change hands (§5.3): the gramophone/record piece states and the
  craft-hold refusal.
* Also cited: **S1** = tomb-generators-staffs.md (branch `wt/t_f1614089`, owner
  of `tomb.world` v1), **AL** = prison-afterlife.md (branch `wt/t_2f692f41`),
  **DLC5** = research/dlc5-adapter.md + `mod/_savequit_dlc5_rows.gsc` (branch
  `wt/t_fafc736b`, commit `81667a4`, the "one interpreter, one table of rows"
  precedent).

## 0. Executive summary (five lines)

1. **Common, to the byte**: the compiled `maps/mp/zombies/_zm_craftables.gsc` asset is the same 48 246 bytes in `zm_prison_patch.ff` and `zm_tomb_patch.ff` (SHA-256 `1de03f0c…33a1`; both FFs identical on the phone). Same bootstrap order, same state fields, same shared inventory, same `craftables_crafted` ledger. So the layer is one capture, one plan, one replay and one stock fixture, written once.
2. **Per map, only rows**: Mob gives 5 craftable rows (shield, acid kit, key, plane, fuel; 17 pieces) and Origins gives 3 (drone, shield, gramophone; 12 pieces). Each map also has one header row: its open-table count, one extension integer (Mob `keydoors`, Origins `drone`), and two hooks. The staffs stay in S2.
3. **Elo's solo case is already stock** for every row piece. On both maps shared pieces go to `in_shared_inventory`, with no slot and no limit. The only exceptions are Origins' 4 gems (S2) and Mob's plane and fuel outside forever-solo. Capture stores one letter per piece. Replay needs a single order rule: all crafts first, then all holds.
4. **Refusals: 14 in total.** 11 are common to both maps (4 at capture, 7 at restore), 3 are Mob-only (plane away, fuel before reset, final quest), and Origins' drone, shield and gramophone add none. That is 2 fewer than PC's 16, and S2 loses 2 more (the craft hold is merged into the common one, the gramophone table is lifted). **Schema**: one common `craft` object inside each map's world model. It costs +0 B on Mob (PC's shape) and +58 B on Origins, against +112 B for a per-map named model, with no schema bump.
5. **To measure on the device** (§9): `getfunction` of the 3 `_zm_craftables` entries on both maps; the solo carry (Mob forever-solo sharing, plus Origins drone, shield and records held together, then crafted); and the held drone (its table origin moves by -10000 and it is missing from the core rows), re-granted through the stock body. Separately, a late Origins save is already over the 2048-byte bank with S2 alone (2083 B), as Mob is (PC §9.2): this blocker is pre-existing.

## 1. Evidence and notation

`P/` = `artifacts/map-compatibility/source/zm_prison_patch/maps/mp/`, `O/` =
`artifacts/map-compatibility/source/zm_tomb_patch/maps/mp/`, `OZ/` = `O/zombies/`
(gsc-tool decompiles, **[pc-bc]**: T6 PC x86 bytecode). `R/` =
`artifacts/map-compatibility/raw/` (the compiled script assets as Unlinker wrote
them). `C/` = `artifacts/pc-round-source-recovered/source/patch_zm/` (common
zone; `CZ/` = `C/maps/mp/zombies/`). `E-P/`, `E-O/` = scratch re-extractions `prison-ents/…/zm_prison.d3dbsp.ents`
and `tomb-ents/…/zm_tomb.d3dbsp.ents`. Line numbers of `_zm_craftables.gsc` hold
for both `P/zombies/` and `OZ/` (same file, §2.1).

| Artifact | SHA-256 |
|---|---|
| `zone/all/zm_prison_patch.ff` (PC, and phone 2026-11-11) | `9406051d93926944167af3824ddb9ba2f11c6b40b16df9d752dcb832b48ba109` |
| `zone/all/zm_tomb_patch.ff` (PC, and phone 2026-11-11) | `770d8a2c3558c9e4c981d8d6db6bd67698111f01e8be32423c66b71719b4c2ca` |
| `R/zm_prison_patch/maps/mp/zombies/_zm_craftables.gsc` (48 246 B) | `1de03f0c94a0dacc229e8b4fc31b41c0465f349f5c3ba83dc20dc76f075433a1` |
| `R/zm_tomb_patch/maps/mp/zombies/_zm_craftables.gsc` (48 246 B) | `1de03f0c94a0dacc229e8b4fc31b41c0465f349f5c3ba83dc20dc76f075433a1` |
| `P/zombies/_zm_craftables.gsc` and `OZ/_zm_craftables.gsc` (2921 lines) | `16c5a880008469730850ab2ed22a884ebb83269092693cc4a9a48af2825cc93a` |
| `O/zm_tomb_craftables.gsc` (1384 lines) | `d6a41e663e4ad42d98e354e8216467194ffbc74b1a0733a82dde2745b21fb07f` |
| `P/zm_alcatraz_craftables.gsc` (973 lines) | `b27a67f5…e820` (PC §1) |
| `E-P/` | `30a2a7f6d1fa055c916cecf4232e80c91df803c52fa615ddae8019672b72929b` |
| `E-O/` | `3085e6c9c263fac28335f5fee070da6b017f681ccf126ce57b3bc662a4069de9` |

Extraction tools: `artifacts/map-compatibility/manifest.json` (Unlinker
`fe36b530…`, gsc-tool `0b6ea1d2…`), whose two FF hashes equal the rows above.
Phone: `adb -s 192.168.1.134:40805 shell sha256sum` in
`/sdcard/Emu/pluto_t6_full_game/zone/all/` returned both hashes above;
`scripts/zm/` holds `reviveIconFIX.gsc`, the `sq_*` release and DLC5 folders,
no `zm_tomb`/`zm_prison` folder, and `find -iname '*craftable*'` returns nothing.
The port therefore loads these exact compiled bodies on both maps.

Size measurement: `research/evidence/craftables-shared/measure.py` (offline
contract `tools/lib/savequit_contract.py`, schema v8, bank 8 × 256 B). Reproduce:
`python3 research/evidence/craftables-shared/measure.py` from the worktree root
(output of this run: `research/evidence/craftables-shared/measure.out.txt`).

## 2. The common base, proven at the source

### 2.1 What is identical

| Item | Mob | Origins | Proof |
|---|---|---|---|
| Framework `_zm_craftables` (compiled) | `zm_prison_patch.ff` | `zm_tomb_patch.ff` | same 48 246 bytes, same SHA-256 (§1). Not in the common zone (absent from `CZ/`): each map ships its own copy, and the two copies are byte-equal |
| Bootstrap order | `_zm_craftables::init`, map `include_craftables`, map `init_craftables` (`P/zm_alcatraz_classic.gsc:31-33`), `think_craftables` thread (`:46`) | same, with `randomize_craftable_spawns` (records) between `init` and `include` (`O/zm_tomb_classic.gsc:17-20,27`) | cited lines |
| Registries | `level.zombie_include_craftables[name]` (`include_zombie_craftable`, `:189-198`); the **same struct** aliased as `level.zombie_craftablestubs[name]` by `add_zombie_craftable` (`:141-181`, alias at `:171`); `level.a_uts_craftables` (stubs, `:1217`) | same | one framework |
| Map wrappers | `include_craftable`, `is_craftable`, `is_part_crafted`, `wait_for_craftable`, `check_solo_status` | same bodies, character for character | `P/zm_alcatraz_utility.gsc:14-36,443-449` vs `O/zm_tomb_utility.gsc:201-231` (function-level text compare) |
| Piece fields | `piecespawn.in_shared_inventory` (shared hold, `:694-695`), `.crafting` (`:1317-1332`), `.crafted` (`:1286-1315`), `player.current_craftable_piece` (personal hold, `:698`) | same | PC §2.2 lists writers; not repeated |
| Craft ledger | `craftablespawn.crafted`, `stub.crafted`, `level.craftables_crafted[name] = 1`, notify `<name>_crafted` (`player_finish_craftable`, `:1577-1584`; ledger declared `:25`) | same | |
| Shared inventory | a shared pickup never fills `current_craftable_piece` and never drops (`:672-700`, drop paths `:308-342,633-665` only touch `current_craftable_piece`) | same | |
| Craft rule | `need_all_pieces` craftables accept only when every piece is held; otherwise any held uncrafted piece (`craftable_can_use_shared_piece`, `:1257-1284`); one craft marks **every** held shared piece of that craftable (`:1305-1313`) | same | |
| Open tables | 3 `open_craftable_trigger` stubs (`opentablecraftable`, `:2337-2343`, trigger deleted); a craft copies the source stub's identity into the open table and removes the source (`craftable_transfer_data`, `:1434-1459`); the stub keeps its `origin` | 3 stubs as well (`E-O/`: `-888 2331 -196`, `2312 723 40`, `146.353 -2987.08 108`) | `E-P/` (PC §2.1) and `E-O/` |
| Source stubs of open craftables | `riotshield_zm_craftable_trigger` and `packasplat_craftable_trigger` at z = -1208 | `riotshield_zm_craftable_trigger` and `quadrotor_zm_craftable_trigger` at x = -7040 | `E-P/`, `E-O/`: both maps keep the dedicated stubs outside the playable space and build only on the open tables |
| Completion | `craftable_place_think` calls `onfullycrafted` with **no argument**, stops if it returns false, then removes a `persistent == 0` stub and unregisters it (`:2033-2051`); persistent 1 serves the item (`:2134-2213`) | same | |
| Gates | stats: `level.zm_disable_recording_stats` (`add_map_craftable_stat :2821`, `CZ/_zm_stats.gsc:529-551`); voice: `player.dontspeak` (`CZ/_zm_audio.gsc:479-480`) | same | |
| Shield item | `onbuyweapon_riotshield` | identical body | `P/zm_alcatraz_craftables.gsc:767-774` = `O/zm_tomb_craftables.gsc:767-774`; both shields are registered by `register_equipment_for_level` (`P/zm_prison.gsc:724`, `O/zm_tomb.gsc:947`, `CZ/_zm_utility.gsc:3396-3405`), so the core `equipment` row already captures a held shield on both maps |
| Shield modules | `_zm_riotshield_prison`, `_zm_weap_riotshield_prison` | `_zm_riotshield_tomb`, `_zm_weap_riotshield_tomb` | equal after renaming, except 3 lines outside the grant/health path (`endon("destroy_riotshield")`, ragdoll limit check, `get_round_enemy_array_wrapper`) |
| Shield piece HUD | world clientfields `piece_riotshield_dolly/door/clamp` | same three names (pieces named top/door/bracket) | `P/…craftables.gsc:140-142`, `O/…craftables.gsc:339-341` (versions 9000 vs 14000) |

### 2.2 What diverges (and how the layer absorbs it)

| Divergence | Mob | Origins | Absorbed by |
|---|---|---|---|
| Rows: names, pieces, `need_all_pieces`, `persistent`, triggers, callbacks | PC §2.1 | `O/zm_tomb_craftables.gsc:48-62` (add), `:198-318` (pieces), `:479-519` (triggers) | the row table (§3.2) |
| `craftable_piece_swap_allowed` | 0 (`P/…craftables.gsc:25`) | 1 (default, `:22`) | matters only for personal pieces; no row piece is personal in solo (§4) |
| Open-table prompt | Mob wrapper `prison_open_craftablestub_update_prompt` returns the stock function (`P:44,262-266`) | stock `open_craftablestub_update_prompt` (set by `init`, `:34-39`) | always called through the stub pointer `T.custom_craftablestub_update_prompt` (copied at `:1181-1182`) |
| `level.custom_craftable_validation` | Brutus table lock (`P/zombies/_zm_ai_brutus.gsc:127,2580-2610`; charges the score on a locked table) | `tomb_custom_craftable_validation`: records `level.quadrotor_status.pickup_trig = self.stub` (`O:1099-1131`, line 1103) | row field `precraft` (§3.2): only Origins' drone calls it |
| Persistent-item hooks | none | `level.zombie_craftable_persistent_weapon`, `level.zombie_custom_equipment_setup` (`O:64,66`) | the common grant mirrors the stock serve loop, hooks included (§3.3 G) |
| Piece callbacks | `onpickup_common`: sound + mover + owner (`P:208-216`) | sound + owner + a Samantha conversation thread (`O:605-635`) | identity check by `getfunction` + `!=` (V-callback); story VO named |
| Sharing of row pieces | plane and fuel shared only in forever-solo (`P:76-88,112-124`) | drone, shield, records shared in every mode (15th argument `1`, `O:199-201,211-213,710-716`) | capture reads live `is_shared` (C-not-shared) |
| Stub creation pace | immediate | 2 stubs per network frame (`craftable_wait_your_turn`, `O:457-477`) | readiness counts the row stubs (V-not-ready) |
| Late stub | `refuelable_plane` stub only after flag `spawn_fuel_tanks` (`P:182-197`) | none | row flag `late` (letter `N`) |
| Drone as an item | n/a | registered by `_zm_equipment::register_equipment` only (`OZ/_zm_ai_quadrotor.gsc:24`), **not** by `register_equipment_for_level`; `inventoryType item`, `offhandSlot Equipment` (OAT weapon dump `tombff/out/weapons/equip_dieseldrone_zm`, sha `760bc4ff…`) | the core `equipment` row never stores a held drone (`mod/_savequit_capture.gsc:246-259` reads `level.zombie_equipment_list`); it is flagged only as `unclaimed:equip_dieseldrone_zm` by `_savequit_offhand::cross_check` (`mod/_savequit_offhand.gsc:96-127`). Origins header extension `drone` (§5.2) |
| Table origin moves | never | a held or flying drone calls `trigger_off` on its **table stub** (`quadrotor_set_unavailable`, `O:1033-1038`), which moves `stub.origin` by -10000 in z and keeps the real one in `stub.realorigin` (`C/common_scripts/utility.gsc:1033-1041`) | table identity = `realorigin` when defined (guard G-origin) |

## 3. The single layer

### 3.1 Files and functions (for the code card)

Shipped in `sq_maps` (stock BO2 map extensions, `mod/bundles.json`), with no new
release file. The fusion counts files, not sources: script-cap-fusion.md,
family-bundles.md.

| File | Content |
|---|---|
| `mod/_savequit_craft_rows.gsc` | **the table**: `rows()` returns one header row per map and one row per craftable (§3.2). Rows are carried in a struct, not a plain array argument, like `_savequit_dlc5_rows.gsc` (a plain array argument is not shared on the T6Requiem VM, DLC5 rows comment); no struct subscript (RECON 2026-11-10 guest rule, S2 S20) |
| `mod/_savequit_craft_format.gsc` | the single declaration of the `craft` object (§7.1): builder and strict parser, lengths and ranges driven by the rows |
| `mod/_savequit_craft.gsc` | the interpreter: `capture(header)`, `plan(plan, data, header, player)` (called from the map's `plan_world`, `mod/_savequit_restore.gsc:102-106`), `replay(plan, player, hooks)`, `readback(plan, player)`, plus the primitives S2 may reuse: `guards_on/off`, `take(piecespawn, player)`, `craft_at(stub, player)` |

PC §9.3 planned `_savequit_prison_craft.gsc` and
`_savequit_prison_craft_format.gsc`: replaced by the three files above, plus the
Mob hooks (key doors, fuel projection, Mob-only capture checks), which live in
the Mob adapter next to AL's machines. Origins gets no craft file: its two hooks
are a few lines in the tomb adapter.

Lookups: `maps/mp/zombies/_zm_craftables::player_take_piece`, `::player_craft` and
`::craftablestub_remove` are resolved with `getfunction` only once the map key
matches a header row. `_zm_craftables` is outside the common zone, and an
unresolved qualified reference rejects the whole fused file on other maps (S2 §11
and RECON 2026-11-06, same rule as `_savequit_buildables_replay.gsc:16-17`).
Map callbacks are never called by name: the layer calls them through the pointers
the stock code already holds (`stub.craftablestub.onfullycrafted`,
`T.custom_craftablestub_update_prompt`, `level.custom_craftable_validation`,
`level.zombie_craftable_persistent_weapon`, `level.zombie_custom_equipment_setup`,
`level.zombie_include_craftables[x].onbuyweapon`). It looks them up by name only
for the identity check V-callback. Common modules (`_zm_unitrigger`,
`_zm_equipment`) stay static.

### 3.2 The table (one place; the map supplies nothing else)

**Header row** (one per map):

| Field | Mob | Origins |
|---|---|---|
| `map` | `zm_prison` | `zm_tomb` |
| `open_tables` | 3 | 3 |
| `ext` (name, range) | `keydoors`, 0-31 (PC §5.1) | `drone`, 0-1 (§5.2) |
| `hooks` (function pointers given by the map adapter at registration) | `ext_capture`, `ext_check` (PC C5 key/steering coherence, C6-C8), `ready` (PC §6.1 nixie + master-key side), `before_crafts` (PC §6.3 step 2, key doors), `after` (PC §8 fuel projection) | `ext_capture` (drone held), `ext_check` (drone flags, §5.2), `ready` (`level.quadrotor_status` defined) |

**Craftable rows** (row order and piece order define the `pieces` letters):

| Map | Craftable | Pieces (registration order) | Table | `need_all` | `persistent` | Flags | `precraft` | `grant` |
|---|---|---|---|---|---|---|---|---|
| Mob | `alcatraz_shield_zm` | dolly door clamp | open | 1 | 1 | | | `equipment` |
| Mob | `packasplat` | case fuse blood | open | 1 | 0 | `locate=blundergat_upgrade` | | |
| Mob | `quest_key1` | p6_zm_al_key | none (pieces only) | - | - | `early` | | |
| Mob | `plane` | cloth engine fueltanks steering rigging | fixed | 0 | 0 | | | |
| Mob | `refuelable_plane` | fuel1 fuel2 fuel3 fuel4 fuel5 | fixed | 0 | 0 | `late`, `replay=none` (PC §8 projection) | | |
| Origins | `equip_dieseldrone_zm` | body brain engine | open | 1 | 1 | | `validate` | `ext:drone` |
| Origins | `tomb_shield_zm` | top door bracket | open | 1 | 1 | | | `equipment` |
| Origins | `gramophone` | vinyl_player vinyl_master vinyl_air vinyl_ice vinyl_fire vinyl_elec | fixed | 0 | 1 | | | |

Sources: Mob PC §2.1. Origins: add/need_all at `O:48,51,62`; pieces at
`O:199-208,211-222,297-317` (`add_craftable_piece` order); persistent from the
trigger-think arguments `O:482,488,518`; open tables from `make_zombie_craftable_open`
`O:50,53`. `need_all` and `persistent` are **expectations**: the interpreter
reads the live `craftablestub.need_all_pieces` and `stub.persistent`, and a
mismatch is C-unobservable/V-live-mismatch. That turns a third-party or modified
map into a refusal instead of a wrong replay.

Field meanings (closed vocabulary, interpreted only by `_savequit_craft`):
`table` = `open` (built on one of the header's open tables), `fixed` (the
craftable's own stub, found by `equipname`), `none` (pieces only); `locate` =
targetname of the entity whose origin marks the table once a `persistent 0`
open stub left the registry (`P:733-741`); `early` = hold before
`before_crafts`; `late` = letter `N` allowed (stub not spawned yet); `replay=none`
= captured and validated, not replayed (the map hook names it); `precraft =
validate` = call `proxy [[level.custom_craftable_validation]](player)` with
`proxy.stub = T`, mirroring `:1979-1984`, and require `true`; `grant` = how a held
crafted item is restored (§3.3 G).

The staffs (`elemental_staff_*`) are deliberately **not rows**: their pieces have
reveal threads, a personal gem and a teleport plinth, all modeled by S2 §2-§3.
S2 calls the primitives `guards_on/off`, `take` and `craft_at` instead of
writing its own copies (§5.3).

### 3.3 Interpreter

**Capture** (round boundary, synchronous, before `start_of_round` as PC §5.2;
returns `undefined` with `level.sq_error` on the first failing rule):

1. For each row, check the live registry: the craftable exists, `a_piecestubs`
   names equal the row's in order, `generated_instances ≤ 1`, `need_all` and
   `persistent` match, the open-table origin set has exactly `open_tables`
   distinct points (live stubs with `targetname == "open_craftable_trigger"`
   plus `locate` origins). Else **C-unobservable**.
2. For each row piece: `is_shared != 1`, or `player.current_craftable_piece`
   belonging to a row craftable, gives **C-not-shared**. `crafting == 1` (on any
   craftable, staffs included) gives **C-crafting**. Then the letter:
   `crafted` → `C`; `in_shared_inventory` → `H`; model and unitrigger defined →
   `F`; no piecespawn on a `late` row → `N`; anything else → C-incoherent.
3. Tables: for each `open` row whose pieces are all `C`, take the stub with
   `targetname == "open_craftable_trigger"` and `equipname ==` the craftable, or
   the `locate` entity. Its point is `realorigin` if defined, else `origin`
   (**G-origin**). The table char is its index in the ascending order of the
   origin set; `-` when not all `C`.
4. Coherence (**C-incoherent**): a `need_all` row with 1 or 2 `C`; all `C`
   without a matching table; `craftables_crafted[name]` disagreeing with all `C`;
   `N` mixed with other letters; then the map's `ext_check`.
5. `ext = hooks.ext_capture()` (range-checked by the format).

**Plan** (read-only, from the map's `plan_world`): strict parse of `craft`
(**V-bad-shape**, which also rejects a shield id in the core `equipment` row
without its row's `CCC`); remove each `grant=equipment` row's id from
`plan.equipment`, so the core never `giveweapon`s a shield
(`mod/_savequit_restore.gsc:495-505` skips the shield health init); record the
grants for step G.

**Replay** (world phase, one transaction, all refusals before the first
mutation, then `rt.restore_irreversible`):

0. Readiness, polled up to 10 s: every row stub present (by `equipname`, open
   tables counted), every non-`late` piecespawn spawned, then `hooks.ready()`.
   Else **V-not-ready**. Live checks: V-live-not-fresh, V-live-mismatch,
   V-entry-unresolved, V-callback-unknown (§6).
1. `guards_on`: save, then set `level.zm_disable_recording_stats = 1` and
   `player.dontspeak = 1` (PC §6.3 step 0, now for both maps).
2. Early holds: `take` every `H` of `early` rows (Mob key).
3. `hooks.before_crafts()` (Mob: key doors 1→5, door 5 before steering, PC §6.3
   step 2).
4. **Crafts, one craftable at a time** (rule **R0**):
   * `open` row with `CCC`: `take` its pieces; `T` = the open table of the saved
     index (`equipname == "open_table"` in a fresh world); call
     `T [[T.custom_craftablestub_update_prompt]](player)`; require
     `T.n_open_craftable_choice == 0` and one available craftable (the prompt
     has now set `T.equipname` to the craftable, `:1791-1794`); **then**, for
     `precraft=validate`, call the validation proxy. That is the stock order: the
     prompt runs on trigger refresh, before the use that runs the validation, and
     `tomb_custom_craftable_validation` only records the table when
     `T.equipname` is already the drone (`O:1101-1103`). Then
     `player_craft(T.craftablespawn)`.
   * `fixed` row with any `C` (and `replay` not `none`): `take` exactly the `C`
     pieces; `player_craft(stub.craftablespawn)`.
   * Then, **in the same execution slice, no wait**, if the craftable is
     complete, mirror `:2033-2051` once: `b = stub [[stub.craftablestub.onfullycrafted]]()`
     when defined; stop if false; `persistent == 0` → `craftablestub_remove` +
     `unregister_unitrigger`. This is the stock order. The acid kit's machine
     reads `m_upgrade_machine` on resume (PC T12), and the drone's
     `onfullycrafted_quadrotor` (`O:756-765`) reads the `pickup_trig` that
     `validate` just set.
5. Holds: `take` every remaining `H` of every row (`replay=none` rows excepted).
6. **G, grants**, mirroring the stock serve loop `:2173-2210` without its
   `sethintstring` (there is no trigger entity remotely, the same rule S2 §6
   applies to staffs): `proxy.stub = T`. If `level.zombie_craftable_persistent_weapon`
   is defined and `proxy [[…]](player)` is true, stop. If `level.zombie_custom_equipment_setup`
   is defined and `proxy [[…]](player)` is true, stop. Otherwise `equipment_buy`,
   `giveweapon`, `setweaponammoclip(…, 1)`, then `onbuyweapon` (or action slot 1),
   and `T.hint_string = str_taken`. The shield goes through the last branch on
   both maps (both Origins hooks return false for it, `O:1135-1178`,
   `O:1057-1084`). The drone goes through `setup_quadrotor_purchase`, the stock
   body that gives the item, sets action slot 2, takes the table offline and
   starts `quadrotor_watcher` (`O:1055-1084`).
7. `hooks.after()` (Mob fuel projection, named).
8. `guards_off`: restore both saved values exactly, including `undefined`.
9. **Readback**, terminal on mismatch (`T1 restore: craft readback <detail>`):
   each piece letter equals the save; `craftables_crafted` per row; open tables'
   `equipname` and `persistent`; granted items held exactly once; then the map's
   readback (PC §6.3 step 7 plane fields; Origins `quadrotor_status.crafted`,
   `picked_up`, `pickup_trig == T`).

`take` = guarded `player_take_piece`: the piece's model and unitrigger must be
defined and the piece neither held nor crafted (each piece is taken at most once,
no duplicate possible); afterwards it reads `in_shared_inventory == 1` back.

## 4. The solo case: carry every piece at once (treated once, both maps)

* **Stock already allows it** for every row piece. A shared pickup sets
  `in_shared_inventory` and never touches `current_craftable_piece`
  (`player_take_piece`, `:667-703`), so there is no slot, no limit and no swap,
  and nothing is dropped on down or death (`:308-342,633-665`). A `need_all`
  craftable (shields, acid kit, drone) is built in one hold with all its pieces
  (`:1264-1273`); a partial one (plane, fuel, gramophone) crafts every held piece
  in one hold (`:1276-1281,1305-1313`). Origins shares drone, shield and records
  in every mode. Mob shares shield, acid and key always, and plane and fuel in
  forever-solo (`check_solo_status`, identical on both maps, §2.1).
* **Not stock**: Origins' 4 gems are personal on every mode (one at a time; S2
  §10, gameplay option S2 Q3) and Mob's plane/fuel pieces are personal outside
  forever-solo. The round trips elo wants to avoid exist only there. A save in
  that state is refused (C-not-shared) rather than modeled, because v1 is solo.
* **Capture**: one letter per piece, no slot list, no owner (`piece_owner` is
  cosmetic, written by `onpickup_common` and cleared by `ondrop_common` on both
  maps). Multiple held pieces of several craftables are the normal case.
* **Replay**: the only consequence is R0 (§3.3 step 4 before 5). A held piece
  of craftable X would be consumed by X's craft (`:1305-1313`). And with two
  `need_all` open craftables fully held at once, the open prompt lists both and
  starts the `choose_open_craftable` HUD/input thread (`:1795-1799,1688-1753`)
  instead of choosing. Crafts first, one craftable at a time, then all holds.
* **Measure on the device** (§9 E-C2): Mob runtime `level.is_forever_solo_game`
  and plane `is_shared` (PC E2); Origins: hold the 3 drone, 3 shield and 2
  records at once, read `in_shared_inventory` and the `piece_*` world
  clientfields, craft the drone at an open table while the shield is fully held
  (expect the stock chooser: 2 available), then craft both. S2 E6 (staff parts)
  runs in the same session.

## 5. What each map adds

### 5.1 Mob (owned by PC; listed, not restated)

Rows of §3.2. Hooks: `keydoors` extension and key-door replay (PC §5.1, §6.3
step 2, Q3); Mob capture checks C6 plane away, C7 fuel before reset, C8 final
quest (PC §5.2); fuel projection `prison-craft:fuel-cycle-projected` (PC §8,
Q1); readiness (nixie link, master-key side; PC §6.1); reveal gates and their
named omissions (PC §2.3, §6.4); the Brutus lock named `prison:brutus-lock:<table>`.
Mob never sets `precraft`: the Brutus validation would charge the score on a
locked table (`_zm_ai_brutus.gsc:2594-2606`), and a fresh world has none.

### 5.2 Origins: drone, shield, gramophone (new here)

**Drone `equip_dieseldrone_zm`** (`O:48-50,198-208,756-765,836-1084`).

| Live state at the boundary | Read | Saved | Replay |
|---|---|---|---|
| pieces F/H, not crafted | letters | letters, `drone 0` | holds |
| crafted, on its table, available | `quadrotor_status.crafted 1`, `picked_up 0`, flag `quadrotor_cooling_down` clear | `CCC` + table, `drone 0` | craft with `precraft=validate` (sets `pickup_trig`), `onfullycrafted_quadrotor` once |
| held by the player | `picked_up 1`, `player hasweapon("equip_dieseldrone_zm")` | `drone 1` | as above, then grant G → `setup_quadrotor_purchase` |
| flying or returning | `picked_up 1`, no weapon (`level.maxis_quadrotor` or a returning vehicle; flight ≤ 80 + 10 s, return ≤ 30 s, `O:960-996`) | `drone 0` | **projected**: on its table, available. Named `tomb-craft:drone-away-projected` |
| cooling down | `picked_up 0`, flag `quadrotor_cooling_down` (60 s, `O:998-1031`) | `drone 0` | **projected**: available now. Named `tomb-craft:drone-cooldown-dropped` |

`ext_check`: `drone 1` without `CCC`, or `picked_up 1` with `crafted 0`, is
C-incoherent. Flags `ee_maxis_drone_retrieved` and `ee_quadrotor_disabled` are
only written by EE steps 4, 5 and 8 (`O/zm_tomb_ee_main.gsc:468-485`,
`ee_main_step_4/5/8`), which S2's `tomb-ee-progress` already refuses (S2 §7, EE
accepted only up to `step_2`): no drone refusal is added. The flying/cooling
projection is the stock end state (the drone returns to its table, then cools
down), so the player resumes slightly ahead in time, never with a second drone.
`setup_quadrotor_purchase` refuses a second drone itself (`O:1059-1066`).

**Shield `tomb_shield_zm`**: a common `need_all` open-table row, the same case
as Mob's shield. Held → core `equipment` row → plan strip + grant G (stock
`equipment_buy` path, identical `onbuyweapon_riotshield`). Damage and a planted
shield are the common named omissions of §6.3.

**Gramophone `gramophone`** (a fixed table `gramophone_craftable_trigger`,
`need_all 0`, persistent 1, no `onfullycrafted`; `O:62,297-318,515-519`). Its six
pieces are the gramophone itself and the five records. The main quest consumes
them **only** through the pickup notifies `gramophone_<piece>_picked_up`
(`watch_part_pickup`, `O:718-726`; `watch_gramophone_vinyl_pickup`,
`O/zm_tomb_main_quest.gsc:209-234`) and flags (`gramophone_placed`, `:280-312`,
`:357-401`). No quest line reads `in_shared_inventory` or `crafted` (grep of `O/`).
So a record crafted at the gramophone table (`C`) is replayed exactly by the
common `fixed` path, and the door and portal threads see the same pickup notifies
in both cases. The table sits at `2716 5584 -328` (`E-O/`), next to a start-zone
window barrier (`zbarrier` `2720 5591 -337`, `initial_spawn_points` 86-89 u away).
It is plausibly reachable; reachability stays Unverified (S2 E6).

### 5.3 Staffs and the hand-over with S2

* Staff parts, gems, crafts, stages, charger, ammo, puzzles and the `staffs`
  object: **S2**, unchanged.
* S2 §4 step 1 ("`player_take_piece` on each taken `gramophone` piece") is
  executed by the common layer. The gramophone row's letters become the
  record/gramophone source of truth, and S2's `g[2]` records mask is derivable
  (`H` or `C` = taken). Q1 decides whether S2 drops it. The common replay runs
  inside S2's pipeline **at the start of S2 §9 step 5** (records before door),
  after S2 steps 3-4. Nothing in drone, shield or gramophone depends on
  generators or neutralisers, and staff crafts only consume staff pieces
  (`craftable_set_piece_crafted` iterates its own `a_piecespawns`).
* S2's `tomb-gramophone-table` refusal is **lifted** (crafted records replayed,
  §5.2), and `tomb-staff-crafting:<e>` becomes the common C-crafting (one check
  over every craftable).
* S2 §5 "craft through the stock path, `onfullycrafted` once, stub stays
  registered" is the common `craft_at` with a `fixed` stub; S2 §5's statement
  and the common step 4 are the same mirror of `:2033-2051`.
* Stats: the common guards apply to the whole Origins world replay, which
  removes S2's residual `tomb-stat-reincrement` and settles S2 Q1 the way PC
  already chose (Q2 below confirms).

## 6. Refusals and named omissions

### 6.1 Common to both maps (11)

| # | Label | Side | Rule | Replaces |
|---|---|---|---|---|
| 1 | `refuse:craft-unobservable:<map>` | capture | §3.3 capture step 1 | PC C1 |
| 2 | `refuse:craft-not-shared:<craftable>.<piece>` | capture | §3.3 capture step 2 | PC C2 + C3 (merged: forever-solo only matters through live `is_shared`; one player is already enforced by the session, `mod/_savequit_session.gsc:87`) |
| 3 | `refuse:craft-crafting:<craftable>` | capture | any `crafting == 1` (transient, 3 s hold) | PC C4, S2 `tomb-staff-crafting:<e>` |
| 4 | `refuse:craft-incoherent:<craftable>` | capture | §3.3 capture step 4 (+ map `ext_check`) | PC C5 |
| 5 | `refuse:craft-bad-shape` | restore | strict parse (§7.1) | PC V1 |
| 6 | `refuse:craft-live-not-fresh` | restore | a live row piece held/crafted, a row stub crafted, an open table transferred, ledger non-empty, plus map extras (Mob doors/fuel stub, Origins `quadrotor_status.crafted`) | PC V2 |
| 7 | `refuse:craft-live-mismatch` | restore | live registry fails capture rule 1 or 2 | PC V3 + V4 (merged) |
| 8 | `refuse:craft-entry-unresolved:<fn>` | restore | a `getfunction` of §3.1 undefined (lookups only after the header map matches) | PC V5 |
| 9 | `refuse:craft-callback-unknown:<craftable>.<piece>` | restore | a piece `onpickup`/`oncrafted` or a stub `onfullycrafted` `!=` the `getfunction` of the name in the map's script | PC V6 |
| 10 | `refuse:craft-world-not-ready` | restore | readiness timeout (§3.3 step 0) | PC V7 |
| 11 | `refuse:craft-save-predates-craftables` | restore | a v6-v8 save of a header map, or a world model without `craft`: a full run and an empty one are indistinguishable. On Origins S1 R11 already fires first for v6-v8 | PC §9.1 |

### 6.2 Map-only

* **Mob (3)**: `prison-plane-away`, `prison-fuel-before-reset`,
  `prison-final-quest` (PC C6-C8; AL's own refusals stay AL's).
* **Origins drone, shield, gramophone (0)**: the drone states are projected or
  already refused by S2's EE rule (§5.2).
* Count: **14 labels for the layer** (11 + 3). PC had 16 (8 + 8); S2 drops 2
  (merged crafting, lifted gramophone table).

### 6.3 Named omissions (save accepted, listed in the report)

Common: `craft:floor-spawn-rerolled:<craftable>` (pieces with several spawn
structs are re-rolled on every load, `piece_pick_random_spawn :824-848`: Mob
shield and acid; Origins drone body/engine (brain has one struct), shield, and
records via `randomize_craftable_spawns`, which absorbs S2's
`tomb-record-respawn`); `craft:shield-damage-reset` (`shielddamagetaken` not
replayed, both shields); `craft:planted-shield` (owned by the `deployed` row,
buildables-deployed-replay.md §3); `craft:story-vo-may-play` (map VO outside
`create_and_play_dialog`: Mob `escape_flight_vo`, Origins Samantha lines from
`piece_pickup_conversation` and `quest_progressed`).
Mob: PC §6.4 list. Origins: `tomb-craft:drone-away-projected`,
`tomb-craft:drone-cooldown-dropped`.

## 7. Schema: one common object in the existing envelopes

### 7.1 Decision

* **The `craft` object is common**: `{"pieces": <string>, "tables": <string>,
  "<ext>": <int>}`. `pieces` has one letter per row piece in table order
  (alphabet `F H C N`, `N` only on `late` rows, all-or-none per row); `tables`
  has one char per `open` row (`0`..`open_tables-1` or `-`, two rows never share
  an index); `<ext>` is exactly the header's extension key in its range. No other
  key, no `null`. One format module parses it for both maps.
* **It lives inside each map's world model**, in the `power` envelope:
  `prison.world` v1 = `{perk, craft}` (PC §9.1, unchanged, its `craft` already
  has this shape) and `tomb.world` gains a `craft` key next to `gen`, `lost`,
  `staffs` (S1 §6 / S2 §11). No schema version, no row, no codec type, no
  fingerprint change (the `power` row text is unchanged, `mod/_savequit_schema.gsc:41`).
* Rejected: (a) a per-map model (two parsers, two behaviours, which is the
  divergence elo wants to avoid, and it costs more, §7.2); (b) the core `craftables`
  row (`level.buildables_built`, type `flags`, `mod/_savequit_schema.gsc:42`):
  carrying letters needs a new codec type, hence schema v9, a fingerprint
  change and edits to its two current readers (`_savequit_generic.gsc:145-152`,
  `_savequit_highrise.gsc:198-241`), for no byte gained.

### 7.2 Measured cost (offline, `measure.py`)

| Payload | Bytes |
|---|---:|
| `craft`, Mob worst (PC shape, now the common shape) | 58 (**+0** vs PC) |
| `craft`, Origins (any state, fixed lengths) | 49 |
| Origins per-map named alternative (`{"drone":{…},"shield":{…},"gramophone":…}`) | 103 |
| `tomb.world` S2 worst (my reproduction of S2 §11; S2 itself measured 359) | 406 |
| + common `craft` | 464 (**+58**) |
| + per-map named craft | 518 (+112) |

Whole save, synthetic late Origins solo (round 38, upgraded fire staff + 2
upgraded guns, 5 perks, shield, full offhand):

| Doors / debris opened | v8 today | + S2 typical `tomb.world` | + common `craft` | + S2 worst + `craft` |
|---|---:|---:|---:|---:|
| 0 / 0 | 1336 | 1511 | 1569 | 1735 |
| 3 / 3 | 1598 | 1773 | 1831 | 1997 |
| 7 / 6 (all) | 1908 | **2083** | 2141 | 2307 |

**Pre-existing blocker, not caused here**: a fully opened late Origins save
exceeds the 2048-byte bank with S2's object alone (2083 B), as a late Mob save
does in plain v8 (2240 B, PC §9.2; reproduced: 2240). The store refuses it
("payload exceeds fixed bank capacity", `mod/_savequit_store.gsc:327`).
Acceptance of both maps depends on BACKLOG P8 (capacity ×2), not on this layer,
which adds 0 B on Mob and 58 B on Origins.

## 8. Tests that must bite (offline, `tools/lib/craft_tests.py`)

**One fixture for both maps**: `tools/lib/craftables_stock_fixture.js`
instruments the extracted `_zm_craftables.gsc` once, which is valid because both
copies are byte-identical (§2.1). It loads either map's `include_craftables` /
`init_craftables` bodies on top, like `turbine_stock_fixture.js`. This replaces
the planned `prison_craft_stock_fixture.js` (PC §10). Every test runs on **both**
header rows unless marked.

| Test | Guard / refusal | Red when |
|---|---|---|
| `craft_format_roundtrip` | §7.1 single declaration | any valid state of either map is not byte-identical after a round trip |
| `craft_format_rejects` | #5 bad-shape | wrong length/alphabet; `N` on a non-late row or mixed; `CHC` on a `need_all` row; a table char without `CCC`; two equal table chars; ext out of range or a foreign ext key; `null`; an extra key; a shield id in `equipment` without `CCC` |
| `craft_rows_match_stock_registration` | §3.2 table | a row's piece names or order differ from the extracted `include_craftables` of its map, or `need_all`/`persistent` differ from the extracted `add_zombie_craftable` / trigger-think arguments |
| `craft_capture_table_uses_realorigin` | G-origin | with the drone held (`trigger_off` applied to its table), the table index is computed from `origin` |
| `craft_capture_refuses_unobservable` | #1 | a missing row craftable, a 4-piece shield or an open-table set of size 2 yields a payload |
| `craft_capture_refuses_not_shared` | #2 | Mob `is_forever_solo_game = 0` (plane `is_shared 0`) or a row piece in `current_craftable_piece` yields a payload; an Origins gem in `current_craftable_piece` **does** refuse (must not: gems are S2's) |
| `craft_capture_refuses_crafting` | #3 | `crafting = 1` on any craftable, staffs included, yields a payload |
| `craft_capture_refuses_incoherent` | #4 | each listed incoherence alone (incl. Origins `drone 1` without `CCC`) yields a payload |
| `craft_restore_refusals_before_mutation` | #6-#10 | the mock records any mutation before each refusal |
| `craft_legacy_save_refused` | #11 | a v6-v8 save, or a world model without `craft`, of either map reaches mutation |
| `craft_replay_crafts_before_holds` | R0 | a held piece of the same craftable is consumed, or the open prompt sees two available craftables (Origins: drone `CCC` + shield `HHH`) |
| `craft_replay_onfullycrafted_once_same_slice` | §3.3 step 4 | a `wait` between `player_craft` and `onfullycrafted` (acid machine undefined), a second call by the layer, or a persistent-0 stub left registered |
| `craft_precraft_validate_sets_pickup_trig` | drone row | `onfullycrafted_quadrotor` runs with `pickup_trig` undefined |
| `craft_each_piece_taken_once` | `take` guard | a second `player_take_piece` on one piece |
| `craft_guards_gated_and_restored` | steps 1/8 | a stat or `create_and_play_dialog` call passes, or either value is not restored (incl. undefined) |
| `craft_grant_mirrors_serve_loop` | G | a shield id reaches the core `restore_equipment`; a shield or drone granted twice; `sethintstring` called on the proxy; the drone granted without `quadrotor_watcher` |
| `craft_readback_terminal` | step 9 | a flipped letter ends in a soft failure |
| `craft_no_static_craftables_ref` | §3.1 | a `_zm_craftables::` literal in `mod/`, or a lookup reachable while the map key matches no header row (merges PC T22 and S2 S4's craftables half) |
| `craft_world_models_keep_power_row` | §7.1 | `prison.world` accepts a third key, `tomb.world` lacks `craft`, or the `power` row text changes |
| `craft_rows_guest_safe` | guest rules | a plain array passed as argument or a struct subscript in the three craft files (S2 S20 rule) |
| Origins only: `tomb_drone_away_projected_named`, `tomb_drone_cooldown_dropped_named` | §5.2 | a flying/cooling drone is refused, restored held, or not named |
| Origins only: `tomb_gramophone_crafted_records_replayed` | §5.2/§5.3 | a `C` record is refused, or replay differs from the fixture's stock craft at the gramophone stub |
| Mob only | PC T8, T9, T13, T14, T19, T23 | as PC §10 |

PC T1-T7, T10-T12, T15-T18, T20-T22 are absorbed by the common rows above. S2
S10 (`tomb_craft_once_registered`) keeps its staff-specific mutations and runs on
the shared fixture.

## 9. Next three device experiments (no write until a run card plans them)

1. **E-C1, lookups on both maps** (Android, then PC): on `zm_prison` and on
   `zm_tomb`, `getfunction("maps/mp/zombies/_zm_craftables", n)` for
   `player_take_piece`, `player_craft`, `craftablestub_remove`, plus each callback
   name the rows check (Mob: PC E1 list; Origins: `onpickup_common`,
   `ondrop_common`, `onfullycrafted_quadrotor`). Write `sq_gf_*` lab dvars,
   then read them with `adb -s 192.168.1.134:40805 shell grep sq_gf
   /sdcard/Emu/pluto_t6_full_game/players/config_zm.cfg`. Expected: all 1. A 0
   keeps #8 or #9 for that name.
2. **E-C2, solo carry** (§4): one Mob session (forever-solo flag and plane
   `is_shared` after `start_zombie_round_logic`, PC E2) and one Origins session
   (3 drone + 3 shield + 2 records held together, all `in_shared_inventory = 1`
   and `piece_*` clientfields at 1; drone craft while the shield is fully held
   shows the chooser; then both crafts succeed; S2 E6 in the same run).
   Expected: `1`, `1`, all held, chooser seen. A non-shared reading turns that
   map's rows into #2 refusals.
3. **E-C3, held drone**: Origins, craft and pick up the drone, then at the
   boundary log its table stub `origin`/`realorigin`, whether `equip_dieseldrone_zm`
   appears in `getweaponslistprimaries()` and in the save's `equipment`, and
   `level.sq_capture_unclaimed`. Then restore a lab save with `drone 1` and check
   the item in action slot 2, a deploy, the return to the same table and the
   cooldown. Expected: z shifted by -10000, absent from both core rows,
   `unclaimed:equip_dieseldrone_zm`, then a normal deploy and return.

## 10. Closed questions for elo

* **Q1.** Gramophone/record piece states: owned by the common `craft.pieces`
  (default; S2 drops its `records` mask, and the `tomb-gramophone-table` refusal
  goes away), or left in S2 (the refusal stays)?
* **Q2.** Stats during replay: gated off on both maps (default; exact counters,
  PC's choice, closes S2 Q1), or accept `tomb-stat-reincrement` on Origins only?
* **Q3.** Drone flying or cooling at the boundary: projected to "available on
  its table" (default, named), or refused (transient, up to ~3 min)?
* **Q4.** Ship `craft` in the same `tomb.world` version as `staffs` (default),
  or later with a `tomb.world` version bump?

## 11. Verified / Unverified

### Verified (artifact cited)

* Byte identity of the compiled `_zm_craftables` asset in both patch FFs, and
  identity of the decompiled text (§1, SHA-256).
* Device FF parity for both patch FFs and the absence of any craftables or
  per-map script override on the phone (adb read-only, 2026-11-11).
* Identical bootstrap order; identical map wrappers (function-level compare);
  identical `onbuyweapon_riotshield`; shield modules equal except 3 lines
  outside the grant path (§2.1).
* Every divergence in §2.2 (cited lines), including the drone's table `trigger_off`
  moving the stub origin (`O:1033-1038`, `C/common_scripts/utility.gsc:1033-1041`)
  and the drone's absence from `level.zombie_equipment_list`.
* Origins rows: names, piece order, `need_all`, `persistent`, open/fixed tables,
  sharing argument (`O/` lines of §3.2); 3 Origins open tables and the off-map
  source stubs (`E-O/`).
* The main quest consumes gramophone pieces only through pickup notifies and
  flags (grep of `O/`).
* Drone EE flags written only by EE steps 4, 5 and 8.
* Stats and voice gates (`C/` lines); stock completion order (`:2033-2051`)
  and serve loop (`:2134-2213`).
* Payload sizes (offline contract, `measure.py`), including the late Origins
  overflow with S2's object.

### Unverified

* U1. `getfunction` of the `_zm_craftables` entries and row callbacks on the
  guest for both maps (E-C1).
* U2. Runtime sharing in solo (Mob forever-solo, Origins drone/shield/records)
  and the chooser behaviour (E-C2).
* U3. `getweaponslistprimaries` excluding `equip_dieseldrone_zm` (inventory
  type `item`): inferred from the weapon file, not read at runtime (E-C3, S2
  E7).
* U4. A proxy struct as `self` for `level.custom_craftable_validation`,
  `zombie_craftable_persistent_weapon` and `zombie_custom_equipment_setup` on the
  guest VM: those bodies only read `self.stub` fields (`O:1055-1178`), but this
  was not run (E-C3).
* U5. Reachability of the gramophone table (S2 E6); harmless either way, since
  `C` records now replay.
* U6. Open-table stub origins identical across loads (PC U6; same formula
  `:1130-1139` on both maps).
* U7. That a level notify resumes a waiting thread only after the notifying
  thread yields (PC U3), which the no-wait rule of step 4 relies on.
* U8. My reproduction of S2's worst `staffs` object is 47 B larger than S2's own
  figure (3-decimal coordinates in `r`). The overflow conclusion holds with S2's
  typical object as well.
