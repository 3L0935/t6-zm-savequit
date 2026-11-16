# Saved Games HUD: static audit and acceptance runbook

Scope: static inspection on 2026-10-30. No game, installation, deploy or in-game test. PC means x86; guest means Android aarch64. A source match is not evidence of rendering. Stock source below is the locally present, ignored `artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/` tree; it is a PC decompilation, not an Android script dump. Paths and recovery provenance: `research/pc-round-source-recovery.md`. This document owns this audit.

## Stock citations

Line numbers below refer to that tree; paths are relative to its root. Each row checks the citation in `mod/_savequit_hud.gsc:12-31`.

| Citation | Actual line(s), observation | Match / layout consequence |
| --- | --- | --- |
| `_zm.gsc:4588` | `zombies/_zm.gsc:4588-4601`, creation and listed fields, settext | Match across block, not all at 4588. Supports field spelling, not appearance. |
| `_zm_gametype:946/950` | `gametypes_zm/_zm_gametype.gsc:946,950`, black shader 640×480, sort 0 | Match; backdrop shape and base layer. |
| `_zm_utility:313/329` | `zombies/_zm_utility.gsc:313` is closing brace; function starts 315, sort 329 | Line 313 is stale/off by two for function; 329 matches. No demonstrated layout defect. |
| `_zm_timer:26-30` | `zombies/_zm_timer.gsc:26-30`, top/left anchors and x | Match as block; left anchoring precedent. |
| `_zm_laststand:495-496` | `zombies/_zm_laststand.gsc:495-496`, bottom and y=-170 | Match; bottom-anchor precedent, not proof panel's centered footer is safe. |
| `_hud_util:490/545,506,464/525` | `gametypes_zm/_hud_util.gsc:490,545` -3; 506 -2; 464,525 -1 | Match; frame layers. |
| `_zm_gametype:950,733,1162` | same file at 950=0, 733/1162=1 | Match. |
| `_zm_utility:329` | `zombies/_zm_utility.gsc:329` =1 | Match. |
| `_zm_timer:31,39` | `zombies/_zm_timer.gsc:31` =2, 39=3 | Match. |
| `_zm_laststand:1256` | `zombies/_zm_laststand.gsc:1256` =2 | Match. |
| `_zm_sidequests:711` | `zombies/_zm_sidequests.gsc:711` =20 | Match. |
| `_createfx.gsc` | `_createfx.gsc:1935,2828` =21; 301=20; 322=20-p | Match for 21; citation lacked lines. Variable expression cannot be bounded from this assignment alone. |
| `_hud.gsc:109` | `gametypes_zm/_hud.gsc:109` sets `n_sort=50`; 126 assigns it | Match for default, not a bound on callers supplying a sort. |
| `_zm.gsc:4784` | `zombies/_zm.gsc:4784` =100 | Match. |
| `_hostmigration:232/239` | `gametypes_zm/_hostmigration.gsc:232,239` =1001 | Match. |
| `_hud_message:1229` | `gametypes_zm/_hud_message.gsc:1229` =1001 | Match. |

Searching literal numeric `.sort` assignments in this recovered `patch_zm` tree found no literal greater than 1001. Dynamic assignments, caller-supplied values, other zones, modded maps, native HUD and actual sort interpretation are not bounded. Therefore 1002/1003/1004 exceed the observed literal values, not all possible stock or modded sorts. Screen aspect, safe area, clipping and compositing require rendering evidence.

## Builtins and lifetime

Exact-name comparison against `research/evidence/guest-server-builtins.tsv` and `research/evidence/pc-builtins.tsv`: `spawnstruct` (line 11 in both), `newclienthudelem` (94), `isalive` (424), `settext` (782), `setshader` (784), HUD `destroy` (799), `usebuttonpressed` (860), `actionslotonebuttonpressed` (863), `actionslotthreebuttonpressed` (865), `fragbuttonpressed` (872) are present on both. `isdefined` is a GSC language intrinsic, not a table builtin; `endon`, `wait`, threading and indirect calls are script constructs. Fields are not builtins. No direct renderer builtin is missing from the guest table; registration does not establish semantics. Transitive `getdvar` is a dedicated VM operation, not a conventional registered builtin. Its absence from this TSV is not an Android startup blocker; see the guest engine inspection below. The older limitation in `tools/probe/panel/README.md` is superseded on this point.

