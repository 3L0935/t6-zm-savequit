# DLC5 mechanics inventory: extraction boundary and adapter candidates

Research date: 2026-11-04. **Partial mechanics inventory; bytecode extraction now works, decompilation is partial.**

Extraction follow-up: [dlc5-extraction.md](dlc5-extraction.md) supersedes the
blocked-extraction status and source-recovery experiments below. The original
OAT trials are retained as historical evidence; their errors still reproduce.
This report supersedes no existing report. It extends the filename/identity
survey in [map-key-dlcs.md](map-key-dlcs.md), not the engine notes.

The nine player-facing names are established from extracted package resources.
The nine primary map FFs still cannot be listed/extracted by the installed
OAT asset loader. The follow-up bypasses that loader using the pinned OAT
outer codec and bounded script-buffer recovery: 585 buffers recovered, 568
decompiled, including the complete Nacht main GSC. No complete map-mechanic
inventory or proven replay route is claimed. Tables below explicitly retain
the missing categories instead of substituting knowledge of retail BO1 for this port's implementation.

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
  Their map-mechanic rows can now be audited from bodies, but this extraction
  task has not read those bodies to certify any row or restore API.
- **Asylum, Cosmodrome, Temple, Theater:** raw main buffers and export tables
  are recovered, but complete main source is still absent. Asylum main
  disassembly succeeds; the other three fail that stage too. Helper sources
  are available individually according to the manifests. Rows requiring a
  missing main/helper body stay NE; no absence or callback is inferred.

The old “recover all sources first” experiment is now split into fixing the
remaining gsc-tool conversions and auditing the available bodies. No Android
execution, map acceptance or integration work follows from these offline results.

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

## Unverified

### 4. Per-map inventory and smallest proposed state

**Non vérifié / not established:** primary map bodies remain unavailable.
The following are adapter design candidates, not recovered engine fields.
`NE` means **not established**, including whether a mechanic exists, is absent,
or can be replayed. `Candidate` means there is an overlay/UI witness, but no
complete replay implementation has been inspected. No row is rated proven
replayable. The requested binary yes/no answer would be misleading here.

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
  Exact flags/reward lists for these nine map bodies are NE; saving perks alone
  cannot establish that future rewards will not be offered twice.

These proposals do not change the save schema. Every `NE` requires recovering
the relevant body before implementation, not guessing a field name.

#### zm_asylum: Verruckt

| Mechanic | Smallest state to capture | Replay mechanism to investigate | Replay status / evidence |
|---|---|---|---|
| Power | Observed on/off, if a switch exists | Initialization + activation callback | NE; no body recovered |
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

| Mechanic | Smallest state to capture | Replay mechanism to investigate | Replay status / evidence |
|---|---|---|---|
| Power | Observed on/off | Activation callback | NE |
| Buildables | Only completed/inventory states actually present | Completion callback | NE |
| Wonder weapons | Player core + unique acquisition guard if required | Weapon grant | Candidate E2 for Mark II; full list NE |
| PaP / launch | Durable access/launch completed bit, if body confirms | Launch completion/access callback | NE; launch UI L:112–113 only |
| Doors / passages | Geometry | Open callbacks and zone unlocks | NE |
| Perks / cap >4 | Owned perks, machine state, reward-consumed flags | Grant + reward suppression | NE; special enemy/reward schedule unknown |
| Special equipment / traps | Player core; reset transient centrifuge to safe idle if allowed | Equipment initialization / trap-safe state | E12 identifies trap entity lookups only; NE |
| Landers / transit | Visited/unlocked stations and last stable endpoint | Docked endpoint restore | NE; lander UI witnesses only |
| Position / spawn | Spawn outside rotating trap/moving platform | Safe anchor | NE |
| Round / counters | Round core including any special-round cadence | Gate + map schedule | E1/E15 reveal intended overrides; NE |
| One-shot secrets | Consumed durable rewards only | Prevent regrant; skip puzzle microsteps | NE |

#### zm_factory: Der Riese

