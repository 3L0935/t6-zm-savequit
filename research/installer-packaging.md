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
- `tools/test_install_savequit.py`: eleven offline tests covering empty root,
  mixed real-world config bytes, exact repeat idempotence, player edits, runtime
  values, pre-existing scripts and upgrades, script tampering, missing keys,
  PC paths, write-error rollback, source/traversal/symlink rejection and ZIP use outside the repository.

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

- `timeout 600 python3 tools/test_install_savequit.py`: 11 tests pass.
- `timeout 600 tools/test_roundtrip`: 28 tests pass.
- `timeout 600 bash tools/test_build_mod.sh`: fail-closed build checks pass.
- `bash tools/build_mod.sh --compile-gsc`: exit 0; compiled IWD SHA-256
  `8de336e438011b87ba41c60d2e18a7b8244a81f757dd48a5df22258625e32922`.
- `git diff --check`: no whitespace errors.
