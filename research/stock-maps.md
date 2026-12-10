# Stock BO2 maps: conventions, restore boundaries, compatibility

Stock-map conventions and restore boundaries, and the compatibility audit beyond Green Run.

This file merges former standalone research documents, one part each. Section numbers carry the part letter (`§B.3` is section 3 of part B); a bare `§n` inside a part refers to that part. Short aliases defined in a part preamble (for example **AF**, **AL**) keep pointing at the part they name.

| Part | Former file | Subject |
|---|---|---|
| A | `stock-maps.md` | Stock BO2 map conventions and restore boundaries |
| B | `map-compatibility.md` | Stock BO2 compatibility beyond Green Run |

## Part A: Stock BO2 map conventions and restore boundaries


Verified 2026-10-29 on owned **T6 PC x86 fastfiles**, not the Android/Wii U
build. This is a static source/data inventory, not an implemented or runtime
validated restore. Scope: TranZit, Mob of the Dead and Origins; other stock
maps are inventoried by filename only. This report narrows the stock-map
inventory gap in RECON §2.7 to three of the seven native base/patch pairs;
four pairs remain unassessed.

### Evidence and reproduction

Artifact root `A = artifacts/stock-maps/` in this task worktree. All source
references below are relative to `A/source/`. `T`, `P`, `O`, `C` abbreviate:

| Prefix | Exact source directory |
|---|---|
| T | `zm_transit_patch/maps/mp/` |
| P | `zm_prison_patch/maps/mp/` |
| O | `zm_tomb_patch/maps/mp/` |
| C | `patch_zm/maps/mp/zombies/` |

For example `T/zm_transit.gsc:282` means
`A/source/zm_transit_patch/maps/mp/zm_transit.gsc:282`. Line intervals are
inclusive and refer to the frozen gsc-tool output, including its header.
Raw bytecode, disassembly, binary exports/offsets and SHA-256 identities for
**every script** from the original pass were recorded in `A/manifest.json`. Supplemental `.gsh` outputs and
hashes were recorded in `A/supplement.json`. No aggregate evidence-hash artifact is
claimed. None of these owned game files is committed. The original script
artifacts are absent from this correction worktree; script counts and citations
below retain the first pass validated by review (commit `40a0aa8`). Re-extraction
is required to regenerate those script artifacts, and was not repeated for
these corrections. Only the three mapents extractions were rerun here.

Use a new, previously nonexistent output directory for each reproduction.
The tracked `artifacts/stock-maps/logs/` already makes `A` exist in a clean
checkout, so do not use `A` as the GSC runner output or overwrite those logs.
Run both blocks below in the same shell: `R` is the reproduction artifact root
(the equivalent of `A` for that run). `mktemp` reserves a unique parent; its
`stock-maps` child must remain absent until the GSC runner creates it.

Both tools fail closed on redirection. An existing `logs/` or `mapents/`
symlink under the output root is refused before anything is created, each
intermediate is canonicalised through `tools/lib/path_guard.sh`, and every
created directory is checked to resolve inside the output root. A planted link
therefore cannot move a journal or a dump into the game or prefix tree.
`tools/test_stock_mapents.py` covers both redirects, the exclusive index
creation and the case where a pre-existing target must stay byte-identical.

```sh
R="$(mktemp -d "$PWD/artifacts/stock-maps-repro.XXXXXX")/stock-maps"
python3 tools/gsc_sources.py \
  --unlinker "$HOME/.local/share/t6-savequit/tools/oat/Unlinker" \
  --gsc-tool "$HOME/.local/share/t6-savequit/tools/gsc/gsc-tool" \
  --output "$R" \
  <BO2>/zone/all/{zm_transit,zm_transit_patch,zm_prison,zm_prison_patch,zm_tomb,zm_tomb_patch,patch_zm}.ff
```

Important: this pipeline returned **1**, with seven recorded errors, rather
than a clean pass. The three patch inventory mismatches are exactly **13
reference-only names prefixed with `,`**, listed but not extracted by OAT
(6 TranZit, 2 prison, 5 tomb). They are not missing map bodies. Two genuine
T6-v6 bytecode objects have `.gsh` suffixes, rejected by gsc-tool's CLI:
`O/zm_tomb_giant_robot.gsh` and `O/zombies/_zm_ai_mechz.gsh`. Copying their
unchanged raw bytes to temporary `.gsc` inputs recovered both assembly and
source; original errors remain preserved. `supplement.json` records these
normalizations. No claim of seven unexplained failures or of a zero-error
pipeline is made. The original pass recovered readable and
assembly counterparts for all **591 physical script assets** (589 in manifest,
2 in supplement).

Map counts require map data, not guesses from GSC. After inspecting the
expected nonzero GSC exit and its manifest, continue in the same shell. Run
the three base zones and index their outputs under the same `R`:

```sh
python3 tools/extract_stock_mapents.py \
  --unlinker "$HOME/.local/share/t6-savequit/tools/oat/Unlinker" \
  --zone-dir <BO2>/zone/all \
  --output "$R"
python3 tools/index_mapents.py --root "$R/mapents" \
  --output "$R/entities-index.json"
```

The extraction runner records argv, OAT output and exit status in
`A/logs/mapents-<map>.extract.txt` for each of the three maps.
`tools/index_mapents.py` builds `A/entities-index.json` from `.ents` alone,
recording each file SHA-256, authored properties and opening-brace line; it
does not inject GSC defaults. Both commands read game inputs without modifying them.
The extraction runner requires an explicit output root and refuses any existing
per-map output directory or mapents log before starting extraction. Existing
unrelated GSC outputs/logs under `R` are allowed. The indexer refuses an existing
output file or directory and uses exclusive creation. Failed runs retain their
partial outputs; choose a fresh reproduction root rather than retrying over them.

Safety correction verification (2026-10-29): `python3 tools/test_stock_mapents.py`
passed eight refusal scenarios (each of three maps' log/directory targets, plus
index file/directory), comparing the entire temporary tree before and after.
The documented mapents extraction/index block was rerun with real OAT against
all three base FFs under `artifacts/stock-maps-safety.ei6zka2f/stock-maps/`,
with an existing unrelated log to verify shared-root compatibility. All three
extractions exited zero, that log was unchanged, and the resulting index matched
`A/entities-index.json` byte for byte. Fresh extraction journals are retained
under that reproduction root's `logs/mapents-<map>.extract.txt`; the original
tracked journals were preserved.

Entity references `E/<map>:line` below mean
`A/mapents/<map>/maps/mp/<map>.d3dbsp.ents:line`. Lines identify opening
braces of entity blocks. `A/entities-index.json` records parsed properties and
block lines. These are **authored base-map counts**, not measured live counts,
not numbers of distinct physical door leaves. No patch zone lists mapents.

Correction-run verification (2026-10-29): all three extraction logs end in
`exit_code: 0` with zero OAT warnings/errors. The regenerated index confirms
19/22/7 door triggers, 17/17/7 target groups and 16/14/7 absent noteworthy keys
for prison/transit/tomb, plus 12 prison afterlife interactions and six tomb
debris triggers. Every door-table entity line was checked against this index.
Parser checks rejected truncated blocks, duplicate keys and invalid syntax.

Review-correction verification (2026-10-29): indexing the three existing dumps
into a fresh temporary output produced JSON identical to `A/entities-index.json`.
The indexer now calls `gsc_sources.guarded_output` before creating directories
or writing, and uses its canonical result. Six refusal checks covered direct
and symlinked outputs under the game root, Plutonium prefix and `storage/t6`.
Three additional checks with a temporary protected-root override confirmed
that an existing file and its symlink were not truncated, and a missing output
parent was not created. No protected game paths were written. The reproduction
procedure reserves a unique parent and uses its initially absent `stock-maps`
child for both extractors and the index, preserving tracked extraction logs.

| Regenerated mapents | SHA-256 |
|---|---|
| `zm_prison` | `30a2a7f6d1fa055c916cecf4232e80c91df803c52fa615ddae8019672b72929b` |
| `zm_tomb` | `3085e6c9c263fac28335f5fee070da6b017f681ccf126ce57b3bc662a4069de9` |
| `zm_transit` | `5fb889e397111c87fcc11e797d11dc1dae979ecadc558699a4715e38ec041ff5` |

### Fastfile inventory

