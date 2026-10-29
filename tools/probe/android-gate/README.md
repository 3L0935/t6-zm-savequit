# Android initial round gate probe

Run only in offline solo. This deliberately changes the first round to 10.
Build without installing dependencies:

```sh
tools/build_mod.sh --source tools/probe/android-gate --output build/android-gate --compile-gsc
unzip -p build/android-gate/mod.iwd scripts/zm/zzz_sq_gate.gsc > build/android-gate/zzz_sq_gate.gsc
adb push build/android-gate/zzz_sq_gate.gsc /sdcard/Emu/pluto_t6_full_game/scripts/zm/zzz_sq_gate.gsc
```

Back up players/config_zm.cfg before running; existing other probes can modify
archived keys. Do not install this script over an existing file without backup.
Launch T6Requiem, Zombies, Solo Play, Green Run, Town, Survival, Start Match.
Use Original difficulty and starting round 1. Keep the existing callback chained.
Observe the black screen during the callback, then the round-10 tally.
Read `SQGATE` from `<root>/mods/<active-mod>/games_mp.log` (or the unmodded
match log). `logprint` writes there, not to `t6requiem_log.txt` guest lines.
The latter still records loading/errors and must be captured separately.

The callback holds for 20 seconds **after** the previous callback returns.
`zombie_total_set` observes remaining budget after notification scheduling, so a
spawn may already have decremented it. This is not a total-kills measurement.
No speed correction is applied: the experiment tests what setting only the
round number does. No gametype setting is changed and no flag is cleared.

After collecting logs/screenshots, stop the app and remove only the new
`zzz_sq_gate.gsc`; restore the backed-up config if unrelated probes changed it.
See research/round-gate-android.md for bounded conclusions.
