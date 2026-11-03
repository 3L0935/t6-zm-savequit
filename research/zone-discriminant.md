# TranZit launch identity and survival sublocations

2026-11-03. Owner: task `e534f76d-bed2-48c7-9ad8-3175ee92b81a`.
Implementation update 2026-11-03: schema v6 stores raw asset, UI mode and location; the map-start gate compares them before restore. Device validation remains open. The original research below describes the evidence and experiments.

## Decision

Use **asset key + effective mode + effective start location**, not mapname alone
and not location alone. The stock dispatch explicitly maps both TranZit and
Bus Depot to location `transit`: their modes differ (`zclassic` versus
`zstandard`). Town and Farm use `town` and `farm`. Diner's Android launch
identity is **not established by this PC corpus**; refuse an unrecognized
combination before restore rather than invent a `diner` alias.

This is an offline-supported design, not Android acceptance. The three ordered
experiments below must establish actual launch values and availability at the
round gate. Version 6 deliberately refuses replay of earlier saves; no migration is provided.

## Evidence boundary and source notation

These are decompiled **PC x86 T6 fastfile script assets**, not decompiled
Android aarch64 code and not proof of which override the port loads.
All line references below are to the actual extracted files under `artifacts/`.
The abbreviated roots are:

- `P = artifacts/pc-round-source-recovered/source/patch_zm/maps/mp`
- `T = artifacts/deployed-replay-transit/source/zm_transit_patch/maps/mp`

Thus `T/zm_transit_gamemodes.gsc:23` means
`artifacts/deployed-replay-transit/source/zm_transit_patch/maps/mp/zm_transit_gamemodes.gsc:23`.
Recovery provenance: `research/pc-round-source-recovery.md`,
`research/gsc-sources.md` and the two corresponding `artifacts/*/manifest.json`
files. `artifacts/` is ignored and must be present to reproduce this inspection.
The TranZit patch fastfile SHA-256 is
`71668a58dd0aa278f6cf47a5a579588c92279b6d98e7d61dbc345c0dde1f4d5b`
(`artifacts/deployed-replay-transit/manifest.json`). Key source SHA-256:

| Source | SHA-256 |
|---|---|
| `P/zombies/_zm.gsc` | `eecd7660136b90c904ec25ae6dd4d01a1b96feb0e5aa1a497fe003d6e2e4f0ce` |
| `P/gametypes_zm/_zm_gametype.gsc` | `ebd151a6d98ba0d6fad5c68070a4b547be5c852af16e895badc9783747c80140` |
| `T/zm_transit_gamemodes.gsc` | `babc2711b25054cc3da4c1eafe4114e0f595b4f29c03cc6a0ae0dba8a2afd313` |

REA was not needed: the requested script dispatch is readable in the existing
extracted corpus. No binary-runtime claim is made, and there is no new REA
Evidence id. The reported Town/lobby failure is task-provided device evidence,
not a newly captured log in this task. Doors are excluded by the brief's
measured collision; no door fingerprint was reconsidered.

## Offline-proven launch matrix

Values here are **dispatch keys**, not observations of Android dvars.
`T/zm_transit_gamemodes.gsc:23-29` registers these exact combinations.
`P/gametypes_zm/_zm_gametype.gsc:410-416,441-447` selects callbacks using the
location dvar, falling back only for an empty string to the map default.

| Launch | Asset context | Mode key | Location key | Selected script |
|---|---|---|---|---|
| TranZit bus | `zm_transit` | `zclassic` | `transit` | `zm_transit_classic` (:23) |
| Bus Depot survival | `zm_transit` | `zstandard` | `transit` | `zm_transit_standard_station` (:24) |
| Farm survival | `zm_transit` | `zstandard` | `farm` | `zm_transit_standard_farm` (:25) |
| Town survival | `zm_transit` | `zstandard` | `town` | `zm_transit_standard_town` (:26) |
| Diner | Not established for the port | Unknown | Unknown | No registration in :23-29 |
| Arbitrary modded map | Package-defined, requires observation | Unknown | Unknown | Cannot infer from stock dispatch |

