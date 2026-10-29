# T6 Saved Games frontend feasibility

2026-10-29. Static investigation plus offline tool probes. No game launch,
phone interaction, profile write or installation change. PC means the x86
Plutonium executable/data; Android means the AArch64 recompiled guest, not
that PC executable. Product requirements: `docs/SPEC-v1.md`, sections 2, 3, 5.

## Verdict and single recommendation

**Use the existing Lua LUI frontend with `CoD.ListBox`, delivered as mod data.**
This is feasible with integration work and a mandatory Android runtime probe.
It is the only recommended path. No complete Saved Games flow is proven on
both platforms yet. In particular, reading the persistent save index before
hosting is still an unresolved dependency. A successful widget does not prove
persistence or launching/restoring arbitrary custom maps.

| Path | Verdict | Work / limitation |
|---|---|---|
| New compiled `.menu` through installed OAT 0.34.0 | Blocked with this tool version | T6 menu loaders are disabled; two local probes fail. Implement the T6 menu converter/loader or independently validate another compiler before pursuing it. |
| Existing-menu GSC `openmenu` / response | Feasible in a hosted player context, PC script and Android native evidence | Player/server transport exists; this does not establish a frontend GSC execution context. |
| Frontend entirely in GSC hudelems | Blocked as a demonstrated frontend solution | No frontend VM/player/input bridge established. Would require proving those first, then building list, focus, scrolling and styling. Not a substitute for the required pre-map UI. |
| Lua LUI frontend | Feasible with work | Existing PC mod source uses native list/style/events; Android has explicit mod-Lua read/load code. Must establish package precedence, frontend index access, controller behavior and launch handoff in game. |

## Evidence identities and boundaries

- Android guest: `/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf`, SHA-256
  `6addeabea61ded13dc3b33a82197f287d29288e0a39549886530a50876925c71`.
  Addresses below are ELF virtual addresses. `nm -S -C` and LLVM objdump
  supplied symbols and instruction bodies.
- PC executable identity: `research/RECON.md` section 1.1. No new PC handler
  address was established. Do not transfer Android addresses to PC.
- PC game data root: `/home/elo/SSD2TB/Games/pluto_t6_full_game`.
  `zone/all/patch_zm.ff` SHA-256
  `f5a27345a61de5fabd735f45f05b127e95ad9a488619bd7fbc96ac14c5ab4d47`.
  `zone/all/ui_zm.ff` SHA-256
  `74c273336b22e1df9f23159b32bff3ea835e5939418326570c63ef9d3c47b8fc`.
- PC witness archive below Plutonium `storage/t6`:
  `mods/mod_to_launch_mp_maps_in_zombies/mod.iwd`, SHA-256
  `42f30e49ee1be42116b08a46f1cf7f4265afe0d580195f1808d12a0411303bf8`.
  Its presence/source is evidence, not a new observed launch.
- OAT Linker executable: `$HOME/.local/share/t6-savequit/tools/oat/Linker`,
  version 0.34.0, SHA-256
  `0e46f052ceb819e24656b45fcb3754c7c9a7ecd74de1e6095c8c67bb45a00896`.
  Release source tag resolves to `28b14ea0ee41844cfad9875176f9dc693db045cf`.
- Local untracked scratch/evidence is under ignored `build/frontend/`.
  Game Lua bytecode, archive members and native disassembly stay there.
  No extracted/decompiled game source is redistributed in this report.

REA GNU objdump could not disassemble this ELF32/AArch64 combination
(`UNKNOWN`, exit 1; Evidence
`ev_246534c376fc0e3f8eac30ee3039912f29b84097ca0fe9a01a91e05c6041f068`).
The usable disassemblies were produced with installed `llvm-objdump -d
--demangle --start-address=... --stop-address=...`; this is an explicitly
recorded provider limitation, not evidence that the functions are empty.

## 1. Can a mod deliver a new .menu?

