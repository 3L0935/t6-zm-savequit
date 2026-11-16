# Performance audit of the Save & Quit mod (Android port target)

Owner: task `278a1566-7bac-410a-9fe1-f7d06d5c9ba4` (owl). This file is owned by
that task; no other task writes it.

Scope: research and offline measurement only. Nothing in `mod/` or in the tests
was changed, nothing was deployed. (P1, P2, T1, T2 have since been implemented:
results in §10.) Measured at `main` `7679934` (49 GSC files in
`mod/`, Die Rise lot 1 merged). The baseline suite passes at that commit
(`tools/test_roundtrip`: 454 tests OK, 202.7 s).

Labels used everywhere below:

- **MEASURED**: produced by the offline harness at `7679934`; reproducible with
  the command in §1.
- **ESTIMATE**: arithmetic on measured counts plus a stated assumption.
- **HYPOTHESIS**: plausible, not established; each one has an experiment in
  `Unverified`.

No wall-clock figure for the device is given anywhere in this file, because none
exists yet: see §1.3.

## 0. Summary for the implementer

1. The 20 Hz entry loop is **not** a hotspot: 23–33 script calls per tick, no
   store access, no dvar access, at most one `settext` (MEASURED, §2).
2. Script cost at the boundary and at resume is dominated, at **~90 %**, by
   one primitive: `_savequit_json::ord()` does a 95-step linear scan with one
   `getsubstr` per step (48 on average), and `_savequit_bytes::unb64()` does a
   64-step scan per character without `break`. Every hash, hex, base64, JSON
   quote and decode goes through them (MEASURED, §4).
3. Replacing those scans with tables built once per level (VM arrays, no new
   builtin) cuts `getsubstr` calls by **96–98 %** on every path: write
   1.06 M → 36 k, full read 0.82 M → 30 k, startup gate scan of 16 saves
   0.83 M → 26 k. A disposable copy with that change passes 452/454 offline
   tests; the two failures are the "refusal leaves `level` untouched" guard
   seeing the new cache field (MEASURED, §4.3). This is **proposal P1**.
4. Eviction (16 slots full, saving a new launch identity) costs **17.1 M**
   `getsubstr` and 46 `setdvar`, i.e. 16× a normal save, because `rebuild()`
   fully decodes every slot (MEASURED, §5.2). P1 brings it to 0.6 M.
5. After P1, the script share of the write freeze is small; the remaining
   suspect is the engine's whole-file rewrite of `players/config_zm.cfg`, whose
   `sq_slot*` part is 11 KB for one save and up to **181 KB** for 16 saves with
   both banks populated (ESTIMATE from measured stored values, §6). That cost is
   not measured yet (Unverified E2).
6. **Capacity finding (not performance, but blocks some optimizations):** a
   late TranZit state with the 12 bench rows recorded and one deployed turbine
   serializes to **2.6–3.4 KB**, above the store's fixed **2048-byte** bank
   (`_savequit_store.gsc::plan`, `payload.size > 256 * chunks()`), so the save
   would be **refused**. ESTIMATE on synthetic identifiers; a device read of
   `sq_diag_payload_bytes` settles it (Unverified E1). Route to the store owner.

## 1. Method

### 1.1 Tools (new, under `research/evidence/perf-audit/`, outside `mod/` and tests)

| File | Role | SHA-256 |
|---|---|---|
| `count_preload.js` | `node -r` preload for `tools/lib/gsc_offline.js`: wraps every builtin the harness exposes (`getsubstr`, `getdvar`, `setdvar`, `spawnstruct`, `newclienthudelem`, `settext`, …) and every translated mod function, counts calls, attributes builtin calls inclusively to each mod function on the stack, appends the counters to each response; adds `perf_tick`, `perf_gate`, `perf_snapshot`, `perf_primitives` ops with minimal mocks | `4873c03f…695c` |
| `run_audit.py` | Drives the real `mod/` GSC through the harness (no reimplementation): payload sizes, capture, write, read, scan, eviction, tick, gate, primitives, config footprint. Writes `results.json` | `e491ff14…a73` |
| `results.json` | Baseline counts at `7679934` | `790e473e…80a6` |
| `sim-lookup-tables.diff` | P1 applied to a disposable copy of `mod/` (never to `mod/`) | `ddf50aa6…49d7` |
| `results-sim-lookup.json` | Same driver against that copy | `a5c64503…f2b` |

Reproduce: `python3 research/evidence/perf-audit/run_audit.py` (Node v26.13.0
used). For P1: copy `mod/` and `tools/` to a scratch tree, `patch -p1 <
sim-lookup-tables.diff`, copy the two scripts, run there.

