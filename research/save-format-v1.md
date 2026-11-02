# Save format v1: executable offline contract

Storage implementation update: [storage-core-gsc.md](storage-core-gsc.md)
supersedes this report's old 64-slot/32-chunk capacity and future-GSC wording.
The current Python reference uses 16 slots and 8 chunks of 256 bytes per bank,
with archived keys declared by the installer and runtime `setdvar` writes.
The remainder below is retained as historical protocol rationale.

Owner: forge, task 12542700, 2026-10-29. This is project-owned protocol design,
not newly discovered engine behavior. Supersedes the obsolete per-map-file,
unlink, truncation and temporary-file wording in the original task brief.
The binding input is `docs/SPEC-v1.md` §§4–5 and elo's pre-execution correction.
No game/profile was written, no game launched, no native analysis performed.

## Evidence used, with build boundaries

- `engine-notes.md` §1: Android AArch64 ELF32 guest scoreboard descriptors and
  setters `ClientScr_SetScore 0x6424c4`, kills `0x641d14`, downs `0x6414c4`,
  headshots `0x641a18`; independently matched PC x86 setters `0x81fb70`,
  `0x81fc30`, `0x81fd50`, `0x820190`. These support candidate script fields,
  not arbitrary raw memory restoration.
- Same report: guest primary getter `0xa17ac4`, clip `0x870d64`, stock `0x871184`;
  PC counterparts `0x4f7870`, `0x825950`, `0x8259f0`. Logical primaries must be
  filtered; two native held-record slots are not a valid inventory schema.
- Same report's hashed PC `_zm_buildables.gsc`: `player_finish_buildable 0x5a34`
  writes `level.buildables_built`; `_zm_hackables_doors.gsc::door_hack 0x524`
  sets `self.door._door_open`. These are partial source candidates only.
- `resume-sequence.md`: frozen PC `_zm.gsc::init_levelvars:835–839` and
  `round_think:3400–3401,3459–3460`. `level.round_number` is a sourced script
  field; `start_of_round` is after spawning, not a safe gate. Android parity
  and runtime hook installation are unproven.
- `plutonium-gsc-api.md` and its retained artifact audit distinguish static
  archived-dvar reachability from contradictory PC restart accounts.
  `engine-notes.md` §4 cites guest `scrpluto_cmdExec`'s 1,022-byte formatting
  bound and `Dvar_SetA_f 0x9aa708`, `Com_WriteConfig_f 0x664bc0`.
  SPEC records the operator's positive PC account; this task does not resolve
  its provenance or claim Android restart acceptance.
- `bo3-savequit.md` exposes no usable T6 serializer or exact BO3 match schema.
  No BO3 implementation detail was inferred from advertised features.

All remaining source questions stay `TODO:owl:...` in the sole schema.
`stock-maps.md` supplies map replay warnings, not portable runtime identifiers.

## Wire representation

The reference encoder is `tools/lib/savequit_contract.py`; test entry is
`tools/test_roundtrip`. No third-party module, engine JSON API or native hash
primitive is assumed. Porting the codec/hash to GSC is future implementation.

Payload: ASCII compact JSON object with `version`, `schema` and ordered
`fields` pairs. Each field is driven by `_savequit_schema.gsc`; the reader
requires the same ordered keys and validates types before exposing state.
Vectors retain numeric values (no coordinate rounding). Identifiers and menu
metadata are printable ASCII up to 128 characters. Map keys are case-sensitive
asset names `[a-zA-Z0-9_]{1,64}`; runtime mapping to these names remains TODO.
Exactly two ordered weapon slots are mandatory. Each is either JSON `null`
(empty, no weapon/ammo/upgrade to replay) or a four-member record
`{id, clip, reserve, upgrade}` with a nonempty id. Empty strings and partial
records are rejected. `[weapon, null]`, `[null, weapon]` and `[null, null]`
round-trip; the latter is the schema default, not proof that a live unarmed
player can be restored. Replay must skip null slots. Integers are nonnegative signed-32-bit,
round is positive, vectors contain three finite numbers. Booleans are not ints.
The limit is 32 chunks of 320 raw bytes per bank (10,240-byte payload).
Overflow or an oversized command is rejected before writing any key.

## Fixed physical pool (iteration 4)

