# T6 mod build and deployment tooling

Verified on 2026-10-29. Commands in this document were run on Linux against
the files and exact tool releases named below. No game directory or Plutonium
`storage/t6` file was modified, and the game was not launched.

## Selected route

One build script, two shipped formats. The Android port loads **compiled
bytecode only**; Plutonium loads **raw source**. Compiled is the default
(`--source-gsc` selects the source route).

1. Validate source GSC with `gsc-tool` in T6/PC parse mode.
2. Compile every packaged script with `gsc-tool -m comp -g t6 -s pc` (default).
3. Put the scripts below `scripts/zm/` in a ZIP-format `mod.iwd`, and the same
   tree in `<output>/scripts/` — the drop-in folder. On the port the loose
   compiled `scripts/zm/*.gsc` are the surface that actually executes.
4. Build a small T6 `mod.ff` with OpenAssetTools (OAT) `Linker`. Its owned
   `rawfile,savequit/build.txt` marker ensures OAT emits a zone; a completely
   empty T6 zone emits no FF.
5. Place `mod.ff`, `mod.iwd`, and `mod.json` in one Plutonium mod directory.

Why compiled bytecode is the default (all four facts verified earlier and
re-checked in the build):

- The mobile DLC5 package stores `GSC`-magic `.gsc` files under
  `scripts/zm/<map>/` and under `mods/dlc5/mods.iwd` (`research/RECON.md` §2.7).
- `gsc-tool -m comp -g t6 -s pc` output carries the same 8-byte header,
  `80 47 53 43 0d 0a 00 06`, as those files, which also decompile with `-s pc`
  (`research/t6requiem-port.md` (part F), "Compiled format confirmed locally").
- On the port, source in the mod's IWD does **not** execute: the mod loaded and
  a HUD probe stayed silent; the same script compiled to `scripts/zm/` ran and
  its `setdvar` landed in `players/config_zm.cfg` (`research/t6requiem-port.md` (part F),
  persistence section, steps 1-2).
