# Quick Revive counters: source finding and runtime probe

Owner: forge, task 69365010-e82f-4c4e-aa17-38ba3c7398c7. Verified static
PC x86 findings, 2026-11-01. **The save/reload hole remains OPEN. Android
acceptance must not treat this task as a fix.** No production save field or
restore logic changed. No game/profile write or runtime launch was performed.

## Re-extraction and evidence

Ran, without installing dependencies:

```sh
python3 tools/gsc_sources.py \
  --unlinker /home/elo/.local/share/t6-savequit/tools/oat/Unlinker \
  --gsc-tool /home/elo/.local/share/t6-savequit/tools/gsc/gsc-tool \
  --output artifacts/quick-revive-sources
```

Result: 209 scripts, zero errors; all input hashes unchanged. Committed
`evidence/quick-revive/source-identity.json` records tool/fastfile digests,
three script bytecode/source/assembly digests and export offsets. Decompiled
game sources remain ignored, not redistributed. Paths below are relative to
`artifacts/quick-revive-sources/source/patch_zm/maps/mp/zombies/`; paired raw
and assembly bodies are under `raw/patch_zm/` and `assembly/patch_zm/`.
All offsets below are raw PC script file offsets, not Android addresses.

| Source / symbol / offset | Verified meaning |
| --- | --- |
| `_zm.gsc:onallplayersready`, `0x8c8c`, lines 324-330 | Solo initialization sets `level.solo_lives_given = 0`, each `player.lives = 0`. |
| `_zm_perks.gsc:give_perk`, `0x865c`, lines 2017-2032 | For solo Quick Revive, sets `self.lives = 1`; initializes/increments `level.solo_lives_given`, except a defined `level.solo_game_free_player_quickrevive` is cleared instead of incrementing. At >=3 sets `solo_revive`; threads machine-trigger handling. `bought=0` does not bypass this block. |
| `_zm.gsc:wait_and_revive`, `0x10828`, lines 4381-4383 | Calls stock auto-revive, then decrements `self.lives`. |
| `_zm_laststand.gsc:auto_revive`, `0x3394`, lines 987-994; `remote_revive`, `0x34d0`, line 1030 | Increments `reviver.revives` and revive stats. This is a revive statistic, not the remaining solo allowance. |
| `_zm_perks.gsc:solo_revive_buy_trigger_move_trigger`, `0x8534`, lines 1942-1955 | At quota >=3 disables the trigger and invokes optional expiry callback; otherwise waits for `self.lives` to reach zero before revealing trigger to player. |
| `_zm_perks.gsc:revive_solo_fx`, `0x6a1c`, lines 1158 onward | Waits for `solo_revive` then executes machine expiry effects/callback. |
| `_zm_perks.gsc:perk_think`, `0x8b18`, lines 2160-2177 | Solo Quick Revive bypasses perk retention and is removed after the down/death notification. |
| `_zm_perks.gsc:lose_random_perk`, `0x9680`, lines 2570-2571 | Losing solo Quick Revive also decrements lives: granted quota is not synonymous with self-revives consumed. |

`_zm_perks.gsc:reenable_quickrevive` (0xaa00, lines 3243-3252) also
increments both quota and lives for an already-held perk. Power/resume
interactions therefore need observation, rather than assuming purchases are
the only writer.

The installed core therefore has **two distinct script-visible counters**:
current lives on the player, and granted quota on level. The latter is not an
opaque native-only API. A single player field restore is insufficient. The
quota counts grants, not strictly deaths; a free-grant exception also exists.

For ordinary paid grants only, the static sequence is (given,lives): fresh
(0,0), first grant (1,1), first revive (1,0), second grant (2,1), second revive
(2,0), third grant (3,1), third revive (3,0). Remaining paid purchases are
`max(0,3-given)`; the held life is separate. This sequence is a source-derived
expectation, not a measured runtime trace.

## Why no partial fix

`mod/_savequit_capture.gsc:perk_ids` records only perk ids;
`mod/_savequit_restore.gsc:restore_perks` calls `give_perk(id,0)`. In a fresh
world that call grants one life and counts a new grant. Reinstating only
`player.lives` loses the historical quota. Reinstating the level counter only
after giving the perk also misses the >=3 machine-expiration branch and its
threaded trigger handling. Manually setting a flag would conceal the missing
stock lifecycle and is deliberately not implemented.

