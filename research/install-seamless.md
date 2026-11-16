# Seamless install: drop-in only, no Python, no config edit

Owner: card `t_b860fa01` (2026-11-16). This file claims its own name. Read-only
work: repo, the public T6Requiem 2.3 APK, the local BO2 fastfiles. No game was
launched, no phone was connected, nothing was written into a game root,
`storage/t6` or a `players/` folder.

Requirement (elo, 2026-11-16): install = drag and drop the files to the
expected place. No Python script, no config edit. Install, launch a game, it
saves.

## 0. Answer in five lines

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

## 1. Decision matrix

Platform of every address: **Android guest 2.3**, `assets/guest/t6zm_guest.elf`
sha256 `ea0004e48e55d75da037fd951726faf648a9a595f61ae3a8b05a84447ed0eeba`,
taken from `T6Requiem.apk` v2.3.0-beta (GitHub release asset, sha256
`a434d2f6…f1b9`, identical to the APK pulled from the phone in
[t6requiem-2.3-apk-inventory.md](t6requiem-2.3-apk-inventory.md) §1). Function
bodies: [evidence/install-seamless/guest23-exec-path.asm](evidence/install-seamless/guest23-exec-path.asm);
strings: [guest23-strings.tsv](evidence/install-seamless/guest23-strings.tsv).

| Route | What the user does | Status | Evidence |
|---|---|---|---|
| R0 Python installer (today) | Install Python (Termux on Android), grant storage, copy folder, run 2 commands | **Works**, proven on the phone (declared keys persist) | `android-port.md` §"Persistence on the port" item 4; `tools/test_install_savequit.py` |
| R1 Mod declares itself with `setdvar` | Nothing | **Refuted** | `GScr_SetDvar 0x79dc98`: unknown name → `_Dvar_RegisterString(name, value, 0x4000, …)` at `0x79decc`, then `flags \|= 0x400` at `0x79df10`; flag bit 1 (archive) is never set. `Dvar_WriteVariables` writes only bit-1 dvars (2.1 `0x9ab620`, `android-port.md:169`). Runtime: `t6sq_ghost` absent from the config (`android-port.md:302`) |
| R2 Drop-in cfg the engine execs at boot (`autoexec.cfg`, …) | Nothing beyond the drop-in | **Refuted on the port** | §3: the port boots through `CL_ComInit_ExecStartupConfigs 0x100b204`; its list is fixed; no `autoexec.cfg` string in the guest; `Cmd_Exec_f` tries the fastfile first |
| **R3 Drop-in cfg + one runtime `cmdexec("exec …")`** | Nothing beyond the drop-in | **Static chain complete, device run pending** | §2; probe `tools/probe/install-seamless/` |
| R4 Ship `players/config_zm.cfg` when absent | Copy one more file | **Rejected**: the engine writes `config_zm.cfg` on any first boot, so the file exists for everyone who launched the game once; overwriting it destroys the player's settings | `CL_ComInit_ExecStartupConfigs` execs it at `0x100b324`; writer `Com_WriteConfigToFile` (`android-port.md:168-169`) |
| R5 Paste a 320-line fragment into `config_zm.cfg` | Open the config in an editor, paste, save | Works in principle, **violates the requirement** | same mechanism as R0 |

Human cost, counted in gestures on the phone: R0 ≈ 10 (install Termux, grant
storage, install Python, copy, two commands, plus a terminal skill); R5 ≈ 5
with an editor that handles a 25 kB config; **R3 = 1** (extract one ZIP), then
the normal launch.

## 2. R3, link by link (guest 2.3)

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
   (`android-persist-proof.md` §2 point 2).
4. **`seta` sets the archive bit.** `Dvar_SetA_f 0x9b0a68` calls `Dvar_Set_f`
   (`0x9b0aa0`), finds the dvar (`0x9b0acc`) and ORs flag 1 at `0x9b0ae8`.
   That a `seta` line creates a dvar that did not exist is runtime evidence,
   not a read of `Dvar_Set_f`: `t6sq_probe_key`, known to nothing but the
   config's `seta` line, persisted on 2026-10-29 (`android-port.md:300-301`).
5. **The engine flushes archived dvars once dirty.** After the exec, the mod
   flips the readiness key with `setdvar`; `GScr_SetDvar` on an existing dvar
   calls `Dvar_SetFromStringFromSource` (`0x79deb0`). Proven on the phone: a
   `setdvar` on a declared key reaches `players/config_zm.cfg` with no console
   command (`android-port.md:297-306`, `CL_WriteUserConfigIfModified`).

What the chain does **not** settle, and why the probe exists: the 2026-10-29
run saw only the **first** `cmdexec` of a run take effect, and a `;` batch
rejected (`android-port.md:293-296`). R3 needs exactly one `cmdexec` per
install, and one short command. It is still the one link with a runtime doubt.

### Data-loss invariant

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

## 3. Boot exec list of the port (why R2 is closed)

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

## 4. PC (Plutonium) — a different audience, same answer today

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

## 5. Retained route and user procedure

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

## 6. The probe (ready to place, not run)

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

## Unverified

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

## Next three experiments

1. **Run the probe on the phone** (`tools/probe/install-seamless/README.md`,
   two launches, ≈15 min plus the adb re-pairing described in
   `android-persist-proof.md` §4). PASS at stage 1 settles R3 on the port;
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
