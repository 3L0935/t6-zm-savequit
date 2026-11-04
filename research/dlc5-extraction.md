# DLC5 primary fastfile script recovery

Research date: 2026-11-04. **Extraction unblocked; decompilation remains partial.**
This report supersedes the extraction-blocked status in
[dlc5-inventory.md](dlc5-inventory.md), not its unverified mechanics or replay
claims. No mod, deployment, game run, input patch or native patch was made.

The retained route decodes the normal OAT T6 PC XChunks, then copies complete
ScriptParseTree buffers using independently matching size/name fields. It
avoids the failing asset deserializer without disabling its bounds checks.
Nacht's main map script is complete and readable: 12,404 bytes, 21 exports,
349 source lines. After this pilot passed, the same recipe recovered 585
script buffers across nine maps; 568 decompile and 569 disassemble. **The
other eight do not all become readable without additional work**: four main
map GSCs still fail decompilation. No engine/platform parity is claimed.

## Evidence and tool identity

`A/` = ignored `artifacts/dlc5/extraction-probe/` in this repository.
`E/` = tracked `research/evidence/dlc5-extraction/`.
`R/` = read-only `/home/elo/Downloads/Requiem_DLC5/`.
The primary FF digests remain those in the inventory's identity table;
`E/headers.txt` independently records all primary/language FFs and the control.

- OAT Unlinker 0.34.0 SHA-256:
  `fe36b530f638b87410a3a651663217824c89c98209211ac4265e733b1409ea23`.
- gsc-tool 1.6.2.364 SHA-256:
  `0b6ea1d220a88eaf86d01a757e23fbf3ff3b15d6b6beba8ead75485856d57bf2`.
- Codec source: OAT tag `v0.34.0`, commit
  `28b14ea0ee41844cfad9875176f9dc693db045cf`, cloned into `A/oat-source/`.
  No binary/tool upgrade was installed. This was tool-source acquisition,
  not a source-of-gameplay substitute or web research.
- Runtime used for the recipes: Python 3.14.9, PyCryptodome 3.23.0 already
  available (`Crypto.Cipher.Salsa20`). No dependency installation was needed.
- Recipes in `E/{unpack,carve,banks}.py` are retained experiment code, run from
  repository root with ordinary `python3` (assertions enabled). They depend on
  the pinned OAT source path and `tools/gsc_sources.py::exports`.

`E/results.json` includes each main buffer's offsets, size, digest, exports
and conversion status. `E/zm_*.manifest.json` records every copied buffer's
name, size, digest, offset, export count and conversion status. Full chunk
ledgers/export manifests and recovered copyrighted bodies stay under `A/`.
`E/failures/` retains the conversion errors, including fixup attempts.

## 1. Header comparison before alternative extraction

The control is the existing `build/mod/mod.ff`, 192 bytes, SHA-256
`c7261de15b6faa3cc40ccc00f3b335736070c7ee9e711e809d80509b423ee69d`.
`E/control.txt` proves Unlinker lists it successfully as T6, with one
`rawfile, savequit/build.txt`. This is a small working loader control, not a
representative map with every asset type.

`E/headers.txt` preserves bytes 0x00–0x7f of all 19 compared files. For Nacht:

| File offset | Control bytes | Nacht primary bytes | Observation |
|---|---|---|---|
| 0x00–0x07 | `54 41 66 66 75 31 30 30` | identical | ASCII `TAffu100` |
| 0x08–0x0b | `93 00 00 00` | identical | LE integer 147 |
| 0x0c–0x0f | `40 00 00 00` | `44 13 00 00` | LE integers 64 versus 4932 |
| 0x10 onwards | retained in header ledger | differs | Do not interpret ciphertext as a block table |

