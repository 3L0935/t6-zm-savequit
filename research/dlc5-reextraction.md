# DLC5 re-extraction: device parity and the four resisting mains

Research date: 2026-11-05. Owner: owl, task 59d9f0b8-5252-43f1-9155-fa32e165fa8e.
**All four formerly unreadable main GSCs are now readable at bytecode level;
Temple, Theater and Cosmodrome decompile completely, Asylum is fully
disassembled and 48/70 decompiled.** This report supersedes the "four mains
missing" status of [dlc5-extraction.md](dlc5-extraction.md) §4,
[dlc5-decompiler.md](dlc5-decompiler.md) and [dlc5-graywolf.md](dlc5-graywolf.md),
not their recovered buffers or tool identities. No mod code, test, deployment,
game launch or tool installation was made. The device was only read (`adb shell
sha256sum`, `adb pull` of two logs into `/tmp`).

Labels: **PROVED** = read in bytes/bodies/logs cited here; **DEDUCTION** = follows
from proved facts but was not itself observed; **HYPOTHESIS** = to be tested.
All bytecode is the T6 **PC** v6 format (`80 47 53 43 0d 0a 00 06`) carried by
the DLC5 package; nothing here is AArch64 engine code.

## Evidence roots

- `E/` = tracked [evidence/dlc5-reextraction/](evidence/dlc5-reextraction/):
  recipes (`xref.py`, `validate_xref.py`, `sortexports.py`,
  `relocate_includes.py`, `subset.py`, `cover.py`, plus the failed-route
  recipes `isolate.py`, `prefix.py`, `tailfix.py`), `results.json` (input and
  output SHA-256), device/PC hash lists and validation logs.
- `A/` = ignored `artifacts/dlc5/reextraction/`: recovered sources
  (`source/`), assemblies (`assembly/`), header-transformed analysis copies
  (`analysis-copies/`), per-export xref tables (`zm_*.xref.json/.txt`), device
  logs (`device/`), and `sha256.txt`.
- Inputs: the main buffers already carved by the extraction route,
  `artifacts/dlc5/extraction-probe/maps/zm_<map>-verified/maps/mp/zm_<map>.gsc`
  (digests in `E/results.json`; they equal
  [evidence/dlc5-decompiler/identities.json](evidence/dlc5-decompiler/identities.json)).
- Tool: the installed, unchanged gsc-tool 1.6.2.364
  (`0b6ea1d2…7bf2`). Python 3 standard library only.

## 1. Device versus PC package

**PROVED — byte identity.** `adb shell sha256sum` over
`/sdcard/Emu/pluto_t6_full_game/usermaps/*/*` (9 × `<map>.ff`, `en_<map>.ff`,
`<map>.ipak`, `mods.iwd`) and `mods/DLC5/{mod_load.ff, mod_patch.ff,
mod_load.ipak, mods.iwd, mod.json}`: 41 files. The same 41 relative paths under
`/home/elo/Downloads/Requiem_DLC5/` hash identically (`E/device-vs-pc.sha256.txt`,
`diff` empty). Every byte analysed by the earlier passes is therefore the byte
the Android port loads. Sizes and mtimes (2026-09-15) also match.
Example: `zm_asylum.ff` = `a602d1bd…2cee` on both.

Consequence (**PROVED**): there is no "Android version" of these FFs that could
carry more readable scripts. The PC-versus-Android cross-check of the five
readable mains (task item 3) is settled by this identity: **no difference**, so
no difference touching power, perks, PaP or box.

**PROVED — loose overlays.** `scripts/zm/zm_<map>/` on the device holds
`zzz_protoround.gsc` (`517a5703…`) and `zzz_zm_roundfix.gsc` (`ba316606…`) for all
nine maps, identical to the PC copies. The PC package additionally has
`reviveIconFIX.gsc` (`8cd42f8d…`, 1,469 bytes) in each of the nine folders; the
device has none (`E/device-overlay-scripts.sha256.txt` versus
`E/pc-overlay-scripts.sha256.txt`). Its string table (`monitorlaststand`,
`entering_last_stand`, `corpse_revive_icon`, `waypoint_revive`, `newhudelem`)
shows a last-stand HUD helper, not a power/perk/box mechanic. Why it is absent
from the device is not established.

**PROVED — shared mod FFs.** The OAT listings already retained under
`artifacts/dlc5/shared-scripts/logs/` read both shared FFs to the end (exit 0):
`mod_load.ff` = 399 assets, one script (`clientscripts/mp/zombies/_zm_utility.csc`);
`mod_patch.ff` = 1,111 assets (364 image, 303 xanim, 214 material, 59 xmodel,
53 fx, 16 weapon, …), **zero scripts**. No map script lives in either.