The engine has menu assets: OAT successfully inventories `menu, main`,
`menu, main_text`, `menu, live_flyout`, and others in PC `ui_zm.ff`.
That is distinct from having a source-to-asset compiler.

The exact pinned OAT source explains the failure:

- `src/ObjLoading/Game/T6/ObjLoaderT6.cpp:411-412` comments out
  `AssetLoaderMenuList` and `AssetLoaderMenu` registration.
- Its default creators and `GlobalAssetPoolsLoader` registration at
  lines 302-303 and 354-355 do not compile a new textual menu. Reusing an
  already loaded asset does not create the new Saved Games menu.
- `src/ObjWriting/Game/T6/ObjWriterT6.cpp:61-62` also disables menu dumpers.
- `docs/SupportedAssetTypes.md`, T6 table, marks MenuList dumping/loading
  unsupported. Generic `--menu-permissive` CLI help is not T6 support.

Primary source, pinned to the tested release:
<https://github.com/Laupetin/OpenAssetTools/blob/28b14ea0ee41844cfad9875176f9dc693db045cf/src/ObjLoading/Game/T6/ObjLoaderT6.cpp>.

Reproduction, entirely outside the game installation:

```sh
mkdir -p build/frontend/probe/zone_source
mkdir -p build/frontend/probe/zone_raw/menu_probe/ui
cat > build/frontend/probe/zone_raw/menu_probe/ui/savequit_probe.menu <<'EOF'
{ menuDef { name "savequit_probe" rect 0 0 640 480 visible 1 fullscreen 1 } }
EOF
cat > build/frontend/probe/zone_source/menu_probe.zone <<'EOF'
>game,T6
>name,menu_probe
menu,ui/savequit_probe.menu
EOF
$HOME/.local/share/t6-savequit/tools/oat/Linker --no-color \
  --base-folder build/frontend/probe \
  --output-folder build/frontend/probe/out menu_probe
```

Observed: `ERROR: Missing asset "ui/savequit_probe.menu" of type "menu"`,
`Failed with 0 warnings, 1 errors`. Replacing `menu,` by `menulist,` gives
that same missing-asset error for type `menulist`. Logs:
`build/frontend/menu-probe.log`, `menulist-probe.log`.
No working command for a new T6 `.menu` was found. No alternative compiler
was validated. This blocks this installed compilation path, not all possible
T6 modding tools or raw-menu runtime loaders.

### Successful alternative packaging probe

A project-owned text Lua rawfile *does* compile and round-trip through OAT:

```sh
mkdir -p build/frontend/probe/zone_raw/menu_probe/ui_mp/t6/menus
cat > build/frontend/probe/zone_raw/menu_probe/ui_mp/t6/menus/savequit_probe.lua <<'EOF'
return { marker = "savequit_frontend_probe" }
EOF
cat > build/frontend/probe/zone_source/menu_probe.zone <<'EOF'
>game,T6
>name,menu_probe
rawfile,ui_mp/t6/menus/savequit_probe.lua
EOF
$HOME/.local/share/t6-savequit/tools/oat/Linker --no-color \
  --base-folder build/frontend/probe \
  --output-folder build/frontend/probe/out menu_probe
$HOME/.local/share/t6-savequit/tools/oat/Unlinker --no-color --list \
  build/frontend/probe/out/menu_probe.ff
```

Both commands exited 0. Linker reported zero warnings/errors; Unlinker listed
`rawfile, ui_mp/t6/menus/savequit_probe.lua`. FF SHA-256:
`84c538c61228a79cd2033ba8e67b04e839be4951a7c13e0fc2045e7671f1c45f`.
Extraction with Unlinker `--include-assets rawfile --output-folder
build/frontend/probe/extracted` and `cmp` against the input Lua also exited 0.
This is a packaging witness, not an auto-executing frontend or Android test.
The existing production build script emits only its marker rawfile, so it
would need an explicit Lua-asset build change to use this FF route.

## 2. Open menu and receive a selection

Android instruction evidence:

