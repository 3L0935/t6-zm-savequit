# DLC5 port maps: adapter, mechanics, script recovery and identity

Everything about the nine DLC5 port maps (the mobile DLC5 overlay and its usermaps): the shipped table-driven adapter, the mechanics recovered from their scripts, how those scripts were extracted, and how a DLC5 launch is identified.

This file merges former standalone research documents, one part each. Section numbers carry the part letter (`§B.3` is section 3 of part B); a bare `§n` inside a part refers to that part. Short aliases defined in a part preamble (for example **AF**, **AL**) keep pointing at the part they name.

| Part | Former file | Subject |
|---|---|---|
| A | `dlc5-adapter.md` | DLC5 in one adapter: nine table rows |
| B | `dlc5-inventory.md` | DLC5 mechanics inventory from recovered bodies |
| C | `dlc5-reextraction.md` | DLC5 re-extraction: device parity and the four resisting mains |
| D | `dlc5-extraction.md` | DLC5 primary fastfile script recovery |
| E | `dlc5-decompiler.md` | DLC5 main-script decompiler comparison |
| F | `dlc5-graywolf.md` | GrayWolf portable CLI pilot on DLC5 |
| G | `map-key-dlcs.md` | DLC5 map identity: static decision and Android acceptance plan |
| H | `custom-map-generic-path.md` | Custom (DLC5 port) maps and the generic save path |

## Part A: DLC5 in one adapter: nine table rows


Owner: card `t_fafc736b` (coder), 2026-11-11.
It applies `research/map-families.md` §A.2.2
(cited **AF**) and `research/dlc5.md` §B.4; it cites them, it does not
restate them. Code: `mod/_savequit_dlc5_rows.gsc` (the table),
`mod/_savequit_dlc5.gsc` (the interpreter), shipped in `sq_b2w.gsc` (AF closed
question 2: third-party versioned map packages; no new slot).

### A.1 The table [pc-bc]

One row per map. `power` says how the map's own switch reaches `power_on`;
the row never repeats what the stock `turn_power_on_and_open_doors` (the base)
already does.

| Map | Power | Tail replayed after the base | Machines | Named private state |
|---|---|---|---|---|
| Nacht `zm_prototype` | auto (map calls the primitive at `start_zombie_round_logic`) | none; the row keeps the core from calling the primitive | fixed | cabinet |
| Verrückt `zm_asylum` | primitive | notify `switch_flipped`, bump `switch_door_trig` off, flag `electric_switch_used`, delete `use_master_switch`, `gas_access.is_available = 1`, notify `master_switch_activated`, the four perk notifies, exploder 101 | tail | box location |
| Shi No Numa `zm_sumpf` | auto | none | random (named) | zipline, hut reveal |
| Der Riese `zm_factory` | primitive | frame, exploder 600, delete `use_power_switch`, `connect_zones` east→south (two-way), west→south (one-way) | fixed (producer NE) | teleporters, pack door |
| Kino `zm_theater` | primitive | delete `use_elec_switch` | listener | teleporter |
| Five `zm_pentagon` | flags `power_on` (its listener calls the primitive) | delete `use_elec_switch` | listener | elevators, thief rounds, DEFCON, trap pieces |
| Ascension `zm_cosmodrome` | primitive | delete `use_elec_switch` | listener | landers, rocket, power cells |
| Shangri-La `zm_temple` | flags `left/right_switch_pulled` (its chain calls the primitive) | delete both `power_trigger_*` | random (named) | minecart, geysers, maze |
| Moon `zm_moon` | primitive | delete `use_elec_switch` | random (A51, named) | airlocks, excavators, NML |

Line citations per row are in the comments of `mod/_savequit_dlc5_rows.gsc`.
Two findings beyond AF §2.2: **Five** and **Shangri-La** call the primitive
from their own listener (`zm_pentagon.gsc:306`, `zm_temple_power.gsc:79-85`),
so the generic switch doubled it there; their rows set the switch flags
instead. Deleting a switch trigger closes the other doubling path: a live Kino
switch pressed after a resume runs the primitive a second time.

A `flags` row sets the flags it then reads back (Five's is `power_on` itself),
so its readback also requires `level.power_local_doors_globally`: the stock
primitive is its only writer (`_zm_game_module.gsc:122`; no other writer in
`patch_zm` or the DLC5 sources, its one reader is `_zm_power.gsc:90`). A dead
listener is then `dlc5-tail-readback-failed:<asset>:power_local_doors_globally`,
not a restored `power`.

### A.2 Labels

Success: `power` in `restored`, plus `dlc5-cosmetic-not-replayed:<asset>` when
the switch thread had lever/FX/voice dressing. Always:
`map-private-state-unobserved:<asset>`, `dlc5-private-state-unobserved:<asset>:<entity>`,
`dlc5-machine-layout-redrawn:<asset>` (random rows), `dlc5-power-automatic:<asset>`
(auto rows). Refusals: `dlc5-power-live-on`, `dlc5-power-not-ready:<asset>:<what>`
(then the named generic switch), `dlc5-tail-not-ready:<asset>:<op>` (whole tail
skipped, power kept), `dlc5-tail-readback-failed:<asset>:<what>`. Not covered by
any row: a DLC5 asset under another tuple (Grief/Turned, another location for
the measured factory row) gets the generic core and `refused:dlc5:<asset>`.

### A.3 Measurements [offline]

- `tools/test_roundtrip`: 770 OK, 0 skip (main `cb184a4`: 744). New
  `tools/lib/dlc5_tests.py`, 26 tests: 9 whole-row mutants and 17 single-op
  mutants turn their map's own check red; 4 doubling mutants (Five and
  Shangri-La forced to `primitive`, Nacht forced to `primitive`, Kino tail
  removed) and a direct stock call in the adapter count two primitives; with
  the `flags` readback disabled (`if (0)`) a dead Five listener is claimed
  restored, and without the cosmetic label the Moon check turns red.
- `bash tools/build_mod.sh --compile-gsc`: 6 parsed, 0 errors; `sq_b2w`
  19 137 bytes (was 10 667), `sq_runtime` 34 058 (was 32 954).
- `tools/script_budget.py --listing research/evidence/script-cap/device-gsc-sha256-2026-11-10.txt --fs-game mods/DLC5 --release build/mod/scripts`:
  margin 37 on prototype, sumpf, factory, theater, pentagon, temple; 36 on
  asylum, cosmodrome; **35 on moon** (worst); 39 on transit + DLC5; 57 on
  ccube, octagonal and stock without fs_game. Unchanged: six files.

### Unverified

- Every effect on the device: perk machines lighting after the notifies (D4
  timing), zones usable, traps usable. Only the offline fixture ran.
- Location of 8 of 9 tuples (only `zm_factory/zclassic/factory` is measured);
  their rows key the location as `*`.
- That deleting a trigger kills the switch thread parked on it (harmless
  either way: a deleted trigger cannot fire).
- Der Riese machine power producer (not in the recovered main).

### Next three experiments

1. Device, `zm_asylum`: save at round end with power on, resume, read every
   `zombie_vending` `.power_on` and `gas_access.is_available` (AF experiment 1).
2. Device, `zm_temple` and `zm_pentagon`: resume, count primitive calls via a
   logprint in a probe (expect one), check both levers rotated.
3. Device, the eight unmeasured maps: read `ui_zm_mapstartlocation` with
   `tools/probe/android-map-identity`, then pin each registry row.

## Part B: DLC5 mechanics inventory from recovered bodies


Research date: 2026-11-04. **Body audit complete for this pass; mechanics/replay coverage remains partial.**

This revision supersedes the earlier extraction-only mechanics tables and work
order in this file. Sections 1–3 preserve the historical extraction evidence.
Section 4.1 adds the clientscript audit and supersedes client-mechanic
unknowns where explicitly cited. Sections 4–8 distinguish observed script
behavior from proposed coarse capture
and replay. No replay API or Android acceptance is certified by this audit.

