# Release packaging: drop-in install, family bundles, script-cap fusion

How the mod is shipped: the drop-in install route, the per-family release files, the fusion of our modules under the loader's script cap, and the installer packaging.

This file merges former standalone research documents, one part each. Section numbers carry the part letter (`§B.3` is section 3 of part B); a bare `§n` inside a part refers to that part. Short aliases defined in a part preamble (for example **AF**, **AL**) keep pointing at the part they name.

| Part | Former file | Subject |
|---|---|---|
| A | `install-seamless.md` | Seamless install: drop-in only, no Python, no config edit |
| B | `family-bundles.md` | Release files by map family: sq_maps (stock), sq_b2w (waw2bo2), native usermap refusal |
| C | `script-cap-fusion.md` | 64-script cap: fusing our scripts into one drop-in `scripts/` folder |
| D | `installer-packaging.md` | Installer packaging evidence |

## Part A: Seamless install: drop-in only, no Python, no config edit


Owner: card `t_b860fa01` (2026-11-16). Read-only
work: repo, the public T6Requiem 2.3 APK, the local BO2 fastfiles. No game was
launched, no phone was connected, nothing was written into a game root,
`storage/t6` or a `players/` folder.

Requirement (elo, 2026-11-16): install = drag and drop the files to the
expected place. No Python script, no config edit. Install, launch a game, it
saves.

### A.0 Answer in five lines

1. `setdvar` on an unknown name **creates** the dvar but **never archives it**
   (guest 2.3 `GScr_SetDvar` `0x79dc98`). The mod cannot declare itself with
   `setdvar`. Proved statically, consistent with the 2026-10-29 `t6sq_ghost` run.
2. The port executes **no extra config file** at boot that a drop-in could
   provide: its boot sequence is fixed and every file but `config_zm.cfg` is a
   fastfile rawfile, which always wins over a loose file. Proved statically.
3. **Retained route (R3)**: the drop-in also places `players/t6sq_declare.cfg`
   (a new file, never the player's config). On the first launch the mod issues
   **one** `cmdexec("exec t6sq_declare")`; the file's `seta` lines create the
   keys with the archive bit, and the engine flushes them itself from then on.
   Every link of that chain is in the 2.3 binary (§2). **Not run on a device.**
4. PC is **not** zero-config today either: the runtime gate needs
   `sq_ready "1"` on both targets. The same R3 files should work on PC, where
   `cmdexec` is proven; the PC search path for the file is unverified.
5. Procedure once R3 ships (§5): 1) extract the ZIP into the BO2 folder,
   2) launch a solo Zombies game, 3) play. Three gestures, no tool.

### A.1 Decision matrix

Platform of every address: **Android guest 2.3**, `assets/guest/t6zm_guest.elf`
sha256 `ea0004e48e55d75da037fd951726faf648a9a595f61ae3a8b05a84447ed0eeba`,
taken from `T6Requiem.apk` v2.3.0-beta (GitHub release asset, sha256
`a434d2f6…f1b9`, identical to the APK pulled from the phone in
[t6requiem-port.md](t6requiem-port.md) §E.1). Function
bodies: [evidence/install-seamless/guest23-exec-path.asm](evidence/install-seamless/guest23-exec-path.asm);
strings: [guest23-strings.tsv](evidence/install-seamless/guest23-strings.tsv).

| Route | What the user does | Status | Evidence |
|---|---|---|---|
| R0 Python installer (today) | Install Python (Termux on Android), grant storage, copy folder, run 2 commands | **Works**, proven on the phone (declared keys persist) | `t6requiem-port.md` (part F) §"Persistence on the port" item 4; `tools/test_install_savequit.py` |
| R1 Mod declares itself with `setdvar` | Nothing | **Refuted** | `GScr_SetDvar 0x79dc98`: unknown name → `_Dvar_RegisterString(name, value, 0x4000, …)` at `0x79decc`, then `flags \|= 0x400` at `0x79df10`; flag bit 1 (archive) is never set. `Dvar_WriteVariables` writes only bit-1 dvars (2.1 `0x9ab620`, `t6requiem-port.md:2749`). Runtime: `t6sq_ghost` absent from the config (`t6requiem-port.md:2882`) |
| R2 Drop-in cfg the engine execs at boot (`autoexec.cfg`, …) | Nothing beyond the drop-in | **Refuted on the port** | §3: the port boots through `CL_ComInit_ExecStartupConfigs 0x100b204`; its list is fixed; no `autoexec.cfg` string in the guest; `Cmd_Exec_f` tries the fastfile first |
| **R3 Drop-in cfg + one runtime `cmdexec("exec …")`** | Nothing beyond the drop-in | **Static chain complete, device run pending** | §2; probe `tools/probe/install-seamless/` |
| R4 Ship `players/config_zm.cfg` when absent | Copy one more file | **Rejected**: the engine writes `config_zm.cfg` on any first boot, so the file exists for everyone who launched the game once; overwriting it destroys the player's settings | `CL_ComInit_ExecStartupConfigs` execs it at `0x100b324`; writer `Com_WriteConfigToFile` (`t6requiem-port.md:2748-2749`) |
| R5 Paste a 320-line fragment into `config_zm.cfg` | Open the config in an editor, paste, save | Works in principle, **violates the requirement** | same mechanism as R0 |

Human cost, counted in gestures on the phone: R0 ≈ 10 (install Termux, grant
storage, install Python, copy, two commands, plus a terminal skill); R5 ≈ 5
with an editor that handles a 25 kB config; **R3 = 1** (extract one ZIP), then
the normal launch.

### A.2 R3, link by link (guest 2.3)

1. **GSC reaches the command buffer.** `scrpluto_cmdExec 0x910a64` formats the
   argument into a 1,022-byte buffer (`0x910a94`), appends `\n`
   (`scrcustom_cat` `0x910ab8`) and calls `Cbuf_AddText(0, …)` at `0x910ac8`.
   `Cbuf_AddText 0x8da0c4` only appends (overflow message `0x12137f8`).
2. **`exec` reads a loose file when no fastfile has it.** `Cmd_Exec_f 0x655548`
   copies the name (128 bytes), adds `.cfg` (`Com_DefaultExtension` `0x6556c0`),
   tries `Cmd_ExecFromFastFile` (`0x6556d4`), then `Cmd_ExecFromDisk`
   (`0x655704`), then a port hook for mod zone files (`0x6557a4`, message
   `0x11ef630`). `Cmd_ExecFromFastFile 0x6559a8` asks `DB_FindXAssetHeader`
   for type `0x29` (rawfile); for that type a miss returns a null header
   (`0x9650e4`→`0x965134`). `Cmd_ExecFromDisk 0x655900` calls `FS_ReadFile`
   (`0x655920`), prints `Exec From Disk failed to open %s` on a miss
   (`0x655940`) or `execing %s from disk` (`0x65595c`), and executes the buffer
   with `Cbuf_ExecuteBufferInternal` (`0x655974`), in file order.