This section supersedes the earlier map-derived namespace and directory model.
There are exactly 64 addressable slots. Slot ii owns `sq_slot<ii>_id`, `_gen`,
`_meta`, and `_c0` through `_c63`. Two banks of 32 chunks preserve the existing
10,240-byte payload bound. Thus the complete namespace has 4,288 possible keys,
not a few hundred. No player action can create another name. The fresh key
table is strictly empty; absent slots read as free, with no bootstrap writes.
Engine capacity for this bound remains unverified, not inferred from PC tests.

`_gen` is the publication marker: state, version, schema fingerprint, generation,
bank, count and digest. A pending marker is nested in it, preserving the committed
marker; `pending_generation` prevents reuse while pending exists. `_meta` holds
bank-indexed map, round, timestamp, character and generation. List reads only
identities, markers and metadata, never chunks. A stale index is diagnosed and
isolated until explicit repair. Metadata is derived and is not required to read
the payload: repair recreates it from validated state.

Chunks are JSON `[generation, hex_payload_slice]`. Console values use URL-safe
base64 without padding; empty values use `seta key ""`. Store.keys represents
decoded values. Every command is checked against 1,022 bytes before publication.
Write inactive chunks, then identity and metadata, then `_gen` last. Interruptions
leave the prior committed payload loadable or no published replacement. Commands
are serialized; there is no concurrent writer or replay of interrupted plans.

Allocation finds the map's existing slot or the first free identity. If full,
repair indexes from payload, count live markers independently of metadata, bury
unreadable slots with a diagnostic, and replace the oldest remaining committed
save (slot number breaks equal timestamps). Pending-only slots stay reserved.
No index corruption can permit a 65th save: every write addresses one of 64 slots.
Rebuild scans those slots without a map catalogue. An installed-map set is needed
only to bury orphan maps on startup.

Destroy invalidates `_gen` first, clears chunks and metadata, then identity last.
It writes a fixed dead marker with generation zero; subsequent reuse starts a new
identity lifetime. No unlink, truncation, temp file, direct config rewrite or key
deletion is involved. Round-1 new-run quit/game over clears pending only; the old
committed remains. Promotion publishes a fresh start-of-round-2 snapshot through
the same inactive-bank protocol. Resumed-run game over and exfill destroy the
slot; down/revive, voluntary quit and app kill preserve committed. Without-saving
runs never call write and their lifecycle events make no changes.

## Verification

`tools/test_roundtrip` contains 25 offline cases, porting lifecycle/schema,
null weapons, generation corruption, publication cuts, metadata-only listing,
repair, orphan burial, safe command encoding and tombstone reuse. Directory-only
cases are replaced by physical-pool cases. The three regressions start from an
empty dictionary, write/destroy 9,000 different identities while comparing the
entire key-name set, and fill 64 slots with one corrupt index before adding a
65th identity. A separate case covers an unreadable payload in that full pool.
These checks model key assignment interruptions, not engine file durability.

Fresh worktree verification on 2026-10-29:

- `timeout 600 tools/test_roundtrip`: 25 tests, OK.
- `timeout 600 tools/build_mod.sh --compile-gsc`: exit 0, zero warnings/errors.
- `timeout 600 tools/test_build_mod.sh`: PASS.
- `git diff --check`: clean after removing trailing whitespace.
- Synthetic committed-plus-pending command maximum: 881 bytes (cap 1,022).

## Unverified

Ordering protects the logical key protocol, **not** the physical rewrite of
`plutonium_zm.cfg`. A kill during whole-file `writeconfig` may truncate/corrupt
the entire config, including both banks and slot identities. No rename, temp file,
unlink or manual config rewrite exists in this design. The harness interrupts
between key assignments, not inside the engine's file writer. A future engine
adapter must establish command queue/drain and flush acknowledgement, with
chunks durable before publishing a head, and report save failure before exit.
Neither loss of the previous save nor unrelated config corruption can be ruled
out by generation counters alone.

The schema and reference codec are not a runtime serializer acceptance claim.
The GSC registry compiles, but its source candidates, getters/setters and map
adapters have not been exercised in either build. Hashing, base64, capacities,
full equipment/perk effects and restore legality remain integration work.

Next three experiments:

1. Run fresh-nonce isolated writer/reader probes on PC and Android, with process
   chronology and deployment hashes. Accept only a read before any setter in
   the new process; measure permission failures, maximum name/value count and
   all generated command encodings.
