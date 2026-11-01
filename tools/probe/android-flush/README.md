# Android archived dvar flush probe

This lab probe writes one unique nonce after map entry and never restarts the
map. Run offline solo on an isolated profile. It measures disk visibility while
the process remains alive, not the safety of an immediate `map_restart(1)`.

1. Back up the device config, saves, existing loose script at the destination
   (if any), and logs. Stop the game before preparing the lab config. Record
   device, app version, active mod, package name and build hashes. For example:

   ```sh
   root=/sdcard/Emu/pluto_t6_full_game
   mkdir -p artifacts/android-flush-run
   adb pull "$root/players/config_zm.cfg" artifacts/android-flush-run/config-before.cfg
   tools/build_mod.sh --source tools/probe/android-flush --output build/android-flush --compile-gsc
   unzip -p build/android-flush/mod.iwd scripts/zm/zzz_sq_flush.gsc > build/android-flush/zzz_sq_flush.gsc
   sha256sum tools/probe/android-flush/zzz_sq_flush.gsc build/android-flush/zzz_sq_flush.gsc
   ```

2. Copy the backed-up config to a lab copy. Add `seta sq_diag_probe_nonce "<fresh-alphanumeric-nonce>"` and
   `seta sq_diag_probe_write ""` to the lab copy; verify both appear exactly
   once. These test-only declarations are not added to the production installer. Record the nonce and preserve the prepared config. Push the lab config
   and compiled loose script to `$root/players/config_zm.cfg` and
   `$root/scripts/zm/zzz_sq_flush.gsc`, respectively. Do not overwrite an
   existing script without backing it up. Capture the prepared config via ADB
   before launch and verify it contains the nonce only in the input key.
3. Start the app, enter one offline solo Zombies map, and keep the app and match
   running. Note its actual Android package and PID. Starting before map entry,
   poll approximately every five seconds, saving full config snapshots and a
   timestamp plus `adb shell pidof <package>` in each sample. For example,
   replace `PACKAGE` and run this bounded loop in the foreground:

   ```sh
   package=PACKAGE
   for n in $(seq 1 24); do
     date -u +%FT%TZ
     adb shell pidof "$package"
     adb shell cat "$root/players/config_zm.cfg" > "artifacts/android-flush-run/config-$n.cfg" || break
     date -u +%FT%TZ >> artifacts/android-flush-run/samples.log
     adb shell pidof "$package" >> artifacts/android-flush-run/samples.log
     grep 'sq_diag_probe_' "artifacts/android-flush-run/config-$n.cfg" >> artifacts/android-flush-run/samples.log
     sleep 5
   done
   ```

   Preserve the complete output, including failures and PID. A missing PID,
   failed ADB read, app exit, or a changed PID invalidates that sample as proof
   of a live-process flush. Correlate the first output nonce with the `SQFLUSH`
   before/after records and the last prior snapshot lacking it. `logprint`
   goes to the active match's `games_mp.log`, not necessarily the port log:
   capture that file and `$root/t6requiem_log.txt` as well as the config.
4. Only after live sampling, exit normally and capture the final config and both
   logs. Restore the backed-up config, saves and original loose script after
   stopping the app. Record any missing artifact or failed operation.

If the output nonce appears in a snapshot with the same live PID, the observed
write reached disk before process exit. If it appears only after exit, live
persistence was not observed within the sampling window; investigate timing and
exit behavior. If the script or logs are absent, the experiment is inconclusive.
Neither outcome establishes survival of an immediately adjacent restart: the
engine's flush may happen after the restart request. A separate bounded runtime
experiment with an independently established one-shot guard is required before
implementing a restart. If a safe guard cannot be established, manually reload
once and compare the artifacts; consider launcher relaunch or independently
durable state instead.