The brief's player-only and internal-API alternatives do not fully describe
this result: the quota is directly accessible on `level`, with stock side
effects. This research/probe deliverable establishes that third case before
changing the schema. A later fix must preserve both values, account for the
free-grant path, and replay stock quota exhaustion without core map semantics.
Offline arithmetic alone cannot prove those machine side effects.

## Probe and exact commands

`tools/probe/quick-revive/zzz_sq_quick_revive.gsc` reads counters/perk/flag,
logs changes through the existing `logprint` match-log channel and
`_savequit_diag::note` ring (when runtime is installed). It never uses a
screen/developer print, grants perks, changes flags, captures saves, hooks
round functions or drives input. Polling is bounded to 3600 x 0.25 seconds;
pause can extend wall-clock duration and transitions shorter than 250 ms can
be missed. It terminates on `end_game`. Undefined values remain explicit.

Build alongside the real mod, keeping all includes and runtime diagnostics:

```sh
mkdir -p build/quick-revive-source
cp mod/*.gsc build/quick-revive-source/
cp tools/probe/quick-revive/zzz_sq_quick_revive.gsc build/quick-revive-source/
timeout 600 tools/build_mod.sh --source build/quick-revive-source \
  --output build/quick-revive-lab --compile-gsc
unzip -t build/quick-revive-lab/mod.iwd
```

Only in an explicitly planned lab run, after backing up the lab profile/mod:

```sh
tools/deploy_mod.sh --build build/quick-revive-lab \
  --destination "$LAB_T6_STORAGE/mods/sq_quick_revive" # dry run
# Actual planned PC lab deployment adds: --write --allow-storage-write
rg 'SQQR' "$LAB_T6_STORAGE/mods/sq_quick_revive/games_mp.log"
```

### Android: loose observer only, not a save/restart test

`round-gate-android.md` proves loading a **single loose compiled script**;
its README does not install an IWD or the full Save & Quit runtime. The PC
package above is not an Android deployment recipe. No verified full-runtime
Android deployment procedure is supplied by this investigation. Experiment 3's
save/restart portion is **blocked** until that separate deployment has been
verified with runtime startup/save/resume logs and a complete artifact manifest.
Do not run the save/restart matrix by installing only this observer.

The following planned procedure installs only the observer and its diagnostic
library, using the loose-script route witnessed in `round-gate-android.md`
(Reproduction and Artifact verification). This exact two-script combination
has not been run on Android. With no runtime, `diag::note` returns silently;
`logprint` remains the observation channel. It can test counter lifecycle only.
Use an offline lab profile with active mod `probe-android`, as in that witness;
stop if the expected paths below are absent. Do not change the active mod or
install the full runtime as part of this procedure.

Build a separate observer-only package (the IWD is an extraction container,
never pushed to the phone):

```sh
mkdir -p build/quick-revive-observer-source
cp mod/_savequit_diag.gsc build/quick-revive-observer-source/
cp tools/probe/quick-revive/zzz_sq_quick_revive.gsc build/quick-revive-observer-source/
timeout 600 tools/build_mod.sh --source build/quick-revive-observer-source \
  --output build/quick-revive-observer --compile-gsc
for name in _savequit_diag zzz_sq_quick_revive; do
  unzip -p build/quick-revive-observer/mod.iwd "scripts/zm/$name.gsc" \
    > "build/quick-revive-observer/$name.gsc"
  test -s "build/quick-revive-observer/$name.gsc" || exit 1
done
```

Run these commands in one Bash session, with exactly one authorized lab device
connected. Back up both overwritten scripts (including absence), the entire
players directory, and existing logs before any push. The unique local backup
is under ignored `artifacts/`; retain it until restoration is checked.