The station script precaches `zm_collision_transit_busdepot_survival`
(`T/zm_transit_standard_station.gsc:11-14`), establishing the Bus Depot meaning
of the station callback. Do **not** rename its launch key to `busstop` or
`station`: those are different namespaces. The client gump presentation maps
both `transit` and `busstop` to `busstation`
(`T/clientscripts` is not the root for this file; its full path is
`artifacts/deployed-replay-transit/source/zm_transit_patch/clientscripts/mp/zm_transit_gump.csc:48-56`).
That presentation alias is not a server dispatch registration.

## Closed candidate inventory

This table closes the candidate set for this investigation. New candidates
require their own evidence; none of the rejected fallbacks authorizes restore.
Costs describe algorithmic reads, not measured timings. `?` means no static
value is established, not absence or false. Columns list TranZit / Town / Farm /
Bus Depot / Diner / arbitrary mod in that order.

| # | Candidate and expected values | Source and interpretation | Stability / read cost / decision |
|---|---|---|---|
| C1 | `getdvar("mapname")`, `level.script`: common `zm_transit` context for first four; Diner runtime ?, mod package key ? | `P/gametypes_zm/_zm_gametype.gsc:76` uses `level.script` as map name. `research/map-key-dlcs.md`, Evidence, documents the mobile-supplied nine-name `mapname` guard and its limits. Shared context cannot separate survival. No independent mapname variant is established here. | Asset scope only; gate timing requires E1. One dvar/field read. Retain base key, reject as sole discriminator. |
| C2 | `ui_zm_mapstartlocation`: `transit / town / farm / transit / ? / ?` when selecting the proven callbacks | `T/zm_transit_gamemodes.gsc:23-29`; `P/gametypes_zm/_zm_gametype.gsc:84-89,410-416,441-447` | Used at precache/main dispatch, before player-dependent state. One dvar read. Cannot separate bus and Bus Depot alone. Raw empty allowed by stock fallback; E1 checks actual port values/staleness. |
| C3 | `level.scr_zm_map_start_location` and `level.default_start_location`: cached raw C2; default `transit` for all first four | `P/zombies/_zm.gsc:75` copies without normalization; `T/zm_transit.gsc:207-208` sets defaults. `P/zombies/_zm.gsc:5267-5270` normalizes empty/`default` in a consumer. | Cached during `_zm::init`, before its initial-round callback (:3400-3401). Field read O(1). Default alone collides; cache is preferred over a later mutable UI read once E1 validates it. |
| C4 | `ui_gametype`, `level.scr_zm_ui_gametype`, `g_gametype`: dispatch expects `zclassic / zstandard / zstandard / zstandard / ? / ?` for UI mode; exact native `g_gametype` per port launch remains ? | `P/zombies/_zm.gsc:73,77-80` caches UI mode and separately reads native mode; `P/gametypes_zm/_zm_gametype.gsc:77-82` handles empty UI mode; matrix above establishes UI dispatch combinations. | O(1); initialized before gate in stock `_zm` path. Native mode is corroboration, not an assumed alias for UI mode. Pair cached UI mode with C3. E1. |
| C5 | `ui_zm_gamemodegroup`, cached group: bus classic predicate true iff raw group is `zclassic`; per-zone device strings otherwise ? | `P/zombies/_zm_utility.gsc:23-40` implements `is_classic` from group, `is_standard` from UI mode; `P/zombies/_zm.gsc:74` caches group | O(1), early but potentially contradictory UI state. Log/check consistency, do not replace mode/location with this binary predicate. E1. |
| C6 | Game-mode storage `get_gamemode_var("mode"/"location")`: initialized from C2/C4 with defaults, exact gate values ? | `P/gametypes_zm/_zm_gametype.gsc:77-91` uses `set_gamemode_var_once`; :429 passes stored values to entity filtering, while :441 reads raw UI location again | O(1) lookups; write-once semantics may preserve earlier state, so not an independent authority. Compare with cached fields in E1, refuse disagreement. |
| C7 | Bus entity, `level.the_bus`, `zone`, `ismoving`: classic sets reference; survival absence at gate not proven; Diner/mod ? | `T/zm_transit_classic.gsc:91-96` assigns `getent("the_bus","targetname")`, starts initialization. `T/zm_transit_bus.gsc:32-49` starts stationary (`ismoving=0`, `zone="zone_pri"`) | Field read O(1), entity lookup native cost unmeasured. Moving bus is false even in valid TranZit at setup; road zone changes with travel. Exclude identity fallback. E2 establishes reference/entity timing and survival leftovers. |
| C8 | `power_on`, `switches_on`: mutable in TranZit; Town/Farm force power after blackscreen; Bus Depot sets power after blackscreen; Diner/mod ? | `T/zm_transit_power.gsc:43,63-68,87-90`; Town :35-38, Farm :31-35, station :32-35 in their `standard_*` files | O(1) guarded flag lookup; asynchronous blackscreen initialization, no common gate value proven. Same ON state possible across launches. Restore preflight requirement, never identity. E2. |
| C9 | Survival objects, objectives/triggers, collision models, enabled zones: Town model vs station model; Farm zones; counts and Diner/mod ? | `T/zm_transit_standard_town.gsc:29-34`; station :26-31; Farm :27-33. `P/gametypes_zm/_zm_gametype.gsc:110-130` filters entities by mode/location; :228 onward implements standard object setup | O(N) scan, requires completed filtering/setup and package-specific naming. Consequences of selected mode/location, not a proven complete classifier. E2. No generic objective-id discriminant established. |
| C10 | Player initial/respawn structs and origin: matched tokens `zclassic_transit / zstandard_town / zstandard_farm / zstandard_transit / ? / ?`; actual origins/counts ? | `P/gametypes_zm/_zm_gametype.gsc:1363-1396,1443-1464` matches mode + location in structs; initial spawn falls back to `initial_spawn_points` | O(S × tokens), origin requires spawned player and changes in play. Exclude identity fallback; it merely consumes the same keys. E2. |
| C11 | Player count / solo flag: solo target one player for every supported launch, Diner/mod also not differentiated | `P/zombies/_zm.gsc:326-327` sets solo flag, :1965 uses count==1 AND solo flag | Array/count read, flag lookup; count is time-dependent (connection/spawn). Eligibility check only, no geographic information. E2. |
| C12 | DLC/zone/package key: nine authored DLC5 basenames distinct from stock, arbitrary mod collision unknown; no survival sublocation separation | `research/map-key-dlcs.md`, Evidence (manifest `research/evidence/map-key-dlcs.json`); mobile-supplied `zzz_protoround` mapname read :11, guard :13, callback :16 as recovered there | One base-key read; loader assignment and mount provenance not established by basename. Folder `dlc5` collides across nine maps. E3; never substitute package folder for sublocation. |

