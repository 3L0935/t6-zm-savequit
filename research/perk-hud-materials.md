# Perk HUD icons: where the `specialty_*` materials live, and why a converted map cannot draw them

Owner: scout, task t_3f15c488. Bounded recon, 2026-11-10. No mod code, no game
data and no tool was modified. This file is the deliverable of that task; it
does not restate [hud-provider.md](hud-provider.md) (panel icon/text policy) or
[evidence/hud-provider/perk-materials.txt](evidence/hud-provider/perk-materials.txt)
(per-map Unlinker listings), it cites them.

Labels: **PROVED** = read in the bytes/log lines cited here; **DEDUCTION** =
follows from proved facts but was not observed; **HYPOTHESIS** = to be tested.

Run under analysis: the 2026-11-10 save & quit test on `zm_ccube_u_waw`
(WaW to BO2 conversion), engine log
`/home/elo/.hermes/evidence/t6-savequit-2026-11-10/t6requiem_log.txt`
("the log" below), context in `evidence-cheese-resume.md` beside it.

## 1. Inventory of the missing materials

All names below are exactly what the engine tried to resolve and failed
(`Error: Could not load material "<name>"`). Three registration passes repeat
the same list during the run: 4.545-4.628 s (HUD init), 14.443-14.449 s and
28.284-28.357 s (map load, second copy prefixed `^1`). Line numbers are for the
first pass.

**Perk icons, 12 + 1 glow** (log 1740-1764):

```
specialty_additionalprimaryweapon_zombies   specialty_ads_zombies
specialty_divetonuke_zombies                specialty_doubletap_zombies
specialty_juggernaut_zombies                specialty_marathon_zombies
specialty_quickrevive_zombies               specialty_fastreload_zombies
specialty_tombstone_zombies                 specialty_chugabud_zombies
specialty_electric_cherry_zombie            (singular "zombie", not "_zombies")
specialty_vulture_zombies
zm_hud_stink_perk_glow
```

**Powerup icons, 7** (log 1766-1778): `specialty_instakill_zombies`,
`specialty_doublepoints_zombies`, `specialty_doublepoints_zombies_blue`,
`specialty_firesale_zombies`, `zom_icon_bonfire`, `zom_icon_minigun`,
`specialty_zomblood_zombies`. The Vulture meter also fails later:
`zm_hud_stink_ani_black`, `zm_hud_stink_ani_green` (log 60.47/60.49).

**Buildable and quest icons, 52** (log 1622-1730): `zm_hud_icon_battery`,
`_dolly`, `_cardoor`, `_arm`, `_panel`, `_lever`, `_papbody`, `_chairleg`,
`_fan`, `_rudder`, `_mannequin`, `_turrethead`, `_lawnmower`, `_ammobox`,
`_coil`, `_tvtube`, `_jetgun_wires`, `_jetgun_engine`, `_jetgun_gauges`,
`_jetgun_handles`, `_plow`, `_hatch`, `_ladder`, `_sq_powerbox`, `_sq_meteor`,
`_sq_scafold`, `_sq_tranceiver`, `_spool`, `_sq_keycard`;
`zom_hud_trample_steam_screen`, `_bellow`, `_compressor`, `_whistle`;
`zom_hud_icon_buildable_slip_ext`, `_cooker`, `_foot`, `_handle`;
`zom_hud_icon_epod_key`;
`zom_hud_icon_buildable_woof_speaker`, `_motor`, `_frame`, `_chains`;
`zom_hud_icon_buildable_chop_a`, `_b`, `_c`, `_d`;
`zom_hud_icon_buildable_sloth_booze`, `_candy`, `_key`;
`zom_hud_icon_buildable_weap_chalk`, `zom_hud_icon_buildable_gen_lamp`;
`zom_hud_icon_buildable_tower_vacuum`, `_crystal`, `_satellite`, `_antenna`.

**D-pad HUD, 4** (log 1732-1738): `hud_dpad_blood`, `hud_lui_dpad_circle`,
`hud_lui_arrow_global`, `hud_dpad_xenon`.

**Frontend** (log 4.628, 14.367/14.368, 28.357): `loadscreen_zm_transit_zclassic_`,
`menu_mp_lobby_customgame`, `loadscreen_zm_ccube_u_waw_zclassic_default`, plus
the content line `[content] mod zm_ccube_u_waw: 0 images for its missing
frontend materials`.

Out of scope but same root cause: a fourth pass at 59.8-60.4 s (menu/endgame)
fails on a mixed MP/ZM list (`compassping_*`, `killicon*`, `hud_dpad_arrow`,
`zombie_stopwatch*`, `minimap_icon_mystery_box`, `score_bar_bg`, ...), and the
2.07 s pass on engine-internal names (`streaming_temp_image_*`, `$lineargray`,
`lui_leftshadow`, ...). Nothing points at a perk-specific defect in any of it.