2. Interrupt actual writes at chunk/marker/flush boundaries and during config
   output; restart and validate both banks/slot identities and unrelated archived
   dvars. Record partial-file outcomes, without claiming filesystem atomicity.
3. Resolve TODO source identities and the pre-spawn gate with owl; demonstrate
   round-N spawn budget/health/count and replay inventory/map consequences on
   both targets. Only then wire capture/restore and the menu index to the codec.

## Port write path: declared keys, `setdvar`, engine flush (2026-10-29)

The port does not need `cmdexec`. Measured on the phone (see
`android-port.md`): the engine flushes archived dvars itself, and a key only
persists if it already exists in `players/config_zm.cfg` with the archive bit.

Consequences on the contract:

- **The pool is declared once, by the installer.** `tools/install_save_keys.py`
  appends every pool key as `seta <key> ""`, idempotently, without rewriting the
  player's lines; `--verify` reports what is missing and `--dry-run` shows the
  block. `declarations()` in `tools/lib/savequit_contract.py` is the single
  source of that key list, so the installer and the runtime cannot drift.
- **Runtime writes with `setdvar` only** (`write_call()`), then lets the engine
  flush. No console command, so the 1,022-byte budget of the `cmdexec` route no
  longer applies; the only per-value bound left is the dvar capacity, which the
  capacity probe measures.
- **The invariant that matters is now testable offline**: every key the store
  ever touches must be in `declarations()`, otherwise a save would be written to
  a key that silently forgets it. `tools/test_roundtrip` asserts exactly that.
- `console_command()` stays for the PC route and as a fallback, with its
  1,022-byte check.

The pool size is still the `64 slots × (identity, generation, metadata, 2 ×
chunks)` shape. Once the capacity probe fixes the real per-value size, `MAX_CHUNKS`
can drop sharply, which shrinks both the install block and the per-flush file
size.


## 2026-11-01: boundary profiling instrumentation

Owner: forge, task a4d1ec70. `_savequit_integration::round_boundary` and
`_savequit_store::{plan,append,write,publish_profile}` now publish diagnostic
dvars after successful boundary publication. `tools/lib/savequit_contract.py`
adds their declarations to the installer. All durations use `gettime()` in
milliseconds: `sq_diag_capture_ms`, `sq_diag_json_ms`, `sq_diag_encode_ms`
(hex plus base64), `sq_diag_write_ms`, and `sq_diag_flush_ms`.
`sq_diag_plan_ms` covers the whole plan including serialization, SHA-256,
encoding, allocation and the comparison, so it overlaps other durations.
`sq_diag_chunks` counts payload chunks; `sq_diag_keys` counts storage writes
including the marker, metadata and any eviction clear; `sq_diag_payload_bytes`
is serialized length and `sq_diag_stored_bytes` sums written value lengths.
`sq_diag_identical` compares corresponding 256-byte payload slices with the
previous successful boundary in this level; `-1` means no comparable in-memory
previous boundary. It does not compare encoded stored values: each chunk also
contains its new generation (`_savequit_store.gsc::plan`). The diagnostics
are written after the measured flush and do not acknowledge disk durability.

No before/after phone timing was collected. On 2026-11-01 ADB listed an
SM_F971B with package `com.t6requiem.bo2arm`, but the foreground activity was
the launcher and no instrumented match was run. Android's registered flush is
a no-op (`_savequit_main.gsc::sq_flush`); `sq_diag_flush_ms` does not measure
the engine's later automatic config persistence. Existing source evidence says
`gettime()` is level-relative (`state-capture.md` §3), not that it advances
inside a single synchronous VM invocation. A zero duration therefore cannot
be interpreted as zero wall-clock cost without a separate validation.

### Unverified

1. With a backed-up disposable profile, install the compiled build and declared
   diagnostic dvars, then record at least two consecutive boundaries on Android.
   Pull the archived config and retain the diagnostic values and recording.
2. Compare total visible frame stall with the phase dvars. Validate that
   `gettime()` advances during a single synchronous phase; if not, use a
   supported independently verified wall-clock probe before ranking hotspots.
3. Only after identifying the hotspot, implement and test a targeted change;
   repeat the same trace and interruption/relaunch tests. No reduction below
   one second, kill recovery, or measured flush floor is established here.

## 2026-11-01: boundary log profiling build