`A/zone-all.txt` is the sorted, complete `zone/all/` directory listing.
The native map base/patch pairs are `zm_transit`, `zm_transit_dr`, `zm_nuked`,
`zm_highrise`, `zm_prison`, `zm_buried`, `zm_tomb` (each `.ff` and `_patch.ff`).
TranZit also has `zm_transit_gump_{bridge,busstation,cornfield,diner,farm,forest,forest2,labs,powerstation,prealloc_0,prealloc_1,prealloc_2,prealloc_3,town,tunnel}.ff`.
Mode zones are `so_zclassic_zm_{transit,prison,buried}.ff`,
`so_zencounter_zm_{transit,prison,buried}.ff`, `so_zsurvival_zm_transit.ff`.
Load zones include `dlc{1,2,3,4}_load_zm.ff` and `dlczm0_load_zm.ff`;
`dlczm{0,1,2,3,4}.ipak` are not `.ff` script containers in this inventory.
No `en_zm_*.ff` exists **in zone/all**; this says nothing about other language
directories. No inference that a load zone contains map scripts is needed.

| Zone | Physical scripts | Listed scripts | Reference-only entries (prefixed `,`) | SHA-256 (before = after) |
|---|---:|---:|---:|---|
| zm_transit.ff | 2 | 2 | 0 | `a77b22580d701c7206134003fc89468028e8f7f3ae520d5aa53b437aa2a7c38d` |
| zm_transit_patch.ff | 95 | 101 | 6 | `71668a58dd0aa278f6cf47a5a579588c92279b6d98e7d61dbc345c0dde1f4d5b` |
| zm_prison.ff | 15 | 15 | 0 | `ebfd53156542bc61e842087879475c7515851ddcc6d4f0ae743099590177dcb1` |
| zm_prison_patch.ff | 91 | 93 | 2 | `9406051d93926944167af3824ddb9ba2f11c6b40b16df9d752dcb832b48ba109` |
| zm_tomb.ff | 60 | 60 | 0 | `663c2f6e275fb6a8a2844bcc0e31808abe681ce7c2a2ddc6f616ef98fc7cd0b5` |
| zm_tomb_patch.ff | 129 | 134 | 5 | `770d8a2c3558c9e4c981d8d6db6bd67698111f01e8be32423c66b71719b4c2ca` |
| patch_zm.ff | 199 | 199 | 0 | `f5a27345a61de5fabd735f45f05b127e95ad9a488619bd7fbc96ac14c5ab4d47` |

### Shared round and door conventions

All three map entry scripts assign `level.initial_round_wait_func`; their
callbacks wait for `initial_blackscreen_passed`:

| Map | Assignment | Callback |
|---|---|---|
| TranZit | `T/zm_transit.gsc:282` | `T/zm_transit.gsc:2035–2038` |
| Mob | `P/zm_prison.gsc:96` | `P/zm_prison.gsc:707–710` |
| Origins | `O/zm_tomb.gsc:162` | `O/zm_tomb.gsc:927–930` |

