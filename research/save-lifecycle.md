# Save lifecycle integration prerequisites

Task c374c500, inspected 2026-10-29 at base commit `915a9f8`.
This is a source audit and a proposed lab protocol, not runtime acceptance.
No game, profile, installed script or Android device was modified.

## Verified repository state

- `mod/main.gsc::main` and `init` are empty. SHA-256:
  `325cd6f9bbcb5b2da8bfe4783d2cad34cccb6891328e274edae6a8310eec699d`.
- `mod/README.md` explicitly excludes capture, round hooks, map replay and a
  menu. SHA-256:
  `a03e86cb005204be597e078554f78029322d6827c668b07f54e3768ecd00cc4d`.
- `mod/_savequit_store.gsc::destroy` applies `clear_plan`, which publishes a
  dead generation marker before clearing chunks, metadata and slot identity.
  `discard_pending` preserves a live committed marker and removes pending
  data. Neither installs an event listener. SHA-256:
  `322e5e7dc82f26cc05aa25b9c7e7f8f200c09d866656682a1dace9ced7f3e96a`.
- `research/frontend-menu.md`, sections 2 and Unverified, documents the PC
  menu-response source witness and leaves the Android downstream callback,
  package loading and controller execution unverified. That is insufficient
  evidence for choosing a portable final-death or direct-return callback.

These observations concern project source, not engine behavior. PC engine
findings concern 32-bit x86; the Android guest is a distinct recompiled
AArch64 target. No parity claim is made here.

## Required integration contract

The task requires real capture and menu integration before it can be proved.
Save & Quit must publish the last complete boundary snapshot, honoring pending
round-one rules, and return directly only after successful publication. A write
failure must keep the player in the match and expose the diagnostic.

Only the verified match-ending transition may call `destroy(map)`, including
an adapter for a supported voluntary match-ending exit. A down, revive, menu
close, disconnect notification or process shutdown must not stand in for that
transition. A no-saving run must leave an existing save untouched, per
`docs/SPEC-v1.md` section 4. Do not install speculative event listeners into
the otherwise inert entry point.

## Unverified

- Exact final-match-ending callback, its ordering against Quick Revive, and
  the supported custom-map voluntary-ending route on each target.
- Pause Quit callback replacement, safe direct return without intermission,
  and persistence flush before leaving on each target.
- Real capture integration and all three requested in-game outcomes. No
  screenshots, config excerpts or logs from a lifecycle run exist in this task.
- Lab/device access and the prerequisite branch containing these integrations.

## Next three experiments

1. **Identify callbacks without destructive writes.** Once the prerequisite
   capture/menu branch and an isolated backed-up lab are available, trace the
   pause Quit and match-ending script paths. Record file hashes, symbols or
   source locations separately on PC and Android. Exercise a Quick Revive down
   and a final death; establish that the proposed destructive hook only runs
   for the latter. Trace a supported custom-map voluntary ending separately.
2. **Voluntary quit and process kill.** Seed a real committed boundary save,
   capture its decoded slot and config excerpt, advance into a round, choose
   Save & Quit and record direct menu return without scoreboard/intermission.
   Cold-start and compare the saved boundary. Repeat from the same baseline
   with an application kill mid-round; the committed save must remain loadable.
   Also test pending round one and write failure without leaving the match.
3. **Final death versus revive.** From independent identical baselines, record
   down plus Quick Revive and compare all save keys unchanged, then final death
   and capture the first dead-marker publication before any menu callback.
   Verify absence from the save list and rejection by the loader after restart.
   Repeat a supported voluntary match-ending exit and a no-saving run. Retain
   screenshots/video, ordered diagnostics and config excerpts for both targets.
