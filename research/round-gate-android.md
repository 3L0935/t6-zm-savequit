# Android round gate: Town runtime probe

2026-10-29, T6Requiem 2.1.0-beta, Samsung SM-F971B, package
`com.t6requiem.bo2arm`, offline solo Town/Survival, Original difficulty,
starting round 1, active mod `probe-android`. This is Android runtime evidence,
not an inference of parity from the PC x86 driver. The port is the Wii U-derived
aarch64 recompilation described in android-port.md.

## Verdict

The custom script reaches `flag_wait("start_zombie_round_logic")`. Waiting on
that flag does **not** hold its producer. A separate synchronous callback,
`level.initial_round_wait_func`, is installed early enough and holds the round
driver on this map. It is chained to the prior callback. Round 10 can be written
before first spawn health/budget calculation, but **after** initialization of
speed/delay. Merely writing `level.round_number` is therefore rejected as an
exact resume implementation: HUD and health become round 10, speed/delay remain
round 1. This does not reject the callback-based design with saved scalar restore.
No claim of all-map acceptance or complete Save & Quit is made.

## Reproduction and safety

Source: `tools/probe/android-gate/zzz_sq_gate.gsc`; build/install steps in its
README. Build uses gsc-tool T6 PC bytecode format, consumed by this Android port.
Only the new loose script was pushed to
`/sdcard/Emu/pluto_t6_full_game/scripts/zm/zzz_sq_gate.gsc`.
The existing `zzz_sq_cap.gsc` and `zzz_sq_vis.gsc` were backed up and left in
place. The config was backed up before launch because these probes can write it.
No PC install or prefix was modified.

Exact navigation on the 2448x1848 internal display using `adb shell input tap`:
launch `com.t6requiem.bo2arm/org.wiiucoop.bo2android.MenuActivity`, tap Zombies
(1810,850), Solo Play (960,770), Green Run (1224,850), Town (1290,690),
Survival heading (1660,575), Start Match (260,250). Wait for each screen to
settle; early taps can be ignored. Clicking the Town picture toggles its zoom,
whereas clicking the Survival heading enters the lobby. Starting round stayed 1.
Two full app launches were tested. First build measured hold/HUD/health; second
added speed/delay and budget observations. The committed script is the second.

Capture with `adb shell screencap -p /sdcard/sqgate.png`, then `adb pull`.
On this connection `adb exec-out screencap -p` produced PNG bytes that PIL
could not decode; shell file + pull worked. Read both the port's
`t6requiem_log.txt` and `mods/probe-android/games_mp.log`.
`logprint` markers go to the latter, **not** the former's `guest:` lines.
The full logs and compiler outputs are retained locally under ignored
`artifacts/android-gate/`; committed excerpts contain the experiment markers.

After capture, the app was force-stopped, the new loose script removed, and
config restored. Phone and backup SHA-256 both:
`d4e6b0b69b3c798a3f9d3bdc8a3e740870c591efde52461b3de418a4d1997f11`.
Existing probes were not removed. No native patch or gametype-setting change.

## Measured sequence

See [markers.log](evidence/android-gate/markers.log), two sessions separated by
the second `installed t=0` marker. Times below are GSC milliseconds:

| Event | Measurement, both runs unless stated |
|---|---|
| Custom init | t=0, callback installed synchronously |
| Callback enters | t=2050, round=1, getgametypesetting("startRound")=1 |
| Startup flag wait returns | t=3850, while callback is still blocked |
| Chained callback + explicit wait finish | t=27450, axis actors=0 |
| Round assignment/release | round=10; second run speed=1, delay=2 |
| First start_of_round observed | t=35700, round=10, level.zombie_health=1045 |
| Budget notification observed, second run | remaining=32, speed=1, delay=2 |
| Five seconds later | 3 axis actors, first sampled actor.health=1045 |

The explicit wait is 20 seconds **after** any prior callback returns; it is not
an assertion that callback entry to release is exactly 20 seconds.
[hold.png](evidence/android-gate/hold.png) shows the held blackscreen and the
startup flag marker. [round10.png](evidence/android-gate/round10.png) shows the
round-10 tally after release. [budget-speed.png](evidence/android-gate/budget-speed.png)
shows round 10, health 1045, remaining budget 32, speed 1 and delay 2.

Budget interpretation is bounded: the listener runs after a notification and
may observe the first spawn decrement. It measures **remaining 32**, not total
33 kills. Comparison-only PC evidence: freshly re-extracted `_zm.gsc`, SHA-256
`eecd7660136b90c904ec25ae6dd4d01a1b96feb0e5aa1a497fe003d6e2e4f0ce`,
`round_spawning` lines 2919–2955 and `default_max_zombie_func` 2872–2893,
computes nominal solo round-10 budget 33 from defaults 24/6 versus round-1
budget 6. See resume-sequence.md for the assembly-backed PC findings.
The Android observation is consistent with that round-10 budget, but the exact
initial total has not been sampled synchronously before any decrement.

## Architectural consequence

Do not use `start_of_round` to restore before spawning: it is an observation
point here. Install and preserve the synchronous callback before it is called.
Holding the initial-round callback can also hold the intro blackscreen, so this
is not yet a usable interactive restore UI. The startup flag itself releases
independently; no interception of its timer producer was implemented.

Restoring round number alone does not recompute speed/delay, and does not change
`getgametypesetting("startRound")`. A real saved snapshot must restore its own
speed and delay before callback return. Actor health is proven directly; actor
movement velocity/animation was not measured. A native intervention is not
justified by this result.

## Unverified

1. Repeat with target round 1 as a control and instrument a synchronous wrapper
   of the existing `zombie_total_set_func` or spawner to capture exact budget
   before the first decrement. Success: distinguish 6 from 33 at the source.
2. Restore saved `zombie_move_speed` and `zombie_vars["zombie_spawn_delay"]`
   inside the held callback, then measure actor movement and spawn intervals
   against a naturally progressed round 10. Success: eliminate the proven
   speed=1/delay=2 discrepancy without changing the gametype setting.
3. Repeat on a DLC5/modded map and one different stock map, recording callback
   entry/release and overwrites. Success: preserve each map's callback and show
   no pre-release actor spawning. This Town result does not prove generic coverage.

Not established: setting the gametype setting before init_levelvars, retaining
the startup flag producer itself, exact progression equivalence, player/map
restore, Android acceptance of the full save/load feature.

## Artifact verification

[guest-excerpt.log](evidence/android-gate/guest-excerpt.log) records loading the
loose script with both main/init present. [hashes.txt](evidence/android-gate/hashes.txt)
identifies source, deployed bytecode and full local logs. Fresh verification:
`timeout 600 tools/build_mod.sh --source tools/probe/android-gate --output
build/android-gate-verified --compile-gsc` passed, zero OAT warnings/errors;
`git diff --check` passed. These checks validate compilation, not open runtime
questions. No extracted/decompiled game source or bytecode is committed.
