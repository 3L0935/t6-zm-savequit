# GrayWolf portable CLI pilot on DLC5

2026-11-04. Owner: owl, task 144b5c19-2a12-4fb7-a44e-1a02a70d8833.
**Asylum fastfile reading succeeds under Wine; no unreadable main becomes source.**
The bounded pilot tested one copied fastfile, not all four maps. No mod code,
deployment or engine change was made.

## Identity and evidence

Official release: [GrayWolf v0.8.0](https://github.com/Kenshin9977/GrayWolf/releases/tag/v0.8.0),
latest at acquisition. Portable asset only:
`https://github.com/Kenshin9977/GrayWolf/releases/download/v0.8.0/GrayWolf-0.8.0-x64.zip`.
Published GitHub asset SHA-256 and downloaded SHA-256 both equal
`8b0bac554611fc6c7eab69f2221156bae27f17ca8ee5bfe8335da197c05e1438`.
Executable SHA-256:
`ff7cf63f0cd746fd8b24434625837046973070d6d7ec4d9d0f51e83bb9353a04`.
This verifies agreement with the published digest, not binary trustworthiness.
Wine reports `wine-11.21`.

`E/` means [evidence/dlc5-graywolf/](evidence/dlc5-graywolf/).
`E/release.json` retains release metadata and asset digests; `E/settings.json`
retains the run configuration. `E/updater-switch.txt` quotes the upstream
v0.8.0 `src/GrayWolf/GrayWolf/Updater.cpp:996` condition supporting both
`auto_update = "false"` and `GRAYWOLF_NO_UPDATE=1`; both were set.
No REA native analysis was needed; no REA Evidence ID is claimed.

## Protocol and exact commands

Download and unpack under `/tmp/opencode/graywolf/`; no installer, additional
runtime layer, decompiler download, or hash package was installed. Release
metadata and two upstream source files were acquired before execution.
After acquisition all Wine executions used `bwrap --unshare-net`. The host
filesystem was read-only except the experiment directory. The input copy was
also mounted read-only. A disposable HOME/WINEPREFIX prevented changes to the
existing Plutonium prefix. Display variables were removed and no GUI command
was invoked; Wine's own explorer initialization emitted window-driver errors,
but no display was attached.

An initial isolation probe failed before executable startup because Wine's
`/tmp/.wine-1000` directory was read-only (`E/help.txt`, exit 1). Giving the
sandbox a private writable `/tmp` fixed this harness problem. The actual
`--help` then exited 0 (`E/help-isolated.txt`); `t6 --help` also exited 0
(`E/t6-help.txt`). `list-installs` was unnecessary because a single file was
specified. CLI help explicitly supports `--type script`, `--decompile`, and
`t6 zones` as an alias of `disk-export --game bo2`.

Copy and extraction commands (from repository root):

```bash
mkdir -p /tmp/opencode/graywolf/input /tmp/opencode/graywolf/output
cp /home/elo/Downloads/Requiem_DLC5/usermaps/zm_asylum/zm_asylum.ff \
  /tmp/opencode/graywolf/input/zm_asylum.ff
# Same wrapper was used for --help and t6 --help (45s and 30s deadlines).
timeout -k 3s 55s bwrap --unshare-net --unshare-pid --die-with-parent \
  --ro-bind / / --tmpfs /tmp --dir /tmp/opencode \
  --bind /tmp/opencode/graywolf /tmp/opencode/graywolf \
  --ro-bind /tmp/opencode/graywolf/input /tmp/opencode/graywolf/input \
  --proc /proc --dev /dev --chdir /tmp/opencode/graywolf/portable \
  --unsetenv DISPLAY --unsetenv WAYLAND_DISPLAY \
  --setenv HOME /tmp/opencode/graywolf/home \
  --setenv WINEPREFIX /tmp/opencode/graywolf/wineprefix \
  --setenv GRAYWOLF_NO_UPDATE 1 \
  wine GrayWolf.exe --type script --decompile \
  --out 'Z:\tmp\opencode\graywolf\output' \
  t6 'Z:\tmp\opencode\graywolf\input\zm_asylum.ff' \
  > /tmp/opencode/graywolf/asylum.txt 2>&1
```

Copied FF SHA-256:
`a602d1bd091111180d1b2da616fefc5c74413695d138eedef712c67826ec2cee`,
matching the existing inventory. Nothing was written beside the source FF.
The process namespace and deadline bound Wine subprocess lifetime.

## Observed result

Extraction exit: **0**, completed in approximately 2.1 seconds. Wine stderr
is retained in `E/asylum.txt`. GrayWolf's substantive report is `E/export.log`:

```text
zm_asylum script: 35 seen, 35 written, 4 references
export end: 1/1 zones read to their end, 35 files written, 0 failures
```

The output directory `/tmp/opencode/graywolf/output/bo2/scripts/` contains
35 compiled `.gscc`/`.cscc` files, **335,750 bytes total**, and no source.
The log explicitly says `decompile=on`; its zero failures does **not** mean
source decompilation succeeded. The portable ZIP contains no `gsc-tool.exe`,
and `gsc_tool_exe` is empty in the retained settings. No Windows decompiler
was added during this bounded trial. The exact reason the tool silently kept
bytecode is not established by its log.

Opened the main as binary: `maps/mp/zm_asylum.gscc`, 38,984 bytes, starts
`80 47 53 43 0d 0a 00 06`, SHA-256
`d37da6292df02d6b61f0cd4ca064237127d73ef4448ac51f5942e20a6b368ca8`.
It is byte-for-byte the main already recovered by our XChunk/carving route.
`E/comparison.json` compares every exported path, size and SHA-256 with
`evidence/dlc5-extraction/zm_asylum.manifest.json`: **35/35 identical**.
No decompiled source was available to open or assess.

## Effect on the four mains

- Asylum: a second reader now demonstrably traverses its FF to the end and
  recovers the same 35 buffers. Its main source remains unavailable; this
  experiment does not resolve the previously recorded `loc_66FC` failure.
- Cosmodrome, Temple, Theater: not run in this one-file pilot. No readability
  change is established for any of them.

This separates fastfile reading from bytecode decompilation. GrayWolf provides
an alternative reader for Asylum, but this trial adds no new script bytes or
readable main. Android gameplay and engine parser parity were not tested.

## Unverified

Why `--decompile` emitted no diagnostic without a configured tool; whether a
Windows gsc-tool version can resolve any of the four main conversion failures;
and whether GrayWolf's reader succeeds on the other three FFs remain open.

Next three concrete experiments, outside this bounded pilot:

1. On copied Asylum bytecode, run the already installed Linux gsc-tool with
   its pinned version and retain the first failing location, then compare the
   bytes at `loc_66FC` with its disassembly. No Wine dependency is required.
2. With a separately authorized, pinned Windows decompiler, repeat Asylum in
   a fresh output directory using explicit `--gsc-tool-exe`; inspect any source
   and compare function coverage before claiming progress.
3. Run the same network-isolated reader on copies of Cosmodrome, Temple and
   Theater, recording per-file hashes against the existing manifests; only
   then decide whether additional reader work has value.