**PROVED — the port loads DLC5.** The device `t6requiem_log.txt` (pulled
2026-11-05) records `[content] zone 'mod_load' from C:\t6zm\mods\DLC5\mod_load.ff`
(line 1685) and `mods/DLC5/mods.iwd: 17 files` (line 252). The device
`mods/DLC5/games_mp.log` (`afd5e9d8…`, 9,129,800 bytes) contains `InitGame`
lines with `fs_game\mods/DLC5` for `zm_prototype`, `zm_theater`, `zm_pentagon`,
`zm_asylum`, `zm_factory`, `zm_cosmodrome`, `zm_moon`: those maps reached
`InitGame` on Android. The log holds only join/exit lines, no script output, so
it proves nothing about mechanics.

**PROVED — common server scripts are not in the DLC5 package.** None of the 585
carved map buffers nor the two shared FFs contains `_zm_game_module.gsc`,
`_zm_perks.gsc` or `_zm_magicbox.gsc` (per-map manifests in
`research/evidence/dlc5-extraction/zm_*.manifest.json`). **DEDUCTION:** the
DLC5 maps call the base game's common scripts. For power, the stock
`patch_zm` body `_zm_game_module.gsc::turn_power_on_and_open_doors`
(`artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/zombies/_zm_game_module.gsc:119–138`,
`9c851be7…`) does `flag_set("power_on")`, `setclientfield("zombie_power_on", 1)`
and notifies electric doors. That this exact body runs under the Android
guest is not independently proven here.

## 2. New carving and conversion routes on the four mains

Previous status, one line each: OAT asset loader rejects all nine primary FFs
(unchanged, not retried); ACTS 3.3.0 rejects the VM header (not retried);
current gsc-tool source and `--t6fixup` give the same errors (not retried);
GrayWolf reads the same 35 Asylum buffers byte-for-byte (not retried).

### 2.1 Header-table cross-reference (no instruction decoding)

`E/xref.py` parses the T6 PC v6 header (offsets at 0x08–0x2c, counts at
0x30–0x3e), the include table, every string fixup (`u16 string, u8 count,
u8 type, u32 refs[]`) and every import (`u16 name, u16 namespace, u16 refs,
u8 params, u8 flags, u32 refs[]`), and attributes each reference to the export
whose `[start, next start)` range holds it. It asserts exact table adjacency
(string table ends at the fixup table, imports end at the animtree table).
All eight mains parse with every bound satisfied.

Validation (**PROVED**), `E/validate-readable-mains.txt`: on the four mains
that already decompiled (Factory, Moon, Pentagon, Sumpf), 7,571 of 7,589
attributed strings/calls occur inside the decompiled body of the export they
were attributed to. All 18 misses are compiler `foreach` temporaries
(`_k<n>`/`_a<n>`), which the decompiler renders as `foreach`. The xref tables
are therefore a reliable per-function skeleton even without a decompiler.

### 2.2 Root causes of the four failures

**PROVED — porter binary patches.** Temple and Theater export tables are **not
sorted by bytecode offset** (3 and 4 inversions); the other seven mains have
zero inversions and their last table entry is the highest offset. The
out-of-order entries are functions appended by the porter, with the originals
renamed `*_orig`:

- Temple `include_weapons` (source line 1089) adds `spikemore_zm` then calls
  `include_weapons_orig`; `custom_add_weapons` (1095) registers the Spikemore
  purchase/callback then calls `custom_add_weapons_orig`.
- Theater `include_weapons` (657) adds `tesla_gun_upgraded_zm`;
  `offhand_weapon_overrride` (663) registers `bowie_knife_zm` and calls
  `offhand_weapon_overrride_orig`. The appended names sit after the fixup
  offset (`zm_theater.gsc` bytes 0x5472–0x553f).

Theater also has its 32-entry **include table inside the pre-code string pool**
(header include offset 0x20c6 < cseg 0x2146); the eight other mains place it
after the fixup table. Cosmodrome and Asylum have neither anomaly.

Temple's reported `import reference not found at index 5A03` lies in the six
inter-function bytes after `_rand_perk_index` (`0x59d0..0x5a08`), not inside a
decoded instruction: **PROVED** by the xref ranges and the bytes
`02 01 42 32 00 00 00 00` at 0x5a00.

### 2.3 Trials and results