## Proposed save identity and refusal point

Design recommendation for a future schema revision (v6 only if that is still
the next version when implemented): declare identity fields together in the
schema, round-trip them offline, and include them in the committed payload.
Use a versioned identity namespace and separate fields, avoiding ambiguous
string concatenation:

- `map`: existing canonical asset key.
- `context_kind`: `stock-launch-v1` or a declared custom provider namespace.
- `context_mode`: effective cached UI mode.
- `context_location`: effective cached start location.

For the stock provider, read the cached fields only after they exist. Resolve
empty/`default` location through the declared default, consistent with stock
spawn consumers; resolve empty mode through the declared default. Record raw
values, defaults and resolved values in diagnostic output. **Do not silently
convert `busstop`/`station` to `transit`**. Stock dispatch fallback does not
normalize `default` everywhere, so a default-derived identity is eligible only
after E1 establishes actual callback selection and agreement on that launch.
A nonempty disagreement between raw dvars, cached fields or active game-mode
storage is an unresolved launch, not a reason to select the convenient value.

The four recognized tuples in the matrix form the initial stock allowlist.
Equality of map alone or location alone never grants eligibility. Group/native
mode disagreement must be diagnosed and resolved before accepting a provider;
this report does not specify invented mappings for those values.

Compare saved and live identity before starting the restore transaction, before
any world/player write, consumption of the save, or irreversible-entry marker.
Also bind the resulting identity into the restore plan and recheck it before
execution. Current `mod/_savequit_restore.gsc:23-29` plans, applies, then calls
`apply_irreversible`; inserting a check only at the last call is too late.
Refusal retains committed save and permits a clean fresh launch, with a clear
context mismatch message, rather than calling `exitlevel` after mutation.
Identity does not replace power/craftable compatibility checks: preflight them
before entering restoration as well.

