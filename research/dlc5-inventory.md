# DLC5 mechanics inventory from recovered bodies

Research date: 2026-11-04. **Body audit complete for this pass; mechanics/replay coverage remains partial.**

This revision supersedes the earlier extraction-only mechanics tables and work
order in this file. Sections 1–3 preserve the historical extraction evidence.
Section 4.1 adds the clientscript audit and supersedes client-mechanic
unknowns where explicitly cited. Sections 4–8 distinguish observed script
behavior from proposed coarse capture
and replay. No replay API or Android acceptance is certified by this audit.

Extraction follow-up: [dlc5-extraction.md](dlc5-extraction.md) supersedes the
blocked-extraction status and source-recovery experiments below. The original
OAT trials are retained as historical evidence; their errors still reproduce.
This report supersedes no existing report. It extends the filename/identity
survey in [map-key-dlcs.md](map-key-dlcs.md), not the engine notes.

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

## Extraction follow-up: which inventory rows can now be investigated

The reproducible route, exact commands, hashes and conversion failures are in
[dlc5-extraction.md](dlc5-extraction.md). Its `E/results.json` and per-map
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

## Re-extraction follow-up (2026-11-05)

[dlc5-reextraction.md](dlc5-reextraction.md) supersedes the "four complete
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

## 1. Evidence roots and reproduction

All paths beginning `A/` mean
`/home/elo/github/t6-zm-savequit/artifacts/dlc5/` (ignored, not redistributed).
`R/` means `/home/elo/Downloads/Requiem_DLC5/` (read only).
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
  --unlinker /home/elo/.local/share/t6-savequit/tools/oat/Unlinker \
  --gsc-tool /home/elo/.local/share/t6-savequit/tools/gsc/gsc-tool \
  --output artifacts/dlc5 \
  /home/elo/Downloads/Requiem_DLC5/usermaps/*/zm_*.ff \
  /home/elo/Downloads/Requiem_DLC5/mods/dlc5/*.ff
```

Exit 1. `A/manifest.json` retains all eleven input hashes and listing results;
`A/logs/<zone>.list.txt` retains exact argv and errors. The pipeline lists all
inputs first and aborts before extraction if any listing fails. Thus its lack
of `raw/` output does **not** mean the common FFs contain no scripts.

Direct extraction with the requested wrapper was then attempted for each of
the nine primary FFs. Every call exited 1 with the same map-specific error as
its listing (`A/logs/<map>.extract.txt`). Reproduce the extraction boundary:

```bash
R=/home/elo/Downloads/Requiem_DLC5
U=/home/elo/.local/share/t6-savequit/tools/oat/Unlinker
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
  --gsc-tool /home/elo/.local/share/t6-savequit/tools/gsc/gsc-tool \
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
r = Path('/home/elo/Downloads/Requiem_DLC5')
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
[map-key-dlcs.md](map-key-dlcs.md) documents one loose-bytecode witness.

`A/input-hashes.json` records all 20 FFs before/after the direct-extraction
phase: all unchanged. `A/iwd-manifest.json` records ten IWD hashes.
`A/extracted-hashes.json` records 178 extracted text/resource hashes.
Keep the input packages and these ledgers together for reproducibility.
For a rerun of `gsc_sources.py`, choose a fresh output directory: it refuses
existing output. The wrapper resource extraction can be reproduced in another
fresh artifact root by changing only output paths.

### Primary FF identities and exact extraction failures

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

## 2. Map names established from extracted resources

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

## 3. Source observations useful for the inventory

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

### Digest anchors for cited extracted resources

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

## 4. Per-map inventory and smallest proposed state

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

### Body citation keys and interpretation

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

#### zm_asylum: Verruckt

**Superseded 2026-11-05:** main now recovered, see [dlc5-reextraction.md §3](dlc5-reextraction.md#3-what-the-recovered-mains-establish-for-save-quit-replay). Historical status: Complete main GSC remains unavailable: decompilation fails at missing `loc_66FC`; assembly succeeds. The source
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

#### zm_cosmodrome: Ascension

**Superseded 2026-11-05:** main now recovered, see [dlc5-reextraction.md §3](dlc5-reextraction.md#3-what-the-recovered-mains-establish-for-save-quit-replay). Historical status: Complete main GSC remains unavailable: both conversions fail with bad instruction size. The source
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

#### zm_factory: Der Riese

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

#### zm_moon: Moon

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

#### zm_pentagon: Five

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

#### zm_prototype: Nacht der Untoten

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

#### zm_sumpf: Shi No Numa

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

#### zm_temple: Shangri-La

**Superseded 2026-11-05:** main now recovered, see [dlc5-reextraction.md §3](dlc5-reextraction.md#3-what-the-recovered-mains-establish-for-save-quit-replay). Historical status: Complete main GSC remains unavailable: decompilation fails on import index `5A03`. The source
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

#### zm_theater: Kino der Toten

**Superseded 2026-11-05:** main now recovered, see [dlc5-reextraction.md §3](dlc5-reextraction.md#3-what-the-recovered-mains-establish-for-save-quit-replay). Historical status: Complete main GSC remains unavailable: decompilation fails with `map::at`. The source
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

## 4.1 Clientscript audit (2026-11-04)

This pass owns this inventory and its RECON index entry. It audits recovered
DLC5 package scripts, **T6/PC bytecode**, not Android AArch64 engine execution.
No REA binary operation was needed: the existing gsc-tool decompiled bodies
and conversion manifests provide the evidence. No new extraction or runtime
execution was performed. A client consumer proves implemented presentation;
it does not by itself prove the server producer or gameplay reachability.

### Availability and reproducible source boundary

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

### Per-map client mechanics and save consequences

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

### Source digest anchors for the client pass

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

## 5. Mechanic families grounded in the readable bodies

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

## 6. Revised work order and product boundaries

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

## Unverified

### 7. Evidence gaps and acceptance boundary

- **Client follow-up:** nine recovered CSC buffers remain unreadable (table in
  §4.1). Trace server producers and late-snapshot/event behavior for lander
  indicators, Kino camera/access, Moon gravity/breach models, and Temple maze
  movers before treating those observations as a restore route. Client FX
  latches are not authoritative gameplay capture fields.
- **Four complete mains missing (superseded 2026-11-05 by dlc5-reextraction.md; three decompile, Asylum ASM-only for 22 exports):** Asylum, Cosmodrome, Temple, Theater. Their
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

### 8. Next three concrete experiments

1. **Repair missing-main conversion offline (GSC and CSC).** *GSC part done 2026-11-05 (dlc5-reextraction.md); the CSC part remains.* Include the nine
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

## Verification performed for this body-audit handoff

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

### Source text digest anchors for this pass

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
