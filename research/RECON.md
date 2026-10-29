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

## 5. Round lifecycle findings

Detailed evidence is in `research/engine-notes.md`.

- Android guest ELF: `GScr_SetRoundsPlayed()` is at `0x0079dd60` (size `0x30`).
  It reads one script integer and stores it at native `level + 0x2f90`; it does
  not call a spawner or emit a script notification. It is not a round-forcing
  primitive.
- PC parity is confirmed only at builtin-name level: `setroundsplayed` is at PE
  file offset `0x007e85c4`. The stripped PC handler address remains unverified.
- Existing Plutonium logs prove execution of a GSC
  `level.initial_round_wait_func` gate before round 1 is released on the tested
  Moon usermap build. They do not yet prove the complete stock-T6 ordering of
  last-zombie death, `end_of_round`, counter increment, inter-round wait, and
  next spawn.
- Therefore the exact stock-map save boundary and arbitrary round-N resume path
  remain **Unverified** pending fastfile decompilation or the bounded runtime
  experiments listed in `research/engine-notes.md`.
