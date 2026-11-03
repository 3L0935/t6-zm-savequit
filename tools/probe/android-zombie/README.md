# Android TranZit zombie discovery probe

Standalone destructive lab experiment, not part of the mod. At round >= 1 plus
2 seconds it logs candidates from the two exact `zombie` entity filters and
`getaiarray("axis")`. It waits for an operator to select an observed actor
classname, then deletes the union of the exact filters and axis actors with that
classname. It samples all counts and the round every second for 60 seconds.
The selector is frozen at deletion; other axis actors are never selected by it.
Android evidence: `research/evidence/guest-server-builtins.tsv` identifies
`getaiarray` as `Scr_GetAIArray()` at `0x4cf0bc`; the Android Town run in
`research/round-gate-android.md` recorded three axis actors after round start.
Neither observation identifies TranZit sleepers.

## Build and run

1. Run `python3 tools/probe/android-zombie/test_declarations.py`,
   `node tools/probe/android-zombie/test_selection.js`, and
   `tools/build_mod.sh --source tools/probe/android-zombie --output build/android-zombie --compile-gsc`.
   Extract `scripts/zm/zzz_sq_zombie.gsc` from `build/android-zombie/mod.iwd`.
2. Stop the app, back up the config, saves, logs and any existing script at
   the destination. Use an isolated lab profile and stock TranZit offline solo,
   with the production mod and other probes disabled. Record device, APK/guest
   version, map, time and process identity.
3. On a copy of `players/config_zm.cfg`, run
   `python3 tools/install_save_keys.py --config <lab-copy> --zombie-probe`
   and repeat with `--verify`. Clear all `sq_zombie_*` values and set
   `sq_zombie_gate` to `arm`. Push that config and the compiled script to the
   corresponding config and `scripts/zm/` paths on the device.
4. Launch and wait for `sq_zombie_stage=select`. Inspect the live guest log's
   `SQZOMBIE candidate filter=axis` entries and independently identify a sleeper
   classname in the scene; a shared classname can include other actors, so do
   not arm it without that identification. Through the device's live dvar
   control set `sq_zombie_filter` to that exact classname, then set
   `sq_zombie_gate` to `delete`. Use `none` for the two exact filters alone;
   an empty filter aborts. Setting the gate to anything else cancels. If live
   dvar control or positive identification is unavailable, leave it waiting:
   no deletion experiment can be claimed. The initial list is a snapshot; the
   selected candidates are listed again immediately before deletion.
5. Remain in the match at least 60 seconds after deletion. Capture video and the complete guest and match logs. Play
   normally as needed to finish the round; record kills and elapsed time. Do not
   infer normal round progression merely from a stationary round counter: a
   player may need to kill remaining or newly spawned zombies. After 60 samples,
   quit normally and collect the config and logs. Restore the backed-up files;
   remove only the newly installed script if no original existed.

`SQZOMBIE candidate` lines record initial identities; `SQZOMBIE sec=0` is
before deletion, `deleted` is the number of delete calls, and samples 1–60
are after it. The latest counts, round and second are mirrored in
`sq_zombie_class`, `sq_zombie_target`, `sq_zombie_actors`, `sq_zombie_selected`, `sq_zombie_round`
and `sq_zombie_seconds`; `sq_zombie_stage=finished` marks the completed loop.
`setdvar` persistence can lag: logs and process observations are independent
of the final config. A nonzero later count alone does not prove which entity
was recreated; compare identities, timings and player actions. A zero initial
count cannot establish the effect of deletion. If the two exact filters are empty, the selected axis classname can still be
deleted and sampled. Absence from axis does not rule out other entities.

## Unverified

No device run is included. Sleeper identity, live dvar control, deletion
invalidating overlapping references, respawning and normal round completion
require the recorded Android run.
