# Installing the fused bundle (six `sq_*.gsc`)

This is the install procedure for the package produced by
`bash tools/build_mod.sh` from `mod/bundles.json`: six compiled scripts under
`scripts/zm/` plus the `mod.ff` / `mod.iwd` / `mod.json` containers. Compiled
bytecode is the build default (`--compile-gsc` still names it explicitly); the
build verifies every packaged script carries the T6 bytecode header before it
publishes. It supersedes `research/script-cap-fusion.md` §5 for the **upgrade
path** (finding M1: a live installer manifest cannot be overwritten by hand).

Android (BO2 root, `/sdcard/Emu/pluto_t6_full_game`) is the acceptance target;
PC (`storage/t6`, `raw/scripts/zm/`) is the development target. The same six
files are used on every map: the registry picks the map extension at runtime.

## 0. Default route: drop-in only (seamless) — in the build, not proven on a device

Procedure, decided in `research/install-seamless.md` (route R3):

1. Close the game and extract the drop-in ZIP into the BO2 folder. It adds the
   six `scripts/zm/sq_*.gsc` **and** `players/t6sq_declare.cfg`, a new file; it
   replaces no file of the player.
2. Launch a solo Zombies game. On the first launch the mod runs
   `exec t6sq_declare` once and declares its 320 save keys itself.
3. Play; each round boundary saves.

No Python, no edit of `players/config_zm.cfg`. Why the extra file is needed:
`setdvar` on an unknown dvar never sets the archive bit (guest 2.3
`GScr_SetDvar 0x79dc98`), so the keys must come from a `seta` line, and the port
execs no extra config at boot (research file §3).

**Status (2026-11-16):** shipped in the build, **not yet run on a device**.
`tools/build_mod.sh` renders `players/t6sq_declare.cfg` from the storage
contract (`tools/render_declare_cfg.py`: one `seta` per key of
`install_declarations()`, `seta sq_ready "d"` last, no comment, no `;`), and the
ZIP and `MANIFEST.sha256` carry it. At runtime `_savequit_declare.gsc` (fused
into `sq_runtime.gsc`) reads `sq_ready` before anything arms: `"1"` → nothing;
`"d"` → flip to `"1"`; anything else → exactly one `exec t6sq_declare`, a poll
every 0.05 s for up to 10 s for `"d"`, then the flip and a re-evaluation of
availability, then the normal arming. The file is never executed when
`sq_ready` is `"1"` or `"d"`, so it can never overwrite a save (every store
write needs `"1"`). If the poll times out, the level stays inert, the HUD shows
`SAVE SETUP NOT FINISHED / RELAUNCH THE GAME ONCE` for 20 s, and
`games_mp.log` gets `sq_declare|timeout|<ms>`; the next launch retries. A
successful first launch logs `sq_declare|applied|<ms>` then
`sq_declare|ready|exec`.

What is proven is offline only (`tools/lib/install_declare_tests.py`: the
rendered file round-trips to the contract, the single literal `exec`, no exec
path for `"1"`/`"d"`, the timeout path). The runtime link with a doubt — one
`exec` from GSC reaching the engine and reading `players/` — is the device
probe `tools/probe/install-seamless/` (card `t_f46a6f32`). Until it passes, the
installer (§2) stays the proven fallback, and it is unaffected: it writes
`sq_ready "1"`, so the declaration never runs on its profiles. On PC the
search path of `exec` under Plutonium is unverified.

## 1. The package

Artifact directory: `build/mod/` (gitignored, rebuilt by `tools/build_mod.sh`).
The drop-in trees are `build/mod/scripts/` and `build/mod/players/`; those go
into the game root.

| file | bytes | sha256 |
|---|---|---|
| `scripts/zm/sq_runtime.gsc` | 39074 | `9f9cb0e5133f7eb8ccf3a6cbff0d18b69b8e880a05fca2312ba800aae6164d95` |
| `scripts/zm/sq_storage.gsc` | 43478 | `fb220f0f014cbd97c81083c7f2b59cdb92ae5b67e0f402afefadbcc7dcf3c646` |
| `scripts/zm/sq_interface.gsc` | 34782 | `90778ca72d124272070b26f55ed06f06a5655e0a4331e89ac15459e894267ca2` |
| `scripts/zm/sq_restore.gsc` | 51168 | `81384155e654a8e1a5798337e9aece4a60d8d7adf08a0eda18e8347b91c17bb3` |
| `scripts/zm/sq_maps.gsc` | 202039 | `46a0fc00693f21fd5b04ae4c4ea32faacf56de5d52ebc0c826345ac24e5a9f22` |
| `scripts/zm/sq_b2w.gsc` | 22917 | `be2b0553f2b5d904ec4345655f97b1088e7160fd0881dbefc76deb871a7138fb` |
| `players/t6sq_declare.cfg` | 6913 | `2f8156a04b79cd09788c0e5d978d9035f5fe4f948b10d5d468d9a36af7ddfa7a` |
| `mod.ff` | 192 | `c7261de15b6faa3cc40ccc00f3b335736070c7ee9e711e809d80509b423ee69d` |
| `mod.iwd` | 165116 | `40e82ba0a7229e7bb1e36b5dd28a87c5e19087e84cfcf75b89700b3862ff5adb` |
| `mod.json` | 201 | `0367b0f94d44800344e8d2166a44fd07754bac3102421e9bb75c326fca02e6da` |

