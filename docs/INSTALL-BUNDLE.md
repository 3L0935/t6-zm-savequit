# Installing the fused bundle (six `sq_*.gsc`)

This is the install procedure for the package produced by
`bash tools/build_mod.sh --compile-gsc` from `mod/bundles.json`: six compiled
scripts under `scripts/zm/` plus the `mod.ff` / `mod.iwd` / `mod.json`
containers. It supersedes `research/script-cap-fusion.md` §5 for the **upgrade
path** (finding M1: a live installer manifest cannot be overwritten by hand).

Android (BO2 root, `/sdcard/Emu/pluto_t6_full_game`) is the acceptance target;
PC (`storage/t6`, `raw/scripts/zm/`) is the development target. The same six
files are used on every map: the registry picks the map extension at runtime.

## 1. The package

Artifact directory: `build/mod/` (gitignored, rebuilt by `tools/build_mod.sh`).
The drop-in folder is `build/mod/scripts/`; that is the tree that goes into the
game root.

| file | bytes | sha256 |
|---|---|---|
| `scripts/zm/sq_runtime.gsc` | 37542 | `7a069397ccdeb7bfe4d1c2a94a2affa45750dbd3092ce6bea096b7dd3dd46cb2` |
| `scripts/zm/sq_storage.gsc` | 43478 | `fb220f0f014cbd97c81083c7f2b59cdb92ae5b67e0f402afefadbcc7dcf3c646` |
| `scripts/zm/sq_interface.gsc` | 35014 | `165d077ffb13059feaedaac1ec537851f322835621625dd27da0080dd6dd9639` |
| `scripts/zm/sq_restore.gsc` | 51168 | `81384155e654a8e1a5798337e9aece4a60d8d7adf08a0eda18e8347b91c17bb3` |
| `scripts/zm/sq_maps.gsc` | 141211 | `255d3bbbdd94b8d054548934fa1c448e6bfa4cdf0f1953390e3d8584410269ef` |
| `scripts/zm/sq_b2w.gsc` | 22917 | `be2b0553f2b5d904ec4345655f97b1088e7160fd0881dbefc76deb871a7138fb` |
| `mod.ff` | 192 | `c7261de15b6faa3cc40ccc00f3b335736070c7ee9e711e809d80509b423ee69d` |
| `mod.iwd` | 139762 | `677cfad7d55ede3a5247559165494059b68fc283508a992f7d3c6d67997aa17c` |
| `mod.json` | 201 | `0367b0f94d44800344e8d2166a44fd07754bac3102421e9bb75c326fca02e6da` |

The six files follow the map families (research/family-bundles.md): `sq_maps`
holds the stock BO2 extensions (TranZit and its buildables, Nuketown, Die
Rise), `sq_b2w` the converted third-party packages (waw2bo2 layer and the
DLC5 adapter, research/dlc5-adapter.md). These values were measured on main
`b9690f7` (2026-11-11). The previous layout shipped
`sq_transit.gsc` instead of `sq_b2w.gsc`; see §3 step 2.

Two manifests ship next to them, so the install is verifiable byte for byte
without a rebuild:

- `build/mod/MANIFEST.sha256` — plain `sha256sum` format (hash + relative
  path), covering the three containers and the six scripts; digest of the
  manifest file: `4f665bb514387f5372ff2fd6f777d7a39e6cb63aa3f275c2ef65b8efb7fd8fb4`.
- `build/mod/mod.iwd.entries.sha256` — one line per IWD entry (sha256, name,
  size, CRC) for reading, not for `sha256sum -c`; digest:
  `3674fd9ddb2421aa44bf7123bba902e90fd2e9e340105d9a2dacf02404dc11ee`.

Convenience wrapper for the transfer, same bytes as `scripts/` plus the
manifest at its root (extract it over the game root, after §2):
`build/mod/t6-savequit-drop-in.zip`, 140300 bytes,
`df80f7c63040a3ec14f05664d1c8ce235c33a2e88ce708d8a24c9f1304ee6630`. The
manifest, not the ZIP hash, is the authority: the ZIP stores file times.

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

## 3. Drop-in route (Android)

1. Close the game.
2. Delete our old loose files in `<BO2>/scripts/zm/`: `main.gsc`,
   `_savequit_*.gsc`, `zzz_sq_*.gsc`, and every `sq_*.gsc` of a previous
   bundle (a left-over `sq_transit.gsc` is still collected and takes a slot).
   Touch nothing else —
   `scripts/zm/reviveIconFIX.gsc`, `scripts/zm/zm_*/`, `mods/` and `usermaps/`
   are third party.
3. Copy the six files of `build/mod/scripts/zm/` into `<BO2>/scripts/zm/`.
   Nothing goes into a map subfolder: one folder serves stock and custom maps.
4. Verify the bytes before launching, from the game root so the manifest's
   relative paths resolve:

   ```sh
   cd /path/to/BO2 && sha256sum -c /path/to/MANIFEST.sha256 --ignore-missing
   ```

   Six `OK`, no `FAILED`. `--ignore-missing` skips the three PC container
   lines. Measured on a copy of the package: six passes clean, and appending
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

Restore the old loose files from your backup and delete the six `sq_*.gsc`, or
re-run `install_savequit.py install` with the previous package after an
`uninstall`. No game file outside `scripts/zm/` is touched by this package.