3. **`players/` is on the search path.** `FS_Startup 0x8e5adc` adds
   `<base>/players` with `FS_AddLocalizedGameDirectory` (`0x8e5ff4`, string
   `0x1214748`), then `zone`, `wads`, `machinecfg`, …, `usermaps`. The boot
   itself relies on this: `exec config_zm.cfg` (`0x100b324`, name from
   `CL_UserConfigName 0x102b76c` → `0x17aef00`) is the same `exec` path, and
   the player's saved values do come back from `players/config_zm.cfg`
   (`storage.md` §G.2 point 2).
4. **`seta` sets the archive bit.** `Dvar_SetA_f 0x9b0a68` calls `Dvar_Set_f`
   (`0x9b0aa0`), finds the dvar (`0x9b0acc`) and ORs flag 1 at `0x9b0ae8`.
   That a `seta` line creates a dvar that did not exist is runtime evidence,
   not a read of `Dvar_Set_f`: `t6sq_probe_key`, known to nothing but the
   config's `seta` line, persisted on 2026-10-29 (`t6requiem-port.md:2880-2881`).
5. **The engine flushes archived dvars once dirty.** After the exec, the mod
   flips the readiness key with `setdvar`; `GScr_SetDvar` on an existing dvar
   calls `Dvar_SetFromStringFromSource` (`0x79deb0`). Proven on the phone: a
   `setdvar` on a declared key reaches `players/config_zm.cfg` with no console
   command (`t6requiem-port.md:2877-2886`, `CL_WriteUserConfigIfModified`).

What the chain does **not** settle, and why the probe exists: the 2026-10-29
run saw only the **first** `cmdexec` of a run take effect, and a `;` batch
rejected (`t6requiem-port.md:2873-2876`). R3 needs exactly one `cmdexec` per
install, and one short command. It is still the one link with a runtime doubt.

#### Data-loss invariant

`seta k ""` overwrites. R3 must never exec the file over real saves. The
production gate (`_savequit_integration.gsc:130-136`) already makes
`sq_ready == "1"` a precondition of every store write, so: **exec only when
`sq_ready` is neither `"1"` nor `"d"`**. In that state no save can exist. The
file sets `sq_ready "d"` as its **last** line; the mod turns `"d"` into `"1"`
with `setdvar` (which also dirties the config). A Python-installed profile
already holds `"1"` and is never touched.

Pool growth: a future version must not re-exec a full file over a live pool. It
ships a second file with only the new keys and its own marker (for example
`t6sq_declare_v2.cfg` + `sq_decl_v "2"`).

### A.3 Boot exec list of the port (why R2 is closed)

The guest's ELF entry is `nx_guest_start 0x118817c` (`readelf -h`), which calls
`CL_Main` (`0x1188350`) → `CL_ComInit` (`0x1008848`) → `CL_ComInit_TryBody`
(`0x100c83c`) → `CL_ComInit_ExecStartupConfigs` (`0x100b708`). That function
queues, in order: `exec default_mp.cfg` (`0x100b224`); a platform controls file
**only if a fastfile has it** (`DB_FindXAssetHeader` at `0x100b260`) else
`exec default_mp_controls.cfg` (`0x100b2d8`); `binds bindings_zm.bdg`;
`updateMustHaveBindings`; `exec config_zm.cfg` (`0x100b324`). Later,
`CL_ComInit_TryBody` queues `exec default_zm_gamesettings.cfg` (`0x100bc3c`).

Every one of those names except `config_zm.cfg` is a rawfile of
`zone/all/code_pre_gfx_zm.ff` ([ff-cfg-rawfiles.txt](evidence/install-seamless/ff-cfg-rawfiles.txt)),
and `Cmd_Exec_f` serves the fastfile copy before the disk (§2 point 2), so a
loose file of the same name is never read. The engine's original
`Com_ExecStartupConfigs 0x8fac30` (which execs `default_dedicated.cfg`, a name
absent from every local fastfile) is called only from
`Com_Init_Try_Block_Function` (`0x65cce4`), on the `WinMainCRTStartup` path;
no static reference to `WinMainCRTStartup 0xc1f44c` exists in the guest. The
string `autoexec.cfg` does not occur in the guest. `Com_GametypeSettings_SetGametype`
execs `zm/gamesettings_default.cfg` and `zm/gamesettings_<type>.cfg`
(`0x8e7d0c`/`0x8e7d6c`); those would be shadowing stock game settings, not a
declaration hook, and were not pursued.

### A.4 PC (Plutonium) — a different audience, same answer today

- **Not zero-config today.** The gate `ready_key()` (`mod/_savequit_integration.gsc:130-136`)
  reads `sq_ready` on both targets, and `install()` stops when it is not `"1"`
  (`:74-79`). The store writes with `setdvar` on both targets
  (`mod/_savequit_store.gsc:251`) and flushes with `cmdexec("writeconfig")` on
  PC (`mod/_savequit_main.gsc:483-490`). The six scripts alone leave the mod
  inert on PC exactly as on Android.
- **PC has a proven primitive the port lacks**: `cmdexec("seta k v")` creates
  and archives an undeclared key, and `writeconfig` persists it across a full
  process restart (`plutonium-gsc-api.md:246-277`). But the same run saw a GSC
  thread stop after about two `cmdexec` flush pairs (`:287-291`), so 320
  per-key `cmdexec` calls are not a safe declaration path. R3 (one `exec`)
  is the better candidate on PC too.
- Open for PC: whether `storage/t6/players/` is on Plutonium's search path for
  `exec`. The PC client could not be inspected in this run: the Plutonium
  prefix path of `research/RECON.md` §1.1 is not mounted on this host.

### A.5 Retained route and user procedure

**R3**, with the Python installer as the fallback for a device where the probe
fails. Procedure for the user once the code card ships it (Android; PC is the
same with `storage/t6` as root and `raw/scripts/zm/`, pending the PC probe):

1. Close the game and extract `t6-savequit-drop-in.zip` into the BO2 folder. It
   adds `scripts/zm/sq_*.gsc` and `players/t6sq_declare.cfg`; it replaces no
   file of yours.
2. Launch a solo Zombies game. On this first launch the mod declares its save
   keys itself (a few seconds; one status line on the HUD).
3. Play. Each round boundary saves.

