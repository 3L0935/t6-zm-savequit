# DLC5 main-script decompiler comparison

Date: 2026-11-04. Scope: copied T6-v6 GSC buffers from the Android DLC5
package, not native aarch64 engine code or a PC runtime parity test.
This follows [dlc5-extraction.md](dlc5-extraction.md) and
[dlc5-graywolf.md](dlc5-graywolf.md). No game files were changed or deployed.

## Inputs and retained evidence

Working root `E=/tmp/opencode/dlc5-decompiler`. Input copies come from
`artifacts/dlc5/extraction-probe/maps/<directory>/maps/mp/zm_<map>.gsc`:
`zm_asylum`, `zm_cosmodrome`, `zm_temple-verified`, `zm_theater-verified`.
All four start with `80 47 53 43 0d 0a 00 06`.
Exact sizes and SHA-256 values are recorded in
[evidence/dlc5-decompiler/identities.json](evidence/dlc5-decompiler/identities.json).
Asylum is 38,984 bytes. The original Downloads package was not written.
Logs are retained under `research/evidence/dlc5-decompiler/`; downloaded tools,
source checkouts and generated files are disposable under `E`.

## ACTS 3.3.0

Downloaded the official [ACTS 3.3.0 release](https://github.com/ate47/atian-cod-tools/releases/tag/3.3.0),
asset `acts.zip`, SHA-256
`164d9ed7a0ec16428dacdbf14d683ab05230af0975cd9f126478b5d086fe3dd4`.
The archive supplies `acts/acts/bin/acts.exe` after extraction to `$E/acts`;
its SHA-256 is `d6db380930717a5d434a68c84155f152fb44efe87e9a59e133299b3bd978b4cf`.
This supplied distribution runs as a Windows CLI under Wine; dotnet was not
needed for this test. `acts-help.log` and `acts-gscd-help.log` retain the
actual help, including `gscd -g` (GSC) and `-a` (ASM).

```bash
curl -LfsS https://github.com/ate47/atian-cod-tools/releases/download/3.3.0/acts.zip -o "$E/acts.zip"
unzip -q "$E/acts.zip" -d "$E/acts"
for n in asylum cosmodrome temple theater; do
  WINEPREFIX=/tmp/opencode/graywolf/wineprefix WINEDEBUG=-all timeout 30s \
    wine "$E/acts/acts/bin/acts.exe" --noUpdater -N gscd -g -a -H \
    -o Z:/tmp/opencode/dlc5-decompiler/acts-output \
    "Z:/tmp/opencode/dlc5-decompiler/input/zm_$n.gsc" \
    > "$E/acts-$n.log" 2>&1
done
```

Each individual invocation reports (substitute the map name):

```text
Bad vm 0x6000a0d43534780 for file zm_asylum.gsc
Atian tools 3.3.0 CLI
0 (0x0) file(s) decompiled.
done.
```

This is a VM-header rejection, not a recovered source or a failing function
body. `0x06000a0d43534780` is the input's first eight bytes interpreted little
endian. No instruction offset is reported. Passing the directory instead of
individual `.gsc` paths reports zero files without that diagnostic; individual
file tests are the evidence used here. This release does not solve the four
inputs; that does not establish the limits of every ACTS version.

## gsc-tool baseline

Reproduced all four failures with the installed, unchanged
`/home/elo/.local/share/t6-savequit/tools/gsc/gsc-tool` (1.6.2.364):

```bash
mkdir -p "$E/baseline"
cd "$E/baseline"
for n in asylum cosmodrome temple theater; do
  /home/elo/.local/share/t6-savequit/tools/gsc/gsc-tool \
    -m decomp -g t6 -s pc "$E/input/zm_$n.gsc" > "$E/baseline-$n.log" 2>&1
done
```

| Main | Exact diagnostic (before input path) |
|---|---|
| Asylum | `[ERROR]:decompiler: location 'loc_66FC' not found` |
| Cosmodrome | `[ERROR]:disassembler: bad instruction size` |
| Temple | `[ERROR]:disassembler: import reference not found at index 5A03` |
| Theater | `map::at` |

`loc_66FC` is a decompiler location label; `5A03` is reported as an import
reference index. Neither is asserted here to be an independently verified
physical file offset. The other failures report no offset.

## Current gsc-tool source

The official releases API still lists [1.6.2](https://github.com/xensik/gsc-tool/releases/tag/1.6.2)
as latest published release. To test newer code without replacing the installed
tool, cloned [xensik/gsc-tool](https://github.com/xensik/gsc-tool) at
`6dc1aa3712b8b0bfda23afa304846383c18153d1` (2026-10-22).

```bash
git clone --depth 1 https://github.com/xensik/gsc-tool.git "$E/gsc-source"
cd "$E/gsc-source"
git submodule update --init --recursive
# Premake is unpacked separately under E/premake, not installed on PATH.
chmod +x "$E/premake/premake5"
"$E/premake/premake5" gmake2
make -C build config=release_amd64 -j4
```

Premake: official `v5.0.0` asset `premake-5.0.0-linux.tar.gz` from
[premake-core](https://github.com/premake/premake-core/releases/tag/v5.0.0).
Pinned submodules: Catch2 `914aeecfe23b1e16af6ea675a4fb5dbd5a5b8d0a`,
cxxopts `eb787304d67ec22f7c3a184ee8b4c481d04357fd`,
zlib `51b7f2abdade71cd9bb0e7a373ef2610ec6f9daf`.

Build completed successfully (`build.log`), producing a separate executable
SHA-256 `ca48083b220a39eb4297311c5637eddc652a4a091263d62644106b24bd71fdd0`.
The banner is `GSC Tool 1.6.2.1-dev`: the `.1` revision reflects the shallow
checkout, not an older source than the installed `.364` binary; the exact
commit above identifies this experiment.

```bash
mkdir -p "$E/current"
cd "$E/current"
for n in asylum cosmodrome temple theater; do
  timeout 30s ../gsc-source/build/bin/amd64/release/gsc-tool \
    -m decomp -g t6 -s pc ../input/zm_$n.gsc > ../current-$n.log 2>&1
done
# Repeated from E/fixup with the additional --t6fixup flag.
```

All four current-source diagnostics are identical to the baseline table,
including `loc_66FC`, `5A03`, and `map::at` (see `current-*.log`). Repeating
with `--t6fixup` changes none of them (`fixup-*.log`). The current output
working directory contains no generated source files. No successful-source
validation claim can be made.

## Inventory consequence

These four complete mains remain unreachable through the tested decompilation
routes: ACTS 3.3.0, installed gsc-tool 1.6.2.364, and current gsc-tool at the
pinned commit, both normal and fixup mode. This is a bounded negative result,
not a claim that decompilation can never work. No new mechanic body was
recovered, so `dlc5-inventory.md` and its NE rows are unchanged. Existing
readable helpers and raw export tables remain usable. Extraction is not
reopened by these tool failures. No mod, deployment or gameplay acceptance
was performed. No REA native session was used: the evidence is direct CLI
execution on copied script buffers.

## Unverified

The precise failing instruction/file offset in Cosmodrome, Temple and Theater,
and the missing control-flow target's origin in Asylum, are unresolved.
Support in other ACTS builds or a future decompiler fix is unverified.

Next three concrete experiments:

1. On the Asylum copy, disassemble with the pinned current gsc-tool and locate
   every branch referencing `loc_66FC`; map its containing export and target
   to raw offsets, then inspect that function alone. Retain partial ASM as
   evidence, not as complete GSC source.
2. Instrument a disposable gsc-tool checkout's disassembler error paths to
   print cursor, opcode, export and surrounding 32 bytes for Cosmodrome and
   Temple. Compare `5A03` with the actual import-reference table before any
   patch; do not assume it is a file offset.
3. Run the disposable tool under a debugger with exception catch on Theater's
   `map::at`; identify the failed lookup and its source byte range. If no safe
   decompiler correction follows, inventory only targeted exports by manual
   bytecode/ASM reading and retain NE for every unexamined mechanism.
