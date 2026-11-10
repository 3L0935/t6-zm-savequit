# T6Requiem Beta 2.3 loader, second pass: levers for a near-complete Save & Quit

Owner: card `t_71c0b5c7` (researcher). Date: 2026-11-10. This file owns the name
`research/t6requiem-2.3-opportunities.md`.

Builds on, without repeating:

- `research/t6requiem-2.3-loader.md` (card `t_4a3775fa`, branch `wt/t_4a3775fa`,
  commit `d6078f7`), cited below as **LOADER §n**;
- `research/t6requiem-2.3-apk-inventory.md` (card `t_6e9ce4f1`, branch
  `wt/t_6e9ce4f1`), cited as **INV §n**.

Scope: what the 2.3 loader lets us add to the save/restore coverage, the 64
custom-script cap as a product defect, the work items we had struck out, and a
v1 / after-v1 split under elo's v1 filter. No code in `mod/` changed, nothing
deployed, nothing written to the phone or to the game root (only `adb shell ls`,
`dumpsys` and `adb pull`).

Platform tags used below: **[guest]** = T6Requiem 2.3 guest ELF, AArch64 ILP32
(`assets/guest/t6zm_guest.elf`, sha256 `ea0004e4…`, VA = file offset for
`.text`/`.rodata`, LOADER §0); **[host]** = `libt6host.so` AArch64 (sha256
`9dc5e0cc…096c`); **[log]** = 2.3 runtime log on the phone; **[device]** = file
listing or pulled file from the phone; **[PC src]** = T6 PC-format scripts.

## TL;DR

1. **The 64-script cap is a v1 defect and it is worse than "15 DLC5 files".**
   On TranZit it drops 15 DLC5 files [log]. On the nine DLC5 maps it also drops
   every pass-2 and usermaps script, including **both** copies of
   `zzz_protoround` and `zzz_zm_roundfix`, the Verrückt riser fix and the
   Shangri-La screamer-freeze fix (deduction from loader order + device
   listing, §2.2). Our release alone is 55 autoexec files.
