# Restart-stable save ordering

Owner: forge, task 771a2a79, 2026-11-01.

## Design and compatibility

The save pool has 16 slots (`mod/_savequit_store.gsc::slots`). Recency now
uses an optional `order` natural integer in the publication marker, not the
payload's `timestamp`. `_savequit_store.gsc::next_order` scans markers with nonempty identities,
including nested pending markers, and returns their maximum plus one. This is
a logical write clock: no wall clock, process identifier, extra dvar, native
primitive or `gettime()` dependency. All writers remain serialized and seek
no waits between planning and application.

The clock is published with `_gen` last under the existing inactive-bank
protocol. Failed/unpublished plans need not consume a number. Once every
clocked marker is destroyed the clock may restart: no retained newer save then
exists to misorder. It promises ordering relative to retained snapshots, not a
permanent global history. Pending writes consume order but do not change the
committed order; discard keeps the old marker. Overflow at INT32_MAX and invalid
clock values refuse the write before allocation or any key assignment.

The v1 schema, fingerprint and payload are unchanged. Absent marker `order`
means legacy rank zero. New saves rank after all legacy saves, independently of
uptime. Among legacy saves, old timestamps and physical slot ties remain the
only available ordering; chronology across already-completed legacy processes
cannot be recovered. Existing v1 saves remain readable without migration.
`timestamp` remains informational process uptime, not UTC. The schema's historic
wall-clock TODO is not edited because schema source text is fingerprinted.

`_savequit_store.gsc::allocate` evicts minimum (order, timestamp, slot), after
existing payload/index repair. `_savequit_index.gsc::after` sorts descending
order, then legacy timestamp with zero last, then slot ascending. Distinct new
publications have distinct order while retained, including identical uptime.
Repair derives metadata from payload but leaves the publication marker and
therefore its order unchanged. The index still reads only id/gen/meta.

## Offline evidence

`tools/lib/clock_tests.py`, imported by `tools/test_roundtrip`, executes the
actual GSC sources through `tools/lib/gsc_offline.js`:

- `test_two_processes_over_pool_capacity`: first process fills 16 slots at
  high uptime; subsequent fresh environments receive only persisted keys and
  perform 32 writes from zero uptime, with equal timestamps as well. Every
  iteration asserts the exact 16-row newest-first list, proving the victim
  and order across two full pool turnovers.
- `test_legacy_payload_and_index_repair_preserve_migration`: removes `order`
  from genuine v1 markers, reads an old payload, then writes beyond capacity
  at uptime zero. Checks legacy eviction order, newest-first order and rebuild.
- `test_pending_clock_and_exhaustion`: pending order survives into the next
  write without relabeling committed state; overflow/malformed order writes
  nothing and leaves the entire key table intact.

The Python contract implements the same clock and existing differential tests
compare GSC plans/keys to it. Panel tests now expect publication order where
uptime and write order intentionally disagree.

## Unverified

No PC x86 or Android AArch64 game launch was performed for this correction.
The offline runner proves source algorithms, not engine flush durability.
Device acceptance remains required for the complete Save & Quit feature.

## Verification run

- `timeout 600 tools/test_roundtrip`: 153 tests, OK (68.841 seconds).
- `timeout 600 tools/build_mod.sh --compile-gsc`: exit 0.
- `timeout 600 tools/test_build_mod.sh`: PASS.
- `git diff --check`: clean.
- Red/green: in a disposable copy with the baseline store/index from `HEAD`,
  `tools/test_roundtrip ClockTests.test_two_processes_over_pool_capacity`
  fails on the first post-restart listing (`old_15` first instead of `fresh_0`).
  The same regression passes in the full corrected suite above.

## Review iteration 2: orphan marker availability

`next_order` now reads identity first and skips an empty identity before parsing
its marker. Such a slot cannot retain a committed or pending save. `plan` also
starts with an empty marker when allocating that free slot, so stale malformed
bytes cannot block reuse or leak a stale generation into a new identity. The
Python reference applies the same rule. No payload or schema changes.

An occupied unreadable marker still refuses before allocation and writes no
keys: silently omitting it could reuse an unknown retained publication order.
Recovery is explicit through the existing `rebuild`/prune operation, which
buries the unreadable slot; unrelated retained saves keep their clock values.

Actual-GSC regressions in `tools/lib/clock_tests.py`:

- `test_empty_identity_ignores_stale_corrupt_marker`: an old readable save,
  malformed `{` marker on empty slot 10 (unrelated) or 1 (next allocation), then
  a successful fresh write; both snapshots read back and sort newest first.
- `test_occupied_corrupt_marker_refuses_until_explicit_repair`: the same bad
  marker on an occupied slot refuses with `corrupt marker`, no writes and
  identical keys. Explicit prune then permits a fresh write.

Red/green: both empty-slot subcases failed on the pre-fix GSC with
`None != 1 : corrupt marker`; both tests pass with the correction. No runtime
launch or game/profile mutation. PC and Android acceptance remains Unverified.

Fresh verification after merging current main and applying iteration 2:
`timeout 600 tools/test_roundtrip`: 163 tests OK (72.852 seconds);
`timeout 600 tools/build_mod.sh --compile-gsc`: exit 0, zero OAT warnings/errors;
`timeout 600 tools/test_build_mod.sh`: PASS;
`timeout 600 python3 tools/test_install_savequit.py`: 22 tests OK;
`git diff --check`: clean.
