# T6Requiem Beta 2.3 loader: uncompiled scripts, `images/`, LUI menus, stability

Owner: card `t_4a3775fa` (researcher). Builds on the factual string inventory of
card `t_6e9ce4f1`, `research/t6requiem-2.3-apk-inventory.md` (branch
`wt/t_6e9ce4f1`), which this file cites and does not repeat.

Scope: what the two features announced for Beta 2.3 (uncompiled scripts,
texture mods in `images/`) mean for the Save & Quit mod, plus the LUI menu and
stability questions. No mod code was changed, nothing was deployed, nothing was
written to the phone (only `adb shell ls/dumpsys/head` and `adb pull`).

## TL;DR

| Question | Answer | Confidence |
|---|---|---|
| Uncompiled scripts | Any loose `.gsc`/`.csc` found by the custom-script loader, and any non-compiled ScriptParseTree inside a loaded FF, is compiled on the device by gsc-tool **1.6.2** (commit `6dc1aa37`, the same release as our PC toolchain), `t6 pc` bytecode. Source and compiled files can be mixed file by file. | Static + runtime |
| `images/` textures | Replaces the pixels of images that **already exist** in a loaded zone (`.iwi` v27). It creates new materials only for names starting with `menu_` or `loadscreen_`. It **cannot** create `specialty_*_zombies`, so it cannot repair perk icons on converted maps. | Static |
| Real menu | Yes, technically: loose **source** Lua in the mod folder or `raw\` overrides any LUI module, and the GSC↔LUI channels (`luinotifyevent`, `Engine.SendMenuResponse`) are implemented. Already used at runtime on this phone by the DLC5 mod (main lobby + scoreboard). | Static + third-party runtime |
| Stability | Compiled route unchanged (our v7 build ran on 2.3). New hard fact: **64 custom scripts max per VM**. Our 61 files already push the DLC5 mod over the cap: 15 DLC5 scripts were dropped in a 2.3 run on this phone. | Static + runtime |

## 0. Method, targets and evidence paths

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
`/home/elo/.hermes/evidence/t6requiem-2.3-loader/`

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
`/home/elo/.hermes/evidence/t6-savequit-2026-11-10/t6requiem_log.txt` (also 2.3).

Device state re-checked at the start of the run: `versionName=Beta 2.3`,
`versionCode=27`, `lastUpdateTime=2026-11-10 12:03:07`; game root
`/sdcard/Emu/pluto_t6_full_game` has `images/` (21 files), `scripts/zm/` (70
entries), `script_cache/t6gsc/` (12 files), no `raw/`; `mods/` holds `DLC5`,
`probe-android`, `zm_ccube_u_waw`. In engine paths the game root is `C:\t6zm`
(log lines `loaded C:\t6zm\scripts\zm\...`).

## 1. Uncompiled scripts

### 1.1 Where custom scripts are found, and in which order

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

### 1.2 Who compiles, and what is refused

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

### 1.3 Uncompiled scripts inside FF zones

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

### 1.4 Loose replacement of stock scripts (not only `scripts/`)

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

### 1.5 Mixing source and compiled

Possible, per file: the source/compiled decision is made per file in
`scrcustom_scanDir` (§1.2) and per tree in `CScript_OnTreeLoaded` (§1.3). Not
possible for the same canonical name in two forms: the first root wins (§1.1).
Linking is per file: a script whose import does not resolve is dropped alone
(`%s %s: NOT loaded: %s`, `0x1216c38`, `0x90f6a0`) and the others still load.

### 1.6 What it changes for us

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

## 2. Textures via `images/`

### 2.1 Three separate mechanisms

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

### 2.2 Does it cover the perk HUD materials?

**No.** The HUD asks for materials named `specialty_*_zombies` (registered by
`ui_mp/t6/zombie/hudperkszombie.lua`, see `perk-hud-materials.md` on branch
`wt/t_3f15c488`). Mechanism C rejects them at the prefix test (`0x1035778`–
`0x103579c` → return null at `0x1035804`). Mechanisms A and B only repaint an
existing `GfxImage`; on a map whose zones carry no `specialty_*` image/material
there is nothing to repaint. A loose `images/specialty_quickrevive_zombies.iwi`
therefore cannot make the icon appear on a converted map. It could only change
the look of the icon on a map that already ships it.

### 2.3 A caveat about the "missing material" log lines

In **both** 2.3 logs, every `Error: Could not load material "specialty_..."`
line is printed **before the map's zones are even queued**:

| Log | last `specialty_quickrevive_zombies` error | map zone queued |
|---|---|---|
| cheese (`zm_ccube_u_waw`) | 28.305 s (line 3459) | 30.030 s `Adding fastfile 'zm_ccube_u_waw'` (line 3681) |
| DLC5 on **stock** `zm_transit` | 33.867 s (line 3641) | 35.544 s `Adding fastfile 'zm_transit'` (line 3873) |

The same errors appear on stock TranZit, whose zone is known to contain those
materials (`perk-hud-materials.md` §3). These lines are frontend/lobby
registrations and **do not prove** that the converted map lacks the materials.
The in-game missing icon on the cheese map is real (user observation), but its
cause is still unproven by logs. This weakens the "PROVED: not in the converted
map bundle" claim of `perk-hud-materials.md` §3 (flagged to that card).

## 3. A real menu (LUI)

### 3.1 Lua module resolution order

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

### 3.2 Modules the port patches (do not override these)

From the table at `0x18c4548` (`lua-patch-table.txt`): `ui/t6/options.lua`,
`ui_mp/t6/mainmenu.lua`, `ui/t6/menus/serverbrowserpopup.lua`,
`ui/t6/menus/privatelocalgamelobby.lua`, `ui_mp/t6/zombie/basezombie.lua`,
`ui_mp/t6/zombie/gameglobezombie.lua`, `ui_mp/t6/zombie/selectstartloczombie.lua`,
`ui_mp/t6/hud/loading.lua`, `ui_mp/t6/hud/scorebottomleft.lua`,
`ui_mp/t6/menus/caccamomenu.lua`, `ui/t6/menus/systeminfomenu.lua`,
`ui/t6/unboundmods.lua`, `ui/t6/modernmenu.lua`, `ui/t6/mods.lua`,
`ui/t6/t6rsystemlink.lua`. A mod file with one of these names disables the
port's patch for that module (order of §3.1).

### 3.3 Runtime proof that loose source LUI works on 2.3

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

### 3.4 GSC ↔ LUI channels present in 2.3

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

### 3.5 Verdict

A real LUI panel is **feasible on Android 2.3**: ship a source Lua file in
`<root>/raw/` (works with or without a map mod, since `raw\` is the fallback of
step 1), wrap an unpatched stock module with its `...OG` original, listen to a
`luinotifyevent` from our GSC, answer through `Engine.SendMenuResponse` against
a menu name precached by GSC. Nothing of this has been run with our code yet.
Costs and risks are in §5.

## 4. Stability

### 4.1 Safer than before (or unchanged)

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

### 4.2 More fragile, measured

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

## 5. Opportunities for the mod, ranked

| # | Opportunity | Gain | Cost | Risk | Verdict |
|---|---|---|---|---|---|
| 1 | **Free the 64-script cap**: keep 1–2 autoexec entry files in `scripts/zm/`, move the ~54 helpers to a non-scanned subfolder (e.g. `raw/scripts/zm/sq/`) reached by `#include`; move map-specific probes to `scripts/zm/<map>/`; drop probe files (`zzz_sq_*`) from release deploys | High: coexistence with DLC5 and other mods; ends the "breaks DLC5" regression | Medium: include paths, build, deploy, installer | Medium: include resolution from a subfolder is inferred from §1.4, not yet run; PC Plutonium layout parity unproven | **Do first** (experiment 2) |
| 2 | **Perk icons on converted maps via `images/`** | — | — | — | **Not possible** (§2.2). Only possible fixes: ship real `image`+`material` assets in the map's zones (converter side), or a LUI fallback (row 4) |
| 3 | **Uncompiled scripts** | Low: edit on phone without a PC build; same gsc-tool 1.6.2 | Low | Low on Android; PC parity unknown | **Usable, not needed**. Keep compiled files for releases; source only for device-side debugging |
| 4 | **LUI perk-icon fallback** in an override of `ui_mp/t6/zombie/hudperkszombie.lua` (not port-patched) wrapping `...OG`, drawing a label/colored tile when the map lacks the icon | Medium: readable perk HUD on every converted map | Medium | Medium: crash risk (§3.3), detection of "material missing" in Lua unproven, PC parity unknown | After experiment 1 confirms stock maps draw icons |
| 5 | **Real LUI Save & Quit panel** (in-game), GSC drives it via `luinotifyevent`, answers via `Engine.SendMenuResponse` | High UX: real focus/input, no dvar+text hacks | High | High: two-way channel untested with our code, precachemenu requirement, port patch collisions, crash risk | **Feasible**, gate on experiment 3 |
| 6 | Frontend "Continue saved game" entry in a LUI menu | Medium | High | High: the main menu is port-patched (§3.2); overriding it drops the port's patch; DLC5 already overrides `ui/t6/mainlobby.lua` and its mod file shadows a `raw\` copy | Defer |
| 7 | `menu_*` materials built from mod images (mechanism C) for our own panel art | Low | Medium | Needs an active map mod with frontend tables; images must sit in that map's mod folder | Not worth it |

## 6. Next three experiments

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

## Unverified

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
