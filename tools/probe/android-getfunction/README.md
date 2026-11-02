# Android guest getfunction probe

Preparation only. No runtime result is claimed. Run these independent trials on
stock Green Run / TranZit in offline solo, with the production mod and other
probe scripts disabled. Do not deploy to another map: the positive control and
hook are specific to TranZit. No hook is installed, invoked or changed. Only
`sq_gf_*` dvars are written; no save pool key is written by this script.

## Capability guard and build

Before loading the script, verify the actual guest ELF hash against the audited
build and verify the server registration of `getfunction` in
`research/evidence/guest-pluto-builtins.json` (server handler `0x90b8dc`, two
arguments). If the build differs, or registration cannot be established, STOP:
do not load this script. A GSC conditional cannot be assumed to protect against
an unresolved builtin at script link time. The runtime `sq_gf_enable` gate is
an additional operator interlock, not a builtin-existence detector. Set it only
after this external check. Registration itself does not prove runtime behavior.

```sh
tools/build_mod.sh --source tools/probe/android-getfunction --output build/android-getfunction --compile-gsc
unzip -p build/android-getfunction/mod.iwd scripts/zm/zzz_sq_getfunction.gsc > build/android-getfunction/zzz_sq_getfunction.gsc
sha256sum tools/probe/android-getfunction/zzz_sq_getfunction.gsc build/android-getfunction/zzz_sq_getfunction.gsc
```

## Device protocol

1. Record guest ELF hash, APK/version, device, actual package, map/mode and UTC
   times. Back up the config, saves, logs and any existing loose script at the
   destination. Stop the app. Use an isolated lab profile. Set
   `root=/sdcard/Emu/pluto_t6_full_game`; adjust only if its actual path differs.
2. Pull `players/config_zm.cfg` to a lab copy, then run
   `tools/install_save_keys.py --config <lab-copy> --getfunction-probe` and
   `tools/install_save_keys.py --config <lab-copy> --getfunction-probe --verify`.
   This opt-in mode declares only the probe keys, not the save pool. Confirm
   each `sq_gf_*` appears exactly once. Set `sq_gf_enable` to
   `guest-table-verified` after the capability check. Set `sq_gf_case` to the
   one trial being run; clear every other `sq_gf_*` key before each trial.
   Save the prepared config and its hash; push it and the compiled script to
   `$root/players/config_zm.cfg` and `$root/scripts/zm/zzz_sq_getfunction.gsc`.
3. Run `stock`, `equal`, `hook`, `module`, and `function` as separate launches,
   in that order, resetting the lab config between launches. Before attempting
   the two negative trials, require a defined stock result on this same build
   and map; otherwise stop and investigate path, load state and argument order.
   For each launch record the process PID, screen/video, guest log
   `$root/t6requiem_log.txt`, match log and config snapshots while alive and
   after normal exit. The probe runs five seconds after init. If the app exits,
   record PID loss, Android logcat and timestamp; do not infer a crash solely
   from an empty dvar. Correlate the process and logs with the trial. Never
   treat a stale config as this run: compare with the cleared prepared config.
4. Stop the app after each trial before replacing config. On completion restore
   the original config, saves and original loose script, or remove only the
   newly installed script if none existed. Preserve all observations separately.

`setdvar` persistence is asynchronous: a missing `started_*` or `returned_*`
marker in a disk snapshot does not prove execution did not reach it. Record
logs, screen and process survival independently. An app crash can lose even
recent writes; a script error may terminate only its thread. `returned_*`
shows the complete trial reached its final write only if the fresh marker is
observed; it does not establish silence. Inspect logs for errors.

## Results

Values are stringified GSC booleans (`0`/`1`); blank means not observed, not
false. `sq_gf_stage` is `started_<case>`, `returned_<case>`, or `invalid_case`.
Each remaining key holds `isdefined` or the comparison result:

| Case | Keys | Interpretation |
| --- | --- | --- |
| stock | `sq_gf_stock` | Defined resolution of the stock completion export; 0 is not a valid positive control. |
| module | `sq_gf_missing_module` | Definedness after a missing-module call returns. |
| function | `sq_gf_missing_function` | Definedness after a missing export in the confirmed loaded module returns. |
| equal | `sq_gf_first`, `sq_gf_second`, `sq_gf_equal`, `sq_gf_unequal` | Definedness of both lookups and `==`/`!=`; compare only when both are 1. |
| hook | `sq_gf_hook`, `sq_gf_hook_resolved`, `sq_gf_hook_equal`, `sq_gf_hook_unequal` | Hook present, resolved export present, then comparisons; absent hook is inconclusive. |

A returned negative call with 0 and no error in complete logs supports silent
undefined for that specific input; a logged error with process survival is a
nonfatal error, and a correlated process crash is a crash. A terminated thread
without an explanatory log remains inconclusive. `equal=1`, `unequal=0` with
both values defined demonstrates equality for these two lookups within this
run. Hook equality additionally depends on stock hook identity; a mismatch does
not establish that pointer equality is broken. Neither comparison proves
stability across process restarts or arbitrary exports.

## Unverified

Three remaining questions require device observations: (1) behavior for a
missing module, (2) behavior for a missing export in a loaded module, and
(3) exact equality for repeated lookups and the installed hook. The probe also
cannot establish that `getfunction` exists on an unaudited guest. No contract
prerequisite is lifted until the recorded runs establish the required behavior.
