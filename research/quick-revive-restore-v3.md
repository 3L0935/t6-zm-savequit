# Quick Revive restore, schema v3

Owner: forge, task 869bb0dc-9785-438c-962c-4a3891efc215 (2026-11-01).
This supersedes the **production-code gap** described in
[quick-revive-counter.md](quick-revive-counter.md); its runtime findings remain
unverified. No game, profile, Android device or storage tree was changed.

## Contract and ordering

`mod/_savequit_schema.gsc:fields` declares three nullable natural fields:
`solo_lives`, `solo_lives_given`, `solo_free_quickrevive`. Null preserves an
undefined script value; notably a defined free-grant value of zero remains
defined, because stock tests presence rather than truth. Capture reads the
player/level fields directly; it never uses the `revives` statistic.

v1 and v2 fingerprints retain their original rows; both decode and remain
listable. v1 still expands two weapon slots to three. Missing historical QR
fields migrate to null, **not zero**. Restore refuses unknown lives/quota
before writes with a message identifying v1/v2 and requiring a fresh run.
This is deliberate read compatibility without fabricating historical quota.
A reserialized legacy state retains null and still cannot resume.

`_savequit_restore:restore_perks` seeds the stock paid grant with saved quota
minus one, or uses the stock free-grant exception for saved quota zero.
After `give_perk`, it writes the exact saved lives, quota and free-grant value.
The grant therefore sees the correct exhaustion threshold and starts its own
stock trigger thread once. Without a new QR grant, quota >=3 explicitly calls
`common_scripts/utility::flag_set("solo_revive")` and threads
`_zm_perks::solo_revive_buy_trigger_move("specialty_quickrevive")`.
There is no custom exhaustion flag and no map policy in this core code.

The stock paths below are **PC x86**, recovered under ignored
`artifacts/quick-revive-sources/source/patch_zm/` using the extraction command
in the earlier note. Its export offsets remain the evidence anchors:

- `maps/mp/zombies/_zm_perks.gsc:give_perk` (0x865c), lines 2017-2032:
  lives assignment, free-grant consumption, quota increment, stock flag/thread.
- `solo_revive_buy_trigger_move`, lines 1928-1935: enumerates matching
  script_noteworthy triggers and threads `solo_revive_buy_trigger_move_trigger`.
- `solo_revive_buy_trigger_move_trigger` (0x8534), lines 1937-1952:
  at >=3 calls trigger_off and the optional `_solo_revive_machine_expire_func`.
- `revive_solo_fx` (0x6a1c), lines 1158 onward: waits for the stock flag,
  invokes the optional FX callback and performs machine removal effects.
- `common_scripts/utility.gsc:flag_set`, line 706: updates the stock flag,
  notifies its waiters and updates trigger permissions.
- `lose_random_perk` (0x9680), lines 2570-2571 decrements lives; capture saves
  the resulting value separately from quota. No lost perk is granted on replay.
- `reenable_quickrevive` (0xaa00), lines 3243-3252 increments both counters.
  World/power replay is followed by exact saved-counter reassertion, so a
  synchronous power grant cannot reimburse the saved allowance.

Exhaustion starts irreversible stock effects during perk restoration. The
TranZit transaction sets its existing irreversible marker before applying an
exhausted state; any subsequent failure exits instead of attempting rollback.
This marker is transaction failure handling, not an exhaustion substitute.

## Offline evidence

`tools/test_roundtrip` executes the real codec/capture/restore GSC through the
restricted source runner, alongside the independent Python format contract.
The QR test replays each requested (given,lives) pair three times, with and
without held QR, and with free grant absent, zero and one. It checks exact
counters, remaining paid allowance, no grant without held QR and routing to the
stock trigger entry point. Legacy v1 fixture and v2 decoding are covered;
unknown history refuses before mutations. Source compilation is separate.
The stock grant/trigger calls are **mocks**: these tests prove the caller's
ordering and arithmetic, not stock threads, trigger disabling or FX execution.

Verification run in this worktree:

- `timeout 600 tools/test_roundtrip`: **164 tests, OK** (35.892 seconds).
- `timeout 600 tools/build_mod.sh --compile-gsc`: exit 0, gsc-tool
  1.6.2.364, all shipped scripts parsed and compiled.
- `timeout 600 tools/test_build_mod.sh`: exit 0; fail-closed packaging checks pass.
- `git diff --check`: exit 0.

Compiled `build/mod/mod.iwd` SHA-256:
`965edff5e4f98c57fed69e9f6b7894eff6bdfcaf704fcb1bf79f98da3cf715fa`.
Build products and extracted stock scripts are ignored and not distributed.

## Review correction: legacy listing (iteration 2)

`mod/_savequit_listing.gsc:saves` now calls the codec's version-aware
`compatible(revision, schema)` instead of requiring the current revision and
fingerprint. Committed-state, map identity, bank, generation and round/index
checks are unchanged; listing still reads no payload chunks.

`tools/lib/gsc_storage_tests.py` exercises both frozen committed fixtures:
`fixtures/save-v1-two-weapons.json` and `fixtures/save-v2-three-weapons.json`.
The v2 fixture uses the v2 field set/fingerprint, three weapon slots, framed
payload chunks and a matching SHA-256 marker digest. Each fixture passes the
real listing, panel confirmation/selection, storage read and restore preflight.
Restore reports `Quick Revive history unavailable` without engine calls,
storage writes or player/level gameplay-state changes. The diagnostic error
is the only expected level change. The invalid version/fingerprint test is
retained under a more accurate name.

The regression test failed for both fixtures before the listing fix and
passed afterwards. The full `timeout 600 tools/test_roundtrip` suite passed
**165 tests, OK** (36.059 seconds); `git diff --check` exited 0.
Compilation and packaging checks were rerun successfully:
`timeout 600 tools/build_mod.sh --compile-gsc` and
`timeout 600 tools/test_build_mod.sh` both exited 0.
The rebuilt `build/mod/mod.iwd` SHA-256 is
`84ca45068b49e9755ab64aa0c20e752a0ae08243ff5ffb0a43b39823252afd55`.

## Unverified

PC runtime execution and Android acceptance remain open. In particular,
thread scheduling, delayed perk-loss/power callbacks, map overrides, trigger
availability at the initial gate and machine FX/callback completion require
observation. Counter reassertion cannot prevent a later legitimate stock
`reenable_quickrevive` from changing the counters after restore has completed;
no writer is hooked or suppressed. Do not describe this as gameplay acceptance.

Next three experiments, using the observer and lab/backup procedures in
[quick-revive-counter.md](quick-revive-counter.md#probe-and-exact-commands):

1. PC Town: for every listed pair, compare uninterrupted control to three
   save/quit/reload cycles. Include no held QR, defined free grant and a perk
   lost through `lose_random_perk`. Archive SQQR logs and exact save payloads.
2. PC: resume (3,1) and (3,0), inspect trigger refusal and machine removal/FX
   callback (not merely the flag); verify no duplicate callback. Exercise
   power pause/resume (`reenable_quickrevive`) before and after save and verify
   exact counters after callbacks settle. Inject a later restore failure and
   confirm exhausted-state failure exits with the round gate held.
3. Android: first verify full-runtime deployment (the observer-only loose
   script procedure is insufficient), then repeat both controls with the
   internal display on. Archive startup/save/resume/SQQR logs and video proving
   the last revive and fourth-purchase refusal. Until then Android is open.