All nine primary and nine language FFs share the first 12 bytes with the
control. Their offset-0x0c values and following bytes differ. The mapping of
0x0c to the first XChunk length is **tool-source evidence**, not a guessed
header field: OAT `ZoneLoaderFactoryT6.cpp::CreateLoaderForHeader` skips the
12-byte `ZoneHeader`, adds the XChunk processor, and
`ProcessorXChunks.cpp::AdvanceStream` reads a LE chunk length. OAT's
`ZoneConstantsT6.h` defines PC version 147, four streams, 0x8000 chunk limit,
0x80000 vanilla read buffer, and `TAffu100` as encrypted unsigned input.
These are observations about this reader, not the Android engine.

The decoder's control output is 133 bytes, SHA-256
`c769feaa02daffe2a06187e2da4b4e63f1761d8e4999c5f6d01a8552e8318102`.
Nacht decodes to 291,849,062 bytes in 8,924 chunks, SHA-256
`90746c37723c2462dc7359fe19a3e8b4b091a343b87c81dc8b23efc860fa95f5`.
Every chunk passed raw-DEFLATE end-of-stream, complete-input and maximum-size
checks. This establishes a working outer codec; it does not establish why
OAT's subsequent asset interpretation fails.

## 2. Remaining OAT options and sound-bank containers

Nacht's unchanged failure is:
`RUNTIME_VIRTUAL: referenced offset 526350289; declared size 847716`.
Each `E/*.txt` below retains exact argv, exit and output.

| Trial | Evidence | Result |
|---|---|---|
| Verbose listing | `verbose.txt` | Exit 1, same reference |
| Skip raw object loading | `skip.txt` | Exit 1, same reference |
| Minimal zone + script-only extraction | `minimal.txt` | Exit 1, same reference |
| Exclude image/material/xmodel/soundbank | `exclude.txt` | Exit 1, same reference |
| Add map/common sound search paths + script filter | `search.txt` | Exit 1, same reference |
| Preload Nacht language FF | `localized-preload.txt` | Language loads, primary exits 1 |
| Preload common `mod_load.ff` | `shared-preload.txt` | Common loads, primary exits 1 |

The installed help's other switches select output formats (`--image-format`,
`--model-format`, `--gdt`, `--legacy-menus`) or output location/color/version;
they expose no alternative T6 stream layout. They were not exhaustively
cross-multiplied. No advertised loader-switch route remains untested here.
The earlier nine-map failures and Theater preload/skip trials remain in the
inventory; no invalid pointer was made valid by padding fake blocks.

Direct Unlinker input of `zmb_waw_prototype.all.sabl` exits 1: no factory for
that input (`E/bank-direct.txt`). The alternative container experiment uses
OAT `SoundBankTypes.h::SoundAssetBankHeader/SoundAssetBankEntry`: magic at
0x00, version at 0x04, entry size at 0x08, count at 0x14, file size at 0x20,
entry-table offset at 0x28, checksum-table offset at 0x30. Each 20-byte entry
contains id/size/offset/frameCount followed by four one-byte attributes.

`E/banks.py` validates all 37 containers: magic `0x23585532`, version 14,
20-byte entries, exact declared file length, bounded entry/checksum tables
and bounded payload ranges. It hashes every one of 32,589 payloads and copies
all 2,684 Nacht payloads to `A/banks/<bank>/`. Result: format bytes 0 and 8,
zero payloads starting with the T6-v6 script magic. OAT's
`T6_Assets.h::snd_asset_format` and `SndBankDumperT6.cpp` identify those as
PCMS16 and FLAC. `E/banks-summary.json` records every container hash/count;
`A/banks/manifest.json` retains payload offsets/hashes. This is an actual
entry extraction, not a filename-only exclusion. No useful script route was
found in these typed audio payloads; arbitrary embedded content absence is
not proved by the signature check.

## 3. Retained route and the Ghidra boundary

The route below succeeds before a port-parser analysis is needed. Therefore
Ghidra, the stipulated **last resort**, was not run. No REA Evidence ID or
native parser finding is invented. In particular, the port's accepted
versions, alignment and pointer-block interpretation remain unverified.
The historical `/tmp/opencode/t6/apk/` extraction is absent on this run;
that is not an explanation of the OAT failure.

The codec recipe follows these pinned OAT implementations:

