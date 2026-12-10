# Android map identity probe

A map-independent, opt-in observation of launch identity, sampled at script
init and again immediately after the first `start_of_round` notification, only
if `level.round_number` is 1. It does not alter game state or print to the game
console. It writes only archived `sq_mi_*` lab dvars, outside the save pool.
The round event is an observation after spawning starts (PC x86 evidence:
`research/gsc-sources.md` (part A), round lifecycle); it is not a pre-spawn hook.

## Operator protocol

1. Stop the app; back up and pull `players/config_zm.cfg`. On that local copy,
   declare and reset before **each** run:

   ```sh
   python3 tools/probe/android-map-identity/configure.py declare --config config_zm.cfg
   python3 tools/probe/android-map-identity/configure.py reset --config config_zm.cfg
   ```

   Reset refuses missing declarations without writing; it clears the arm and all
   results and prints a fresh UTC token. Keep that token with the run. Edit the
   resulting line to `seta sq_mi_gate "arm"`. Push the config while stopped.
2. Compile and deploy the loose script using the established lab procedure:

   ```sh
   gsc-tool -m comp -g t6 -s pc tools/probe/android-map-identity/zzz_sq_map_identity.gsc
   adb push compiled/t6/zzz_sq_map_identity.gsc /sdcard/Emu/pluto_t6_full_game/scripts/zm/zzz_sq_map_identity.gsc
   adb push config_zm.cfg /sdcard/Emu/pluto_t6_full_game/players/config_zm.cfg
   ```

3. Cold launch one solo map, wait until round 1 begins, then quit the app and
   pull `players/config_zm.cfg`. Remove the loose script and restore the backup
   with the app stopped. Use a fresh reset and a new token for each map.
4. Reject the result unless the recorded token equals both `sq_mi_run` and
   `sq_mi_probe_run`, `sq_mi_repeat` is empty, `sq_mi_ticks` is positive and
   `sq_mi_round_done` is `1`. A second level without a reset sets `repeat` and
   invalidates the run. An absent round marker is incomplete, including when
   the first observed round is not 1. Inspect the device log for a script load
   error if there are no results. Empty observed values are inconclusive; they
   may represent an empty dvar or an undefined level field.

## Keys and interpretation

`gate` is the arm, `run` the reset token, `probe_run` its copy by the script,
`repeat` the stale-run refusal, `ticks` completed sampler iterations (one per
second of scheduled game time), and `round_done` marks the second snapshot
completed. All have the `sq_mi_` prefix. Each of the following has both
`sq_mi_init_` and `sq_mi_round_` forms:

| Suffix | Value observed at that instant |
| --- | --- |
| `mapname` | `mapname` dvar |
| `ui_gametype` | `ui_gametype` dvar |
| `location` | `ui_zm_mapstartlocation` dvar |
| `gametype` | `g_gametype` dvar |
| `level_mode` | `level.scr_zm_ui_gametype`, if defined |
| `script` | `level.script`, if defined; the level's script field |
| `group` | `level.scr_zm_gamemodegroup`, if defined |

Compare each init value with its round counterpart before interpreting the
launch tuple. For Die Rise, compare `mapname` / `ui_gametype` / `location`
with the PC x86 stock registration `zm_highrise` / `zclassic` / `rooftop`
(`research/die-rise.md` (part A), lines 29–33). Those are a comparison target,
not an assertion about what Android will return. This probe measures what the
fields contain; it does not establish that a script was loaded independently
of the value in `level.script`.

## Unverified

Device loading, event timing, level field availability, archive persistence and
actual Android tuples require the operator's run. Offline compilation and tests
do not establish them. No deployment or device run is performed by this task.