### 1.2 What the counts mean

They are counts of script-level operations executed by the offline oracle on
the real source (`gsc_offline.js` says it itself: "a source-level oracle, NOT a
T6 VM emulator"). `getsubstr` calls are the dominant builtin and the best proxy
for VM work here, because each primitive's inner loop is one `getsubstr`, one
string compare and one increment. `mod_calls` counts script function calls.
`js_ms` exists in the JSON only as a relative indicator and is **not** used in
this report.

Fixtures:

- `light`: `gsc_testkit.expected_capture()` (TranZit-shaped, 5 doors).
- `heavy`: same plus the 22 TranZit door triggers (`research/stock-maps.md`
  "zm_transit: 22 triggers"), 4 perks, 3 weapons, 5 craftables; synthetic
  origins of TranZit magnitude.
- `transit_late`: `heavy` plus one row per the 12 `buildable_trigger_think`
  registrations of `zm_transit_buildables.gsc:153-232` (piece model names from
  that file) and one deployed turbine. Origins and states are synthetic.

### 1.3 Why there is no device timing yet

`gettime()` is level time and does not advance inside one synchronous script
call: the 2026-11-01 device report for build `42df05c` read 0 ms for every
`sq_diag_*_ms` phase (`research/save-format-v1.md` "boundary log profiling
build"). The write, the gate reads and the encode all run inside one frame, so
on the device they can only show up as one long frame. A per-operation cost on
the port must be calibrated (Unverified E3) before any count below becomes
milliseconds.

## 2. Per tick: the 20 Hz entry loop (`mod/main.gsc::sq_watch_entry`)

MEASURED (`results.json` → `tick`), one iteration of the loop body in source
order, after `arm()`:

| Tick state | Script calls | `getplayers` | Button reads | `settext` | HUD alloc | Store / dvar |
|---|---:|---:|---:|---:|---:|---|
| idle (no window, no notice) | 23 | 3 | 0 | 0 | 0 | none |
| prompt window live | 27 | 4 | 1 (`meleebuttonpressed`) | 0 | 0 | none |
| confirmation notice live (first tick) | 28 | 3 | 0 | 1 | 1 (created once) | none |
| confirmation notice live (next ticks) | 24 | 3 | 0 | 1 | 0 | none |
| LOADING banner live | 31 | 3 | 5 (`interacted()`) | 0 | 0 | none |

Facts behind the table:

- `sq_boundary_prompt_tick`, `sq_gate_release_tick`, `entry::poll`,
  `provider::startup_*_tick` and `latency::entry_tick` return after a few
  `isdefined` tests when idle. No dvar is read on the tick (the prompt arm
  itself reads none either: `research/launch-prompt-cache.md`).
- `sq_first_player()` (one `getplayers()` array each) is called 3–4 times per
  tick from `main.gsc`.
- `hud::confirmation_tick` calls `settext` with the same text on **every** tick
  while the notice is live (2.5 s window, `_savequit_panel.gsc::confirmation`):
  ~50 identical `settext` per save.
- `provider::resume_if_saved()` had no caller in `mod/` (grep) and was deleted
  (2026-11-16); nothing sets `startup_pending`, so `startup_tick` always
  returns at its first test.

Verdict: not a hotspot. Two cosmetic proposals exist (T1, T2 in §7); neither is
worth a device session on its own.

## 3. HUD

MEASURED (offline mocks) and source facts:

- Per round, normal play: one `newclienthudelem` for the prompt banner
  (`hud::status`), destroyed at expiry or confirm (`status_clear` →
  `destroy`); one for "SAVING…" only if the prompt element was already
  dropped (the code reuses `player.sq_status_hud` when present); one for the
  confirmation notice, destroyed when it expires. No element survives a round:
  no per-round leak.
- The panel pool is `15 + perk_slots()` = **23** elements (`hud::pool_limit`;
  `perk_slots()` = min(`ICON_BUDGET()` + 2, `perk_max()`) = min(10, 8) = 8),
  exactly what `build()` allocates: backdrop, title, heading, message, 7
  cells, 2 prompts, inventory heading, inventory, 8 perk cells. It is allocated
  on the **first** open and kept at alpha 0 for the rest of the level
  (`player.sq_panel_pool`; commit `e1aca9e` retained it to avoid redraw
  residue). The startup choice opens it on every launch that has a save.
- Static evidence (`research/panel-hud-static-audit.md` §2,
  `HudElem_UpdateClient 0xa2b7b4`): the per-client copy keeps **31 elements per
  category**; eligibility filters state, owner and category, not alpha.
  **HYPOTHESIS:** the 23 retained invisible elements stay eligible and are
  copied every server frame (0x7c bytes each), leaving 8 positions for stock
  and map HUD in that category for the whole level. This is a capacity and
  snapshot-size question, not a CPU hotspot. Do not change it without the
  in-game inventory already prepared in `research/android-hud-pool-probe.md`
  (Unverified E6).

## 4. Primitive costs (the actual hotspot)

### 4.1 Unit costs, MEASURED (`results.json` → `primitives`)

| Primitive | Input | `getsubstr` | per input char |
|---|---|---:|---:|
| `json::ord` | all 95 printable chars | 4,560 | 48.0 |
| `bytes::unb64` | 691-char token | 45,433 | 65.7 |
| `bytes::b64` | 518 chars | 16,721 | 32.3 |
| `bytes::hex` | 256 bytes | 13,891 | 54.3 |
| `bytes::unhex` | 512 hex chars | 4,257 | 8.3 |
| `bytes::sha256` | 256 bytes | 11,651 | 45.5 (+6,507 calls to `rotr`/`shr`) |

`ord()` (`_savequit_json.gsc`) walks a 95-char alphabet with `getsubstr` until
it matches. `unb64()` (`_savequit_bytes.gsc`) walks all 64 alphabet chars for
each input char and never breaks. `hex()` builds an 8-char `hex32()` string per
byte and keeps 2 chars. `quote()` calls `ord()` per char, so `encode()` pays it
for every string in the tree.

### 4.2 Who pays it (inclusive attribution, MEASURED)

In one write of the `heavy` state (`write_again_heavy`, 1,060,992 `getsubstr`):
`json::ord` accounts for **952,938 (89.8 %)**. In one full read
(`read_heavy`, 1,149,153): `ord` 737,932 (64 %) and `unb64` 362,214 (32 %).
`codec::fingerprint` (287,206) appears in the `sequence` rows only because the
harness starts each request with a fresh `level`; in game it is computed once
by `install()` and cached in `level.sq_schema_fingerprints`, so the in-game
write is ≈ **774 k** `getsubstr` (ESTIMATE: row minus fingerprint).

### 4.3 P1 simulated: lookup tables, MEASURED on a disposable copy

Change (`sim-lookup-tables.diff`): `ord()` reads `level.sq_ord_table[c]`, built
once from the same alphabet; `hex_digit()` and `unb64()` read tables built the
same way; `hex()` emits the two nibbles with `getsubstr(digits, n >> 4, …)`
instead of `hex32()`. Output format and every byte stored are unchanged.

| Path (MEASURED) | `getsubstr` before | after | ratio |
|---|---:|---:|---:|
| capture `capture_state` | 79,129 | 1,444 | 1.8 % |
| `independent_snapshot` (heavy) | 147,673 | 4,687 | 3.2 % |
| write, 1 save, heavy (`write_again_heavy`) | 1,060,992 | 35,650 | 3.4 % |
| write, 16 saves (`write_again_full_store`) | 1,538,798 | 50,787 | 3.3 % |
| write with eviction (`write_evict_full_store`) | 17,097,970 | 602,131 | 3.5 % |
| full read (`read_heavy`) | 1,149,153 | 34,643 | 3.0 % |
| `index::scan`, 16 saves | 828,142 | 25,872 | 3.1 % |
| `listing::saves`, 16 saves | 800,174 | 25,403 | 3.2 % |
| `arm()` (fingerprint) | 294,364 | 4,670 | 1.6 % |

Script calls rise 9–17 % (one extra call to fetch the table per `ord`), while
each removed `getsubstr` also removes a compare and a loop increment, so total
VM work still drops by roughly an order of magnitude (ESTIMATE: builtin + call
counts go from ~1.18 M to ~0.17 M for one heavy write).

Offline suite on the copy: **452/454 pass**. Both failures are
`test_legacy_committed_saves_are_listed_selectable_and_refuse_without_mutation`
(v1 and v2 fixtures): the test asserts that a refused legacy load leaves
`level` unchanged except `sq_error`, and the new `level.sq_ord_table` appears.
Behavior is otherwise identical. The implementation must either build the
tables in `install()` (before any test snapshot of `level`) or extend that
test's exclusion list, explicitly.

**Capability check (port, not Plutonium).** P1 adds no builtin: it uses
`getsubstr` (guest `Scr_GetSubStr`, already used), `isdefined` (VM intrinsic)
and arrays indexed by a one-character string, a VM feature already used with
string keys by the mod (`level.zombie_vars["zombie_spawn_delay"]` in
`_savequit_capture.gsc`) and by stock (`level.buildables_built["pap"]`). No
stock-qualified call is introduced, so `mod_stock_refs.tsv` is unaffected.
**HYPOTHESIS:** string array keys are case-sensitive on the T6 VM. If they are
not, `"A"` and `"a"` collide and both `ord` and `unb64` would silently decode
wrong. The guest ELF was not available on this host
(`/tmp/opencode/t6/apk` absent), so this was not checked statically. P1 must
therefore self-test the tables once at build (for all 95 chars,
`chr(table[c]) == c`; for all 64 base64 chars, the reverse lookup) and fall
back to the current linear scan if any entry is wrong. With that guard the
change is fail-safe on both builds; Unverified E4 measures which branch the port takes.

## 5. Per save (inter-round boundary)

### 5.1 Composition of one confirmed save (ESTIMATE from MEASURED rows)

In game, the confirmed gesture runs, in one frame (`main.gsc` →
`sq_on_round_boundary_write` → `integration::round_boundary`):
`adapters::capture` (`capture_state` 79 k + `independent_snapshot` 148 k) →
`store::write` (≈ 774 k, see §4.2) → `entry::arm` (one `spawn`) →
`adapters::flush` (no-op on the port) → `store::publish_profile` (12
`setdvar` on `sq_diag_*`, always, not only in diagnostic builds).

| Step | `getsubstr` (1 save, heavy) | after P1 |
|---|---:|---:|
| capture + snapshot | ≈ 227 k | ≈ 6 k |
| `plan` (validate, serialize, sha256, hex, b64, marker/meta/clock reads) | ≈ 774 k | ≈ 36 k |
| `apply` | 11 `setdvar` | 11 `setdvar` |
| diagnostics | 12 `setdvar` | 12 `setdvar` |
| **total script** | **≈ 1.0 M** | **≈ 42 k** |

`store::next_order()` reads every slot's marker on every write: 33.6 k
`getsubstr` with 1 save, **526 k with 16 saves** (MEASURED, `gate_16saves`);
16.3 k after P1. `allocate()` → `locate()` reads every `id`.

### 5.2 Eviction (rare, worst case)

`write_evict_full_store` (16 live heavy saves, new identity): **17.1 M**
`getsubstr`, 1.32 M script calls, 7,198 `spawnstruct`, 355 `getdvar`, 46
`setdvar` (MEASURED). Cause: `allocate()` calls `rebuild()`, which runs
`read_slot()` (unb64 + unhex + sha256 + deserialize) on every live slot to
regenerate its metadata, then rewrites every `meta`. After P1: 0.60 M. The
repair is an integrity feature ("Repair before eviction: corrupt indexes
cannot hide live slots"); see §8 before touching it.

### 5.3 Stored footprint per save (MEASURED)

| State | Payload bytes | Chunks used | `setdvar` rows | Stored chars |
|---|---:|---:|---:|---:|
| light (5 doors) | 1,129 | 5 / 8 | 11 | 3,579–3,752 |
| heavy (22 doors) | 1,909 | 8 / 8 | 11 | 5,684–5,857 |
| transit_late (22 doors, 12 benches, 1 deployed) | 3,412 | **refused** (> 2048) | — | — |

Every write sets all 8 chunk keys of the target bank (unused ones to `""`),
plus `id`, `meta`, `gen` = 11 rows. Each payload byte is stored as 2 hex chars
inside a JSON array inside base64: ~2.7–3.1 stored chars per payload byte.

Payload versus open doors, MEASURED: heavy state 1,124 B at 0 doors, +~35 B per
door, 2,037 B at 26 doors, 2,106 B (over capacity) at 28. With the bench rows,
2,627 B already at 0 doors (`payload_transit_late_vs_doors`). The bench rows
are the dominant term: each `complete` row carries its piece model names as
`counts` keys (~30 chars each).

## 6. Write duration: what the freeze is made of

Two things happen in the save frame:

1. The script work of §5.1 (≈ 1.0 M `getsubstr`-equivalents today).
2. The engine's config persistence. Static evidence
   (`research/android-port.md` table, guest ELF): `Com_Frame_Try_Block_Function`
   calls `CL_WriteUserConfigIfModified 0x10203d0` when `g_dvar_modifiedFlags &
   1`; it calls `Com_WriteConfigToFile 0x664bc0`, which opens
   `players/config_zm.cfg` and runs `Dvar_WriteVariables 0x9ab578` over **all**
   archived dvars. So any save rewrites the whole file, once per frame in which
   an archived dvar changed.

Size of the `sq_slot*` part of that file (ESTIMATE: `seta k "v"` lines over the
measured stored values; the rest of the config is not counted):

| Store content | `sq_slot*` keys non-empty | Bytes |
|---|---:|---:|
| 1 heavy save, both banks written (second save onward) | 19 | 11,422 |
| 16 heavy saves, one bank each | 176 | 93,879 |
| 16 heavy saves, both banks | 304 | 181,312 |

The old bank is never cleared after a committed write (`plan()` writes only the
target bank), so after two saves on the same identity the file carries both.

**HYPOTHESIS:** after P1, the file rewrite dominates the visible freeze when
several saves exist. Nothing measured supports or refutes it yet (Unverified E2).

Consequences already certain from the evidence above:

- **Keep every `setdvar` of a save in one frame.** Spreading the rows across
  frames ("deferred write") would rewrite the whole file once per frame,
  multiplying the I/O, and would open windows where a partially published slot
  is on disk. Rejected.
- **The number of `setdvar` calls is not the lever on the port**; their
  in-memory cost is small next to one file rewrite. What matters is the total
  archived size and the script work.

## 7. Proposals, ranked

Gain columns are MEASURED offline counts unless marked otherwise; none is a
device time.

| Id | Proposal | Gain | Risk | Cost | Port capability check |
|---|---|---|---|---|---|
| **P1** | Lookup tables for `ord`, `hex_digit`, `unb64` (+`break`), direct nibbles in `hex` (§4.3), built once in `install()`, self-tested, linear fallback | −96…98 % `getsubstr` on every path: save ≈1.0 M→42 k, gate read 0.79 M→29 k, eviction 17.1 M→0.6 M | Low with the self-test; bytes on disk unchanged; existing round-trip and hash tests cover equivalence | Small: ~40 lines in two files + one test exclusion or install-time build | No new builtin; string-key arrays already used by mod and stock; case behaviour guarded (HYPOTHESIS E4) |
| P2 | Inline `rotr`/`shr` in `sha256` (and fetch `k[i]` once) | −~39 k script calls per 2 KB hash (`sha256_heavy_payload`: 39,360 calls, almost all `rotr`/`shr`); one hash per save, one per read, one at install | Low: pure arithmetic, NIST vectors already in tests (`op: hash`) | Small | Operators only |
| P3 | Cache the publication clock: scan markers once in `refresh_launch`, keep `max(order)` in `rt`, increment on each successful write, invalidate on destroy/rebuild/discard | −33.6 k (1 save) / −526 k (16 saves) per save before P1; −1 k / −16 k after P1 | Medium: a missed invalidation would publish a non-increasing clock; must stay fail-closed (fall back to the scan when the cache is absent) | Small–medium | None |
| P4 | Reuse the decoded save between the startup panel (`provider::save_state` → `store::read`) and `map_start` (`read_restore`) | One full decode at resume: −791 k before P1, −29 k after | **Medium-high**: the second read is the load gate's own digest check; reuse is acceptable only if marker generation, bank, digest and version are re-read and equal (chunks of a committed bank are never rewritten while it is committed) | Medium | None |
| P5 | Share one metadata scan at the gate: `refresh_launch` → `has_readable_save` → `listing::saves` and `hold_choice` → `index::scan` read the same `id`/`gen`/`meta` of all 16 slots | −53 k (1 save) / −800 k (16 saves) before P1; −1.6 k / −25 k after | Low | Small | None |
| P6 | `publish_profile` (12 `setdvar` on `sq_diag_*`, retained payload copy) only when `sq_diag_keys` is set | −12 archived writes and file lines per save; −1 payload string kept in `level` | Low; the device protocols in `save-format-v1.md` set `sq_diag_keys` anyway | Trivial | None |
| P7 | Clear the dead bank right after a **committed** write, in the same frame, after the marker | ESTIMATE: config `sq_slot*` part 11.4 KB → ~6 KB (1 save), 181 KB → ~94 KB (16 saves); only matters if E2 shows the rewrite is the freeze | Loses the previous generation as a forensic fallback; must never run for a pending write (the old bank is the live save then) | Small | None |
| P8 | Store layer v2: drop the hex layer (JSON-escaped payload text in the chunk) and/or larger chunks | ESTIMATE: stored chars −~50 %, chunk count for 1.9 KB 8 → ~4, **capacity ×~2 without new installer keys** (addresses the capacity finding, §0 item 6), `hex`/`unhex` work → 0 | Medium: new chunk encoding, readers must keep v1 chunks; a format change needs the owner's approval like schema v7 | High | Escaping uses existing primitives only |
| T1 | `confirmation_tick`: `settext` only when the text changes | −~50 `settext` per save | None | Trivial | None |
| T2 | `main.gsc`: one `sq_first_player()` per tick, passed down | −2/3 `getplayers` arrays per tick (40–60 / s) | None | Trivial (but `main.gsc` is the VM-only file) | None |

Recommended order: **P1 → P2 → (E1/E2 on device) → P8 or P7 according to E2 →
P5, P3, P6**. P4 only if the gate is still measurably slow after P1. T1/T2 ride
along with any other change.

What P1 does **not** change: the number of keys written, the bytes stored, the
on-disk format, the order of publication (chunks, then `id`, `meta`, marker
last), the digest verification, the readback after restore.

## 8. What must NOT be optimized

| Mechanism | Where | Why it stays |
|---|---|---|
| SHA-256 digest checked on every full read | `store::read_slot` | It is the integrity gate for resume; a torn or stale chunk must refuse, not replay |
| Marker written last; double bank; generation in every chunk | `store::plan` | Publication guarantee: a reader sees either the old committed save or the new one |
| All rows of one save in one frame | `store::apply`, called once | One whole-file rewrite; see §6 |
| `codec::validate` at capture, `deserialize` validation at read | `codec` | Fail-closed field checks; a state that does not validate is never written or replayed |
| `rebuild()` decoding every slot before eviction | `store::allocate` | Rare (16 slots full + new identity); it is what buries unloadable slots instead of evicting a good one; P1 already makes it 28× cheaper |
| Post-restore readback (`verify_player`, door readback) | `generic::restore`, adapters | Detects an engine that ignored a write; the cost is entity reads, not encoding |
| `keep_save()` re-reading the save before confirming | `integration::keep_save` | A confirmation must prove a readable save |
| Panel `recheck(row)` before loading a list row | `hud::select` | A replaced or destroyed save must not resume |
| Schema fingerprint computed from the field table, never hard-coded | `codec::fingerprint` | Design rule; it is cached per level already and P1 makes it 63× cheaper |
| `independent_snapshot` copies in adapters | `generic`, `transit`, `nuketown`, `highrise` | Prevents a saved tree from aliasing mutable state; P1 makes it ~31× cheaper |
| Installer-declared key pool | `savequit_contract.declarations()` | Undeclared keys do not persist on the port |

## 9. Resume latency

Reported on device in the task brief (not re-measured here): init ≈ 0 s, gate
≈ 2 s, panel ≈ 7.4 s, restore ≈ 2.3 s.

Script work on that path, MEASURED offline with `arm()` first so the
fingerprint is cached as in game (`gate_1save` / `gate_16saves`):

| Step (source) | 1 save | 16 saves | after P1 (1 / 16) |
|---|---:|---:|---:|
| `arm()` fingerprint, at init | 294 k | 294 k | 4.7 k |
| `refresh_launch` → `listing::saves` (first tuple) | 59 k | 807 k | 1.7 k / 25 k |
| `hold_choice` → `save_row` → `index::scan` | 55 k | 828 k | 1.7 k / 26 k |
| `provider_open_choice` → `save_state` → `store::read` (full decode) | 791 k | 827 k | 29 k / 30 k |
| **before the panel can draw** | **≈ 905 k** | **≈ 2.46 M** | **≈ 32 k / 81 k** |
| `map_start` → `read_restore` (full decode again) | 822 k | 858 k | 30 k / 31 k |
| `apply_restore`: validate + pre-restore capture + snapshot + restore snapshot | ≈ 47 k + 227 k + 148 k | same | ≈ 12 k |

So before P1 the panel is preceded by ≈ 0.9–2.5 M `getsubstr` in the gate
frames, and the restore by ≈ 1.2 M more. Whether that is a large part of the
7.4 s and 2.3 s depends on the per-operation cost (E3). If E3 shows it is
small, the remaining latency is outside the mod's script (map wait callback,
streaming), and P4/P5 are not worth their risk.

A latent cost, not seen in normal play: `hold_choice` retries
`provider_open_choice` every 50 ms while the panel is not open, and each retry
starts with a full `store::read`. If `hud::open` kept refusing, the gate would
decode the whole save 20 times per second. Caching the decoded state for the
duration of the gate (same guard as P4) removes that risk.

## 10. Results after P1, P2, T1, T2 (implemented)

Implemented by task `8b170f83-44ce-4452-bff2-519fc7368f79` (forge) on `main`
`11cf143`; the brief of that task explicitly assigns this section to it. Every
figure is MEASURED with the unchanged driver of §1.1
(`python3 research/evidence/perf-audit/run_audit.py`), output kept as
`research/evidence/perf-audit/results-after-p1p2.json` next to the baseline
`results.json` (which is left as measured at `7679934`).

What changed in `mod/`:

- **P1** `_savequit_json.gsc`: `char_tables()` builds `level.sq_lookup`
  (`.ord`, `.hex`, `.b64`, `.ok`) once per level, lazily on the first decode
  or encode, and runs `lookup_selftest()` on it: every key reads back its value,
  and `"\t"`, `"ab"`, `"g"`, `"G"`, `" "`, `"+"`, `"/"`, `"="` stay absent. A
  case-folding VM collides `"A"`/`"a"` in `.ord` and `.b64` and fails it.
  On failure `.ok` is 0, `ord`/`hex_digit`/`unb64` take the original linear
  scans (`ord_linear`, `hex_digit_linear`, the 64-step loop now with `break`)
  and one `logprint` line `sq_lookup_fallback linear scans` is written. `hex()`
  emits two nibbles directly. No builtin added; `printable()` and
  `b64_alphabet()` are now the single copies of both alphabets.
- **P2** `_savequit_bytes.gsc`: `rotr`/`shr` are inlined in `sha256()` with the
  per-shift masks precomputed (listed in the file header); the functions are
  removed (no other caller). `k[i]` was already read once per round.
- **T1** `_savequit_hud.gsc::confirmation_tick`: `settext` only when the text
  differs from `player.sq_confirmation_text` (cleared with the element).
- **T2** `main.gsc::sq_watch_entry`: one `sq_first_player()` and one
  `gettime()` per tick, refreshed only after the write's `wait 0.1`.

Unchanged and covered by the suite: keys written, bytes stored, publication
order, digest check, readback. The level-mutation guard of
`test_legacy_committed_saves_are_listed_selectable_and_refuse_without_mutation`
excludes `sq_lookup` by name only and pins its shape
(`{b64, hex, ok, ord}`, `ok == 1`), so nothing else can hide under it.
New offline tests: table vs linear vs failed-self-test equivalence with Python
references for `ord`, `hex_digit`, `hex`, `unhex` (both cases), `b64`, `unb64`,
`sha256` (`test_char_lookup_tables_match_linear_scans_and_python`), self-test
rejection of case-folded and incomplete tables
(`test_char_lookup_selftest_rejects_case_folded_tables`), and one `settext`
per text change (`test_boundary_notice_sets_its_text_once_per_change`).

| Path (MEASURED) | `getsubstr` before | after | script calls before | after |
|---|---:|---:|---:|---:|
| `capture_state` | 79,129 | 1,711 | 2,213 | 3,665 |
| `snapshot_heavy/independent_snapshot` | 147,673 | 4,687 | 7,210 | 10,000 |
| write, 1 save, heavy (`write_again_heavy`) | 1,060,992 | 35,853 | 116,779 | 52,446 |
| write, 16 saves (`write_again_full_store`) | 1,538,798 | 50,990 | 131,267 | 73,813 |
| write with eviction (`write_evict_full_store`) | 17,097,970 | 602,312 | 1,318,725 | 1,022,313 |
| full read (`read_heavy`) | 1,149,153 | 34,824 | 122,651 | 63,547 |
| gate `index_scan`, 16 saves | 828,142 | 25,872 | 26,850 | 38,857 |
| gate `listing_saves`, 16 saves | 800,174 | 25,403 | 26,078 | 37,600 |
| gate `store_read`, 1 save | 791,146 | 28,683 | 68,603 | 51,020 |
| `arm()` (fingerprint, once per level) | 294,364 | 4,937 | 52,755 | 10,030 |
| `sha256_heavy_payload` | 88,364 | 2,335 | 39,360 | 4,015 |
| `sha256_2048` | 137,280 | 2,474 | 43,243 | 4,293 |
| tick, confirmation live (next ticks): `settext` | 1 | 0 | 24 | 22 |

`getsubstr` after is within +0.1…+0.6 % of the P1 simulation of §4.3; the
difference is the one-time self-test (≈ 267 `getsubstr` on the first table
use). P2 removes ≈ 35 k script calls per hash of a 2 KB payload, which is
why script calls also drop on every path that hashes (write −55 %, read −48 %)
even though each `ord` now costs one extra call to fetch the tables.

T2 is source-level: the harness's `perf_tick` replays the loop body itself and
still counts 3 `getplayers` per tick; `main.gsc` now makes 1 call per tick
(2 on the tick that runs the write).

Suite: `tools/test_roundtrip` 457 tests OK (454 + 3 new), 37.6 s wall on this
host versus 202.7 s at the baseline, the offline oracle doing the same
scans. `python3 tools/test_mod_builtins.py` 27 OK; `tools/build_mod.sh
--compile-gsc` 0 warnings, 0 errors; `tools/test_build_mod.sh` PASS.

Still open: no device millisecond (E3), which branch the port takes (E4: read
`t6requiem_log.txt` / `games_mp.log` for `sq_lookup_fallback`; absent means the
tables are used), and the split of the freeze with the config rewrite (E2).

## Unverified

Each item names the next concrete experiment. E1–E3 are the three that decide
the ranking of everything after P1.

1. **E1 — payload size on a late TranZit run.** On the device, play TranZit to
   a state with the power switch, turbine, shield, Pack-a-Punch and jet gun
   benches complete and most doors open, set `sq_diag_keys` to `-1` (lab
   profile), confirm a save. Read `sq_diag_payload_bytes`, `sq_diag_chunks` and
   `sq_error`. Expected by §5.3: refusal with "payload exceeds fixed bank
   capacity". If so, the capacity issue goes to the store owner before any
   performance work (P8 is the candidate fix).
2. **E2 — split of the write freeze between script and file rewrite.** Two
   runs on the same save, screen-recorded at 60 fps: (a) current build; (b) a
   probe build that runs the same `store::write` twice in two consecutive
   frames (`wait 0.05` between) with a 16-save store. Count frozen frames per
   save frame. Then repeat with a 1-save store. If the freeze scales with
   store size at constant payload, the file rewrite dominates (→ P7/P8). If
   available on the device (profileable or root), `simpleperf record` on the
   app process attributes time to `Scr_GetSubStr` versus
   `Com_WriteConfigToFile`/`Dvar_WriteVariables` directly.
3. **E3 — per-operation cost on the port.** A probe that, on a key press, runs
   200,000 `getsubstr` calls in one frame, then 200,000 calls of an empty
   script function in the next press, each bracketed by `logprint` and
   screen-recorded. Convert frozen frames to µs/op. Then every count in this
   file converts to device milliseconds. Check whether the bracketed
   `games_mp.log` timestamps are wall clock during a stall
   (`save-format-v1.md` leaves it open); if they are, they replace the video.
4. **E4 — case sensitivity of string array keys on the guest VM.** Offline:
   compile a probe with gsc-tool and run it on the device: `t["A"] = 1; t["a"]
   = 2;` then log `t["A"]`. Statically, once the guest ELF is re-extracted:
   inspect the array-key path of the VM for a lowercase conversion. P1's
   self-test makes the result non-blocking, but the measurement says whether
   the port gets the fast branch.
5. **E5 — latency probe extension (multi-frame points only, `gettime()`
   works there).** Add stamps, through the existing `_savequit_latency::stamp`
   helper and declared keys, at: `provider::hold_choice` entry
   (`sq_lat_choice_scan_begin`), after `save_row` (`sq_lat_choice_scan_end`),
   after `save_state` (`sq_lat_choice_read_end`), `map_start` before and after
   `read_restore` (`sq_lat_restore_read_begin/end`), before and after
   `apply_restore` (`sq_lat_apply_begin/end`), and one frame counter
   (`level.sq_lat_entry_ticks` already exists) sampled on both sides of the save
   frame. A difference of 0 ms with a jump in wall time (video) identifies a
   one-frame script stall; a difference > 0 ms identifies waiting.
6. **E6 — HUD copy occupancy with the retained panel pool.** Run the prepared
   `research/android-hud-pool-probe.md` protocol with the pool closed after the
   startup choice and count eligible elements in the default category. If the
   23 hidden elements are counted, decide with the HUD owner whether to destroy
   the pool after the startup choice (the residue that motivated retention must
   be re-tested at the same time).

Not established here: any device millisecond; the share of the 7.4 s panel
latency due to script work; the bench-row count and identifier lengths of a
real TranZit capture; whether `vehicle_buildable_trigger_think` rows end up in
`level.buildable_stubs`; filesystem behaviour of the config rewrite (truncate in
place versus temporary file).