Every transformation below writes an **analysis copy**; instruction bytes,
strings and imports are never changed. Results in `E/results.json`.

| # | Trial (recipe) | Target | Result |
|---|---|---|---|
| T1 | Single-export isolation, cseg cut at next export (`isolate.py`) | Asylum control | Fails on 11/70 disasm, 57/70 decomp: cutting a function alone makes gsc-tool decode its tail bytes. Rejected as a framing |
| T2 | Single-export isolation, original cseg size (`ISOLATE_CSEG=keep`) | Asylum control | Decodes linearly past the function into later tails (`332F`, `3447`, …). Rejected |
| T3 | Iterative zeroing of failing tail bytes (`tailfix.py`) | Temple | 10 bytes in 5 tails, then fails at 0x681E (end of cseg). Rejected: patches bytes, superseded by T4 |
| T4 | **Sort export table** (`sortexports.py`) | Temple | **disasm ok, decomp ok**, 61/61 functions; ASM function order = sorted exports |
| T4 | same | Theater | still `map::at` |
| T4 | same | Cosmodrome, Asylum | no entry moved; errors unchanged |
| T5 | Header-count probes: includes, animtrees, strings, imports set to 0 | Theater | `map::at` persists in all four; every single export alone also fails → global, not code |
| T6 | **Relocate include table** to end of file, vacated bytes zeroed (`relocate_includes.py`) on the sorted copy | Theater | **disasm ok, decomp ok**, 32/32 functions; includes identical as a set |
| T7 | Prefix bisection (`prefix.py`) | Cosmodrome | k ≤ 62 succeed (apart from tail-cut false failures), k ≥ 63 fail: export #63 `gamemode_callback_setup` (0x5c78–0x5cd4) is the boundary |
| T8 | **Export ranges** `[0,62) [62,63) [63,69)` with cseg cut (`subset.py`) | Cosmodrome | **all three disasm and decomp ok**: 69/69 functions |
| T9 | Recursive range cover (`cover.py`) | Asylum | decomp ok for `[0,35) [52,56) [61,70)` = 48/70; exports 35–51 and 56–60 crash the decompiler (rc −11 or `stack isn't empty`) in every range. The full disassembly (pre-existing) covers all 70 |
| T10 | Animtree count 0 | Theater | `map::at` persists (animtree is not the cause; one anim ref `o_zombie_theatre_curtain` at 0x27f0 in `curtain_anim_init`) |

Output validation (**PROVED**, `E/validate-recovered-mains.txt`): Temple
1,583/1,591, Theater 954/954, Cosmodrome 1,442/1,451, Asylum (decompiled part)
1,240/1,242 xref items occur in the body of the right function; the misses are
`foreach` temporaries and two `devgui_cmd` strings with escaped newlines.

Why sorting and relocation fix gsc-tool is a **DEDUCTION** from the results:
gsc-tool 1.6.2 appears to assume offset-ordered exports and a string pool free
of binary tables. Its source was not re-read in this task.

### 2.4 Artifacts produced (ignored, `A/`)

| File | SHA-256 |
|---|---|
| `source/zm_temple.gsc` (1,100 lines) | `a624d8c02ee29c1d3df469529477f70b3d18161f0070d34a8f9083e2373494da` |
| `source/zm_theater.gsc` (667 lines) | `17e0bce647e750c20dc1f4d4c3a7da482a9a288257ce0ff73c6d613f4970128f` |
| `source/zm_cosmodrome.gsc` (3 ranges merged) | `2d1f1165043e1c95e19ed64f036820ea80e62678e96fe65f68afafba3d8ee2d6` |
| `source/zm_asylum.partial.gsc` (48/70) | `0756e65da90ed353c774022e746cf208c6cbc6a96a7ba45b65d99ff4d899ca01` |
| `assembly/zm_asylum.gscasm` (70/70, pre-existing output) | `2afa0e28d779d93c236f1299cd4dd07db9670c7565c8ec5720e38befafd495d1` |
| `assembly/zm_temple.gscasm` | `6e0fdcb07e1a848a8f01c0e47facf9bcf4912face30a7f8f733392a2b2f418c2` |
| `assembly/zm_theater.gscasm` | `4408d3c1fafa3654b89edf8c23162db225341bf9a2de706b386963435fb14fc1` |
| `analysis-copies/zm_temple.sorted.gsc` | `d4466482e1e362a8f9ec9a340c142e432d1a9ae20919d02490fdfe303a34dcbb` |
| `analysis-copies/zm_theater.sorted-reloc.gsc` | `eb672dbc81d8a598f5be5cdb2f7f860c672e5437a0c78ad6a90b80a44ff0af55` |

