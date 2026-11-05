# Initialized launch identity and inter-round prompt cache

Owned by task `6b52ff7c-3651-4b71-9bc1-85be14feb648`.
Scope: shared PC/Android GSC integration; no engine or generic-power change.

## Reported device evidence

The task brief reports a Factory committed slot
`10_zm_factory_8_zclassic_7_factory`, generation 1, followed by a launch without
RESUME / NEW GAME. In that run `sq_diag_map` was `zm_factory`, while
`sq_diag_warn` named `no-save-for-launch: 11_zm_highrise_8_zclassic_7_rooftop`.
These are transcribed observations from the brief, not a new device capture.

## Source evidence and fix

- `mod/_savequit_integration.gsc::launch_identity`: previously returned any
  cached tuple. It now rejects a cached asset different from `map_key()` and
  retries `live_launch()`, accepting only the current asset.
- `mod/_savequit_main.gsc::sq_map_start_hold`: the startup choice runs **before**
  the stock wait callback and `integration::map_start`. Refreshing only inside
  `map_start` would therefore leave the missing-menu bug intact. The hook now
  calls `refresh_launch` before `provider::hold_choice`.
- `mod/_savequit_integration.gsc::map_start`: explicitly refreshes again after
  the stock callback. Slot lookup and payload equality use that refreshed tuple.
- `refresh_launch` overwrites the previous tuple even on an unreadable live
  value. It caches `has_readable_save(slot_key())` as `rt.save_known`; another
  refresh with the same tuple reuses that answer. A changed tuple invalidates
  the answer and scans for the new identity.
- `active` previously called `has_readable_save`, which invokes
  `_savequit_listing::saves`. It now reads only the runtime flag. An unresolved
  flag keeps an unanswered intent inert until the initialized gate runs.
- `round_boundary` marks the flag present only after a successful real store
  write; diagnostic skipped writes do not change it. `final_death` clears it
  after successful destruction. The existing writes counter still distinguishes
  this run's own save from an unanswered pre-existing save.

## Executable offline evidence

`tools/lib/gsc_storage_tests.py` covers foreign-asset rejection, a stale
same-asset location refreshed directly by `map_start`, refreshed slot lookup
and payload restore, unanswered existing-save protection, fresh-run prompt
arming, expiry, and a following prompt after the first write.

`tools/lib/provider_tests.py::test_gate_refreshes_factory_identity_before_opening_menu`
executes the actual gate, provider, HUD and store with stale Factory/rooftop,
Die Rise/rooftop and unchanged Factory/factory tuples. It checks that the choice
opens before entry and that RESUME reaches the restore callback.

`tools/lib/gsc_offline.js` records each prompt arm's exact `getdvar` calls.
The new prompt tests require an empty list, including marker/metadata reads,
and inspect the flag changing from absent to present after the write. Direct
seam fixtures now prepare the initialized launch gate by default; `raw_launch`
opts out for early-cache tests. No replacement of `active` or store algorithms
is used.

## Unverified

No deployment or game launch is part of this task. PC and Android acceptance of
the corrected menu and reduction of the pre-prompt stall remain open. The
separate write/flush stall is outside this fix. The reported device dvars have
not been independently recollected here.

## Regression sensitivity

Five independent source mutations were exercised in a disposable copy of `mod/`
and the offline harness (the task worktree was not modified for this check):

1. Removing the cached-asset guard reproduces the wrong
   `11_zm_highrise_8_zclassic_7_rooftop` key instead of Factory's key.
2. Removing the pre-choice refresh bypasses the startup menu.
3. Replacing the `map_start` refresh with `launch_identity` refuses the Factory
   restore with the stale same-asset location.
4. Restoring `active`'s store scan causes the prompt read-counter assertion to
   fail (slot reads occur).
5. Removing the successful-write flag update leaves `save_known` false and fails
   the post-write cache assertion.

Each mutation produced its expected assertion failure; restoring the fixes made
all five tests pass. No missing-input or harness exception counted as evidence.

## Verification result (2026-11-05)

- `timeout 600 tools/test_roundtrip`: **407 tests passed**, 178.858 s.
- `timeout 600 tools/test_mod_builtins.py`: **27 tests passed**; the shared
  scripts still resolve against the Android guest call tables.
- `timeout 600 tools/build_mod.sh --compile-gsc`: **44 scripts compiled**, full
  package built; linker reported **0 warnings, 0 errors**.
- `git diff --check`: clean.
- `mod.iwd` SHA-256:
  `1b1ad0d0a9250d3c67dc99b7b97b18b18493ee709ec8c9e07f6d4183ee218885`.

The first full run exposed the restore-status probe's hand-built partial runtime
(`{entered, restored}`): the real gate refresh needs the normal runtime fields.
The harness now calls the real `integration::install` for that probe before its
stubbed restore callback. The full passing run above includes this fixture fix
and all six new tests. The game runtime allocation was not changed.
