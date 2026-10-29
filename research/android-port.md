# T6Requiem Android port: loader, printing and persistence

Inspected 2026-10-29. **Android is the acceptance target.** This report concerns
T6Requiem 2.1.0-beta only. All new observations below are static binary
observations, not phone test results. No game, profile or prefix was modified.
The supplied DLC5 findings in RECON §2.7 are accepted inputs, not rediscovered.

## Artifact identity and address convention

Root: `/tmp/opencode/t6/apk/`. Re-extract from the APK identified in RECON §1.2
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

## 1. Observed mod discovery and mounting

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

## 2. Observed script discovery order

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

## 3. Observed print handlers and a concrete anomaly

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

## 4. Observed native IO and profile writes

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

## Unverified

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

## Reproduction and evidence boundary

REA decompilation succeeded for the small native libraries and host file
service. The guest `Content_FindSingleMod` request returned a tool-call error
without usable decompilation; it was not retried. Guest conclusions use LLVM
disassembly, ELF symbols, strings and relocation records instead.

Use the hash table before inspecting a new extraction. Commands used here:

```sh
sha256sum /tmp/opencode/t6/apk/lib/arm64-v8a/libt6host.so
readelf -h /tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf
nm -nC /tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf
llvm-objdump -d --no-show-raw-insn --start-address=0x43eaec \
  --stop-address=0x43eba0 /tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf
llvm-objdump -d --no-show-raw-insn --start-address=0x90a2e4 \
  --stop-address=0x90a584 /tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf
readelf -rW /tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf
```

For any other row, substitute its function address and bound disassembly to
the next symbol from `nm -nC`. String positions cited above were checked
against the section VA/file-offset mapping; do not assume that mapping for a
different build. Relocation-backed initializer records must be interpreted
with their target table and offset, not mistaken for an adjacent flat builtin
table. No extracted assets, decompiled source, or game binary is committed.

## Answer from a Requiem developer (2026-10-29)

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

### Compiled format confirmed locally

`gsc-tool -m comp -g t6 -s pc` produces a file starting with `80 47 53 43 0d 0a 00
06` — byte-identical header to the compiled scripts shipped in the mobile DLC5
package, which also decompile cleanly with `-s pc`. The port therefore consumes
PC T6 bytecode, and `tools/build_mod.sh --compile-gsc` now ships exactly that.

## Persistence on the port: the engine writes it, not the console (2026-10-29)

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