A full search of recovered map server sources finds **no assignment or use**
of `_round_start_func` or `round_think_func` there. This is a bounded negative
finding, not proof they cannot be assigned by another loaded zone/mod.
`C/_zm.gsc:563–564` calls `_round_start_func` as a thread only when
`!level.zombie_anim_intro`; `C/_zm.gsc:3262–3265` supplies the default
`round_think_func`. `C/_zm.gsc:3400–3401` calls the initial wait synchronously
before the loop, whereas `3459–3460` launches spawning before
`start_of_round`. See [resume.md](resume.md#part-a-resume-sequence-in-the-pc-t6-round-driver) for the full
ordering. **Design consequence:** wrap and preserve each map's initial wait;
merely observing `start_of_round` is not a pre-spawn restore barrier.
Initialization ordering of map subsystems still needs runtime testing.

`C/_zm_blockers.gsc:28–35` enumerates `getentarray("zombie_door","targetname")`.
`door_init:44–69` initializes **trigger-entity** `_door_open=0`, resolves leaves
by `self.target` and initializes `script_flag`. `door_opened:699–808` sets
`has_been_opened`, groups triggers by common `target`, **toggles** `_door_open`,
sets/clears script flags, animates leaves and updates active zone names.
Thus both entity fields and script flags matter; `has_been_opened` is historical,
not current open state. Replay once per target group, only from a known closed
state; blindly calling this function twice closes the group. Setting the field
alone omits collision/pathing and notifications. Electrical door logic at
`555–637` can close/reopen doors according to power. These are reusable source
mechanisms, not yet a demonstrated restore API.

Do not serialize array position or `targetname` as an individual door ID.
A candidate common identity is map + target group, with original trigger origin
for ambiguity detection. Validate it against the freshly initialized inventory.
The following exact groups and counts are measured from mapents; the GSC
mechanism interpreting `target` is cited above.

#### zm_prison: 19 triggers, 17 target groups

| Exact target | Trigger count | Entity block lines | Effective script_noteworthy after door_init [1] |
|---|---:|---|---|
| `pf3642_auto2466` | 1 | `E/zm_prison:2278` | `default` |
| `pf3642_auto2546` | 1 | `E/zm_prison:2306` | `default` |
| `cellblock_start_door` | 2 | `E/zm_prison:3999, 4009` | `default` |
| `pf3663_auto2547` | 1 | `E/zm_prison:5647` | `afterlife_door` |
| `pf3664_auto2507` | 1 | `E/zm_prison:5970` | `default` |
| `pf3664_auto2562` | 1 | `E/zm_prison:5998` | `default` |
| `pf3664_auto2546` | 1 | `E/zm_prison:6638` | `default` |
| `pf3674_auto2555` | 1 | `E/zm_prison:8555` | `default` |
| `pf3674_auto2581` | 1 | `E/zm_prison:9269` | `default` |
| `pf3687_auto2555` | 1 | `E/zm_prison:10843` | `default` |
| `pf3687_auto2556` | 1 | `E/zm_prison:11388` | `afterlife_door` |
| `pf3690_auto2524` | 1 | `E/zm_prison:11518` | `default` |
| `pf3762_auto2526` | 1 | `E/zm_prison:16719` | `default` |
| `pf3762_auto2564` | 1 | `E/zm_prison:17249` | `default` |
| `sally_door` | 2 | `E/zm_prison:17576, 17586` | `default` |
| `pf3765_auto2460` | 1 | `E/zm_prison:17877` | `default` |
| `pf3765_auto2463` | 1 | `E/zm_prison:17896` | `afterlife_door` |

#### zm_tomb: 7 triggers, 7 target groups

| Exact target | Trigger count | Entity block lines | Effective script_noteworthy after door_init [1] |
|---|---:|---|---|
| `door_bunker_1` | 1 | `E/zm_tomb:19969` | `default` |
| `door_bunker_3a` | 1 | `E/zm_tomb:20075` | `default` |
| `door_bunker_4b` | 1 | `E/zm_tomb:20094` | `default` |
| `door_bunker_3b` | 1 | `E/zm_tomb:20254` | `default` |
| `door_bunker_2` | 1 | `E/zm_tomb:20633` | `default` |
| `door_bunker_4a` | 1 | `E/zm_tomb:20652` | `default` |
| `door_bunker_5` | 1 | `E/zm_tomb:22123` | `default` |

#### zm_transit: 22 triggers, 17 target groups

| Exact target | Trigger count | Entity block lines | Effective script_noteworthy after door_init [1] |
|---|---:|---|---|
| `auto2279` | 2 | `E/zm_transit:3178, 3234` | `default` |
| `auto2278` | 2 | `E/zm_transit:3188, 3244` | `default` |
| `auto2389` | 1 | `E/zm_transit:15397` | `default` |
| `busstop_doors` | 1 | `E/zm_transit:16067` | `default` |
| `pow_door_rr` | 1 | `E/zm_transit:17433` | `default` |
| `auto2434` | 2 | `E/zm_transit:19584, 19604` | `default` |
| `pf30_auto2282` | 2 | `E/zm_transit:26260, 26282` | `default` |
| `pf30_auto2174` | 2 | `E/zm_transit:26316, 26370` | `default` |
| `pf30_auto2433` | 1 | `E/zm_transit:26338` | `default` |
| `pf1766_auto2352` | 1 | `E/zm_transit:30807` | `local_electric_door` |
| `pf1766_auto2353` | 1 | `E/zm_transit:30840` | `local_electric_door` |
| `pf1766_auto2357` | 1 | `E/zm_transit:30862` | `local_electric_door` |
| `pf1766_auto2358` | 1 | `E/zm_transit:30872` | `local_electric_door` |
| `pf1766_auto2158` | 1 | `E/zm_transit:30882` | `electric_door` |
| `pf1766_auto2355` | 1 | `E/zm_transit:30903` | `local_electric_door` |
| `lab_secret_hatch` | 1 | `E/zm_transit:31053` | `local_electric_door` |
| `pf1766_auto2356` | 1 | `E/zm_transit:31204` | `local_electric_door` |

[1] These columns describe the effective value after initialization, not
authored map data. `default` is absent from the authored key on 16 prison,
14 transit and 7 tomb trigger entities. `C/_zm_blockers.gsc:44–63`
(`door_init`) injects it when `script_noteworthy` is undefined. The other
values shown are authored. The parser preserves the missing keys as missing.

TranZit confirms the name directly in `T/zm_transit_achievement.gsc:75–83`;
local electrical doors are inspected in `T/zm_transit.gsc:430–434`.
Mob confirms it in `P/zombies/_zm_afterlife.gsc:676,726` (hide/show), but adds
`level._default_door_custom_logic = ::alcatraz_afterlife_doors` at
`P/zm_prison.gsc:124`. That handler branches on `script_noteworthy ==
"afterlife_door"`, uses shockboxes and their wire groups, then calls `door_buy`
(`1073–1156`). Key/quest gates are separate: `P/zm_alcatraz_sq.gsc:562–587`
rotates `nixie_door_left/right`, deletes a clip and sets dock gate flags.
Origins confirms enumeration in `O/zm_tomb_utility.gsc:1442–1470`; solo reduces
prices, not the authored count in that routine. It also has **six**
`zombie_debris` triggers (same `.ents`, recorded in entities-index).
`C/_zm_blockers.gsc:954–1010` sets debris flags and deletes triggers/leaves:
a post-purchase scan cannot reconstruct missing entities without an initial
inventory. Bus openings (`T/zm_transit_openings.gsc:66–70,684`) and Origins
bunker cleanup (`O/zm_tomb_utility.gsc:1432–1440`) are further reasons not to
interpret the `zombie_door` count as every traversability change.

### TranZit: power, built items, quest inventory

**Power owner:** map script `T/zm_transit_power.gsc`, not a universal boolean.
`electricswitch:42–104` waits for the built `powerswitch`, takes the
`powerswitch_buildable_trigger_power` input, sets `switches_on`, waits for
`power_event_complete`, then sets `power_on`; off clears both flags and sets
`level.power_cycled`. `level.power_event_in_progress` brackets the transition.
Model IDs and the build gate are at `32–38`. Restoring `power_on` alone skips
switch position, event consumers and the ability to cycle it again.

**Registration inventory:** `T/zm_transit_buildables.gsc:11–26` declares 12
IDs and `level.buildable_piece_count=27`. That count is a source declaration,
not a count of completed objects or all instantiated spawns:

| Registered buildable IDs | Piece/implementation evidence in the same file |
|---|---|
| `riotshield_zm` | 32–42: dolly, door |
| `powerswitch` | 43–54: hand, body, lever |
| `pap` | 31,55–65: battery, body, legs |
| `turbine` | 66–79: fan, panel, body |
| `turret` | 80–92: barrel, body, ammo |
| `electric_trap` | 93–104: spool, coil, shared battery |
| `jetgun_zm` | 105–119: wires, engine, gauges, handle |
| `cattlecatcher`, `bushatch`, `dinerhatch`, `busladder` | 120–144: plow, shared hatch, ladder; bus/table callbacks differ |
| `sq_common` | 146–162: electric box, meteor, scaffolding, transceiver; difficulty-gated |

**Common storage:** `C/_zm_buildables.gsc:25–26,147–156,1364,1424` owns
`level.buildables_built`, `level.buildable_stubs`, `level.zombie_buildables`
and individual stub `.built`. Piece completion sets `.pieces[i].built` at
`1439–1444`; full completion sets buildable and stub `.built`, ledger and
notifications at `1619–1623`. Player-held pieces live in
`player.current_buildable_pieces[slot]` (`561–595`). Build completion calls a
custom callback (`1582–1583`), and plant/use dispatches map functions
(`2555–2563`). Therefore construction state and currently held/deployed equipment
are distinct. Vehicle placement is explicit in
`T/zm_transit_buildables.gsc:173–177,204`.

**Quest owner:** `T/zm_transit_sq.gsc`. `18–48` declares `sq`, registers
navcard identities, difficulty cleanup and a custom built callback.
`205–227` initializes both branches of `level.sq_progress`:

- Maxis: `A_turbine_1/2`, `A_complete`, `B_complete`, `C_turbine_1/2`,
  `C_screecher_1/2`, `C_complete`, `FINISHED`.
- Richtofen (`rich`): `A_jetgun_built`, `A_jetgun_tower`, `A_complete`,
  `B_zombies_tower`, `B_complete`, `C_screecher_light`, `C_complete`, `FINISHED`.

These are **not all scalars**: `360–368` stores `player.buildableturbine`
entity references, and `463–475` stores turbine/zone objects. `535–555` checks
Maxis completion and sets `level.maxcompleted`; `809` sets
`level.richcompleted`. `592–605` handles power changes by notifications and
threads, so replaying a branch requires rebuilding its listeners.
`1345–1391` handles navcomputer startup/spawn. Generic serialization of this
object graph is not a safe quest restore. Adapter work must map references to
stable IDs, rebuild placed turbines and re-enter the correct branch state.

### Mob of the Dead: distributed power, craftables and quests

**Power owner:** `P/zombies/_zm_afterlife.gsc:55–56,1717–1838` enumerates
`afterlife_interact` models, counts interactions in a **thread-local** `n_count`,
accepts damage from lightning hands or level, emits `level notify(self.script_string)`
(`1781`), updates the model and unitrigger activation, and waits for resets.
The base map has 12 such entities; perk switches are exact map data:
`E/zm_prison:16539` → `sleight_on`, `16550` → `electric_cherry_on`,
`16561` → `deadshot_on`, `16572` → `doubletap_on`, `16611` → `juggernog_on`.
Other interaction strings include gondola, laundry and cell powerups
(`E/zm_prison:3750,3760,15432,16677,16693,16703`).
`C/_zm_perks.gsc:1328–1342` consumes `deadshot_on`; its generic setter assigns
trigger `.power_on` at `1491–1493`. Map callbacks set the machine visual
clientfield (`P/zm_prison.gsc:458–465`). A single global `power_on` does not
encode these independent switches. Shockbox/door state and per-machine power
must be reconstructed together; local interaction counters have no generic
level-table getter established here.

**User statement (2026-11-01), not yet source-verified:** once the plane has
been taken **once**, the whole map must be powered. Whatever flag drives that
transition (a level flag, a per-machine set, or the afterlife switches all
forced on) has to be captured as a single "map powered" fact and replayed as
such — a restore that leaves the map dark after a plane ride is a wrong game,
even if every other field matches. Confirm against the port scripts before
implementing; this note exists so the rule is not rediscovered by accident.

**Registered IDs:** `P/zm_alcatraz_craftables.gsc:14–29`:
`alcatraz_shield_zm`, `packasplat`, `quest_key1`, `plane`, `refuelable_plane`.
`open_table` is framework infrastructure, not an extra map quest reward.

| ID | Pieces / transition evidence in that file |
|---|---|
| `alcatraz_shield_zm` | 45–57: `dolly`, `door`, `clamp` |
| `packasplat` | 58–69: `case`, `fuse`, `blood`; callback 733–741 |
| `quest_key1` | 32–39,70: shared key; pickup sets `key_found` at 270 |
| `plane` | 71–111: `cloth`, `fueltanks`, `engine`, `steering`, `rigging`; solo makes all shared; callback 724–731 sets `plane_built` |
| `refuelable_plane` | 112–145: `fuel1`…`fuel5`; solo shared; callback 743–750 also sets `plane_built` |

**Shared framework, different from TranZit:**
`P/zombies/_zm_craftables.gsc:25,160–171,197,1145,1216` owns
`level.craftables_crafted`, `level.zombie_craftablestubs`,
`level.zombie_include_craftables`, per-unitrigger `.crafted` and
`level.a_uts_craftables`. Pieces use `.crafted` / `.in_shared_inventory`
(`1286–1312`), individual inventory uses `player.current_craftable_piece`
(`672–698`). Completion writes both stub states and ledger, sends the level
notification and invokes `.onfullycrafted` (`1579–1597`). This supplies common
capture traversal, but callbacks are part of the world transition.

**Quest inventory and ownership:**

| Subsystem | State / transitions and exact evidence |
|---|---|
| Key and five part retrieval challenges | `P/zm_alcatraz_sq.gsc:40–67`: key/part-found, dock gates, nixie, generator challenge flags. `956–1007`: `level.n_generator_panels_active`, complete at 3. `P/zm_alcatraz_craftables.gsc:441` sets `<piecename>_found`. |
| Laundry / cloth | `P/zm_alcatraz_sq.gsc:68,766–822`: `dryer_cycle_active`, starts encounter; not equivalent to owning cloth. |
| Plane / bridge / return / fuel loop | `P/zm_alcatraz_sq.gsc:47–57,93–99`: flags and `level.n_quest_iteration_count`, `n_plane_fuel_count`, `n_plane_pieces_found`, bridge players/visit state. `1186–1244`: boarding, departure, crash. `1347–1368`: increment iteration, set `quest_completed_thrice` on iteration 4, enable fuel. |
| Hell's Retriever / upgraded tomahawk | `P/zm_alcatraz_weap_quest.gsc:17–55`: soul catcher structs, `.souls_received`, `.is_eating`, `level.soul_catchers_charged`; `398–404` completion flag; upgrade quest starts at 471. |
| Warden Blundergat | `P/zm_prison_sq_bg.gsc:20,39–55`: `warden_blundergat_obtained`, `level.sq_bg_macguffins` and tomahawk callback. |
| Final quest | `P/zm_prison_sq_final.gsc:25–36,56–78`: requires three trips, `spoon_obtained`, Blundergat, nixie codes 386/481/101/872. `P/zm_alcatraz_sq.gsc:70–80` declares audio-tour, final-plane and battle/winner flags. `P/zm_prison_sq_final.gsc:508–642` final battle and winner transitions. These bodies do not establish solo eligibility for the finale. |

These are inventory anchors, not an exhaustive list of every transient quest
local. An adapter needs a stable checkpoint representation for these subsystems,
not just `plane_built=1`. No co-op finale support is proposed for v1.

### Origins: generator power, craftables and quest stages

**Power owner:** `O/zm_tomb_capture_zones.gsc:97–121,510–535` discovers
`s_generator` structs, keys `level.zone_capture.zones` by `script_noteworthy`,
and initializes per-zone `player_controlled` flags. Six structs exist in the
base map; exact zone IDs are confirmed by registration at `330–345`:
`generator_start_bunker`, `generator_tank_trench`, `generator_mid_trench`,
`generator_nml_right`, `generator_nml_left`, `generator_church`.
`1362–1426` sets player control, updates `level.total_capture_zones`, checks
six to set `all_zones_captured`, updates clientfields and enables perks/boxes.
`1430–1468` handles lost control. `301–325` enables/disables PaP and sets
`power_on` on enable; disable is not a mirror assignment clearing that flag.
A six-bit controlled-zone mask plus transitions is required; global power alone
loses information. Capture/recapture in progress also needs checkpoint handling.

**Registered IDs:** `O/zm_tomb_craftables.gsc:38–72`:
`equip_dieseldrone_zm`, `tomb_shield_zm`, `elemental_staff_fire`,
`elemental_staff_air`, `elemental_staff_lightning`, `elemental_staff_water`,
`gramophone`. The same `_zm_craftables` family is shipped in this map patch;
its storage/completion statements are verified separately in
`O/zombies/_zm_craftables.gsc` (see hash index; line references below).

| ID | Piece evidence in `O/zm_tomb_craftables.gsc` |
|---|---|
| `equip_dieseldrone_zm` | 198–207: `body`, `brain`, `engine` |
| `tomb_shield_zm` | 210–221: `top`, `door`, `bracket` |
| Each `elemental_staff_*` | 223–289: `gem`, `upper_staff`, `middle_staff`, `lower_staff`; element-specific acquisition callbacks |
| `gramophone` | 290–315: player/master/air/ice/fire/elec vinyl items; initial locations randomized at 17–33 |

Map-specific state includes `level.quadrotor_status.crafted/picked_up`,
`level.num_staffpieces_picked_up`, `level.n_staffs_crafted` (`67–72`), piece
counters (`658–663,730–753`) and all-staff completion (`789–792`).
`1333–1342` associates a staff with `.e_owner`, player `.staff_enum` and a
clientfield. `O/zm_tomb_main_quest.gsc:71–144` owns base/upgraded staff arrays,
charger `.charges_received/.is_inserted/.is_charged` and ammo bookkeeping.
Weapon possession alone does not restore those owners or charger states.

**Quest inventory:** four independent upgrade puzzles and the main eight-stage
quest are present, not a generic single stage variable:

| Subsystem | Evidence |
|---|---|
| Air / fire / ice / electric staff upgrades | `O/zm_tomb_quest_air.gsc:14–16`, `..._fire.gsc:15–17`, `..._ice.gsc:15–18`, `..._elec.gsc:17–19`: element `*_puzzle_1_complete`, `*_puzzle_2_complete`, `*_upgrade_available`; crypt has `staff_*_zm_upgrade_unlocked` and gem start positions (`O/zm_tomb_quest_crypt.gsc:17–40`). |
| Main entry | `O/zm_tomb_ee_main.gsc:31–41,70–104`: `level.n_ee_step`, `level._cur_stage_name`; requires crafted staffs and captured zones before step 1; starts eight stage threads in sequence. `265–268` increments step and checks captured zones. |
| Step 1 | `O/zm_tomb_ee_main_step_1.gsc:16–26`: wait `ee_all_staffs_upgraded`. |
| Step 2 | `O/zm_tomb_ee_main_step_2.gsc:20–41,141–144`: wait `ee_all_staffs_placed`; `level.n_ee_robot_staffs_planted` reaches 4. |
| Step 3 | `O/zm_tomb_ee_main_step_3.gsc:17–37`: wait `ee_mech_zombie_hole_opened`, fire link logic. |
| Step 4 | `O/zm_tomb_ee_main_step_4.gsc:26–59`: drone disabled then mech zombie fight completed. |
| Step 5 | `O/zm_tomb_ee_main_step_5.gsc:19–32,53`: wait `ee_maxis_drone_retrieved`, biplane entity flag. |
| Step 6 | `O/zm_tomb_ee_main_step_6.gsc:20–33`: wait `ee_all_players_upgraded_punch`. |
| Step 7 | `O/zm_tomb_ee_main_step_7.gsc:18–55`: portal soul counter to 100, wait `ee_souls_absorbed`. |
| Step 8 | `O/zm_tomb_ee_main_step_8.gsc:21–66`: drone disabled, wait `ee_samantha_released`. |

The map also ships side/challenge state modules (`O/zm_tomb_ee_side.gsc`,
`O/zm_tomb_challenges.gsc`, `O/zm_tomb_dig.gsc`, listed in the manifest).
They have not been reduced to a complete restore field schema here. Setting
`n_ee_step` alone does not position the eight threads or reconstruct puzzles.

### Generic versus map-specific, compared with DLC5

DLC5 evidence is the separate BO1/WaW mobile package described in RECON §2.7
and [resume.md](resume.md#part-a-resume-sequence-in-the-pc-t6-round-driver); this task does not relabel those
scripts as native BO2. Stock source paths here are **`maps/mp/zm_*.gsc` inside
map patch FFs**, rather than the DLC5 loose override path `scripts/zm/<map>/`.
That override/loading layout is not a claim that all DLC5 internals use it.

| Convention | Result for these three stock maps | Restore consequence |
|---|---|---|
| Initial round wait | All three assign it, explicitly proven above | Common wrapper can preserve original callback; scheduling still testable |
| `_round_start_func` / `round_think_func` | Core consumer/default exists, no map references in recovered server corpus | Do not assume a per-map round-start pointer exists or fires synchronously |
| `zombie_door` | Exact common selector, backed by entities and core | Common capture/grouping and transition mechanism; power/quest gates need adapters |
| Power | Switch cycle, independent afterlife events, six controlled zones | Three different adapter responsibilities; no universal setter proven |
| Built item state | Two common frameworks with registries, per-piece/per-stub state and callbacks | Common traversal/validation possible; one boolean ledger is insufficient |
| Quest state | Branch object graph, plane loop, staff/EE stages | Per-map checkpoint reconstruction; no universal quest resume operation established |

**What the core can handle without per-map field code (static candidates):**
round settings/scalars and the synchronous initial-wait wrapper (core evidence
above and resume-sequence); discovery and capture of ordinary door groups;
registry-driven capture of buildable/craftable IDs and piece completion;
validation against the loaded map's registry. Generic door transition replay
can serve ordinary non-electrical groups after their dependencies initialize.
This is a bounded implementation opportunity, **not proof of a working
restore**. No whole-map or complete craftable restore is demonstrated without
adapters, and neither a native patch nor a native blocker is established.

**Actual per-map work units**, inferred from the cited state owners rather than
invented hour estimates:

| Map | Adapter work beyond common inventory | Required replay/checkpoint cases |
|---|---|---|
| TranZit | Switch cycle; bus upgrades/deployed equipment; PaP/local power; branch/navcomputer state | Power on and off, shared battery/hatch, each of 12 registered IDs, incomplete/complete quest branches |
| Mob | Afterlife switch/machine/door synchronization; key/challenges; plane/bridge/fuel loop; soul-catcher and weapon quests | Five registered IDs, solo shared parts, each trip/return checkpoint, independent perk switch combinations |
| Origins | Six generator transitions; gramophone/portal dependencies; four staffs/owners/chargers; drone; four upgrades and eight EE stages | Seven registered IDs, partial generators, recapture, each element before/after upgrade and each main-stage boundary |

The minimum is therefore **three adapters**, sharing **two construction
framework handlers** and one ordinary-door handler. This is a decomposition
proposal, not a measured implementation cost. Saving between rounds does not
by itself settle in-flight power, vehicle, crafting or quest threads: reject
unsupported/in-flight states loudly until their checkpoint policy is verified.
Do not silently call an incomplete restore equivalent to the saved game.

### Unverified

- Android acceptance: none of these PC bytecode bodies, entity counts or callback
  semantics has been confirmed on the Android/Wii U content. No parity claim.
- Live entity counts after gametype filtering and initialization; GSC dynamic
  spawn/delete effects; complete door coverage beyond ordinary groups.
- Exact FF mount precedence. Base and patch are kept separate, never merged
  by filename on an assumed load order; core consumers are referenced explicitly.
- Full side-quest/transient-state closure (especially Origins side challenges),
  player progression and solo eligibility of otherwise co-op quest stages.
- Stable identity across content revisions, safe callback replay ordering,
  idempotence, restoration of waits/locals, and duration of adapter implementation.
- Maps `zm_buried`, `zm_highrise`, `zm_nuked`, `zm_transit_dr` and mode/gump/load
  zones were not extracted here. Their power/craftable/quest conventions remain
  unassessed. This is a three-map representative survey, not all-stock coverage.

Next three experiments:

1. In an explicitly planned isolated **PC solo** run for each map, log initial
   entity/group inventories, callback ordering and subsystem-ready flags, then
   repeat after one ordinary/electrical door, one part and one power transition.
   Compare to this authored inventory, including Origins debris deletion.
2. Prototype adapter checkpoint replay against the cited framework callbacks:
   TranZit switch/battery, Mob plane/shared fuel, Origins generator/staff owner.
   Save and reload before/after each transition; verify collision, perk access,
   item availability, quest listeners and next-round progression in-game.
3. Extract and hash the corresponding Android/Wii U map content, compare these
   exact symbols/entity identities, then run the same checkpoint matrix in an
   isolated Android profile. Only that can establish acceptance-target parity.

## Part B: Stock BO2 compatibility beyond Green Run


Owner: owl. Static audit, 2026-11-04. No mod changes or deployment.
This report extends, rather than supersedes, [stock-maps.md](stock-maps.md#part-a-stock-bo2-map-conventions-and-restore-boundaries).
Green Run's device acceptance is the task's supplied baseline; no new device
acceptance is claimed here. **No other map is supported by current v6 on the
strength of this audit.**

### Evidence boundary and notation

The inspected scripts are decompiled **PC T6 x86 stock patch fastfiles**, not
Android aarch64 scripts or measured Android runtime behavior. The port is the
acceptance target. Its overrides, DLC5 overlay and initialization order must be
checked before implementing these conclusions. Static mechanisms below are
observations; adapter size/order and refusal policies are design proposals.

`R = artifacts/map-compatibility/source/`. Every abbreviated citation below
expands to a real file under R, with generated-source line numbers:

| Prefix | Directory relative to R |
|---|---|
| H | `zm_highrise_patch/maps/mp/` |
| B | `zm_buried_patch/maps/mp/` |
| P | `zm_prison_patch/maps/mp/` |
| O | `zm_tomb_patch/maps/mp/` |
| N | `zm_nuked_patch/maps/mp/` |
| D | `zm_transit_dr_patch/maps/mp/` |

For example `H/zm_highrise.gsc:1112–1140` identifies that exact file and body.
The tracked [inventory](evidence/map-compatibility-inventory.json) preserves
input/tool hashes, source hashes, line counts and extraction limitations.
Extraction read only the game installation and wrote ignored repo artifacts.
Reproduce into a **new** output directory:

```sh
python3 tools/gsc_sources.py --output artifacts/map-compatibility-repro \
  --unlinker ~/.local/share/t6-savequit/tools/oat/Unlinker \
  --gsc-tool ~/.local/share/t6-savequit/tools/gsc/gsc-tool \
  <BO2>/zone/all/zm_{highrise,buried,prison,tomb,nuked,transit_dr}_patch.ff
```

The observed exit was **1**, with 697 script assets and four operation errors:
disassembly and decompilation each rejected the two Origins `.gsh` assets
`zm_tomb_giant_robot.gsh` and `zombies/_zm_ai_mechz.gsh`. Neither body is used
as evidence here. Source inventory contains 351 server `.gsc` files excluding
animscripts/createfx/createart. Counts include common scripts repeated in zones;
they are not counts of independent features. Base-zone-only code and mapents
were not re-extracted in this pass. Prior base mapents findings remain in
[stock-maps.md](stock-maps.md#part-a-stock-bo2-map-conventions-and-restore-boundaries), with their own hashes and limitations.

The seven native base/patch names in that report's `zone-all.txt` inventory
are Green Run, Die Rise, Buried, Mob, Origins, Nuketown and `zm_transit_dr`.
The last is explicitly covered below. The nine BO1/WaW DLC5 assets are a separate
port overlay, not extra stock BO2 maps: [dlc5.md](dlc5.md#part-g-dlc5-map-identity-static-decision-and-android-acceptance-plan) and
[evidence/map-key-dlcs.json](evidence/map-key-dlcs.json). Their internal FF
inventory was not recovered there; no per-mechanic compatibility is inferred.

### What current v6 actually stores

`mod/_savequit_schema.gsc:9–60` is the field registry: launch identity, map,
round, timestamp, character, scoreboard, player perks, up to three weapon
records/ammo, melee/equipment, transform, zone, door/debris IDs, opaque power,
craftable flags, quest flags, speed/delay, solo revive counters, buildable
pieces/tables and deployed equipment. It does **not** declare machine slot
assignments, future special-round schedules, generator ownership, plane trip
state, maze layout or a time-bomb snapshot. `zone` is currently captured empty
and `wonder_quest` is an empty object (`mod/_savequit_capture.gsc:51–61`).
Player perks and weapon slots are possession, not the world's machine state
(`:35–43,147–171`).

Only TranZit registers a lifecycle adapter (`mod/_savequit_main.gsc:39–40`,
`mod/_savequit_transit.gsc:5–15`); missing adapters return `capture: no adapter`
(`mod/_savequit_adapters.gsc:67–75`). Power dispatch also routes only to
TranZit (`:130–135`), and absent power getters produce an empty object
(`mod/_savequit_capture.gsc:258–262`). **Empty data on another map must not be
interpreted as an observed OFF state or absence of progression.**

Current diagnostics include `power`, `craftable:<id>`, and `character`
(`mod/_savequit_restore.gsc:92–140`),
`buildable-table:quest-unsupported` (`mod/_savequit_buildables_plan.gsc:23–25`),
and `buildable-table:shared-instances`
(`mod/_savequit_buildables_graph.gsc:45–47`). Some are report entries, not
terminal refusal. The `refuse:*` labels below are **proposed named hard gates**,
not diagnostics falsely claimed to exist. Detect them before any irreversible
world replay. Unsupported state must never disappear behind an empty capture.

### Matrix legend and shared acceptance

**G**: same generic mechanism can be reused, conditional on the stated check;
this means static reuse, never runtime acceptance. **A**: map adapter required.
**X**: outside current v6; proposed refusal label given. **U**: unverified,
withheld from compatibility claims. Each table row gives both evidence and a
remaining device check. Mixed labels distinguish ordinary possession from
world/quest state.

For every map, verify launch identity and map callback readiness before the
round gate; compare captured state before quit and after cold Android resume;
prove quit preserves, down/revive preserves, and game-over destroys the save.
Check NEW GAME never writes before a save, and saves cannot cross map/mode keys.
These are acceptance requirements, not experiments performed here.

### Die Rise (`zm_highrise`)

| Element | Classification, evidence and required work | Remaining in-game measurement |
|---|---|---|
| Power | A, X in v6: single switch waits for trigger then rotation, perk unpause, notifications and `power_on`; `H/zm_highrise.gsc:1112–1140`. No construction gate in this body. Proposed `refuse:highrise-power`. | Fresh OFF, saved OFF/ON, machine lighting and door consumers after replay; no double activation. |
| Buildables | A: same `_zm_buildables` family as TranZit; registers springpad, slipgun, keys, ekeys, sq_common, 13 declared pieces; `H/zm_highrise_buildables.gsc:8–19,23–55`. Custom trigger/buy/plant callbacks require audit, not a copied allowlist. | Partial/complete/held pieces, randomized placement identity, callbacks and surviving pickup after resume. |
| Wonder weapons / quests | G candidate for held slipgun weapon/ammo, A for constructed availability (`H/zm_highrise_buildables.gsc:35–50`); X for quest progression (`sq_common`, same file:19). Proposed `refuse:highrise-quest`; weapon restoration alone is insufficient. | Held/dropped/built-but-not-taken Sliquifier; quest state detection before save. |
| Doors / debris | G candidate for ordinary blockers; elevator doors are A, with distinct animation state (`H/zm_highrise_elevators.gsc:60–76,93–100`). Generic IDs/replay in `mod/_savequit_restore.gsc:320–335,375–395` do not cover those animations. | Inventory all ordinary door/debris IDs at init; compare collision/pathing and elevator door cycles. |
| Perks / machine slots | G player perks; A world assignment: randomized elevator perk structs, per-elevator `perk_type`, PaP and `perks_ready` (`H/zm_highrise_elevators.gsc:800–912`). | Freeze observed mapping, resume every slot, buy/use PaP and test Who's Who down/revive separately. |
| Special equipment | A springpad deployment: `triggerthink`, four parts (`H/zm_highrise_buildables.gsc:23–34`); current deployed replay requires a stock `place_fn` (`mod/_savequit_deployed.gsc:75–80`). Proposed X `refuse:highrise-deployed` until proven. | Place/pick up/use after resume; ownership and collision. |
| Position / spawn | G on stationary safe floor; A on elevator: machine/player transport cannot be represented by a world transform alone (`H/zm_highrise_elevators.gsc:36–52,293–299`). Proposed X `refuse:highrise-moving-elevator`. | Save on every floor, elevator cabin/roof, falling edge; choose explicit safe landing policy and validate it. |
| Round / counters | G scoreboard/round; A special schedule: `level.leaper_round_count`, `level.next_leaper_round` initialized and randomized after rounds (`H/zombies/_zm_ai_leaper.gsc:540–565`), absent from v6 schema. | Save before/after leaper rounds; next occurrence, count, free-perk reward and spawn speed/delay. |
| Transits | A elevators and keys, not a TranZit bus; elevator registry `H/zm_highrise_elevators.gsc:293–299`, keys `H/zm_highrise_buildables.gsc:51–55`. X moving transport until checkpoint policy approved. | Floor, direction, key usage and reachable paths across cold resume. |

A bounded adapter project is plausible for stationary checkpoints, ordinary
progression and a switch. Full fidelity also needs persistent machine mapping
and leaper schedule fields. This is not a one-function power patch.

### Buried (`zm_buried`)

| Element | Classification, evidence and required work | Remaining in-game measurement |
|---|---|---|
| Power | A, X in v6: one-way switch body, no build gate; `B/zm_buried_power.gsc:9–34` rotates switch, unpauses perks, notifies doors/client and sets power/clientfield. Proposed `refuse:buried-power`. | OFF/ON resume and all electrical consumers. |
| Buildables | A same buildable family, but many extra objects: `B/zm_buried_buildables.gsc:79–155,190–216,280–306` registers turbine/springpad/subwoofer/headchopper plus booze/candy/chalk/sloth/keys and quest objects. No blanket callback approval. | Partial/completed tables, each held piece, remaining spawn positions; prevent actor/inventory items being misclassified as benches. |
| Wonder weapons / quests | G candidate for held `slowgun_zm` (Paralyzer FX and registration: `B/zombies/_zm_weap_slowgun.gsc:14–29`); X time-bomb snapshot/quest state. Time-bomb custom enemy contract and saved globals: `B/zombies/_zm_weap_time_bomb.gsc:23–35,316–340,742–759`; detailed bodies in [buried.md](buried.md#part-b-burieds-time-bomb-the-stock-saverestore-the-game-already-ships). Proposed `refuse:buried-timebomb`, `refuse:buried-quest`. | Paralyzer heat/flight behavior, armed bomb, carried bomb, quest progress and refusal detection. |
| Doors / debris | G ordinary blockers; A Leroy barriers: separate `sloth_barricade` inventory and flags (`B/zombies/_zm_ai_sloth.gsc:588–624,628–701`). Generic zombie_door/debris scan misses that namespace. | Broken jail/other barriers remain traversable; reconstruct initial inventory and flag consumers. |
| Perks / machine slots | G player possession; A custom Vulture callbacks (`B/zombies/_zm_perk_vulture.gsc:23,180–182`), X unrepresented world reward/machine progression until inventoried. Random-slot mechanism is U, not assumed identical. | All machine/PaP identities, slots if any, Vulture behavior and free-perk/reward persistence. |
| Special equipment | A turbine plus springpad/subwoofer/headchopper (`B/zm_buried_buildables.gsc:109–128,190–216,280–306`); same ID is not proof of same callbacks. X active Leroy state (`B/zm_buried.gsc:2034–2108`). Proposed `refuse:buried-sloth-state`. | Deployment owner/health/use; Leroy jail/free/booze/candy actions, carried crawler and ability to continue interacting. |
| Position / spawn | G stationary transform; A maze layout affects reachability: randomized permutations and blocker pool (`B/zm_buried_maze.gsc:60–102`). Proposed X `refuse:buried-maze-state` until observed layout captured. | Save inside/outside maze and mansion; no entombment or reset of opened passages. |
| Round / counters | G round/score; A time-bomb round integration/custom registrations (`B/zombies/_zm_weap_time_bomb.gsc:23–35`) and map/actor state. Global round number is not that snapshot. | First resumed wave and ghost/reward timing; cross-check time-bomb refusal before mutation. |
| Transits | A fountain flags/teleports (`B/zm_buried_fountain.gsc:69–79,129,172–208,259–274`). Proposed X `refuse:buried-fountain-state`. | Both fountain directions, destroyed/intact state and safe destination during transition. |

The switch itself is cheap. A useful Buried run also changes barriers, actor
state, chalk and maze/fountains. Calling full Buried support a simple switch
adapter would hide those obligations. Start with a restricted adapter only if
all omitted progression can be detected and refused explicitly.

### Mob of the Dead (`zm_prison`)

| Element | Classification, evidence and required work | Remaining in-game measurement |
|---|---|---|
| Power | A design, X v6 `refuse:prison-afterlife-power`: independent interactions emit script-specific notifications (`P/zombies/_zm_afterlife.gsc:1717–1838`). Trip reward increments iteration and at 2 emits `unlock_all_perk_machines` (`P/zm_alcatraz_sq.gsc:1345–1357`); consumer damages all perk shockboxes (`P/zm_alcatraz_classic.gsc:275–285`). This proves all-perk unlock, not every electrical circuit. | Before/after first bridge round trip; distinguish all-perk unlock, local doors/gondola/laundry and any port-wide power behavior. |
| Buildables | A new capture traversal, X v6 `refuse:prison-craftables`: shield, packasplat, quest key, plane/refuel registrations (`P/zm_alcatraz_craftables.gsc:14–29`); framework stores `craftables_crafted`, `zombie_craftablestubs`, `.crafted` and shared inventory (`P/zombies/_zm_craftables.gsc:160–197,1286–1312,1579–1597`). Not TranZit `.built` state. | Solo shared part pickup, partial plane/fuel and complete shield/acid upgrade tables. |
| Wonder weapons / quests | G ordinary weapon possession only; X quest ownership `refuse:prison-quest`: Blundergat macguffins (`P/zm_prison_sq_bg.gsc:20,39–55`), soul catchers (`P/zm_alcatraz_weap_quest.gsc:17–55,398–404,471`). | Blundergat variants, Retriever/upgraded reward ownership and repeat acquisition prevention. |
| Doors / debris | G ordinary groups; A afterlife custom door handler (`P/zm_prison.gsc:124,1073–1156`) and nixie dock/key gates (`P/zm_alcatraz_sq.gsc:562–587`). X `refuse:prison-special-gate`. | Key, shockbox and quest door collision/pathing plus ordinary purchased groups. |
| Perks / machine slots | G player possession conditional on map revive semantics; A machine clientfields (`P/zm_prison.gsc:458–465`) and trip unlock above. X `refuse:prison-machine-power`. | Each local perk before/after unlock; down/afterlife/revive allowance and machine use, not just HUD perk icons. |
| Special equipment | A shield/craftables, afterlife identity and resources; `P/zm_alcatraz_craftables.gsc:45–57`, `P/zombies/_zm_afterlife.gsc:1717–1838`. X `refuse:prison-afterlife-state`; v6 solo revive fields cannot establish afterlife equivalence. | Shield health/owner, live versus afterlife transform, remaining afterlives and revival continuation. |
| Position / spawn | G candidate on prison floor; A bridge/player transport (`P/zm_alcatraz_sq.gsc:1186–1283`). X `refuse:prison-flight-state`. | Prison/bridge/afterlife spawn checkpoints; restore world gates before moving player. |
| Round / counters | G round/score; A trip iteration, fuel/piece/bridge state (`P/zm_alcatraz_sq.gsc:47–57,93–99,1345–1357`). Brutus-specific spawn handling (`P/zm_prison.gsc:1211–1226`) needs independent scheduling audit. | First resumed wave, Brutus locks and subsequent bridge/fuel cycles. |
| Transits | A designed checkpoint model for plane/return/fuel and gondola; plane state `P/zm_alcatraz_sq.gsc:1186–1244,1338–1360`; local interact model above. X `refuse:prison-transport-state`. | Each trip/return boundary and gondola stop; no duplicate plane or unusable return route. |

Needs a design before coding: local power plus unlock milestone, afterlife,
craftables and trip ownership. Preserve the project requirement of global power
after the first bridge visit as a port acceptance criterion; PC evidence here
establishes the narrower all-perk reward and its iteration condition.

### Origins (`zm_tomb`)

| Element | Classification, evidence and required work | Remaining in-game measurement |
|---|---|---|
| Power | A design, X v6 `refuse:tomb-generators`: six registered IDs (`O/zm_tomb_capture_zones.gsc:330–345`), ownership/counter/clientfield transitions (`:1362–1468`), PaP enable/disable (`:301–325`). Never a single boolean. | Every subset, lost/recaptured generator, PaP when all six held; save during capture/attack must refuse or reach a defined checkpoint. |
| Buildables | A craftables family, X `refuse:tomb-craftables`: drone, shield, four staffs, gramophone (`O/zm_tomb_craftables.gsc:38–72,198–315`); random gramophone item locations (`:17–33`). | Partial/shared/carried parts, randomized locations and complete callback effects. |
| Wonder weapons / quests | X `refuse:tomb-staff-quest`: staff owner/clientfield (`O/zm_tomb_craftables.gsc:1333–1342`), charger insertion/charge/ammo (`O/zm_tomb_main_quest.gsc:71–144`); four upgrade puzzles and eight-stage EE detailed in [stock-maps.md](stock-maps.md#origins-generator-power-craftables-and-quest-stages). | Every staff held/inserted/upgraded, owners, charger/reward state; detect partial EE before capture. |
| Doors / debris | G ordinary door/debris mechanism; map-specific bunker cleanup and price changes (`O/zm_tomb_utility.gsc:1432–1470`). A for quest gates/portals. | Initial inventory, deleted debris, flags, collision and generator-dependent routes. |
| Perks / machine slots | G player perks; A generator-enabled machines and box/PaP (`O/zm_tomb_capture_zones.gsc:1362–1426,301–325`); random perk pool/weights (`O/zm_tomb.gsc:1193–1202`). X unrepresented machine state `refuse:tomb-machine-state`. | Actual slots/pool outcome, power per machine, purchases and PaP after generator loss/recapture. |
| Special equipment | A drone and shield lifecycle; drone counters and state (`O/zm_tomb_craftables.gsc:67–72,198–221`); X `refuse:tomb-drone-state` until checkpoint defined. | Deployed/returning drone, shield health, pickup and later redeployment. |
| Position / spawn | G stationary transform only; A portal/gramophone dependency (`O/zm_tomb_craftables.gsc:290–315`), custom spawn failsafe (`O/zm_tomb.gsc:592–627`). X `refuse:tomb-portal-state`. | Main map versus elemental realm, safe exit availability, tank/robot hazard positions. |
| Round / counters | G round/score; A generator totals and map enemy selection (`O/zm_tomb.gsc:283,386`, `O/zm_tomb_capture_zones.gsc:1362–1468`). Mech body unavailable in this extraction. | Generator attack cadence and Panzer cadence before/after resume; do not derive schedules from round alone without proof. |
| Transits | A design for portal dependencies and moving transport; gramophone registration above is verified, tank state closure remains U. Proposed X `refuse:tomb-transport-state`. | Realm entrance/exit, tank stops/cooldown and in-motion save refusal. |

Origins requires a new checkpoint/state design for reversible generator
ownership, craftables and staff ownership/charging. It remains outside v6 even
if all six generators happen to be ON in a particular save.

### Nuketown Zombies (`zm_nuked`)

> **Shipped 2026-11-04: player-state-only adapter.** The measured launch tuple
> `zm_nuked` + `zstandard` + `nuked` is accepted and
> `mod/_savequit_nuketown.gsc` replays the player and the round (scoreboard,
> weapons, perks, equipment, position, spawn scalars). Machines/Pack-a-Punch are
> not restored and are named (`nuketown-machines`); doors and debris are named
> (`nuketown-doors`, `nuketown-debris`). Debris capture reads the `script_flag`
> the stock custom debris function sets, because Nuketown keeps the trigger in
> place; the mapents extraction in `RECON.md` shows every Nuketown debris
> declares one. Unrepresentable player loadout and all
> saved map progression are refused before mutation. The table below still
> describes the work needed for a full world restore; none of its U rows is
> closed by this step.

| Element | Classification, evidence and required work | Remaining in-game measurement |
|---|---|---|
| Power | A small map model: standard mode sets `power_on` (`N/zm_nuked_standard.gsc:21`); machine availability still independent. Proposed v6 gate `refuse:nuked-machine-state`, not a fabricated buildable power switch. | Fresh solo power and every delivered machine; actual port mode selection. |
| Buildables | U: no map buildables owner in this patch's inventoried server filenames; absence from patch is not absence from loaded base/common scripts (inventory JSON). X `refuse:nuked-uninventoried-buildables` if runtime discovery finds any. | Enumerate all runtime buildable/craftable registries; absence must be observed. |
| Wonder weapons / quests | G candidate for ordinary weapon/ammo registry; U map-specific quest completeness: patch inventory contains map/perk/standard modules but no dedicated quest owner. X `refuse:nuked-uninventoried-quest` for any discovered state. | Actual weapon registry, variants/ammo, map extras and no repeat acquisition caused by resume. |
| Doors / debris | G candidate ordinary blocker route (`mod/_savequit_restore.gsc:320–335,375–395`); N patch inventory is not a mapents inventory. No exact group counts asserted. | Capture initial authored/runtime IDs, buy each door/debris and compare flags/collision/pathing. |
| Perks / machine slots | A mandatory: five machine definitions, randomized solo revive and other machine structs (`N/zm_nuked_perks.gsc:21–40,46–94`); random selection/delivery (`:138–164`), physical placement/trigger/power (`:166–240`). Player perks alone are insufficient. | Preserve observed machine→slot mapping and delivered set, Quick Revive removals, future arrival and PaP. |
| Special equipment | G candidate ordinary equipment IDs; U extras until runtime registry audit (same patch inventory and v6 schema). Proposed X `refuse:nuked-unknown-equipment`. | Carry/use/replenish every registered item; distinguish unsupported special deployables. |
| Position / spawn | G candidate fixed-floor transform; initial gate callback exists (`N/zm_nuked.gsc:102,372`). Machine blockers change placement (`N/zm_nuked_perks.gsc:205–220`). | Cold resume each accessible area, avoid in-flight arrival damage and recreated blockers. |
| Round / counters | G round/score; A delivery schedule: thread-local random target round (`N/zm_nuked_perks.gsc:138–143`) and five arrival ranges plus random wall-time delays (`:370–384`), absent from schema. | Resume between and at arrival thresholds; no instant catch-up burst, duplicate or reordered machines. |
| Transits | U: no dedicated map transport owner in patch inventory; delivery vehicle is verified (`N/zm_nuked_perks.gsc:166–199`) and is not proof of player transport. Proposed X `refuse:nuked-unknown-transit` if discovered. | Inventory usable player transport; delivery continues from a defined stationary checkpoint. |

Best first candidate for a **bounded map adapter**, conditional on runtime
inventory closing the U rows. It still needs machine mapping/delivery state
and control over stock initialization. Current v6 has no such fields; a clean
versioned extension or explicit map checkpoint payload is required. Do not
re-roll machine positions on resume.

### Additional native asset: `zm_transit_dr`

Do not conflate this distinct asset with the already validated Green Run Diner
survival zone. `D/zm_transit_dr.gsc:199` sets default `zcleansed`;
`D/zm_transit_dr_gamemodes.gsc:14–16` registers `zcleansed` at `diner`.
`D/zm_transit_dr.gsc:40–53` declares weapon progression and `:232` installs its
initial wait callback. Thus it is an additional mode-bearing asset, not
proof of another solo classic survival map.

| Element | Classification and evidence | Remaining in-game measurement |
|---|---|---|
| Power | X mode out of scope; no power behavior inferred from filename (`D/zm_transit_dr_gamemodes.gsc:14–16`). | Identify any Android solo survival override and its actual power model. |
| Buildables | X same mode gate; common `_zm_buildables` appears in inventory but does not establish live map registration (inventory JSON). | Runtime registry only if scope changes. |
| Wonder weapons / quests | X weapon progression differs (`D/zm_transit_dr.gsc:40–53`). | Verify mode's progression rules if ever admitted. |
| Doors / debris | X mode gate; no mapents extracted for D (inventory limitation). | Initial runtime inventory if scope changes. |
| Perks / machine slots | X mode gate; common perk script inventory is not a slot layout. | Actual machines/power if a solo override is supplied. |
| Special equipment | X mode gate; included common equipment scripts do not prove possession rules (inventory JSON). | Runtime registry for any admitted override. |
| Position / spawn | X mode gate despite initial wait callback (`D/zm_transit_dr.gsc:232,731`). | Spawn/team identities and actual map key. |
| Round / counters | X progression mode does not establish the solo inter-round contract (`D/zm_transit_dr.gsc:40–53,199`). | Confirm whether an inter-round save boundary exists in any override. |
| Transits | X mode gate, no transport proof from shared TranZit script names. | Actual traversability only if scope changes. |

Proposed named refusal for all these rows: `refuse:mode-zcleansed`. Grief,
Turned and co-op remain outside this task; no code for them is proposed.

### Work order and explicit v6 decision

This is a relative engineering order inferred from the evidence, not measured
implementation time or a promise of map acceptance:

1. **Nuketown**: close runtime inventory gaps, then adapter for observed machine
   mapping/delivery and fixed-floor checkpoints. Smallest evidenced subsystem
   set; not supportable by replaying a global power flag alone.
2. **Die Rise**: reuse buildable capture selectively; adapter for switch,
   machine assignments, elevator checkpoints and special-round schedule.
   Restrict moving elevators/quests with detectable hard refusals first.
3. **Buried**: switch adapter is small, but full usable-map support is larger:
   Leroy barriers/state, chalk/inventory, maze/fountains, equipment callbacks
   and time bomb exclusions. A restricted adapter is possible only after
   detecting every omitted state; otherwise design the extra checkpoint data.
4. **Mob**: design afterlife/local power plus trip unlock, craftables and plane
   return loop, then implement adapters. Not a simple extension of TranZit.
5. **Origins**: design generator loss/recapture, staffs/charging/ownership,
   craftables and realm/transport checkpoints first. Broadest dependency set.

**Simple-adapter candidates:** Nuketown and a deliberately bounded Die Rise,
where “adapter” includes explicit persistent map data and initialization hooks,
not merely a boolean setter. Buried's power-only slice fits this category;
full Buried does not yet have proven closure. **Design required:** Mob and
Origins, plus full Buried if actor/maze/time-bomb progression is included.
**Outside current v6:** all five unaccepted maps, especially Die Rise/Buried
power, Mob and Origins; `zm_transit_dr`/Turned remains outside solo scope.
No native patch blocker is demonstrated. Continue on the GSC/data route.

### Unverified

- Android's actual scripts/overrides and live registries for every non-Green-Run
  map; all G/A classifications remain conditional on those observations.
- Base-zone-only state outside the six inspected patch zones, exact door/debris
  inventories for Die Rise/Buried/Nuketown, and world machine slot mechanisms
  not evidenced above. Missing artifact/body is not evidence of no mechanic.
- PC all-perk unlock versus the user's stronger MotD global-power requirement
  on the port; exact first-visit versus return/reward timing and circuit scope.
- Full closure for box/PaP transactions, perks with death/afterlife behavior,
  special-round scheduling, held/deployed equipment health, and quest progress.
  Quest capture currently empty cannot enforce the proposed hard refusals.
- No reviewed map can yet be said to need *only* an adapter with zero schema,
  initialization, or capture changes. All proposed refusal labels need detection
  paths before a limited-support release can be accepted.

#### Next three concrete experiments

1. **Android inventory/parity census, Nuketown first.** In a separately planned
   diagnostic run, record package/mod hashes, launch map/mode/startlocation,
   initial gate callback, both buildable/craftable registries, equipment/weapon
   lists, live door/debris identities and machine→slot/power/delivery state.
   Compare to this PC inventory. Missing diagnostics fail the experiment.
   Repeat the same census on Die Rise/Buried/Mob/Origins before adapters.
2. **Nuketown and Die Rise random-state checkpoint probe.** Record machine
   assignment and next-arrival/leaper scheduling before an inter-round quit;
   cold restart, compare initialized state at the held gate without replay.
   Then, in the future adapter test, require exact saved assignment and next
   event after resume. Record thread ownership to determine which stock
   initializer must be held/replaced. Do not accept random regeneration.
3. **Map-specific state transition probes.** On Buried compare barriers/Leroy,
   maze/fountain before/after a change; on Mob compare each powered machine,
   shockbox, door and gondola before plane, at bridge and after return/reward;
   on Origins record all six generator flags/counters, PaP and machine power
   before loss and recapture. Choose stationary checkpoints from observed
   transitions, then test quit/down/game-over lifecycle and cold Android replay
   separately for each admitted state. No deployment was executed by this task.
