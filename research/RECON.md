# RECON — T6 Zombies Save & Quit

Verified on 2026-10-29. Every line below was produced by a command run on this
host unless marked **Hypothesis**. Update this file, do not fork it.

## 1. Targets

### 1.1 PC — Plutonium T6 (comparison target)

| Item | Path | Notes |
|---|---|---|
| Game data | `/home/elo/SSD2TB/Games/pluto_t6_full_game` | 23 GB. `zone/all/*.ff` + `*.ipak`, `zone/english/`, `sound/`, `video/`, `binkw32.dll`. **No exe.** |
| Client exe | `/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe` | 13 090 072 B, PE32 i386 (GUI), 9 sections, **stripped**. sha256 `2aff340f22f0c68bf46511c7bbc6167e4bb84524817f54cae08e8f60e6f9afc3` |
| Wine prefix | `/home/elo/HDD/jeux/Plutonium` | `config.json` → `"t6Path": "X:\\SSD2TB\\Games\\pluto_t6_full_game"`, `"lastGame":"t6zm"` |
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
Extracted to `/tmp/opencode/t6/apk` (disposable).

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

No `G_SaveMainState`, no `G_SaveLevelState`, no `G_SaveEntity`, no writer for
the savegame header. Only readers/helpers survive. Same strings exist in the PC
`t6zm.exe` (`GAME_ERR_SAVEGAME_BAD`, `G_PreLoadGame: savegame has wrong
checksum…`, `sv_lastSaveGame`) — i.e. the zombies build of T6 ships the **SP
savegame reader**, not the writer.

**Consequence:** we cannot just call an engine "save the game" entry point in
zombies. The state has to be captured at the script level (GSC) and, if engine
help is needed for serialization, that becomes a native patch (mobile ELF is
patchable and symbolized; PC exe is stripped but hookable).

### 2.3 GSC surface

245 `Scr_*` symbols in the guest ELF. String `fopen` is present; no
`SaveAndQuit` / `saveandquit` token exists anywhere in either binary.

Known T6 GSC reality to re-verify (currently **Unverified** for this build):
which file IO builtins are registered (`FileWrite`, `FS_*`), what Plutonium
adds on top of stock T6, and whether `OpenFileWrite`-class functions are exposed
to `zm` scripts.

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

and the script layer has `Scr_ReadFile(int, char*)` at `0x004da3b8`.
So: **read is script-reachable, open/close are script builtins, and the write
primitive exists in the engine but has no obvious script wrapper yet.** That is
exactly the gap `owl` has to close (find the handler registered for `openfile`,
and whether any builtin calls `FS_WriteFile`).

Bonus finding: the guest ELF contains Plutonium-injected symbols
(`Scr_CustomScripts_Load_NotRetail`, `CustomScripts_LoadClient_NotRetail`,
`PlutoGetFunction_NotRetail`, `PlutoSayNotify_NotRetail`,
`Detour_Enter_NotRetail`, `PlutoGetMethod_NotRetail`). The mobile build therefore
carries Plutonium's script extensions, including runtime custom-script loading.

## 2.5 The BO3 reference is on this machine (compiled only)

Steam Workshop content for BO3 (app `311210`) is installed at
`/home/elo/SSD2TB/SteamLibrary/steamapps/workshop/content/311210/`:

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

## 2.7 The mobile DLC5 package (user-supplied, `/home/elo/Downloads/Requiem_DLC5`)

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

Second gap: our extraction covered `common_zm.ff` and `patch_zm.ff`, which give
the *core* scripts (`_zm.gsc`, `_zm_hackables_doors.gsc`, `_zm_buildables.gsc`,
`_zm_magicbox.gsc`…), but **not the per-map scripts**. Those live in the map
fastfiles (`zm_<map>.ff` under `zone/all/`), which have not been extracted yet.
So the stock-map conventions are an open question with a known, cheap experiment:
extract a stock map fastfile and read its scripts.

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

## 6. PC Zombies GSC extraction and round-driver source

Verified extraction, hashes, public-dump comparison, symbol/file offsets and
reproduction commands are in [gsc-sources.md](gsc-sources.md).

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

[resume-sequence.md](resume-sequence.md) records the supplied `patch_zm/_zm.gsc`
source and disassembly identities, function/line references and code-position
labels. `init_player_levelvars`, not `init_levelvars`, waits at line 933;
line 1130 initializes the gate, whereas lines 349/513 set it on alternative
startup paths. The synchronous initial-wait callback precedes the round loop
(3400–3401); `start_of_round` follows threaded spawner launch (3459–3460).
Direct `startRound=10` reconstructs health/budget but differs from progression
from 1 in spawn-delay reduction count and transition speed scalar
(835–925 versus 3496–3508). Restore actual saved scalars for that contract.
Mod loader ordering, concrete settings setter and Android parity remain
unverified; the report lists the next three experiments. No runtime test ran.

## Android loader, printing and persistence audit

Android is the project acceptance target (user direction, 2026-10-29).
See [android-port.md](android-port.md) for artifact SHA-256 identities, exact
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
  `gsc-sources.md` was not found in the main checkout or any of the seven
  registered worktrees during this check. A targeted `find` for
  `source/patch_zm/maps/mp/zombies/_zm.gsc` and the verified manifest returned
  no paths; a search for `_zm.gsc` under `/tmp/opencode/t6` also returned none.
  The recorded hashes remain provenance, not a claim of current availability.
- PC candidate for further runtime analysis:
  `/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/bin/plutonium-bootstrapper-win32.exe`,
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
experiments: [frontend-menu.md](frontend-menu.md).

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
