# Save bank extension: the real limit and layout 2

Owner: researcher, card t_8a60606f, 2026-11-11. This file is owned by that card.
Read-only work: repo, guest ELF and PC exe disassembly, one `adb pull` of
`players/config_zm.cfg`. Nothing was written to the phone, nothing was launched,
`mod/` is untouched. The trigger is the overflow measured in
`research/prison-craftables.md` §9.2 (worktree `.worktrees/t_9ffdb08e`, commit
`0877950`): a late Mob save needs 2240 bytes in v8 against a 2048-byte bank.
The storage contract being extended is `research/storage-core-gsc.md` (current)
over `research/save-format-v1.md` (historical rationale) and `docs/SPEC-v1.md`
§4-§5.1; it is cited here, not repeated.

Builds: guest `t6zm_guest.elf` from T6Requiem **Beta 2.3** (sha256
`ea0004e4…eeba`, versionCode 27, the build installed on the phone since
2026-11-10 12:03), PC `t6zm.exe` sha256 `2aff340f…`. Every native finding below
names its build.

## Executive summary

1. **The 2048 limit is ours**: `chunks() = 8` times a 256-byte slice
   (`mod/_savequit_store.gsc:4,327,349`), and each 256-byte slice uses only
   691-703 of the 1023 characters the engine keeps per dvar.
2. **The engine limits are 1023 characters per value** (setdvar truncates
   silently, guest `CleanDvarValue 0x6428a4`, PC `0x83cf3a`) and **8191
   characters per GSC string** (concat raises a script error, guest
   `Scr_EvalPlus 0x920ebc`).
3. **New ceiling: 6016 bytes** per save (8 chunks x 752 bytes, "layout 2":
   base64 of `"<generation>:" + raw slice`). That is 2.9x today, and 1.76x the
   largest measured state (late TranZit, 3412 B).
4. **Cost: zero new keys** (same 304 declared keys, no installer re-run), the
   same 11 `setdvar` rows per save, about half the stored characters per save
   (measured on the 6 real phone saves), and an estimated 4x less script work
   to encode.
5. **Named refusal**: `payload exceeds bank capacity (6016 bytes)`, raised by a
   bounded serializer before any string can reach the 8191 crash bound and
   before the first `setdvar`. The previous committed save stays intact and the
   HUD shows `ROUND N NOT SAVED`.

## 1. Where 2048 comes from

| Layer | Bound | Evidence | Does it set 2048? |
|---|---|---|---|
| Our chunk count | 8 chunks per bank, 2 banks, stride 8 | `mod/_savequit_store.gsc:4` `chunks() { return 8; }`; Python `tools/lib/savequit_contract.py:55` `MAX_CHUNKS = 8` | **Yes**, factor 1 |
| Our slice size | 256 payload bytes per chunk | `_savequit_store.gsc:349` `count = int((payload.size + 255) / 256)`, `:393-397` slices of 256; Python `:54` `CHUNK_SIZE = 256` | **Yes**, factor 2 |
| Our refusal | `payload.size > 256 * chunks()` | `_savequit_store.gsc:327` `fail("payload exceeds fixed bank capacity")`; Python `:331-332` | **Yes**, this is the 2048 |
| Our transport | hex (x2), JSON `[gen,"hex"]` (+5..15), base64url (x4/3) | `_savequit_store.gsc:392-401` then `append()` `:179`; `_savequit_bytes.gsc:73-118` | Consumes the budget: 256 B -> 691-703 chars, about 2.7 stored chars per payload byte |
| Our value cap | token <= 1024 chars | `_savequit_store.gsc:182`; `_savequit_bytes.gsc:127`; Python `:56` `DECLARED_VALUE_CAP = 1024` | No, and it is **off by one** against the engine (below) |
| Engine, one dvar value | **1023 chars**, silently truncated | guest 2.3 `GScr_SetDvar 0x79dc98` copies the value through `CleanDvarValue 0x64280c` into a stack buffer; the loop stops at `0x6428a4 cmp w0, #0x3fe` (1023 chars) then writes NUL. PC `t6zm.exe` setdvar handler `0x83ce80`, inline copy, `0x83cf3a cmp edi, 0x3ff`. Both also turn `"` into `'`. `research/evidence/save-bank-extension/engine-bounds.txt` | No: the current chunk uses at most 703 of 1023 |
| Engine, one GSC string | **8191 chars** | guest 2.3 `Scr_EvalPlus 0x920d48`: `len(a) + len(b) + 1 > 0x2000` (`0x920ebc`) -> `Scr_Error("cannot concat \"%s\" and \"%s\" - max string length exceeded")` (string `0x12179c8`, call `0x9210f0`). PC carries the same message (`t6zm.exe` file offset `0x7c3c28`) | No, but it is the hard ceiling for a payload built as one string |
| Config line on reload | >= 1043 bytes read back intact | phone config, §2 | No |
| Key count | 304 declared keys (16 slots x 19) | `savequit_contract.py:534-546`; phone config §2 | No |

