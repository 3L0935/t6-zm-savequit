# Save storage: bank layout, GSC store, format, lifecycle, persistence proof

Where and how saves are stored: bank layout 2, the GSC storage core, the original v1 format contract, the save lifecycle and confirmation, restart-stable ordering and the Android persistence proof.

This file merges former standalone research documents, one part each. Section numbers carry the part letter (`§B.3` is section 3 of part B); a bare `§n` inside a part refers to that part. Short aliases defined in a part preamble (for example **AF**, **AL**) keep pointing at the part they name.

| Part | Former file | Subject |
|---|---|---|
| A | `save-bank-extension.md` | Save bank extension: the real limit and layout 2 |
| B | `storage-core-gsc.md` | GSC storage core: offline implementation evidence |
| C | `save-format-v1.md` | Save format v1: executable offline contract |
| D | `save-lifecycle.md` | Save lifecycle: implementation and remaining acceptance |
| E | `save-confirmation.md` | Save confirmation: bounded publication notice |
| F | `restart-stable-clock.md` | Restart-stable save ordering |
| G | `android-persist-proof.md` | Persistence route: what is proven, what is missing, and the probe that closes it |

## Part A: Save bank extension: the real limit and layout 2


Owner: researcher, card t_8a60606f, 2026-11-11. 
Read-only work: repo, guest ELF and PC exe disassembly, one `adb pull` of
`players/config_zm.cfg`. Nothing was written to the phone, nothing was launched,
`mod/` is untouched. The trigger is the overflow measured in
`research/prison.md` §B.9.2 (worktree `.worktrees/t_9ffdb08e`, commit
`0877950`): a late Mob save needs 2240 bytes in v8 against a 2048-byte bank.
The storage contract being extended is `research/storage.md` (part B) (current)
over `research/storage.md` (part C) (historical rationale) and `docs/SPEC-v1.md`
§4-§5.1; it is cited here, not repeated.

Builds: guest `t6zm_guest.elf` from T6Requiem **Beta 2.3** (sha256
`ea0004e4…eeba`, versionCode 27, the build installed on the phone since
2026-11-10 12:03), PC `t6zm.exe` sha256 `2aff340f…`. Every native finding below
names its build.

### Executive summary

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

### A.1 Where 2048 comes from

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

### A.2 What the phone accepts (read only)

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

### A.3 What breaks today when a save is too large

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
  doors, `prison.md` §B.9.2). A late Mob or late TranZit run
  silently stops advancing its save from the player's point of view, except
  for the 2.5 s `NOT SAVED` notice. This is what makes it urgent.
- Latent, not reached: `append()` accepts a 1024-character token
  (`_savequit_store.gsc:182`) that the engine would store as 1023, an
  unreadable base64 token. No current value comes close (chunks <= 703, `meta`
  <= 626 with an integer `character`, `gen` with a pending marker <= 743; worst
  cases computed in this card), but the cap must be 1023 or lower.

### A.4 Design: layout 2

#### A.4.1 Options

| Option | Ceiling | New keys | Rows per save | Stored chars per byte | Main risk |
|---|---:|---:|---:|---:|---|
| A. More chunks, same encoding (16 per bank) | 4096 | +256 (304 -> 560) | 19 | 2.7 | Installer must run before the first save: an undeclared dvar is never archived (`research/t6requiem-port.md` (part F), `t6sq_ghost` absent), so a marker would persist pointing at chunks that vanish at restart. Stride change remaps bank 1 (`c8..c15` -> `c16..c31`). |
| A'. Same encoding, 376-byte slices (largest that fits 1023) | 3008 | 0 | 11 | 2.7 | Too small: late TranZit (3412) still refused. |
| **B. Larger chunks, lighter encoding (layout 2)** | **6016** | **0** | **11** | **1.35** | New chunk codec; the reader must keep layout 1. |
| C. B plus 10 chunks per bank | 7520 | +64 | 13 | 1.35 | Installer step; beyond 10 chunks the 8191 string bound makes more keys useless (§7). |

**Chosen: B.** It is the only option that raises the ceiling past every
measured state without touching the installer, the key set or the number of
writes, and it halves what the engine has to flush. C stays available if 6016
is ever reached, but §7 lists cheaper levers first.

#### A.4.2 Layout 2, exactly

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

#### A.4.3 Ceiling and named refusal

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

#### A.4.4 Cost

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

### A.5 Compatibility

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