The six files follow the map families (research/family-bundles.md,
`mod/bundles.json`): `sq_maps` holds the stock BO2 extensions (TranZit and its
buildables, Nuketown, Die Rise, Origins, Mob of the Dead and the shared
`_zm_craftables` layer), `sq_b2w` the converted third-party packages (waw2bo2
layer and the DLC5 adapter, research/dlc5-adapter.md). These values were measured on
the `main` merge of the Mob quest lane (`f842971`, 2026-11-16), the last of
three lane merges on top of `b80e5ea` (the hygiene pass). Only `sq_maps` and
`mod.iwd` moved since the previous measurement (the R3 merge): `sq_maps` fuses
`_savequit_prison_quest.gsc`, `_savequit_prison_transport.gsc` and
`_savequit_prison_brutus.gsc` (`prison.world` v2, research/prison-quest.md),
and `mod.iwd` carries the new `sq_maps`. The R3 merge (`76a2b1c`) before it
moved `sq_runtime` and `mod.iwd` and added `players/t6sq_declare.cfg`:
`sq_runtime` gained `_savequit_declare.gsc` and the `init()` branch that runs
it, and the cfg holds 320 `seta` lines rendered from the contract (not a
script). The staffs merge (`97c5f7f`) moved `sq_runtime`, `sq_maps` and
`mod.iwd`: `sq_maps` fuses `_savequit_tomb_staffs.gsc`,
`_savequit_tomb_staffs_replay.gsc` and `_savequit_tomb_staffs_charger.gsc`
(staff capture and replay in `tomb.world` v2), and `sq_runtime` moved with no
source change because the fusion renamed one cross-bundle call target
(`sq_maps::ghost` becomes `sq_maps::prison_afterlife_ghost`: the staffs modules
call the engine method `ghost()` in the same fused file).
The previous layout shipped `sq_transit.gsc` instead of `sq_b2w.gsc`; see §3
step 2.

Two manifests ship next to them, so the install is verifiable byte for byte
without a rebuild. Both are derived from `build/mod/`, so they are written after
a build and never by hand: `python3 tools/regen_install_bundle.py` writes the
two manifests and the ZIP below, and `--check` compares every value stated in
this document with the artifacts on disk, failing on drift.

- `build/mod/MANIFEST.sha256` — plain `sha256sum` format (hash + path relative
  to `build/mod`): the three container lines first, then the seven drop-in
  files sorted by path (`players/t6sq_declare.cfg`, then the six scripts). Only
  the seven drop-in paths resolve from the game root, which is what
  `--ignore-missing` skips the containers for. Digest of the manifest file:
  `14dce47be680273c7deed2cf4e47edd00143091876744e0d0a32344a439f26da`.
- `build/mod/mod.iwd.entries.sha256` — one line per IWD entry,
  `sha256   name   size   0x<crc32>` (three spaces, the CRC as `zipinfo -lv`
  prints it, size uncompressed, sha256 of the extracted bytes) for reading, not
  for `sha256sum -c`; digest:
  `060f500d1889a8b8c2f1741340fdcbb009dcb55c6b3754139219feae43c3085a`.

Convenience wrapper for the transfer, same bytes as `players/` and `scripts/`
plus the manifest at its root (extract it over the game root, after §2):
`build/mod/t6-savequit-drop-in.zip`, 167203 bytes,
`572c754a7271633f952cc5b67e47ebbcb0e4655c1f9d00ac019e50c13edfb5d6`. The
manifest, not the ZIP hash, is the authority: it is what covers the files that
land in the game root, and the archive itself is written with fixed 1980-01-01
timestamps, so regenerating it on the same tree reproduces the same bytes.