| Mechanic | Smallest state to capture | Replay mechanism to investigate | Replay status / evidence |
|---|---|---|---|
| Power | Observed on/off | Activation callback | NE |
| Buildables | Only if present | Completion/inventory callbacks | NE; absence not established |
| Wonder weapons | Player core + unique reward flag if any | Weapon grant | E2; L:226–227 names DG-2 but does not bind its acquisition to this map; NE |
| PaP / access | Unlocked bit after required links, per user scope | Unlock after links | NE; no linking body |
| Doors / passages | Geometry | Open callback + zones | NE |
| Perks / cap >4 | Owned perks, machine states, reward flags | Grant + reward suppression | NE |
| Special equipment | Player core | Equipment setup | NE |
| Teleporters | Three coarse link states, then durable linked/on, per user scope | Map linking completion callbacks; normalize in-flight use | E10 locates voice helper only; full route NE |
| Position / spawn | Stable pad/safe zone, not mid-teleport | Spawn after link restoration | NE |
| Round / counters | Round core + special-round cadence if any | Gate + scheduler | E1 only; NE |
| One-shot secrets | Consumed rewards, not puzzle animation | Disable consumed reward hooks | NE |

The “Kino ×3, then ON” simplification is the user's recorded scope decision,
not a deduction from the voice helper. Do not implement three timers from E10.

#### zm_moon: Moon

| Mechanic | Smallest state to capture | Replay mechanism to investigate | Replay status / evidence |
|---|---|---|---|
| Power / environment | Power, plus durable decompressed/broken area state if body requires it | Activation + environment completion callbacks | NE; power alone not established as sufficient |
| Buildables | Only if present | Completion/inventory route | NE |
| Wonder weapons | Player core, correct weapon variant | Weapon grant/equipment setup | E2; wave/zap UI L:253–254,271–272 only; NE |
| PaP / access | Durable access/endpoint state, if required | Access/transport initialization | NE |
| Doors / excavators | Geometry; per excavator OFF / approaching / path broken (user scope) | Stop/start or finish cut callback; preserve broken path | L:193–194 witnesses hack prompt; state fields/callbacks NE |
| Perks / machines / cap >4 | Owned perks, observed A51 machine assignment, consumed rewards | Restore assignment before activating machines | E7 restores model/power signals only; alternation and reward cap NE |
| Special equipment | Hacker possession or allow recollection per user scope; environment-safe loadout | Equipment init; normalize hack animation to ordinary hacker | E6 reveals slots/variants; recollection body and suit safety NE |
| Teleporter / A51 transit | Stable side and durable unlocks; safe endpoint | Map transport callback/anchor | E8 reads teleporter_used; E7 identifies A51 machine targets; replay NE |
| Position / spawn | Safe endpoint consistent with pressure/gravity | Restore environment first, then player | NE; no safe-anchor proof |
| Round / counters | Actual round and special cadence, separate from displayed HUD | Gate + real scheduler | E8 is display logic, not a scheduler; NE |
| One-shot secrets | Consumed durable rewards | Suppress regrant, no exact puzzle restore | NE |

The three excavator states and recoverable hacker are user constraints, not
source-verified state machines. Do not add an exact excavator animation model.

#### zm_pentagon: Five

| Mechanic | Smallest state to capture | Replay mechanism to investigate | Replay status / evidence |
|---|---|---|---|
| Power | Observed on/off | Activation callback | NE |
| Buildables | Completed/inventory if present | Map completion | NE |
| Wonder weapons | Player core; stolen weapon ownership if a thief mechanism is confirmed | Grant + unique-state guard | E2 only; theft implementation/list NE |
| PaP / DEFCON | Coarse stable access state and one-use access consumed status if required | Switch/access completion callback | E9 references no_pack_room_spawning; DEFCON implementation NE |
| Doors / passages | Geometry | Open callbacks + zones | NE |
| Perks / cap >4 | Owned perks, machine/reward flags | Grant + suppression | NE |
| Special equipment / traps | Player core; transient trap reset only if harmless | Equipment/trap idle initialization | I/zm_pentagon/zzz_zm_pentagontrap.gsc:24–43 changes burning-player latch only; no trap inventory proved |
| Elevators / teleporters | Stable elevator floor and endpoint/unlocks | Park elevator; restore destination/spawn gating | E9 links elevator spawning flags to spawn locations; mover/teleporter replay NE |
| Position / spawn | Floor/zone + safe anchor outside moving elevator | Restore access flags before enabling relevant spawns | Candidate E9; safe player placement NE |
| Round / counters | Round core + special cadence if any | Gate + special scheduler | E1 only; NE |
| One-shot secrets | Consumed durable rewards | Guard reward hooks | NE |