Owner: forge, task a4d1ec70. The Android device report for build `42df05c`
recorded capture, JSON, plan, encode, write and flush as 0 ms, with 4 payload
chunks, 11 keys, 806 payload bytes, 2731 stored bytes and 0 matching slices.
Those zeros do not establish wall time. The reported Buried comparison had no
save adapter and no observed movement correction; TranZit with publication did.
The maps differ, so this observation alone does not isolate a particular call.

Correction: `logprint` is observable in the active match's
`mods/DLC5/games_mp.log`, not `t6requiem_log.txt`; the earlier claim that it did
not reach a usable log was wrong. The reported run contained 8,486 SQDIAG lines;
the original device log is not included here. The log timestamp's wall-clock
behavior during a server stall still needs validation.

For a planned, backed-up device test, set the already declared `sq_diag_keys`
to `-1` in the lab profile before starting the match. This enables SQPROF for
one successful boundary; `publish_profile` replaces it with the key count.
An unsuccessful capture leaves the sentinel in place. Restore the original
profile after the test. Extract `SQPROF` lines with their leading timestamps from
`mods/DLC5/games_mp.log`, preserving all intervening lines and the full original
log. Each line is `SQPROF <phase> <gettime()>`; use the bracketed log timestamp,
not the trailing game clock, for differences. Pair each `_before` with its
corresponding `_after` in order. `plan` includes JSON, encoding and allocation;
hex and base64 pairs occur repeatedly within it. `write` encloses individual
`write_<key>` pairs; the `_gen` key is the final publication marker for a normal
plan. `diag` measures diagnostic dvar publication, `notice` and `arm` follow it.
A long interval within a pair identifies where elapsed log time accrued, including
logging overhead. A long interval from one pair's end to the next pair's start
identifies the intervening code, not by itself a config flush: confirm the engine
cause with an independent trace. Logging and timestamp precision can perturb or
hide short calls; compare a baseline and a profiling run on the same map/profile.
No PrintLine is used. The trace is enabled only by the sentinel; no new dvar or
save format is introduced. The key assignments and their order are unchanged.

### Unverified

1. Capture a complete Android SQPROF trace and an external recording of the
   same boundary; validate log-clock progression during the observed correction.
2. Rank paired and intervening intervals, including diagnostic writes, and compare
   against an equivalent uninstrumented run to quantify observer overhead.
3. Only then choose an optimization, remeasure, and test interruption/relaunch
   across pending and committed publication on PC and Android. No sub-second
   result, durable flush, or kill recovery is established by this build.

## 2026-11-02: boundary write isolation switch

Owner: forge, task 74eeefa8. The installer declares `sq_skip_write` as `0`
without overwriting an existing declaration. At `1`, `_savequit_integration::
round_boundary` captures and displays the usual success notice but skips the
store, profile publication and flush; that notice is deliberately simulated and
does **not** mean a save was written. `sq_diag_boundary`, `sq_diag_capture_done`
and `sq_diag_write_skipped` or `sq_diag_write_done` are logged in order. The
`main.gsc::sq_watch_diag_round` listener logs `sq_diag_next_round` on the next
`start_of_round`, which is after spawning (see `resume-sequence.md`). The write
run enables these markers with the existing `sq_diag_keys=-1` sentinel.

For a future planned device test, back up the profile and existing save, install
the same build and declarations, and use the same map, starting conditions and
player route for both runs. Avoid a replacement startup that writes a pending
save: use a fresh map slot, or resume an existing save. Record the screen and
preserve each complete active `mods/DLC5/games_mp.log`. In the lab config set
`sq_diag_keys` to `-1` before each run; set `sq_skip_write` to `0` for the first
run and `1` for the second. Play through the same first boundary in each run,
then leave without dying; restore the backed-up profile after the experiment.
Filter `sq_diag_` lines while retaining their original order and timestamps,
and align them with the screen recording. Require boundary, capture, write
done/skipped, then next-round markers for the same round; a missing marker,
failed capture or different conditions invalidates the comparison. Compare the
visible correction and delay between runs. If they disappear with writes
skipped, the publication path (including engine config handling) is implicated;
that comparison alone cannot prove the engine flush itself. If they remain
similar, the transition or another shared operation is implicated, not proven.
If results differ ambiguously, repeat under matched conditions and investigate
with an independent engine trace.

### Unverified

No device run or latency measurement was performed for this switch. The marker
ordering, actual notice and correction still require observation on Android;
offline execution and compilation cannot establish engine timing or causality.
