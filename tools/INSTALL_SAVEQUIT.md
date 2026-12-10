# Loose-script installer

**Role:** fallback route. The default route is the drop-in of
`docs/INSTALL-BUNDLE.md` §0 (no Python, no config edit), which is in the build
but not yet run on a device (`research/release-packaging.md` (part A)); until the device
probe passes, this installer is the only proven way to write the declarations. It stays the fallback afterwards, for
a device where the one-time `exec t6sq_declare` does not work. Both routes write
the same `install_declarations()` set, and a profile this installer prepared
holds `sq_ready "1"`, so the drop-in route never re-declares over it.

Python 3 standard library only. Close the game before **every** operation.
This installs scripts alongside DLC5; it never selects or replaces the active
mod. The installed scripts chain the lifecycle hooks, provide the HUD provider
(map-start intent question and Saved Games list) and register the TranZit
restore adapter. Other maps have no adapter yet and refuse cleanly, and no PC or
Android runtime acceptance exists for this build: see `mod/README.md`.

The installed declarations are the 304 storage keys plus one readiness marker,
`sq_ready "1"`. The runtime stays inert without that marker, because `getdvar`
cannot tell an undeclared key from a declared empty one.

Build and install on PC (ROOT is Plutonium `storage/t6`). The installer accepts
compiled bytecode only and refuses a source package, so build with the default
format (`--source-gsc` would be rejected):

```sh
bash tools/build_mod.sh
python3 tools/install_savequit.py install --target pc --root /path/to/storage/t6
python3 tools/install_savequit.py verify --target pc --root /path/to/storage/t6
python3 tools/install_savequit.py uninstall --target pc --root /path/to/storage/t6
```

PC destinations are `raw/scripts/zm/` and `players/plutonium_zm.cfg`.
The PC root must already contain `players/` and `raw/`. The Android root must
already contain `zone/` and `sound/`. These directory markers catch missing,
mistyped and wrong-target paths; they do not authenticate a game installation.
Use `--allow-blank-root` only for a deliberate filesystem test, repeating it for
all operations on that test root.

Android destinations are `scripts/zm/` and `players/config_zm.cfg` under the BO2
root. Use `--config relative/path.cfg` for a deliberately selected alternative
profile; repeat it for verification and uninstall. Config paths must not overlap
installed scripts or the reserved `.savequit-install/` directory. Normalized
relative aliases are checked before any backup or deployment write.

Android ZIP route (no adb required):

```sh
python3 tools/install_savequit.py zip --output build/savequit-installer.zip
```

ZIP creation refuses existing output files and output aliases of the build
input. Choose a new output filename for each replacement package.

Transfer and extract the ZIP **outside** BO2 on the phone. In an environment
with Python 3 and access to the BO2 folder, run the following from the extracted
folder (for example in Termux, after granting access to shared storage):

```sh
python3 tools/install_savequit.py install --target android --root /path/to/BO2
python3 tools/install_savequit.py verify --target android --root /path/to/BO2
python3 tools/install_savequit.py uninstall --target android --root /path/to/BO2
```

The ZIP is an executable installer bundle, **not** an overlay to unzip over BO2:
a static config overlay would destroy player settings. It contains only compiled
project scripts, a frozen declaration list and the standalone Python installer.
The internal `mod.iwd` is a build container; do not copy it into the game's mods.
No OAT, gsc-tool, repository checkout or game files are required on the phone.

Installation prepends only missing `seta` declarations. Existing declarations,
values, lines, order, encoding and final console commands are retained byte for
byte. The declaration list comes from `savequit_contract.install_declarations()`
at packaging time (storage pool plus the `sq_ready` marker). A repeat
installation with identical inputs writes nothing.
Only compiled T6 PC-format GSC is accepted; source-only builds are refused.

Before changing files, the installer stores snapshots in
`ROOT/.savequit-install/backup-*/files.json` (base64 bytes; null means absent).
`manifest.json` tracks installed script hashes, original script contents and
initial ownership of every declared key and a reference to the first snapshot.
Keep this directory: verification and uninstall need that snapshot and manifest.
Manifests from the previous unversioned installer are refused: recover using
the old installer and retained snapshots before installing this version.
Installation can replace a same-named script, retaining its original bytes for
uninstall. Subsequent external script changes cause install/uninstall to refuse
before deployment. A package changing its script list requires uninstall first.

Uninstall restores original scripts and removes **only installer-added** archive
declarations, including values subsequently written by saves. This deletes saves
held in those keys. Pre-existing keys and unrelated player edits are retained. Initial ownership
survives reinstalls: a pre-existing key removed by the player and redeclared on
reinstall is still retained by uninstall. Its removed value is not recreated.
An originally absent config is removed only if nothing remains. Snapshots remain
for manual recovery; uninstall does not delete other files or empty directories.

On an ordinary write error, original files are restored. Installation is not a
crash-atomic multi-file transaction: after power loss or termination inspect the
latest snapshot before retrying. Do not run simultaneous installers or let the
game rewrite its configuration during installation. `verify` is read-only and
checks the selected package bytes, archive declarations, versioned manifest
schema, script paths/hashes, recovery bytes and initial key ownership against
the first snapshot;
it does not launch the game or prove runtime execution.

Tests: `timeout 600 python3 tools/test_install_savequit.py`.
Evidence and Android acceptance limits: [installer-packaging](../research/release-packaging.md#part-d-installer-packaging-evidence).
