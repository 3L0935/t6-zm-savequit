# GSC storage core: offline implementation evidence

> **Superseded in part (2026-11-11):** the chunk layout, the 2048-byte bank
> limit and the 1024-character value cap described here are replaced by bank
> layout 2 (6016 bytes, 1020-character cap): `docs/SPEC-v1.md` §4.5 and
> `research/save-bank-extension.md`. Layout 1 remains the read path for older saves.

Owner: forge, task 331ef24a-9b09-4e64-96da-2be950720751, 2026-10-29.
This document owns the storage implementation findings. It supersedes the
64-slot/32-chunk and future-GSC wording of `save-format-v1.md`; it does not
supersede its gameplay source evidence. This is project-code evidence, not a
new claim about the engine or Android restart durability.

## Binding input and route

The task supplies the validated port route: predeclare archived keys once in
`players/config_zm.cfg`, update them with `setdvar`, let the engine flush, never
use PrintLine, and cap every dvar value at 1,024 characters. The existing Python
reference is unchanged: `SLOTS = 16`, `MAX_CHUNKS = 8`, `CHUNK_SIZE = 256`.
The 304 names from `declarations()` match every GSC-addressable key exactly.
No map-derived key names, command execution, explicit config write or native
patch was added. Existing project source evidence was reused (mod-any-game
source-of-truth workflow), without scanning/reversing the engine again.

## Produced code

- `mod/_savequit_json.gsc`: explicit typed JSON tree, ASCII string escaping,
  bounded-depth parser rejecting duplicate keys and malformed input.
- `mod/_savequit_bytes.gsc`: SHA-256, hexadecimal payload slices, canonical
  unpadded URL-safe base64. No native JSON/hash assumption.
- `mod/_savequit_codec.gsc::fingerprint/serialize/deserialize/validate`: iterate
  the unique schema, validate types and ordered fields, reject version/schema
  mismatches. Fingerprint is computed from the registry and cached per level.
  Decimal vector magnitudes are checked lexically against 3.4028235e38 before
  any native float conversion. Number lexemes retain exact JSON precision.
- `mod/_savequit_store.gsc::plan/apply/read_slot`: inactive-bank writes and
  publication last, generation exhaustion/mixing checks, payload digest and
  identity checks, full preflight of encoded value lengths.
- Same file `discard_pending/promote/clear_plan/rebuild/allocate/prune`:
  committed/pending separation, promotion from a fresh snapshot, tombstone
  before clearing, repair from payload, unreadable-slot burial, oldest-save
  replacement with slot-number tie break, pending-only reservations and
  optional orphan-map purge.

`main.gsc` remains inert. These are explicit library APIs for future callers,
not live state capture or gameplay restoration. `mod/README.md` defines the
state-tree and diagnostic API. Failure returns undefined and records
`level.sq_error`; a failed read exposes no partially restored state.
Unknown craftable identity validation remains a replay-adapter responsibility;
this storage layer validates the shape of identity maps only.

## Reproducible verification

Retained output: `research/evidence/storage-core-offline.txt` (test names,
compiler/build results and source SHA-256 digests).

Commands run in this isolated worktree, without deployment or dependency install:

```sh
timeout 600 tools/test_roundtrip
timeout 600 tools/build_mod.sh --compile-gsc
timeout 600 tools/test_build_mod.sh
git diff --check
```

Results: 38 tests OK (28 existing reference cases, 10 new GSC differential
cases); all six GSC files parsed/compiled; OAT zero warnings/errors;
build fail-closed guards PASS; whitespace check clean.

`tools/lib/gsc_offline.js` translates the project's restricted GSC syntax into
JavaScript and provides only language/builtin shims (array size, structs,
substring, dvar IO). The JSON codec, hash, transport, schema and slot decisions
execute the actual GSC source. `gsc_storage_tests.py` compares encoded plans
and complete dvar tables against Python, rather than calling the Python codec
as a substitute for GSC. It exercises all schema fields, empty weapon slots,
escaping, schema fingerprints, SHA boundary vectors, malformed fields/markers,
mixed generations, digest corruption, value caps, generation exhaustion,
pending/promotion/discard, every publication/destruction cut, repeated pending,
full pending-only capacity, corrupt metadata/payload recovery, oldest eviction,
orphan purge, tombstone reuse and exact installer key-set equality.

The first compiler invocation rejected slash-separated module paths; switching
to GSC backslash paths resolved it. A first differential-runner invocation
mistook indented calls for function definitions; brace-depth recognition
resolved it. Final outputs above are fresh after both corrections.

## Unverified

The source runner is not a T6 bytecode VM. It cannot establish VM integer
arithmetic, script execution budget, reference semantics, builtin behavior,
packaged script loading or phone execution. gsc-tool verifies syntax and
bytecode generation, not those runtime properties. PC is 32-bit x86; the
Android build uses a recompiled AArch64 ELF. No new native finding is claimed
for either build in this task.

Capture must construct the typed tree and explicitly choose number conversion;
the serializer preserves supplied decimal lexemes, but cannot recover precision
already lost by a future capture adapter. All writes must be serialized. The
protocol tolerates interruptions between dvar assignments, not arbitrary
whole-config truncation or loss of buffered writes. No flush acknowledgement
is available in this implementation. Integration must not promise physical
crash atomicity or quit immediately on the assumption that `setdvar` is durable.

Next three experiments:

1. In a backed-up isolated PC profile and Android test profile, invoke this
   compiled library with the same synthetic tree. Read tokens before any
   setter in a separate process and compare them with the retained Python
   vectors; capture deployment hashes and safe diagnostics.
2. Measure VM execution time/watchdog behavior for a full 2,048-byte payload,
   full pool repair and repeated writes. Verify actual signed-32-bit SHA
   operations, array/struct reference semantics and the exact 1,024-value cap.
3. Interrupt real runs at inactive chunk, metadata and publication boundaries,
   then during the engine config flush. Restart both targets, verify committed
   payload and unrelated config, and record flush/truncation outcomes before
   integrating a quit action.
