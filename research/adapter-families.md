# Adapter families: stock BO2, B2W conversions, DLC5 port, generic core

Owner: researcher, card `t_ec461486`, 2026-11-10. This file owns the name
`research/adapter-families.md`. Static, read-only audit: repository, recovered
decompiles already in `artifacts/`, a read-only `adb shell ls/find` of the
phone, and a read-only clone of the public B2W converter. No game launch, no
build, no deployment, no write on the phone, no change in `mod/`.

It cites, and does not repeat, [map-compatibility.md](map-compatibility.md)
(stock maps, row by row), [generic-core-design.md](generic-core-design.md)
(core vs extension ownership) and `research/power-replay-generic.md` (card
`t_d4da7f85`, branch `wt/t_d4da7f85`, not yet on `main`; cited **PRG**).

Platform tags: **[pc-bc]** T6 PC-format bytecode decompiled on this host (the
same `.ff` files the phone loads), **[device]** read-only listing of the phone
(SM-F971B, T6Requiem 2.3, `adb -s 192.168.1.134:40805`), **[conv]** source of the
B2W converter, **[mod]** this repository.

## Executive summary

1. **Final count: 7 release files** (`sq_runtime`, `sq_storage`,
   `sq_interface`, `sq_restore`, `sq_transit`, `sq_maps`, `sq_b2w`); **6** once
   `sq_transit` folds into `sq_maps`, which waits on one measurement (a ~86 KB
   loose compiled object loading on 2.3; the largest proven today is 38 KB).
2. **The converted maps are two sub-families, not one.** The phone carries 10:
   9 DLC5 maps (*Zombies Declassified*, a hand port running on the stock BO2
   `_zm` stack) and 1 B2W map (`zm_ccube_u_waw`, produced by the waw2bo2
   converter, which adds its own WaW layer). Verdict: **ADAPTATEUR PAR SOUS-FAMILLE**.
3. **`sq_b2w` covers the B2W converter layer and its per-map add-ons.** The
   layer is invariant (the power bridge body is identical from v0.2.2 to HEAD
   and is copied verbatim into every map) and the generic core already drives
   it; what needs code is map-private (`ccube.power/1`, three modules on
   `wt/t_12fbd7b9`). Future DLC5 per-map add-ons go there too (third-party,
   versioned packages), under their own source prefix.
4. **DLC5 needs no family adapter**: its shared surface (stock power primitive,
   stock blockers, no buildables) *is* the generic core. 7 of 9 maps get
   functional power from the generic replay; **Verrückt and Der Riese do not**
   (their switch thread does work after the flag), so they must be named.
5. **The generic core stays in `sq_runtime` and names**, per map, every state
   it cannot replay: Buried, Mob, Origins, non-`zclassic`/`zstandard` modes,
   Moon airlocks/excavators/NML, teleporter/lander/zipline/DEFCON states, random
   perk layouts, B2W private builds and quests (list in §5).

## 1. Inventory

### 1.1 Stock BO2 (6 maps, zone FFs on the phone)

`[device]` `ls /sdcard/Emu/pluto_t6_full_game/zone` (2026-11-10):
`zm_transit(+_patch, 15 gump zones)`, `zm_nuked(+_patch)`, `zm_highrise(+_patch)`,
`zm_buried(+_patch)`, `zm_prison(+_patch)`, `zm_tomb(+_patch)`; also
`zm_transit_dr(+_patch)`, a `zcleansed` asset (Turned), out of solo scope
(map-compatibility.md §`zm_transit_dr`).

| Map | Asset | Shipped extension today | Evidence |
|---|---|---|---|
| Green Run | `zm_transit` | yes (4 tuples) | `mod/_savequit_registry.gsc:27-34` |
| Nuketown | `zm_nuked` | yes | `mod/_savequit_registry.gsc:35-36` |
| Die Rise | `zm_highrise` | yes | `mod/_savequit_registry.gsc:37-38` |
| Buried | `zm_buried` | no, generic core | absent from the registry |
| Mob of the Dead | `zm_prison` | no, generic core | absent from the registry |
| Origins | `zm_tomb` | no, generic core | absent from the registry |

### 1.2 Converted maps on the phone: 10

`[device]` `ls -la usermaps mods` and `find usermaps mods/DLC5 mods/zm_ccube_u_waw`
under `/sdcard/Emu/pluto_t6_full_game` (2026-11-10). `mods/active_mod.txt` = `DLC5`.

