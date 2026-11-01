# Save confirmation: publication is not a persistence acknowledgement

Owner: forge, task `f52fe4f3-910c-47b0-a788-5274f2eabf23`.
Status: contract clarification requested from the project pilot. No HUD change
or runtime acceptance is claimed. This document does not supersede the storage
or engine investigations.

## Verified source contract

- `mod/_savequit_store.gsc::plan` appends chunks, identity and metadata before
  the final `gen` marker. A non-pending plan uses `state = "committed"`.
- `mod/_savequit_store.gsc::apply` calls `setdvar` for each row and returns 1.
  It has no error acknowledgement or persistence acknowledgement.
- `mod/_savequit_integration.gsc::round_boundary` captures state, calls
  `store::write(state, 0)`, then calls `adapters::flush`. It ignores the flush
  return value. Capture refusal currently only records a trace; write refusal
  calls the existing diagnostic failure path.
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