1. `ZoneCommon/Zone/XChunk/AbstractSalsa20Processor.cpp::InitStreams`:
   initialize 200 hash blocks per stream from the zone basename.
2. `XChunkProcessorSalsa20Decryption.cpp::Process`: Salsa20 nonce from the
   current hash block, SHA-1 of decrypted compressed chunk, rotate index and
   XOR the next block. The public game-format key is read from pinned
   `ZoneConstantsT6.h`; no credential is introduced.
3. `ZoneLoading/Loading/Processor/ProcessorXChunks.cpp::AdvanceStream`:
   four-stream scheduling and the vanilla-buffer boundary rule.
4. `XChunkProcessorInflate.cpp::Process`: raw DEFLATE per decrypted chunk.

`carve.py` then searches the decoded stream for exact T6-v6 bytecode magic.
For each candidate it requires a 64-byte header/name offset, a bounded
external null-terminated `.gsc`/`.csc` path and inline-buffer marker, equality
of ScriptParseTree length and script-header file size at +0x28, and valid
export-table bounds through the repository parser. OAT's
`T6_Assets.h::ScriptParseTree` declares `{name, len, buffer}` and
`ZoneCode/Game/T6/XAssets/ScriptParseTree.txt` declares an inline name and
`buffer len + 1`. Nacht's external and embedded names match. Some scripts on
other maps have an empty embedded name; the recipe preserves that fact and
uses the independently present external asset name, never an invented name.
Nonempty embedded names must agree exactly. This is bounded buffer recovery,
**not** a complete implementation of the map asset graph.

Conversion runs use separate temporary directories and restore exact asset
paths, preventing same-basename GSC/CSC or createfx overwrites. Successful
source and assembly function order must equal the buffer's export table.
Failed conversions retain raw bytes and errors, with no invented source.

### Exact reproduction, from repository root

```bash
A=artifacts/dlc5/extraction-probe
R=/home/elo/Downloads/Requiem_DLC5
# Already performed once; do not clone over an existing directory.
git clone --depth 1 --branch v0.34.0 \
  https://github.com/Laupetin/OpenAssetTools.git "$A/oat-source"
git -C "$A/oat-source" rev-parse HEAD
# Must print 28b14ea0ee41844cfad9875176f9dc693db045cf.
python3 -c 'from Crypto.Cipher import Salsa20'
python3 research/evidence/dlc5-extraction/unpack.py \
  build/mod/mod.ff "$A/control.dat"
python3 research/evidence/dlc5-extraction/banks.py
python3 research/evidence/dlc5-extraction/unpack.py \
  "$R/usermaps/zm_prototype/zm_prototype.ff" "$A/zm_prototype.dat"
python3 research/evidence/dlc5-extraction/carve.py \
  "$A/zm_prototype.dat" "$A/nacht-final"
```

The other eight, **only after checking the Nacht source**:

```bash
mkdir -p "$A/maps"
for ff in "$R"/usermaps/*/zm_*.ff; do
  map=$(basename "$ff" .ff)
  [ "$map" = zm_prototype ] && continue
  python3 research/evidence/dlc5-extraction/unpack.py \
    "$ff" "$A/maps/$map.dat"
  python3 research/evidence/dlc5-extraction/carve.py \
    "$A/maps/$map.dat" "$A/maps/$map-verified"
done
```

Use fresh output directories for an independent rerun; recipes write their
specified outputs. The fixed ignored source/codec paths are intentional.
Several GB of space are needed for decompressed maps and audio witnesses.
Each conversion has a 60-second subprocess timeout; conversion failures are
manifest entries, not a promise that every script decompiled when the recipe
exits zero. Reproduction never writes beside the FFs.

## 4. Nacht pilot and extension results

Main buffer: decoded offset `0x05881c1d`, size 12,404 (`0x3074`), SHA-256
`c852258e2edc89f8d411701871798845e1874d6a8a738866f36fccf846b9a0b7`.
Source `A/nacht-final/source/maps/mp/zm_prototype.gsc`, SHA-256
`e6d47e9986d07462cbcb49d6bb9a9b1686092ab293ff687b3f39f1218118b99b`.
All 21 exported functions occur in the same order in source and disassembly.
This is a complete buffer and complete decompiler output, not original-source
identity or observed gameplay semantics.

