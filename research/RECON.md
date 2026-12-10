# RECON — T6 Zombies Save & Quit

Custom (DLC5 port) maps against the generic save path (2026-11-05):
[dlc5.md](dlc5.md#part-h-custom-dlc5-port-maps-and-the-generic-save-path). The nine installed
usermaps contain no `setperk`, no `set_player_is_female`, no `buildables_built`
and no `buildable_stubs`, so the Die Rise stock-baseline refusals do not apply.
**Measured on device**: a `zm_factory` launch reports mapname `zm_factory`,
ui_gametype `zclassic`, location `factory`, level_mode `zclassic`, script
`zm_factory` at init and at round 1 (`sq_mi_round_done=1`), so
`live_launch()` is complete for a usermap and the generic path can store. The
mod's `main.gsc` loads on a usermap (`main yes, init yes`). An actual save and
resume on a usermap is still untested.

Buildable replay ordering and the current explicit missing-table report are
documented in [buildables.md](buildables.md#part-a-buildables-pc-stock-evidence-and-remaining-work); the stock evidence is PC x86 and
does not establish Android runtime behaviour.

Verified on 2026-10-29. Every line below was produced by a command run on this
host unless marked **Hypothesis**. Update this file, do not fork it.

Startup panel input control-flow audit and timeout removal (2026-11-03):
[panel.md](panel.md#part-e-startup-panel-input-audit-2026-11-03). The Android silent-input root
cause remains unverified; offline raw-button tests do not reproduce it.

Follow-up at `b24efde`: [panel.md](panel.md#part-d-android-startup-panel-blocker-audit-2026-11-03)
records the startup predicates, bounded-trace limitation and behavioural
30-second/warnings tests. Neither Android incident has an established cause;
no runtime patch or device deployment was made.

Pre-restore startup choice (2026-11-03):
[panel.md](panel.md#part-g-startup-choice-before-restoration--review-and-device-handoff) supersedes the deferred-choice
control flow above. Source ordering and offline checks are separate from device
acceptance; neither PC x86 nor Android aarch64 scheduling is established here.

Startup gate instrumentation (2026-11-03): `mod/_savequit_main.gsc::sq_map_start_hold`
records the initial player origin, angles and gate time; `mod/_savequit_transit.gsc::restore`
records the same values at replay and `verify` reports position and angle mismatches
separately. These are source-level observations for PC x86 and Android aarch64; no
new device comparison has been performed.

### Unverified

The cause of the Android delayed replay failure and whether the restored buildable
state survives the startup question remain unverified. On Android, run these
experiments with the same committed save:

1. Launch with explicit RESUME and record the gate and replay diagnostics.
2. Launch without an intent, wait at the question, select RESUME and compare the
   recorded gate and readback values with experiment 1.
3. Launch without an intent, select NEW GAME and verify the run starts without
   a map reload or any replay.

## 1. Targets

### 1.1 PC — Plutonium T6 (comparison target)

| Item | Path | Notes |
|---|---|---|
| Game data | `<BO2>` | 23 GB. `zone/all/*.ff` + `*.ipak`, `zone/english/`, `sound/`, `video/`, `binkw32.dll`. **No exe.** |
| Client exe | `<PLUTONIUM>/games/t6zm.exe` | 13 090 072 B, PE32 i386 (GUI), 9 sections, **stripped**. sha256 `2aff340f22f0c68bf46511c7bbc6167e4bb84524817f54cae08e8f60e6f9afc3` |
| Wine prefix | `<WINE_PREFIX>` | `config.json` → `"t6Path": "X:\\SSD2TB\\Games\\pluto_t6_full_game"`, `"lastGame":"t6zm"` |
| Mods | `…/Plutonium/storage/t6/mods` | present: `dlc5`, `mod_to_launch_mp_maps_in_zombies` |
| Usermaps | `…/Plutonium/storage/t6/usermaps` | 28 `zm_*` dirs |
| Raw scripts | `…/Plutonium/storage/t6/raw/scripts/zm` | `ranked.gsc`, `zzz_zm_location.gsc`, plus `.csc` visuals |
| Console log | `…/Plutonium/console.log` | 468 KB, fastfile load/unload trace — useful for zone dependency order |

Note: `storage/t6` also holds `players/`, `demos/`, `main/`, `zone/` — the
Plutonium profile dir. Save files for an eventual mod fit here or in the mod's
own folder; TBD.

### 1.2 Android — T6Requiem 2.1.0-beta (acceptance target)

APK `T6Requiem-2.1.0-beta.apk`, 34 901 125 B, sha256
`5f49507caf46e6f3e00c5cc03a62c5768cb0d2d33bb692e367e219ccb6e2f628`.
Extracted to `<APK>` (disposable).

Observed contents:

- `assets/guest/t6zm_guest.elf` — 32 187 732 B, **AArch64 ELF32, NOT stripped,
  108 269 symbols**. sha256 `6addeabea61ded13dc3b33a82197f287d29288e0a39549886530a50876925c71`
- `assets/guest/t6mp_guest.elf` — same build, multiplayer, 32 178 212 B
- `lib/arm64-v8a/` — `libt6host.so`, `libt6android.so`, `libmain_hook.so`,
  `libhook_impl.so`, `libfile_redirect_hook.so`, `libgsl_alloc_hook.so`,
  `libdxvk_d3d11.so`, `libdxvk_dxgi.so`, `libSDL3.so`, `libc++_shared.so`
- `assets/dxvk/upstream-3.1.1/`, `assets/dxvk/legacy-1.9.2/`
- `classes.dex`, `classes2.dex`, `classes3.dex`
- No game data in the APK: the port consumes the PC game folder at runtime.

Java package: `org.wiiucoop.bo2android` (JNI symbols
`Java_org_wiiucoop_bo2android_T6Native_native*` in `libt6host.so`).

**Interpretation (partly Hypothesis):** the guest ELF is a *recompiled* build of
the **Wii U** version of BO2 — evidence: aarch64 code, `ghidra_detail::reg_capture`
artifacts (Ghidra-assisted recompilation), and engine strings such as
`-- Native Plutonium mod query is not available on Wii U` and
`unresolved %s%s%s (%u arguments): not a builtin of this game and not in the
included scripts (Plutonium-only function?)`. Consequence: the mobile binary is
**not** the PC exe and is not byte-comparable with it; the GSC surface, however,
is the T6 one.

## 2. Engine findings on the save/load path

### 2.1 Present in the Android guest ELF (symbols, `nm`)

```
_Z14VerifySaveGameP8SaveGameP10SaveHeader     VerifySaveGame(SaveGame*, SaveHeader*)
_Z13G_PreLoadGamePP8SaveGamePi                G_PreLoadGame(SaveGame**, int*)
_Z10G_LoadGameP8SaveGame                      G_LoadGame(SaveGame*)
_Z15G_LoadMainStateP8SaveGame                 G_LoadMainState(SaveGame*)
_Z16G_LoadLevelStateP8SaveGame                G_LoadLevelState(SaveGame*)
_Z10ReadEntityP9gentity_tP8SaveGame           ReadEntity(gentity_t*, SaveGame*)
_Z17G_SaveWeaponStateP13weaponState_tP9gclient_t
_Z18CG_SavePlayerStatev                       CG_SavePlayerState()
_Z18CG_SaveWeaponStateP13weaponState_tP4cg_t
_Z28SaveMemory_CalculateChecksumP8SaveGame
_Z17SV_SaveSystemInfov
_Z22ItemParse_textsavegameP9itemDef_si
```

Strings: `GAME_ERR_SAVEGAME_BAD`, `G_PreLoadGame: savegame has wrong checksum
(%i, should be %i)`, `… wrong network protocol version`, `… wrong version`,
`sv_lastSaveGame`, `savegamenocommit`, `launchsavegame`, `textsavegame`.

### 2.2 Absent from `t6zm` (Android guest ELF)

No symbols named `G_SaveMainState`, `G_SaveLevelState`, or `G_SaveEntity` were
found. Real reader bodies are present, but symbol absence does not prove the
absence of every writer implementation. `MemFile_WriteDataInternal` at
`0xddb3c4` and `MemFile_WriteDataFlushInternal` at `0xddb188` remain present.
Shared error strings in the stripped PC executable do not establish full
reader/writer parity. See [engine-notes.md](engine-notes.md), section 2, and
`evidence/save-symbol-audit.txt` for the bounded search and reader addresses.

**Consequence:** no complete zombies savegame entry point has been identified.
Test the script/config persistence path below before justifying a native patch.

### 2.3 GSC surface

245 `Scr_*` symbols in the guest ELF. String `fopen` is present; no
`SaveAndQuit` / `saveandquit` token exists anywhere in either binary.

The registered file IO handlers have now been checked: `openfile`, `closefile`,
`fprintln`, `fprintfields`, and `freadln` all resolve to a stub on both targets
(guest `0x3941cc`, `nop; ret`; PC `0xa30d90`, `ret`). Complete guest enumeration
and PC candidate records are linked in [engine-notes.md](engine-notes.md).

## 2.4 Script-level file IO: the first hard signal

Grepping the *string tables* of both binaries (builtin names are stored lowercase
in the T6 script table; `getdvar`/`setdvar` are present, which validates the
method):

| token | guest ELF | t6zm.exe |
|---|---|---|
| `getdvar` / `setdvar` | 2 / 5 | 1 / 1 |
| `openfile` | 2 | 1 |
| `closefile` | 2 | 1 |
| `writefile` / `writeline` / `readline` | 0 | 0 |

Engine side, the guest ELF exports a complete FS write path:

```
008e1aac  FS_Startup(char*)
008de58c  FS_CreatePath
008e2534  FS_WriteFile(char*, void*, int)
008dec60  FS_FCloseFile(int)        <- file handles are ints
008e14b0  FS_ReadFile(char*, void**)
```

The script loader has `Scr_ReadFile(int, char*)` at `0x004da3b8`; it is not a
registered arbitrary-file-read builtin. The earlier inference that this symbol
proved script-reachable reads was incorrect. The registered `freadln` and file
write names point to the stubs listed above, despite the native FS write path.

Bonus finding: the guest ELF contains Plutonium-injected symbols
(`Scr_CustomScripts_Load_NotRetail`, `CustomScripts_LoadClient_NotRetail`,
`PlutoGetFunction_NotRetail`, `PlutoSayNotify_NotRetail`,
`Detour_Enter_NotRetail`, `PlutoGetMethod_NotRetail`). The mobile build therefore
carries Plutonium's script extensions, including runtime custom-script loading.

## 2.5 The BO3 reference is on this machine (compiled only)

Steam Workshop content for BO3 (app `311210`) is installed at
`<STEAMAPPS>/workshop/content/311210/`:

| folder | mod | Title |
|---|---|---|
| `2942053577` | `zm_qol_mod` | Ultimate Experience Mod, Public v1.3.4 |
| `3035353403` | `zm_qol_mod` | Ultimate Experience Mod, Beta v1.3.4 |
| `3667377161` | `zm_bo3_reforged` | BO3 Reforged, Public 0.0.6-001 |
| `3694474709` | `zm_bo3_reforged` | BO3 Reforged, **Beta-0.0.6-001** (the build whose Workshop text advertises Save & Quit) |

**No GSC source ships with either mod.** Content is `*.ff` (+ `*.xpak`, `*.sabs`),
plus UEM's `zm_mod.rar` which contains a single stale `zm_mod.ff` (190 MB,
2024-10-14), not scripts. `strings` gives no script tokens: the GSC is compiled
bytecode inside the fastfile. Reading the implementation therefore requires a
T7 `.ff` unpack + GSC decompile, which is a side quest, not the main line.

Exact local evidence, inspected 2026-10-29:

| Workshop item | Installed title | `zm_mod.ff` mtime | SHA-256 |
|---|---|---|---|
| `2942053577` | UEM Public v1.3.4 Build-001 | `2026-10-09 22:36:17 +0200` | `d1857aee6dbd16ae141c7de92f931a18bd490a46e7f4e95a3e146590489e639c` |
| `3667377161` | Reforged Public 0.0.6-001 | `2026-10-09 22:24:58 +0200` | `93737870d052b67e3265e6453e5e01612efba098318919731960af79c8ac4b50` |
| `3694474709` | Reforged Beta-0.0.6-001 | `2026-10-09 22:24:56 +0200` | `7360287d0707fe9e99e62ba793cf7a46f27b789650514ccba24acb8729a7f030` |

The installed `workshop.json` for Beta `3694474709` explicitly advertises
match Save & Quit; UEM's inspected public text advertises cloud persistence of
player progression. Neither package provides a source-level persistence
primitive, file path, or Save & Quit field schema. See `research/prior-art.md` (part A)
for URLs and the experiments required to prove those implementation details.

### 2.6 BO3 Reforged Beta: reported save error

The [Beta Workshop comments](https://steamcommunity.com/sharedfiles/filedetails/?id=3694474709), accessed 2026-10-29, contain Glassy's 23 August 2026 report that Save & Quit failed with “file unfound”; Sphynx's 24 August reply acknowledges issues after changes, without identifying a file or cause. This is a user report, not a reproduced engine finding. The controlled reproduction protocol and confidence assessment are in `research/prior-art.md` (part A), section 6.

## 2.7 The mobile DLC5 package (user-supplied, `<REQUIEM_DLC5>`)

This is the **mobile** build of DLC5, i.e. the adapted one, 9.1 GB. Its layout is
a game-root overlay:

```
Requiem_DLC5/
├── mods/dlc5/          mod.json, mod_load.ff, mod_patch.ff, mod_load.ipak,
│                      mods.iwd, *.sabs/*.sabl (audio)
├── usermaps/zm_<map>/  zm_<map>.ff, en_zm_<map>.ff, mods.iwd, ipak
└── scripts/zm/zm_<map>/{reviveIconFIX.gsc, zzz_protoround.gsc, zzz_zm_roundfix.gsc}
```

Two facts that change how we ship:

1. **The per-map script convention is real and in use on mobile**, exactly as the
   user described: `scripts/zm/zm_theater/`, `zm_moon/`, `zm_pentagon/`… one
   folder per map, small files per concern.
2. **Those `.gsc` are compiled bytecode, not source.** They start with the `GSC`
   magic and a version word, and carry the source path `t6/scripts/zm/…`. Same
   for `mods/dlc5/mods.iwd`, which stores `scripts/zm/*.gsc` compiled. This is
   what "uncompiled GSC is a known issue" means: **the port loads compiled
   bytecode only**, so a plain-text `.gsc` on the phone is ignored.

Consequence: a mobile iteration does not need a fastfile rebuild. Compile one
script with gsc-tool, drop the bytecode in `scripts/zm/` or `<map>/`, restart the
map. That is a much faster loop than the `mod.ff` route, and it is how the DLC5
port itself ships its fixes.

Also visible in the compiled `zzz_protoround.gsc` / `zzz_zm_roundfix.gsc` string
tables: the mobile build still uses `initial_round_wait_func` and
`_round_start_func`, with a `mapname` guard listing `zm_prototype`, `zm_asylum`,
`zm_sumpf`, `zm_factory`, `zm_coast`, `zm_moon`, `zm_temple`, `zm_pentagon`,
`zm_cosmodrome`. Those are the same hooks our resume sequence depends on.

**Scope of this evidence (user warning, same day): DLC5 is only the ported
BO1/WaW maps.** Stock BO2 maps (TranZit, Buried, Mob of the Dead, Origins…) are
native T6 maps and may expose different entity names, different hooks, or no
per-map script at all. Nothing above transfers to them by default.

The per-map inventory now covers three of the seven native BO2 base/patch
pairs on **PC x86**: `zm_transit`, `zm_prison`, and `zm_tomb`, alongside
`patch_zm`. See [stock-maps.md](stock-maps.md#part-a-stock-bo2-map-conventions-and-restore-boundaries) for exact GSC citations,
script counts, authored door groups, power/craftable/quest owners, and
reproduction commands. That report retains its original three-map scope. The later
[stock-maps.md](stock-maps.md#part-b-stock-bo2-compatibility-beyond-green-run) audit (2026-11-04) covers the six
non-Green-Run patch zones, including `zm_buried`, `zm_highrise`, `zm_nuked`
and `zm_transit_dr`, with a per-mechanic matrix, proposed named refusals and
a work order. Its [hashed inventory](evidence/map-compatibility-inventory.json)
records 697 script assets and the four operation errors on two Origins `.gsh`
inputs; those bodies were not used. Nuketown and bounded Die Rise are adapter
candidates; Mob/Origins need a state design, and full Buried needs actor/maze
closure. All remain outside current v6 acceptance. Static PC evidence does
not establish Android parity or a working restore. Remaining uncertainties
and the next three experiments are listed in that document's **Unverified**
section.

Buried's detailed static capture study (2026-11-05) is in
[buried.md](buried.md#part-a-buried-mechanics-and-capture-model): classic identity is `zm_buried` /
`zclassic` / `processing`; Leroy barriers have deleted and retained-hidden
branches, maze state uses semantic blocker IDs, piano consumption uses
`got_easter_egg_reward`, ghost rewards recur on a saved round schedule, and
Leroy can lock the box through `magic_chest_movable`. Each finding cites the
PC stock generated body and line range. Full actor/buildable/quest closure,
Paralyzer heat and Android replay remain unverified; this is not acceptance.

## 3. Open questions that gate the design

0. **Reference correction (user, 2026-10-29): the BO3 Zombies Save & Quit is a
   MOD, not a native engine feature.** It ships inside two overhauls by the same
   author, "sphynx": **UEM (Ultimate Experience Mod)** and **BO3 Reforged**. So
   the reference implementation is script-level and must be *isolated* from a
   larger framework, not read as a standalone mod. The whole question becomes:
   can T6 script reach the same persistence primitive the BO3 mod uses (file
   write from GSC, archived dvar, or a save slot)? `scout` documents the exact
   primitive and the files/functions that implement it; `owl` looks for its T6
   equivalent (handler address or "absent").

1. Which file-write primitive is reachable from GSC on (a) Plutonium PC,
   (b) the Android port? Without one, persistence needs a native hook.
2. Is there any hook/plugin mechanism for the Android port (it ships
   `libmain_hook.so`, `libhook_impl.so`, `libfile_redirect_hook.so` — the host
   already redirects files, so a save file may be writable through the shim)?
3. What exactly does BO3 serialize for Save & Quit, and what is the minimal
   subset that reproduces a correct zombie round resume on T6?
4. Which per-map state must be captured for craftables (Buried, TranZit,
   Mob of the Dead, Origins…)? Needs a per-map inventory of the quest state.
5. Can a mod force the round boundary? (`level.round` / `zm_round` / end-of-round
   hooks in `_zm.gsc`) — determines whether the save triggers on the last zombie
   death or on a menu action.

## 4. Environment notes for the team

- REA MCP is attached to this project's research agents. Its **Android provider
  is not configured** (`REA_JADX_MCP_JAR` unset): `inspect_android_package` fails
  with `capability_unavailable`. Use the archive route (`open_binary` on the
  APK), plain `unzip`, `readelf`/`nm`/`objdump` on the guest ELF, and REA native
  analysis (`open_binary` on `t6zm.exe` / guest ELF) instead.
- The guest ELF being symbolized makes native work on the mobile target cheap;
  use it as the readable reference for engine semantics, then confirm the same
  behaviour on `t6zm.exe` before claiming PC parity.
- `zone/all/*.ff` are the game fastfiles. Plutonium mods can pair a `mod.ff`
  with a ZIP-format `mod.iwd`; the working `mod_to_launch_mp_maps_in_zombies`
  witness keeps its GSC source under `scripts/zm/` in the IWD, and its log
  proves source loading from raw.

## 5. Build-chain findings

The verified offline production route, current tool versions, witness hashes,
and per-step commands are in `research/tooling.md`.

- OpenAssetTools v0.34.0 Linker emits a T6 `mod.ff` from a zone containing a
  project-owned marker rawfile. Its Unlinker successfully lists both witness
  fastfiles.
- gsc-tool 1.6.2.364 parses T6 PC source with
  `-m parse -g t6 -s pc -y`; the source is then packaged under `scripts/zm/`
  in the ZIP-format `mod.iwd` rather than packaging compiler output. The build
  refuses a missing validator, input collisions, or any staged GSC that fails
  this parse before publishing artifacts.
- `mods/dlc5/console_zm.log:840-908` proves this Plutonium build loads GSC
  source from raw. The working MP-map witness IWD contains seven such source
  files.
- Repository scripts build, deploy with an explicit `storage/t6` write guard,
  inspect/extract FFs, and dump the guest ELF symbol table. No runtime test was
  performed in this phase.

## 6a. State layouts and persistence audit (2026-10-29)

[engine-notes.md](engine-notes.md) records the independently checked guest/PC
scoreboard offsets, held weapon/ammo/perk/offhand layouts, reader limitations,
and the complete 1,516-row guest server builtin inventory. `G_SaveWeaponState`
(guest `0x74b350`, PC equivalent `0x81f000`) copies floats in memory; it does
not serialize a savegame. The report cites the retained REA slice Evidence.

The guest registers a real `cmdexec` extension (server wrapper `0x90b9bc`,
implementation `0x90b82c`) that queues console text. The native `seta` handler
`0x9aa708` sets archive flag 1, and `Com_WriteConfigToFile 0x664bc0` emits
archived dvars through `Dvar_WriteVariables 0x9ab578`. PC has corresponding
native `seta 0x409dc0` and `writeconfig 0x49ea70` paths. Script access to these
commands on the running PC Plutonium client is not established by its exe alone.

`setsaveddvar` (guest `0x68d334`, PC `0x7be970`) is client script only and
requires a preexisting dvar with flag `0x1000`. It is not evidence of an
arbitrary new profile save slot or an immediate disk flush. This corrects the
profile-persistence interpretation in the earlier paused status note.

### Unverified

Restart durability, actual output path, payload bounds and commit behavior
need a dedicated compiled `cmdexec`/`seta`/`writeconfig` probe on the guest,
then a PC runtime extension audit and equivalent probe. No game test was run.
Per-map quest/craftable field names and full PC native save-reader parity
remain open; the report gives the next three concrete experiments.

BO3 reference follow-up (scout mission return, 2026-10-29): no persistence
function or output file was identified. Sections 2.5 and 3 remain an inventory
and an open question, respectively; no BO3 API or equivalence to the guest
config route is established. See `engine-notes.md`, “BO3 reference follow-up”.

### Iteration 2: reader bodies, PC tables and bounded writer result

The static report now independently maps PC behavior equivalents (these are
inferred names, not PC symbols): `CG_SavePlayerState 0x6a8750`,
`CG_SaveWeaponState 0x7e1bc0`, `ReadEntity 0x839e00`,
`G_LoadLevelState 0x83a2b0`, `G_LoadMainState 0x83aa20`, and load orchestration
`0x6ab3a0`. Entity size is `0x31c`; PC client stride is `0x57f8` versus guest
`0x5808`. PC native level base `0x2338780` is corroborated by the same sequence
of read destinations as guest `level 0x2f9da00`. Evidence:
`evidence/{guest,pc}-reader-audit.asm` and `evidence/guest-reader-graph.json`.

The guest direct graph reaches MemoryFile writing through animation helpers:
`G_LoadLevelState` call `0x745c4c` → `XAnimLoadAnimTree` call `0xff62d4` →
`XAnimLoadAnimInfo` call `0x59f2cc` → `MemFile_WriteDataInternal 0xddb3c4`.
That last branch tests `MemoryFile+0x28`. No direct path from the audited
readers to `FS_WriteFile 0x8e2534` was found; indirect calls are not resolved.
Therefore **no complete writer identified** is the bounded result; “readers
only” or “no writing path” would be incorrect.

Native PC builtin inventory is now independent of guest signature joins:
`evidence/audit_pc_tables.py` extracts **2,069 rows including 1,516 server
rows** using 14 table bounds from actual PC resolver bodies. Full names/handlers
and raw words are in `evidence/pc-builtins.{json,tsv}`; bounds/dispatch evidence
is in `evidence/pc-resolvers.asm`. Runtime extension inventory remains separate.

Core FF re-extraction succeeded: 209 scripts, zero errors. Generic script-owned
buildable fields and their writers, plus door hack callbacks, are documented in
`engine-notes.md` with original bytecode hashes/export offsets. Preparatory
extraction of ten stock map base/patch zones yielded 683 assets with nine
reported inventory/CLI-extension issues. `evidence/script-extraction-audit.json`
retains exact inputs and limitations; it is not a finished per-map schema.

### Unverified: boundaries assigned by the revised static brief

- PC `G_PreLoadGame` / `VerifySaveGame` identities remain unresolved. All three
  preload error strings were located; no absolute 32-bit pointer to their
  starts was found in the entire hashed PC file. This is not proof of absence.
  `evidence/persistence-artifact-audit.json` retains offsets and search limits.
- The local bootstrapper (SHA-256
  `684e8844ec6a7451e13a68afcf12a23436404a63ed6f1b4099cf3329205c257c`)
  registers `cmdexec` at `0x12b3c064` with handler `0x12b39f30`. Its command-sink
  selector compares `IW5 MP`; binding this component to **T6 Zombies** has not
  been established. Do not use this registration as a T6 availability verdict.
  Evidence: `evidence/pluto-cmdexec-audit.asm`. No game was launched.
- BO3 Reforged beta `zm_mod.ff` SHA-256
  `7360287d0707fe9e99e62ba793cf7a46f27b789650514ccba24acb8729a7f030`
  was actually tried with OAT 0.34.0 `--list`, which exited 1 with
  `Could not create factory for zone 'zm_mod'`. The T7 persistence primitive
  remains unknown; `evidence/bo3-reference-attempt.txt` retains the attempt.
- Per-map semantics are assigned to task `82f59812`; PC/runtime script surface
  to `24c748a7`; BO3 primitive to `58b0bbde`; feasibility/implementation plan to
  `c5d53663`. The next three concrete experiments and estimated effort are in
  `engine-notes.md` §Unverified. No runtime parity or feature acceptance follows
  from this static delivery.

## 6. PC Zombies GSC extraction and round-driver source

Verified extraction, hashes, public-dump comparison, symbol/file offsets and
reproduction commands are in [gsc-sources.md](gsc-sources.md#part-a-t6-zombies-gsc-sources).

- OAT Unlinker v0.34.0 lists then extracts 209 ScriptParseTree assets from
  `common_zm.ff` (10), `patch_zm.ff` (199), `code_post_gfx_zm.ff` (0).
  They are T6 v6 bytecode, not source. gsc-tool 1.6.2.364 disassembles and
  decompiles all 209 with zero errors; the input FF hashes stay unchanged.
- `patch_zm.ff` owns `maps/mp/zombies/_zm.gsc`, raw SHA-256
  `ae9fa4952fbd43353a91eb75236d403ac0454163460670dacb88d00456391ddf`.
  Its 168 binary export names/order agree with the disassembly and the public
  Plutonium dump at commit `2d8440321602f22f63f5335817110d60ddf223d5`.
- In this **PC** script, `round_think` (bytecode file offset `0xed14`) launches
  spawning before notifying `start_of_round`, calls round_wait, notifies
  `end_of_round`, performs state changes, increments round_number, waits in
  round_over, then notifies `between_round_over`. Android parity and a safe
  runtime save/restore hook remain **Unverified** in the linked report.
- Reusable pipeline: `python3 tools/gsc_sources.py --help`. Verified artifacts
  in the extraction task's worktree: `artifacts/gsc-sources-verified/`.
## 7. PC script resume sequence (2026-10-29)

[resume.md](resume.md#part-a-resume-sequence-in-the-pc-t6-round-driver) records the supplied `patch_zm/_zm.gsc`
source and disassembly identities, function/line references and code-position
labels. `init_player_levelvars`, not `init_levelvars`, waits at line 933;
line 1130 initializes the gate, whereas lines 349/513 set it on alternative
startup paths. The synchronous initial-wait callback precedes the round loop
(3400–3401); `start_of_round` follows threaded spawner launch (3459–3460).
Direct `startRound=10` reconstructs health/budget but differs from progression
from 1 in spawn-delay reduction count and transition speed scalar
(835–925 versus 3496–3508). Measured 2026-11-14: exactly one step of each, and
`level.zombie_move_speed` is the floor of the walk/run/sprint dice roll, not a
velocity ([resume.md](resume.md#part-c-the-startround-reconstruction-gap-spawn-delay-and-run-cycle)). Restore actual saved scalars
for that contract.
Mod loader ordering, concrete settings setter and Android parity remain
unverified; the report lists the next three experiments. No runtime test ran.

## 7b. Android loader, printing and persistence audit

Android is the project acceptance target (user direction, 2026-10-29).
See [t6requiem-port.md](t6requiem-port.md#part-f-t6requiem-android-port-loader-printing-and-persistence) for artifact SHA-256 identities, exact
symbols/instruction addresses, static findings and the three runtime experiments.

- Host `libt6host.so:SDL_main`, `0x89f38–0x8a10c`, creates `/mods` and
  supplies `t6r_modspath`; guest `Content_FindSingleMod`, `0x1022f0c`,
  recognizes `mod_load.ff` or `mod.ff`. The frontend separately reads
  `modload.txt` (`Content_PublishManifest`, `0x1023af0`). PC package equivalence
  is not established; the current build packages source-text GSC.
- Guest `scrcustom_load`, `0x90a2e4`, scans loose scripts before corresponding
  loaded-zone assets. `scrcustom_scanZones:0x90a018–0x90a040` skips a canonical
  path already loaded. This is not physical FF mount order or proof of stock
  script replacement.
- Guest common/server `println__dup1:0x43eb70` calls client-instance `print`
  (`0x43e5c8`) rather than server `print__dup1` (`0x43e744`). This is a concrete
  VM mismatch candidate; a runtime crash diagnosis remains **Unverified**.
  `iprintln` uses a separate server-command path (`0x7c05cc`).
- Host `nxhost_file_open:0xefc08` supports writes and checks game-folder
  confinement through helper `0xf000c`; native capability is not a GSC builtin.
- Guest `CL_WriteUserConfigIfModified:0x10203d0` is called per frame at
  `0x1020b90`; it writes archived dvars to `players/config_zm.cfg` when fully
  initialized and dirty. Profile writers `0x74dbd0` / `0x74dc98` separately
  write 1000-byte `players/user_common.cgp` and `user_zm.cgp` buffers through
  `GamerProfile_WriteSettings`. Physical phone permissions and GSC persistence
  remain **Unverified**, with an explicit experiment in the linked report.
## 8. Artifact availability check (2026-10-29)

- The historical `artifacts/gsc-sources-verified/` extraction described in
  `gsc-sources.md` (part A) was not found in the main checkout or any of the seven
  registered worktrees during this check. A targeted `find` for
  `source/patch_zm/maps/mp/zombies/_zm.gsc` and the verified manifest returned
  no paths; a search for `_zm.gsc` under `<T6_SCRATCH>` also returned none.
  The recorded hashes remain provenance, not a claim of current availability.
- PC candidate for further runtime analysis:
  `<PLUTONIUM>/bin/plutonium-bootstrapper-win32.exe`,
  19,154,736 bytes, SHA-256
  `684e8844ec6a7451e13a68afcf12a23436404a63ed6f1b4099cf3329205c257c`.
  Presence, size and digest were checked with `ls -l` and `sha256sum`.
- The BO3 Reforged beta directory in section 2.5 still contains `core_mod.ff`,
  `zm_mod.ff`, `en_core_mod.ff`, `en_zm_mod.ff` and `T7Overcharged.ff`, confirmed
  by a local file listing. No extraction or game launch was performed.

### Unverified

The bootstrapper's precise runtime role and builtin-handler registration are
not established by this availability check; they require binary evidence.

## 9. Frontend menu feasibility (2026-10-29)

Full commands, hashes, instruction offsets, limitations and next three
experiments: [panel.md](panel.md#part-h-t6-saved-games-frontend-feasibility).

- Installed OAT 0.34.0 cannot compile new textual T6 menu/menulist assets:
  both local probes fail with missing asset; pinned release source
  `ObjLoaderT6.cpp:411-412` disables the loaders. A project-owned text Lua
  rawfile builds into a T6 FF and extracts byte-identically (`cmp` exit 0).
- PC `patch_zm.ff` contains stock `ui/t6/listbox.lua` and listboxbutton;
  existing local mod Lua uses `CoD.ListBox`, scrollbar, focus/click handlers
  and MainLobby button injection. Source availability is not a runtime test.
- PC `maps/mp/gametypes_zm/_menus.gsc::onmenuresponse`, locally decompiled
  from `patch_zm.ff`, waits for `menuresponse, menu, response` (line 66) and
  opens named menus (lines 78/89); its connect loop is player-scoped.
- Android guest `PlayerCmd_OpenMenu:0x874b80` resolves menu indices and
  sends server commands; `Cmd_MenuResponse_f:0xa1f818` passes two strings
  into an entity script thread at `0xa1fc58`. `GScr_NewHudElem:0xa2a6bc`
  allocates gameplay HUD elements; frontend rendering is not established.
- Android guest `hksL_loadfile_FastFile:0x1048cf0` tries mod Lua before
  fallback sources; seam `0x103b234` uses `FS_FOpenFileRead`/`FS_Read`.
  `LUI_InjectMap_AddButtons:0x10c2938` installs button callbacks, and
  `LUI_CoD_LuaCall_Exec:0x10818a8` reaches the command buffer.
- Android guest `LUI_CoD_LuaCall_GetMaps:0x108f5c4` exports in-memory map
  entries with loadName/name/mapPackTypeIndex; table-name helper
  `0x1069ef8` returns `zm/mapsTable.csv`. Custom-map completeness is not
  proved by that table or by PC usermap directory conventions.

### Unverified

Recommended route is Lua LUI with the stock list. Package loading before
hosting, persistent-index IO, Android controller/visual behavior, custom map
launch context and complete map discovery remain runtime acceptance gates.
No end-to-end frontend route has been demonstrated on both targets.

## 10. Recovered native round-counter and Moon attribution evidence

Documentary port from superseded commits `3c1d6c9` / `4ab42db`; see
[engine-notes.md §5](engine-notes.md#5-native-round-counter-and-bounded-moon-wrapper-evidence).
Android guest `GScr_SetRoundsPlayed` (`0x0079dd60`, size `0x30`) reads a script
integer and stores it at native `level + 0x2f90` (store `0x0079dd80`, pointer
relocation `0x01905e58`, level `0x02f9da00`), with no transition call in that
body. PC name occurrence is file offset `0x007e85c4`; the current independent
PC builtin inventory gives table row `0x00d43c48`, handler `0x008530e0`.
These are distinct builds; behavioral parity and PC field semantics remain
unconfirmed. Native target hashes are in engine-notes' target table.

[resume.md](resume.md#part-h-round-hook-attribution-verification-iteration-2) retains the three full
script/log digests and log lines 4265, 4298 and 4523: PROTOROUND installation,
MOONSPLASH installation and MOONSPLASH wrapper print respectively. The exact
PROTOROUND execution message has zero occurrences in that hashed PC Moon log;
this is bounded absence, not proof of nonexecution in other sessions. No
Android runtime behavior, stock save hook or round-N re-entry follows from it.
The stock PC lifecycle remains owned by [resume.md](resume.md#part-a-resume-sequence-in-the-pc-t6-round-driver),
including its open installation/runtime experiments.
## 11. BO3 compiled-mod persistence probe (2026-10-29)

[prior-art.md](prior-art.md#part-b-bo3-mod-internals-persistence-probe) and
[evidence/bo3-mod-internals.json](evidence/bo3-mod-internals.json) retain the
four-package inventory, 110 FF hashes, exact tool calls and plaintext offsets.
OAT 0.34.0 fails all 24 individual list/extract probes; gsc-tool 1.6.2.364
advertises T7 but rejects the FF container. No script asset was recovered.
All four `UEM/config.cfg` assign `set savedata ""` at byte offset `0x1144`.
All four `T7Overcharged.ff` are identical PE x86-64 DLLs (PE header `0x120`,
machine `0x8664`), not fastfiles. Save & Quit's actual persistence primitive,
script owners and builtin calls remain **Unverified**. The report records
three next experiments; no game launch or installed-file mutation occurred.


## 12. Script surface / newer PC persistence witness (2026-10-29)

[plutonium-gsc-api.md](plutonium-gsc-api.md) consolidates the native inventories,
official Plutonium load/replacement contract and persistence limits. Its PC
marker observation is retained in `evidence/gsc-api-pc-markers.txt`:
`t6sq_probe_a`, `t6sq_read` and `t6sq_v3_read` contain `early`.
This proves file contents only. `notes/STATUS.md:107–125` attributes `t6sq_read`
to v2 after relaunch, whereas `tools/probe/zzz_sq_probe.gsc:1–9` says v2 left
no trace. No dated process/deployment chronology resolves this contradiction
or establishes the origin of `t6sq_v3_read`. The API report's Unverified section
specifies a two-script fresh-nonce test. The bootstrapper candidate's unresolved
T6 binding remains a separate static-analysis limitation.

### Unverified

PC restart round-trip, Android restart acceptance, payload/key-count limits, crash durability and
`setsaveddvar` output/flush remain unmeasured. The 1,022-byte formatter bound is
established for the guest, not independently measured for PC. Forum search was
blocked by Cloudflare; the API report records exact queries and next three
experiments. No game/prefix writes occurred in this task.

## 13. Offline v1 save contract (2026-10-29)

[storage.md](storage.md#part-c-save-format-v1-executable-offline-contract) owns the protocol design and source
cross-references for task 12542700. `_savequit_schema.gsc` is the unique registry;
`tools/test_roundtrip` exercises the schema-driven Python reference codec and
fixed dvar-bank lifecycle. This is an offline contract, not engine evidence.

### Unverified

No new engine facts or Android acceptance are claimed. Actual GSC codec,
command/flush adapter, archive capacity, directory recovery under config
corruption and physical `writeconfig` durability remain unimplemented/unproven.
The report lists the next three experiments and distinguishes logical
between-key interruptions from truncation during a whole-config rewrite.

### Offline contract iteration 3 (2026-10-29)

`storage.md` (part C) documents dead-directory reuse and persisted bank indexes.
`tools/test_roundtrip` now passes 22 tests, including 9,000 different-map
write/destroy cycles with a single directory ordinal and restart listing with
payload reads forbidden. `tools/test_build_mod.sh` and
`tools/build_mod.sh --compile-gsc` both exit 0 in the task worktree. These are
protocol/build checks only; no new engine behavior or Android acceptance is
claimed. Physical config durability and engine integration remain Unverified.

## 14. GSC storage implementation (2026-10-29)

[storage.md](storage.md#part-b-gsc-storage-core-offline-implementation-evidence) owns the implementation evidence for
forge task 331ef24a. The unchanged Python reference's current 16-slot, 8-chunk
banks are now implemented by the GSC codec/hash/slot libraries; 304 names match
the installer exactly. The earlier 64-slot capacity text is historical.
Retained source digests and 38 passing offline tests plus six-script compiled
build output: [storage-core-offline.txt](evidence/storage-core-offline.txt).
No game/profile writes or new native engine findings occurred.

### Unverified

The source-level runner and compiler do not prove T6 VM execution or Android
acceptance. Capture/replay hooks remain absent, and physical config flush
atomicity is not established. The owned report lists three runtime experiments.

## 15. Inter-round state capture (2026-10-29)

[capture.md](capture.md#part-a-state-capture-at-the-inter-round-boundary) owns the capture contract for forge task
`fb74dac5`. `mod/_savequit_capture.gsc` fills every schema field from live
state, validates it through the codec and publishes it with
`_savequit_store::write`; failures set `level.sq_error` and write no key.

Verified statically on owned PC bytecode: `getdvar("mapname")` is the map key
(`_zm_ffotd.gsc:10,13`); doors come from `getentarray("zombie_door",
"targetname")` with `_door_open` (`_zm_blockers.gsc:30,48,705,716`); craftables
from truthy `level.buildables_built` keys (`_zm_buildables.gsc:25,1622`);
equipment from `level.zombie_equipment_list` plus `hasweapon`; weapons from
`getweaponslistprimaries`/ammo builtins; perks from `player getperks()`.
Path-dependent spawn scalars `level.zombie_move_speed` and
`level.zombie_vars["zombie_spawn_delay"]` are captured as first-class `decimal`
fields, because the Android Town probe showed that setting only the round number
leaves them at round 1 (`research/resume.md` (part G)).
TranZit mapents contain 22 `zombie_door` triggers, `(label, origin)` unique for
all 22, so the runtime door id needs no per-map table.

`tools/test_roundtrip` ran 50 offline tests (12 capture cases) when this task
closed, and `tools/build_mod.sh --compile-gsc` compiled the six scripts that
existed then; after the wiring task merged (§19) the same tree carries 81 tests
and 13 compiled scripts. Vectors are only
indexed, never measured with `.size`: `Scr_EvalSizeValue` (guest `0x91b4d0`)
raises a script error on any non-string, non-object value, which would kill the
round driver that calls the capture synchronously. A source lint test guards the
construct because the offline shim models a vector as a JS array. This task
installed no boundary hook — a bounded probe was prepared under
`tools/probe/capture-boundary/` and remains unexecuted; §19 is what wires the
`between_round_over` hook to it. No game/profile write, no Android acceptance.

Tooling fix in this task: `tools/gsc_sources.py` records Unlinker `--list`
`script, ,path` entries as `marked_not_extracted` instead of failing the
inventory comparison, so `zm_transit_patch.ff` now extracts with 0 errors.

### Unverified

No live capture, readback or probe installation was run. Android parity of the
getters, `getperks()` semantics, door-id stability across restarts, and the
post-increment boundary all remain open; see the owned report.

## 16. Android initial-round hold (2026-10-29)

Town solo runtime: custom `initial_round_wait_func` enters at 2050 ms, startup
flag waiter returns at 3850 ms while held; release at 27450 ms sees no axis
actors. Assigning round 10 yields HUD 10 and sampled actor health 1045, but
speed=1 and spawn delay=2 remain from round-1 initialization. Remaining spawn
budget observed at its notification is 32, not an exact initial-total sample.
Evidence, scope, reproduction and next experiments:
[resume.md](resume.md#part-g-android-round-gate-town-runtime-probe),
[evidence/android-gate/markers.log](evidence/android-gate/markers.log).
This proves a Town callback hold, not interception of the startup flag producer
or exact/full Android resume acceptance.

The seam itself — the only stock point before the round spawner — is now proven
statically at bytecode level and re-checkable offline:
[resume.md](resume.md#part-b-resume-injection-point-the-stock-seam-before-the-round-spawner) with
`tools/check_resume_seam.py` (seven invariants, pinned `_zm.gsc` digest). The
`_zm.gsc:933` wait and the `:1130` flag_init are not holds on the spawner.

## 17. Loose-script installer packaging (2026-10-29)

[release-packaging.md](release-packaging.md#part-d-installer-packaging-evidence) owns filesystem-only evidence
for task ae6e2c8a. `tools/install_savequit.py` installs compiled scripts without
using a mod slot, declares missing archive keys, snapshots affected files and
supports verification, uninstall and a standalone Android ZIP. Copied real PC
configuration and empty-config lifecycle evidence is recorded in
`evidence/installer/config-lifecycle.json`. No live profile was changed.
Android on-device application and runtime acceptance remain **Unverified**.

## 18. GSC input surface and pause-menu context (2026-10-29)

[input-and-quit.md](input-and-quit.md#part-a-gsc-input-surface-and-pause-menu-script-context-pc--android) owns the evidence for task
b8406a41. Generated excerpts:
`evidence/gsc-input-pause-excerpts.{sh,txt}`, `evidence/gsc-input-builtins.txt`.

- Both targets register the **same 1 760 builtin ids** (2 069 rows over 14 tables).
  Guest table names are lost; join on the id, not on the guest symbol.
- **No direction/dpad/axis/key-state builtin exists** on either target. The input
  vocabulary scan returns 35 rows: 16 real gameplay-button reads, one device-class
  query (`gamepadusedlast`), one label (`getenterbutton`), a `buttonpressed` that
  always returns `0`, and stubs for `getnormalizedmovement`,
  `getnormalizedcameramovement`, `getcontrollertype`.
- **`precachemenu` registers a menu name at runtime** into server configstrings
  `0x80a`–`0x829` (32 slots); `openmenu` indexes that block and sends `"N <i>"`
  plus a LUI `"D … open_ingame_menu …"` notify. The zone-level menu list is not a
  prerequisite; the client-side menu/LUI **asset** still is.
- **The native pause gates the whole server game frame**: `SV_RunFrame`
  (`0xf7cabc`) skips `G_RunFrame` (`0xa40438`) when `svs+0x2fc != 0`, and
  `G_RunFrame` is where `VM_Resume` (`0xa40fb0`, `0xa4132c`) and
  `G_UpdateHudElemsToClients` (`0xa41628`) run. No setter of that byte was located.
- **No script hook on the pause menu's Quit.** The only script-visible voluntary
  quit is the stock `menuresponse == "endround"` branch
  (`_zm_gametype.gsc:1659-1672`), which writes a death stat, sets
  `level.host_ended_game`, freezes players and only then emits
  `level notify("end_game")` (`:1671`). `exitlevel()` (guest `0x77ffe0`, PC `0x852f70`) is
  the script-level end-of-match, used by stock only at game over.

- **`getdvar` is absent from both scanned builtin tables** — that is a limit of the
  scan, not proof that server GSC cannot read a dvar. `RECON.md` §2.4 counted the
  *string* `getdvar` in both binaries and implied a table entry; neither
  inventory registers one (server side has only
  `setdvar`/`setdvarint`/`makedvarserverinfo`; the named readers are the
  client-only `getdebugdvar*`). But server GSC does read dvars on PC: the shipped
  bytecode calls `getdvar` at map start (`_zm_ffotd.gsc:9,13`,
  `_zm_playerhealth.gsc:12`) and a probe read an archived dvar back after a full
  process restart (`getdvar("t6sq_nonce")`, [plutonium-gsc-api.md](plutonium-gsc-api.md);
  SPEC §4.4). The guest ELF carries the symbol: `Scr_GetDvar` (`0x004cfb50`)
  resolves a missing dvar to the empty-string constant at `0x11a6f18` (all-zero
  bytes) after `Dvar_FindMalleableVar` returns null. So **the name tables are not
  the whole resolution surface on PC**; what stays unproven is that the *port*
  executes that read path end to end, which is the first Android experiment for
  integration ([integration-seams.md](integration-seams.md) §6.1, §10).
- **A readiness marker is mandatory, not cosmetic.** Because a missing dvar reads
  as `""`, "installer absent" and "declared empty" are indistinguishable from
  script. The installer writes `seta sq_ready "1"`; `sq_ready` is outside the
  storage pool, so `declarations()` still equals the 304 store keys.
- **Guest handler symbols are unreliable.** The shared stub `0x3941cc` is labelled
  `Recorder_GotoTime_f`; the table rows `quitlobby`/`quitparty` also point at it.
  Cite the table name string (and the PC twin) instead of the guest symbol for any
  builtin handler.

### Unverified

Whether the guest ever sets the pause byte; hud rendering under the paused splash;
command delivery while paused; the PC (stripped) pause gate; which stock menu emits
which response string; old-UI rendering on the phone; how `getdvar` resolves on
either target when it is in no scanned table (proven callable on PC, mechanism
unknown, Android untested). Three ordered runtime experiments are in the owning
document.

## 19. Runtime wiring and seam contract (2026-10-29)

[integration-seams.md](integration-seams.md) owns the runtime wiring: the seam
entry points, their engine bindings, the adapter contract and the degradation
matrix. `mod/main.gsc` installs hooks only; `mod/_savequit_integration.gsc` holds
every decision and `mod/_savequit_main.gsc` every chainable body (no VM construct,
so the harness runs it). Facts added by that task:

- Guest `Scr_GetDvar` (`0x004cfb50`) resolves a missing dvar to the empty
  string constant at `0x11a6f18` (all-zero bytes) after `Dvar_FindMalleableVar`
  returns null; the adjacent `getdvar* expecting string or hash…` string
  identifies the helper. Consequence: a readiness dvar is required to tell
  "installer absent" from "declared empty". The installer now writes
  `seta sq_ready "1"`; `sq_ready` is outside the storage pool, so
  `declarations()` still equals the 304 store keys.
- `end_game` (`_zm.gsc:4282-4312`) is emitted only when no player is left
  standing; with a Quick Revive charge `_zm.gsc:4296-4298` returns without
  notifying. `player_downed` is therefore not a destruction trigger.
- The `end_game` notification at `_zm.gsc:5423` is a server player-cap
  guard, not a solo game-over path (PC source from `tools/gsc_sources.py`).
- **A stock menu quit does emit `end_game` on PC.** `menuresponse == "endround"`
  (`_zm_gametype.gsc:1659-1672`) runs `gamehistoryplayerquit()`,
  `add_weighted_down()`, sets `level.host_ended_game = 1` (`:1669`), freezes the
  players and notifies `end_game` (`:1671`). The `"endgame"` branch (`:1625-1640`)
  does the same but only under `if ( self issplitscreen() )`, so a solo
  non-splitscreen host never takes it. No real game-over path sets
  `host_ended_game` (regenerated PC source, `tools/gsc_sources.py`, `patch_zm`
  tree). This is the discriminator the wiring uses: `host_ended_game` set means
  "abandon, keep the save". Nothing in the script surface is known about the port
  here — the dump is PC bytecode and the port's own quit path has not been probed.
- Iteration 6 terminal restore handling is documented in
  `integration-seams.md` §4.2: after a failed rollback, the project calls
  `exitlevel(0)` directly and holds the synchronous round gate with a yielding
  non-returning loop. Source-level regressions in
  `tools/lib/gsc_storage_tests.py::test_gsc_failed_rollback_never_releases_map_start_gate`
  model a returning exit call and verify no boundary executes. New-path PC x86
  and Android aarch64 runtime acceptance is **Unverified**.
- `exitlevel( 0 )` is the engine's own leave-match call (`_zm.gsc:4709`,
  `maps/mp/gametypes_zm/_callbacksetup.gsc:204`).
- Seam bindings: `between_round_over` (`_zm.gsc:3527-3528`, post-increment at
  `:3508`, pre-spawner at `:3459`), `initial_round_wait_func` (`_zm.gsc:3397-3401`,
  the Android-held restore point), `end_game`, and a panel entry point that never
  waits. The in-world save entry spawns `trigger_radius_use`, which has nine
  runtime spawn sites in the same dump (six with the `(origin, spawnflags,
  radius, height)` form, one four-argument, two classname+origin only), so the
  classname is a stock runtime pattern, not an invention.

Offline verification after main merge and iteration-4 corrections:
`tools/test_roundtrip` 109 tests OK, `tools/build_mod.sh --compile-gsc` 17 scripts compiled with 0 warnings/errors,
`tools/test_build_mod.sh` PASS, `tools/test_install_savequit.py` 22 tests OK.
Evidence file: [evidence/integration-seams-offline.txt](evidence/integration-seams-offline.txt),
regenerated by `tools/collect_integration_evidence.sh`. No game launch, no install
or profile write.

### Unverified

PC persistence through `setdvar` + `writeconfig` (the proven PC route used
`cmdexec seta`), direct-to-frontend behaviour of `exitlevel( 0 )`, notification
coherence of a capture taken at `between_round_over` without a `_zm.gsc`
replacement, PC/Android hook ordering at runtime, the port's own menu-quit path
(the `host_ended_game` evidence is PC), map-key stability for modded maps, and the
VM cost of the per-level schema fingerprint and of the 50 ms entry poll.

## 20. Native Quit-hook feasibility, both targets (2026-10-29)

[input-and-quit.md](input-and-quit.md#part-c-native-hook-on-the-pause-menus-quit--feasibility-pc-i386--android-guest-aarch64) owns the v2 question: cost of
intercepting the pause menu's Quit on PC i386 and on the guest aarch64. No patch
was applied and no game file was written.

- **`CG_CloseInGameMenu_ClientHook` is not the Quit handler.** Guest
  `0x101d118` emits the LUI event `close_all_ingame_menus` (rodata `0x17716a8`)
  with key `controller` (`0x1771578`); its only caller is `CG_DeployServerCommand`
  (`0x5d1678`, site `0x5d1fd0`). PC emits the same event inline at `0x404659`
  and `0x5d2b4d` (literal VA `0xc40cd8`, two references in the exe).
- **The button chain is Lua.** `ui_mp/t6/hud/class.lua` (menu
  `ingameClassMenu`, title `MPUI_PAUSE_MENU`, sha256 `8fa4bcf2…`) → `EndGamePopup`
  (`endgamepopup.lua`, sha256 `223520f1…`) → `Engine.SendMenuResponse(controller,"popup_leavegame","endround")`,
  `Engine.UpdateStatsForQuit`, `Engine.Exec(controller,"disconnect")`. Guest
  bindings `0x1091cd4` / `0x106b6ac` / `0x10818a8`; the PC binding table at
  `0x4d8470…0x4da1xx` (`push func; push name; call 0x97e290`) gives
  `0x96fe30` / `0x978590` / `0x96d560`. `SendMenuResponse` only queues the
  console line `cmd mr %i %i %s`, which `Cmd_MenuResponse_f 0xa1f818` delivers
  to GSC as the stock `"endround"` branch.
- **The pause gate is `SV_Frame`, not the `svs+0x2fc` byte.** `SV_Frame
  0xf7af58` calls `SV_CheckPaused 0xf78fd0` (which derives the `sv_paused` dvar
  from `cl_paused`), then `SV_WaitServer 0xf7d6a8` instead of `SV_FrameInternal
  0x51f514`. `G_RunFrame 0xa40438` has exactly one caller, `SV_RunFrame
  0xf7cbf0`, itself reached from the block at `0x526e3c` whose only caller is
  `0x527958` inside `SV_ServerThread` — not through a `jq*` job. The `svs+0x2fc`
  byte has no setter (single writer: `SV_Shutdown`, clearing it).
- **`wakeServerEvent` has a single `SetEvent` site.** `0x40e0890` (GOT
  `0x1903288`) is set only by `SV_FrameInternal+0x170` (`0x51f684`), i.e. on the
  unpaused branch of `SV_Frame`; `SV_WaitServer` sets only
  `allowServerNetworkEvent` (`0xf7d700`). So no code on the paused path can wake
  the server thread. Whether the thread's loop can still reach the frame block on
  a timed-out wait is open (E1).
- **`SV_WaitServer` parks on an event, it does not poll.** Its first wait is
  `WaitForSingleObject(serverNetworkCompletedEvent, -1)` (`0xf7d6d8–0xf7d6e0`,
  global `0x3b594a0`); the 0/1 ms loop only runs after a signalled return. No
  instruction on the unpause path signals that event, so `cl_paused = 0` does not
  by itself release a paused frame. The owning document makes step 4 of its safe
  order conditional on an observed resume, and E1/E3 test it.
- **The stock `endround` body is only queued at click time.** `Cmd_MenuResponse_f
  0xa1f818` ends at `Scr_ExecEntThreadNum` (`0xa1fc58`); the freeze and
  `level notify("end_game")` run after the unpause. That is why a
  `CL_Disconnect`-only hook (Variant 1) cannot guarantee what its save captures,
  and why the owning document rejects it.
- **GSC can already quit**: `cmdexec` (`scrpluto_cmdExec 0x90b82c`) is
  `Scr_GetString` → `snprintf("%s")` → `scrcustom_cat("\n")` → `Cbuf_AddText(0,…)`,
  the same buffer `Engine.Exec` uses, so a mod can push `disconnect` itself after
  writing the save — no new builtin is needed for any variant.
- **The binding pointer slot is relocated, and one of the two bindings can be
  swapped.** The `0x19032e0` slot holds `0x1091cd4`, is read only at `0x108a974`
  in `LUI_CoD_RegisterFunctions` (entry `0x1089b5c`), and carries an
  `R_AARCH64_P32_REL` relocation (`.rela.dyn` entry 130651 at file `0x17ed74`,
  r_offset `0x19032e0`, addend `0x1091cd4` at file `0x17ed7c`): the loader writes
  `base + addend` there, so a **file patch is a valid 8 B pointer swap** (addend
  plus the slot word at `0x18f32e0`), applied before load, hence before
  registration. `LUI_CoD_LuaCall_Exec` is a different case: its address is built
  inline at `0x108a1cc` (`adrp 0x1081000` + `#0x8a8`), no slot holds it, so that
  site needs a `.text` byte patch. PC registers both through `0x97e290` into
  `ds:0x32203a0` (owning document §5.1).
- Cost: on **Android**, "save then stock quit" has 1 site located (`CL_Disconnect`
  is not a data slot: no swap applies) — that shape is rejected; the viable shape
  is 2–3 sites: guest 8 B of file data (`SendMenuResponse` swap) + 4–16 B of
  `.text` per remaining site, PC 7–14 B of `.text`, plus ~0.6 KB of cave per
  target, and on Android it means repacking and re-signing the APK. The PC
  `CL_Disconnect` site is not located. Verdict: feasible with reservations, test
  the `endgamepopup.lua` mod override first. Three ordered experiments in the
  owning document.

### Unverified

PC pause gate (`sv_paused` absent from the exe), PC `CL_Disconnect` address, the
`disconnect` console handler on both targets, which site releases
`serverNetworkCompletedEvent` on a paused frame (so whether `cl_paused = 0`
suffices to resume), the order of the stock `endround` thread against a script
thread in the same resumed frame, the meaning of `uiInfoArray+0x14f4`, HKS call
order in `FinishEndGame`, cross-thread `Scr_NotifyLevel`, `writeconfig`
durability, and whether the phone loads a mod copy of
`ui_mp/t6/hud/endgamepopup.lua`. No runtime test ran.

### Saved Games HUD static audit (2026-10-30)

`research/panel.md` (part B) records the PC recovered-source citation checks, dual builtin-table comparison, 30-element pool, exit-path gaps and the unexecuted acceptance runbook. No rendering or Android acceptance was established. The current two-row probe cannot demonstrate scrolling; its default deploy path uses `steamuser` rather than the verified `elo` profile. The per-player HUD ceiling and disconnect cleanup remain unverified.

## Guest panel engine follow-up (2026-10-30)

On the verified acceptance guest ELF (`6addeabe…5c71`), `getdvar` is handled
by VM opcode `0x68` (`VM_Execute` comparison `0x572770`, helper
`Scr_GetDvar 0x4cfb50`), outside the conventional builtin TSV. HUD allocation
is a shared 1,116-slot pool (`HudElem_Alloc 0xa2aaec`); client copying is
bounded to 31 elements per category (`HudElem_UpdateClient 0xa2b7b4`).
Client-owned HUD is freed on disconnect (`ClientDisconnect` call `0xa0f528`
to `HudElem_ClientDisconnect 0xa2b2a0`). Full observations, offsets,
limitations and remaining acceptance experiments:
[panel.md](panel.md#guest-engine-inspection-2026-10-30).
Evidence: `evidence/guest-panel-engine.asm`, `evidence/guest-panel-memory.txt`;
TSV addressing/scope: `evidence/guest-server-builtins.scope.md`. These findings
are guest-specific; no PC parity or in-game execution is asserted.

## TranZit power adapter replay (2026-11-01, offline only)

`power.md` (part B) supersedes the adapter's old power fallback in
`restore.md` (part A): stock PC x86 `player_take_piece` → placement callback →
`player_build`, then the stock switch trigger, are wired in the map adapter.
Raw bytecode digests, symbols and before/after refusal trace are recorded there.
No core power semantics or schema change. PC runtime and Android acceptance
remain **Unverified**; see its three runtime experiments.

## 2026-11-01 — TranZit listener ordering correction

The independent buildable stub is not a switch listener readiness marker.
Preflight now observes the stock hand-to-lever link before crafting; the stock
straight-line path from that link to wait_for_buildable is documented in
research/power.md (part B) (PC x86 symbols and dual-target builtin
addresses). The offline shim now loses notifications sent before listener
registration. Added delayed-listener, no-mutation timeout and manual-on after
built_off cases. No game/profile writes. PC runtime and Android acceptance
remain open under the three experiments in that evidence document.

## Quick Revive counter investigation (2026-11-01)

PC x86 GSC re-extraction identifies `player.lives` (current life) and
`level.solo_lives_given` (granted quota), not `player.revives`. Stock give
changes both and triggers quota exhaustion. Evidence, offsets, digests and
three pending PC/Android experiments: [quick-revive.md](quick-revive.md#part-b-quick-revive-counters-source-finding-and-runtime-probe).
**Save/reload quota hole remains open; this is not Android acceptance.**

## 19. DLC5 map-key inspection (2026-11-01)

[dlc5.md](dlc5.md#part-g-dlc5-map-identity-static-decision-and-android-acceptance-plan) and
[evidence/map-key-dlcs.json](evidence/map-key-dlcs.json) record nine mobile
DLC5 usermap basenames, matching zone filenames and compiled loose-script
`init()` guards reading `mapname`. Their intersection with the seven stock BO2
base zones is empty. Runtime relaunch stability remains **Unverified**; the note
specifies three ordered Android experiments and conditional correction costs.
Correction to §2.7: the inspected `mods/dlc5/mods.iwd` members
`zzz_protoround.gsc` and `zzz_protonames.gsc` are source text, not bytecode;
the nine loose per-map `zzz_protoround.gsc` files are compiled and byte-identical.
OAT 0.34.0 could not list `zm_theater.ff` (delay-physical block offset 17422,
block size zero), so no internal zone-name or native-loader claim is made.

## Quick Revive schema v3 implementation (2026-11-01)

Production capture/restore now carries both counters and the optional free
value. v1/v2 decode without fabricated history; resume refuses unknown counters.
Stock expiry routing, caller ordering, offline scope and the three remaining
PC/Android experiments: [quick-revive.md](quick-revive.md#part-a-quick-revive-restore-schema-v3).
Runtime machine effects and Android acceptance remain unverified.

## Door replay investigation (2026-11-01)

The recovered PC stock scripts' door sequence, raw digests, limitations of the
current offline mock, and remaining experiments are recorded in
[restore.md](restore.md#door-replay-investigation-2026-11-01).
The reported Android symptom contradicts the historical claim that checking
`_door_open` established physical opening. No replacement replay or runtime
verification is claimed by this investigation.

## Door trigger identity (2026-11-01)

PC x86 game-data `common_scripts/utility.gsc:1019-1041` saves `realorigin`
and displaces the trigger once when disabled. Door ids now prefer that original
position to preserve matching after a restore and subsequent save. Source digest,
offline coverage and runtime limits: [restore.md](restore.md#door-identity-after-trigger-disable-2026-11-01).


## 2026-11-01 boundary profiling status

ADB listed an SM_F971B and `com.t6requiem.bo2arm`; no game session or boundary
timing was captured. Instrumentation details and unresolved clock validity are
in `research/storage.md` (part C) (2026-11-01 section).
## Android boundary profiling readiness — 2026-11-01 (ghost)

Read-only ADB evidence at 21:55 UTC: SM_F971B reachable, internal display OFF,
cover ON, Samsung Launcher foreground; players config/profile paths listed.
See `research/evidence/boundary-profile-android/availability-2026-11-01.txt`
and its README for the unexecuted procedure and remaining authorization/clock gates.
No deployment or input was performed.

## Restart probe guard dependency (2026-11-01)

A dvar counter whose persistence is itself unverified cannot guarantee a single
restart if its write is lost. The Android AArch64 builtin table has a
`map_restart` entry; runtime behavior and the required independent guard remain
unverified. See [input-and-quit.md](input-and-quit.md#2026-11-01-restart-probe-safety-dependency).


## Restart observer protocol (2026-11-01)

An offline standalone observer and externally controlled, single-restart
runbook are documented in [input-and-quit.md](input-and-quit.md#2026-11-01-externally-controlled-map-restart-observer).
No Android runtime or restart-persistence result is claimed.

## Android panel capture (2026-11-01)

The rejected Android screenshot at
`research/evidence/panel-layout/android-2327-rejected.jpg` shows clipped and
overlapping choice text. Its JPEG dimensions are 900 x 679; the reported source
display is 2448 x 1848. The cause of the overlapping captions and the mapping
from HUD coordinates to device pixels remain unverified. The next candidate and
its capture protocol are in [panel.md](panel.md#2026-11-01-rejected-android-capture-and-next-candidate).

### Buildable reconstruction investigation (2026-11-02)

PC x86 stock construction and deployed-turbine paths are mapped in
[buildables.md](buildables.md#part-a-buildables-pc-stock-evidence-and-remaining-work), with source lines and reproduction roots.
Restoration and Android runtime behaviour remain unverified.
The later [TranZit callback audit](buildables.md#tranzit-callback-audit-2026-11-02)
identifies additional pickup and global hooks and their PC x86 source bodies;
it does not establish replay or Android acceptance.

### TranZit bench hook replay contract (2026-11-02)

The [normative bench contract](buildables.md#normative-tranzit-bench-replay-contract-2026-11-02)
records the PC x86 stock source hashes, exact pickup/plant/build/completion
sequence (including duplicate finish notifications), candidate hook identities,
map-isolated lookup gate, conditional turbine Maxis refusal, and unconditional
Jet Gun quest refusal. It specifies whole-plan preflight, terminal post-effect
failure, readback and the required offline fixture matrix without new warning
keys. Dynamic lookup semantics, fixture implementation and Android bench
acceptance remain unverified; no mod, build or deployment was performed.

## Dynamic function identity gate (2026-11-02)

[android-guest-gsc.md](android-guest-gsc.md#part-c-dynamic-function-lookup-and-function-equality) records
the binary identities and disassembly in `evidence/getfunction-engine/`
(`SHA256.json`). On the Android guest, `scrpluto_getFunction` at `0x90b540`
returns undefined on a valid-string missing module/export (call `0x90b708`),
and successful function values carry type 10 and a 32-bit code address.
Guest equality compares that address at `0x919ab8`; PC x86's type-10 branch
at `0x5adf4c` compares the 32-bit payload at `0x5adf57`. These are static
findings, not runtime acceptance.

Lookup identifies the currently loaded export, without authenticating stock
provenance: a same-path/export replacement can match its own resolved identity.
The normative bench contract therefore still needs a provenance gate or an
explicitly reviewed narrower trust boundary. Keep `callback-unsupported`.

### Unverified

PC extension lookup registration/handler and miss behavior, live runtime parity,
and stock provenance remain open. The owning report specifies three ordered
experiments: consume the existing Android probe, capture the PC loaded handler
in a planned run, and test a same-path replacement before enabling the provider.

## TranZit versus survival launch identity (2026-11-03)

[restore.md](restore.md#part-c-tranzit-launch-identity-and-survival-sublocations) inventories twelve startup signal
families with extracted PC script file/line evidence, read cost, timing limits,
and three ordered device experiments. Stock dispatch registers TranZit as
`zclassic/transit`, Bus Depot as `zstandard/transit`, Town as
`zstandard/town`, and Farm as `zstandard/farm`: **location alone also collides**.
Proposed identity is asset + mode + location, checked before any restore writes
or irreversible entry. Preserve the save on mismatch; absent custom signals
require a declared identity provider, not an inferred TranZit default.
Diner dispatch, Android gate availability/default behavior and runtime parity
remain **Unverified** in that report. Research only, no mod or deployment.

## Android world readiness before resume (2026-11-04)

[resume.md](resume.md#part-f-android-startup-can-gsc-observe-world-ready) audits spawn events, alive/stable
player state, `level.inGame`, intro flags, texture/weapon builtins, the round
gate, zones and replay targets. Extracted PC stock source proves separate
server prerequisites, not Android client-load completion. The Android builtin
table routes `aretexturesloaded` (entry `0x1ed87b0`) to `Scr_isPC`
(`0x4d3410`); its return semantics were not inspected here. TranZit's original
initial callback waits only on `initial_blackscreen_passed`; repeating it adds
no independent barrier. **No reliable Android world-ready signal is established.**
The report specifies per-candidate diagnostic dvars and three ordered device/
binary experiments before any scheduling change. No arbitrary delay, mod
change or deployment; client/second-raise correlation remains **Unverified**.

## DLC5 mechanics inventory and body audit (2026-11-04)

[dlc5.md](dlc5.md#part-b-dlc5-mechanics-inventory-from-recovered-bodies) establishes the nine player-name mappings
from locally extracted localization/map tables and records a **partial**
mechanics inventory. OAT 0.34.0 fails to list and extract all nine primary map
FFs with map-specific out-of-bounds block references; exact offsets, hashes,
commands and logs are recorded in the report and ignored `artifacts/dlc5/`.
The nine language FFs load/dump metadata with missing-audio warnings (not full
audio extraction); the common resource FF extracts successfully. Shared
script extraction finds one CSC whose disassembly succeeds but decompilation
fails; this failure is not hidden. All 20 FF before/after hashes match.

The subsequent body audit in [dlc5.md](dlc5.md#part-b-dlc5-mechanics-inventory-from-recovered-bodies) now fills
five readable-main tables with artifact file/line evidence and generated-text
digests: Nacht automatic power/access/cabinet; Factory switch/bridge/three linked
pads and staged PaP door; Sumpf observed machine assignment/first-hut swap,
zipline and dog cadence; Five carried trap repair, two named elevators, DEFCON
window and thief cadence; Moon excavator identities with separate breach/block
flags, NML custom driver/context and guarded retained-perk reward behavior.
The cited source keys resolve under `artifacts/dlc5/extraction-probe/`; extraction
buffer identities remain in `research/evidence/dlc5-extraction/`.

Asylum, Cosmodrome, Temple and Theater complete mains remain unreadable; their
mechanic NE rows are retained without cross-map inference. Families and work
order now prioritize readable Nacht, Factory, Sumpf, Five, then Moon while the
four failed mains stay in a conversion lane. Replay routes, complete negative
inventories and Android acceptance remain **Unverified**. No mod change,
deployment or gameplay test; three next offline experiments are specified.

The clientscript follow-up in [dlc5.md §B.4.1](dlc5.md#b41-clientscript-audit-2026-11-04)
audits the nine recovered map CSC inventories: **186 buffers, 177 readable,
nine failed conversions**, with exact missing members, manifest references,
file:line citations and client-text SHA-256 anchors. Five normal/PaP portals
are wired by `zm_pentagon.csc:314–319` to
`zm_pentagon_teleporter.csc:17–78`; local `packtime` controls FX, not a new
save field. Ascension lander dock lights, Kino camera/PaP clock, Factory link
lamps, Moon breach/console presentation and Shangri-La geyser/Spikemore helpers
now have body evidence. Moon local physics gravity and Temple maze movers
remain authority/collision questions, not blanket “pure FX” claims. No visual
phase/FX-handle persistence is proposed; server capacity, identity+useful state
where proved, and unresolved replay/Android acceptance remain distinct.

## DLC5 script extraction route (2026-11-04)

[dlc5.md](dlc5.md#part-d-dlc5-primary-fastfile-script-recovery) supersedes the primary-FF extraction
blocker, while retaining the OAT asset-loader failure. Pinned OAT 0.34.0
XChunk decoding plus bounded ScriptParseTree recovery obtains 585 buffers
across all nine FFs; 568 decompile. Nacht's complete main GSC has 12,404 bytes
and 21 matching exports/source functions (raw SHA-256
`c852258e2edc89f8d411701871798845e1874d6a8a738866f36fccf846b9a0b7`).
Tracked recipes, header comparisons, conversion manifests/errors and bank
container evidence are under `research/evidence/dlc5-extraction/`; recovered
bodies remain ignored in `artifacts/dlc5/extraction-probe/`.

Asylum, Cosmodrome, Temple and Theater main GSC decompilation still fails;
`--t6fixup` resolves none of the 16 non-Nacht failed conversions retested.
The inventory now cites the readable bodies while retaining NE for missing
mechanics, completeness and unproved replay routes. Ghidra was not needed for
this successful extraction route; the port parser contract and exact OAT asset-layout divergence remain
unverified. The historical `<APK>/` extraction is absent on this
run. No native engine finding, mod change, deployment or Android acceptance
is claimed.

## Nuketown dispatch and adapter prerequisite (2026-11-04)

> **Update 2026-11-05 (static registry).** The sentence below about the launch
> allowlist (`_savequit_integration::known_launch`) describes the pre-registry
> implementation: that function is gone. The measured `zstandard` / `nuked`
> tuple is now one row of `_savequit_registry::entries`, and
> `_savequit_adapters::adapter` selects the extension by exact tuple. Any
> identity absent from that table is a supported core-only resume
> (`_savequit_generic`), not a refusal. See
> [generic-core-design.md](generic-core-design.md) and `mod/README.md`.

The decompiled **PC x86** patch source
`artifacts/map-compatibility/source/zm_nuked_patch/maps/mp/zm_nuked_gamemodes.gsc:11-15`
(SHA-256 `fee6de68654df9686b4cc13089267b2486f34541e5d69213fd62a4beb052acbc`)
registers the mode/location dispatch pair `zstandard` / `nuked`. This is a
dispatch registration, not an observation of the raw UI dvars at the restore
gate. The machine randomization, delivery schedule and missing runtime census
documented in [stock-maps.md](stock-maps.md#nuketown-zombies-zm_nuked)
keep a **full world** resume unsafe: regenerating those world states would change
the run. On 2026-11-04 the user accepted a narrower step: the measured tuple is
now in the launch allowlist (`_savequit_integration::known_launch`), and
`mod/_savequit_nuketown.gsc` replays the player and the round only. The four
perk machines and the Pack-a-Punch stay stock-owned and a resume reports
`nuketown-machines`; doors and debris are reported the same way; unrepresentable
player loadout and any saved map progression are refused before mutation. This
does not close the machine delivery work below.

The player adapter validates the saved melee against the map's own registry
before any mutation. Decompiled **PC x86** sources:
`artifacts/map-compatibility/source/zm_nuked_patch/maps/mp/zm_nuked.gsc:840-843`
calls `register_melee_weapon_for_level("knife_zm")`, `("bowie_knife_zm")` and
`("tazer_knuckles_zm")`, then sets
`level.zombie_melee_weapon_player_init = "knife_zm"`. The registration helper
`artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/zombies/_zm_utility.gsc:3350-3366`
stores each name as a key *and* value of `level.zombie_melee_weapon_list`, and
`is_melee_weapon` tests `isdefined(level.zombie_melee_weapon_list[name])`.
`_savequit_nuketown::validate` therefore refuses a saved melee, or an empty
melee resolving to a default, that is not a key of that list
(`nuketown: unsupported player melee <id>`), before `takeallweapons()` runs.
The empty-melee fallback lives in `_savequit_restore::melee_for`, shared with
the replay, so validation and grant cannot diverge. Offline tests use the real
keyed-table fixture (`tools/lib/gsc_restore_tests.py::nuketown_world`) and cover
the three registered ids, both defaults, an unregistered id, an unregistered
default and a missing registry; no Android run has exercised this registry yet.

The originating task reports an on-device Android launch measurement on
2026-11-04: `mapname=zm_nuked`, `ui_gametype=zstandard`,
`ui_zm_mapstartlocation=nuked`, `level_mode=zstandard`, and `script=zm_nuked`
(task 30b0a1bb-eb94-4ffe-af3c-39a487f71ebf; no retained device artifact
identified here).

A read-only mapents extraction of the owned PC fastfile
`<BO2>/zone/all/zm_nuked.ff` (SHA-256
`c23854d5e39d2905f5df5d87ac4a9a16dabb379fb0ef337dabd2d5f556545cbf`, OAT
Unlinker `--include-assets mapents`, no write into the game tree) lists ten
`zombie_debris` `trigger_use_touch` entities and six `zombie_door` entities in
`maps/mp/zm_nuked.d3dbsp.ents` (SHA-256
`101b17866e9abcd30940ed8bbd953af495aca067a86a145c1bdafd2f10760146`). Every
debris trigger declares a `script_flag`, and the triggers of one debris group
share it (for example `openhouse1_backyard_2_openhouse1_f2`). Nuketown's
`custom_debris_function` sets those flags and leaves the trigger in place, so
debris capture reads the flag in addition to the generic trigger-disappearance
diff (`_savequit_capture::snapshot_debris`).

### Unverified

Loaded callbacks, machine mapping and delivery thread state,
and runtime inventories remain unmeasured. The three experiments
in [stock-maps.md](stock-maps.md#next-three-concrete-experiments)
are the next steps; they require a separately planned device run.
## DLC5 alternative decompiler comparison (2026-11-04)

[dlc5.md](dlc5.md#part-e-dlc5-main-script-decompiler-comparison) records copied-buffer trials for the
four unreadable mains. ACTS 3.3.0 under Wine rejects each T6-v6 header with
`Bad vm 0x6000a0d43534780`. Separately built gsc-tool current source
`6dc1aa3712b8b0bfda23afa304846383c18153d1` reproduces the installed
1.6.2.364 errors, with and without `--t6fixup`: Asylum `loc_66FC`, Cosmodrome
bad instruction size, Temple import reference `5A03`, Theater `map::at`.
No complete main source was obtained; inventory NE rows remain unchanged.
Commands, tool/input hashes and logs are retained in that report and
`research/evidence/dlc5-decompiler/`. Next steps are targeted branch reading,
disassembler cursor instrumentation and an exception trace; no deployment or
Android gameplay acceptance is claimed.

## Nuketown restore scheduling hazard (2026-11-04)

Follow-up: [nuketown.md](nuketown.md#part-c-nuketown-delivery-reconciliation-conditional-design-2026-11-04) documents a
conditional offline GSC lifecycle and queue model: the unsafe dual-owner path
produces two recorded landings, while assumed pre-call interception yields one
owner and at most one landing for all 32 subsets. Android replacement semantics
and real landing-effects replay are not established; a machine-restoring adapter
remains unjustified and Android testing has not been performed. The shipped
player-only adapter (above) does not replay machines.

The decompiled **PC x86** stock patch
`artifacts/map-compatibility/source/zm_nuked_patch/maps/mp/zm_nuked_perks.gsc`
(SHA-256 `2228824b0399d8af5156a7663ca8697263cbfd509b78214554e48993df0cdfad`)
shows that `perks_from_the_sky` (lines 327–385) owns local `machines` and
`machine_triggers` arrays. `bring_random_perk` (lines 145–156) selects and
removes entries from those arrays after `bring_perk`; replaying a landing outside
that thread does not remove its entry. `bring_perk` (lines 159–252) also
changes the blocker, trigger, notifications and effects, and changes
`original_pos` by an identity-dependent offset. `init_nuked_perks` (lines
46–90) randomizes solo machine locations. These facts mean that positioning a
machine alone does not establish correct subsequent delivery or interactions.

### Unverified

No safe interception of the stock delivery thread, restoration of its local
queue, or relocation of its associated trigger/blocker has been established.
Next experiments: (1) identify a supported GSC mechanism to terminate or replace
only the delivery thread without affecting its initialization; (2) prototype
reconstructing the remaining machine/trigger queue and stock landing effects in
an isolated offline harness; (3) test randomized location and future deliveries
on Android in a separately planned device run. No adapter or Android acceptance
is claimed by this finding.

## replacefunc on the Android guest (2026-11-04)

[android-guest-gsc.md](android-guest-gsc.md#part-b-replacefunc-on-the-android-guest-prerequisites-and-decision-rule) owns the interception question
for the Nuketown machine route. Guest registration is confirmed (`replacefunc`
2–3 args, server handler `0x90b8a4`; `getfunction` 2 args), the PC contract is
documented, and the compiled install forms were inspected: a literal
`maps\mp\zm_nuked_perks::turn_perks_on` reference becomes
`OP_GetFunction maps/mp/zm_nuked_perks turn_perks_on`, a module+name reference
the VM resolves. Evidence: `research/evidence/replacefunc/`. A cold-launch
probe (`tools/probe/android-replacefunc/`) measures entry-point execution,
redirection, delegation through a saved `getfunction` value, install timing and
the failure mode of an unresolved target. Its observable is the pair of fields
set only by `turn_power_on_and_open_doors`
(`level.local_doors_stay_open` and `level.power_local_doors_globally`,
`zm_transit_dr_patch/maps/mp/zombies/_zm_game_module.gsc:121-122`), reached from
Nuketown only through `zm_nuked_perks.gsc:324`. `level.flag["power_on"]` is **not**
an exclusive observable: `zm_nuked_standard.gsc:21` also sets it from the map
gamemode's `main()`, independently of `turn_perks_on`, and the port runs
`ui_gametype=zstandard` with location `nuked` (see the Nuketown section above).
The probe publishes it only as a secondary, non-discriminating key.

### Unverified

No device run was performed. Whether the port calls `main()` for a loose script,
whether `replacefunc` accepts those references, redirects future calls,
tolerates delegation by a pre-install function value, and archives its 20 lab
dvars are all unmeasured. The Nuketown route is therefore conditionally open,
not proven, and the map keeps its refusal; a successful probe clears only the
interception prerequisite, not the landing replay and trigger relocation owned
by [nuketown.md](nuketown.md#part-c-nuketown-delivery-reconciliation-conditional-design-2026-11-04).

## Die Rise mechanics and capture design (2026-11-05)

[die-rise.md](die-rise.md#part-a-die-rise-mechanics-and-capture-model) owns the sourced PC stock audit.
The launch tuple is `zm_highrise / zclassic / rooftop`: registered by the stock
PC x86 dispatch (`zm_highrise_gamemodes.gsc:11-15`) and then measured concordant
on the Android port on 2026-11-05 at map open and at the start of round 1
([measurement](evidence/die-rise-android-launch-2026-11-05.md)); later
transitions are not covered. Seven perk
platforms are keyed `bldg1b`, `bldg1c`, `bldg1d`, `bldg3`, `bldg3b`, `bldg3c`,
`bldg3d` (`zm_highrise_classic.gsc:56-72`). Machines are assigned at init within
building pools, with forced Quick Revive, then linked with their triggers to
bodies (`zm_highrise_elevators.gsc:740-912`). The proposed capture anchors each
machine to elevator identity, never elevator coordinates. The switch is
one-way (`zm_highrise.gsc:1112-1140`). Sliquifier box unlock follows first bench
purchase, distinct from construction/loss (`zm_highrise_buildables.gsc:144-161`).
The report covers Trample Steam, shared keys, quest bench, escape-pod exclusions,
offset accumulation and callback guards. No mod or device changes were made;
Android launch/parity, readiness ordering, reconciliation and callback replay
remain Unverified, with three ordered experiments in the report.

## Die Rise adapter implementation design (2026-11-05)

[die-rise.md](die-rise.md#part-b-die-rise-adapter-design) specifies the adapter
contract derived from the stock audit above. Design decision: keep outer v6,
use a versioned `highrise.world` map-state envelope in `power` with seven
`elevator -> [{id,state}]` assignments, one-way power and distinct Sliquifier
built/first-taken milestones. No elevator coordinates or controller phase.
The existing codec accepts nested object data (`_savequit_codec.gsc:129-136`);
actual complete payloads must still fit the 2048-byte bank
(`_savequit_store.gsc::chunks` and write planner), otherwise refuse publication.
Early override reconciliation before machine creation is selected; Android
interception/readiness remains Unverified and blocks full-profile activation.
The document defines a separate partial player profile, named warnings/refusals,
staged delivery, concrete refactor criteria and advance test cases including
Green Run/Nuketown regressions. No mod changes or device runs; the next three
experiments are identity/readiness, early assignment/linkage, then safety and
progression callbacks/capacity. This is a design, not Android acceptance.

## Die Rise launch identity measured on Android (2026-11-05)

[evidence/die-rise-android-launch-2026-11-05.md](evidence/die-rise-android-launch-2026-11-05.md)
records an on-device run of the merged generic probe
`tools/probe/android-map-identity` (Samsung Fold SM-F971B, T6Requiem app
`com.t6requiem.bo2arm`, gate armed, run token `20261105T105505028145Z`). The raw
`sq_mi_*` lines of `players/config_zm.cfg` are committed as
[the probe extract](evidence/die-rise-android-launch-2026-11-05.cfg.txt). Two
snapshots were valid and identical (`sq_mi_repeat` empty, `sq_mi_ticks` 49,
`sq_mi_round_done` 1): `mapname = zm_highrise`, `ui_gametype = zclassic`,
`ui_zm_mapstartlocation = rooftop`, `level_mode = zclassic`,
`script = zm_highrise` (`g_gametype = zclassic`, gamemode group empty). The
tuple therefore matches the stock PC x86 `zclassic`/`rooftop` registration at
map open and at the start of round 1. The measurement does not cover later
transitions such as elevator floors, nor any replay path; world support and
device acceptance remain open.

## Generic core and optional map extensions (2026-11-05)

> **Update 2026-11-05 (v1 implemented).** The "current source" paragraph below
> is superseded by the static registry diff. `_savequit_registry.gsc` holds the
> table; `_savequit_adapters::adapter` registers at most one exact-tuple
> extension and otherwise returns the mandatory `_savequit_generic` fallback.
> `_savequit_integration::known_launch` and the hard-coded dispatch are gone,
> `map_start` only checks saved/live tuple equality, and
> `_savequit_store::rebuild` carries no map-specific cleanup. A core-only resume
> replays the player and recognized doors/debris, names every world capability
> it cannot apply, and retains only the quest state for the next save;
> buildables, deployed equipment and craftables stay live because the stock
> level fields observe them on a custom map too. **Update 2026-11-05 (generic
> switch power):** power is now observed live (`on`/`off`/`unknown`) through
> `level.flag["power_on"]`, so it is no longer retained either; only
> `wonder_quest` is carried forward. A saved ON with a live OFF calls the stock
> `_zm_game_module::turn_power_on_and_open_doors()` once and is named
> `power-generic-flag:<asset>`; see `research/generic-core-design.md`, "Generic
> switch implementation". Offline coverage lives in
> `tools/lib/generic_plan_tests.py`; no PC or Android session was run for it.

[generic-core-design.md](generic-core-design.md) defines the next architecture:
mandatory generic player/inventory/door/debris lifecycle plus optional
self-registering map extensions; unknown measured launch tuples use the core
with named omissions. It specifies ownership, registration and loader fallback,
transaction failure rules, exact identity guards, v6 migration, and staged tests.
Current source still selects complete adapters (`_savequit_adapters::adapter`)
and rejects identities (`_savequit_integration::{map_start,known_launch}`);
`_savequit_store::rebuild` also contains map-specific cleanup to remove.
That design task changed no mod behavior. File presence is not itself dynamic loading:
Android guest `scrpluto_getFunction` VA `0x90b540` searches loaded objects only
(see [android-guest-gsc.md](android-guest-gsc.md#part-c-dynamic-function-lookup-and-function-equality)).
Capture/restore identity agreement is an explicit stage 4/5 TODO: capture still
writes any well-formed tuple while `known_launch` refuses unregistered ones;
the gate must eventually accept exactly what capture writes, not the reverse.

### Unverified

Optional extension loader/barrier behavior, generic switch recognition, safe
position probing and unknown-map runtime compatibility require the three
ordered experiments in the design. No new PC or Android acceptance is claimed.


### 2026-11-05 — Generic power and switch visual feasibility (PC sources)

[power.md](power.md#part-c-generic-power-and-switch-visuals-source-feasibility)
answers the seven questions for task ab1d9bd6. Verified in recovered PC GSC:
`common_scripts/utility.gsc:649-659,792-812` requires initialized flags and
makes `flag_exists` receiver-sensitive. **Portability constraint (2026-11-05,
commit 12ebe21):** `level flag_exists("power_on")` is NOT available on the
Android guest (no such method row; `tools/test_mod_builtins.py` rejects it).
Read the table directly instead: `isdefined(level.flag) &&
isdefined(level.flag["power_on"])`, value in `level.flag["power_on"]`.
The shared `_zm::init_flags` declares power (`patch_zm/maps/mp/zombies/_zm.gsc:1133`).
`_zm_game_module::turn_power_on_and_open_doors` (same tree, lines 119-140)
sets global/local-door state and clientfield but repeats flag/door notifications;
it has no idempotence guard. DLC5 Five/Moon use global-flag listeners; Der Riese
is trigger-driven with additional zone connections; Temple uses two switches.
Die Rise/Buried are also trigger-driven. Buried reads model `.angles` after
`rotatedone` (`artifacts/map-compatibility/source/zm_buried_patch/maps/mp/zm_buried_power.gsc:18-28`).
`flag_wait` checks current state (`utility.gsc:733-739`), so a listener reaching
it after ON does not miss the flag; an already completed handler does not restart.

The source report recommends a guarded best-effort generic ON primitive,
optional cosmetics with entity/FX/spot guards, and rejects a claim that unchanged
angles after 0.5 s prove safe once-only dressing. No mod or game files changed.

#### Unverified

Universal custom-map module/clientfield/sound support, native undefined-FX
behavior, cross-map listener readiness, angle normalization/timed fallback
safety and Android acceptance remain unverified. The report lists three ordered
PC/Android experiments. Asylum/Cosmodrome/Theater main source is unavailable in
the decoded DLC5 trees, so their global switch handlers are not inferred from FX.

## 2026-11-05 — Die Rise step 2 design: power, elevators, machines, benches (PC sources)

[die-rise.md](die-rise.md#part-c-die-rise-step-2-power-switch-elevators-and-machines) (task 168fed0b) answers
six questions from recovered **PC x86** GSC; no game run, no mod change.
Verified in source:

- `zm_highrise.gsc:1112-1140` is the only Die Rise power path. It is a
  one-shot listener waiting from map `main()` (`:243`). The map has no OFF
  path (no `flag_clear("power_on")`).
- Machines are powered by the `_zm_power` cascade on the flag
  (`_zm_power.gsc:43-51,365-396,605-612,654-661`), not by
  `perk_unpause_all_perks`. That call is a no-op at resume, because nothing
  pauses perks on this map.
- Recommended replay: `getent("use_elec_switch","targetname") notify("trigger")`
  without an argument (VO skipped by `:1125`).
- The machine draw happens before `_zm::init` (`zm_highrise_elevators.gsc:740-837`).
  Machines are spawned unlinked by `_zm_perks.gsc:2842-3040`, then linked
  once by `random_elevator_perks` (`:840-912`, no wait, sets `perks_ready`)
  only after `initial_blackscreen_passed` (`zm_highrise_classic.gsc:73,91-92`).
  So a pre-linkage window exists after custom `init()`.
- `level.zombie_perk_machines` does not exist. Use `level.random_perk_structs`
  (`script_noteworthy` + `script_linkent`), the `vending_*` targetnames and
  `body.perk_type`.
- The save gate wakes on the same blackscreen flag (`zm_highrise.gsc:780-783`,
  chained), so restore must wait for `perks_ready`.
- Sliquifier first take is the stock `stub.bought` (`_zm_buildables.gsc:2089`).
  Keys are unbuilt and returned after use (`:2229-2268`).
- The Die Rise build VO hook is not on the `player_build` path.

Proposed payload: `highrise.world` v1 `{power, machines: perk→bldg,
sliquifier:{bought}}`, with no coordinates and no per-machine state.

### Unverified

- Android init/blackscreen ordering, and which of the two blackscreen
  wake-ups runs first.
- Argument-less trigger receiver, pre-linkage relocation safety,
  `slipgun_bought` replay, held springpad after the generic `giveweapon`, and
  forced-QR key.
- Three ordered experiments are listed in the report.

## 2026-11-05: Nuketown perk arrival, parking plus direct recall (PC sources)

[nuketown.md](nuketown.md#part-a-nuketown-perk-arrival-replay-the-fall-or-recall-the-machine-2026-11-05) (task `c2e75a45`) gives a
machine route that **does not need `replacefunc`**. The stock delivery
`bring_perk` begins with `flag_waitopen("perk_vehicle_bringing_in_perk")`
(`zm_nuked_perks.gsc:166`, PC x86, SHA-256 `2228824b…`). No statement with an
effect runs before it. The flag is used only by that file. Setting it at gate
entry therefore parks the stock thread `perks_from_the_sky` for the whole
session, so no delivery runs twice. On NEW GAME, `flag_clear` gives back the
stock behaviour. `level.nuked_perks` is static (`:21-41`) and is not a state
source. The exact landed marker is `trigger.trigger_off` (set to 1 by
`trigger_off_proc`, `utility.gsc:1033-1041`, cleared by `trigger_on`, `:227`).
The location key is `machine.script_int` (`_zm_perks.gsc:2921`). The recall
copies `bring_perk:182-247` without the path or the landing damage. It
reproduces the jugg quirk: `vending_jugg` does not contain `"jugger"`, so its
offset is 0. It also sets `level.revive_machine_spawned=1`
(`_zm_perks.gsc:3159`). The PaP takes the same route (offset 0, blocker
deleted). Proposed payload: `nuketown.world` v1
`{machines:[{perk,landed,loc}×5]}`, schema v6 unchanged. An old save keeps the
`nuketown-machines` omission and skips the parking.

### Unverified

On the device: (1) the order of gate entry, `initial_blackscreen_passed` and
the stock revive arrival (+9–19 s); (2) the parking holds and is released; (3)
recall fidelity for each identity and whether `exploder(500+script_int)`
persists. Then extract the `zm_nuked` mapents to count the location pools
(needed for exact location, "level B").

## 2026-11-05 — Offhand (lethal / tactical / placeable mine) capture

Full report: `research/capture.md` (part B) (task 958b88c5).

- PC `PlayerCmd_takeAllWeapons` (`t6zm.exe` `0x6263c0`, id `0x7a8`) loops over
  the 15 held records `ps+0x248+0x1c*i` (`0x626431-0x626468`) and calls the
  take helper `0x52c320` (the same helper `takeWeapon` `0x461b40` uses) on every
  non-zero record. `hasWeapon` (`0x515060` → `0x6d6d10`) scans the same records.
  ⇒ on PC, `takeallweapons()` removes held grenades and the claymore. The stock
  scripts agree: `_zm_chugabud.gsc:278-373` saves the lethal, EMP, claymore and
  monkey, takes everything, then gives them back. Guest: same symbol `0xa1b77c`
  and layout, body not disassembled (APK extraction absent) — Unverified.
- The offhand identity is script state (`player.current_lethal_grenade`,
  `current_tactical_grenade`, `current_placeable_mine`,
  `patch_zm/_zm_utility.gsc:3213-3345`). There is no engine getter:
  `getlethalgrenade`/`gettacticalgrenade`/`getweaponslistoffhands` are absent
  from both builtin tables. The read/write builtins (`hasweapon`,
  `get/setweaponammoclip|stock`, `giveweapon`, `setactionslot`,
  `getweaponslist`) are rows of the guest table with the PC ids.
- Lethal and tactical counts live in the clip (every stock reader). The claymore
  is written both as reserve (`claymore_setup`) and as clip (refill, pickup);
  pooling is unknown.
- Capture at `zombie_round_change_custom` (`_zm.gsc:3435`) precedes the round-N
  grenade award (`:3448`), and so does the restore (initial-wait `:3400`). An
  exact restore plus the stock award reproduces the original timeline, **if**
  `current_lethal_grenade` is written to the saved identity. Otherwise the
  award adds a second lethal. Predicted current v6 resume: initial frag ×2,
  with tactical and claymore lost.
- Decision: schema **v7**, one field `offhand`
  `{lethal,tactical,mine: {id,held,clip,reserve}|null} | null`. Adding the
  field to v6 would change `fingerprint(6)` and break every v6 save. A pre-v7
  payload gives a named omission, not a refusal.

### Unverified

- Guest `takeAllWeapons` body; claymore clip/reserve pooling; a qualified
  `claymore_setup` reference on a custom map. Experiments M1-M3 are in the
  report.

## 2026-11-05 — DLC5 re-extraction: device parity and the four mains

[dlc5.md](dlc5.md#part-c-dlc5-re-extraction-device-parity-and-the-four-resisting-mains) (owner owl, task 59d9f0b8):

- The device copy (`/sdcard/Emu/pluto_t6_full_game/usermaps/*`, `mods/DLC5/*`)
  and `<REQUIEM_DLC5>` are byte-identical: 41/41 SHA-256
  (`research/evidence/dlc5-reextraction/device-vs-pc.sha256.txt`). The only
  overlay difference: the device lacks `scripts/zm/zm_<map>/reviveIconFIX.gsc`
  (a last-stand HUD helper). `mod_patch.ff` has zero scripts, `mod_load.ff`
  one CSC; no DLC5 FF ships `_zm_game_module`/`_zm_perks`/`_zm_magicbox`.
- Temple and Theater mains were binary-patched by the porter (appended
  `include_weapons`/`custom_add_weapons`/`offhand_weapon_overrride` wrappers,
  originals renamed `*_orig`), leaving an unsorted export table; Theater also
  has its include table inside the pre-code string pool. Sorting the export
  table (and relocating Theater's includes) in an analysis copy makes the
  installed gsc-tool 1.6.2.364 decompile both completely. Cosmodrome decompiles
  in three export ranges. Asylum: 70/70 disassembled, 48/70 decompiled.
- New replay facts (bodies cited in the report): Kino teleporter has exactly
  three states (`core_linked`, `teleporter_linked`, 90 s cooldown clears both);
  Shangri-La perk layout is drawn by `init_random_perk_machines` between
  `_load::main` and `_zm::init`, `max_perks = 4`; Ascension PaP needs
  `lander_a/b/c_used` + `launch_complete`, `max_perks = 5`, first box forced to
  move; Asylum power is a single master switch, fixed perks, box locations
  gated by door flags. All four route power through the common
  `turn_power_on_and_open_doors` (`power_on`).
- Unverified: common-script parity on Android, the Shangri-La hook window,
  idempotence of a `power_on`-only replay.

## 2026-11-05 — Performance audit (offline counts, Android target)

[perf-audit.md](perf-audit.md) (owner owl, task 278a1566). Offline only, at
`main` `7679934`; no `mod/` or test change, no deployment. Counting tooling and
results: `research/evidence/perf-audit/` (`count_preload.js` wraps the existing
harness; `run_audit.py` drives the real GSC).

- The 20 Hz entry tick costs 23–33 script calls, 3–4 `getplayers`, no store or
  dvar access: not a hotspot.
- ~90 % of the script work at save and resume is `_savequit_json::ord()`
  (95-step linear scan, 48 `getsubstr` per char) and `_savequit_bytes::unb64()`
  (64 steps per char, no `break`). One heavy save ≈ 1.0 M `getsubstr` in game;
  eviction with 16 full slots 17.1 M; the gate reads ≈ 0.9 M (1 save) to
  2.5 M (16 saves) before the startup panel can draw.
- Lookup tables (no new builtin; `sim-lookup-tables.diff` on a disposable copy)
  cut these by 96–98 % with identical stored bytes; 452/454 offline tests pass,
  the 2 failures are the "refusal leaves `level` untouched" guard seeing the
  cache field. Case sensitivity of string array keys on the guest is
  unverified, so the change must self-test and fall back.
- A save on the port triggers a rewrite of the whole `players/config_zm.cfg`
  (`CL_WriteUserConfigIfModified` → `Dvar_WriteVariables`); its `sq_slot*` part
  is 11 KB (1 save) to 181 KB (16 saves, both banks), estimated from measured
  stored values. Its share of the freeze is unmeasured.
- Capacity (estimate, synthetic ids): a late TranZit state with its 12 bench
  rows serializes to 2.6–3.4 KB, above the 2048-byte bank of `store::plan`, so
  the save would be refused. Device check E1 in the report.
- Unverified: every device millisecond; the per-operation cost on the port
  (E3); script versus file-rewrite share of the freeze (E2).

## 2026-11-06 — Facts measured on the Android port, absorbed from the 2026-11-06 audit

Ground-truth copy of device measurements that lived in `/tmp` and in the audit
note (`notes/AUDIT-2026-11-06.md`, branch `wt/t_c9561423`, commit `7a7f337`;
Appendix A and §1.7 unless another provenance is named. Raw pulls were
`/tmp/audit-device/config_zm.cfg` and `t6requiem_log.txt`, disposable copies).
Port identity for every fact: T6Requiem 2.1.0-beta (`com.t6requiem.bo2arm`,
versionCode 25), Android, `SM_F971B`.

- **An unresolved qualified reference rejects the whole script at load, per
  map.** On `zm_factory` (2026-11-05 17:18 run), `t6requiem_log.txt:4447`
  `[mods] C:\t6zm\scripts\zm\zzz_sq_replacefunc.gsc: NOT loaded: unresolved
  maps/mp/zm_nuked_perks::turn_perks_on (0 arguments): not a builtin of this
  game and not in the included scripts (Plutonium-only function?)`; the same
  file loads on `zm_nuked` (2026-11-06 session, audit §1.7: `60 of 60
  script(s) loaded`, log line 5969, 0 `NOT loaded`). Qualified
  `path::function` references are therefore resolved against the scripts of
  the map being loaded: a mod file shared across maps must not reference a
  helper that only one of those maps provides. The replacefunc behaviour
  itself was never measured (`sq_rf_gate` undeclared).
- **Startup latency timeline, run `20261105T104321Z`** (probe
  `zzz_sq_latency.gsc`; all values in game-time ms, and game time stops during
  engine freezes, so these numbers exclude any freeze the run hit):
  `sq_lat_gate_enter 2050`, `sq_lat_gate_ready 2050`, `sq_lat_panel_request
  2050`, `sq_lat_panel_first_tick 2050`, `sq_lat_panel_first_input 7600`,
  `sq_lat_gate_exit 8750`, `sq_lat_restore_end 8750`,
  `sq_lat_entry_first_tick 8800`, `sq_lat_panel_ticks 133`,
  `sq_lat_probe_ticks 861`, `sq_lat_probe_ms 43100`, `sq_lat_mod_init 0`,
  `sq_lat_entry_ticks 0`. Map not recorded in the keys.
- **Nuketown machine census, run `20261104T211347206539Z`**: launch tuple
  `zm_nuked`/`zstandard`/`nuked` agreed by mapname, `ui_gametype`, location,
  `g_gametype`, `level.scr_zm_ui_gametype` and `level.script`;
  `sq_nk_count 5`, `sq_nk_events 809`, `sq_nk_ticks 1788`. The 64-slot ring
  kept events 746-809, all `change|vending_revive|script_model|
  zombie_vending_revive_on`, origin moving along y (≈3557 → 639) and z
  decreasing at ~50 ms steps: the stock descent of the Quick Revive machine,
  sampled. Earlier events were overwritten by the ring.
- **`sq_diag_*` keys are overwritten by every run.** The last write visible in
  the audited config was the 2026-11-05 17:18 `zm_factory` report
  (`sq_diag_restored "round ; scoreboard ; weapons ; perks ; equipment ;
  position ; "`, `sq_diag_unsupported "character ; nuketown-machines ; "`,
  `sq_diag_warn "no-save-for-launch: 11_zm_highrise_8_zclassic_7_rooftop"`,
  `sq_diag_payload_bytes 805`, `sq_diag_stored_bytes 2704`,
  `sq_diag_chunks 4`). A mixture of maps inside these values means more than
  one run produced them; read them as indicative only.
- **Mod `logprint` output lands in `mods/DLC5/games_mp.log`, not in
  `t6requiem_log.txt`.** Measured on the 2026-11-06 Nuketown sessions: the
  `sq_nk|` traces and `logprint` notes were absent from `t6requiem_log.txt`
  (`65bea310…`, 123,771 B) and present in
  `/sdcard/Emu/pluto_t6_full_game/mods/DLC5/games_mp.log` (`52269747…`,
  9,538,458 B). This also answers the audit's Unverified item on `logprint`
  location (audit "Unverified", last bullet). Verbatim lines and digests:
  `research/nuketown.md` §B.1. Caveat kept: this re-measures
  a DLC5 active match; `research/storage.md:757` had already made the
  same correction in 2026-11-01, so the finding is consistent, but the
  stock-map equivalent path was not re-measured by the audit.
- **The solo Quick Revive pool holds one machine key out of four per load.**
  The revive is alone in its draw pool (NP:47-60, 56-60) and the other three
  keys stay empty on every load (`_savequit_nuketown_machines.gsc:103-105`,
  PC source citation), so a fresh load draws the saved key 1 time in 4 and the
  "saved key not drawn" fallback occurred 3 times out of 4 until merge
  `0c95efb` taught `place()` to relocate onto the free saved key (see
  `MODLOG.md` 2026-11-06). Device evidence: `games_mp.log` lines 68572 vs
  68732-68733 (save `arrive loc=2`, resume `recall loc=4`);
  `research/nuketown.md` §B.0, §B.2.

## 2026-11-10 — Perk HUD materials on the port: where they live and why a converted map misses them (scout card t_3f15c488)

Provenance: the four facts below are absorbed from the deliverable
`research/hud.md` (part D) (branch `wt/t_3f15c488`, commit `585e937`;
NOT merged into `main` at the time of writing — read the fact there for the
full tables and the manual check §4). Each was re-read in that deliverable
before being written here. Labels keep its discipline: PROVED = read in the
cited bytes/log lines, DEDUCTION = consequence of proved facts.

- **PROVED: `patch_zm.ff` carries the whole T6 LUI as rawfiles.** The in-game
  perk HUD is `ui_mp/t6/zombie/hudperkszombie.lua`, a rawfile of
  `patch_zm.ff` (listing `artifacts/pc-round-source-recovered/logs/patch_zm.list.txt:437`),
  extracted read-only with Unlinker; it is Lua 5.1 bytecode (sha256
  `e02a00cfd828979e80175abe0ccd0b53fd7350fe6bccdde4f096abf169094d9d`), whose
  string table is readable with `strings`/`grep -a` without an extractor:
  the per-perk `clientFieldName`/`material` pairs and their byte offsets in
  the file are tabled in the deliverable §2 (e.g. `perk_quick_revive` →
  `specialty_quickrevive_zombies` at offset 2316). The buildable, powerup
  and D-pad icon tables sit in the same fastfile (`hudbuildableszombie.lua`,
  `hudpowerupszombie.lua`, `huddpadareazombie.lua`, beside `basezombie.lua`).
- **PROVED: perk icons are per-map fastfile content, not common or patch
  content.** Each official map ships its icons as `image, <name>` +
  `material, <name>` pairs inside its own `zm_<map>.ff` (TranZit listing
  `artifacts/deployed-replay-transit/logs/zm_transit.list.txt:564-693`; the
  six-map material sets with FF digests are in
  `evidence/hud-provider/perk-materials.txt`). `patch_zm.ff` carries only the
  two keycard HUD icons (`patch_zm.list.txt:144,146`), and
  `common_zm.ff`/`code_post_gfx_zm.ff`/`code_pre_gfx_zm.ff` carry none. The
  DLC5 packages carry none either — a weak negative on the nine map mains,
  whose Unlinker listings are partial (strong negative on `mod_patch.ff`:
  its 214 materials are all weapon/fx/menu).
- **PROVED: the phone root has loose images and the port counts them.** The
  Android game root has an `images/` directory with 21 loose `.iwi` files,
  all supplied by DLC5 (`loadscreen_dlc5_asylum.iwi`, `menu_dlc5_moon_select.iwi`,
  ...). The engine counts this pool per mod to fill missing frontend
  materials: `[content] mod zm_ccube_u_waw: 0 images for its missing
  frontend materials` (`t6requiem_log.txt:1997`, 2026-11-10 run). Loose
  `images/<name>.iwi` therefore look like a supply channel for missing
  materials, measured for frontend only — whether it covers HUD materials is
  the deliverable's experiment 2.
- **PROVED: the stock Nuketown zone on the device is byte-identical to PC.**
  `adb shell sha256sum /sdcard/Emu/pluto_t6_full_game/zone/all/zm_nuked.ff` =
  `c23854d5e39d2905f5df5d87ac4a9a16dabb379fb0ef337dabd2d5f556545cbf`, equal
  to the PC digest — a stock map holds its own perk icons on the phone, so
  the missing icons of the 2026-11-10 `zm_ccube_u_waw` run (WaW→BO2
  conversion) are a content gap of that bundle, not a port-wide inability to
  load these materials (DEDUCTION). The deliverable's verdict: not a mod bug
  and not a port hole; the restore is functionally correct, and the cheapest
  remedies are documented there (§5: document the limit, loose-image probe,
  or ship the pairs at conversion time).

### Unverified

- What exactly renders the observed text where the icon should be (engine
  fallback vs `_hud_util.gsc::showperk()` spawn row); needs a verbatim
  screenshot (deliverable §2).
- Whether the loose-image rule (`images/<name>.iwi`) resolves HUD materials
  or only frontend materials.
- Whether the port renders a resolved icon material correctly (stock-map
  Nuketown check, deliverable §4, manual run asked from elo).

## 2026-11-10 — Guest VM: a subscripted struct raises "struct is not an array" (any key)

Measured on `zm_ccube_u_waw` (WaW→BO2 conversion, mod 0.2.14, run 2026-11-10):
during the **init** debris snapshot (58.5 s wall time, before any capture),
eight `zombie_debris` entities produced 16 server script errors — per entity
`_savequit_capture::snapshot_debris +133: struct is not an array` followed by
`+195` idem (`t6requiem_log.txt` lines 5659-5689, evidence pack
`<EVIDENCE>/t6-savequit-2026-11-10/`). Bytecode mapping:
gsc-tool 1.6.2.364 `-m comp -g t6 -s pc -d` + `-m disasm` of the deployed
source puts +133 on the registry read
(`isdefined(level.sq_debris_flags[name])`) and +195 on the registry write
(`level.sq_debris_flags[name] = ents[i].script_flag;`), both subscripts on a
`spawnstruct()` product; identical `getentarray` enumeration and `entity_id`
runs in `_savequit_ids::present_ids` produced **zero** errors.

The key shape does not matter, the container does. gsc-tool 1.6.2.364
(`-m comp -g t6 -s pc` then `-m disasm`, PC-format bytecode, the format the
port loads) compiles every subscript to `OP_EvalArray`: for
`s = spawnstruct();` the reads `s["lit"]`, `s[name]` and `s[name + ""]` each
emit their key (`OP_GetString "lit"`, `OP_EvalLocalVariableCached`,
`... OP_GetString "" OP_Plus`) then `OP_EvalLocalVariableCached <s>` +
`OP_EvalArray`; only `s.field` emits `OP_CastFieldObject` +
`OP_EvalFieldVariable field`. Probe compiled 2026-11-10 (save as
`scripts/zm/probe.gsc`, `gsc-tool -m comp -g t6 -s pc`, then `-m disasm` on
`compiled/t6/probe.gsc`):

```
probe(name)
{
    s = spawnstruct();
    s.field = 1;
    a = s["lit"];
    b = s[name];
    c = s[name + ""];
    d = s.field;
    e = level.zombie_vars["zombie_spawn_delay"];
    return a;
}
```

So a literal key on a
struct is the same `OP_EvalArray` the device rejected, not a field op. The
literal-key read that worked on that run, `level.zombie_vars["zombie_spawn_delay"]`
(`OP_GetString` + `OP_GetLevelObject` + `OP_EvalFieldVariable zombie_vars` +
`OP_EvalArray`), worked because `zombie_vars` is an **array**
(`level.zombie_vars = [];`, stock `_zm.gsc:853` in
`artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/zombies/`), and
runtime keys on plain arrays worked too (the codec tables built and
base64-encoded the valid payload). So on that guest: subscripts on **arrays**
are safe whatever the key, subscripts on **structs** are not. Fix:
parallel-array registry (`mod/_savequit_capture.gsc`,
snapshot_debris/debris_flagged); the offline oracle routes every translated
subscript through a guest index check that raises on a `spawnstruct()`
product (`tools/lib/gsc_offline.js` `GUESTINDEX`), pinned for the literal,
runtime and computed key shapes by `GSCDebrisStructSubscriptMutationTests`
(`tools/lib/gsc_restore_tests.py`).

### Unverified

- A literal or computed key on a struct raising on the device: deduced from
  the identical opcode (`OP_EvalArray`), only the runtime-key form was
  observed failing.
- Whether reads on structs throw for keys that name an **existing** field.
- The same behaviour on PC Plutonium (the v7 payload itself wrote fine; the
  save-session errors, if any, live in that session's log, which was not
  pulled).

## 2026-11-10 — Phase banner accuracy and invulnerability readability (task t_29322312)

Full analysis and design: `research/hud.md` (part B).

- **PROVED (both tables): no builtin reads invulnerability.** Only the setters
  are registered (`guest-server-builtins.tsv:1050-1051`,
  `pc-builtins.tsv:1050-1051`). `isgodmode` (row 429 in both) shares its
  handler with `is_ps3`/`is_xenon`/`is_wiiu`/`ispregameenabled`
  (guest `0xa15b3c` `PlayerCmd_buttonPressedDEVONLY`, PC `0x857ff0`): a
  release stub, not a state reader. No entity/client field either.
- **PROVED (code, `14d4e9e`): LOADING ends on the first press of
  attack/aim/use/frag/melee (`mod/_savequit_hud.gsc:579`) or 16 s of game time
  after the choice (`mod/_savequit_provider.gsc:185`)**, never on the restore's
  end. The restore's real end is `level.sq_map_start_complete`
  (`mod/_savequit_main.gsc:127`), in the frame stock unfreezes controls
  (`_zm.gsc:3400-3411`).
- **MEASURED (port, Nuketown, 2026-11-10 campaign log):** gate entry 2050 ms,
  `initial_blackscreen_passed` observed at 7300 ms, adapter replay at 7350 ms
  (`dlc5_games_mp.log:71532-71595`).

### Unverified

- Whether the confirming tap is still read by the first `status_tick`; whether
  `level.time` catches up after an engine stall; `arecontrolsfrozen` return
  semantics. Experiments in `research/hud.md` §B.11.

## 2026-11-10 — zm_ccube_u_waw: map files, scripts and power chain (card t_d4da7f85)

Full analysis: `research/power.md` (part A). Facts worth keeping here:

- **PROVED: map bundle on the phone.** `adb -s 192.168.1.134:40805`,
  `/sdcard/Emu/pluto_t6_full_game/mods/zm_ccube_u_waw/`, pulled read-only to
  `artifacts/ccube/ff/` (git-ignored). SHA-256:
  `zm_ccube_u_waw.ff` `ed7ca2badf44fcf2b927995647a77432251eeb2163596f1caee965a8a472e663`,
  `mod.ff` `cd38829f9bd6dd9729dd24c611a3a5e7b4ab2a933ceec358733e26f3a3344578`,
  `mod_load.ff` `9768c3b00c743534ba9eff9ff278b196589b211a653afb046de12183a64e202a`,
  `mod.json` `3c615b131f52892f5b8b935319e971ccba7be47eba818d8d6c4f72e9fb9bdb0d`.
  The map is not installed on the PC (no `mods/zm_ccube_u_waw` under the
  Plutonium `storage/t6`); the PC only has the original WaW map under
  `<WINE_PREFIX>/drive_c/users/steamuser/AppData/Local/Plutonium/storage/t4/mods/nazi_zombie_ccube_u/`.
- **PROVED: the bundle decompiles completely.** `tools/gsc_sources.py` with the
  pinned Unlinker/gsc-tool: 99 scripts (map zone) + 34 (`mod.ff`), 0 errors,
  output `artifacts/ccube/gsc/` (manifest with every digest). 99 matches the
  device log `[client] zone zm_ccube_u_waw: 2180/2180 assets loaded, abort 0,
  99 scripts`. Mapents: `artifacts/ccube/mapents/maps/mp/zm_ccube_u_waw.d3dbsp.ents`,
  SHA-256 `aea55dfc794d0157096f2fbd47a32b7a4eb0d4126937e64b5e3644d16aba4d88`.
- **PROVED (PC-format bytecode, static): power is a 3-part build plus a lever**
  (`maps/mp/waw/_power_build.gsc`), which sets the WaW flag `electricity_on`;
  `maps/mp/waw/_waw2bo2_compat.gsc:176-223` bridges `electricity_on` and
  `power_on` both ways. The stock `turn_power_on_and_open_doors()` only sets
  the BO2 side; the build table, lever, spawn cage and Iron Man arm trigger
  are map-private entity state.
- **PROVED: doors use the stock marker.** 9 `zombie_door` triggers, all
  `script_noteworthy "magic_door"`, handled by stock `_zm_blockers`
  (`door_opened` writes `_door_open`). The capture's `_door_open` rule is right
  for this map.

### Unverified

- Runtime value of `electricity_on`, `level.power_build` and the build
  entities after a resume (experiment 1 of the report).
- Cause of the 8×2 `snapshot_debris: struct is not an array` errors: matches
  the map's 8 flagged `zombie_debris`; VM difference suspected, not measured.

## 2026-11-10 — Position replay levers: 2.3 call surface and trace bodies (card t_99bba55e)

Design: [restore.md](restore.md#part-b-safe-position-replay-for-the-generic-core-collision-probe-design). Evidence:
`research/evidence/position-restore/` (`SHA256SUMS` lists every file).

- **PROVED (static, Android 2.3 guest): the server builtin tables are
  identical to 2.1.** Guest ELF
  `<EVIDENCE>/t6requiem-2.3-apk/extracted/assets/guest/t6zm_guest.elf`,
  SHA-256 `ea0004e48e55d75da037fd951726faf648a9a595f61ae3a8b05a84447ed0eeba`.
  Reconstruction script `evidence/position-restore/guest23_tables.py`
  (2.3 constants: copy records `0x183c2b8` x 46,357, blob `*(u32*)0x1956be8 =
  0x126e238`, fixups `0x18c63f8`, x87 branch for 10-byte records; table
  symbols `functions 0x2106108`, `common_functions 0x1f33370`). Output
  `guest23-server-builtins.tsv`, 1,516 rows; its (table, name, id, min, max)
  set equals `evidence/guest-server-builtins.tsv` (2.1, `6addeabe…`).
  Handler addresses differ; the proven call surface carries over to the
  phone's build.
- **PROVED (both targets): `setorigin` has no collision test and no clamp.**
  It writes the origin, adds `1.0` to `z`, toggles `eFlags` bit `0x2`, and
  relinks. Guest 2.3 `PlayerCmd_setOrigin` `0x87d4f0` (`fadd` `0x87d6cc`,
  `eor #0x2` `0x87d6ec`); PC `0x821d30` (`addss [0xbfdd24]` = `1.0f`,
  `xor [eax+0xfc],2`). A position readback is a write check, not a safety
  proof.
- **PROVED (both targets): `playerphysicstrace(a, b)` is a standing-hull
  sweep** with `(-15,-15,0)`/`(15,15,70)`, mask `0x820011`, no excluded entity
  (`0x3ff`), returning only the end position. Guest 2.3 `0x4d8fdc`
  (`SV_TraceCapsule 0xfa1ef8`, `playerMins 0x33546a8`, `playerMaxs 0x3354698`);
  PC `0x84e5d0` (`.rdata 0xc8176c`/`0xc81778`). The same mask appears in
  `BG_CheckProne` and `node_droptofloor`.
- **PROVED (both targets): `positionwouldtelefrag(v)` tests bodies only**
  (`CM_AreaEntities` mask `0x2800000`, client or entity type `14`), never
  world geometry. Guest `0x796cbc` → `_Scr_BoundsWouldTelefrag 0x3de898`;
  PC `0x84c550`.
- **PROVED (static): no script-visible start-solid flag.** The 2.3 guest has
  no `startsolid`/`allsolid` string; `physicstrace` (guest `0x4d82cc`) always
  returns an array (`Scr_MakeArray` unconditional after the trace).
- **PROVED (source): the zombies out-of-playable-area monitor kills a player
  outside an enabled `player_volume` within 3 s** (`_zm.gsc:1467-1531`,
  copied in `zm_ccube_u_waw` `_waw2bo2_zm.gsc:1395-1440`). Any position
  replay must check zone enablement after the door replay.

### Unverified

- Start-inside behaviour of `SV_TraceCapsule` per collision kind, which the
  design's pair sweep relies on (experiment 1 of the design).
- Whether the live player's body is hit by `playerphysicstrace` (content
  bit `0x800000` is shared with the telefrag mask).

## 2026-11-10 — Adapter families: conversions are two script sub-families (card t_ec461486)

Deliverable: `research/map-families.md` (part A). Facts, each sourced there:

- **The phone carries 10 converted maps**: 9 DLC5 *Zombies Declassified* 2.0.5
  (`usermaps/zm_{prototype,asylum,sumpf,factory,theater,pentagon,cosmodrome,temple,moon}`)
  and 1 B2W map (`mods/zm_ccube_u_waw`, waw2bo2 0.2.14) [device, `adb shell ls`].
- **"B2W" is the converter** `github.com/Ticass/B2W` (package `waw2bo2`, HEAD
  `16dc7b7` = 0.2.15). It copies `_waw2bo2_compat.gsc` verbatim into each map
  (`gscport.py:3897-3898`); that file sets `level.waw2bo2_compat_ready = 1` and
  holds the `electricity_on`↔`power_on` bridge, whose body is identical from
  v0.2.2 to v0.2.14 and only wraps `clientnotify` in v0.2.15 [conv].
- **DLC5 shares no script layer with B2W**: no `waw2bo2` symbol and no
  `electricity_on` in the recovered DLC5 bodies; all nine maps power on through
  the stock `_zm_game_module::turn_power_on_and_open_doors()`; none of the 585
  recovered buffers nor the device overlay forks `_zm`, `_zm_blockers`,
  `_zm_perks` or `_zm_game_module` [pc-bc, device].
- **Two DLC5 switches do work after the trigger, outside any `power_on`
  listener**: Verrückt (perk notifies, `zm_asylum.gscasm:3704-3725`) and Der
  Riese (`connect_zones`, `zm_factory.gsc:681-682`). A generic `power_on`
  replay skips both [pc-bc].
- **Moon airlocks are outside the core's door scan** (`zombie_airlock_buy`,
  `zm_moon_utility.gsc:15-35`; core reads only `targetname zombie_door`,
  `mod/_savequit_capture.gsc:331`) [pc-bc, mod].

### Unverified

- That the 585 buffers are every script of the nine zones (device zone script
  count not yet read), and that the generic `power_on` replay powers the
  machines of the listener-pattern DLC5 maps on the port.

## 2026-11-11 — Window release vs. stock invulnerable sequences (task t_96e2f263)

Full study: `research/resume.md` (part E). Facts (PC x86 decompile,
bytecode identical on the phone per the audit of t_f917cc28):

- Exact script brackets of a stock invulnerable span: Buried
  `time_bomb_restore_active && !time_bomb_restore_done` (stock disable 2 s
  after, `_zm_weap_time_bomb.gsc:1309,1333-1342`); Mob `afterlife_revived`
  (`_zm_afterlife.gsc:552-586`) and `on_a_plane && !afterlife`
  (`zm_alcatraz_sq.gsc:1201-1278`, `zm_prison_sq_final.gsc:425-504`); Origins
  `giant_robot_transition` (`zm_tomb_giant_robot.gsc:1177-1249`); Die Rise
  `ignore_insta_kill` (`_zm_chugabud.gsc:41-77`); Shangri-La `is_on_minecart`
  (+1.33 s, `zm_temple_minecart.gsc:278-356,734-772`) and `flushed`
  (`zm_temple_pack_a_punch.gsc:758-818`); Ascension `lander`
  (`zm_cosmodrome_lander.gsc:745-813`).
- Moon's pad protection starts and ends in the same frame
  (`zm_moon_teleporter.gsc:76-88`): nothing for a release to cut.
- `time_bomb_restore_active` stays set through the Buried side-quest special
  round (`_zm_weap_time_bomb.gsc:699-700`, `zm_buried_sq_tpo.gsc:123-126`).

### Unverified

- Whether `dodamage` and the damage callback run under invulnerability (decides
  whether Who's Who can start inside a window, and whether
  `ignore_insta_kill` can stick after `zm_highrise_classic.gsc:326-328`).

## 2026-11-11 — Release files by map family; native BO2 usermap marker (card t_2a607cb1)

Detail: `research/release-packaging.md` (part B).

- Six release files: `sq_runtime`, `sq_storage`, `sq_interface`, `sq_restore`,
  `sq_maps` (stock BO2: TranZit and its buildables, Nuketown, Die Rise; the
  former `sq_transit` is folded in), `sq_b2w` (waw2bo2 layer: `ccube*`).
  [offline] `tools/gsc_bundle.py build`: 60 modules, 763 functions, symbol
  diff source vs release empty.
- [offline] `tools/script_budget.py` on the 2026-11-10 device listing: margin
  39 on zm_transit + DLC5, 35 on zm_moon + DLC5 (worst), 57 on the three B2W
  conversions and on zm_octagonal (51 if its six in-FF `scripts/zm/` count).
- [offline] compiled `sq_maps.gsc` is 83 749 bytes (largest loose object seen
  loading on 2.3: 38 KB; unverified on the device).
- [pc-bc] Native BO2 usermaps built on the community `_zm_usermap` template set
  `level._usermap = 1` (`maps/mp/maptypes/_zm_usermap.gsc:43`,
  `setup_zombie_defaults()`, called at `zm_octagonal.gsc:45`). The field is in
  no decompiled B2W map and no stock source. `zm_octagonal` forces
  `g_gametype zstandard` and `ui_zm_mapstartlocation zm_octagonal`
  (`zm_octagonal.gsc:39,42`). Sources: `artifacts/b2w-sample/zm_octagonal/gsc/source/`.
- The registry's `families()` refuses that family by name
  (`refused:native-bo2-usermap:<asset>` in the restore report).

## 2026-11-11 — Schema v8: emulated perks, B2W replay, named refusals (card t_893f691d)

- Contract: `version() = 8`, new last row `emulated_perks` (`optional_ids`,
  fallback `null`); `replayable` = 6, 7, 8; the v7 registry fingerprint is
  frozen at `cba16147…2646` (the device save of 2026-11-10,
  `tools/lib/fixtures/save-v7-ccube-u-device-2026-11-10.json`, read back
  unchanged by both codecs and both stores). Design: research/emulated-perks.md
  §3-§4; contract text: docs/SPEC-v1.md §5.3.
- R1 uses the map's own predicate `waw_perk_emulated` (resolved in
  `maps/mp/waw/_waw2bo2_compat`) instead of the report's two-branch rule (table
  read or "sold by a machine"): the function exists in the 0.2.14 and 0.2.15
  switch builds (`U/waw/_waw2bo2_compat.gsc:1358-1381`, `C/…:1965-1985`) and in
  the table build (converter `compat/_waw2bo2_compat.gsc:2320-2323` at
  `16dc7b7`), so one rule covers both. [pc-bc]
- Lookups only target modules proven present: compat by B1
  (`U/…:16-19`), the vending module by a live trigger of its targetname
  (`zombie_vending` -> `_zombiemode_perks`, `U/waw/_zombiemode_perks.gsc:16`;
  `zombie_vending_black_ops` -> `_zombiemode_perks_black_ops`,
  `C/waw/_zombiemode_perks_black_ops.gsc:14`). [pc-bc]
- Release layout unchanged: 6 files; `_savequit_emulated_perks.gsc` joins
  `sq_b2w`, `_savequit_hidden_perks.gsc` joins `sq_restore`. Budget with the
  built release (device listing of 2026-11-10): B2W conversions and
  zm_octagonal 57, zm_moon+DLC5 35, zm_temple+DLC5 37, zm_asylum+DLC5 36,
  zm_transit+DLC5 39, stock 57; equal to main.

### Unverified

- `getfunction` returning `undefined` for a missing export (R3) and the whole
  replay on the device: offline oracle only (research §5 experiment 1).
- WaW `perk_think` threaded from a restore (not a purchase) on the guest VM.

## 2026-11-11 — DLC5 in one adapter, nine rows (card t_fafc736b)

Detail: `research/dlc5.md` (part A). Code: `mod/_savequit_dlc5{,_rows}.gsc` in `sq_b2w`.

- [pc-bc] Five and Shangri-La call the stock primitive from their own power
  listener (`zm_pentagon.gsc:306`, `zm_temple_power.gsc:79-85`): a generic
  primitive replay ran it twice there; their rows set the switch flags instead.
- [offline] 770 OK (main 744); 9 row mutants + 17 single-op mutants red; margins
  unchanged (worst zm_moon + DLC5: 35).
- [pc-bc] A `flags` row's readback requires `level.power_local_doors_globally`,
  written only by the stock primitive (`_zm_game_module.gsc:122`): Five sets
  `power_on` itself, so that flag cannot prove its listener ran (review
  t_c510975e F1).

## Save bank layout 2 implemented (2026-11-11, card t_d6c91d69)

- Source of truth: `research/storage.md` (part A) (wt/t_8a60606f `4298eac`);
  contract `docs/SPEC-v1.md` §4.5.
- Constants before/after (`mod/_savequit_store.gsc`, `tools/lib/savequit_contract.py`):
  slice 256 -> 752 bytes, chunks per bank 8 -> 8, bank 2048 -> 6016 bytes, value
  cap 1024 -> 1020 characters (append and `bytes::unb64`), keys 304 -> 304.
- Marker `"layout":2`; absent = layout 1 (read only); other values refused
  `unknown bank layout N`. Schema version unchanged (8).
- Refusal `payload exceeds bank capacity (6016 bytes)` from the bounded
  serializer (`json::encode(n, budget)`, `codec::serialize`,
  `core::independent_snapshot`) and a second check in `store::plan`.
- Offline harness (`tools/lib/gsc_offline.js`): the `setdvar` shim now applies
  CleanDvarValue (1023 characters, `"` -> `'`); opt-in `string_guard` raises
  `max string length exceeded` when a translated function returns a string over
  8191 characters.
- Fixtures: `tools/lib/fixtures/phone-saves-layout1-2026-11-11.json` (the six live
  phone saves v5-v7 of config sha256 `450bd6ab…f58c`, layout 1, digests OK);
  `save-v8-mob-late-19-doors.json` (2240-byte late Mob state, 3 layout-2 chunks).
  The device fixture `save-v7-ccube-u-device-2026-11-10.json` is unchanged
  (sha256 `1f3dd709…8c8d`) and reads back; its layout-1 rows are rebuilt byte for
  byte. No v8 device save exists in the repo: the phone saves are v5-v7.
- Unverified: device acceptance (layout-2 save above 2048 bytes surviving a cold
  restart on Beta 2.3); a 1018-character token flushed and reloaded on the phone.

## Origins generators and staffs design (2026-11-11)

[tomb.md](tomb.md#part-c-origins-zm_tomb-capture-and-replay-design-for-the-six-generators-and-the-staffs) owns the Origins
generator/staff capture and replay design (task t_f1614089). Facts: the six
generators are readable in pure GSC (`level.zone_capture.zones`, entity flags,
`n_current_progress`, world clientfields via `codegetworldclientfield`, present
on guest and PC); the next recapture round is a thread local
(`zm_tomb_capture_zones.gsc:2141,2156`), unreadable. Device `zm_tomb.ff` and
`zm_tomb_patch.ff` are byte-identical to the PC files (adb `sha256sum`,
2026-11-11) and the phone has no tomb script override. `staff_revive_zm` is an
`item` weapon (OAT dump), so the generic weapons row never saves it and
`watch_staff_usage` (`zm_tomb_utility.gsc:632-640`) removes a replayed upgraded
staff. Decision: `tomb.world` v1 in the existing `power` envelope, no schema
bump; staffs refused beyond pristine in phase S1.

## Origins generators implemented (2026-11-11, task t_6c62d048)

Design: `research/tomb.md` (part C) (branch `wt/t_f1614089`, commit
8f8df21). Implementation: `mod/_savequit_tomb.gsc` (adapter, capture refusals
R1-R10, plan with R11 and restore-side R8), `mod/_savequit_tomb_power.gsc`
(replay), `mod/_savequit_tomb_format.gsc` (payload), registry row
`tomb / zm_tomb / zclassic / *`, all three fused into `sq_maps` (still six
release files). Save contract `tomb.world` v1, field by field:

- `model` `"tomb.world"`, `version` `1`, `data` with exactly three keys:
  - `generators`: array of strings, a subset of the six registered names
    (`generator_start_bunker`, `generator_tank_trench`, `generator_mid_trench`,
    `generator_nml_right`, `generator_nml_left`, `generator_church`,
    `zm_tomb_capture_zones.gsc:330-345`), registration order, no duplicate;
    `[]` = observed, none held; never `null`.
  - `lost`: bool, copy of flag `generator_lost_to_recapture_zombies`.
  - `staffs`: the literal `"pristine"` (phase S1); any other value is a parse
    error, reserved for the staff lane as `tomb.world` v2.
- Single declaration: `mod/_savequit_tomb_format.gsc` (build/parse). Measured
  size: 225 bytes with six names and `lost=true` (`tools/lib/tomb_tests.py`
  T1); the store cap is 2048.
- No schema bump: the payload rides the existing `power` `map_state` row, so
  no row, codec type or fingerprint changes (highrise.world precedent).

Facts and decisions:
- The stock transition `set_player_controlled_area` is resolved with
  `getfunction("maps/mp/zm_tomb_capture_zones", ...)`, never a qualified
  `maps\mp\zm_tomb_*` reference, so `sq_maps` loads on every map
  (tomb_tests T15). Clientfields are read and written through the builtins
  `codegetworldclientfield` / `codesetworldclientfield` (guest table rows).
- Replay order inside the core power slot: `lost` flag, generators in payload
  order, Pack-a-Punch readback (six held), machine/box lock readback, then the
  core doors and debris. A failed readback is terminal
  (`tomb-replay-readback:<zone|pap>`). The stock power primitive is never
  called on Origins (0 calls in every offline resume).
- Design §7 defect 1 closed: the adapter declares `restore_power`, so
  `_savequit_power::plan` never plans the generic switch on Origins, and a v6-v8
  save is refused by R11. Defect 2 closed by refusal: a staff in the saved
  loadout is refused under R8 (`tomb-staff-progress:<element>`) before any
  mutation, instead of `giveweapon`.
- Zone init completes one network frame after `capture_zones_init_done`
  (`zm_tomb_capture_zones.gsc:121` threads, `:1435-1440` wait): validation
  waits for freshness (bounded, 2 s) before refusing
  `tomb-replay-world-not-fresh:<detail>`.

### Unverified

- E1/E2 of the design (launch tuple, live census, device replay) not run; the
  registry location stays `*` until E1. A mode other than `zclassic` on
  zm_tomb would get the generic core (defects of §7 back), not this adapter.
- `getfunction` on a map script on PC (Android measured, research/
  android-guest-gsc.md (part C)) and `set_player_controlled_area` called
  from a mod thread (design E2).

## Mob of the Dead afterlife: capture and replay design (2026-11-11, t_2f692f41)

Full study: `research/prison.md` (part A). Facts (PC x86 decompile of
`zm_prison_patch.ff`, byte-identical on the SM-F971B: `9406051d…a109`):
- The generic capture already runs on Mob (no registry row). In the ghost
  phase it reads score 0 (`_zm_afterlife.gsc:1417`), no perks (`:1529-1537`)
  and `lightning_hands_zm` (`:1415`), whose weapon file
  (`so_zclassic_zm_prison.ff`, `f7a93a01…`) says `inventoryType primary`,
  `clipSize 0`. A ghost-phase save is therefore corrupt today.
- `solo_lives` (`player.lives`) already holds the afterlife count on Mob; Mob
  has no Quick Revive machine (`zm_prison.gsc:103-117`). The HUD clientfield
  `player_lives` is not resynced by the restore.
- Perk power on Mob is 5 one-shot shockboxes (`perk_afterlife_trigger`,
  `zm_prison.d3dbsp.ents` 16539-16611); the trip reward lights them at
  `level.n_quest_iteration_count == 2` via `notify("damage", 1, level)`
  (`zm_alcatraz_classic.gsc:275-285`, `zm_alcatraz_sq.gsc:1345-1356`).
- Revision t_7837a3b6 (elo's decisions): a ghost is never saved. One capture
  refusal `refuse:prison-afterlife-ghost` = `afterlife == 1` or corpse defined
  or `lightning_hands_zm` held (`_zm_afterlife.gsc:479-480,766,1253,1415`);
  the ghost replay (re-entry, `getfunction`) is withdrawn.
- The bridge return goes through the electric chair ghost
  (`zm_alcatraz_sq.gsc:1940-1943`); the trip reward (`:1345-1356`) lands
  ≤ 1 s later (`:1322-1328`), while the chair ghost lasts ≥ 2 s
  (`_zm_afterlife.gsc:530,532,542`). A post-return save reads iteration 2 and
  5 lit perk boxes.
- `zm_prison.d3dbsp.ents` holds 16 shockbox models: 5 perk, 8 non-perk
  (gondola x2, laundry, tower, intro/cell x3, docks panel) and 3 door boxes.
  After a resume the HUD `player_lives` shows the stale stock value 3
  (`_zm_afterlife.gsc:150,234`) until the restore writes the clientfield.

## 2026-11-11 — Origins staffs phase S2 design (task t_1426f1e7)

[tomb.md](tomb.md#part-b-origins-zm_tomb-staffs-phase-s2-pieces-craft-held-charger-upgraded) owns the Origins staff design after S1
and supersedes [tomb.md](tomb.md) §C.5 and its
R8/R9/R10. Facts: per-weapon `ammoName`/`clipName` from the OAT dump of
`zm_tomb.ff` — only `staff_{fire,air,water}_upgraded_zm` and `staff_revive_zm`
share `staff_gun`; lightning uses `staff_lightning`, base air/water their own
(corrects S1). Staff parts and gramophone records are shared craftable pieces,
gems are not (`zm_tomb_craftables.gsc:224-278,713`). `zm_tomb.d3dbsp.ents`
(OAT `mapents`, sha256 `3085e6c9…69de9`): one spawn struct per staff piece,
crypt gem `script_flag` = `<p>_puzzle_1_complete <p>_puzzle_2_complete`. Tomb
unitrigger stubs receive `trigger` notifies from `tomb_unitrigger_think`
(`zm_tomb_utility.gsc:863-864`). Every one-shot piece thread is neutralised in
pure GSC; no `replacefunc` needed. A named-key staff object (1129 B) would
break the 2048-byte payload cap; positional v2 measures 218-359 B. Device
experiments E3-E7 in that document. Unverified: ammo pool sharing, script
`trigger` notifies on the guest, primaries list contents.

## Craftables shared by Mob and Origins: one layer, one table (2026-11-11, t_56da5a70)

Full study: `research/buildables.md` (part C). Facts ([pc-bc], device FF parity
re-measured by `adb shell sha256sum`):
- The compiled `maps/mp/zombies/_zm_craftables.gsc` asset is byte-identical in
  `zm_prison_patch.ff` and `zm_tomb_patch.ff` (48 246 B, SHA-256 `1de03f0c…33a1`,
  `artifacts/map-compatibility/raw/`). Both patch FFs on the SM-F971B equal the
  PC files (`9406051d…a109`, `770d8a2c…c2ca`); no craftables or per-map script
  override on the phone.
- Same bootstrap order on both maps (`_zm_craftables::init`, map
  `include_craftables`, map `init_craftables`, `think_craftables`); identical map
  wrappers `include_craftable`, `is_craftable`, `check_solo_status`; identical
  `onbuyweapon_riotshield`.
- Origins' drone is not in `level.zombie_equipment_list` (registered only by
  `_zm_equipment::register_equipment`), so the core `equipment` row never stores a
  held drone; holding or flying it calls `trigger_off` on its open-table stub,
  which moves `stub.origin` by -10000 (`stub.realorigin` keeps the real point).
- A late Origins save with every door and debris open exceeds the 2048-byte bank
  with S2's `tomb.world` alone (2083 B offline), like a late Mob save in v8
  (2240 B): capacity (BACKLOG P8) gates both maps.

## Mob of the Dead craftables: capture and replay design (2026-11-11, t_9ffdb08e)

Full study: `research/prison.md` (part B). Facts (PC x86 decompile of
`zm_prison_patch.ff`; device copy re-measured identical, `9406051d…a109`,
no `zm_prison` script override on the SM-F971B):
- 5 craftables, 17 pieces. Shield, acid kit and key pieces are shared in every
  mode; plane and fuel pieces become shared only in forever-solo
  (`zm_alcatraz_craftables.gsc:76-88,112-124`). In solo no piece ever uses
  `player.current_craftable_piece`: the whole state is level-side.
- The mod's `craftables` row reads `level.buildables_built`; Mob's ledger is
  `level.craftables_crafted` (`_zm_craftables.gsc:25,1582`), never read, and
  `level.buildable_stubs` is undefined on Mob: today every Mob piece and table is
  lost on resume, named only by the generic `map-private-state-unobserved`.
- `_zm_craftables` is not in the common zone: Mob functions must be reached by
  `getfunction` after the map check.
- Offline size: a late Mob save with all 19 doors open serializes to 2240 bytes
  in v8, over the 2048-byte bank, before any Mob-specific row (door ids up to
  49 characters). Decision proposed: `prison.world` v1 in the `power` envelope
  (perk part of prison.md §A.5 + a 58-byte `craft` part), no schema bump.

## 2026-11-11 — Save bank: the real limit and layout 2 (card t_8a60606f)

Design and evidence: [storage.md](storage.md#part-a-save-bank-extension-the-real-limit-and-layout-2).

- The 2048-byte bank is our constant (`chunks()` 8 x 256,
  `mod/_savequit_store.gsc:4,327,349`), not an engine bound.
- Engine `setdvar` keeps at most **1023** characters and truncates silently:
  guest 2.3 `CleanDvarValue 0x64280c` (`cmp w0, #0x3fe` at `0x6428a4`), PC
  `t6zm.exe` setdvar handler `0x83ce80` (`cmp edi, 0x3ff` at `0x83cf3a`). The
  phone config holds `t6sq_cap1024` as 1023 characters on a 1043-byte line that
  survived the 2.3 boot and rewrite. Our cap of 1024 (`_savequit_store.gsc:182`)
  is off by one; no current value reaches it.
- A GSC string is capped at **8191** characters: guest 2.3 `Scr_EvalPlus
  0x920d48`, `len+len+1 > 0x2000` -> "max string length exceeded". This, not a
  dvar write, explains the 8192 probe crash recorded in commit `b190986`.
- Phone (Beta 2.3, 2026-11-11): 304 `sq_slot` keys, longest save value 691,
  six live saves (v5-v7) digest-valid. Evidence:
  `research/evidence/save-bank-extension/`.
- Proposed layout 2: marker `"layout":2`, chunk = base64(`"<gen>:"` + 752-byte
  slice), 6016-byte ceiling, zero new keys, named refusal `payload exceeds bank
  capacity (6016 bytes)` from a bounded serializer.

## Mob afterlife implemented (offline, task t_5e60cba3, 2026-11-11)

- [offline] Design research/prison.md (part A) (a4682f7) implemented on
  wt/t_5e60cba3: G and C9 run in the core capture before any row, so the
  generic path can no longer write the ghost save of design §2.3 (mutant
  `g_core_hook` reproduces it: points 0, `lightning_hands_zm`, no perk).
  Schema v9 (`afterlife`, `optional_afterlife`); v8 fingerprint frozen at
  `135cc56b...`, v7 at `cba16147...` (`tools/lib/prison_afterlife_tests.py`,
  PrisonSchemaTests).
- [offline] The `prison_capture` op returned `saved = 0` with no notice on the
  round seam because the map-start gate had not resolved `save_known`
  (`_savequit_integration::active`, intent `none`): inert by design, not a
  refusal. The op now runs `refresh_launch` first; `gate_unresolved` keeps the
  inert case under test.
- [offline] Compiled `sq_maps.gsc`: 96 588 bytes on main a47dbbf, 112 949
  bytes with the four prison modules (`bash tools/build_mod.sh --compile-gsc`,
  6 files, 0 warnings). Script slots unchanged: `tools/script_budget.py
  --release build/mod/scripts` on zm_prison reads demanded 7, cap 64, margin
  57, byte-identical to main (also zm_moon/DLC5, zm_transit). The device load
  of a 113 KB loose script is **Unverified** (largest seen loading: 38 KB,
  release-packaging.md (part B)).
- [offline] Kill check `python3 tools/prison_afterlife_mutants.py`: 39 mutants,
  0 surviving, unmutated 0 red
  (research/evidence/prison-afterlife-impl/mutants.out.txt). Three of them
  close review t_1688ed32: `replayable-v8` (revision 8 dropped from
  `_savequit_schema::replayable`) turns red the `read_restore` of real v8 keys
  (the late Mob fixture in layout 2, 2240 B, and a short Mob save in layout 1),
  which the decoded-state transaction tests never reached; `docks_panel`
  (dock panel lookup dropped from `_savequit_prison_machines::lit_others`)
  turns red the lit `cable_puzzle_gate_afterlife`; `c10_fraction`
  (`n != int(n)` dropped) turns red `iteration: 1.5`, which must be C10, not
  a save at 1.

## 2026-11-11 — Mob craftables implemented: shared `_zm_craftables` layer, Mob table (card t_add09149)

Design: research/buildables.md (part C), research/prison.md (part B). Branch
`wt/t_add09149` (base `a47dbbf`). Offline only.

- [offline] `prison.world` v1 rides the `power` row; `mod/_savequit_schema.gsc`
  is byte-identical to `a47dbbf` (test `craft_world_models_keep_power_row`).
  New registry row `prison / zm_prison / zclassic / prison`
  (`mod/_savequit_registry.gsc:54`). On this branch `data` = `{craft}`; the
  afterlife lane composes `{perk, craft}`.
- [offline] `craft` worst size 58 bytes (`fmt build`, test T23); a synthetic
  late Mob save with 19 doors, 8 debris, 5 perks and that `craft` serializes
  under the 6016-byte bank; 200 doors raise the capacity error.
- [pc-bc] Stock lines the replay follows: key door open
  `P/zm_alcatraz_sq.gsc:516-531` (flag, `run_visibility_function_for_all_triggers`
  :517, `open_custom_door_master_key` thread, `unregister_unitrigger` :531);
  completion tail `P/zombies/_zm_craftables.gsc:2048-2049`; serve loop
  `equipment_buy` :2190. P/ = artifacts/map-compatibility/source/zm_prison_patch/maps/mp.
- [offline] Root cause of the WIP "suspended transaction (steps [])": a runner
  translation defect, not a mod or engine fault. `for (...) wait 0.05;` without
  braces reads as a method call after `)` and fell back to the suspending
  `__wait`. The runner now throws on an unbraced wait in a real-timer module
  (`tools/lib/gsc_offline.js`, `REAL_WAIT`); the key-door loop is braced.
- [offline] `tools/lib/craft_tests.py`: 31 tests, 36 mutants all red
  (research/evidence/craft-layer/mutants.txt). `tools/test_roundtrip` 962 OK,
  0 skip (base `a47dbbf`: 931). `tools/test_mod_builtins.py` 35 OK.
- [offline] Review t_a488d7fc closure (task t_3d8283b3): the 22 survivors of
  the reviewer's 66 mutants (trip reward flag and iteration, step 9 readback
  pieces/ledger/grant and Mob counters/key_found/key lock/machine, registry
  need_all/persistent/instances, callbacks oncrafted/onfullycrafted/
  onbuyweapon/prompt, four omissions, envelope version) plus two more guards
  (post-take check, a row expecting no callback) are all SURVIVED on d0b459d
  and KILLED after, same runner:
  research/evidence/craft-layer/review-mutants-before-after.txt.
- [offline] Build: 75 modules, 6 files, 0 warning, 0 error. Compiled
  `sq_maps.gsc` 126 311 bytes (base `a47dbbf`: 96 588). `script_budget.py`
  over 18 cases identical to the base build (worst margin 35 on `zm_moon` +
  DLC5; `zm_prison` 57): research/evidence/craft-layer/script-budget-18-cases.txt.
- [pc-bc] Deferred named omission `prison:brutus-lock:<table>` (PC §5.2):
  Brutus sets `is_locked` on the craftable table trigger
  (`P/zombies/_zm_ai_brutus.gsc:1801`); a fresh world has no lock, so only a
  capture note in the save can name it. The capture-note channel
  (`capture_notes`, `wonder_quest` flags row) is the afterlife lane's
  (`wt/t_5e60cba3:mod/_savequit_prison_afterlife.gsc`, which already emits
  `prison:brutus-lock:<vending target>`); the table lock joins it at merge
  t_d7866788. Until then a locked table restores unlocked and unnamed.

### Unverified

- `sq_maps.gsc` at 126 311 bytes loading on T6Requiem 2.3: the largest loose
  object proven on the device is 38 KB (research/release-packaging.md (part B)
  Unverified); 83 749 and 96 588 were never checked either. The check is the
  `[mods] loaded …\sq_maps.gsc` line after one launch.
- The waiter of `packasplat_crafted` (`P/zm_alcatraz_utility.gsc:168-173`)
  resuming after the current execution slice, not inside `notify`: the fixture
  models it that way (stock `craftable_place_think` relies on the same order).
- Every runtime claim of the replay (prompt, serve loop, key doors) holds on
  the extracted PC bodies; nothing ran on the aarch64 port.

## 2026-11-11 — Mob prison.world {perk, craft}: one adapter, boxes before craft (card t_06c8947f)

Decisions (elo, merge block t_d7866788): `prison.world` v1 data = exactly
`{perk, craft}` (research/prison.md §B.9.1), the afterlife lane is
the one renamed; one `plan.extension_power`, boxes then craft; one registry
row, location `"prison"` (`zm_prison.gsc:78-79`). Branch `wt/t_5e60cba3`,
merge of `wt/t_add09149` (db690dd, unmodified) then the port. Offline only.

- [offline] `mod/` holds one Mob power model: `grep -rn perk_shockbox mod/`
  is empty; `_savequit_prison_world.gsc` declares the envelope, keys
  `perk`, `craft`. A pre-port save (the afterlife lane's flat
  `prison.perk_shockbox`, any v6-v8 Mob save, a `{perk}`-only world) is
  refused before mutation as `prison: refuse:craft-save-predates-craftables`
  (tests `test_save_without_a_craft_part_refused_by_name`,
  `test_v6_v7_v8_mob_saves_decode_then_refused_without_craft`). This changes
  the afterlife lane's v6-v8 behaviour (was: resume with
  `prison:machines-unobserved`); a v8 pre-merge `{craft}` world still resumes,
  boxes named.
- [offline] Slot order executed, not commented: `test_slot_replays_boxes_before_craft`
  (last `shockbox_damage` before the first craft `take`), and a T-M failure
  stops the slot before any take. Mutants `craft_before_boxes`,
  `model_name_reverted`, `flat_perk_envelope`, `perk_not_written`: 2, 26, 25
  and 8 red; kill check 43 mutants, 0 surviving
  (research/evidence/prison-afterlife-impl/mutants.out.txt).
- [offline] Runner: the combined Mob world applies the craftables fixture
  before the afterlife one (`gsc_offline.js` makeWorld), which owns
  `n_quest_iteration_count` and `is_forever_solo_game`. Consequence: an
  undefined iteration is C10 at capture, before `craft-unobservable`; a solo
  save on a live co-op game is V1 before `craft-live-mismatch`.
- [offline] `tools/test_roundtrip` 1031 OK, 0 skip (main a47dbbf 931, afterlife
  branch before the port 993, craftables branch 962). Build 78 modules, 6
  files, 0 warning, 0 error; `sq_maps.gsc` 141 211 bytes. `script_budget.py`
  over the 18 cases identical to a main a47dbbf build (`cmp` after path
  normalisation; zm_prison 57, zm_prison + DLC5 39):
  research/evidence/prison-world-port/. Worst envelope 459 bytes; late Mob
  save 2444 bytes (bank 6016).

### Unverified

- `sq_maps.gsc` at 141 211 bytes loading on T6Requiem 2.3 (largest proven 38 KB).
- ~~The craft part's V1 cross-checks that read the perk iteration at restore
  (PC §5.1 "fuel NNNNN iff the perk part's iteration is 1; iteration >= 2
  implies plane CCCCC") are not wired: `ext_shape` still passes no iteration.
  The capture enforces both against the live iteration.~~ Wired 2026-11-25
  (offline): `_savequit_prison::plan_world` hands the perk part's iteration to
  `_savequit_prison_craft::ext_shape` through the craft hooks
  (`craft_tests.test_saved_iteration_bounds_the_fuel_and_the_plane`).

## 2026-11-14 — `startRound` gap measured, v1 keeps the late-round route (task t_c7f4c02e)

[resume.md](resume.md#part-c-the-startround-reconstruction-gap-spawn-delay-and-run-cycle) owns the measurement and the decision;
[resume.md](resume.md) §A.2 still owns when a resume injects.
Findings, from `patch_zm/_zm.gsc` (5,425 lines) re-extracted with OAT 0.34.0 and
gsc-tool 1.6.2.364:

- `startRound = N` is one decay step ahead of a walked run on
  `level.zombie_vars["zombie_spawn_delay"]` (`2·0.95^N` vs `2·0.95^(N-1)`,
  `_zm.gsc:912-925` vs `:3496-3501`): −5.0 %, −63 ms per spawn at round 10.
  Both paths hit the 0.08 clamp from round 65 on.
- `level.zombie_move_speed` is one step ahead too (`mult·N` vs `mult·(N-1)`,
  `mult` = 8 normal `:865`, 2 easy `:866`), but its only readers are
  `set_run_speed()` / `set_run_speed_easy()` (`_zm_utility.gsc:214-234`), where
  it is the **floor of a `randomintrange` roll** for walk/run/sprint. On normal
  difficulty both floors pass the sprint ceiling (70) from round 10 on, so the
  step has no effect there; it does on rounds 2..9 and on easy up to round 18.
- Health (`ai_calculate_health`, `:3566-3586`) and budget (`:2926-2948`) take
  only the round number and are identical on both paths.
- The save already carries both scalars (schema rows `spawn_speed`,
  `spawn_delay`; capture at `:3435-3436`, reapply `_savequit_restore.gsc:251-253`,
  readback `:340`), and the shipped resume assigns `level.round_number` late
  (route 2 of the report §1) rather than launching at round N. Deviation on
  these four quantities is therefore zero, up to the 0.5 ms text rounding.

Replayable offline: `tools/startround_gap.py` (+ `--check`),
`tools/lib/startround_model.py`, tests in `tools/lib/startround_tests.py`
(22, imported by `tools/test_roundtrip`).

### Unverified

- `zmDifficulty` default: the setting comes from the gametype setting table,
  no extracted script registers it, and the PC client exe is not on this host.
- `randomintrange` width (35 or 36 values): both computed; the saturation round
  is the same either way.
- Map FFs were not extracted: a map script could read or write
  `level.zombie_move_speed` or define `level.speed_change_round` (backlog item).
- Android guest: same script arithmetic, no runtime observation.

## 2026-11-14 — Voluntary end of the match: one solo path, Origins (card t_2f9ed939)

`research/input-and-quit.md` (part D) owns the evidence. The facts RECON keeps:

- **Origins ends the match on EE completion, and it is reachable in solo.**
  `maps/mp/zm_tomb_ee_main.gsc:230-247`: `sndgameovermusicoverride =
  "game_over_ee"` (`:232`), white fade (`:236-240`),
  `custom_intermission = ::player_intermission_ee` (`:243`), world clientfield
  `ee_ending = 1` (`:244`, registered at `:29`), `notify( "end_game" )` (`:246`).
  No player-count gate on the path; the framework fires it through
  `_zm_sidequests.gsc:882-883` once all eight declared stages complete
  (`zm_tomb_ee_main_step_8.gsc:66`). `player_intermission_ee` (`:300`) notifies
  `_zombie_game_over` (`:307`).
- **Mob of the Dead's ending is co-op only.** `zm_prison_sq_final.gsc:386`
  (`if ( players.size < 2 ) continue;`) refuses the final flight in solo;
  `:267`/`:283-287` force the afterlife flight trigger off with one player;
  `final_flight_activated` is set at `:442`, `stage_final()` is called only from
  `final_flight_player_thread` (`:505`), and the ending ends at `:672`
  `notify( "end_game" )` after `create_ending_message` (`:620`/`:638`).
  The mod guard `refuse:prison-final-flight` is therefore unreachable in solo v1.
- TranZit (`zm_transit_sq.gsc:934`), Die Rise (`zm_highrise_sq.gsc:714`),
  Buried (`zm_buried_sq.gsc:378-396`: achievement notify, completion flags,
  rewards) and Nuketown (no `end_game` producer in the zone) have no end path.
- No script change is needed: `level.host_ended_game` stays the only voluntary
  marker, so both endings destroy the save through `final_death()`, which is
  `docs/SPEC-v1.md` §3.3.
- Extraction note: the map entry/quest scripts exist only in the map
  `*_patch.ff` zones; `_zm.gsc`, `_zm_gametype.gsc` and `_zm_sidequests.gsc` are
  byte-identical between `patch_zm.ff` and `zm_transit_dr_patch.ff`.

### Unverified

- No in-game run: the Origins `end_game`, the removed save on disk, and solo
  reachability of the EE in this build are script-level conclusions.
- `missionfailed()` (pause menu "Restart Level",
  `_zm_gametype.gsc:1646-1652`) is an engine builtin with no GSC body; whether
  it notifies `end_game` is unknown, so the save may survive a menu restart.
- The Android port and modded maps were not probed.

## Origins world v2: records, chamber, discs, Panzer cadence (2026-11-16, t_c850ac89 / t_2007d793)

Code: `mod/_savequit_tomb.gsc` (capture, refusals), `_savequit_tomb_format.gsc`
(`tomb.world` v2, the one declaration), `_savequit_tomb_world.gsc` (replay,
fused into `sq_maps`). Design: [tomb.md](tomb.md) §B.4, §B.7,
§B.11, §B.12. O/ = `artifacts/map-compatibility/source/zm_tomb_patch/maps/mp/`
(PC x86 decompiled stock; the same scripts ship in the device FF, see the
craftables section above). Facts read in O/:

- The chamber door position and the four stargates are script **structs**
  (`getstruct("chamber_entrance_position")` `main_quest:333`,
  `getstructarray("stargate_gramophone_pos")` `:189`); only the door
  (`chamber_entrance`, `:191`) and the crypt discs are entities. The WIP read
  both structs with `getent`/`getentarray`, which would have made every Origins
  resume refuse `tomb-replay-world-not-fresh` on a device; fixed, and pinned by
  `TombDefectTests.test_chamber_structs_are_read_as_structs`.
- The door unitrigger stub lives on the position struct (`trig_position.trigger`,
  `:343`) and exists only after the player record pickup notify (`:338-343`);
  it is cleared when the gramophone is taken back from the door (`:392-404`).
  The thread listens only once `has_vinyl` is set by the master record
  (`:227-233`, polled `:345-346`), and not during its 6 s + 10 s sequence
  (`:371-383`): a `trigger` notify sent then is lost.
- The player record clientfield drops to 0 while the gramophone stands on the
  door or a portal (`:285`, `:364`) although the piece stays taken, so the
  payload's bit 0 is "gramophone left the world", not the clientfield.
- `player_take_piece` (OZ/_zm_craftables.gsc) sets the clientfield of a shared
  piece, notifies `pickup`, then marks `piecespawn.in_shared_inventory`; the
  level notify `gramophone_<piece>_picked_up` and `quest_state<n> = 1` for an
  element record come from `watch_part_pickup` (`zm_tomb_craftables.gsc:295-298`
  and its body). A gem pickup writes `quest_state<n> = 2` (`:319-322`).
- The crypt randomizer runs on `chamber_entrance_opened` (`quest_crypt:45-46`),
  sets `disc.position` then turns each disc under `disc_rotation_active`
  (`:222-233`, `:284-298`); a disc turn costs ~1 s (`:206-216`).
- `level._cur_stage_name` is `step_0` from `sidequest_logic` and the planted
  staff count `level.n_ee_robot_staffs_planted` (O/zm_tomb_ee_main.gsc:70-81,
  `zm_tomb_ee_main_step_2.gsc:141`).
- All six records re-roll their spawn struct at load
  (`zm_tomb_craftables.gsc:17-35`).

Format (measured offline with the real builder, `json::encode` length): a v2
payload with pristine staffs is 223-225 B whatever the generators; the largest
world payload (six generators, lost, six records, portal 4, chamber, discs,
five-digit cadence) is 233 B (`tomb_tests.MEASURED`). The parser refuses the
chamber combinations no stock thread can reach (`g_consistent`). v1 saves
still parse as pristine defaults.

Offline harness: `tools/lib/gsc_offline.js` failed to load since the WIP
(`SyntaxError` in the translated `tomb_format`). Cause: the tokenizer reads
`]]` as one token and the translator mapped every `]]` to `)` (closing a
`[[ptr]]`), so `e[values[0]][2]` became `e[values[0)[2]`. The translator now
tracks bracket openers and only turns the `]]` that closes a `[[` into `)`;
the dynamic-call receiver regex is anchored on a token start so
`return [[f]]()` cannot read `eturn` as a receiver. Results on this branch:
`tools/test_roundtrip` 1056 tests OK (27 skipped: extracted stock oracle trees
absent from this worktree's `artifacts/`), `tomb_tests` + `tomb_probe_tests`
91 OK, `build_mod.sh --compile-gsc` 80 modules, 0 warning, 0 error,
`sq_maps.gsc` 171 227 bytes.

### Unverified

- Every chamber replay step on a device (PC or T6Requiem): stub `trigger`
  notifies reaching the door/portal threads, the door pickup after the 16 s
  sequence, the disc randomizer timing (fixture: 0.3 s; stock: ~1 s per disc),
  `player_take_piece` called outside its pickup trigger.
- That portal stubs are found in `level._unitriggers.dynamic_stubs` by origin
  (design §4 step 3; not re-read in `_zm_unitrigger.gsc` here).
- That the device `getentarray("crypt_puzzle_disc", "script_noteworthy")`
  returns exactly four discs in a stable order.
- `player.teleporting` as the engine signal of a player inside a teleport.
- `sq_maps.gsc` at 171 227 bytes loading on T6Requiem (largest proven 38 KB).

## 2026-11-16 — Seamless install: `setdvar` cannot declare, one `exec` can (card t_b860fa01)

Guest 2.3 (`t6zm_guest.elf` `ea0004e4…`, from the public `T6Requiem.apk`
v2.3.0-beta, sha256 `a434d2f6…`). Full matrix: [release-packaging.md](release-packaging.md#part-a-seamless-install-drop-in-only-no-python-no-config-edit);
bodies: `evidence/install-seamless/guest23-exec-path.asm`.

- **PROVED (static): `setdvar` on an unknown name never archives it.**
  `GScr_SetDvar 0x79dc98` registers it with `_Dvar_RegisterString(…, 0x4000, …)`
  (`0x79decc`) and ORs `0x400` (`0x79df10`); flag 1 is never set. Matches the
  2026-10-29 `t6sq_ghost` run. A mod cannot declare its own save keys this way.
- **PROVED (static): the port execs no user-providable cfg at boot.** Entry
  `nx_guest_start` → `CL_Main` → `CL_ComInit_ExecStartupConfigs 0x100b204`:
  `default_mp.cfg`, controls, `binds bindings_zm.bdg`, `config_zm.cfg`; later
  `default_zm_gamesettings.cfg`. All but `config_zm.cfg` are rawfiles of
  `code_pre_gfx_zm.ff`, and `Cmd_Exec_f 0x655548` serves the fastfile before
  the disk. No `autoexec.cfg` string in the guest.
- **PROVED (static): a loose `players/<name>.cfg` is reachable by `exec`.**
  `Cmd_ExecFromDisk 0x655900` → `FS_ReadFile`; `FS_Startup` adds `players`
  (`0x8e5ff4`). `cmdexec` → `Cbuf_AddText` (`0x910ac8`). Retained route R3:
  drop-in file `players/t6sq_declare.cfg` + one `cmdexec("exec t6sq_declare")`.
- **Not run on a device.** Probe ready: `tools/probe/install-seamless/`.
- PC is not zero-config today either: `sq_ready` gates both targets
  (`mod/_savequit_integration.gsc:130-136`).