#### zm_prototype: Nacht der Untoten

| Mechanic | Smallest state to capture | Replay mechanism to investigate | Replay status / evidence |
|---|---|---|---|
| Power | Observed state only if feature exists | Activation callback | NE; do not assume “no switch” from retail memory |
| Buildables | Completed/inventory if present | Completion route | NE |
| Wonder weapons | Player core; any unique acquisition flag | Grant | Candidate E2 for Mark II; others NE |
| PaP / access | Only if present | Access callback | NE; absence not established |
| Doors / cabinet | Geometry + cabinet has_been_used_once | Open final cabinet doors; restore used latch without charging/granting again | E11 exposes purchase body; separate replay entry NE |
| Perks / machines / cap >4 | Owned perks + any machine/reward state | Grant + suppression | NE; port may differ from original map |
| Special equipment | Player core | Equipment setup | NE |
| Teleporters / transit | Endpoint/unlock only if present | Stable endpoint | NE; absence not established |
| Position / spawn | Spawn | Safe traversable anchor | NE |
| Round / counters | Round core | Gate after E1 | NE |
| One-shot secrets | Consumed rewards; cabinet paid-once tracked separately | Suppress duplicate reward/charge | Cabinet latch E11, other rewards NE |

E11 is a concrete reason to avoid treating this port as unchanged retail Nacht:
the source includes a persistent paid-first-use cabinet latch and weapon override.

#### zm_sumpf: Shi No Numa

| Mechanic | Smallest state to capture | Replay mechanism to investigate | Replay status / evidence |
|---|---|---|---|
| Power | Actual machine/power readiness | Activation callback | NE; machine model `_on` gate E5 does not prove global power semantics |
| Buildables | Only if present | Completion/inventory route | NE |
| Wonder weapons | Player core + unique acquisition flags if present | Grant | E2 only; full list NE |
| PaP / access | Only if present | Access callback | NE; absence not established |
| Doors / huts | Geometry + durable hut unlocks | Door + hut callbacks before reveal | E14 target groups; E5:85–88,188–212 names hut/door flags; full callbacks NE |
| Perks / distribution / cap >4 | Observed perk-to-machine location mapping, reveals, QR position and exhausted uses, owned perks, rewards | Apply captured mapping before reveal; restore QR cache + relevant latches | E5 exposes mapping/reveal bookkeeping; no proven mapping replay helper; NE |
| Special equipment / traps | Player core, trap stable state only if present | Equipment/trap init | NE |
| Transits | Stable endpoint if present | Endpoint restore | NE; absence not established |
| Position / spawn | Spawn, hut-consistent zone | Restore hut unlocks then player | NE |
| Round / counters | Round core + special cadence if any | Gate + scheduler | E1 only; NE |
| One-shot secrets | Consumed durable rewards | Suppress reward hooks; do not replay reveal rewards blindly | NE |

Do **not** call `randomize_vending_machines` to restore a saved distribution:
E5 shows it is a randomization call, not restoration of a captured assignment.
Do not restore the cosmetic light latch as a substitute for machine state.

#### zm_temple: Shangri-La

| Mechanic | Smallest state to capture | Replay mechanism to investigate | Replay status / evidence |
|---|---|---|---|
| Power | Coarse activation state (two-switch domain model needs source confirmation) | Activation completion callbacks | NE |
| Buildables | Only if present | Completion/inventory route | NE |
| Wonder weapons | Player core + unique acquisition flag if present | Grant | E2 only; full list NE |
| PaP status / puzzle steps | Deliberately omitted by user scope | No exact PaP/puzzle replay proposed | Out of requested model; any safe normalization still NE |
| Doors / passages | Geometry | Open callbacks + zones | NE |
| Perks / random distribution / cap >4 | Observed mapping + owned perks + consumed rewards | Restore assignment, not random seed | Random distribution is user-supplied domain scope; implementation NE |
| Special equipment | Player core including purchased Spikemore if present | Equipment init | L:217–239 is UI evidence only; runtime ownership/replay NE |
| Slides / transit | Stable landing anchor/unlocks | End travel at safe endpoint | I/zm_temple/zzz_zm_templeslide.gsc is a corrective witness; full route NE |
| Position / spawn | Spawn outside active trap/slide | Restore stable geometry first | NE |
| Round / counters | Round core; any special cadence actually persistent | Gate + map schedule | E13 actor watcher is not scheduler evidence; NE |
| One-shot secrets | Only consumed durable rewards needed to prevent duplicates | Suppress reward regrant, not stones/water step restore | Specific reward flags NE; puzzle steps excluded |