| Handler | Address | Observed body |
|---|---:|---|
| `PlayerCmd_OpenMenu(scr_entref_t)` | `0x874b80` | Checks entity/client, gets argument 0 via `Scr_GetConstString` at `0x874ca0`, resolves `GScr_GetScriptMenuIndex` at `0x874cf0`, sends server commands at `0x874d2c` and `0x874d88`. Returns success/failure. |
| `PlayerCmd_OpenMenuNoMouse(scr_entref_t)` | `0x874de8` | Symbol identified; body not traced in this task. |
| `Cmd_MenuResponse_f(gentity_t*)` | `0xa1f818` | Parses command arguments, validates an integer against engine state at `0xa1f978-0xa1f99c`, adds two script strings at `0xa1fc14` and `0xa1fc24`, invokes an entity script thread with two arguments at `0xa1fc58`. |
| `LUI_CoD_LuaCall_SendMenuResponse` | `0x1091cd4` | Real non-weak symbol, distinct from its `_trap` at `0x10841bc`; body not traced here. |

Thus opening a named script menu and carrying two response arguments into
server script has a concrete implementation. It depends on an entity and
server context. PC data independently establishes the script side: extract `script` assets
from `patch_zm.ff`, then decompile `maps/mp/gametypes_zm/_menus.gsc` with
`gsc-tool -m decomp -g t6 -s pc`. Its `onplayerconnect` starts
`onmenuresponse` per connecting player (lines 51-57); `onmenuresponse`
waits for `"menuresponse", menu, response` at line 66, and lines 78/89
call `self openmenu(...)`. `init` precaches menu names at lines 28-44.
Raw script SHA-256:
`ee8d8a2574dcb476b1aac0d22da85291a05d22a8f448ce6af7c3c34f9c75ed4a`;
local decompilation SHA-256:
`5e53d9466007851e9822989da1f89f630b4b8dad087681366c21f8476b4afd6c`.
Local paths are `build/frontend/patch-scripts/maps/mp/gametypes_zm/_menus.gsc`
and `build/frontend/decompiled/t6/_menus.gsc`. This proves the PC event
contract; the downstream Android script callback still needs verification.
These handlers do not show that server GSC runs in the pre-host frontend.

LUI has a separate, direct choice mechanism: witness
`ui_mp/t6/menus/quicklaunch.lua:522-524` registers `listbox_focus_changed`
and `click`, reads `listBox:getFocussedIndex()`, then dispatches a selection.
Lines 915-923 wrap `LUI.createMenu.MainLobby`; lines 900-912 extend
`CoD.MainLobby.PopulateButtons`. This is the relevant frontend model.
The witness main file requires `T6.Menus.QuickLaunch` at line 34.

## 3. Reusable list widget and Android loading route

**A stock list exists.** PC `patch_zm.ff` inventories rawfiles
`ui/t6/listbox.lua` and `ui/t6/listboxbutton.lua`. Extraction:

```sh
$HOME/.local/share/t6-savequit/tools/oat/Unlinker --no-color \
  --include-assets rawfile --output-folder build/frontend/patch-raw \
  /home/elo/SSD2TB/Games/pluto_t6_full_game/zone/all/patch_zm.ff
```

`listbox.lua` is Lua bytecode, SHA-256
`e1f0aaf0db026880be2ceec7d818f709c9a0049c2cc924ca3bc4a4e19e602615`.
Byte offsets from `strings -t x`: `AddScrollBar` at `0x425`,
`SetTotalItems` at `0x46e`, `GetFocussedIndex` at `0x494`,
`listbox_focus_changed` at `0x1a9f`. These identify the asset's surface;
strings alone do not validate controller execution.

The installed mod provides readable usage: `quicklaunch.lua:513-529`
constructs `CoD.ListBox.new`, sets a fixed visible row count, attaches a
scrollbar when entries exceed rows, calls `setTotalItems` and `refresh`.
Lines 465-472 install select/back prompts and the back action. Reuse the
stock widget and theme rather than building a row navigation system.
Witness member hashes: `main.lua`
`cef36cc7eb9a8e15f6f03dfb9acb66aedbd2f7ce7b86b621c46f3712d8686dfb`;
`quicklaunch.lua`
`272c06bc3c4f0cbc83042a5be877dba23acab62c5f675593d3312ae6b388e15e`.

