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
   clears the arm key and all 360 sample keys, and stamps a fresh UTC token.
2. Change `seta sq_nk_gate ""` to `seta sq_nk_gate "arm"`, then push the
   config back while the app remains stopped. Compile and deploy the loose
   script (the compiler emits `compiled/t6/zzz_sq_nuketown.gsc`):

   ```sh
   gsc-tool -m comp -g t6 -s pc tools/probe/android-nuketown/zzz_sq_nuketown.gsc
   adb push compiled/t6/zzz_sq_nuketown.gsc /sdcard/Emu/pluto_t6_full_game/scripts/zm/zzz_sq_nuketown.gsc
   adb push config_zm.cfg /sdcard/Emu/pluto_t6_full_game/players/config_zm.cfg
   ```

3. Cold launch solo Nuketown, play for at least two minutes; record the screen
   and note the exact arrival times and round. One level per reset. After the
   sampler finishes, quit and pull `players/config_zm.cfg`. Keep it with the
   video and run token. Remove the loose probe and restore the backed-up config
   while the app is stopped.
4. Reject results unless `sq_nk_probe_run` equals the nonempty `sq_nk_run`,
   `sq_nk_repeat` is empty, and `sq_nk_samples` is 60 with `sq_nk_done` 1.
   Reject any sample with missing count or fewer records than `min(count,5)`.
   A count above five means truncation: the first five records are incomplete
   evidence, never a complete inventory. No observed arrival means repeat with
   a longer separately planned experiment; this window does not force one.

## Reading the keys

- `sq_nk_gate` arms; `sq_nk_run` is the reset token; `sq_nk_probe_run` is the
  token copied by the probe. `sq_nk_repeat=1` flags missing token or stale
  result keys, including a second level, and refuses further sampling.
- `sq_nk_mapname`, `sq_nk_ui_gametype`, `sq_nk_location`, `sq_nk_gametype`
  copy `mapname`, `ui_gametype`, `ui_zm_mapstartlocation`, `g_gametype`.
  `sq_nk_level_mode` and `sq_nk_script` copy the corresponding level fields
  only when defined. Empty means empty or unavailable at init, not a proven
  absence later in the match.
- `sq_nk_samples` counts completed samples; `sq_nk_done` marks the end.
  `sq_nk_0_count` through `sq_nk_59_count` contain `gettime()|candidate_count`;
  each sample's `sq_nk_<index>_a` through `_e` contains
  `targetname|classname|model|origin|original_pos` for up to five candidates.
  `?` marks an undefined field. Counts include candidates beyond the cap and
  may include duplicates. The record order follows the query order and is not
  an entity identity; compare names and positions. Times are level-relative
  game milliseconds, with nominal two-second spacing, not wall time.
- A record reports a candidate and its observed fields at that instant, not
  its visibility, interactability, or landed state. Compare changes with the
  independently recorded video. `original_pos` is included as an observed
  field, not a guarantee that it equals the final slot. An arrival between
  samples is only bounded by those samples. Missing candidates or fields do not
  establish their absence elsewhere.

## Unverified

Android loading, dvar capacity, runtime field availability, entity selection,
archival and the correlation of coordinates with machine arrival require the
operator's device run. Compilation and offline tests do not establish these.
