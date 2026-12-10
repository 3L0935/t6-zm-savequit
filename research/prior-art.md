# Prior art: BO3 and BO1 save/quit

Save & Quit in other Call of Duty titles, as reference only.

This file merges former standalone research documents, one part each. Section numbers carry the part letter (`§B.3` is section 3 of part B); a bare `§n` inside a part refers to that part. Short aliases defined in a part preamble (for example **AF**, **AL**) keep pointing at the part they name.

| Part | Former file | Subject |
|---|---|---|
| A | `bo3-savequit.md` | BO3 Zombies Save & Quit: two Sphynx mod dossiers |
| B | `bo3-mod-internals.md` | BO3 mod internals: persistence probe |
| C | `bo1-reference.md` | BO1 (T5) reference: BlackOpsGameSaves |

## Part A: BO3 Zombies Save & Quit: two Sphynx mod dossiers


Research date: 2026-10-29. This is prior art, not a T6 specification.

The README's “inspired by BO3 Zombies ... UEM, BO3 Reforged” is accurate only as modded-BO3 provenance. The examined UEM release proves persistent progression, not an active-match resume; the match Save & Quit evidence is Reforged Beta. **Confidence: High.**

### A.1 Acquisition, version, and authorship

#### Dossier A: Ultimate Experience Mod (UEM)