## 2. Display chain: who asks for these names

**PROVED.** The in-game perk icon is drawn by the LUI widget table in
`ui_mp/t6/zombie/hudperkszombie.lua`, a `rawfile` of **`patch_zm.ff`** (listing
`artifacts/pc-round-source-recovered/logs/patch_zm.list.txt:437`). Extracted
read-only with:

```sh
Unlinker --no-color --include-assets rawfile -o <scratch> \
  /home/elo/SSD2TB/Games/pluto_t6_full_game/zone/all/patch_zm.ff
```

It is Lua 5.1 bytecode, sha256
`e02a00cfd828979e80175abe0ccd0b53fd7350fe6bccdde4f096abf169094d9d`.
Its string table holds a `ClientFieldNames` list of `clientFieldName` /
`material` pairs and a `RegisterMaterial` call per material. Byte offsets of
the material literals in the file:

| Client field | Material literal (offset in hudperkszombie.lua) |
| --- | --- |
| `perk_additional_primary_weapon` | `specialty_additionalprimaryweapon_zombies` (1962) |
| `perk_dead_shot` | `specialty_ads_zombies` (2029) |
| `perk_dive_to_nuke` | `specialty_divetonuke_zombies` (2079) |
| `perk_double_tap` | `specialty_doubletap_zombies` (2139) |
| `perk_juggernaut` | `specialty_juggernaut_zombies` (2198) |
| `perk_marathon` | `specialty_marathon_zombies` (2256) |
| `perk_quick_revive` | `specialty_quickrevive_zombies` (2316) |
| `perk_sleight_of_hand` | `specialty_fastreload_zombies` (2377) |
| `perk_tombstone` | `specialty_tombstone_zombies` (2436) |
| `perk_chugabud` | `specialty_chugabud_zombies` (2493) |
| `perk_electric_cherry` | `specialty_electric_cherry_zombie` (2556) |
| `perk_vulture` | `specialty_vulture_zombies` (2617) |

plus `glowMaterial` = `zm_hud_stink_perk_glow`, widget type `UIImage`
(`perkIcon`), container `PerksArea`, states `STATE_OWNED` / `STATE_PAUSED`.
**The material name the HUD demands for Quick Revive is exactly
`specialty_quickrevive_zombies`.**

The same fingerprint attributes the other failing groups (same order as the
log, same `RegisterMaterial` string tables):

| File (sha256) | Group |
| --- | --- |
| `hudbuildableszombie.lua` (`bec6addd…53674`) | the 52 buildable/quest icons (offsets 9907-10638 in log order) |
| `hudpowerupszombie.lua` (`68ab4842…6fa0ad1`) | the 7 powerup icons (offsets 1745-2082 in log order) |
| `huddpadareazombie.lua` (`d937fd13…85c718e`) | `hud_dpad_blood` (1135), `hud_lui_dpad_circle` (1185), `hud_lui_arrow_global` (1229), `hud_dpad_ps` (1338), `hud_dpad_xenon` (1356) |

`hud_dpad_ps` is in the table but has no error line (not requested on this
build, or resolved). `basezombie.lua`
(`ec64e82f…356c8b234`) is the HUD shell the log registers at 4.519-4.532 s
right before the batch; it contains no material name itself. These four files
sit beside `basezombie.lua` under `ui_mp/t6/zombie/` in `patch_zm.ff`.

Full server-to-widget chain for one perk (PROVED at every cited step):

1. `_zm_perks.gsc::give_perk( perk, bought )` (`:1982-2062`, PC decompilation
   cited in [gsc-sources.md](gsc-sources.md)) calls `set_perk_clientfield(
   perk, 1 )` at `:2045`.
2. `set_perk_clientfield` (`:2216-2249`) maps `specialty_quickrevive` to
   `self setclientfieldtoplayer( "perk_quick_revive", state )` (`:2238-2239`).
3. The client field is registered in
   `clientscripts/mp/zombies/_zm_perks.csc:35-36` with callback
   `level.zombies_global_perk_client_callback`, and wired to code callbacks at
   `:83-84` (`setupclientfieldcodecallbacks`).
4. `hudperkszombie.lua` receives `perk_quick_revive` and draws `UIImage`
   `perkIcon` with the paired material (table above).