If the HUD reports that the declaration did not complete in time, the next
launch finishes it (the key is then `"d"` or still empty, and no save exists
yet, so nothing can be lost). Upgrading from an older loose-script set keeps
the cleanup step of `docs/INSTALL-BUNDLE.md` §3.

Production changes this implies (shipped by card `t_e00204c2`, 2026-11-16:
`tools/render_declare_cfg.py`, `mod/_savequit_declare.gsc` fused into
`sq_runtime.gsc`, `_savequit_integration::refresh()`, tests in
`tools/lib/install_declare_tests.py`; still not run on a device):

- Build: render `players/t6sq_declare.cfg` from
  `savequit_contract.install_declarations()` (320 keys: the 304-key pool,
  `sq_ready`, `sq_intent`, `sq_skip_write`, eleven `sq_diag_*`, two position
  keys), `sq_ready "d"` last, no comment lines, no `;`; add it to the ZIP and
  `MANIFEST.sha256` (its path resolves from the game root). A round-trip test
  pins it to the contract.
- Runtime: one module (bundled into an existing `sq_*` file, so no new
  autoexec slot) that implements §2's invariant: `"1"` → nothing; `"d"` →
  `setdvar("sq_ready","1")`; else one `cmdexec("exec t6sq_declare")`, poll up
  to ~10 s for `"d"`, then flip. When it flips, `level.sq_runtime.available`
  must be re-evaluated: `install()` computes it once at map start
  (`_savequit_integration.gsc:74`), well before the first round boundary.
- Keep the Python installer: it writes `sq_ready "1"`, so R3 never runs on its
  profiles.

### A.6 The probe (ready to place, not run)

`tools/probe/install-seamless/` — same route, probe-only key names, same key
count (320) as production:

- `players/t6sq_dp.cfg` — 325 `seta` lines generated by `gen_cfg.py` (320 pool
  keys, four result keys, `sq_dp_ready "d"` last).
- `zzz_sq_declare.gsc` — launch 1: one `cmdexec("exec t6sq_dp")`, waits for
  `"d"`, writes 320 values (one of 1,020 characters), flips `sq_dp_ready` to
  `"1"`. Launch 2: reads them back, writes `sq_dp_verdict`. `sq_dp_mem` is
  deliberately undeclared: it guards against a same-process reload and its
  absence from the config is the runtime check of R1's refutation.
- `check.py --stage 1|2` — PASS / FAIL / INCONCLUSIVE from the pulled config.
- `tests.py` — 21 offline tests (file current, count = production, readiness
  last, single `cmdexec`, every literal key declared but the volatile one,
  each verdict path).
- `README.md` — the two-launch protocol, logs to read, restore.

Compiled with `tools/build_mod.sh --source tools/probe/install-seamless`:
2,286 bytes, header `80 47 53 43 0d 0a 00 06`, sha256
`98537b7cf34391038805fc60b3cb650ffb56a284685ae1db2d65ca599e40279f`. The cfg
sha256 is `3e25ed0c1796520ca32485f64fabd607e5a0cc4580ce87abf662c0022777a080`.

This probe answers the question of the parked card `t_b26aceda`
(`tools/probe/android-persist/`, a fresh process reading back its own write)
**and** R3 in the same two launches, without `prepare.py` editing the config.

### Unverified

- **R3 on the device.** Not run: no phone connected (`adb devices` empty). The
  first-`cmdexec`-only behaviour of 2026-10-29 is unexplained; the static
  `Cbuf_AddText` body shows no filter that would explain it.
- Whether `Com_Printf` channel 10 (`execing %s from disk` / `Exec From Disk
  failed to open %s`) reaches `t6requiem_log.txt`. The protocol greps for it
  but does not rely on it.
- `DB_FindXAssetHeader` with `waitTime -1` (`0x6559bc`) may wait while zones
  are still loading; the miss path was read for the rawfile type only.
- That the phone's `code_pre_gfx_zm.ff` equals the local one (hash above): the
  phone's zone files were not hashed in this run.
- PC: the search path for `exec` under Plutonium, `GScr_SetDvar` on PC for an
  unknown name (body not re-read: the PC client is not reachable on this host),
  and whether PC writes the config on quit without `writeconfig`.
- Whether the HUD status line fits the existing panel budget (code card).

### Next three experiments

1. **Run the probe on the phone** (`tools/probe/install-seamless/README.md`,
   two launches, ≈15 min plus the adb re-pairing described in
   `storage.md` §G.4). PASS at stage 1 settles R3 on the port;
   PASS at stage 2 also closes `t_b26aceda`'s question.
2. **If stage 1 fails with `SQDP exec timeout`**: repeat with the cfg in
   `main/` instead of `players/`, and with the `cmdexec` issued 10 s later
   (after the round starts). Read `t6requiem_log.txt` for `execing t6sq_dp.cfg
   from disk` vs `Exec From Disk failed to open`. That separates "file not on
   the search path" from "command dropped". If both fail, R0 stays the route and
   R5 is the documented manual fallback.
3. **PC run of the same probe**: `storage/t6/raw/scripts/zm/zzz_sq_declare.gsc`
   and `storage/t6/players/t6sq_dp.cfg`, config `players/plutonium_zm.cfg`. Tells
   whether PC is zero-config with the same drop-in.

## Part B: Release files by map family: sq_maps (stock), sq_b2w (waw2bo2), native usermap refusal


Owner: card `t_2a607cb1` (coder), 2026-11-11.
It applies two audits to `mod/bundles.json`:
`research/map-families.md` (part A) (card `t_ec461486`, branch `wt/t_ec461486`,
commit `18792fe`, cited **AF §n**) and `research/map-families.md` (part B)
(card `t_445192cd`, branch `wt/t_445192cd`, commit `90cb8d3`, cited **B2W §n**).
It supersedes the layout table of `research/release-packaging.md` §C.2.2; the
fusion rules of that file (§2.1) are unchanged.

Platform tags: **[offline]** a tool of this repo run on this host, **[pc-bc]**
decompiled from the `.ff` files the phone loads (B2W §9 evidence).

### B.1 Source to bundle

Base: `main` `fd75baa` (60 modules, 758 functions, six files). The change is
`mod/bundles.json` only for the sources; the `mod/` files are not merged.

