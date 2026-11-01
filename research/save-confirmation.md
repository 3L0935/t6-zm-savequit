# Save confirmation: publication is not a persistence acknowledgement

Owner: forge, task `f52fe4f3-910c-47b0-a788-5274f2eabf23`.
Status: implementation prepared under the pilot’s approved publication + flush-request
contract. Runtime acceptance is pending lab reservation. This document does not supersede the storage
or engine investigations.

## Verified source contract

- `mod/_savequit_store.gsc::plan` appends chunks, identity and metadata before
  the final `gen` marker. A non-pending plan uses `state = "committed"`.
- `mod/_savequit_store.gsc::apply` calls `setdvar` for each row and returns 1.
  It has no error acknowledgement or persistence acknowledgement.
- `mod/_savequit_integration.gsc::round_boundary` captures state, calls
  `store::write(state, 0)`, then calls `adapters::flush`. It ignores the flush
  return value in the baseline. The current change checks it and renders a failure
  when capture, publication or the flush request is refused.
- `mod/_savequit_main.gsc::sq_flush` queues `cmdexec("writeconfig")` on PC
  and returns 1. On Android it returns 0 without issuing a command.
- `mod/_savequit_boundary.gsc::sq_round_change` is the standalone probe route,
  not the shipped integration route (see `mod/README.md`). It must not be used
  as evidence that the shipped pipeline rendered or persisted a confirmation.

These are source observations, not new native engine findings.

## Existing engine evidence relevant to the requirement

PC means 32-bit x86; Android means the recompiled aarch64 guest.

- `research/plutonium-gsc-api.md`, "Commands as the candidate PC workaround":
  guest `scrpluto_cmdExec` at `0x90b82c` queues through `Cbuf_AddText` at
  `0x8d6094`. The investigation explicitly distinguishes queuing from command
  completion and durability. PC restart experiments in that document establish
  persistence for those runs, not a script-visible completion acknowledgement.
- `research/android-port.md`, observations 3-4 of the multi-key persistence
  probe: archived `setdvar` values were found in the configuration after exit.
  The dirty-config route is `CL_WriteUserConfigIfModified` at `0x10203d0`.
  The retained evidence does not establish an acknowledgement available to GSC
  before the player closes the process.
- `research/storage-core-gsc.md`, "Unverified": there is no flush
  acknowledgement in the implementation. It explicitly forbids promising
  immediate quit safety based only on `setdvar`.

Consequently `write == 1`, a reread of the marker through `getdvar`, a queued
`writeconfig`, or a fixed sleep cannot establish the requested durable state.
An unconditional "safe to quit" success line at any of those points would
exceed the current evidence. A screenshot and successful restart are necessary
acceptance evidence, but a single successful run does not add a completion
signal to the implementation.

## Proposed display once the success predicate is resolved

Extend the existing `_savequit_panel.gsc` view model with a confirmation state
and an expiry timestamp, rendered through `_savequit_hud.gsc::make`. Use one
short centered line at sort 1004 for 2500 ms, without allocating the panel
backdrop, polling input, freezing controls or waiting in the round callback.
Retain the existing `level.sq_error` and diagnostic trace for failure details;
the line must explicitly state that saving failed. Placement needs a real
screenshot against the start banner and timer before acceptance.

## Unverified

No new game deployment, screenshot, close/restart trial, display timing test,
or persistence experiment was performed in this task. No claim is made about
safe HUD placement or immediate-termination durability on either target.

Next three experiments:

1. In an isolated, backed-up PC profile, finish a real round while externally
   observing the configuration. Compare marker publication, config completion,
   and any candidate engine acknowledgement. Do not substitute a timer for an
   acknowledgement. Retain hashes and timestamps.
2. Repeat on an available, unfolded Android device. Observe dirty-config
   completion and determine whether a script-visible completion predicate
   exists. Keep this distinct from values merely appearing after clean exit.
3. With the approved success predicate wired, capture the confirmation on each
   target, immediately terminate using a precisely recorded method, relaunch,
   and verify the saved round and state. Also inject capture/write failure and
   verify the failure line plus existing diagnostic. Repeat around publication
   boundaries; record any lost or truncated save.

## Implemented source behavior

`integration::boundary_notice` records a `_savequit_panel::confirmation` model
only after an active boundary attempt. Capture/write refusal sets `sq_error`;
a flush result other than 1 also sets it and replaces any previous notice.
Successful publication plus a flush request displays `ROUND N SAVE PUBLISHED -
FLUSH REQUESTED`; this is expressly not an immediate-quit guarantee. Android's
current flusher returns 0, so its boundary notice is failure until that route
is established. The committed snapshot is retained even when flush is refused.

`main::sq_watch_entry` renders through `hud::confirmation_tick` every 50 ms.
The pure model expires after 2500 ms; a later model replaces the text in the
same HUD element. `hud::make` uses sort 1004, center x=0/y=90, scale 1.2;
no backdrop or input/control hook is allocated. Death/expiry/end_game removes
the element; disconnect/level teardown owns client entity teardown. Placement,
VM timing and disconnect cleanup remain runtime checks, not offline claims.

## Bounded runtime runbook (not executed)

Do not deploy until the pilot confirms an exclusive PC lab then Android lab.
Do not write the real profile without a specifically authorized test window.

1. Stop the target game normally and record exact process/device, build digest,
   map and target architecture. Enumerate the deployment and config files the
   platform owner will touch. Copy every existing file with metadata to a dated
   directory outside the profile; record SHA-256, relative paths and a list of
   absent paths. Include all config files affected by writeconfig, not just sq
   keys. Refuse deployment if that inventory is incomplete.
2. Deploy only the compiled mod and installer in that inventory, launch a solo
   map, and finish a real round (do not call the seam from a console). Bound
   the attempt to ten minutes. Capture the notice together with the banner and
   timer, round, map, points/weapons and sq_error/trace using existing safe
   tooling. Check replacement on a second boundary and expiry on video.
3. Immediately after the notice, close the process by the agreed method;
   record whether it was clean exit or exact-PID termination and timestamps.
   Restart a new process, select resume, and capture the same map/round and
   restored state with logs and config hashes. Preserve pre/post configs in
   evidence. Repeat PC then Android; failure notices and injected capture/write
   refusals must also be captured. A queued flush never substitutes for this.
4. Stop the game; restore each inventoried existing file byte-for-byte and
   remove only test-created paths recorded as absent before deployment. Verify
   hashes against the manifest and report restoration. Keep evidence in the
   repo's ignored build/evidence directory; commit only original logs/notes
   that contain no game assets or private config content.

Open runtime experiments remain the three listed under `Unverified`. No lab
has been reserved by this mission and no game/profile file was touched.

## Offline verification (2026-11-01)

- `timeout 600 tools/test_roundtrip`: exit 0, 160 tests, 21.730 s.
  Includes actual-source differential checks for capture/flush refusal,
  publication notice, replacement in one HUD element, and exact expiry.
- `timeout 600 tools/build_mod.sh --compile-gsc`: exit 0; every GSC parsed.
  mod.ff SHA-256: `c7261de15b6faa3cc40ccc00f3b335736070c7ee9e711e809d80509b423ee69d`.
- Full local logs: `build/evidence/save-confirmation/offline-tests.log` and
  `build/evidence/save-confirmation/compile-gsc.log` (ignored build artifacts).
- `git diff --check`: exit 0. No runtime acceptance follows from these checks.