Concrete readable bodies, source line anchors:

- `main`, 29–71: round callback registration (42), Tombstone disabled (47),
  additional-primary perk enabled (53), `magic_chest_movable = "0"` (59),
  zone provider registration (61), wait for `start_zombie_round_logic` and
  call `turn_power_on_and_open_doors` (68–70).
- `prototype_zone_init`, 140–147: initializes/sets `always_on`; three explicit
  adjacency links bind start, box and upstairs zones to access flags
  `start_2_box`, `start_2_upstairs`, `box_2_upstairs`.
- `include_weapons`, 158–229, and `custom_add_weapons`, 231–266: executable
  weapon registration bodies, not a collection of arbitrary printable strings.
- `gamemode_callback_setup` / `zclassic_main`, 320–339: map/gamemode callbacks
  and `setup_standard_objects("default")`.

These prove map-specific access/perk/chest **wiring and settings**. The called
common purchase/door/perk implementations are not recovered merely by reading
this main body. The cabinet overlay remains separate evidence E11 in the
inventory. No replay helper is certified here.

| Map | Buffers | Decompiled | Main GSC readable? |
|---|---:|---:|---|
| Asylum | 35 | 33 | No: decompiler location `loc_66FC` missing; disassembly succeeds |
| Cosmodrome | 78 | 76 | No: bad instruction size |
| Factory | 38 | 36 | Yes |
| Moon | 106 | 105 | Yes |
| Pentagon | 63 | 63 | Yes |
| Prototype | 33 | 32 | Yes |
| Sumpf | 52 | 50 | Yes |
| Temple | 114 | 110 | No: import reference index `5A03` missing |
| Theater | 66 | 63 | No: `map::at` |

All nine decode and buffer-recovery runs exit zero with the final recipe.
Some initial strict-name scale trials stopped on empty embedded names;
`A/maps/*.carve.py.txt` retains those trials, and final
`*.carve-verified.txt` records the explicit external-name handling above.
Nacht's main CSC fails both conversions with `map::at`; its raw buffer,
13 exports and error logs are retained, **not a successful disassembly**.
`--t6fixup` was tried on the 16 failing scripts of the other eight maps and
resolved none (`E/fixup-results.json`). The unmodified Nacht failure remains.

## Unverified

The asset-deserializer divergence's exact asset/offset and the port's native
FF parser contract remain unknown. All-bytecode completeness relative to an
asset-table traversal is unproved: the scanner recovers inline T6-v6 buffers,
not externally referenced dependencies or other bytecode versions. Four main
bodies, additional failed helper/CSC bodies, runtime override order and Android
replay acceptance remain open. Retain NE for mechanics requiring those bodies.

Next three concrete experiments:

1. On copied Cosmodrome main bytecode, localize the first gsc-tool bad-size
   opcode against its export range and raw bytes; compare the same opcode in
   a successfully decoded neighboring script. For Theater/Temple do the same
   at the first reported import/opcode failure. Preserve a tool trace before
   changing any decoder; do not edit game bytecode to fabricate source.
2. Audit Nacht's now-readable main plus its common called helpers and E11
   overlay. Resolve exact final-state fields and callable completion paths
   for the inventory rows. Fill only rows whose complete bodies were read;
   do not infer missing power/buildable/transport absence from retail BO1.
3. If a full asset-graph reader is still needed, restore the APK with the
   RECON §1.2 hash, then use CLI-only Ghidra with `GHIDRA_INSTALL_DIR` and
   `JAVA_HOME`, saving Evidence on disk. Ask one binary question: does the
   port's block-pointer/version/alignment decoder agree with OAT's PC147
   interpretation at the first failing reference? No MCP Ghidra call above
   the 300-second client ceiling, no open-ended native exploration.
