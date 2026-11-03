# Startup choice before restoration

This document supersedes the deferred startup-choice control flow described in
startup-panel-input.md and panel-input-blocker.md. It does not supersede their
runtime observations. Baseline: main 9bb91da; branch: feat/ask-before-restore.

## Cause and source evidence

These are project-source findings shared by PC x86 and Android aarch64, not
new findings about either engine binary.

- `_savequit_main.gsc::sq_map_start_hold` is the active hook installed by
  `arm`. Previously `resume_if_saved` chose RESUME, `integration::map_start`
  restored, and `provider::startup_tick` opened a next-launch question only
  after restoration. Thus a new-game choice could not prevent that restoration.
- The hook now chains the map callback, selects the default with
  `resume_if_saved`, calls `provider::hold_choice`, then calls `map_start`.
  `integration::set_intent` accepts the HUD answer because `rt.entered` is
  still zero. `map_start` sets it only after the question returns.
- The legacy `_savequit_resume.gsc::sq_initial_wait` also calls `hold_choice`
  before `store::read_restore` and `restore::restore_state`. Its new-game
  branch delegates the intention to `integration::map_start` without replay.
- `hold_choice` reuses the loop skeleton from commit 1858723, with
  `next_launch_choice = 0` and no requirement for a restored state. The
  `startup_asked` latch prevents another gate question; `startup_pending` is
  consumed and `startup_tick` is inert.
- The loop yields 50 ms at most `int(startup_choice_timeout_ms()/50)` times
  (1800 by default), then closes. Warning-page clock refreshes cannot extend
  this budget. Timeout, BACK, or HUD dismissal keep the preselected RESUME.
- `provider_open_choice` reads `save_state` through `store::read`, not
  `read_restore`. It builds a display-only inventory and opens the question
  even when the payload cannot decode. The eventual replay still uses the
  strict current-schema gate. No save key is written by this preview.
- NEW GAME choices use `integration::set_intent` for this launch. Replace
  follows the existing fresh `map_start` capture/pending write lifecycle;
  nosave disables save activity and preserves the existing save. Pending
  promotion/discard logic remains in the existing lifecycle seams. Neither
  choice restores or calls `map_restart`.
- With no committed save, or an explicit new-game launch intention, the
  startup question is absent. This preserves the existing fresh-game route.

## Verification

`tools/lib/provider_tests.py` executes the real provider, HUD, store and
integration functions through `tools/lib/gsc_offline.js`. The harness supplies
only HUD elements, player buttons, yields and a synthetic map adapter. Its
first-yield observation requires an open question, `entered == 0`,
`restored == 0`, and only the launch-dvar clear in the write log. Instrumented
real `read_restore` calls and adapter phases prove:

- RESUME and timeout: question first, then replay read, pre-restore snapshot,
  adapter restoration, gate release;
- both NEW GAME answers: no replay read or restoration, no restart, same-launch
  intent accepted; only replace captures the fresh pending state;
- timeout: exactly 1800 yields, closed HUD and default RESUME;
- repeated asynchronous startup ticks: no second question;
- corrupted payload: unreadable-preview diagnostic, but the question still
  accepts NEW GAME without restoring;
- explicit new-game launch and no save: no startup question.

Restore transaction fixtures now provide idle HUD button methods and select
RESUME at the first gate yield, instead of assuming no HUD could open there.
The legacy resume hook's ordering is checked statically; it is compiled but
not executed by this source-level oracle.

Validation on 2026-11-03 (no deployment):

- `timeout 600 ./tools/test_roundtrip`: exit 0, 297 tests, OK.
- `python3 tools/test_mod_builtins.py`: exit 0, 27 tests, OK.
- `timeout 600 tools/build_mod.sh --compile-gsc`: exit 0, all 37 GSC
  sources parsed/compiled by GSC Tool 1.6.2.364; OAT reports zero warnings and
  zero errors. Packages stay under `build/mod`.
- `git diff --check`: exit 0.

The old deferred-choice assertions were replaced by the pre-restore scenarios;
the lower test count is not a skipped suite. Build output and test summaries:
[evidence/ask-before-restore-validation.txt](evidence/ask-before-restore-validation.txt).

## Unverified

No game launch, phone deployment, or runtime acceptance was performed. Existing
reports of a lobby return while holding startup callbacks remain relevant;
this source change alone cannot establish that the engine accepts the wait.

Next three device experiments (PC development target, then Android acceptance):

1. Load a TranZit save and leave the question open. Verify no restoration or
   spawner progress in logs; shoot/navigate the panel and confirm dormant
   zombies stay asleep. Observe HUD/input readiness and any lobby return.
2. Repeat from the same save for RESUME, NEW GAME replace and NEW GAME nosave.
   Verify restore starts only after RESUME, new games start at round 1 without
   restarting, and pending promotion/discard retains the existing lifecycle.
3. Leave the question unanswered for 90 seconds, including a warning-page
   visit. Verify one bounded default restoration, round start, and no second
   startup panel after release.
