# Android integration snapshot probe

The probe samples for 120 seconds without changing intent or hooks. The trace is
an eight-entry ring; `sq_diag_count` tells how many slots are valid. Save the
screen recording and the dvar observations at each step, since samples and ring
entries can be overwritten. This is a lab procedure, not an existing device run.

1. Back up the phone config, saves and loose scripts. Copy `mod/*.gsc` and
   `zzz_sq_diag.gsc` into a disposable source directory, compile with
   `tools/build_mod.sh --source <directory> --output build/android-diag --compile-gsc`
   and deploy to an isolated offline lab profile. Ensure the installed config
   declares `seta sq_intent ""`. Record device/build identifiers and digests.
2. With a committed save on a supported map and `sq_intent` empty, launch solo
   while recording the screen. Capture `sq_diag_probe`, `sq_diag_time`,
   `sq_diag_intent`, `sq_diag_next_intent`, `sq_diag_entered`, `sq_diag_restored`,
   `sq_diag_open`, `sq_diag_pending`, `sq_diag_choice`, `sq_diag_error`,
   `sq_diag_count`, and all valid `sq_diag_traceN` slots before and after the
   choice. Verify the panel appears in-world and no lobby appears. Repeat in
   separate launches for resume, new_replace and new_nosave; check the latter
   two set `sq_diag_next_intent` and the first leaves it empty.
3. Relaunch after each deferred new-game choice and check that `sq_diag_intent`
   reports the selected value, `sq_diag_next_intent` is consumed and no choice
   panel opens. Repeat for explicit launch dvars, timeout, dismissal, death,
   existing panel, no save and a map without an adapter. Keep recordings and
   dvar captures, then restore the lab backup and remove the probe.

A trace alone does not establish HUD visibility, no lobby transition, or durable
archived-dvar persistence across process restarts. Record those separately.