The bound was chosen in commit `b190986` ("The phone stores a 1024-character
dvar and segfaults on 8192"). Both halves of that sentence need correcting:

- The phone stored **1023** characters of the 1024 written: the probe builds
  exactly 1024 `X` (`tools/probe/android-cap/zzz_sq_cap.gsc`, `sq_rep` doubles
  from 1), and the config holds 1023 (§2). That is `CleanDvarValue`.
- The 8192 crash was not a dvar write. `sq_rep(8192)` concatenates two
  4096-char strings, 8193 > 0x2000, which is the `Scr_EvalPlus` error path.
  `setdvar` itself cannot overflow: `CleanDvarValue` is bounded. The exact
  crash instruction is Unverified (below); the observed `x0 = "XXXX"` fits the
  error message being formatted with two 4096-char arguments through `va()`,
  which is bounded to 1024 (`va 0xeed090`, `_vsnprintf(.., 0x400, ..)`, result
  `> 0x3ff` -> `Com_Error`).

**Verdict:** the 2048 limit is a product of our own constants. The engine leaves
a third of every chunk key unused, and the transport doubles the payload before
base64. The extension is possible without engine work, up to the 8191 string
bound (§7).

## 2. What the phone accepts (read only)

Commands (2026-11-11):

```
$ adb -s 192.168.1.134:40805 shell 'dumpsys package com.t6requiem.bo2arm | grep -E "versionName|versionCode|lastUpdateTime"'
    versionCode=27 minSdk=26 targetSdk=35
    versionName=Beta 2.3
    lastUpdateTime=2026-11-10 12:03:07
$ adb -s 192.168.1.134:40805 shell 'ls -la /storage/emulated/0/Emu/pluto_t6_full_game/players/'
-rw-rw---- 1 u0_a336 media_rw 74191 2026-11-10 12:56 config_zm.cfg
$ adb -s 192.168.1.134:40805 pull /storage/emulated/0/Emu/pluto_t6_full_game/players/config_zm.cfg
$ research/evidence/save-bank-extension/inspect_config.py config_zm.cfg
```

Full output: `research/evidence/save-bank-extension/config-audit-2026-11-11.txt`
(config sha256 `450bd6ab…f58c`). Key lines:

```
seta lines: 801; longest line: 1043 chars
sq_slot keys: 304 (16 slots, chunk index c0..c15), chunk keys: 256, non-empty chunk values: 50
longest sq_slot value: 691 chars
  t6sq_cap1024: 1023 chars, alphabet ['X']
  t6sq_cap512: 512 chars
  t6sq_cap2048 / t6sq_cap4096 / t6sq_cap8192: 0 chars
  slot ver bank count payload digest
  00  v5  1    7      1661  OK
  01  v6  0    7      1696  OK
  02  v6  0    5      1109  OK
  03  v7  1    5      1238  OK
  04  v6  0    4       805  OK
  05  v7  0    4       950  OK
```

What this establishes:

- **304 `sq_slotNN_*` keys exist**: 16 slots x (`id`, `gen`, `meta`, `c0`..`c15`),
  exactly the installer set. 256 are chunk keys, 50 hold data.
- **Longest save value: 691 characters.** All six live saves (v5 to v7) decode
  and match their marker digest: no current save is truncated.
- **A longer value has been written without damage**: `t6sq_cap1024`, 1023
  characters, on a 1043-byte config line. The file was rewritten by the engine
  after the 2.3 install (mtime 12:56 > install 12:03), and the writer emits the
  in-memory values, which came from reading this file at boot. So a 1043-byte
  line survives read, then rewrite, on build 2.3 (and on 2.1 before it).
- **Nothing longer than 1023 can be stored**: `CleanDvarValue` caps it (§1).
  The three larger probe keys are empty, consistent with probe v1 crashing in
  the same script frame as their `setdvar` (no `wait` between them), before
  the per-frame flush (commit `b190986` message; flush timing inferred).

## 3. What breaks today when a save is too large

Three regimes, by payload size P (the JSON from `codec::serialize`):

| P | Behaviour | Evidence |
|---|---|---|
| <= 2048 | Saved. | 6 live saves, §2 |
| 2049 .. 8191 | **Named refusal, no write.** `plan()` fails at `_savequit_store.gsc:327` before any row is built; `write()` returns undefined without calling `apply()` (`:422-425`); the boundary path reports `round_boundary: payload exceeds fixed bank capacity` and shows `ROUND N NOT SAVED` (`_savequit_integration.gsc:384-390`, `_savequit_panel.gsc:352`). The previous committed save is untouched. | Offline: `tools/test_roundtrip GSCStorageTests.test_buildables_overflow_keeps_committed_generation GSCStorageTests.test_boundary_publication_refusal_shows_failure` -> `Ran 2 tests ... OK` (run 2026-11-11 in this worktree) |
| >= 8192 | **Script error inside the serializer, before the size check.** `json::encode` (`mod/_savequit_json.gsc:154-170`) grows `out += value`; the concat that crosses 8191 hits `Scr_EvalPlus`' error path. On the phone this error class crashed the process (probe v1). | Guest `0x920ebc`; probe history §1 |

Consequences:

- Today there is **no silent truncation** and **no partial write**: overflow is
  refused before the first `setdvar`, so the two-bank publication protocol
  keeps the last good save.
- But the refusal **freezes progress**: every later round of that run is
  refused too, and resuming lands on the last round that fitted (about 15 Mob
  doors, `prison-craftables.md` §9.2). A late Mob or late TranZit run
  silently stops advancing its save from the player's point of view, except
  for the 2.5 s `NOT SAVED` notice. This is what makes it urgent.
- Latent, not reached: `append()` accepts a 1024-character token
  (`_savequit_store.gsc:182`) that the engine would store as 1023, an
  unreadable base64 token. No current value comes close (chunks <= 703, `meta`
  <= 626 with an integer `character`, `gen` with a pending marker <= 743; worst
  cases computed in this card), but the cap must be 1023 or lower.

## 4. Design: layout 2

### 4.1 Options

| Option | Ceiling | New keys | Rows per save | Stored chars per byte | Main risk |
|---|---:|---:|---:|---:|---|
| A. More chunks, same encoding (16 per bank) | 4096 | +256 (304 -> 560) | 19 | 2.7 | Installer must run before the first save: an undeclared dvar is never archived (`research/android-port.md`, `t6sq_ghost` absent), so a marker would persist pointing at chunks that vanish at restart. Stride change remaps bank 1 (`c8..c15` -> `c16..c31`). |
| A'. Same encoding, 376-byte slices (largest that fits 1023) | 3008 | 0 | 11 | 2.7 | Too small: late TranZit (3412) still refused. |
| **B. Larger chunks, lighter encoding (layout 2)** | **6016** | **0** | **11** | **1.35** | New chunk codec; the reader must keep layout 1. |
| C. B plus 10 chunks per bank | 7520 | +64 | 13 | 1.35 | Installer step; beyond 10 chunks the 8191 string bound makes more keys useless (§7). |

**Chosen: B.** It is the only option that raises the ceiling past every
measured state without touching the installer, the key set or the number of
writes, and it halves what the engine has to flush. C stays available if 6016
is ever reached, but §7 lists cheaper levers first.

### 4.2 Layout 2, exactly

- Marker `sq_slotNN_gen` gains `"layout":2`. A marker without `layout` is
  layout 1 (every v1-v8 save on disk today). The nested `pending` marker carries
  its own `layout`.
- Physical keys and stride do not change: bank b, chunk i is `c(b*8+i)` in both
  layouts, so a slot may hold a layout-1 committed bank and a layout-2 pending
  bank at the same time.
- Chunk value before base64: `"<generation>:" + payload[i*752 : (i+1)*752]`.
  `generation` is the marker's, in decimal, no leading zero. The payload is
  printable ASCII JSON (`codec::validate`), which `bytes::b64` already accepts.
- Token: base64url without padding, as today. Worst case (generation
  2147483647, full slice) is **1018 characters**, measured by
  `inspect_config.py`. Our cap becomes **1020** (multiple of 4, 765 decoded
  bytes), the engine keeps 1023.
- `count = ceil(P / 752)`, 1..8. Digest: SHA-256 of the payload, unchanged.
- Reader for layout 2: unb64, find the first `:` within 11 characters, digits
  before it must equal the marker generation (`mixed generation` otherwise),
  the rest is the slice; every chunk but the last must be exactly 752 bytes
  (`corrupt chunk` otherwise).
- Unknown `layout` value: `fail("unknown bank layout N")`, never a guess.

### 4.3 Ceiling and named refusal

- **Ceiling: 6016 bytes** (8 x 752). Headroom: late Mob v8 2240 B (2.7x),
  late Mob with the afterlife and craft designs 2593 B (2.3x), late TranZit
  3412 B (1.76x, `research/perf-audit.md` §5.3).
- **Refusal R1** `payload exceeds bank capacity (6016 bytes)`: raised by the
  serializer itself. `json::encode` gets a byte budget and checks
  `out.size + piece.size <= budget` before every concatenation, so no string
  in the save path can exceed 6016 + one piece, far from 8191. `plan()` keeps a
  second check on `payload.size`. Both fire before the first row is built.
- **Refusal R2** `value exceeds declared capacity`: any token over 1020
  characters (`meta`, `gen`, chunk). Same message as today, tighter bound.
- On either refusal: no `setdvar`, the last committed save stays loadable,
  `level.sq_error` names the reason, the HUD shows `ROUND N NOT SAVED`
  (existing path, §3).

### 4.4 Cost

Keys and writes (exact): 304 declared keys, unchanged. 11 `setdvar` rows per
save (8 chunks of the target bank, `id`, `meta`, `gen`), unchanged; a slot
taken from another map still adds its `clear_plan` rows, unchanged.

Stored characters, measured on the six real saves (§2 output):

| Slot | Payload | Layout 1 chunks / chars | Layout 2 chunks / chars |
|---|---:|---:|---:|
| 00 | 1661 | 7 / 4488 | 3 / 2224 |
| 01 | 1696 | 7 / 4581 | 3 / 2271 |
| 02 | 1109 | 5 / 2999 | 2 / 1485 |
| 03 | 1238 | 5 / 3343 | 2 / 1657 |
| 04 | 805 | 4 / 2180 | 2 / 1080 |
| 05 | 950 | 4 / 2567 | 2 / 1273 |

Computed for the overflow cases: 2240 B -> 3 chunks / 3031 chars; 2593 B -> 4 /
3516; 3412 B -> 5 / 4623; 6016 B -> 8 / 8139. The config rewrite that follows
every save (`research/perf-audit.md` §6) shrinks by the same half.

Script work, ESTIMATE from the source (getsubstr per payload byte, the unit of
`perf-audit.md`): encode today = `hex` 3 + `quote` of the hex 2 + `b64` of the
JSON about 4.7, about 9.7; layout 2 = `b64` of the slice about 2.4, so **about
4x less**. Read today = `unb64` about 4.7 + JSON string parse of the hex about
5 + `unhex` 3, about 12.7; layout 2 = `unb64` about 2.4, **about 5x less**.
SHA-256 is unchanged per byte. Step 5 measures it with the perf-audit harness.

## 5. Compatibility

- **v1-v8 saves stay readable**: they have no `layout` key, so they take the
  layout-1 path, which keeps today's code (`read_slot` JSON+hex, 256-byte
  slices, stride 8). The six live phone saves (v5, v6, v7) are the regression
  fixture (step 4).