Original audit baseline (superseded by the budget/lifecycle correction below):
`visible()` is 7 (`mod/_savequit_panel.gsc:11`). Both modes allocate **30** elements: backdrop 1, title 1, headers 3, cells 21, scroll 1, message 1, prompts 2, empty 1 (`mod/_savequit_hud.gsc:214-272`). Choice also allocates seven rows, including transparent unused cells. `release` enumerates all 30 (`mod/_savequit_hud.gsc:341-359`).

| Exit | Static path / conclusion |
| --- | --- |
| Confirm choice or valid save | `select` closes before callback (lines 165-190); all elements passed to destroy. |
| Back | `handle` closes before callback (lines 150-157); all passed to destroy. |
| Invalid/stale selection | Lines 178-184 redraw and stay open; no exit and no release expected. |
| Death | Loop ends on `isalive`, releases current session and calls back (lines 117-140); all passed to destroy if loop reaches cleanup. |
| Replacement | `open` closes existing session first (line 80); token prevents old loop from releasing the new pool (lines 135-140). |
| Round end | No round-end listener in renderer; no automatic release on that event. If player remains alive and no caller closes or replaces it, all 30 remain until another exit. This is a lifecycle gap, not evidence of a permanent engine leak. |
| Disconnect | `self endon("disconnect")` at 117 terminates the thread before its cleanup; all 30 lack explicit script destruction on this path. The guest engine frees client-owned elements in `HudElem_ClientDisconnect 0xa2b2a0`, called at `0xa0f528`; see below. This does not execute the renderer callback. |
| Failed allocation/script interruption | No guarded partial-build cleanup (lines 214-272); guest global-pool exhaustion raises a script error through `GScr_NewClientHudElem`; already allocated elements are not rolled back by that wrapper. Disconnect/shutdown cleanup still applies. |

## Guest engine inspection (2026-10-30)

Target: `/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf`, 32,187,732 bytes,
SHA-256 `6addeabea61ded13dc3b33a82197f287d29288e0a39549886530a50876925c71`.
These are static observations on the Android aarch64 recompilation, whose ELF
container uses ELF32 and 32-bit guest pointers. They do not assert PC parity or
observed gameplay. Bodies/instruction bytes are retained in
[evidence/guest-panel-engine.asm](evidence/guest-panel-engine.asm), reconstructed
memory bytes in [evidence/guest-panel-memory.txt](evidence/guest-panel-memory.txt).

Method: `nm -S -C`, `readelf -l`, `llvm-objdump -d --demangle`, and offline
reconstruction of initialization records. A focused `rea function ... 0xa2aaec
--provider ghidra` attempt hit its 330-second import deadline (`provider_timeout`);
no successful REA Evidence ID was returned. Its incomplete analysis is not used
as evidence. The failure and exact command are recorded in the memory evidence
file; all conclusions below are independently grounded in retained assembly/bytes.

### 1. `getdvar`: present as VM opcode, not a registration row

The TSV's addressing is correct for reconstructed guest memory. The tables
are initialized in the RW segment's memory-only tail by
`ghidra_copy_image_data 0x1000280`, not stored at a constant translated file
offset. The segment is VA `0x17e1000`, file offset `0x17d1000`, file size
`0x1485f8`, memory size `0x30fecb4`. Copy records at `0x17e2598` (46,357)
copy from blob `0x1231a10`; fixup records at `0x186bfd0` install guest pointers.
Existing `extract_guest_tables.py` reconstructs this. Detailed table bases,
row format and an actual name/handler pair are in
[evidence/guest-server-builtins.scope.md](evidence/guest-server-builtins.scope.md).
The TSV remains unchanged: inventing a conventional row for an opcode would
misrepresent the artifact.