Extraction follow-up: [dlc5.md](dlc5.md#part-d-dlc5-primary-fastfile-script-recovery) supersedes the
blocked-extraction status and source-recovery experiments below. The original
OAT trials are retained as historical evidence; their errors still reproduce.
This report supersedes no existing report. It extends the filename/identity
survey in [dlc5.md](dlc5.md#part-g-dlc5-map-identity-static-decision-and-android-acceptance-plan), not the engine notes.

The nine player-facing names are established from extracted package resources.
The nine primary map FFs still cannot be listed/extracted by the installed
OAT asset loader. The follow-up bypasses that loader using the pinned OAT
outer codec and bounded script-buffer recovery: 585 buffers recovered, 568
decompiled, including the complete Nacht main GSC. Five readable map mains
and selected helpers are audited below; no complete dependency-graph inventory
or proven replay route is claimed. Tables below retain missing categories
instead of substituting knowledge of retail BO1 for this port's implementation.

The original inventory pass wrote only repository-local artifacts. No mod
code, deployment, game launch, device run, external source lookup or tool
installation was performed by that pass. The extraction follow-up separately
records its acquisition of pinned OAT codec source.
The supplied metadata calls this package `Zombies Declassified BETA 2`, version
`2.0`, a PC port of cancelled DLC5 (`mods/dlc5/mod.json`, lines 2–5).
Its presence in an Android overlay does not establish Android execution parity.
The FFs have a `TAffu100` signature; the bytecode pipeline is T6/PC mode.
Neither PC gameplay nor Android AArch64 gameplay was observed here.

### Extraction follow-up: which inventory rows can now be investigated

The reproducible route, exact commands, hashes and conversion failures are in
[dlc5.md](dlc5.md#part-d-dlc5-primary-fastfile-script-recovery). Its `E/results.json` and per-map
manifests provide the source availability matrix. This inventory's NE means
**mechanic/replay evidence not established**, rather than an assertion that
no source bytes can be obtained.

- **Nacht:** `artifacts/dlc5/extraction-probe/nacht-final/source/maps/mp/zm_prototype.gsc`
  is a complete 21-export main body (SHA-256
  `e6d47e9986d07462cbcb49d6bb9a9b1686092ab293ff687b3f39f1218118b99b`).
  Access/doors can now cite `prototype_zone_init:140–147` (three adjacency
  flags); perks can cite `main:47,53` (Tombstone/additional-primary settings);
  box/wonder-weapon and round rows can cite `main:42,59,68–70` and
  `include_weapons` / `custom_add_weapons`. These are settings/wiring, not
  verified purchase, grant or final-state restore bodies. Power can now trace
  the call to `turn_power_on_and_open_doors`; its full semantics remain NE.
  The main CSC still fails disassembly and decompilation. E11's cabinet
  evidence remains independent of this recovered main body.
- **Factory, Moon, Pentagon, Sumpf:** main GSC source is available under
  `artifacts/dlc5/extraction-probe/maps/<map>-verified/source/maps/mp/`.
  Their map-mechanic rows below now cite audited bodies. This proves settings
  and state transitions, not a tested restore API.
- **Asylum, Cosmodrome, Temple, Theater:** raw main buffers and export tables
  are recovered, but complete main source is still absent. Asylum main
  disassembly succeeds; the other three fail that stage too. Helper sources
  are available individually according to the manifests. Rows requiring a
  missing main/helper body stay NE; no absence or callback is inferred.

The old “recover all sources first” experiment is now split into fixing the
remaining gsc-tool conversions and auditing the available bodies. No Android
execution, map acceptance or integration work follows from these offline results.

### Re-extraction follow-up (2026-11-05)

[dlc5.md](dlc5.md#part-c-dlc5-re-extraction-device-parity-and-the-four-resisting-mains) supersedes the "four complete
mains missing" status everywhere below. Device and PC packages are byte-identical
(41/41 SHA-256), so every body here is what the Android port loads. Temple and
Theater were blocked by porter binary patches (unsorted export table; Theater's
include table in the string pool), Cosmodrome by a gsc-tool framing issue
around export #63; all three now decompile completely. Asylum is fully
disassembled and 48/70 decompiled. Recovered sources: ignored
`artifacts/dlc5/reextraction/source/`. The per-map NEW facts (power chain, perk
flags and caps, Shangri-La random perk draw, Kino three-state teleporter,
Ascension lander/rocket PaP chain, box rules) are in §3 of that report and
override the NE cells of the four tables below where they conflict. Rows not
covered there stay NE.

### B.1 Evidence roots and reproduction

All paths beginning `A/` mean
`artifacts/dlc5/` (ignored, not redistributed).
`R/` means `<REQUIEM_DLC5>/` (read only).
`I/<map>/<file>` means `A/iwd/usermaps/<map>/scripts/zm/<file>`.
`L` means `A/shared-load/english/localizedstrings/mod_load.str`.
Line numbers refer to unchanged extracted text, not a reconstructed BO1 dump.

Installed tools match [tooling.md](tooling.md):

| Tool | SHA-256 |
|---|---|
| `~/.local/share/t6-savequit/tools/oat/Unlinker` 0.34.0 | `fe36b530f638b87410a3a651663217824c89c98209211ac4265e733b1409ea23` |
| `~/.local/share/t6-savequit/tools/gsc/gsc-tool` 1.6.2.364 | `0b6ea1d220a88eaf86d01a757e23fbf3ff3b15d6b6beba8ead75485856d57bf2` |

Exact first attempt, from repository root:

```bash
python3 tools/gsc_sources.py \
  --unlinker ~/.local/share/t6-savequit/tools/oat/Unlinker \
  --gsc-tool ~/.local/share/t6-savequit/tools/gsc/gsc-tool \
  --output artifacts/dlc5 \
  <REQUIEM_DLC5>/usermaps/*/zm_*.ff \
  <REQUIEM_DLC5>/mods/dlc5/*.ff
```

Exit 1. `A/manifest.json` retains all eleven input hashes and listing results;
`A/logs/<zone>.list.txt` retains exact argv and errors. The pipeline lists all
inputs first and aborts before extraction if any listing fails. Thus its lack
of `raw/` output does **not** mean the common FFs contain no scripts.

Direct extraction with the requested wrapper was then attempted for each of
the nine primary FFs. Every call exited 1 with the same map-specific error as
its listing (`A/logs/<map>.extract.txt`). Reproduce the extraction boundary:

```bash
R=<REQUIEM_DLC5>
U=~/.local/share/t6-savequit/tools/oat/Unlinker
mkdir -p artifacts/dlc5/logs
for ff in "$R"/usermaps/*/zm_*.ff; do
  zone=$(basename "$ff" .ff)
  tools/extract_ff.sh --unlinker "$U" \
    --output "artifacts/dlc5/attempted-map-extract/$zone" "$ff" \
    > "artifacts/dlc5/logs/$zone.extract.txt" 2>&1
  echo "$zone exit=$?"
done
```

No bounds check was disabled, FF patched, or input rewritten. On Theater,
`Unlinker --skip-obj --list <FF>` also exited 1; preloading
`--load R/mods/dlc5/mod_load.ff --include-assets script` also exited 1 with
offset 17422. Neither is a working extraction workaround. A bounded zlib probe
of the header did not recover a payload; it establishes no compression format.

Working resource extraction route (all nine language FFs exit 0, with missing-audio warnings):

```bash
tools/extract_ff.sh --unlinker "$U" --output artifacts/dlc5/shared-load \
  "$R/mods/dlc5/mod_load.ff"
for ff in "$R"/usermaps/*/en_*.ff; do
  zone=$(basename "$ff" .ff)
  tools/extract_ff.sh --unlinker "$U" \
    --output "artifacts/dlc5/localized/$zone" "$ff" \
    > "artifacts/dlc5/logs/$zone.extract.txt" 2>&1
  echo "$zone exit=$?"
done
python3 tools/gsc_sources.py --unlinker "$U" \
  --gsc-tool ~/.local/share/t6-savequit/tools/gsc/gsc-tool \
  --output artifacts/dlc5/shared-scripts "$R"/mods/dlc5/*.ff
```

The language FF calls load/dump soundbank metadata but report missing sound
banks/audio payloads, because the calls do not add the common bank directory
as a search path. They are **not complete audio extractions**. Warning counts
from `A/logs/en_<map>.extract.txt`: Asylum 1272, Cosmodrome 1760, Factory 1410,
Moon 4885, Pentagon 1762, Prototype 1216, Sumpf 1233, Temple 2264, Theater 1820;
all report zero errors. Names cited below come from the common localization
text, not from those missing audio payloads. Audio recovery is outside scope.

The last command exits 1: `mod_load` contains one CSC, disassembly succeeds,
but decompilation fails without a diagnostic body; `mod_patch` lists zero
ScriptParseTree assets. See `A/shared-scripts/manifest.json` and its per-script
logs. These counts concern ScriptParseTree, not all possible rawfile content.
`A/shared-load` also contains map/gametype CSVs and localization text.

IWDs are ZIP files containing readable **source text**. Extract only selected
text members, preserving bytes and member paths (the route executed here):

```bash
python3 - <<'PYCODE'
from pathlib import Path
import zipfile
r = Path('<REQUIEM_DLC5>')
for p in sorted(r.rglob('*.iwd')):
    dest = Path('artifacts/dlc5/iwd') / p.relative_to(r).parent
    with zipfile.ZipFile(p) as z:
        for name in z.namelist():
            if name.endswith(('.gsc', '.csc', '.lua', '.csv', '.json')):
                out = dest / name
                out.parent.mkdir(parents=True, exist_ok=True)
                out.write_bytes(z.read(name))
PYCODE
```

These are overlays/correctives, not the missing primary map bodies. Source in
an IWD is not evidence that Android loads that member. Compiled loose scripts
under `R/scripts/zm/` were not substituted for map sources; the earlier
[dlc5.md](dlc5.md#part-g-dlc5-map-identity-static-decision-and-android-acceptance-plan) documents one loose-bytecode witness.

`A/input-hashes.json` records all 20 FFs before/after the direct-extraction
phase: all unchanged. `A/iwd-manifest.json` records ten IWD hashes.
`A/extracted-hashes.json` records 178 extracted text/resource hashes.
Keep the input packages and these ledgers together for reproducibility.
For a rerun of `gsc_sources.py`, choose a fresh output directory: it refuses
existing output. The wrapper resource extraction can be reproduced in another
fresh artifact root by changing only output paths.

#### Primary FF identities and exact extraction failures

All entries below are `R/usermaps/<map>/<map>.ff`. Offsets/sizes are decimal
as printed by OAT, not script addresses. All list/extract exits are 1.

| Map | SHA-256 | Rejected block: referenced offset / declared size |
|---|---|---|
| `zm_asylum` | `a602d1bd091111180d1b2da616fefc5c74413695d138eedef712c67826ec2cee` | `RUNTIME_PHYSICAL: 58818559 / 0` |
| `zm_cosmodrome` | `0a91fcc083714bf6d10ec38f2e1543b8c556af8da8d25b35f179416b8518d483` | `DELAY_VIRTUAL: 36266792 / 0` |
| `zm_factory` | `dd08c3371e05fbbd10d8e39475474f0323933504c52af739c6f867a792fc6061` | `TEMP: 134226048 / 12583028` |
| `zm_moon` | `5c53e41ce3889ef78ee28d99d54935bed483750fcb7bbdac95c0bc24c2260020` | `DELAY_VIRTUAL: 69 / 0` |
| `zm_pentagon` | `120e1bed52e72fbdf66e02878cc0043310a9d876d3a6be39a78c7dc8d205ed53` | `TEMP: 12832127 / 12583028` |
| `zm_prototype` | `361c3c69034467d153806d58a8d01d7c5704a2588d66f9ebec7b5e9415846136` | `RUNTIME_VIRTUAL: 526350289 / 847716` |
| `zm_sumpf` | `cabca7c706ffafd1ab76366ece69049759a1a0ae365715ae61c25278352a7b8a` | `DELAY_PHYSICAL: 419430399 / 0` |
| `zm_temple` | `f4b49777df6084260134d49bf90b91394f7ab1eb2bb3aad662342b3400e47c63` | `PHYSICAL: 268435651 / 0` |
| `zm_theater` | `95ae9bacc7e8d32fb3f57228d4cd527a7ed0b796146b0d5cd90bd15e47a02612` | `DELAY_PHYSICAL: 17422 / 0` |

These failures establish a limitation of this tool/input combination, not the
absence of scripts and not a corrupt-package diagnosis.

### B.2 Map names established from extracted resources

`A/shared-load/zm/mapstable.csv:10–18` binds all nine map keys to menu tokens;
`gametypestable.csv:17–21,33–36` corroborates the mode entries. The localization
references below explicitly contain the map key or its matching menu token.
Moon's generic `ZMUI_MOON` label says *Area 51* (L:127–128); its classic label
explicitly says *Moon* (L:199–200), so these should not be conflated.

| Map key | Player name | Extracted evidence |
|---|---|---|
| `zm_asylum` | Verruckt | L:196–197, mapstable.csv:12 |
| `zm_cosmodrome` | Ascension | L:100–101, mapstable.csv:15 |
| `zm_factory` | Der Riese | L:313–314, mapstable.csv:14 |
| `zm_moon` | Moon | L:199–200, mapstable.csv:18 |
| `zm_pentagon` | Five | L:157–158, mapstable.csv:16 |
| `zm_prototype` | Nacht der Untoten | L:244–245, mapstable.csv:10 |
| `zm_sumpf` | Shi No Numa | L:259–266, mapstable.csv:13 |
| `zm_temple` | Shangri-La | L:277–278, mapstable.csv:17 |
| `zm_theater` | Kino der Toten | L:202–203, mapstable.csv:11 |

### B.3 Source observations useful for the inventory

These are facts about the extracted **overlay bodies**. Calls to `getfunction`
show the intended callee, not its availability or implementation. Printed
expectations are not measured entity counts. None is a tested restore API.

| ID | Evidence (all below A/) | Observed body |
|---|---|---|
| E1 | `I/zm_theater/zzz_protoround.gsc:5–27` | Nine-map guard; assigns `level.initial_round_wait_func`; waits up to 30 s for `initial_blackscreen_passed`. |
| E2 | `I/zm_theater/zzz_zm_mk2box.gsc:7–21` | Registers `raygun_mark2_zm` / upgraded variant through include/add helpers unless already present. Identical source in all nine IWDs (hash below). |
| E3 | `I/zm_theater/zzz_zm_theaterdoor.gsc:30–69,184–201` | Enumerates `zombie_door` triggers, groups by target, latches a sound-observation flag on `door_moving`. This latch is not a full traversability state. |
| E4 | `I/zm_theater/zzz_zm_boxstart.gsc:11–46` | Sets randomized initial box; excludes a location near `(927,-618,334)` and calls `init_starting_chest_location`, then reads `level.chest_index`. |
| E5 | `I/zm_sumpf/zzz_zz_zzzzzzzsumpfshuffle.gsc:25–88,91–118,188–212` | Gates on five vending triggers; conditionally calls `randomize_vending_machines`; tracks reveal latches by hut and pins QR's origin/angles. |
| E6 | `I/zm_moon/zzz_zm_hackfix.gsc:11,30–65` | Recognizes hacker and hack-animation weapon names; controls `current_equipment_active["equip_hacker_zm"]`, transient weapon and progress-bar transition. |
| E7 | `I/zm_moon/zzz_zm_moona51perks.gsc:17–28` | Sets sleight/jugg vending models on and notifies their power events. Does not implement machine alternation. |
| E8 | `I/zm_moon/zzz_zm_moonroundhud.gsc:39–63,97–129` | Reads round_number, between_rounds and teleporter_used and writes displayed rounds; does not establish the real round driver's schedule. |
| E9 | `I/zm_pentagon/zzz_zm_pentagonspawn.gsc:14–40,64–84` | Disables spawn locations using no_pack_room_spawning, no_warroom_elevator_spawning, no_labs_elevator_spawning; updates spot.is_enabled. |
| E10 | `I/zm_factory/zzz_zm_factorytelevox.gsc:7–15,23–33` | Looks up/replaces `maps/mp/zm_factory_teleporter::teleporter_vo_play`; replacement only plays dialogue. No teleporter state machine is recovered. |
| E11 | `I/zm_prototype/zzz_cabinet.gsc:18–37,43–70,82–112` | Wires weapon_cabinet_use; has_been_used_once starts false; first paid use sets it true, charges score, rotates doors and grants a weapon. Default dsr50_zm with entity override. |
| E12 | `I/zm_cosmodrome/zzz_zm_centrifugewatch.gsc:20–49` | Looks for rotating_trap_group1 and trigger_centrifuge_damage; observes rotation to trigger effects. No travel state implementation. |
| E13 | `I/zm_temple/zzz_zz_zzzzzzzztemplespecials.gsc:26–62` | Watches napalm/sonic actor classes and starts cosmetic effects for matching animnames. No special-round scheduling recovered. |
| E14 | `I/zm_sumpf/zzz_zm_sumpfdoor.gsc:22–62` | Same trigger-to-target grouping pattern as E3 for the sound fix. No opening/replay implementation. |
| E15 | `I/zm_cosmodrome/zzz_zm_roundfix.gsc:16–31` | Polls for `_round_start_func`, replaces it with a no-op. A compatibility concern for round gate ownership, not proof of which driver runs on device. |

Additional **UI-string witnesses**, not implementations: L:184–188 describes
Kino teleporter use/link; L:193–194 describes hacking an excavator;
L:112–113,121–122,190–191,283–284 describes Ascension launch/lander prompts;
L:217–239 describes Spikemore purchase/item. Such strings cannot establish
whether the corresponding feature is reachable in this package.

#### Digest anchors for cited extracted resources

All E references expand `I/` as defined above. The table anchors those exact
bytes independently of line-number-only references.

| File below A/ | SHA-256 |
|---|---|
| `shared-load/english/localizedstrings/mod_load.str` | `1580182bfbd4d93269cd0eb96862382227513aa36794cf27bce112db3e744e74` |
| `shared-load/zm/mapstable.csv` | `fac4212705d5c1f00bea2da4698c301b6e9d652601084089f7a304e782013145` |
| `shared-load/zm/gametypestable.csv` | `00f1ed3c251a9cbe9f394bc8525a3e2b4462b66df0a693ece1833d44110de780` |
| `iwd/usermaps/zm_theater/scripts/zm/zzz_protoround.gsc` | `e668ba53216c17f490bf4d2838f6935edd1fd11dac81ac7ecc30803fcb502632` |
| `iwd/usermaps/zm_theater/scripts/zm/zzz_zm_mk2box.gsc` | `c78f1ae24abd6a280fe5b254b85677c706b467e04550bc7ca272fe52e77ea05b` |
| `iwd/usermaps/zm_theater/scripts/zm/zzz_zm_theaterdoor.gsc` | `cb6ea9795c887fec217d9cfd3bfa9a1dd11459af67fd6acd8050f4f7f89a492a` |
| `iwd/usermaps/zm_theater/scripts/zm/zzz_zm_boxstart.gsc` | `e703c6ae755c5cc6777e07dbab29682ebee65299f5d7f5594d8de08eb0a29734` |
| `iwd/usermaps/zm_sumpf/scripts/zm/zzz_zz_zzzzzzzsumpfshuffle.gsc` | `68fe70be290d7f8d447aab97db3054205f634b9cc048f2efea40c0ff85ba81ba` |
| `iwd/usermaps/zm_moon/scripts/zm/zzz_zm_hackfix.gsc` | `7ef22101e8b501c3518f19dbcb227c4d04d5a07562ce374a6b03d0e4c63118a4` |
| `iwd/usermaps/zm_moon/scripts/zm/zzz_zm_moona51perks.gsc` | `2dd852ea87e210dd81ddfa4494cc9cc5f6d13d547ec2b0e53e81801ffa300618` |
| `iwd/usermaps/zm_moon/scripts/zm/zzz_zm_moonroundhud.gsc` | `bfdf189246ea99217c1b02cd7a817b3443b8a9342121a824c22b01455ceab60a` |
| `iwd/usermaps/zm_pentagon/scripts/zm/zzz_zm_pentagonspawn.gsc` | `92d72543c9abbb85a9b5c32a4032834b59102eff14be3b7f6282cd150f3a008c` |
| `iwd/usermaps/zm_factory/scripts/zm/zzz_zm_factorytelevox.gsc` | `767f38d7a961ad9fbafc1f4bd6f86d5f587bff8f346e88a745bb97122e9ed537` |
| `iwd/usermaps/zm_prototype/scripts/zm/zzz_cabinet.gsc` | `8de5a39ddbc31c776ee84bf3b77e684a7ceeeb454eff06bec373e89e139cbb1b` |
| `iwd/usermaps/zm_cosmodrome/scripts/zm/zzz_zm_centrifugewatch.gsc` | `187d21f5fed7a8e1cda738be093c820aceabc864e06f26db39f08b8ce4c5dc7b` |
| `iwd/usermaps/zm_temple/scripts/zm/zzz_zz_zzzzzzzztemplespecials.gsc` | `63ecaf979eb4ebce5804a23fdda98cd0c6a4231fcd35f19836f42d4b4126d471` |
| `iwd/usermaps/zm_sumpf/scripts/zm/zzz_zm_sumpfdoor.gsc` | `05f0344319704b1eb347d1f70eb44e5774a8bc6f225db9bd69b660aeccc9a052` |
| `iwd/usermaps/zm_cosmodrome/scripts/zm/zzz_zm_roundfix.gsc` | `0cc750aa851a7d9987c4853a2e3e7b296db7f5cbfc5bfb403409407204c36f2b` |

### B.4 Per-map inventory and smallest proposed state

Five main bodies are readable; four remain missing as complete source.
`NE` means **not established** for the particular mechanic or replay claim,
including absence. `Candidate` identifies a fragment worth following, not a
certified restore function. No row is rated proven replayable on Android.

Common proposals used in every map table:

- **Player core:** capture the observed weapon IDs, upgraded variants, ammo,
  equipment, score/stats and owned perks. Replay through the existing generic
  player restore only after map-specific compatibility is established. E2
  identifies Mark II registration in all nine packages, not a complete wonder
  weapon inventory. Never infer an unlisted weapon is absent.
- **Geometry:** stable door/passage identity and final open/destroyed state;
  replay the map's opening callback after its initialization. E3/E14 support
  investigation of target groups, not generic callback parity for every map.
- **Round core:** capture the next round and the observed scheduler state
  needed for special rounds. Start at the round gate with no live-enemy state.
  E1/E15 show override conflicts to audit. E1's timeout is not world readiness.
- **Spawn:** position/angles plus a traversable zone or safe landing anchor.
  Replay after doors, power and local transport settle; no entity snapshot or
  mid-transit position is proposed. Collision/zone correctness needs a run.
- **One-shot rewards:** consumed reward IDs and any durable perk-cap increase,
  in addition to owned perks. Replay must suppress already-consumed rewards.
  Moon now exposes a concrete retained-perk reward guard (M/zm_moon_sq.gsc:118–143);
  other reward lists remain partial. Saving perks alone cannot establish that
  future rewards will not be offered twice.

These proposals do not change the save schema. Every `NE` requires recovering
the relevant body before implementation, not guessing a field name.

#### Body citation keys and interpretation

All following keys denote unchanged generated text below `A/extraction-probe/`:

| Key | Source directory (files named in each citation) |
|---|---|
| `N/` | `nacht-final/source/maps/mp/` |
| `F/` | `maps/zm_factory-verified/source/maps/mp/` |
| `M/` | `maps/zm_moon-verified/source/maps/mp/` |
| `P/` | `maps/zm_pentagon-verified/source/maps/mp/` |
| `S/` | `maps/zm_sumpf-verified/source/maps/mp/` |

For example `F/zm_factory.gsc:654–683` is an artifact file/line citation,
not an engine address. Buffer identities/export validation and failed bodies
are pinned by `research/evidence/dlc5-extraction/zm_*.manifest.json` and
`results.json`; the source digest table below pins the text read in this pass.
No REA native analysis was needed: these are recovered T6/PC-mode scripts from
the supplied mobile package, not Android AArch64 engine observations.

The last column states **what the body proves**, followed by **NE** for any
unresolved mechanic, completeness or replay question. Thus a row can have a
sourced mechanic while its restore route remains NE. Registration is not proof
of acquisition; a main's lack of a call is not proof of global absence. Capture
and replay columns are proposals under the user's coarse-state policy, not
new schema fields. Restore capability rather than the exact initiating trigger.
For multiple instances, retain identity + useful state when the body provides
identity; otherwise use a conservative global state and explicitly label it.

##### zm_asylum: Verruckt

**Superseded 2026-11-05:** main now recovered, see [dlc5.md §C.3](dlc5.md#c3-what-the-recovered-mains-establish-for-savequit-replay). Historical status: Complete main GSC remains unavailable: decompilation fails at missing `loc_66FC`; assembly succeeds. The source
availability/error manifest is `research/evidence/dlc5-extraction/zm_asylum.manifest.json`.
The NE rows below require that main and the relevant full helper/initialization
chain; overlay/CSC fragments do not establish the missing mechanics. No fact
is transferred from another map.

| Mechanic | Smallest state to capture | Replay mechanism to investigate | Replay status / evidence |
|---|---|---|---|
| Power | Observed on/off, if a switch exists | Initialization + activation callback | NE; complete main source unavailable (Asylum conversion fails at `loc_66FC`; disassembly exists) |
| Buildables | Completed identity and incomplete carried pieces, only if present | Map completion/inventory route | NE; absence not established |
| Wonder weapons | Player core, plus unique acquisition consumed flag if any | Weapon grant + acquisition guard | Candidate E2 for Mark II only; others NE |
| PaP / access | Presence/access state only if present | Access callback | NE; absence not established |
| Doors / destroyed passages | Geometry | Open passage callback + zone unlock | NE |
| Perks / machines / cap >4 | Player perks, machine identities and consumed reward flags | Perk grant + machine/reward restore | NE; distribution and cap unknown |
| Special equipment | Player core | Equipment init/give | NE |
| Teleporters / transit | Stable endpoint/unlocks only if present | Endpoint restore, not travel animation | NE; absence not established |
| Position / spawn | Spawn | Safe traversable anchor | NE |
| Round / counters | Round core | Gate after competing overrides | E1 overlay intent only; NE |
| One-shot secrets | Consumed rewards, if present | Suppression before reward hooks start | NE |

##### zm_cosmodrome: Ascension

**Superseded 2026-11-05:** main now recovered, see [dlc5.md §C.3](dlc5.md#c3-what-the-recovered-mains-establish-for-savequit-replay). Historical status: Complete main GSC remains unavailable: both conversions fail with bad instruction size. The source
availability/error manifest is `research/evidence/dlc5-extraction/zm_cosmodrome.manifest.json`.
The NE rows below require that main and the relevant full helper/initialization
chain; overlay/CSC fragments do not establish the missing mechanics. No fact
is transferred from another map.

| Mechanic | Smallest state to capture | Replay mechanism to investigate | Replay status / evidence |
|---|---|---|---|
| Power | Observed on/off | Activation callback | NE |
| Buildables | Only completed/inventory states actually present | Completion callback | NE |
| Wonder weapons | Player core + unique acquisition guard if required | Weapon grant | Candidate E2 for Mark II; full list NE |
| PaP / launch | Durable access/launch completed bit, if body confirms | Launch completion/access callback | NE; launch UI L:112–113 only |
| Doors / passages | Geometry | Open callbacks and zone unlocks | NE |
| Perks / cap >4 | Owned perks, machine state, reward-consumed flags | Grant + reward suppression | NE; special enemy/reward schedule unknown |
| Special equipment / traps | Player core; reset transient centrifuge to safe idle if allowed | Equipment initialization / trap-safe state | E12 identifies trap entity lookups only; NE |
| Landers / transit | Visited/unlocked stations and last stable endpoint | Docked endpoint restore | Client lander dock-light implementation C/cosmodrome/zm_cosmodrome_fx.csc:216–277 supplements UI: four named door groups, red/green FX. Station/unlock authority and replay remain NE; no lamp-state save. |
| Position / spawn | Spawn outside rotating trap/moving platform | Safe anchor | NE |
| Round / counters | Round core including any special-round cadence | Gate + map schedule | E1/E15 reveal intended overrides; NE |
| One-shot secrets | Consumed durable rewards only | Prevent regrant; skip puzzle microsteps | NE |

##### zm_factory: Der Riese

| Mechanic | Smallest state to capture | Replay mechanism to investigate | Observed body / unresolved replay |
|---|---|---|---|
| Power | `power_on`, bridge completion | Activate after listeners exist; finish bridges and zone links | F/zm_factory.gsc:654–683 consumes switch, calls common power and connects east/west to south; :418–448 lowers bridges, connects paths and sets `bridge_down`. Final-state replay NE. |
| Buildables | Only proven persistent assemblies | Completion/inventory route if found | NE: no buildable completion body established; readable main is not an absence proof. |
| Wonder weapons | Player weapon/upgrade; observed box counters if preserving box history | Generic weapon grant, validate limits | F/zm_factory.gsc:548–560 registers monkey, Ray Gun and Tesla (limit 1); :592–612 registers grant variants; :49–51 initializes Ray/Tesla pulls and Tesla-drop state. Complete acquisition/replay NE; Mark II overlay E2. |
| PaP / access | Number of completed links plus identities of linked pads | Drive staged door completion without purchase/teleport | F/zm_factory_teleporter.gsc:64–96 waits link flags 1/2/3, lowers `pack_door`, deletes clips and connects paths. PaP enabled/reusable F/zm_factory.gsc:86–88. Replay ordering NE. |
| Doors / passages | Door identities + access flags; bridge final state | Open geometry and zones together | F/zm_factory.gsc:325–339 enumerates adjacency gates; :418–448 and :654–683 prove power-dependent bridges/connections. Generic door purchase body not recovered here; replay NE. |
| Perks / cap >4 | Owned perks, machine state, consumed rewards if found | Generic grant with map readiness | F/zm_factory.gsc:89–93 enables doubletap, juggernaut, revive, sleight, additional-primary. Cap/reward extension and exhausted QR state NE. |
| Special equipment / traps | Player offhands; safe idle traps as proposed normalization | Inventory setup; do not replay a charged trap purchase | F/zm_factory.gsc:307–317 defines frag/knife defaults; :489 and :591 registers claymore; :686–691 dispatches three electric-trap groups gated by access/bridge flags. Complete trap normalization NE. |
| Teleporters | Linked/not-linked per pad index 0–2; coarse idle/ready | Restore linked capacity, not countdown animation | F/zm_factory_teleporter.gsc:17–41 names three indexed triggers, initializes `teleport[]`, `active_links`; :132–194 moves waiting → timer_on → active; :521–545 increments links and emits counted link flags. Local `active` loop and trigger `teleport_active` must agree; setting array alone is not a proved replay. |
| Position / spawn | Stable map position in unlocked zone, outside teleport animation | Restore geometry before player | F/zm_factory.gsc:410–416 locks all `player_respawn_point` structs; F/zm_factory_teleporter.gsc:351–457 implements temporary teleport origins/destination placement. Safe resume anchor and callback order NE. |
| Round / counters | Round core, `next_dog_round`, `dog_round_count`; mixed-round state | Restore dog schedule before tracker consumes boundary | F/zm_factory.gsc:53 enables mixed rounds; :64 sets round callback; :102–118 initializes/enables dogs. The called dog scheduler body is missing from F/; S/zombies/_zm_ai_dogs.gsc:310–344 provides a comparison only, not byte-identity proof for Factory. Exact cadence fields and mixed-round restore NE. |
| One-shot secrets | Durable reward flags only if established | Exclude audio puzzle microsteps; suppress rewards if found | F/zm_factory.gsc:1125–1155 implements flytrap damage gate; :1274–1287 finishes with dialogue. These bodies prove no perk/weapon reward for that branch; complete reward inventory remains NE. |

Three pad identities are available, so preserve which pads are linked rather
than only a count until all three are ON. The counted `teleporter_pad_link_N`
flags describe completion count, not pad identity (F/zm_factory_teleporter.gsc:521–529).
Kino reuse remains a policy candidate; its missing main cannot establish a
shared implementation.

##### zm_moon: Moon

| Mechanic | Smallest state to capture | Replay mechanism to investigate | Observed body / unresolved replay |
|---|---|---|---|
| Power / environment | Moon `power_on`; durable breaches separately | Activate switch listeners; restore pressure/gravity outcomes | M/zm_moon.gsc:1203–1252 consumes switch and runs power listeners; :233–255 independently powers A51 perks/PaP. M/zm_moon_digger.gsc:595–655 converts breached zones to lowgravity and calls `zone_breached`. Power alone is insufficient; replay NE. |
| Buildables | Quest device built/placed only if supporting completed quest capacity | Map-specific completion, no generic bench assumption | M/zm_moon_sq_ctvg.gsc:93,142,173–184 sets `c_built`, `w_placed`, `vg_placed`, completes build stage; :487–494 completes charge/sets `vg_charged`. Durable quest outcome/reward guard required; complete assembly replay NE. |
| Wonder weapons | Exact player variants/offhands | Generic grant plus equipment handling | M/zm_moon.gsc:892–906 includes black-hole bomb, quantum bomb, Ray Gun/upgraded, microwave dual/upgraded (limit 1); :154–159 initializes weapon modules. Variant conversion/replay NE; Mark II E2. |
| PaP / access | Accessible A51 side and gate capacity | Stable endpoint + gate completion; omit hack countdown | M/zm_moon.gsc:136–137 enables reusable PaP; :233–236 powers it independently; :312–331 handles PaP hack. M/zm_moon_teleporter.gsc:377–408 defines gates/open state and movement helper. Complete collision/hack replay NE. |
| Doors / excavators | Access flags; identity + OFF/approaching/breached outcome for each excavator, with obstruction distinct from permanent breach | Restore physical damage, pressure and zone edges; normalize motion conservatively | M/zm_moon.gsc:783–815 lists access gates. M/zm_moon_digger.gsc:13–36 names `teleporter`, `hangar`, `biodome`, start/hacked/breached/blocked flags; :310–358 breaks tunnels and adjacency; :595–655 changes atmosphere/blockers. Replay NE; never infer intact from OFF. |
| Perks / machines / cap >4 | Owned perks, A51 selected machine, `_retain_perks` reward state | Apply captured selection, suppress consumed reward | M/zm_moon.gsc:138–145 enables eight perk types. M/zm_moon_wasteland.gsc:675–717 maps 0→cola / 1→jugg and stores `last_perk_index` after selection. M/zm_moon_sq.gsc:118–143 grants all listed perks once, guarded by `_retain_perks`, then starts respawn watcher. Restoring perk list alone loses reward behavior; replay NE. |
| Special equipment | Mask/hacker possession and usable state; allow hacker recollection under user scope | Equipment init; normalize active hack animation | M/zm_moon.gsc:1192–1195 includes gasmask/hacker; :121–130 initializes modules; M/zm_moon_utility.gsc:545–561 records hacker trigger/model positions. E6 corroborates active slot variants. Recollection safety and full mask handling NE. |
| Teleporter / A51 transit | Stable side, visited state, gate readiness; Moon round state separate from NML | Restore endpoint plus matching spawner/gravity context | M/zm_moon_teleporter.gsc:310–371 sets `enter_nml`, `on_the_moon`, `spawner_int`, saves remaining Moon zombies and resumes `nml_last_round`; :377–408 defines gate state. Position-only replay is insufficient; full resume NE. |
| Position / spawn | Stable endpoint consistent with breach and side | Restore environment before placement | M/zm_moon_teleporter.gsc:140–199 selects `packp_respawn_point` or `nml_to_bridge_teleporter_playerN_position`, keyed by character index; M/zm_moon.gsc:1550–1565 overrides respawn when both tunnels breached. Safe offline restore policy NE. |
| Round / counters | Actual Moon round/scalars; `moon_startmap`, `first_round`, `nml_last_round`, side/context; excavator cadence | Separate Moon boundary from teleporter-induced driver cycle | M/zm_moon.gsc:691–779 custom driver spawns before `start_of_round`, emits `end_of_round`, changes scalars and sometimes restores NML round instead of incrementing. M/zm_moon_digger.gsc:64–134 keeps cadence in locals `last_active_round`, `first_digger_activated`, `rnd`; they are not capturable `level` fields. Exact schedule replay NE. |
| One-shot secrets | Consumed reward + retained-perk behavior, durable quest completion | Guard reward producers without replaying puzzles | M/zm_moon_sq.gsc:99–143 gives/guards all-perk reward; :318–337 sets `_dte_done` and rewards after Earth event. M/zm_moon_sq_sc.gsc:166–176 grants another reward at `sam_switch_thrown`. Complete producer suppression/replay NE. |

The body proves excavator identity, so use identity + state, not the fallback
global “off or broken” representation. Preserve permanent breach independently
of whether the arm is now stopped/withdrawn: the lift branch reconnects blocker
paths without clearing breach flags (M/zm_moon_digger.gsc:760–771). This is a
coarse useful outcome, not an exact arm animation simulator. The original three
labels must not collapse a repaired passage and a still-decompressed zone.

##### zm_pentagon: Five

| Mechanic | Smallest state to capture | Replay mechanism to investigate | Observed body / unresolved replay |
|---|---|---|---|
| Power | `power_on` | Set through activation after watchers register | P/zm_pentagon.gsc:290–324 consumes switch, sets flag; watcher calls common power, machine events and teleporter init. Reinitializing portals twice is not proved safe; replay NE. |
| Buildables / trap repair | Carried `_trap_piece`, pickup states, repaired trap identity | Restore repair capacity rather than re-enact pickup | P/zm_pentagon_traps.gsc:16–31 names `trap_elevator`/`trap_quickrevive`; :34–79 transfers piece to player and sets pickup latch; :137–183 consumes carried piece and sets entity `script_flag_wait`; :228–242 removes cover. Concrete assembly exists; no generic workbench inferred. Replay NE. |
| Wonder weapons | Freeze/Ray Gun variant; current inventory after theft | Grant actual owned weapon, not historical stolen inventory | P/zm_pentagon.gsc:261–273 registers Ray Gun/freezegun and limited weapons; :686 registers freezegun pair. P/zombies/_zm_ai_thief.gsc:664 removes weapon from player. Complete post-thief cleanup/acquisition replay NE; Mark II E2. |
| PaP / DEFCON | Coarse access readiness, consumed active window; preserve useful switch progress if required | Map access completion, no exact timer snapshot | P/zm_pentagon_teleporter.gsc:758–778 increments `defcon_level` and sets `defcon_active`; :841–876 opens hideaway, runs countdown, resets to 1/clears active. Not a permanent unlock bool. Safe capability normalization/replay NE. |
| Doors / passages | Geometry + access flags | Restore door geometry and enabled zones together | P/zm_pentagon.gsc:181–204 lists conference/warroom/lab adjacency gates. P/zm_pentagon_elevators.gsc:339–342 sets `labs_enabled`/`war_room_start` on arrival. Door callback replay NE. |
| Perks / cap >4 | Owned perks and machine readiness | Generic grant after power | P/zm_pentagon.gsc:45–51 enables revive/jugg/PaP/sleight/doubletap/additional-primary; :314–318 sends power events. QR consumption, cap-changing rewards and complete reward list NE. |
| Special equipment / traps | Offhands + repair state above; transient effects only by safe policy | Defaults/grant plus repaired trap initialization | P/zm_pentagon.gsc:792–803 defines frag/knife defaults; :228–229 includes frag/claymore; P/zm_pentagon_traps.gsc:137–183 gates trap repair. Active-trap reset safety NE. |
| Elevators / teleporters | Station per named elevator, durable floor access; portal capacity | Park at observed stable station; restore zone gates | P/zm_pentagon_elevators.gsc:27–50 names elevator1/2 and `station`, `travel_up/down`, `active/called`; :318–384 moves, updates station and reopens doors. P/zm_pentagon_teleporter.gsc:419–461 filters destinations by enabled zone. Exact movers need not be saved; C/pentagon/zm_pentagon.csc:36,314–319 wires the portal FX callback; C/pentagon/zm_pentagon_teleporter.csc:17–78 locates normal/PaP portals and switches their effects. Portal presence is established; client packtime is not authoritative DEFCON state. Safe replay NE. |
| Position / spawn | Floor/zone and stable anchor outside elevator/PaP closure | Restore access and station before placement | P/zm_pentagon.gsc:106–108 starts conference zone; P/zm_pentagon_elevators.gsc:18–26 initializes spawn-block flags; E9 reads them to disable spots. No validated safe player anchor/replay. |
| Round / counters | Round core, `next_thief_round`, `prev_thief_round`, special callback state | Restore schedule after init, before boundary dispatch | P/zm_pentagon.gsc:64 sets round callback, :80–86 wires thief. P/zombies/_zm_ai_thief.gsc:248–278 waits power, randomizes next thief round, changes spawn/wait callbacks and stores previous round. Boundary ordering/replay NE. |
| One-shot secrets | Proven consumed rewards only | Reward suppression if producer found | NE: no complete durable-secret reward producer inventory established; thief's recurring rewards are not automatically one-shot secrets. |

##### zm_prototype: Nacht der Untoten

| Mechanic | Smallest state to capture | Replay mechanism to investigate | Observed body / unresolved replay |
|---|---|---|---|
| Power | Automatic readiness, no extra switch inferred | Let startup complete, then common readiness check | N/zm_prototype.gsc:68–70 waits round logic, notifies tombstone and calls common power automatically. Common helper semantics/other overlays NE; do not invent a switch save field. |
| Buildables | Only if completion body found | Completion/inventory route | NE: audited main has no established buildable body; dependency-wide absence not proved. |
| Wonder weapons / box | Exact Ray/Thunder variants, box policy | Generic grant, validate weapon limit | N/zm_prototype.gsc:215–228 includes monkey/EMP/Ray/Thunder variants and limits Thunder to 1; :262–265 registers Thunder/Ray pairs; :59 disables movable chest. Mark II E2; complete box/acquisition replay NE. |
| PaP / access | Only if present | Access callback | NE: upgraded weapon registration N/zm_prototype.gsc:217–220 is not evidence of an accessible PaP machine. |
| Doors / cabinet | Access flags + cabinet `has_been_used_once` | Open geometry/zone gates; restore cabinet latch without charge/grant | N/zm_prototype.gsc:140–147 lists `start_2_box`, `start_2_upstairs`, `box_2_upstairs`; E11 (I/zm_prototype/zzz_cabinet.gsc:18–37,43–70,82–112) proves paid-first-use latch/doors. Separate replay entry NE. |
| Perks / machines / cap >4 | Owned perks, actual machine state | Generic grant after automatic power | N/zm_prototype.gsc:47 disables tombstone, :53 enables additional-primary, :69 still sends tombstone event. Configuration/event do not enumerate all actual machines; complete machine list/cap/QR consumption NE. |
| Special equipment | Observed offhands | Inventory restore, legality check | N/zm_prototype.gsc:215–216 registers monkey/EMP; :246–247 registers frag/monkey grants; :134–137 gives knife/start weapon. Complete equipment universe NE. |
| Teleporters / transit | Only if present | Stable endpoint | NE: no transport implementation established from audited main; no dependency-wide absence claim. |
| Position / spawn | Position/angles in unlocked zone | Restore three access gates before placement | N/zm_prototype.gsc:61–63 starts zone manager in `start_zone`; :140–147 defines adjacency. Collision-safe anchor/replay NE. |
| Round / counters | Round core | Audit initial gate/common driver | N/zm_prototype.gsc:42 registers common `round_start`, :68 waits initial round logic. Special-round absence and full driver dependencies NE; E1 remains overlay intent only. |
| One-shot secrets | Cabinet paid-once; no music microsteps | Guard cabinet reward; omit audio progress | N/zm_prototype.gsc:278–308 counts three damaged eggs then plays music, with no weapon/perk grant in that branch. E11 cabinet grants weapon after payment; other reward producers NE. |

Nacht remains the smallest **source-audit pilot**, not an accepted map. A readable
main does not certify PaP/buildable/transport absence or a complete machine list.

##### zm_sumpf: Shi No Numa

| Mechanic | Smallest state to capture | Replay mechanism to investigate | Observed body / unresolved replay |
|---|---|---|---|
| Power | Automatic readiness; machine reveal separately | Let initial power path finish | S/zm_sumpf.gsc:121–127 waits initial round logic and calls common power. Machine hidden state is separate (S/zm_sumpf_perks.gsc:62–86); complete readiness replay NE. |
| Buildables | Only if present | Completion/inventory route | NE: no buildable completion established in audited main/helpers; not an absence proof. |
| Wonder weapons | Player Tesla/Ray variants; box history if required | Generic grant, validate limit | S/zm_sumpf.gsc:389–405 includes monkey/Ray/Tesla, limits Tesla to 1; :450 registers Tesla pair; :56–58 initializes pull/drop counters. Mark II E2; complete acquisition/replay NE. |
| PaP / access | Main's disabled status, not a fabricated unlock | No PaP replay inferred | S/zm_sumpf.gsc:114 explicitly sets `has_pack_a_punch = 0`. This proves a main setting; complete dependency/overlay absence of PaP remains NE. |
| Doors / huts | Access flags + durable hut reveal | Restore door geometry and hut capacity | S/zm_sumpf.gsc:226–241 enumerates central/hut adjacency and four `*_building_unlocked` flags; E14 door groups; E5 reveal watcher. Full door/open/reveal replay NE. |
| Perks / distribution / cap >4 | Actual perk→slot/pose, hidden/revealed, QR uses; first-hut swap consumed state | Place observed assignment and reveal capability, never reroll | S/zm_sumpf_perks.gsc:8–57 randomizes four slots, fixes QR fifth, relocates machines; :62–86 stores `perk_is_hidden`; :127–154 links trigger/clip/model; :157–181 dispatches unhide. :241–284 can swap machine positions at first hut then clears `first_time_opening_perk_hut`. Main :54 sets `randomize_perks = 0`, while E5 conditionally invokes shuffle. Actual startup ownership/order and cap/QR replay NE. |
| Special equipment / traps | Player offhands; safe idle trap state if allowed | Inventory grant plus map trap readiness | S/zm_sumpf.gsc:94–98 initializes Tesla/Bowie/monkey/claymore/ballistic; :312–321 defines frag/knife defaults; :477 starts electric-trap triggers. Full trap state/idle safety NE. |
| Transits | Zipline stable endpoint/direction and usable state | Normalize to stationary endpoint without charging | S/zm_sumpf_zipline.gsc:169–198 charges/use-gates with `zipinuse`; :367–396 attaches riders; :495–528 stores `direction = "back"` or undefined and reconnects paths at return. Main connection/runtime reachability and safe endpoint replay NE. |
| Position / spawn | Position in unlocked hut; no attached zipline snapshot | Place after geometry/machine/transport readiness | S/zm_sumpf.gsc:103 starts `center_building_upstairs`; :876–887 has explicit `initial_spawn_points` placement and spectator anchor, but its invocation is not established here. Safe resume placement NE. |
| Round / counters | Round core, `next_dog_round`, `dog_round_count` | Restore actual schedule, not rerandomize from round | S/zm_sumpf.gsc:82 registers common round callback, :99 enables dogs; S/zombies/_zm_ai_dogs.gsc:310–344 initializes/randomizes schedule and changes callbacks on `between_round_over`. Ordering/replay NE. |
| One-shot secrets | Durable rewards only, machine first-reveal state above | Omit audio puzzle progress; guard any discovered reward | S/zm_sumpf.gsc:704–729 completes super-egg with radio/PA sounds, no inventory reward in that branch. Complete reward/cap producer list remains NE. |

Restore the observed machine layout **after** any startup randomization and
prevent the first-hut swap from changing it again. This is a proposed restore
requirement grounded in S/zm_sumpf_perks.gsc:241–284, not a certified helper.
Shared slot-mapping policy with Moon is plausible; Sumpf's trigger/clip links
and reveal behavior are distinct from Moon's hide/show selection.

##### zm_temple: Shangri-La

**Superseded 2026-11-05:** main now recovered, see [dlc5.md §C.3](dlc5.md#c3-what-the-recovered-mains-establish-for-savequit-replay). Historical status: Complete main GSC remains unavailable: decompilation fails on import index `5A03`. The source
availability/error manifest is `research/evidence/dlc5-extraction/zm_temple.manifest.json`.
The NE rows below require that main and the relevant full helper/initialization
chain; overlay/CSC fragments do not establish the missing mechanics. No fact
is transferred from another map.

| Mechanic | Smallest state to capture | Replay mechanism to investigate | Replay status / evidence |
|---|---|---|---|
| Power | Coarse activation state (two-switch domain model needs source confirmation) | Activation completion callbacks | NE |
| Buildables | Only if present | Completion/inventory route | NE |
| Wonder weapons | Player core + unique acquisition flag if present | Grant | E2 only; full list NE |
| PaP status / puzzle steps | Deliberately omitted by user scope | No exact PaP/puzzle replay proposed | Out of requested model; any safe normalization still NE |
| Doors / passages | Geometry | Open callbacks + zones | NE |
| Perks / random distribution / cap >4 | Observed mapping + owned perks + consumed rewards | Restore assignment, not random seed | Random distribution is user-supplied domain scope; implementation NE |
| Special equipment | Player core including purchased Spikemore if present | Equipment init | C/temple/zombies/_zm_weap_spikemore.csc:7–19,28–87 implements client detonation FX and temporary spear models. This supplements UI L:217–239; ownership, damage and replay remain NE. Do not save spear decals/models. |
| Slides / transit | Stable landing anchor/unlocks | End travel at safe endpoint | I/zm_temple/zzz_zm_templeslide.gsc is a corrective witness; C/temple/zm_temple_geyser.csc:8–12,21–168 registers standing/prone geyser clientfields and handles rumble/fake rider models. Client transit presentation established; launch/landing authority and full route NE; no fake-player save. |
| Position / spawn | Spawn outside active trap/slide | Restore stable geometry first | NE |
| Round / counters | Round core; any special cadence actually persistent | Gate + map schedule | E13 actor watcher is not scheduler evidence; NE |
| One-shot secrets | Only consumed durable rewards needed to prevent duplicates | Suppress reward regrant, not stones/water step restore | Specific reward flags NE; puzzle steps excluded |

This exclusion is a scope choice. It does not prove a partially completed
puzzle can be silently discarded without changing durable rewards.

##### zm_theater: Kino der Toten

**Superseded 2026-11-05:** main now recovered, see [dlc5.md §C.3](dlc5.md#c3-what-the-recovered-mains-establish-for-savequit-replay). Historical status: Complete main GSC remains unavailable: decompilation fails with `map::at`. The source
availability/error manifest is `research/evidence/dlc5-extraction/zm_theater.manifest.json`.
The NE rows below require that main and the relevant full helper/initialization
chain; overlay/CSC fragments do not establish the missing mechanics. No fact
is transferred from another map.

| Mechanic | Smallest state to capture | Replay mechanism to investigate | Replay status / evidence |
|---|---|---|---|
| Power | Observed on/off | Activation callback | NE |
| Buildables | Only if present | Completion/inventory route | NE |
| Wonder weapons / box | Player core; actual chest identity if box persistence is required | Grant weapons; restore chosen chest, do not reroll | E2/E4; full wonder weapon list and chest replay NE |
| PaP / access | Derived from stable teleporter access where sufficient | Link/access completion | C/theater/zm_theater_teleporter.csc:6–101 implements teleporter camera and PaP-room clock; this supplements UI L:184–188, but does not establish access/link transitions. Replay NE; no camera/clock save. |
| Doors / passages | Geometry, not sound-latch history | Stock open callback + zone unlock | E3 exposes grouping and moving latch, not final-state replay; NE |
| Perks / cap >4 | Owned perks, machine states and reward flags | Grant + suppression | NE |
| Special equipment | Player core | Equipment setup | NE |
| Teleporter | Three coarse states, or only ready/not-ready per user scope | Link completion; normalize busy/cooldown to agreed stable state | C/theater/zm_theater_teleporter.csc:12–68 implements camera_start/stop; C/theater/zm_theater_amb.csc:99–181 handles pad/beam/special-room audio. Client presentation established, server ready/link state machine and replay NE. |
| Position / spawn | Stable main-map pad/zone; no timed room snapshot | Safe endpoint after link restore | NE |
| Round / counters | Round core + special cadence if any | Gate + scheduler | E1 only; NE |
| One-shot secrets | Consumed rewards, not music playback progress | Guard durable reward hooks | NE |

### B.4.1 Clientscript audit (2026-11-04)

This pass owns this inventory and its RECON index entry. It audits recovered
DLC5 package scripts, **T6/PC bytecode**, not Android AArch64 engine execution.
No REA binary operation was needed: the existing gsc-tool decompiled bodies
and conversion manifests provide the evidence. No new extraction or runtime
execution was performed. A client consumer proves implemented presentation;
it does not by itself prove the server producer or gameplay reachability.

#### Availability and reproducible source boundary

`C/<short-map>/<file>` expands to
`A/extraction-probe/maps/zm_<short-map>-verified/source/clientscripts/mp/<file>`.
For Nacht only, `C/prototype/` expands to
`A/extraction-probe/nacht-final/source/clientscripts/mp/`.
The counts below include **all recovered CSC members**, including
`aitype/clientscripts/`, `character/clientscripts/`, `createfx/` and `zombies/`;
these are not counts of every possible package dependency. Each row is
reproducible by filtering `research/evidence/dlc5-extraction/zm_<map>.manifest.json`
for `name.endswith('.csc')`, then `decomp_exit == 0`. The manifests retain
raw offsets, buffer SHA-256, source SHA-256 and conversion exit codes.

| Map | Recovered / readable CSC | Unreadable members (relative to source root) |
|---|---:|---|
| Asylum | 11 / 10 | `clientscripts/mp/zm_asylum.csc` |
| Cosmodrome | 23 / 22 | `clientscripts/mp/zm_cosmodrome.csc` |
| Factory | 12 / 11 | `clientscripts/mp/zm_factory.csc` |
| Moon | 36 / 35 | `clientscripts/mp/zm_moon.csc` |
| Pentagon | 23 / 23 | None among recovered members |
| Prototype | 10 / 9 | `clientscripts/mp/zm_prototype.csc` |
| Sumpf | 17 / 15 | `clientscripts/mp/zm_sumpf.csc`, `clientscripts/mp/zm_sumpf_amb.csc` |
| Temple | 34 / 33 | `clientscripts/mp/zm_temple.csc` |
| Theater | 20 / 19 | `clientscripts/mp/zm_theater.csc` |

Thus 186 recovered CSC buffers have 177 readable bodies, nine failures.
All nine listed failures have `disasm_exit = 1` and `decomp_exit = 1`.
The separate common `mod_load` CSC failure (§1) does **not** mean all map
CSCs fail. Equally, helpers passing does not mean each map main passes.
The readable per-map `zombies/_zm.csc` is distinct from that common-load CSC.
Missing-source paths must not be read from the raw-buffer directories as text.

The audit follows the map helper bodies below; the full recovered-member
inventory and hashes stay in the manifests. Character/AI registration,
createfx placement and weapon presentation helpers were screened separately
from map access logic. This is not a dependency-complete gameplay audit or
an absence proof for transport on Asylum/Nacht.

#### Per-map client mechanics and save consequences

“None extra” means no independent persistent field justified by the cited
client body. It does not waive restoration of the underlying server capacity.
All capture choices below are proposals, not implemented schema fields.

| Map / client mechanic | Observed body and file:line | Persistent capture / replay consequence |
|---|---|---|
| Asylum: traps, perk wiring, central-door wiring | C/asylum/zm_asylum_fx.csc:18–28 starts north/south trap, switch and perk/middle-door FX listeners; :31–74 spawns/deletes electric FX on events. C/asylum/zm_asylum_amb.csc:8–43 configures ambience. | None extra for sparks or sound. Perk/door/power gameplay authority remains NE; the `middle_door_open` FX listener alone does not prove traversability. No transport body established in these readable helpers; main CSC missing. |
| Ascension: lander dock indicators, trap presentation, PaP-room ambience | C/cosmodrome/zm_cosmodrome_fx.csc:216–277 consumes `L_R`/`L_G`, enumerates `centrifuge_zip_door`, `base_entry_zip_door`, `storage_zip_door`, `catwalk_zip_door`, switches FX on door models. C/cosmodrome/zm_cosmodrome_amb.csc:31–35 configures PaP-room audio. | Lander presentation is implemented, beyond UI strings. No independent red/green lamp or room-audio save. Stable lander station and useful unlock capacity remain candidates, but these four indicator groups do not prove station availability or a capture field. Server route NE. |
| Der Riese: indexed teleporter link indicators and receiver | C/factory/zm_factory_fx.csc:29–33 wires `sm_light_tp_0/1/2` to `t01/t11/t21`; :347–444 changes red to green after notifications, receiver waits `pap1`. C/factory/zm_factory_amb.csc:135–176,277–292 handles pad/power audio. | Preserve the three server pad identities and link capacity already sourced in §4, not lamp handles, flashes, PA countdown or audio phase. Receiver light is a projection, not an extra PaP unlock flag. Late initialization/event replay still needs proof. |
| Moon: portal FX and teleport aftereffect | C/moon/zm_moon_teleporter.csc:21–56 builds portal FX models; :58–128 handles FX cooldown; :130–137 applies `flare` vision after `tfx`. | None extra for local `packtime`, FX cooldown or vision. Keep server side/NML/gate context already documented; this helper is not a replacement for it. |
| Moon: excavator damage presentation and environment | C/moon/zm_moon_digger.csc:45–70 consumes `BIO`, swaps biodome model to broken and emits `sl9/sl10`; :248–303 drives three console lights. C/moon/zm_moon_amb.csc:311–381 tracks breached-zone audio packages. C/moon/zm_moon_gravity.csc:6–26 sets/clears local entity physics gravity from `newval`. | Keep server excavator identity + useful state and permanent breaches (§4). No extra console-light/audio-array state. Gravity is an actual local physics call, so do not label every client action “pure FX”; correct gravity must derive from restored environment/clientfields. Caller and snapshot behavior of this gravity helper remain NE. Never infer GSC `teleporter` and CSC console `tunnel` are identical keys without tracing. |
| Moon: quest presentation | C/moon/zm_moon_sq.csc:13–36 uses local `_dte_done` for vision handling after `dte`; :62–88 animates poison-vision dvars. | No vision-dvar or wobble save. The server reward-consumed/retained-perk state remains necessary (§4); a same-named client latch is not a server reward guard. |
| Five: normal and PaP portals | C/pentagon/zm_pentagon.csc:36 calls portal main; :314–319 registers `clientfield_pentagon_player_portalfx` as `allplayers`, with teleporter FX callback. C/pentagon/zm_pentagon_teleporter.csc:17–35 finds `pentagon_teleport_fx` and `pentagon_teleport_fx_pack`; :38–78 switches normal/PaP FX using `newval` and `level.packtime[localclientnum]`; :80–159 manages local cooldown FX/sound. | Portal implementation/presentation is established, not “NE; absence not established”. No `packtime`, local `defcon_active`, FX entity or sound-loop save: these only select presentation in this body. Capture authoritative power/floor access/DEFCON capacity from GSC (§4); no new portal-visual schema. |
| Five: mystery-box locator screens, power/thief vision | C/pentagon/zm_pentagon.csc:149–163 defines six location screen arrays/custom monitor; :198–267 selects/animates models from supplied box state and power; :129–146 changes vision/fog technique. | None extra for screen animation or vision. Underlying actual box location/power and thief schedule are separate server concerns. Do not save the current alternating TV texture as box identity. |
| Nacht: ambient/placed effects | C/prototype/zm_prototype_fx.csc:7–27 initializes createfx/precache; C/prototype/zm_prototype_amb.csc:8–46 defines room sound, music and fire loop. | None extra. No transport/access transition in these bodies; transport absence remains unproved because main CSC and dependencies are incomplete. Cabinet paid-once state remains the GSC concern E11. |
| Shi No Numa: four electric-trap presentations | C/sumpf/zm_sumpf_fx.csc:8–18 starts four named trap listeners; :86–129 spawns/deletes trap FX. | None extra for electric FX. Existing GSC zipline endpoint/direction and observed perk→slot/reveal state remain candidates; the readable CSC does not replace them. Main and ambient CSC missing: no negative transport conclusion. |
| Shangri-La: geyser rider presentation | C/temple/zm_temple_geyser.csc:8–12 registers `geyserfakestand`/`geyserfakeprone`; :21–168 applies local rumble and spawns/links/deletes fake remote rider/weapon models. | None extra for fake actors, their animations or rumble. Stable landing/unlock capacity remains the server-side target; this body does not launch the authoritative player. |
| Shangri-La: maze wall movers | C/temple/zm_temple_maze.csc:7–48 initializes a wall, :51–83 computes active/inactive destination; :86–111 assigns nearest unassigned `maze_trap_wall`; :114–129 moves it and plays impact FX. | Not safe to call this only sparks: local geometry moves. No interpolation/nearest-wall identity snapshot proposed. Safe stationary passage capacity is the candidate if gameplay depends on it; collision authority, server pairing, producer and safe normalization remain NE. Use stable identity + state only if authoritative identity is proved; otherwise label a conservative global outcome. Do not infer identity from a client nearest-distance match. |
| Shangri-La: Spikemore and slow-area audio | C/temple/zombies/_zm_weap_spikemore.csc:7–19 registers detonation/actor callbacks; :28–87 plays FX and creates spear models; :90–116 removes models after timeout/shutdown. C/temple/zm_temple_amb.csc:161–178 changes `step_sound` on `sle/sll`. | No spear/footstep-sound save. Spikemore presentation now has body evidence, beyond localization; acquisition, ammo/damage and deployed-equipment authority still NE. The sound callback does not prove movement speed. PaP/stone/water puzzle microsteps remain excluded by user scope. |
| Kino: teleporter/PaP-room camera and clock, projector | C/theater/zm_theater_teleporter.csc:6–68 starts/stops extra camera on `camera_start/stop`; :70–130 rotates clock hands from `getsystemtime`, not a saved access timer. C/theater/zm_theater_amb.csc:99–181 handles teleporter/special-room audio. C/theater/zm_theater_fx.csc:204–259 switches projector effects/reels. | None extra for camera, clock hands, audio or projector phase. Client presentation is established; ready/not-ready capability remains the user model, but its authoritative link/cooldown transitions and no-charge replay remain NE. Never use wall-clock hands as remaining PaP access time. |

Common callbacks are not universally cosmetic: the readable Nacht copy
`C/prototype/zombies/_zm.csc:603–620` forwards power to `ZPO/ZPOff` and changes
local alternate aim parameters for Deadshot. Owned perk and power restoration
must drive coherent client presentation/behavior, rather than saving effect
handles. `:258–268` waits for a snapshot then calls
`processclientfieldsasifnew()`; this is evidence of a refresh path, **not** proof
that all one-shot map notification listeners will reconstruct on resume.

Policy #165 remains capacity rather than initiating-trigger identity. Policy
#166 remains identity + useful state for distinguishable durable instances
(Factory pads, Five elevators, Moon excavators); otherwise state the conservative
global fallback and its limitation. No client FX instance, countdown animation,
TV frame, projector frame or music phase is added to the save model here.

#### Source digest anchors for the client pass

The following SHA-256 values pin cited client text. Per-member raw-buffer
identities and conversion results remain in the nine tracked manifests above.

| Source key | SHA-256 |
|---|---|
| `C/asylum/zm_asylum_amb.csc` | `3fc3936a49c78d39f776ab1dee1370d3d0a2e73c755c318f97c551a598f80029` |
| `C/asylum/zm_asylum_fx.csc` | `0a2a07bdea591bf9ae996f84a0450af0d7035b29d9db94562d9d4a15c1df43bf` |
| `C/cosmodrome/zm_cosmodrome_amb.csc` | `6a9c6491165b7b552ade6810e5d356a1512938b4b8d21ef389ee80c58e81bb9d` |
| `C/cosmodrome/zm_cosmodrome_fx.csc` | `99547a26ba1a99021106fd0dbd20b802a3ed0db9d7f5de5006db6467afb514c9` |
| `C/factory/zm_factory_amb.csc` | `ae853581cac72af9884e476f8a500c838d9a589d312cc2bbfd27d5195120992e` |
| `C/factory/zm_factory_fx.csc` | `b402ddf059e07fe6cea05681ecce076c2008c5353435684756603f561c719c61` |
| `C/moon/zm_moon_amb.csc` | `6f3748b9978f734b4766edfcb9de240a16e77071ed2a8da463e2a452826c2cef` |
| `C/moon/zm_moon_digger.csc` | `be59ad1c7470dd3f5c7bc79a1f89e74ad86012dd7d86686d3e55f1a4f199b238` |
| `C/moon/zm_moon_gravity.csc` | `3a916ff1fa9ca49d323e1e898b5173eeb119e61b8c7a831242210b62490997c4` |
| `C/moon/zm_moon_sq.csc` | `a35ee2d2e0eb5b7f0e6ad0eccf5ae0b3176845f1c94d3ce174d7a5c5a8b77dd3` |
| `C/moon/zm_moon_teleporter.csc` | `cfd2474d7159fa28887c62561dcd42c455d0d5e879ec15a3ca65940ba1dc24d6` |
| `C/pentagon/zm_pentagon.csc` | `2a5429f46d72841e7e329d1256a8acd0e4e31213b7e7d446967766f86bd01dc5` |
| `C/pentagon/zm_pentagon_teleporter.csc` | `580069a27d98470d0f329bd4829e25ec2fdb47b2f8f7da2755cb3a9112f3b006` |
| `C/prototype/zm_prototype_amb.csc` | `adb81020dc67b18cfef582ce71612e8333f5bc59bec11b98fad1e5fdbc6bd071` |
| `C/prototype/zm_prototype_fx.csc` | `45d084c7f55ceb13b3f773a96b3073a059f9a675f85e1f24fab7cb4484044ed4` |
| `C/prototype/zombies/_zm.csc` | `8fe10d7a58ad370d9eca4c978b23c54cc96bbdb9a914551c7e4bbaccc8fe8408` |
| `C/sumpf/zm_sumpf_fx.csc` | `565664e298ba07c5d583d6d987a78aacac084b9ba5d24757cf724003ed3ba7e0` |
| `C/temple/zm_temple_amb.csc` | `aeceec4646f1a36d9edc5d01010c9e7c5416d8ccc60159e976b275b9a452479e` |
| `C/temple/zm_temple_geyser.csc` | `e2395bf04e90ee811a8a87ef5f3d59dcb2043eda8a4924f7ba69b4364a0b56a3` |
| `C/temple/zm_temple_maze.csc` | `a9fef5ed731e6bc0b46bd3dcd5b2b1eebc246eecc119a92f63a7c2ec0a58ffa6` |
| `C/temple/zombies/_zm_weap_spikemore.csc` | `9d32ccd136bb3e67860ee9ac986dea20d32d84cf9d30404a283168e3e90cf4ea` |
| `C/theater/zm_theater_amb.csc` | `bd1a7714ae188addb9c585319acb4c4859835e0a2942a0af5f5faddcaefb24a6` |
| `C/theater/zm_theater_fx.csc` | `eb200117ff5b94ea616d7445b550d47b0e6acf4f522a37d8c76dcfa5e941de53` |
| `C/theater/zm_theater_teleporter.csc` | `7ff2b807f04f9eca46476fc22c6194caa4cfb617fb0d35c3b442273fb9c27f0b` |

### B.5 Mechanic families grounded in the readable bodies

Shared policy is an implementation proposal; it does not prove shared callbacks.

| Family | Source-backed members | Reusable part / isolated behavior |
|---|---|---|
| Automatic startup power | Nacht N/zm_prototype.gsc:68–70; Sumpf S/zm_sumpf.gsc:121–127 | Wait for common readiness; no invented switch field. Sumpf machine reveal remains separate. |
| One-way switch activation | Factory F/zm_factory.gsc:654–683; Five P/zm_pentagon.gsc:290–324; Moon M/zm_moon.gsc:1203–1252 | Shared readiness policy only. Factory bridge/zone links, Five portal init, Moon environment are per-map completion effects. |
| Flag-gated access | N/zm_prototype.gsc:140–147; F/zm_factory.gsc:325–339; P/zm_pentagon.gsc:181–204; S/zm_sumpf.gsc:226–241; M/zm_moon.gsc:783–815 | Common identity/open-state capture candidate; preserve each map's adjacency and non-door effects. |
| Completed link capacity | Factory F/zm_factory_teleporter.gsc:132–194,521–545 | Indexed permanent linked pads plus staged PaP gate. Kino remains NE, so a shared Kino/Factory adapter is unproved. |
| Random machine assignment | Sumpf S/zm_sumpf_perks.gsc:8–86,241–284; Moon M/zm_moon_wasteland.gsc:675–717 | Shared observed-slot policy. Sumpf links/swaps/reveals; Moon selects one of two visible A51 machines. Temple implementation remains NE. |
| Stable mover endpoint | Five P/zm_pentagon_elevators.gsc:27–50,318–384; Sumpf S/zm_sumpf_zipline.gsc:495–528 | Identity + station/endpoint policy; floor access and zipline paths are isolated implementations. No mover interpolation. |
| Paid-once / assembled capability | Nacht E11; Five P/zm_pentagon_traps.gsc:34–79,137–183 | Consumed/complete state plus player inventory; cabinet payment and trap part insertion cannot share a blind purchase replay. |
| Special-round cadence | Sumpf S/zombies/_zm_ai_dogs.gsc:310–344; Five P/zombies/_zm_ai_thief.gsc:248–278 | Shared schedule capture concept, distinct scheduler fields/callbacks. Factory dog wiring is proved, body parity NE. |
| Breach/environment and NML driver | Moon M/zm_moon_digger.gsc:13–36,310–358,595–655; M/zm_moon.gsc:691–779 | Moon-specific identity+damage state and round/transit context. No generic power bool can substitute. |
| Retained reward behavior | Moon M/zm_moon_sq.gsc:118–143,318–337 | Consumed reward and retained-perk behavior must accompany perk ownership. Producer suppression remains per map. |

### B.6 Revised work order and product boundaries

1. **Nacht source-backed pilot first.** Audit common power/door/perk dependencies
   and cabinet no-charge completion before implementing. The small access graph
   and paid-once latch are concrete (N/zm_prototype.gsc:140–147; E11); PaP,
   transport/buildable absence and complete reward coverage still need evidence.
2. **Factory next**, ahead of Kino: its switch, bridge and three indexed permanent
   links are readable (F/zm_factory.gsc:418–448,654–683;
   F/zm_factory_teleporter.gsc:521–545). Prove no-charge link/PaP completion and
   dog/mixed-round schedule before declaring the provider ready.
3. **Sumpf as assignment pilot**, resolving startup override and first-hut swap
   before coding replay (S/zm_sumpf_perks.gsc:241–284; E5). Keep zipline stable
   endpoint and dog cadence separate from machine placement.
4. **Five**, with actual trap repair, two elevator identities, DEFCON access
   window and thief cadence (P/zm_pentagon_traps.gsc:137–183;
   P/zm_pentagon_elevators.gsc:27–50; P/zm_pentagon_teleporter.gsc:841–876;
   P/zombies/_zm_ai_thief.gsc:248–278). A permanent PaP unlock is not equivalent.
5. **Asylum, Theater, Cosmodrome, Temple: conversion lane in parallel to the
   above research order, no implementation ranking from missing bodies.**
   Recover their mains before promoting alleged core-only, teleporter,
   lander or randomized-perk families. Theater may reuse the coarse link policy
   only after its body proves the necessary transitions. No cross-map deduction.
6. **Moon last** for the combined custom driver, NML context, retained reward
   and breach outcomes (M/zm_moon.gsc:691–779; M/zm_moon_sq.gsc:118–143;
   M/zm_moon_digger.gsc:310–358,595–655). Identity is available for all three
   excavators; preserve it with coarse useful state. Cadence locals need an
   explicit capture/normalization design rather than fictitious level fields.

This is a research/implementation dependency order, not device acceptance.
No full map is rejected on complexity. Generic player/door policy remains the
base; only proven map mechanics justify supplements. Restore capability, not
initiating plate/trigger identity. Keep observed identity when it distinguishes
multiple durable instances (pads, elevators, excavators).
Shangri-La PaP status and stones/water puzzle steps remain excluded by the
user's product scope, while consumed durable rewards still need protection.
No exact puzzle simulator, co-op, Grief or mid-round enemy snapshot is proposed.

### Unverified

#### B.7 Evidence gaps and acceptance boundary

- **Client follow-up:** nine recovered CSC buffers remain unreadable (table in
  §4.1). Trace server producers and late-snapshot/event behavior for lander
  indicators, Kino camera/access, Moon gravity/breach models, and Temple maze
  movers before treating those observations as a restore route. Client FX
  latches are not authoritative gameplay capture fields.
- **Four complete mains missing (superseded 2026-11-05 by dlc5.md (part C); three decompile, Asylum ASM-only for 22 exports):** Asylum, Cosmodrome, Temple, Theater. Their
  error/manifests are recorded above and in the extraction report. Keep their
  mechanic NE rows; overlay names and helpers do not fill a missing main.
- **Readable does not mean dependency-complete:** ordinary door purchase bodies,
  actual machine inventory/QR exhaustion, acquisition routes, buildable/PaP/
  transit absence, complete durable reward lists, and idempotent replay remain
  unproved where the rows say NE. Sumpf's main setting and overlay shuffle need
  an override-order audit. Factory's dog scheduler source is not present in F/.
- **Moon coarse state is not yet a replay:** OFF must not erase permanent breach,
  and blocked versus breached outcomes differ. Digger cadence is held in locals.
  Retained-perk behavior includes a watcher, not merely a saved boolean.
- **Android acceptance still entirely pending for these mechanics:** loaded
  overlays, initialization timing, no-charge/no-reward replay, collision/zone
  access, correct special-round resumption, and safe transport normalization
  require a separately planned device run. No game was launched in this task.

#### B.8 Next three concrete experiments

1. **Repair missing-main conversion offline (GSC and CSC).** *GSC part done 2026-11-05 (dlc5.md (part C)); the CSC part remains.* Include the nine
   failed CSC buffers listed in §4.1; compare their manifest offsets and first
   failing instruction with adjacent readable helpers. Then, for GSC, on the hashed Asylum buffer,
   compare the `loc_66FC` decompiler target with the successful disassembly/export
   range. On Cosmodrome/Theater/Temple, record first failing opcode/import and
   bytes from the manifests/errors, then compare a successfully decoded neighbor.
   Preserve original bytecode and tool trace; never fabricate source or derive
   missing map mechanics from another map.
2. **Prove Nacht and Factory final-state completion offline.** Follow Nacht's
   common power/door/perk calls and E11 cabinet; enumerate actual read fields
   and no-charge/no-grant completion paths. For Factory, trace pad `active`
   locals, trigger `teleport_active`, counted flags and PaP clips, then recover
   the actually referenced dog/mixed-round scheduler. Also trace Kino server camera/link notifications and Ascension `L_R/L_G`
   producers, distinguishing indicators from actual station/access state. Produce an ordered replay
   checklist with remaining NE before any mod changes.
3. **Resolve Sumpf/Five/Moon capture surfaces offline.** Trace Sumpf main versus
   E5 override and first-hut swap; trace Five repaired-piece identity, DEFCON
   window and elevator arrivals; trace Moon retained reward watcher and digger
   cadence locals/breach side effects. Trace Moon gravity clientfield registration
   and Temple maze server mover/collision pairing, including initial snapshots. Define coarse final outcomes and a later
   Android acceptance matrix (no reroll, duplicate charge/reward or restored
   intact tunnel after breach). This task authorizes no device run.

### Verification performed for this body-audit handoff

Client follow-up: recomputed nine manifest totals (186 CSC / 177 readable),
verified all 177 readable CSC source SHA-256 values against their manifests,
and checked all 33 explicit client file:line citation starts/ranges against
local source bounds. Client source digest anchors above pin the cited text.

- Read five mains and the cited helper/overlay bodies; kept missing-main rows NE.
- Checked explicit body citation paths and line bounds against local artifacts;
  source text digests below pin the read generation. This is not a gameplay test.
- Only this document and the RECON index are task outputs; no mod/deployment.
- `git diff --check` checked at handoff. No build or game test is relevant to
  these documentation-only changes, and none is claimed.

#### Source text digest anchors for this pass

Paths expand using the body citation keys above. These hashes pin generated
text, not original author source or runtime-loaded bytecode. Buffer manifests
in `research/evidence/dlc5-extraction/` remain the extraction provenance.

| Source | SHA-256 |
|---|---|
| `F/zm_factory.gsc` | `22c6e0e52246ed1d5ba4eb17a3dad619ab47b62c64531969a81b70839b08927e` |
| `F/zm_factory_teleporter.gsc` | `1b716a5764e81e7e42b92cbe64b2fe7e38ca27297fcf0a4069f6f2fbc159b1db` |
| `M/zm_moon.gsc` | `bac1b9b1c5415042b03f9cb654d22c91c4e16a7e4b4749f066a58f24220d4343` |
| `M/zm_moon_digger.gsc` | `b958e5c014f6fc99f821707612df098141b540cce6c2c4f67da7c78d2aabac91` |
| `M/zm_moon_sq.gsc` | `bd5befe0cdd5e9fdf1f09cb83e1766895b2871d65b2b11c667d5d797ec3bfa4a` |
| `M/zm_moon_sq_ctvg.gsc` | `b2eedeb13622e99e99e71d5064009553c6b3819ccf49ddedfcc80ac424c9f845` |
| `M/zm_moon_sq_sc.gsc` | `107d35049e72349dc609ca0ff91202661ea902e244fd48ecfc5354b3e91618fe` |
| `M/zm_moon_teleporter.gsc` | `5c502b004e3fc521b94c47fe23fb4b77285ea694cbe0fa8686572af77f1775f4` |
| `M/zm_moon_utility.gsc` | `9ef807a856fb3cf918a064f730c747c15f2178b973687061b999bc61ea3c2a27` |
| `M/zm_moon_wasteland.gsc` | `64ad97465458fb37791709a97a40d3b976a6e1b6f949154458e0c58ff22b834c` |
| `N/zm_prototype.gsc` | `e6d47e9986d07462cbcb49d6bb9a9b1686092ab293ff687b3f39f1218118b99b` |
| `P/zm_pentagon.gsc` | `61b65cad260b75cebb518095780d296a9979d7c061aa6dc8dd142e893d0a7130` |
| `P/zm_pentagon_elevators.gsc` | `ee995fe6bc528bfa9d8725f621c2bf66722183e7749259297e00648303416f05` |
| `P/zm_pentagon_teleporter.gsc` | `5c6e2c6ad73d506da2a14687c3d5e97e4a66d9ede237b2933b4f2e489fa5fe5a` |
| `P/zm_pentagon_traps.gsc` | `4052b6fb4bbf1631e6931265e530d5b3abcc76f51ffdf3f4e8dd3c04e9ba5614` |
| `P/zombies/_zm_ai_thief.gsc` | `1511da1b8a0750a223688c791ffff01f99710946077e0a02444557897357e058` |
| `S/zm_sumpf.gsc` | `c5ccbaab5a37b938438cad11fca7ddfd167cf43f5b9274fed0466440cc90a506` |
| `S/zm_sumpf_perks.gsc` | `72da0ec5bb9c6ce9037bf73dbea013d6c066a6f2b3e569cc5183c84695da885b` |
| `S/zm_sumpf_zipline.gsc` | `94724af0f63ac1165b1c5b4ddcb63e7a9c422d6dc95a6a000027d1a5e665982c` |
| `S/zombies/_zm_ai_dogs.gsc` | `d609f637be14b0238e493e62f39323e4e0bc0170e871545e61f81df5e67d24b2` |

## Part C: DLC5 re-extraction: device parity and the four resisting mains


Research date: 2026-11-05. Owner: owl, task 59d9f0b8-5252-43f1-9155-fa32e165fa8e.
**All four formerly unreadable main GSCs are now readable at bytecode level;
Temple, Theater and Cosmodrome decompile completely, Asylum is fully
disassembled and 48/70 decompiled.** This report supersedes the "four mains
missing" status of [dlc5.md](dlc5.md) §D.4,
[dlc5.md](dlc5.md#part-e-dlc5-main-script-decompiler-comparison) and [dlc5.md](dlc5.md#part-f-graywolf-portable-cli-pilot-on-dlc5),
not their recovered buffers or tool identities. No mod code, test, deployment,
game launch or tool installation was made. The device was only read (`adb shell
sha256sum`, `adb pull` of two logs into `/tmp`).

Labels: **PROVED** = read in bytes/bodies/logs cited here; **DEDUCTION** = follows
from proved facts but was not itself observed; **HYPOTHESIS** = to be tested.
All bytecode is the T6 **PC** v6 format (`80 47 53 43 0d 0a 00 06`) carried by
the DLC5 package; nothing here is AArch64 engine code.

### Evidence roots

- `E/` = tracked [evidence/dlc5-reextraction/](evidence/dlc5-reextraction/):
  recipes (`xref.py`, `validate_xref.py`, `sortexports.py`,
  `relocate_includes.py`, `subset.py`, `cover.py`, plus the failed-route
  recipes `isolate.py`, `prefix.py`, `tailfix.py`), `results.json` (input and
  output SHA-256), device/PC hash lists and validation logs.
- `A/` = ignored `artifacts/dlc5/reextraction/`: recovered sources
  (`source/`), assemblies (`assembly/`), header-transformed analysis copies
  (`analysis-copies/`), per-export xref tables (`zm_*.xref.json/.txt`), device
  logs (`device/`), and `sha256.txt`.
- Inputs: the main buffers already carved by the extraction route,
  `artifacts/dlc5/extraction-probe/maps/zm_<map>-verified/maps/mp/zm_<map>.gsc`
  (digests in `E/results.json`; they equal
  [evidence/dlc5-decompiler/identities.json](evidence/dlc5-decompiler/identities.json)).
- Tool: the installed, unchanged gsc-tool 1.6.2.364
  (`0b6ea1d2…7bf2`). Python 3 standard library only.

### C.1 Device versus PC package

**PROVED — byte identity.** `adb shell sha256sum` over
`/sdcard/Emu/pluto_t6_full_game/usermaps/*/*` (9 × `<map>.ff`, `en_<map>.ff`,
`<map>.ipak`, `mods.iwd`) and `mods/DLC5/{mod_load.ff, mod_patch.ff,
mod_load.ipak, mods.iwd, mod.json}`: 41 files. The same 41 relative paths under
`<REQUIEM_DLC5>/` hash identically (`E/device-vs-pc.sha256.txt`,
`diff` empty). Every byte analysed by the earlier passes is therefore the byte
the Android port loads. Sizes and mtimes (2026-09-15) also match.
Example: `zm_asylum.ff` = `a602d1bd…2cee` on both.

Consequence (**PROVED**): there is no "Android version" of these FFs that could
carry more readable scripts. The PC-versus-Android cross-check of the five
readable mains (task item 3) is settled by this identity: **no difference**, so
no difference touching power, perks, PaP or box.

**PROVED — loose overlays.** `scripts/zm/zm_<map>/` on the device holds
`zzz_protoround.gsc` (`517a5703…`) and `zzz_zm_roundfix.gsc` (`ba316606…`) for all
nine maps, identical to the PC copies. The PC package additionally has
`reviveIconFIX.gsc` (`8cd42f8d…`, 1,469 bytes) in each of the nine folders; the
device has none (`E/device-overlay-scripts.sha256.txt` versus
`E/pc-overlay-scripts.sha256.txt`). Its string table (`monitorlaststand`,
`entering_last_stand`, `corpse_revive_icon`, `waypoint_revive`, `newhudelem`)
shows a last-stand HUD helper, not a power/perk/box mechanic. Why it is absent
from the device is not established.

**PROVED — shared mod FFs.** The OAT listings already retained under
`artifacts/dlc5/shared-scripts/logs/` read both shared FFs to the end (exit 0):
`mod_load.ff` = 399 assets, one script (`clientscripts/mp/zombies/_zm_utility.csc`);
`mod_patch.ff` = 1,111 assets (364 image, 303 xanim, 214 material, 59 xmodel,
53 fx, 16 weapon, …), **zero scripts**. No map script lives in either.

**PROVED — the port loads DLC5.** The device `t6requiem_log.txt` (pulled
2026-11-05) records `[content] zone 'mod_load' from C:\t6zm\mods\DLC5\mod_load.ff`
(line 1685) and `mods/DLC5/mods.iwd: 17 files` (line 252). The device
`mods/DLC5/games_mp.log` (`afd5e9d8…`, 9,129,800 bytes) contains `InitGame`
lines with `fs_game\mods/DLC5` for `zm_prototype`, `zm_theater`, `zm_pentagon`,
`zm_asylum`, `zm_factory`, `zm_cosmodrome`, `zm_moon`: those maps reached
`InitGame` on Android. The log holds only join/exit lines, no script output, so
it proves nothing about mechanics.

**PROVED — common server scripts are not in the DLC5 package.** None of the 585
carved map buffers nor the two shared FFs contains `_zm_game_module.gsc`,
`_zm_perks.gsc` or `_zm_magicbox.gsc` (per-map manifests in
`research/evidence/dlc5-extraction/zm_*.manifest.json`). **DEDUCTION:** the
DLC5 maps call the base game's common scripts. For power, the stock
`patch_zm` body `_zm_game_module.gsc::turn_power_on_and_open_doors`
(`artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/zombies/_zm_game_module.gsc:119–138`,
`9c851be7…`) does `flag_set("power_on")`, `setclientfield("zombie_power_on", 1)`
and notifies electric doors. That this exact body runs under the Android
guest is not independently proven here.

### C.2 New carving and conversion routes on the four mains

Previous status, one line each: OAT asset loader rejects all nine primary FFs
(unchanged, not retried); ACTS 3.3.0 rejects the VM header (not retried);
current gsc-tool source and `--t6fixup` give the same errors (not retried);
GrayWolf reads the same 35 Asylum buffers byte-for-byte (not retried).

#### C.2.1 Header-table cross-reference (no instruction decoding)

`E/xref.py` parses the T6 PC v6 header (offsets at 0x08–0x2c, counts at
0x30–0x3e), the include table, every string fixup (`u16 string, u8 count,
u8 type, u32 refs[]`) and every import (`u16 name, u16 namespace, u16 refs,
u8 params, u8 flags, u32 refs[]`), and attributes each reference to the export
whose `[start, next start)` range holds it. It asserts exact table adjacency
(string table ends at the fixup table, imports end at the animtree table).
All eight mains parse with every bound satisfied.

Validation (**PROVED**), `E/validate-readable-mains.txt`: on the four mains
that already decompiled (Factory, Moon, Pentagon, Sumpf), 7,571 of 7,589
attributed strings/calls occur inside the decompiled body of the export they
were attributed to. All 18 misses are compiler `foreach` temporaries
(`_k<n>`/`_a<n>`), which the decompiler renders as `foreach`. The xref tables
are therefore a reliable per-function skeleton even without a decompiler.

#### C.2.2 Root causes of the four failures

**PROVED — porter binary patches.** Temple and Theater export tables are **not
sorted by bytecode offset** (3 and 4 inversions); the other seven mains have
zero inversions and their last table entry is the highest offset. The
out-of-order entries are functions appended by the porter, with the originals
renamed `*_orig`:

- Temple `include_weapons` (source line 1089) adds `spikemore_zm` then calls
  `include_weapons_orig`; `custom_add_weapons` (1095) registers the Spikemore
  purchase/callback then calls `custom_add_weapons_orig`.
- Theater `include_weapons` (657) adds `tesla_gun_upgraded_zm`;
  `offhand_weapon_overrride` (663) registers `bowie_knife_zm` and calls
  `offhand_weapon_overrride_orig`. The appended names sit after the fixup
  offset (`zm_theater.gsc` bytes 0x5472–0x553f).

Theater also has its 32-entry **include table inside the pre-code string pool**
(header include offset 0x20c6 < cseg 0x2146); the eight other mains place it
after the fixup table. Cosmodrome and Asylum have neither anomaly.

Temple's reported `import reference not found at index 5A03` lies in the six
inter-function bytes after `_rand_perk_index` (`0x59d0..0x5a08`), not inside a
decoded instruction: **PROVED** by the xref ranges and the bytes
`02 01 42 32 00 00 00 00` at 0x5a00.

#### C.2.3 Trials and results

Every transformation below writes an **analysis copy**; instruction bytes,
strings and imports are never changed. Results in `E/results.json`.

| # | Trial (recipe) | Target | Result |
|---|---|---|---|
| T1 | Single-export isolation, cseg cut at next export (`isolate.py`) | Asylum control | Fails on 11/70 disasm, 57/70 decomp: cutting a function alone makes gsc-tool decode its tail bytes. Rejected as a framing |
| T2 | Single-export isolation, original cseg size (`ISOLATE_CSEG=keep`) | Asylum control | Decodes linearly past the function into later tails (`332F`, `3447`, …). Rejected |
| T3 | Iterative zeroing of failing tail bytes (`tailfix.py`) | Temple | 10 bytes in 5 tails, then fails at 0x681E (end of cseg). Rejected: patches bytes, superseded by T4 |
| T4 | **Sort export table** (`sortexports.py`) | Temple | **disasm ok, decomp ok**, 61/61 functions; ASM function order = sorted exports |
| T4 | same | Theater | still `map::at` |
| T4 | same | Cosmodrome, Asylum | no entry moved; errors unchanged |
| T5 | Header-count probes: includes, animtrees, strings, imports set to 0 | Theater | `map::at` persists in all four; every single export alone also fails → global, not code |
| T6 | **Relocate include table** to end of file, vacated bytes zeroed (`relocate_includes.py`) on the sorted copy | Theater | **disasm ok, decomp ok**, 32/32 functions; includes identical as a set |
| T7 | Prefix bisection (`prefix.py`) | Cosmodrome | k ≤ 62 succeed (apart from tail-cut false failures), k ≥ 63 fail: export #63 `gamemode_callback_setup` (0x5c78–0x5cd4) is the boundary |
| T8 | **Export ranges** `[0,62) [62,63) [63,69)` with cseg cut (`subset.py`) | Cosmodrome | **all three disasm and decomp ok**: 69/69 functions |
| T9 | Recursive range cover (`cover.py`) | Asylum | decomp ok for `[0,35) [52,56) [61,70)` = 48/70; exports 35–51 and 56–60 crash the decompiler (rc −11 or `stack isn't empty`) in every range. The full disassembly (pre-existing) covers all 70 |
| T10 | Animtree count 0 | Theater | `map::at` persists (animtree is not the cause; one anim ref `o_zombie_theatre_curtain` at 0x27f0 in `curtain_anim_init`) |

Output validation (**PROVED**, `E/validate-recovered-mains.txt`): Temple
1,583/1,591, Theater 954/954, Cosmodrome 1,442/1,451, Asylum (decompiled part)
1,240/1,242 xref items occur in the body of the right function; the misses are
`foreach` temporaries and two `devgui_cmd` strings with escaped newlines.

Why sorting and relocation fix gsc-tool is a **DEDUCTION** from the results:
gsc-tool 1.6.2 appears to assume offset-ordered exports and a string pool free
of binary tables. Its source was not re-read in this task.

#### C.2.4 Artifacts produced (ignored, `A/`)

| File | SHA-256 |
|---|---|
| `source/zm_temple.gsc` (1,100 lines) | `a624d8c02ee29c1d3df469529477f70b3d18161f0070d34a8f9083e2373494da` |
| `source/zm_theater.gsc` (667 lines) | `17e0bce647e750c20dc1f4d4c3a7da482a9a288257ce0ff73c6d613f4970128f` |
| `source/zm_cosmodrome.gsc` (3 ranges merged) | `2d1f1165043e1c95e19ed64f036820ea80e62678e96fe65f68afafba3d8ee2d6` |
| `source/zm_asylum.partial.gsc` (48/70) | `0756e65da90ed353c774022e746cf208c6cbc6a96a7ba45b65d99ff4d899ca01` |
| `assembly/zm_asylum.gscasm` (70/70, pre-existing output) | `2afa0e28d779d93c236f1299cd4dd07db9670c7565c8ec5720e38befafd495d1` |
| `assembly/zm_temple.gscasm` | `6e0fdcb07e1a848a8f01c0e47facf9bcf4912face30a7f8f733392a2b2f418c2` |
| `assembly/zm_theater.gscasm` | `4408d3c1fafa3654b89edf8c23162db225341bf9a2de706b386963435fb14fc1` |
| `analysis-copies/zm_temple.sorted.gsc` | `d4466482e1e362a8f9ec9a340c142e432d1a9ae20919d02490fdfe303a34dcbb` |
| `analysis-copies/zm_theater.sorted-reloc.gsc` | `eb672dbc81d8a598f5be5cdb2f7f860c672e5437a0c78ad6a90b80a44ff0af55` |

Cosmodrome range assemblies and every xref table are listed in `A/sha256.txt`
and `E/results.json`. The decompiled text is decompiler output, not original
source; it carries no gameplay observation.

#### C.2.5 Reproduction (repository root)

```bash
P=artifacts/dlc5/extraction-probe/maps; E=research/evidence/dlc5-reextraction
T=~/.local/share/t6-savequit/tools/gsc/gsc-tool; W=<SCRATCH>/dlc5-reext
for m in asylum cosmodrome temple theater factory moon pentagon sumpf; do
  python3 -I $E/xref.py $P/zm_$m-verified/maps/mp/zm_$m.gsc artifacts/dlc5/reextraction/zm_$m.xref.json
done
for m in temple theater cosmodrome asylum; do mkdir -p $W/sorted/$m
  python3 -I $E/sortexports.py $P/zm_$m-verified/maps/mp/zm_$m.gsc $W/sorted/$m/zm_$m.gsc; done
(cd $W/sorted/temple && $T -m decomp -g t6 -s pc zm_temple.gsc)
mkdir -p $W/theater-reloc
python3 -I $E/relocate_includes.py $W/sorted/theater/zm_theater.gsc $W/theater-reloc/zm_theater.gsc
(cd $W/theater-reloc && $T -m decomp -g t6 -s pc zm_theater.gsc)
for r in "0 62" "62 63" "63 69"; do set -- ${=r}   # zsh; plain $r in bash
  python3 -I $E/subset.py $W/sorted/cosmodrome/zm_cosmodrome.gsc $T $W/sub/cosmo-$1 $1 $2; done
python3 -I $E/cover.py $W/sorted/asylum/zm_asylum.gsc $T $W/cover/asylum $W/final/zm_asylum.gsc
```

### C.3 What the recovered mains establish for save/quit replay

Line numbers refer to the `A/source/` files above, ASM lines to
`A/assembly/zm_asylum.gscasm`. "NEW" = not established in
[dlc5.md](dlc5.md#part-b-dlc5-mechanics-inventory-from-recovered-bodies) before this task. Some helpers below
(`zm_temple_power.gsc`, `zm_theater_teleporter.gsc`,
`zm_cosmodrome_pack_a_punch.gsc`, `zm_cosmodrome_lander.gsc`) were already
decompiled by the extraction pass but not used by the inventory; their facts
are NEW to the inventory, not new extractions. Helper paths are under
`artifacts/dlc5/extraction-probe/maps/zm_<map>-verified/source/maps/mp/`.

#### Verrückt (zm_asylum) — from ASM + xref

- **Power — PROVED, NEW.** `master_electric_switch` (ASM 3403+): waits
  `trigger` on `use_master_switch` (3480), calls common
  `turn_power_on_and_open_doors` (3498), notifies level `switch_flipped`
  (3501), `flag_set("electric_switch_used")` (3582), later notifies
  `sleight_on`, `revive_on`, `doubletap_on`, `juggernog_on` (3704–3725). A
  `zombie_cheat ≥ 3` devblock skips the wait. Zone `west2→west_downstairs` is
  gated by `power_on` (`asylum_zone_init`, xref +0x04). Capture = one bit
  (`power_on`); `electric_switch_used` is a map-side companion flag.
- **Perks — PROVED, NEW.** `main` sets `zombiemode_using_{revive, doubletap,
  juggernaut, sleightofhand, additionalprimaryweapon}_perk = 1` (ASM 37+);
  fixed machines, each powered by its own wire thread
  (`electric_current_*_machine`). `delete_mule_kick_clip` deletes the clip of the
  `specialty_additionalprimaryweapon` vending. **PROVED** by the xref: the 70
  exports never reference `zm_perk_machine`, and the only `zombie_vending`
  use is that clip deletion, so the main contains no perk-placement draw.
- **PaP — PROVED absence in main, DEDUCTION for the map.** No
  `zombiemode_using_pack_a_punch` (nor any `pack` string) is referenced by the
  main; absence from helpers/common defaults is not proved.
- **Box — PROVED, NEW.** `magic_box_limit_location_init` (threaded from
  `intro_screen`) seeds `level.open_chest_location` with `opened_chest`,
  `start_chest` and adds `magic_box_south` / `magic_box_bathroom` /
  `magic_box_hallway` when door flags `magic_box_south`, `south_access_1`,
  `north_door1`, `north_upstairs_blocker`, `south_upstairs_blocker` are set
  (`waitfor_flag_open_chest_location`). Box legality depends on doors: restore
  doors before the chest.
- **Special rounds / buildables — PROVED absence in main.** No dog or
  buildable reference in the main xref. Dependency-wide absence not proved.

#### Ascension (zm_cosmodrome) — complete source

- **Power — PROVED, NEW.** `electric_switch` (539–549): `use_elec_switch`
  trigger → common power. `wait_for_power` (551–573): `flag_wait("power_on")`,
  `flag_set("lander_power")`, notifies `revive_on`, `juggernog_on`,
  `sleight_on`, `divetonuke_on`, `marathon_on`, `Pack_A_Punch_on`.
  **DEDUCTION:** replaying `power_on` re-runs this listener and sets
  `lander_power` without a separate field.
- **Perks — PROVED, NEW.** `zombiemode_using_{divetonuke, marathon, revive,
  juggernaut, sleightofhand, additionalprimaryweapon}_perk` and
  `pack_a_punch`/`reusing_pack_a_punch` (49–56); `level.max_perks = 5` (112).
  No doubletap flag and no `doubletap_on` notify in the main.
- **PaP — PROVED, NEW.** `zm_cosmodrome_pack_a_punch.gsc:28–45`: waits
  `lander_a_used`, `lander_b_used`, `lander_c_used` (set in
  `zm_cosmodrome_lander.gsc:366–383`), then `launch_complete` (set by
  `rocket_liftoff`, 192, or `rocket_monitor_for_damage`, 259), then
  `pack_a_punch_open_door` (73–86) sets `rocket_group` and opens the rocket-room
  doors. Coarse capture: the three lander flags + `launch_complete`. A dvar
  `rocket_test` shortcut sets the three flags (30–35).
- **Box — PROVED, NEW.** `random_pandora_box_start = 0` (98);
  `magic_box_override` (471–491) forces the first chest to move after
  `chest_min_move_usage = players.size` accesses (solo: after the first use).
  Capture the current `chest_index`, never re-run the override on resume
  (**DEDUCTION**).
- **Power cells — PROVED, NEW.** `powercell_dropoff` (528–537) increments
  `level.packbattery` and shows `pack_battery_0<n>`: a counted quest state.
- **Special rounds — PROVED.** Monkey rounds via `level.next_monkey_round`
  (devgui 842–881) and `flag("monkey_round")` (166). Scheduler body not in main.

#### Shangri-La (zm_temple) — complete source

- **Power — PROVED, NEW** (inventory said "two-switch model needs source
  confirmation"). `zm_temple_power.gsc:9–100` (`6381565c…`): two triggers set
  `left_switch_pulled` / `right_switch_pulled`, models set `*_done`;
  `wait_for_power` waits both `*_done` then calls common power; `on_power_on`
  waits `power_on`, back-fills both `*_pulled` flags, connects paths and deletes
  `temple_power_door` blockers. **DEDUCTION:** one `power_on` bit is
  sufficient capture; setting it drives both switches through `on_power_on`.
- **Perks — PROVED, NEW.** Eight perk flags + PaP/reusing (99–108);
  `level.max_perks = 4` (124). **Random distribution:**
  `init_random_perk_machines` (626–677), called at main line 88 right after
  `_load::main` (87) and before `_zm::init` (127), rewrites
  `script_noteworthy`, `targetname` and `model` of every `zm_perk_machine`
  struct lacking a preset `script_noteworthy`, choosing among six perks (jugg,
  marathon, deadshot, sleight, doubletap, PhD) under each struct's
  `script_parameters` allow-list. Quick Revive is outside the draw
  (`setup_solo_revive_hack`, 824–836, and `solo_revive_expire_func`).
  **DEDUCTION:** capture = struct origin → perk mapping; replay must re-apply
  it before `_zm::init` spawns machines. Whether a loose `scripts/zm` script
  can run in that window is a **HYPOTHESIS** (see Unverified).
- **PaP / puzzle — scope.** `init_pack_a_punch` threaded at 154; excluded by
  user scope (no exact PaP/puzzle replay).
- **Box — PROVED.** `random_pandora_box_start = 1` (61); helper
  `zm_temple_magic_box.gsc` (`2e6bf1fa…`).

#### Kino der Toten (zm_theater) — complete source

- **Power — PROVED, NEW.** `electric_switch` (422–431): `use_elec_switch` →
  common power. `wait_for_power` (433–460): `flag_wait("power_on")`, flips
  `elec_switch`, `teleporter_init()`, notifies `revive_on`, `juggernog_on`,
  `sleight_on`, `doubletap_on`, `Pack_A_Punch_on`, starts quad waves. Zones
  `theater_zone↔foyer2/stage` gated by `power_on` (482–483).
- **Perks — PROVED, NEW.** Five fixed perk flags + PaP/reusing (55–61); PaP
  models swapped `zombie_vending_packapunch(_on)` (113–114). No random
  placement in main.
- **Teleporter — PROVED, NEW: three states.** `zm_theater_teleporter.gsc`
  (`b1c6202b…`): `teleporter_init` (15–63) inits `teleporter_linked`,
  `core_linked`; `teleport_link_think` (110–131) sets `core_linked` on use of
  `trigger_teleport_pad_0`; `teleport_pad_think` (150–175) sets
  `teleporter_linked` on the pad and swaps link cables; `teleport_core_think`
  (65–108) teleports, shows `ZOMBIE_TELEPORT_COOLDOWN`, waits 90 s, then clears
  both flags. States: *unlinked* / *core linked* / *linked (ready)*; the
  90-second cooldown always ends in *unlinked*. This matches the user's
  "3 états, au pire prêt à TP ou pas". `teleport_pad_hide_use` waits
  `power_on` before the pad accepts use (133–148).
- **Box — PROVED.** `random_pandora_box_start = 1` (82);
  `zm_theater_magic_box.gsc:14` lists nine locations (`start_chest`,
  `foyer_chest`, `crematorium_chest`, `alleyway_chest`, `control_chest`,
  `stage_chest`, `dressing_chest`, `dining_chest`, `theater_chest`).
- **Special rounds — PROVED.** Dog rounds enabled (81, 112); quad special round
  flag `special_quad_round` (399, 560–570).

#### Buildables (all four)

**PROVED absence in the four mains** (no buildable registration or
`buildable` string in the xref tables). Ascension power cells and Five-style
trap pieces are quest/repair states, not BO2 buildables. Dependency-wide
absence remains unproved.

### C.4 Verdict for the four mains

- **Asylum:** new facts established (power chain, fixed perks, door-gated
  box). Decompilation of 22 exports remains blocked by gsc-tool crashes; the
  full ASM is readable and suffices for the replay-relevant functions.
- **Cosmodrome:** complete source; the failure was a gsc-tool framing issue
  around export #63 `gamemode_callback_setup`, avoided by range splitting.
- **Temple:** complete source; failure caused by the porter's unsorted export
  table.
- **Theater:** complete source; failure caused by the unsorted export table and
  the include table placed in the string pool.

The "four mains" route is **no longer parked**. What stays impossible here:
OAT asset-graph loading of the nine primary FFs (unchanged), and gsc-tool
decompilation of Asylum exports 35–51 and 56–60 (read them as ASM).

### Unverified

- The Android guest runs the base game's common `_zm_game_module`,
  `_zm_perks` and `_zm_magicbox`, with the stock PC bodies cited above.
- A loose `scripts/zm` script can rewrite Shangri-La perk structs between map
  `main` line 88 and `_zm::init`; otherwise the random layout must be restored
  on spawned machines.
- Replaying `power_on` alone is idempotent and complete on Kino, Ascension and
  Shangri-La (listeners exist, no double-charge or double FX side effects).
- Asylum PaP absence beyond the main; buildable absence beyond the mains.

Next three concrete experiments:

1. **Shangri-La perk timing (offline, then Android).** Read stock `_zm::init`
   / `_zm_perks` to locate where `zm_perk_machine` structs become entities,
   then check RECON's loose-script entry timing (`main` versus `init` of
   `scripts/zm`) against main line 88. Output: the earliest hook that can set
   the captured mapping, or proof that only post-spawn swapping is possible.
2. **Kino / Ascension capability replay checklist (offline).** From the
   sources above, write the ordered flag sequence for Kino (`power_on` →
   `core_linked` → `teleporter_linked`, cable visibility) and Ascension
   (`power_on`, the three lander flags, `launch_complete`, `rocket_group`,
   chest index), listing each listener's side effects (charges, VO, FX,
   cooldown) that must not fire twice.
3. **Android power probe on one map (planned device run).** On Kino, from a
   fresh game, set `power_on` through the common helper from a probe script at
   round 1 and log via dvars: `flag("power_on")`, machine on-models, PaP model,
   pad hint string. Confirms the common-script deduction and the idempotence
   assumption under the port before any adapter is written.

## Part D: DLC5 primary fastfile script recovery


Research date: 2026-11-04. **Extraction unblocked; decompilation remains partial.**
This report supersedes the extraction-blocked status in
[dlc5.md](dlc5.md#part-b-dlc5-mechanics-inventory-from-recovered-bodies), not its unverified mechanics or replay
claims. No mod, deployment, game run, input patch or native patch was made.

The retained route decodes the normal OAT T6 PC XChunks, then copies complete
ScriptParseTree buffers using independently matching size/name fields. It
avoids the failing asset deserializer without disabling its bounds checks.
Nacht's main map script is complete and readable: 12,404 bytes, 21 exports,
349 source lines. After this pilot passed, the same recipe recovered 585
script buffers across nine maps; 568 decompile and 569 disassemble. **The
other eight do not all become readable without additional work**: four main
map GSCs still fail decompilation. No engine/platform parity is claimed.

### Evidence and tool identity

`A/` = ignored `artifacts/dlc5/extraction-probe/` in this repository.
`E/` = tracked `research/evidence/dlc5-extraction/`.
`R/` = read-only `<REQUIEM_DLC5>/`.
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

### D.1 Header comparison before alternative extraction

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

### D.2 Remaining OAT options and sound-bank containers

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

### D.3 Retained route and the Ghidra boundary

The route below succeeds before a port-parser analysis is needed. Therefore
Ghidra, the stipulated **last resort**, was not run. No REA Evidence ID or
native parser finding is invented. In particular, the port's accepted
versions, alignment and pointer-block interpretation remain unverified.
The historical `<APK>/` extraction is absent on this run;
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

#### Exact reproduction, from repository root

```bash
A=artifacts/dlc5/extraction-probe
R=<REQUIEM_DLC5>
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

### D.4 Nacht pilot and extension results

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

### Unverified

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

## Part E: DLC5 main-script decompiler comparison


Date: 2026-11-04. Scope: copied T6-v6 GSC buffers from the Android DLC5
package, not native aarch64 engine code or a PC runtime parity test.
This follows [dlc5.md](dlc5.md#part-d-dlc5-primary-fastfile-script-recovery) and
[dlc5.md](dlc5.md#part-f-graywolf-portable-cli-pilot-on-dlc5). No game files were changed or deployed.

### Inputs and retained evidence

Working root `E=<SCRATCH>/dlc5-decompiler`. Input copies come from
`artifacts/dlc5/extraction-probe/maps/<directory>/maps/mp/zm_<map>.gsc`:
`zm_asylum`, `zm_cosmodrome`, `zm_temple-verified`, `zm_theater-verified`.
All four start with `80 47 53 43 0d 0a 00 06`.
Exact sizes and SHA-256 values are recorded in
[evidence/dlc5-decompiler/identities.json](evidence/dlc5-decompiler/identities.json).
Asylum is 38,984 bytes. The original Downloads package was not written.
Logs are retained under `research/evidence/dlc5-decompiler/`; downloaded tools,
source checkouts and generated files are disposable under `E`.

### ACTS 3.3.0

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
  WINEPREFIX=<SCRATCH>/graywolf/wineprefix WINEDEBUG=-all timeout 30s \
    wine "$E/acts/acts/bin/acts.exe" --noUpdater -N gscd -g -a -H \
    -o Z:<SCRATCH>/dlc5-decompiler/acts-output \
    "Z:<SCRATCH>/dlc5-decompiler/input/zm_$n.gsc" \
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

### gsc-tool baseline

Reproduced all four failures with the installed, unchanged
`~/.local/share/t6-savequit/tools/gsc/gsc-tool` (1.6.2.364):

```bash
mkdir -p "$E/baseline"
cd "$E/baseline"
for n in asylum cosmodrome temple theater; do
  ~/.local/share/t6-savequit/tools/gsc/gsc-tool \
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

### Current gsc-tool source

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

### Inventory consequence

These four complete mains remain unreachable through the tested decompilation
routes: ACTS 3.3.0, installed gsc-tool 1.6.2.364, and current gsc-tool at the
pinned commit, both normal and fixup mode. This is a bounded negative result,
not a claim that decompilation can never work. No new mechanic body was
recovered, so `dlc5.md` (part B) and its NE rows are unchanged. Existing
readable helpers and raw export tables remain usable. Extraction is not
reopened by these tool failures. No mod, deployment or gameplay acceptance
was performed. No REA native session was used: the evidence is direct CLI
execution on copied script buffers.

### Unverified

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

## Part F: GrayWolf portable CLI pilot on DLC5


2026-11-04. Owner: owl, task 144b5c19-2a12-4fb7-a44e-1a02a70d8833.
**Asylum fastfile reading succeeds under Wine; no unreadable main becomes source.**
The bounded pilot tested one copied fastfile, not all four maps. No mod code,
deployment or engine change was made.

### Identity and evidence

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

### Protocol and exact commands

Download and unpack under `<SCRATCH>/graywolf/`; no installer, additional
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
mkdir -p <SCRATCH>/graywolf/input <SCRATCH>/graywolf/output
cp <REQUIEM_DLC5>/usermaps/zm_asylum/zm_asylum.ff \
  <SCRATCH>/graywolf/input/zm_asylum.ff
# Same wrapper was used for --help and t6 --help (45s and 30s deadlines).
timeout -k 3s 55s bwrap --unshare-net --unshare-pid --die-with-parent \
  --ro-bind / / --tmpfs /tmp --dir <SCRATCH> \
  --bind <SCRATCH>/graywolf <SCRATCH>/graywolf \
  --ro-bind <SCRATCH>/graywolf/input <SCRATCH>/graywolf/input \
  --proc /proc --dev /dev --chdir <SCRATCH>/graywolf/portable \
  --unsetenv DISPLAY --unsetenv WAYLAND_DISPLAY \
  --setenv HOME <SCRATCH>/graywolf/home \
  --setenv WINEPREFIX <SCRATCH>/graywolf/wineprefix \
  --setenv GRAYWOLF_NO_UPDATE 1 \
  wine GrayWolf.exe --type script --decompile \
  --out 'Z:\tmp\opencode\graywolf\output' \
  t6 'Z:\tmp\opencode\graywolf\input\zm_asylum.ff' \
  > <SCRATCH>/graywolf/asylum.txt 2>&1
```

Copied FF SHA-256:
`a602d1bd091111180d1b2da616fefc5c74413695d138eedef712c67826ec2cee`,
matching the existing inventory. Nothing was written beside the source FF.
The process namespace and deadline bound Wine subprocess lifetime.

### Observed result

Extraction exit: **0**, completed in approximately 2.1 seconds. Wine stderr
is retained in `E/asylum.txt`. GrayWolf's substantive report is `E/export.log`:

```text
zm_asylum script: 35 seen, 35 written, 4 references
export end: 1/1 zones read to their end, 35 files written, 0 failures
```

The output directory `<SCRATCH>/graywolf/output/bo2/scripts/` contains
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

### Effect on the four mains

- Asylum: a second reader now demonstrably traverses its FF to the end and
  recovers the same 35 buffers. Its main source remains unavailable; this
  experiment does not resolve the previously recorded `loc_66FC` failure.
- Cosmodrome, Temple, Theater: not run in this one-file pilot. No readability
  change is established for any of them.

This separates fastfile reading from bytecode decompilation. GrayWolf provides
an alternative reader for Asylum, but this trial adds no new script bytes or
readable main. Android gameplay and engine parser parity were not tested.

### Unverified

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

## Part G: DLC5 map identity: static decision and Android acceptance plan


2026-11-01. Owner: task `1a87a692-cb31-4b22-905d-97f2931ba95e`.
Scope: the owned **mobile DLC5 overlay**, not PC x86 execution and not a
native Android aarch64 loader decompilation. No game launch, adb mutation,
code fix, or installation was performed for this task.

### Decision for SPEC §2 / §7.2

Retain `tolower(mapname)` as the **candidate** asset key for this particular
DLC5 package. Its nine authored identities are fixed strings, not session IDs.
All nine satisfy `[a-z0-9_]{1,64}` and none collide with the seven stock BO2
base-zone names inventoried in `stock-maps.md` (part A). No evidence here establishes
that the current implementation is wrong. **Do not close §7.2 as runtime
accepted:** static content does not demonstrate what the port's native loader
actually writes to `mapname` on two launches, or when the integration first
caches that value. Run the three experiments below before accepting it.

The mod folder `dlc5` alone is unsuitable: it is shared by all nine maps.
`level.script` is not independently established as a better identity by this
package inspection. A directory basename is the package's authored identity;
it is not by itself evidence of a runtime dvar value.

### Evidence

Root `R=<REQUIEM_DLC5>`. The committed manifest
[evidence/map-key-dlcs.json](evidence/map-key-dlcs.json) records relative input
paths, sizes and SHA-256 digests, source ZIP-member digests, and the exact
stock/DLC5 name intersection. No extracted game scripts are committed.

For **every** row, `R/usermaps/<key>/` contains `<key>.ff` and
`en_<key>.ff`, and `R/scripts/zm/<key>/zzz_protoround.gsc` exists:

| Authored asset / usermap basename | Base zone filename |
|---|---|
| `zm_asylum` | `zm_asylum.ff` |
| `zm_cosmodrome` | `zm_cosmodrome.ff` |
| `zm_factory` | `zm_factory.ff` |
| `zm_moon` | `zm_moon.ff` |
| `zm_pentagon` | `zm_pentagon.ff` |
| `zm_prototype` | `zm_prototype.ff` |
| `zm_sumpf` | `zm_sumpf.ff` |
| `zm_temple` | `zm_temple.ff` |
| `zm_theater` | `zm_theater.ff` |

This is how the **overlay names its zone files**; an internal zone header name
or the runtime loader's selected zone is not inferred from a filename.
Stock comparison: `zm_transit`, `zm_transit_dr`, `zm_nuked`, `zm_highrise`,
`zm_prison`, `zm_buried`, `zm_tomb` (`stock-maps.md` (part A), Fastfile inventory).
The exact set intersection is empty. This says nothing about arbitrary third
party packages reusing a name, nor stock sublocations sharing a base zone.

All nine loose `zzz_protoround.gsc` files have SHA-256
`517a5703a6b58d9cc81bc2a128775f10ce58e373cc113472e8fe90dfd0b2e1a6`.
Their header starts `80 47 53 43 0d 0a 00 06` (compiled T6 bytecode).
Decompiling the Theater copy with gsc-tool 1.6.2.364 gives `init()` reading
`m = getdvar("mapname")`, returning unless `m` matches one of exactly the
nine keys above, then assigning `level.initial_round_wait_func`.
In the generated output, the read is line 11, guard line 13, assignment line 16.
This is executable mobile-supplied content expecting those exact dvar values,
not a proof that the expectation is met in every session.

Important correction to RECON §2.7's blanket bytecode description:
`R/mods/dlc5/mods.iwd!scripts/zm/zzz_protoround.gsc` is **712 bytes of source
text**, SHA-256 `e668ba53216c17f490bf4d2838f6935edd1fd11dac81ac7ecc30803fcb502632`.
Its `init()` lines 5–9 use the same nine-name guard. The archive's
`zzz_protonames.gsc`, `main()` lines 3–5, separately tests `mapname` against
`zm_prototype` and `zm_factory`. This does not show those source ZIP members
execute on Android; the compiled loose copy is the relevant mobile witness.
The mod metadata says `Zombies Declassified BETA 2`, version `2.0`.

Reproduce read-only inspection (run compiler tools from an ignored lab folder
because gsc-tool emits `decompiled/` relative to its working directory):

```sh
R=<REQUIEM_DLC5>
mkdir -p artifacts/map-key-dlcs/repro
(cd artifacts/map-key-dlcs/repro && \
  ~/.local/share/t6-savequit/tools/gsc/gsc-tool \
  -m decomp -g t6 -s pc "$R/scripts/zm/zm_theater/zzz_protoround.gsc")
unzip -p "$R/mods/dlc5/mods.iwd" scripts/zm/zzz_protoround.gsc
sha256sum "$R"/scripts/zm/*/zzz_protoround.gsc
~/.local/share/t6-savequit/tools/oat/Unlinker --list \
  "$R/usermaps/zm_theater/zm_theater.ff"
```

The final command was attempted with OAT 0.34.0 and **exited 1**:
`Zone referenced offset 17422 of block T6::XFILE_BLOCK_DELAY_PHYSICAL which
is larger than its size 0`. No internal zone/script inventory was recovered.
Attempting to decompile the source ZIP members also exited 1 (unsupported
script format); reading their text, rather than treating them as bytecode,
resolved that inspection error. No loader behavior is inferred from either error.

### Unverified

- Equality of `mapname`, `level.script` and the authored basename at integration
  initialization, after player connection, after returning to the frontend,
  and after killing/restarting the Android process.
- Internal fastfile zone name and native loader assignment; mount/override
  order between the shared mod and usermap content.
- Namespaces for other mods, revisions replacing content under the same basename,
  and stock modes/submaps sharing one base map. The observed disjoint sets are
  not a universal content identity scheme.
- The current `map_key()` returns cached `level.sq_runtime.map` first
  (`mod/_savequit_integration.gsc`, `map_key()`). Its early cached value must
  also be measured; checking only a later dvar is insufficient.

### Next three experiments: exact adb procedure, in order

These are a **future isolated solo test plan**, not commands executed here.
Use the phone/package/root already documented in `resume.md` (part G):
`com.t6requiem.bo2arm`, root `/sdcard/Emu/pluto_t6_full_game`.
Do not use `PrintLine`. Use GSC `logprint`, whose Android log destination was
measured in that report. Back up the profile before launching (the engine may
flush it). Retain screenshots of the selected map and full logs, not just grep
matches. Record APK/version, enabled mods and overlay hashes with the results.

Shared preparation, performed once for experiment 1: in an isolated test
installation of the current compiled Save & Quit tree, build a uniquely named
`zzz_sq_mapkey_probe.gsc` using the existing build toolchain. Its `init()`
logs immediately, after `getplayers().size > 0`, and five seconds later.
Each line must start `SQMAPKEY|` and contain phase, raw `getdvar("mapname")`,
`level.script` or `<undefined>`, `level.sq_runtime.map` or `<undefined>`,
`scripts\zm\_savequit_integration::map_key()`, and `getdvar("fs_game")`.
This is a diagnostic requirement for the future probe, not an existing file
claimed to be in this task. Compile it before deploying; an absent probe or
absent marker is a failed experiment, never evidence of an empty map key.

Create the future diagnostic as `build/map-key-probe/input/zzz_sq_mapkey_probe.gsc`
with this source (the integration dependency must already be installed):

```c
main() {}
init()
{
    sample( "init" );
    while ( !getplayers().size ) wait 0.05;
    sample( "players" );
    wait 5;
    sample( "late" );
}
sample( phase )
{
    script = "<undefined>";
    cached = "<undefined>";
    if ( isdefined( level.script ) ) script = level.script;
    if ( isdefined( level.sq_runtime ) )
        if ( isdefined( level.sq_runtime.map ) ) cached = level.sq_runtime.map;
    key = scripts\zm\_savequit_integration::map_key();
    logprint( "SQMAPKEY|" + phase + "|mapname=" + getdvar( "mapname" )
        + "|script=" + script + "|cached=" + cached + "|key=" + key
        + "|fs_game=" + getdvar( "fs_game" ) + "\n" );
}
```

Compile from the lab directory, then copy the compiler output to the exact
push source used below. This diagnostic recipe has not been built or run in
this research-only task; compilation failure must be resolved before testing.

```sh
(cd build/map-key-probe && \
  ~/.local/share/t6-savequit/tools/gsc/gsc-tool \
  -m comp -g t6 -s pc -w ../../mod input/zzz_sq_mapkey_probe.gsc)
cp build/map-key-probe/compiled/t6/zzz_sq_mapkey_probe.gsc build/map-key-probe/zzz_sq_mapkey_probe.gsc
```

```sh
mkdir -p artifacts/map-key-dlcs/adb
adb get-state
adb shell dumpsys package com.t6requiem.bo2arm > artifacts/map-key-dlcs/adb/package.txt
adb pull /sdcard/Emu/pluto_t6_full_game/players artifacts/map-key-dlcs/adb/players-before
adb shell test ! -e /sdcard/Emu/pluto_t6_full_game/scripts/zm/zzz_sq_mapkey_probe.gsc
# Only after that absence check succeeds and the diagnostic has been built:
adb push build/map-key-probe/zzz_sq_mapkey_probe.gsc /sdcard/Emu/pluto_t6_full_game/scripts/zm/zzz_sq_mapkey_probe.gsc
```

1. **First DLC5 launch, timing and actual zone name.** Enable DLC5 in the
   launcher, select the entry backed by `zm_theater`, host solo, wait for all
   three phase markers. Menu selection is manual: no measured Theater tap
   coordinates exist in this report. Start/capture commands:

   ```sh
   adb shell am start -n com.t6requiem.bo2arm/org.wiiucoop.bo2android.MenuActivity
   # Select Theater and host; then:
   adb shell screencap -p /sdcard/sq-mapkey-1.png
   adb pull /sdcard/sq-mapkey-1.png artifacts/map-key-dlcs/adb/1.png
   adb pull /sdcard/Emu/pluto_t6_full_game/mods/dlc5/games_mp.log artifacts/map-key-dlcs/adb/1-games.log
   adb pull /sdcard/Emu/pluto_t6_full_game/t6requiem_log.txt artifacts/map-key-dlcs/adb/1-port.log
   rg 'SQMAPKEY\||zm_theater|zone' artifacts/map-key-dlcs/adb/1-*.log
   ```

   Expected: raw mapname and computed/cached key are `zm_theater` at the
   integration phase and remain so; record `level.script` rather than assuming
   its equality. The port log must identify the loaded Theater zone/path; if
   it omits zone names, that part remains open and requires loader tracing.
   A missing `games_mp.log` means locate/record the actual active-mod log path
   first; do not switch to unsafe developer printing.

2. **Cold relaunch of the same DLC5 map.** Quit normally, then fully stop the
   app and relaunch. Keep DLC5 enabled and select exactly the same map/mode.

   ```sh
   adb shell am force-stop com.t6requiem.bo2arm
   adb shell am start -n com.t6requiem.bo2arm/org.wiiucoop.bo2android.MenuActivity
   # Select the same Theater entry and host; wait for three new markers:
   adb pull /sdcard/Emu/pluto_t6_full_game/mods/dlc5/games_mp.log artifacts/map-key-dlcs/adb/2-games.log
   adb pull /sdcard/Emu/pluto_t6_full_game/t6requiem_log.txt artifacts/map-key-dlcs/adb/2-port.log
   rg 'SQMAPKEY\||zm_theater|zone' artifacts/map-key-dlcs/adb/2-*.log
   ```

   Expected: the **new session's** three markers reproduce experiment 1's
   `zm_theater` raw/computed/cached key, with the same loaded zone. Logs may
   append: distinguish sessions by their game-start boundaries; old markers
   do not count. A divergent early cache is a failure even if the late dvar
   becomes correct.

3. **Stock/DLC5 separation and return.** Quit; disable DLC5, launch stock
   TranZit solo, collect logs; quit, enable DLC5, launch Theater again.
   Keep the same profile and global probe throughout.

   ```sh
   adb shell am force-stop com.t6requiem.bo2arm
   adb shell am start -n com.t6requiem.bo2arm/org.wiiucoop.bo2android.MenuActivity
   # Disable DLC5, host stock TranZit, wait for markers:
   adb pull /sdcard/Emu/pluto_t6_full_game/games_mp.log artifacts/map-key-dlcs/adb/3-stock-games.log
   adb pull /sdcard/Emu/pluto_t6_full_game/t6requiem_log.txt artifacts/map-key-dlcs/adb/3-stock-port.log
   adb shell am force-stop com.t6requiem.bo2arm
   adb shell am start -n com.t6requiem.bo2arm/org.wiiucoop.bo2android.MenuActivity
   # Enable DLC5, host Theater again, wait for markers:
   adb pull /sdcard/Emu/pluto_t6_full_game/mods/dlc5/games_mp.log artifacts/map-key-dlcs/adb/3-dlc-games.log
   adb pull /sdcard/Emu/pluto_t6_full_game/t6requiem_log.txt artifacts/map-key-dlcs/adb/3-dlc-port.log
   rg 'SQMAPKEY\||zm_transit|zm_theater|zone' artifacts/map-key-dlcs/adb/3-*.log
   ```

   Expected: stock `zm_transit`, returned DLC5 `zm_theater`, distinct keys and
   matching zone paths, no stale cache. The stock log path is a test candidate;
   if absent, locate the actual log as in experiment 1. Repeat this ordered
   three-experiment matrix for the other eight authored DLC5 identities before
   claiming catalogue-wide runtime coverage.

After testing, force-stop the app and remove only the uniquely added probe:
`adb shell rm /sdcard/Emu/pluto_t6_full_game/scripts/zm/zzz_sq_mapkey_probe.gsc`.
Keep the profile backup and compare changes before any selective restoration;
never overwrite the user's intervening settings wholesale.

### Conditional correction and estimate

No production fix is justified by the static result. If the experiments show
an early stale/empty key, change integration initialization to resolve and
validate identity at the proven map-ready seam, before slot lookup, then freeze
it for that match. Budget **0.5–1 engineering day** including offline timing
fixtures and rerunning the three Android cases. This is a planning estimate,
not measured implementation time.

If two different loaded assets actually share a key, use an explicit stable
content namespace plus asset identifier provided by a verified loader surface
or a small shipped per-map identity manifest. Validate both before save lookup;
do not substitute `fs_game` alone (one mod contains nine maps), a display title,
or a session-dependent path. Budget **1–2 engineering days** for resolver,
fail-loud ambiguity checks, schema/index compatibility policy and offline tests,
plus **one device test day** for the nine-map matrix. Existing ambiguous saves
must be refused unless a migration can uniquely identify their content. If the
port exposes no verified discriminator, that is a blocker to research first;
the estimate excludes native loader research/patching. No such collision or
native blocker was demonstrated here.

## Part H: Custom (DLC5 port) maps and the generic save path


Research date: 2026-11-05. Owner: orchestrator (no task id yet).
Status: **static audit only. No device run, no launch-identity measurement, no
replay claim.**

Scope: the nine DLC5 port maps installed on the Android device under
`usermaps/` (see `research/dlc5.md` (part B) for provenance), audited against
the **generic core path** delivered by the step 4/5 registry work
(`mod/_savequit_generic.gsc`, `mod/_savequit_registry.gsc`). The question is
narrow: does anything in these maps' own scripts make the generic path refuse
or misread a save, the way Die Rise's stock PaP marker, unbuilt buildable stubs
and spawn perks did?

### Method

Grep over the recovered bodies in `artifacts/dlc5/extraction-probe/`, which hold
five complete map mains (Nacht/prototype, Factory, Moon, Pentagon, Sumpf) and
partial bodies for the other four (Asylum, Cosmodrome, Temple, Theater):

```
grep -n "setperk|buildables_built|buildable_stubs|use_female_animations|
         lethal_grenade_player_init|register_equipment_for_level|
         include_equipment_for_level" <main>.gsc
grep -rl "set_player_is_female" maps/*-verified nacht-final
```

### Result: no stock-baseline grant found in any of the nine maps

- **No `setperk` at spawn** in any of the five complete mains (0 occurrences).
  Contrast with Die Rise, whose main `setperk`s `specialty_fastmantle` and whose
  character setup grants `specialty_gpsjammer`. The character-perk exclusion
  added to the shared core therefore has no local trigger here, but it is not
  what protects these maps.
- **No `set_player_is_female`** anywhere in the nine map trees, so the
  `specialty_gpsjammer` path is not exercised.
- **No `buildables_built` and no `buildable_stubs`** in any of the nine map
  trees: these maps do not use the T6 buildable framework, so the
  `strip_stock`/`state "none"` class of refusal cannot trigger either.
- Spawn lethals are the stock `level.zombie_lethal_grenade_player_init =
  "frag_grenade_zm"` (Factory:310, Moon:1136, Pentagon:795, Sumpf:315); Moon
  additionally registers `equip_gasmask_zm` and `equip_hacker_zm`
  (Moon:1145-1146). These are stock registries, which the generic path reads
  live, so equipment validation is expected to accept them.

### What this does NOT establish

1. **Launch identity on a usermap.** `_savequit_integration::live_launch()`
   requires `ui_gametype` **and** `ui_zm_mapstartlocation` to be defined.
   Nothing here shows the port sets `ui_zm_mapstartlocation` when loading a
   `usermaps/<name>` package. If it is empty, `launch_identity()` returns
   undefined, the capture fails with `capture: launch identity unavailable`, and
   **no custom map can save at all** — a single-point failure that no amount of
   generic-replay work fixes. This is the first thing to measure on device
   (identity probe, `tools/probe/android-map-identity`).
2. **Runtime behaviour of these ports.** Their mains are T6-mode bytecode but
   the package is a PC port of cancelled DLC5; Android execution parity is not
   established anywhere in this repository.
3. **Replay consequences per map** (box, PaP, quest state). The generic path
   does not replay those: it names them as omissions. **Power is the exception**
   since 2026-11-05: the core captures the `power_on` flag and, when the save says
   ON and the live flag is OFF, calls the stock
   `_zm_game_module::turn_power_on_and_open_doors()` once (named
   `power-generic-flag:<asset>`, plus `power-visual-not-replayed:<asset>`).

### Consequence for acceptance

If (1) holds, the cheapest custom-map acceptance is:

1. launch one of the five maps whose main is fully recovered (Factory is the
   simplest: no special equipment, no buildables);
2. let round 1 start, save with the usual gesture, quit, resume;
3. expected: player state replayed, `map-extension-absent:<asset>` named, power
   re-observed live, and — if the save says ON while the live flag is OFF — the
   stock power primitive called once and named `power-generic-flag:<asset>` plus
   `power-visual-not-replayed:<asset>`. Everything else map-owned is listed as
   retained; outside the player and that named power call, no mutation.

If (1) fails, the identity rule must be widened before any custom map can be
save-enabled, and that is a code change with its own review — not a doc fix.

### Android measurement: `zm_factory`, 2026-11-05

Probe `tools/probe/android-map-identity`, gate armed, run token
`20261105T155854452905Z`, device SM-F971B, app `com.t6requiem.bo2arm`, root
`/sdcard/Emu/pluto_t6_full_game`. One usermap launch (`zm_factory`, DLC5 port),
played to round 1 then quit. Two snapshots written (init and
`sq_mi_round_done = "1"`, `sq_mi_ticks = "43"`), identical on every field:

```
sq_mi_init_mapname      = "zm_factory"     sq_mi_round_mapname      = "zm_factory"
sq_mi_init_ui_gametype  = "zclassic"       sq_mi_round_ui_gametype  = "zclassic"
sq_mi_init_location     = "factory"        sq_mi_round_location     = "factory"
sq_mi_init_level_mode   = "zclassic"       sq_mi_round_level_mode   = "zclassic"
sq_mi_init_script       = "zm_factory"     sq_mi_round_script       = "zm_factory"
sq_mi_init_group        = ""               sq_mi_round_group        = ""
```

**The blocking unknown is resolved:** `ui_zm_mapstartlocation` is set to
`factory` for a usermap, so `live_launch()` produces a complete identity
`(zm_factory, zclassic, factory)` and the generic path can capture and store.
The identity is also distinct from every stock tuple, so no registry row can
capture it by accident.

Two further observations from the same run:

- The port loads the loose mod scripts on a usermap as well:
  `[mods] loaded C:\t6zm\scripts\zm\main.gsc as scripts/zm/main (main yes, init yes)`
  and the whole `_savequit_*` set (`main no, init no`). The DLC5 mod ships no
  `scripts/` directory (fastfiles, sound and `mod.json` only), so the two mods
  do not compete for the entry point.
- `sq_mi_round_done = "1"` proves the stock round machinery reaches its first
  `end_of_round` on this port, which is the hook the save prompt uses.

Not established here: an actual capture, write and resume on the usermap
(nothing was saved during this run), and any replay consequence per map.

### Acceptance protocol for a custom map

1. Launch the usermap, play one round.
2. At the round boundary use the usual save gesture, quit.
3. Relaunch, choose RESUME.
4. Expected: player state replayed, `map-extension-absent:<asset>` named among
   the omissions, power re-observed live (on/off/unknown) with the best-effort ON
   restore named `power-generic-flag:<asset>` and `power-visual-not-replayed:<asset>`.
   `power` no longer appears in `retained`; the other map-owned payloads still do
   (`buildables`, `deployed`, `craftables`, `position`), and only `wonder_quest` is
   carried forward into the next save. No mutation outside the player plus that
   named power call.
