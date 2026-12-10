# T6Requiem Android port: versions, loader and persistence

The Android port (T6Requiem) from 2.1 to 2.4.1: per-version deltas, the 2.3 loader studies and APK inventory, and the original 2.1 loader/printing/persistence report. Newest version first.

This file merges former standalone research documents, one part each. Section numbers carry the part letter (`§B.3` is section 3 of part B); a bare `§n` inside a part refers to that part. Short aliases defined in a part preamble (for example **AF**, **AL**) keep pointing at the part they name.

| Part | Former file | Subject |
|---|---|---|
| A | `t6requiem-2.4.1-delta.md` | T6Requiem Beta 2.4.1: what changed for the mod, and Project Kennel |
| B | `t6requiem-2.4-delta.md` | T6Requiem Beta 2.4: what changed for the mod |
| C | `t6requiem-2.3-opportunities.md` | T6Requiem Beta 2.3 loader, second pass: levers for a near-complete Save & Quit |
| D | `t6requiem-2.3-loader.md` | T6Requiem Beta 2.3 loader: uncompiled scripts, `images/`, LUI menus, stability |
| E | `t6requiem-2.3-apk-inventory.md` | T6Requiem Beta 2.3 APK — factual inventory |
| F | `android-port.md` | T6Requiem Android port: loader, printing and persistence |

## Part A: T6Requiem Beta 2.4.1: what changed for the mod, and Project Kennel


Owner: session 2026-11-25. Static read of the APK elo supplied
(`requiem app/T6Requiem.apk`, identical to the public `v2.4.1-beta` release
asset of `SoldadoGhost/T6Requiem-APK`, published 2026-11-23) and of the
launcher-delivered `project-kennel.zip`. Baseline: `research/t6requiem-port.md` (part B)
(2.4 APK kept in `<EVIDENCE>/t6requiem-2.4-apk/`). Platform of every
finding: Android aarch64 guest, no device run.

Full decompilation of this build lives in `artifacts/t6requiem-2.4.1/`
(recipe `tools/requiem_dump/README.md`); search it before pulling from the phone.

### Identity

| item | sha256 |
|---|---|
| APK (85 317 205 B) | `f701a7520d07c423bb045984adbab204f220572171661a47091a322f7dc1a84e` |
| `assets/guest/t6zm_guest.elf` | `7c1eabc905e68e1f66cf8613609de40ff96351b93ebcb06447816597f50df50a` |
| `assets/guest/t6mp_guest.elf` | `8a95e16f975e1e6059d52c9a7083eb60f13f1caad5f0471027f0e632130ee3c0` |
| `project-kennel.zip` (80 071 028 B) | `19872029f16797b631491f04c7d66b1fb43e4773200cd773ddd42724e17c007b` |

### A.1 2.4 -> 2.4.1 is a small patch

Zip-level diff of the two APKs: 127 members each, none added or removed, 8
changed: `AndroidManifest.xml`, `guest_images.properties`, both guest ELFs
(same size, 24 117 268 / 24 094 036 B), `classes.dex`, `classes3.dex`,
`res/layout/activity_touch_controls_v2.xml`, `resources.arsc`. Native host libs
(`libt6host.so`, `libt6gsc.so`, hooks) are byte-identical. Guest string tables
differ in 1122/1032 short strings, none matching script, gsc, pluto, gametype,
mod, config or save tokens (`<EVIDENCE>/t6requiem-2.4.1-apk/guest-strings-{added,removed}.txt`).

Unchanged and still relevant to the mod:

- `WARNING: %s script error in %s: %s` (guest string `0xac1920`).
- `notifyonplayercommand`: pluto table entry `0x11002b8`, handler
  `scrpluto_notifyOnPlayerCommand_sv` `0x5911b0`, args 2..2, same as 2.4.
- The shared Survival fallback (`... using Requiem's shared Survival (base-game zstandard)`, `0xae59e0`).

### A.2 Script count: the loader's fixed 64-slot table became a growable one

`scrcustom_load` (`0x591ae0`, same address in 2.4 and 2.4.1) no longer has a
fixed array. Each VM's set in `scrcustom_sets` (`0x127fc08`, 0x810 B = two
sets of 0x408 B) holds two counters and 256 block pointers. When the count
reaches the capacity, the loader allocates one block of 64 slots
(`HeapAlloc(…, 0xac00)` at `0x592178`, 44 032 B = 64 × 688-byte slots),
stores its pointer and adds 64 to the capacity (`0x5921a4`). It keeps doing so
while the capacity is `<= 0x3fff` (`0x59216c`, `0x5921c0`). 256 pointers × 64
slots = 16384, which is also the `ceiling` the refusal prints
(`no room for script %d (ceiling %d, or out of memory)`, `mov w5,#0x4000` at
`0x5921ec`). Disassembly: `<EVIDENCE>/t6requiem-2.4.1-apk/scrcustom-load.asm`
and `scrcustom-load-2.4.asm` (both builds identical at these sites).

What this proves, and what it does not:

- The 2.3 wall (`cmp w0,#0x3f` at 2.3 `0x90e518`, `more than 64 scripts;
  ignoring`) is gone from the port's own loader since 2.4. 16384 is the size
  of that table, not a measured number of loadable scripts.
- The engine limits behind it are unchanged and unmeasured: the VM still
  carries `exceeded maximum number of child/parent %s script variables` and
  `exceeded maximum number of script strings`, and the loader itself reports
  `or out of memory`. Those decide how many scripts really fit.
- No device log shows more than 64 scripts on 2.4: the 2026-11-23 runs found
  7, 25 and 27 autoexec scripts (`artifacts/device-2026-11-23/{,run2/}t6requiem_log.txt`).

`tools/lib/cap_model.py` models both generations (`PORTS`): the 2.3 cap of 64,
and for ≥ 2.4 the same collection order with no cap that binds. Whether the
scripts loaded on ≥ 2.4 is read from the device log with `tools/load_audit.py`
(loader block per map and VM, refusals with their reason, our six files,
`sq_runtime` main/init, and every `script error in sq_*` grouped by function
and offset).

### 2b. Script file IO is still a stub

`research/evidence/guest-image/rebuild_guest_image.py` applies the guest's
start-up data copy offline (relocations, 46 357 copy records and 36 724
fixups of `ghidra_copy_image_data`, read at `0x94afe4`), then finds the
builtin rows by name. `openfile`, `closefile`, `fprintln`, `fprintfields`,
`freadln` and `fgetarg` each have a server and a client row, all six with
handler `0x2999c0` `Recorder_GotoTime_f`, whose body is a single `ret`. The
same pass resolves `setdvar` to `GScr_SetDvar` `0x4bdf44`, which checks the
method. Output: `research/evidence/guest-image/file-io-builtins-2.4.1.txt`.
The persistence route stays the declared-dvar one.

### A.3 Project Kennel is a launcher-installed MP mode, not a zombies map

Launcher side (`jadx/sources/org/wiiucoop/bo2android/`):

- `T6Updater.kennelManifestText()` fetches
  `…/v1/public/kennel/kennel.json`; `downloadKennel` fetches the zip it names.
- `T6KennelPackage` parses that manifest (version, asset, size, sha256, file
  list), refuses unsafe paths, verifies every member's size and sha256, and
  writes them into the game folder (`<file>.kennel.tmp` then rename). State
  machine `MISSING / INCOMPLETE / OUTDATED / INSTALLED`.
- `V2Options` exposes it as a settings row (`v2_kennel`, `kennelCheckAndInstall`).

Package side (5 members: `zone/all/kennel.ff`, `kennel_frontend.ff`,
`kennel.ipak`, `sound/kennel_pc.all.sab{l,s}`; assets dumped with OAT Unlinker
under `artifacts/t6requiem-2.4.1/mods/project-kennel/`):

- `kennel_frontend.ff` overrides `mp/gametypestable.csv` and adds row
  `0,k9,KENNEL_NAME,KENNEL_DESC,playlist_sharpshooter,15,yes,KENNEL_NAME,NO,party,NO`,
  `maps/mp/gametypes/k9.txt`, `mp/gamesettings_k9.cfg` (`sv_maxclients 4`,
  `ui_project_kennel 1`, `surv_custom_audio 1`), localized strings, and a
  compiled HKS Lua HUD `ui_mp/t6/hud/kennelscorebottomleft.lua` that switches
  on `Dvar.ui_gametype:get() == "k9"`. This is the custom UI.
- `kennel.ff` holds the only scripts: `maps/mp/gametypes/k9.gsc` (7862 lines
  decompiled) and `clientscripts/mp/gametypes/k9.csc`, plus perk/HUD images,
  Ray Gun Mk2 anims and the audio.
- Neither guest ELF contains the string `kennel`: the port has no native Kennel
  code; the mode is data plus a gametype script loaded by the MP guest.

`k9.gsc` is built on MP global logic (`_globallogic`, `_mp` weapons, bots), its
own wave director (`surv_wave_director`, `:1400`), its own money/perks/PaP, and
state in `level.surv` and per-player `surv_*` fields. It includes nothing from
`maps/mp/zombies/`. A wave boundary exists: `completed_waves`, phase
`intermission`, then `level notify("surv_wave_end")` at `:1604`.

Consequence for Save & Quit: our six `scripts/zm/sq_*.gsc` never load in a
Kennel session (MP guest, MP script pass), and none of the registry, the
generic core or the zombies capture applies. Supporting it would be a separate
MP-side mod; recorded in `notes/BACKLOG.md`, not planned.

### Unverified

- What `ui_zm_mapstartlocation` reports for a DLC5 map launched in `zstandard`
  (needed before any `zstandard` registry row, see `t6requiem-port.md` §B.3).
- How many scripts really fit on ≥ 2.4 (engine limits, §2).
- Kennel's runtime on the phone (no run here) and whether the launcher offers
  it solo.

### Next experiments

1. Pull the nine DLC5 usermap FFs from the phone, decompile, and check that
   each map's power thread does not branch on `zclassic`; then one Kino launch
   with the identity probe to read the `zstandard` location.
2. Run `tools/load_audit.py` on the next device log. On 2026-11-23 the first
   run logged 32 `sq_interface` runtime errors (the builtin shadowing of
   `research/android-guest-gsc.md` (part F)) and run2, after the fix, none:
   the audit must stay at zero.
3. Probe `notifyonplayercommand("sq_use", "activate")` under `freezecontrols`
   before rewriting the panel input on it.

## Part B: T6Requiem Beta 2.4: what changed for the mod


Partly superseded by `research/t6requiem-port.md` (part A) (2026-11-25): finding
5 is read there (the fixed 64-slot loader table is gone since 2.4; the real
script limit is not measured).

Owner: session 2026-11-23. Static read of the APK pulled from elo's phone, plus
the first device log produced by 2.4. Scope: only what touches Save & Quit.
The 2.3 inventory (`research/t6requiem-port.md` (part E)) is the baseline;
its extracted ELF is no longer on this host, so "new" below means "absent from
the 2.3 inventory's string and builtin lists", not a binary diff.

### Identity

| field | value | source |
|---|---|---|
| versionName / versionCode | `Beta 2.4` / `28` (2.3 was 27) | `adb shell dumpsys package com.t6requiem.bo2arm` |
| lastUpdateTime | 2026-11-23 01:15:15 | same |
| APK | 104 248 632 B, sha256 `3f21b9e28341c9b4e96d72807f55422e3691bf1029f316f1dc1910a81bb33ae8`, 127 files | `<EVIDENCE>/t6requiem-2.4-apk/` (`apk-sha256.txt`, `apk-listing.txt`) |
| guest ELF | `assets/guest/t6zm_guest.elf` sha256 `41254eea11f187306cd39a2c14d0ef3e251585bb9fe6095124fe32590dc07dd6` (ELF32, AArch64) | `so-sha256.txt` |
| host build | "host built Nov 18 2026 13:05:49" | `t6requiem_log.txt` line 1 |

The APK grew from 38 MB to 104 MB: `res/raw/*.mp4|mp3` (new launcher UI) and
`assets/compressor/t6pack.wasm` (the "compressed game files" feature).

### Findings that matter here

1. **Script runtime errors are now logged with function and bytecode offset**
   (`WARNING: %s script error in %s: %s`, e.g.
   `server script error in sq_interface::draw +313: type int is not a vector`).
   This is what exposed the fused-name shadowing bug
   (`research/android-guest-gsc.md` (part F)). Every device run should now grep
   `t6requiem_log.txt` for `script error in sq_`.
2. **New Plutonium builtin `notifyonplayercommand`** in the pluto table (next to
   `replacefunc`, `cmdexec`, `setclientdvars`, `isdedicated`). It accepts a
   fixed list of button commands: `speed_throw toggleads_throw frag smoke
   gostand jump melee_zoom breath_sprint activate usereload throw actionslot
   1..4`, and refuses others (`"%s" is not a button command this build knows`)
   or past a per-client cap (`too many commands for client %d`). The panel
   input today polls `*buttonpressed()` every 50 ms
   (`mod/_savequit_hud.gsc` `read_buttons`); event-driven input is now possible.
3. **Gametype substitution**: when a map has no script for the requested
   gametype the port loads "Requiem's shared Survival (base-game zstandard)"
   (`[mods] maps/mp/gametypes_zm/zstandard.gsc: in no zone, loose file or
   search path; using Requiem's shared Survival`). The 2026-11-23 Kino run hit
   it: `g_gametype zstandard`, `mapname zm_theater` (`mods/DLC5/games_mp.log`).
   The registry only lists `zm_theater` under `zclassic`, so the mod ran the
   generic core only there.

   **Measured 2026-11-23 (second run)**: on 2.4 the launcher offers no other
   mode for DLC5; Kino and Five start in `zstandard`, TranZit in `zclassic`
   (`artifacts/device-2026-11-23/run2/games_mp.log`). Every DLC5 session
   before 2.4 in the same log is `zclassic`. Kino's perk structs are tagged
   only `zclassic_perks_default zclassic_perks_theater`
   (`research/evidence/dlc5-theater-perk-structs-2.4.txt`, six structs;
   no `zstandard_*` token anywhere in the zone), and stock
   `_zm_perks::perk_machine_spawn_init` keeps a tagged struct only when a
   token equals `level.scr_zm_ui_gametype + "_perks_" + location`. Under
   `zstandard` Quick Revive, Speed Cola, Double Tap, Jugger-Nog and Mule Kick
   are therefore skipped; only Pack-a-Punch (untagged) spawns. Quick Revive
   missing on Kino and Five is the port's 2.4 launch mode, not the mod.
   Consequence for Save & Quit: every DLC5 registry row is `zclassic`, so the
   `dlc5` extension never engages on 2.4 until the port launches `zclassic`
   again or rows for `zstandard` are added.
4. **Mod switching without restart**: `[mods] script-only mod mods/%s active
   (not mounted through fs_game; switchable in-process)` and `[mods] script file
   cache: %d object(s) freed, %d still linked and kept`. Our `level.*` state is
   per-map, but anything assuming a fresh process per mod change is now wrong.
5. **Script ceiling message changed**: `ERROR: no room for script %d (ceiling
   %d, or out of memory)` replaces the old fixed "more than 64 scripts". The
   ceiling may no longer be 64; `tools/lib/cap_model.py` still assumes 64.
6. **Native perma perks and bank**: `players\zm_permaperks.txt`,
   `players\zm_bank_locker.txt` written by the host (`[zm bank] saving
   permaperk progress offline`). Native file IO exists for the port's own
   features; script `openfile`/`fprintln` were stubs in 2.3 and are not
   re-checked here.
7. Patch note "Fixed an issue with saving game settings": possibly the config
   flush our persistence route depends on. Not traced in the binary.

### Unverified

- Whether the script ceiling value changed (finding 5).
- Whether script file IO is still a stub (finding 6).
- Whether `notifyonplayercommand` fires while the player is frozen
  (`freezecontrols`), which the panel needs.
- Whether the shared Survival substitute adds perks of its own: the static
  read says no machine but Pack-a-Punch spawns on Kino under `zstandard`;
  elo saw Quick Revive missing, the other four are not confirmed in game.
- Five's structs were not read (only Kino's zone was decompressed).

### Next experiments

1. Report upstream (T6Requiem): DLC5 maps launch `zstandard` since 2.4 and
   lose their `zclassic`-tagged perks. A local workaround (a script retagging
   the structs before `perk_machine_spawn_init`) is possible but belongs
   outside the Save & Quit mod.
2. Read the ceiling constant at the `no room for script` call site in the 2.4
   guest ELF and update `cap_model.py` if it moved.
3. A probe GSC calling `self notifyonplayercommand("sq_use", "activate")` (the name as listed in the ELF; whether a `+` prefix is expected is not read) while
   frozen, logging the notify, before rewriting panel input on it.

## Part C: T6Requiem Beta 2.3 loader, second pass: levers for a near-complete Save & Quit


Owner: card `t_71c0b5c7` (researcher). Date: 2026-11-10.


Builds on, without repeating:

- `research/t6requiem-port.md` (part D) (card `t_4a3775fa`, branch `wt/t_4a3775fa`,
  commit `d6078f7`), cited below as **LOADER §n**;
- `research/t6requiem-port.md` (part E) (card `t_6e9ce4f1`, branch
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

### TL;DR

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

### C.0 Starting point: what is already replayed

Not counted as gains below. Sources: `research/generic-core-design.md` §2 and
"Stage 5" (lines 387-414), the Timon audit cards 12 and 16
(`<EVIDENCE>/t6-audit-2026-11-10/timon-blocked-2026-11-10.md`),
and the 2026-11-10 device run on `zm_ccube_u_waw`
(`<EVIDENCE>/t6-savequit-2026-11-10/config_zm.cfg:173,180`).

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

### C.1 Levers that raise coverage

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
  `research/android-guest-gsc.md` (part D)). L3 adds slot economy and isolation;
  it is not the only route. For v1, extensions can stay shared files that use
  `getfunction`.
- **L4 and DLC5.** DLC5 scripts install their detours with priority `-1`
  (`zzz_dlc5_aifixes.gsc:30`, `zzz_dlc5_bo1vox.gsc:23`, `zzz_temple_specials.gsc:28-69`
  [device]). A second detour of the same target is accepted only with a strictly
  higher priority (LOADER §4.1). So we can win any detour race, and by doing so
  we would switch off a DLC5 fix. Rule for any future extension: never detour a
  function DLC5 already detours.

### C.2 The 64 custom-script cap (priority defect)

#### C.2.1 What was dropped on TranZit, measured

Run: 2.3, DLC5 active (`fs_game=mods/DLC5`), `zm_transit`,
`t6requiem_log-1255.txt` (sha256 `3d0b2b21…eb36`), lines 5966-5996 and 6128.
Root `scripts/zm/` held 61 files: our 54 `_savequit_*.gsc` + `main.gsc` + 5
probes `zzz_sq_*` = 60, plus `reviveIconFIX.gsc` (DLC5 overlay, sha256
`8cd42f8d…`, `research/dlc5.md:975-980`). DLC5's `scripts/zm/` holds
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

#### C.2.2 What is dropped on a DLC5 map (deduction, not yet logged on 2.3)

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

#### C.2.3 Is the order determinable? Yes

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

#### C.2.4 Side effect of fixing the cap: `zzz_protoround` overwrites our gate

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

#### C.2.5 How to measure the cap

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

### C.3 Struck-out work items, revisited

| Item (where it was struck) | Why it was set aside | What 2.3 changes | Effort now | v1? |
|---|---|---|---|---|
| 1. File-presence extension registration (`generic-core-design.md` §3, deferred by §3.1) | No loader guarantee for presence-loading and init order | Statically documented now: per-map pass 2, export detection (`main yes, init yes`), deterministic collection and `init()` order (§2.3). Only a runtime ordering check remains | Small-medium | After v1. v1 keeps the static registry; L3 is optional |
| 2. Pause-menu Save & Quit (`BACKLOG.md:129-136`, native hook v2) | Pause Quit not scriptable; native hook fragile across builds | A LUI override can add a button and call `Engine.SendMenuResponse` (LOADER §3.4), no native patch. The server VM still freezes during pause (`input-and-quit.md` §A.3-A.4), so the response lands after unpause | High | After v1 (menu work, no survival gain) |
| 3. Directional input for the panel (`BACKLOG.md:137-140`) | No GSC builtin reads a direction | LUI reads the pad natively | High (it is a LUI panel) | After v1 |
| 4. Nuketown machines and PaP (`nuketown.md` (part C), `android-guest-gsc.md` (part B): "conditionally open, not proven") | The interception probe never measured anything: it failed to link outside Nuketown and its keys were undeclared (`RECON.md:1621-1631`) | L3 isolates the probe to `scripts/zm/zm_nuked/`; L4 refusal/priority rules are now read statically; L5 lets the probe iterate on the phone | Probe small, replay high | **v1** (perks and PaP after a resume) |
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
| 15. Perk icons on converted maps (`hud.md` (part D)) | Content gap of the converted map | `images/` cannot fix it (LOADER §2.2); a LUI fallback could | Medium | After v1 (cosmetic) |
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

### C.4 v1 filter and final ranked list

elo's v1: solo survival that works. Replay one round, its points, weapons,
perks, equipment, power, doors, buildables, position. No Easter egg, no extra
mode, no menu rework, no cosmetics.

Plain statement: **LUI (L8), `images/` (L9) and CSC (L10) do nothing for
survival.** Restoring DLC5's own NML mode, Easter eggs and Moon audio is a free
by-product of the cap fix, not a goal.

#### v1 (ranked)

