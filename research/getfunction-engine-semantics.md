# Dynamic function lookup and function equality

Owner: owl. 2026-11-02. Scope: binary evidence for the identity gate in
`buildables.md:748–769`. No deployment, game launch, prefix write, or changes to
the Android probe. **Android lookup and equality are established statically;
PC equality is established; PC extension lookup remains unverified.** Static
findings are not runtime acceptance.

> **Superseded on one point (2026-11-02, orchestrator).** This document asks the
> provider to stay `callback-unsupported` until provenance is bounded. The
> identity gate was then amended (commit `2caf81d`, `buildables.md`
> §« Identity gate, amended ») to accept equality with the installed hook and to
> refuse only a failed or differing resolution; the measured guest run
> (`android-getfunction-probe.md`) supplies that equality. The turbine bench
> route is implemented on that basis (`29ff0d5`). PC lookup parity stays out of
> scope for the increment. The binary evidence below is unchanged and remains
> the reference for what a lookup may return.

## Artifacts and evidence

All new evidence is in [evidence/getfunction-engine](evidence/getfunction-engine/).
`identities.json` records full file digests and lengths:

| Target | SHA-256 | Architecture |
| --- | --- | --- |
| Android `t6zm_guest.elf` | `6addeabea61ded13dc3b33a82197f287d29288e0a39549886530a50876925c71` | ELF32, AArch64 instructions, 32-bit guest values |
| PC `games/t6zm.exe` | `2aff340f22f0c68bf46511c7bbc6167e4bb84524817f54cae08e8f60e6f9afc3` | PE32, x86 |
| PC `bin/plutonium-bootstrapper-win32.exe` | `684e8844ec6a7451e13a68afcf12a23436404a63ed6f1b4099cf3329205c257c` | PE32, x86 |

The historical `/tmp/opencode/t6/apk` extraction was absent. A **read-only**
`adb shell pm path com.t6requiem.bo2arm`, then `adb pull` of its installed
`base.apk`, recovered the APK into `/tmp/owl-getfunction-base.apk`. Its digest
is `5f49507caf46e6f3e00c5cc03a62c5768cb0d2d33bb692e367e219ccb6e2f628`.
Local ZIP extraction of `assets/guest/t6zm_guest.elf` produced
`/tmp/owl-getfunction-guest.elf`, 32,187,732 bytes, with the exact historical
guest digest. This justifies reuse of the historical registration table;
neither pull nor extraction executes the game or probe.

Primary evidence is `nm -S -C`, `llvm-objdump -d --demangle` for guest and
`objdump -d -Mintel` for PC, plus direct PE table reads. Complete selected guest
bodies are in `guest-handlers.asm`, with symbol sizes in `guest-symbols.txt`
and file offsets/body digests in `guest-locations.json`. PC bodies and table
entries are in `pc-equality.asm`, `pc-equality-types.json`, and
`pc-locations.json`. Addresses below are **virtual addresses**, not file offsets.

REA `open_binary` identified the PC artifact, but the first native query
(`search_strings`, literal `cannot compare`) hit the host's 300-second deadline.
The session log observed before close reported `java.lang.OutOfMemoryError:
Java heap space` in Ghidra constant propagation. No successful native-query
Evidence ID was returned. The unchanged query was not repeated; `close_binary`
returned `result:null`. Accordingly, no REA decompilation is cited as evidence.

## Android: missing module/export is a normal undefined result

Registration: existing `evidence/guest-pluto-builtins.json` gives `getfunction`
two arguments and server handler `0x90b8dc`. The newly captured
`guest-wrapper.asm` proves `scrpluto_getFunction_sv()` passes instance **0** to
`scrpluto_getFunction(int)` at `0x90b540`.

The complete handler (`0x90b540`, size `0x1d4`) establishes:

1. `Scr_GetString(instance, 0)` supplies the script path, then
   `scrcustom_canonicalPath` (`0x90873c`) normalizes it into a 128-byte buffer.
   `Scr_GetString(instance, 1)` supplies the export name (`0x90b54c–0x90b578`).