| Release file | Family / role | Sources (`mod/`, `_savequit_` prefix dropped) | Change |
|---|---|---|---|
| `sq_runtime.gsc` | entry, gate, seams, registry, generic core | `main.gsc`, `main`, `integration`, `session`, `latency`, `diag`, `players`, `registry`, `adapters`, `entry`, `generic`, `core`, `power` | none (registry gains `families()`, §3) |
| `sq_storage.gsc` | storage core, read side | `json`, `bytes`, `codec`, `schema`, `store`, `ids`, `labels`, `index`, `listing` | none |
| `sq_interface.gsc` | HUD, panel, input, provider | `hud`, `status`, `panel`, `input`, `provider` | none |
| `sq_restore.gsc` | capture and replay of player and world rows | `capture`, `restore`, `position`, `restore_doors`, `offhand`, `offhand_format`, `deployed`, `deployed_format`, `boundary`, `resume` | none |
| `sq_maps.gsc` | **stock BO2 maps** | `transit`, `transit_power`, nine `buildables_*` (from the removed `sq_transit`), four `nuketown*`, four `highrise*`, `anchor_layout` | absorbs `sq_transit`, loses the three `ccube*` |
| `sq_b2w.gsc` | **waw2bo2 conversion layer** | `ccube`, `ccube_format`, `ccube_power` | new (moved out of `sq_maps`) |

Files shipped: **6** (`sq_transit.gsc` removed, `sq_b2w.gsc` added). AF closed
question 4 (moving `buildables_capture/format/report` to `sq_restore` /
`sq_storage`) is not applied: the card keeps those bundles unchanged in role.

### B.2 Measurements [offline]

All on `research/evidence/script-cap/device-gsc-sha256-2026-11-10.txt` (the
read-only device listing; its 120 paths are the same as
`artifacts/b2w-sample/device-gsc-listing-2026-11-10.txt`, the "fresh listing"
of B2W §7, checked with `diff`).

| Check | Command | Result |
|---|---|---|
| Fusion | `tools/gsc_bundle.py build --source mod --output OUT/scripts/zm` | `fused 60 modules, 763 functions into 6 files (99 renamed); verified` |
| Symbols, source vs release | `diff <(tools/gsc_bundle.py symbols --source mod) <(tools/gsc_bundle.py symbols --release OUT/scripts/zm)` | empty, 763 lines |
| Symbols, move only (bundles.json changed, nothing else) | same, against the `fd75baa` release | empty, 758 lines |
| Symbols, before vs after | release of `fd75baa` vs this branch | only `+registry::{families,family,family_for,family_refusal,native_usermap_family}` |
| Compile | `bash tools/build_mod.sh --compile-gsc` | six `parsed t6/sq_*.gsc`; `sq_b2w` 10 667, `sq_interface` 34 862, `sq_maps` **83 749**, `sq_restore` 49 433, `sq_runtime` 32 954, `sq_storage` 41 486 bytes |
| Release suite | `tools/test_release_fusion.py` | 13 tests OK |
| Suites | `tools/test_roundtrip` | 744 OK, 0 skip (`fd75baa`: 740 OK, 0 skip, with the `artifacts` symlink) |

Between the two releases, `sq_interface` is byte-identical; `sq_storage` and
`sq_restore` differ only by the bundle name in five qualified references
(`scripts\zm\sq_transit::` becomes `scripts\zm\sq_maps::`).

**Script budget** (`tools/script_budget.py --listing … --map M --fs-game F
--release build/mod/scripts`), six files:

| Map | fs_game | Demanded (ours + third party) | Margin under 64 |
|---|---|---|---|
| zm_transit | mods/DLC5 | 25 (6 + 19) | **39** |
| zm_moon (worst) | mods/DLC5 | 29 (6 + 23) | **35** |
| zm_asylum, zm_cosmodrome | mods/DLC5 | 28 (6 + 22) | 36 |
| zm_factory, zm_pentagon, zm_prototype, zm_sumpf, zm_temple, zm_theater | mods/DLC5 | 27 (6 + 21) | 37 |
| zm_transit, zm_nuked, zm_highrise | none | 7 (6 + 1) | 57 |
| zm_ccube_u_waw, zm_ccube_waw, zm_rancid_waw | mods/`<map>` | 7 (6 + 1) | **57** |
| zm_octagonal | mods/zm_octagonal | 7 (6 + 1) | **57** |
| zm_octagonal, `--zone scripts/zm/=6` | mods/zm_octagonal | 13 (6 + 7) | **51** |

0 refused on every map. Slot order on Moon (`--order`): our six files take
slots 2 to 7, after `reviveIconFIX.gsc`.

**The audit's figures, re-measured.** B2W §7 announced, for a 7-file layout
(six of `t_0d52f8fe` plus `sq_b2w`): 56 on the three conversions, 50 on
octagonal with its six in-FF scripts, 34 on Moon. The same command on a 7-name
release folder gives exactly that (and 38 on TranZit + DLC5, 56 on octagonal
without zone scripts). The card brief attributed 56 to TranZit, 50 to Moon and
34 to the conversions; that attribution is wrong. With `sq_transit` folded into
`sq_maps` the layout is six files and every margin is one higher.

### B.3 Native BO2 usermap: the refusal row

`mod/_savequit_registry.gsc` gains `families()`, an asset-keyed table that
selects nothing (no launch tuple needed):

| Row | Family | Effect |
|---|---|---|
| `zm_ccube_u_waw` | `b2w` | none; its extension stays the `ccube` tuple row of `entries()` (bundle `sq_b2w`) |
| `zm_ccube_waw` | `b2w` | none; generic core (B2W §4: emulated perks, switch tail are the open gaps) |
| `zm_rancid_waw` | `b2w` | none; generic core (B2W §4: nothing found) |
| `zm_octagonal` | `native-bo2-usermap` | **refused**: `refused:native-bo2-usermap:zm_octagonal` |

`family_refusal(asset)` returns the label of a refused row, and for an asset in
no row returns `refused:native-bo2-usermap:<asset>` when `level._usermap == 1`.
That field is set by the community template every such map is built on:
`maps/mp/maptypes/_zm_usermap.gsc:43` (`setup_zombie_defaults()`, called from
`zm_octagonal.gsc:45`) [pc-bc]. It is absent from the decompiled B2W maps
(`artifacts/b2w-sample/zm_{ccube,rancid}_waw`, `artifacts/ccube`) and from the
stock sources (`artifacts/map-compatibility/source`), checked with `grep`. A
`b2w` row is matched first, so a B2W map is never refused through the marker.

The only caller is `_savequit_generic.gsc::plan_world`, after the two existing
`map-*` labels: the label joins `report.unsupported` and the restore warning.
Refuse-only means what AF §5 and B2W §6 proposed: no replay of the map's own
state (15 script-spawned debris, flame boss, play-time HUD), the core still
restores what it owns. The generic module keeps its rule of never branching on
an asset name; the registry owns the match.

Tests (`tools/lib/generic_plan_tests.py`, offline runner):
`test_native_usermap_row_refuses_octagonal_by_name`,
`test_usermap_marker_refuses_an_unlisted_map_of_that_type`,
`test_b2w_family_rows_change_nothing_on_the_generic_path`,
`test_family_table_has_one_row_per_known_custom_map`. Seven mutants, each one
run against those four tests, all go red: octagonal row set to `0`, octagonal
row deleted, marker check `if (0)`, marker check without `== 1`, rancid row
set to `1`, `refused` flag ignored, generic call removed.