| Rank | Entry | Gain | Cost | Risk | Notes |
|---|---|---|---|---|---|
| V1-1 | Cut the autoexec footprint to 1-2 entry files (L1), drop probes from release installs | High: stop breaking survival on DLC5 maps (round start, riser fix, screamer freeze, Area 51 power) | Medium | Medium | Layout (a) or (b) decided by experiment 1 |
| V1-2 | Gate re-chain against `zzz_protoround` (§2.4), same card as V1-1 | High: resume possible at all on 9 DLC5 maps after V1-1 | Small | Medium | Acceptance on one DLC5 map, experiment 2 |
| V1-3 | Loader-log check in `tools/` (L6): parse a pulled `t6requiem_log.txt`, fail on `more than 64`, `NOT loaded` of our files, missing `loaded` lines, `replaced by` of a stock script we call | Medium: catches V1-1 regressions and third-party stock replacements | Small | Low | Read-only, runs without the game |
| V1-4 | Nuketown machines/PaP: per-map interception probe (L3+L4), then replay | High on Nuketown (perks and PaP available after resume) | Probe small; replay high | Medium-high | Experiment 3 first |
| V1-5 | DLC5 per-map extensions for PaP/power chains and perk slots (Der Riese, Kino, Shangri-La, Shi No Numa) | High on DLC5 maps | High, per map | Medium | After V1-1/V1-2; never detour what DLC5 detours (§1, L4) |
| V1-6 | Device probes as source (L5) to close survival unknowns: ccube power readback (`power.md` (part A) exp. 1), struct-index debris (same file, side finding), payload size E1 | Indirect: decides V1-7 and the ccube extension | Low | Low | Probes only, never release |
| V1-7 | P8 store capacity | High if E1 shows a refused late TranZit save | High | Medium (format change) | Not unlocked by 2.3; listed for completeness |

Also v1 but untouched by 2.3 (no ranking change from this card): Die Rise
in-game run, partial craftables, planted claymores, springpad/Sliquifier,
generic position replay.

#### After v1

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

### C.5 Next three experiments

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

### Evidence

Evidence root (outside the repo): `<EVIDENCE>/t6requiem-2.3-opportunities/`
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
- Runtime log: `<EVIDENCE>/t6requiem-2.3-loader/t6requiem_log-1255.txt`
  (sha256 `3d0b2b21fe9082468f97299c789ef22cf36c5c75103c7a154ed7be75ac39eb36`,
  identical to `t6-savequit-2026-11-10-campagne/t6requiem_log.txt`): lines
  5966-5996 (15 refusals, `64 autoexec`), 5998-6126 (load order), 6120
  (`NOT loaded`), 6128 (`63 of 64`), 6485/6495 (CSC), 378 (search path).
- Second 2.3 log, `zm_ccube_u_waw`:
  `<EVIDENCE>/t6-savequit-2026-11-10/t6requiem_log.txt:5342,5468`
  (`61 autoexec`, `60 of 61`); its `config_zm.cfg:173,180` for the replay baseline.
- Reproduce the order evidence:
  ```sh
  H=<EVIDENCE>/t6requiem-2.3-apk/extracted/lib/arm64-v8a/libt6host.so
  E=<EVIDENCE>/t6requiem-2.3-apk/extracted/assets/guest/t6zm_guest.elf
  llvm-objdump -d --no-show-raw-insn $H --start-address=0x1d8350 --stop-address=0x1d83a0
  llvm-objdump -d --no-show-raw-insn $H --start-address=0x1ded20 --stop-address=0x1ded60
  llvm-objdump -d --no-show-raw-insn $E --start-address=0x90f928 --stop-address=0x90fa38
  ```
- Repo citations: `mod/_savequit_main.gsc:64-65`, `mod/main.gsc:16`,
  `MODLOG.md:94-97`, `research/dlc5.md:975-980`,
  `research/generic-core-design.md` §3, §3.1, §8, `notes/BACKLOG.md`,
  `research/perf-audit.md:329-335`, `RECON.md:1285-1314, 1621-1631`.

### Unverified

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

## Part D: T6Requiem Beta 2.3 loader: uncompiled scripts, `images/`, LUI menus, stability


Owner: card `t_4a3775fa` (researcher). Builds on the factual string inventory of
card `t_6e9ce4f1`, `research/t6requiem-port.md` (part E) (branch
`wt/t_6e9ce4f1`), which this file cites and does not repeat.

Scope: what the two features announced for Beta 2.3 (uncompiled scripts,
texture mods in `images/`) mean for the Save & Quit mod, plus the LUI menu and
stability questions. No mod code was changed, nothing was deployed, nothing was
written to the phone (only `adb shell ls/dumpsys/head` and `adb pull`).

### TL;DR

| Question | Answer | Confidence |
|---|---|---|
| Uncompiled scripts | Any loose `.gsc`/`.csc` found by the custom-script loader, and any non-compiled ScriptParseTree inside a loaded FF, is compiled on the device by gsc-tool **1.6.2** (commit `6dc1aa37`, the same release as our PC toolchain), `t6 pc` bytecode. Source and compiled files can be mixed file by file. | Static + runtime |
| `images/` textures | Replaces the pixels of images that **already exist** in a loaded zone (`.iwi` v27). It creates new materials only for names starting with `menu_` or `loadscreen_`. It **cannot** create `specialty_*_zombies`, so it cannot repair perk icons on converted maps. | Static |
| Real menu | Yes, technically: loose **source** Lua in the mod folder or `raw\` overrides any LUI module, and the GSC↔LUI channels (`luinotifyevent`, `Engine.SendMenuResponse`) are implemented. Already used at runtime on this phone by the DLC5 mod (main lobby + scoreboard). | Static + third-party runtime |
| Stability | Compiled route unchanged (our v7 build ran on 2.3). New hard fact: **64 custom scripts max per VM**. Our 61 files already push the DLC5 mod over the cap: 15 DLC5 scripts were dropped in a 2.3 run on this phone. | Static + runtime |

### D.0 Method, targets and evidence paths

Target binary: `assets/guest/t6zm_guest.elf` from the APK pulled by
`t_6e9ce4f1` (sha256 `ea0004e4…`, APK sha256 `a434d2f6…`, see the inventory §1–2).
It is AArch64 ILP32, not stripped, `-O0`-style code. For `.text` and `.rodata`
the virtual address equals the file offset (`readelf -SW`: `.text` Adr
`0x18ede0` / Off `0x18ede0`, `.rodata` Adr `0x11b4310` / Off `0x11b4310`), so
every hex address below is also a byte offset in the file. The inventory quotes
the same strings with decimal offsets (`0x1216a98` = 18967192, `0x17cd150` =
24957264, ...).

All findings come from the **2.3 guest ELF (Android, AArch64)** unless a line
says "runtime log". Nothing is carried over from earlier builds.

Tools: `llvm-objdump 23.1.4 -d`, `readelf -SW/-rW`, `nm -n`, plus four small
scripts that annotate `adrp+add` string references and build caller indexes.
REA `open_binary` was tried on the ELF but decompilation timed out (300 s), so
everything is read from disassembly.

Evidence root (outside the repo):
`<EVIDENCE>/t6requiem-2.3-loader/`

```
asm/<symbol>.asm          annotated disassembly of every function cited here (26 files)
callers.txt               bl callers / function-pointer references of key functions
lua-patch-table.txt       the port's built-in LUI patch table (§3.2)
nm-zm.txt                 nm -n of the guest ELF
tools/{dis,xref,xr,calls}.py   regenerate the above
t6requiem_log-1255.txt    engine log pulled 2026-11-10 (2.3, DLC5 mod on zm_transit),
                          sha256 3d0b2b21fe9082468f97299c789ef22cf36c5c75103c7a154ed7be75ac39eb36
