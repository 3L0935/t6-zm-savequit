# T6 Zombies / Plutonium script surface and persistence

Research date: 2026-10-29. Owner: scout, task a7d17767. Static evidence is reused,
not re-decompiled. No game launch, deployment, profile mutation or dependency
installation occurred in this task. PC is the development target; Android is
the acceptance target. Confidence labels distinguish binary facts, documented
contracts and reported runtime observations.

## Decision

Use the **archived dvar key-set route** as the candidate persistence backend.
The PC restart round trip is now **verified**, not inferred: a nonce written and
flushed by one game process was read back with `getdvar` by a later process,
after the game had been fully closed (see “PC restart round trip: verified”).
Android has a statically traced command/config chain but no phone restart
acceptance. Do not build arbitrary storage on `setsaveddvar`: it is CSC-only and
checks an existing dvar's flag `0x1000`, which differs from archive flag **1**.

Sources: [engine audit §4](engine-notes.md#4-persistence-candidates-explicit-answers),
[PC experiment log](../notes/STATUS.md), and
[retained marker witness](evidence/gsc-api-pc-markers.txt).
**Confidence: High** for static gates, current marker contents and the PC
restart round trip. Bounds, crash safety and Android durability remain unverified.

## Evidence identities and interpretation

- PC native tables: [pc-builtins.json](evidence/pc-builtins.json), 2,069 rows,
  PE32 i386 `t6zm.exe`, SHA-256
  `2aff340f22f0c68bf46511c7bbc6167e4bb84524817f54cae08e8f60e6f9afc3`.
- Android guest: [guest-builtins.json](evidence/guest-builtins.json),
  [guest extension table](evidence/guest-pluto-builtins.json), ELF32 AArch64
  ILP32 `t6zm_guest.elf`, SHA-256
  `6addeabea61ded13dc3b33a82197f287d29288e0a39549886530a50876925c71`.
- Handler bodies and command chain: [guest-focused.asm](evidence/guest-focused.asm),
  [pc-focused.asm](evidence/pc-focused.asm), summarized in [engine-notes.md](engine-notes.md).
- Runtime-module limitation: [pluto-cmdexec-audit.asm](evidence/pluto-cmdexec-audit.asm).
  A registration in a multi-game bootstrapper does not prove its T6 binding.

All addresses below are virtual addresses in the named target. Registration
proves a callable name/dispatch candidate, not successful runtime behavior.
The two file-IO stubs are an explicit example. No Android result is inferred
from a PC observation.

## File IO and profile operations

| Function / operation | Source and finding | Confidence |
| --- | --- | --- |
| `openfile`, `closefile`, `freadln` | Native server/client rows in both builtin JSONs resolve to guest `0x3941cc` (`nop; ret`) or PC `0xa30d90` (`ret`). No usable native script IO in these tables. | High, bounded to these builds/tables |
| `fprintln`, `fprintfields` | Names **are registered**, but resolve to the same stubs; PC table entries `0xc6bcb8..0xc6bd00`, `0xd3c0a0..0xd3c0e8`. Earlier wording “no write builtin” must mean no working writer, not no write-like name. | High |
| `FileWrite`, `writefile`, `writeline`, JSON persistence | No registrations identified in the inventoried native/guest-extension tables. This does not exhaust unknown PC runtime extensions. | High for bounded inventory |
| `setsaveddvar` | Guest CSC `0x68d334`, PC CSC `0x7be970`; existing dvar lookup, flag `0x1000` check, then setter. Neither creates arbitrary keys nor establishes a file write/flush. | High |
| `setlocalprofilevar` | Guest `0xa5c268` uses schema/key lookup `0x74d808`; PC `0x6a68e0` validates through `0x605800` before setter `0x4b56f0`. Not a free-form profile dictionary. | High |

Sources: both builtin inventories and the body references in
[engine-notes.md §4](engine-notes.md#4-persistence-candidates-explicit-answers).
These correct the brief's older “read-only IO” and arbitrary-profile-slot
interpretations; they do not repeat the engine investigation.

### What is actually saved, where, and when?

For `setsaveddvar`, restart persistence, output location, maximum string length,
eligible dvar count and flush timing have **not been demonstrated**. Its body
proves only a gated setter. Calling its target “a saved profile field” would
exceed that evidence.

The Android engine has independently identified outputs: `players/config_zm.cfg`
for archived config, and `players/user_common.cgp` plus `user_zm.cgp` for profile
buffers. Each profile writer writes 1,000 bytes; this is **not** a payload
allowance for arbitrary saved dvars. `CL_WriteUserConfigIfModified 0x10203d0`
checks initialization and dirty flag 1; a frame call exists at `0x1020b90`.
Profile saving has separate dirty/status gates at `GamerProfile_SaveChanges
0xad0abc`. No call chain here establishes that `setsaveddvar` lands in `.cgp`.
Source: [Android persistence paths](t6requiem-port.md#part-f-t6requiem-android-port-loader-printing-and-persistence), symbols/addresses in its
persistence table. **Confidence: High, static Android evidence only.**

For the tested **PC archived-dvar route**, the exact observed file is
`<PLUTONIUM>/storage/t6/players/mods/probe/plutonium_zm.cfg`.
It contains `t6sq_probe_a "early"`, `t6sq_read "early"` and
`t6sq_v3_read "early"` at lines 203, 205 and 208. This establishes only current
file contents. It does not identify the script version that wrote each marker,
a process restart, or the origin of the v3 read-back. The contradictory operator
accounts are detailed under Unverified. The witness retains only probe lines,
line numbers and the original file digest. This observation concerns this mod's
namespace, not an Android path contract or isolation for every mod name.
**Confidence: High for file contents; restart round-trip unverified.**

## Commands as the candidate PC workaround

| Operation | Evidence / restrictions |
| --- | --- |
| `cmdexec(text)` | Guest extension server wrapper `0x90b9bc`, client wrapper `0x90b9d8`, one argument; implementation `0x90b82c` queues through `Cbuf_AddText 0x8d6094`. [Guest extension dump](evidence/guest-pluto-builtins.json), [engine audit](engine-notes.md). |
| `seta key value` | Guest registration `0x9a9658`, handler `0x9aa708`, ORs archive bit 1 at `0x9aa780..0x9aa790`. PC handler `0x409dc0`, flag helper `0x4e8a00`. Creates the archive/config candidate; not equivalent to `setsaveddvar`. |
| `writeconfig` | Guest `Com_WriteConfig_f 0x8faa90` → writer `0x664bc0` → `Dvar_WriteVariables 0x9ab578`; PC registration `0x88d130`, handler `0x49ea70`, callback `0x88df40` filters bit 1. Native file writer, bypassing script IO stubs. |
| `getdvar(key)` | Present in the PC read-back probe [zzz_sq_probe.gsc](../tools/probe/zzz_sq_probe.gsc); current config contains `early`, but a relaunch read-back is unverified. No claim that this is a native-table registration: its absence there is not proof the language cannot read dvars. |

**Confidence: High** for static paths and retained PC file contents only;
script execution and restart chronology are not independently attributed.
`writeconfig` without an explicit filename is the reported variant. A custom filename, `exec` reload, `dumpvars` output,
all-command availability and unrestricted filesystem access are unverified.
No whitelist inventory has been established. Queuing a command is not proof
that it has drained, succeeded or become durable.

The **guest** formatter admits at most 1,022 bytes before queueing. Treat this
as a guest command-text bound, including verb/key/separators/escaping, not a
measured PC payload allowance or total config quota. Source: `scrpluto_cmdExec`
body and [engine audit §4](engine-notes.md). Strings, escaping and aggregate
capacity need independent tests. Config output also contains unrelated archived
dvars. Neither a successful close nor a logical generation marker proves
atomic disk replacement or safety against a truncated shared config.

The inspected PC bootstrapper's candidate `cmdexec` sink selects **IW5 MP**,
so that static candidate alone never proved T6 reachability. The PC markers do not resolve that candidate's disassembly or independently
prove which script/handler produced them.

## Dvars, strings and arrays

The following table is generated from the existing native inventories, using
`common_functions` rows (server surface). It records **registration**, not
all edge-case semantics or a newly executed script test. Source: the two JSON
inventories above. **Confidence: High for rows/addresses.**

| Name | Android guest handler | PC handler |
| --- | --- | --- |
| `setdvar` | `0x79a120` | `0x83ce80` |
| `setdvarint` | `0x79a3c4` | `0x83cf70` |
| `makedvarserverinfo` | `0x791100` | `0x83cfd0` |
| `getsubstr` | `0x4d2144` | `0x840150` |
| `issubstr` | `0x4d34f0` | `0x840110` |
| `tolower` | `0x4de554` | `0x8401f0` |
| `toupper` | `0x4de70c` | `0x840260` |
| `strtok` | `0x4dd1bc` | `0x8402d0` |
| `int` | `0x7797b8` | `0x83d4f0` |
| `float` | `0x779608` | `0x83d570` |
| `array` | `0x4ccda4` | `0x8406f0` |
| `isarray` | `0x78af14` | `0x83cb60` |
| `arraycopy` | `0x4ca148` | `0x840a90` |
| `arraycombine` | `0x4ca0c4` | `0x8409d0` |
| `arrayinsert` | `0x4ca208` | `0x840960` |
| `arrayremoveindex` | `0x4ca2b0` | `0x8408d0` |
| `arrayremovevalue` | `0x4ca354` | `0x840840` |
| `isinarray` | `0x4d332c` | `0x840b20` |
| `arraysort` | `0x4ca424` | `0x840bd0` |
| `getarraykeys` | `0x7816e0` | `0x83de00` |
| `getfirstarraykey` | `0x782d44` | `0x83de80` |
| `getnextarraykey` | `0x785e14` | `0x83ded0` |

Client-side typed setters are separately registered: guest `setdvarbool
0x68769c`, `setdvarfloat 0x68779c`, `setdvarint 0x687910`, `setdvar 0x68725c`;
PC `0x7beb40`, `0x7beba0`, `0x7bec20`, `0x7be890`. Client readers named
`getdebugdvar`, `getdebugdvarint`, `getdebugdvarfloat` are at guest `0x676900`,
`0x676ba8`, `0x676a4c` and PC `0x7beaa0`, `0x7beae0`, `0x7beb10`.
Source: `client_functions` rows in both inventories. These names do not prove
shipping-mode permissions, nor that a server can invoke CSC functions.

`getdvarint`, `getdvarfloat`, `getdvarvector`, `.size`, indexing and conversions
need language/compiler evidence rather than an invented builtin-table entry.
The current probe uses `getdvar`; its restart behavior is unverified here. No JSON encoder/decoder
was identified in these tables; a schema codec would need explicit project
implementation and offline round-trip tests, not an assumed `json` builtin.

## Player / level fields and stock map hooks

`player.score`, `kills`, `downs`, `headshots` have native field descriptors and
setters, rather than a general file/schema API. Guest setters are respectively
`0x6424c4`, `0x641d14`, `0x6414c4`, `0x641a18`; matched PC setters `0x81fb70`,
`0x81fc30`, `0x81fd50`, `0x820190`. Score clamps and other setter effects mean
raw memory assignment and field assignment are not interchangeable. Sources:
[guest-client-fields.json](evidence/guest-client-fields.json),
[engine-notes.md entity/client/scoreboard section](engine-notes.md).
**Confidence: High for documented native descriptors/bodies.**

Script-managed level fields have concrete PC script evidence:
`init_levelvars()` sets `level.start_round` and `level.round_number` at
`_zm.gsc:835–839`; `round_think()` calls `level.initial_round_wait_func` at
3400–3401. `start_of_round` notification occurs after spawner launch at
3459–3460, so it is not a pre-spawn barrier. Source hash, bytecode provenance,
assembly and exact paths: [resume.md](resume.md#part-a-resume-sequence-in-the-pc-t6-round-driver).
**Confidence: High for PC static control flow, Android ordering unverified.**

Door, power and buildable state cannot be inferred from assigning one generic
level field. The official feature documentation illustrates the Zombies flag
system using `level.flag[flagname]`, notification and trigger-permission updates;
this demonstrates why changing only the stored bit may omit effects. Actual
per-map restore needs the extracted map functions and their side effects.
[stock-maps.md](stock-maps.md#part-a-stock-bo2-map-conventions-and-restore-boundaries) is explicitly marked as rejected raw material
pending corrections; it is not promoted here as verified generic coverage.
No successful community-derived universal door/power restore recipe was read.

## What Plutonium documents adding

Primary source, read live on 2026-10-29:
[New Scripting Features](https://plutonium.pw/docs/modding/gsc/new-scripting-features/).
**Confidence: High as the official PC contract, not Android runtime acceptance.**

- `replaceFunc(original, replacement)` redirects loaded script function calls;
  install it in a custom script's `main()` before the target first executes.
  Engine-direct `CodeCallback_*`, map/gametype `main()` and Zombies
  `gamemode_callback_setup()` are excluded. Replacing their called functions
  or overriding the full script is the documented alternative.
- Custom scripts have `main()` before stock gametype/map main and `init()`
  after gametype start. Documented order: custom main → gametype main → map
  main → `_callbacksetup::startgametype` → custom init.
- `scripts/zm/<mapname>` and `scripts/zm/<gametype>` allow scoped automatic
  loading of root-level scripts. User subfolder `main`/`init` functions are
  not automatically called. Full stock overrides use the corresponding path
  under `storage/T6/`.

The guest extension dump independently registers `replacefunc` (2–3 args),
`getfunction` (2), `getfunctionname` (1), `getdetour` (1),
`disabledetouronce` (1), `cmdexec` (1), with separate server/client wrappers.
It also registers server method `setclientdvar` (2 args, `0x90ba0c`). Source:
[guest-pluto-builtins.json](evidence/guest-pluto-builtins.json). **Confidence:
High for guest registration**; exact semantics for undocumented functions,
and equivalent handlers in the current PC T6 runtime, remain unverified.
`setclientdvar` registration is not persistence evidence.

The official [compiler limitations](https://plutonium.pw/docs/modding/gsc/compiler-limitations/)
page recommends GSC Tool and explicitly scopes its listed foreach/operator/
notify bugs to the old compiler. Do not impose those old limitations on the
installed gsc-tool without a reproduction. The official
[GSC language page](https://plutonium.pw/docs/modding/gsc/) is introductory,
not a file-IO, saved-dvar or JSON API specification.

## Community investigation and BO3 comparison

The required live forum search was attempted at
[Plutonium search: saved dvar](https://forum.plutonium.pw/search?term=saved%20dvar&in=titlesposts).
The assigned browser displayed Cloudflare's security verification page
(Ray ID `a5248399286c8e67`), not posts. No bypass, alternative browser, download
or credentials were used. Thus there is **no verified forum answer in this
session** for saved-dvar limits, mod storage or stock-map door/power behavior.
Search-index snippets are not substituted for a source post. This is an access
gap, not evidence that the community has no answer.

UEM's [project site](https://ultimate-experience-mod.com/) advertises persistent
progression/cloud features. Existing [BO3 research](prior-art.md#part-a-bo3-zombies-save--quit-two-sphynx-mod-dossiers) separates
this from Reforged Beta's match Save & Quit, and records the “IO Saving Method”
credit lead. Neither supplies an inspected implementation. **Confidence:
Medium, inherited source research rather than a fresh fetch in this task.**
“Cloud” alone cannot distinguish synced profiles, external services or another
storage method. Equating it with T6 `setsaveddvar` or config persistence is
unsupported. No leaked source or forum attachment was fetched.

## Unverified

## PC restart round trip: verified (2026-10-29, 21:33 → 21:42)

The earlier contradiction is closed by an executed two-phase probe rather than
by re-reading the old accounts. Two scripts, one mod folder, so both phases use
the same `players/mods/probe/plutonium_zm.cfg`:
`tools/probe/restart/writer/zzz_sq_restart.gsc` and
`tools/probe/restart/reader/zzz_sq_restart.gsc`, deployed with
`tools/probe/phase.sh w|r`.

Sequence, from the retained artifacts:

1. **Writer process**, `main/console_zm.log` opened *Thu Oct 29 21:32:23 2026*.
   It runs `cmdexec("seta t6sq_nonce r7q2")` then `cmdexec("writeconfig")`, and
   two more flush pairs. The config then contains `seta t6sq_nonce "r7q2"`,
   `seta t6sq_try "4"` and `seta t6sq_w_ran "yes"` (mtime 21:33:10), and the
   counter reaching 4 shows the whole sequence ran.
2. The **game is fully closed**: no `t6zm` process remains.
3. At least two further game processes start and exit (logs opened 21:34:47 and
   21:37:28) before the reading process, so the restart is not a match restart
   inside one process.
4. **Reader process**, `console_zm.log` opened *Thu Oct 29 21:41:26 2026*. It
   calls `getdvar("t6sq_nonce")` at map start, writes the result, and flushes.
   The config afterwards contains `seta t6sq_r_nonce "r7q2"` and
   `seta t6sq_r_ran "yes"` (mtime 21:42:23, sha256
   `1653d01cc36a2215f2504eb7c6afc1519ed33f6fe579445e055d868503a56330`).

The reader never writes `t6sq_nonce`, so the value it read cannot come from its
own memory: it was restored from the config at process start.

**Conclusion:** `cmdexec` → `Cbuf_AddText` → `seta` (archive bit) → `writeconfig`
→ disk → **process restart** → dvar restored → `getdvar` returns the value. The
PC storage route is established end to end.

Limits that remain, and the earlier contradiction they explain:

- The archived history (`notes/STATUS.md` v2 claim versus the v3 probe header)
  is superseded, not reconciled: no dated trace ever established which run wrote
  `t6sq_read`. It no longer matters, because the round trip is now proven by an
  attributable pair of runs.
- Not covered: how many dvars and bytes the config tolerates, how a kill inside
  `writeconfig` behaves physically, and whether Android reproduces the chain.
- Anomaly to watch, unrelated to the verdict: in single-map runs of this session,
  a GSC thread stopped after about two flush pairs, and the control reads
  (`t6sq_r_abs`, `t6sq_r_var`, `t6sq_r_late`) never landed. The chunked writer
  must therefore not assume an unbounded number of `cmdexec` calls per thread;
  verify the per-thread command budget before relying on it.

### Superseded history (kept for provenance, no longer load-bearing)

The old accounts disagreed and neither was dated: `notes/STATUS.md:107–125`
claimed v2 wrote `t6sq_read` after a relaunch, while
`tools/probe/zzz_sq_probe.gsc:1–9` said v2 left no trace, and
`evidence/gsc-api-pc-markers.txt:6–11` showed all six markers in one config with
no process chronology. That conflict is now moot: the round trip above was run
with an attributable writer/reader pair. Do not reuse those old markers as
proof of anything.

Never reuse the current `early` keys as proof of a new test.


| Question | Exact experiment / evidence needed |
| --- | --- |
| Does `setsaveddvar` persist, where, and when? | In a separately authorized isolated CSC test, select an existing eligible `0x1000` string dvar after recording its name/type/flags. Change a nonce, sample config/profile file hashes and timestamps before/after idle, menu return and clean quit, then relaunch and read it. Separately test a new name and an ineligible existing dvar, retaining errors. Do not overwrite gameplay settings without restoring them. |
| Maximum value length / number of dvars | On isolated PC and phone profiles, sweep command lengths around 1,022 bytes and value lengths independently; increase key counts geometrically until first failure. Verify exact read-back after restart, not just output length. Retain last-good/first-bad cases, file sizes and build hashes. Existing archived dvars count toward aggregate occupancy. |
| PC command cap and executable command set | Obtain the T6-bound handler or run a bounded harmless probe matrix; distinguish unknown command, blocked command, successful enqueue and completed operation. Guest formatter bounds do not settle PC bounds. |
| Filename override, reload, `dumpvars` | Probe only dedicated output names in an authorized isolated mod profile. Record console diagnostics, actual output path/content and startup reload behavior. No verified `dumpvars` file writer is claimed. |
| Language helpers beyond the inventory | Compile minimal `getdvarint`/`getdvarfloat`/`getdvarvector` and `.size` examples using the installed compiler; inspect disassembly/opcodes, then run each in the intended VM with known inputs. Keep absence from native tables separate from compiler/language support. |
| Forum knowledge / stock map hooks | Referent obtains visible text or a PDF of exact public threads through normal access, or supplies concrete dead-thread URLs for archive lookup. Cite export/date, compare claimed hooks against owned `_zm.gsc`, door and power bodies; never turn snippets into verified API claims. |
| UEM's backend | Ask author for public API/path documentation or inspect an authorized compiled artifact with appropriate tooling in the owning BO3 task. A cloud marketing claim does not settle the mechanism. |

### Next three experiments, in priority order

1. **Restart acceptance — PC done, Android pending.** The two-script nonce
   experiment was run on PC on 2026-10-29 and passed (see “PC restart round trip:
   verified”). Run the same pair on Android, retaining process chronology and the
   absent-key control.
2. **Capacity and parser safety:** measure per-command/per-value/key-count bounds
   independently on both targets; include spaces, quotes, backslashes, newlines
   and command separators. A payload must never execute unintended commands.
   Compare all chunks and a digest after restart.
3. **Durability:** interrupt before enqueue, between chunk updates, during writer
   output and after close; test idle/menu/clean-quit flush timing independently.
   Accept only if restart chooses a complete generation or reports corruption,
   never silently restores a partial match. A generation marker alone does not
   recover bytes lost through config truncation.

## Search journal and credibility

Queries entered in the assigned browser:
`site:forum.plutonium.pw setsaveddvar`;
`site:forum.plutonium.pw "writeconfig" gsc`;
`site:forum.plutonium.pw zombies save file gsc`.
The first was rewritten by Google toward unrelated results; the second returned
no documents; the third returned unrelated modding results. None supplies a
usable primary forum citation. The direct forum query above then met Cloudflare.

Local prior knowledge was searched with `rg` in `research/` and the project notes;
`um kb` is not required when the available project evidence already records the
facts. Later checks of `notes/STATUS.md`, the hand-off notes (unpublished) and the actual probe
config identified current PC markers, but conflicting v2 accounts prevent
promoting them to a verified restart result. No archive replay was attempted because no concrete dead thread URL
was located; the Cloudflare search page is not classified as a dead thread.
No screenshots were captured: claims are textual, and no visual behavior is
asserted. Official docs are primary contract evidence; binary tables/bodies
are build-specific evidence; the prior experiment is a recorded observation;
unread forum content and inferred BO3 implementation remain unverified.