Cosmodrome range assemblies and every xref table are listed in `A/sha256.txt`
and `E/results.json`. The decompiled text is decompiler output, not original
source; it carries no gameplay observation.

### 2.5 Reproduction (repository root)

```bash
P=artifacts/dlc5/extraction-probe/maps; E=research/evidence/dlc5-reextraction
T=/home/elo/.local/share/t6-savequit/tools/gsc/gsc-tool; W=/tmp/opencode/dlc5-reext
for m in asylum cosmodrome temple theater factory moon pentagon sumpf; do
  python3 -I $E/xref.py $P/zm_$m-verified/maps/mp/zm_$m.gsc artifacts/dlc5/reextraction/zm_$m.xref.json
done
for m in temple theater cosmodrome asylum; do mkdir -p $W/sorted/$m
  python3 -I $E/sortexports.py $P/zm_$m-verified/maps/mp/zm_$m.gsc $W/sorted/$m/zm_$m.gsc; done
(cd $W/sorted/temple && $T -m decomp -g t6 -s pc zm_temple.gsc)
mkdir -p $W/theater-reloc
python3 -I $E/relocate_includes.py $W/sorted/theater/zm_theater.gsc $W/theater-reloc/zm_theater.gsc
(cd $W/theater-reloc && $T -m decomp -g t6 -s pc zm_theater.gsc)
for r in "0 62" "62 63" "63 69"; do set -- ${=r}   # zsh; plain $r in bash
  python3 -I $E/subset.py $W/sorted/cosmodrome/zm_cosmodrome.gsc $T $W/sub/cosmo-$1 $1 $2; done
python3 -I $E/cover.py $W/sorted/asylum/zm_asylum.gsc $T $W/cover/asylum $W/final/zm_asylum.gsc
```

## 3. What the recovered mains establish for save/quit replay

Line numbers refer to the `A/source/` files above, ASM lines to
`A/assembly/zm_asylum.gscasm`. "NEW" = not established in
[dlc5-inventory.md](dlc5-inventory.md) before this task. Some helpers below
(`zm_temple_power.gsc`, `zm_theater_teleporter.gsc`,
`zm_cosmodrome_pack_a_punch.gsc`, `zm_cosmodrome_lander.gsc`) were already
decompiled by the extraction pass but not used by the inventory; their facts
are NEW to the inventory, not new extractions. Helper paths are under
`artifacts/dlc5/extraction-probe/maps/zm_<map>-verified/source/maps/mp/`.

### Verrückt (zm_asylum) — from ASM + xref

- **Power — PROVED, NEW.** `master_electric_switch` (ASM 3403+): waits
  `trigger` on `use_master_switch` (3480), calls common
  `turn_power_on_and_open_doors` (3498), notifies level `switch_flipped`
  (3501), `flag_set("electric_switch_used")` (3582), later notifies
  `sleight_on`, `revive_on`, `doubletap_on`, `juggernog_on` (3704–3725). A
  `zombie_cheat ≥ 3` devblock skips the wait. Zone `west2→west_downstairs` is
  gated by `power_on` (`asylum_zone_init`, xref +0x04). Capture = one bit
  (`power_on`); `electric_switch_used` is a map-side companion flag.
- **Perks — PROVED, NEW.** `main` sets `zombiemode_using_{revive, doubletap,
  juggernaut, sleightofhand, additionalprimaryweapon}_perk = 1` (ASM 37+);
  fixed machines, each powered by its own wire thread
  (`electric_current_*_machine`). `delete_mule_kick_clip` deletes the clip of the
  `specialty_additionalprimaryweapon` vending. **PROVED** by the xref: the 70
  exports never reference `zm_perk_machine`, and the only `zombie_vending`
  use is that clip deletion, so the main contains no perk-placement draw.
- **PaP — PROVED absence in main, DEDUCTION for the map.** No
  `zombiemode_using_pack_a_punch` (nor any `pack` string) is referenced by the
  main; absence from helpers/common defaults is not proved.
- **Box — PROVED, NEW.** `magic_box_limit_location_init` (threaded from
  `intro_screen`) seeds `level.open_chest_location` with `opened_chest`,
  `start_chest` and adds `magic_box_south` / `magic_box_bathroom` /
  `magic_box_hallway` when door flags `magic_box_south`, `south_access_1`,
  `north_door1`, `north_upstairs_blocker`, `south_upstairs_blocker` are set
  (`waitfor_flag_open_chest_location`). Box legality depends on doors: restore
  doors before the chest.