| Item | Evidence and conclusion |
| --- | --- |
| Canonical item and author | [Workshop 2942053577](https://steamcommunity.com/sharedfiles/filedetails/?id=2942053577), titled *Ultimate Experience Mod [Public v1.3.4 Build-001]* locally. The credit list identifies **Sphynx** as “Mod Developer”; a Workshop discussion labels Sphynx developer. **Confidence: High.** Sources: [credit list](https://uem.wiki.gg/wiki/Creditlist), [Workshop discussion](https://steamcommunity.com/workshop/filedetails/discussion/2942053577/3815165632070518924/). |
| Exact examined version | Local Steam item 2942053577, examined 2026-10-29: Public v1.3.4 Build-001; zm_mod.ff mtime 2026-10-09 22:36:17 +0200, SHA-256 d1857aee6dbd16ae141c7de92f931a18bd490a46e7f4e95a3e146590489e639c. **Confidence: High.** Host evidence: [RECON.md](RECON.md). |
| Acquisition / readability | The installed package has compiled T7 fastfiles and assets, not .gsc. Its zm_mod.rar contains only one stale zm_mod.ff; a basic strings pass exposed no GSC identifiers. No public source archive, standalone Save & Quit extraction, or source fork was located. **Confidence: High** for the package inventory; it does not prove source never existed. |
| What is actually persistent | UEM says player level/progression is saved between games/devices and publishes cloud-backed lifetime statistics. This is account progression, not evidence that an active map run can resume. **Confidence: High.** Source: [UEM site](https://ultimate-experience-mod.com/). |
| “IO Saving Method” lead | UEM credits **Kingslayer Kyle** for “Lua Help, Pioneer of Lua Huds, IO Saving Method, Encryption Method.” It is a persistence lead, but does not expose a primitive, signature, path, or prove use by Reforged Save & Quit. **Confidence: Medium** (first-party credit, unseen implementation). Source: [credit list](https://uem.wiki.gg/wiki/Creditlist). |

#### Dossier B: BO3 Reforged

| Item | Evidence and conclusion |
| --- | --- |
| Required public item and author | [Workshop 3667377161](https://steamcommunity.com/sharedfiles/filedetails/?id=3667377161), *BO3 Reforged Mod [Public 0.0.6-001]*, names **Sphynx** in its change notes. It contains “Save & Quit Slots.” **Confidence: High.** Source: [change notes](https://steamcommunity.com/sharedfiles/filedetails/changelog/3667377161). |
| Exact examined public version | Local 3667377161, examined 2026-10-29: Public 0.0.6-001; zm_mod.ff mtime 2026-10-09 22:24:58 +0200, SHA-256 93737870d052b67e3265e6453e5e01612efba098318919731960af79c8ac4b50. **Confidence: High.** [RECON.md](RECON.md). |
| Beta carrying advertised match Save & Quit | Local 3694474709, Beta-0.0.6-001, examined 2026-10-29; zm_mod.ff SHA-256 7360287d0707fe9e99e62ba793cf7a46f27b789650514ccba24acb8729a7f030. Its description explicitly promises continuation of an active game; the public description calls Save & Quit Beta-only until ready. **Confidence: High.** Sources: [Beta 3694474709](https://steamcommunity.com/sharedfiles/filedetails/?id=3694474709), [public 3667377161](https://steamcommunity.com/sharedfiles/filedetails/?id=3667377161). |
| Acquisition / readability | Both local Reforged packages contain compiled .ff/.xpak assets and no .gsc; inspected zm_mod.ff files have the T7 TAff0000 header. No standalone extraction or source fork was found. The code was not decompiled. **Confidence: High** for this acquisition status. |

### A.2 Entry/menu and framework

Reforged change notes identify **Save & Quit Slots**. They say Player and Mutator preset slots open with O, but do not identify the active-run save entry, its function, or a script filename. **Confidence: High** for this documented gap. Source: [change notes](https://steamcommunity.com/sharedfiles/filedetails/changelog/3667377161).

In five lines, Reforged is a standalone multi-fastfile overhaul. Its published surface includes security/performance work, mutator and per-player settings, menus, map-specific settings, and compatibility. Local packages include frontend/Zombies fastfiles, UEM/config.cfg, and T7Overcharged assets. Save & Quit therefore sits inside a framework, not an inspectable isolated GSC module. **Confidence: Medium** (feature list plus package layout; no call graph). Sources: [Beta description](https://steamcommunity.com/sharedfiles/filedetails/?id=3694474709), [RECON.md](RECON.md).

### A.3 Serialized-field matrix

“Restored” is only an author claim, not a proven byte-level schema.

| Requested field | UEM 2942053577 | Reforged evidence | Conclusion |
| --- | --- | --- | --- |
| Points, kills, downs, headshots, round | UEM lists many **lifetime** stats, including kills, headshots, downs, and points, but not a resumed match. | “Player progression” and “match state” have no individual scoreboard list. | **Unverified** for match Save & Quit. |
| Two slots, weapon identity, clip/reserve | No active-run claim. | “Weapons” only; no count, attachments, Pack-a-Punch, clip, or reserve detail. | **Unverified** beyond a broad weapons claim. |
| Equipment | No active-run claim. | “Equipment” is explicitly listed. | **Medium** that some equipment restores; exact fields **Unverified**. |
| Perks | Custom perks, but no active-run restore claim. | “Perks” is listed; a 3 March change note says “Save and Quit now saves Perk Change.” | **Medium** that perk changes are handled; exact list/order/effects **Unverified**. |
| Craftables, doors, power | UEM records door-related XP, not restoration. | No enumerated field. | **Unverified**. |
| Wonder-weapon quest step | No claim. | Beta says EE restoration is incomplete per map; notes add Nacht EE saving for “Barrels/Buttons/Samantha.” | **Medium** for named Nacht work; **Unverified** for generic quests. |

UEM source: [UEM site](https://ultimate-experience-mod.com/). Reforged broad fields/EE caveat: [Beta description](https://steamcommunity.com/sharedfiles/filedetails/?id=3694474709). Perk/Nacht details: [change notes](https://steamcommunity.com/sharedfiles/filedetails/changelog/3667377161).

### A.4 Persistence: the decision-relevant gap

No inspected public material gives a GSC write primitive, signature, path, dvar, engine slot, format, or read-back operation for Reforged Save & Quit. Compiled fastfiles cannot substantiate such a claim without unpack/decompile or runtime trace. **Confidence: High.** Sources: [RECON.md](RECON.md), [Beta description](https://steamcommunity.com/sharedfiles/filedetails/?id=3694474709).

UEM’s “cloud” wording and credited “IO Saving Method” must not be converted into a claim of FileWrite, Lua IO, or archived dvars on T6. **Confidence: High.** Sources: [UEM site](https://ultimate-experience-mod.com/), [credit list](https://uem.wiki.gg/wiki/Creditlist).

### A.5 Resume choreography

Reforged Beta promises continuation and says survival/high-round play has the strongest support. It does not publish snapshot timing, inter-round status, map-load staging, spawn order, restoration order, omitted state, or a mechanism that forces the round number. **Confidence: High** for both promise and omission. Source: [Beta description](https://steamcommunity.com/sharedfiles/filedetails/?id=3694474709).

The named Nacht EE work supports an explicit per-map layer, not a generic resume order. **Confidence: Medium.** Source: [change notes](https://steamcommunity.com/sharedfiles/filedetails/changelog/3667377161).

### A.6 Limitations

The author says Beta features can vary between maps and retain unfinished edge cases; not every EE step may restore. **Confidence: High.** Source: [Beta description](https://steamcommunity.com/sharedfiles/filedetails/?id=3694474709).

The public page advertises compatible Treyarch and supported custom maps, but that is not proof that Save & Quit works on every custom map. A user report there describes a custom-map clientuimodel capacity error; it evidences a framework/map limit, not a Save & Quit defect. **Confidence: Medium.** Source: [public Workshop page](https://steamcommunity.com/sharedfiles/filedetails/?id=3667377161).

On 23 August 2026, Workshop user Glassy reported that Save & Quit would not work and displayed “file unfound” after a mutator bug was fixed. On 24 August, Sphynx replied that changes had introduced issues and that a fix was being worked on; the reply does not identify the missing file, cause, or a confirmed fix. **Confidence: High** that this report and reply were posted; **Low** as evidence of reproducibility or scope (one user report, no version hash or reproduction steps). Source: [Reforged Beta Workshop comments](https://steamcommunity.com/sharedfiles/filedetails/?id=3694474709), accessed 2026-10-29.

**Reproduction protocol (not yet run):** Use an isolated BO3 test profile and back up existing saves; record OS, game build, Workshop item, installed version/hash, map, solo/co-op, enabled mutators and full error text. In Beta 0.0.6-001, start a fresh solo game on a stock map with default mutators, create a save through the actual menu, restart the game and attempt to resume; record whether the error occurs at save or load. Repeat with the previously affected mutator configuration if the reporter supplies it, then with a fresh slot and an existing slot. Capture the game log and compare file creation/read attempts and paths with a filesystem monitor, without editing the game data. A successful baseline plus a repeatable failing configuration would narrow the trigger; the report alone does not establish whether the file was never written, missing at load, or inaccessible. **Confidence: High** as a proposed experiment, not a verified outcome. Evidence and build identity: [Reforged Beta Workshop comments](https://steamcommunity.com/sharedfiles/filedetails/?id=3694474709), [RECON.md](RECON.md).

No located source establishes Save & Quit co-op semantics, GobbleGum capture or restore, or an array bound. The change notes mention a GobbleGum UI change next to Save & Quit work but do not link them. **Confidence: High** for the absence of linkage. Source: [change notes](https://steamcommunity.com/sharedfiles/filedetails/changelog/3667377161).

### Unverified

| Question | Experiment that settles it |
| --- | --- |
| Exact persistence primitive/signature/path/read-back | With author authorisation, unpack 3694474709/zm_mod.ff using a T7 tool, decompile only its script bytecode, and trace the save-menu handler to write/load calls. Record arguments, path/dvar, format and failure path. |
| Scoreboard, both weapons, ammunition, equipment, perks | In an authorised Beta test, equip distinct upgraded weapons with unequal clip/reserve values; change every listed stat/item; save/load; compare HUD and weapon inspection. |
| Doors, power, craftables | Save after one door, power activation, and a completed buildable; after resume test prompts, collision, powered devices and world objects, per map. |
| Quest/wonder-weapon stages | Save each milestone on each map; test parts, actors, triggers, quest UI and reward weapon after load. Do not generalise Nacht. |
| Timing/round forcing | Frame-capture save/load with a round counter and stateful interaction; measure map-ready, first control, spawn, restoration and round banner. |
| Co-op | Test host save/resume with original and replacement clients; record ownership, inventories, scoreboards and host migration. |
| Custom maps | Repeat the protocol on a declared-supported and independent custom map; preserve clientfield/fastfile errors. |
| GobbleGums | Consume active and inactive GobbleGums before saving; inspect inventory, effects, cooldown and queue after load. |
| Array bounds | Test 0/1/max/max+1 saves while varying weapons, perks, buildables and quest entities; preserve logs and package hashes. |

### Queries and source assessment

Queries used: “Save & Quit” “Black Ops III” Zombies; “BO3 Reforged” “Save & Quit” sphynx; “IO Saving Method” sphynx “Ultimate Experience Mod”; targeted Workshop-ID searches for 2942053577 and 3667377161, and “BO3 Reforged” “file unfound” (Google rate-limited; report located directly in Beta Workshop comments).

Workshop descriptions/change notes and project sites are first-party claims: High confidence for advertised behaviour, never code-level proof. Local package inventory is reproducible host evidence in research/RECON.md. The UEM credit page was browser-blocked; its indexed text was used only for the explicit credit lead, so it is Medium confidence. No cited page needed archive replay, and no screenshots were needed because the evidence is textual.

## Part B: BO3 mod internals: persistence probe


Examined 2026-10-29. Scope: installed BO3/T7 PC packages only. No conclusion
here establishes a T6 PC or Android capability. This extends the prior public
feature survey in [prior-art.md](prior-art.md#part-a-bo3-zombies-save--quit-two-sphynx-mod-dossiers) with local binary evidence.

**Result: the Save & Quit persistence primitive and owning script assets remain
unidentified.** The installed extraction chain stops before script recovery.
The only specific plaintext persistence lead is `set savedata ""` in the shipped
`UEM/config.cfg`; it does not establish a durable dvar or a match-save format.

### Inputs and reproduction

All paths below are relative to the read-only root:
`<STEAMAPPS>/workshop/content/311210/`.

| Directory | Requested comparison |
| --- | --- |
| 3694474709 | Reforged Beta 0.0.6-001 |
| 3035353403 | UEM Beta 1.3.4 |
| 3667377161 | Reforged Public |
| 2942053577 | UEM Public |

The [retained evidence](evidence/bo3-mod-internals.json) includes absolute paths,
size, SHA-256 before/after, first 32 bytes, and offset-bearing search hits for
**130 files: 110 FFs, 4 JSON, 8 CFG, 8 TXT**. All before/after digests agree.
Every `.ff` and `.json` found recursively was scanned, including localized
zones. The XPAKs and RAR were outside this scan. No input was executed or
modified, and no package, loader or dependency was installed.

```sh
python3 tools/probe_bo3_mods.py --output artifacts/bo3-mod-internals-repro
```

The output directory must be new and inside this checkout's `artifacts/`.
The script refuses overlap with any input root, including symlink-resolved
paths. It reads inputs, probes each core/zm/Overcharged file separately with
Unlinker, and produces `report.json` plus extraction directories. Each external
call has a 60-second timeout. The retained evidence omits long JSON description
text, keeping its match offset and length; the local report retains it.

### Extraction and decompilation evidence

| Tool | Installed executable SHA-256 | Observed result |
| --- | --- | --- |
| OAT Unlinker v0.34.0 | `fe36b530f638b87410a3a651663217824c89c98209211ac4265e733b1409ea23` | All 24 separate list/extract calls exit 1; zero output files |
| xensik gsc-tool 1.6.2.364 | `0b6ea1d220a88eaf86d01a757e23fbf3ff3b15d6b6beba8ead75485856d57bf2` | Help advertises `t7`; direct FF decompilation exits 1: `bad extension '.ff'` |

Binaries are in `~/.local/share/t6-savequit/tools/{oat/Unlinker,gsc/gsc-tool}`.
The evidence `tools` and `probes` entries retain actual argv, help, versions,
stdout, stderr, exit codes and produced-file lists. Representative commands:

```sh
~/.local/share/t6-savequit/tools/oat/Unlinker --no-color --verbose --list \
  --output-folder artifacts/example-list /absolute/path/to/zm_mod.ff
~/.local/share/t6-savequit/tools/oat/Unlinker --no-color --verbose \
  --output-folder artifacts/example-extract /absolute/path/to/zm_mod.ff
~/.local/share/t6-savequit/tools/gsc/gsc-tool \
  -m decomp -g t7 -s pc -y /absolute/path/to/zm_mod.ff
```

For `core_mod.ff` and `zm_mod.ff` in **each** of the four packages, OAT reports:
`Could not create factory for zone 'core_mod'` or `'zm_mod'`. Their first eight
bytes at file offset 0 are `TAff0000`; bytes at offset 8 are `51 02 00 00`
(little-endian integer 593). This OAT installation cannot read these T7
containers. Its successful T6 extraction elsewhere in this repository is not
T7 support. No compiled GSC asset was recovered, so no script decompilation,
import/builtin resolution or ownership attribution was possible. A T7 option
in gsc-tool's help is not proof that a particular recovered bytecode revision
will decompile successfully.

**Different format despite the suffix:** all four `T7Overcharged.ff` files
have the same digest and begin `MZ`, not `TAff0000`. Their PE signature is at
`0x120`, machine word at `0x124` is `0x8664`, and characteristics at `0x136`
are `0x2022` (DLL bit set). `file` independently identifies a PE32+ Windows
x86-64 DLL, three sections. OAT also fails on these four files in both modes.
They must not be counted as recovered T7 fastfile script assets. They were
not loaded, executed or decompiled during this task.

The observed blocker is **container-reader/format support**, not a reported
licence error. Compression, encryption, proprietary tooling requirements and
availability/licence of an alternative reader were not established. No tool
was downloaded to work around this stop condition.

### Plaintext findings

The scanner searches printable ASCII and UTF-16LE runs of at least four
characters, with byte offsets, case-insensitively for save/quit/persist,
file IO, IO namespaces, get/set dvar names, UEM/Reforged prefixes and script/
config/save filename extensions. The precise regex is in
[tools/probe_bo3_mods.py](../tools/probe_bo3_mods.py). This is a bounded search,
not a decompressor, VM parser, or exhaustive search for arbitrary dvar names.

- **All four `UEM/config.cfg`:** offset `0x1144` contains exactly
  `set savedata ""`. This proves a shipped config assignment, with an empty
  value. It does not prove an archive flag, a config write call, a reader, or
  any relationship to Reforged's active-match Save & Quit. The Reforged CFG
  SHA-256 is `04d21ad3266ce94cd26ccd588fa01749388db896f16aad8fee72b110a21fdee9`;
  both UEM CFGs hash to
  `e259817260f514bd2ca012a666abb88a50b1a8817be91a93f7b81eaabe0590d0`.
- **All four `T7Overcharged/dvar_list.txt`:** examples include
  `mods_SavePlayerBindingsToMod` at `0x13448`,
  `saveLocalMatchRecordBinaryFile` at `0x1c424`, and
  `sv_saveGameSkipto` at `0x26479`. Their presence in a list is not an observed
  script call or persistence path. Full hit offsets and file digests are in
  the evidence, with the other save/quit names.
- **The four Workshop JSON files:** matching runs are descriptions and local
  author thumbnail paths. These are package metadata, not script import
  tables or file-write targets. No implementation attribution follows.
- **The FF scan:** hits such as `R\\SAVe` at UEM Beta `core_mod.ff:0x51c259`,
  `io.ou` at `T7Overcharged.ff:0x4337a`, and `".lua` at `0xa28a` do not identify
  a complete save pathname, script asset, or builtin. The retained hits are
  not promoted into semantic findings. Not finding readable script names in
  this scan does not prove their absence inside the containers.

### Unverified

| Question | Status |
| --- | --- |
| Script writes an external file? | Unknown; no identified call or target filename |
| Archived/persistent dvar? | Unknown; `savedata` assignment alone is insufficient |
| Native engine save slot? | Unknown; no slot API identified |
| Owning GSC/CSC/Lua asset names? | Unknown; no asset inventory recovered |
| Native DLL implements persistence? | Unknown; PE identity alone gives no behavior |
| Same mechanism in UEM and Reforged? | Unknown; shared config/DLL is not a call graph |

Next three experiments, in order:

1. On a separate approved tooling task, identify an available T7 FF reader
   supporting these `TAff0000`/593 files, verify its licence and Linux/Windows
   prerequisites, and first require a successful `core_mod.ff` asset inventory.
   No particular alternative is asserted to support these exact files.
2. If inventory succeeds, extract only ScriptParseTree/raw Lua assets into
   ignored storage, retain asset names and hashes, then try this installed
   gsc-tool's T7 disassembly/decompilation on one actual script. Resolve the
   imports/builtins around `savedata`, Save & Quit and any referenced IO code;
   report the precise bytecode error if unsupported.
3. If the script path delegates to T7Overcharged, statically inspect the
   identified PE DLL and correlate a concrete call site with that delegate.
   Otherwise, use an explicitly planned isolated offline save/restart test
   with profile backup and before/after file/config snapshots to distinguish
   external file, archived dvar and engine slot. Neither test has run here.

The authorized stop condition is met: installed tooling did not recover T7
scripts. No plausible implementation has been substituted for that result.

### Principal file identities

All remaining localized FF paths/hashes are retained in the evidence JSON.

| Relative path | Bytes | SHA-256 |
| --- | ---: | --- |
| `3694474709/T7Overcharged.ff` | 3030016 | `a2a8d492f1fabcf3f1a3912f46a8ac790570569208232e87fbda4f360a294153` |
| `3694474709/core_mod.ff` | 1251264 | `dc799210609415d6c6370280a3666b00a35fe11394a695564fac1e3650624e88` |
| `3694474709/zm_mod.ff` | 35733312 | `7360287d0707fe9e99e62ba793cf7a46f27b789650514ccba24acb8729a7f030` |
| `3035353403/T7Overcharged.ff` | 3030016 | `a2a8d492f1fabcf3f1a3912f46a8ac790570569208232e87fbda4f360a294153` |
| `3035353403/core_mod.ff` | 22204224 | `04e38823bf6967d1809d26c98cf5a242d1ad2e5c4201cbd56f657294b92dd637` |
| `3035353403/zm_mod.ff` | 124263168 | `07788bfa29a23ed799cafbd5ef325fe2bb89d55b48564a5661b6bc9c8ae4bb36` |
| `3667377161/T7Overcharged.ff` | 3030016 | `a2a8d492f1fabcf3f1a3912f46a8ac790570569208232e87fbda4f360a294153` |
| `3667377161/core_mod.ff` | 1251264 | `7061a2cc86c505767e2ed9f06bed12224b825d5d2d6ea5e4bf576c28b968fd14` |
| `3667377161/zm_mod.ff` | 35733312 | `93737870d052b67e3265e6453e5e01612efba098318919731960af79c8ac4b50` |
| `2942053577/T7Overcharged.ff` | 3030016 | `a2a8d492f1fabcf3f1a3912f46a8ac790570569208232e87fbda4f360a294153` |
| `2942053577/core_mod.ff` | 22204608 | `b0c8aa0394ec075c75b52fed78212e50b04bcd7f7a984a9dceb67da0a8431399` |
| `2942053577/zm_mod.ff` | 133278592 | `d1857aee6dbd16ae141c7de92f931a18bd490a46e7f4e95a3e146590489e639c` |

## Part C: BO1 (T5) reference: BlackOpsGameSaves


Source: <https://github.com/MidgetBlaster/BlackOpsGameSaves>, README read 2026-10-29.
Scope: reference only. Nothing here is a dependency, nothing was executed.

### What it is

A Windows manager for **Call of Duty: Black Ops (T5) Zombies** checkpoints. It
copies the **engine's in-memory checkpoint** to disk after a round, and later
re-injects a chosen checkpoint to resume the match. It also ships a small GSC
mod (`mod.ff` + `checkpoint.cfg`) that the manager drives with `exec`.

### Why it matters: it is a different route than ours

It does **not** serialise game state from GSC. It captures the engine's own save
buffer, which the README describes as retaining *"the engine's server script VM,
including saved level flags, map variables and threads"*. That is a real engine
save, not a replay of consequences.

The mechanics, from the README:

- an external process with admin rights reads the game's memory: "the save
  pointers, buffer header, and map identity", resolved through code signatures in
  `memory_signatures.json`, checked against a live checkpoint before any write;
- the buffer is written to disk after a round (default timing), with alternatives
  "Round Transitions" and "Start of Round";
- resuming asks the game to re-load that buffer, then patches a few client-side
  things that the server VM does not carry (equipped weapon per player, map power
  flag, Ascension vision, FoV, strafe speed);
- the GSC side is small: `exec checkpoint.cfg`, a mod.ff, and per-map adapters for
  client effects.

It also proves the **save trigger taxonomy** we were guessing at: end of round,
round transition, start of round are distinct, and end-of-round is the default
because it is the consistent one.

### What transfers to T6

1. **A schema reference.** Their saved checkpoint carries level flags, map
   variables and threads, plus per-player client state. Our v1 field list
   (round, points, kills/downs/headshots, weapons + ammo, perks, equipment,
   position, doors, power, craftables) is a subset of the same shape.
2. **The trigger decision.** "End of completed round" is validated as the sane
   instant, matching what we derived from `_zm.gsc`.
3. **The adapter pattern.** Server-side state restored by the engine, client-side
   leftovers patched per map by GSC. That is exactly our per-map adapter model,
   and it tells us what those adapters usually have to fix (vision, weapon in
   hand, power-gated effects).
4. **A question worth asking of T6:** does the zombies build ever *populate* a
   checkpoint buffer? T6 ships the readers (`G_PreLoadGame`, `VerifySaveGame`,
   `G_LoadMainState`, `G_LoadLevelState`) and no identified writer. If a buffer is
   nevertheless filled at some point, capturing it would beat our replay. Nobody
   has checked this.

### What does not transfer

- **The external process.** Reading and writing another process's memory is a
  Windows technique. On the Android port there is no equivalent we can ship:
  it would need root, or a patched game binary. So this route is PC-only by
  construction, and the port keeps needing either the `cmdexec` chain or a
  native patch inside the ELF.
- **Their address map.** Signature-resolved for one tested `BlackOps.exe`
  (SHA-256 `1141278c…`), T5 only. Nothing there applies to T6.
- **Co-op.** Their README still calls co-op restore unverified with the same host
  and players. We are solo-only, so it does not block us, but it sets expectations.

### Consequence for us

Our approach stays the same: replay the consequences from GSC with a chunked
save in the mod's own config. This reference does not replace it; it confirms the
field list, the save instant, and the per-map adapter shape, and it adds one new
question worth a cheap look: whether T6 ever materialises an engine checkpoint we
could simply capture.