2. It iterates an existing object table: stride 24 bytes, instance stride
   20,000 bytes. Null objects are skipped (`0x90b584–0x90b5c4`). An object's
   path string is obtained from the 16-bit field at object `+0x30`, normalized,
   and compared using `scrcustom_equals` (`0x90b5c8–0x90b610`).
3. For a matching path, the export table starts at object plus the 32-bit
   offset at `+0x1c`. Export count is the 16-bit field at object `+0x34`;
   entries are 12 bytes. The export name index is at entry `+8`, and comparison
   calls `scrcustom_iequals` (`0x90852c`), not a name-only global lookup
   (`0x90b614–0x90b664`, `0x90b694–0x90b6c0`).
4. Success computes **object base + entry's 32-bit code offset at `+4`** and
   passes that address to `scrpluto_addFunction` (`0x90b668–0x90b68c`).
5. Exhausting all objects, or exhausting exports in the first matching object,
   reaches `0x90b704`: `Scr_AddUndefined(instance)` at `0x90b708`, followed by
   return. There is no missing-module/export `Scr_Error` call and no loader
   call on this path. A script present on disk but absent from this table is
   not loaded by this builtin. Duplicate matching paths do not cause a search
   of later objects after the first path match's export search fails.

This is a nonfatal **lookup miss for valid string arguments and a valid VM**.
It is not a guarantee that every malformed invocation is nonfatal:
`Scr_GetString` delegates argument conversion to `Scr_GetConstString`
(`0x9229c0`, call at `0x9229d8`), and return-value allocation can exhaust the
VM stack. The successful allocator itself calls `Sys_Error` at `0x90af54`
when its stack boundary is reached. These are distinct from a lookup miss.

Path normalization creates additional aliases, independently of same-path
replacement. The complete `scrcustom_canonicalPath` body is at VA/file offset
`0x90873c`, size `0x170`, SHA-256
`48af51dd2d00f2691fc471c71ad8030cc035b175a7d3b1ec2f26fb0aadf041be`.
Its helper `scrcustom_lower` (`0x9084f0–0x908528`) folds ASCII `A` through `Z`
only. The path loop changes backslash to slash (`0x908784–0x9087c4`). After
normalization, paths longer than four bytes lose a trailing `.gsc` or `.csc`
(`0x9087fc–0x90889c`); the literal bytes are at VA/file offsets `0x11da630`
and `0x11da628`, recorded in `lookup-static-followup.json`.

Consequently, `MAPS\\ZM_EXAMPLE.GSC`, `maps/zm_example.csc` and
`maps/zm_example` have the same normalized lookup key (static derivation,
not a runtime test). Both the requested path and object path take this route.
The helper copies into a size-limited buffer via `scrcustom_cat`
(`0x90869c–0x908738`), keeping at most size minus one bytes; the handler uses
128-byte buffers. Different longer inputs sharing their first 127 normalized
bytes can therefore also alias. The body contains no dot-segment resolution
or repeated-slash collapse. Do not equate this helper with filesystem
canonicalization or infer loader precedence from it.

Export comparison is separately ASCII case-insensitive through
`scrcustom_iequals` (`0x90852c–0x9085e0`), which uses the same lower helper.
These are verified **Android guest lookup** properties; PC lookup parity is
not established. A canonical stock-looking spelling is not stock provenance.

## Android: equality compares the exact 32-bit code address

`scrpluto_addFunction(int, unsigned char*)` (`0x90aec0`, size `0x18c`) writes
type **10** at the new `VariableValue +0`, then the supplied code address at
`+4` (`0x90b010–0x90b03c`). The value occupies an eight-byte VM slot; native
AArch64 instruction width does not turn its payload into a 64-bit pointer.

`Scr_EvalEquality(int, VariableValue*, VariableValue*)` is `0x9194f0`, size
`0x644`. Equal operand types bypass `Scr_CastWeakerPair2`; its type-10 branch
at `0x91956c–0x919570` goes to `0x919a9c`. That branch writes result type 7,
loads both payloads with `ldr w`, compares with `cmp w1,w0` at `0x919ab8`,
and writes `cset eq` as the result (`0x919abc–0x919ad0`). Thus two function
values compare equal exactly when their current 32-bit code addresses match.
No name comparison, tolerance, serialization, or source hash participates.

