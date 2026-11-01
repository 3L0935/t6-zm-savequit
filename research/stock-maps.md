# Stock BO2 map conventions and restore boundaries

Verified 2026-10-29 on owned **T6 PC x86 fastfiles**, not the Android/Wii U
build. This is a static source/data inventory, not an implemented or runtime
validated restore. Scope: TranZit, Mob of the Dead and Origins; other stock
maps are inventoried by filename only. This report narrows the stock-map
inventory gap in RECON §2.7 to three of the seven native base/patch pairs;
four pairs remain unassessed.

## Evidence and reproduction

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
  /home/elo/SSD2TB/Games/pluto_t6_full_game/zone/all/{zm_transit,zm_transit_patch,zm_prison,zm_prison_patch,zm_tomb,zm_tomb_patch,patch_zm}.ff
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
  --zone-dir /home/elo/SSD2TB/Games/pluto_t6_full_game/zone/all \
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

## Fastfile inventory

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

## Shared round and door conventions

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
`start_of_round`. See [resume-sequence.md](resume-sequence.md) for the full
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

### zm_prison: 19 triggers, 17 target groups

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

### zm_tomb: 7 triggers, 7 target groups

| Exact target | Trigger count | Entity block lines | Effective script_noteworthy after door_init [1] |
|---|---:|---|---|
| `door_bunker_1` | 1 | `E/zm_tomb:19969` | `default` |
| `door_bunker_3a` | 1 | `E/zm_tomb:20075` | `default` |
| `door_bunker_4b` | 1 | `E/zm_tomb:20094` | `default` |
| `door_bunker_3b` | 1 | `E/zm_tomb:20254` | `default` |
| `door_bunker_2` | 1 | `E/zm_tomb:20633` | `default` |
| `door_bunker_4a` | 1 | `E/zm_tomb:20652` | `default` |
| `door_bunker_5` | 1 | `E/zm_tomb:22123` | `default` |

### zm_transit: 22 triggers, 17 target groups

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

## TranZit: power, built items, quest inventory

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

## Mob of the Dead: distributed power, craftables and quests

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

## Origins: generator power, craftables and quest stages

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

## Generic versus map-specific, compared with DLC5

DLC5 evidence is the separate BO1/WaW mobile package described in RECON §2.7
and [resume-sequence.md](resume-sequence.md); this task does not relabel those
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

## Unverified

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