| # | Asset | Player name | Origin game | Package / porter | Where |
|---|---|---|---|---|---|
| 1 | `zm_prototype` | Nacht der Untoten | WaW | DLC5 *Zombies Declassified BETA 2* 2.0.5 (Logo2K, Fr0sty) | `usermaps/zm_prototype/` |
| 2 | `zm_asylum` | Verrückt | WaW | DLC5 | `usermaps/zm_asylum/` (+ loose `scripts/zm/verr_fix.gsc`) |
| 3 | `zm_sumpf` | Shi No Numa | WaW | DLC5 | `usermaps/zm_sumpf/` |
| 4 | `zm_factory` | Der Riese | WaW | DLC5 | `usermaps/zm_factory/` |
| 5 | `zm_theater` | Kino der Toten | BO1 | DLC5 | `usermaps/zm_theater/` |
| 6 | `zm_pentagon` | Five | BO1 | DLC5 | `usermaps/zm_pentagon/` |
| 7 | `zm_cosmodrome` | Ascension | BO1 | DLC5 | `usermaps/zm_cosmodrome/` |
| 8 | `zm_temple` | Shangri-La | BO1 | DLC5 | `usermaps/zm_temple/` |
| 9 | `zm_moon` | Moon | BO1 | DLC5 | `usermaps/zm_moon/` (+ loose `zzz_zm_moonroundhud.gsc`) |
| 10 | `zm_ccube_u_waw` | Cheese Cube Unlimited | WaW custom | **B2W** waw2bo2 0.2.14 (`mod.json`: "converted by waw2bo2") | `mods/zm_ccube_u_waw/` |

Package identities: `mods/DLC5/mod.json` ("Zombies Declassified BETA 2",
"Logo2K, Fr0sty", 2.0.5) and `mods/zm_ccube_u_waw/mod.json`
("zm_ccube_u_waw (WaW -> BO2)", "World at War custom map converted by waw2bo2",
0.2.14), both read with `adb shell cat`.

**"B2W" is the converter's own name.** The public repository is
`github.com/Ticass/B2W` ("World at War to Black Ops II custom map converter",
package `waw2bo2`, `pyproject.toml` version 0.2.15, HEAD `16dc7b7`,
2026-11-10). Its maintainer catalogue (`catalog/compatibility.json`) lists 9
converted maps, all `"play": "unknown"`; only Cheese Cube is on the phone.

Origin game (WaW vs BO1) does **not** predict the script surface: the four WaW
maps inside DLC5 run the same stock-`_zm` port as the five BO1 maps, while
Cheese Cube runs the converter layer (§2.3). The porter decides the family.

Out of scope, noted for completeness: the PC prefix also has 19 multiplayer
maps ported to zombies (`storage/t6/usermaps/zm_{bridge,carrier,dig,…}`, launcher
`mods/mod_to_launch_mp_maps_in_zombies`, "MP Maps in Zombies"). None is on the
phone; not audited.

## 2. Surface per map

### 2.1 Stock BO2

Row details, refusal labels and remaining measurements are in
map-compatibility.md (Die Rise, Buried, Mob, Origins, Nuketown) and
[stock-maps.md](stock-maps.md) §TranZit/§Mob/§Origins. Only the predicates that
decide the family are kept here. `R/` = `artifacts/map-compatibility/source/`.

| Map | Power: mechanism, flag | Doors / debris | Construction framework | Machines / PaP | Own behaviour |
|---|---|---|---|---|---|
| TranZit | buildable `powerswitch` (3 pieces) + lever, **reversible**, `power_on`, 30 s power event (`transit-power-replay.md:12-17`) | stock, 22 triggers / 17 groups (`stock-maps.md:234`) | `_zm_buildables`, 12 IDs | power + local (turbine) | bus, navcomputer branches (`stock-maps.md:487`) |
| Nuketown | set at start, no switch: `R/zm_nuked_patch/maps/mp/zm_nuked_standard.gsc:21` `flag_set("power_on")` | stock doors; custom debris function keeps triggers and sets `script_flag` (`zm_nuked.gsc:1048-1162`, cited in `mod/_savequit_capture.gsc:354-361`) | none inventoried | random delivery schedule (`zm_nuked_perks.gsc:138-164,370-384`) | perk drop timing |
| Die Rise | one switch, `flag_set("power_on")` at `R/zm_highrise_patch/maps/mp/zm_highrise.gsc:1137` | stock + elevator doors | `_zm_buildables` (`zm_highrise_classic.gsc:29`) | perks ride elevators (`zm_highrise_elevators.gsc:800-912`) | elevators, leaper rounds, Who's Who |
| Buried | one switch `R/zm_buried_patch/maps/mp/zm_buried_power.gsc:9-34`, flag at `:32` | stock + Leroy `sloth_barricade` namespace | `_zm_buildables` (`zm_buried_classic.gsc:56`) | Vulture callbacks | **time bomb** (`time_bomb_restore_active`, [buried-time-bomb.md](buried-time-bomb.md)), maze, fountains, Leroy |
| Mob | **no global switch**: afterlife interactions + trip-2 all-perk unlock (map-compatibility.md §Mob) | stock + afterlife doors | **`_zm_craftables`** (`R/zm_prison_patch/maps/mp/zm_alcatraz_classic.gsc:31-33`) | shockbox per machine | **plane** loop, flags `plane_built … portal_open` (`zm_alcatraz_sq.gsc:40-54`), afterlife |
| Origins | **six generators**, ownership/recapture (map-compatibility.md §Origins) | stock + bunker/portals | **`_zm_craftables`** (`R/zm_tomb_patch/maps/mp/zm_tomb_classic.gsc:17-20`) | generator-gated, random pool | **giant robots** (`zm_tomb_giant_robot.gsc:111-177`, `robot_cycling`), tank, staffs |

### 2.2 DLC5, *Zombies Declassified* (9 maps)