Android has more than generic menu strings:

- `hksL_loadfile_FastFile:0x1048cf0` first calls
  `hks_readModLuaFile:0x10485f0` at `0x1048d48`, then tries patch/raw/original/
  builtin fallbacks (`0x1048d70`, `0x1048dbc`, `0x1048ddc`, `0x1048e28`).
  At `0x1049028` it calls `hksi_lua_load` on the selected contents.
- `hks_readModLuaFile` lowercases the requested path and delegates at
  `0x1048688` to `HKS_Seam_ReadModLuaFile_NotRetail:0x103b234`.
- That seam requires a nonempty dvar string, opens the requested path using
  `FS_FOpenFileRead` at `0x103b2a8`, allocates, reads with `FS_Read` at
  `0x103b328`, closes at `0x103b330` and returns terminated contents.
  The identity of the gating dvar was not resolved in this task.
- `LUI_InjectMap_AddButtons:0x10c2938` uses `mapList`, `button_action` and
  a closure pointing to `LUI_InjectMap_Devmap:0x10c28b4`.
  The latter formats `devmap %s\n` (string VA `0x179da90`) and calls
  `Cbuf_AddText` at `0x10c2928`. This is a real port-specific LUI menu
  extension, not evidence that the save feature should launch with devmap.
- `LUI_CoD_LuaCall_Exec:0x10818a8` calls the controller-to-local-client seam
  then `LUI_CoD_Seam_CbufAddText` at `0x10819a4`. A launch command bridge
  exists statically, but exact solo/custom launch semantics need runtime proof.

These bodies justify prioritizing LUI without a new native patch. They do
not prove that our package is mounted before Zombies frontend construction.
Do not copy the PC witness's diagnostic `print` calls into shipped Android
code; the project's printing constraints still apply.

## 4. Hudelems versus native UI

`GScr_NewHudElem:0xa2a6bc` calls `HudElem_Alloc(1023, 0)` at `0xa2a6cc`
and returns a script entity via `Scr_GetEntityId` / `Scr_AddObject` at
`0xa2a748` / `0xa2a758`. This establishes the gameplay HUD allocator,
not frontend drawing or frontend script execution.

| Route | Effort relative to requirement | Fidelity |
|---|---|---|
| `.menu` | Highest initial tooling cost here: implement/validate missing T6 converter plus feeder/index transport and frontend integration. | Native old-menu widgets, but the actual Zombies frontend witness is LUI; `.menu` alone does not deliver its theme/navigation. |
| GSC hudelems | Unbounded until frontend VM/input/render path is shown; then custom scrolling, focus, prompts and visuals. A menu after spawning violates the spec. | Requires reproducing native behavior and visuals manually; controller access before hosting is unproven. |
| LUI | Lowest demonstrated UI cost: stock list, button callbacks, prompts and MainLobby integration. Index IO and map launch remain substantive work. | Reuses the game's frontend elements; verify actual appearance/controller behavior on Android. |

No calendar estimate is defensible before the index IO and package probes.

## 5. Map discovery, usermaps and DLC5

Keep two different datasets: **active saves** drive the Saved Games list;
**launchable maps** validate those rows. A map with no save needs no row.
Store the map asset key and launch context when saving, rather than trying
to infer them later from a translated label or mod folder.

Observed PC filesystem: `storage/t6/usermaps` currently has 28 directories;
examples `zm_theater/zm_theater.ff`, `zm_moon/zm_moon.ff` and
`zm_bridge/zm_bridge.ff`. The directory also holds localized FFs, so
listing every `.ff` would duplicate maps. DLC5 has `mods/dlc5/mod_load.ff`;
the folder name `dlc5` is not itself a map key. These are local PC conventions,
not an Android map manifest contract.

