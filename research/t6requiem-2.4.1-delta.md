# T6Requiem Beta 2.4.1: what changed for the mod, and Project Kennel

Owner: session 2026-11-25. Static read of the APK elo supplied
(`requiem app/T6Requiem.apk`, identical to the public `v2.4.1-beta` release
asset of `SoldadoGhost/T6Requiem-APK`, published 2026-11-23) and of the
launcher-delivered `project-kennel.zip`. Baseline: `research/t6requiem-2.4-delta.md`
(2.4 APK kept in `~/.hermes/evidence/t6requiem-2.4-apk/`). Platform of every
finding: Android aarch64 guest, no device run.

Full decompilation of this build lives in `artifacts/t6requiem-2.4.1/`
(recipe `tools/requiem_dump/README.md`); search it before pulling from the phone.

## Identity

| item | sha256 |
|---|---|
| APK (85 317 205 B) | `f701a7520d07c423bb045984adbab204f220572171661a47091a322f7dc1a84e` |
| `assets/guest/t6zm_guest.elf` | `7c1eabc905e68e1f66cf8613609de40ff96351b93ebcb06447816597f50df50a` |
| `assets/guest/t6mp_guest.elf` | `8a95e16f975e1e6059d52c9a7083eb60f13f1caad5f0471027f0e632130ee3c0` |
| `project-kennel.zip` (80 071 028 B) | `19872029f16797b631491f04c7d66b1fb43e4773200cd773ddd42724e17c007b` |

## 1. 2.4 -> 2.4.1 is a small patch

Zip-level diff of the two APKs: 127 members each, none added or removed, 8
changed: `AndroidManifest.xml`, `guest_images.properties`, both guest ELFs
(same size, 24 117 268 / 24 094 036 B), `classes.dex`, `classes3.dex`,
`res/layout/activity_touch_controls_v2.xml`, `resources.arsc`. Native host libs
(`libt6host.so`, `libt6gsc.so`, hooks) are byte-identical. Guest string tables
differ in 1122/1032 short strings, none matching script, gsc, pluto, gametype,
mod, config or save tokens (`~/.hermes/evidence/t6requiem-2.4.1-apk/guest-strings-{added,removed}.txt`).

Unchanged and still relevant to the mod:

- `WARNING: %s script error in %s: %s` (guest string `0xac1920`).
- `notifyonplayercommand`: pluto table entry `0x11002b8`, handler
  `scrpluto_notifyOnPlayerCommand_sv` `0x5911b0`, args 2..2, same as 2.4.
- The shared Survival fallback (`... using Requiem's shared Survival (base-game zstandard)`, `0xae59e0`).

## 2. Script count: the loader's fixed 64-slot table became a growable one

`scrcustom_load` (`0x591ae0`, same address in 2.4 and 2.4.1) no longer has a
fixed array. Each VM's set in `scrcustom_sets` (`0x127fc08`, 0x810 B = two
sets of 0x408 B) holds two counters and 256 block pointers. When the count
reaches the capacity, the loader allocates one block of 64 slots
(`HeapAlloc(…, 0xac00)` at `0x592178`, 44 032 B = 64 × 688-byte slots),
stores its pointer and adds 64 to the capacity (`0x5921a4`). It keeps doing so
while the capacity is `<= 0x3fff` (`0x59216c`, `0x5921c0`). 256 pointers × 64
slots = 16384, which is also the `ceiling` the refusal prints
(`no room for script %d (ceiling %d, or out of memory)`, `mov w5,#0x4000` at
`0x5921ec`). Disassembly: `~/.hermes/evidence/t6requiem-2.4.1-apk/scrcustom-load.asm`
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

## 2b. Script file IO is still a stub

`research/evidence/guest-image/rebuild_guest_image.py` applies the guest's
start-up data copy offline (relocations, 46 357 copy records and 36 724
fixups of `ghidra_copy_image_data`, read at `0x94afe4`), then finds the
builtin rows by name. `openfile`, `closefile`, `fprintln`, `fprintfields`,
`freadln` and `fgetarg` each have a server and a client row, all six with
handler `0x2999c0` `Recorder_GotoTime_f`, whose body is a single `ret`. The
same pass resolves `setdvar` to `GScr_SetDvar` `0x4bdf44`, which checks the
method. Output: `research/evidence/guest-image/file-io-builtins-2.4.1.txt`.
The persistence route stays the declared-dvar one.

## 3. Project Kennel is a launcher-installed MP mode, not a zombies map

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

## Unverified

- What `ui_zm_mapstartlocation` reports for a DLC5 map launched in `zstandard`
  (needed before any `zstandard` registry row, see `t6requiem-2.4-delta.md` §3).
- How many scripts really fit on ≥ 2.4 (engine limits, §2).
- Kennel's runtime on the phone (no run here) and whether the launcher offers
  it solo.

## Next experiments

1. Pull the nine DLC5 usermap FFs from the phone, decompile, and check that
   each map's power thread does not branch on `zclassic`; then one Kino launch
   with the identity probe to read the `zstandard` location.
2. Run `tools/load_audit.py` on the next device log. On 2026-11-23 the first
   run logged 32 `sq_interface` runtime errors (the builtin shadowing of
   `research/fusion-builtin-shadowing.md`) and run2, after the fix, none:
   the audit must stay at zero.
3. Probe `notifyonplayercommand("sq_use", "activate")` under `freezecontrols`
   before rewriting the panel input on it.