Sources: `A/` = `artifacts/dlc5/`; `D/<map>/` =
`A/extraction-probe/maps/zm_<map>-verified/source/maps/mp/`; Nacht
`A/extraction-probe/nacht-final/source/maps/mp/`; Kino, Ascension, Shangri-La
mains `A/reextraction/source/zm_<map>.gsc`; Verrückt
`A/reextraction/assembly/zm_asylum.gscasm` (ASM, [dlc5-reextraction.md](dlc5-reextraction.md)).
All [pc-bc]; the device and PC packages are byte-identical (dlc5-reextraction.md §1).

**Shared predicates (all nine):**

- **D1, power goes through the stock primitive.** Every map ends in
  `maps\mp\zombies\_zm_game_module::turn_power_on_and_open_doors()` (body
  `artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/zombies/_zm_game_module.gsc:119-138`:
  sets `power_on`, clientfield `zombie_power_on`, notifies `electric_door` /
  `local_electric_door` triggers). Call sites in the table below.
- **D2, no fork of the stock core.** The 585 recovered script buffers
  (`research/evidence/dlc5-extraction/zm_*.manifest.json`, 9 files, sum 585)
  contain no `_zm.gsc`, `_zm_blockers`, `_zm_perks`, `_zm_game_module`,
  `_zm_power`, `zclassic` or `_zm_gametype`; the overlay on the phone
  (`adb shell find mods/DLC5 -iname '*.gsc'`) neither (it has
  `_zm_game_module_utility`, `_zm_game_module_meat*`, `_zm_turned`, Grief/Turned
  gametypes, AI and weapons). Doors and perks therefore run the stock bodies.
- **D3, no `_zm_buildables`.** No `buildables_built` / `buildable_stubs` in any
  of the nine trees (custom-map-generic-path.md:37-39).
- **D4, machines power on by level notifies** (`juggernog_on`, …) consumed by
  the stock `turn_*_on` loops, which set the readable trigger field
  `.power_on` (`_zm_perks.gsc:1210-1240`, setter `:1491-1494`). Timing matters:
  Fr0sty's overlay documents a machine left unpowered when the notify lands
  before the stock loop starts
  (`.worktrees/t_f917cc28/artifacts/invuln-audit/device-dlc5/scripts/zm/zzz_zm_moona51power.gsc:7-11`).

**The predicate that splits them: where the switch does its work.**
`L` = listener: the work after the switch waits on `flag_wait("power_on")` in
another thread, so the generic replay of the flag runs it. `A` = automatic at
`start_zombie_round_logic`. `T` = tail: work sits in the switch thread *after*
`trigger`, so the generic replay skips it.

| Map | Power | Evidence | What the generic flag replay misses |
|---|---|---|---|
| Nacht | A | `nacht-final/.../zm_prototype.gsc:66-70` | nothing (power is automatic) |
| Shi No Numa | A | `D/sumpf/zm_sumpf.gsc:121-128` | nothing for power; machine reveal is separate (`zm_sumpf_perks.gsc:62-86`) |
| Kino | L | `A/reextraction/source/zm_theater.gsc:422-460` (lever rotates in `wait_for_power`) | trigger not deleted |
| Ascension | L | `A/reextraction/source/zm_cosmodrome.gsc:539-573` (`lander_power`, perk notifies in the listener) | trigger not deleted, `zmb_poweron_front` sound |
| Moon | L | `D/moon/zm_moon.gsc:1203-1252` | trigger not deleted, VO |
| Five | L | `D/pentagon/zm_pentagon.gsc:290-306` (switch only sets the flag) | trigger not deleted |
| Shangri-La | L (two switches) | `D/temple/zm_temple_power.gsc:78-121` (`on_power_on` back-fills both `*_pulled`, deletes `power_blockers`) | switch threads still parked (Unverified) |
| **Der Riese** | **T** | `D/factory/zm_factory.gsc:654-683` | **`connect_zones(outside_east→south)`, `(outside_west→south)` at `:681-682`**, `exploder(600)`, lever, trigger |
| **Verrückt** | **T** | `zm_asylum.gscasm:3403-3725` (`turn_power_on…` at 3498, `electric_switch_used` 3582, `sleight_on/revive_on/doubletap_on/juggernog_on` 3704-3725) | **the four perk notifies, `electric_switch_used`, `gas_access`, `switch_door_trig`** |

Other surface, by map (sources in [dlc5-inventory.md](dlc5-inventory.md) §4
and dlc5-reextraction.md §3, not repeated):

