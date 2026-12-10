# Adapter families: stock BO2, B2W conversions, DLC5 port, native usermaps

How maps are grouped into adapter families, and the B2W (waw2bo2) sample that fixed the split.

This file merges former standalone research documents, one part each. Section numbers carry the part letter (`§B.3` is section 3 of part B); a bare `§n` inside a part refers to that part. Short aliases defined in a part preamble (for example **AF**, **AL**) keep pointing at the part they name.

| Part | Former file | Subject |
|---|---|---|
| A | `adapter-families.md` | Adapter families: stock BO2, B2W conversions, DLC5 port, generic core |
| B | `adapter-families-b2w-sample.md` | B2W sample: three waw2bo2 outputs, one native usermap, and the final split |

## Part A: Adapter families: stock BO2, B2W conversions, DLC5 port, generic core


Owner: researcher, card `t_ec461486`, 2026-11-10.
Static, read-only audit: repository, recovered
decompiles already in `artifacts/`, a read-only `adb shell ls/find` of the
phone, and a read-only clone of the public B2W converter. No game launch, no
build, no deployment, no write on the phone, no change in `mod/`.

It cites, and does not repeat, [stock-maps.md](stock-maps.md#part-b-stock-bo2-compatibility-beyond-green-run)
(stock maps, row by row), [generic-core-design.md](generic-core-design.md)
(core vs extension ownership) and `research/power.md` (part A) (card
`t_d4da7f85`, branch `wt/t_d4da7f85`, not yet on `main`; cited **PRG**).

Platform tags: **[pc-bc]** T6 PC-format bytecode decompiled on this host (the
same `.ff` files the phone loads), **[device]** read-only listing of the phone
(SM-F971B, T6Requiem 2.3, `adb -s 192.168.1.134:40805`), **[conv]** source of the
B2W converter, **[mod]** this repository.

### Executive summary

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

### A.1 Inventory

#### A.1.1 Stock BO2 (6 maps, zone FFs on the phone)

`[device]` `ls /sdcard/Emu/pluto_t6_full_game/zone` (2026-11-10):
`zm_transit(+_patch, 15 gump zones)`, `zm_nuked(+_patch)`, `zm_highrise(+_patch)`,
`zm_buried(+_patch)`, `zm_prison(+_patch)`, `zm_tomb(+_patch)`; also
`zm_transit_dr(+_patch)`, a `zcleansed` asset (Turned), out of solo scope
(stock-maps.md (part B) §`zm_transit_dr`).

| Map | Asset | Shipped extension today | Evidence |
|---|---|---|---|
| Green Run | `zm_transit` | yes (4 tuples) | `mod/_savequit_registry.gsc:27-34` |
| Nuketown | `zm_nuked` | yes | `mod/_savequit_registry.gsc:35-36` |
| Die Rise | `zm_highrise` | yes | `mod/_savequit_registry.gsc:37-38` |
| Buried | `zm_buried` | no, generic core | absent from the registry |
| Mob of the Dead | `zm_prison` | no, generic core | absent from the registry |
| Origins | `zm_tomb` | no, generic core | absent from the registry |

#### A.1.2 Converted maps on the phone: 10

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

### A.2 Surface per map

#### A.2.1 Stock BO2

Row details, refusal labels and remaining measurements are in
stock-maps.md (part B) (Die Rise, Buried, Mob, Origins, Nuketown) and
[stock-maps.md](stock-maps.md#part-a-stock-bo2-map-conventions-and-restore-boundaries) §TranZit/§Mob/§Origins. Only the predicates that
decide the family are kept here. `R/` = `artifacts/map-compatibility/source/`.

| Map | Power: mechanism, flag | Doors / debris | Construction framework | Machines / PaP | Own behaviour |
|---|---|---|---|---|---|
| TranZit | buildable `powerswitch` (3 pieces) + lever, **reversible**, `power_on`, 30 s power event (`power.md:464-469`) | stock, 22 triggers / 17 groups (`stock-maps.md:246`) | `_zm_buildables`, 12 IDs | power + local (turbine) | bus, navcomputer branches (`stock-maps.md:499`) |
| Nuketown | set at start, no switch: `R/zm_nuked_patch/maps/mp/zm_nuked_standard.gsc:21` `flag_set("power_on")` | stock doors; custom debris function keeps triggers and sets `script_flag` (`zm_nuked.gsc:1048-1162`, cited in `mod/_savequit_capture.gsc:354-361`) | none inventoried | random delivery schedule (`zm_nuked_perks.gsc:138-164,370-384`) | perk drop timing |
| Die Rise | one switch, `flag_set("power_on")` at `R/zm_highrise_patch/maps/mp/zm_highrise.gsc:1137` | stock + elevator doors | `_zm_buildables` (`zm_highrise_classic.gsc:29`) | perks ride elevators (`zm_highrise_elevators.gsc:800-912`) | elevators, leaper rounds, Who's Who |
| Buried | one switch `R/zm_buried_patch/maps/mp/zm_buried_power.gsc:9-34`, flag at `:32` | stock + Leroy `sloth_barricade` namespace | `_zm_buildables` (`zm_buried_classic.gsc:56`) | Vulture callbacks | **time bomb** (`time_bomb_restore_active`, [buried.md](buried.md#part-b-burieds-time-bomb-the-stock-saverestore-the-game-already-ships)), maze, fountains, Leroy |
| Mob | **no global switch**: afterlife interactions + trip-2 all-perk unlock (stock-maps.md (part B) §Mob) | stock + afterlife doors | **`_zm_craftables`** (`R/zm_prison_patch/maps/mp/zm_alcatraz_classic.gsc:31-33`) | shockbox per machine | **plane** loop, flags `plane_built … portal_open` (`zm_alcatraz_sq.gsc:40-54`), afterlife |
| Origins | **six generators**, ownership/recapture (stock-maps.md (part B) §Origins) | stock + bunker/portals | **`_zm_craftables`** (`R/zm_tomb_patch/maps/mp/zm_tomb_classic.gsc:17-20`) | generator-gated, random pool | **giant robots** (`zm_tomb_giant_robot.gsc:111-177`, `robot_cycling`), tank, staffs |

#### A.2.2 DLC5, *Zombies Declassified* (9 maps)

Sources: `A/` = `artifacts/dlc5/`; `D/<map>/` =
`A/extraction-probe/maps/zm_<map>-verified/source/maps/mp/`; Nacht
`A/extraction-probe/nacht-final/source/maps/mp/`; Kino, Ascension, Shangri-La
mains `A/reextraction/source/zm_<map>.gsc`; Verrückt
`A/reextraction/assembly/zm_asylum.gscasm` (ASM, [dlc5.md](dlc5.md#part-c-dlc5-re-extraction-device-parity-and-the-four-resisting-mains)).
All [pc-bc]; the device and PC packages are byte-identical (dlc5.md §C.1).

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
  of the nine trees (dlc5.md:2176-2178).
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

Other surface, by map (sources in [dlc5.md](dlc5.md) §B.4
and dlc5.md §C.3, not repeated):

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

#### A.2.3 B2W, `zm_ccube_u_waw` (1 map)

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

### A.3 Verdict per family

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

### A.4 Proposed split of the 55 sources

Baseline: `mod/bundles.json` on `wt/t_0d52f8fe` (six files). Compiled sizes of
that build (`.worktrees/t_0d52f8fe/build/mod/scripts/zm/`, already built by that
card, read with `ls -la`): runtime 30 918, storage 41 486, interface 31 850,
restore 41 541, transit 38 405, maps 47 281 bytes. Rule used: **a family bundle
holds only code that runs for that family; code that runs on every map belongs
to a core bundle.** The registry calls every extension by qualified name, so
all bundles ship together on every map (release-packaging.md §C.2.2); the split
is about ownership and size, not optional loading.

Why `sq_storage`, `sq_interface`, `sq_restore` are kept and not folded into
`sq_runtime`: they are map-agnostic, and merging the four gives ~146 KB, four
times the largest loose object proven to load (38 KB, release-packaging.md (part C)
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
(release-packaging.md §C.2.1 rule 1), so it does not have to move.

**Pending modules (not in the 55, unmerged lanes):**

| Module | Branch | Proposed | Reason |
|---|---|---|---|
| `_savequit_ccube.gsc`, `_savequit_ccube_format.gsc`, `_savequit_ccube_power.gsc` | `wt/t_12fbd7b9` | **sq_b2w** | B2W per-map private build |
| `_savequit_status.gsc` | `wt/t_32e7cd5b` | sq_interface | HUD status, map-agnostic |
| `_savequit_position.gsc` | `wt/t_6c40f998` | sq_restore | generic collision probe replay |
| future `_savequit_b2w.gsc` (family readback B1/B2) | none | sq_b2w | converter layer, one module |
| future `_savequit_dlc5_<map>*.gsc` | none | sq_b2w (Q2) | third-party versioned map add-on |

`sq_b2w` is created in the same merge as `wt/t_12fbd7b9`; an empty bundle
would cost a slot for nothing. release-packaging.md §C.6 put the ccube modules in
`sq_maps` (dry run 57 131 bytes); this proposal moves them out (~9.9 KB).

### A.5 What stays generic and must be named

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
| Excavator breaches, NML side, custom round driver | Moon | world state not in schema (dlc5.md (part B) §zm_moon) | asset | `moon-world-state` |
| Teleporter / link capacity | Der Riese, Kino, Five | pads/links/DEFCON reset to fresh | asset | `teleporter-state:<asset>` |
| Landers, rocket, power cells | Ascension | PaP chain reset (dlc5.md §C.3) | asset | `lander-state:zm_cosmodrome` |
| Random perk layout | Shi No Numa, Shangri-La, Moon A51 | layout re-drawn at load | asset | `machine-layout-redrawn:<asset>` |
| Zipline, elevators, minecart | Shi No Numa, Five, Shangri-La | transport reset; position kept at launch point | asset | `transport-state:<asset>` |
| Private power build, quests in level fields | B2W maps without an add-on | flag replayed, build/quests fresh (PRG root cause) | `isdefined(level.waw2bo2_compat_ready)` and no registry row | `b2w-private-state-unobserved:<asset>` |
| Time bomb, Leroy, maze, fountains | Buried | stock-maps.md (part B) §Buried labels | asset | `refuse:buried-*` (existing proposals) |
| Afterlife, plane, craftables | Mob | no global power; craftables are not buildables | asset | `refuse:prison-*` (existing proposals) |
| Generators, staffs, robots, tank | Origins | power is six owners, not a bool | asset | `refuse:tomb-*` (existing proposals) |
| Grief / Turned / Meat | any | session admits any `z*` gametype (hud.md §C.2, `_savequit_session.gsc:71`) | `getdvar("g_gametype")` not in `zclassic`,`zstandard` | `mode-unsupported:<g_gametype>` |
| Unknown map, no family marker | any other | as today | no registry row, no B1 marker | `map-extension-absent:<asset>` (unchanged) |

Detection by asset name would break the core rule "this module never branches
on an asset name" (`mod/_savequit_generic.gsc:15-16`). So the asset-keyed rows
belong in the registry as **refuse-only rows** (a tuple pointing to a spec that
only adds labels), not as `if` branches in the generic module. The two
observable rows (Verrückt perk readback, Moon airlock count) can live in the
generic core because they test a stock field, not a name.

### Unverified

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

### Next two experiments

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

### Closed questions for elo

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

## Part B: B2W sample: three waw2bo2 outputs, one native usermap, and the final split


Owner: researcher, card `t_445192cd`, 2026-11-10.
Static, read-only audit: four mods
pulled read-only from the phone, decompiled offline, compared with the public
converter history. No game launch, no build, no deployment, no write on the
phone, no change in `mod/`.

It extends, and does not repeat, `research/map-families.md` (part A) (card
`t_ec461486`, branch `wt/t_ec461486`, commit `18792fe`, cited **AF**) and
`research/power.md` (part A) (card `t_d4da7f85`, branch `wt/t_d4da7f85`,
cited **PRG**). AF §2.3 defined the B2W predicates B1-B4 on one map; this file
tests them on three.

Platform tags: **[pc-bc]** T6 PC-format bytecode decompiled on this host (the
same `.ff` the phone loads), **[device]** read-only `adb` listing of the phone
(SM-F971B, T6Requiem 2.3, `adb -s 192.168.1.134:40805`), **[conv]** the public
converter `github.com/Ticass/B2W` (read-only blob-less clone, tags v0.2.2 to
v0.2.15, HEAD `16dc7b7`), **[mod]** this repository at `main` `14d4e9e`.

Paths: `U/` = `artifacts/ccube/gsc/source/zm_ccube_u_waw/maps/mp/` (PRG
extraction), `C/` = `artifacts/b2w-sample/zm_ccube_waw/gsc/source/zm_ccube_waw/maps/mp/`,
`R/` = `artifacts/b2w-sample/zm_rancid_waw/gsc/source/zm_rancid_waw/maps/mp/`,
`O/` = `artifacts/b2w-sample/zm_octagonal/gsc/source/`. `artifacts/` is ignored
by git; hashes and commands in §9 rebuild every path.

### Executive summary

1. **Pipeline:** the three `_waw` mods are all waw2bo2 outputs (converter files in each, plus identical bytecode). `zm_octagonal` is a native BO2 custom map built on a `_zm_usermap` template. Elo's hypothesis ("one real B2W") does not hold at the script level (§1).
2. **The B2W layer is uniform for every predicate the save relies on**: same bridge semantics at both versions, `_waw2bo2_compat` byte-identical between the two 0.2.15 maps, owned `_zm_perks` byte-identical across the three. The 0.2.14→0.2.15 differences are a renamed `clientnotify` call, a file that grew (1466→2376 lines) and a reworked solo-revive path (§2, §5).
3. **What changes for `sq_b2w`:** a single family module (`_savequit_b2w`) is enough. It needs one new capture, though: the **emulated perks** in `self.waw2bo2_perks`, which `getperks()` never sees. Cheese Cube Unlimited sells one, THE CHEESE CUBE sells two. Per map: ccube_u keeps its add-on, ccube_waw gets one registry row, rancid gets nothing (§4, §7).
4. **`zm_octagonal` is a third family**: it runs on the stock `_zm` stack, with forked gametype entries, a usermap framework and script-spawned world objects. It goes to the **generic core with one refuse-only registry row**: its 15 debris sit outside every stock scan. No new bundle (§6).
5. **Final count: 7 release files**: `sq_runtime`, `sq_storage`, `sq_interface`, `sq_restore`, `sq_transit`, `sq_maps`, `sq_b2w`. No `sq_dlc5` yet: no DLC5 add-on code exists. Margin under 64: 56 on the three B2W maps, 50 on octagonal (if its 6 in-FF `scripts/zm/` count), 34 on Moon (worst case) (§7).

### B.1 Pipeline per mod, by proof (not by name or `mod.json`)

Orchestrator correction (2026-11-11 22:20): elo thinks there is a single real B2W
(`zm_ccube_u_waw`) and that the two others are "random" maps. Each mod is
therefore classified by what its files contain.

| Mod (player name) | Proven pipeline | Evidence |
|---|---|---|
| `zm_ccube_u_waw` (Cheese Cube Unlimited) | **waw2bo2 0.2.14+** (AF, PRG) | 59 zone scripts mention `waw2bo2`; marker `U/waw/_waw2bo2_compat.gsc:19`; `waw_zm_ccube_u_waw.all.sab{s,l}` + `zmb_test.all.sab{s,l}` [device]; `mod.json` = the default text from `[conv] src/waw2bo2/package.py:56-60` ("(WaW -> BO2)", "converted by waw2bo2"); listed in the maintainer catalogue (`catalog/compatibility.json`, 2026-10-12, "Gameplay still requires validation") |
| `zm_ccube_waw` (**THE CHEESE CUBE**, a different map, not a revision) | **waw2bo2 0.2.15** | 58 zone scripts mention `waw2bo2`; marker `C/waw/_waw2bo2_compat.gsc:65`; the compat function set is **exactly** the v0.2.15 tag's (173 = 173, 0 missing, 0 extra), while it is 72 above v0.2.14; `waw_zm_ccube_waw.all.sabs` + `zmb_test.all.sab{s,l}` [device]; `mod.json` carries only the three `package.py` keys, with title and description taken from `menu_metadata.json` (`package.py:54-58`) |
| `zm_rancid_waw` (Rancid House) | **waw2bo2 0.2.15** | 49 zone scripts mention `waw2bo2`; `R/waw/_waw2bo2_compat.gsc` raw bytecode **byte-identical** to THE CHEESE CUBE's (sha256 `f444b0e5…a4a8c6`, §9); same `package.py` `mod.json` shape; `waw_zm_rancid_waw.all.sabs` + `zmb_test.all.sab{s,l}` [device] |
| `zm_octagonal` (Octagonal Ascension BO2 Remake, HD ERICK GAMES 1.2) | **native BO2 usermap**, not a conversion | 0 files mention `waw2bo2`; no `waw_*.sab*`; ships `maps/mp/maptypes/_zm_usermap{,_utility}.gsc` and forked `gametypes_zm/z{classic,standard}.gsc` (§6); signed zones (`TAff0100` + `PHEEBs71` auth header) whose signature fails against the Treyarch key; `mod.json` has an `author` key and a 4-space indent, so `package.py` did not write it; `mod.iwd` holds images + 2 Lua menus, `octagonal.iwd` holds one `zm_octagonal.d3dbsp.paths` (no script) |

All three `_waw` mods also ship the same converter payload in `mod.ff`: 34 scripts
with identical raw bytecode in all three (§2.3).

**Does Rancid's `mod.json` lie?** No. "B2W Converted Map (Experimental)" is a
free-text description the converter copies from the user's
`menu_metadata.json` (`package.py:54-58`). The files back it up (row above).
The name is not proof either way, though: THE CHEESE CUBE says nothing about
B2W and is a waw2bo2 output too.

**What may explain elo's impression (Unverified, a reading of the catalogue, not
of the files):** only Cheese Cube Unlimited has a maintainer test entry in
`catalog/compatibility.json`. "Rancid" appears only in `catalog/codrepo-maps.json`
(an index of downloadable WaW maps, "Nazi Zombie Rancid"). THE CHEESE CUBE is
in neither. So the two 0.2.15 mods are **converter outputs that nobody tested**,
not maps from another pipeline. Rancid's `games_mp.log` and `console_zm.log`
date from 2026-10-22 and report Plutonium `shortversion r5369`, so the package
was run on PC before it was copied to the phone [device, pulled read-only].

### B.2 The bridge, and 0.2.14 against 0.2.15

#### B.2.1 The three bridges

Both functions live in `_waw2bo2_compat.gsc`. `init()` starts the bridge with
`level thread power_bridge();`.

| Map | Converter | `init` call | `power_bridge()` | `power_bridge_bo2_to_waw()` | Body sha256 (decompiled text, 12 hex) |
|---|---|---|---|---|---|
| Cheese Cube Unlimited | 0.2.14+ | `U/waw/_waw2bo2_compat.gsc:63` | `:176-205` | `:217-223` | `68b0fcf2a831` / `2d5dc7a443d2` |
| THE CHEESE CUBE | 0.2.15 | `C/waw/_waw2bo2_compat.gsc:115` | `:270-299` | `:311-317` | `d4c50f2ef8e5` / `2d5dc7a443d2` |
| Rancid House | 0.2.15 | `R/waw/_waw2bo2_compat.gsc:115` | `:270-299` | `:311-317` | `d4c50f2ef8e5` / `2d5dc7a443d2` |

- **Byte for byte:** THE CHEESE CUBE and Rancid ship the **same compiled file**:
  `_waw2bo2_compat.gsc` raw bytecode sha256 `f444b0e5…a4a8c6` in both. Cheese
  Cube Unlimited's is `7710cbb7…fb5950`, a different file.
- **0.2.14 against 0.2.15, bridge only:** `diff` of the two `power_bridge`
  bodies gives one line, `clientnotify( "power_on" )` →
  `waw_clientnotify( "power_on" )` (`U:198` vs `C:292`). `power_bridge_bo2_to_waw`
  is identical text. The order is unchanged: `flag_wait("electricity_on")`, five
  perk notifies, early `return` if `power_on` is already set, then
  `electric_door`, `power_on`. This matches the tag history in AF §2.3 (B2).
- **Consequence for a replay of `power_on` (what the generic core does):**
  `power_bridge_bo2_to_waw` sets `electricity_on`, which wakes `power_bridge`.
  It sends `sleight_on`, `revive_on`, `doubletap_on`, `juggernog_on` and
  `Pack_A_Punch_on` (`C/waw/_waw2bo2_compat.gsc:278-286`), then returns early
  because `power_on` is already set. This holds on all three maps.

#### B.2.2 Function set of `_waw2bo2_compat.gsc` against the tags [conv]

The function names in each shipped decompile were compared with
`src/waw2bo2/compat/_waw2bo2_compat.gsc` at each tag.

| Shipped copy | v0.2.13 / v0.2.14 (101 functions) | v0.2.15 (173) | HEAD (208) |
|---|---|---|---|
| Cheese Cube Unlimited (111) | 0 missing, +10 | 62 missing | 100 missing |
| THE CHEESE CUBE, Rancid (173) | 0 missing, +72 | **0 missing, 0 extra** | 47 missing, +12 |

Cheese Cube Unlimited was therefore built **after** the v0.2.14 tag (2026-10-08)
but before v0.2.15: its `mod.ff` is dated 2026-10-12 21:31 [device], and the
template power switch was ported on 2026-10-12 (`8b2252a`, "Port the WaW DLC3
template power switch"). The two 0.2.15 maps match the v0.2.15 tag exactly. The
version string in `mod.json` is the converter's `__version__`, so "0.2.14" means
"0.2.14 plus development commits".

#### B.2.3 Structure and names, file by file

Raw bytecode sha256 of every common script, from the three manifests
(`u14` = Cheese Cube Unlimited, `c15` = THE CHEESE CUBE, `r15` = Rancid; `=`
identical, `≠` different):

| Script | u14 vs c15 | c15 vs r15 | Note |
|---|---|---|---|
| 34 `mod.ff` scripts (`gametypes_zm/zclassic`, `_zm_gametype`, `_hud_*`, `_zm_weap_*`, `_zm_melee_weapon`, traversals, `zm_death`, characters) | **= (all 34)** | **= (all 34)** | fixed converter payload, identical across versions. `zclassic` is stock (0 lines differ after dropping `#include`); `_zm_gametype` differs from stock only by stripped dev blocks (30 lines, all `/# … #/` and `println`) |
| `maps/mp/zombies/_zm_perks.gsc` (owned, B4) + `.csc` | **=** | **=** | same bytecode in the three maps |
| `waw/_waw2bo2_characters`, `_waw2bo2_oneway`, `waw/codescripts/character`, `waw/aitype/…`, `clientscripts/…/_waw2bo2_{perks,zm}.csc` | = | = | |
| `waw/_waw2bo2_animtrees`, `_waw2bo2_visions` | = | ≠ | per map |
| `waw/_waw2bo2_compat` | ≠ | **=** | version-bound, map-independent |
| `waw/_anim`, `_colors`, `_waw2bo2_environment.csc` | ≠ | = | version-bound |
| `waw/_waw2bo2_zm` (owned `_zm`) | ≠ | ≠ | configured per map: c15 vs r15 differ in 21 lines, every one a swap of `maps\mp\waw\_waw2bo2_score` (c15) for stock `maps\mp\zombies\_zm_score` (r15) |
| `waw/_waw2bo2_core`, `_waw2bo2_assets`, `_waw2bo2_precache`, `_waw2bo2_perks`, `_waw2bo2_stubs`, `_waw2bo2_weapons`, `_loadout`, map wrappers `zm_<map>*.gsc` | ≠ | ≠ | generated per map |
| only in 0.2.15: `_waw2bo2_ai_dogs`, `_bo2weapons`, `_hint_defaults`, `_hud_materials`, `_source_spawns`, `_source_speed_state`, `_spawner`, `_water_bullets`, `_zombie_behavior`, `_zombiemode_tesla.csc` | absent in u14 | present in both | added by 0.2.15 |
| only in c15: `_waw2bo2_score`, `_score_rules`, `_source_chase_policy`, `_busing`, `_zombiemode_perks_black_ops` | | | included per map |

**Names:** the module names a family adapter would read are stable across the
three: `level.waw2bo2_compat_ready`, flags `electricity_on` and `power_on`, the
two bridge functions, `_waw2bo2_zm::init` calling `maps\mp\zombies\_zm_blockers::init()`
(`U/waw/_waw2bo2_zm.gsc:147`, `C/…:153`, `R/…:154`), and the owned
`maps/mp/zombies/_zm_perks.gsc`. **Line numbers are not stable** (bridge at
176 vs 270, blockers call at 147/153/154), so AF's rule stands: predicates
must test flags and fields, never lines.

**Map wrapper:** `zm_<map>.gsc` is the same template on the three maps (654,
657, 653 lines). The diff between THE CHEESE CUBE and Rancid, map name
normalised, is the initial zone name and two `add_adjacent_zone` lines. Each
wrapper starts a BO2 switch thread that waits on `use_elec_switch`
(`zm_<map>.gsc:105,121-147`). That entity exists in none of the three mapents,
so the thread returns at once (`R/zm_rancid_waw.gsc:126-127`).

### B.3 Surface per map

Mapents: `Unlinker --include-assets mapents` (§9). Counts are `classname` +
`targetname`.

#### B.3.1 Cheese Cube Unlimited (`zm_ccube_u_waw`, 0.2.14+)

Surface in AF §2.3 and PRG §2. Not repeated, except two additions measured by
this card:

- **Emulated perk sold:** one `zombie_vending` has `script_noteworthy
  specialty_shades`. That perk is in the converter's emulated list
  (`U/waw/_waw2bo2_compat.gsc:1358-1381`), so `waw_setperk` stores it in
  `self.waw2bo2_perks` (`:1404`) and never calls `setperk` (purchase:
  `U/waw/_zombiemode_perks.gsc:646`).
- Mapents: 9 `zombie_door` (`magic_door`), 8 `zombie_debris`, 8 `enter_zone*`
  flags, 6 `zombie_vending`, 1 PaP (`zombie_vending_upgrade`), 11 `weapon_upgrade`,
  1 box, plus the private build triggers `{handle,wire,panel}_build_trig` and
  `turn_power_on`.

#### B.3.2 THE CHEESE CUBE (`zm_ccube_waw`, 0.2.15), dlc3 template map

| Area | Mechanism | Evidence |
|---|---|---|
| Power | template switch, `level.dlc3.useelectricswitch = 1`; flag **`electricity_on`**, bridged to `power_on` | `C/waw/nazi_zombie_ccube.gsc:52`; dispatch `C/waw/_waw2bo2_core.gsc:1663-1666`; switch thread `:1803-1820` (trigger `use_power_switch`, lever `power_switch` rotateroll, fx, `trig delete()` at `:1819`); `dlc3_code__power_electric_switch_on` `:1822-1854` sets the flag at `:1824`, then client notifies, perk notifies, `specialty_{armorvest,rof,quickrevive,fastreload}_power_on`, `pl1`, `exploder( 600 )` at `:1853` |
| Doors / debris | 6 `zombie_door` `magic_door`, cost 1500, **no `script_flag`**; 0 debris | mapents lines 949-994; zones `dlc3_zone_init` adds `enter_zone1/2` (`C/waw/nazi_zombie_ccube.gsc:92-96`), and no door declares them (Unverified whether zones open some other way) |
| Buildables | none (no `*_build*`, no `_zm_buildables`) | mapents; tree grep |
| Machines | 4 stock `zombie_vending` (Jugg, Double Tap, Speed, Revive); **6 `zombie_vending_black_ops`** (Stamin-up, PhD, Deadshot, Mule Kick, `specialty_leadfoot` "Dr Dagger", `specialty_boost` "Double-Dew"), owned by `_zombiemode_perks_black_ops`, each `turn_*_on` waiting on `electricity_on` | mapents lines 512-637, 803-877, 1063-1077, 2571; `C/waw/_zombiemode_perks_black_ops.gsc:14,46-121` (`flag_wait` at `:49,64,79,94,109,124`) |
| Emulated perks sold | `specialty_leadfoot`, `specialty_boost` → `self.waw2bo2_perks`, not `setperk` | emulated list `C/waw/_waw2bo2_compat.gsc:1965-1985`, store `:2008-2011`; purchase `C/waw/_zombiemode_perks_black_ops.gsc:244` |
| PaP | 1 `zombie_vending_upgrade` + `vending_pack_a_punch`, woken by `Pack_A_Punch_on` (owned `_zm_perks.gsc:524,678,919`) | mapents |
| Box | 3 chests, `usechestmoves = 1` | mapents `treasure_chest_use` ×3; `nazi_zombie_ccube.gsc:55-56` |
| Own behaviour | hellhounds + mixed rounds (`level.dogs_enabled`, `level.mixed_rounds_enabled`, `_waw2bo2_core.gsc:1723-1729`; next dog round random, `_waw2bo2_ai_dogs.gsc:304,319`); cheese easter egg (3 `trig1..3`, `hidden_song` + `tmdewait` `nazi_zombie_ccube.gsc:98-138`); perk side loops per player (`staminup`, `deadshot`, `mule_kick` `:158-245`, they read `waw_hasperk`); source scoring (`_waw2bo2_score`, swapped into the owned `_zm`) | cited |

#### B.3.3 Rancid House (`zm_rancid_waw`, 0.2.15), non-template map

| Area | Mechanism | Evidence |
|---|---|---|
| Power | **none.** No `use_power_switch`, no `level.dlc3` anywhere in the tree, no `electricity_on` setter outside the bridge; `power_on` is only set by the dormant wrapper switch (`R/zm_rancid_waw.gsc:146`), whose entity is absent | `grep -rln "level\.dlc3" R/` = 0; `grep "flag_set("` (§9) |
| Doors / debris | 0 doors; **3 `zombie_debris` with `script_flag`** `chair1`, `couch1` (1000), `door1` (2000) | mapents lines 2536, 2593, 2637 |
| Buildables, machines, PaP | none (0 `zombie_vending`, 0 upgrade trigger), although the wrapper sets `zombiemode_using_pack_a_punch = 1` (`R/zm_rancid_waw.gsc:77`) | mapents |
| Box / walls | 1 chest (950), 4 `weapon_upgrade` | mapents line 2602 |
| Own behaviour | none found in `R/waw/nazi_zombie_rancid.gsc` (88 lines: weapons, powerups, fog, one sound). Dog code ships (`_waw2bo2_ai_dogs`), but nothing sets `dogs_enabled` (Unverified) | cited |

#### B.3.4 Octagonal Ascension (`zm_octagonal`, native usermap)

| Area | Mechanism | Evidence |
|---|---|---|
| Mode | forces `g_gametype zstandard` | `O/zm_octagonal/maps/mp/zm_octagonal.gsc:39` |
| Power | **no switch**; every perk is powered at round logic start by notifies | `turn_on_perks` `:181-207`, called `:167` |
| Doors / debris | **15 script-spawned "debris"**: `script_model p_rus_door_roller` + collision clip + `trigger_radius` with no `targetname` and no flag; buying deletes all three; state lives only in the thread | `O/mod/scripts/zm/debris_triggers.gsc:18-34` (15 calls), `:54-106` |
| Buildables | none | tree grep |
| Machines / PaP | 11 `zm_perk_machine` structs keyed `z{standard,classic,survival}_perks_zm_octagonal` (stock struct-spawn system); PaP struct present but `zombiemode_using_pack_a_punch = 0` | mapents lines 1256-1346; `zm_octagonal.gsc:62` |
| Other script-spawned buys | 8 wall buys (`weapon_buy_triggers.gsc:15-25`), 1 Ammo-Matic (`ammomatic.gsc:15-18`), a 50 000-point ending trigger that ends the game (`weapon_buy_triggers.gsc:108-165`) | cited |
| Own behaviour | custom round driver: `max_zombie_func` returns 999999 and keeps the real quota in `level.round_kill_quota`; `round_wait_func` counts `round_kills_this_round` (`:54-55,656-698`); timed **flame boss** every 180 s (`flame_boss.gsc:9-28`); mixed dogs every round (`:1427-1454`); per-player play-time HUD from `level.zm_octagonal_playtime_start` (`:232`); 7 `replacefunc` calls in `main` (`:77-84`) | cited |

### B.4 What the generic core misses, one line per case

Method from AF §2.2: work left in the switch thread after `trigger`, notifies
nobody replays, entities outside the stock scans (`door_ids()` reads
`targetname zombie_door`, `mod/_savequit_capture.gsc:331`; debris snapshot
reads `targetname zombie_debris`, `:363-410`; perks come from `getperks()`,
`:251-272`).

| Map | Miss | Why | Impact |
|---|---|---|---|
| all three B2W | **emulated perks** (`specialty_shades` on ccube_u, `specialty_leadfoot` + `specialty_boost` on ccube_waw) | stored in `self.waw2bo2_perks`, never visible to `getperks()` (`U/waw/_waw2bo2_compat.gsc:1404`, `C/…:2008-2011`) | perk paid for, lost on resume |
| ccube_u | private 3-part build + lever, quests | PRG root cause, AF §2.3 | handled by `ccube.power/1` on `wt/t_12fbd7b9` |
| ccube_waw | switch thread tail: lever rotation, sparks, **`trig delete()`** | `_waw2bo2_core.gsc:1815-1819` run only in the switch thread | switch stays usable after resume; a second pull re-runs `…_switch_on` (harm Unverified) |
| ccube_waw | `pl1` client notify, `exploder( 600 )` | `_waw2bo2_core.gsc:1852-1853`, after the flag, same thread | visual only |
| ccube_waw | perk notifies, `specialty_*_power_on` | **not missed**: the bridge resends the five notifies (`compat.gsc:278-286`), and the owned `_zm_perks` loops emit the `_power_on` ones when they wake (`_zm_perks.gsc:995,1107,1221,1259`) | none |
| ccube_waw | black-ops machines | outside the `zombie_vending` scan, but their only power input is `electricity_on`, which the bridge sets | none for power; perk HUD icons of restored non-emulated perks not rebuilt (`perk_hud_create` runs only on purchase, `_zombiemode_perks_black_ops.gsc:256`) |
| ccube_waw | next dog round | random redraw at load (`_waw2bo2_ai_dogs.gsc:304`) | schedule differs after resume (not B2W-specific: the mod saves no dog schedule on any map) |
| rancid | nothing found | no power, 3 stock flagged debris inside the scan, no machines | generic is complete for this map (Unverified on device) |
| octagonal | **15 debris** | `trigger_radius` without `targetname`, outside every scan (`debris_triggers.gsc:54-106`) | every debris is closed again on resume; paid points gone; a player saved above a debris may be locked out of the lower floors (vertical map, debris from z −5 to 2722) |
| octagonal | flame boss timer and alive state | level fields + timer thread (`flame_boss.gsc:9-28`) | timer restarts from 0 |
| octagonal | play-time HUD | `gettime()` at first spawn (`zm_octagonal.gsc:232`) | display restarts |
| octagonal | round quota | recomputed by `max_zombie_func` at each round start (`:656-660`) | expected compatible with an inter-round save (Unverified on device) |

### B.5 Verdict: is the converter layer uniform?

**UNIFORM for everything the save reads, on three different maps and two
converter versions.** One `sq_b2w` family module is enough, plus at most one
registry row per map.

Facts, not impressions:

- B1 marker: same statement on the three maps (`U:19`, `C:65`, `R:65`).
- B2 bridge: same semantics on the three. Between versions, one textual change
  (`clientnotify` → `waw_clientnotify`, §2.1). Within 0.2.15, byte-identical
  bytecode on two unrelated maps.
- B3 doors: `_zm_blockers::init()` reached from the owned `_zm` on the three
  (§2.3). Doors and debris are stock entities (`zombie_door` / `zombie_debris`).
- B4 owned `_zm_perks.gsc`: **byte-identical** on the three.
- Emulated perk table: same 15 entries at both versions
  (`U/waw/_waw2bo2_compat.gsc:1358-1381`, `C/…:1965-1985`). This is the one
  B2W-layer gap the generic core has.

What **does** change with the version, and must not be keyed on:

- the compat file's size and function set (111 → 173 functions; line numbers
  move by about 94 lines);
- **solo Quick Revive in `waw_setperk`**: 0.2.14 gives `self.lives = 1` itself
  when one player is connected (`U/waw/_waw2bo2_compat.gsc:1395-1396`). 0.2.15
  delegates to a `level.waw2bo2_solo_revive` policy (`C/…:2002-2003`,
  `:2248-2299`) that neither 0.2.15 map defines, so that branch is dormant. It
  only matters if Quick Revive is bought through the WaW path; impact on the
  restore is Unverified;
- per-map generation: owned `_zm` configured with or without source scoring
  (§2.3), and template code (`level.dlc3.*`) only on dlc3 maps (ccube_u,
  ccube_waw), absent on Rancid.

The template layer (AF §2.3) is **not** uniform across B2W maps: Rancid has
none. A family module must therefore treat `level.dlc3` as optional and read
only B1, B2 and the emulated perk table.

### B.6 Octagonal: what it ships and where it belongs

**It does not fork the BO2 core.** The 62 scripts recovered (10 zone + 52
`mod.ff`) contain no `_zm.gsc`, `_zm_blockers`, `_zm_perks`, `_zm_powerups`,
`_zm_game_module` or `_zm_gametype`. Measured against the stock sources in
`artifacts/map-compatibility/source/`, after dropping `#include`, dev blocks
and `println`:

| Shipped | Compared with | Lines that differ | Nature |
|---|---|---|---|
| `mod/maps/mp/zombies/_zm_melee_weapon`, `_zm_weap_ballistic_knife`, `_zm_weap_claymore` | `zm_buried_patch` copies | 0 | stock copies |
| `_zm_magicbox_prison` | `zm_prison_patch` | 4 | locked-box (joker) setup removed |
| `_zm_perk_divetonuke` | `zm_buried_patch` | 5 | always the network-optimised explosion |
| `gametypes_zm/zstandard` | `zm_buried_patch` | 13 | **fork**: drops `post_gametype_main`, `rungametypeprecache`, `rungametypemain`, `enable_dog_rounds`, `kill_all_zombies`; calls `setup_standard_objects` + `setup_classic_gametype` and starts `round_start` itself |
| `gametypes_zm/zclassic` | `zm_transit_dr_patch` | 13 | same fork |
| `maps/mp/maptypes/_zm_usermap{,_utility}` (583 + 457 lines) | none (not stock) | n/a | community usermap framework: CSV-driven weapons, powerups and fx, `start_zombie_mode` |
| `scripts/zm/{debris_triggers,weapon_buy_triggers,ammomatic,flame_boss,deathmachine_powerup,zombie_blood_powerup}` | none | n/a | map features, spawned by script |

**Classification: a third family, "native BO2 usermap".** It runs the stock
`_zm` stack (same doors, perks and power primitives as Treyarch maps). It has
no WaW layer, so not B2W, and it is not the DLC5 port either: it has the
usermap framework, `replacefunc` overrides and its main world features spawned
by script. For the save it behaves **like stock** for perks, power (always on),
box and walls, and **like nothing known** for its debris. No family adapter is
warranted for one map. It belongs to the generic core plus **one refuse-only
registry row** (`refuse-only`, AF §5 closed question 3) that names
`doors-outside-stock-scan:script-spawned-debris` and
`map-private-state-unobserved:zm_octagonal` (flame boss). If a real adapter is
written later (debris replay by origin key, `debris_triggers.gsc:39-46`), it is
third-party versioned map code and follows AF closed question 2.

Two side facts with a budget impact:
- 6 of its `mod.ff` scripts sit under `scripts/zm/`. `research/release-packaging.md` (part C)
  (branch `wt/t_0d52f8fe`, lines 67-69) says zone scripts under `scripts/` take
  slots. Whether these 6 are counted is Unverified (next experiment 2).
- It calls `replacefunc` from `main` (`zm_octagonal.gsc:77-84`). It therefore
  needs that builtin on the guest before any save code matters
  (`research/android-guest-gsc.md` (part B)).

### B.7 Final split

Baseline: AF §4 (55 sources on `main` `14d4e9e`, the same set as
`mod/bundles.json` on `wt/t_0d52f8fe`). This card **changes no core row**. Its
findings only touch `sq_b2w` and the registry:

| Source | Bundle | Change from AF §4 | Reason |
|---|---|---|---|
| rows 1-13 (`main` … `_savequit_power`) | sq_runtime | none; `_savequit_registry.gsc` gains 2 rows, written as data | ccube_waw note row; octagonal refuse-only row; rancid needs none |
| rows 14-22 | sq_storage | none (rows 36-38 moves stay as AF proposed) | |
| rows 23-26 | sq_interface | none | |
| rows 27-35 | sq_restore | none | |
| rows 39-46 | sq_transit | none | stock TranZit only |
| rows 47-55 | sq_maps | none | stock Treyarch maps only; octagonal adds nothing here now |
| `_savequit_ccube{,_format,_power}.gsc` (`wt/t_12fbd7b9`) | **sq_b2w** | confirmed | ccube_u private build |
| future `_savequit_b2w.gsc` | **sq_b2w** | scope **widened**: B1/B2 readback **plus emulated perk capture/restore** (`self.waw2bo2_perks`, §4); `level.dlc3` optional | uniform layer, §5 |
| `sq_dlc5` | **not created** | 0 DLC5 modules exist; an empty bundle costs a slot | revisit with the first `_savequit_dlc5_*` file |

Emulated perk capture is a **new save field**. AGENTS.md requires it to be
declared in the schema and covered by a round-trip test in `tools/`, which is
work for a code card, not this one.

**Files shipped: 7** (`sq_runtime`, `sq_storage`, `sq_interface`, `sq_restore`,
`sq_transit`, `sq_maps`, `sq_b2w`). They become 6 if `sq_transit` folds into
`sq_maps` (AF closed question 1).

**Margin under 64**, from `tools/script_budget.py` (branch `wt/t_0d52f8fe`) on
a fresh read-only device listing, with the 6-file build, plus 1 for `sq_b2w`:

| Map | Third party | Ours | Demanded | Margin |
|---|---|---|---|---|
| zm_ccube_u_waw, zm_ccube_waw, zm_rancid_waw | 1 (`reviveIconFIX.gsc`) | 7 | 8 | **56** |
| zm_octagonal (with its 6 in-FF `scripts/zm/`) | 7 | 7 | 14 | **50** (56 if they do not count) |
| zm_moon, fs_game DLC5 (worst map) | 23 | 7 | 30 | **34** (fusion doc §3: 35 with 6 files) |

### Unverified

- **Device behaviour of anything above.** No resume was run on the three new
  maps. All B2W and octagonal statements are [pc-bc] from the same `.ff` files
  the phone loads.
- **Which toolchain signed octagonal's zones.** The auth header is the
  Treyarch format, but the signature fails against the Treyarch key. The
  extraction re-wrapped the zones as unsigned `TAffu100` (§9); the decrypted
  content loaded without error, so the payload is intact.
- **Octagonal's 6 in-FF `scripts/zm/` and the 64 cap** (counted or not).
- **Zones on THE CHEESE CUBE:** the doors carry no `script_flag`, yet the zone
  manager waits on `enter_zone1/2`. How zones open there was not traced.
- **Solo Quick Revive path at 0.2.15** (§5): whether either 0.2.15 map sells
  Quick Revive through `waw_setperk` rather than the owned `_zm_perks`.
- **Second pull of THE CHEESE CUBE's switch after resume** (trigger not
  deleted): harmless or double-firing.
- **Rancid dogs:** dog code ships, but whether dog rounds run was not traced.
- **Why elo sees two "random" maps.** §1 offers a catalogue reading; it is not
  his statement.

### Next two experiments

1. **B2W emulated perk on the device (needs elo's GO, probe card).** Extend
   `tools/probe/android-diag/zzz_sq_diag_v6.gsc` with one row
   `SQDIAG b2w=` printing `isdefined(level.waw2bo2_compat_ready)`,
   `flag("electricity_on")`, `flag("power_on")`, the keys of
   `player.waw2bo2_perks` and `player getperks()`. On THE CHEESE CUBE: new game,
   switch on, buy Double-Dew (`specialty_boost`) and Stamin-up, save at round
   end, quit, resume. Then:
   ```sh
   adb -s 192.168.1.134:40805 shell 'cd /sdcard/Emu/pluto_t6_full_game && \
     grep -E "SQDIAG b2w=|autoexec script\(s\) found for zm / zm_ccube_waw" t6requiem_log.txt mods/zm_ccube_waw/games_mp.log'
   ```
   Expected: before save `boost` in `waw2bo2_perks`, `specialty_longersprint` in
   `getperks()`; after resume `electricity_on=1 power_on=1`,
   `specialty_longersprint` back, **`boost` missing**. That confirms the §4 row
   and the `sq_b2w` scope; `boost` present would mean the gap is already
   covered somewhere else.
2. **Octagonal slots and debris on the device (needs elo's GO).** Launch
   `zm_octagonal` once with the current mod, open two debris, save at round end,
   resume, then:
   ```sh
   adb -s 192.168.1.134:40805 shell 'cd /sdcard/Emu/pluto_t6_full_game && \
     grep -nE "autoexec script\(s\) found for zm / zm_octagonal|more than 64|replacefunc|debris_triggers|flame_boss" t6requiem_log.txt'
   ```
   Expected: `[mods] N autoexec script(s) found for zm / zm_octagonal` with
   N = 6 + 1 + 6 = 13 on the current device layout (as with
   `script_budget.py --zone scripts/zm/=6`, before replacing our split files) if
   the in-FF `scripts/zm/` count, N = 7 otherwise. After resume, both debris
   standing again, which confirms the refuse row. A `replacefunc` error at load
   would make octagonal unusable on the port, whatever the save does.

### Closed questions for elo

1. **The three `_waw` mods are waw2bo2 outputs (§1). Can this file's
   classification replace the "one real B2W" hypothesis?** Recommendation: yes;
   the bytecode is shared.
2. **Widen `_savequit_b2w` to emulated perks (new schema field + round-trip
   test) in the same card that creates `sq_b2w`?** Recommendation: yes; it is
   the only B2W-layer gap and it hits all three maps.
3. **Octagonal: refuse-only registry row now, adapter never unless elo plays it
   often?** Recommendation: yes; 15 script-spawned debris is a one-map problem.

### B.9 Evidence

Pulled read-only with `adb -s 192.168.1.134:40805 pull` from
`/sdcard/Emu/pluto_t6_full_game/mods/<mod>/` into
`artifacts/b2w-sample/<mod>/ff/` (ignored). `artifacts/b2w-sample/SHA256SUMS`:

| File | Bytes | SHA-256 |
|---|---|---|
| `zm_ccube_waw/ff/zm_ccube_waw.ff` | 24 531 200 | `c4e7fd041b61387835b1dfb9538bfda04dd4d10d64376f2e66e9e76d698b51d1` |
| `zm_ccube_waw/ff/mod.ff` | 150 086 912 | `153c17bc909db89cc2cba269b831b8dc517d3bc88fc32406aec68136cff389a5` |
| `zm_ccube_waw/ff/mod_load.ff` | 6 592 | `916b80c8d02cd9ea8389ed04418bed1515a08c5f56fb8f9d86feb4e61c93a282` |
| `zm_ccube_waw/ff/mod.json` | 100 | `e584e551086439ad9dd85206af99a09abe9ec325f74c1fc26c02152a84997db1` |
| `zm_rancid_waw/ff/zm_rancid_waw.ff` | 24 278 464 | `580e82a24c1d2fab83d172765bd630ab631c18f1731c87206bce9bb6e35fc843` |
| `zm_rancid_waw/ff/mod.ff` | 143 926 464 | `3e1cfd33ceb11eaad5047fc11564bf867adc49644f243829cc177134ab59334d` |
| `zm_rancid_waw/ff/mod_load.ff` | 6 656 | `80e36f516c44968912893562079abbc6144f838e51324592296d6a03a204a89a` |
| `zm_rancid_waw/ff/mod.json` | 110 | `b5a98abdc2bad596b85946fb90a392ec59f329a3d2bebbd8a7a07bfe6bb3dd43` |
| `zm_octagonal/ff/zm_octagonal.ff` | 6 708 480 | `7ee4dc77a9966fac39f069b049ed744902875573f5fe22df784ce1bef614c23a` |
| `zm_octagonal/ff/mod.ff` | 49 617 536 | `58bdb566457ce4b8dfce2a013fe5e975fd385db7a0c2799f715b12936d07fc5a` |
| `zm_octagonal/ff/mod.iwd` | 7 457 790 | `9925a380bb7e4a81b1b12f751d02cb9f931d40351c6964aef293218650fd3171` |
| `zm_octagonal/ff/octagonal.iwd` | 298 192 | `6cb0ac4b6d1877d343f3164d6c801081137ca2b6e84e936552f39526398db388` |
| `zm_octagonal/ff/mod.json` | 129 | `1c7b12a36dc24f52ceecf909080de0b99960e8b0775b208f28daf61bda5a7b29` |

Cheese Cube Unlimited reuses PRG's extraction (`artifacts/ccube/`, hashes in
PRG §Evidence). Device listing used for the budget:
`artifacts/b2w-sample/device-gsc-listing-2026-11-10.txt` (120 lines, sha256
`074d53b0…dba5d2`). The `waw_*.sab*`, `zmb_test.*` and `.ipak` files were not
pulled (sound and images, no script).

Commands (repository root; `U=~/.local/share/t6-savequit/tools/oat/Unlinker`
`fe36b530…ea23`, `G=~/.local/share/t6-savequit/tools/gsc/gsc-tool`
`0b6ea1d2…57bf2`, same as PRG):

```sh
A=artifacts/b2w-sample
for m in zm_ccube_waw zm_rancid_waw; do
  python3 tools/gsc_sources.py --unlinker $U --gsc-tool $G --timeout 300 \
    --output $A/$m/gsc $A/$m/ff/$m.ff $A/$m/ff/mod.ff
  $U --no-color --include-assets mapents --output-folder $A/$m/mapents $A/$m/ff/$m.ff
done
#  zm_ccube_waw: 103 + 34 = 137 scripts, 0 errors; zm_rancid_waw: 91 + 34 = 125, 0 errors
```

Octagonal's zones are signed (`TAff0100`, `PHEEBs71`, name `zm_octagonal` /
`mod`, loading flags 0), and Unlinker v0.34.0 stops with "Loaded fastfile has
an invalid signature". OAT's T6 loader treats `TAffu100` as the same Salsa20
deflate stream without an auth header (`ZoneLoaderFactoryT6.cpp`, v0.34.0,
`InspectZoneHeaderT6` / `AddAuthHeaderSteps`). The copy therefore drops the
300-byte auth header (8 magic + 4 flags + 32 name + 256 signature) and rewrites
the magic:

```sh
python3 - <<'EOF'
for n in ['zm_octagonal','mod']:
    b=open(f'artifacts/b2w-sample/zm_octagonal/ff/{n}.ff','rb').read()
    assert b[:8]==b'TAff0100' and b[12:20]==b'PHEEBs71'
    open(f'artifacts/b2w-sample/zm_octagonal/ff-unsigned/{n}.ff','wb').write(b'TAffu100'+b[8:12]+b[312:])
EOF
python3 tools/gsc_sources.py --unlinker $U --gsc-tool $G --timeout 300 --output $A/zm_octagonal/gsc \
  $A/zm_octagonal/ff-unsigned/zm_octagonal.ff $A/zm_octagonal/ff-unsigned/mod.ff
#  zm_octagonal: 10 + mod: 52 = 62 scripts, 0 errors
#  re-wrapped sha256: zm_octagonal 3c0dcb49…a214fd, mod c54b182b…a0eb300
```

Key raw bytecode digests (from each `manifest.json`):

| Script | u14 | c15 | r15 |
|---|---|---|---|
| `maps/mp/waw/_waw2bo2_compat.gsc` | `7710cbb7363fa085…` | `f444b0e558299814…` | `f444b0e558299814…` |
| `maps/mp/waw/_waw2bo2_zm.gsc` | `a1ee43d9dd2a6992…` | `641f5f2472d0ffc0…` | `bd3de51899fa160c…` |
| `maps/mp/waw/_waw2bo2_core.gsc` | `69fae0717ceab944…` | `5d08c0dc98310d96…` | `d407c49fdd7a79ac…` |

Converter references [conv]: tags `v0.2.14` = `27b4963` (2026-10-08),
`v0.2.15` = `6b5f01d` (2026-10-19), HEAD `16dc7b7` (2026-11-10);
`git log v0.2.14..v0.2.15 -- src/waw2bo2/compat/_waw2bo2_compat.gsc` lists the
commits between them, among them `661b4b8` "Route WaW clientNotify to the
compat wrapper" (the bridge change of §2.1).
