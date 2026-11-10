# B2W sample: three waw2bo2 outputs, one native usermap, and the final split

Owner: researcher, card `t_445192cd`, 2026-11-10. This file owns the name
`research/adapter-families-b2w-sample.md`. Static, read-only audit: four mods
pulled read-only from the phone, decompiled offline, compared with the public
converter history. No game launch, no build, no deployment, no write on the
phone, no change in `mod/`.

It extends, and does not repeat, `research/adapter-families.md` (card
`t_ec461486`, branch `wt/t_ec461486`, commit `18792fe`, cited **AF**) and
`research/power-replay-generic.md` (card `t_d4da7f85`, branch `wt/t_d4da7f85`,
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

## Executive summary

1. **Pipeline:** the three `_waw` mods are all waw2bo2 outputs (converter files in each, plus identical bytecode). `zm_octagonal` is a native BO2 custom map built on a `_zm_usermap` template. Elo's hypothesis ("one real B2W") does not hold at the script level (§1).
2. **The B2W layer is uniform for every predicate the save relies on**: same bridge semantics at both versions, `_waw2bo2_compat` byte-identical between the two 0.2.15 maps, owned `_zm_perks` byte-identical across the three. The 0.2.14→0.2.15 differences are a renamed `clientnotify` call, a file that grew (1466→2376 lines) and a reworked solo-revive path (§2, §5).
3. **What changes for `sq_b2w`:** a single family module (`_savequit_b2w`) is enough. It needs one new capture, though: the **emulated perks** in `self.waw2bo2_perks`, which `getperks()` never sees. Cheese Cube Unlimited sells one, THE CHEESE CUBE sells two. Per map: ccube_u keeps its add-on, ccube_waw gets one registry row, rancid gets nothing (§4, §7).
4. **`zm_octagonal` is a third family**: it runs on the stock `_zm` stack, with forked gametype entries, a usermap framework and script-spawned world objects. It goes to the **generic core with one refuse-only registry row**: its 15 debris sit outside every stock scan. No new bundle (§6).
5. **Final count: 7 release files**: `sq_runtime`, `sq_storage`, `sq_interface`, `sq_restore`, `sq_transit`, `sq_maps`, `sq_b2w`. No `sq_dlc5` yet: no DLC5 add-on code exists. Margin under 64: 56 on the three B2W maps, 50 on octagonal (if its 6 in-FF `scripts/zm/` count), 34 on Moon (worst case) (§7).

## 1. Pipeline per mod, by proof (not by name or `mod.json`)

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

## 2. The bridge, and 0.2.14 against 0.2.15

### 2.1 The three bridges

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

### 2.2 Function set of `_waw2bo2_compat.gsc` against the tags [conv]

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

### 2.3 Structure and names, file by file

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

## 3. Surface per map

Mapents: `Unlinker --include-assets mapents` (§9). Counts are `classname` +
`targetname`.

### 3.1 Cheese Cube Unlimited (`zm_ccube_u_waw`, 0.2.14+)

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

### 3.2 THE CHEESE CUBE (`zm_ccube_waw`, 0.2.15), dlc3 template map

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

### 3.3 Rancid House (`zm_rancid_waw`, 0.2.15), non-template map

| Area | Mechanism | Evidence |
|---|---|---|
| Power | **none.** No `use_power_switch`, no `level.dlc3` anywhere in the tree, no `electricity_on` setter outside the bridge; `power_on` is only set by the dormant wrapper switch (`R/zm_rancid_waw.gsc:146`), whose entity is absent | `grep -rln "level\.dlc3" R/` = 0; `grep "flag_set("` (§9) |
| Doors / debris | 0 doors; **3 `zombie_debris` with `script_flag`** `chair1`, `couch1` (1000), `door1` (2000) | mapents lines 2536, 2593, 2637 |
| Buildables, machines, PaP | none (0 `zombie_vending`, 0 upgrade trigger), although the wrapper sets `zombiemode_using_pack_a_punch = 1` (`R/zm_rancid_waw.gsc:77`) | mapents |
| Box / walls | 1 chest (950), 4 `weapon_upgrade` | mapents line 2602 |
| Own behaviour | none found in `R/waw/nazi_zombie_rancid.gsc` (88 lines: weapons, powerups, fog, one sound). Dog code ships (`_waw2bo2_ai_dogs`), but nothing sets `dogs_enabled` (Unverified) | cited |

### 3.4 Octagonal Ascension (`zm_octagonal`, native usermap)

| Area | Mechanism | Evidence |
|---|---|---|
| Mode | forces `g_gametype zstandard` | `O/zm_octagonal/maps/mp/zm_octagonal.gsc:39` |
| Power | **no switch**; every perk is powered at round logic start by notifies | `turn_on_perks` `:181-207`, called `:167` |
| Doors / debris | **15 script-spawned "debris"**: `script_model p_rus_door_roller` + collision clip + `trigger_radius` with no `targetname` and no flag; buying deletes all three; state lives only in the thread | `O/mod/scripts/zm/debris_triggers.gsc:18-34` (15 calls), `:54-106` |
| Buildables | none | tree grep |
| Machines / PaP | 11 `zm_perk_machine` structs keyed `z{standard,classic,survival}_perks_zm_octagonal` (stock struct-spawn system); PaP struct present but `zombiemode_using_pack_a_punch = 0` | mapents lines 1256-1346; `zm_octagonal.gsc:62` |
| Other script-spawned buys | 8 wall buys (`weapon_buy_triggers.gsc:15-25`), 1 Ammo-Matic (`ammomatic.gsc:15-18`), a 50 000-point ending trigger that ends the game (`weapon_buy_triggers.gsc:108-165`) | cited |
| Own behaviour | custom round driver: `max_zombie_func` returns 999999 and keeps the real quota in `level.round_kill_quota`; `round_wait_func` counts `round_kills_this_round` (`:54-55,656-698`); timed **flame boss** every 180 s (`flame_boss.gsc:9-28`); mixed dogs every round (`:1427-1454`); per-player play-time HUD from `level.zm_octagonal_playtime_start` (`:232`); 7 `replacefunc` calls in `main` (`:77-84`) | cited |

## 4. What the generic core misses, one line per case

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

## 5. Verdict: is the converter layer uniform?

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

## 6. Octagonal: what it ships and where it belongs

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
- 6 of its `mod.ff` scripts sit under `scripts/zm/`. `research/script-cap-fusion.md`
  (branch `wt/t_0d52f8fe`, lines 67-69) says zone scripts under `scripts/` take
  slots. Whether these 6 are counted is Unverified (next experiment 2).
- It calls `replacefunc` from `main` (`zm_octagonal.gsc:77-84`). It therefore
  needs that builtin on the guest before any save code matters
  (`research/replacefunc-android.md`).

## 7. Final split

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

## Unverified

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

## Next two experiments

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

## Closed questions for elo

1. **The three `_waw` mods are waw2bo2 outputs (§1). Can this file's
   classification replace the "one real B2W" hypothesis?** Recommendation: yes;
   the bytecode is shared.
2. **Widen `_savequit_b2w` to emulated perks (new schema field + round-trip
   test) in the same card that creates `sq_b2w`?** Recommendation: yes; it is
   the only B2W-layer gap and it hits all three maps.
3. **Octagonal: refuse-only registry row now, adapter never unless elo plays it
   often?** Recommendation: yes; 15 script-spawned debris is a one-map problem.

## 9. Evidence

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