This exclusion is a scope choice. It does not prove a partially completed
puzzle can be silently discarded without changing durable rewards.

#### zm_theater: Kino der Toten

| Mechanic | Smallest state to capture | Replay mechanism to investigate | Replay status / evidence |
|---|---|---|---|
| Power | Observed on/off | Activation callback | NE |
| Buildables | Only if present | Completion/inventory route | NE |
| Wonder weapons / box | Player core; actual chest identity if box persistence is required | Grant weapons; restore chosen chest, do not reroll | E2/E4; full wonder weapon list and chest replay NE |
| PaP / access | Derived from stable teleporter access where sufficient | Link/access completion | UI L:184–188 only; NE |
| Doors / passages | Geometry, not sound-latch history | Stock open callback + zone unlock | E3 exposes grouping and moving latch, not final-state replay; NE |
| Perks / cap >4 | Owned perks, machine states and reward flags | Grant + suppression | NE |
| Special equipment | Player core | Equipment setup | NE |
| Teleporter | Three coarse states, or only ready/not-ready per user scope | Link completion; normalize busy/cooldown to agreed stable state | L:184–188; state machine/replay NE |
| Position / spawn | Stable main-map pad/zone; no timed room snapshot | Safe endpoint after link restore | NE |
| Round / counters | Round core + special cadence if any | Gate + scheduler | E1 only; NE |
| One-shot secrets | Consumed rewards, not music playback progress | Guard durable reward hooks | NE |

### 5. Proposed grouping by mechanic family

These are hypotheses for implementation reuse, **not proof of shared adapter
APIs or complete mechanics on a map**. No nine-map schema is warranted yet.

| Family | Candidate maps / evidence | Smallest reusable piece | Boundary before coding |
|---|---|---|---|
| Player inventory and round gate | All nine: E1/E2; E15 adds a competing override | Reuse existing player core; audit round gate ownership once per map | Weapon/equipment legality, >4 perks, special cadence and override order |
| Target-group doors and durable access | Kino / Sumpf: E3/E14; other maps NE | Capture stable target identities + final opened state | Map callbacks must also update zones; sound watchers do not do this |
| Paid-once world interaction | Nacht cabinet: E11 | Durable used bit separate from player weapons/score | Replay doors/latch without replaying purchase side effects |
| Permanent power | Candidate map switches: fields/callbacks NE | Common one-way activation wrapper only after source confirms model | No blanket power bool; exclude dynamic/local power assumptions |
| Linked teleporters | Kino and Der Riese: user scope; L:184–188 / E10 only corroborate feature names | Parameterized coarse link states and stable endpoint | Link completion side effects; do not save per-frame animations |
| Observed machine assignment | Sumpf E5; Temple user domain scope; Moon A51 E7 | Stable machine slot -> perk identity mapping + reveals/consumption | Assignment before startup randomization/reveal; avoid rerolling |
| Stable transport endpoints | Ascension UI, Five E9, Moon E8 | Shared stable-anchor policy | Movers/lander unlocks and local spawn gating remain per map |
| Excavator/environment changes | Moon: user model + excavator UI | Three states per excavator, durable broken-path outcome | Map-specific destruction, atmosphere and path/zone updates |
| One-shot reward protection | All maps pending source inventory | Shared consumed-reward set, map-specific producers | Actual reward IDs and cap-changing secrets must be enumerated |

Reusable **policy** does not imply one shared callback. Begin with the generic
core and add a small map provider only for the verified missing mechanics.
Do not create nine copied full adapters or an exact transport simulator.

### 6. Proposed work order and exclusions

1. **Recover primary map scripts first.** There is no evidence-based
   implementation green light in the current extraction result.
2. **Nacht as provisional pilot**, conditional on proving the full body has no
   unhandled power/transport/reward state. Its concrete extra state is a small
   cabinet latch (E11). This is a testable selection criterion, not a claim that
   all its other categories are absent. If that condition fails, reassess.
3. **Kino**, to establish the coarse teleporter provider plus grouped doors.
   Resolve random box startup (E4) and round override ownership before restore.
