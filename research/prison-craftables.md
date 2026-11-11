# Mob of the Dead: capture and replay of the craftables (pieces, shared inventory, crafted tables)

Owner: researcher, task t_9ffdb08e, 2026-11-11. This file owns the name
`research/prison-craftables.md`. Static work only: extracted PC sources, the
re-extracted Mob mapents, the repo's offline storage contract, and read-only
`adb shell` (`sha256sum`, `ls`). No game launch, no write to the game, prefix or
device, no `mod/` change.

This document turns `refuse:prison-craftables` of
[map-compatibility.md](map-compatibility.md) §Mob of the Dead (row
"Buildables") into a design. It also absorbs the **key doors** half of
`refuse:prison-special-gate` (same section, row "Doors / debris": the master
key's five doors, `P/zm_alcatraz_sq.gsc:534-606`), because they are the only
consumers of a craftable (the key) and one of them is the only reveal of a plane
piece (§2.3). The afterlife doors, shockbox puzzles (dryer, generator, nixie,
docks gates) stay in `refuse:prison-special-gate`. It does not duplicate
[prison-afterlife.md](prison-afterlife.md) (task t_2f692f41, branch
`wt/t_2f692f41`, commit `0bae35b`, cited **AL §n**): the trip iteration and the
perk shockboxes stay owned there (§7).

## 0. Executive summary (five lines)

1. Mob has **5 craftables, 17 pieces** (shield 3, acid kit 3, key 1, plane 5,
   fuel 5); in solo **every piece is shared**, so the whole state is level-side
   (`in_shared_inventory`, `crafted`, stub transfer, `craftables_crafted`): **4
   craftables replayable** (shield, acid kit, key + its 5 doors, plane) through
   the stock dispatch units, crafts before holds, stats and voice gated off.
2. **Refused**: 8 capture refusals (mid-craft, plane away, incoherent registry,
   not forever-solo, ...) and 8 restore refusals (bad shape, live world not
   fresh, unresolved stock function, unknown callback, pre-craft legacy save,
   ...); the **fuel cycle**
   after the first flight is not replayed in v1 but **projected** (plane ready,
   full tank, named), pending elo's decision Q1.
3. Elo's solo case is **already stock**: plane and fuel pieces become shared in
   forever-solo (`P/zm_alcatraz_craftables.gsc:76-88,112-124`) and one hold at
   the plane crafts every carried piece (`P/zombies/_zm_craftables.gsc:1305-1313`);
   capture needs no slot or owner, replay needs one order rule (crafts, then holds).
4. **Schema**: no new version; one Mob model `prison.world` v1 in the existing
   `power` envelope, carrying AL §5's perk data unchanged next to a 58-byte
   `craft` object (+68 bytes over AL's `prison.perk_shockbox`). **Measured
   blocker, not caused here**: a late Mob save with 15+ of the 19 doors open
   already exceeds the 2048-byte bank today (2066-2240 bytes, §9.2).
5. **Measure on the device**: getfunction of the 6 Mob stock functions (E1),
   `level.is_forever_solo_game` and plane `is_shared` at runtime (E2), the
   effect of one stale dryer script error (E3).

## 1. Evidence and notation

`P/` = `artifacts/map-compatibility/source/zm_prison_patch/maps/mp/` (PC x86
decompile of the stock patch, as in map-compatibility.md). `C/` =
`artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/` (common zone).
`E/` = `zm_prison.d3dbsp.ents`, the re-extraction of AL §1 (scratch copy, same
SHA-256 as stock-maps.md).

| Artifact | SHA-256 |
|---|---|
| `P/zm_alcatraz_craftables.gsc` (973 lines) | `b27a67f57686bb3e36935de20d9bf688848a6c9fa46ae8160cff33b2b475e820` |
| `P/zombies/_zm_craftables.gsc` (2921 lines) | `16c5a880008469730850ab2ed22a884ebb83269092693cc4a9a48af2825cc93a` |
| `P/zm_alcatraz_sq.gsc` | `0ca5459b7b09ab61a6f10ca8289710a43db14ff5f17291b9548cc86c37e541fb` |
| `P/zm_alcatraz_classic.gsc` | `e638e5c54d984f3133e4493edf464156c91f6a9acee43b44a8c0bf0679474a6a` |
| `P/zm_alcatraz_utility.gsc` | `de22c06c9c35131d0b82596acfc064bbe83e8221159e92df53b4f4e47f6d1b0d` |
| `P/zm_alcatraz_sq_nixie.gsc` | `94f4ae69d585a4d040ffbaf434c228393868e8042f355e9ba6d1ea3d9d829287` |
| `P/zombies/_zm_ai_brutus.gsc` | `83e312fb0c483a3a0bf757f5e177f23d7601b2deb4e1284f25e602fbe97d67cc` |
| `P/zm_prison.gsc` | `c3a21139ad4aed9e041ba9ca5d7165026f65886cd9c6df90a7bb1fa3d8a07247` |
| `C/zombies/_zm.gsc` | `eecd7660136b90c904ec25ae6dd4d01a1b96feb0e5aa1a497fe003d6e2e4f0ce` |
| `C/zombies/_zm_equipment.gsc` | `7a2de813a6674c40e504f695be3d1779065886ceb97e1a3564fe3c33f377fdce` |
| `E/` | `30a2a7f6d1fa055c916cecf4232e80c91df803c52fa615ddae8019672b72929b` |

**Android parity, re-measured 2026-11-11** (`adb -s 192.168.1.134:40805`,
SM-F971B): `zm_prison_patch.ff` = `9406051d…a109` (identical to the PC file at
`/home/elo/SSD2TB/Games/pluto_t6_full_game/zone/all/`), `zm_prison.ff` =
`ebfd5315…dcb1`; `scripts/zm/` holds `reviveIconFIX.gsc`, the `sq_*` release
and DLC5 map folders, **no `zm_prison` override**. The port runs these exact
compiled Mob scripts. All line citations below are PC-decompiled bodies.

Size measurement: `research/evidence/prison-craftables/measure.py` drives
`tools/lib/savequit_contract.py` (`serialize`, `dump`, `MAX_CHUNKS`,
`CHUNK_SIZE`) on a synthetic late Mob state whose 19 door ids are computed from
`E/` with the `_savequit_ids::entity_id` rule (`mod/_savequit_ids.gsc:11-30`).
Reproduce: `python3 research/evidence/prison-craftables/measure.py` (it reads
the worktree's `tools/lib` and the scratch mapents path written at its top;
re-extract `E/` per stock-maps.md if that copy was pruned).

Related documents, by section: [map-compatibility.md](map-compatibility.md)
§"What current v6 actually stores" and §Mob of the Dead; `notes/BACKLOG.md`
§"Deferred by the user (2026-11-01)" (craftables partial builds not captured),
§"Deferred by the capture task (2026-10-29)" (map-owned state needs an
adapter), §"TranZit bridge follow-up (2026-10-30)" (power/craftables replay,
map-owned tacticals) and line 16 (P8 capacity x2 not implemented);
[power-replay-generic.md](power-replay-generic.md) §Decision (do not widen the
generic path, use a per-map model) and §Q3 (per-map extension payload);
[perf-audit.md](perf-audit.md) §5.3 (2048-byte bank, TranZit over capacity).

## 2. Inventory of the Mob craftables

### 2.1 Registration (`P/zm_alcatraz_craftables.gsc`)

`P/zm_alcatraz_classic.gsc:31-33` runs `_zm_craftables::init`, then
`include_craftables` (`:42-136`), then `init_craftables` (`:14-30`, which sets
`level.craftable_piece_swap_allowed = 0` at `:25`). The positional argument 15
of `generate_zombie_craftable_piece` (`P/zombies/_zm_craftables.gsc:200-265`) is
`is_shared`; argument 14 is a clientfield name when shared, a state number
otherwise (`:253-262`).

| Craftable | Pieces (registration order) | Shared | `need_all_pieces` | Table / trigger | `persistent` | Callbacks |
|---|---|---|---|---|---|---|
| `alcatraz_shield_zm` | `dolly`, `door`, `clamp` (`:46-53`) | always (arg 15 = 1), clientfield `piece_riotshield_*` | 1 (`:19`) | open table, source stub `riotshield_zm_craftable_trigger` at z -1208 (`E/`) | 1 (`:165`) | `onpickup_common`, `ondrop_common`; `onbuyweapon_riotshield` (`:54,767-774`) |
| `packasplat` (acid kit) | `case`, `fuse`, `blood` (`:58-65`) | always, clientfield `piece_packasplat_*` | 1 (`:22`) | open table, source stub `packasplat_craftable_trigger` at z -1208 | 0 (`:170`) | same pickup/drop; `onfullycrafted_packasplat` (`:733-741`) |
| `quest_key1` | `p6_zm_al_key` (piecename = model, `:34`) | always (`:34` arg 15) | n/a | none: pieces only (`setup_craftable_pieces`, `:38`) | n/a | `onpickup_key` (`:268-296`) |
| `plane` | `cloth`, `engine`, `fueltanks`, `steering`, `rigging` (`:97-101`) | **forever-solo only** (`:76-88`), else personal, `client_field_state` 1-5 | undefined (`:27`) | `plane_craftable_trigger` (`:173-180`) | 0 | `onpickup_plane`, `ondrop_plane`, `oncrafted_plane`, `onfullycrafted_plane` (`:303-731`) |
| `refuelable_plane` | `fuel1`..`fuel5` (`:106-132`) | forever-solo only (`:112-124`) | undefined (`:28`) | `plane_fuelable_trigger`, created only after flag `spawn_fuel_tanks` (`:182-197`) | 0 | `onpickup_fuel`, `ondrop_fuel`, `oncrafted_fuel`, `onfullycrafted_refueled` (`:609-760`) |

Spawn structs (`E/`, `targetname = <craftable>_<piece>`): shield clamp 4, dolly
3, door 3; acid case/fuse/blood 3 each; key, plane and fuel pieces 1 each. Open
tables: 3 `open_craftable_trigger` (origins `3363 9399 1392`, `423 6236 112`,
`1335 9733 1600`). Shield and acid pieces are placed by `piece_pick_random_spawn`
(`_zm_craftables.gsc:824-848,1009-1019`): **re-rolled on every load**.

### 2.2 Where the state lives (all plain GSC fields)

| State | Field / call | Written | Notes |
|---|---|---|---|
| piece on the floor | `piecespawn.model` and `.unitrigger` defined | `piece_spawn_in` / `piece_spawn_at` (`:858-979`) | the canonical piece is `level.zombie_include_craftables[name].a_piecestubs[i].piecespawn` (`:1065-1073`); it survives stub transfers and removals |
| piece held (shared inventory) | `piecespawn.in_shared_inventory = 1`, model/trigger undefined | `player_take_piece` (`:667-703`) | level-wide, no slot, no owner list; `piece_owner` is cosmetic (`:215`) |
| piece held (personal) | `player.current_craftable_piece` | `:698` | only for non-shared pieces: **never in forever-solo** |
| piece mid-craft | `piecespawn.crafting = 1` | `:1317-1332` | 3 s hold (`usetime 3000`) |
| piece crafted | `piecespawn.crafted = 1`, `in_shared_inventory = 0` | `craftable_set_piece_crafted` (`:1286-1315`) | crafts **every** held shared piece of that craftable |
| craftable crafted | `craftablespawn.crafted`, `stub.crafted`, `level.craftables_crafted[name] = 1`, notify `<name>_crafted` | `player_finish_craftable` (`:1577-1584`) | ledger declared at `:25` |
| open-table identity | the open-table stub receives `craftablestub`, `equipname`, `persistent` from the source stub; source unregistered and removed | `craftable_transfer_data` (`:1434-1459`) | stub `origin` never changes: table id = rounded stub origin |
| acid kit after craft | stub removed from `level.a_uts_craftables` (persistent 0, `:2046-2051`); `blundergat_upgrade` trigger moved to the stub origin (`:735-739`) | | capture reads the table from `getent("blundergat_upgrade").origin` |
| plane piece HUD | world clientfields `quest_state1..5` = 2 floor, 3 held, 4 crafted; fuel 5/6/7 (`:338,401,600,637,680,715`) | map callbacks | readable with `codegetworldclientfield` (AL §3 builtin table) |
| key | flag `key_found`, clientfield `piece_key_warden` (`:270,295`) | `onpickup_key` | the key is **never consumed** |
| key doors | `getstruct("key_door_<n>_trigger").unitrigger_stub.master_key_door_opened` | `P/zm_alcatraz_sq.gsc:516` | opening runs `open_custom_door_master_key(n, player)` (`:534-606`) |
| plane counters | `level.plane_pieces_picked_up`, `level.n_plane_pieces_found`, flags `<piece>_found`, `docks_gates_remain_open` | `onpickup_plane` (`:347-448`) | reproduced by the stock pickup |
| fuel count | `level.n_plane_fuel_count` | init 5 (`sq.gsc:94`), 0 after a flight (`:1497`), +1 per fuel crafted (`craftables.gsc:694`) | fly trigger requires 5 (`sq.gsc:1162`) |
| Brutus lock | `stub.is_locked`, `lock_fx` | `_zm_ai_brutus.gsc:1785-1801` | unlock cost 2000 |

### 2.3 Observable states and reveal gates

| Craftable | Observable states | Reveal of a piece in a fresh world |
|---|---|---|
| shield | each piece F (floor) / H (held); **no partial table**: `need_all_pieces` + shared means the three pieces are crafted in one hold (`:1264-1273,1305-1313`) → `CCC` at one open table | none |
| acid kit | same as shield, `CCC` at a different open table | none |
| key | F (hidden until the pulley shock, `sq.gsc:656-712`) / H | pulley shock (afterlife box); never C |
| plane | each piece F / H / C; partial crafting allowed; `CCCCC` = crafted | cloth: dryer (`sq.gsc:714-800`, spawn `1624 10572 1040`, 152 u under the dryer); steering: key door 5 (`sq.gsc:589-604`, spawn 512 u below the fake part); rigging: nixie elevator (`sq_nixie.gsc:22-24,428-447`); engine, fueltanks: none |
| fuel | not spawned before the first post-flight reset; then F / H / C per can | none (flag `spawn_fuel_tanks`, `sq.gsc:1368-1370`) |

Consumers of a piece model that a replayed pickup deletes (`piece_unspawn`,
`:981-995`): **cloth** at `sq.gsc:794-797` (unguarded: `m_sheets.origin = …`
on undefined if the dryer is re-run after resume), **steering** at
`sq.gsc:595-597` (unguarded, avoided by replaying door 5 first, §6.3), **key**
at `sq.gsc:704-711` and `:216-219,245-248` (guarded by `isdefined`), **rigging**
at `sq_nixie.gsc:22-24` (runs at map start, before the restore; see readiness
§6.1).

## 3. Comparison with the buildables already handled

**What exists.** `mod/_savequit_buildables_*.gsc` (nine files, bundled in
`sq_maps`) is a `_zm_buildables` module: capture reads `level.buildable_stubs`,
`stub.buildablezone.pieces`, `piece.built`, and `player.current_buildable_pieces[slot]`
(`_savequit_buildables_capture.gsc:4-48`); replay calls
`_zm_buildables::player_take_piece`, `onuseplantobjectuts`, `player_build`
(`_savequit_buildables_replay.gsc:141-191`). Status per map:

* **TranZit**: count-only tables replayed for independent benches, turbine bench
  through an allowlist of map hooks resolved by `getfunction` and compared by
  `==` (`:4-43`), carried pieces per slot (`_savequit_buildables_carried.gsc`).
* **Die Rise**: *not* replayed today. The highrise extension refuses any table
  not in state `none` and any carried piece ("die-rise: map progression is not
  restorable in this version", `mod/_savequit_highrise.gsc:55-56,177-187`); the
  lift is designed in [die-rise-step2-design.md](die-rise-step2-design.md) §Q4.
* **Buried**: no registry row; the generic plan retains the buildables payload
  without replay (`mod/_savequit_generic.gsc:156-158`).

**Why it cannot apply to Mob as is.**

| `_zm_buildables` assumption | Mob `_zm_craftables` fact |
|---|---|
| registry `level.buildable_stubs` | `level.a_uts_craftables`; undefined `buildable_stubs` on Mob, so capture writes `{"tables":[],"carried":[]}` and the graph is empty |
| per-player slots `current_buildable_pieces[slot]` | level-wide `in_shared_inventory`, no slot (§2.2) |
| piece flag `built` | `crafted`, plus `crafting` |
| a table keeps its identity | open tables change `equipname` on craft; the acid kit stub leaves the registry (§2.2) |
| partial table counts | shield/acid: all-or-nothing; plane: any subset |
| callback allowlist `onpickuputs` (`safe_piece`, `:73-78`) | every Mob piece has a map `onpickup` that writes flags, counters and clientfields: the TranZit allowlist would refuse all 17 |
| `craftables` row = `level.buildables_built` (`mod/_savequit_capture.gsc:315-336`) | Mob's ledger is `level.craftables_crafted`, never read by the mod: the row is always `{}` on Mob |

Today on Mob the generic path names only `map-extension-absent:zm_prison` and
`map-private-state-unobserved:zm_prison` (`mod/_savequit_generic.gsc:121-135`):
every piece and crafted table is lost on resume, named only generically.

**What is reused.** The transaction discipline (all refusals before the first
mutation, `_savequit_buildables_plan.gsc:1`), replay through stock dispatch
units instead of hand-written fields (`replay.gsc:138-191`), map hooks resolved
by `getfunction` after the map check and identified by `==`
(android-getfunction-probe.md, measured), the frozen-snapshot equality before
the irreversible phase (`replay.gsc:218-266`), the table id idea
`name@rounded origin` (`capture.gsc:84-94`), the report vocabulary
(`approximate`, named omissions), and the offline oracle that instruments the
extracted stock bodies (`tools/lib/turbine_stock_fixture.js`). No file of the
buildables module is modified: Mob gets its own files (§9.4).

## 4. The solo case: carrying every piece at once

* **Stock already does it.** In forever-solo the plane and fuel pieces are
  marked shared and lose their per-player clientfield (`craftables.gsc:76-88,
  112-124`). A shared pickup sets `in_shared_inventory` and never fills
  `current_craftable_piece` (`_zm_craftables.gsc:672-700`), so there is no
  limit and no swap. The plane has no `need_all_pieces`, so the craft prompt
  accepts any held piece (`:1276-1281`) and one hold crafts **all** held plane
  pieces (`:1305-1313`). Shield, acid kit and key are shared in every mode. In
  co-op the plane pieces are personal and swapping is off (`:25`, `:436-439`):
  that is the round-trip behaviour elo wants to avoid, and it does not exist
  in solo.
* **Forever-solo source.** `check_solo_status` (`P/zm_alcatraz_utility.gsc:
  443-449`: one expected player and not an online private match), threaded from
  `P/zm_prison.gsc:222`. Its order against `include_craftables` (gametype
  precache) is not established from the sources: the design reads the live
  `piecestub.is_shared` instead of assuming it (E2).
* **Capture consequence.** One player, several pieces: the save is a per-piece
  state letter, not a slot list; there is no owner to store.
* **Replay consequence.** A stock craft consumes every held shared piece of the
  craftable, and the open-table prompt lists every craftable whose pieces are
  all held. Hence the order rule **R0: replay all crafts first, one craftable
  at a time, then all holds**. Each piece is picked up at most once (guard: model
  and trigger defined, not held, not crafted), so a duplicate is impossible.

## 5. Capture

### 5.1 Payload: the `craft` object of `prison.world` v1 (§9)

```json
"craft": { "pieces": "CCCCCCHCCCCCCCHHF", "tables": "21", "keydoors": 31 }
```

* `pieces`: 17 letters, fixed order = registration order: shield
  `dolly door clamp`, acid `case fuse blood`, key, plane `cloth engine
  fueltanks steering rigging`, fuel `fuel1..fuel5`. Alphabet: `F` floor, `H`
  held, `C` crafted, `N` not spawned (fuel only, all five or none).
* `tables`: 2 characters, shield then acid: index `0`-`2` of the live open
  table in ascending order of the rounded stub origin `(x, y, z)`, or `-`.
* `keydoors`: integer 0-31, bit `n-1` set when key door `n` is open.
* Nothing else: no floor position, no counter, no flag. Counters, flags,
  clientfields and models are rebuilt by the stock calls of §6.

### 5.2 Capture predicate (adapter capture, at the round boundary)

Capture returns `undefined` with `level.sq_error = "prison: <label>"` on the
first failing rule (adapter contract, `mod/_savequit_adapters.gsc:8-15`). The
boundary calls the capture synchronously before `start_of_round`
(`C/zombies/_zm.gsc:3435-3460`).

| # | Label | Rule (all GSC reads) |
|---|---|---|
| C1 | `refuse:prison-craft-unobservable` | `level.zombie_include_craftables` or `level.a_uts_craftables` missing; one of the 5 names missing; piece counts not 3/3/1/5/5; a piece name outside §5.1; a piecestub with `generated_instances` > 1 |
| C2 | `refuse:prison-craft-not-solo` | `level.is_forever_solo_game != 1` or `getplayers().size != 1` |
| C3 | `refuse:prison-craft-personal-piece` | `player.current_craftable_piece` defined, or a plane/fuel piecestub with `is_shared != 1` |
| C4 | `refuse:prison-craft-crafting` | any piece `crafting == 1`, or `player.craftableaudio` defined (hold in progress) |
| C5 | `refuse:prison-craft-incoherent:<craftable>` | a piece in none of F/H/C (limbo); shield or acid with 1-2 `C`; `CCC` without a matching open table (shield: a registry stub named `alcatraz_shield_zm` with `crafted`; acid: `blundergat_upgrade.origin` equal to an open-table origin); ledger `craftables_crafted[name]` disagreeing with the pieces; key `C`; keydoors without key `H`; steering H/C without door 5 |
| C6 | `refuse:prison-plane-away` | `flag("plane_is_away")`: boarded, in flight, on the bridge, or post-return reset pending (`sq.gsc:1186,1404`) |
| C7 | `refuse:prison-fuel-before-reset` | fuel stub spawned while `level.n_quest_iteration_count == 1`, or not spawned while it is ≥ 2 |
| C8 | `refuse:prison-final-quest` | `flag("final_quest_plane_built")` or any `final_quest_*` flag of `sq.gsc:73-80` set |

AL §4.1 C5 (final flight), C7 (trip in progress) and C8 (reward pending) apply
too and are not repeated here. Named at capture, not refused:
`prison:brutus-lock:<table>` for a locked stub (lock and unlock cost dropped,
same family as AL §5 `prison:brutus-lock:<perk>`).

## 6. Replay

### 6.1 Readiness and restore refusals (read-only, before any mutation)

Readiness (poll ≤ 10 s, else V7): the sidequest setup has passed the nixie link
(`level.a_nixie_tube_solution.size > 0`, set after `sq_nixie.gsc:22-24`),
`level.is_master_key_west` defined (`sq.gsc:639`), and `a_uts_craftables`
holds the plane stub, the key stub, the two source stubs and three open tables.

| # | Label | Rule |
|---|---|---|
| V1 | `refuse:prison-craft-bad-shape` | strict parse fails (§5.1 alphabet and lengths; shield/acid ∈ {`F`/`H` mixes, `CCC`}; table `-` iff not `CCC`; two tables distinct; keydoors 0-31; the C5 implications; fuel `NNNNN` iff the perk part's iteration is 1; iteration ≥ 2 implies plane `CCCCC`) |
| V2 | `refuse:prison-craft-live-not-fresh` | a live piece already held/crafted, a live stub crafted, an open table already transferred, a key door already open, or the fuel stub already spawned |
| V3 | `refuse:prison-craft-registry-mismatch` | live registry fails C1, or not exactly 3 open tables |
| V4 | `refuse:prison-craft-not-solo` | live C2/C3 |
| V5 | `refuse:prison-craft-entry-unresolved:<fn>` | a `getfunction` of §6.2 undefined (lookups only after `mapname == zm_prison`) |
| V6 | `refuse:prison-craft-callback-unknown:<craftable>.<piece>` | a piece's `onpickup`/`oncrafted`, or a stub's `onfullycrafted`, differs (`!=`) from the `getfunction` of the §2.1 name |
| V7 | `refuse:prison-craft-world-not-ready` | readiness timed out |

### 6.2 Stock functions used (resolved by `getfunction`, never hand-written state)

`maps/mp/zombies/_zm_craftables`: `player_take_piece`, `player_craft`,
`open_craftablestub_update_prompt`, `craftablestub_remove`;
`maps/mp/zm_alcatraz_sq`: `open_custom_door_master_key`. `_zm_craftables` is
not in the common zone (absent from `C/zombies/`), so a qualified reference
from `sq_maps` is not allowed (same rule as TranZit,
`_savequit_buildables_replay.gsc:16-17`). `_zm_unitrigger::unregister_unitrigger`
and `run_visibility_function_for_all_triggers` are common and called directly.
Stub-held pointers (`stub.craftablestub.onfullycrafted`,
`stub.custom_craftablestub_update_prompt`) are called through the stub after V6.

### 6.3 Order (world phase; one transaction)

0. **Guards on**: save and set `level.zm_disable_recording_stats = 1` (gates
   `add_map_craftable_stat` `_zm_craftables.gsc:2821`, `increment_client_stat`
   and `increment_player_stat` `C/zombies/_zm_stats.gsc:529-551`); save and set
   `player.dontspeak = 1` (`create_and_play_dialog` returns early,
   `C/zombies/_zm_audio.gsc:479-480`). Mark `rt.restore_irreversible`.
1. **Key** if `H`: `player_take_piece(key)`; readback `in_shared_inventory`,
   flag `key_found`.
2. **Key doors** 1→5 for each set bit, mirroring `sq.gsc:516-531`:
   `stub.master_key_door_opened = 1`, `run_visibility_function_for_all_triggers`,
   `level thread open_custom_door_master_key(n, undefined)` (the player argument
   is guarded at `:549,569,582,600`), `unregister_unitrigger(stub)`; readback
   `getent("masterkey_lock_"+n)` undefined within 1 s; door 4 also flags
   `docks_inner_gate_unlocked` and `docks_inner_gate_open`. Door 5 runs before
   step 3/4 so the steering model is raised and visible before its pickup.
3. **Crafts**, one craftable at a time (R0):
   * shield, then acid, if `CCC`: pick up the three pieces; on the saved open
     table stub `T` call `T [[T.custom_craftablestub_update_prompt]](player)`
     (Mob wraps the stock prompt, `craftables.gsc:262-266`); require
     `T.n_open_craftable_choice == 0` and exactly one available craftable;
     `player player_craft(T.craftablespawn)`; then, **in the same execution
     slice with no wait** (the acid kit's `blundergat_upgrade_station` resumes
     on `packasplat_crafted` and reads `m_upgrade_machine`,
     `zm_alcatraz_utility.gsc:168-173`), mirror the post-loop of
     `craftable_place_think` (`_zm_craftables.gsc:2033-2051`): call
     `onfullycrafted` if defined; persistent 0 and true → `craftablestub_remove`
     + `unregister_unitrigger`. Shield: nothing (persistent 1 is served by the
     stock trigger thread on its next spawn).
   * plane, if any `C`: pick up exactly the `C` pieces, `player_craft(plane
     stub's craftablespawn)`; if `CCCCC`, call `onfullycrafted_plane` once
     (returns false: the stub stays registered, as in stock).
4. **Holds**: pick up every `H` piece of shield, acid and plane.
5. **Fuel**: v1 projection, §8.
6. **Guards off**: restore both saved values exactly (including undefined).
7. **Readback** (terminal on mismatch, `T1 restore: prison craft readback
   <detail>`): every piece's F/H/C equals the save; `craftables_crafted` per
   name; shield table stub `equipname` and `persistent == 1`; acid
   `blundergat_upgrade.origin` equals the saved table origin and
   `m_upgrade_machine` defined; plane `quest_state1..5` = 2/3/4 per piece via
   `codegetworldclientfield`; `n_plane_pieces_found` and
   `plane_pieces_picked_up` = number of H + C plane pieces; stats and
   `dontspeak` restored.

Precedence with the rest of the Mob restore: after AL §5 (iteration write,
perk boxes) and the generic doors; **before** the position replay (key doors
change reachability; the prison adapter keeps `retain_position`, AL §6); before
AL R-G (the ghost re-entry saves and strips the loadout, so pickups must run on
the living player). A held shield in `equipment` is removed from
`plan.equipment` and granted after step 3 through the stock table grant
(`equipment_buy`, `giveweapon`, `setweaponammoclip 1`, `onbuyweapon_riotshield`:
`_zm_craftables.gsc:2188-2197`, `C/zombies/_zm_equipment.gsc:836-851`), instead
of the generic `giveweapon` (`mod/_savequit_restore.gsc:495-505`), which skips
the shield health init. A shield in `equipment` without shield `CCC` is V1.

### 6.4 Named omissions (the load continues)

`prison-craft:floor-spawn-rerolled` (shield/acid floor pieces re-randomized),
`prison-craft:reveal-not-replayed:<cloth|rigging|key>` (a revealed but unpicked
piece is hidden again), `prison-craft:dryer-rerun-hazard` (cloth H/C: re-running
the dryer ends in a stale-model script error at `sq.gsc:795-797`, E3),
`prison-craft:key-pulley-not-replayed` (pulley armed, guarded consumer; the
pickup also plays the pulley-up client anim), `prison-craft:shield-damage-reset`
(`shielddamagetaken` not replayed), `prison-craft:planted-shield` (owned by the
`deployed` row, research/buildables-deployed-replay.md §3),
`prison-craft:story-vo-may-play` (map story VO outside `create_and_play_dialog`,
e.g. `escape_flight_vo`), `prison-craft:fuel-cycle-projected` (§8),
`prison:brutus-lock:<table>`.

## 7. Link with local power, the trip reward and the afterlife

* No craftable needs power: no prompt or think in `_zm_craftables.gsc` reads
  `power_on` or a shockbox. The perk shockboxes, `level.n_quest_iteration_count`
  and the trip-2 unlock (`sq.gsc:1345-1357`, `classic.gsc:275-285`) are owned
  by AL §5 and live in the `perk` part of the same `prison.world` payload. The
  craft part **reads** that iteration for V1/C7 and never stores a copy.
* The replay never boards, never sets `plane_trip_to_nml_successful`, never
  notifies `unlock_all_perk_machines` and never writes the iteration: a reward
  cannot be granted twice through a craft replay (tests T13).
* Afterlife: shared pieces stay in the level inventory through a ghost phase
  (no drop path for shared pieces, `_zm_craftables.gsc:315-342` handles only
  `current_craftable_piece`). A ghost save keeps the same `craft` object; the
  held shield is projected from `loadout.equipment` by AL §4.4. Order: craft
  replay and shield grant before AL R-G (§6.3).

## 8. The plane and its fuel

| Phase | World | v1 replay |
|---|---|---|
| P1: iteration 1, plane not away | plane pieces F/H/C; fuel `NNNNN`; `n_plane_fuel_count` 5 (init) | exact: §6.3. `CCCCC` notifies `plane_crafted`, so the stock `plane_fly_trigger_thread` (`sq.gsc:1152-1154`) moves the Brutus lock state build→fly and turns the fly trigger on |
| away | boarded … reset pending | capture refusal C6 (and AL C7/C8) |
| P2: iteration ≥ 2, plane not away | plane `CCCCC`; fuel stub spawned at the first reset; fuel F/H/C; count = crafted cans | **projection**: replay plane `CCCCC` as P1; fuel not replayed; the fresh world's count stays 5 and its fly trigger is on: the player resumes with the plane ready (up to five cans given). Named `prison-craft:fuel-cycle-projected` |

Why the projection is consistent: in a fresh world `track_quest_status_thread`
waits at its loop top for a passenger (`sq.gsc:1319-1320`); after the next
flight it runs the stock bestow (iteration n → n+1), `prep_for_new_quest` and
the fuel cycle (`:1325-1341`) exactly as in the original run.

**Faithful P2 (v2, not in v1).** Before step 4: call stock
`prep_for_new_quest` (threaded; it blocks on a story conversation, `sq.gsc:1403`),
poll until the fuel stub and its five pieces exist, set
`level.n_plane_fuel_count = 0` (the value `plane_flight_thread` wrote,
`:1497`), replay fuel crafts then holds as in §6.3, call
`onfullycrafted_refueled` once if `CCCCC`, and start a one-shot helper that
mirrors `sq.gsc:1338-1341` (wait `refuelable_plane_crafted`, transfer
fuel→fly, fly trigger on), because the stock thread that owns those lines is
parked at its loop top in a fresh world. Costs: one more `getfunction`, a VO
of unknown length inside the round gate, one mirrored stock segment.

## 9. Schema decision

### 9.1 One Mob model in the existing envelope

* **No new schema version.** The `power` row (`map_state`,
  `mod/_savequit_schema.gsc:40`, codec `mod/_savequit_codec.gsc:132-140`) holds
  one `{model, version, data}`: Mob cannot carry AL's `prison.perk_shockbox`
  and a second craft model at once. Decision: **`prison.world` v1** =
  `{"perk": <AL §5 data, unchanged>, "craft": <§5.1>}`, exactly two keys. This
  renames AL §5's model and changes nothing else in AL (its `afterlife` row and
  v9 stay as designed). Precedent: `highrise.world` and `tomb.world` (branch
  `wt/t_f1614089`, tomb-generators-staffs.md §6).
* Fingerprint: the `power` row text is unchanged, so no fingerprint changes.
* Compatibility: v6-v8 Mob saves carry `generic.switch` (or `{}`) and no craft
  part: a five-piece run and an empty run are indistinguishable, so the Mob
  adapter refuses their restore, `refuse:prison-save-predates-craftables`
  (same reasoning as tomb R11). A pre-prison build reading `prison.world` names
  `power-unrecognized:prison.world` (`mod/_savequit_power.gsc:47-55`) and loads
  without Mob state, as the generic path does today.

### 9.2 Measured cost (offline, `research/evidence/prison-craftables/measure.py`, 2048-byte bank = 8 × 256)

| Payload part | Bytes |
|---|---:|
| `craft` object (§5.1) | 58 |
| `prison.world` with AL's verbose perk data | 233 |
| AL's `prison.perk_shockbox` alone | 165 |
| **this design over AL** | **+68** |

Whole save, synthetic late Mob solo (round 38, 3 upgraded weapons, 5 perks,
shield, full offhand, AL `afterlife` row "alive"):

| Doors open (of 19) | v8 today | + AL (shockbox, alive) | + this design (alive) | + this design (ghost) |
|---:|---:|---:|---:|---:|
| 0 | 1358 | 1549 | 1617 | 1711 |
| 10 | 1844 | 2035 | 2103 | 2197 |
| 14 | 2024 | 2215 | 2283 | 2377 |
| 19 | **2240** | 2431 | 2499 | 2593 |

Mob door ids are long (`activate_basement_building@-27500_693700_11200`, 49
characters max): 19 doors = 894 bytes. **A late Mob save does not fit today**
(over 2048 from about 15 doors), as perf-audit.md §5.3 found for late TranZit;
the store refuses it ("payload exceeds fixed bank capacity",
`mod/_savequit_store.gsc:327`). The Mob designs add 191 (AL) + 68 (this) bytes.
Acceptance of Mob therefore depends on BACKLOG P8 (capacity x2, store v2), not
on this design. A further 16 bytes could be saved by AL storing its five boxes
as a string (`"boxes":"11111"`, measured 151 vs 233 for the whole model): a
suggestion to AL's owner, not decided here.

### 9.3 Code layout (for the code card)

`mod/_savequit_prison_craft.gsc` (capture C1-C8, validate V1-V7, replay §6.3),
`mod/_savequit_prison_craft_format.gsc` (the one declaration of §5.1, builder
and strict parser), the `prison.world` envelope builder shared with AL's
`_savequit_prison_machines.gsc`; registry row and bundle as in AL §7. Every
stock Mob function goes through `getfunction` after the map check.

## 10. Tests that must bite (offline, `tools/lib/prison_craft_tests.py`)

Fixture: `tools/lib/prison_craft_stock_fixture.js`, instrumenting the extracted
`_zm_craftables.gsc` and `zm_alcatraz_craftables.gsc` bodies like the turbine
fixture. Each test names the mutation that turns it red.

| Test | Guard | Red when |
|---|---|---|
| T1 `craft_format_roundtrip` | §5.1 single declaration | any valid state does not round-trip byte-identical |
| T2 `craft_format_rejects` (V1) | strict parser | wrong length/alphabet, `CHC` shield, table without `CCC`, equal tables, keydoors 32, keydoors without key, steering without door 5, fuel `NNHNN`, iteration 2 with plane `CCCHC` is accepted |
| T3 `capture_refuses_unobservable` (C1) | C1 | a missing name or a 4-piece shield yields a payload |
| T4 `capture_refuses_not_solo` (C2) | C2 | `is_forever_solo_game = 0` yields a payload |
| T5 `capture_refuses_personal_piece` (C3) | C3 | `current_craftable_piece` set or plane `is_shared = 0` yields a payload |
| T6 `capture_refuses_crafting` (C4) | C4 | `crafting = 1` yields a payload |
| T7 `capture_refuses_incoherent` (C5) | C5 | each listed incoherence alone yields a payload |
| T8 `capture_refuses_plane_away` (C6) | C6 | `plane_is_away` yields a payload |
| T9 `capture_refuses_fuel_before_reset` (C7) and `capture_refuses_final_quest` (C8) | C7, C8 | either yields a payload |
| T10 `restore_refuses_live_not_fresh` (V2), `…_registry_mismatch` (V3), `…_not_solo` (V4), `…_entry_unresolved` (V5), `…_callback_unknown` (V6), `…_world_not_ready` (V7) | V2-V7 | the mock records any mutation before the refusal |
| T11 `replay_crafts_before_holds` | R0 | a held plane piece is crafted, or the open prompt sees two craftables |
| T12 `replay_no_wait_between_craft_and_onfullycrafted` | §6.3 step 3 | a `wait` is inserted: the instrumented `blundergat_upgrade_station` reads an undefined machine |
| T13 `replay_never_grants_trip_reward` | §7 | iteration written, `unlock_all_perk_machines` notified or `plane_trip_to_nml_successful` set by the craft code |
| T14 `replay_door5_before_steering` | step 2 | steering picked up before door 5: the stock moveto hits an undefined model |
| T15 `replay_each_piece_picked_once` | duplicates | a second `player_take_piece` on one piece |
| T16 `replay_stats_and_voice_gated_and_restored` | step 0/6 | a stat call passes, or either value is not restored (including undefined) |
| T17 `replay_readback_terminal` | step 7 | a flipped piece state ends in a soft failure instead of `terminal_failure` |
| T18 `shield_grant_uses_stock_path_once` | §6.3 | `alcatraz_shield_zm` granted by generic `giveweapon`, or granted twice |
| T19 `p2_projection_names_fuel_and_keeps_count` | §8 | fuel replayed, count written, or omission unnamed |
| T20 `legacy_mob_save_refused` | §9.1 | a v6-v8 Mob fixture reaches mutation |
| T21 `prison_world_two_keys_and_v8_fingerprint` | §9.1 | a third key is accepted or the `power` row text changes |
| T22 `no_getfunction_off_mob` | V5 | a Mob lookup is reachable with another `mapname` |
| T23 `late_mob_payload_size_reported` | §9.2 | the 19-door fixture is written instead of refused with the capacity error |

## 11. Next three device experiments (no write until a run card plans them)

1. **E1, getfunction on Mob (Android, then PC)**: extend AL §10 experiment 1
   with the five names of §6.2 and `onpickup_common`,
   `onfullycrafted_packasplat`; result dvars read with
   `adb shell grep sq_gf /sdcard/Emu/pluto_t6_full_game/players/config_zm.cfg`.
   Expected: all 1. A 0 keeps V5 for that function.
2. **E2, forever-solo and sharing at runtime**: Mob solo, after
   `start_zombie_round_logic` write `level.is_forever_solo_game` and the plane
   cloth piecestub `is_shared` to lab dvars; pick up two plane pieces, write
   `in_shared_inventory` of both. Expected: `1`, `1`, `1 1`. Otherwise C2/C3
   refuse every Mob save and the solo design must be revisited.
3. **E3, stale dryer error**: Mob solo with cloth held by a lab-only call to
   `player_take_piece` before the dryer, then run the dryer; read
   `t6requiem_log.txt` for `server script error` lines at the end of the cycle
   and confirm the game continues. Expected: one or two errors, run continues
   (the guest survived 16 errors in RECON.md 2026-11-10). A crash turns the
   omission into a refusal of cloth H/C until the dryer end state is designed.

## 12. Closed questions for elo

* **Q1.** After the first flight (P2): (a) projection, plane ready with a full
  tank, named (default); (b) refuse the load; (c) faithful P2 (§8, needs E1
  plus a VO-length measurement). (b) would also make AL §5's iteration ≥ 2
  path unreachable.
* **Q2.** Merge AL §5 into `prison.world` v1 (default), or keep
  `prison.perk_shockbox` and give craftables a new row (schema v10)?
* **Q3.** Key doors: replay them here (default, §6.3 step 2), or leave them in
  `refuse:prison-special-gate` and refuse steering H/C?

## 13. Verified / Unverified

### Verified (artifact cited)

Registration, sharing flags and `need_all_pieces` of the 5 craftables (§2.1);
spawn struct counts, open tables and hidden piece spawns (`E/`); every state
field and its writer (§2.2); open-table transfer and acid kit removal (§2.2);
all-or-nothing shield/acid craft and any-subset plane craft (§4); the four
stale piece-model consumers (§2.3); the key is never consumed; capture timing
before `start_of_round` (`C/_zm.gsc:3435-3460`); stats and VO gates (§6.3 step 0);
`_zm_craftables` absent from the common zone; the current module's assumptions
and per-map status (§3); the mod's `craftables` row never reads
`craftables_crafted`; generic `restore_equipment` uses `giveweapon` only; payload
sizes and the 2048-byte overflow of a late Mob save (offline contract, §9.2);
device `zm_prison*.ff` identical to PC and no Mob script override (adb,
2026-11-11); `getfunction` and `==` work on the guest (android-getfunction-probe.md).

### Unverified

* U1. Runtime order of `check_solo_status` against `include_craftables`; and
  that plane pieces are shared at runtime in solo on the port (E2).
* U2. `getfunction` for the Mob names on the guest and on PC (E1).
* U3. That a level notify resumes `blundergat_upgrade_station` only after the
  notifying thread yields: deduced from stock correctness (the stock
  `craftable_place_think` calls `onfullycrafted` after `player_craft` with no
  wait, `_zm_craftables.gsc:2026-2035`), not measured (T12 guards the order).
* U4. Effect of the stale dryer error on the guest (E3).
* U5. `codegetworldclientfield` returns the `quest_state*` values written by
  the map (builtin present per AL §3; values not read on the device).
* U6. Open-table stub origins are identical across loads (computed from mapents
  and `script_angles`, `_zm_craftables.gsc:1130-1139`; not read at runtime).
* U7. That the projected P2 world behaves as the stock first cycle after the
  next flight (read from `sq.gsc:1315-1405`, not played).
* U8. Whether the planted shield and held shield damage can be replayed with
  stock calls (not designed).