2. **Load and init order are fully determinable**: pass (`scripts/`,
   `scripts/zm/`, `scripts/zm/<map>/`) × root (game root, `raw\`,
   `mods\<fs_game>\`, `usermaps\<map>\`) × file name sorted case-insensitively
   by the host; `init()` then runs in that same order [guest + host], §2.3.
3. **Freeing the cap is not neutral**: it brings back `zzz_protoround`, whose
   `init()` runs after ours and overwrites `level.initial_round_wait_func`
   without chaining. Today our gate works on DLC5 maps *because* the cap drops
   that file. The cap fix and a gate re-chain must ship together (§2.4).
4. **No 2.3 lever adds survival coverage by itself.** The useful ones are
   enablers: footprint reduction (prerequisite for DLC5 maps), per-map script
   folders and `replacefunc` priority (cheaper map extensions for Nuketown
   machines and DLC5 PaP/perk chains), on-device source compile and the loader
   log (cheaper device acceptance). LUI, `images/` and CSC do not help survival.

## 0. Starting point: what is already replayed

Not counted as gains below. Sources: `research/generic-core-design.md` §2 and
"Stage 5" (lines 387-414), the Timon audit cards 12 and 16
(`/home/elo/.hermes/evidence/t6-audit-2026-11-10/timon-blocked-2026-11-10.md`),
and the 2026-11-10 device run on `zm_ccube_u_waw`
(`/home/elo/.hermes/evidence/t6-savequit-2026-11-10/config_zm.cfg:173,180`).

- Core, any map: round, scoreboard, weapons (three slots), perks with Quick
  Revive history, equipment, held offhands (lethal, tactical, claymore),
  ordinary doors/debris, generic power flag
  (`sq_diag_restored "round ; scoreboard ; weapons ; perks ; equipment ; offhand ; "`).
- TranZit extension: power switch, turbine bench, carried pieces, deployed
  turbine.
- Nuketown extension: player only; `nuketown-machines` named.
- Named omissions today: `position-world-unproven` and `retained:position` on
  core-only maps, `character`, `map-private-state-unobserved`,
  `power-visual-not-replayed`, `nuketown-machines`, planted claymores and
  map-owned tacticals (`notes/BACKLOG.md:205-211`), benches other than the
  turbine (`buildable-table:callback-unsupported`), partial craftables, and
  every DLC5 mechanism (no registry row, Timon audit card 10).

## 1. Levers that raise coverage

| # | Lever (what 2.3 provides) | Evidence | Coverage gain | Cost | Regression risk | Who |
|---|---|---|---|---|---|---|
| L1 | **Smaller autoexec footprint**: helpers outside the scanned folders, reached by qualified reference | cap `cmp w0,#0x3f` `0x90e518`, zone side `0x90ef4c` [guest]; `includeBase=0` roots of `Scr_CustomScripts_FindFileAsset` `0x911a9c`, FS search path `0x911d84` (LOADER §1.4); search path contains `C:\t6zm/main` [log 1255:378] | None for our state. Gives back the DLC5 survival fixes on the 9 DLC5 maps (§2.2) and makes every DLC5 extension meaningful | Medium: install layout, installer, build guard | Medium: gate conflict §2.4; include resolution from `main\` or `raw\` unmeasured | Build + installer + GSC |
| L2 | **Deterministic order** of collection and of `init()` | host sort §2.3; `scrcustom_run` `0x90f928` ascending loop [guest] | Indirect: keeps the resume gate alive on 9 DLC5 maps once L1 lands | Small | Low if tested on one DLC5 map | GSC |
| L3 | **Per-map folder** `scripts/zm/<mapname>/` (pass 2) | `0x90f3f8` (LOADER §1.1); unresolved reference fails one file only, `NOT loaded` `0x90f6a0` [guest]; `zzz_sq_replacefunc.gsc: NOT loaded: unresolved maps/mp/zm_nuked_perks::turn_perks_on` on non-Nuketown maps [log 1255:6120] | Lets a map file reference that map's private scripts without breaking other maps, and spends no slot on other maps. Unlocks the Nuketown machine probe and DLC5 per-map extensions (L4) | Small for probes; medium for extensions (needs self-registration, §3 item 1) | Low: other maps never see the file | Installer + GSC |
| L4 | **`replacefunc` priority**, plus `getdetour` / `disabledetouronce` builtins | `scrpluto_replaceFunc` `0x910284`, priority `0x9102d8`-`0x9102f8`, refusal rules `0x910500`-`0x910518` (LOADER §4.1); symbols `scrpluto_getDetouri`, `scrpluto_disableDetourOncei` in `nm-zm.txt` [guest] | Interception of map-private placement code: Nuketown perk/PaP arrival (`nuketown-machines` today), Shangri-La / Shi No Numa random perk slots, Der Riese / Kino link chains. That is perk and PaP availability after a resume | High, per map | Medium: DLC5 detours the same VM at priority -1; a higher priority silently disables theirs | GSC |
| L5 | **On-device compile of source GSC** (gsc-tool 1.6.2, same release as PC) | `CScript_CompileHook` `0x103779c`, `NX_GscCompile` `0x1036eec`; `t6gsc 1 (gsc-tool 6dc1aa37…, t6 pc)` (LOADER §1.2); DLC5 ships source and the log shows `gsc_compile … (cached)` [log 1255:5963] | None directly. Cuts the cost of every device probe that gates v1 acceptance (no PC build per probe iteration) | Low | Low: release keeps compiled objects; source only for probes | Tooling |
| L6 | **Loader log as an install oracle** | `N autoexec script(s) found`, `X of N script(s) loaded`, `more than 64 scripts; ignoring`, `ignoring zone script`, `NOT loaded`, `skipped, already loaded`, `replaced by` (LOADER §1, §4.2; `0x1216a20`, `0x1216b60`) | None directly. Detects the cap regression, silent drops, and third-party replacement of stock scripts we call into (DLC5 replaces 5 today, [log 1255:5913-5959]) | Small | None (read-only) | Tooling |
| L7 | Loose replacement of stock `maps/mp/...` scripts | LOADER §1.4 | Nothing `replacefunc` cannot do surgically | Medium | High: our `raw\` copy would shadow DLC5's `mods\` copy (first root wins) | Do not use |
| L8 | LUI: `luinotifyevent`, `Engine.SendMenuResponse`, source Lua in `raw\` | LOADER §3 | **None for survival.** UX only (panel, pause Quit, perk icon fallback) | High | High (Lua errors crash, LOADER §3.3) | After v1 |
| L9 | `images/` overrides | LOADER §2 | **None.** Cannot create `specialty_*` materials | — | — | Not worth it |
| L10 | Custom `.csc` (client VM, its own 64 cap) | `scrcustom_ext` `0x90c600` (LOADER §1.1); `[mods/csc] 4 of 4 script(s) loaded` [log 1255:6495] | Cosmetic only (power lights / `power-visual-not-replayed`) | Medium | Low | After v1 |

Detail where the table is not enough:

- **L1, where the helpers can go.** The scanned folders are the three passes of
  the four roots. `ghidra_find_script_asset` (`0x905d68`) resolves a missing
  script through custom scripts, then loose files under `raw\`,
  `mods\<fs_game>\`, `usermaps\<map>\` (not the bare game root), then the zone,
  then the FS search path (LOADER §1.4). Two candidate layouts follow:
  - (a) helpers in `<root>/main/scripts/zm/_savequit_*.gsc`: not a custom-script
    root, but `C:\t6zm/main` is on the search path [log 1255:378]. Canonical
    names stay `scripts/zm/_savequit_*`, so **no source change**. Unmeasured.
  - (b) helpers in `<root>/raw/scripts/zm/sq/`: `raw\` is a loose-file root and
    the scan is non-recursive, but every qualified call in `mod/` changes from
    `scripts\zm\_savequit_x::` to `scripts\zm\sq\_savequit_x::`. Larger diff.
  Experiment 1 (§5) decides between them.
- **L3 vs `getfunction`.** Linking a map-private function is already possible
  from a shared file through `getfunction` (Android lookup measured,
  `research/android-getfunction-probe.md`). L3 adds slot economy and isolation;
  it is not the only route. For v1, extensions can stay shared files that use
  `getfunction`.
- **L4 and DLC5.** DLC5 scripts install their detours with priority `-1`
  (`zzz_dlc5_aifixes.gsc:30`, `zzz_dlc5_bo1vox.gsc:23`, `zzz_temple_specials.gsc:28-69`
  [device]). A second detour of the same target is accepted only with a strictly
  higher priority (LOADER §4.1). So we can win any detour race, and by doing so
  we would switch off a DLC5 fix. Rule for any future extension: never detour a
  function DLC5 already detours.

## 2. The 64 custom-script cap (priority defect)

### 2.1 What was dropped on TranZit, measured

Run: 2.3, DLC5 active (`fs_game=mods/DLC5`), `zm_transit`,
`t6requiem_log-1255.txt` (sha256 `3d0b2b21…eb36`), lines 5966-5996 and 6128.
Root `scripts/zm/` held 61 files: our 54 `_savequit_*.gsc` + `main.gsc` + 5
probes `zzz_sq_*` = 60, plus `reviveIconFIX.gsc` (DLC5 overlay, sha256
`8cd42f8d…`, `research/dlc5-reextraction.md:53-58`). DLC5's `scripts/zm/` holds
18 `.gsc`; the first 3 in sort order took slots 62-64 (`aifixes`, `bo1vox`,
`deathfall`), the next 15 were refused. Roles read from the pulled files
(`dlc5-scripts/`, sha256 in `dlc5-scripts.sha256`):

| Dropped file | Runs on | Role (from its header / decompile) | Concrete loss in game |
|---|---|---|---|
| `zzz_dlc5_extras` | every map | Nuke kills hellhounds; one Ray Gun family at a time in the box; Mk2 shot sound relay; Bonfire Sale announcer | Nuke leaves dogs alive on dog maps; box can offer Ray Gun and Mk2 together |
| `zzz_dlc5_permaperks` | 9 DLC5 maps | Registers perma perks (sets every `pers_upgrade_*` flag), Ballista counts as sniper, `insta_kill_ug` icon, PhD effect clientfield | No perma perks on DLC5 maps |
| `zzz_dlc5_wunderwaffe` | maps with `tesla_gun_zm` in the box | BO1 box odds for the Wunderwaffe | Wunderwaffe at flat odds (~1/40) |
| `zzz_protoround` | 9 DLC5 maps | `init()` sets `level.initial_round_wait_func` to wait up to 30 s for `initial_blackscreen_passed` (decompile `decomp/decompiled/t6/zzz_protoround.gsc`) | Round 1 can start under the intro black screen (deduction) |
| `zzz_zm_roundfix` | 8 DLC5 maps + `zm_coast` | Replaces `level._round_start_func` by a no-op once defined (decompile) | Port's round-start callback runs again; effect not established |
| `zzz_temple_specials` | `zm_temple` | Baby gun targets; one special zombie per round; **screamer spawn freeze** fix | Possible game freeze on a screamer spawn; napalm + screamer in one round |
| `zzz_zm_moona51power` | `zm_moon` | Area 51 Jugg/Speed Cola kept powered | Machine randomly unpowered and unbuyable |
| `zzz_nmlendless`, `zzz_nmlperks`, `zzz_nmlwallbuys`, `zzz_zm_moonnml` | `zm_moon`, No Man's Land start | NML endless mode, perk machines, wall buys, teleporter lock | NML start without its perks, wall buys or mode |
| `zzz_zm_moonmusic`, `zzz_zm_moonalarm`, `zzz_zm_moongate`, `zzz_zm_moonearth` | `zm_moon` | Round music, alarms, gate sounds, Earth skybox model | Audio/visual only |

On TranZit itself only `zzz_dlc5_extras` changes play (the others are gated to
other maps). The damage is on the DLC5 maps.

### 2.2 What is dropped on a DLC5 map (deduction, not yet logged on 2.3)

Per-map demand with DLC5 active, counted on the device
(`device-demand-dlc5.txt`, same roots × passes as the loader): 79 files on
TranZit/Nuketown/Die Rise, 81-83 on the nine DLC5 maps. Pass 1 is already full
after root + 3 DLC5 files, so on a DLC5 map **everything after pass 1 / root 3
is dropped**, in addition to the 15 above:

- `usermaps/zm_asylum/scripts/zm/verr_fix.gsc`: Verrückt bad-riser fix and
  monkey-bomb model precache (survival-relevant spawn fix);
- `usermaps/zm_moon/scripts/zm/zzz_zm_moonroundhud.gsc`: Logo2K's Moon round HUD
  (and the round_start music it sends, per `zzz_zm_moonmusic` header);
- `scripts/zm/zm_<map>/zzz_protoround.gsc` and `zzz_zm_roundfix.gsc` in the game
  root (the device's per-map overlay copies): pass 2, also dropped, so **no
  copy** of these two files runs on any DLC5 map;
- `mods/DLC5/scripts/zm/zm_moon/moon_anyplayer_ee.gsc`,
  `zm_cosmodrome/cosmodrome_anyplayer_ee.gsc`: Easter eggs.

Without our files the same maps need 21-23 slots. Budget left for us under DLC5
on Moon: 64 − 23 = 41 at most, before any zone script. Our release today is 55
(`ls mod/*.gsc | wc -l`), so removing the five probes is **not** enough.

### 2.3 Is the order determinable? Yes

1. **Collection** [guest]: pass outer loop (`scripts/`, `scripts/zm/`,
   `scripts/zm/<map>/`), root inner loop (game root, `raw\`, `mods\<fs_game>\`,
   `usermaps\<map>\`), then zone ScriptParseTrees of that pass
   (LOADER §1.1). First come, first served against the cap.
2. **Order inside a directory** [host]: `FindFirstFileExA` (`0x1187690`) calls
   `nxh_dir_open` → `nxhost_dir_open` (`libt6host.so` `0x1d7f9c`), which reads
   the whole directory with `readdir`, then sorts the entry vector
   (`std::sort`-shaped call at `0x1d8394` → `0x1d85b8`). The comparator lowercases
   both names (`0x1d93e8`, `'A'..'Z'` test at `0x1d94bc`/`0x1d94cc`), compares
   them, and breaks ties with `strcmp` (`0x1ded50`). So: **case-insensitive
   alphabetical**, stable across devices. Consistent with the log: `_savequit_*`
   < `main` < `reviveIconFIX` < `zzz_sq_*`, then DLC5 `zzz_dlc5_aifixes` …
   [log 1255:5998-6126].
3. **Execution** [guest]: `scrcustom_run(vm, which)` (`0x90f928`) walks the set
   from index 0 upward (stride 688, count at `+0xac00`), takes the `main` handle
   (`+0x2a8`) or the `init` handle (`+0x2ac`) and calls `Scr_ExecThread`
   (`0x90f9e4`) for each loaded entry. So `init()` of a later file runs after
   ours.

### 2.4 Side effect of fixing the cap: `zzz_protoround` overwrites our gate

`mod/_savequit_main.gsc:64-65` chains `level.initial_round_wait_func`
synchronously in `init()` (via `main.gsc:16`). `zzz_protoround::init()` assigns
it without chaining (decompile above). Collection order puts DLC5's pass-1 file
and the root's pass-2 copy after our root pass-1 entry, and `scrcustom_run`
executes in that order, so protoround's assignment wins. `MODLOG.md:94-97`
already describes the consequence: the gate never runs, the bypass guard
refuses the map-start choice, **no resume on the nine DLC5 maps**. Today the cap
drops protoround, which hides the bug. The code card that fixes the cap must:
re-assert the chain after third-party `init()`s (or wrap protoround's waiter),
and prove it on one DLC5 map (experiment 2).

### 2.5 How to measure the cap

- Runtime, per launch:
  `adb -s 192.168.1.134:40805 pull /sdcard/Emu/pluto_t6_full_game/t6requiem_log.txt`
  then `grep -c "more than 64 scripts" t6requiem_log.txt` (must be 0),
  `grep "autoexec script(s) found\|script(s) loaded" t6requiem_log.txt`
  (`N` ≤ 64 and `X of N` with X = N minus known map-gated probes),
  `grep "NOT loaded" t6requiem_log.txt`. The client VM has its own lines
  prefixed `[mods/csc]`.
- Static, before launching: count `.gsc` per root × pass for the target map
  (the loop that produced `device-demand-dlc5.txt`, read-only `adb shell`).
  Zone scripts under `scripts/` in a map's or mod's FF also count (cap check
  `0x90ef4c`, message `0x1216b60`); they are not visible in a directory listing.
- The 64 is per VM and shared by all roots and passes (LOADER §4.2).

## 3. Struck-out work items, revisited

| Item (where it was struck) | Why it was set aside | What 2.3 changes | Effort now | v1? |
|---|---|---|---|---|
| 1. File-presence extension registration (`generic-core-design.md` §3, deferred by §3.1) | No loader guarantee for presence-loading and init order | Statically documented now: per-map pass 2, export detection (`main yes, init yes`), deterministic collection and `init()` order (§2.3). Only a runtime ordering check remains | Small-medium | After v1. v1 keeps the static registry; L3 is optional |
| 2. Pause-menu Save & Quit (`BACKLOG.md:129-136`, native hook v2) | Pause Quit not scriptable; native hook fragile across builds | A LUI override can add a button and call `Engine.SendMenuResponse` (LOADER §3.4), no native patch. The server VM still freezes during pause (`gsc-input-and-pause.md` §3-4), so the response lands after unpause | High | After v1 (menu work, no survival gain) |
| 3. Directional input for the panel (`BACKLOG.md:137-140`) | No GSC builtin reads a direction | LUI reads the pad natively | High (it is a LUI panel) | After v1 |
| 4. Nuketown machines and PaP (`nuketown-queue-design.md`, `replacefunc-android.md`: "conditionally open, not proven") | The interception probe never measured anything: it failed to link outside Nuketown and its keys were undeclared (`RECON.md:1621-1631`) | L3 isolates the probe to `scripts/zm/zm_nuked/`; L4 refusal/priority rules are now read statically; L5 lets the probe iterate on the phone | Probe small, replay high | **v1** (perks and PaP after a resume) |
| 5. DLC5 extensions (Timon open point, `BACKLOG.md:91-117`) | Mechanics not inventoried; no registry row | Inventory done (Timon card 8). DLC5's own scripts are shipped as source and compile on device, so readable without a decompiler. L3/L4 make map-private hooks cheap. Blocked by the cap and §2.4 first | High per map | **v1** after the cap card; one map at a time |
| 6. Die Rise in-game run (Timon open point) | No device trace after 2026-11-05 | Nothing in the loader. L6 makes the run's load check automatic | Device session | **v1** (acceptance) |
| 7. Die Rise lot 2: springpad, Sliquifier (Timon open point) | Out of scope; only `sliquifier.bought` captured (`_savequit_highrise_format.gsc:10`) | Nothing | Medium | v1 tail (buildables), low priority |
| 8. P8 store capacity ×2 (Timon open point, `perf-audit.md:335`) | Format change needing owner approval | Nothing: 2.3 exposes no GSC file I/O (no `fs_*` script builtin among the `scrpluto_*` symbols or strings of the guest ELF); dvar storage stays | High | **v1 if E1 confirms** a late TranZit save is refused (`perf-audit.md` E1) |
| 9. Perf P3-P7 (`perf-audit.md:330-334`) | Not urgent after P1/P2 | Nothing | Small each | After v1 (no coverage) |
| 10. Planted claymores, map-owned offhands (`BACKLOG.md:205-211`) | Each needs its own give path | Nothing | Medium | v1 tail (equipment) |
| 11. Partial craftables (`BACKLOG.md:119-125`) | Per-buildable part state not captured | Nothing | Medium-high | v1 (buildables) |
| 12. Moon time-scaled zombies, restart-stable clock (`BACKLOG.md:91-103`) | No wall clock | Nothing | High | After v1 (tied to NML mode) |
| 13. Buried giant/witch/time bomb (`BACKLOG.md:8-24`) | Deferred by elo | Nothing | High | After v1 |
| 14. Real unlink of save files (`BACKLOG.md:146-149`) | No delete primitive | Nothing (no script file I/O, see item 8) | — | After v1 |
| 15. Perk icons on converted maps (`perk-hud-materials.md`) | Content gap of the converted map | `images/` cannot fix it (LOADER §2.2); a LUI fallback could | Medium | After v1 (cosmetic) |
| 16. Frontend "Continue saved game" (LOADER §5 row 6) | Main menu port-patched; DLC5 overrides `mainlobby.lua` | Nothing new | High | After v1 |

Notes on the sources the card asked to read:

- `RECON.md` Unverified items that 2.3 settles or narrows: "whether the port
  calls `main()` for a loose script" (`RECON.md:1308`): the loader detects both
  exports and `scrcustom_run` executes them (§2.3); the call itself is static
  evidence, the log only shows detection. "Optional script init
  ordering/barrier" (`generic-core-design.md` §8): order is now static fact,
  still to be measured once.
- The bo3 report attached to `t_39e35a7b` (board `bo3-linux-tools`,
  `attachments/t_39e35a7b/timon-blocked-2026-11-10.md`, sha256 `29bad535…aeca`)
  audits BO3 Radiant/linker/APE cards. **None of its points concerns T6 Save &
  Quit.** Nothing carried.
- Generic position replay (`position-world-unproven`, a v1 item) is outside the
  loader's reach. The collision-probe builtins it would need
  (`playerphysicstrace`, `positionwouldtelefrag`, `findpath`) are present in the
  2.3 guest strings and in `research/evidence/guest-builtins.json`; that is a
  separate design card, not a 2.3 opportunity.

## 4. v1 filter and final ranked list

elo's v1: solo survival that works. Replay one round, its points, weapons,
perks, equipment, power, doors, buildables, position. No Easter egg, no extra
mode, no menu rework, no cosmetics.

Plain statement: **LUI (L8), `images/` (L9) and CSC (L10) do nothing for
survival.** Restoring DLC5's own NML mode, Easter eggs and Moon audio is a free
by-product of the cap fix, not a goal.

### v1 (ranked)

| Rank | Entry | Gain | Cost | Risk | Notes |
|---|---|---|---|---|---|
| V1-1 | Cut the autoexec footprint to 1-2 entry files (L1), drop probes from release installs | High: stop breaking survival on DLC5 maps (round start, riser fix, screamer freeze, Area 51 power) | Medium | Medium | Layout (a) or (b) decided by experiment 1 |
| V1-2 | Gate re-chain against `zzz_protoround` (§2.4), same card as V1-1 | High: resume possible at all on 9 DLC5 maps after V1-1 | Small | Medium | Acceptance on one DLC5 map, experiment 2 |
| V1-3 | Loader-log check in `tools/` (L6): parse a pulled `t6requiem_log.txt`, fail on `more than 64`, `NOT loaded` of our files, missing `loaded` lines, `replaced by` of a stock script we call | Medium: catches V1-1 regressions and third-party stock replacements | Small | Low | Read-only, runs without the game |
| V1-4 | Nuketown machines/PaP: per-map interception probe (L3+L4), then replay | High on Nuketown (perks and PaP available after resume) | Probe small; replay high | Medium-high | Experiment 3 first |
| V1-5 | DLC5 per-map extensions for PaP/power chains and perk slots (Der Riese, Kino, Shangri-La, Shi No Numa) | High on DLC5 maps | High, per map | Medium | After V1-1/V1-2; never detour what DLC5 detours (§1, L4) |
| V1-6 | Device probes as source (L5) to close survival unknowns: ccube power readback (`power-replay-generic.md` exp. 1), struct-index debris (same file, side finding), payload size E1 | Indirect: decides V1-7 and the ccube extension | Low | Low | Probes only, never release |
| V1-7 | P8 store capacity | High if E1 shows a refused late TranZit save | High | Medium (format change) | Not unlocked by 2.3; listed for completeness |

Also v1 but untouched by 2.3 (no ranking change from this card): Die Rise
in-game run, partial craftables, planted claymores, springpad/Sliquifier,
generic position replay.

### After v1

| Entry | Interest | Cost | Risk |
|---|---|---|---|
| A1. File-presence extension registration (§3 item 1) | Map extensions installable by file drop; fewer slots | Small-medium | Low-medium (ordering) |
| A2. Real LUI Save & Quit panel (LOADER §5 row 5) | Real focus and pad input | High | High (crash on Lua error, port-patch collisions) |
| A3. Pause-menu Save & Quit through LUI (§3 item 2) | Natural quit flow, no native patch | High | High (VM frozen in pause; pause module ownership unknown) |
| A4. LUI perk-icon fallback on converted maps | Readable perk HUD | Medium | Medium (cosmetic) |
| A5. CSC power-visual replay (L10) | Lights match the restored power | Medium | Low (cosmetic) |
| A6. Perf P3-P7 | Shorter boundary freeze | Small each | Low-medium (P3/P4) |
| A7. Frontend "Continue saved game" | One-tap resume | High | High (DLC5 already overrides `mainlobby.lua`) |
| A8. Moon NML / time scaling, Buried witch/time bomb, Easter eggs | Completeness | High | High |
| A9. `images/` art, loose stock-script replacement (L7, L9) | None | — | — : do not do |

## 5. Next three experiments

All three write to the phone, so each needs elo's GO through a planned test
card. This card ran none of them.

1. **Helper relocation without renaming (decides V1-1 layout).**
   Build three compiled probe files with `tools/build_mod.sh`'s gsc-tool:
   `scripts/zm/zzz_sqcap_entry.gsc` (autoexec; `init()` calls
   `scripts\zm\_sqcap_main::f()` and `scripts\zm\sq\_sqcap_raw::f()`, each sets a
   dvar `sq_cap_main` / `sq_cap_raw` to `"1"`), `main/scripts/zm/_sqcap_main.gsc`,
   `raw/scripts/zm/sq/_sqcap_raw.gsc`, under `/sdcard/Emu/pluto_t6_full_game/`.
   Launch Nuketown solo, no map mod. Read:
   `adb -s 192.168.1.134:40805 pull /sdcard/Emu/pluto_t6_full_game/t6requiem_log.txt`
   and `.../players/config_zm.cfg`; `grep "_sqcap\|autoexec script" t6requiem_log.txt`.
   Expected: `autoexec` count grows by exactly 1; `_sqcap_raw` resolved from
   `C:\t6zm\raw\…`; `_sqcap_main` either resolved through the search path (then
   layout (a), no source rename) or `NOT loaded: unresolved` (then layout (b));
   `config_zm.cfg` shows the matching `sq_cap_*` dvars.
2. **Init-order check against `zzz_protoround` (decides V1-2).**
   Probe `scripts/zm/_sqorder.gsc` (root pass 1, sorts before `_savequit_*`),
   `init()` threads one function that waits for `initial_blackscreen_passed`
   and then sets `sq_order_irwf` to `getfunctionname(level.initial_round_wait_func)`.
   Run A, today's install, `zm_factory` with DLC5: expected
   `scripts/zm/_savequit_main::sq_map_start_hold` (protoround dropped by the cap,
   `grep "more than 64" t6requiem_log.txt` lists `zzz_protoround.gsc`). Run B,
   after experiment 1's layout with only `main.gsc` + entry files in
   `scripts/zm/`: expected `scripts/zm/zzz_protoround::proto_initial_round_wait`
   unless the re-chain is in place. B with the re-chain: our wrapper again, and
   `sq_diag_trace` contains `provider: gate choice` on a saved slot.
3. **Nuketown interception probe in the per-map folder (opens V1-4).**
   Move `tools/probe/android-replacefunc/zzz_sq_replacefunc.gsc` (with its
   `sq_rf_*` keys declared) to `/sdcard/Emu/pluto_t6_full_game/scripts/zm/zm_nuked/`.
   Launch TranZit, then Nuketown, solo. Expected on TranZit: no
   `zzz_sq_replacefunc` line at all (no `NOT loaded`), one slot less used. On
   Nuketown: `loaded C:\t6zm\scripts\zm\zm_nuked\zzz_sq_replacefunc.gsc … (main yes …)`
   and `sq_rf_*` keys in `config_zm.cfg` showing redirection and delegation of
   `turn_perks_on` (the two `turn_power_on_and_open_doors` fields set,
   `RECON.md:1297-1304`).

## Evidence

Evidence root (outside the repo): `/home/elo/.hermes/evidence/t6requiem-2.3-opportunities/`
(`README.md` there lists every file).

- `dlc5-scripts/` + `dlc5-scripts.sha256`: the 18 DLC5 `scripts/zm/*.gsc`,
  pulled read-only. Examples: `zzz_protoround.gsc` `517a5703…`,
  `zzz_temple_specials.gsc` `683bc0e1…`, `zzz_zm_moona51power.gsc` `6b70f825…`.
- `decomp/decompiled/t6/zzz_protoround.gsc` (`8e5e35ed…`),
  `zzz_zm_roundfix.gsc` (`5f4ead09…`): gsc-tool 1.6.2 decompiles.
- `pass-other/` + `pass-other.sha256`: `verr_fix.gsc`, `zzz_zm_moonroundhud.gsc`,
  `moon_anyplayer_ee.gsc`, `cosmodrome_anyplayer_ee.gsc`.
- `device-gsc-listing.txt` (101 paths), `device-demand-dlc5.txt`,
  `device-version.txt` (`versionName=Beta 2.3`, `versionCode=27`,
  `lastUpdateTime=2026-11-10 12:03:07`).
- `asm/libt6host_nxhost_dir_open.asm`, `libt6host_sort_wrapper.asm`,
  `libt6host_dirent_compare.asm`, `libt6host_lowercase_copy.asm` [host];
  `asm/guest_scrcustom_run.asm`, `asm/_ZL19scrcustom_scanZonesiPKcS0_i.asm` [guest].
- Runtime log: `/home/elo/.hermes/evidence/t6requiem-2.3-loader/t6requiem_log-1255.txt`
  (sha256 `3d0b2b21fe9082468f97299c789ef22cf36c5c75103c7a154ed7be75ac39eb36`,
  identical to `t6-savequit-2026-11-10-campagne/t6requiem_log.txt`): lines
  5966-5996 (15 refusals, `64 autoexec`), 5998-6126 (load order), 6120
  (`NOT loaded`), 6128 (`63 of 64`), 6485/6495 (CSC), 378 (search path).
- Second 2.3 log, `zm_ccube_u_waw`:
  `/home/elo/.hermes/evidence/t6-savequit-2026-11-10/t6requiem_log.txt:5342,5468`
  (`61 autoexec`, `60 of 61`); its `config_zm.cfg:173,180` for the replay baseline.
- Reproduce the order evidence:
  ```sh
  H=/home/elo/.hermes/evidence/t6requiem-2.3-apk/extracted/lib/arm64-v8a/libt6host.so
  E=/home/elo/.hermes/evidence/t6requiem-2.3-apk/extracted/assets/guest/t6zm_guest.elf
  llvm-objdump -d --no-show-raw-insn $H --start-address=0x1d8350 --stop-address=0x1d83a0
  llvm-objdump -d --no-show-raw-insn $H --start-address=0x1ded20 --stop-address=0x1ded60
  llvm-objdump -d --no-show-raw-insn $E --start-address=0x90f928 --stop-address=0x90fa38
  ```
- Repo citations: `mod/_savequit_main.gsc:64-65`, `mod/main.gsc:16`,
  `MODLOG.md:94-97`, `research/dlc5-reextraction.md:53-58`,
  `research/generic-core-design.md` §3, §3.1, §8, `notes/BACKLOG.md`,
  `research/perf-audit.md:329-335`, `RECON.md:1285-1314, 1621-1631`.

## Unverified

- **Everything in §2.2** (drops on DLC5 maps) is a deduction from the loader's
  order and the device listing; no 2.3 log of a DLC5 map was read. Zone scripts
  of DLC5's `mod.ff` under `scripts/` were not counted.
- The comparator semantics in §2.3 are read from three call sites (lowercase
  copy, string compare, `strcmp` tie-break); the `std::sort` identification of
  `0x1d85b8` is by shape, not by symbol.
- Whether `Scr_ExecThread` of each `init()` runs to its first `wait` before the
  next file's `init()` starts (normal T6 behaviour; assumed in §2.4).
- Whether `main\` (layout a) or `raw\scripts\zm\sq\` (layout b) resolves a
  qualified reference on Android, and whether PC Plutonium resolves the same
  layout. Experiment 1.
- Real in-game effect of `zzz_zm_roundfix` (what the port's `_round_start_func`
  does on DLC5 maps) and of `zzz_protoround`'s absence.
- `getdetour` / `disabledetouronce` semantics: only the symbols were seen.
- Which LUI module owns the zombies pause menu, and whether it is port-patched
  (LOADER §3.2 does not list it).
- That DLC5's `-1` detours actually apply on 2.3: their `println` output is not
  in `t6requiem_log.txt` or `dlc5_games_mp.log`.
- Payload size of a late TranZit save (perf-audit E1), which decides V1-7.
