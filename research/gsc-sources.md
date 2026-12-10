# T6 Zombies GSC sources and their recovery

Where the stock T6 Zombies GSC sources come from and how the PC round sources were recovered.

This file merges former standalone research documents, one part each. Section numbers carry the part letter (`§B.3` is section 3 of part B); a bare `§n` inside a part refers to that part. Short aliases defined in a part preamble (for example **AF**, **AL**) keep pointing at the part they name.

| Part | Former file | Subject |
|---|---|---|
| A | `gsc-sources.md` | T6 Zombies GSC sources |
| B | `pc-round-source-recovery.md` | PC round source recovery |

## Part A: T6 Zombies GSC sources


Verified on 2026-10-29 against the **PC x86 game-data fastfiles** in
`<BO2>/zone/all`. This is not an analysis
of the Android AArch64 guest or its Wii U script execution semantics.

### Result

OpenAssetTools Unlinker v0.34.0 extracts retail T6 ScriptParseTree assets as
**compiled bytecode**, despite their `.gsc` / `.csc` extensions. Their first
eight bytes are `80 47 53 43 0d 0a 00 06`. xensik gsc-tool 1.6.2.364 actually
disassembled and decompiled all **209 assets**, with **zero errors**. No
alternative decompiler or native patch was needed.

The round driver is `maps/mp/zombies/_zm.gsc` in **patch_zm.ff**, not
common_zm.ff. The local decompilation is 5,425 lines and has 168 exported
functions. Its source also passes gsc-tool T6/PC parse validation. Parsing is
not an in-game execution test.

### Reproduce

Python 3.11+, Bash, realpath, OAT Unlinker and gsc-tool are required. Tool
acquisition and release-archive hashes are documented in [tooling.md](tooling.md).
No package installation, game launch, or network access occurs in this script.

```sh
python3 tools/gsc_sources.py --help
python3 tools/gsc_sources.py \
  --unlinker /path/to/Unlinker \
  --gsc-tool /path/to/gsc-tool \
  --output artifacts/gsc-sources
```

Output must be a new directory. The script first lists **all** requested FFs,
then extracts only asset type `script`. It retains each zone independently,
selects server/client mode for GSC/CSC, checks T6 bytecode headers and export
names/order against disassembly, and records SHA-256 of inputs before/after
the run. Failures retain logs and manifest and return nonzero. Each external
command has a timeout (60 seconds by default). The shared repository output
guard rejects the game install, Plutonium prefix and storage, including paths
through symlinks. Existing outputs are refused rather than overwritten.

`manifest.json` is written by replacement (`manifest.json.staged`, then
`os.replace`) after the listing phase and after each zone, and once more at
interpreter exit, so an unexpected exception still leaves the manifest on disk.
A buffer that carries the v6 magic but has an unusable export table is recorded
as a `malformed export table:` error and does not abort the run: its raw bytes
and SHA-256 stay in the manifest, the decompilers still get a chance at it, and
the zone's other assets keep their records. `tools/test_gsc_sources.py` covers
the clean run, two malformed tables and the exit-time flush without game data.

For another zone, pass explicit FF paths after the options. There is no need
to extract DLCs to obtain the core driver. Map-specific overrides remain a
separate experiment below.

The verified run used these exact executable hashes:

| Executable | SHA-256 |
|---|---|
| OAT Unlinker 0.34.0 | `fe36b530f638b87410a3a651663217824c89c98209211ac4265e733b1409ea23` |
| gsc-tool 1.6.2.364 | `0b6ea1d220a88eaf86d01a757e23fbf3ff3b15d6b6beba8ead75485856d57bf2` |

The successful artifact root in this task's worktree is
`artifacts/gsc-sources-verified/`. Earlier probe directories are not the
deliverable. All extracted/decompiled game files stay under ignored
`artifacts/`; none are committed or redistributed.