- A port developer answered that raw/decompiled GSC is not enabled yet and named
  gsc-tool as the toolchain (`research/t6requiem-port.md` (part F), "Answer from a Requiem
  developer").

The source route survives for PC because Plutonium resolves `#include` from raw:
`dlc5/console_zm.log` lines 840-908 show repeated `Script source … loaded
successfully from raw`, and the working mp-maps mod ships seven source `.gsc`
under `scripts/zm/` with no bytecode. Use `--source-gsc`, which is what
`tools/probe/phase.sh` does.

### gsc-tool behaviour the build now relies on (measured 2026-11-14)

gsc-tool 1.6.2.364, mode `comp -g t6 -s pc`:

- **The compiled file always lands in `<cwd>/compiled/t6/<basename>`.** A nested
  input such as `scripts/zm/zm_moon/zz.gsc` also compiles to
  `compiled/t6/zz.gsc`. Two packaged scripts whose basenames match would
  therefore share one bytecode file silently, so the build refuses that case.
- **`#include` is not resolved at compile time.** A script containing
  `#include scripts\zm\_dep;` produced byte-identical output
  (`e8f3469f708cb4cabfe8901e7188a48995228c0ffdc8ae4547d841b859d0ea89`) whether
  `scripts/zm/_dep.gsc` existed next to it or not; the target path is recorded in
  the bytecode string table, so an included module has to ship in the same
  package. The build checks that.
- Passed `-w <include root>` for symmetry with the parse step. It changes
  nothing today, for the reason above.

`tools/lib/release_fusion.py` already drops the `#include scripts\zm\_savequit_*;`
directives when it fuses `mod/` into the release files, so a fused release has
none; the include guard only bites non-fused trees.

`dlc5` is useful as a second loading witness, not as the template for this
script-only mod. It contains `mod_load.ff` + `mod_load.ipak` and many images,
materials, sounds, rawfiles, and localization assets. An IPAK is unnecessary
for Save & Quit v1 unless it later gains image/audio assets.


## Verified tool versions

| Tool | Version tested | Release artifact | SHA-256 |
|---|---:|---|---|
| OpenAssetTools Linker/Unlinker | 0.34.0 | `oat-linux.tar.gz` | `f8a60b5bda51fa3e7eb2dda6494b42b2e7c6298b0fe1894d75db0c8eee660c22` |
| xensik gsc-tool | 1.6.2.364 | `linux-amd64-release.tar.gz` | `ccd9f5062eccb26fe798f9a4d89bef71c019602aa2b90a4edd67011e2dcaf0b8` |
| GNU readelf | system package | `/usr/bin/readelf` | host-managed |
| Python | Python 3, standard library | `/usr/bin/python3` | host-managed |

Primary sources:

- OAT release: <https://github.com/Laupetin/OpenAssetTools/releases/tag/v0.34.0>
- OAT T6 asset support: <https://github.com/Laupetin/OpenAssetTools/blob/main/docs/SupportedAssetTypes.md>
- gsc-tool release: <https://github.com/xensik/gsc-tool/releases/tag/1.6.2>
- gsc-tool CLI and T6 support: <https://github.com/xensik/gsc-tool>

The releases are not vendored. Download them outside the repository, verify
the published digest, extract them, and pass their executable paths to the
scripts. The OAT Linux release contains 32-bit i386 executables, so the host
must provide the 32-bit runtime loader (`/lib/ld-linux.so.2`).

## Repository tools

All four scripts support `--help`.

### Output-path safety

`tools/lib/path_guard.sh` is the shared fail-closed guard used by the build,
extract, symbol-report, and deployment tools. It canonicalizes paths with
`realpath -m`, which resolves existing symlinks and the nearest existing parent
when the final path does not exist. Build, extraction, and report outputs are
always rejected when they resolve to or below any of these roots:

- game data (`T6_GAME_DATA_ROOT`, default from `research/RECON.md`);
- the Plutonium prefix (`T6_PLUTONIUM_PREFIX`, same source);
- `storage/t6` (`T6_STORAGE_ROOT`, derived from the prefix by default).

The environment variables make the guard testable and allow a relocated local
installation to be described explicitly; they do not disable a protected
root. Deployment additionally rejects the game-data tree and every prefix path
outside `storage/t6`. A canonical destination inside `storage/t6` is the sole
exception and still requires both `--write` and `--allow-storage-write`.
Canonicalization prevents a symlink outside the prefix from concealing a
destination inside it.

Verification without touching the real installation:

```sh
tmp_root=$(mktemp -d)
mkdir -p "$tmp_root/prefix/storage/t6" "$tmp_root/build"
for artifact in mod.ff mod.iwd mod.json; do
  printf 'guard test\n' > "$tmp_root/build/$artifact"
done
ln -s "$tmp_root/prefix/storage" "$tmp_root/storage-link"
T6_PLUTONIUM_PREFIX="$tmp_root/prefix" \
T6_STORAGE_ROOT="$tmp_root/prefix/storage/t6" \
  tools/deploy_mod.sh --build "$tmp_root/build" \
  --destination "$tmp_root/storage-link/t6/mods/test" --write
# Expected: nonzero exit with "storage/t6 write blocked".
```

### Build `mod.ff` and `mod.iwd`

`tools/build_mod.sh` first copies `mod/iwd/**` into a staging tree, then maps
every top-level `mod/*.gsc` to `scripts/zm/<filename>` (or fuses them through
`bundles.json`). A path collision between those inputs is an error rather than an
overlay. It then parses every staged `*.gsc` recursively with the staged IWD
root as gsc-tool's include root, so a script supplied through `mod/iwd/**` cannot
bypass validation. gsc-tool is a required production dependency (`--gsc-tool`,
`GSC_TOOL`, or `PATH`). It uses an existing `mod/mod.json`, or generates metadata
when that file is absent.
All three artifacts are completed in a temporary staging directory and checked
before the output directory is created or any existing artifact is replaced.
The publisher does not pre-emptively remove old output files.

Compiled bytecode is the default. When compiling, the build fails closed on four
conditions, each one a silent phone-side failure if it shipped:

| Condition | Why it is fatal |
|---|---|
| a packaged script is not T6 bytecode (`80 47 53 43 0d 0a 00 06`) | the port ignores source text, so that script would simply not run |
| two packaged scripts share a basename | gsc-tool flattens output to `compiled/t6/<basename>`; one script's bytecode would be published under both paths |
| gsc-tool exits 0 without writing its output | the staging copy would otherwise carry a stale file forward |
| an `#include` target is not in the package | the compiled script records the path and the engine links it at load |

The verification runs twice: on the staged IWD root and again on the published
`<output>/scripts/` drop-in tree, which is the artifact pasted under the Android
game root. `--source-gsc` skips compilation and prints the format it published.

```sh
tools/build_mod.sh \
  --source mod \
  --output build/mod \
  --linker /opt/oat/Linker \
  --gsc-tool /opt/gsc-tool/gsc-tool
```

Verification:

```sh
tools/test_build_mod.sh
unzip -t build/mod/mod.iwd
tools/extract_ff.sh --unlinker /opt/oat/Unlinker build/mod/mod.ff
sha256sum build/mod/mod.ff build/mod/mod.iwd build/mod/mod.json
```

The test build performed for this research used a synthetic GSC, printed
`parsed t6/_savequit_test.gsc`, produced a 192-byte FF, and the Unlinker listed
exactly `rawfile, savequit/build.txt`. The deterministic IWD timestamp is
1980-01-01 and repeated builds from identical input produce identical ZIP
bytes.

Re-run on 2026-11-14 with the real tree: `tools/build_mod.sh` (no flags) compiled
the six fused release files and reproduced the nine documented digests byte for
byte — `mod.ff` `c7261de1…`, `mod.iwd` `e7741373…`, `mod.json` `0367b0f9…`, and
`sq_runtime` `08bd2d0c…`, `sq_storage` `fb220f0f…`, `sq_interface` `165d077f…`,
`sq_restore` `81384155…`, `sq_maps` `1ac00b74…`, `sq_b2w` `be2b0553…`
(`docs/INSTALL-BUNDLE.md` §1). `tools/test_build_mod.sh` passes 12 cases;
`tools/test_release_fusion.py` (13) and `tools/test_script_budget.py` (10) are
unaffected.

### Deploy safely

`tools/deploy_mod.sh` is a dry run unless `--write` is supplied. Any actual
write to a path containing `/storage/t6/` additionally requires
`--allow-storage-write`; that flag is reserved for an explicitly authorized
test run.

```sh
tools/deploy_mod.sh \
  --build build/mod \
  --destination '/path/to/Plutonium/storage/t6/mods/t6_savequit'
```

After authorization, the same command would add both `--write` and
`--allow-storage-write`. The script copies only the three named artifacts and
does not delete unrelated files or launch the game.

Verification for a non-game temporary destination:

```sh
tools/deploy_mod.sh --build build/mod --destination /tmp/t6-savequit-deploy --write
sha256sum build/mod/* /tmp/t6-savequit-deploy/*
```

### Inspect or extract a fastfile

List only (default and safest mode):

```sh
tools/extract_ff.sh \
  --unlinker /opt/oat/Unlinker \
  '/path/to/mod.ff'
```

Extract to a repository-local directory:

```sh
tools/extract_ff.sh \
  --unlinker /opt/oat/Unlinker \
  --output build/ff-dump \
  '/path/to/mod.ff'
```

OAT v0.34.0 successfully listed both witnesses. The working MP-map mod is a
T6 zone named `mod`; OAT also auto-detected its adjacent `mod.iwd` with 45
entries. The DLC5 zone is named `mod_load` and OAT listed its image, material,
rawfile, stringtable, soundbank, and localization assets.

### Dump Android guest ELF symbols

```sh
tools/dump_guest_symbols.sh \
  --filter 'G_LoadGame|VerifySaveGame' \
  --output build/t6zm-symbols.txt \
  <APK>/assets/guest/t6zm_guest.elf
```

Verification:

```sh
sha256sum <APK>/assets/guest/t6zm_guest.elf
rg 'G_LoadGame|VerifySaveGame' build/t6zm-symbols.txt
```

The report includes the input path, SHA-256, ELF header, and demangled symbol
table. On the verified guest it found `G_LoadGame(SaveGame*)` at value
`0x00a56d08` and `VerifySaveGame(SaveGame*, SaveHeader*)` at `0x0056ed3c`.
The filter is validated before the report directory or file is created. A
valid expression with no matches produces an empty symbol section and succeeds;
an invalid ERE is reported distinctly and exits nonzero.

## Witness evidence

| Artifact | SHA-256 | Verified observation |
|---|---|---|
| `mods/mod_to_launch_mp_maps_in_zombies/mod.ff` | `b9c36941301135939b3f047649cef7c92ba4a334131e4b50083a48831a79a518` | T6 FF (`TAffu100` header); OAT lists a zone named `mod`. |
| `mods/mod_to_launch_mp_maps_in_zombies/mod.iwd` | `42f30e49ee1be42116b08a46f1cf7f4265afe0d580195f1808d12a0411303bf8` | ZIP with raw GSC, Lua, CSV, and IWI files. |
| `mods/dlc5/mod_load.ff` | `eb6fdef4da871fff657a0cf4a3d6d58100d01cb780c27bfd090a6d0c88200180` | T6 zone named `mod_load` with large asset set. |
| `mods/dlc5/mod_load.ipak` | `591456893f8bfc71d3e4936749681f946b6a7f0b423f65e76d06fdb483b9d6df` | 15,499,264-byte IPAK paired with the asset-heavy FF. |

Absolute witness paths are recorded in `research/RECON.md`. The files were
read only; the repository contains no copied game assets.

## Unverified

- A real in-game load of this repository's Save & Quit scripts has not been
  performed in this phase.
- The compiled package's runtime acceptance on the port is still unproven: a
  loose compiled `scripts/zm/*.gsc` executed, but the same script inside a mod's
  `mod.iwd` did not (`research/t6requiem-port.md` (part F), persistence steps 1-2). Treat
  `<output>/scripts/` as the Android deliverable and the mod directory as the PC
  one until a device run says otherwise.
- Whether the port errors on a compiled script whose `#include` target is absent
  is inferred from the recorded include path, not observed. The build refuses to
  ship that case rather than rely on the inference.
- Whether Plutonium loads compiled bytecode from an IWD at all is unmeasured;
  only source loading is proven there, which is why `--source-gsc` still exists.

Next three experiments:

1. Build the first real `mod/*.gsc` set and repeat parse, IWD integrity, and FF
   listing checks. (Done: the six fused files, §Build above.)
2. In an explicitly authorized PC test run, deploy to a new isolated mod
   directory and capture the console lines proving every Save & Quit source was
   loaded from raw.
3. Copy the compiled `<output>/scripts/` tree into an isolated T6Requiem test
   profile and capture guest/host logs to establish or reject package parity
   (the phone must be free and unlocked, `notes/STATUS.md`).

## Tool install location (the development host)

The build discovers its tools without env vars when they live at:

```
$HOME/.local/share/t6-savequit/tools/oat/Linker     (OAT v0.34.0)
$HOME/.local/share/t6-savequit/tools/gsc/gsc-tool    (xensik gsc-tool 1.6.2.364)
```

Override the root with `T6_MODTOOLS_DIR`, or point at a binary with
`--linker` / `--gsc-tool` (or `OAT_LINKER` / `GSC_TOOL`). Downloading either
release into that root is enough; both SHA-256 digests are the ones tabulated
above and were re-verified on 2026-10-29.
