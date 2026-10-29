# BO3 mod internals: persistence probe

Examined 2026-10-29. Scope: installed BO3/T7 PC packages only. No conclusion
here establishes a T6 PC or Android capability. This extends the prior public
feature survey in [bo3-savequit.md](bo3-savequit.md) with local binary evidence.

**Result: the Save & Quit persistence primitive and owning script assets remain
unidentified.** The installed extraction chain stops before script recovery.
The only specific plaintext persistence lead is `set savedata ""` in the shipped
`UEM/config.cfg`; it does not establish a durable dvar or a match-save format.

## Inputs and reproduction

All paths below are relative to the read-only root:
`/home/elo/SSD2TB/SteamLibrary/steamapps/workshop/content/311210/`.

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

## Extraction and decompilation evidence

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

## Plaintext findings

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

## Unverified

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

## Principal file identities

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