dlc5-lua/*.lua            the DLC5 mod's loose LUI files, pulled read-only (sha256 in §3.3)
```

Second runtime log: the Save & Quit test on `zm_ccube_u_waw`,
`<EVIDENCE>/t6-savequit-2026-11-10/t6requiem_log.txt` (also 2.3).

Device state re-checked at the start of the run: `versionName=Beta 2.3`,
`versionCode=27`, `lastUpdateTime=2026-11-10 12:03:07`; game root
`/sdcard/Emu/pluto_t6_full_game` has `images/` (21 files), `scripts/zm/` (70
entries), `script_cache/t6gsc/` (12 files), no `raw/`; `mods/` holds `DLC5`,
`probe-android`, `zm_ccube_u_waw`. In engine paths the game root is `C:\t6zm`
(log lines `loaded C:\t6zm\scripts\zm\...`).

### D.1 Uncompiled scripts

#### D.1.1 Where custom scripts are found, and in which order

`scrcustom_load` (`0x90f260`) runs three passes; each pass scans every root
returned by `scrcustom_roots` (`0x90da90`, called with `includeBase=1` at
`0x90f3dc`).

Roots, in order (`scrcustom_roots` body, `asm/_ZL15scrcustom_rootsPKcS0_bPA400_c.asm`):

1. `<game root>\` (only when `includeBase`), `0x90daec`;
2. `<game root>\raw\`, string `0x12169c8`, `0x90dba8`;
3. `<game root>\mods\<fs_game>\` when `fs_game` (`fs_gameDirVar`, GOT `0x19603b4`
   → `0x20fcfe4`) is longer than 5 chars and starts with `mods/` or `mods\`,
   `0x90dbc4`–`0x90dd20`;
4. `<game root>\usermaps\<map>\` when a map argument is given, string
   `0x12169d8`, `0x90de30`.

Subfolders per pass (`0x90f3ec`–`0x90f5b4`): pass 0 `scripts/`, pass 1
`scripts/zm/` (`zm` or `mp` from a session flag, `0x90f3a0`), pass 2
`scripts/zm/<mapname>/` (skipped when the map name is empty, `0x90f3f8`).
Each directory is listed non-recursively as `<dir>*<ext>` (`scrcustom_scanDir`
`0x90e478`–`0x90e4ac`, wildcard `0x1216a18` = `*`), where `<ext>` is `.gsc` for
the server VM and `.csc` for the client VM (`scrcustom_ext` `0x90c600`).

After the directories of a pass, `scrcustom_scanZones` (`0x90eb90`) adds
ScriptParseTree assets of loaded zones whose name starts with the same
`scripts/...` prefix (`DB_GetAllXAssetOfType_FastFile` at `0x90ec7c`), unless a
loose file of the same canonical name was already taken (`scrcustom_isLoaded`
at `0x90ef14`). So in `scripts/` folders a loose file beats a zone copy.

Priority between roots: the first root that provides a canonical name wins; a
later duplicate logs `%s %s: skipped, %s already loaded from %s`
(`0x1216a48`, branch `0x90e7a0`). **The game root comes first**, so a file in
`scripts/zm/` of the game root shadows a same-named file in `mods/<mod>/scripts/zm/`.

Runtime confirmation (both logs): our files load as
`[mods] loaded C:\t6zm\scripts\zm\_savequit_adapters.gsc as scripts/zm/_savequit_adapters (main no, init no)`;
DLC5 files as `[mods] loaded C:\t6zm\mods\DLC5\scripts\zm\zzz_dlc5_aifixes.gsc ... (main yes, init yes)`
(`t6requiem_log-1255.txt:6122`).

#### D.1.2 Who compiles, and what is refused

Per file, after reading it (`scrcustom_scanDir`):

- If the first 8 bytes are the GSC object magic `80 47 53 43 0d 0a 00 06`
  (`\x80GSC\r\n\0\x06`, compared by `scrcustom_isGscObj` `0x90c670` against
  `0x1216750`), the file is used as is (`0x90e8e0` → `0x90ea3c`).
- Otherwise it is treated as source. If the global hook
  `g_scrCustomCompile_NotRetail` (`0x19b4d98`) is null, the file is refused with
  `this is GSC source, not a compiled script. Compile it first: gsc-tool -m comp -g t6 -s pc %s`
  (`0x1216a98`, emitted at `0x90e934`). If the hook exists it is called
  (`blr x5` at `0x90e994`); on failure: `GSC source that did not compile (see the
  [scripts] lines)` (`0x1216b00`); on success the compiled buffer replaces the
  source (`0x90ea14`–`0x90ea28`).
- The hook is always installed in 2.3: static constructor
  `CScript_InstallHook` (`0x1037810`) stores `CScript_CompileHook` (`0x103779c`)
  through GOT `0x195a2bc` (relocation → `0x19b4d98`).

Compile chain: `CScript_CompileHook` → `Content_CompileScriptSource`
(`0x10371d0`) → `CScript_CompileJobs` (`0x1036cb4`) → `CScript_FixSource`
(`0x1036e2c`, source pre-pass) → `NX_GscCompile` (`0x1036eec`) →
`nxh_gsc_compile` (`0x1189810`), i.e. a call out of the guest into the Android
host. The host side is `libt6gsc.so` / `libt6host.so`, version string
`t6gsc 1 (gsc-tool 6dc1aa3712b8b0bfda23afa304846383c18153d1, t6 pc)` (inventory
§4.2). `git ls-remote https://github.com/xensik/gsc-tool` (this run) maps
`6dc1aa37…` to `refs/tags/1.6.2^{}`: **the device compiler is gsc-tool 1.6.2**,
the same release as our PC toolchain (`research/tooling.md`: 1.6.2.364). Target
bytecode: T6 PC (`t6 pc`); no T7 string exists (inventory §4.2).

Include search path handed to the compiler (`0x1036d8c`, format `0x17b0380`
`%s\raw\n%s%s%s\n%s\n`): `<root>\raw`, `<root>\<fs_game>\`, `<root>`.

Output: the compiled object is post-processed (`CScript_IsObject` `0x1036f3c`,
`CScript_PatchName` `0x1036f84`). A failed compile logs
`[scripts] %s: NOT compiled (left as source; scripts using it will not link)`
(`0x17b03a8`, `0x1037078`).

Dead code, not the Android path: `CScript_FindTool` (`gsc-tool.exe` candidates),
`CScript_Hash` (uses the string `gsc-tool 1.6.2 t6 pc / fixups 4`),
`CScript_WriteFile`, `CScript_ReportToolErrors` have **no callers**
(`callers.txt`). These are the PC build's external-tool route.

Compile cache (runtime): `libt6host.so` string `/script_cache` (offset 951475,
inventory dump); the phone has `script_cache/t6gsc/<16 hex>.t6gc` files whose
header is `T6GC1\n\n` followed by a regular GSC object (`80 47 53 43…`,
`head -c 64 | xxd` on `bb951c2985e3221e.t6gc`). The log shows hits:
`[nx-host] gsc_compile scripts/zm/zzz_dlc5_aifixes.gsc: 4383 bytes (cached), 1 ms`
(`t6requiem_log-1255.txt:5963`).

#### D.1.3 Uncompiled scripts inside FF zones

`Content_BeginZoneScripts` (`0x1037698`, called from `DB_LoadXFile` at
`0x103afd4`) installs `CScript_OnTreeLoaded` (`0x10375ac`, function pointer at
`0x10376f0`) for the zone being loaded. For each ScriptParseTree:
`CScript_IsSource` (`0x1037150`) is true when the buffer is non-empty, at most
4 MiB and its first byte is not `0x80`; such trees are compiled with the same
`Content_CompileScriptSource` and the asset buffer is swapped
(`0x1037654`–`0x1037668`). `Content_EndZoneScripts` (`0x1037704`) prints
`[scripts] zone %s: %d of %d source script(s) compiled` (`0x17b04c8`).

Guard on stock gametype scripts: `CScript_KeepGameGametypeScript` (`0x103736c`)
looks at trees of zones `mod`, `mod_load`, `mod_patch` under
`maps/mp/gametypes_zm/`; if the mod's copy does not contain `rungametypemain`
while the game's does, the mod's copy is renamed `mod_replaced/%s` and the game's
is kept (`0x17b0470`).

So an FF (`mod.ff`) may now carry GSC **source** text; it is compiled at zone
load.

#### D.1.4 Loose replacement of stock scripts (not only `scripts/`)

`ghidra_find_script_asset` (`0x905d68`), the lookup behind
`Scr_LoadScriptInternal`, tries in order: the collected custom scripts
(`Scr_CustomScripts_FindAsset`, `0x905e60`), a loose file
(`Scr_CustomScripts_FindFileAsset`, `0x905e80`), then the zone
(`DB_FindXAssetHeader`, `0x905eac`).

`Scr_CustomScripts_FindFileAsset` (`0x911864`) calls `scrcustom_roots` with
`includeBase=0` (`0x911a9c`): roots are `raw\`, `mods\<fs_game>\`,
`usermaps\<map>\` (not the bare game root). A loose `<root>\maps\mp\...\x.gsc`
replaces the zone script (`[mods] %s: replaced by ...`, `0x12171c8`/`0x12171d8`);
if no loose file exists and the zone lacks the asset, the FS search path is
tried (`"search path"`, `0x1217120`, `scrfile_readSearchPath` `0x911d84`). Source
files are compiled through the same hook (`source text and no compiler is
installed` / `did not compile` at `0x911e88`/`0x911e98`).

Runtime proof (third-party, 2.3, this phone):
`[nx-host] gsc_compile maps/mp/zombies/_zm_turned.gsc: 13037 bytes (cached), 1 ms`
then `[mods] maps/mp/zombies/_zm_turned.gsc: replaced by C:\t6zm\mods\DLC5\maps\mp\zombies\_zm_turned.gsc (13068 bytes)`
(`t6requiem_log-1255.txt:5912-5913`), same for `zmeat.gsc`,
`_zm_game_module_meat_utility.gsc`, `_zm_game_module_utility.gsc`,
`_zm_game_module_meat.gsc`.

#### D.1.5 Mixing source and compiled

Possible, per file: the source/compiled decision is made per file in
`scrcustom_scanDir` (§1.2) and per tree in `CScript_OnTreeLoaded` (§1.3). Not
possible for the same canonical name in two forms: the first root wins (§1.1).
Linking is per file: a script whose import does not resolve is dropped alone
(`%s %s: NOT loaded: %s`, `0x1216c38`, `0x90f6a0`) and the others still load.

#### D.1.6 What it changes for us

- Our current build (compiled `.gsc` in `<root>\scripts\zm\`) is untouched by
  2.3: compiled objects skip the compiler (§1.2). Measured: the cheese run loaded
  `60 of 61 script(s)` and restored round, points, weapons and perks
  (`evidence-cheese-resume.md`).
- Shipping source on Android would work with the same compiler release we use on
  PC, but gives no runtime stability gain. Its only gain is editing on the phone
  without a PC rebuild. PC Plutonium acceptance of the same source files is a
  separate question (out of scope here).
- Correction to the card's premise: our mod is **not** packed in `mod.ff` /
  `mod.iwd` on the phone; it is loose compiled files in `<root>\scripts\zm\`
  (log above).

### D.2 Textures via `images/`

#### D.2.1 Three separate mechanisms

**A. Per-image override at image load** — `Image_LoadFromFileInternal`
(`0x10757a4`), called by `R_DelayLoadImage` (`0xb0e110`, itself driven by
`DB_LoadDelayedImages`) and by `Content_BuildMaterial` (`0x1035668`):

1. `Image_HasModOverride` (`0x1074764`): only when `fs_game` is set, opens
   `images/<image name>.iwi` through the FS search path (prefix symbol
   `___C__07BPPBCINE_images_1__AA_` = `"images/"` at `0x1c142b0`, ext `0x17cd140`
   `.iwi`); on success logs `[client] image override: %s (mod %s)` (`0x17cd150`)
   and the normal file read below picks it up.
2. Otherwise `Image_LoadFromExeImages_NotRetail` (`0x1074fcc`): reads
   `<game root>\images\<name>.iwi` (`0x17cd3b8`) then `<game root>\raw\images\<name>.iwi`
   (`0x17cd3d0`), validates the header (`ERROR: image '%s' is not a usable IW image`),
   loads it and logs `[client] image override: %s` (`0x17cd418`). The folders are
   announced once: `[client] image overrides from images\` (runtime log line 970
   of the cheese run).
3. Else IPak (`Image_LoadFromIPak`), else FS `images/<name>.iwi`, else
   `<usermap>/images/<name>.iwi` (`0x17cd568`, `0x1075958`).

Format: IWI, version checked (`ERROR: image '%s' is version %i but should be
version %i`; IPak path says `version 27`, inventory §5.3). The override needs a
`GfxImage` that **already exists** (the function receives `GfxImage*` and uses
its name at `+0x48`). It does not create images or materials.

**B. Menu-zone image replacement at frontend init** —
`IPak_ApplyCustomMenuImages` (`0x107488c`, called from
`CL_Client_InitFrontendXAssets_desc` at `0x1029378`): takes `images/*.iwi`, keeps
only names whose `GfxImage` exists (`DB_FindXAssetEntry` `0x1074a44`), belongs to a
zone named `menu` (`0x17cd178`, else `belongs to zone '%s', which is not a menu
zone, skipped`), is a loaded 2D image, is IWI v27 and has the same dimensions,
then overwrites the pixels (`[menu.ff] ...` lines, `0x17cd188`–`0x17cd320`).

**C. Missing frontend materials built from mod images** —
`Content_MaterialOverride` (`0x103575c`), installed by
`Content_InstallMaterialOverride` (`0x1035c94`) into
`g_materialOverride_NotRetail` (`0x1a07274`), is called first by
`DB_FindXAssetHeader` for asset type 6 (material) (`0x9649d4`–`0x964a0c`). It
returns null (normal lookup) unless **all** of these hold
(`0x1035768`–`0x103590c`):

- the material name starts with `menu_` (`0x17b0150`) or `loadscreen_`
  (`0x17b0158`);
- main thread; a mod is active (`Content_GetModName` non-empty) and has frontend
  tables (`Content_HasFrontendTables`);
- fewer than 64 materials built so far, name shorter than 64 chars, the stock
  material is missing (`DB_IsXAssetDefault`).

It then matches one of the active mod's images (`mods\<mod>\images\*.iwi` and
images inside `mods\<mod>\*.iwd`, `Content_ListModImages` `0x1034bc4`, fuzzy
word match `Content_MatchImage` `0x1034e70`) and clones a stock template material
(`Content_TemplateMaterial` `0x103522c`, e.g. a `zm_transit` menu material or
`white`) with that image (`[content] material %s built from the mod's image %s`,
`0x17b0248`). Runtime: `[content] mod zm_ccube_u_waw: 0 images for its missing
frontend materials` (cheese log line 1997).

#### D.2.2 Does it cover the perk HUD materials?

**No.** The HUD asks for materials named `specialty_*_zombies` (registered by
`ui_mp/t6/zombie/hudperkszombie.lua`, see `hud.md` (part D) on branch
`wt/t_3f15c488`). Mechanism C rejects them at the prefix test (`0x1035778`–
`0x103579c` → return null at `0x1035804`). Mechanisms A and B only repaint an
existing `GfxImage`; on a map whose zones carry no `specialty_*` image/material
there is nothing to repaint. A loose `images/specialty_quickrevive_zombies.iwi`
therefore cannot make the icon appear on a converted map. It could only change
the look of the icon on a map that already ships it.

#### D.2.3 A caveat about the "missing material" log lines

In **both** 2.3 logs, every `Error: Could not load material "specialty_..."`
line is printed **before the map's zones are even queued**:

| Log | last `specialty_quickrevive_zombies` error | map zone queued |
|---|---|---|
| cheese (`zm_ccube_u_waw`) | 28.305 s (line 3459) | 30.030 s `Adding fastfile 'zm_ccube_u_waw'` (line 3681) |
| DLC5 on **stock** `zm_transit` | 33.867 s (line 3641) | 35.544 s `Adding fastfile 'zm_transit'` (line 3873) |

The same errors appear on stock TranZit, whose zone is known to contain those
materials (`hud.md` §D.3). These lines are frontend/lobby
registrations and **do not prove** that the converted map lacks the materials.
The in-game missing icon on the cheese map is real (user observation), but its
cause is still unproven by logs. This weakens the "PROVED: not in the converted
map bundle" claim of `hud.md` §D.3 (flagged to that card).

### D.3 A real menu (LUI)

#### D.3.1 Lua module resolution order

`hksL_loadfile_FastFile` (`0x105c0a8`, used by `hks_loader_Lua` and
`LUI_luaL_loadfile_desc`) tries, in this order (branches `0x105c100`–`0x105c21c`):

1. `hks_readModLuaFile` (`0x105b9a8`, name lowercased) →
   `HKS_Seam_ReadModLuaFile_NotRetail` (`0x104e518`): when `fs_game` is set,
   `FS_FOpenFileRead(<name>)` (mod folder / search path); if not found, or
   `fs_game` empty, `<game root>\raw\<name>` (`HKS_Seam_ReadRawLuaFile`,
   format `0x17b1c78` `%s\raw\%s`). Logged as `from the mod's files or raw\
   (compiled)` when the first byte is `0x1b`, else `(source)` (`0x105c248`).
2. `hks_findPatchLuaFile` (`0x105bc28`): the port's own built-in patches
   ("System Link patch over the zone's copy").
3. `hks_findLuaRawFile`: the zone's rawfile.
4. `hks_findOriginalLuaRawFile` (`0x105baa4`): a name ending in `OG.lua` returns
   the zone's original of the stripped name (Plutonium "OG" convention; checks
   `O`,`G` before `.lua` at `0x105bb4c`/`0x105bb6c`). Generic, any module.
5. `hks_findBuiltinLuaFile`: modules that exist only in the port.

Search pattern `ui_mp/?.lua; ui/?.lua;` (`0x17cbe68`, `luaopen_package`
`0x105d358`).

Consequence: **a mod or `raw\` file wins over everything**, including the port's
patches. Source Lua is accepted: the port's own patches are Lua source text
embedded in the ELF (`lua-patch-table.txt`, table at `0x18c4548`), e.g.
`ui_mp/t6/zombie/basezombie.lua` → source starting `require("T6.Zombie.BaseZombieOG")`.

#### D.3.2 Modules the port patches (do not override these)

From the table at `0x18c4548` (`lua-patch-table.txt`): `ui/t6/options.lua`,
`ui_mp/t6/mainmenu.lua`, `ui/t6/menus/serverbrowserpopup.lua`,
`ui/t6/menus/privatelocalgamelobby.lua`, `ui_mp/t6/zombie/basezombie.lua`,
`ui_mp/t6/zombie/gameglobezombie.lua`, `ui_mp/t6/zombie/selectstartloczombie.lua`,
`ui_mp/t6/hud/loading.lua`, `ui_mp/t6/hud/scorebottomleft.lua`,
`ui_mp/t6/menus/caccamomenu.lua`, `ui/t6/menus/systeminfomenu.lua`,
`ui/t6/unboundmods.lua`, `ui/t6/modernmenu.lua`, `ui/t6/mods.lua`,
`ui/t6/t6rsystemlink.lua`. A mod file with one of these names disables the
port's patch for that module (order of §3.1).

#### D.3.3 Runtime proof that loose source LUI works on 2.3

The DLC5 mod on this phone ships three loose source Lua files in
`mods/DLC5/` (pulled read-only):

| file | sha256 | log line |
|---|---|---|
| `ui_mp/t6/hud/scoreboard.lua` (in-game HUD) | `1476cf50…6bbe` | `ui_mp/T6/HUD/ScoreBoard.lua from the mod's files or raw\ (source)` (`t6requiem_log-1255.txt:1610-1612`, again 33.6 s, 35.2 s) |
| `ui/t6/mainlobby.lua` (frontend) | `5a464b91…77b4` | `ui/T6/MainLobby.lua ... (source)` (line 1969) |
| `ui_mp/t6/menus/privategamelobby_project.lua` | `e990d235…409f` | line 2022 |

`mainlobby.lua` is a full replacement that adds DLC5 menus; `scoreboard.lua`
uses `registerEventHandler`, `RegisterMaterial`, `require("T6.Zombie.ScoreboardCraftablesZombie")`.
Its header notes a native crash ("text width of a NULL string" after
`setText(nil)`) fixed locally: LUI mistakes can crash the engine, not just log.

#### D.3.4 GSC ↔ LUI channels present in 2.3

- GSC → LUI: builtin `luinotifyevent` (`GScr_LUINotifyEvent` `0x7948a8`;
  arguments must be istrings or integers, string at inventory `zm` 19063552);
  client side `CG_ParseLUINotify_ClientHook` (`0x10281c0`, called from
  `CG_DeployServerCommand` `0x5d4b3c`) raises a LUI event named after the
  notify on the controller's root, with `controller` and a `data` int table
  (`LUI_BeginEvent` `0x10282f0`); only `open_ingame_menu` gets special handling.
- LUI → GSC: `Engine.SendMenuResponse` is implemented
  (`LUI_CoD_LuaCall_SendMenuResponse` `0x10a756c`, registered in
  `LUI_CoD_RegisterFunctions+0xe24`). It queues `cmd mr %i %i %s` only when the
  menu name matches a **script-menu configstring** (`0x17d8438` / `0x17d8498`),
  i.e. a menu precached by GSC; the server side is `Cmd_MenuResponse_f`
  (`0xa260e0`), which raises `menuresponse` for scripts.
- Shared state: `Engine.SetDvar`/`DvarGetString` LuaCalls exist
  (`LUI_CoD_LuaCall_SetDvar` `0x107c564`, `LUI_Cod_LuaCall_DvarGetString`
  `0x1077bd0`); GSC has `setclientdvar` (scrpluto builtin list, inventory §5.1).

#### D.3.5 Verdict

A real LUI panel is **feasible on Android 2.3**: ship a source Lua file in
`<root>/raw/` (works with or without a map mod, since `raw\` is the fallback of
step 1), wrap an unpatched stock module with its `...OG` original, listen to a
`luinotifyevent` from our GSC, answer through `Engine.SendMenuResponse` against
a menu name precached by GSC. Nothing of this has been run with our code yet.
Costs and risks are in §5.

### D.4 Stability

#### D.4.1 Safer than before (or unchanged)

- Compiled scripts take the exact same path (magic check, §1.2); our v7 build ran
  on 2.3 (cheese run, 60/61 loaded, resume OK). The save payload format is not
  touched by the loader.
- Failures are per file and logged by name (`NOT loaded: %s`, `did not compile`,
  `skipped, already loaded`), not silent.
- `replacefunc` is explicit and guarded (`scrpluto_replaceFunc` `0x910284`):
  optional 3rd argument = priority (default -1, `0x9102d8`–`0x9102f8`); a second
  detour of the same function replaces the first only with a strictly higher
  priority or the same replacement (`0x910500`–`0x910518`), else
  `ignored: already detoured with priority %d`; self-detours and non-script
  targets are refused.
- Stock `rungametypemain` scripts are protected from a mod copy that drops it
  (§1.3).

#### D.4.2 More fragile, measured

- **Hard cap of 64 custom scripts per VM.** The script set is `0xac04` bytes per
  VM with 688-byte entries and a count at `+0xac00` (`0x90e450`, `0x90e578`);
  `scrcustom_scanDir` refuses entry 65 (`cmp w0, #0x3f` at `0x90e518`, message
  `%s more than %d scripts; ignoring %s%s` with `64` at `0x90e540`). The count is
  shared by all roots and passes, and the game root is scanned first.
  Runtime, 2.3, this phone, DLC5 on TranZit: `[mods] more than 64 scripts;
  ignoring C:\t6zm\mods\DLC5\scripts\zm\zzz_dlc5_extras.gsc` and 14 more DLC5
  files (`t6requiem_log-1255.txt:5966-5994`), then `64 autoexec script(s) found`
  and `63 of 64 script(s) loaded` (lines 5996, 6128). Our 61 files in
  `<root>\scripts\zm\` took 61 of the 64 slots. **Installing Save & Quit
  currently breaks the DLC5 mod** (wunderwaffe, perma-perks, Moon scripts, ...).
- **A file that references a map-specific script fails to link on other maps.**
  `zzz_sq_replacefunc.gsc: NOT loaded: unresolved maps/mp/zm_nuked_perks::turn_perks_on`
  on `zm_ccube_u_waw` (cheese log 5466) and on `zm_transit` (DLC5 log 6120).
  Map-specific files belong in `scripts/zm/<mapname>/` (pass 2 loads them only on
  that map, §1.1).
- **Name collisions across roots**: same canonical name in the game root and in a
  mod → the game root copy wins silently except for one `skipped` line.
- **Loose stock-script replacement by other mods** (§1.4): any mod can replace a
  stock script we call into (DLC5 already replaces five `maps/mp/...` scripts).
  Our stock-function assumptions can change under a mod without our code
  changing.
- **LUI overrides beat the port's patches** (§3.1); and Lua errors can crash the
  engine (§3.3).
- **Native addresses move between port builds**: e.g. `scrcustom_load` is
  `0x90f260` in 2.3, where `RECON.md` §7b cites `0x90a2e4` for the earlier
  build. Any native-address patch would break per release; data, GSC and Lua
  routes keyed by names are the stable ones.
- Custom scripts are disabled when `net_matchmaking_playlist` is set
  (`%s custom scripts disabled for matchmaking`, `0x1216bc8`). Solo is not
  affected.

### D.5 Opportunities for the mod, ranked

| # | Opportunity | Gain | Cost | Risk | Verdict |
|---|---|---|---|---|---|
| 1 | **Free the 64-script cap**: keep 1–2 autoexec entry files in `scripts/zm/`, move the ~54 helpers to a non-scanned subfolder (e.g. `raw/scripts/zm/sq/`) reached by `#include`; move map-specific probes to `scripts/zm/<map>/`; drop probe files (`zzz_sq_*`) from release deploys | High: coexistence with DLC5 and other mods; ends the "breaks DLC5" regression | Medium: include paths, build, deploy, installer | Medium: include resolution from a subfolder is inferred from §1.4, not yet run; PC Plutonium layout parity unproven | **Do first** (experiment 2) |
| 2 | **Perk icons on converted maps via `images/`** | — | — | — | **Not possible** (§2.2). Only possible fixes: ship real `image`+`material` assets in the map's zones (converter side), or a LUI fallback (row 4) |
| 3 | **Uncompiled scripts** | Low: edit on phone without a PC build; same gsc-tool 1.6.2 | Low | Low on Android; PC parity unknown | **Usable, not needed**. Keep compiled files for releases; source only for device-side debugging |
| 4 | **LUI perk-icon fallback** in an override of `ui_mp/t6/zombie/hudperkszombie.lua` (not port-patched) wrapping `...OG`, drawing a label/colored tile when the map lacks the icon | Medium: readable perk HUD on every converted map | Medium | Medium: crash risk (§3.3), detection of "material missing" in Lua unproven, PC parity unknown | After experiment 1 confirms stock maps draw icons |
| 5 | **Real LUI Save & Quit panel** (in-game), GSC drives it via `luinotifyevent`, answers via `Engine.SendMenuResponse` | High UX: real focus/input, no dvar+text hacks | High | High: two-way channel untested with our code, precachemenu requirement, port patch collisions, crash risk | **Feasible**, gate on experiment 3 |
| 6 | Frontend "Continue saved game" entry in a LUI menu | Medium | High | High: the main menu is port-patched (§3.2); overriding it drops the port's patch; DLC5 already overrides `ui/t6/mainlobby.lua` and its mod file shadows a `raw\` copy | Defer |
| 7 | `menu_*` materials built from mod images (mechanism C) for our own panel art | Low | Medium | Needs an active map mod with frontend tables; images must sit in that map's mod folder | Not worth it |

### D.6 Next three experiments

1. **Stock-map perk icon check (field test for elo, no code change).**
   Launch **Nuketown, solo, with no map mod active**; buy any perk; screenshot
   the perk strip (`frame-perk-stock.png`); then
   ```sh
   adb -s 192.168.1.134:40805 pull /sdcard/Emu/pluto_t6_full_game/t6requiem_log.txt nuked-perk.log
   awk "/Adding fastfile 'zm_nuked'/{m=1} m && /Could not load material \"specialty/" nuked-perk.log | wc -l
   ```
   Expected: icon visible and `0` errors **after** the map zone is queued (errors
   before that line are frontend noise, §2.3). If the icon is missing on a stock
   map, the HUD/material path is broken port-wide and rows 2/4 change.
2. **Script-cap relocation probe (device + PC, planned test card).** Deploy three
   compiled files: `scripts/zm/zzz_sqcap_entry.gsc` (autoexec, `#include
   scripts\zm\sq\_sqcap_a; #include scripts\zm\sq\_sqcap_b;`, sets dvar
   `sq_cap_probe` from functions of both), `raw/scripts/zm/sq/_sqcap_a.gsc`,
   `scripts/zm/sq/_sqcap_b.gsc`. Read `t6requiem_log.txt` and
   `players/config_zm.cfg`. Expected: entry `loaded ... (main yes ...)`; for
   `_sqcap_a` a line `[mods] scripts/zm/sq/_sqcap_a.gsc: in no zone, loaded from
   the C:\t6zm\raw\...`; `_sqcap_b` either loaded through the search path or
   `unresolved` (decides which folder to use); the `N autoexec script(s) found`
   count grows by 1, not 3. Repeat on PC Plutonium with the same layout under
   `storage/t6`.
3. **LUI round-trip probe (device).** Put a source file
   `/sdcard/Emu/pluto_t6_full_game/raw/ui_mp/t6/zombie/hudperkszombie.lua` that
   does `require("T6.Zombie.HudPerksZombieOG")`, prints a marker and registers a
   handler for event `sq_probe` that calls
   `Engine.SendMenuResponse(controller, "sq_probe_menu", "pong")`; a GSC probe
   does `precachemenu("sq_probe_menu")`, sends `self luinotifyevent(&"sq_probe", 1, 42)`
   after spawn and waits on `menuresponse`. Expected log lines:
   `ui_mp/T6/Zombie/HudPerksZombie.lua from the mod's files or raw\ (source)`,
   `[client] CG_ParseLUINotify event=sq_probe index=... params=1`,
   `[client] SendMenuResponse matched configstring index %d; queuing mr`, and the
   GSC side receiving `pong`; perk icons still drawn on Nuketown (the OG wrap
   works). A `did not match a script-menu configstring` line means the precache
   step is wrong.

### Unverified

- Whether a helper in a non-scanned subfolder of the **game root**
  (`scripts/zm/sq/`) is found through the FS search path; `raw\` subfolders are in
  the loose-file roots (§1.4), the bare game root is not (`includeBase=0`).
- What `CScript_FixSource` ("fixups 4") changes in source before compiling, and
  what `CScript_AllowDevCalls` / `CScript_PatchName` patch in the object. Only
  their call sites were read.
- Whether on-device compilation of a source file that `#include`s stock scripts
  (e.g. `maps\mp\zombies\_zm_utility`) resolves without the stock sources; the
  DLC5 sources do compile (log), but their include lists were not inspected.
- Exact `R_DelayLoadImage` population: which `GfxImage`s go through
  `Image_LoadFromFileInternal` (file/IPak-backed) versus images whose pixels are
  inside the FF; only the call graph was read.
- Whether a material that failed in the frontend is re-resolved once the map zone
  loads (§2.3), and therefore what really causes the missing icon on the cheese
  map.
- The exact LUI module name/case for `hudperkszombie` in `require` form and
  whether the OG lookup is case-insensitive.
- `precachemenu` behaviour for a name with no menu asset on this build (needed
  for `SendMenuResponse`).
- PC Plutonium parity for loose source Lua in `raw\` and for subfolder includes.
- The size of the detour table (`scrdetour_table` `0x19ca5b0`, `too many detours`).

## Part E: T6Requiem Beta 2.3 APK — factual inventory


Task `t_6e9ce4f1`. This file is a cited inventory of the installed T6Requiem
Beta 2.3 build. It answers none of the analysis questions of card `t_4a3775fa`
(uncompiled scripts, `/images/` textures, LUI menu, stability); it only
collects the facts those questions need, each with file + offset.

Every string below was extracted from the build 2.3 pulled during this run.
Nothing is carried over from a previous note. Where a claim is not proven by
this run's artifacts, it is in [Unverified](#7-unverified).

**First 3 commands for the analysis card (detail in §8):**

```bash
# 1 — script load/compile path anchors (Q1)
nm -nC <EVIDENCE>/t6requiem-2.3-apk/extracted/assets/guest/t6zm_guest.elf \
  | sort > <EVIDENCE>/t6requiem-2.3-apk/greps/nm-zm.txt
grep -nE 'Scr_BeginLoadScripts|CScript_Compile|Content_Compile|AutoExec|Detour|ReplaceFunc' \
  <EVIDENCE>/t6requiem-2.3-apk/greps/nm-zm.txt

# 2 — image/material resolution anchors (Q2)
grep -nE 'image override|built from the mod|menu\.ff|images' \
  <EVIDENCE>/t6requiem-2.3-apk/greps/ctx-zm-images2.txt \
  <EVIDENCE>/t6requiem-2.3-apk/greps/ctx-zm-images-tool.txt

# 3 — LUI/Lua loader anchors (Q3)
grep -nE 'from the mod|ui_mp/\?\.lua|LuaFile|LUI' \
  <EVIDENCE>/t6requiem-2.3-apk/greps/ctx-zm-luapath.txt
```

### E.0 Method and evidence paths

Commands used (and nothing else): `adb` (`pm path`, `dumpsys package`, `pull`,
read-only), `unzip -l` / `unzip -o`, `sha256sum`, `strings -t d`, `readelf -hW`,
`nm -D --defined-only`, `grep`, `awk`. No decompilation, no gameplay read, no
write to the phone, the game root, or `mod/`.

Extraction root (outside the repo, disposable):

```
<EVIDENCE>/t6requiem-2.3-apk/
  base.apk                  pulled APK (do not commit)
  apk-sha256.txt            digest of base.apk
  apk-listing.txt           full `unzip -l` listing (100 files)
  so-sha256.txt             sha256 of every .so/.elf
  extracted/                unzipped APK (do not commit)
  strings/<key>.strings.txt full `strings -t d` dump per binary (21 dumps)
  greps/<category>.txt      per-category hits: "<file>:<offset> <string>"
  greps/ctx-zm-*.txt        quoted loader context windows (see §5)
  greps/nm-t6gsc.txt        `nm -D --defined-only` of libt6gsc.so (2392 symbols)
  greps/nm-t6host.txt       `nm -D --defined-only` of libt6host.so (4367 symbols)
  gen_tables.py             regenerates the tables below from the dumps
```

Offsets are decimal byte offsets into the extracted file (`strings -t d`). File
keys used in tables:

| key | file in `extracted/` |
|---|---|
| `zm` | `assets/guest/t6zm_guest.elf` |
| `mp` | `assets/guest/t6mp_guest.elf` |
| `t6gsc` | `lib/arm64-v8a/libt6gsc.so` |
| `t6host` | `lib/arm64-v8a/libt6host.so` |
| `t6android` | `lib/arm64-v8a/libt6android.so` |
| `sdl` | `lib/arm64-v8a/libSDL3.so` |
| `libcxx` | `lib/arm64-v8a/libc++_shared.so` |
| `hookimpl` | `lib/arm64-v8a/libhook_impl.so` |
| `dxvk-*` | `assets/dxvk/{legacy-1.9.2,upstream-3.1.1}/libdxvk_*.so` |
| `dex1` / `dex2` / `dex3` | `classes.dex` / `classes2.dex` / `classes3.dex` |
| `arsc` | `resources.arsc` |

Coverage rule for strings: the narrow categories (§4.1–4.2, §4.5–4.6) are
tabulated **per hit**. Four broad patterns (`compile`, `lua`, `material`,
`image` — 1000+ hits each, including DXVK/SDL engine noise) are given as
per-file counts plus loader-relevant subsets quoted in §5; their full per-hit
dumps stay on disk at `greps/<category>.txt` with the paths above.

Note on quoted strings from `dex*` and `arsc`: string pools prefix entries with
length bytes that `strings` glues to the text when printable (verified: the
string `update: launcher atualizado para Beta 2.3; reaberto` is exactly 51
bytes and appears as `3update: ...`, `3` = 0x33 = 51). Leading punctuation in
those quotes is an encoding artifact, not part of the string.

### E.1 Binary identity

| field | value | command |
|---|---|---|
| device | `192.168.1.134:40805` | `adb devices` |
| package | `com.t6requiem.bo2arm` | `adb -s 192.168.1.134:40805 shell pm path com.t6requiem.bo2arm` |
| APK path | `/data/app/~~rDsHOkfQ6Et2qT5ye6W_iQ==/com.t6requiem.bo2arm-05JPiqfK8ORRD8qA56wFYw==/base.apk` | same |
| versionName | `Beta 2.3` | `adb ... shell dumpsys package com.t6requiem.bo2arm` |
| versionCode | `27` (minSdk 26, targetSdk 35) | same |
| lastUpdateTime | `2026-11-10 12:03:07` | same |
| firstInstallTime | `2026-10-26 14:05:47` | same |
| APK size | 38 460 943 bytes | `ls -la base.apk` |
| APK sha256 | `a434d2f6fe7c48ad57c5341689f797190cbb4edb6f8d0b3d86aa681db0e1f1b9` | `sha256sum base.apk` |
| zip content | 100 files, 106 656 180 bytes uncompressed | `unzip -l base.apk` |

### E.2 Native libraries (sha256 + size)

`sha256sum` + `ls -la` over `extracted/`, full dump `so-sha256.txt`:

| file | size (B) | sha256 |
|---|---|---|
| `lib/arm64-v8a/libt6host.so` | 3 460 640 | `9dc5e0cc939769b0026163b3e49a1ad63ac9e9f75a6524b765cfe9e81617096c` |
| `lib/arm64-v8a/libt6gsc.so` | 1 610 656 | `67929578b4f05751383cddc692e4ce35017ffe55faa8d757ef2a3b137c7765f5` |
| `lib/arm64-v8a/libt6android.so` | 85 608 | `5b22762953360b91104904b67c9141097bd6d8d490c3fa6f8f744b40bf969333` |
| `lib/arm64-v8a/libhook_impl.so` | 55 736 | `3b1d7dbb5fe0d260e3f34d6785ae9fc5dba341a7cd9c09aa64385311e1c693ae` |
| `lib/arm64-v8a/libmain_hook.so` | 4 528 | `24295c202a2ba356b12cc3cb56d6ee64aab1174cd51ddfa49945da8c675b2ad2` |
| `lib/arm64-v8a/libfile_redirect_hook.so` | 4 248 | `3e73b378a4bd209e92153e113d3291184617f5aa1fd51f798bbcd5f8f201d154` |
| `lib/arm64-v8a/libgsl_alloc_hook.so` | 4 688 | `796c49b75802f199e8215a9ab00fba132f5a8470f57f8769334bcc84df5bf9e2` |
| `lib/arm64-v8a/libSDL3.so` | 3 666 072 | `59fc31aca505944118fc29a45675974723f2ee4b79c0727bdc65b76cb3d4dc16` |
| `lib/arm64-v8a/libdxvk_d3d11.so` | 6 875 544 | `7e5a7cf5ddd7019e48a007a099cf3c33fa08fb1eb0424b1dc42a783912659cb3` |
| `lib/arm64-v8a/libdxvk_dxgi.so` | 4 475 896 | `5e336abb74da90359ecbca60a02aff1e38997efb7e5506e3ee1e61625655ae9d` |
| `lib/arm64-v8a/libc++_shared.so` | 1 292 896 | `92ee8da641b969254cc8723f64aa115d36c8ffa87115e38bc9cb89e3eefee839` |
| `assets/dxvk/upstream-3.1.1/libdxvk_d3d11.so` | 7 910 200 | `fda07cff80705745b95be620bbc33847d30dc40a8944fbf5a8f6fd8d8d6ff18d` |
| `assets/dxvk/upstream-3.1.1/libdxvk_dxgi.so` | 5 110 168 | `be3fa6a313a929133e1f3b30a496148810e64281dd6e97e6575e2ce9f0367acd` |
| `assets/dxvk/legacy-1.9.2/libdxvk_d3d11.so` | 1 981 208 | `1f7aab23541d54c66d8358cdbc922351da69e16b5516519ae3821469a17106d6` |
| `assets/dxvk/legacy-1.9.2/libdxvk_dxgi.so` | 965 528 | `8997e0d3091368d08f0a279a478b2da3b710d3d8cda1c8867118955ae080f967` |
| `assets/guest/t6zm_guest.elf` | 32 592 620 | `ea0004e48e55d75da037fd951726faf648a9a595f61ae3a8b05a84447ed0eeba` |
| `assets/guest/t6mp_guest.elf` | 32 570 196 | `9df79c3f2ccd93d20ed6a16014546f23db4a0ef0575d60b82d9a07a5b7ebf3b4` |

All `.so` are ELF64 AArch64 (`readelf -hW` on the five small hook libs; the
same command was not re-run on the big ones this run).

#### E.2.1 Exported symbols (nm -D --defined-only)

- `libt6gsc.so` — 2392 defined dynamic symbols. JNI surface:
  `Java_org_wiiucoop_bo2android_T6Gsc_nativeCacheTrim`, `..._nativeCancel`,
  `..._nativeCompile`, `..._nativeDecompile`, `..._nativeFreeCancel`,
  `..._nativeNewCancel`, `..._nativeVersion`. C API: `t6gsc_cache_trim`,
  `t6gsc_compile`, `t6gsc_decompile`, `t6gsc_result_free`, `t6gsc_version`.
  2117 symbols are in the `xsk::` namespace (`xsk::arc::expr/stmt/decl::*`,
  `xsk::arc::decompiler::*`, `xsk::utils::reader/writer`) — the gsc-tool
  library code. Dump: `greps/nm-t6gsc.txt`.
- `libt6host.so` — 4367 defined dynamic symbols (full dump
  `greps/nm-t6host.txt`); contains `gsc_compile` related strings (§4.2).
- `libt6android.so` — `ANativeActivity_onCreate`, `t6_android_log`,
  `_ZN9t6android17resolve_game_pathERKNSt6__ndk112basic_stringIc...`,
  `t6android::InputState`, `t6android::HostState`.
- `libfile_redirect_hook.so` — exports `fopen`. `libmain_hook.so` —
  `android_dlopen_ext`, `android_load_sphal_library`. `libhook_impl.so` —
  `hook_fopen`, `hook_android_dlopen_ext`, `elf_soname_patch`,
  `linkernsbypass_*`, `init_gsl`. `libgsl_alloc_hook.so` —
  `gsl_memory_alloc_pure[_64]`, `gsl_memory_free_pure`.

### E.3 Embedded doc/config files

From the full listing (`apk-listing.txt`, 100 files): there is **no** `res/raw`,
**no** `*.md`, `*.txt`, `*.json`, no changelog or readme file in the APK. The
only doc/config files are:

- `assets/guest/guest_images.properties` (226 B) — full content:

  ```
  # t6PackageGuestImages: <asset>=<size>,<sha256>
  t6zm_guest.elf=32592620,ea0004e48e55d75da037fd951726faf648a9a595f61ae3a8b05a84447ed0eeba
  t6mp_guest.elf=32570196,9df79c3f2ccd93d20ed6a16014546f23db4a0ef0575d60b82d9a07a5b7ebf3b4
  ```

  The size+sha256 pairs match the values computed in §2 (verified).
- `META-INF/com/android/build/gradle/app-metadata.properties` (56 B):

  ```
  appMetadataVersion=1.1
  androidGradlePluginVersion=8.7.3
  ```

### E.4 String inventory

Produced with `strings -t d <file> > strings/<key>.strings.txt` (21 dumps),
then `grep -i -E -H '<pattern>' strings/*.strings.txt > greps/<category>.txt`.

#### E.4.1 Script folders (`scripts/`, `mods/`, `.gsc`, `gscbin`, `scriptdata`)

Pattern `scripts/` (substring, so it also catches `codescripts/`,
`clientscripts/`, `animscripts/`):

| file | offset | string |
|---|---|---|
| dex3 | 302830 | `#clientscripts/mp/t6gsc_selftest.csc` |
| mp | 18696184 | `codescripts/delete` |
| mp | 18696224 | `codescripts/struct` |
| mp | 18696296 | `clientscripts/mp/_callbacks` |
| mp | 18696672 | `clientscripts/mp/_dogs` |
| mp | 18696752 | `clientscripts/mp/_fx` |
| mp | 18697032 | `clientscripts/mp/_footsteps` |
| mp | 18697176 | `clientscripts/mp/zombies/_callbacks` |
| mp | 18703064 | `aitype/clientscripts/%s` |
| mp | 18801240 | `maps/mp/animscripts/%s` |
| mp | 18801472 | `clientscripts/mp/zombies/_callbacks` |
| mp | 18801512 | `clientscripts/mp/_callbacks` |
| mp | 18850104 | `maps/mp/animscripts/zm_scripted` |
| mp | 18850776 | `maps/mp/animscripts/%s` |
| mp | 18858152 | `maps/mp/animscripts/traverse/%s` |
| mp | 18948872 | `scripts/` |
| mp | 19048192 | `codescripts/delete` |
| mp | 19048304 | `codescripts/struct` |
| mp | 19888213 | `common_scripts/default` |
| mp | 19903183 | `aitype/clientscripts/%s` |
| mp | 20024865 | `maps/mp/animscripts/zm_scripted` |
| mp | 20027745 | `maps/mp/animscripts/traverse/%s` |
| mp | 24203119 | `aitype/clientscripts/%s` |
| mp | 24263913 | `common_scripts/default` |
| mp | 24375394 | `maps/mp/animscripts/traverse/%s` |
| mp | 24375426 | `maps/mp/animscripts/zm_scripted` |
| mp | 26547123 | `common_scripts/utility` |
| mp | 26596017 | `common_scripts/utility` |
| mp | 26652232 | `clientscripts/mp/` |
| mp | 26652256 | `clientscripts/mp/_callbacks` |
| mp | 26652288 | `clientscripts/mp/_dogs` |
| mp | 26652312 | `clientscripts/mp/_footsteps` |
| mp | 26652344 | `clientscripts/mp/_fx` |
| mp | 26652368 | `clientscripts/mp/zombies/_callbacks` |
| mp | 26652448 | `codescripts/delete` |
| mp | 26652472 | `codescripts/struct` |
| mp | 26656832 | `maps/mp/animscripts/%s` |
| zm | 18714680 | `codescripts/delete` |
| zm | 18714720 | `codescripts/struct` |
| zm | 18714792 | `clientscripts/mp/_callbacks` |
| zm | 18715168 | `clientscripts/mp/_dogs` |
| zm | 18715248 | `clientscripts/mp/_fx` |
| zm | 18715528 | `clientscripts/mp/_footsteps` |
| zm | 18715672 | `clientscripts/mp/zombies/_callbacks` |
| zm | 18721560 | `aitype/clientscripts/%s` |
| zm | 18819736 | `maps/mp/animscripts/%s` |
| zm | 18819968 | `clientscripts/mp/zombies/_callbacks` |
| zm | 18820008 | `clientscripts/mp/_callbacks` |
| zm | 18868600 | `maps/mp/animscripts/zm_scripted` |
| zm | 18869272 | `maps/mp/animscripts/%s` |
| zm | 18876648 | `maps/mp/animscripts/traverse/%s` |
| zm | 18967368 | `scripts/` |
| zm | 19066688 | `codescripts/delete` |
| zm | 19066800 | `codescripts/struct` |
| zm | 19906709 | `common_scripts/default` |
| zm | 19921679 | `aitype/clientscripts/%s` |
| zm | 20043361 | `maps/mp/animscripts/zm_scripted` |
| zm | 20046241 | `maps/mp/animscripts/traverse/%s` |
| zm | 24221615 | `aitype/clientscripts/%s` |
| zm | 24282409 | `common_scripts/default` |
| zm | 24393890 | `maps/mp/animscripts/traverse/%s` |
| zm | 24393922 | `maps/mp/animscripts/zm_scripted` |
| zm | 26566771 | `common_scripts/utility` |
| zm | 26615665 | `common_scripts/utility` |
| zm | 26671880 | `clientscripts/mp/` |
| zm | 26671904 | `clientscripts/mp/_callbacks` |
| zm | 26671936 | `clientscripts/mp/_dogs` |
| zm | 26671960 | `clientscripts/mp/_footsteps` |
| zm | 26671992 | `clientscripts/mp/_fx` |
| zm | 26672016 | `clientscripts/mp/zombies/_callbacks` |
| zm | 26672096 | `codescripts/delete` |
| zm | 26672120 | `codescripts/struct` |
| zm | 26676480 | `maps/mp/animscripts/%s` |

*73 hits. Source dump: `<EVIDENCE>/t6requiem-2.3-apk/greps/scripts_dir.txt`.*

Pattern `.gsc`:

| file | offset | string |
|---|---|---|
| arsc | 8502 | `Compila e descompila scripts .gsc (servidor) e .csc (cliente) para o PC do Black Ops II (gsc-tool, t6 pc). Pasta de scripts: compila todos, com os .gsh da pasta como cabe` |
| arsc | 21388 | `Compiles and decompiles .gsc (server) and .csc (client) scripts for Black Ops II PC (gsc-tool, t6 pc). Scripts folder: compiles all of them, with the .gsh files in it as headers, and writes them to compiled/ in the same folder. Compiling loads nothing into the game.` |
| arsc | 34248 | `&Mengompilasi dan mendekompilasi skrip .gsc (server) dan .csc (klien) untuk Black Ops II PC (gsc-tool, t6 pc). Folder skrip: mengompilasi semuanya, dengan file .gsh di dalamnya sebagai header, dan menyimpannya di compiled/ dalam folder yang sama. Mengompilasi tidak memuat apa pun ke dalam game.` |
| arsc | 42032 | `compile les scripts .gsc (serveur) et .csc (client) pour Black Ops II PC (gsc-tool, t6 pc). Dossier de scripts : les compile tous, avec ses fichiers .gsh comme en-t` |
| arsc | 52444 | `Compila y descompila scripts .gsc (servidor) y .csc (cliente) para Black Ops II PC (gsc-tool, t6 pc). Carpeta de scripts: los compila todos, con sus archivos .gsh como cabeceras, y los guarda en compiled/ en la misma carpeta. Compilar no carga nada en el juego.` |
| dex3 | 258964 | `.gsc` |
| dex3 | 300244 | `bad.gsc` |
| dex3 | 302045 | `cancelled.gsc` |
| dex3 | 307198 | `	empty.gsc` |
| dex3 | 307251 | `end.gsc` |
| dex3 | 312660 | `hdr.gsc` |
| dex3 | 326699 | `maps/mp/t6gsc_selftest.gsc` |
| dex3 | 336261 | `script.gsc` |
| mp | 18945544 | `maps/mp/gametypes/_globallogic.gsc` |
| mp | 18945584 | `maps/mp/gametypes_zm/_globallogic.gsc` |
| mp | 18947872 | `.gsc` |
| mp | 25239720 | `.gsc` |
| mp | 26583558 | `maps/mp/gametypes/_globallogic.gsc` |
| mp | 26625546 | `maps/mp/gametypes_zm/_globallogic.gsc` |
| t6gsc | 528302 | `.gsc` |
| t6host | 907012 | `.gsc` |
| zm | 18964040 | `maps/mp/gametypes/_globallogic.gsc` |
| zm | 18964080 | `maps/mp/gametypes_zm/_globallogic.gsc` |
| zm | 18966368 | `.gsc` |
| zm | 24837328 | `.gsc` |
| zm | 25260880 | `.gsc` |
| zm | 26603206 | `maps/mp/gametypes/_globallogic.gsc` |
| zm | 26645194 | `maps/mp/gametypes_zm/_globallogic.gsc` |

*28 hits. Source dump: `<EVIDENCE>/t6requiem-2.3-apk/greps/gsc_ext.txt`.*

Pattern `gscbin` and `.gscbin`: **0 hits** in all 21 dumps.

Pattern `scriptdata`: 78 hits (39 unique × `zm`/`mp`), **all** are mangled
symbol names containing `animScriptData` (e.g. the `_ZZ16BG_ParseCommandsPPcP16animScriptItem_tP16animScriptData_tENKUlvE*_clEv`
family, plus `ghidra_detail::reg_capture` variants). There is **no**
`scriptdata/` path string (pattern `scriptdata/`: 0 hits). Full dump:
`greps/scriptdata.txt`.

Pattern `mods/`:

| file | offset | string |
|---|---|---|
| dex3 | 259997 | `o encontrei zone/, main/, players/, mods/ nem os execut` |
| mp | 18829096 | `Game data directory. Must be "" or a sub directory of 'mods/'.` |
| mp | 18947880 | `[mods/csc]` |
| mp | 20282529 | `Game data directory. Must be "" or a sub directory of 'mods/'.` |
| mp | 24792816 | `+set fs_game mods/` |
| mp | 24816576 | `%s +set fs_game mods/%s` |
| mp | 25220688 | `[index] this lobby runs the mod %s; players without it download it from %smods/%s/` |
| mp | 25240120 | `GET %smods/%s/%s HTTP/1.1` |
| mp | 25240240 | `GET %smods/%s/%s HTTP/1.1` |
| zm | 18847592 | `Game data directory. Must be "" or a sub directory of 'mods/'.` |
| zm | 18966376 | `[mods/csc]` |
| zm | 20301025 | `Game data directory. Must be "" or a sub directory of 'mods/'.` |
| zm | 24811312 | `+set fs_game mods/` |
| zm | 24835512 | `%s +set fs_game mods/%s` |
| zm | 25241840 | `[index] this lobby runs the mod %s; players without it download it from %smods/%s/` |
| zm | 25261280 | `GET %smods/%s/%s HTTP/1.1` |
| zm | 25261400 | `GET %smods/%s/%s HTTP/1.1` |

*17 hits. Source dump: `<EVIDENCE>/t6requiem-2.3-apk/greps/mods_dir.txt`.*

Additional loader strings (paths/priorities, quoted in context §5.1 and §5.5):
`%sscripts\%s%s%s%s` (`zm` 18967032), `raw\` (`zm` 18966984), `usermaps\`
(`zm` 18967000), `scripts/` (`zm` 18967368), `modload.txt` (`zm` 25260888),
`mod.json` (`zm` 25260904), `gscobj` file checks, `autoexec`:

`gscobj`:

| file | offset | string |
|---|---|---|
| mp | 18946848 | `Invalid gscobj file header for '%s'` |
| mp | 18947120 | `Invalid gscobj gdb file header for '%s'` |
| mp | 20079211 | `Invalid gscobj file header for '%s'` |
| mp | 20113177 | `Invalid gscobj gdb file header for '%s'` |
| mp | 23934207 | `Invalid gscobj file header for '%s'` |
| mp | 23934244 | `Invalid gscobj gdb file header for '%s'` |
| mp | 30691578 | `___C__0CJ_KHAMNFFP_Invalid_5gscobj_5gdb_5file_5header_5f_` |
| mp | 31892201 | `___C__0CF_NNPJDDPM_Invalid_5gscobj_5file_5header_5for_5_8_` |
| zm | 18965344 | `Invalid gscobj file header for '%s'` |
| zm | 18965616 | `Invalid gscobj gdb file header for '%s'` |
| zm | 20097707 | `Invalid gscobj file header for '%s'` |
| zm | 20131673 | `Invalid gscobj gdb file header for '%s'` |
| zm | 23952703 | `Invalid gscobj file header for '%s'` |
| zm | 23952740 | `Invalid gscobj gdb file header for '%s'` |
| zm | 30714004 | `___C__0CJ_KHAMNFFP_Invalid_5gscobj_5gdb_5file_5header_5f_` |
| zm | 31914627 | `___C__0CF_NNPJDDPM_Invalid_5gscobj_5file_5header_5for_5_8_` |

*16 hits. Source dump: `<EVIDENCE>/t6requiem-2.3-apk/greps/gscobj.txt`.*

`autoexec`:

| file | offset | string |
|---|---|---|
| mp | 18949064 | `%s %d autoexec script(s) found for %s / %s` |
| mp | 29793623 | `_Z21Scr_AutoExecFunctionsi` |
| t6gsc | 466211 | `autoexec ` |
| t6gsc | 507256 | `autoexec` |
| t6host | 787665 | `autoexec ` |
| t6host | 865747 | `autoexec` |
| zm | 18967560 | `%s %d autoexec script(s) found for %s / %s` |
| zm | 29814951 | `_Z21Scr_AutoExecFunctionsi` |

*8 hits. Source dump: `<EVIDENCE>/t6requiem-2.3-apk/greps/autoexec.txt`.*

`modload.txt` / `mod.json`:

| file | offset | string |
|---|---|---|
| mp | 24816880 | `%s\mods\%s\mod.json` |
| mp | 24816920 | `  [no mod.json]` |
| mp | 24817216 | `%s\mods\%s\modload.txt` |
| mp | 24817240 | `modload.txt exceeds the 4096-byte frontend limit` |
| mp | 24817296 | `Could not read modload.txt` |
| mp | 24817328 | `modload.txt contains a NUL byte` |
| mp | 24839597 | `            block(detail,0,50,408,18,wrap("Add a mod folder containing modload.txt to "..(function() local ok,v=pcall(UIExpression and UIExpression.DvarString,nil,"t6r_modspath") if ok and type(v)=="string" and v~="" then return v end return "<game folder>/mods" end)()..", then refresh.",408,18))` |
| mp | 25239728 | `modload.txt` |
| mp | 25239744 | `mod.json` |
| zm | 24835816 | `%s\mods\%s\mod.json` |
| zm | 24835856 | `  [no mod.json]` |
| zm | 24836152 | `%s\mods\%s\modload.txt` |
| zm | 24836176 | `modload.txt exceeds the 4096-byte frontend limit` |
| zm | 24836232 | `Could not read modload.txt` |
| zm | 24836264 | `modload.txt contains a NUL byte` |
| zm | 24859541 | `            block(detail,0,50,408,18,wrap("Add a mod folder containing modload.txt to "..(function() local ok,v=pcall(UIExpression and UIExpression.DvarString,nil,"t6r_modspath") if ok and type(v)=="string" and v~="" then return v end return "<game folder>/mods" end)()..", then refresh.",408,18))` |
| zm | 25260888 | `modload.txt` |
| zm | 25260904 | `mod.json` |

*18 hits. Source dump: `<EVIDENCE>/t6requiem-2.3-apk/greps/modload.txt`.*

#### E.4.2 Compilation (`compile`, `gsc-tool`, `bytecode`, T6/T7)

Pattern `compile` (substring, includes `decompile`, `DxbcCompiler`):
1224 hits. Per file: `t6host` 532, `t6gsc` 240, `zm` 96, `mp` 96,
`libdxvk_d3d11.so` 55, `dxvk-d3d11-legacy` 55, `dex3` 47,
`dxvk-d3d11-311` 36, `arsc` 25, `dxvk-dxgi-311` 21, `dex1` 6,
`dxvk-dxgi-legacy` 4, `libdxvk_dxgi.so` 4, `dex2` 4, `sdl` 3. Full dump:
`greps/compile.txt`. The loader-relevant subset is quoted in §5.1/§5.2; the
`t6gsc`/`t6host` version and bytecode strings are in the tables below.

Pattern `gsc-tool|gsc_tool`:

| file | offset | string |
|---|---|---|
| arsc | 8502 | `Compila e descompila scripts .gsc (servidor) e .csc (cliente) para o PC do Black Ops II (gsc-tool, t6 pc). Pasta de scripts: compila todos, com os .gsh da pasta como cabe` |
| arsc | 18140 | `  res/layout/activity_gsc_tool.xml` |
| arsc | 21388 | `Compiles and decompiles .gsc (server) and .csc (client) scripts for Black Ops II PC (gsc-tool, t6 pc). Scripts folder: compiles all of them, with the .gsh files in it as headers, and writes them to compiled/ in the same folder. Compiling loads nothing into the game.` |
| arsc | 34248 | `&Mengompilasi dan mendekompilasi skrip .gsc (server) dan .csc (klien) untuk Black Ops II PC (gsc-tool, t6 pc). Folder skrip: mengompilasi semuanya, dengan file .gsh di dalamnya sebagai header, dan menyimpannya di compiled/ dalam folder yang sama. Mengompilasi tidak memuat apa pun ke dalam game.` |
| arsc | 42032 | `compile les scripts .gsc (serveur) et .csc (client) pour Black Ops II PC (gsc-tool, t6 pc). Dossier de scripts : les compile tous, avec ses fichiers .gsh comme en-t` |
| arsc | 52444 | `Compila y descompila scripts .gsc (servidor) y .csc (cliente) para Black Ops II PC (gsc-tool, t6 pc). Carpeta de scripts: los compila todos, con sus archivos .gsh como cabeceras, y los guarda en compiled/ en la misma carpeta. Compilar no carga nada en el juego.` |
| arsc | 68372 | `row_gsc_tool` |
| arsc | 70310 | `activity_gsc_tool` |
| dex1 | 9549 | `activity_gsc_tool` |
| dex1 | 14866 | `row_gsc_tool` |
| dex3 | 297964 | `activity_gsc_tool` |
| dex3 | 335463 | `row_gsc_tool` |
| mp | 18948696 | `%s %s: this is GSC source, not a compiled script. Compile it first: gsc-tool -m comp -g t6 -s pc %s` |
| mp | 24818848 | `gsc-tool 1.6.2 t6 pc / fixups 4` |
| mp | 24818904 | `%s\gsc-tool.exe` |
| mp | 24818920 | `%s\tools\gsc-tool.exe` |
| mp | 24818944 | `%s\tools\gsc-tool\gsc-tool.exe` |
| mp | 24818976 | `%s\..\..\tools\gsc-tool\gsc-tool.exe` |
| mp | 24819048 | `[scripts] gsc-tool: %s` |
| t6gsc | 484864 | `t6gsc 1 (gsc-tool 6dc1aa3712b8b0bfda23afa304846383c18153d1, t6 pc)` |
| t6gsc | 541714 | `// Generated by https://github.com/xensik/gsc-tool` |
| t6host | 823792 | `t6gsc 1 (gsc-tool 6dc1aa3712b8b0bfda23afa304846383c18153d1, t6 pc)` |
| t6host | 932791 | `// Generated by https://github.com/xensik/gsc-tool` |
| zm | 18967192 | `%s %s: this is GSC source, not a compiled script. Compile it first: gsc-tool -m comp -g t6 -s pc %s` |
| zm | 24838800 | `gsc-tool 1.6.2 t6 pc / fixups 4` |
| zm | 24838856 | `%s\gsc-tool.exe` |
| zm | 24838872 | `%s\tools\gsc-tool.exe` |
| zm | 24838896 | `%s\tools\gsc-tool\gsc-tool.exe` |
| zm | 24838928 | `%s\..\..\tools\gsc-tool\gsc-tool.exe` |
| zm | 24839000 | `[scripts] gsc-tool: %s` |

*30 hits. Source dump: `<EVIDENCE>/t6requiem-2.3-apk/greps/gsctool.txt`.*

Pattern `bytecode`:

| file | offset | string |
|---|---|---|
| dex3 | 262480 | `ERROR_BYTECODE` |
| dex3 | 301720 | `bytecode` |
| dex3 | 336658 | ` self-test junk bytecode: status ` |
| mp | 24824728 | `Attempting to load bytecode in shared mode into non-shared lua_State.` |
| mp | 24824800 | `Only inplace/referenced bytecode may be loaded into non-shared lua_State.` |
| mp | 24935584 | `bytecode sharing modes are not transcribed` |
| mp | 24935872 | `Attempting to load non-ref bytecode in BYTECODE_REFERENCED mode.` |
| mp | 24935944 | `Attempting to load ref bytecode in non-referenced mode.` |
| mp | 24936000 | `Attempting to load inplace bytecode dumped with wrong endianess.` |
| mp | 24936072 | `Header mismatch when loading bytecode.` |
| mp | 29303147 | `_ZL17hks_readConstantsP17HksBytecodeReaderP8HksProto` |
| mp | 30098907 | `_ZL16hks_readFunctionP17HksBytecodeReaderP8HksProtoP9HksString` |
| mp | 30098970 | `_ZL13hks_readDebugP17HksBytecodeReaderP13HksProtoDebugP9HksString` |
| mp | 30240714 | `hks_BytecodeReader_readBytecode` |
| mp | 32049908 | `_ZL26hks_readBytecode_protectedP9lua_StatePvS1_S1_` |
| t6gsc | 481600 | `not t6 pc bytecode: header offset {} is {:#x}, past the end ({:#x} bytes); a console (big endian) script?` |
| t6gsc | 513094 | `not t6 bytecode (no \x80GSC header)` |
| t6gsc | 534983 | `the file is already compiled (t6 bytecode)` |
| t6gsc | 541496 | `not t6 pc bytecode (version byte)` |
| t6gsc | 548318 | `no bytecode` |
| t6host | 816892 | `not t6 pc bytecode: header offset {} is {:#x}, past the end ({:#x} bytes); a console (big endian) script?` |
| t6host | 877537 | `not t6 bytecode (no \x80GSC header)` |
| t6host | 919366 | `the file is already compiled (t6 bytecode)` |
| t6host | 932590 | `not t6 pc bytecode (version byte)` |
| zm | 24844672 | `Attempting to load bytecode in shared mode into non-shared lua_State.` |
| zm | 24844744 | `Only inplace/referenced bytecode may be loaded into non-shared lua_State.` |
| zm | 24955528 | `bytecode sharing modes are not transcribed` |
| zm | 24955816 | `Attempting to load non-ref bytecode in BYTECODE_REFERENCED mode.` |
| zm | 24955888 | `Attempting to load ref bytecode in non-referenced mode.` |
| zm | 24955944 | `Attempting to load inplace bytecode dumped with wrong endianess.` |
| zm | 24956016 | `Header mismatch when loading bytecode.` |
| zm | 29324206 | `_ZL17hks_readConstantsP17HksBytecodeReaderP8HksProto` |
| zm | 30120476 | `_ZL16hks_readFunctionP17HksBytecodeReaderP8HksProtoP9HksString` |
| zm | 30120539 | `_ZL13hks_readDebugP17HksBytecodeReaderP13HksProtoDebugP9HksString` |
| zm | 30262757 | `hks_BytecodeReader_readBytecode` |
| zm | 32072334 | `_ZL26hks_readBytecode_protectedP9lua_StatePvS1_S1_` |

*36 hits. Source dump: `<EVIDENCE>/t6requiem-2.3-apk/greps/bytecode.txt`.*

Compiler identity strings (T6/T7 question):

| file | offset | string |
|---|---|---|
| zm | 24838800 | `gsc-tool 1.6.2 t6 pc / fixups 4` |
| mp | 24818848 | `gsc-tool 1.6.2 t6 pc / fixups 4` |
| t6gsc | 484864 | `t6gsc 1 (gsc-tool 6dc1aa3712b8b0bfda23afa304846383c18153d1, t6 pc)` |
| t6host | 823792 | `t6gsc 1 (gsc-tool 6dc1aa3712b8b0bfda23afa304846383c18153d1, t6 pc)` |
| t6gsc | 541714 | `// Generated by https://github.com/xensik/gsc-tool` |
| t6host | 932791 | `// Generated by https://github.com/xensik/gsc-tool` |
| zm | 18966408 | `not a compiled T6 GSC object` |
| t6gsc | 541496 | `not t6 pc bytecode (version byte)` |
| t6gsc | 513094 | `not t6 bytecode (no \x80GSC header)` |
| t6gsc | 481600 | `not t6 pc bytecode: header offset {} is {:#x}, past the end ({:#x} bytes); a console (big endian) script?` |
| t6gsc | 534983 | `the file is already compiled (t6 bytecode)` |
| t6host | 919366 | `the file is already compiled (t6 bytecode)` |
| t6host | 924420 | `gsc_compile` |
| t6host | 932498 | `gsc_compile: request 0x%08x is outside the guest window` |

T7 as a standalone word (`(^|[^A-Za-z])t7([^A-Za-z]|$)`): only binary noise
(`T7{x`, `T7;*`, `zo!T7`) in DXVK/twins; **no** T7 version or bytecode string.

UI strings of the on-device GSC tool (`arsc` string pool):

| file | offset | string |
|---|---|---|
| arsc | 21312 | `%%Compile and decompile GSC/CSC scripts` |
| arsc | 21354 | `Compile file` |
| arsc | 21369 | `Compile folder` |
| arsc | 21388 | `Compiles and decompiles .gsc (server) and .csc (client) scripts for Black Ops II PC (gsc-tool, t6 pc). Scripts folder: compiles all of them, with the .gsh files in it as headers, and writes them to compiled/ in the same folder. Compiling loads nothing into the game.` |
| arsc | 42032 | `compile les scripts .gsc (serveur) et .csc (client) pour Black Ops II PC (gsc-tool, t6 pc). Dossier de scripts : les compile tous, avec ses fichiers .gsh comme en-têtes, et les enregistre dans compiled/ dans le même dossier. Compiler ne charge rien dans le jeu.` |
| arsc | 25307 | `Recompiled multiplayer client` |
| arsc | 25339 | `Recompiled zombies client` |
| arsc | 67505 | `button_gsc_compile_file` |
| arsc | 67531 | `button_gsc_compile_folder` |
| arsc | 72912 | `gsc_compile_file` |
| arsc | 72931 | `gsc_compile_folder` |
| dex3 | 297964 | `activity_gsc_tool` |
| dex3 | 335463 | `row_gsc_tool` |
| dex1 | 9549 | `activity_gsc_tool` |
| dex1 | 14866 | `row_gsc_tool` |

Java classes around it (`dex3` type list): `GscToolActivity`, `T6Gsc`,
`T6GscCompiler` (`$Doc`, `$Entry`, `$Job`, `$Listener`, `$Progress`),
`T6GscResult`, `T6SourceState` (hash map string at `dex3` 348005). The FR/PT/ES/ID
translations at `arsc` 8502, 34248, 52444, 42296–42366 are the same
description (see `greps/gsctool.txt` and `greps/compile.txt`).

#### E.4.3 Textures and materials (`images/`, `.iwi`, `material`, `image`, `rawfile`)

Pattern `images/`:

| file | offset | string |
|---|---|---|
| mp | 19710636 | `images/` |
| mp | 24350949 | `images/` |
| mp | 24818400 | `images/` |
| mp | 24937376 | `images/` |
| mp | 24938376 | `%s/images/%s.iwi` |
| zm | 19729132 | `images/` |
| zm | 24369445 | `images/` |
| zm | 24838304 | `images/` |
| zm | 24957312 | `images/` |
| zm | 24958312 | `%s/images/%s.iwi` |

*10 hits. Source dump: `<EVIDENCE>/t6requiem-2.3-apk/greps/images_dir.txt`.*

Pattern `.iwi`:

| file | offset | string |
|---|---|---|
| mp | 19702225 | `.iwi` |
| mp | 24818392 | `.iwi` |
| mp | 24818432 | `%s\mods\%s\images\*.iwi` |
| mp | 24937312 | `.iwi` |
| mp | 24937944 | `%s\images\%s.iwi` |
| mp | 24937968 | `%s\raw\images\%s.iwi` |
| mp | 24938376 | `%s/images/%s.iwi` |
| zm | 19720721 | `.iwi` |
| zm | 24838296 | `.iwi` |
| zm | 24838312 | `%s\mods\%s\images\*.iwi` |
| zm | 24957248 | `.iwi` |
| zm | 24957880 | `%s\images\%s.iwi` |
| zm | 24957904 | `%s\raw\images\%s.iwi` |
| zm | 24958312 | `%s/images/%s.iwi` |

*14 hits. Source dump: `<EVIDENCE>/t6requiem-2.3-apk/greps/iwi.txt`.*

Pattern `rawfile`:

| file | offset | string |
|---|---|---|
| mp | 18771440 | `R_Cinematic_Open '%s' failed: couldn't find rawfile in db.` |
| mp | 19711620 | `rawfile` |
| mp | 20263066 | `R_Cinematic_Open '%s' failed: couldn't find rawfile in db.` |
| mp | 24011154 | `R_Cinematic_Open '%s' failed: couldn't find rawfile in db.` |
| mp | 24443277 | `rawfile` |
| mp | 28498873 | `_Z15Mark_RawFilePtrv` |
| mp | 28498894 | `_Z15Load_RawFilePtrv` |
| mp | 28541193 | `_Z12Load_RawFilev` |
| mp | 29198699 | `varRawFilePtr` |
| mp | 29362777 | `_ZL17hks_RawFileReaderP9lua_StatePvPm` |
| mp | 29371915 | `g_RawFilePool` |
| mp | 30060163 | `_ZL26hks_findOriginalLuaRawFilePKcPi` |
| mp | 30060200 | `_ZL18hks_findLuaRawFilePKcPi` |
| mp | 30213807 | `varRawFile` |
| mp | 30213818 | `HKS_Seam_FindLuaRawFile` |
| mp | 30213842 | `_ZL24CL_Com_ConfigureChecksumP7RawFile` |
| mp | 31408293 | `___C__07EGFFFLJB_rawfile__AA_` |
| mp | 32175310 | `_Z14ghidra_bitcastIP7RawFile12XAssetHeaderET_RKT0_` |
| mp | 32192439 | `_Z14ghidra_bitcastI12XAssetHeaderP7RawFileET_RKT0_` |
| zm | 18789936 | `R_Cinematic_Open '%s' failed: couldn't find rawfile in db.` |
| zm | 19730116 | `rawfile` |
| zm | 20281562 | `R_Cinematic_Open '%s' failed: couldn't find rawfile in db.` |
| zm | 24029650 | `R_Cinematic_Open '%s' failed: couldn't find rawfile in db.` |
| zm | 24461773 | `rawfile` |
| zm | 28519544 | `_Z15Mark_RawFilePtrv` |
| zm | 28519565 | `_Z15Load_RawFilePtrv` |
| zm | 28561837 | `_Z12Load_RawFilev` |
| zm | 29219758 | `varRawFilePtr` |
| zm | 29384024 | `_ZL17hks_RawFileReaderP9lua_StatePvPm` |
| zm | 29393162 | `g_RawFilePool` |
| zm | 30081732 | `_ZL26hks_findOriginalLuaRawFilePKcPi` |
| zm | 30081769 | `_ZL18hks_findLuaRawFilePKcPi` |
| zm | 30235690 | `varRawFile` |
| zm | 30235701 | `HKS_Seam_FindLuaRawFile` |
| zm | 30235725 | `_ZL24CL_Com_ConfigureChecksumP7RawFile` |
| zm | 31430719 | `___C__07EGFFFLJB_rawfile__AA_` |
| zm | 32197736 | `_Z14ghidra_bitcastIP7RawFile12XAssetHeaderET_RKT0_` |
| zm | 32214865 | `_Z14ghidra_bitcastI12XAssetHeaderP7RawFileET_RKT0_` |

*38 hits. Source dump: `<EVIDENCE>/t6requiem-2.3-apk/greps/rawfile.txt`.*

Pattern `material`: 1276 hits (`zm` 632, `mp` 632, `t6host` 7, `t6gsc` 5).
Pattern `image` (word): 1035 hits (`zm` 262, `mp` 262, DXVK/SDL 513,
`t6host` 56, `dex3` 2). Full dumps `greps/material.txt`, `greps/image_word.txt`.
The material-resolution strings are quoted in §5.2 (`[content] material %s
built from the mod's image %s`, `[menu.ff] ...`, `[client] image override`).

Perk/HUD names: pattern `specialty` → 464 hits (`zm`/`mp` + a few dvar
descriptions). Unique base names found (each also appears in mangled symbol
variants, e.g. `specialty_armorvest__...`):

`specialty_additionalprimaryweapon`, `specialty_armorpiercing`,
`specialty_armorvest`, `specialty_bulletaccuracy`, `specialty_bulletdamage`,
`specialty_bulletflinch`, `specialty_bulletpenetration`, `specialty_deadshot`,
`specialty_delayexplosive`, `specialty_detectexplosive`,
`specialty_disarmexplosive`, `specialty_earnmoremomentum`,
`specialty_explosivedamage`, `specialty_extraammo`, `specialty_fallheight`,
`specialty_fastads`, `specialty_fastequipmentuse`, `specialty_fastladderclimb`,
`specialty_fastmantle`, `specialty_fastmeleerecovery`, `specialty_fastreload`,
`specialty_fasttoss`, `specialty_fastweaponswitch`, `specialty_finalstand`,
`specialty_fireproof`, `specialty_flakjacket`, `specialty_flashprotection`,
`specialty_gpsjammer`, `specialty_grenadepulldeath`, `specialty_healthregen`,
`specialty_holdbreath`, `specialty_immunecounteruav`, `specialty_immuneemp`,
`specialty_immunemms`, `specialty_immunenvthermal`,
`specialty_immunerangefinder`, `specialty_killstreak`,
`specialty_longersprint`, `specialty_loudenemies`, `specialty_marksman`,
`specialty_movefaster`, `specialty_nokillstreakreticle`,
`specialty_nomotionsensor`, `specialty_noname`, `specialty_nottargetedbyai`,
`specialty_nottargetedbyairsupport`, `specialty_nottargettedbysentry`,
`specialty_pin_back`, `specialty_pistoldeath`,
`specialty_proximityprotection`, `specialty_quickrevive`,
`specialty_quieter`, `specialty_reconnaissance`, `specialty_rof`,
`specialty_scavenger`, `specialty_shellshock`, `specialty_showenemyequipment`,
`specialty_showonradar`, `specialty_sprintrecovery`, `specialty_stalker`,
`specialty_stunprotection`, `specialty_twogrenades`,
`specialty_twoprimaries`, `specialty_unlimitedsprint`.

First 40 hits with offsets:

| file | offset | string |
|---|---|---|
| mp | 18642792 | `Set to true if the dogs should attack players with 'specialty_nottargetedbyai'` |
| mp | 18642896 | `Set to true if the blackbird should show players with 'specialty_gpsjammer'` |
| mp | 18643288 | `Minimum speed a player must be moving for gpsjammer to protect them from UAV sweeps.  Based on player speed used in g_speed (I believe this is units/sec).  If 0, player will always be protected from UAV sweeps with this specialty.` |
| mp | 18643552 | `Minimum distance a player must have moved in a time period for gpsjammer to protect them from UAV sweeps.  If 0, player will always be protected from UAV sweeps with this specialty.` |
| mp | 18644248 | `Minimum speed a player must be moving for nottargetedbyai to protect them from AI controlled killstreaks. If 0, player will always be protected from AI controlled killstreaks with this specialty.` |
| mp | 19729672 | `specialty` |
| mp | 19769503 | `specialty_noname` |
| mp | 19784492 | `specialty_fastads` |
| mp | 19791734 | `specialty_stalker` |
| mp | 19792616 | `specialty_quieter` |
| mp | 19799537 | `specialty_pin_back` |
| mp | 19804975 | `specialty_deadshot` |
| mp | 19805203 | `specialty_marksman` |
| mp | 19807977 | `specialty_fasttoss` |
| mp | 19816719 | `specialty_immuneemp` |
| mp | 19817659 | `specialty_scavenger` |
| mp | 19822399 | `specialty_extraammo` |
| mp | 19826339 | `specialty_gpsjammer` |
| mp | 19826479 | `specialty_armorvest` |
| mp | 19828259 | `specialty_immunemms` |
| mp | 19830659 | `specialty_fireproof` |
| mp | 19834370 | `specialty_killstreak` |
| mp | 19834412 | `specialty_flakjacket` |
| mp | 19834832 | `specialty_fallheight` |
| mp | 19836053 | `specialty_holdbreath` |
| mp | 19839035 | `specialty_fastreload` |
| mp | 19841366 | `specialty_finalstand` |
| mp | 19844501 | `specialty_shellshock` |
| mp | 19847297 | `specialty_fastmantle` |
| mp | 19853378 | `specialty_movefaster` |
| mp | 19856107 | `specialty_showonradar` |
| mp | 19858131 | `specialty_twogrenades` |
| mp | 19860133 | `specialty_quickrevive` |
| mp | 19862447 | `specialty_loudenemies` |
| mp | 19867421 | `specialty_pistoldeath` |
| mp | 19871429 | `specialty_healthregen` |
| mp | 19875853 | `specialty_longersprint` |
| mp | 19879329 | `specialty_bulletdamage` |
| mp | 19880365 | `specialty_bulletflinch` |
| mp | 19882367 | `specialty_twoprimaries` |

*464 hits total; first 40 shown. Full table: `<EVIDENCE>/t6requiem-2.3-apk/greps/specialty.txt` (unique names are listed in §4.3).*

Negative checks: `specialty<...>zombie` / `zombie<...>specialty` / `hudperk`:
**0 hits** in all 21 dumps.

#### E.4.4 `/sdcard` paths

- `/sdcard`: **0 hits**. `sdcard` (any case): **0 hits**.
- No literal game-root path (`pluto`, `/Emu`, `t6_full`, `games/`) in any dump
  (the `Emu|pluto|games.t6|storage` grep only returns DXVK Vulkan-feature
  noise and unrelated symbols).
- Path resolution surface that does exist: symbol
  `t6android::resolve_game_path` (`t6android`, §2.1); Java classes
  `T6GameData`, `T6FolderReader`, `T6TreeAccess`, `T6SafStore`, `T6Config`
  (`dex3` type list at offset 348005); string `EXTERNAL_STORAGE` (`dex3`
  262539); engine-side relative roots `raw\`, `usermaps\`, `%s\mods\%s`,
  `%s\zone\%s\`, `%s\images`, `%s\raw\images` (§5).

#### E.4.5 LUI/UI (`ui_mp`, `ui/`, `lua`, `rawfile`)

Pattern `ui_mp` (files, dirs and `lui_mp_*` symbols):

| file | offset | string |
|---|---|---|
| mp | 18758136 | `ui_mp/code.txt` |
| mp | 18777920 | `ui_mp/hud_hardcore.txt` |
| mp | 18777944 | `ui_mp/hud_spectator.txt` |
| mp | 18777968 | `ui_mp/hud.txt` |
| mp | 18777992 | `ui_mp/hud_zombies.txt` |
| mp | 18778016 | `ui_mp/hud_%s.txt` |
| mp | 18778040 | `ui_mp/hud_popups.txt` |
| mp | 18778064 | `ui_mp/hud_demo.txt` |
| mp | 18932240 | `ui_mp` |
| mp | 18943864 | `ui_mp` |
| mp | 19288632 | `ui_mp/` |
| mp | 19703956 | `ui_mp` |
| mp | 19709167 | `ui_mp/` |
| mp | 19810884 | `ui_mp/scriptmenus/` |
| mp | 20527904 | `ui_mp/code.txt` |
| mp | 24518375 | `ui_mp` |
| mp | 24518381 | `ui_mp/` |
| mp | 24518388 | `ui_mp/scriptmenus/` |
| mp | 24803320 | `ui_mp` |
| mp | 24931248 | `ui_mp/t6/mainmenu.lua` |
| mp | 24931352 | `ui_mp/t6/zombie/basezombie.lua` |
| mp | 24931384 | `ui_mp/t6/zombie/gameglobezombie.lua` |
| mp | 24931424 | `ui_mp/t6/zombie/selectstartloczombie.lua` |
| mp | 24931472 | `ui_mp/t6/hud/loading.lua` |
| mp | 24931504 | `ui_mp/t6/hud/scorebottomleft.lua` |
| mp | 24931544 | `ui_mp/t6/menus/caccamomenu.lua` |
| mp | 24932480 | `ui_mp/?.lua; ui/?.lua;` |
| mp | 25198760 | `ui_mp/t6/indexserverbrowser.lua` |
| mp | 25198824 | `ui_mp/t6/unboundpcserverlist.lua` |
| mp | 25214648 | `ui_mp/t6/nxcontrols.lua` |
| mp | 28455742 | `_ZL24lui_mp_expr_dvar_operandP20LUI_CoD_OperandStackPPK16LUI_CoD_DvarView` |
| mp | 28559255 | `_ZL31lui_mp_LiveElite_IsEnabled_descv` |
| mp | 29049117 | `_ZL34lui_mps_GetClassSetIndexState_descP10ddlState_t` |
| mp | 29049170 | `_ZL30lui_mps_GetClassSetsState_descP10ddlState_t` |
| mp | 29717118 | `_ZL34lui_mps_LiveEliteGetStatValue_descij` |
| mp | 29788458 | `_ZL27lui_mps_CopyToClassSet_desciPK7CACRootP10ddlState_ti` |
| mp | 29788516 | `_ZL29lui_mps_CopyFromClassSet_desciPK7CACRootP10ddlState_ti` |
| mp | 29836850 | `_ZL16lui_mp_expr_pushP20LUI_CoD_OperandStackii` |
| mp | 29851514 | `_ZL23lui_mps_GetCACRoot_descii` |
| mp | 29868446 | `_ZL17lui_mps_tointegerP9lua_Statei` |
| mp | 29868481 | `_ZL16lui_mp_tointegerP9lua_Statei` |
| mp | 29868690 | `_ZL16lui_mps_isnumberP9lua_Statei` |
| mp | 29869012 | `_ZL18lui_mp_pushbooleanP9lua_Statei` |
| mp | 29869481 | `_ZL11lui_mps_argP9lua_Statei` |
| mp | 29869510 | `_ZL10lui_mp_argP9lua_Statei` |
| mp | 29869868 | `_ZL16lui_mps_tostringP9lua_Statei` |
| mp | 29869902 | `_ZL15lui_mp_tostringP9lua_Statei` |
| mp | 29870442 | `_ZL19lui_mps_MTXArg_descP9lua_Statei` |
| mp | 29876811 | `_ZL34lui_mp_Party_IsRunningInParty_desci` |
| mp | 29877052 | `_ZL34lui_mp_BG_EmblemsIsAnyIconNew_desci` |
| mp | 29877093 | `_ZL27lui_mp_Party_AreWeHost_desci` |
| mp | 29877369 | `_ZL24lui_mps_SkipMTXItem_desci` |
| mp | 29877523 | `_ZL27lui_mp_Party_IsRunning_desci` |
| mp | 29877711 | `_ZL25lui_mps_MTXAvailable_desci` |
| mp | 29877907 | `_ZL32lui_mp_ReturnFalse_0042e800_desci` |
| mp | 30133884 | `_ZL18lui_mps_pushnumberP9lua_Statef` |
| mp | 30133920 | `_ZL17lui_mp_pushnumberP9lua_Statef` |
| mp | 30178887 | `_ZL14lui_mp_pushnilP9lua_State` |
| mp | 30180318 | `_ZL19lui_mp_onenumberargP9lua_State` |
| mp | 30370933 | `_ZL35lui_mp_SystemNeedsUpdateByName_desciPKc` |
| mp | 30373176 | `_ZL29lui_mps_MTXIndexFromName_descPKc` |
| mp | 30431132 | `_ZL19lui_mps_pushbooleanP9lua_Stateb` |
| mp | 30946190 | `___C__0P_CHPHLHIH_ui_mp_1code_4txt__AA_` |
| mp | 31170474 | `___C__05HNKOOJGD_ui_mp__AA_` |
| mp | 31861640 | `___C__0BD_NKKOCOAO_ui_mp_1scriptmenus_1__AA_` |
| mp | 31861959 | `___C__06MGNKKGGG_ui_mp_1__AA_` |
| t6gsc | 481156 | `ui_mpTheaterEnabled` |
| t6gsc | 491058 | `ui_mpWagerMatchEnabled` |
| t6host | 814155 | `ui_mpTheaterEnabled` |
| t6host | 833204 | `ui_mpWagerMatchEnabled` |
| zm | 18776632 | `ui_mp/code.txt` |
| zm | 18796416 | `ui_mp/hud_hardcore.txt` |
| zm | 18796440 | `ui_mp/hud_spectator.txt` |
| zm | 18796464 | `ui_mp/hud.txt` |
| zm | 18796488 | `ui_mp/hud_zombies.txt` |
| zm | 18796512 | `ui_mp/hud_%s.txt` |
| zm | 18796536 | `ui_mp/hud_popups.txt` |
| zm | 18796560 | `ui_mp/hud_demo.txt` |
| zm | 18950736 | `ui_mp` |
| zm | 18962360 | `ui_mp` |
| zm | 19307128 | `ui_mp/` |
| zm | 19722452 | `ui_mp` |
| zm | 19727663 | `ui_mp/` |
| zm | 19829380 | `ui_mp/scriptmenus/` |
| zm | 20546400 | `ui_mp/code.txt` |
| zm | 24536871 | `ui_mp` |
| zm | 24536877 | `ui_mp/` |
| zm | 24536884 | `ui_mp/scriptmenus/` |
| zm | 24822144 | `ui_mp` |
| zm | 24951192 | `ui_mp/t6/mainmenu.lua` |
| zm | 24951296 | `ui_mp/t6/zombie/basezombie.lua` |
| zm | 24951328 | `ui_mp/t6/zombie/gameglobezombie.lua` |
| zm | 24951368 | `ui_mp/t6/zombie/selectstartloczombie.lua` |
| zm | 24951416 | `ui_mp/t6/hud/loading.lua` |
| zm | 24951448 | `ui_mp/t6/hud/scorebottomleft.lua` |
| zm | 24951488 | `ui_mp/t6/menus/caccamomenu.lua` |
| zm | 24952424 | `ui_mp/?.lua; ui/?.lua;` |
| zm | 25219920 | `ui_mp/t6/indexserverbrowser.lua` |
| zm | 25219984 | `ui_mp/t6/unboundpcserverlist.lua` |
| zm | 25235808 | `ui_mp/t6/nxcontrols.lua` |
| zm | 28476378 | `_ZL24lui_mp_expr_dvar_operandP20LUI_CoD_OperandStackPPK16LUI_CoD_DvarView` |
| zm | 28579899 | `_ZL31lui_mp_LiveElite_IsEnabled_descv` |
| zm | 29069980 | `_ZL34lui_mps_GetClassSetIndexState_descP10ddlState_t` |
| zm | 29070033 | `_ZL30lui_mps_GetClassSetsState_descP10ddlState_t` |
| zm | 29738446 | `_ZL34lui_mps_LiveEliteGetStatValue_descij` |
| zm | 29809786 | `_ZL27lui_mps_CopyToClassSet_desciPK7CACRootP10ddlState_ti` |
| zm | 29809844 | `_ZL29lui_mps_CopyFromClassSet_desciPK7CACRootP10ddlState_ti` |
| zm | 29858178 | `_ZL16lui_mp_expr_pushP20LUI_CoD_OperandStackii` |
| zm | 29872937 | `_ZL23lui_mps_GetCACRoot_descii` |
| zm | 29889889 | `_ZL17lui_mps_tointegerP9lua_Statei` |
| zm | 29889924 | `_ZL16lui_mp_tointegerP9lua_Statei` |
| zm | 29890133 | `_ZL16lui_mps_isnumberP9lua_Statei` |
| zm | 29890497 | `_ZL18lui_mp_pushbooleanP9lua_Statei` |
| zm | 29890966 | `_ZL11lui_mps_argP9lua_Statei` |
| zm | 29890995 | `_ZL10lui_mp_argP9lua_Statei` |
| zm | 29891353 | `_ZL16lui_mps_tostringP9lua_Statei` |
| zm | 29891387 | `_ZL15lui_mp_tostringP9lua_Statei` |
| zm | 29891927 | `_ZL19lui_mps_MTXArg_descP9lua_Statei` |
| zm | 29898296 | `_ZL34lui_mp_Party_IsRunningInParty_desci` |
| zm | 29898537 | `_ZL34lui_mp_BG_EmblemsIsAnyIconNew_desci` |
| zm | 29898578 | `_ZL27lui_mp_Party_AreWeHost_desci` |
| zm | 29898854 | `_ZL24lui_mps_SkipMTXItem_desci` |
| zm | 29899008 | `_ZL27lui_mp_Party_IsRunning_desci` |
| zm | 29899196 | `_ZL25lui_mps_MTXAvailable_desci` |
| zm | 29899392 | `_ZL32lui_mp_ReturnFalse_0042e800_desci` |
| zm | 30155453 | `_ZL18lui_mps_pushnumberP9lua_Statef` |
| zm | 30155489 | `_ZL17lui_mp_pushnumberP9lua_Statef` |
| zm | 30200576 | `_ZL14lui_mp_pushnilP9lua_State` |
| zm | 30202007 | `_ZL19lui_mp_onenumberargP9lua_State` |
| zm | 30393155 | `_ZL35lui_mp_SystemNeedsUpdateByName_desciPKc` |
| zm | 30395555 | `_ZL29lui_mps_MTXIndexFromName_descPKc` |
| zm | 30453558 | `_ZL19lui_mps_pushbooleanP9lua_Stateb` |
| zm | 30968616 | `___C__0P_CHPHLHIH_ui_mp_1code_4txt__AA_` |
| zm | 31192900 | `___C__05HNKOOJGD_ui_mp__AA_` |
| zm | 31884066 | `___C__0BD_NKKOCOAO_ui_mp_1scriptmenus_1__AA_` |
| zm | 31884385 | `___C__06MGNKKGGG_ui_mp_1__AA_` |

*136 hits. Source dump: `<EVIDENCE>/t6requiem-2.3-apk/greps/ui_mp.txt`.*

Pattern `ui/`:

| file | offset | string |
|---|---|---|
| mp | 19744028 | `ui/default.menu` |
| mp | 24920752 | `-- PC (NOT RETAIL, MestreTM 92df5b9): the modern main menu wraps the factory above (ui/t6/modernmenu.lua).` |
| mp | 24931224 | `ui/t6/options.lua` |
| mp | 24931272 | `ui/t6/menus/serverbrowserpopup.lua` |
| mp | 24931312 | `ui/t6/menus/privatelocalgamelobby.lua` |
| mp | 24931576 | `ui/t6/menus/systeminfomenu.lua` |
| mp | 24931608 | `ui/t6/unboundmods.lua` |
| mp | 24931632 | `ui/t6/modernmenu.lua` |
| mp | 24931656 | `ui/t6/mods.lua` |
| mp | 24931672 | `ui/t6/t6rsystemlink.lua` |
| mp | 24932480 | `ui_mp/?.lua; ui/?.lua;` |
| mp | 24996411 | `-- Generated by tools/lui/server_browser/extract_wiiu_widget.py; data comes from` |
| mp | 25110845 | `-- The ONLINE lobby: retail's own MainLobby (ui/t6/mainlobby.lua), opened as retail's` |
| mp | 25198792 | `ui/t6/indexserverbrowser.lua` |
| mp | 25198864 | `ui/t6/unboundpcserverlist.lua` |
| mp | 25214672 | `ui/t6/nxcontrols.lua` |
| zm | 19762524 | `ui/default.menu` |
| zm | 24940696 | `-- PC (NOT RETAIL, MestreTM 92df5b9): the modern main menu wraps the factory above (ui/t6/modernmenu.lua).` |
| zm | 24951168 | `ui/t6/options.lua` |
| zm | 24951216 | `ui/t6/menus/serverbrowserpopup.lua` |
| zm | 24951256 | `ui/t6/menus/privatelocalgamelobby.lua` |
| zm | 24951520 | `ui/t6/menus/systeminfomenu.lua` |
| zm | 24951552 | `ui/t6/unboundmods.lua` |
| zm | 24951576 | `ui/t6/modernmenu.lua` |
| zm | 24951600 | `ui/t6/mods.lua` |
| zm | 24951616 | `ui/t6/t6rsystemlink.lua` |
| zm | 24952424 | `ui_mp/?.lua; ui/?.lua;` |
| zm | 25017571 | `-- Generated by tools/lui/server_browser/extract_wiiu_widget.py; data comes from` |
| zm | 25132005 | `-- The ONLINE lobby: retail's own MainLobby (ui/t6/mainlobby.lua), opened as retail's` |
| zm | 25219952 | `ui/t6/indexserverbrowser.lua` |
| zm | 25220024 | `ui/t6/unboundpcserverlist.lua` |
| zm | 25235832 | `ui/t6/nxcontrols.lua` |

*32 hits. Source dump: `<EVIDENCE>/t6requiem-2.3-apk/greps/ui_dir.txt`.*

Pattern `lua` (word): 1227 hits, **only** in the two guest ELFs (`zm` 617,
`mp` 610) — HKS engine API (`hks_*`, `lua_State`, bytecode readers) plus the
LUI loader strings quoted in §5.4. Full dump `greps/lua_word.txt`.
`rawfile` hits are in §4.3.

#### E.4.6 Version / changelog texts (`2.3`, `Beta`, `changelog`, `readme`)

Pattern `2.3` (mostly zlib `1.2.3` noise + the two launcher strings):

| file | offset | string |
|---|---|---|
| dex3 | 260984 | `Beta 2.3` |
| dex3 | 345897 | `3update: launcher atualizado para Beta 2.3; reaberto` |
| mp | 25257720 | `UPSTREAM_ZLIB: 1.2.3 raw-deflate adapter active` |
| mp | 25257776 | `1.2.3` |
| mp | 25257784 | `1.2.3` |
| mp | 25265984 | ` deflate 1.2.3 Copyright 1995-2005 Jean-loup Gailly ` |
| mp | 25266040 | `1.2.3` |
| mp | 25271360 | ` inflate 1.2.3 Copyright 1995-2005 Mark Adler ` |
| mp | 25274288 | `1.2.3` |
| mp | 25274448 | `1.2.3` |
| t6host | 990845 | `Microsoft (R) HLSL Shader Compiler 9.29.952.3111` |
| t6host | 1003661 | `Microsoft (R) HLSL Shader Compiler 9.29.952.3111` |
| zm | 25278872 | `UPSTREAM_ZLIB: 1.2.3 raw-deflate adapter active` |
| zm | 25278928 | `1.2.3` |
| zm | 25278936 | `1.2.3` |
| zm | 25287136 | ` deflate 1.2.3 Copyright 1995-2005 Jean-loup Gailly ` |
| zm | 25287192 | `1.2.3` |
| zm | 25292512 | ` inflate 1.2.3 Copyright 1995-2005 Mark Adler ` |
| zm | 25295440 | `1.2.3` |
| zm | 25295600 | `1.2.3` |

*20 hits. Source dump: `<EVIDENCE>/t6requiem-2.3-apk/greps/ver23.txt`.*

Pattern `Beta`: 61 hits (full dump `greps/beta.txt`); the version-relevant
ones are `Beta 2.3` (`dex3` 260984) and `3update: launcher atualizado para
Beta 2.3; reaberto` (`dex3` 345897) above, plus `IsBetaBuild` (`zm` 24995424,
`mp` 24974888). The rest is `skill_scoreBeta` / `MP_BETACLOSED` engine noise.

Pattern `changelog`: **0 hits** in all 21 dumps.

Pattern `readme` (the mod doc names, `zm` 25260920/25260928/25260944):

| file | offset | string |
|---|---|---|
| mp | 19218264 | `Getting changed availableMapPackFlags in Party_ReadMember. availableMapPackFlags: %i New availableMapPackFlags: %i` |
| mp | 20440623 | `Getting changed availableMapPackFlags in Party_ReadMember. availableMapPackFlags: %i New availableMapPackFlags: %i` |
| mp | 23910918 | `Getting changed availableMapPackFlags in Party_ReadMember. availableMapPackFlags: %i New availableMapPackFlags: %i` |
| mp | 25239760 | `readme` |
| mp | 25239768 | `readme.txt` |
| mp | 25239784 | `readme.md` |
| mp | 30262615 | `_Z45LiveStorage_FileShare_ReadMetaDataByIDSuccessP10TaskRecord` |
| mp | 30268174 | `_Z45LiveStorage_FileShare_ReadMetaDataByIDFailureP10TaskRecord` |
| mp | 30280519 | `_Z21Party_ReadMemberFieldP11PartyMemberP5msg_tP10PartyField` |
| mp | 30415042 | `_Z16Party_ReadMemberP11PartyMemberP5msg_tb` |
| sdl | 270651 | `type == k_eWiiInputReportIDs_Acknowledge \|\| type == k_eWiiInputReportIDs_ReadMemory` |
| zm | 19236760 | `Getting changed availableMapPackFlags in Party_ReadMember. availableMapPackFlags: %i New availableMapPackFlags: %i` |
| zm | 20459119 | `Getting changed availableMapPackFlags in Party_ReadMember. availableMapPackFlags: %i New availableMapPackFlags: %i` |
| zm | 23929414 | `Getting changed availableMapPackFlags in Party_ReadMember. availableMapPackFlags: %i New availableMapPackFlags: %i` |
| zm | 25260920 | `readme` |
| zm | 25260928 | `readme.txt` |
| zm | 25260944 | `readme.md` |
| zm | 30284682 | `_Z45LiveStorage_FileShare_ReadMetaDataByIDSuccessP10TaskRecord` |
| zm | 30290241 | `_Z45LiveStorage_FileShare_ReadMetaDataByIDFailureP10TaskRecord` |
| zm | 30302625 | `_Z21Party_ReadMemberFieldP11PartyMemberP5msg_tP10PartyField` |
| zm | 30437421 | `_Z16Party_ReadMemberP11PartyMemberP5msg_tb` |

*21 hits. Source dump: `<EVIDENCE>/t6requiem-2.3-apk/greps/readme.txt`.*

Update/version plumbing in `dex3` (all offsets in `strings/classes3.dex.strings.txt`):

| offset | string |
|---|---|
| 311852 | `gsc tool: ` |
| 311864 | `guest` |
| 311871 | `guest.update` |
| 311885 | `guest/` |
| 311893 | `guest/engine_diag.request` |
| 311920 | `guest/guest_images.properties` |
| 312009 | `guest_images.properties` |
| 312034 | `guest_images.update.list` |
| 312060 | `guest_images.update.properties` |
| 312092 | `guest_stage` |
| 313461 | `3https://t6requiem-update.soldadoghostzm.workers.dev` |
| 313514 | `=https://t6requiem-update.soldadoghostzm.workers.dev/v1/public` |
| 313577 | `Dhttps://t6requiem-update.soldadoghostzm.workers.dev/v1/public/asset/` |
| 313647 | `Khttps://t6requiem-update.soldadoghostzm.workers.dev/v1/public/kennel/asset/` |
| 313724 | `Phttps://t6requiem-update.soldadoghostzm.workers.dev/v1/public/kennel/kennel.json` |
| 313806 | `Jhttps://t6requiem-update.soldadoghostzm.workers.dev/v1/public/version.json` |
| 342660 | `t6-update` |
| 342672 | `t6-update-check` |
| 345741 | `update-source.zip` |
| 345866 | `update: apk=` |
| 346270 | `update_reopen.marker` |
| 294521 | `T6_UPDATE_CHANNEL` |
| 294540 | `T6_UPDATE_CHANNEL_KEY` |
| 294563 | `T6_UPDATE_URL` |
| 294115 | `T6Requiem source update` |

(Leading `3`, `=`, `D`, `K`, `P`, `J` on URL rows are the string-pool length
prefixes described in §0.) `arsc` also carries `Project Kennel content`
(25125), `Project Kennel: Installed` (25150), `Project Kennel: Not installed`
(25178), `Project Kennel: checking` (25210).

### E.5 Loader context windows (zm, verbatim)

Quoted neighborhoods of `assets/guest/t6zm_guest.elf` (offsets are into the
ELF). The `mp` twin holds the same strings at lower offsets (delta grows
along the file: 18 496 at `scripts/` (`zm` 18967368 / `mp` 18948872), 19 936 at
`%s/images/%s.iwi`, 21 152 at `readme`). Files:
`greps/ctx-zm-*.txt`.

#### E.5.1 Script VM + mod script loader (`greps/ctx-zm-scriptsblock.txt`, range 18966300–18970100)

```
18966312  	file '%s', line %d :: %s
18966360  .csc
18966368  .gsc
18966376  [mods/csc]
18966392  [mods]
18966408  not a compiled T6 GSC object
18966440  corrupt object header
18966464  #include %s: the game has no such script
18966512  animtrees/
18966528  .atr
18966536  #using_animtree %s: no loaded zone has %s (is the mod's mod.ff or mod_patch.ff missing?)
18966632  corrupt import table
18966656  %s::%s: the game has no script %s
18966696  %s() needs at least %d arguments, called with %u
18966752  %s: unknown import kind %u
18966784  [mods] %s(): not a builtin of this game, the call does nothing
18966864  unresolved %s%s%s (%u arguments): not a builtin of this game and not in the included scripts (Plutonium-only function?)
18966984  raw\
18967000  usermaps\
18967016  %s\*
18967024  %s\%s
18967032  %sscripts\%s%s%s%s
18967056  %smaps
18967072  %s more than %d scripts; ignoring %s%s
18967112  %s %s: skipped, %s already loaded from %s
18967160  %s %s: could not read the file
18967192  %s %s: this is GSC source, not a compiled script. Compile it first: gsc-tool -m comp -g t6 -s pc %s
18967296  %s %s: GSC source that did not compile (see the [scripts] lines)
18967368  scripts/
18967392  %s more than %d scripts; ignoring zone script %s
18967448  zone script 
18967464  net_matchmaking_playlist
18967496  %s custom scripts disabled for matchmaking
18967560  %s %d autoexec script(s) found for %s / %s
18967608  %s %s: NOT loaded: %s
18967632  %s %s: NOT loaded: link failed (see the errors above)
18967688  main
18967696  init
18967720  %s loaded %s as %s (main %s, init %s)
18967760  %s %d of %d script(s) loaded
18967792  %s detour entered: %s
18967816   +%u
18967824  Internal script stack overflow
18967864  %s replacefunc: %s is not the code of a loaded script; ignored
18967928  %s replacefunc: %s -> %s would detour into itself; ignored
18967992  %s replacefunc %s -> %s (replaces an earlier detour)
18968048  %s replacefunc %s -> %s ignored: already detoured with priority %d
18968120  function already patched
18968152  too many detours
18968176  %s replacefunc %s -> %s ignored: %s
18968216  %s replacefunc %s -> %s
18968256  [mods] say "%s": script system not active (timeArrayId %u, error "%s")
18968328   (hidden from the chat)
18968352  [mods] level notify say: "%s" from client %d%s
18968408  replacefunc
18968424  getfunction
18968440  getfunctionname
18968456  getdetour
18968472  disabledetouronce
18968496  cmdexec
18968504  isdedicated
18968520  setclientdvar
18968536  setclientdvars
18968552  tell
18968560  getlinkednodes
18968576  botmeleeparams
18968592  botclearmeleeparams
18968616  botmovementoverride
18968640  botclearmovementoverride
18968672  botbuttonoverride
18968696  botclearbuttonoverride
18968720  botclearbuttonoverrides
18968744  botclearoverrides
18968768  botweaponoverride
18968792  botclearweaponoverride
18968816  botaimoverride
18968832  botclearaimoverride
18968856  mapname
18968864  search path
18968880  source text and no compiler is installed
18968928  did not compile (see the [scripts] lines)
18968976  [mods] %s (%s): %s
18969000  in no zone, loaded from the
18969032  replaced by
18969048  [mods] %s: %s %s (%d bytes)
18969080  [mods] %s: a loose file, but not entity text; the map's own entities stay
18969160  [mods] %s: entities from the loose file (%d chars, the map's own had %d)
18969248  [fx] retail effect range full (%d); extra ids from %d
18969312  [fx] extra effect %d: %s
18969368  [iwd] %s: not a zip file (no central directory)
18969424  [iwd] open #%ld %s (%s)
18969464  %s\*.iwd
18969480  %s\%s
18969488  [iwd] %s/%s: %d files
18969528  Server
18969536  Client
18969544  ******* %s script compile error *******
18969592  %s: 
18969601   %s script compile error
18969629  %s(%d):
18969641  (see console for details)
18969680  ************************************
18969721   %s script compile error
18969752  (see console for details)
18969793  %s script compile error
18969823  (see console for details)
18969864  client
18969872  server
18969880  script_errors
18969896  script_callstack
18969921  ******* script runtime error *******
18969961  ******* Call stack *******
18969992  <ERROR>
18970001  %s script runtime error
18970025  %s%s%s
18970032  %s:%d
18970040  <frozen thread>
18970064  <removed thread>
18970088  	file '%s', line %d :: %s
```

#### E.5.2 Mod content: frontend materials + images + gsc-tool (`greps/ctx-zm-images-tool.txt`, range 24837200–24839620)

```
24837208  [content] %s of mod %s from its saved copy (%d rows)
24837264  %s\mods\%s\zm_*.ff
24837288  _patch
24837296  "name"
24837304  %s\mods\%s\*.iwd
24837328  .gsc
24837336  add_gametype
24837352  add_gameloc
24837368  [content] %s: game mode %s at %s, from %s
24837416  ZMGLOBE_
24837432  _DESC
24837440  Custom map from a mod, added automatically.
24837504  _CAPS
24837512  _LOC
24837528  zombie_
24837536  %s\usermaps\%s\%s.ff
24837560  [content] %s: in the mod's map table, but no %s.ff is installed; left off the globe
24837648  maxnum_map
24837664  zm_transit
24837680  menu_zm_map_signpost_transit
24837712  [content] %s: already in the map table
24837752  ZMGLOBE_%s
24837768  ZMGLOBE_%s_DESC
24837800  menu_zm_map_signpost
24837824  compass_overlay_map_transit
24837856  SMALL
24837888  ZMUI_CDC_SHORT
24837904  ZMUI_CIA_SHORT
24837920  faction_cdc
24837936  faction_cia
24837984  ZMGLOBE_%s_CAPS
24838000  ZMGLOBE_%s_LOC
24838016  menu_zm_map_nuked_blit_nuked
24838088  left
24838096  zclassic
24838112  maxnum_startloc
24838128  startloc_gamemode_map
24838152  [content] %s: rows added for the mod's custom map (now %d rows), name '%s'
24838232  [content] saved %s of mod %s for the frontend (%d rows)
24838296  .iwi
24838304  images/
24838312  %s\mods\%s\images\*.iwi
24838352  zombie
24838360  transit
24838368  white
24838376  [content] material %s: no usable stock material to copy (%s)
24838440  [content] %s: image %s did not load
24838480  menu_
24838488  loadscreen_
24838504  menu_%s_map
24838520  menu_zm_transit_map
24838544  menu_%s_map_blur
24838568  menu_zm_transit_map_blur
24838600  [content] mod %s: %d images for its missing frontend materials
24838664  [content] material %s: none of the mod's %d images matches
24838728  [content] material %s built from the mod's image %s
24838800  gsc-tool 1.6.2 t6 pc / fixups 4
24838832  0123456789abcdef
24838856  %s\gsc-tool.exe
24838872  %s\tools\gsc-tool.exe
24838896  %s\tools\gsc-tool\gsc-tool.exe
24838928  %s\..\..\tools\gsc-tool\gsc-tool.exe
24838968  ERROR
24838976  [scripts] %s: %s
24839000  [scripts] gsc-tool: %s
24839040  %s\raw
24839047  %s%s%s
24839064  not compiled
24839080  [scripts] %s: NOT compiled (left as source; scripts using it will not link)
24839160  .csc
24839184  maps/mp/gametypes_zm/
24839208  rungametypemain
24839232  mod_load
24839248  mod_patch
24839264  mod_replaced/%s
24839280  [scripts] %s: the mod's copy does not run the map's setup (%s); keeping the game's
24839368  [scripts] zone %s: %d of %d source script(s) compiled
24839440  [client] script builtin '%s': max_args %d -> %d
24839496  [client] WARNING: script builtin '%s' not found; arg limit not patched
24839568  canplayerplaceturret
24839592  playsoundontag
24839616  expand 32-byte k
```

#### E.5.3 Client image overrides / IWI (`greps/ctx-zm-images2.txt`, range 24957100–24958500)

```
24957136  no free ipak slots loading pak %s with %d index entries
24957208  %s\zone\%s\
24957224  base
24957240  %s%s
24957248  .iwi
24957256  %s%s%s
24957264  [client] image override: %s (mod %s)
24957304  menu
24957312  images/
24957320  [menu.ff] %s: no such image, skipped
24957360  [menu.ff] %s: belongs to zone '%s', which is not a menu zone, skipped
24957432  [menu.ff] %s: not a loaded 2D image, skipped
24957480  [menu.ff] %s: truncated IWI, skipped
24957520  [menu.ff] %s: not an IWI (version 27), skipped
24957568  [menu.ff] %s: %dx%d, the game's image is %dx%d, skipped
24957632  [menu.ff] %s: IWI size does not match, skipped
24957680  [menu.ff] %s: replaced (%dx%d, zone '%s')
24957728  [menu.ff] %d menu image(s) replaced
24957768  %s\images
24957784  %s\raw\images
24957800   images\
24957824   raw\images\
24957840  [client] image overrides from%s%s
24957880  %s\images\%s.iwi
24957904  %s\raw\images\%s.iwi
24957928  ERROR: image '%s' is not a usable IW image
24957976  [client] image override: %s
24958008  ERROR: filename '%s' too long
24958040  FS_FOpenFileReadCurrentThread for an unknown thread
24958096  ERROR: image '%s' is missing
24958128  ERROR: image '%s' is version %i but should be version %i
24958192  ERROR: image '%s' is truncated
24958224  ERROR: image '%s' is invalid. fileHeader.fileSizeForPicmip[0] != fileSize (%d != %d)
24958312  %s/images/%s.iwi
24958336  [content] images of usermap %s from its own folder (first: %s)
24958400  ERROR: image '%s' is not an IW image
24958448  name
24958464  desc
24958472  +set
24958480  FriendXuidToJoin
```

#### E.5.4 LUI / Lua loader (`greps/ctx-zm-luapath.txt`, range 24951600–24952480)

```
24951600  ui/t6/mods.lua
24951616  ui/t6/t6rsystemlink.lua
24951648  [client] LUI: 
24951664   = the System Link patch over the zone's copy
24951712   = the zone's original (Plutonium "OG" name)
24951760   = built-in (Plutonium module)
24951792   from the mod's files or raw\ (compiled)
24951840   from the mod's files or raw\ (source)
24951880  cannot read %s: file does not exist
24951920  BO2_LUA_DUMP
24951936  lua_dump/
24951960  [client] LUI: cannot load 
24952008  path
24952016  [client] hks Lua loader: no LuaFile asset for module '
24952080  preload
24952088  'package.preload' must be a table
24952128  preloader expects a function
24952161  	no C module '%s'
24952184  package.loaders
24952208  _LOADED
24952216  unable to load module "%s":%s
24952248  module
24952256  %s is not transcribed yet (t6mp %08x)
24952296  package.loadlib
24952312  package.seeall
24952328  require
24952336  loadlib
24952344  seeall
24952352  Lua loader
24952368  C loader
24952384  All-in-one loader
24952408  loaders
24952416  loaded
24952424  ui_mp/?.lua; ui/?.lua;
24952448  cpath
24952456  ?.dll;
24952464  aAcCdDlLpPsSuUwWxXzZ
```

#### E.5.5 Mod files / docs / download (`greps/ctx-zm-readme.txt`, range 25260700–25261570)

```
25260760  %s%s
25260784  could not read %s
25260808  cancelled
25260824   [MODDED]
25260840  %s\*
25260856  scripts
25260872  maps
25260880  .gsc
25260888  modload.txt
25260904  mod.json
25260920  readme
25260928  readme.txt
25260944  readme.md
25260960  license
25260968  license.txt
25260984  \mods
25260992  \content
25261008  %.*s\content\mods%s
25261032  no mod folder %s
25261056  more than %d mod files in %s
25261088  no mod files (.ff .ipak .iwd .sabl .sabs) in %s
25261136  the mod's file list is too long to send
25261176  %s %s %s
25261192  could not start a worker thread
25261224  %s %s 
25261240  could not reach the download host %s:%u
25261280  GET %smods/%s/%s HTTP/1.1
25261307  Host: %s:%u
25261320  User-Agent: T6-Rebuild-UNC
25261348  Accept-Encoding: identity
25261375  Connection: close
25261400  GET %smods/%s/%s HTTP/1.1
25261427  Host: %s
25261437  User-Agent: T6-Rebuild-UNC
25261465  Accept-Encoding: identity
25261492  Connection: close
25261520  could not send the download request
25261560  the web server's answer has no end of headers
```

### E.6 Comparison with the previous extraction (presence/absence only)

The historical extraction `<APK>` (build 2.1.0-beta) is **absent
from this host at run time** (checked `/tmp`, `~`, `<EVIDENCE>`).
So the comparison below is limited to the file names and digests recorded in
`research/RECON.md` §1.2 for `T6Requiem-2.1.0-beta.apk`. Presence/absence only,
no analysis.

| entry | 2.1.0-beta (RECON §1.2 record) | 2.3 (this run) |
|---|---|---|
| APK | présent — 34 901 125 B, sha256 `5f49507c…` | présent — 38 460 943 B, sha256 `a434d2f6…` (different) |
| `assets/guest/t6zm_guest.elf` | présent — 32 187 732 B, sha256 `6addeabe…` | présent — 32 592 620 B, sha256 `ea0004e4…` (different) |
| `assets/guest/t6mp_guest.elf` | présent — 32 178 212 B | présent — 32 570 196 B (different size) |
| `lib/arm64-v8a/*.so` (10 listed) | présent | présent (same 10) |
| `lib/arm64-v8a/libt6gsc.so` | absent de la liste §1.2 | **présent** (1 610 656 B) |
| `assets/dxvk/upstream-3.1.1/`, `assets/dxvk/legacy-1.9.2/` | présent | présent |
| `classes.dex`, `classes2.dex`, `classes3.dex` | présent | présent |
| `assets/guest/guest_images.properties` | non documenté §1.2 | présent |
| `res/` layouts, `resources.arsc`, `AndroidManifest.xml` | non documentés §1.2 (liste partielle « Observed contents ») | présents |
| strings `[scripts] …`, `[client] image override …`, `gsc-tool 1.6.2 …` | non comparables (extraction disparue) | présentes (§4–§5) |

### E.7 Unverified

- **Load order and priorities** (`raw\`, `usermaps\`, `mods/`, zone scripts,
  autoexec): inferred only from adjacent strings in §5.1. No disassembly was
  done (out of scope for this card).
- **Mixed source+compiled scripts**: the strings (`this is GSC source…`,
  `NOT compiled (left as source; …)`, `[scripts] zone %s: %d of %d source
  script(s) compiled`) suggest both are handled, but the acceptance/refusal
  rules are not proven.
- **HUD perk materials via `images/`**: the build contains material-building
  strings limited to `menu_`, `loadscreen_`, `menu_%s_map` families (§5.2) and
  no `specialty_*_zombies` / `hudperk` string at all. Whether the image
  override path (§5.3) reaches HUD perk materials is NOT decided here.
- **`Recompiled multiplayer client` / `Recompiled zombies client`**, `Project
  Kennel`, the update endpoints (`t6requiem-update.soldadoghostzm.workers.dev`):
  strings only; no behavior was exercised (read-only run).
- **String-pool length prefix rule** (§0) is verified on one 51-byte case and
  consistent with the URL rows; not exhaustively proven per row.
- **Guest ELF architecture for 2.3** not re-measured this run (RECON §1.2
  describes 2.1.0 as AArch64 ELF32, symbols present). Only `strings`, `nm -D`
  on `.so`, and digests were run.
- **2.1.0 → 2.3 semantic diff**: impossible without the old extraction; §6 is
  name-level only.
- `resources.arsc` offsets are into the raw binary pool (`strings -t d`), not
  into decoded resource entries.

### E.8 Summary and next steps (input of part D)

What is proven here: binary identity, the full cited string surface of the 2.3
loader (scripts, images, LUI, gsc-tool), the compiler identity (gsc-tool 1.6.2
/ commit `6dc1aa37…`, `t6 pc` bytecode), and the negative results (no
`gscbin`, no `scriptdata/`, no `/sdcard`, no `changelog`, no
`specialty_*_zombies`).

What remained for the analysis (part D): the four questions of its body (load path
and priorities, `images/` material coverage incl. HUD perks, real LUI menu,
stability), using §5 windows as string anchors and REA on `zm`.

The 3 first commands are at the top of this file (§ preface): symbol map +
script-loader anchors, image/material anchors, LUI/Lua anchors. After each,
the next step is a REA xref of the quoted string in `zm` to reach the owning
function (`%sscripts\%s%s%s%s` @ 18967032; `[client] image override: %s (mod
%s)` @ 24957264; `ui_mp/?.lua; ui/?.lua;` @ 24952424).

## Part F: T6Requiem Android port: loader, printing and persistence


Inspected 2026-10-29. **Android is the acceptance target.** This report concerns
T6Requiem 2.1.0-beta only. All new observations below are static binary
observations, not phone test results. No game, profile or prefix was modified.
The supplied DLC5 findings in RECON §2.7 are accepted inputs, not rediscovered.

### Artifact identity and address convention

Root: `<APK>/`. Re-extract from the APK identified in RECON §1.2
if this disposable directory disappears.

| ID | Relative file | SHA-256 |
|---|---|---|
| G | `assets/guest/t6zm_guest.elf` | `6addeabea61ded13dc3b33a82197f287d29288e0a39549886530a50876925c71` |
| H | `lib/arm64-v8a/libt6host.so` | `c183b2c234f14a39f2a1be15b7e49c633b9e24ab03a1867a5f594237091b0ccd` |
| R | `lib/arm64-v8a/libfile_redirect_hook.so` | `dad71a04bde1269e8356ba26ec1a8af5e44c9674685ae411b5bd8c88e52577a9` |
| I | `lib/arm64-v8a/libhook_impl.so` | `764bf8b9d2e900b8c9efc2567b5ce6330f6341b6b263d7f9fb26f071d552d71a` |

Addresses below are ELF virtual addresses from `nm` / `llvm-objdump`, before
ASLR. REA/Ghidra maps the small host libraries at an additional `0x100000`;
subtract that from its addresses to reproduce the H/I/R addresses below.
G is an ELF32 container carrying AArch64 instructions and 32-bit guest pointers;
H/I/R are native ELF64 AArch64 libraries. G includes Wii U compatibility and
recompilation artifacts, as recorded in RECON §1.2. This is not evidence of PC
binary parity, nor a proof of the precise original Wii U revision.

### F.1 Observed mod discovery and mounting

H does not itself parse a Plutonium mod manifest at the `/mods` reference.
`SDL_main` at `0x85f48`, instructions `0x89f38–0x8a10c`, builds a path ending
in `/mods`, checks it with `stat`, creates it with `mkdir` when absent, and
adds `+set t6r_modspath <path>` to startup arguments. The string is at H file
position/VA `0x38265`. REA's SDL_main pseudocode independently confirms this
branch. Directory enumeration and content resolution are present in G:

| G symbol / address | Observation |
|---|---|
| `Content_FindSingleMod`, `0x1022f0c` | Enumerates `%s\\mods\\*` through `FindFirstFileExA` / `FindNextFileA`; ignores non-directories and dot-prefixed names; tests `mod_load.ff` first, then `mod.ff`; succeeds only for exactly one qualifying folder. Path strings: `0x1772848`, `0x1772858`, `0x1772870`. This is the single-mod discovery path, not a universal requirement for every menu entry. |
| `Content_ListMods_f`, `0x1023718` | Enumerates folders, calls `Content_ModFolderUsable`, and checks `%s\\mods\\%s\\mod.json` (`0x1772970`). Its absence produces the annotation `[no mod.json]` (`0x1772998`); this branch does not parse JSON or make JSON mandatory. |
| `Content_ModFolderUsable`, `0x1023110` | Requires a nonempty folder name of at most 63 ASCII letters/digits/underscore/hyphen and an existing directory. |
| `Content_LoadMod_f`, `0x1023950` | Validates the folder, writes the mod choice at `0x1023a18`, then calls `Content_RestartWithMod` at `0x1023a4c`. |
| `Content_GetModName`, `0x1022370` | Reads a dvar string, accepts a `mods/` or `mods\\` prefix and returns the suffix. |
| `Content_Find`, `0x1022658` | Gets the active mod name and roots, constructs `%s\\mods\\%s` (`0x17726d8`), then `%s\\%s.%s` (`0x17726e8`) for content lookup. |
| `Content_PublishManifest`, `0x1023af0` | Opens `%s\\mods\\%s\\modload.txt` (`0x1772ac0`) with `CreateFileA` at `0x1023c70` and reads a 4096-byte frontend manifest. Its diagnostics distinguish read failure and oversize. |
| `FS_AddGameDirectory`, `0x711314` | Calls `FS_AddIwdFiles_NotRetail` at `0x711990` on the eligible directory branch. |
| `FS_AddIwdFiles_NotRetail`, `0x90d6e0` | Builds an OS directory path and enumerates `%s\\*.iwd` (`0x11daf60`) using `_findfirst64i32`. The extension is generic; this scan does not require the plural filename `mods.iwd`. |

**Packaging conclusion:** the port recognizes familiar mod directories, FFs and
IWDs, but identical PC semantics are not established. `mod.json` is not proved
to be the loader's controlling manifest; the frontend additionally consumes
`modload.txt`. The shipped DLC5 package remains the practical mobile witness.

`tools/deploy_mod.sh` copies exactly `mod.ff`, `mod.iwd`, `mod.json` to a local
filesystem directory. That copy operation can target a mounted Android game
folder, but it is not an Android transfer tool and does not install loose
scripts or `modload.txt`. More decisively, `tools/build_mod.sh` currently puts
**source text** in the IWD (its usage and packaging implementation say so).
Therefore the existing build/deploy pair is **not validated as a directly
usable Android package**, regardless of the shared filename layout. Compile
mobile GSC first. Do not change this into a native-patch requirement.

### F.2 Observed script discovery order

G `scrcustom_load(int, const char*)`, `0x90a2e4`, selects `zm` at
`0x90a3e8` (`0x11da968`) or `mp` (`0x11da970`). It constructs paths relative
to the executable directory returned by `GetModuleFileNameA`, then scans:

| Order | Loose filesystem scan | Loaded-zone asset scan |
|---|---|---|
| 1 | `scripts/` at call `0x90a440` | `scripts/` at `0x90a45c` |
| 2 | `scripts/zm/` at `0x90a4e0` | `scripts/zm/` at `0x90a4f4` |
| 3, nonempty map argument | `scripts/zm/<map>/` at `0x90a56c` | `scripts/zm/<map>/` at `0x90a580` |

Backslash construction strings are at `0x11da978` and `0x11da988`; canonical
asset prefixes use `scripts/` (`0x11da908`) and `/` (`0x11da918`).
`scrcustom_scanDir` (`0x909634`) enumerates physical files and reads them via
`scrcustom_readFile` (`0x909498`, call at `0x909944`).
`scrcustom_scanZones` (`0x909c94`) enumerates existing asset type `0x30` with
`DB_GetAllXAssetOfType_FastFile` at `0x909d80` and `0x909ddc`.
It restricts matches to the selected prefix and its immediate children
(`0x909f94–0x90a000`), checks the canonical path with
`scrcustom_isLoaded` at `0x90a018`, and skips an already loaded match at
`0x90a040`. `scrcustom_isLoaded`, `0x909bf4`, compares paths case-insensitively
with `scrcustom_iequals` at `0x909c48`.

**Narrow conclusion:** a successfully accepted loose script is discovered
before the same canonical path in the already loaded zones; the zone scan
skips that duplicate. This is script-selection precedence, not a claim that
loose files load before the engine mounts `mod.ff`. The zone assets already
exist when this scanner examines them.

A per-map filename has a different canonical path from a global filename.
The third scan is not proof that it replaces a global script or any stock
`maps/mp/...` asset. Likewise, IWD mounting alone does not prove automatic
execution of a custom `scripts/zm/` entry from that archive. Those cases need
the collision experiment below before selecting the release override route.

### F.3 Observed print handlers and a concrete anomaly

There is no evidence here for the statement “all print functions crash.”
An exact `PrintLine` handler was not identified by symbol/string searches of
G; absence of that spelling does not identify a crash site.

| G handler | Observed implementation |
|---|---|
| `print()`, `0x43e5c8` | Reads `gScrVmPub + 0x4000 + 0x2c4`; calls `Scr_CastDebugString` with instance **1** at `0x43e648`; emits `%s` via `Com_Printf` at `0x43e708`. |
| `print__dup1()`, `0x43e744` | Checks `g_NoScriptSpam`; reads argument count at `gScrVmPub + 0x1c`; calls `Scr_GetDebugString` with instance **0** at `0x43e7f8`; emits through `Com_Printf` at `0x43e81c`. |
| `println()`, `0x43eab8` | Calls `print()` at `0x43eac0`, then prints newline. |
| `println__dup1()`, `0x43eaec` | Checks `g_NoScriptSpam`, then calls **`print()`**, at `0x43eb70`, rather than `print__dup1()`; emits newline using `level + 0x2af4` at `0x43eb8c`. |
| `iprintln()`, `0x7c05cc` | Constructs a message with `Scr_ConstructMessageString` at `0x7c0618`, then sends a server command at `0x7c064c`. |
| `iprintlnbold()`, `0x7c0660` | Separate message/server-command path, calls at `0x7c06ac` and `0x7c06e0`. |

This is supported by more than similar symbol names. The ELF relocation-backed
initializer records associate the `println` name symbol `0x19e6298` with
`client_functions` (`0x1c7ffa8`, name offset `0x138`, function offset `0x148`)
and `common_functions` (`0x1d052b0`, name offset `0x78`, function offset
`0x88`). Handler relocation slots are `0x1887088 -> 0x43eab8` and
`0x188bfb8 -> 0x43eaec`. The latter table also assigns `iprintln` and
`iprintlnbold` through slots `0x188bfd8` and `0x188bff8`.

GOT relocations resolve `0x1905c0c -> gScrVmPub (0x20fc570)`,
`0x1900d60 -> g_NoScriptSpam (0x22e51e8)`,
`0x1907cf0 -> cg_level (0x1bc57a0)` and
`0x1905e58 -> level (0x2f9da00)`. Thus the instance mismatch is directly
visible in instructions and data references.

**Inference:** the common/server `println` route can consume client VM state
instead of its own arguments. This is a specific crash candidate; it is not a
confirmed diagnosis without a failing call and tombstone. The spam guard can
also suppress the route, so a mod containing `println` and running successfully
does not prove that the problematic branch executed. `iprintln` is a distinct
route; static inspection does not certify its runtime safety either.

### F.4 Observed native IO and profile writes

R `fopen`, `0x660`, forwards path and mode to imported `hook_fopen` (call
`0x67c`). I `hook_fopen`, `0x592c`, passes `/proc` and `/sys` paths directly
to libc. Other paths pass through a string-building helper at `0x5aac`, then
libc `fopen` with the **original mode**. REA/Ghidra evidence:
`ev_dcff2162099022275f6ab4a0361be76e0b61ef5a9ae45719047c5aa5f97ec139`
(R wrapper); I helper dossier
`ev_38d80c25fd91236127d8bfc786d511949d94884286fa94514a76640f2f3ba50c`.
The precise initialization of this hook's destination root was not traced.

H has a separate explicit guest file service:

- `t6::host_files_configure`, `0xef674`, stores its configured root.
- `nxhost_file_open`, `0xefc08`, uses helper `0xf000c` to read the guest path,
  rejects an unconfigured service and calls `t6::host_path_confined` before
  opening the resolved path. The rejection diagnostic is
  `file path refused (outside game folder)`; its error return is `-13`.
- The open implementation supports write/create/truncate modes and invokes
  native `open` with mode `0666`; permissions remain subject to Android and
  the selected game directory. It also rejects directory handles.
- `nxhost_file_write`, `0xf0b00`, checks handle write permission and guest
  buffer validity. `nxhost_file_flush`, `0xf1a7c`, calls `fsync` at `0xf1b00`.

These bodies establish native file-writing support confined by the host path
policy. They do **not** expose a GSC write builtin, grant access to arbitrary
Android directories, prove symlink security, or prove actual phone storage
permissions. Do not treat the libc hook and the guest service as one API.

G contains two separate persistence paths:

| Path | Evidence and trigger |
|---|---|
| `players/config_zm.cfg` | `CL_UserConfigName`, `0x1020384`, returns string `0x1772110`. `CL_WriteUserConfig` clears dirty bit 1 and calls `Com_WriteConfigToFile` at `0x10203c0`. `CL_WriteUserConfigIfModified`, `0x10203d0`, requires `com_fullyInitialized` and `g_dvar_modifiedFlags & 1`. `Com_Frame_Try_Block_Function` calls it at `0x1020b90`. |
| Archived dvar contents | `Com_WriteConfigToFile`, `0x664bc0`, opens in directory `players` (string `0x11b5f18`), calls `Dvar_WriteVariables` at `0x664c1c`, then closes. `Dvar_WriteVariables`, `0x9ab578`, filters dvar flag bit 1 at `0x9ab620`. This proves a per-frame dirty-config path, not that arbitrary `setdvar` values acquire that flag. |
| `players/user_common.cgp` | `GamerProfile_WriteCommonProfile`, `0x74dbd0`, opens with `FS_FOpenFileWriteToDirForThread` at `0x74dbec`, writes **1000 bytes** at `0x74dc4c` and closes at `0x74dc88`. Strings `0x11be9d8` and `0x11be9e0` name directory and file. |
| `players/user_zm.cgp` / `user_mp.cgp` | `GamerProfile_WriteExeProfile`, `0x74dc98`, selects strings `0x11bea60` / `0x11bea70` using game-mode bit `0x10`, opens at `0x74dce4`, writes **1000 bytes** at `0x74dd40`, closes at `0x74dd78`. |
| Profile save trigger | `GamerProfile_SaveChanges`, `0xad0abc`, gates on profile status/dirty-or-new state and calls `GamerProfile_WriteSettings` at `0xad0c7c`. For controller 0, `WriteSettings` encrypts the two buffers and calls the exe/common writers at `0xad13b4` / `0xad13f4`. This does not establish every UI event that requests a profile save. |

`CScr_SetSavedDvar` exists at `0x68d334` and reads arguments from instance 1.
Its presence is not proof of availability to a server GSC, arbitrary key
creation, or a complete Save & Quit persistence contract.

### Unverified

No phone was connected or launched during this task. The following are the
next **three** experiments, in order; they cover every remaining acceptance
question. Use a separate lab copy/profile and back up saves/configs before
modded launches. Record APK hash, package hashes, map, logcat and file hashes.

1. **Package and precedence witness.** Build a project-owned compiled marker
   GSC with a unique dvar marker, a valid FF and IWD, plus the frontend manifest
   modeled on the owned DLC5 witness. Select it with the mobile toggle and
   verify execution, not just menu listing. Repeat with/without `modload.txt`
   and `mod.json` separately to establish their exact requirements. Put two
   different marker bodies at the **same canonical script path** in loose
   `scripts/zm/` and in the FF; repeat per-map and then IWD-only. Read the
   marker via the console, avoiding print calls. This resolves actual mobile
   FF/IWD compatibility, archive autoexecution, duplicate precedence, and
   whether mod-scoped overrides can replace the intended stock asset. Check
   both a stock BO2 map and a DLC5 map; success on one is not coverage of both.
2. **One print call per cold launch.** Use separate compiled witnesses for
   server `print("SQ_PRINT")`, `println("SQ_PRINTLN")`,
   `iprintln("SQ_IPRINTLN")`, and the exact reported `PrintLine` spelling
   (including any script helper definition). Capture `g_NoScriptSpam`'s dvar
   value, run enabled/disabled logging cases, and collect tombstones/PC plus
   before/after dvar markers. Compare the server failure against `0x43eb70`
   and the client-VM access range `0x43e5c8–0x43e740`; run the CSC equivalent
   separately. This distinguishes name-resolution failure, VM mismatch and
   downstream logging failure. A static anomaly alone is not a crash verdict.
3. **Persistence and write-root witness.** In that lab profile, change one
   known archived setting and one project dvar independently. Snapshot
   `players/config_zm.cfg`, `user_zm.cgp`, `user_common.cgp` before the change,
   after several frames, after returning to the menu, and after a normal
   restart. Verify values after a full process restart. If a script-reachable
   writer is established by the IO investigation, use it to round-trip a
   marker under `players/` and `players/savequit/`, including flush and error
   reporting. Otherwise record the missing GSC bridge as the blocker and
   test the native service separately; do not invent a builtin. Trace the
   actual resolved path and Android access failures. This resolves physical
   writable roots, directory creation, saved-dvar accessibility, profile-save
   timing, durability and reload behavior. Forced termination is a separate
   run after normal persistence works.

Until these pass, ship neither an assertion of PC package equivalence nor a
native IO patch. The next implementation step remains a compiled data/GSC
vertical slice for Android.

### Reproduction and evidence boundary

REA decompilation succeeded for the small native libraries and host file
service. The guest `Content_FindSingleMod` request returned a tool-call error
without usable decompilation; it was not retried. Guest conclusions use LLVM
disassembly, ELF symbols, strings and relocation records instead.

Use the hash table before inspecting a new extraction. Commands used here:

```sh
sha256sum <APK>/lib/arm64-v8a/libt6host.so
readelf -h <APK>/assets/guest/t6zm_guest.elf
nm -nC <APK>/assets/guest/t6zm_guest.elf
llvm-objdump -d --no-show-raw-insn --start-address=0x43eaec \
  --stop-address=0x43eba0 <APK>/assets/guest/t6zm_guest.elf
llvm-objdump -d --no-show-raw-insn --start-address=0x90a2e4 \
  --stop-address=0x90a584 <APK>/assets/guest/t6zm_guest.elf
readelf -rW <APK>/assets/guest/t6zm_guest.elf
```

For any other row, substitute its function address and bound disassembly to
the next symbol from `nm -nC`. String positions cited above were checked
against the section VA/file-offset mapping; do not assume that mapping for a
different build. Relocation-backed initializer records must be interpreted
with their target table and offset, not mistaken for an adjacent flat builtin
table. No extracted assets, decompiled source, or game binary is committed.

### Answer from a Requiem developer (2026-10-29)

Asked directly whether the Plutonium-PC persistence chain is viable on the port.

> "We are still working on enabling Requiem to load decompiled scripts like
> Plutonium. For now, if you want this to work, you should use gsc-tool and
> codluadec. As for cmdexec, that will require some testing; many dvars are still
> set to read-only."

What it settles:

1. **Raw/decompiled GSC is not enabled yet.** So a mod must ship compiled
   bytecode, as we already suspected from the DLC5 package.
2. **The toolchain they recommend is the one we use**: `gsc-tool` for GSC, and
   `codluadec` (its Lua sibling) for the frontend menu. That validates the build
   route and tells us the menu work is Lua-side.
3. **`cmdexec` is untested on the port and dvars may be read-only.** This is a
   direct risk to the persistence chain: `seta` on a read-only dvar would fail and
   there is no fallback behind it. It must be probed, not assumed.

#### Compiled format confirmed locally

`gsc-tool -m comp -g t6 -s pc` produces a file starting with `80 47 53 43 0d 0a 00
06` — byte-identical header to the compiled scripts shipped in the mobile DLC5
package, which also decompile cleanly with `-s pc`. The port therefore consumes
PC T6 bytecode, and `tools/build_mod.sh --compile-gsc` now ships exactly that.

### Persistence on the port: the engine writes it, not the console (2026-10-29)

Runtime evidence from the user's phone (T6Requiem 2.1.0-beta, Samsung SM-F971B,
game root `/storage/emulated/0/Emu/pluto_t6_full_game`). Read over adb, no game
or profile file was rewritten except the one test key, since restored.

What was tried, in order, each with one launch:

1. **Scripts from the mod's `mod.iwd` do not run.** The mod loaded
   (`fs_game\mods/probe-android` in `mods/probe-android/games_mp.log`, two
   matches on `zm_transit`), but a HUD-printing probe produced nothing on screen
   and no dvar.
2. **Compiled scripts in `scripts/zm/` do run.** The same bytecode
   (`zzz_sq_multi.gsc`, 3242 B, magic `80 47 53 43`) copied to
   `<root>/scripts/zm/` executed: a `setdvar` on an existing archived dvar
   (`g_banIPs`) appeared in `players/config_zm.cfg` at exit.
3. **`cmdexec` exists but is unreliable.** `cmdexec("seta g_banIPs …")` applied
   once, on the first pair of a run; a second pair in the same run did not, and
   a 20-key batch separated by `;` was rejected outright. No script error was
   logged or observed: the thread continued.
4. **A single `setdvar` per key is enough.** Final run with no `cmdexec` and no
   `writeconfig` at all:
   - `g_banIPs` (existing archived dvar) → `T6SQ-AUTOFLUSH`
   - `t6sq_probe_key` (appended to the config by the installer, empty) →
     `T6SQ-PERSIST`
   - `t6sq_ghost` (never declared anywhere) → absent

So the engine's own dirty-config path (`CL_WriteUserConfigIfModified`,
`0x10203d0`) flushes archived dvars without any console command, and only keys
that already exist with the archive bit are written.

**Architecture consequence:** the installer appends one idempotent block of
`seta t6sq_* ""` lines to `players/config_zm.cfg`, declaring the whole pool once;
runtime calls `setdvar` per key and never touches the console. This removes the
port's named risk on `cmdexec` and the per-command 1,022-byte cap from the
delivery path.

Still unverified: the maximum value length and key count of the port's config
(nothing here measures them), whether the per-frame flush can be interrupted
mid-write and what a half-written config then reads as, and the same behaviour on
PC (where the route used was `cmdexec`, not `setdvar`).
