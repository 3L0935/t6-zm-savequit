# Save lifecycle: implementation and remaining acceptance

Owner: task c374c500 only. Updated 2026-10-30 after integration merge `097dc18`
(inherited via branch merge `6f55343`). This report supersedes the blocker audit
in earlier revisions of this file, including the pause-confirmation proposal.
The pilot's latest scope separates this code task from runtime acceptance.
No game install, prefix, config or Android device was changed here.

## Decision and evidence

Use the existing `main.gsc::sq_watch_end_game` ->
`_savequit_main.gsc::sq_on_end_game` ->
`_savequit_integration.gsc::final_death` chain. A stock quit is distinguished
by `level.host_ended_game`, not by a down/death statistic. The established PC
32-bit x86 source witnesses are `_zm_gametype.gsc:1637/1669` (flag set before
`end_game`) and `_zm.gsc:4295/4308` (game-over notification without that flag),
as recorded in `research/integration-seams.md` and
`research/gsc-input-and-pause.md`. These are source witnesses, not Android
AArch64 runtime proof. No native/LUI interception is attempted. The native
Quit and scoreboard stay unchanged, per SPEC §3.3.

## Produced

- `final_death` already preserves stock voluntary quits and destroys active
  saves on game over. Down/revive and process termination have no storage
  listener. Existing `new_nosave` and round-one replacement semantics remain
  unchanged; the latter discards pending data and preserves the previous run.
- `keep_save` now refuses confirmation if the committed boundary payload is
  absent or unreadable, including after round-one pending discard.
  It requests flush only after validation; it does not capture mid-round.
- `voluntary_quit` now exits and sets `rt.quitting` only after successful
  `keep_save`. Failed confirmation cannot protect a later real death.
- Entry confirmation failure leaves its panel open and exposes `level.sq_error`
  to the provider. Success keeps playing, as the integration contract defines;
  a provider requesting Save & Quit calls `voluntary_quit`.
- `tools/lib/gsc_storage_tests.py` executes the GSC sources through the offline
  runner: stock quit and confirmed explicit exit preserve a reloadable save;
  a defined false host flag and successful keep-without-exit still allow game
  over to destroy it; missing/corrupt saves prevent exit; failed confirmation
  does not latch protection. A separate wiring check verifies the absence of
  down/revive/disconnect storage hooks. It is not an engine event simulation.

## Verification

Verified on 2026-10-30: `timeout 600 tools/test_roundtrip` passed all 120 tests;
`timeout 600 tools/build_mod.sh --compile-gsc` exited 0;
`timeout 600 tools/test_build_mod.sh` passed its fail-closed packaging checks.
`git diff --check` passed.
The source runner is not a VM. Compilation targets T6 PC bytecode, the format
used by the Android lab; compiling it does not prove Android execution.

## Unverified

Runtime ordering, HUD diagnostic visibility, platform flush durability and
all lifecycle acceptance on PC and Android remain unproven. The flusher offers
no durable disk acknowledgement; a readable dvar payload confirms publication
only. This change does not install a HUD provider or capture/restore adapter;
those registrations remain prerequisites of a complete deployed runtime.
Exotic-map endings/exfill are covered only if their driver emits `end_game`
without the host-quit flag; no universal custom-map guarantee is claimed.

## Next three experiments (pilot-operated lab)

1. On stock Town, PC then Android, back up deployed scripts/config; install the
   complete adapter/provider build. Save at a boundary, confirm in-world, then
   exercise explicit exit and stock pause Quit separately. Keep ordered seam
   traces, config slot id/gen/meta/chunks and screenshots. Restart cold and
   verify the same map/round loads. Inject an unreadable payload: confirmation
   must show a diagnostic and must not exit. Record the full build/config hash.
2. From an independent identical baseline, down and Quick Revive; compare all
   archived save keys before/after. Keep playing after a successful keep-save
   confirmation, then die finally with `host_ended_game` absent or zero. Capture
   the tombstone, empty listing and refused reload. The prior confirmation must
   not immunize the real death. Repeat on Android with the flag traced.
3. From a fresh baseline, kill the application mid-round without `end_game`;
   restart and verify the committed save survives. Separately test round-one
   replacement/pending discard and `new_nosave`. For a supported exfill map,
   verify its driver emits an unflagged match end and the save is destroyed;
   otherwise list that map as unsupported. Retain per-target traces and config.

## Review iteration 2: validate after round-one discard (2026-10-30)

`mod/_savequit_integration.gsc::keep_save` now reads the committed snapshot
unconditionally after `discard_pending`. A successful discard only confirms
pending cleanup; it does not establish that a readable previous save exists.
Missing or corrupt committed data returns failure with `sq_error`, leaves the
entry panel open, and prevents `voluntary_quit` from setting `rt.quitting` or
calling the exit hook. A valid previous save still permits exit unchanged.

Evidence: `tools/lib/gsc_storage_tests.py::test_lifecycle_round_one_replace_requires_readable_previous_save`
executes the actual GSC through the offline runner for missing, corrupt and
valid previous saves, with a newly captured pending snapshot. The runner exposes
`quitting` for direct assertions. Before the fix, the missing and corrupt cases
both failed (`[1, 1]` confirmations instead of `[0, 0]`); afterward all 121
roundtrip tests passed (11.740 s), including the original 120 tests.
`timeout 600 tools/build_mod.sh --compile-gsc` exited 0: OAT reported zero
warnings/errors and GSC Tool parsed all 17 scripts; the sandbox linker failure
reported in review did not reproduce here. `timeout 600 tools/test_build_mod.sh`
passed, `timeout 600 python3 tools/test_install_savequit.py` passed 22 tests,
and `git diff --check` passed. These are offline checks only; the Unverified
section and the three pilot-operated runtime experiments above still apply.