- **Schema version is not bumped.** Layout is a property of the store, not of
  the payload; `version`/`schema` keep their meaning, `replayable` (6, 7, 8) is
  untouched, and the frozen fingerprints stay valid. A new save says what it is
  through `"layout":2` in its marker.
- **Mixed slot**: a layout-1 committed bank plus a layout-2 pending bank in the
  same slot is legal (each marker names its layout; stride is shared).
  `discard_pending` clears `c(bank*8+i)` exactly as today.
- **Listing and index** read only `bank` from the marker
  (`_savequit_index.gsc:47`, `_savequit_listing.gsc:25`): unaffected.
- **Downgrade is destructive, and must be named in the release notes**: a
  pre-layout-2 build reading a layout-2 slot fails `missing/corrupt chunk`
  (the decoded chunk is not JSON), so resume is refused; and if that old build
  ever runs `rebuild()` (only when all 16 slots are reserved, `allocate()`
  `_savequit_store.gsc:301`) it buries the slot as `unloadable slot buried`.
  Old builds cannot be changed; do not ship a rollback after layout 2.
- **Number parser**: the exponent saturation comment
  (`_savequit_codec.gsc:80`, "bounded to 2048 bytes") stays correct while the
  payload is under about 9960 bytes (saturation at 10000 minus the largest
  fractional digit count). 6016 is inside; update the comment.

