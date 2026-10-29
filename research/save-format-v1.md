# Save format v1: executable offline contract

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

Prefix: `sq_<hex ASCII map asset name>_`. Each map has fixed `head`, `pending`,
and two banks `b0_0` through `b0_31`, `b1_0` through `b1_31`. Chunk value is
compact JSON `[generation, hex_payload_slice]`. The marker holds `state`,
`version`, `schema`, `generation`, `bank`, `count`, SHA-256 `digest`, and `meta`
(map, round, timestamp, character). The index adds `version` from the marker.
Console values use URL-safe base64 of the entire ASCII value, without padding;
empty values use `seta key ""`. Readers must reverse that console encoding
before interpreting JSON. `Store.keys` models decoded values, not raw getdvar
strings. Every generated command is checked against 1,022 bytes including its
name and value; unsafe payload punctuation never reaches command syntax.

Two additional keys per map, `index0` and `index1`, persist menu metadata
in their own keys. Each stores the corresponding marker (including map, round,
timestamp, character, version and state). Write the inactive bank's index after
its chunks and before publishing head. Promotion likewise updates that index
before head. `list_saves()` is the normal restart/menu path: read the directory,
head and selected index only, require exact agreement and validate metadata.
It never reads a payload chunk. Missing, stale or corrupt indexes/heads are
logged and isolated, without preventing other rows from being listed.
`rebuild()` is explicit repair: read and validate committed payloads, then
persist their index entries. Payload corruption is discovered on repair/load,
not by the lightweight menu path. Dead and pending saves are not listed.

Because script dvar enumeration is unproven, a persistent directory is required:
`sq_directory_count`, redundant `sq_directory_highwater`, and
`sq_directory_<ordinal>` retain discoverable map names. Registration first looks
for an entry with a dead or absent head and no pending marker. It replaces that
single entry directly with the new map identity, before writing the new save.
There is no separate release step and no interval in which a live identity is
removed. The prior head must already be invalidated by destruction, purge or
orphan burial. An unreadable head or payload is never proof of death; corrupt
entries and pending saves remain reserved. An unpublished registration with no
head or pending marker is reusable after interruption. Operations are serialized,
with no concurrent writer or resumption of an interrupted old operation.

If there is no reusable entry, append entry first, highwater second, count last,
before any first committed head. Use the larger valid bound; canonical decimals
in 0..4096 bound the scan. This is a concurrent reserved-entry guard, not a
lifetime identity limit: arbitrarily many sequential dead identities reuse the
same ordinal without adding directory keys. Invalid entries are isolated and
reserved because they might conceal a live identity. Within the bound, validate
every entry, log holes and duplicates, and never stop at a hole. An interruption
before a new bound leaves no published save; an interruption after highwater is
recoverable even with stale count. A replacement needs no bound change. Before
its head is published the new entry is simply not loadable; every unrelated
active entry remains discoverable without a catalogue.

`rebuild(candidates=known_map_ids)` also probes deterministic heads for an
explicit catalogue, validates payloads, and unions them with valid directory
entries. This recovers missing-entry saves without enumerating dvars or parsing
the config. The catalogue may come from installed maps or operator-supplied
known asset ids; it need not be complete. It repairs validated index keys but does not
repair counters or rewrite directory entries. An adapter must expose diagnostics
and allow a recovered save to load by map identity.

A fresh store explicitly starts with both bounds equal to zero; absence is
never interpreted as an empty store. If both bounds are absent/corrupt, directory reading
fails explicitly and registration refuses to overwrite unknown ordinals.
`rebuild` still processes supplied candidates and logs the bounds failure. Without
any catalogue, the recoverable menu is empty in that case: unknown map ids cannot
be discovered through `getdvar`. If both counters are corrupted to plausible
smaller numbers, entries beyond them likewise require candidate probing. No
checksum can recover lost map identities, and no automatic total recovery is
claimed. With a valid bound and no catalogue, intact entries on both sides of a
hole remain recoverable. Dead directory entries are reusable; 64 limits live saves. Map-derived payload
and tombstone names remain in the engine dvar table even after clearing: the
no-growth guarantee across different map identities applies to directory keys,
not the engine dvar namespace. No engine key-deletion primitive is assumed.

## Lifecycle and ordering

A committed bank is immutable until its replacement head is published. Write
into the other bank, clear unused tail chunks, publish the generation-bearing
head last (after the inactive index key). A pending new run uses that same inactive bank and its `pending`
marker, leaving the old head untouched. End of round 1 records start of round 2
into the inactive bank, then promotes its marker to head and clears pending.
There is at most one transient pending run. Generation counters never wrap;
exhaustion rejects writes. The entire payload must match head count, generation,
digest, schema, map and metadata before any gameplay application.

Round-1 quit/death in a **new** run clears pending and its inactive bank only.
A resumed run, including one loaded at round 1, has no such exception. Real
game over/exfill destroys committed immediately; down/revive does nothing.
Voluntary quit or app kill preserves committed. `without_saving` has no writes
or destruction throughout the session; callers must not schedule snapshots.

Destroy writes a dead head first, then empties both banks, pending and index keys. This
ordering also prevents a partially cleared bank from remaining loadable. It
never deletes keys or files. Later runs reuse exactly those names. The dead
marker keeps the generation counter, so its decimal width can grow by a few
bytes over the lifetime of the slot; it does not accumulate records or chunks.

On committed writes/promotion, prune oldest metadata timestamps, map name as
stable tie-break, until at most 64 live saves remain. On startup supply the
runtime installed-map set to `prune(installed=...)` to bury orphan saves. The
harness models this; no actual installed-map enumeration is implemented.

## Unverified

Ordering protects the logical key protocol, **not** the physical rewrite of
`plutonium_zm.cfg`. A kill during whole-file `writeconfig` may truncate/corrupt
the entire config, including both banks and directory. No rename, temp file,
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
   output; restart and validate both banks/directory and unrelated archived
   dvars. Record partial-file outcomes, without claiming filesystem atomicity.
3. Resolve TODO source identities and the pre-spawn gate with owl; demonstrate
   round-N spawn budget/health/count and replay inventory/map consequences on
   both targets. Only then wire capture/restore and the menu index to the codec.

## Iteration 3 verification

`tools/test_roundtrip` adds 9,000 successive real save/write/destroy cycles after
burying all saves, real purge/orphan reuse, cuts at every replacement/write and
destruction assignment, and restart listing with chunk access configured to
raise. Repair restores missing/corrupt persisted indexes; bad rows remain
isolated. Existing schema, weapon, lifecycle, generation and command-budget
checks remain in the suite. These are offline protocol tests only.

Fresh checks in this worktree on 2026-10-29:

- `timeout 600 tools/test_roundtrip`: 22 tests, OK (the prior 19 retained).
- `timeout 600 tools/test_build_mod.sh`: PASS, exit 0.
- `timeout 600 tools/build_mod.sh --compile-gsc`: exit 0, zero linker warnings
  or errors; both GSC files parsed and compiled. IWD SHA-256:
  `8de336e438011b87ba41c60d2e18a7b8244a81f757dd48a5df22258625e32922`.
- `git diff --check`: exit 0.

The earlier review's linker `Bad system call` was not reproduced here. This
build is packaging verification only, without a PC or Android game launch.