```sh
set -euo pipefail
qr_root=/sdcard/Emu/pluto_t6_full_game
mkdir -p artifacts
qr_backup=$(mktemp -d "$PWD/artifacts/qr-android-XXXXXXXX")
adb shell am force-stop com.t6requiem.bo2arm
adb shell test -d "$qr_root/scripts/zm"
adb shell test -d "$qr_root/players"
adb shell test -f "$qr_root/mods/probe-android/games_mp.log"
adb pull "$qr_root/players" "$qr_backup/players"
adb pull "$qr_root/mods/probe-android/games_mp.log" "$qr_backup/match-before.log"
for name in _savequit_diag zzz_sq_quick_revive; do
  if adb shell test -e "$qr_root/scripts/zm/$name.gsc"; then
    adb pull "$qr_root/scripts/zm/$name.gsc" "$qr_backup/$name.gsc"
  else
    touch "$qr_backup/$name.absent"
  fi
done
# Inventory the port log instead of assuming its location.
adb shell find "$qr_root" -name t6requiem_log.txt > "$qr_backup/port-log-paths.txt"
# If empty, locate the port log in the lab before deployment; do not proceed.
test -s "$qr_backup/port-log-paths.txt"
for name in _savequit_diag zzz_sq_quick_revive; do
  adb push "build/quick-revive-observer/$name.gsc" "$qr_root/scripts/zm/$name.gsc"
done
adb shell dumpsys display | grep -E 'uniqueId|mState='
# Require the internal display ON before capture/input. Launch manually:
adb shell am start -n com.t6requiem.bo2arm/org.wiiucoop.bo2android.MenuActivity
```

Perform only experiment 1's purchase/down/revive sequence on Android. Before
cleanup, collect the full logs, including startup/errors, not just markers:

```sh
adb shell am force-stop com.t6requiem.bo2arm
adb pull "$qr_root/mods/probe-android/games_mp.log" "$qr_backup/match-after.log"
while IFS= read -r port_log; do
  port_log=${port_log%$'\r'}
  adb pull "$port_log" "$qr_backup/port-log-$(printf '%s' "$port_log" | sha256sum | cut -c1-12).txt"
done < "$qr_backup/port-log-paths.txt"
rg SQQR "$qr_backup/match-after.log" > "$qr_backup/markers.log" || true
```

Cleanup is required even after an unsuccessful launch. Restore each original
script or remove it if originally absent. Redeploying an IWD cannot remove a
loose observer. No other probe is removed. This observer writes no config;
retain the players backup for recovery if pre-existing lab scripts changed it.
Do not blindly replace the players directory, which may contain unrelated saves.

```sh
for name in _savequit_diag zzz_sq_quick_revive; do
  if test -f "$qr_backup/$name.absent"; then
    adb shell rm "$qr_root/scripts/zm/$name.gsc"
    ! adb shell test -e "$qr_root/scripts/zm/$name.gsc"
  else
    adb push "$qr_backup/$name.gsc" "$qr_root/scripts/zm/$name.gsc"
    adb pull "$qr_root/scripts/zm/$name.gsc" "$qr_backup/$name.restored"
    cmp "$qr_backup/$name.gsc" "$qr_backup/$name.restored"
  fi
done
```

The only deployed artifacts are those two loose scripts; both are accounted
for above. Logs are retained as evidence. Before another experiment, compare
`players` to the backup and restore any changed lab config from that backup
with the app stopped, recording each restored path. Full-runtime deployment,
its config-write restoration manifest, and save/restart validation remain
separate prerequisites, not achievements of this observer-only runbook.

## Unverified

- Android execution of these exact counter/expiry paths, map overrides, free
  grants and paused-perk paths. No PC runtime counter trace was collected here.
- A correct replay ordering for the >=3 exhaustion branch and existing threads.
- Whether every supported custom map follows the installed core quota policy.

Next three experiments, in order:

1. PC solo Town, observer only: record fresh state, each of three purchases,
   each down and completed auto-revive; test fourth purchase refusal. Repeat
   without held Quick Revive to distinguish quota from perk ownership. Archive
   log, map/build identities and timestamps; compare with the expected sequence.
2. PC isolated save/restart test after zero, one and two used revives, each with
   a freshly held Quick Revive, plus exhausted third revive without the perk.
   Record immediately before save and after resume, then exhaust remaining
   purchases. Compare to uninterrupted control. Also inspect/observe the free
   grant and perk-power resume paths before designing stock-call replay ordering.
3. Android: run the observer-only lifecycle control above first. Repeat the
   save/restart matrix only after the separate full-runtime deployment gate
   above is verified. First check internal display is ON
   (`adb shell dumpsys display | grep -E 'uniqueId|mState='`). Archive SQQR
   logs plus purchase-refusal/last-revive video. After a future schema fix,
   repeat multiple reload cycles: neither current life nor future purchase
   allowance may increase. Until this passes the hole is not closed.