| Map | Doors / debris | Machines / PaP | Map entities and own behaviour |
|---|---|---|---|
| Nacht | stock, 3 adjacency flags | fixed; PaP NE | cabinet paid-once latch |
| Verrückt | stock; box locations depend on 5 door flags | fixed, wire thread per machine | box location gate |
| Shi No Numa | stock + 4 `*_building_unlocked` | **random 4 slots** + first-hut swap; no PaP (`zm_sumpf.gsc:114`) | zipline, dogs |
| Der Riese | stock + bridges `bridge_down` | fixed; PaP via 3 teleporter links | 3 indexed pads, dogs, traps |
| Kino | stock, power-gated zones | fixed; PaP via teleporter | teleporter 3 states + 90 s cooldown |
| Five | stock + elevator stations | fixed; PaP by DEFCON window | 2 elevators, thief rounds, trap repair pieces |
| Ascension | stock | fixed, `max_perks 5`; PaP after 3 landers + launch | landers, rocket, power cells, monkey rounds |
| Shangri-La | stock + `temple_power_door` blockers | **random draw** (`init_random_perk_machines`) | minecart, geysers, maze walls |
| Moon | stock + **airlocks outside the `zombie_door` scan**: triggers `zombie_airlock_buy`, doors `script_noteworthy zombie_door_airlock`, own `moon_door_opened` (`D/moon/zm_moon_utility.gsc:15-35,147-160`) | A51 machine pick, retained-perk reward | **excavators/breaches, NML side, custom round driver** |

### 2.3 B2W, `zm_ccube_u_waw` (1 map)

Sources: `C/` = `artifacts/ccube/gsc/source/zm_ccube_u_waw/maps/mp/` (99 zone
scripts, PRG §Evidence); `V/` = read-only clone of `github.com/Ticass/B2W` at
`16dc7b7` in the scratch dir (`git clone --depth 1`, and a blob-less clone for
tag history).

**Converter layer (shared by construction, `[conv]`):**

- **B1, runtime marker.** `_waw2bo2_compat.gsc` sets
  `level.waw2bo2_compat_ready = 1` (`C/waw/_waw2bo2_compat.gsc:16-19`;
  `V/src/waw2bo2/compat/_waw2bo2_compat.gsc:52-54`). The compat file is not
  generated per map: the converter copies it verbatim into each map
  (`V/src/waw2bo2/gscport.py:3897-3898`).
- **B2, two-way power bridge `electricity_on` ↔ `power_on`.** `power_bridge()`
  and `power_bridge_bo2_to_waw()` (`V/.../_waw2bo2_compat.gsc:360-389,429-434`;
  shipped copy `C/waw/_waw2bo2_compat.gsc:176-223`, PRG §2.3). Body hash
  (whitespace stripped) per tag, measured on the blob-less clone:

  | Tags | `power_bridge` | `power_bridge_bo2_to_waw` | marker present |
  |---|---|---|---|
  | v0.2.2, v0.2.5, v0.2.8, v0.2.10, v0.2.12, v0.2.13, v0.2.14 | `e03c50bd312e` | `eefb9c1c35e8` | yes |
  | v0.2.15 = HEAD `16dc7b7` | `7fe2b1570e78` | `eefb9c1c35e8` | yes |

  The only v0.2.15 change is `clientnotify("power_on")` → its wrapper
  `waw_clientnotify("power_on")` (`git diff` of the two bodies). Flag order and
  the early return on `power_on` are unchanged, while the file around it grew
  from 1149 to 2732 lines (111 functions in the shipped 0.2.14 copy, 208 at
  HEAD). Predicates must therefore be behavioural, never line- or name-based.
- **B3, doors are stock.** The converter maps WaW `_zombiemode_blockers` and
  `_zombiemode_blockers_new` to `maps\mp\zombies\_zm_blockers`
  (`V/src/waw2bo2/compat/gsc_api.json:279-280`). On Cheese Cube the nine
  `zombie_door` triggers write `_door_open` (PRG Q5), which the core captures.