| Relative path below that root | Content |
|---|---|
| `manifest.json` | Tool/input/script hashes, raw paths, export table and bytecode offsets, output paths, public comparison, errors |
| `logs/*.list.txt` | Inventory obtained before extraction |
| `logs/*.extract.txt` | OAT extraction logs |
| `logs/<zone>/**` | Per-asset disassembly/decompilation logs and argv |
| `raw/<zone>/**` | Original extracted bytecode, unchanged |
| `source/<zone>/**` | Readable local decompilation |
| `assembly/<zone>/**` | Disassembly with opcode and label evidence |
| `public-zm.diff` | Captured public/local `_zm.gsc` comparison from this investigation |

The requested source is
`source/patch_zm/maps/mp/zombies/_zm.gsc`; its raw and assembly counterparts
use the same path under `raw/` and `assembly/` (assembly suffix `.gscasm`).
Other useful sources include `_zm_spawner.gsc`, `_zm_utility.gsc`,
`_zm_buildables.gsc`, `_zm_powerups.gsc`, `_zm_score.gsc` in the same directory.

### Input inventory and identity

| Fastfile | GSC | CSC | Other script | SHA-256, unchanged after extraction |
|---|---:|---:|---:|---|
| common_zm.ff | 6 | 4 | 0 | `b0663e765b50a17e3e7a53e2675ca18a1eeca186e0356df74e9b2c615f09ce9e` |
| patch_zm.ff | 150 | 48 | 1 | `f5a27345a61de5fabd735f45f05b127e95ad9a488619bd7fbc96ac14c5ab4d47` |
| code_post_gfx_zm.ff | 0 | 0 | 0 | `dc44f775074e010e37f3fbdf60fc21af1de2582634432cd6057d6eecd0099942` |

The additional asset is `common_scripts/default`: an 87-byte, extensionless
T6 bytecode object with no exported functions. gsc-tool requires a recognized
extension, so the pipeline copies its **unchanged bytes** to a temporary
`default.gsc` input. The raw asset keeps its original name; the readable output
is `source/patch_zm/common_scripts/default.gsc`.

`_zm.gsc` identities:

| Form | Bytes / SHA-256 |
|---|---|
| Original bytecode | 105,301 bytes; `ae9fa4952fbd43353a91eb75236d403ac0454163460670dacb88d00456391ddf` |
| Local source | `eecd7660136b90c904ec25ae6dd4d01a1b96feb0e5aa1a497fe003d6e2e4f0ce` |
| Local disassembly | `ad4c953113cf5ec1ab2f21d64f5ac929275b12e2630617e45d7ab69a209c106f` |

### Public dump provenance and fidelity