### A.6 Implementation plan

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
   `_savequit_codec.gsc:80`, `research/storage.md` (part B) and
   `docs/SPEC-v1.md` §4 ("value length ... neither measured yet").
   *Tests that bite*: the 19-door Mob fixture (2240 B) and late TranZit
   (3412 B) are written and read back (today: refused, T23 of
   `prison.md` (part B)); a 6016-byte payload writes 8 chunks, each token
   <= 1020; a 6017-byte payload refuses with the named reason and leaves the
   previous generation readable; a layout-1 committed bank plus a layout-2
   pending bank in the same slot promote and discard correctly;
   `test_gsc_key_pool_matches_installer_and_only_setdvar` stays green
   unchanged (proof of zero new keys); perf-audit `run_audit.py`
   `write_again_heavy` getsubstr count drops (record the number).
6. **Device acceptance** (next test session, §Next device measurements). Not
   done until the phone round-trips a save above 2048 bytes across a cold
   restart.

### A.7 The engine ceiling, and what to do beyond it

The real ceiling is the **GSC string, 8191 characters**, because the payload is
built, hashed and parsed as one string. More keys cannot lift it: past 10
chunks of 752 bytes (7520) a payload cannot exist in script. Going further
would need a streamed codec that never materialises the payload (encode,
hash and chunk field by field), a rewrite of the codec, not of the store.

If a map ever approaches 6016, in this order:

1. **Shorter identifiers** before any format work: Mob door ids are up to 49
   characters (`activate_basement_building@-27500_693700_11200`) and 19 doors
   cost 894 bytes (`prison.md` §B.9.2); bench rows carry piece model
   names as keys (`perf-audit.md` §5.3). An index into a sorted per-map list
   cuts those by about 10x. Schema change, offline-testable.
2. **Option C** (10 chunks, 7520, +64 keys, installer re-run) only with the
   bounded serializer in place.
3. Otherwise the named refusal R1 stands. Compression in GSC is not proposed:
   no measured payload needs it, and its script cost on the guest VM is
   unknown.

### Verified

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

### Unverified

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

### Next device measurements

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

### Next three experiments

1. Implement steps 1-3 (no format change) and record the harness counts.
2. Implement steps 4-5 and run the full `tools/test_roundtrip` plus
   `run_audit.py`.
3. Device: measurements 1-3 above on Mob and TranZit.

## Part B: GSC storage core: offline implementation evidence


> **Superseded in part (2026-11-11):** the chunk layout, the 2048-byte bank
> limit and the 1024-character value cap described here are replaced by bank
> layout 2 (6016 bytes, 1020-character cap): `docs/SPEC-v1.md` §4.5 and
> `research/storage.md` (part A). Layout 1 remains the read path for older saves.

Owner: forge, task 331ef24a-9b09-4e64-96da-2be950720751, 2026-10-29.
This document owns the storage implementation findings. It supersedes the
64-slot/32-chunk and future-GSC wording of `storage.md` (part C); it does not
supersede its gameplay source evidence. This is project-code evidence, not a
new claim about the engine or Android restart durability.

### Binding input and route

The task supplies the validated port route: predeclare archived keys once in
`players/config_zm.cfg`, update them with `setdvar`, let the engine flush, never
use PrintLine, and cap every dvar value at 1,024 characters. The existing Python
reference is unchanged: `SLOTS = 16`, `MAX_CHUNKS = 8`, `CHUNK_SIZE = 256`.
The 304 names from `declarations()` match every GSC-addressable key exactly.
No map-derived key names, command execution, explicit config write or native
patch was added. Existing project source evidence was reused (mod-any-game
source-of-truth workflow), without scanning/reversing the engine again.

### Produced code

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

### Reproducible verification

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

### Unverified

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

## Part C: Save format v1: executable offline contract