**What is reproducible, and how far.** The values above have no provenance
older than this repo: commits cited by earlier versions of this file
(`0d2c7df` and the handoff's `4b500ef`, `ef45d97`, `6c8cf2e`) are
not in the squashed history, so only a rebuild can vouch for them.

- The ten per-file fingerprints of the table are the contract: anyone can
  rebuild `main` and compare (`--check`), and `sha256sum -c MANIFEST.sha256`
  verifies the seven drop-in files (the cfg and the six scripts) on the device.
- `MANIFEST.sha256` and `mod.iwd.entries.sha256` are derived from those bytes
  only (hashes, sizes, CRC-32), so they follow the files.
- The ZIP hash depends in addition on the deflate output of the Python/zlib
  that runs `regen_install_bundle.py`. Measured 2026-11-16 on this host: two
  full rebuilds + regenerations gave the same `mod.iwd`, entries digest and ZIP
  bytes. **Unverified** on another host or zlib version: treat the ZIP hash as
  a transfer check for a given build, never as the install's proof.

## 2. Upgrade from an installer-managed install (do this first)

If `<BO2>/.savequit-install/manifest.json` exists, the loose-script installer
owns the script set and its snapshot. Do **not** paste over it:

- `install` refuses a package whose script list differs from the manifest
  (`package script set mismatch`);
- `uninstall` refuses once an installed script has changed or disappeared
  (`installed script changed or missing`).

So, with the game closed, from a folder that has `tools/install_savequit.py`:

```sh
python3 tools/install_savequit.py uninstall --target android --root /path/to/BO2
```

Then choose one route:

- **installer route** (keeps the manifest and the storage declarations
  managed): `python3 tools/install_savequit.py install --target android --root /path/to/BO2`
  with the new package;
- **drop-in route** (§3), now that no manifest owns `scripts/zm/`.

A profile that never ran the installer has no manifest: go straight to §3. The
declarations it would write are unchanged by this package.

A profile with no manifest and no declarations gets them from §0 on its first
launch, through `players/t6sq_declare.cfg`; until the device probe passes, the
installer is the proven way to write them.

## 3. Drop-in route (Android)

1. Close the game.
2. Delete our old loose files in `<BO2>/scripts/zm/`: `main.gsc`,
   `_savequit_*.gsc`, `zzz_sq_*.gsc`, and every `sq_*.gsc` of a previous
   bundle (a left-over `sq_transit.gsc` is still collected and takes a slot).
   Touch nothing else —
   `scripts/zm/reviveIconFIX.gsc`, `scripts/zm/zm_*/`, `mods/` and `usermaps/`
   are third party.
3. Copy the six files of `build/mod/scripts/zm/` into `<BO2>/scripts/zm/`,
   and `build/mod/players/t6sq_declare.cfg` into `<BO2>/players/` (a new file
   next to `config_zm.cfg`, which is never touched). Nothing goes into a map
   subfolder: one folder serves stock and custom maps.
4. Verify the bytes before launching, from the game root so the manifest's
   relative paths resolve:

   ```sh
   cd /path/to/BO2 && sha256sum -c /path/to/MANIFEST.sha256 --ignore-missing
   ```

   Seven `OK` (the cfg and the six scripts), no `FAILED`. `--ignore-missing`
   skips the three PC container lines. Measured on a copy of the package: six passes clean, and appending
   one byte to `sq_maps.gsc` turns that line into `FAILED`.

Keep `.savequit-install/` if it exists: uninstall and verify need that snapshot.

## 4. What must not be copied

`mod.ff`, `mod.iwd` and `mod.json` are Plutonium PC mod containers. Do not put
`mod.iwd` in `mods/` on the phone, and do not unzip it over the game root: its
`scripts/` tree is exactly what §3 copies, and a partial extract leaves the
loose set half replaced.

## 5. Log verification after the launch

`t6requiem_log.txt`, one map per line:

```sh
grep -E "autoexec script\(s\) found|more than 64|loaded C:\\\\t6zm\\\\scripts\\\\zm\\\\sq_" t6requiem_log.txt
```

Expected, with DLC5 active and 6 of the 64 slots used:

- `[mods] 25 autoexec script(s) found for zm / zm_transit` (29 on `zm_moon`) —
  six are ours, the rest is stock and DLC5;
- **no** `more than 64 scripts; ignoring`;
- six lines `[mods] loaded C:\t6zm\scripts\zm\sq_<name>.gsc as scripts/zm/sq_<name>`;
  exactly one of them says `(main yes, init yes)` — the `sq_runtime` line, the
  proof the fused entry file was read, not merely collected — while the five
  other `sq_*` lines say `(main no, init no)` by construction, since only
  `main.gsc`, fused at the head of `sq_runtime`, defines `main()` and `init()`;
- `[mods] loaded C:\t6zm\mods\DLC5\scripts\zm\zzz_protoround.gsc` (DLC5 maps),
  the third-party waiter the gate re-chain wraps.

In `games_mp.log`, on a DLC5 map: `sq_gate|rechained|1`. That line is the
in-game proof that the round gate is back on top of the round wait chain.

## 6. Reverting

Restore the old loose files from your backup and delete the six `sq_*.gsc` and
`players/t6sq_declare.cfg`, or re-run `install_savequit.py install` with the
previous package after an `uninstall`. The package adds files under
`scripts/zm/` and `players/` and overwrites none. The engine itself, not the
package, appends the declared `sq_*` keys to `players/config_zm.cfg` once the
first launch declared them (§0); they stay there after a revert and are inert
without the scripts.
