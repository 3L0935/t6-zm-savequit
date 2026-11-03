# map_restart semantics probe (Android guest)

One launch answers two questions about `map_restart` (`0x791758` in
`research/evidence/guest-builtins.json`), which the delayed "new game" task
(`df713aa2`) was blocked on:

1. do archived dvars — the launch intent — survive a `map_restart` inside the
   same process, or does the restarted map read a stale or empty value?
2. does a refused `map_restart` return to the caller, so a script can record
   that it was refused instead of pretending it restarted?

## Why it is opt-in

The probe restarts the map. It is inert until `sq_restart_gate` is `arm`, and it
only writes its own lab dvars; no save slot, no world entity is touched.

## Protocol

1. Declare the lab keys once (they stay out of the production pool):

   ```
   python3 tools/install_save_keys.py --config players/config_zm.cfg --restart-probe
   ```

2. Arm the gate: `seta sq_restart_gate "arm"`.

3. Push the compiled script next to the other `zzz_sq_*.gsc` files:

   ```
   gsc-tool -m comp -g t6 -s pc zzz_sq_restart.gsc
   adb push compiled/t6/zzz_sq_restart.gsc /sdcard/Emu/pluto_t6_full_game/scripts/zm/
   ```

4. Launch the map, let **round 1 actually start** (the probe waits for it, so
   the startup panel and the held round gate are settled), then play ~5 s.

5. Quit the game and read the keys from `players/config_zm.cfg`.

## Reading the result

| Keys | Meaning |
|---|---|
| `sq_restart_probe = ran` | the probe reached its post-round point |
| `sq_restart_round_before` | round number at the moment of the call |
| `sq_restart_marker = done` | a **second** instance ran: the restart happened and its own script re-initialised |
| `sq_restart_after = 1` | the post-restart instance recorded itself |
| `sq_restart_intent` | what `sq_intent` read **after** the restart: the survival answer |
| `sq_restart_after = refused` | `map_restart()` returned without restarting: the engine refused and the script continued |

`sq_restart_intent = "resume"` after the restart means the intent dvar survived
in memory; empty means it did not, and a relaunch-only route stays mandatory.
`marker` stuck on `written` with no `after` means the restart neither happened
nor returned: the process died, which is its own answer.

## Limits

One process, one map, solo Zombies. Nothing here proves that the *save slot*
survives a restart (the probe never writes one), nor anything on PC. A refusal
proves only that this call site was refused, not every call site.