An old save lacking context cannot be safely inferred from power, doors, bus
or player position. For shared `zm_transit`, refuse automatic resume and retain
it for an explicit migration process outside this research scope. Do not delete
or relabel it as TranZit merely because the asset name matches.

For arbitrary modded maps, missing mode/location must not become `transit`.
Keep generic capture/replay available through an explicit custom identity
provider (or a validated package declaring a single-context `asset-only-v1`
identity). Match provider namespace, package/map key and context exactly. If no
such declaration exists, capture may remain available but automated replay is
ineligible: preserve save, show unsupported identity, continue fresh. Two
missing signals do not prove two launches equivalent. An authored DLC5 basename
can supply asset identity after E3, not authentication of arbitrary packages
reusing that basename. Diner follows the same unknown-provider rule until its
port dispatch and observed tuple are established; do not mark it accepted from
a client label alone.

## Unverified

No device experiment below has been run by this task. Each proposed probe is
a separate, explicitly planned test-run change, not permission to deploy now.
Log with `logprint` into the active match's `games_mp.log`; use tagged lines
with build/package digest, launch label, stage and timestamp. Represent
undefined fields explicitly, guard all flags/fields, and do not initialize
missing game state just to inspect it. Do not alter launch dvars during a run.

### E1 (first): launch-key and timing matrix, C1-C6

Write a temporary diagnostic hook that emits one line **per candidate** at:
loose-script init, initial-round gate before restore, first player spawn, and
one second after spawn. For C1 write raw mapname and level.script; C2 raw
location; C3 cached location and default; C4 UI/native/cached/default mode;
C5 raw/cached group; C6 stored mode/location, using guarded supported access.
Read these values back from the device log, not from host configuration.

Launch TranZit, Town, Farm, Bus Depot and Diner solo, twice each, including
TranZit -> Town -> TranZit without clearing UI state. Log which map/location
callback actually executes, using a nonmutating trace in the loaded provider
if fields disagree. Expected first-four tuples are the offline matrix, not
assumed values for Diner. Success requires identical effective identity by the
gate across repetitions and actual callback agreement. Missing Diner launch
option is itself recorded, not replaced with a guessed dvar launch. This is
the deciding experiment for the proposed provider and default handling.

### E2 (second): consequences and negative discriminants, C7-C11

In a separate diagnostic run of each launch from E1, write one tagged record
per candidate at gate, spawn and +1 s. C7: entity count for targetname `the_bus`,
reference definedness, guarded bus zone and ismoving; C8: flag definedness and
values for power_on/switches_on; C9: collision models listed above, enabled
farm zones and counts of named game objects/triggers after filtering; C10:
initial_spawn/player_respawn_point counts and matching script_string tokens,
then chosen player origin; C11: connected player count and solo flag. Read
records from games_mp.log and compare against actual location on screen.
On TranZit additionally read C7 after bus departure and C8 after toggling power
in the planned run: their changing values disqualify persistent identity.
Do not infer absent entities before setup is complete. This experiment measures
candidate availability/collisions, not a fallback authorization.

### E3 (third): custom/DLC identity and safe mismatch

For C12 write the C1-C6 diagnostic records on two launches of the same DLC5
map, then a different DLC5 map, recording loaded package/zone paths when the
loader exposes them. Repeat with an intentionally missing context signal in a
controlled custom-map fixture. Read raw and effective values and package
hashes; require stable distinct keys or leave provider unverified. Never assign
a package from its display name alone. This extends the three loader tests in
`research/map-key-dlcs.md`, it does not claim they already passed.

Once a future implementation exists, use copies of a committed save to test
TranZit -> Town/Farm/Bus Depot/Diner, reverse direction, and absent-provider
cases. Read refusal logs before any restore-entry marker, confirm no player or
world replay and no forced lobby exit, then verify the original committed
payload/generation is unchanged and still resumes in its matching launch.
These are acceptance requirements; this document fixes neither the measured
failure nor the Android implementation.