Our restore grants the perk through this same stock path
(`_savequit_restore.gsc:436-442`, see
[nuketown-quickrevive-resume.md](nuketown-quickrevive-resume.md) §"What the
restored perk implies"), so the icon request after a resume is identical to a
purchase. Secondary requesters of the same names: the per-machine
`precacheShader( "specialty_*_zombies" )` in `_zm_perks.gsc:142-256` (gated by
`level.zombiemode_using_*_perk`), and the panel table of
[hud-provider.md](hud-provider.md) (`setshader` on a per-map proven set).

### The "text instead of icon" observation: not attributed yet

**PROVED negative:** it is not our mod. The only `settext` in `mod/` is the
panel text helper `_savequit_hud.gsc:461-465`, and the panel closes at the
map-start choice. `hudperkszombie.lua`'s string table contains no label text.

Candidates (**HYPOTHESIS**): (a) the engine draws a missing-material fallback
that includes the name; (b) the spawn loadout row of
`_hud_util.gsc::showperk()` (`:916-953`), which draws `level.perknames[perk]`
as text beside the icon through `showloadoutattribute()` (`:864-879`, `:946`)
and is driven by `_gv_actions.gsc::displayperk` (`:683-707`) when
`scr_showperksonspawn` is 1; with the icon material gone only the text would be
readable. The exact string on screen decides between them, so the manual check
below asks for a screenshot with the text verbatim.

## 3. Where these materials normally live

**PROVED: in each map's own fastfile, as `image, <name>` + `material, <name>`
pairs.** The Unlinker listing of `zm_transit.ff` shows both rows for every perk
icon (`artifacts/deployed-replay-transit/logs/zm_transit.list.txt:564-693`,
e.g. `image, specialty_quickrevive_zombies` + `material, specialty_quickrevive_zombies`
at `:645-646`). The per-map material sets of the six official maps, with FF
sha256, are in
[evidence/hud-provider/perk-materials.txt](evidence/hud-provider/perk-materials.txt)
(Unlinker v0.34.0, `--list | grep '^material, specialty'`). Each map ships only
its own perk set (TranZit has no `specialty_ads_zombies`; Nuketown has
`specialty_quickrevive_zombies`, `specialty_juggernaut_zombies`,
`specialty_doubletap_zombies`, `specialty_fastreload_zombies` and the `_pro`
variants plus `specialty_firesale_zombies`).

`patch_zm.ff` carries only `zm_hud_icon_sq_keycard_2` and
`zm_hud_icon_sq_keycard_buried`
(`artifacts/pc-round-source-recovered/logs/patch_zm.list.txt:144,146`).
`common_zm.ff`, `code_post_gfx_zm.ff` and `code_pre_gfx_zm.ff` carry none
(Unlinker listings, 2026-11-10).

**PROVED: not in the DLC5 packages.** The complete listings of the two shared
FFs (read to the end, exit 0) contain zero `specialty_`, `zm_hud_icon` or
`hud_dpad` materials (`artifacts/dlc5/shared-scripts/logs/mod_load.list.txt`,
`mod_patch.list.txt`; `mod_patch.ff` has 214 materials, all weapon/fx/menu
ones). The nine DLC5 map listings also show zero
(`artifacts/dlc5/logs/zm_*.list.txt`), but those listings are partial (OAT
rejects the nine mains, [dlc5-reextraction.md](dlc5-reextraction.md) §2), so
absence there is a weak negative.

**PROVED: not in the converted map bundle on this run.** The engine's material
lookup ran over exactly the loaded set (the `zm_ccube_u_waw` bundle plus the
common zones) and failed on every name in §1, at three separate passes. That is
the proof of absence. (A raw `grep` over a `.ff` proves nothing either way:
asset names live in compressed string tables.) The bundle itself
(`mods/zm_ccube_u_waw/`, device listing 2026-11-10) is `mod.ff` (244 MB),
`mod_load.ff`, `zm_ccube_u_waw.ff` (42 MB), `zm_ccube_u_waw.ipak` (173 MB),
`zm_ccube_u_waw_mod.ipak` (44 MB) and `.sabs/.sabl` audio.

**Loose-image mechanism (DEDUCTION).** The phone game root has an `images/`
directory with 21 loose `.iwi` files, all from DLC5
(`loadscreen_dlc5_asylum.iwi`, `menu_dlc5_moon_select.iwi`, ...). The engine
line `[content] mod zm_ccube_u_waw: 0 images for its missing frontend
materials` (log 1997) shows the port counting such images per mod to fill
missing materials. A mod can therefore supply a missing material as a loose
`images/<name>.iwi` at least for frontend materials; whether the same rule
covers HUD materials is untested (see experiments).

## 4. Does a stock map lose the icon too?

**Expected answer: no, the icon should appear on Nuketown.**

- **PROVED:** `zm_nuked.ff` contains `specialty_quickrevive_zombies` as
  image + material (Unlinker listing,
  [evidence/hud-provider/perk-materials.txt](evidence/hud-provider/perk-materials.txt)
  §`zm_nuked.ff`).
- **PROVED:** the device copy is byte-identical to the listed PC file:
  `adb shell sha256sum /sdcard/Emu/pluto_t6_full_game/zone/all/zm_nuked.ff` =
  `c23854d5e39d2905f5df5d87ac4a9a16dabb379fb0ef337dabd2d5f556545cbf`, equal to
  the PC digest in that evidence file (measured 2026-11-10). The stock map's
  zone therefore holds the icon on the phone.
- **DEDUCTION:** the missing icons on `zm_ccube_u_waw` are a content gap of the
  converted bundle, not a port-wide inability to load these materials.
- **HYPOTHESIS (the residual risk):** the Wii U derived guest and its LUI patch
  layer could still fail to render a resolved material. No retained log covers
  material errors of a stock-map run, so this stays open until the check below.

### Manual check for elo (exact)

1. Launch **Nuketown Zombies, solo**, with no map conversion active (the
   `zm_ccube_u_waw` mod must not be the loaded map). Play until a perk machine
   is buyable. Quick Revive is the solo machine at one of four spots (table in
   [nuketown-quickrevive-resume.md](nuketown-quickrevive-resume.md) §1); if it
   is not in yet, **any** perk answers the same question (Juggernog is enough).
2. Buy the perk. Look at the perk HUD area (the `PerksArea` icon strip).
   - Expected: the perk icon appears.
   - Artifact: **screenshot** (`frame-perk-stock.png`).
3. If instead some text shows where the icon should be, screenshot it too and
   report the text **verbatim** (`frame-perk-text.png`); the exact string
   decides between the two fallback candidates of §2.
4. Pull the engine log of that run and grep it:

   ```sh
   adb -s 192.168.1.134:40805 pull /sdcard/Emu/pluto_t6_full_game/t6requiem_log.txt nuketown-perk-run.log
   grep -c 'Could not load material "specialty' nuketown-perk-run.log
   ```

   - Expected: `0` (no `specialty_*` load failure on a stock map).
   - If it is non-zero and lists `specialty_quickrevive_zombies`, the gap is
     port-wide: even stock maps cannot resolve icon materials, and the fix must
     ship images (§5, option B) on every map.

## 5. Verdict and cheapest fixes

**Verdict (one sentence):** not a bug of our mod and not a port hole: a WaW
conversion ships no BO2 perk HUD assets (they are per-map fastfile content), so
the LUI HUD cannot draw the icon and the restore itself is functionally correct.

Fixes, cheapest first:

- **A. Document the limit (this file).** Zero cost; converted maps show the
  text fallback instead of perk icons until their bundle grows the assets.
- **B. Experiment: drop the icons as loose images.** Copy or generate
  `images/specialty_quickrevive_zombies.iwi` (and the few perks a map needs) in
  the mod or game `images/` directory, following the DLC5 loadscreen precedent
  of §3. One icon first: if it draws, both the LUI HUD and our panel resolve.
  Cost: one test run plus an IWI encode. Unknown whether the loose-image rule
  covers HUD materials (experiment 2 below).
- **C. Ship the icons in the map bundle.** Add the `image, X` + `material, X`
  pairs to `zm_ccube_u_waw.ff`/ipak at conversion time. Right long-term answer
  for a converter, out of scope for us.
- **D. Draw our own element with our own material** is only reachable through B
  or C: a `setshader` needs the same loadable material. Our panel already
  degrades to text (hud-provider.md §"Text fallback block"), which is what the
  map-start choice shows on unknown maps.

## Unverified

- What exactly renders the observed text (§2 candidates). No screenshot was
  captured on the 2026-11-10 run.
- Whether `images/<name>.iwi` resolves a HUD material or only frontend
  materials (the engine line names "frontend materials" only).
- Whether the port renders resolved icon materials correctly (stock-map check,
  §4).
- `hudperkszombie.lua` behaviour details (icon size, `STATE_PAUSED` alpha,
  `IsDLCMap` layout branches): only its string table was read, the bytecode was
  not decompiled.

Next three experiments:

1. The stock-map manual check of §4 (elo), with the two screenshots and the
   grepped log. Decides port-wide versus converted-map-only in one run.
2. Loose-image probe: put one `specialty_quickrevive_zombies.iwi` in
   `images/` on a converted map load and look at (a) the engine log line about
   "missing frontend materials", (b) the perk icon after a Quick Revive
   purchase or resume. Decides fix B.
3. If (2) works, list the minimal icon set a converted map needs (the 12 perk
   materials of §1 are an upper bound; a map with 4 machines needs 4) and turn
   it into a converter checklist entry in `notes/BACKLOG.md`.