## 6. Implementation plan

Order rule: the reader learns layout 2 (steps 1-4) while the writer still
writes layout 1, then one commit flips the writer (step 5). Every release cut
from `main` at any point can read everything any earlier or same release wrote.
GSC and Python change in the same commit at each step: the differential tests
(`tools/lib/gsc_storage_tests.py`) compare complete dvar tables between the two.

1. **Make the harness lie less, fix the cap.** `tools/lib/gsc_offline.js`
   `setdvar` shim applies `CleanDvarValue`: keep 1023 chars, `"` -> `'`.
   Lower our cap to 1020 in `append()` (`_savequit_store.gsc:182`),
   `unb64` (`_savequit_bytes.gsc:127`) and `DECLARED_VALUE_CAP`.
   *Test that bites*: a `character` string sized so that the `meta` token is
   exactly 1024 chars. Before the fix it is written, read back as 1023 and
   fails base64; after, `plan()` refuses with `value exceeds declared
   capacity` and the keys are unchanged.
2. **Bounded serializer.** `json::encode` takes a budget (struct-carried, not
   an array, per the VM note at `_savequit_store.gsc:165-167`);
   `codec::serialize` passes the bank capacity; the refusal text is
   `payload exceeds bank capacity (N bytes)`. Harness: an opt-in guard that
   throws `max string length exceeded` when any translated function returns a
   string over 8191 chars (the `Scr_EvalPlus` bound).
   *Test that bites*: a state of about 9000 bytes (enough door ids). Before, the
   guard throws inside `encode`; after, `write()` returns undefined with the
   named reason and no `setdvar` happened.
