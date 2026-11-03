# Android TranZit zombie discovery probe

Standalone destructive lab experiment, not part of the mod. At round >= 1 plus
2 seconds it logs every candidate from `getentarray("zombie", "classname")`,
`getentarray("zombie", "targetname")`, and `getaiarray("axis")`, including
available classname and targetname. It deletes the union of the first two
filters once, then logs all three counts and the round every second for 60
seconds. Axis actors are listed for discovery only, not deleted: their identity
as sleepers is not established. No unrestricted entity sweep is assumed safe.

## Build and run

1. Run `python3 tools/probe/android-zombie/test_declarations.py` and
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
4. Launch, allow round 1 to start and remain in the match at least 65 seconds
   after it starts. Capture video and the complete guest and match logs. Play
   normally as needed to finish the round; record kills and elapsed time. Do not
   infer normal round progression merely from a stationary round counter: a
   player may need to kill remaining or newly spawned zombies. After 60 samples,
   quit normally and collect the config and logs. Restore the backed-up files;
   remove only the newly installed script if no original existed.

`SQZOMBIE candidate` lines record initial identities; `SQZOMBIE sec=0` is
before deletion, `deleted` is the number of delete calls, and samples 1–60
are after it. The latest counts, round and second are mirrored in
`sq_zombie_class`, `sq_zombie_target`, `sq_zombie_actors`, `sq_zombie_round`
and `sq_zombie_seconds`; `sq_zombie_stage=finished` marks the completed loop.
`setdvar` persistence can lag: logs and process observations are independent
of the final config. A nonzero later count alone does not prove which entity
was recreated; compare identities, timings and player actions. A zero initial
count cannot establish the effect of deletion. If the two exact filters are
empty, the axis candidate classnames guide a separately designed follow-up;
absence from axis does not rule out other entities.

## Unverified

No device run is included. Sleeper identity, deletion effects, respawning and
normal round completion require the recorded Android run.
