# Android Nuketown census

Standalone read-only observation, opt-in at level init. It writes only lab
`seta` dvars, never game state. No deployment or device run was performed by
this task. The candidate names come from the **PC x86** stock source
`artifacts/map-compatibility/source/zm_nuked_patch/maps/mp/zm_nuked_perks.gsc`
(lines 333–354); their Android availability is an experiment, not a fact.
The four vending targetnames and the model reached through a
`specialty_weapupgrade` trigger are surveyed. This is not a census of every
entity or a proof that no other machine exists.

## Protocol (operator)

1. Stop the Android app. Back up its `players/config_zm.cfg` and pull a local
   copy. Declare and reset on that copy before **every** run:

   ```sh
   python3 tools/install_save_keys.py --config config_zm.cfg --nuketown-probe
   python3 tools/install_save_keys.py --config config_zm.cfg --nuketown-reset
   ```

   Reset refuses without changing the file if any declaration is missing; it
   clears the arm key and all 64 event slots, and stamps a fresh UTC token.
2. Change `seta sq_nk_gate ""` to `seta sq_nk_gate "arm"`, then push the
   config back while the app remains stopped. Compile and deploy the loose
   script (the compiler emits `compiled/t6/zzz_sq_nuketown.gsc`):

   ```sh
   gsc-tool -m comp -g t6 -s pc tools/probe/android-nuketown/zzz_sq_nuketown.gsc
   adb push compiled/t6/zzz_sq_nuketown.gsc /sdcard/Emu/pluto_t6_full_game/scripts/zm/zzz_sq_nuketown.gsc
   adb push config_zm.cfg /sdcard/Emu/pluto_t6_full_game/players/config_zm.cfg
   ```

3. Cold launch solo Nuketown. Record video and rounds throughout the session,
   including the mushroom cloud and machine arrivals. After the last desired
   arrival, quit and pull `players/config_zm.cfg`. Keep it with the video and
   token. Remove the probe and restore the backup while the app is stopped.
4. Reject results unless `sq_nk_probe_run` equals the nonempty `sq_nk_run`,
   `sq_nk_repeat` is empty, and `sq_nk_ticks` is positive. Check that retained
   event sequence numbers are consecutive up to `sq_nk_events`. With more than
   64 events, earlier events were overwritten: pull periodically during the
   session if complete history is required. A mismatch, missing slot, truncated
   value, or interrupted write makes the affected history inconclusive.

## Reading the keys

- `sq_nk_gate` arms; `sq_nk_run` is the reset token; `sq_nk_probe_run` is the
  copied token. `sq_nk_repeat=1` flags a missing token or stale results.
- `sq_nk_mapname`, `sq_nk_ui_gametype`, `sq_nk_location`, `sq_nk_gametype`
  copy the corresponding launch dvars. `sq_nk_level_mode` and `sq_nk_script`
  copy the level fields only when defined at init. Empty is inconclusive.
- `sq_nk_ticks` counts completed passes, `sq_nk_count` is the candidate count
  at the latest pass, and `sq_nk_events` counts all changes since launch.
  Sampling continues until the level ends, with `wait 0.05` between passes;
  actual timing depends on the engine. No terminal completion marker exists.
- `sq_nk_event_0` through `_63` form a ring indexed by `(sequence - 1) % 64`.
  Each record is `sequence|gettime|appear/change/disappear|fields`; a change
  contains old and new fields separated by `>`. Fields are
  `targetname|classname|model|origin|original_pos`, `?` means undefined.
  Initial candidates generate appearance events. Duplicate queries for the
  same entity are deduplicated. Sequence numbers expose overwritten history;
  count and event writes are separate and a live pull can see an incomplete
  update. Timestamps are level-relative game milliseconds.
- Records report observed fields, not a proven availability or landed flag.
  Correlate identity and position changes with the video to investigate the
  two product states, unavailable and landed. No change does not prove that
  a machine is unavailable, and missing candidates do not prove absence.

## Unverified

Android loading, dvar capacity, runtime field availability, entity selection,
archival and the correlation of coordinates with machine arrival require the
operator's device run. Compilation and offline tests do not establish these.