3. **Streaming SHA-256.** `bytes::sha256` processes 64-byte blocks without
   building the whole `bytes[]` array (today about P+72 script variables at
   once, 6.1k at 6016 B).
   *Test that bites*: digests equal Python `hashlib` for lengths 0, 55, 56, 63,
   64, 2048, 6016, 6017; plus a harness counter asserting the largest array
   built during `sha256` is <= 64 entries (fails on today's code).
4. **Layout-2 reader, writer unchanged.** `read_slot` dispatches on `layout`
   (absent -> 1, 2 -> new path, other -> `unknown bank layout`). Python
   `Store.read` likewise. Add fixtures: the six phone saves of §2 as layout-1
   key tables (`tools/lib/fixtures/`), and Python-generated layout-2 tables.
   *Tests that bite*: (a) all six phone fixtures read back with their digest;
   (b) a layout-2 table reads only with the new reader; (c) layout-2 chunk with
   a wrong generation prefix -> `mixed generation`; short middle chunk ->
   `corrupt chunk`; `layout:3` -> `unknown bank layout 3`; (d) full 16-slot
   pool mixing both layouts, eviction of a 17th map buries nothing that is
   readable (`rebuild()` path).
5. **Flip the writer.** `plan()` writes layout 2: 752-byte slices, the
   generation prefix, `"layout":2` in the marker, capacity 6016;
   `CHUNK_SIZE`/`MAX_CHUNKS` in Python follow. Update the comment at
   `_savequit_codec.gsc:80`, `research/storage-core-gsc.md` and
   `docs/SPEC-v1.md` §4 ("value length ... neither measured yet").
   *Tests that bite*: the 19-door Mob fixture (2240 B) and late TranZit
   (3412 B) are written and read back (today: refused, T23 of
   `prison-craftables.md`); a 6016-byte payload writes 8 chunks, each token
   <= 1020; a 6017-byte payload refuses with the named reason and leaves the
   previous generation readable; a layout-1 committed bank plus a layout-2
   pending bank in the same slot promote and discard correctly;
   `test_gsc_key_pool_matches_installer_and_only_setdvar` stays green
   unchanged (proof of zero new keys); perf-audit `run_audit.py`
   `write_again_heavy` getsubstr count drops (record the number).
6. **Device acceptance** (next test session, §Next device measurements). Not
   done until the phone round-trips a save above 2048 bytes across a cold
   restart.

## 7. The engine ceiling, and what to do beyond it

The real ceiling is the **GSC string, 8191 characters**, because the payload is
built, hashed and parsed as one string. More keys cannot lift it: past 10
chunks of 752 bytes (7520) a payload cannot exist in script. Going further
would need a streamed codec that never materialises the payload (encode,
hash and chunk field by field), a rewrite of the codec, not of the store.

If a map ever approaches 6016, in this order:

1. **Shorter identifiers** before any format work: Mob door ids are up to 49
   characters (`activate_basement_building@-27500_693700_11200`) and 19 doors
   cost 894 bytes (`prison-craftables.md` §9.2); bench rows carry piece model
   names as keys (`perf-audit.md` §5.3). An index into a sorted per-map list
   cuts those by about 10x. Schema change, offline-testable.
2. **Option C** (10 chunks, 7520, +64 keys, installer re-run) only with the
   bounded serializer in place.
3. Otherwise the named refusal R1 stands. Compression in GSC is not proposed:
   no measured payload needs it, and its script cost on the guest VM is
   unknown.

## Verified

- 2048 = `chunks()` 8 x 256 (`_savequit_store.gsc:4,327,349`), our constant.
- Engine setdvar keeps at most 1023 characters, silently: guest 2.3
  `CleanDvarValue 0x64280c` (`0x6428a4`), PC `0x83cf3a`. Disassembly in
  `research/evidence/save-bank-extension/engine-bounds.txt`.
- GSC concat refuses a result over 8191 characters: guest 2.3 `Scr_EvalPlus`
  `0x920ebc`, message at `0x12179c8`.
- Phone (Beta 2.3): 304 `sq_slot` keys, 256 chunk keys, longest save value 691,
  six live saves v5-v7 digest-valid; `t6sq_cap1024` stored as 1023 on a 1043-
  byte line that survived the 2.3 boot and rewrite.
- Today's overflow below 8192 is a named refusal with no write (offline tests
  above, source lines in §3).