Launch tuple of octagonal used by the test fixture: `zm_octagonal` /
`zstandard` / `zm_octagonal` (`zm_octagonal.gsc:39,42` sets `g_gametype` and
`ui_zm_mapstartlocation`) [pc-bc]. Not measured on the device; the family row
does not depend on it.

### Unverified

- **`sq_maps.gsc` at 83 749 bytes loading on T6Requiem 2.3.** The largest loose
  compiled file seen loading on the port is 38 KB (release-packaging.md (part C)
  Unverified); `sq_maps` was 57 KB before. AF §4 recommended keeping
  `sq_transit` until an ~86 KB object is seen loading; this card folds it as
  the brief asked. The check is the `[mods] loaded …\sq_maps.gsc` line in
  `t6requiem_log.txt` after one launch (docs/INSTALL-BUNDLE.md §5).
- Load order: the loader now collects `sq_b2w` first in `scripts/zm/` (name
  sort). `sq_interface` already came before `sq_runtime` with qualified
  references into it, so this is not a new kind of forward reference, but the
  2.3 link behaviour for it is not measured.
- Octagonal's six in-FF `scripts/zm/` and the 64 cap (B2W Unverified, both
  margins given above).
- That `level._usermap` is set before our restore plan runs on the device
  (it is set in the map's `main()` before `start_zombie_mode`, [pc-bc]).

### Next three experiments

1. **Size and link on the phone (needs elo's GO).** Install the six files per
   docs/INSTALL-BUNDLE.md §3, launch `zm_transit` with DLC5, then
   `grep -E "autoexec script\(s\) found|more than 64|sq_" t6requiem_log.txt`.
   Expected: `25 autoexec script(s) found`, six `loaded … sq_*.gsc` lines
   including `sq_maps` (83 749 bytes) and `sq_b2w`, no `NOT loaded`.
2. **Octagonal refusal in game (needs elo's GO).** Launch `zm_octagonal`,
   open one debris, save at round end, resume. Expected in `games_mp.log` /
   the restore warning: `refused:native-bo2-usermap:zm_octagonal`, and the
   debris closed again (B2W experiment 2 also gives the slot count).
3. **B2W family module.** The first code card on `sq_b2w` beyond ccube
   (B2W closed question 2, emulated perks) adds `_savequit_b2w.gsc` to the
   `sq_b2w` bundle and keys on the `b2w` rows of `families()`; rerun
   `tools/script_budget.py` (still six files, margins unchanged).

## Part C: 64-script cap: fusing our scripts into one drop-in `scripts/` folder


> **Superseded in part (2026-11-11):** the release layout of §2.2 (with
> `sq_transit.gsc`, and `ccube*` in `sq_maps`) is replaced by the family
> layout of `research/release-packaging.md` (part B) (`sq_maps` stock, `sq_b2w`
> waw2bo2). The fusion rules (§2.1), the gate re-chain (§2.4) and the
> budget model are unchanged.

Owner: card `t_0d52f8fe` (coder), 2026-11-10.
It builds on
`research/t6requiem-port.md` (part C) (card `t_71c0b5c7`, branch
`wt/t_71c0b5c7`, cited **OPP §n**) and `research/t6requiem-port.md` (part D)
(card `t_4a3775fa`, cited **LOADER §n**).

Platform tags: **[guest]** T6Requiem 2.3 guest ELF (AArch64), **[log]**
2.3 runtime log on the phone, **[device]** read-only listing of the phone,
**[offline]** a tool of this repo run on this host.

### C.1 Inventory before any fusion (measured)

#### C.1.1 How it is counted

`tools/script_budget.py` replays the loader's collection over a game-root
listing: pass (`scripts/`, `scripts/zm/`, `scripts/zm/<map>/`) outer loop, root
(game root, `raw/`, `mods/<fs_game>/`, `usermaps/<map>/`) inner loop,
case-insensitive name sort inside a directory, one shared 64 counter
(OPP §2.3, LOADER §4.2; model in `tools/lib/cap_model.py`).

Listing used: `research/evidence/script-cap/device-gsc-sha256-2026-11-10.txt`,
produced read-only on the phone (T6Requiem Beta 2.3) on 2026-11-10:

```sh
adb -s 192.168.1.134:40805 shell 'cd /sdcard/Emu/pluto_t6_full_game && \
  find scripts mods usermaps main -iname "*.gsc" -exec sha256sum {} +' | sort -k2
```

`mods/active_mod.txt` reads `DLC5`; there is no `raw/` folder on the phone.

**The model is checked against two real loader logs** before it is trusted
(`tools/test_script_budget.py`):

| Run | Log | Measured | Model on the same listing |
|---|---|---|---|
| `zm_transit`, `fs_game=mods/DLC5` | `t6requiem_log-1255.txt` (sha256 `3d0b2b21…eb36`) lines 5966-5996, 6128 | `64 autoexec script(s) found`, 15 `more than 64 scripts; ignoring …` | 79 demanded, 64 loaded, the **same 15 files** refused, in the same order |
| `zm_ccube_u_waw`, `fs_game=mods/zm_ccube_u_waw` | `t6-savequit-2026-11-10/t6requiem_log.txt` (sha256 `2b079e35…2e0c`) line 5342 | `61 autoexec script(s) found` | 61 demanded, 0 refused |

Excerpt of the first log: `research/evidence/script-cap/loader-log-1255-excerpt.txt`.

#### C.1.2 zm_transit and zm_moon, DLC5 active, as installed today

```sh
tools/script_budget.py --listing research/evidence/script-cap/device-gsc-sha256-2026-11-10.txt \
    --map zm_transit --map zm_moon --fs-game mods/DLC5
```

| Map | Pass | Root | Ours | Third party |
|---|---|---|---|---|
| zm_transit | `scripts/zm/` | game | 60 | 1 (`reviveIconFIX.gsc`) |
| zm_transit | `scripts/zm/` | `mods/DLC5` | 0 | 18 |
| **zm_transit total** | | | **60** | **19** → 79 demanded, 15 refused, margin −15 |
| zm_moon | `scripts/zm/` | game | 60 | 1 |
| zm_moon | `scripts/zm/` | `mods/DLC5` | 0 | 18 |
| zm_moon | `scripts/zm/` | `usermaps/zm_moon` | 0 | 1 (`zzz_zm_moonroundhud`) |
| zm_moon | `scripts/zm/zm_moon/` | game | 0 | 2 (`zzz_protoround`, `zzz_zm_roundfix`) |
| zm_moon | `scripts/zm/zm_moon/` | `mods/DLC5` | 0 | 1 (`moon_anyplayer_ee`) |
| **zm_moon total** | | | **60** | **23** → 83 demanded, 19 refused, margin −19 |

Our 60 = `main.gsc` + 54 `_savequit_*.gsc` + 5 probes `zzz_sq_*.gsc`. Pass
`scripts/` and root `raw/` are empty for both maps. Refused on Moon: the 15
TranZit refusals plus `zzz_zm_moonroundhud`, the two game-root per-map copies
and `moon_anyplayer_ee` (every pass-2 file).

Zone scripts (ScriptParseTrees under `scripts/` in an FF) also take slots and
cannot be seen in a listing. The two logs above match the model with zero zone
scripts; for DLC5 maps it is not measured (see Unverified).

#### C.1.3 Real duplicates

From the sha256 column of the listing:

| Script | Copies | sha256 | Where |
|---|---|---|---|
| `zzz_protoround.gsc` | 10, byte-identical | `517a5703…e1a6` | `mods/DLC5/scripts/zm/` + `scripts/zm/zm_<map>/` for the 9 DLC5 maps |
| `zzz_zm_roundfix.gsc` | 10, byte-identical | `ba316606…3700` | same layout |

On a DLC5 map both copies of each are collected: their canonical names differ
(`scripts/zm/zzz_protoround` vs `scripts/zm/zm_moon/zzz_protoround`), so the
loader's `skipped, already loaded` rule does not apply. They are third-party
files (elo, 2026-11-10: not ours, not to be removed); they cost 2 slots on a
DLC5 map, 0 elsewhere. **None of our scripts is duplicated**: no `_savequit_*`
or `main.gsc` exists in more than one root, and none is copied per map.

The real waste is ours: 60 files where one file per concern of *source* was
shipped as one file per concern of *release*, plus five probes.

### C.2 Fusion plan (written before the code)

#### C.2.1 Decision: fuse at build time, keep the sources split

The cap counts files (`main no, init no` helpers take a slot exactly like an
entry file, `t6requiem_log-1255.txt:5998-6126`). A function costs nothing. So
the release must ship few files, but:

- `AGENTS.md` keeps "one file per concern, no 800-line script" for `mod/`;
- `_savequit_hud.gsc`, `_savequit_provider.gsc` (HUD lane) and
  `_savequit_capture.gsc` (debris lane) must not be edited by this card, yet
  they reference and are referenced by every other module;
- the offline harness (`tools/lib/gsc_offline.js`, 574 tests) executes the
  split sources by module name.

So `mod/` is unchanged in shape, and `tools/build_mod.sh` fuses it into the
release files declared in `mod/bundles.json` (`tools/lib/release_fusion.py`). The
fusion is a mechanical rewrite with three rules:

1. **References become explicit.** Every `#include scripts\zm\_savequit_*;`
   is dropped and every call it served is resolved the way the source resolves
   it (own file first, then its direct includes). A reference to a function of
   the same release file becomes a local call (`f(`) or local pointer (`::f`);
   a reference to another release file becomes `scripts\zm\<bundle>::f`. The
   source has no stock `#include`; the tool refuses one.
2. **Colliding names are renamed, nothing else.** Function names are unique per
   file in GSC (case-insensitive). When two modules of one release file define
   the same name (59 names collide across `mod/`, e.g. `capture`, `parse`,
   `fail`), every definition of that name in that release file is renamed
   `<module>_<name>` (`json_fail`, `diag_fail`) and each of its references is
   rewritten. A name also called as a builtin by another module of the release
   file would be shadowed, so it is renamed too. `main` and `init` are never
   renamed (the loader looks them up by name; the tool asserts it).
3. **Each definition carries its origin**, as a comment line
   `// sq-origin: <module>::<name>` right above it, so the symbol list after
   fusion is read from the release files themselves.

Link failure semantics do not get worse. The loader refuses a whole file on an
unresolved reference (`NOT loaded: unresolved …`, LOADER §4.2). Today every
module except `_savequit_boundary` and `_savequit_resume` is reachable from
`main.gsc` through qualified references, so one unresolved module already kills
the entry. The two unreachable modules are retained probe hooks with no caller;
they only reference `_zm` / `_zm_audio` (`patch_zm`, every map).

#### C.2.2 Target tree

Six files, grouped by concern, each below the compiled size of stock
`maps/mp/zombies/_zm.gsc` (105 301 bytes, `artifacts/pc-round-source-recovered/raw/patch_zm/maps/mp/zombies/_zm.gsc`).
Sizes are the sum of today's per-module compiled objects (gsc-tool 1.6.2
`-m comp -g t6 -s pc`); the real sizes are in §4.

| Release file | Role | Modules (`mod/`) | Est. compiled |
|---|---|---|---|
| `scripts/zm/sq_runtime.gsc` | entry (`main`/`init`, the only autoexec exports), arming, gate, seams, session guard, registry, generic core | `main.gsc`, `_savequit_main`, `integration`, `session`, `latency`, `diag`, `players`, `registry`, `adapters`, `entry`, `generic`, `core`, `power` | ~36 KB |
| `scripts/zm/sq_storage.gsc` | storage core and read side | `json`, `bytes`, `codec`, `schema`, `store`, `ids`, `labels`, `index`, `listing` | ~46 KB |
| `scripts/zm/sq_interface.gsc` | HUD, panel, input, provider | `hud`, `panel`, `input`, `provider` | ~34 KB |
| `scripts/zm/sq_restore.gsc` | capture and replay of the player and world rows | `capture`, `restore`, `restore_doors`, `offhand`, `offhand_format`, `deployed`, `deployed_format`, `boundary`, `resume` | ~47 KB |
| `scripts/zm/sq_transit.gsc` | TranZit extension and buildables | `transit`, `transit_power`, nine `buildables_*` | ~46 KB |
| `scripts/zm/sq_maps.gsc` | Nuketown and Die Rise extensions | four `nuketown*`, four `highrise*`, `anchor_layout` | ~55 KB |

(`_savequit_` prefix omitted in the module column.) No per-map copy: the static
registry already selects the extension at runtime from the launch tuple, and a
per-map folder would break the qualified references from `sq_runtime`.

The five probes `zzz_sq_*` are not part of the release: they live in
`tools/probe/` and the build never packaged them.

#### C.2.3 Correspondence table

Module → release file is the table above, declared once in `mod/bundles.json`
(the build refuses a module that is not listed, and a listed file that does not
exist). The per-symbol table (origin → release file → name after fusion) is
generated by `tools/gsc_bundle.py map` and committed as
`research/evidence/script-cap/bundle-map.txt`; §4 summarises it.

#### C.2.4 Gate re-chain (same delivery)

Freeing slots brings back `zzz_protoround` on the nine DLC5 maps, twice (§1.3).
Its `init()` runs after ours (game root before `mods\DLC5\`, pass
`scripts/zm/` before `scripts/zm/<map>/`, OPP §2.3) and assigns
`level.initial_round_wait_func = ::proto_initial_round_wait` without chaining
(decompile `decomp/decompiled/t6/zzz_protoround.gsc`, OPP evidence). Our gate
would never run: no question, no resume (`MODLOG.md:94-97`).

Fix, in `_savequit_main.gsc` (`main.gsc` only gains one thread):

- `sq_gate_rechain()`: when we are armed and the gate has not been entered,
  and `level.initial_round_wait_func` is no longer `sq_map_start_hold`, keep the
  current callback as the one we chain (`level.sq_previous_round_wait`) and put
  ours back on top. DLC5's waiter therefore still runs, inside our gate, after
  the question and before `map_start()`, exactly where the map's own callback
  ran before.
- It is called once at the end of the init frame (`waittillframeend` in a
  thread started by `main.gsc::init()`, i.e. after every third-party `init()`
  that `scrcustom_run` executes in the same loop, OPP §2.3 item 3), and on every
  50 ms entry tick until the gate is entered (a third party that assigns later
  is caught too, long before `round_think` calls the callback).
- `sq_map_start_hold()` runs its body once: a third-party waiter that itself
  chains our callback (and that we then wrap) would otherwise call it again.

Function pointer equality (`current == scripts\zm\...::sq_map_start_hold`) is
used by compiled third-party code that runs on this port
(`artifacts/ccube/gsc/source/zm_ccube_u_waw/maps/mp/waw/_waw2bo2_compat.gsc:135`,
decompiled from the shipped object of the map elo plays on the phone).

### C.3 Implementation (as built)

- Fusion: `mod/bundles.json`, `tools/lib/release_fusion.py`, `tools/gsc_bundle.py`.
  `tools/build_mod.sh` packages only the release files when `bundles.json`
  exists and publishes `build/mod/scripts/` (the drop-in folder).
- Gate re-chain: `mod/_savequit_main.gsc` `sq_gate_rechain()`,
  `sq_map_start_nested()`, re-entry guard at the top of `sq_map_start_hold()`,
  call at the end of `sq_gate_release_tick()`; `mod/main.gsc`
  `sq_rechain_after_init()` (`waittillframeend`, then the re-chain), started
  right after `arm()`. One `logprint` line per re-chain: `sq_gate|rechained|<n>`.
- Probes: never packaged (they live in `tools/probe/`).

### C.4 Measurements after fusion (offline, 2026-11-10)

| Check | Command | Result |
|---|---|---|
| Fusion | `tools/gsc_bundle.py build --source mod --output OUT/scripts/zm` | `fused 55 modules, 667 functions into 6 files (83 renamed); verified` |
| Symbols | `diff <(tools/gsc_bundle.py symbols --source mod) <(tools/gsc_bundle.py symbols --release OUT/scripts/zm)` | empty; vs `14d4e9e` only `+sq_gate_rechain`, `+sq_map_start_nested`, `+sq_rechain_after_init` |
| Compile | `bash tools/build_mod.sh --compile-gsc` | six objects, 30 918 to 47 281 bytes |
| Budget | `tools/script_budget.py --listing research/evidence/script-cap/device-gsc-sha256-2026-11-10.txt --map zm_transit --map zm_moon --fs-game mods/DLC5 --release build/mod/scripts` | transit 25 demanded (6 ours, 19 third party), margin 39; Moon 29 (6, 23), margin 35; 0 refused |
| Previously refused | `tools/test_release_fusion.py` | the 15 files of `t6requiem_log-1255.txt` and the 19 Moon refusals all load |
| DLC5 init order | `tools/lib/gate_rechain_tests.py` (wiring) | on the nine DLC5 maps both `zzz_protoround` copies load after `sq_runtime.gsc` |
| Suites | `tools/test_roundtrip` | 590 OK, 0 skip (main `14d4e9e`: 574) |

Per-symbol table: `research/evidence/script-cap/bundle-map.txt`.

### C.5 Installation (drop-in, Android acceptance target)

Build once: `bash tools/build_mod.sh --compile-gsc` (the port loads compiled
objects only). Then, in the BO2 game root (`/sdcard/Emu/pluto_t6_full_game`):

1. Delete our old files: `scripts/zm/main.gsc`, `scripts/zm/_savequit_*.gsc`,
   `scripts/zm/zzz_sq_*.gsc`. Touch nothing else (`scripts/zm/reviveIconFIX.gsc`,
   `scripts/zm/zm_*/`, `mods/`, `usermaps/` are third party).
2. Paste `build/mod/scripts/` over the game root's `scripts/` (adds the six
   `scripts/zm/sq_*.gsc`). Same folder for vanilla and custom maps: the
   registry selects the extension at runtime, nothing is per map.
3. Config unchanged: the storage declarations and `sq_ready "1"` written by the
   installer stay valid. A fresh profile without them leaves the mod inert
   (`main: inert (no installer)`), never broken; `tools/install_savequit.py`
   writes them once.

Log lines to check after a launch (`t6requiem_log.txt`): no
`more than 64 scripts`, `[mods] 29 autoexec script(s) found for zm / zm_moon`
(25 on `zm_transit`), `loaded C:\t6zm\scripts\zm\sq_runtime.gsc`,
`loaded C:\t6zm\mods\DLC5\scripts\zm\zzz_protoround.gsc`. In `games_mp.log`
on a DLC5 map: `sq_gate|rechained|1`.

PC: same six files under `storage/t6/raw/scripts/zm/` (installer destination,
`tools/INSTALL_SAVEQUIT.md`).

### C.6 Merging the other lanes

`bundles.json` fails closed on an unassigned module. Dry run on 2026-11-10
(this branch + `wt/t_12fbd7b9`, `wt/t_6c40f998`, `wt/t_32e7cd5b`, `wt/t_21b9013c`,
all merged without conflict): adding `_savequit_status` to `sq_interface`,
`_savequit_position` to `sq_restore` and the three `_savequit_ccube*` to
`sq_maps` gives `fused 60 modules, 752 functions into 6 files (101 renamed);
verified`, empty symbol diff, all six compile (largest `sq_maps` 57 131 bytes),
builtin guard OK. Still six slots.

### C.7 Annex: client VM (CSC), not part of the delivery

The client VM has its own 64 cap (`[mods/csc]` lines), so moving code there
frees nothing on the server side unless whole server files move. Our HUD is
hudelem-based server code driven by server state (panel, store, gate); none of
the 1079 stock `.csc` uses hudelems, and the mod plays no sound. The only
server-to-client channels are `clientsyssetstate`/`registersystem` (strings),
which would add a protocol to sync the panel model. Risk high, gain zero slots
today (we use 6 of 64). Conclusion: **non**.

### Unverified

- Zone scripts of DLC5 maps (ScriptParseTrees inside FFs) are not counted; the
  margin (35 on Moon) absorbs them unless a map ships more than 35.
- Largest loose compiled file measured loading on the port is 38 KB (zmeat);
  `sq_maps` is 47 KB (57 KB after the lane merges). No size limit is known.
- That `waittillframeend` in a thread started by a custom `init()` resumes after
  every other `init()` of the same `scrcustom_run` loop. The 50 ms tick covers
  it; the in-game proof is the `sq_gate|rechained|1` line.

## Part D: Installer packaging evidence


Owner: forge, task ae6e2c8a-b967-4495-8230-d3dd9afd698f, 2026-10-29.
Scope: filesystem packaging only; no new engine claims.

### Produced

- `tools/install_savequit.py`: local PC/Android install, verify, uninstall and
  standalone Android ZIP generator. Uses the existing compiled IWD only as a
  build input; never installs a mod package. The frozen ZIP key list is generated
  from the existing contract, not a second maintained schema.
- `tools/INSTALL_SAVEQUIT.md`: commands, target layouts, backup format, recovery
  limits and explicit Python/access requirements on Android.
- `tools/test_install_savequit.py`: seventeen offline tests covering explicitly opted-in empty roots,
  mixed real-world config bytes, exact repeat idempotence, player edits, runtime
  values, pre-existing scripts and upgrades, script tampering, missing keys,
  PC paths, write-error rollback, source/traversal/symlink rejection and ZIP use outside the repository.
  Iteration 2 adds manifest corruption, fixed initial ownership across reinstalls,
  root recognition and unchanged-file baseline coverage.

### Copied real configuration

`evidence/installer/config-lifecycle.json` records the real PC configuration's
path, byte count and SHA-256, plus install/verify/reinstall/uninstall outputs.
No player configuration contents are committed. Three lifecycle runs used a
copy of the PC config in PC layout, the same bytes in Android layout, and an
empty config in Android layout. All restored the original bytes exactly; the
real profile was checked unchanged. Android layout testing is a filesystem
simulation, not a claim that this is a real Android configuration.

The compiled build's two scripts have prefix `80 47 53 43 0d 0a 00 06` as
read directly from `build/mod/mod.iwd`; the installer rejects source bytes.
Engine layout evidence remains in `RECON.md` §1.1 (PC raw scripts), §1.2 and the
Android script findings, and `t6requiem-port.md` (part F) (CL_UserConfigName at 0x1020384,
Android aarch64 guest). This task does not independently revalidate the loader.

### Unverified

No phone or game launch occurred. Phone filesystem permissions, availability of
Python 3, runtime script execution alongside DLC5 and save/restart acceptance
remain open. The current `main.gsc` is inert; packaging is not gameplay delivery.
PC config parsing and Android auto-flush are prior research, not results here.
Backups and ordinary error rollback do not provide power-loss atomicity.

Next three experiments:

1. Apply the generated ZIP in a Python-enabled Android environment against a
   backed-up actual BO2 root, then verify and uninstall with byte comparisons.
2. With a reviewed runtime entry point, launch Android with DLC5 selected and
   prove loose-script execution using a safe diagnostic dvar, retaining logs.
3. Run the full solo inter-round save/restart/restore acceptance on Android,
   checking persisted keys and unchanged unrelated player settings.

### Verification results

- `timeout 600 python3 tools/test_install_savequit.py`: 17 tests pass.
- `timeout 600 tools/test_roundtrip`: 28 tests pass.
- `timeout 600 bash tools/test_build_mod.sh`: fail-closed build checks pass.
- `bash tools/build_mod.sh --compile-gsc`: exit 0; compiled IWD SHA-256
  `8de336e438011b87ba41c60d2e18a7b8244a81f757dd48a5df22258625e32922`.
- `git diff --check`: no whitespace errors.

### Iteration 2 review corrections

- `validate_record` now requires manifest version 2 and its exact field set.
  The referenced first `backup-*/files.json` must contain exactly the original
  config, original scripts and an absent-manifest entry. Script recovery bytes, initial
  config existence and ownership of the full declaration pool are cross-checked
  against it. Verify additionally matches the package script set and hashes.
  Legacy unversioned records are refused, not silently migrated.
- `initial_keys` and `added_keys` are fixed at initial installation. Removing a
  pre-existing declaration and reinstalling redeclares it without transferring
  ownership to the installer; uninstall leaves that declaration in place.
- Root recognition requires existing `players/` and `raw/` for PC, or `zone/`
  and `sound/` for Android. `--allow-blank-root` is the explicit simulation
  opt-in. These are directory checks, not game authenticity checks.
- The three copied-config lifecycles were rerun with version 2 and recognizable
  directory fixtures, without the blank-root override. The real source remained
  byte-identical. Updated outputs are in `evidence/installer/config-lifecycle.json`.
- The 17 installer tests, 28 contract tests, build fail-closed checks, compiled
  build and whitespace check passed after the corrections. Android execution
  remains unverified as described above. Snapshot/manifest cross-checks detect
  inconsistent metadata, not coordinated malicious edits to both files.

### Iteration 3 review corrections

- Config destinations are normalized and checked against every package script
  before installation writes. Manifest validation also checks tracked scripts.
  Equal paths, ancestor/descendant overlaps, existing hardlink aliases and the
  reserved state directory are refused before backups or deployment mutations.
- ZIP generation refuses existing outputs and resolved/hardlink aliases of its
  build input. Exclusive ZIP creation (`x`) also protects a file created between
  the preflight check and archive creation.
- `tools/test_install_savequit.py`: 20 tests pass, including both target layouts,
  `./` aliases, state paths, script hardlinks and existing/input ZIP outputs.
  Rejection tests compare the complete temporary directory tree and file bytes
  before/after. The two new collision/output regression tests were also run
  against the previous committed installer in a disposable directory and failed.
- Fresh verification: 28 round-trip tests, build fail-closed checks and the GSC
  build pass; compiled IWD SHA-256 remains
  `8de336e438011b87ba41c60d2e18a7b8244a81f757dd48a5df22258625e32922`.
  Prior copied-real-config evidence remains unchanged. No game/profile writes
  or phone execution occurred in this iteration; Android acceptance stays open.
