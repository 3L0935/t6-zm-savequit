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

**Inference for the panel:** all 30 elements use `newclienthudelem`, with the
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

## Runbook for the planned test session

Do not execute during this audit. Use a disposable profile with no saves or a separately backed-up config. The probe writes real save dvars; interruption before `t6sq_panel_done restored` leaves fabricated saves (`tools/probe/panel/README.md`). The script default at `tools/probe/panel.sh:14` points to `steamuser`, whereas `research/RECON.md` identifies `elo`: set `T6_MODS_DIR` explicitly to the verified disposable profile's actual mods directory, and verify `T6_STORAGE_ROOT` too before deploying. With game closed, the existing command `tools/probe/panel.sh` builds and deploys; `--build-only` does not deploy. Follow the session's explicitly authorized install procedure, PC first then Android compiled build.

1. Launch solo, wait for spawn plus approximately two seconds. Capture the two-row list with round 12 and 7 and timestamps specified in `tools/probe/panel/README.md:57-60`.
2. Try `1`/`3` (up/down), `F` (select), `G` (back), recording actual bindings. Move to the second row and capture the selected list before selecting. **This is selection, not scrolling**: two rows fit in seven visible slots. Actual scrolling requires a separately prepared probe with at least eight committed rows; the existing probe cannot produce the requested scrolled capture. Do not claim it did.
3. Select once; verify HUD clears. Play to next `start_of_round`, then wait four seconds (`tools/probe/panel/zzz_sq_panel.gsc:70-72`). Capture the three-intent choice, move and confirm. Check cleanup and `t6sq_panel_done restored` in the script log. Test back on a separate run, and death/round-end/replace in dedicated controlled runs; the normal probe does not exercise all those paths. PC console log / Android `players/mods/panel-probe/games_mp.log` are documented in the probe README.
4. Repeat on Android and report input device, resolution, captures and log. A PC success is not Android acceptance.

| Symptom | First diagnostic and local adjustment site |
| --- | --- |
| Stock HUD appears in front | Capture offending element and timing; compare layer constants `mod/_savequit_hud.gsc:32-34` and backdrop `:276-287`. Ordering is an unproven runtime assumption; do not blindly raise values. |
| 1/3/F/G do nothing | Record actual binds/platform; check polling `mod/_savequit_hud.gsc:200-208` and binding table `mod/_savequit_input.gsc:30-37`; Android physical mapping is unverified. |
| Text clipped/overlapping | Capture resolution and safe-area settings; layout constants `mod/_savequit_hud.gsc:40-55`, list anchors `:239-266`, truncation `mod/_savequit_panel.gsc` cell formatting. Adjust only after observing which constraint failed. |
| Residual elements after close | Identify exit and pool field; `mod/_savequit_hud.gsc:341-359`, loop `:117-140`; round end and disconnect do not explicitly close as above. |
| No panel | Check probe seed/refusal and log, `tools/probe/panel/zzz_sq_panel.gsc:47-68`, script errors and the 31-slot client-copy ceiling, then construction `mod/_savequit_hud.gsc:75-94,214-272`. A missing trace does not distinguish failed registration from failure before logging. |

## Verdict: runtime-only questions, cheapest first

1. Two captures and actual button mapping on PC: do layout, highlight and all four actions behave as intended?
2. Observe closure after confirm/back and controlled death/round transition; separately test replacement and disconnect if the harness supports them.
3. Run on Android, verify the compiled probe and inputs, then repeat visual and lifecycle checks with stock HUD occupancy recorded. A scrolling capture needs a probe change and a fresh controlled run; it is not available from the current two-row fixture.

Android risk verdict: `getdvar` availability and client-owned HUD disconnect cleanup are established statically; the concrete remaining engine risk is the 30-element panel competing with stock HUD for a 31-element client-copy category. Visual and runtime acceptance remain open.