- **Special rounds / buildables — PROVED absence in main.** No dog or
  buildable reference in the main xref. Dependency-wide absence not proved.

### Ascension (zm_cosmodrome) — complete source

- **Power — PROVED, NEW.** `electric_switch` (539–549): `use_elec_switch`
  trigger → common power. `wait_for_power` (551–573): `flag_wait("power_on")`,
  `flag_set("lander_power")`, notifies `revive_on`, `juggernog_on`,
  `sleight_on`, `divetonuke_on`, `marathon_on`, `Pack_A_Punch_on`.
  **DEDUCTION:** replaying `power_on` re-runs this listener and sets
  `lander_power` without a separate field.
- **Perks — PROVED, NEW.** `zombiemode_using_{divetonuke, marathon, revive,
  juggernaut, sleightofhand, additionalprimaryweapon}_perk` and
  `pack_a_punch`/`reusing_pack_a_punch` (49–56); `level.max_perks = 5` (112).
  No doubletap flag and no `doubletap_on` notify in the main.
- **PaP — PROVED, NEW.** `zm_cosmodrome_pack_a_punch.gsc:28–45`: waits
  `lander_a_used`, `lander_b_used`, `lander_c_used` (set in
  `zm_cosmodrome_lander.gsc:366–383`), then `launch_complete` (set by
  `rocket_liftoff`, 192, or `rocket_monitor_for_damage`, 259), then
  `pack_a_punch_open_door` (73–86) sets `rocket_group` and opens the rocket-room
  doors. Coarse capture: the three lander flags + `launch_complete`. A dvar
  `rocket_test` shortcut sets the three flags (30–35).
- **Box — PROVED, NEW.** `random_pandora_box_start = 0` (98);
  `magic_box_override` (471–491) forces the first chest to move after
  `chest_min_move_usage = players.size` accesses (solo: after the first use).
  Capture the current `chest_index`, never re-run the override on resume
  (**DEDUCTION**).
- **Power cells — PROVED, NEW.** `powercell_dropoff` (528–537) increments
  `level.packbattery` and shows `pack_battery_0<n>`: a counted quest state.
- **Special rounds — PROVED.** Monkey rounds via `level.next_monkey_round`
  (devgui 842–881) and `flag("monkey_round")` (166). Scheduler body not in main.

### Shangri-La (zm_temple) — complete source

