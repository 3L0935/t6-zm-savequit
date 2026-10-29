# RECON — T6 Zombies Save & Quit

Verified on 2026-10-29. Every line below was produced by a command run on this
host unless marked **Hypothesis**. Update this file, do not fork it.

## 1. Targets

### 1.1 PC — Plutonium T6 (primary target)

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

### 1.2 Android — T6Requiem 2.1.0-beta (secondary target)

APK `T6Requiem-2.1.0-beta.apk`, 34 901 125 B, sha256
`5f49507caf46e6f3e00c5cc03a62c5768cb0d2d33bb692e367e219ccb6e2f628`.
Extracted to `/tmp/opencode/t6/apk` (disposable).

Observed contents:

- `assets/guest/t6zm_guest.elf` — 32 187 732 B, **aarch64 ELF, NOT stripped,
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

Exact local evidence, inspected 2026-10-29:

| Workshop item | Installed title | `zm_mod.ff` mtime | SHA-256 |
|---|---|---|---|
| `2942053577` | UEM Public v1.3.4 Build-001 | `2026-10-09 22:36:17 +0200` | `d1857aee6dbd16ae141c7de92f931a18bd490a46e7f4e95a3e146590489e639c` |
| `3667377161` | Reforged Public 0.0.6-001 | `2026-10-09 22:24:58 +0200` | `93737870d052b67e3265e6453e5e01612efba098318919731960af79c8ac4b50` |
| `3694474709` | Reforged Beta-0.0.6-001 | `2026-10-09 22:24:56 +0200` | `7360287d0707fe9e99e62ba793cf7a46f27b789650514ccba24acb8729a7f030` |

The installed `workshop.json` for Beta `3694474709` explicitly advertises
match Save & Quit; UEM's inspected public text advertises cloud persistence of
player progression. Neither package provides a source-level persistence
primitive, file path, or Save & Quit field schema. See `research/bo3-savequit.md`
for URLs and the experiments required to prove those implementation details.

### 2.6 BO3 Reforged Beta: reported save error

The [Beta Workshop comments](https://steamcommunity.com/sharedfiles/filedetails/?id=3694474709), accessed 2026-10-29, contain Glassy's 23 August 2026 report that Save & Quit failed with “file unfound”; Sphynx's 24 August reply acknowledges issues after changes, without identifying a file or cause. This is a user report, not a reproduced engine finding. The controlled reproduction protocol and confidence assessment are in `research/bo3-savequit.md`, section 6.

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
- `zone/all/*.ff` are the fastfiles; script sources are compiled into them. Any
  GSC mod replaces them via a `mod.ff` + `mod.iwd` pair (see
  `mods/mod_to_launch_mp_maps_in_zombies` as the working template).