Observed Android surface: `LUI_CoD_LuaCall_GetMaps:0x108f5c4` creates a
Lua table and iterates in-memory entries with stride `0x70`; it sets fields
`loadName`, `name`, `mapPackTypeIndex` (strings VAs `0x1799e70`,
`0x1799e80`, `0x1799e88`). The body has no filesystem enumeration call.
`lui_local_GetMapsTableName_desc:0x1069ef8` returns
`zm/mapsTable.csv` at VA `0x1790108`.
This establishes a catalog surface, not that its upstream population includes
every custom map. `quicklaunch.lua:21-53` itself uses a hardcoded usermap
array, so that witness does not solve discovery either.

Proposed data route, still requiring tests:

1. Use the save index's keys and recorded launch context as the source of rows.
   Preserve separate `map`, game type and start location; witness
   `LaunchSolo:186-200` sets all three before `map`. Mod/package identity
   is also needed when an installed map depends on an enabled addon.
2. Compare against `Engine.GetMaps` / current Zombie map table on each target.
   Exercise a DLC5 map and a newly installed custom map, not only stock maps.
3. If custom maps are omitted, require an explicit addon/catalog contribution
   or a proven filesystem-list bridge on that platform. An external PC scan
   can generate a diagnostic catalog, but cannot satisfy Android startup on
   its own. No frontend Lua or GSC directory-list builtin is proven here.

Do not tombstone a save merely because this currently unproven catalog omits
its map. First prove absence detection; a disabled addon and an incomplete
catalog must not silently destroy the user's save.

## Unverified

- End-to-end frontend installation, custom Lua execution and controller
  navigation on either target in this task; Android visual acceptance remains open.
- Frontend read/rebuild of the persistent save index and cross-VM handoff;
  presence of engine filesystem functions does not grant Lua/GSC file access.
- Android downstream GSC menu-response callback/event and argument order; PC native handler addresses.
- Frontend GSC/CSC runtime and hudelem rendering/controller input before hosting.
- Alternative `.menu` compilers, runtime raw `.menu` loading, Wii U-compatible
  menu serialization and custom-map inclusion in `Engine.GetMaps`.
- Android mod mounting/gating dvar, initial load and hot-reload behavior of Lua;
  coexistence with DLC5 and other mods that replace the same frontend files.
- Stable launch keys and required context for every adapted Android custom map.

### Next three experiments, in order

1. **One-session frontend discriminator, Android first.** In an explicitly
   planned isolated test deployment, enable a minimal mod whose own Lua adds
   a Saved Games button to the active Zombies lobby and a `CoD.ListBox` with
   20 synthetic map/round/date rows (more than the visible rows). Deliver text
   Lua via the proven rawfile FF path, requiring it from the actual lobby
   bootstrap. Capture a screenshot/video and loader logs. With a controller,
   reach row 20, select it, show its id in a LUI label, go back, reopen. No
   print or persistence dependency. Pass proves package loading, list and input
   in the frontend; failure must distinguish unmounted asset, missing require,
   Lua error or widget/input failure. Repeat same owned UI on PC afterward.
2. **Index and relaunch discriminator.** Replace synthetic data with a tiny
   index written through the project's separately validated storage route.
   Cold-start the frontend and read round/date plus one custom key before
   hosting. Select it, carry a bounded validated token into map startup, and
   verify the selected intent there. Fail closed on stale/malformed data.
   If no existing read/transport route works, record that precise data blocker
   before proposing a native bridge. Keep this separate from list rendering.
3. **Map catalog and coexistence discriminator.** Record `Engine.GetMaps`
   results through a LUI diagnostic page with stock, DLC5 and one new custom
   map enabled; repeat with the addon disabled. Compare actual launch keys,
   game type/start location and catalog membership on phone and PC. Launch
   each selection normally in solo. Only then implement absent-map pruning
   and freeze the catalog/adapter contract. Test coexistence with another
   frontend mod, since overwriting a full main file is a collision risk.