Public repository: [plutoniummod/t6-scripts](https://github.com/plutoniummod/t6-scripts).
Pinned checkout: **2d8440321602f22f63f5335817110d60ddf223d5**, committed
2025-08-13, subject `add missing dvar hashes (#1)`. This is the dump revision,
not a verified retail title-update identifier. The files identify themselves
as generated by xensik/gsc-tool.

Core source: [ZM/Core/maps/mp/zombies/_zm.gsc at the pinned revision](https://github.com/plutoniummod/t6-scripts/blob/2d8440321602f22f63f5335817110d60ddf223d5/ZM/Core/maps/mp/zombies/_zm.gsc).
The repository also has `ZM/Maps/Tranzit Diner/maps/mp/zombies/_zm.gsc`, which
has the same SHA-256 as its Core copy:
`02ec152dd2354e6190024279bb6d8743bc156dba0b7d425c052da6409518fb86`.

To repeat comparison, obtain that checkout under ignored artifacts and pass
`--public-dump artifacts/gsc/public/t6-scripts` to the pipeline. It compares
the public function definitions against the **local disassembled export
order**, not merely against another text listing. The manifest records both
ordered lists: all 168 names agree, in order. A second check binds disassembly
names/order to the raw binary export table.

The files are **not byte-identical source text**. The complete 53-line unified
diff has five hunks: a newline escaping difference and four changes involving
developer-block wrappers around assertions (including two in round_spawning).
The complete `round_start`, `round_think`, `round_wait`, and `round_over`
function texts are identical between the public and local decompilation.
Use the local source for build-specific findings and the public dump for
navigation. Matching names/order is corroboration, not proof of identical
original bytecode or Android parity.

### Round-driver evidence

All line numbers below refer to the local source digest above. Symbols and
opcode bodies are independently present in the paired `.gscasm`. The raw
T6/PC v6 header stores export-table offset `0x127f5` at file offset `0x1c`,
and export count 168 at `0x34`. Each 12-byte entry records checksum, bytecode
offset, string-pool name offset, parameter count and flags. The pipeline
records these entries in the manifest and compares their names/order with
the disassembler. All offsets below are **file offsets in raw `_zm.gsc`**.

| Symbol | Bytecode offset | Export-entry offset | Source lines / evidence |
|---|---|---|---|
| init_levelvars | `0x9ec4` | `0x12921` | 836: round_number = start_round; 844: zombie_total = 0; 872: zombie_between_round_time = 10 |
| round_spawning | `0xde48` | `0x12c5d` | 2896 onward; endon end_of_round; computes zombie_total at 2947; decrements on spawning at 3061 |
| round_start | `0xe8e4` | `0x12ca5` | 3219 onward; selects default spawn/wait/think function pointers and threads round_think |
| round_over | `0xebf8` | `0x12cd5` | 3358–3386; reads zombie_between_round_time, records round end and waits that duration |
| round_think | `0xed14` | `0x12ce1` | 3388–3531; main round loop |
| round_wait | `0xf55c` | `0x12d29` | 3694–3737; completion polling and special-round handling |

Observed core order in `round_think`:

1. Run round-start bookkeeping, powerup handling, reward reset and grenade
   grant; wait for an available spawn location (3430–3458).
2. Thread `level.round_spawn_func` at 3459, then notify `start_of_round` at
   3460. The notification is **after launching** the spawning thread; it is
   not a proven restore-before-spawn hook.
3. Call `level.round_wait_func` at 3475. The default normal-round branch
   waits while current zombie count, zombie_total, or intermission is nonzero
   (3725); special ghost/dog and end_round_wait branches also exist.
4. Set first_round to zero, notify `end_of_round` at 3477, then run music,
   stats, optional round_end_custom_logic, respawn/permanent-upgrade logic,
   and spawn-delay/speed updates.
5. Increment round_number at 3508 (cap 255), update stats, call
   `round_over` at 3527, then notify `between_round_over` at 3528 and loop.

Consequences limited to this core body: `end_of_round` still names the round
just completed and precedes subsequent state changes. `round_over` performs
the inter-round wait after the increment. `between_round_over` follows that
wait. This identifies inspection points for owl; it does not establish a
safe final save/restore hook across all maps or script threads.

### Verification and limits

The final full run reports `209 scripts; 0 errors`. All three listings and
extractions return zero, their asset inventories agree, all scripts produce
both assembly and readable source, and all before/after FF hashes agree.
`gsc-tool -m parse -g t6 -s pc -y <local _zm.gsc>` reports `parsed t6/_zm.gsc`.
Direct game/prefix output paths and an output path through a symlink into the
game tree were rejected without writing there; invalid script headers were
also rejected. No game, prefix, or storage file was written.

An extra exploratory assembly → re-disassembly check did **not** produce
byte-identical bytecode or assembly. No binary round-trip fidelity is claimed;
the original raw bytes and disassembly are retained as the reference.

### Unverified

- The precise retail title-update number of the installed FFs and public dump.
- Runtime scheduling around notifications and map-specific pointer overrides.
- The Android guest's script loader, accepted bytecode and runtime equivalence.
- DLC/map-specific overrides: this task extracted the three requested core
  zones, not every map or DLC. Nothing in those 209 scripts remains unreadable
  bytecode; scripts outside that inventory have not been assessed.

Next three experiments:

1. Extract `zm_transit.ff` and `zm_transit_patch.ff` with the same tool; trace
   assignments to round_think_func, round_wait_func, round_spawn_func,
   round_end_custom_logic and zombie_between_round_time before choosing the
   solo TranZit capture point.
2. In an explicitly planned isolated PC test run, log round_number, zombie_total,
   notifications and callback execution to establish the actual scheduling
   window and compare it with this static sequence.
3. Trace the Android guest script-loader/compiler symbols against these exact
   raw script hashes, then test the same instrumentation in an isolated Android
   profile before declaring parity.

## Part B: PC round source recovery


Recovered on 2026-10-29 for forge after the historical worktree disappeared.
Owner: ghost. This note supplements `gsc-sources.md` (part A); no runtime report is changed.

### Reproduction and verification

From the repository root:

```sh
python3 tools/gsc_sources.py \
  --unlinker ~/.local/share/t6-savequit/tools/oat/Unlinker \
  --gsc-tool ~/.local/share/t6-savequit/tools/gsc/gsc-tool \
  --output artifacts/pc-round-source-recovered \
  <BO2>/zone/all/patch_zm.ff
```

Exit 0: `199 scripts; 0 errors`. Evidence root:
`artifacts/pc-round-source-recovered`.
The manifest and logs retain input identity, tool commands and extraction checks.
No game launch or deployment occurred.

Paths relative to that root and SHA-256:

| Artifact | SHA-256 |
|---|---|
| `raw/patch_zm/maps/mp/zombies/_zm.gsc` | `ae9fa4952fbd43353a91eb75236d403ac0454163460670dacb88d00456391ddf` |
| `source/patch_zm/maps/mp/zombies/_zm.gsc` | `eecd7660136b90c904ec25ae6dd4d01a1b96feb0e5aa1a497fe003d6e2e4f0ce` |
| `assembly/patch_zm/maps/mp/zombies/_zm.gscasm` | `ad4c953113cf5ec1ab2f21d64f5ac929275b12e2630617e45d7ab69a209c106f` |

All three match the historical identities in `gsc-sources.md` (part A).
Fresh `gsc-tool -m parse -g t6 -s pc -y` on the recovered source exits 0,
reporting `parsed t6/_zm.gsc`.

### Exact PC x86 source names

Line numbers refer to the source digest above, from PC game-data bytecode.

| Concern | Exact names and source evidence |
|---|---|
| Remaining spawn budget | `level.zombie_total`: initialized at 844; assigned through `level.max_zombie_func` at 2947; decremented at 3061. The default callback is `::default_max_zombie_func` at 2943. |
| Budget calculation inputs | `level.zombie_vars["zombie_max_ai"]` at 2926, `level.round_number` at 2927, `level.zombie_vars["zombie_ai_per_player"]` at 2939–2941. |
| Speed | `level.zombie_move_speed`: initialization at 904–909, round-end assignments at 3504/3506. Multiplier keys are `zombie_move_speed_multiplier_easy` and `zombie_move_speed_multiplier`. |
| Spawn delay | `level.zombie_vars["zombie_spawn_delay"]`: default 2.0 at 863, initialization adjustment at 914–923, spawning wait at 3066, round-end adjustment at 3496–3501. |
| Between-round wait | `level.zombie_vars["zombie_between_round_time"]`: default 10 at 872; read by `round_over` at 3363. |

In `round_think`, delay and speed updates precede `level.round_number++`
at 3508. These are static source observations, not runtime scheduling evidence.

### Unverified

Android equivalence and runtime restore behavior are outside this recovery.
The next checks remain the existing project experiments: PC hook scheduling,
map callback overrides, and Android script/runtime parity.