Observed dispatch in `VM_Execute(int) 0x572248`:

| Operation | Opcode comparison / branch | VM case | Helper |
| --- | --- | --- | --- |
| string dvar read (`getdvar`) | `0x572770..0x572774`, byte `0x68` | `0x57c8ac`, calls wrapper `0x580570` at `0x57c8d4`; lambda `0x571924` calls helper at `0x571950` | `Scr_GetDvar 0x4cfb50` |
| integer dvar read | `0x572760..0x572764`, byte `0x69` | `0x57c8e4`, wrapper `0x580598`, lambda `0x57195c` | `Scr_GetDvarInt 0x4d0b7c` |
| float dvar read | `0x572750..0x572754`, byte `0x6a` | `0x57c91c`, wrapper `0x5805c0`, lambda `0x571994` | `Scr_GetDvarFloat 0x4d0928` |

Exact name bytes: pointer at reconstructed `0x1ef79f4` is `0x19e6c20`,
which reads `getdvar\0`; adjacent name pointers `0x1ef7a08` and `0x1ef7a0c`
read `getdvarfloat` (`0x1abf898`) and `getdvarint` (`0x1ab5ae8`). This name
array is **not** a table of callable handlers. No `getdvarstring\0` occurs
in the reconstructed image or source ELF (exact byte search). The string
returning operation is `getdvar` itself. The helper's own diagnostic at
`0x11a6f20`, `getdvar* expecting string or hash, given %s`, corroborates its
identity without relying on that name array alone.

`Scr_GetDvar` hashes a nonempty string at `0x4cfd48`, looks up the dvar at
`0x4cfb94`, and converts an existing value through `Dvar_ValueToString` at
`0x4cfc10`. Missing/empty names select the empty string at `0x11a6f18`
(`0x4cfd54..0x4cfd5c`); it tags the result as a string at `0x4cfd70..74`.
Invalid argument types invoke `Scr_ErrorInternal` at `0x4cfc94`. An absent
conventional registration therefore does not cause a missing-function error
for this opcode. Stock PC recovered bytecode also contains `OP_GetDvar`
(e.g. `artifacts/pc-round-source-recovered/assembly/patch_zm/maps/mp/_createfx.gscasm`),
but no new PC engine parity claim is made here.

### 2. Allocation pool versus per-client transmission ceiling

**Observed global allocation pool:** `g_hudelems` is symbol `0x281f1d0`, size
`0x250e0` bytes. GOT slot `0x1905e54` points there. `HudElem_Alloc 0xa2aaec`
searches in strides of `0x88` bytes, tests the active/type byte at element
`+0x70` (`0xa2ab10..30`), advances at `0xa2b268..27c`, and loops while byte
offset is at most `0x250df` (`0xa2b280..290`). Thus **1,116 global slots**,
shared across owners, not 1,023 slots per client. No per-client quota appears
in this allocator. Owner is stored at `+0x7c` (`0xa2b208..20c`); argument two
is stored at `+0x80` (`0xa2b234..238`). Exhaustion returns null at `0xa2b294`.
`GScr_NewClientHudElem 0xa2a584` calls it with the player's entity number and
zero at `0xa2a5dc..5e8`. Null invokes `Scr_SetErrorMessage` at `0xa2a608`
with `out of hudelems` (`0x11ebb70`), then `Scr_ErrorInternal` at `0xa2a61c`.
The wrapper has no rollback loop for earlier allocations.

**Observed per-client copy ceiling:** `HudElem_UpdateClient 0xa2b7b4`
initializes two counters to zero and destinations at client `+0xbfc` and
`+0x1b00` (`0xa2b7c8..7e8`). It filters owners to `1023` (global) or the
requested client (`0xa2b8d0..904`). Element `+0x80` selects a category
(`0xa2b908..91c`). For either category, count greater than `0x1e` (30)
skips the copy (`0xa2b930..938`, `0xa2b970..978`); otherwise it increments
and copies `0x1f` words, i.e. `0x7c` bytes. The four unrolled iterations
repeat these checks (`0xa2bb40/80`, `0xa2bd4c/8c`, `0xa2bf58/98`). Therefore
**31 elements per category per client**, not 31 new allocations. Extra
eligible elements remain allocated but are omitted from this client copy;
these branches do not throw an allocation error. Shared global elements
compete for the same capacity. There is no sort-based selection in this
copy path.