- **B4, owned copies of the BO2 core.** `_waw2bo2_zm.gsc` is the converter's
  patched copy of BO2 `_zm` (`V/.../gscport.py:5245-5246`, "the owned copy of
  BO2's _zm", `:60-61`); the map also ships an owned `maps/mp/zombies/_zm_perks.gsc`
  that keeps the stock `.power_on` setter (`C/zombies/_zm_perks.gsc:1481`) and
  WaW perks that `flag_wait("electricity_on")` (`C/waw/_zombiemode_perks.gsc:130,337,…`).

**Template layer (shared only by maps built on the WaW "dlc3" template):**
`_waw2bo2_core.gsc` holds "WaW framework functions … extracted from the map's
framework scripts (its overrides, else stock WaW)" (`V/.../gscport.py:3901-3904`);
the recognised templates are `maps\dlc3_code`, `maps\dlc3_teleporter`,
`maps\createfx\dlc3_fx` (`gsc_api.json:347-351`). Cheese Cube uses it:
`level.dlc3.*` toggles (`C/waw/nazi_zombie_ccube_u.gsc:37-74`: electric switch,
traps, hellhounds, mixed rounds), template switch whose tail sets
`electricity_on` and sends the perk notifies (`C/waw/_waw2bo2_core.gsc:1294-1346`),
teleporter init always called (`:1143-1178`).

**Map-private layer (Cheese Cube only):** the 3-part power build + lever
(`C/waw/_power_build.gsc`, PRG §2.1), Iron Man Mk1-16 and War Machine
(`nazi_zombie_ccube_u.gsc:84-91`), cheese puzzle/trivia with state in level
fields (`C/waw/_cheese_puzzle.gsc:26-27`, `level.ric_*`), 8 flagged
`zombie_debris` (PRG side finding). Its extension `ccube.power/1` exists on
`wt/t_12fbd7b9` (`mod/_savequit_ccube*.gsc`, registry row
`zm_ccube_u_waw / zclassic / default`).

## 3. Verdict per family

| Family | Verdict | Why |
|---|---|---|
| Stock BO2 (6) | **CAS PAR CAS** | Five power models (reversible buildable switch, always-on, one-way switch ×2, afterlife-local, six generators), two construction frameworks (`_zm_buildables` for TranZit/Die Rise/Buried, `_zm_craftables` for Mob/Origins) and one private mechanic per map (bus, elevators, time bomb/Leroy/maze, plane/afterlife, robots/staffs). Shared code is libraries (buildables replay, anchor layout), not an adapter. |
| Conversions (10) | **ADAPTATEUR PAR SOUS-FAMILLE** | DLC5 and B2W share no script layer: DLC5 has no `electricity_on`, no `waw2bo2` symbol (`grep -rl waw2bo2 artifacts/dlc5` = 0 files), no fork of `_zm`; B2W brings `_waw2bo2_*` and an owned `_zm`. |
| ↳ B2W (waw2bo2) | **UN SEUL ADAPTATEUR SUFFIT** for the converter layer, plus one add-on per map with private scripts | Common predicates B1 marker `level.waw2bo2_compat_ready`, B2 bridge `electricity_on`↔`power_on` (identical semantics v0.2.2→HEAD), B3 stock `_zm_blockers` → `_door_open`, B4 owned `_zm`/`_zm_perks` with the `.power_on` field. Only n = 1 map was decompiled; the invariance rests on the converter copying B1/B2 verbatim (experiment 2 checks a second map). |
| ↳ DLC5 | **CAS PAR CAS** above the generic core | D1-D4 are exactly what the generic core already does (stock power primitive, stock doors, no buildables). Everything left is per map: two tail switches (Der Riese, Verrückt), Moon airlocks, teleporters/landers/zipline/elevators, random perks. |

Consequence: `sq_b2w` does **not** need a "conversion adapter" that the core
lacks. What it needs is (a) one family module that reads B1/B2 and turns the
generic report into a precise one (`electricity_on` readback after the generic
ON, honest marker "converted map, private build not replayed"), and (b) the
per-map add-ons. PRG decision 2 ("do not widen the generic path") still holds:
capturing `electricity_on` adds no information at the round boundary, the
bridge makes it equal to `power_on` (PRG Q3).

## 4. Proposed split of the 55 sources

Baseline: `mod/bundles.json` on `wt/t_0d52f8fe` (six files). Compiled sizes of
that build (`.worktrees/t_0d52f8fe/build/mod/scripts/zm/`, already built by that
card, read with `ls -la`): runtime 30 918, storage 41 486, interface 31 850,
restore 41 541, transit 38 405, maps 47 281 bytes. Rule used: **a family bundle
holds only code that runs for that family; code that runs on every map belongs
to a core bundle.** The registry calls every extension by qualified name, so
all bundles ship together on every map (script-cap-fusion.md §2.2); the split
is about ownership and size, not optional loading.

Why `sq_storage`, `sq_interface`, `sq_restore` are kept and not folded into
`sq_runtime`: they are map-agnostic, and merging the four gives ~146 KB, four
times the largest loose object proven to load (38 KB, script-cap-fusion.md
Unverified), to save 3 slots out of a 35-39 slot margin (§4 of that file).

Why `sq_transit` stays for now: it is stock family, but `sq_maps` + `sq_transit`
≈ 85.7 KB compiled; no loose object above 38 KB is proven on 2.3. Merge after
that proof (closed question Q1).

| # | Source (`mod/`) | Today | Proposed | Reason (five words) |
|---|---|---|---|---|
| 1 | `main.gsc` | runtime | sq_runtime | engine entry, every map |
| 2 | `_savequit_main.gsc` | runtime | sq_runtime | hooks and gate, every map |
| 3 | `_savequit_integration.gsc` | runtime | sq_runtime | seams and launch identity |
| 4 | `_savequit_session.gsc` | runtime | sq_runtime | session admission, mode guard |
| 5 | `_savequit_latency.gsc` | runtime | sq_runtime | opt-in timeline, map-agnostic |
| 6 | `_savequit_diag.gsc` | runtime | sq_runtime | diagnostics used by everyone |
| 7 | `_savequit_players.gsc` | runtime | sq_runtime | shared solo player lookups |
| 8 | `_savequit_registry.gsc` | runtime | sq_runtime | static tuple table, core-owned |
| 9 | `_savequit_adapters.gsc` | runtime | sq_runtime | extension dispatch, map-agnostic |
| 10 | `_savequit_entry.gsc` | runtime | sq_runtime | in-world save entry gesture |
| 11 | `_savequit_generic.gsc` | runtime | sq_runtime | fallback adapter, names omissions |
| 12 | `_savequit_core.gsc` | runtime | sq_runtime | player coordination for adapters |
| 13 | `_savequit_power.gsc` | runtime | sq_runtime | generic switch, stock primitive |
| 14 | `_savequit_json.gsc` | storage | sq_storage (unchanged) | JSON tree, no map |
| 15 | `_savequit_bytes.gsc` | storage | sq_storage (unchanged) | hashing and base64 only |
| 16 | `_savequit_codec.gsc` | storage | sq_storage (unchanged) | field validation, every save |
| 17 | `_savequit_schema.gsc` | storage | sq_storage (unchanged) | single declarative field registry |
| 18 | `_savequit_store.gsc` | storage | sq_storage (unchanged) | only engine IO sites |
| 19 | `_savequit_ids.gsc` | storage | sq_storage (unchanged) | entity identity, all maps |
| 20 | `_savequit_labels.gsc` | storage | sq_storage (unchanged) | save display names only |
| 21 | `_savequit_index.gsc` | storage | sq_storage (unchanged) | panel metadata index read |
| 22 | `_savequit_listing.gsc` | storage | sq_storage (unchanged) | read side for panel |
| 23 | `_savequit_hud.gsc` | interface | sq_interface (unchanged) | HUD elements, button polling |
| 24 | `_savequit_panel.gsc` | interface | sq_interface (unchanged) | pure panel view model |
| 25 | `_savequit_input.gsc` | interface | sq_interface (unchanged) | physical input mapping only |
| 26 | `_savequit_provider.gsc` | interface | sq_interface (unchanged) | HUD provider, map-start choice |
| 27 | `_savequit_capture.gsc` | restore | sq_restore (unchanged) | live capture, every map |
| 28 | `_savequit_restore.gsc` | restore | sq_restore (unchanged) | replay transaction, every map |
| 29 | `_savequit_restore_doors.gsc` | restore | sq_restore (unchanged) | stock `zombie_door` replay, shared |
| 30 | `_savequit_offhand.gsc` | restore | sq_restore (unchanged) | player loadout, map-agnostic |
| 31 | `_savequit_offhand_format.gsc` | restore | sq_restore (unchanged) | offhand row validation only |
| 32 | `_savequit_deployed.gsc` | restore | sq_restore (unchanged) | stock equipment registry, all maps |
| 33 | `_savequit_deployed_format.gsc` | restore | sq_restore (unchanged) | deployed row validation only |
| 34 | `_savequit_boundary.gsc` | restore | sq_restore (unchanged) | inter-round capture point hook |
| 35 | `_savequit_resume.gsc` | restore | sq_restore (unchanged) | historical probe compatibility entry |
| 36 | `_savequit_buildables_capture.gsc` | transit | **sq_restore** | `capture.gsc:63` calls it everywhere |
| 37 | `_savequit_buildables_format.gsc` | transit | **sq_storage** | `codec.gsc:113` validates every save |
| 38 | `_savequit_buildables_report.gsc` | transit | **sq_restore** | report vocabulary of every adapter |
| 39 | `_savequit_transit.gsc` | transit | sq_transit | TranZit lifecycle bridge, stock |
| 40 | `_savequit_transit_power.gsc` | transit | sq_transit | TranZit buildable switch replay |
| 41 | `_savequit_buildables_carried.gsc` | transit | sq_transit | stock `_zm_buildables` carried pieces |
| 42 | `_savequit_buildables_graph.gsc` | transit | sq_transit | stock buildables live graph |
| 43 | `_savequit_buildables_plan.gsc` | transit | sq_transit | stock buildables replay planning |
| 44 | `_savequit_buildables_power.gsc` | transit | sq_transit | TranZit powerswitch table ownership |
| 45 | `_savequit_buildables_preflight.gsc` | transit | sq_transit | stock table feasibility check |
| 46 | `_savequit_buildables_replay.gsc` | transit | sq_transit | stock buildables replay, Die Rise/Buried next |
| 47 | `_savequit_nuketown.gsc` | maps | sq_maps | Nuketown extension, stock map |
| 48 | `_savequit_nuketown_format.gsc` | maps | sq_maps | `nuketown.world` single declaration |
| 49 | `_savequit_nuketown_machines.gsc` | maps | sq_maps | Nuketown machine delivery state |
| 50 | `_savequit_nuketown_schedule.gsc` | maps | sq_maps | Nuketown post-resume delivery schedule |
| 51 | `_savequit_highrise.gsc` | maps | sq_maps | Die Rise extension, stock map |
| 52 | `_savequit_highrise_format.gsc` | maps | sq_maps | `highrise.world` single declaration |
| 53 | `_savequit_highrise_machines.gsc` | maps | sq_maps | perks riding elevators, Die Rise |
| 54 | `_savequit_highrise_power.gsc` | maps | sq_maps | Die Rise switch thread wake |
| 55 | `_savequit_anchor_layout.gsc` | maps | sq_maps | slot layout library, stock-first |

Callers that justify rows 36-38 (from a grep of qualified references in `mod/`):
`_savequit_capture.gsc:63` (`buildables_capture::snapshot` on every capture),
`_savequit_codec.gsc:113` (`buildables_format::valid` for the
`optional_buildables` kind), `_savequit_generic.gsc:100`,
`_savequit_restore.gsc:277`, `_savequit_deployed.gsc:328`,
`_savequit_nuketown.gsc:246`, `_savequit_highrise.gsc:442`
(`buildables_report::warning/note`). Rows 36-38 are a low-priority honesty fix;
leaving them in `sq_transit` is functionally identical.

Row 55: `anchor_layout` is the obvious library for DLC5 random perks (Shi No
Numa, Shangri-La) later; a cross-bundle call is supported by the fusion rule
(script-cap-fusion.md §2.1 rule 1), so it does not have to move.

**Pending modules (not in the 55, unmerged lanes):**

| Module | Branch | Proposed | Reason |
|---|---|---|---|
| `_savequit_ccube.gsc`, `_savequit_ccube_format.gsc`, `_savequit_ccube_power.gsc` | `wt/t_12fbd7b9` | **sq_b2w** | B2W per-map private build |
| `_savequit_status.gsc` | `wt/t_32e7cd5b` | sq_interface | HUD status, map-agnostic |
| `_savequit_position.gsc` | `wt/t_6c40f998` | sq_restore | generic collision probe replay |
| future `_savequit_b2w.gsc` (family readback B1/B2) | none | sq_b2w | converter layer, one module |
| future `_savequit_dlc5_<map>*.gsc` | none | sq_b2w (Q2) | third-party versioned map add-on |

`sq_b2w` is created in the same merge as `wt/t_12fbd7b9`; an empty bundle
would cost a slot for nothing. script-cap-fusion.md §6 put the ccube modules in
`sq_maps` (dry run 57 131 bytes); this proposal moves them out (~9.9 KB).

## 5. What stays generic and must be named

The generic core (`mod/_savequit_generic.gsc:107-160`) already names
`map-extension-absent:<asset>`, `map-private-state-unobserved:<asset>`,
`craftable:*`, `debris-protocol-unsupported:*`, `position-world-unproven`,
`character`, and around power `power-generic-flag` /
`power-visual-not-replayed` (`mod/_savequit_power.gsc:79-82`). Those stay.
Below are the cases those generic names hide or under-describe. Labels are
**proposals**; the "Detect" column says what a read-only check can observe.

| Case | Map(s) | Why generic is wrong or silent | Detect | Proposed label |
|---|---|---|---|---|
| Switch tail skipped: perks stay unpowered | Verrückt | perk notifies live after `trigger` (`zm_asylum.gscasm:3704-3725`) | after generic ON, any `zombie_vending` trigger with `.power_on != 1` | `power-tail-not-replayed:zm_asylum` |
| Switch tail skipped: zones not connected | Der Riese | `connect_zones` after `trigger` (`zm_factory.gsc:681-682`) | asset = `zm_factory` (registry refuse row) | `power-tail-not-replayed:zm_factory` |
| Airlocks outside the door scan | Moon | `door_ids()` reads only `targetname zombie_door` (`mod/_savequit_capture.gsc:331`); airlocks are `zombie_airlock_buy` | `getentarray("zombie_airlock_buy","targetname").size > 0` | `doors-outside-stock-scan:zombie_airlock_buy` |
| Excavator breaches, NML side, custom round driver | Moon | world state not in schema (dlc5-inventory.md §zm_moon) | asset | `moon-world-state` |
| Teleporter / link capacity | Der Riese, Kino, Five | pads/links/DEFCON reset to fresh | asset | `teleporter-state:<asset>` |
| Landers, rocket, power cells | Ascension | PaP chain reset (dlc5-reextraction.md §3) | asset | `lander-state:zm_cosmodrome` |
| Random perk layout | Shi No Numa, Shangri-La, Moon A51 | layout re-drawn at load | asset | `machine-layout-redrawn:<asset>` |
| Zipline, elevators, minecart | Shi No Numa, Five, Shangri-La | transport reset; position kept at launch point | asset | `transport-state:<asset>` |
| Private power build, quests in level fields | B2W maps without an add-on | flag replayed, build/quests fresh (PRG root cause) | `isdefined(level.waw2bo2_compat_ready)` and no registry row | `b2w-private-state-unobserved:<asset>` |
| Time bomb, Leroy, maze, fountains | Buried | map-compatibility.md §Buried labels | asset | `refuse:buried-*` (existing proposals) |
| Afterlife, plane, craftables | Mob | no global power; craftables are not buildables | asset | `refuse:prison-*` (existing proposals) |
| Generators, staffs, robots, tank | Origins | power is six owners, not a bool | asset | `refuse:tomb-*` (existing proposals) |
| Grief / Turned / Meat | any | session admits any `z*` gametype (invulnerability-paths.md §2, `_savequit_session.gsc:71`) | `getdvar("g_gametype")` not in `zclassic`,`zstandard` | `mode-unsupported:<g_gametype>` |
| Unknown map, no family marker | any other | as today | no registry row, no B1 marker | `map-extension-absent:<asset>` (unchanged) |

Detection by asset name would break the core rule "this module never branches
on an asset name" (`mod/_savequit_generic.gsc:15-16`). So the asset-keyed rows
belong in the registry as **refuse-only rows** (a tuple pointing to a spec that
only adds labels), not as `if` branches in the generic module. The two
observable rows (Verrückt perk readback, Moon airlock count) can live in the
generic core because they test a stock field, not a name.

## Unverified

- **D2 completeness.** The 585 recovered buffers match the extraction pass, but
  nothing proves they are *all* the scripts of each zone. A hidden `_zm_blockers`
  or `_zm_perks` override would break D2. Experiment 1 settles it.
- **Generic power on L-pattern maps on the device.** That the replayed
  `power_on` reaches the stock perk loops in time (D4 timing hazard) is a
  source deduction; no DLC5 resume was run.
- **Nacht and Shi No Numa ordering.** Their power comes at
  `start_zombie_round_logic`; whether the resume gate holds before or after it,
  and that a second `turn_power_on_and_open_doors` is harmless, is not measured.
- **Shangri-La switch threads** stay parked after `on_power_on` back-fills the
  `*_pulled` flags; whether a later pull double-fires is not traced.
- **Der Riese zone connection** may also be reached by door flags
  (`zm_factory.gsc:325-339`); the tail is factual, its gameplay impact is not.
- **B2W n = 1.** B1/B2 are invariant by construction (verbatim copy, tag
  history); B3/B4 rest on converter configuration and one decompiled map.
  `level.dlc3` exists only on dlc3-template maps (`gsc_api.json:347-351`);
  the catalogue mentions "renamed-framework startup detection" (Dead Sand
  Elite), so non-template B2W maps exist and were not inspected.
- **Bundle size.** No loose compiled object above 38 KB is proven to load on
  2.3; the fused build itself (up to 47 KB) is not yet deployed (the phone
  still has the split `_savequit_*` files, `adb shell find scripts`).
- **Android parity** of every [pc-bc] finding beyond what the 2026-11-10
  Cheese Cube run measured (PRG §Evidence).

## Next two experiments

1. **DLC5: D2 completeness and generic power, one L map and one T map (device,
   read-only probe, needs elo's GO).** On the phone, launch `zm_theater` then
   `zm_asylum` with the current mod plus one diag row (extend
   `tools/probe/android-diag/zzz_sq_diag_v6.gsc`): `SQDIAG power=` printing
   `level.flag["power_on"]` and, for every `getentarray("zombie_vending","targetname")`,
   its `script_noteworthy` and `.power_on`. Per map: new game, power on, save at
   round end, quit, resume, read the row; then pull the logs:
   ```sh
   adb -s 192.168.1.134:40805 shell 'cd /sdcard/Emu/pluto_t6_full_game && \
     grep -E "zone zm_(theater|asylum): .* scripts|SQDIAG power=" t6requiem_log.txt usermaps/*/games_mp.log mods/DLC5/games_mp.log'
   ```
   Expected: `zone zm_theater: … 66 scripts` and `zone zm_asylum: … 35 scripts`
   (manifest counts, GSC+CSC, the way Cheese Cube logged 99 = 99), which closes
   D2; Kino after resume `power_on=1` and every machine `.power_on=1`; Verrückt
   after resume `power_on=1` but its four machines `.power_on=0`, which confirms
   the T pattern and the `power-tail-not-replayed` label. A higher script count
   means a hidden override: re-extract before trusting D2.
2. **B2W: a second converted map against B1-B4 (offline, read-only).** Take one
   map of the converter catalogue that does **not** use the dlc3 template
   (Dead Sand Elite, `catalog/compatibility.json` id 6588) or, if elo prefers,
   one he installs on the phone; extract it with the same commands as PRG
   §Evidence:
   ```sh
   python3 tools/gsc_sources.py --unlinker ~/.local/share/t6-savequit/tools/oat/Unlinker \
     --gsc-tool ~/.local/share/t6-savequit/tools/gsc/gsc-tool \
     --output artifacts/b2w-second/gsc <map>.ff <mod>.ff
   grep -rn "waw2bo2_compat_ready = 1\|flag_wait( \"electricity_on\" )\|_zm_blockers::init" artifacts/b2w-second/gsc/source
   ls artifacts/b2w-second/gsc/source/*/maps/mp/zombies/
   ```
   Expected: the marker and the bridge present (B1/B2), `_zm_blockers::init`
   reached from `_waw2bo2_zm` (B3), an owned `_zm_perks.gsc` with the
   `.power_on` setter (B4), no `level.dlc3`. All four present confirms UN SEUL
   ADAPTATEUR for the B2W layer; a missing one turns B2W into CAS PAR CAS and
   `sq_b2w` into per-map files only.

## Closed questions for elo

1. **Fold `sq_transit` into `sq_maps` (6 files) now, or keep 7 until a ~86 KB
   loose object is seen loading on 2.3?** Recommendation: keep 7; check it in
   the merge card with `tools/script_budget.py` plus the `loaded …sq_maps.gsc`
   log line after one device launch.
2. **DLC5 per-map add-ons in `sq_b2w` (bundle = third-party versioned maps) or
   in `sq_maps` (they run the stock `_zm` stack)?** Recommendation: `sq_b2w`,
   source prefix `_savequit_dlc5_*`, so Treyarch-frozen maps and maps whose
   package version moves (DLC5 2.0.5, waw2bo2 0.2.14→0.2.15) stay apart.
3. **Refuse-only registry rows** for the asset-keyed labels of §5 (one row per
   map, no replay), rather than branches in `_savequit_generic.gsc`?
   Recommendation: yes.
4. **Move rows 36-38 (`buildables_capture/format/report`) out of `sq_transit`**
   in the next bundle edit? Recommendation: yes, no behaviour change.
