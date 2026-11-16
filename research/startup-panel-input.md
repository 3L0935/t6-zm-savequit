# Startup panel input audit (2026-11-03)

Status: timeout removal implemented; Android silent-input bug **not reproduced or
fixed**. No phone deployment or runtime acceptance was performed. Source baseline
was main `11a33fb` (the requested `8bdbe5e` plus a lab-status documentation commit).
The concurrent restart-probe commit `f1c9029` advanced main during validation;
its files are outside this change.

## Verified source control flow

These are findings about the project GSC, shared by both targets, not proof of
Android aarch64 VM scheduling or PC x86 runtime behaviour:

- `mod/_savequit_main.gsc:54` (`sq_map_start_hold`) chains the previous callback,
  calls `resume_if_saved`, then `integration::map_start`. It does not call the
  legacy `resume::sq_initial_wait` or ask the player synchronously.
  **Correction (2026-11-16, audit §2.4/§3.3):** no longer true. The hold calls
  `provider::hold_choice()` / `loading_decided()` then `integration::map_start`;
  `resume_if_saved` had no caller in `mod/` and was deleted as dead code.
- `mod/_savequit_integration.gsc:386-394` sets `rt.restored = 1` only after
  `adapters::apply_restore` returns successfully. `rt.entered` alone, set at
  entry, is not a restoration-complete indicator.
- `mod/_savequit_provider.gsc:107-131` (`startup_tick`) requires `rt.restored`
  before opening the deferred choice. Thus the normal startup choice cannot be
  drawn while the same restore invocation is waiting in turbine completion.
- `mod/_savequit_buildables_replay.gsc:177-181` waits at most 20 iterations of
  0.05 seconds for `ticket.done`, then restores the callback and refuses failure.
  A yield here suspends this invocation; it does not itself set `rt.restored`.
- `mod/_savequit_hud.gsc:204` (`panel_loop`) tests panel/session ownership and
  `isalive`, reads buttons, calls the debounce and handles its events. It has
  no dependency on `rt.entered`, `rt.restored`, the round number, or a round
  notification. Its first-poll and delivered-event diagnostics now enter the
  existing eight-entry trace ring (`_savequit_diag.gsc::note`), never println.

Stock comparison evidence, **PC x86 only**, extracted bodies:
`artifacts/deployed-replay-transit/source/zm_transit_patch/maps/mp/zm_transit.gsc`
`buildable_build_custom_func:3259` only counts built parts and starts dialogue;
`zm_transit_sq.gsc::builable_built_custom_func:1114` handles the jetgun quest.
Neither body disables player input. The core
`artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/zombies/_zm_buildables.gsc`
`player_build:1535` threads the completion hook; `onuseplantobjectuts:2555`
invokes the map hook and notifies `bomb_planted`. These are not a confirmation
of the Android stock implementation.

The supplied symptom and log summary are user observations, not a locally
inspected `t6requiem_log.txt` artifact. Sleeping starting zombies alone do not
identify which script wait or actor state is holding them. No exact root-cause
file/line can be assigned from those observations and this source audit.

## Timeout change and escape routes

Removed the ten-second `startup_choice_timeout_ms` / `startup_timeout_tick`
path, its entry-loop call, deadline/session fields, and warning-page deadline
refresh. Also removed the unused, offline-only `map_start_choice` synchronous
waiting path with `provider_timeout_ticks`, its 1800-tick default and lab
override. It was not called by the production round callback. No unbounded
replacement wait was introduced.

The choice remains open until a selection, FRAG/BACK, death, explicit provider
close, or end-game cleanup. BACK from warnings returns to the choice; BACK on
the choice closes it. RESUME and BACK leave the current resume unchanged; the
two new-game choices set the next-launch intent. The panel itself never holds
the round callback while waiting for an answer. The stock pause menu/Quit is
unchanged (the supplied session summary reports it opening). These routes do
not prove that BACK currently reaches GSC on the affected device.

## Offline evidence

`ProviderTests.test_raw_input_works_before_gate_return` runs the actual
`hud::panel_loop` for individual raw-button frames (suspended at its wait),
with `rt.entered == 0` throughout. FIRE/AIM navigate; USE/MELEE select;
FRAG closes. Engine button returns are mocked. This extends the former harness,
which injected events directly into `handle` and could not detect a broken
`read_buttons`/debounce/loop connection. It does **not** emulate T6 thread scheduling
or reproduce the Android failure: the existing input code passes this scenario.

`test_startup_has_no_deadline_and_back_still_closes` advances the mock clock by
24 hours, verifies the startup choice remains open and FRAG still closes it;
it also checks removal of the old deadline paths. Existing tests retain
restore-readiness, session, death, boundary and warnings navigation coverage.

Validation results are recorded in `research/evidence/startup-panel-input/checks.txt`.

## Unverified

The root cause of Android silent input, the actual loaded bytecode identity,
and any difference between the deployed control flow and this checkout remain
open. Next three experiments, for the orchestrator's explicitly planned device run:

1. Record hashes of the installed GSC files versus the compiled package and
   source revision. Success: establish exactly which code opened this panel.
2. In the same session, capture entry/return of the round callback and
   `apply_restore`, plus HUD opening. Success: establish whether the callback
   really remains held with the choice visible, without inferring it from actors.
3. Read `sq_panel_tick`, `sq_panel_session`, open flag, raw button transitions
   and the trace ring while pressing/releasing AIM, FIRE, USE and FRAG; compare
   the same save with/without the complete turbine bench. Success: distinguish
   inactive polling, zero reads and debounce suppression, and identify the
   triggering state transition before changing restore scheduling. The new
   `panel: polling` and `panel: input <event>` ring tags support this; they are
   not engine log lines. Confirm indefinite reading and both BACK paths too.
