# Save confirmation: bounded publication notice

Owner: forge, task `f52fe4f3-910c-47b0-a788-5274f2eabf23`.
This revision supersedes the earlier flush-return success predicate in this file.
The pilot approved publication plus a one-second game-time window on 2026-11-01;
there is no script-visible disk acknowledgement. Runtime acceptance stays open.

## Evidence and implemented behavior

- `mod/_savequit_store.gsc::plan/apply` writes chunks and metadata before the
  final `gen` marker with state `committed`. Two banks retain the previous
  committed snapshot in the logical dvar store while the other bank is written.
  Recovery requires its marker and chunks to survive in a readable config; a
  truncated config can lose both banks. The first save has no previous snapshot.
- `mod/_savequit_integration.gsc::round_boundary` captures and publishes before
  calling `adapters::flush` and `boundary_notice(1)`. Capture/publication refusal
  records the existing `level.sq_error` / trace and calls `boundary_notice(0)`.
  Flush return is deliberately not a success predicate.
- `mod/_savequit_main.gsc::sq_flush` queues PC `writeconfig` and returns 1;
  Android returns 0 without issuing a command. PC is 32-bit x86; the Android
  guest is recompiled aarch64. Existing evidence:
  `research/plutonium-gsc-api.md` (`scrpluto_cmdExec`, 0x90b82c, queue via
  `Cbuf_AddText`, 0x8d6094) and `research/android-port.md` (dirty-config route
  `CL_WriteUserConfigIfModified`, 0x10203d0). Neither is a disk acknowledgement.
- `_savequit_panel.gsc::confirmation/confirmation_live` schedules success at
  publication time + 1000 ms, then expires it 2500 ms later. Text is
  `ROUND N SAVED`; failure is immediate `ROUND N NOT SAVED` for 2500 ms.
  N is the captured upcoming round, matching the save and panel's round label.
- Existing `main::sq_watch_entry` polls `hud::confirmation_tick` every 50 ms.
  The callback does not wait or hold the round. The HUD reuses `make`, one
  element at sort 1004, center x=0/y=90, scale 1.2, without backdrop or input.
  Replacements reuse that element; expiry/death/end_game clears it.

The one-second delay is presentation timing only: it proves neither flush
completion nor durability. `ROUND N SAVED` acknowledges logical publication.
A previous snapshot is a fallback only if its complete bank survives; a config
rewrite interruption or truncation may lose both saves. Immediate quit safety
and a loss bounded to one round are not guaranteed. No new engine persistence
claim is made by this source change.

## Offline verification

`tools/test_roundtrip` executes the actual model and HUD source with mocked HUD
methods: delayed appearance, exact expiry, failure text, replacement, capture
refusal and publication refusal. The no-request Android flush result still
schedules success after publication. `tools/build_mod.sh --compile-gsc` checks
the engine script compiler. These checks do not constitute runtime acceptance.

Final verification on 2026-11-01:

- `timeout 600 tools/test_roundtrip`: exit 0, 162 tests, 21.923 s.
- `timeout 600 tools/build_mod.sh --compile-gsc`: exit 0, all scripts parsed.
- Built `mod.iwd` SHA-256:
  `c95718182315fa6465e71c89563c45cafa9895dcc0a03b590fc094bef55d2f3e`.
- `git diff --check`: exit 0.
- Local command logs: `/tmp/sq-confirmation-tests-final.log` and
  `/tmp/sq-confirmation-build.log` (disposable).

## Unverified

No game/profile deployment, screenshot or close/restart run was performed.
Placement against stock banners and timer, actual VM timing and persistence
remain recipe work on PC then Android, as explicitly deferred by the pilot.

Next three experiments:

1. In an isolated backed-up PC lab, finish a real round, capture the line with
   the round banner and timer, verify the one-second delay and 2.5-second life,
   then close immediately, restart and check map/round/state. Record exact
   closure method and config/build hashes.
2. Repeat on Android with the internal display ON. Preserve screenshots and
   close/restart evidence. Exercise termination around publication/window to
   check whether either complete committed bank survives; record loss or
   truncation rather than assuming previous-bank recovery.
3. In each authorized isolated lab, interrupt the process during the config
   flush/rewrite at recorded offsets from publication. Preserve the raw config
   before restarting, compare its length and SHA-256 with the baseline, check
   config parseability and validate every retained marker/chunk generation and
   payload digest. Record which complete bank, if any, remains readable and
   whether the restarted game resumes it. Report truncation or loss of both
   banks explicitly; do not infer integrity from the HUD or flush return.
   Preserve separate baseline, interrupted pre-restart and post-restart config
   copies with lengths and SHA-256. Compare unrelated settings and bindings
   against the baseline too, reporting resets, missing keys and changed values.
   After restart, recheck both banks independently (marker, chunks, generation,
   digest and readability); keep this integrity result separate from whichever
   save the game selected. A restart may rewrite the config, so its output must
   never replace the preserved interrupted file.

Additional failure-injection coverage (also required):

- Inject capture and publication failures on both targets; capture
   `ROUND N NOT SAVED`, the existing diagnostic and the observed outcome of
   any previous-save recovery. Include a first-save failure where no fallback exists.

Back up all files a test will touch before deployment; retain the inventory,
restore every existing file byte-for-byte afterward and verify hashes. No lab
or game/profile changes are authorized or implied by these offline results.
