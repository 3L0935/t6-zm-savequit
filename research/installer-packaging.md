# Installer packaging evidence

Owner: forge, task ae6e2c8a-b967-4495-8230-d3dd9afd698f, 2026-10-29.
Scope: filesystem packaging only; no new engine claims.

## Produced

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

## Copied real configuration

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
Android script findings, and `android-port.md` (CL_UserConfigName at 0x1020384,
Android aarch64 guest). This task does not independently revalidate the loader.

## Unverified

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

## Verification results

- `timeout 600 python3 tools/test_install_savequit.py`: 17 tests pass.
- `timeout 600 tools/test_roundtrip`: 28 tests pass.
- `timeout 600 bash tools/test_build_mod.sh`: fail-closed build checks pass.
- `bash tools/build_mod.sh --compile-gsc`: exit 0; compiled IWD SHA-256
  `8de336e438011b87ba41c60d2e18a7b8244a81f757dd48a5df22258625e32922`.
- `git diff --check`: no whitespace errors.

## Iteration 2 review corrections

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

## Iteration 3 review corrections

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