**Original baseline inference (superseded below):** all 30 elements use `newclienthudelem`, with the
same default category and no category change in the renderer. They leave
only one slot in that category for other eligible elements. This is a real
capacity risk with stock/map HUD. Which particular elements are omitted in
a running map is not established here, and no visual result is claimed.

### 3. Disconnect cleanup: freed by the engine

`ClientDisconnect 0xa0f29c` calls `HudElem_ClientDisconnect(gentity_t*)` at
`0xa0f528`. The latter scans the same `0x88`-stride pool, checks active/type
at `+0x70` and compares owner `+0x7c` to `entity->number` at entity `+0`
(`0xa2b2b4..300`). Matching elements receive `Scr_NotifyNum` at `0xa2b340`,
then `Scr_FreeHudElemConstStrings` at `0xa2b358`, `Scr_FreeEntityNum` at
`0xa2b388`, and have their type byte cleared at `0xa2b3a4`. Slots are reusable
by the allocator. This covers the panel's client-owned pool even though its
`endon("disconnect")` prevents script cleanup. Global owner `1023` does not
match a normal client number and is not destroyed by this filtered path.

`HudElem_DestroyAll 0xa2b3e0` is separate, unfiltered whole-pool teardown:
strings freed at `0xa2b4ec`, script entity freed at `0xa2b51c`, type cleared
at `0xa2b538`, then the whole `0x250e0` bytes zeroed at `0xa2b568..57c`.
Callers include `G_ShutdownGame(int)` at `0xa41c34` and `G_LoadGame(SaveGame*)`
at `0xa56d4c`. Disconnect does not need to wait for that global cleanup.

## Unverified

* Actual stock/map occupancy of the 31-slot category, and which panel/stock
  elements are omitted. Next experiment: inventory eligible elements and
  their pool order on a controlled Android map before/after panel creation.
* Visual sort, fullscreen coverage, glyph extents and physical bindings.
  Next experiment: the authorized PC then Android capture/input run below.
* Runtime execution of the exact compiled panel on Android, including error
  paths and lifecycle callbacks. Next experiment: deploy the compiled probe
  in a separately authorized session and retain logs for confirm/back/death,
  replacement, round end and disconnect. Static teardown is established;
  no runtime test was performed in this task.

## Budget and lifecycle correction (2026-10-30)

Owned by task 3f6543c7. No binary re-analysis or game run. Engine findings above
are unchanged. Original 30-element counts and round-end gap describe the prior
renderer, not the corrected source.

Current source `_savequit_hud.gsc::build/sync_rows/draw/release` allocates:

| Mode | Fixed elements | Actual row elements | Total ceiling |
| --- | --- | --- | --- |
| List | backdrop, title, shared scroll/error/empty status, two prompts = 5 | min(rows, 7), one composed text each | 12 |
| Choice | backdrop, title, shared status/prompts footer = 3 | rows, max 3 | 6 |

No header cells, invisible spare rows or transparent extra choice cells remain.
List scale is 1.1 to fit the composed map/round/date/committed-state line;
16-character map truncation, anchors and sorts are retained. The actual stock
occupancy N of the **shared 31/category/client** copy budget is unknown. Leaving
19 list / 25 choice places is deliberate margin, **not** proof that N fits.
Only in-game inspection can measure that occupancy, glyph widths and pool order.

`open` starts a list-only `between_round_over` watcher. `boundary` checks open
and token ownership plus list mode, then closes before calling `on_close`.
`close` invalidates the token and releases the pool. Confirm/back/boundary
orderings cannot release twice or run two callbacks for the same owned session.
Choice has no watcher; the helper also refuses it, including the opening tick.
Death uses the same invalidating close; disconnect engine findings above remain.