- **Power — PROVED, NEW** (inventory said "two-switch model needs source
  confirmation"). `zm_temple_power.gsc:9–100` (`6381565c…`): two triggers set
  `left_switch_pulled` / `right_switch_pulled`, models set `*_done`;
  `wait_for_power` waits both `*_done` then calls common power; `on_power_on`
  waits `power_on`, back-fills both `*_pulled` flags, connects paths and deletes
  `temple_power_door` blockers. **DEDUCTION:** one `power_on` bit is
  sufficient capture; setting it drives both switches through `on_power_on`.
- **Perks — PROVED, NEW.** Eight perk flags + PaP/reusing (99–108);
  `level.max_perks = 4` (124). **Random distribution:**
  `init_random_perk_machines` (626–677), called at main line 88 right after
  `_load::main` (87) and before `_zm::init` (127), rewrites
  `script_noteworthy`, `targetname` and `model` of every `zm_perk_machine`
  struct lacking a preset `script_noteworthy`, choosing among six perks (jugg,
  marathon, deadshot, sleight, doubletap, PhD) under each struct's
  `script_parameters` allow-list. Quick Revive is outside the draw
  (`setup_solo_revive_hack`, 824–836, and `solo_revive_expire_func`).
  **DEDUCTION:** capture = struct origin → perk mapping; replay must re-apply
  it before `_zm::init` spawns machines. Whether a loose `scripts/zm` script
  can run in that window is a **HYPOTHESIS** (see Unverified).
- **PaP / puzzle — scope.** `init_pack_a_punch` threaded at 154; excluded by
  user scope (no exact PaP/puzzle replay).
- **Box — PROVED.** `random_pandora_box_start = 1` (61); helper
  `zm_temple_magic_box.gsc` (`2e6bf1fa…`).

### Kino der Toten (zm_theater) — complete source

- **Power — PROVED, NEW.** `electric_switch` (422–431): `use_elec_switch` →
  common power. `wait_for_power` (433–460): `flag_wait("power_on")`, flips
  `elec_switch`, `teleporter_init()`, notifies `revive_on`, `juggernog_on`,
  `sleight_on`, `doubletap_on`, `Pack_A_Punch_on`, starts quad waves. Zones
  `theater_zone↔foyer2/stage` gated by `power_on` (482–483).
- **Perks — PROVED, NEW.** Five fixed perk flags + PaP/reusing (55–61); PaP
  models swapped `zombie_vending_packapunch(_on)` (113–114). No random
  placement in main.
- **Teleporter — PROVED, NEW: three states.** `zm_theater_teleporter.gsc`
  (`b1c6202b…`): `teleporter_init` (15–63) inits `teleporter_linked`,
  `core_linked`; `teleport_link_think` (110–131) sets `core_linked` on use of
  `trigger_teleport_pad_0`; `teleport_pad_think` (150–175) sets
  `teleporter_linked` on the pad and swaps link cables; `teleport_core_think`
  (65–108) teleports, shows `ZOMBIE_TELEPORT_COOLDOWN`, waits 90 s, then clears
  both flags. States: *unlinked* / *core linked* / *linked (ready)*; the
  90-second cooldown always ends in *unlinked*. This matches the user's
  "3 états, au pire prêt à TP ou pas". `teleport_pad_hide_use` waits
  `power_on` before the pad accepts use (133–148).
- **Box — PROVED.** `random_pandora_box_start = 1` (82);
  `zm_theater_magic_box.gsc:14` lists nine locations (`start_chest`,
  `foyer_chest`, `crematorium_chest`, `alleyway_chest`, `control_chest`,
  `stage_chest`, `dressing_chest`, `dining_chest`, `theater_chest`).
- **Special rounds — PROVED.** Dog rounds enabled (81, 112); quad special round
  flag `special_quad_round` (399, 560–570).

### Buildables (all four)

**PROVED absence in the four mains** (no buildable registration or
`buildable` string in the xref tables). Ascension power cells and Five-style
trap pieces are quest/repair states, not BO2 buildables. Dependency-wide
absence remains unproved.

## 4. Verdict for the four mains

- **Asylum:** new facts established (power chain, fixed perks, door-gated
  box). Decompilation of 22 exports remains blocked by gsc-tool crashes; the
  full ASM is readable and suffices for the replay-relevant functions.
- **Cosmodrome:** complete source; the failure was a gsc-tool framing issue
  around export #63 `gamemode_callback_setup`, avoided by range splitting.
- **Temple:** complete source; failure caused by the porter's unsorted export
  table.
- **Theater:** complete source; failure caused by the unsorted export table and
  the include table placed in the string pool.

The "four mains" route is **no longer parked**. What stays impossible here:
OAT asset-graph loading of the nine primary FFs (unchanged), and gsc-tool
decompilation of Asylum exports 35–51 and 56–60 (read them as ASM).

## Unverified

- The Android guest runs the base game's common `_zm_game_module`,
  `_zm_perks` and `_zm_magicbox`, with the stock PC bodies cited above.
- A loose `scripts/zm` script can rewrite Shangri-La perk structs between map
  `main` line 88 and `_zm::init`; otherwise the random layout must be restored
  on spawned machines.
- Replaying `power_on` alone is idempotent and complete on Kino, Ascension and
  Shangri-La (listeners exist, no double-charge or double FX side effects).
- Asylum PaP absence beyond the main; buildable absence beyond the mains.

Next three concrete experiments:

1. **Shangri-La perk timing (offline, then Android).** Read stock `_zm::init`
   / `_zm_perks` to locate where `zm_perk_machine` structs become entities,
   then check RECON's loose-script entry timing (`main` versus `init` of
   `scripts/zm`) against main line 88. Output: the earliest hook that can set
   the captured mapping, or proof that only post-spawn swapping is possible.
2. **Kino / Ascension capability replay checklist (offline).** From the
   sources above, write the ordered flag sequence for Kino (`power_on` →
   `core_linked` → `teleporter_linked`, cable visibility) and Ascension
   (`power_on`, the three lander flags, `launch_complete`, `rocket_group`,
   chest index), listing each listener's side effects (charges, VO, FX,
   cooldown) that must not fire twice.
3. **Android power probe on one map (planned device run).** On Kino, from a
   fresh game, set `power_on` through the common helper from a probe script at
   round 1 and log via dvars: `flag("power_on")`, machine on-models, PaP model,
   pad hint string. Confirms the common-script deduction and the idempotence
   assumption under the port before any adapter is written.