- Layout-2 worst token 1018 characters; real saves shrink to about half the
  stored characters (`inspect_config.py` output).

## Unverified

- The exact faulting instruction of probe v1 (8192). The concat error path is
  proven; that it ends in SIGSEGV through `va()` rather than another path is
  not. The design does not depend on it: the bounded serializer never gets
  there.
- PC config reload of a line over 1043 bytes, and the PC concat bound value
  (only the message string is located).
- Script-variable headroom for a 6 KB payload on heavy maps if step 3 is not
  done (today's `sha256` builds one array entry per byte).
- Script-time figures in §4.4 are source estimates, not counts.
- Whether `Scr_Error` on the guest always kills the process or only the thread.

## Next device measurements

On the next phone test with a layout-2 build (no new probe needed; the
`sq_diag_*` keys of `_savequit_store.gsc:442-459` cover it):

1. A save above 2048 bytes (late Mob, about 15+ doors, or late TranZit with
   benches): read `sq_diag_payload_bytes`, `sq_diag_chunks`,
   `sq_diag_stored_bytes`, `sq_error`. Expected: written, 3-5 chunks.
2. Cold restart, resume, then pull `players/config_zm.cfg` and run
   `inspect_config.py` (extended to layout 2 in step 4): digest OK, longest
   `sq_slot` token 1006-1018 characters, i.e. a near-cap value surviving flush
   and reload on 2.3.
3. `sq_diag_encode_ms` and `sq_diag_write_ms` on the same map before and after
   the flip, to replace the §4.4 estimate.

## Next three experiments

1. Implement steps 1-3 (no format change) and record the harness counts.
2. Implement steps 4-5 and run the full `tools/test_roundtrip` plus
   `run_audit.py`.
3. Device: measurements 1-3 above on Mob and TranZit.
