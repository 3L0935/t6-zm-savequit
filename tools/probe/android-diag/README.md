# Android integration snapshot probe

This probe samples the existing runtime for 90 seconds and does not change its
intent or hooks. `sq_diag_trace0` through `sq_diag_trace7` mirror the current
8-entry ring, not a complete chronological log. `sq_diag_count` is authoritative;
ignore slots at or beyond that count. `sq_diag_time` is the sample time, not the
individual event time. A short-lived panel may be missed between samples.

1. Back up the phone config and existing loose scripts. In a disposable source
   directory copy `mod/*.gsc` and this probe, build with
   `tools/build_mod.sh --source <directory> --output build/android-diag --compile-gsc`,
   and deploy only to an isolated offline lab profile. Save the build digest.
2. With a committed save on the same map, launch solo. Record the screen and
   read `sq_diag_probe`, `sq_diag_time`, `sq_diag_intent`, `sq_diag_entered`,
   `sq_diag_restored`, `sq_diag_disabled`, `sq_diag_round`, `sq_diag_open`,
   `sq_diag_error`, `sq_diag_count` and the indicated trace slots through the
   device's dvar inspection method. Capture the initial screen, after choosing,
   and after timeout in separate launches. Record whether the lobby reappears.
3. Repeat separately for each of the three choices, timeout, dismissal/death,
   an already-open panel, no save and a map without an adapter. Preserve the
   full dvar observations, screen recording, device/build identifiers and config
   backup. Remove only the probe and restore the lab config afterwards.

The current build auto-resumes without asking. This probe measures that baseline;
its output does not establish ordering between the boundary listener and spawner.
A future implementation needs additional event markers and an instrumented
spawner before the probe can establish that ordering.
