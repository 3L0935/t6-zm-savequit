# Android boundary profile readiness — 2026-11-01

Owner: ghost; coordination for forge task a4d1ec70. Read-only device inspection only.

## Observed

`availability-2026-11-01.txt` records successful ADB commands at 21:55 UTC.
SM_F971B is reachable. Internal display `local:4630947004648141459` is OFF;
cover display `local:4630947123231501204` is ON. Foreground is Samsung Launcher.
The phone is not ready for the required unfolded-display pass. No deployment,
input, match launch, profile modification or backup was performed.

Config exists at `/sdcard/Emu/pluto_t6_full_game/players/config_zm.cfg`.
`user_zm.cgp` and `user_common.cgp` also exist in that directory.

## Prepared procedure (not executed)

1. Require explicit session authorization, a free unfolded phone with internal
   display ON, and forge's compiled artifact SHA-256 before deployment. Pull the
   whole `players` directory to a private host directory outside git, e.g.
   `/home/elo/t6-decomp/boundary-profile-android/<session>/backup/players`.
   Hash original config and local backup and require equality; keep identity and
   profile files private. Back up every script targeted by deployment as well.
2. Using the approved build, predeclare archived `sq_diag_*` dvars according to
   forge's installer. Record two consecutive round boundaries in one solo
   session, retaining video and one separate config snapshot after each
   boundary's automatic persistence. A final config alone loses the first
   boundary's overwritten diagnostics. Do not equate published dvars with disk
   durability. Pull each config locally, preserve SHA-256 and extract lines
   matching `sq_diag_` into separately labelled boundary records.
3. Independently validate the clock before interpreting durations: first inspect
   the Android guest implementation behind the registered `gettime` builtin
   and its time source/update sites. Then compare repeated bounded synchronous
   work with an independent monotonic wall-clock or externally recorded frame
   stall, with no VM yield inside the measured interval. If `gettime` reads a
   frame-latched level time, zero deltas cannot measure synchronous cost; obtain
   a verified wall-clock probe before ranking phases. No new probe is deployed
   under this coordination request.

## Unverified

No explicit authorization for interactive inputs is present in this mission's
context; device freedom cannot be inferred from launcher foreground. Compiled
SHA is awaiting forge. No synchronous gettime validation, diagnostic extraction,
or two-boundary recording has occurred.

Required human action: unfold the phone, leave it free for the test session,
and confirm the dedicated deployment/input/gameplay pass to the coordinator.
The read-only readiness pass stops here.