Storage implementation update: [storage.md](storage.md#part-b-gsc-storage-core-offline-implementation-evidence)
supersedes this report's old 64-slot/32-chunk capacity and future-GSC wording.
The current Python reference uses 16 slots and 8 chunks of 256 bytes per bank,
with archived keys declared by the installer and runtime `setdvar` writes.
The remainder below is retained as historical protocol rationale.

Owner: forge, task 12542700, 2026-10-29. This is project-owned protocol design,
not newly discovered engine behavior. Supersedes the obsolete per-map-file,
unlink, truncation and temporary-file wording in the original task brief.
The binding input is `docs/SPEC-v1.md` §§4–5 and elo's pre-execution correction.
No game/profile was written, no game launched, no native analysis performed.

### Evidence used, with build boundaries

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
- `resume.md` (part A): frozen PC `_zm.gsc::init_levelvars:835–839` and
  `round_think:3400–3401,3459–3460`. `level.round_number` is a sourced script
  field; `start_of_round` is after spawning, not a safe gate. Android parity
  and runtime hook installation are unproven.
- `plutonium-gsc-api.md` and its retained artifact audit distinguish static
  archived-dvar reachability from contradictory PC restart accounts.
  `engine-notes.md` §4 cites guest `scrpluto_cmdExec`'s 1,022-byte formatting
  bound and `Dvar_SetA_f 0x9aa708`, `Com_WriteConfig_f 0x664bc0`.
  SPEC records the operator's positive PC account; this task does not resolve
  its provenance or claim Android restart acceptance.
- `prior-art.md` (part A) exposes no usable T6 serializer or exact BO3 match schema.
  No BO3 implementation detail was inferred from advertised features.

All remaining source questions stay `TODO:owl:...` in the sole schema.
`stock-maps.md` (part A) supplies map replay warnings, not portable runtime identifiers.

### Wire representation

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

### Fixed physical pool (iteration 4)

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

### Verification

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

### Unverified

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

### Port write path: declared keys, `setdvar`, engine flush (2026-10-29)

The port does not need `cmdexec`. Measured on the phone (see
`t6requiem-port.md` (part F)): the engine flushes archived dvars itself, and a key only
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


### 2026-11-01: boundary profiling instrumentation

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
`gettime()` is level-relative (`capture.md` §A.3), not that it advances
inside a single synchronous VM invocation. A zero duration therefore cannot
be interpreted as zero wall-clock cost without a separate validation.

#### Unverified

1. With a backed-up disposable profile, install the compiled build and declared
   diagnostic dvars, then record at least two consecutive boundaries on Android.
   Pull the archived config and retain the diagnostic values and recording.
2. Compare total visible frame stall with the phase dvars. Validate that
   `gettime()` advances during a single synchronous phase; if not, use a
   supported independently verified wall-clock probe before ranking hotspots.
3. Only after identifying the hotspot, implement and test a targeted change;
   repeat the same trace and interruption/relaunch tests. No reduction below
   one second, kill recovery, or measured flush floor is established here.

### 2026-11-01: boundary log profiling build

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

#### Unverified

1. Capture a complete Android SQPROF trace and an external recording of the
   same boundary; validate log-clock progression during the observed correction.
2. Rank paired and intervening intervals, including diagnostic writes, and compare
   against an equivalent uninstrumented run to quantify observer overhead.
3. Only then choose an optimization, remeasure, and test interruption/relaunch
   across pending and committed publication on PC and Android. No sub-second
   result, durable flush, or kill recovery is established by this build.

### 2026-11-02: boundary write isolation switch

Owner: forge, task 74eeefa8. The installer declares `sq_skip_write` as `0`
without overwriting an existing declaration. At `1`, `_savequit_integration::
round_boundary` captures and displays the usual success notice but skips the
store, profile publication and flush; that notice is deliberately simulated and
does **not** mean a save was written. `sq_diag_boundary`, `sq_diag_capture_done`
and `sq_diag_write_skipped` or `sq_diag_write_done` are logged in order. The
`main.gsc::sq_watch_diag_round` listener logs `sq_diag_next_round` on the next
`start_of_round`, which is after spawning (see `resume.md` (part A)). The write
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

#### Unverified

No device run or latency measurement was performed for this switch. The marker
ordering, actual notice and correction still require observation on Android;
offline execution and compilation cannot establish engine timing or causality.

## Part D: Save lifecycle: implementation and remaining acceptance


Owner: task c374c500 only. Updated 2026-10-30 after integration merge `097dc18`
(inherited via branch merge `6f55343`). This report supersedes the blocker audit
in earlier revisions of this file, including the pause-confirmation proposal.
The pilot's latest scope separates this code task from runtime acceptance.
No game install, prefix, config or Android device was changed here.

### Decision and evidence

Use the existing `main.gsc::sq_watch_end_game` ->
`_savequit_main.gsc::sq_on_end_game` ->
`_savequit_integration.gsc::final_death` chain. A stock quit is distinguished
by `level.host_ended_game`, not by a down/death statistic. The established PC
32-bit x86 source witnesses are `_zm_gametype.gsc:1637/1669` (flag set before
`end_game`) and `_zm.gsc:4295/4308` (game-over notification without that flag),
as recorded in `research/integration-seams.md` and
`research/input-and-quit.md` (part A). These are source witnesses, not Android
AArch64 runtime proof. No native/LUI interception is attempted. The native
Quit and scoreboard stay unchanged, per SPEC §3.3.

### Produced

- `final_death` already preserves stock voluntary quits and destroys active
  saves on game over. Down/revive and process termination have no storage
  listener. Existing `new_nosave` and round-one replacement semantics remain
  unchanged; the latter discards pending data and preserves the previous run.
- `keep_save` now refuses confirmation if the committed boundary payload is
  absent or unreadable, including after round-one pending discard.
  It requests flush only after validation; it does not capture mid-round.
- `voluntary_quit` now exits and sets `rt.quitting` only after successful
  `keep_save`. Failed confirmation cannot protect a later real death.
- Entry confirmation failure leaves its panel open and exposes `level.sq_error`
  to the provider. Success keeps playing, as the integration contract defines;
  a provider requesting Save & Quit calls `voluntary_quit`.
- `tools/lib/gsc_storage_tests.py` executes the GSC sources through the offline
  runner: stock quit and confirmed explicit exit preserve a reloadable save;
  a defined false host flag and successful keep-without-exit still allow game
  over to destroy it; missing/corrupt saves prevent exit; failed confirmation
  does not latch protection. A separate wiring check verifies the absence of
  down/revive/disconnect storage hooks. It is not an engine event simulation.

### Verification

Verified on 2026-10-30: `timeout 600 tools/test_roundtrip` passed all 120 tests;
`timeout 600 tools/build_mod.sh --compile-gsc` exited 0;
`timeout 600 tools/test_build_mod.sh` passed its fail-closed packaging checks.
`git diff --check` passed.
The source runner is not a VM. Compilation targets T6 PC bytecode, the format
used by the Android lab; compiling it does not prove Android execution.

### Unverified

Runtime ordering, HUD diagnostic visibility, platform flush durability and
all lifecycle acceptance on PC and Android remain unproven. The flusher offers
no durable disk acknowledgement; a readable dvar payload confirms publication
only. This change does not install a HUD provider or capture/restore adapter;
those registrations remain prerequisites of a complete deployed runtime.
Exotic-map endings/exfill are covered only if their driver emits `end_game`
without the host-quit flag; no universal custom-map guarantee is claimed.

### Next three experiments (pilot-operated lab)

1. On stock Town, PC then Android, back up deployed scripts/config; install the
   complete adapter/provider build. Save at a boundary, confirm in-world, then
   exercise explicit exit and stock pause Quit separately. Keep ordered seam
   traces, config slot id/gen/meta/chunks and screenshots. Restart cold and
   verify the same map/round loads. Inject an unreadable payload: confirmation
   must show a diagnostic and must not exit. Record the full build/config hash.
2. From an independent identical baseline, down and Quick Revive; compare all
   archived save keys before/after. Keep playing after a successful keep-save
   confirmation, then die finally with `host_ended_game` absent or zero. Capture
   the tombstone, empty listing and refused reload. The prior confirmation must
   not immunize the real death. Repeat on Android with the flag traced.
3. From a fresh baseline, kill the application mid-round without `end_game`;
   restart and verify the committed save survives. Separately test round-one
   replacement/pending discard and `new_nosave`. For a supported exfill map,
   verify its driver emits an unflagged match end and the save is destroyed;
   otherwise list that map as unsupported. Retain per-target traces and config.

### Review iteration 2: validate after round-one discard (2026-10-30)

`mod/_savequit_integration.gsc::keep_save` now reads the committed snapshot
unconditionally after `discard_pending`. A successful discard only confirms
pending cleanup; it does not establish that a readable previous save exists.
Missing or corrupt committed data returns failure with `sq_error`, leaves the
entry panel open, and prevents `voluntary_quit` from setting `rt.quitting` or
calling the exit hook. A valid previous save still permits exit unchanged.

Evidence: `tools/lib/gsc_storage_tests.py::test_lifecycle_round_one_replace_requires_readable_previous_save`
executes the actual GSC through the offline runner for missing, corrupt and
valid previous saves, with a newly captured pending snapshot. The runner exposes
`quitting` for direct assertions. Before the fix, the missing and corrupt cases
both failed (`[1, 1]` confirmations instead of `[0, 0]`); afterward all 121
roundtrip tests passed (11.740 s), including the original 120 tests.
`timeout 600 tools/build_mod.sh --compile-gsc` exited 0: OAT reported zero
warnings/errors and GSC Tool parsed all 17 scripts; the sandbox linker failure
reported in review did not reproduce here. `timeout 600 tools/test_build_mod.sh`
passed, `timeout 600 python3 tools/test_install_savequit.py` passed 22 tests,
and `git diff --check` passed. These are offline checks only; the Unverified
section and the three pilot-operated runtime experiments above still apply.

## Part E: Save confirmation: bounded publication notice


Owner: forge, task `f52fe4f3-910c-47b0-a788-5274f2eabf23`.
This revision supersedes the earlier flush-return success predicate in this file.
The pilot approved publication plus a one-second game-time window on 2026-11-01;
there is no script-visible disk acknowledgement. Runtime acceptance stays open.

### Evidence and implemented behavior

- `mod/_savequit_store.gsc::plan/apply` writes chunks and metadata before the
  final `gen` marker with state `committed`. Two banks retain the previous
  committed snapshot in the logical dvar store while the other bank is written.
  Recovery requires its marker and chunks to survive in a readable config; a
  truncated config can lose both banks. The first save has no previous snapshot.
- `mod/_savequit_integration.gsc::round_boundary` captures and publishes before
  calling `adapters::flush` and `boundary_notice(1)`. Capture/publication refusal
  records the existing `level.sq_error` / trace and calls `boundary_notice(0)`.
  Flush return is deliberately not a success predicate.
- `mod/_savequit_main.gsc::sq_flush` queues PC `writeconfig` and returns 1;
  Android returns 0 without issuing a command. PC is 32-bit x86; the Android
  guest is recompiled aarch64. Existing evidence:
  `research/plutonium-gsc-api.md` (`scrpluto_cmdExec`, 0x90b82c, queue via
  `Cbuf_AddText`, 0x8d6094) and `research/t6requiem-port.md` (part F) (dirty-config route
  `CL_WriteUserConfigIfModified`, 0x10203d0). Neither is a disk acknowledgement.
- `_savequit_panel.gsc::confirmation/confirmation_live` schedules success at
  publication time + 1000 ms, then expires it 2500 ms later. Text is
  `ROUND N SAVED`; failure is immediate `ROUND N NOT SAVED` for 2500 ms.
  N is the captured upcoming round, matching the save and panel's round label.
- Existing `main::sq_watch_entry` polls `hud::confirmation_tick` every 50 ms.
  The callback does not wait or hold the round. The HUD reuses `make`, one
  element at sort 1005 (`layer_notice()`, one above the max panel sort 1004),
  centred at x=0 and `notice_y()` 90, scale 1.2, without backdrop or input.
  Replacements reuse that element; expiry/death/end_game clears it.
- Notice against the panel. `round_boundary` schedules the notice and arms the
  entry volume in the same call (`_savequit_integration.gsc`), so the Saved
  Games panel can be opened inside the 2.5 s window while the line is live.
  Two elements at one sort have no defined order, so the notice has its own
  sort, and `confirmation_tick` also drops the element while `is_open(player)`
  is true: the seventh list row sits at y=100 and the notice at y=90, so the
  two would overlap, not merely stack. The tick reallocates on the next poll
  after the panel closes if the window is still live, and never after it.
  `tools/lib/hud_lint.py` guards the sort ordering, uniqueness and the
  check-before-allocate order, and
  `test_boundary_notice_yields_to_the_panel_and_returns_after_close` guards the
  runtime model with a mocked HUD.
- Notice placement. y=90 clears the stock match-start banner, recovered at
  CENTER/CENTER y=-40 (title) and y=0 (body) in `_hostmigration.gsc:231/238`.
  The zombies round banner and the round timer are **not** covered by that
  evidence.

The one-second delay is presentation timing only: it proves neither flush
completion nor durability. `ROUND N SAVED` acknowledges logical publication.
A previous snapshot is a fallback only if its complete bank survives; a config
rewrite interruption or truncation may lose both saves. Immediate quit safety
and a loss bounded to one round are not guaranteed. No new engine persistence
claim is made by this source change.

### Offline verification

`tools/test_roundtrip` executes the actual model and HUD source with mocked HUD
methods: delayed appearance, exact expiry, failure text, replacement, capture
refusal, publication refusal, panel-open suppression and reappearance after
close, and no reappearance after expiry. The no-request Android flush result
still schedules success after publication. `tools/build_mod.sh --compile-gsc`
checks the engine script compiler. These checks do not constitute runtime
acceptance.

Final verification on 2026-11-01:

- `timeout 600 tools/test_roundtrip`: exit 0, 173 tests, 41.118 s.
- Guard liveness checked by mutation (each mutation reverted before rebuilding):
  notice sort set to the panel's 1004 breaks the layer lint and the notice
  model; deleting the `is_open` branch in `confirmation_tick` breaks the panel
  suppression test and its lint; restoring the unbranched capture diagnostic
  breaks the three capture-refusal cases.
- `timeout 600 tools/build_mod.sh --compile-gsc`: exit 0, all scripts parsed.
- Built `mod.iwd` SHA-256:
  `ff60d9d140a3a4bb44294da2c2d712f10ed97a8849b96f4b1d9e6c1392550d73`.
- `git diff --check`: exit 0.
- Local command logs: `/tmp/sq-confirmation-tests-final.log` and
  `/tmp/sq-build4.log` (disposable).

### Unverified

No game/profile deployment, screenshot or close/restart run was performed.
Placement against the stock zombies round banner and the round timer, actual VM
timing and persistence remain recipe work on PC then Android, as explicitly
deferred by the pilot. The notice/panel coexistence is fixed and offline-tested
only: whether the engine really drops and re-creates the element across a panel
session, and whether the 50 ms poll is fast enough that the line does not
flicker when the panel closes inside the window, are runtime questions.

Next three experiments:

1. In an isolated backed-up PC lab, finish a real round, capture the line with
   the round banner and timer, verify the one-second delay and 2.5-second life,
   then close immediately, restart and check map/round/state. Record exact
   closure method and config/build hashes.
2. Repeat on Android with the internal display ON. Preserve screenshots and
   close/restart evidence. Exercise termination around publication/window to
   check whether either complete committed bank survives; record loss or
   truncation rather than assuming previous-bank recovery.
3. In each authorized isolated lab, interrupt the process during the config
   flush/rewrite at recorded offsets from publication. Preserve the raw config
   before restarting, compare its length and SHA-256 with the baseline, check
   config parseability and validate every retained marker/chunk generation and
   payload digest. Record which complete bank, if any, remains readable and
   whether the restarted game resumes it. Report truncation or loss of both
   banks explicitly; do not infer integrity from the HUD or flush return.
   Preserve separate baseline, interrupted pre-restart and post-restart config
   copies with lengths and SHA-256. Compare unrelated settings and bindings
   against the baseline too, reporting resets, missing keys and changed values.
   After restart, recheck both banks independently (marker, chunks, generation,
   digest and readability); keep this integrity result separate from whichever
   save the game selected. A restart may rewrite the config, so its output must
   never replace the preserved interrupted file.

Additional failure-injection coverage (also required):

- Inject capture and publication failures on both targets; capture
   `ROUND N NOT SAVED`, the existing diagnostic and the observed outcome of
   any previous-save recovery. Include a first-save failure where no fallback exists.

Back up all files a test will touch before deployment; retain the inventory,
restore every existing file byte-for-byte afterward and verify hashes. No lab
or game/profile changes are authorized or implied by these offline results.

## Part F: Restart-stable save ordering


Owner: forge, task 771a2a79, 2026-11-01.

### Design and compatibility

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

### Offline evidence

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

### Unverified

No PC x86 or Android AArch64 game launch was performed for this correction.
The offline runner proves source algorithms, not engine flush durability.
Device acceptance remains required for the complete Save & Quit feature.

### Verification run

- `timeout 600 tools/test_roundtrip`: 153 tests, OK (68.841 seconds).
- `timeout 600 tools/build_mod.sh --compile-gsc`: exit 0.
- `timeout 600 tools/test_build_mod.sh`: PASS.
- `git diff --check`: clean.
- Red/green: in a disposable copy with the baseline store/index from `HEAD`,
  `tools/test_roundtrip ClockTests.test_two_processes_over_pool_capacity`
  fails on the first post-restart listing (`old_15` first instead of `fresh_0`).
  The same regression passes in the full corrected suite above.

### Review iteration 2: orphan marker availability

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

## Part G: Persistence route: what is proven, what is missing, and the probe that closes it


Owner: card `t_b26aceda`, 2026-11-14. Read-only work: repo, previous evidence
files, one `adb` attempt against the phone. No game launched, no phone file
written (`mod/` untouched). md`
is edited by other cards and is not touched here.

Acceptance criterion of the card: **on the phone, a save survives a full app
relaunch.** This file says exactly how far the evidence goes, and ships the
instrument that closes the last step (`tools/probe/android-persist/`).

### G.1 The route, settled

The card named two candidates. Static tracing plus the 2026-10-29 phone run
settle it:

| Candidate | Status | Evidence |
|---|---|---|
| A. `cmdexec` → Cbuf → `seta` → `writeconfig` | **Demoted.** Works on PC, unreliable on the port: the first pair of a run applied, a second pair in the same run did not, and a 20-key `;` batch was rejected with no script error. `writeconfig` is not a builtin there. | `research/t6requiem-port.md` (part F) §"Persistence on the port", items 3–4; guest chain `0x90b9bc` → `0x90b82c` in `research/RECON.md` |
| B. a writer for an already-declared saved dvar (`setsaveddvar`, flag `0x1000`) | **Superseded by its own prerequisite, met a simpler way.** The port's `setdvar` on a key that already exists with the archive bit (i.e. declared by a `seta` line in `players/config_zm.cfg`) is written by the engine itself (`CL_WriteUserConfigIfModified`, guest `0x10203d0`). No console command, no `writeconfig`, no per-command 1022-byte cap. | `research/t6requiem-port.md` (part F) §"Persistence on the port", item 4: `g_banIPs` → config, `t6sq_probe_key` (declared, empty) → config, `t6sq_ghost` (never declared) → **absent** |

So the route under test is: **declared archived key + `setdvar` + the engine's
own dirty-config flush.** That is also the production route: the installer
declares the pool (`tools/lib/savequit_contract.py`, `install_declarations()`,
applied by `tools/install_savequit.py`), and
`mod/_savequit_store.gsc` writes with `setdvar` only (`apply()`, `:246-251`).

**Consequence for the acceptance criterion:** if this route round-trips on the
phone, a real save round-trips, because a save is 304 declared keys written by
the same call. No native patch is justified by anything found so far.

### G.2 What is already proven (and what it does not cover)

1. **The write half, on the phone, 2026-10-29** — one solo map, then the config
   contains the values for the declared keys, and the undeclared one is absent
   (`t6requiem-port.md` (part F), above).
2. **The file survives and is re-emitted by the engine, 2026-11-11** — after the
   T6Requiem `2.3` install at 12:03, the engine rewrote `players/config_zm.cfg`
   at 12:56 and the rewritten file still holds the six real saves (v5–v7) with
   their marker digests intact, plus a 1023-character probe value on a
   1043-byte line (`research/storage.md` §A.2, audit
   `research/evidence/save-bank-extension/config-audit-2026-11-11.txt`, config
   sha256 `450bd6ab…f58c`). The writer emits what is in memory, and the only way
   those values were in memory is the boot read of this file.
3. **The engine's bounds** — 1023 characters per value (`CleanDvarValue`, guest
   `0x6428a4` / PC `0x83cf3a`), 8191 per GSC string (`Scr_EvalPlus`, guest
   `0x920ebc`). Same file §1.
4. **The route is the only one** — `openfile`/`freadln` are stubs on the port
   (shared handler `0x3941cc`) and T6 has no write builtin at all
   (`notes/STATUS.md` §Persistence, first paragraph).

What none of that measures: **a process reading back its own write.** Point 2 is
an inference from an artifact produced by a *later* process (the engine's own
config writer), not a logged `getdvar` in a fresh process. That gap is small but
it is the one the criterion is about, and it is cheap to close.

### G.3 The instrument (delivered with this card)

`tools/probe/android-persist/` — a two-launch probe on the settled route:

- `zzz_sq_persist.gsc` — phase chosen by a declared key, so one compiled file
  serves both launches. Writer stamps a fixed nonce (`k9w3-persist-v1`), a
  1020-character value and `phase=w` (last, so a truncated run cannot look
  complete). Reader compares what it reads to the nonce it was built with and
  records `MATCH`/`MISSING`/`OTHER:<value>` plus the length it saw of the long
  value. It never writes the nonce: a `MATCH` can only come from the config
  reloaded at startup. One guard matters: the writer also sets `sqp_p_mem`,
  which is deliberately **not** declared, so it lives in memory and dies with
  the process — a second level load in the same process sees it and stays
  silent instead of reading back its own write.
- `prepare.py` — prepends the six `seta t6sq_p_* ""` declarations to a copy of
  the pulled config, byte-preserving and idempotent, and refuses a copy where a
  probe key already holds a value (that would confound the verdict). This is the
  step the `t6sq_ghost` failure mode requires and is easy to skip by hand.
- `check.py` — turns the pulled config into `PASS` / `FAIL` / `INCONCLUSIVE`
  with an exit code, so the verdict is not a matter of reading 800 `seta` lines.
- `tests.py` — 18 offline tests: every key the script touches is declared, no
  console route sneaks back in, `prepare.py` is idempotent and preserves all
  original bytes, and each verdict path (pass, write-side failure, not-reloaded,
  truncated value, dirty pre-state, reader never ran) is pinned.
- `README.md` — the runbook: exact `adb` commands, what to expect after launch
  1 (`INCONCLUSIVE`, phase `w`), what a green result means, and the restore.

Verified offline on 2026-11-14 in this worktree:

```
python3 tools/probe/android-persist/tests.py           -> Ran 18 tests ... OK
gsc-tool -m parse -g t6 -s pc                          -> parsed
gsc-tool -m comp  -g t6 -s pc                          -> 1798 B, magic 80 47 53 43 0d 0a 00 06
   (the port's expected bytecode header, research/t6requiem-port.md (part F) §"Compiled format confirmed locally")
strings on the bytecode                                -> six t6sq_p_* keys, sqp_p_mem, the nonce
```

The probe is **not** run: see §4.

### G.4 Why the phone run did not happen on 2026-11-14

The phone is on the LAN and its adb daemon is up, but this host is no longer
trusted by it:

```
$ adb mdns services
adb-R3GL800KSKV-kwQgf5  _adb-tls-connect._tcp  192.168.1.134:33103
$ nc -z -w3 192.168.1.134 33103            -> open
$ adb connect 192.168.1.134:33103          -> failed to connect
$ (server log) tls_connection.cpp:291 [client]:
    Post-handshake SSL_peek failed [SSLV3_ALERT_CERTIFICATE_UNKNOWN]
```

`~/.android/adbkey` was regenerated at 03:14 on 2026-11-14 (home recovery), so
the device still holds the pre-recovery public key. Recovering needs a human at
the phone: accept the "Allow USB debugging?" prompt with the cable plugged in,
or turn wireless debugging off/on and pair again with the 6-digit code
(`adb pair <ip>:<pairing port>`; only `_adb-tls-connect` is advertised today, so
pairing mode is not active). `tailscale status` also shows the phone `offline,
last seen 8d ago`, so no network path either. No credential was guessed.

### G.5 Next three experiments, in order

1. **Route proof on the port** (≈20 min of human time, 2 launches):
   `tools/probe/android-persist/README.md` §1–§4. Green = `PASS` from
   `check.py`; that is this card's criterion as far as a route can carry it.
2. **Real-save acceptance** (same session, production install): install the
   release, save a round on a stock map, read `sq_slotNN_gen` with the installer
   state or `tools/probe/android-persist/check.py`-style parse, close the app
   completely, relaunch, enter the same map, open the Saved Games panel and
   verify the slot lists the saved round. Compare the `sq_slotNN_gen` value and
   the chunk digests pulled before and after the relaunch: they must be
   byte-identical. This is the criterion in its literal form, and it depends on
   the panel card for the on-screen half.
3. **Interrupt the flush**: while the writer launch is live, `adb shell
   am force-stop com.t6requiem.bo2arm` within a second of the probe's HUD line
   (`T6SQP W:`), then relaunch and read. Expected: either the old value or the
   new one, but a *parseable* config. A half-written `config_zm.cfg` would put a
   ceiling on how safe an immediate restart is, which matters for save-and-quit.

### Unverified

- No `getdvar` read-back has ever been logged on the phone after a full app
  relaunch. Point 2 of §2 is an artifact inference, not a measurement.
- The engine's flush schedule on the port (per frame? on exit? both?) and
  whether a kill inside it can leave a truncated config. `tools/probe/android-flush/`
  was written for this and its results were never recorded.
- Whether the port re-reads `players/config_zm.cfg` on every launch or only when
  the profile changed (`user_*.cgp` interplay).
- The same round trip through `setdvar` on **PC** was never run: the PC route on
  record is `cmdexec` → `seta` → `writeconfig`
  (`research/plutonium-gsc-api.md`). If the port passes, PC should be re-proven
  on the same call so the two platforms share one code path with one proof.
- Any claim about a save larger than 6016 bytes, or about more than 304 declared
  keys, on the port's config.