Verification output: `research/evidence/panel-budget-offline.txt` (121 tests,
compile/build/install checks all exit 0, plus build-only probe).

Evidence: `tools/lib/panel_tests.py` executes allocation, draw, boundary, handle
and release from the real GSC via `tools/lib/gsc_offline.js`, with mocked HUD
methods. Tests assert exact 5+min(rows,7) / 3+rows counts, full destruction,
list callback/token race orders and choice survival. VM thread/event scheduling
is excluded: source-level results are not runtime acceptance.

## Runbook for a separately authorized test session

Use a disposable empty profile, PC x86 then Android aarch64. No deployment is
authorized by this document. `tools/probe/panel.sh` defaults to the verified
`elo` profile; explicitly point T6_MODS_DIR/T6_STORAGE_ROOT at the disposable
profile. `--build-only` does not deploy. The probe refuses engaged stores with
`t6sq_panel_seed_refused`, snapshots exact dvars and restores on the complete
path. Interruption leaves eight fabricated saves, requiring profile reset.

1. Capture the initial seven rows from eight committed distinct-map/slot saves.
   Follow `tools/probe/panel/README.md`: seven DOWN taps yield `2-8 / 8` with
   `zm_probe_07`, round 19 selected; one UP selects `zm_probe_06`. Retain captures
   and physical button mapping, resolution and safe-area settings.
2. In separate runs observe list closure at `between_round_over`, simultaneous
   confirm/back, death, replacement and disconnect. Verify controls are restored
   and callbacks once. Observe map-start choice survival at the opening boundary;
   the probe's delayed choice alone does not establish same-tick ordering.
3. Repeat on Android and inventory actual stock/global category occupancy before
   and during each surface. Retain pool-order/log evidence and captures, including
   no clipped text, lost stock counters or residual HUD after close.

## Unverified runtime acceptance

PC and Android rendering, physical input, live stock occupancy and VM event
ordering remain open. The static engine inspection establishes the ceiling and
disconnect cleanup; offline execution establishes only renderer source behavior.

## Budget supersession (2026-11-14)

Task `t_d410a63a`. The "Budget and lifecycle correction (2026-10-30)" table above
— 5 + min(rows,7) = 12 for the list, 3 + rows = 6 for the choice — describes the
renderer of that day and is **superseded**, like the 30-element baseline it
replaced. The shipped renderer (`mod/_savequit_hud.gsc::build`) keeps one
retained pool per player:

| Surface | Pooled elements | Drawn at most |
| --- | --- | --- |
| list | 23 (shared pool) | 12: backdrop, title, status/message, two prompts, up to seven rows |
| choice | 23 (same pool) | 9 + inventory when supplied: backdrop, title, "ACTIONS", up to three rows, status, two prompts, inventory heading/text and up to eight perk slots |

Two standalone elements sit outside the pool and are only painted while the panel
is closed (each is dropped by `confirmation_tick` / `status_set` when
`is_open(player)`): the boundary notice and the phase banner. Worst case in the
measurable category is therefore the 23-element pool, not 25; the pool arithmetic
(23 pooled, ≥ 6 slots left of the 31 ceiling) is asserted by
`tools/lib/hud_lint.py::test_the_client_element_budget_leaves_room_for_the_stock_hud`
and the renderer's own count by `tools/lib/panel_tests.py` (`allocations == 23`).

Everything the 2026-10-30 section says about the ceiling itself (31 elements per
category per client, `HudElem_UpdateClient 0xa2b7b4`, extra eligible elements
silently omitted from the client copy, disconnect cleanup in
`HudElem_ClientDisconnect 0xa2b2a0`) is unchanged and still measured on the guest
image. What remains unmeasured is the stock occupancy N of that category: with 23
pooled elements, only 8 slots are left for the stock HUD, and nothing offline can
say whether the zombies HUD needs more. The runbook below is still the experiment
that answers it — step 3 now also asks for the occupancy count with the pool
live.
