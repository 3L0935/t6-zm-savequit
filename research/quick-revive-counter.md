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

Use the Android lab's existing compiled-IWD deployment procedure from
`round-gate-android.md`; archive its `t6requiem_log.txt` and match log, filtering
`SQQR`. The command above targets a declared lab storage directory, not the
production profile. Remove the probe by redeploying the production package
and restart the game after the lab. No new console/dvar command is required.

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
3. Repeat the same matrix on Android, first checking internal display is ON
   (`adb shell dumpsys display | grep -E 'uniqueId|mState='`). Archive SQQR
   logs plus purchase-refusal/last-revive video. After a future schema fix,
   repeat multiple reload cycles: neither current life nor future purchase
   allowance may increase. Until this passes the hole is not closed.