4. **Der Riese**, to test whether the same link provider scales to three
   permanent links; **Verruckt** can move earlier if recovered sources show
   ordinary core-only behavior. Neither reuse nor simplicity is yet established.
5. **Shi No Numa**, the machine-assignment pilot: preserve the observed layout
   and hut reveals, without recreating randomization history.
6. **Shangri-La**, reuse assignment policy if its actual representation agrees;
   omit PaP/puzzle microstate per user instruction. **Five** then needs stable
   elevator/access/spawn gating; **Ascension** needs lander/launch and actual
   special-round/reward state. Their relative order awaits source recovery.
7. **Moon last**, for excavators/environment/transport, using the agreed coarse
   model. Hacker recollection avoids designing an exact equipment location
   history, if the recovered body and later device run confirm that policy.

No whole map is declared fundamentally impossible or permanently out of scope.
All nine are currently **blocked for implementation evidence**, not rejected by
complexity. Exact puzzle microsteps, Shangri-La PaP status, mid-round enemy
snapshots, moving-platform interpolation, co-op and Grief are outside this
inventory's proposed v1 implementation. Coarse states remain the rule.

### 7. Evidence gaps: source recovery versus device acceptance

**Still needs offline source evidence:** actual power callbacks; complete
buildable/wonder-weapon/equipment lists and absence claims; doors plus
non-door destruction/zone updates; PaP access where in scope; every persistent
special-round counter; map transport state machines; exact randomized machine
assignment representation; one-shot reward IDs and cap increases. The extracted
correctives cover fragments only. Native offsets are not invented for these
GSC-level questions. No Android engine claim follows from T6/PC-mode extraction.

**Later needs an explicitly planned Android run:** which overlay members
execute and override order; actual field readiness; callbacks' physical effects
and idempotence; collision and zone access; consistency at inter-round capture;
round resumption and special-round cadence; inventory including >4 perks and
exhausted QR uses; saved machine layout versus startup reroll; stable transport
normalization; no repeated one-shot reward. Static source recovery will not
by itself prove any of these. No device experiment was executed in this task.

### 8. Next three concrete experiments, in order

1. **Diagnose one FF offline, without bypassing bounds checks.** Use copied
   `zm_prototype.ff` (digest above), its original `en_zm_prototype.ff`, and the
   working `mod_load.ff` as controls. Inspect the installed OAT loader's T6
   asset-stream sequence against the first invalid reference reported in
   `A/logs/zm_prototype.extract.txt`. Establish the asset type and serialized
   byte offset where interpretation first diverges, or capture a format-aware
   loader trace that identifies the missing dependency. Neither “custom FF”
   nor “corrupt FF” is established. Keep loader/tool changes outside the game;
   do not allocate fake blocks merely to silence the error.
2. **Validate a recovered script route before scaling to nine maps.** With a
   compatible reader established by experiment 1, extract only script/rawfile
   assets from the same hashed Nacht FF, then disassemble/decompile each GSC/CSC
   using the existing pipeline. Retain asset names, bytecode headers, hashes,
   export tables, failures and output lines. Confirm init/round/door/cabinet
   bodies agree with E1/E11's intended hooks. Repeat for the eight remaining
   FFs only after that control succeeds; replace each NE with body evidence.
3. **Build a source-backed replay checklist, then seek a planned device run.**
   For the provisional pilot, identify exact read fields and callable replay
   bodies for every non-absent table row, including initialization ordering and
   no-charge/no-reward replay. On Android later, capture/save/quit/resume once
   with a paid cabinet and open passage, and compare round, score, inventory,
   cabinet latch, traversability and reward availability. Extend to Kino link
   states and Sumpf assignment only after the pilot passes. This is a future
   acceptance plan, not authorization or an executed test.

## Verification performed for this research handoff

- All nine main-FF listing and wrapper-extraction failures retained explicitly.
- Nine language FF metadata dumps exit 0 with missing-audio warnings documented;
  common resource extraction exits 0.
- Shared script pipeline's one CSC decompilation failure retained explicitly.
- All 20 FF before/after hashes match; no input mutation observed.
- Required output is this report plus the RECON index entry. No mod file changed.
- `git diff --check` must pass at handoff; that check verifies document whitespace,
  not map support or completion of the blocked source inventory.