## PC x86: exact function equality; extension lookup unresolved

The type-name pointer table at `0xd64d38` maps index **10** to the NUL string
`function` at `0xc50e1c`. The comparison routine at `0x5add50` first compares
operand types (`0x5add62–0x5add6e`), then indexes the table at `0x5adf78`.
Entry 10, at file offset `0x1ad3a0`, is `0x5adf4c`.

At `0x5adf4c–0x5adf64`, the code writes result type **7**, loads the first
32-bit payload at `+4`, executes `cmp eax,[esi+4]` (`0x5adf57`) and `sete cl`
(`0x5adf5a`), then stores that Boolean at `+4`. This is the same exact
function-value equality rule as the guest. `pc-vm-callsite.asm` additionally
records the interpreter call at `0x8f6b5e` with two adjacent eight-byte stack
values. The PC function name is inferred from its behavior and guest parity;
the stripped PE has no observed `Scr_EvalEquality` symbol.

A bounded search for the complete NUL-terminated strings `getfunction` and
`getfunctionname` finds neither in this `t6zm.exe`. It finds them in the
bootstrapper at file offsets **`0x7df8c` / `0x7df98`**. This does **not** prove
registration, a handler address, or failure semantics. The bootstrapper's
section inventory includes `.payload`, `.cld`, `.clr`, `.main`, `.themida`,
and `.boot`; a simple search for absolute pointers to the strings did not
identify a handler. PC nonfatal absence semantics therefore remain open.

A further bounded offline search is captured in `lookup-static-followup.json`:
the two bootstrapper strings map through `.clr` to VAs `0x1274e98c` and
`0x1274e998`. Scanning all file bytes for their exact little-endian 32-bit
VA, RVA and file-offset representations finds zero occurrences. This rules
out those direct encodings in this file only; it does not rule out computed,
relative, decoded or runtime-installed references. No PC handler body was
recovered, so miss semantics and path/export normalization remain unverified.

## Consequence for the buildables identity gate

Guest evidence supports resolving an export on the intended loaded map,
checking `isdefined`, then comparing two function values for exact address
identity. PC equality is also supported, but PC miss behavior is not proven.
Keep `callback-unsupported`; no provider or fallback is enabled by this report.

**Separate trust limitation (derived from the lookup body):** the handler
resolves an export from the currently loaded script object. It does not check
stock script bytes or provenance. If a replacement script occupies the same
canonical path and export, resolving that path returns the replacement's
address. Comparing a live hook to that result can detect a hook redirected
elsewhere, but cannot certify stock provenance of a same-path replacement.
The contract's claim that lookup excludes **all same-path/export overrides is
invalidated** by this body: same-key replacement and normalization aliases
remain outside what address equality can reject. Additional provenance
evidence or a narrower explicitly reviewed trust boundary is required.
**The global identity/provenance gate is not cleared.** RECON and the contract
remain owned by main; this report supplies evidence for their correction.

## Unverified

- PC extension registration, actual handler, valid-string miss result, and
  path/export normalization, and whether runtime patches change the on-disk
  comparison branch.
- Android runtime continuation on misses and comparison against live stock
  hook values: owned by forge's existing probe, not duplicated here.
- Stock provenance of same-path replacement exports and effects of detours
  on loaded export addresses versus invocation; equality alone cannot prove it.

Next three experiments, in order:

1. Consume forge's existing Android probe logs, tied to this exact guest
   digest, for success, absent module, absent export, same/different function
   comparison and continuation. Do not launch a second Android probe.
2. In a separately planned PC test, capture the loaded Plutonium registration
   entry for `getfunction`, its handler bytes and module digest; follow its
   missing-module/export branches. Compare live VM equality bytes with the
   on-disk `0x5adf4c` body before transferring this static result to runtime.
3. In an isolated, planned fixture, replace one same-path script/export while
   preserving its public name; compare its live hook with independent lookup.
   Include case, separator and `.gsc`/`.csc` aliases and duplicate canonical
   object keys, recording object order and the selected code address.
   Use the outcome to establish a provenance gate or revise the identity
   contract before enabling the turbine provider.
