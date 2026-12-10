# Buildables and craftables: TranZit replay, deployed equipment, the shared craftables layer

TranZit buildables (replay contract and deployed equipment) and the shared craftables layer used by Mob of the Dead and Origins.

This file merges former standalone research documents, one part each. Section numbers carry the part letter (`§B.3` is section 3 of part B); a bare `§n` inside a part refers to that part. Short aliases defined in a part preamble (for example **AF**, **AL**) keep pointing at the part they name.

| Part | Former file | Subject |
|---|---|---|
| A | `buildables.md` | Buildables: PC stock evidence and remaining work |
| B | `buildables-deployed-replay.md` | Deployed buildables: stock PC replay boundary |
| C | `craftables-shared.md` | Craftables on Mob of the Dead and Origins: one shared layer, one table of rows |

## Part A: Buildables: PC stock evidence and remaining work

> Update 2026-11-03: schema v6 supersedes the historical v5 replay gate described below; v5 saves are also refused for replay. See `research/restore.md` (part C).


This document combines static PC x86 script evidence and offline implementation
notes. Neither establishes an in-game result or Android runtime behaviour.

The core source root `C` is
`artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/zombies/`.
The TranZit source root `T` is
`artifacts/buildables-evidence/source/zm_transit_patch/maps/mp/`. Both are
ignored generated artifacts, not shipped game code. Regenerate `T` with
`tools/gsc_sources.py` and the two TranZit FFs as described in
`research/stock-maps.md` (part A); this run extracted 97 scripts with zero errors.

### Stock representation

- `C/_zm_buildables.gsc:129-156` registers definitions by name in
  `level.zombie_buildables`. `:1342-1425` creates a stub with `equipname`,
  origin, angles, targetname, and `buildablezone`, and appends it to
  `level.buildable_stubs`. `:1250-1299` creates that zone and its piece
  instances. Thus the name alone does not distinguish multiple tables.
- `C/_zm_buildables.gsc:206-246` stores each definition's buildable name,
  model name, spawn definitions, part name and slot. `:1439-1445` identifies
  pieces by buildable and model names and sets their `built` flag;
  `:1499-1507` tests every flag. Reused or multiple generated pieces require
  additional identity handling (`:1274-1291`).
- `C/_zm_buildables.gsc:1117-1200` spawns and removes a piece's model and
  trigger. Spawn at an explicit origin applies `drop_offset` (`:1136-1141`),
  which must be accounted for when preserving observed model coordinates.
  `:561-595` stores carried pieces by slot.
- `C/_zm_buildables.gsc:1535-1585` builds pieces, updates visible model
  parts, completes the stub and invokes the map callback when complete.
  `:1617-1629` sets both built flags, the ledger and notifications. Calling
  only the flag setter skips those effects.
- TranZit registers the turbine and its three model IDs in
  `T/zm_transit_buildables.gsc:11-25,62-73`; its table also associates
  `equip_turbine_zm` (`:215-217`). Its plant callback updates an extra model
  part (`:295-318`), so the generic build call alone misses map behaviour.
- Deployed equipment is separate from the table. `C/_zm_equipment.gsc:515-562`
  calls the registered placement function and emits `equipment_placed`.
  `C/_zm_equip_turbine.gsc:20-25,63-80` registers `placeturbine`; its watcher
  assigns `player.buildableturbine`, starts deployment and emits
  `turbine_deployed`. Calling a placement function without the associated
  ownership and notification path cannot be assumed equivalent.
- `T/zm_transit_sq.gsc:341-387,428-528` stores turbine and zone references
  in quest state and waits on deployment/cleanup notifications. A save must
  use stable identifiers for those references and restore the relevant
  listeners and branch; serializing the references themselves is invalid.

### Historical implementation status (superseded by Implementation increments below)

A standalone capture helper in `mod/_savequit_buildables_capture.gsc` now
counts built pieces by model for each `(equipname, rounded origin)` table and
counts carried pieces by model. It rejects malformed or colliding table IDs.
The source-level offline harness exercises empty, partial, complete and carried
examples. The helper is **not wired into the save format or restore**; schema
migration, stock replay, shared-instance validation and device tests remain open.

`mod/_savequit_buildables_preflight.gsc` adds an isolated, conservative check
for a single live table. It refuses a model count between the live count and
the full model count, and refuses piece buildable names different from the
table name. The source-level test in `tools/lib/gsc_restore_tests.py` covers
empty, partial, complete, impossible and inconsistent inputs. It does not
establish feasibility across tables that share piece instances, and is not
called by the restore path.


#### Count-based replay constraints (PC x86)

The selected approximation records counts by model, not entity identity. In
`C/_zm_buildables.gsc:1439-1445`, one call to
`buildable_set_piece_built` marks every matching `(modelname, buildablename)`
in the zone. Consequently a replay must validate its resulting counts and
reject a payload that requests a count the stock setter cannot represent; it
cannot assume each call advances the count by exactly one. The stock
`player_build` path invokes this setter and then destroys the carried piece
(`:1535-1550`). A carried piece must therefore be restored after table replay:
`player_take_piece` drops any piece already occupying the same slot
(`:789-817`). These are static PC source observations, not device validation.

The executable schema registry is `mod/_savequit_schema.gsc`; the Python
`ROWS` in `tools/lib/savequit_contract.py` is parsed from that file. A format
change must preserve that single source and update both runtime and offline
version handling. No count-based implementation is claimed by this note.

The restore report now includes `buildable-table:missing` for every current
schema v3 save. This identifies the absent table payload without aborting the
other restore operations. It is not table capture or restoration, and the
schema has not been bumped. Quest-branch detection is also not implemented.

#### Replay ordering still to establish

PC x86 stock `C/_zm_buildables.gsc:789-817` takes a piece by unspawning it,
running its pickup callback and occupying the player's slot; `:819-836`
destroys the piece and clears that slot. `:1214-1218` shows that destruction
only invokes the destroy callback, whereas `:1183-1200` removes the model
and unregisters its trigger. Thus invoking `player_build` directly on a
ground piece leaves its model and trigger behind, and taking it first can
drop an already held piece (`:794-800`). In addition, the same generated piece
can be reused by multiple zones (`:1274-1291`), while `:1439-1445` matches
pieces by model and buildable name rather than by slot index. The supplied
stock bodies do not establish an ordering that preserves a pre-existing held
piece and disambiguates shared instances during replay. A safe implementation
must resolve and test those cases instead of directly replaying the flags.

The next three experiments are: (1) inventory shared piece references and
duplicate model names across live table zones; (2) exercise stock take/build
with a nonempty player slot and verify callback, model and trigger effects;
(3) test the resulting replay order and schema migration offline, then run the
device protocol below on PC and Android. These are unresolved engineering
questions, not proof that the stock route is impossible.

The existing craftable flag restore now reports an unknown ID as
`craftable:<id>` and continues planning known IDs. This only concerns the old
boolean ledger. It does not capture or replay table pieces, carried pieces or
deployed equipment. The save schema remains version 3 and no migration for
buildable state has been implemented. Existing saves explicitly report the
absence of this state. Do not treat this change as buildable restoration.

The stock PC `player_build` entry consumes piece objects and calls
`player_destroy_piece` before updating model parts and finishing the table
(`C/_zm_buildables.gsc:1535-1585`). A replay must first resolve the saved
identity to the correct live piece objects and account for their current
location; this mapping has not been implemented or verified. The stock
equipment placement path obtains its origin from a placement object and emits
`equipment_placed` after the registered callback
(`C/_zm_equipment.gsc:515-562`); calling the callback alone omits that path.
The capture and replay ordering and persistence budget remain open engineering
work, not evidence that these operations are impossible.

### Unverified

No buildable capture has been integrated into saves; restoration, version
migration, and device validation have not been implemented. Identity collisions, deployed-equipment
lifetime and branch re-entry remain open. In particular, no generic method is
established here for every custom map or for rebuilding quest listeners.

Next experiments:

1. Trace all TranZit equipment placement callbacks and their owner, lifetime,
   inventory and notification effects; identify a stock replay entry point.
2. Inventory duplicate stubs and shared/generated piece instances, including
   bus attachments, and test a stable table/piece identifier against map data.
3. Implement schema migration and replay with offline regression tests; then
   perform isolated PC and Android runs capturing, quitting and resuming with
   ground pieces, a partial table and an active deployed turbine. Verify power,
   inventory and quest listeners as well as visible objects.

For the device run, use a disposable backed-up profile, record the map, build
hash and each table and piece location, then save at the round boundary and
quit. Relaunch the same save and compare ground pieces, carried slots, partial
and complete tables, deployed turbine position and power, and the unsupported
report. Repeat on PC and Android; offline tests do not establish either result.

### Replay contract, 2026-11-02 (normative, task 2555ec95)

This section supersedes the **design questions** in “Replay ordering still to
establish”; it does not supersede the implementation status or claim runtime
acceptance. Scope: count-based route A, stock PC x86 evidence cited above;
Android remains an acceptance target. MUST means an implementation requirement.

#### A.1 Shared instances: choose conservative exclusion (option b)

| Strategy | Decision and cost |
|---|---|
| (a) Independent tables first, shared graph in one coherent pass | Rejected for this implementation. Ordering alone cannot split the setter's equivalence class `(modelname, buildablename)` (`C/_zm_buildables.gsc:1439-1445`). A coherent shared pass would need a component-wide effects/callback planner, not repeated table replay. |
| (b) Preflight and explicitly exclude ambiguous tables | Selected. Loses restoration of shared tables, but requires no invented identity or stock flag writes. Independent tables can still resume. |
| (c) Deduplicate captured instances to make tables autonomous | Rejected. Removing duplicate save records does not remove live aliases created at `C/_zm_buildables.gsc:1274-1291`; cloning live objects would change stock semantics. |

Before ANY restore mutation, enumerate ALL live stubs, including tables absent
from the save and power-owned tables. Build a graph with one vertex per stub;
connect vertices whose zones reference the same piece object. Repeated zone
references and duplicate table IDs are ambiguous too. If discovery is incomplete
or malformed, exclude all generic tables rather than declaring them independent.
No raw entity reference is persisted.

Every vertex in a non-singleton connected component MUST be excluded from
generic replay, even if its requested count is zero or already matches. Report
`buildable-table:shared-instances` for each saved affected table. Do not replay
one member while leaving its neighbour “skipped”. A carried piece referencing
such a component is excluded too. Cost: those tables retain their fresh live
state; warn explicitly, never report them restored. If a component includes
power, it cannot be partially skipped: refuse the entire resume before mutation
with `buildable-table:power-conflict`.

For an independent table, use the existing per-table count preflight, extended
to check EVERY live model (omitted desired count means zero), unique identity,
stock pickup/placement/completion callbacks, and empty temporary carried slot.
Reject any desired count below live count, beyond available count, or strictly
between current count and the full matching group. This is the setter's actual
representable range, not “one call = one part”. Any unsafe table is excluded
before replay; other independent tables continue. Unknown callback effects
require a map adapter or exclusion, never an inferred generic completion.

#### A.2 Ownership, transaction and order

Preflight MUST resolve power model/version, live conformity, table graph,
representable counts, callbacks and carried-slot feasibility before player
replay, perk effects or the irreversible boundary. Revalidate prerequisites at
execution; changed prerequisites after mutation are terminal failures, not skips.

The TranZit adapter exclusively owns `powerswitch`: exclude it from generic
table writes AND legacy `craftables` replay. For `transit.switch/1`,
`built_off`/`built_on` requires a complete powerswitch table when table data is
present; a missing powerswitch row in a non-null payload or disagreement is
`buildable-table:power-conflict`. `unbuilt` may include
partial table progress: replay that independent partial table **through the
power adapter**, without completing or switching it; if that adapter does not
yet support partial replay, refuse the whole resume, never silently lose it.
A missing legacy table payload does not invalidate an otherwise replayable
legacy power envelope.

Execution order MUST be: power-owned construction and requested switch state,
readback with no active transition; existing door/debris replay; independent
generic tables; carried pieces last; final scoreboard/solo-counter reassertion
and verification; round release. Finish the whole power operation before other
tables. Its stock notifications and 30-second transition are documented in
`power.md` (part B) (PC `zm_transit_power.gsc:30-104,382-424`);
`mod/_savequit_transit.gsc:91-96` already puts power before world replay.
Generic build uses stock take → placement callback → build, never build on a
ground object or assign built flags (`C/_zm_buildables.gsc:789-836,1535-1585`).
A nonempty temporary slot MUST cause preflight refusal of that operation; never
drop the player's existing piece as scratch space. Build side effects must be
read back, including model/trigger removal, counts and completion.

For a saved nonempty power envelope whose model/version differs from the live
map provider, including `built_off`/`built_on` on always-on survival, refuse the
ENTIRE resume with `buildable-table:power-model-mismatch`, before mutation.
Never translate it to a boolean or reinterpret it as the local model. An
unbuild request against a built world is likewise a whole-resume
`buildable-table:power-conflict`. This deliberately tightens the previous opaque
unknown-power skip policy for resume; parsing/indexing may still preserve the
opaque envelope. A successful power model match does not replace existing
map/mode identity validation. Empty power means unknown, not “off”; any saved
power-owned table needing replay without a usable envelope is a power conflict.

#### A.3 Exact, approximate, refused

- Exact on accepted tables: identity lookup and observed per-model installed
  counts, with `none/partial/complete` consistency and stock completion effects
  verified. Complete is not inferred from the old boolean ledger.
- Approximate: which interchangeable physical parts supply those counts and
  where unbuilt ground parts spawn. Keep fresh-map ground spawns, do not restore
  positions. Emit `buildable-table:approximate` on every accepted count-based
  table, even if already conformant; this is a warning, not a failure.
- Carried parts: restore saved slot/model/buildable counts last through stock
  pickup, only when the live candidate is unique, unbuilt, independent and
  callback-safe. Multiple records may not claim the same object or slot. Do not
  arbitrarily choose a candidate or exchange an occupied slot
  (`C/_zm_buildables.gsc:789-817`). Otherwise skip that carried record explicitly.
- Excluded tables/parts stay at fresh live state and remain visible as warnings.
  Deployed equipment and quest/listener history are not reconstructed by this
  contract (`C/_zm_equipment.gsc:515-562`, `T/zm_transit_sq.gsc:341-528`). Report
  their detected presence as unsupported; no claim of exact quest continuation.
- After any attempted irreversible stock operation fails or readback differs,
  stop the transaction using the existing held-round terminal failure path.
  Never continue as a successful partial restore or retry the same world.

#### A.4 Candidate schema v4 (description only)

Add ONE row, at the end: key `buildables`, source “observed buildable stubs and
player.current_buildable_pieces; count-only route A”, type
`optional_buildables`, fallback `null`. Define it in `mod/_savequit_schema.gsc`,
which generates Python `ROWS`; do not create a second Python field registry.
The new type is null (unknown/legacy) or exactly this object:

- `tables`: array of `{id, state, counts}`. `id` uses existing
  `equipname@rounded_x_rounded_y_rounded_z` (half away from zero);
  `state` is `none|partial|complete`; `counts` maps nonempty model IDs to
  positive integer installed counts. Empty counts means none. IDs are unique.
- `carried`: array of `{slot, buildable, model}`; nonempty text IDs, unique
  slot, one physical part per row. This replaces the helper's model-only
  carried dictionary: model alone cannot disambiguate slot or buildable.

All text uses existing ASCII/128-character rules; counts use existing natural
bounds, excluding zero entries. Validate structure/duplicate keys offline;
validate counts/state against live definitions before mutation. An empty object
is invalid; `{tables:[],carried:[]}` means observed empty, unlike null. Do not
persist temporary scratch-slot choices, graph edges or entity handles. Retain existing
`power` envelope and `craftables` fields unchanged; table ownership takes
precedence over ledger booleans and MUST prevent duplicate replay.

Accept v1/v2/v3 ONLY with their exact historical registry fingerprints and field
order. Freeze those registries before extending ROWS; filtering out `solo_`
from v4 ROWS would accidentally add buildables to old fingerprints. Preserve v1
two-to-three weapon migration and v1/v2 unknown solo counters. Normalize all
three legacy versions to `buildables=null`, report `buildable-table:missing`,
and never invent empty tables or recover counts from `craftables`. Existing
Quick Revive legacy safety refusal remains. Accept v4 only with its own exact
fingerprint; unknown versions, malformed payloads and wrong fingerprints fail
before mutation. Stay within the existing storage capacity; overflow fails save
publication without replacing the previous committed save, never truncates rows.

#### A.5 Closed buildables report vocabulary

These are the ONLY new buildables reason keys. Attach table ID or carried slot
as separate context, not as a new key suffix. Player labels below are English,
matching repository language. Deduplicate by `(key, context)`; show warnings
before round release. “Approximate” must not be rendered as “not restored”.

| Key | Player label | Outcome |
|---|---|---|
| `buildable-table:approximate` | Parts restored by count; ground locations reset | Warning, table accepted |
| `buildable-table:shared-instances` | Shared parts: connected tables not restored | Component skipped |
| `buildable-table:missing` | Saved table data or matching live table unavailable | Payload/table skipped; distinguish context |
| `buildable-table:ambiguous` | Table or part identity is ambiguous | Table skipped |
| `buildable-table:count-unreachable` | Saved part count cannot be rebuilt safely | Table skipped |
| `buildable-table:callback-unsupported` | Table needs an unsupported map action | Table skipped |
| `buildable-table:carried-unsupported` | Carried part cannot be restored safely | Carried record skipped |
| `buildable-table:deployed-unsupported` | Deployed equipment not restored | Warning |
| `buildable-table:quest-unsupported` | Buildable quest progress not restored | Warning |
| `buildable-table:power-model-mismatch` | Saved power system differs from this map; resume refused | Whole resume refused |
| `buildable-table:power-conflict` | Power and table state cannot be restored together; resume refused | Whole resume refused |
| `buildable-table:replay-failed` | Buildable restore failed; resume stopped | Terminal failure after mutation |

Malformed saves use the existing invalid-save error, not a partial table skip.
Unclassifiable live discovery uses `ambiguous` for all generic tables, and
`power-conflict` if power safety cannot be established. Existing non-buildable
report keys remain unchanged.

#### Unverified

Implementation and runtime behaviour remain unverified. The next three checks
for task 17fa9fcd are: (1) offline fixtures with two sharing tables plus an
independent one, unreachable duplicate-model counts and occupied carried slots,
asserting zero calls for excluded components; (2) v1/v2/v3 fingerprint fixtures,
v4 round trips, overflow retention, and power/table conflict fixtures asserting
zero mutations, plus power-before-table trace assertions; (3) isolated PC then
Android boundary save/quit/resume runs with partial/complete tables, carried
parts and built_off/built_on, comparing callbacks, models/triggers, counts,
manual switch use and the visible report. Missing fixture inputs must fail,
never silently skip. No device validation is claimed here.

### Implementation increments, 2026-11-02

#### TranZit callback audit, 2026-11-02

The measured refusals cannot be attributed solely to a per-table plant
callback. In the recovered PC x86 TranZit source
`artifacts/deployed-replay-transit/source/zm_transit_patch/maps/mp/zm_transit_buildables.gsc`
(SHA-256 `614effb5b9d02b27ef2a1894e318cd423e3482296ed85796f5baa615cf38b683`),
`include_buildables:27-150` assigns `onuseplantobject` to the power switch
and turbine, but not to the other listed tables. Their pieces use
`onpickup_common` (`:29-30,62-64,79-81`), which sets `piece_owner`, unlinks
bus pieces and can start turbine or Jet Gun voice logic (`:244-259,402-414`).
The generic `player_take_piece` calls this hook before unspawning the piece
(`C/_zm_buildables.gsc:789-817`).

Two more current replay guards reject TranZit: `zm_transit.gsc:113,3259-3272`
installs `level.buildable_build_custom_func`, and `zm_transit_sq.gsc:48,1114-1123`
installs `level.buildable_built_custom_func`. Stock `player_build` starts the
second hook on completion (`C/_zm_buildables.gsc:1567-1576`); for a completed
Jet Gun with power or switches on, that hook sets `level.sq_jetgun_built` and
starts quest dialogue. The first hook is called from the timed interaction
path (`C/_zm_buildables.gsc:1876-1877`), which count replay bypasses. These
hooks and non-stock pickup callbacks remain `callback-unsupported`; duplicate
model groups and shared instances retain their existing named refusals.

#### Unverified

The safe allowlist and replay/readback of these map hooks have not been
implemented or validated, and this audit does not change runtime behaviour.
Next experiments: (1) model the exact pickup, plant and completion hook order
offline for partial and complete turbine tables, including rejected inputs
with zero mutations; (2) establish which TranZit hook identities and live
prerequisites can be checked without introducing unresolved map-specific
script references on other maps, and keep Jet Gun quest effects refused until
their state is represented; (3) after implementation and compilation, have the
orchestrator test partial and complete tables on Android, including warnings,
model parts, stock ledger and quest state.

The v4 schema adds only `buildables:optional_buildables`. Historical registry
hashes are frozen by assertions in `gsc_storage_tests.py`; v1/v2/v3 decode to
null table data. Structural validation runs in Python and in the GSC codec.
This first increment keeps live capture null until the next increment.

Live capture is now connected to the v4 row. Carried records include the
stock slot and buildable name; observed empty tables/inventory differ from
legacy null. Sixteen targeted source-level capture/transaction tests pass.
No runtime restoration is established by those fixtures.


The count replay increment now wires live-graph preflight and stock
`player_take_piece -> onuseplantobjectuts -> player_build` into restore.
All stubs, including unsaved neighbours and powerswitch, participate in alias
checks. Generic tables accept only the stock stub placement callback, absent
custom placement/completion hooks and absent or stock no-op pickup callbacks.
In particular, TranZit-specific turbine callbacks remain explicitly excluded
as `callback-unsupported`; this increment does not claim adapter coverage for
them. Graph, slot and count prerequisites are checked again at execution.
Counts and completion flags/ledger are read back; a failed stock operation
uses the existing terminal held-round exit, including the standalone restore.

Power/table conflicts now refuse before player replay. TranZit owns
powerswitch; an unbuilt partial power row refuses until its adapter supports
partial replay. The zstandard survival provider captures `transit.always_on/1` with state
`on` and permits only conforming readback, without issuing switch operations.
It refuses a switch envelope rather than translating it to always-on survival. PC source evidence:
`C/_zm.gsc:77` reads `g_gametype`; `T/zm_transit.gsc:179-183` routes zstandard
to survival, and `T/zm_transit_standard_town.gsc:29-42` turns power on and opens
doors. No additional Android runtime evidence was collected.

Buildable warnings carry separate key/context records and deduplicate that
pair. Approximation uses its own player label and is never labelled a failed
restore. Known `sq_common` quest tables and a detected player.buildableturbine
are reported as unsupported rather than reconstructed. Storage capacity and
the panel pool are unchanged. New source fixtures exercise true shared object
aliases, excluded unsaved neighbours, count/slot refusals, independent replay,
stock call order, carried-last replay, terminal readback error and power
conflicts. Final verification results are recorded below after running them.

#### Unverified

Device acceptance remains open. The next three experiments are (1) PC isolated
partial/complete independent-table save/quit/resume with part model/trigger and
ledger readback, including an excluded shared neighbour; (2) PC power off/on,
occupied inventory and callback-unsupported tables, checking warnings before
round release and terminal exit on injected failure; (3) repeat the same
boundary cases on Android with the shipped pipeline. Exact part locations,
deployed equipment, quest branches and unsupported map callbacks are not
restored by this increment.

Physical duplicate-model groups needing an add are conservatively excluded as
`count-unreachable`, even at the full representable count: the stock setter
marks every group member but stock pickup only removes the selected ground
object (`C/_zm_buildables.gsc:789-817,1183-1200,1439-1445,1535-1550`). This
avoids claiming a conforming table while leaving extra ground models/triggers.
Already conforming groups still undergo completion/ledger readback. This is a
safety exclusion under the normative contract, not instance reconstruction.

The zstandard provider is conformity-only (`transit.always_on/1`, state `on`),
so newly captured survival saves do not produce an unusable switch envelope.
The switch provider still owns constructible power, and v4 table readback runs
before doors/debris. Offline fixtures now cover complete v4 power replay,
power/table disagreement, partial-unbuilt refusal, conforming survival and
switch-to-survival mismatch, all with zero writes on preflight refusal.

#### Offline verification, 2026-11-02

- `tools/test_roundtrip`: 267 tests passed in 104.580 seconds.
- `tools/test_mod_builtins.py`: 27 tests passed; stock/guest call surface checked.
- `tools/build_mod.sh --compile-gsc`: exit 0, 0 warnings, 0 errors.
- Compiled `build/mod/mod.iwd` SHA-256:
  `05f6e277c220e0a9692a5f3c6f94e10daf0c629dcaf294e8efba08956949e3cc`.
- `git diff --check`: clean. No game/prefix files or shared dependencies changed.

These checks validate source execution, framing and compilation, not device
acceptance. The three experiments in the Unverified section remain required.


#### Review iteration 2: carried identity across excluded components

`mod/_savequit_buildables_carried.gsc::prepare` now resolves matching unbuilt
slot/model/buildable objects across every live graph node before checking
component eligibility. Object references are deduplicated; exactly one object
is required, and every matching membership must be neither shared nor ambiguous.
Otherwise the record emits `buildable-table:carried-unsupported` with its slot
and schedules no pickup. This corrects filtering that previously hid shared
candidates and could select an unrelated independent object of the same identity.

Evidence: `tools/lib/buildables_tests.py::test_carried_matches_include_excluded_shared_component`
failed before the fix with `calls = [["take", "b"]]`; it now requires zero calls,
empty held inventory and the slot-context warning. A second fixture refuses one
object aliased by two shared tables; the existing unique independent positive
fixture still requires a successful final pickup. These are executed GSC source
fixtures, not PC or Android runtime evidence.

Iteration 2 verification: `tools/test_roundtrip` passed 269 tests in 113.984s;
`tools/test_mod_builtins.py` passed 27 tests; `tools/build_mod.sh --compile-gsc`
exited 0 with 0 warnings and 0 errors. `git diff --check` is clean.
Compiled IWD SHA-256: `30df1a1c3a48144df850c13cd21caa193e364ea789771fc792dd6cc88fe03a04`.
Device acceptance remains unverified; the three experiments above still apply.

### Deployed equipment replay, 2026-11-02 (task 336d13fd, forge)

Owner: forge. Scope: equipment the player placed in the world (the TranZit
turbine is the stock case), restored through the stock placement composition.
This section supersedes the deployed-equipment non-goal statements above for
schema v5 only; the table/carried contract is unchanged. Quest branch re-entry
stays out of scope. Evidence is the static PC x86 source
already cited above and in `research/buildables.md` (part B); this task
did not launch the game.

#### Capture: schema v5 row `deployed`

`mod/_savequit_deployed.gsc::snapshot` reads the live stock registries and
serializes one record per placed equipment:

- `equipment`: the stock equipment name (`equip_turbine_zm`), never an entity.
- `owner`: the saved `player.characterindex` text. In solo the restore target is
  the only player; ownership is re-established by the stock watcher, not by a
  saved reference.
- `zone`: `_zm_zonemgr::get_zone_from_position(origin, 1)` (`C/_zm_zonemgr.gsc:
  48-60`), or empty when the map has no authored zone at that point.
- `origin`/`angles`: the observed model transform at 3-decimal precision.
- `parent`: `world` or `bus`. `bus` records
  `move_parent`/`isonbus`/`equipment_can_move` (`T/zm_transit.gsc:1796-1831`);
  the transform reconstruction for bus attachment is not implemented.

The live model is resolved from `level.destructible_equipment`
(`C/_zm_equipment.gsc:1701-1705`) by equipment name and owner, or from
`player.buildableturbine` for the stock turbine. Exactly one model must match:
zero or two matches fail capture with the equipment name
(`model not found` / `ambiguous model`) instead of saving a guess. The entity
references are used only while reading; they never enter the payload.

Only entries registered with a stock `place_fn` are captured. A deployed entry
without one belongs to the drop path and is outside this feature; the turbine
slot is additionally captured when `player.buildableturbine` is defined even if
`deployed_equipment` was not appended.

#### Replay: stock composition, no hand-written state

`mod/_savequit_deployed.gsc::prepare` resolves every record before mutation and
`apply` uses the existing composition `_zm_equipment::equipment_drop_to_planted`
(PC `C/_zm_equipment.gsc:628-658`). That function:

1. calls `player equipment_to_deployed(equipment)` only when it is the current
   equipment (`:638-641`);
2. invokes `player [[level.zombie_equipment[equipment].place_fn]]` at
   `player.origin/player.angles` (`:643-644`) — for the turbine,
   `U::placeturbine:136-139`, which runs `placed_equipment_think`
   (`C/_zm_equipment.gsc:963-1024`, model, safe-to-drop check, pickup trigger,
   zombies/explosions and destructible registry);
3. sets `owner`, `original_owner` and `name` on the returned model (`:647-649`);
4. calls the map's `level.equipment_planted` callback (`:651-652`); TranZit's
   checks bus/lava (`T/zm_transit.gsc:1796-1831`);
5. notifies the player `equipment_placed` (`:655`);
6. tracks the replacement in buildable statistics (`:656`).

Step 1 is conditional: a fresh world has neither `current_equipment` nor
`deployed_equipment`, so the composition alone places a model that the player
does not own according to the stock `has_player_equipment`
(`C/_zm_utility.gsc:3429-3445`). `apply` therefore enters a fresh state through
the stock give path `_zm_equipment::equipment_give` (`:247-277`) first. That
path returns early when `has_player_equipment` is already true, sets
`current_equipment`, grants the weapon and starts the registered watcher
(`:266-268`); the following drop then calls `equipment_to_deployed`
(`:769-786`), which appends the name to `deployed_equipment` and clears the
current slot. Success is read back with the stock predicate
`has_player_equipment` and exactly one owned model at the saved origin. The
turbine watcher resumes on a later frame, so a bounded wait gives it a chance;
when the slot is present it must point at that model, and when it is still
absent the model is restored and `buildable-table:deployed-watcher` reports the
pending handshake on screen. A model that exists without stock ownership is a
terminal failure, never a green replay.

The player's `watchturbineuse` then cleans an old turbine, assigns
`player.buildableturbine`, starts deployment and notifies level
(`U/_zm_equip_turbine.gsc:63-80`). The mod writes none of those fields: it
stages the player transform for the call, restores the player's saved position
afterwards, and reads the result back through `player.buildableturbine`. When
that slot is absent after the stock notification, replay stops with
`buildable-table:replay-failed` rather than accepting a bare model.

Registration is not re-run: `U::init:12-32` registered the turbine at map init,
and re-running it late is not shown to initialize an existing player
(`research/buildables.md` §B.1). A record whose equipment is not
registered live, or has no `place_fn`, is named as
`buildable-table:deployed-unsupported` and skipped.

#### Refusals and limits

- **Bus parent**: refused before mutation. The stock entry places at the player
  transform and the map callback detects bus contact through the player; a
  saved bus turbine cannot be reconstructed by this route
  (`research/buildables.md` §B.3, "Unverified").
- **Live old turbine**: if `player.buildableturbine` exists before replay, the
  item is refused. `U::cleanupoldturbine:84-114` deletes the old model and clears
  health/EMP when it exists, so preloading state then notifying would erase it.
- **Another carried equipment**: if `player.current_equipment` is defined and is
  not the saved record, the record is refused before mutation. The stock give
  path calls `equipment_take()` with no argument (`C/_zm_equipment.gsc:262`),
  which would drop the carried item, and this increment has no route that
  preserves both.
- **Already deployed without a model**: a name in `player.deployed_equipment`
  with no live model is refused. The stock give path returns early on
  `has_player_equipment`, so the following drop would skip
  `equipment_to_deployed` and place an unowned model.
- **Duplicate equipment/owner**: rejected by the codec and by capture. The stock
  watcher keeps one `buildableturbine` slot, so a second same-owner turbine
  would replace the first.
- **Owner and zone mismatch**: the saved owner must equal the save's `character`,
  and a non-empty saved zone must match the live zone at that position. A
  mismatch is named and skipped.
- **Quest branches**: a map exposing `level.sq_progress` (TranZit) gets one
  `buildable-table:quest-unsupported [deployed]` warning. The deployed equipment
  still replays, but no Maxis/Richtofen branch or listener is re-entered.
- **Failed readback after the stock call** (no placed model, unsafe ground, wrong
  origin, or a watcher slot pointing elsewhere) is a terminal
  `buildable-table:replay-failed`, never a successful partial restore. A watcher
  that has not resumed inside the bounded wait is different: the model and stock
  ownership exist, so the row is restored and
  `buildable-table:deployed-watcher [equipment]` reports the pending handshake on
  screen instead of claiming the turbine is powered.
- Operational state (turbine health, decay phase, local power, EMP duration) is
  not captured or rebuilt by this increment. `startturbinedeploy:239-281` gives
  a fresh turbine its stock defaults; local power is derived by the stock
  threads, never copied from the save.
- The entry has no transform parameter and no return value (`:643,649-657`);
  transform staging and completion through `buildableturbine` remain unverified
  in game. Exact transform replay through `U::placeturbine` was rejected for
  this increment because its callers would have to write owner, callback and
  notification themselves.

Schema: `version()` is now 5 and appends one `deployed` row. The v4 registry is
frozen (fingerprint `d9a58b92b92dea5fae46a4204c08f300270d6ccb5d0670d54d786601ee981d2b`).
A v4 or older payload still decodes for inspection (`deployed` unknown, never
an inferred empty list), but it is not replayable: the map-start load gate
`_savequit_store::read_restore` refuses any marker whose revision is not 5 with
`save revision N is not replayable by schema v5; start a fresh run`, before the
pre-restore snapshot and the first mutation. `_savequit_deployed::prepare`
refuses a null row with the same reason, so a direct caller cannot load a
half-known save. v1/v2/v3 keep their previous fingerprints and Quick Revive
rules. Unknown versions, mismatched fingerprints and malformed payloads still
fail before mutation.

#### Offline verification, 2026-11-02

- `tools/test_roundtrip`: 285 tests passed in 107.498 seconds (16 new deployed
  capture/replay/schema tests).
- `tools/test_mod_builtins.py --stock-source artifacts/pc-round-source-recovered/source`:
  27 tests passed; the two new stock references exist in the extracted tree.
- `tools/build_mod.sh --compile-gsc`: exit 0, 0 warnings, 0 errors.
- Compiled `build/mod/mod.iwd` SHA-256:
  `77cffeb33d04005bf097bb9306b900c98f6686e357420bbd119ab362b478f1c7`.
- `git diff --check`: clean. No game/prefix files or shared dependencies changed.

#### Review iteration 2: stock state staging and pre-v5 refusal, 2026-11-02

Review 1 found two defects in the increment above. Both are corrected here;
this subsection is the current contract.

1. **Replay staged only the transform.** In a fresh world
   `player.current_equipment` need not be the saved equipment and
   `deployed_equipment` is never reconstructed, so `equipment_drop_to_planted`
   skipped `equipment_to_deployed` (`C/_zm_equipment.gsc:638-639`) and placed a
   model the stock predicate did not consider owned. `apply` now re-checks the
   stock state and, when nothing is carried, calls
   `_zm_equipment::equipment_give` (`:247-277`) before the composition. Success
   asserts `_zm_utility::has_player_equipment` (`C/_zm_utility.gsc:3429-3445`)
   and exactly one owned model at the saved origin. The turbine watcher resumes
   on a later frame, so `apply` waits up to 0.5 s for `player.buildableturbine`;
   when the slot is present it must point at that model, and when it is still
   absent the row is restored and `buildable-table:deployed-watcher` reports the
   pending handshake (this is not a claim that the turbine powers).

   Three states are modelled offline against the stock conditional
   (`tools/lib/gsc_offline.js`, `deployed_replay`): fresh current/deployed
   (give then drop then `equipment_to_deployed`), matching current (drop only),
   and another carried equipment (refused in `prepare`, zero calls). The mock
   defers the watcher assignment to the next wait, so the test fails if the
   call order skips the state transition or the bounded wait.

2. **Pre-v5 saves loaded with a warning.** `_savequit_store::read_restore` is
   the load gate used by the round hook (`_savequit_resume.gsc:42-45`) and the
   map-start seam (`_savequit_integration.gsc:376-386`). It refuses any marker
   revision other than 5 before the pre-restore snapshot and the first
   mutation; `read` keeps the historical decode for inspection and `rebuild`.
   `_savequit_deployed::prepare` also refuses a null `deployed` row instead of
   reporting a legacy warning. The frozen v4 registry remains byte-identical
   and a valid v4 payload is refused with zero writes, zero calls and an
   unchanged world.

Verification, iteration 2:

- `tools/test_roundtrip`: 289 tests passed in 113.856 seconds (four more than
  iteration 1: fresh/matching/other-carried replay plus the frozen v4 refusal;
  the null-row test now requires refusal).
- `tools/test_mod_builtins.py --stock-source artifacts/pc-round-source-recovered/source`:
  27 tests passed; `equipment_give` and `has_player_equipment` are declared in
  `tools/lib/mod_stock_refs.tsv` and exist in the extracted tree.
- `tools/build_mod.sh --compile-gsc`: exit 0, 0 warnings, 0 errors.
- Compiled `build/mod/mod.iwd` SHA-256:
  `18f613f2a309f917fe8059900a69c8962d26547776c655cee044a4b0cb63c6d8`.
- `git diff --check`: clean. No game/prefix files or shared dependencies changed.

#### Unverified

No PC or Android run was executed by this task. The acceptance proof remains:
place a turbine, save at the round boundary, quit, relaunch the same save and
find the turbine in place and functional. The staging of `player.origin/angles`
around `equipment_give`/`equipment_drop_to_planted`, whether
`watchturbineuse` is alive at the initial-round gate and resumes within the
0.5 s window, the ground/bus callback timing, the readiness of
`level.zones`/unitriggers and the absence of a duplicate pickup trigger are all
runtime questions. A pending handshake is reported on screen
(`buildable-table:deployed-watcher`), not assumed. `equipment_give` starts the
stock slot watcher and plays the pickup dialog; whether that is undesirable at
the restore gate is a runtime observation. Android parity of these bodies is not
established. The next three experiments are:
(1) PC isolated solo TranZit with one ground turbine, logging the stock give,
`equipment_to_deployed`, watcher assignment and power creation; (2) the same
with a turbine on a moving bus and with an existing turbine, asserting the
explicit refusals; (3) the same save on Android with the shipped pipeline.

### Normative TranZit bench replay contract, 2026-11-02

This section resolves the design questions in the callback audit above. It is
an implementation specification, not an implemented allowlist or a runtime
acceptance claim. It supersedes any interpretation that merely allowing a
plant callback makes TranZit count replay safe. Scope: independent turbine
benches only; other TranZit benches keep their existing refusals. No mod or
schema change is made here.

#### Evidence and boundaries

All control-flow evidence below is recovered **PC x86 stock GSC**, not an
Android AArch64 observation. Use `C` as defined at the top of this document and
`R = artifacts/deployed-replay-transit/source/zm_transit_patch/maps/mp/`.
The exact files inspected have these SHA-256 values:

| Artifact | SHA-256 |
| --- | --- |
| `C/_zm_buildables.gsc` | `86979658d6e52a50c92f2bd88d76808fe7814f8d2cc3d4753eb84ad87bfc7493` |
| `R/zm_transit_buildables.gsc` | `614effb5b9d02b27ef2a1894e318cd423e3482296ed85796f5baa615cf38b683` |
| `R/zm_transit.gsc` | `a672629acc0d02b0ff097cef824b8a1bba120f627f468052d3878740bc46f752` |
| `R/zm_transit_sq.gsc` | `f64bc29b80e15c2fa7b5407d3dcec218e04c59b1a8c137d0fa8503ec82c0bf9c` |

The specification deliberately preserves count approximation, not original
pickup order, ground positions, or dialogue history. The turbine definition
orders fan, rudder, mannequin (`R/zm_transit_buildables.gsc:62-73`). Replay MUST
choose that stable order, filtered to the missing requested models; counts
must be reachable by whole stock model groups, never individual guessed
instances (`C:1439-1445`).

#### Hook identity allowlist and isolation

The following is the complete candidate allowlist for this increment. A
function label in this table is an identity requirement, never permission to
accept an arbitrary live pointer from the named field.

| Role | Required identity | Allowed receiver / argument / action |
| --- | --- | --- |
| Stub use | `maps/mp/zombies/_zm_buildables::onuseplantobjectuts` | stub / player; dispatch plant then `bomb_planted` (`C:2555-2566`) |
| Pickup | `maps/mp/zm_transit_buildables::onpickup_common` | selected turbine piece / player; stock pickup (`R:244-259`) |
| Plant | `maps/mp/zm_transit_buildables::onuseplantobject_turbine` | turbine stub / player; extra `tag_part_02` visibility and guarded voice check (`R:295-348`) |
| During timed build | `maps/mp/zm_transit::buildable_build_custom_func` | player / stub; enqueue general `build_final` voice only at N-1 built (`R/zm_transit.gsc:3259-3272`) |
| Completion | `maps/mp/zm_transit_sq::builable_built_custom_func` | player / zone; no-op for turbine (`R/zm_transit_sq.gsc:1114-1123`) |

The misspelling **`builable_built_custom_func`** is the actual completion
symbol; the level field is **`buildable_built_custom_func`**. Missing expected
hooks, substituted functions, custom prompt/begin/end-use hooks, incompatible
slot access, or an unexpected plant/pickup hook MUST refuse the turbine table
with `buildable-table:callback-unsupported`. Generic stock-only tables on
other maps retain the previous generic policy. This contract grants no
allowlist entry to prison, tomb, buried, highrise, nuked or modded-map hooks.

The shared mod MUST NOT contain static function-pointer references or includes
to `maps/mp/zm_transit*`, even inside a map-name conditional: a conditional is
not evidence that a script linker will ignore an unresolved reference. The
TranZit provider MUST resolve the exact path/export identities only after
checking live `mapname == zm_transit`, then compare the live pointers with
those independently resolved identities. It MUST NOT learn trusted identities
by copying the current hooks, compare function names without their script
path, or infer trust from `equipname == turbine`. No resolution attempt for a
TranZit script is permitted on another map. Unknown/modded replacements remain
unsupported even when their table layout looks identical.

#### Identity gate, amended 2026-11-02: equality, not provenance

The guest registers `getfunction` (two arguments, server handler `0x90b8dc`)
and `getfunctionname` (`0x90b914`) in
`research/evidence/guest-pluto-builtins.json`. Measured on the audited Android
guest on 2026-11-02 (`research/android-guest-gsc.md` (part D)): the two-argument
lookup resolves a loaded export, two resolutions of the same function compare
exactly equal, and the resolved value equals the hook the map installed in
`level.buildable_built_custom_func` (`sq_gf_equal=1`, `sq_gf_hook_equal=1`,
`sq_gf_stage=safe_returned`). Equality is therefore the mechanism.

**Provenance is not observable and is no longer required.** `getfunction`
returns whatever the engine loaded at that path, so a third-party mod that
replaced or detoured the export is indistinguishable from the stock one. The
contract accepts this: if the export was replaced, the replay calls the
replaced function, which is the world it restores into — the alternative is
guessing at provenance through a builtin that does not expose it. The gate is
therefore: resolve path plus export on the guest, **after** checking
`mapname == zm_transit`, require the result to be defined and strictly equal to
the live hook, refuse otherwise, and record the equality evidence in the task
report. A resolution that fails or differs still yields
`callback-unsupported`.

Missing-path lookups stay unproven and must never be relied on: guard every
optional hook with `isdefined(level.<hook>)` before resolving it.

PC x86 parity of the lookup is out of scope for this increment: the acceptance
target is the Android guest, and PC keeps the generic refusals. No invented
serialization or reflection builtin is permitted, and no unsafe fallback is
introduced by this amendment.

#### Live preconditions and quest decision

Before any replay call, the complete world plan MUST check:

- One solo player; round held; unique matched stub, zone, definition and stock
  slots; complete graph including unsaved neighbours; no shared piece aliases
  or model ambiguity. Preserve `missing`, `ambiguous`, `shared-instances`, and
  `count-unreachable` classifications from the existing contract.
- A turbine zone with exactly the three registered models/part tags, expected
  hook identities, valid stub model, `level.turbine_buildable` equal to this
  stub, and every required unbuilt piece's live model/unitrigger. Require no
  active building markers or concurrent interaction. Require a clean empty
  affected inventory slot and no pre-existing owner on an unbuilt piece.
- Reject linked-to-bus pieces or trigger link parents before stock pickup;
  `pickupfrombus` unlinks/clears them (`R:402-414`). Do not use restore to
  detach existing world state. These unsupported callback preconditions use
  `callback-unsupported`; occupied slots use `carried-unsupported`.
- Preflight the final power state and every turbine voice predicate at each
  simulated pickup and plant. `onpickup_common` sets `piece_owner` BEFORE
  checking voices (`R:244-259`). `check_for_buildable_turbine_vox` counts
  built OR owned pieces, adds `start_build_counter` only to the built count,
  and, when that count is at least two and all three pieces are accounted for
  with power off, sets `level.maxis_turbine_vox_played = 1` and starts
  `maxissay` (`R:320-348`). The read-only simulation MUST use those exact
  conditions and the planned power state, not assume pickup has no effects.

**Quest policy:** no quest fields are added to the schema in this increment.
Jet Gun table and carried-part replay MUST be refused regardless of power,
completion or difficulty: use `buildable-table:quest-unsupported` for the
skipped table and `buildable-table:carried-unsupported` for a carried record,
with Jet Gun context. Completion with power OR switches active sets
`sq_jetgun_built` and starts quest dialogue (`R/zm_transit_sq.gsc:1114-1123`);
pickup also has Jet Gun voice branches (`R:354-377`). Power off at preflight
is not a representation of their saved state. `sq_common` stays refused.

**Turbine Maxis one-shot: allowed (v1 scope, 2026-11-02).** Easter-egg state is
not represented in the v1 schema and is not preserved across a resume, so the
turbine's Maxis branch may play during a replay exactly as it plays during a
normal build. Do NOT set `maxis_turbine_vox_played` to suppress it, do not
toggle power, and do not refuse the table for it: an unconditional or scoped
write of that flag was the defect that got the first implementation rejected
(`research/buildables.md` (part A), review verdict). The replay leaves the flag alone and
lets the stock predicate decide with the live power state. This is a documented
behaviour, not a refusal, and no `quest-unsupported` is emitted for the turbine
because of it. Jet Gun and `sq_common` keep their refusals below: a weapon and a
quest table are a different case from a one-shot voice line.

No new `buildable-table:*` key is needed. Unknown identity/precondition uses
`callback-unsupported`; unrepresented quest branches use `quest-unsupported`;
power envelope contradictions retain whole-resume `power-conflict` or
`power-model-mismatch`. Accepted count replay emits `approximate`. A failure
AFTER any stock effect uses terminal `replay-failed`, never a skipped-table
warning presented as a successful transaction.

#### Exact offline trace to implement

These are symbolic expected traces, not test results. Let T be
`player_take_piece`, H the timed-build map hook, P the stock stub use, and B
`player_build(zone)`. The replay adapter MUST insert H after T and before P
on every missing piece, because count replay bypasses the timed path that
normally schedules it (`C:1835-1877,1965-1992`). Invoke H with the stock
player receiver and stub argument, using stock thread semantics; do not run
the timed progress/weapon/movement machinery. H reads the pre-build count.
Its general voice is an explicitly accepted presentation effect; it writes
no quest state in the cited body. Thread scheduling is not a guarantee of
voice completion before P.

| Target from empty | Expected ordered dispatch and observable state |
| --- | --- |
| One part (fan) | T(fan), H(count=0), P(fan), B(fan); built={fan}; no completion dispatch |
| Two parts (fan, rudder) | preceding row then T(rudder), H(count=1), P(rudder), B(rudder); built={fan,rudder}; no completion dispatch |
| Complete, voice branch safe | preceding row then T(mannequin), H(count=2, schedule general voice), P(mannequin), B(mannequin); completion dispatch once |
| Complete, Maxis branch would run (power off) | same dispatch as above; the stock predicate sets `maxis_turbine_vox_played` and starts `maxissay` itself, the mod writes neither and does not refuse (amended 2026-11-02) |

Within EACH T, assert: pickup hook (sound, unlink checks, owner write, voice
check), then piece unspawn, `pickup` notify, clientfield/slot assignment,
death-drop thread and pickup statistics (`C:789-817`). Within EACH P assert:
map plant hook while the carried piece still exists, extra turbine tag update,
voice check with start counter=1, then `bomb_planted` notification
(`C:2555-2566`, `R:295-348`). Within EACH B assert: matching built flags,
carried piece destroy/clientfield clear/slot release, the recorded tag mutator
calls, piece statistics, then all-built branch (`C:1535-1585,819-837`).

**Tag visibility is not readable.** Neither the PC x86 nor the Android AArch64
builtin inventory exposes a visibility *reader*; the stock surface is the pair
of mutators `hidepart` / `showpart` (`zm_transit_buildables.gsc:310,314`). The
readback therefore asserts the mutator sequence the stock body itself issued —
same tag, same order, recorded on the stock path, not a second handwritten
implementation — and never claims a visibility value it cannot observe. An
injected mismatch between the recorded mutator calls and the expected trace is
terminal, exactly like a flag or ledger mismatch.

On completion B calls `player_finish_buildable`, then
`buildablestub_finish_build`, then statistics, completion hook thread and
sound. The stub wrapper calls `player_finish_buildable` AGAIN
(`C:1617-1629`): expect two zone `built` and two level `turbine_built`
notifications, but ONE completion-hook dispatch. Do not simplify this duplicate
stock notification into a different replay contract. No completion hook may be
manually called after B. Readback must observe the stock flags and ledger;
notification count alone is not success.

Partial-to-complete replay applies only the missing suffix of the chosen
model order (or the missing filtered subset), never retakes built pieces.
An already matching complete table is a no-op: validate flags/ledger/model,
but dispatch no T/H/P/B and no completion. Re-entering a failed mutated world
is prohibited.

#### Transaction and readback

1. Decode/validate schema, resolve the entire graph and classify every table
   and carried row. Perform power conflict checks and read-only hook/quest
   simulation for the WHOLE plan before player/world replay. A refused row
   gets no partial prefix of operations; other independent accepted rows may
   proceed. Whole-resume refusals execute nothing.
2. Freeze a plan of stable table identity, live pointer identities, piece
   model order, original counts/flags/slots and expected deltas. Snapshot the
   protected world for diagnostic comparison only. This is not a rollback
   capability. Revalidate after preceding restore stages, including power;
   stale references/owners/counts must fail before touching the affected row.
3. Execute one T/H/P/B sequence per missing whole model group. Before each
   next call check the carried piece, slot and identities still match. After
   B require expected model counts, no building marker, released inventory,
   and expected model parts including `tag_part_02` (shown iff fan built).
   Missing model/tag inspection capability cannot be replaced by a count-only
   green result: assert the recorded stock mutator sequence offline (amendment
   below) and leave the tag **appearance** to the planned Android visual check,
   which stays `Unverified` until it is run.
4. Partial targets require matching counts and non-complete stub/zone flags;
   complete targets require all pieces, stub.built, zone.built and
   `level.buildables_built["turbine"]`. Assert no unexpected change to quest
   sentinels or unrelated/shared-neighbour state. Completion hook is threaded:
   use a bounded scheduling/readback barrier, with timeout terminal, rather
   than assuming thread return from B proves completion.
5. Replay approved carried rows last and re-read all accepted rows. Release
   the held round only after successful world readback. Any mismatch after a
   stock effect stops the resume with `replay-failed` and gate held. Never
   attempt to undo engine entities, notifications, stats or scheduled voices.

“Zero mutation before refusal” includes hook calls, entity/model methods,
clientfields, slots, piece owners, link state, quest flags, stats, sounds,
notifications and scheduled threads. A warning report is allowed; it is not a
world mutation. Whole-plan preflight and terminal post-effect failure are the
transaction boundary; this contract does not promise atomic rollback.

#### Required offline fixtures (not written by this research task)

Use stock-source-backed hook bodies and an event log, not a second handwritten
implementation pretending to prove its own ordering. Missing extracted stock
files, identity inventory or fixture inputs MUST fail loudly. Every refusal
fixture asserts deep-equal protected world plus zero mutator/callback/thread
log entries; report output is tested separately.

| Fixture family | Required cases and assertions |
| --- | --- |
| `transit_turbine_order` | Empty to fan, two parts, complete; partial to complete; already complete; all model subsets in definition order; exact nested T/H/P/B trace, H count and double completion notifications/one completion dispatch |
| `transit_turbine_visual` | Fan present/absent, recorded `hidepart`/`showpart` sequence for `tag_part_02`, each normal model tag, destroyed pickup models/triggers and released slot; injected visual/readback or mutator-trace mismatch is terminal |
| `transit_hook_identity` | Each hook missing individually; export absent; resolution differing from the installed hook; correct export in wrong script; forged equipname; custom prompt/begin/end; changed identity between prepare/apply; zero mutation on each pre-effect refusal. A substitution that keeps the same path and export is indistinguishable through `getfunction` and is a documented limit, not a fixture |
| `transit_quest_gate` | Power on/off, Maxis flag absent/false/true, every initial built subset; the complete/power-off case **must** replay and let the stock Maxis branch run (the mod writes no flag and toggles no power); pre-owned third part rejected; power change before apply rechecked; quest sentinels unchanged on acceptance |
| `transit_jetgun_refusal` | Empty/partial/complete and carried Jet Gun, power/switches four combinations, absent/present quest fields; exact keys/context, no pickup/build/dialogue/quest writes |
| `transit_graph_refusal` | Missing/duplicate stub, shared unsaved neighbour, duplicate models, unreachable count, absent model/trigger, slot occupied, bus-linked part, active builder; existing refusal key and no prefix effects |
| `transit_map_isolation` | zm_prison, zm_tomb, zm_buried, zm_highrise, zm_nuked and unknown modded map: zero TranZit resolution attempts/static map references; generic policy preserved; zm_transit survival with missing turbine stub refused |
| `transit_transaction_failure` | Inject failure after pickup, plant, B and completion scheduling; held-round terminal exit and no next piece/carried replay; no rollback claim; bounded timeout tested |
| `transit_plan_scope` | Bad final row detected before first world call; refused independent row leaves its component unchanged; power conflict prevents all calls; carried-last order; unknown warning keys rejected |

#### Unverified

Implementation investigation, 2026-11-02: the available PC x86 and Android
AArch64 server builtin inventories (`research/evidence/pc-builtins.tsv:694,697`
and `research/evidence/guest-server-builtins.tsv:694,697`) identify `hidepart`
and `showpart`. The recovered PC x86 stock calls at
`C/_zm_buildables.gsc:1561-1566` and `R/zm_transit_buildables.gsc:310-314`
write visibility. No tag-visibility reader was identified in these inventories
or the searched recovered sources. The searches were `rg -ni
'showpart|hidepart|partvisible|part.*hidden|hidden.*part|visibility|isvisible'`
over `research/evidence`, `research/plutonium-gsc-api.md`, `tools` and `mod`,
and `rg -ni 'showpart|hidepart|ispart|partvisible|part.*hidden'` over both
recovered stock source trees. VM/extension resolution and engine symbols were
not exhausted. This search does not prove a reader does not exist.
Historical note: the visibility reader remains unverified. The amendment below
supersedes the visibility-readback requirement; counts alone remain insufficient. The `getfunction` identity
prerequisite has meanwhile been measured on Android; see
`research/android-guest-gsc.md` (part D), “Measured”.

1. Establish exact `getfunction` lookup, absent-script/export failure and
   pointer equality semantics from the guest handler and PC counterpart;
   prove the guarded provider has no static map dependencies. If safe lookup
   cannot be established, keep the provider disabled and design an explicitly
   map-scoped registration route before coding replay.
2. Implement the source-backed fixtures above, including turbine Maxis branch
   prediction and duplicate finish notifications; verify zero mutation on
   every preflight refusal and terminal handling after every injected effect.
   These fixtures are prerequisites, not evidence supplied by this document.
3. After implementation/review, run partial and safe complete turbine bench
   cases on Android under the orchestrator's planned test: inspect model tags
   and the recorded tag mutator sequence, inventory, ledger, owner/link state,
   voice/quest sentinels and warnings;
   include unsafe complete/Jet Gun refusal and non-TranZit load isolation.
   PC static bodies do not establish Android parity or scheduler timing.

#### Review verdict and revert, 2026-11-02

The turbine route written directly by the orchestrator (commit `29ff0d5`) was
reviewed independently and **rejected** (`changes_requested`, mission
`2c35dd3c`, reviewer on `gpt-6.1-sol`). Six blockers, all against this contract:

1. The Maxis flag write was unconditional: it ran for empty and partial tables
   too and destroyed a legitimate later dialogue. The stock checks the flag
   before anything else (`zm_transit_buildables.gsc:320-348`).
2. Hook identity was too weak: `stub.onuse` was accepted before the stock
   equality check, begin/end hooks were unchecked, and `transit_piece()` took a
   missing pickup as acceptable.
3. The stock sequence was incomplete: the timed hook was resolved but never
   called, and the plant path skipped `notify("bomb_planted")`
   (`C:1876-1877,2555-2566`).
4. Turbine preconditions were missing from `ready()`: the three models/tags,
   the stub model, `level.turbine_buildable == stub`, pre-existing owners, bus
   links and active build markers (`zm_transit_buildables.gsc:244-259,402-414`).
5. The readback covered counts, state and complete flags only — no tag mutator
   trace, no non-complete flags, no sentinels, no completion barrier.
6. The four static guards were experience-proof only: removing the non-TranZit
   refusal and the completion/pickup identity comparisons kept them green.

The route was reverted (`9133955`); the phone build matches `main` again and the
bench keeps `callback-unsupported`. What the review confirmed: the
`stub [[fn]](player)` receiver syntax, the map check preceding resolution, the
absence of static TranZit references, and the three distinct turbine models (so
count checks do not refuse partial or complete cases outright).

**Product consequence (superseded 2026-11-02).** This paragraph used to say the
complete bench could not be replayed with the power off because the stock hooks
start the one-shot Maxis dialogue exactly then
(`build_counter >= 2 && piece_counter == 3 && !flag("power_on")`). The
amendment in "Live preconditions and quest decision" now **allows** that
dialogue for v1: the replay leaves `maxis_turbine_vox_played` alone and lets the
stock predicate decide. The three options listed here (refuse, let it play,
scope the flag) were resolved in favour of letting it play; do not reintroduce
a refusal or a flag write for this reason.

#### Contract amendment, 2026-11-02: tag visibility is not an assertion

Implementation task 0a1b57d4 stopped on this contract's own rule that missing
fixture inputs must fail loudly: it asked the readback to assert `tag_part_02`
visibility, and **no visibility reader has been identified in the inspected
evidence** on either target (commit `e8e2732` in the task branch; the
inventories list only the `hidepart`/`showpart` mutators, and the recovered
stock body calls them without reading back). The contract now asserts the
recorded mutator sequence instead of an unobservable value, and keeps every
other readback: stock flags, ledger, model, trigger and slot state. This removes
an impossible assertion; it does not lower the acceptance bar.

#### Implementation increment: turbine bench replay (task 0a1b57d4), 2026-11-02

Code: `mod/_savequit_buildables_replay.gsc` (identity gate, world preconditions,
one stock dispatch unit, completion barrier, readback, frozen snapshots) and
`mod/_savequit_buildables_plan.gsc` (per-table freeze after `ready()`, rechecked
before the first effect). Tests: `tools/lib/buildables_tests.py`
(`TransitTurbineTests`) against `tools/lib/turbine_stock_fixture.js`.

**Gate order.** `callbacks()` checks the stock `stub.onuse` identity first, then
branches to `transit()` only when `mapname == zm_transit` and the equipname is
`turbine`; every other table keeps the previous generic policy. `transit()`
checks `onbeginuse`/`enduse` against the stock exports, refuses a definition that
sets its own `onbeginuse`, `onenduse` or `custom_buildablestub_update_prompt`,
requires the timed and completion level hooks to be defined, then resolves the
four TranZit exports with `getfunction(path, export)` and requires defined exact
equality with the installed hook. `transit_piece()` refuses a piece with no
`onpickup` or one that is not `onpickup_common`, and refuses `onunspawn` /
`ondestroy` overrides. No TranZit path is resolved before the map check, and the
mod contains no static `maps/mp/zm_transit*` reference.

**Preconditions (`transit_world`, read-only).** One player, and it is the replay
player; `getent(stub.target, "targetname") == stub.model` (the stock assignment at
`C:1407`); `level.zombie_include_buildables["turbine"] == stub.buildablestruct`;
`level.turbine_buildable == stub`; no `build_start_time`/`build_time` on the stub
and no `player.buildableaudio`; exactly three pieces with the registered
model/tag pairs, no duplicate model, no `building` marker, no `linked_to_bus`,
no trigger `link_parent`, and no `piece_owner` on an unbuilt piece. These are
`callback-unsupported`; an occupied inventory slot stays `carried-unsupported`.

**Dispatch unit.** For each missing whole model group in definition order the
replay calls stock `player_take_piece` (stock receiver), then
`player thread [[level.buildable_build_custom_func]](stub)` (`C:1876-1877`),
then stock `onuseplantobjectuts(player)` on the stub, which runs the map plant
hook and emits `notify("bomb_planted")` (`C:2555-2566`), then stock
`player_build(zone)`. H is invoked with the player receiver and the pre-build
count, exactly as the stock timed path does; the progress/weapon/movement
machinery is not run.

**Completion barrier.** The stock completion hook is dispatched as
`self thread [[level.buildable_built_custom_func]](buildable)`, so the return of
B does not prove it ran. Before B on the completing piece the replay installs
its own wrapper in the level slot, records the displaced function on the
player, and polls up to 20 × 0.05 s. The wrapper delegates once, with the
original player receiver and zone argument, sets a done flag, and is removed
after the barrier. A missing dispatch, a hook that someone else replaced in the
meantime, or an already-recorded ticket is terminal `replay-failed`; the
wrapper never calls the original twice, and no second hand-written completion
call is made.

**Readback after every dispatch unit.** Expected counts and state (partial rows
included), `stub.built`, `zone.built` and `level.buildables_built["turbine"]`
all equal to "complete" for a complete row and all falsy for a partial row,
piece built flags, released slot, carried object gone, stub model kept, every
piece's model/trigger/slot/owner/tag/name/bus/link-parent identity, `sq_error`
empty, and the frozen protected world unchanged (Jet Gun sentinel, `rich_jetgun`
vox flag, bus, quest table and every neighbouring buildable stub). Any divergence
after a stock effect is terminal `replay-failed`; nothing is rolled back and no
next model group or carried row is attempted.

**Tag mutators: offline only (orchestrator arbitration, 2026-11-02).** The
`hidepart`/`showpart` sequence is asserted by executing the extracted stock
bodies in the offline oracle and recording the calls they issue. The runtime
readback does **not** claim a tag trace: no builtin exposes it, so the mod
cannot observe it in game. Tag **appearance** therefore remains `Unverified`
until it is checked visually on the Android device.

**What the oracle models, and what it does not prove.**
`tools/lib/turbine_stock_fixture.js` extracts the actual PC x86 bodies of
`player_take_piece`, `player_destroy_piece`, `piece_unspawn`, `piece_destroy`,
`buildable_set_piece_built`, `buildable_all_built`, `player_build`,
`player_finish_buildable`, `buildablestub_finish_build`,
`sndbuildablecompletealias`, `onuseplantobjectuts`, `onpickup_common`,
`pickupfrombus`, `onuseplantobject_turbine`, `check_for_buildable_turbine_vox`,
`buildable_build_custom_func` and `builable_built_custom_func`, and executes
them under the same source translator as the rest of `gsc_offline.js`. The
model supplies: entity fields and a player object, notification/sound/tag
mutator/trigger-unregister primitives as event-log sinks, `getent` for the stub
model, and a synchronous thread dispatcher that preserves the receiver
(`__invoke_thread`). `getfunction` is a fixture lookup keyed by script path and
export, so a wrong path or a replaced hook can be distinguished. `wait` is a
no-op, so the completion barrier's timeout is tested by suppressing the
dispatch, not by modelling time.

The measured Android probe resolved `maps/mp/zm_transit_sq` /
`builable_built_custom_func` only. The other three paths
(`zm_transit_buildables::onuseplantobject_turbine`,
`zm_transit_buildables::onpickup_common`,
`zm_transit::buildable_build_custom_func`) use the same two-argument form but
were not individually measured; if any of them fails to resolve, `ready()`
refuses the table with `callback-unsupported`, so the failure mode is a refused
bench, not a wrong call.

It does **not** prove T6 VM semantics, real thread scheduling or ordering,
entity identity/uniqueness, Android builtin parity, or anything about the
engine after the replay returns. The synchronous dispatcher makes the barrier
look instant; on device it can take up to the one-second budget. Compilation is
verified separately by `tools/build_mod.sh --compile-gsc` (gsc-tool), and the
stock extraction fails loudly if a named body or an expected artifact file is
missing. Acceptance of the enabled route still requires the planned Android
run (partial and complete bench, inventory/ledger/owner inspection, visual tag
check, non-TranZit isolation).

## Part B: Deployed buildables: stock PC replay boundary


Owner: owl. Investigated 2026-11-02. This document refines the deployed-equipment
paragraph of `buildables.md` (part A) at commit `25f9535`; it does not supersede its other
construction findings. Scope: TranZit turbine creation, ownership, lifetime and
shared identity. Quest branch re-entry is a separate investigation.

### Evidence identity and coverage

All findings below are **static PC x86 T6 GSC bytecode decompilation**. No game
was launched, no native runtime observed, and no Android parity established.
The pre-existing core extraction is `artifacts/pc-round-source-recovered/`.
The old `artifacts/buildables-evidence/` map extraction was absent here; a new
read-only extraction into `artifacts/deployed-replay-transit/` returned **97
scripts, zero errors**, with unchanged before/after FF digests in its manifest.

Reproduction (output directory must not exist):

```sh
python3 tools/gsc_sources.py \
  --unlinker ~/.local/share/t6-savequit/tools/oat/Unlinker \
  --gsc-tool ~/.local/share/t6-savequit/tools/gsc/gsc-tool \
  --output artifacts/deployed-replay-transit \
  <BO2>/zone/all/zm_transit.ff \
  <BO2>/zone/all/zm_transit_patch.ff
```

`research/gsc-sources.md` (part A) describes the extraction/export-table checks. Evidence
here is the local raw/assembly/source plus manifests; no REA Evidence ID is
claimed because these already recovered script bodies answered this task without
a new native analysis session. Every source citation uses an alias from the
identity table below; line numbers include the generated header. Digests are
SHA-256, binding all cited functions/lines to these exact artifacts.

| Alias | Exact source path | Source SHA-256 | Raw bytecode SHA-256 |
|---|---|---|---|
| E | `artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/zombies/_zm_equipment.gsc` | `7a2de813a6674c40e504f695be3d1779065886ceb97e1a3564fe3c33f377fdce` | `5066dc230d6eac85146d54a068a0d021d4e84ac823c1a68ba7700237fc090942` |
| U | `artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/zombies/_zm_equip_turbine.gsc` | `c21248f628ff397a4ba12a5e0f7cddd804b0d5be9ad50749b5e316f92fdb98fa` | `b91eb35d85ffec011e2a4d98985c0efe42cab077dbdfbf872adbb84823b2d652` |
| B | `artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/zombies/_zm_buildables.gsc` | `86979658d6e52a50c92f2bd88d76808fe7814f8d2cc3d4753eb84ad87bfc7493` | `d6aac0b96a0c9b6d90ac09dc3b4a05fcec7cfc3ae5d29e8b30cb0c445c6f78c3` |
| P | `artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/zombies/_zm_power.gsc` | `5e451c25ebd632a1902990cb5f59899feaf6abb8308e782a4d7dd3d70498ae8c` | `cdf02177d04435ea61524ec0f1c658788e8144b935619bd40c5aec96a15ea789` |
| T | `artifacts/deployed-replay-transit/source/zm_transit_patch/maps/mp/zm_transit.gsc` | `a672629acc0d02b0ff097cef824b8a1bba120f627f468052d3878740bc46f752` | `2b30a13a5ee4dd89a9a521b989cff665b55c6981adb53f8a3e3c4ee138480864` |
| TB | `artifacts/deployed-replay-transit/source/zm_transit_patch/maps/mp/zm_transit_buildables.gsc` | `614effb5b9d02b27ef2a1894e318cd423e3482296ed85796f5baa615cf38b683` | `059a8675d88073239293f593f390c3fca8941c44b9c657ad7b3cec176064b58e` |
| Q | `artifacts/deployed-replay-transit/source/zm_transit_patch/maps/mp/zm_transit_sq.gsc` | `f64bc29b80e15c2fa7b5407d3dcec218e04c59b1a8c137d0fa8503ec82c0bf9c` | `735650bf4b975ae8be569972d71d845f039f4cba6bb6508f4e6c9f1611d7a18b` |

### B.1 Registration and prerequisites

- `T::include_equipment_for_level:1625–1639` includes `equip_turbine_zm`, installs
  `equipment_planted`, `equipment_safe_to_drop` and `use_safe_spawn_on_bus` as
  callbacks, and limits **jetgun**, not turbine, in this function. Actual limited
  status is registry-driven (`E::is_limited_equipment:329–340`); this is not a
  global absence proof for other initializers.
- `U::init:12–32` checks inclusion, sets `level.turbine_name`, registers transfer,
  drop, pickup and placement functions, registers the destruction callback,
  starts the connection listener, creates retrieve hints and loads effects.
  `E::register_equipment:46–73` additionally requires a truthy include entry.
  `E::init:14–26` installs the generic placement watcher and clientfield.
- `U::onplayerconnect:35–41` starts `onplayerspawned` on `connecting`.
  `onplayerspawned:44–53` starts `setupwatchers` and starts `watchturbineuse` after
  each `spawned_player`. `setupwatchers:56–60` waits for `weapon_watchers_created`
  and replaces the `equip_turbine` watcher's `onspawnretrievetriggers` with
  `E::equipment_onspawnretrievableweaponobject`.

Consequently replay must happen after registration, player spawn and listener
readiness, with the map's power registry, effects and unitrigger subsystem ready.
This is a dependency inference from those bodies, not a measured readiness
barrier. Re-running `init` late is not a proven way to initialize an existing
player: its connection loop waits for a future `connecting` event.

The table is distinct: `TB::include_buildables:62–73` registers the three turbine
parts and table callbacks; `TB::turbinebuildable:215–218` obtains
`level.turbine_buildable` for `turbine_buildable_trigger`. Its table-piece callback
`TB::onuseplantobject_turbine:295–318` shows/hides `tag_part_02` and checks voice
progress. It is **not** the deployed-turbine placement callback.

### B.2 Exact normal placement call order

The stock weapon-object callback is `E::equipment_onspawnretrievableweaponobject`
(`self` is the temporary weapon object; `player` is its owner):

1. Set `self.plant_parent = self`; if required, wait for `stationary` and frame
   end, or use the player's transform and wait a network frame (`E:466–501`).
2. Derive `equipment = watcher.name + "_zm"`. If this is current equipment,
   call `player equipment_to_deployed(equipment)` (`E:503–513`). That helper
   appends to `deployed_equipment`, clears `current_equipment`, takes the weapon
   except the riotshield case, and clears action slot 1 (`E:769–785`).
3. Choose the turret placement result's origin/angles, otherwise the temporary
   object's transform. Invoke `check_force_deploy_origin`, otherwise the optional
   Z override (`E:515–546`). TranZit `T::use_safe_spawn_on_bus:1785–1793` returns
   true on a moving bus and marks the temporary object movable, causing the
   generic caller to use the player's transform and parent.
4. Invoke `player [[level.zombie_equipment[equipment].place_fn]](origin,angles)`
   (`E:551`). For turbine this is `U::placeturbine:136–139`, which delegates to
   `E::placed_equipment_think:963–1024` and returns its model.
5. If defined, assign `replacement.owner`, `.original_owner`, `.name`; notify
   **the player** with `equipment_placed, replacement, self.name` (`E:553–558`).
6. Call `player [[level.equipment_planted]](replacement,equipment,self.plant_parent)`
   if installed, then `track_buildables_planted(self)`, then delete the temporary
   object (`E:560–568`). Tracking records demo/stat/VO effects, not a world-object
   identity registry (`B::track_buildables_planted:2763–2797`).

`E::placed_equipment_think:963–1024` itself performs this order:
spawn script_model and set transform/model; run `equipment_safe_to_drop` (on
failure delete it, take equipment and return undefined); obtain hint/icon;
generate pickup unitrigger (default radius 32, height 64, offset 12 along up);
set bidirectional stub/model and equipname fields; start zombie attraction and
explosion watchers; update the limited-equipment dropped registry if applicable;
add to destructible-equipment list and return. The unitrigger's origin/spawn
callbacks and static/dynamic registration are set in
`E::generate_equipment_unitrigger:921–929`. Its think thread is
`E::placed_equipment_unitrigger_think:1053–1068`, which checks pickup eligibility
and invokes `pickup_placed_equipment:1070–1091`. A bare model misses these effects.

#### Player watcher and map callback are both required

`U::watchturbineuse:63–80` receives `equipment_placed`, filters on
`level.turbine_name`, calls `cleanupoldturbine()`, assigns
`player.buildableturbine = weapon`, threads `startturbinedeploy(weapon)`, and
notifies **level** with `turbine_deployed`, in that source order. It ends on death,
disconnect or replacement of its own watcher. The level event is a deployment
announcement, **not a power-ready acknowledgement**.

`T::equipment_planted:1796–1831` checks the supplied `groundfrom` for bus contact.
Off-bus lava takes the equipment, waits 0.05 and emits `_taken`. On-bus placement
can re-register a static trigger as dynamic, links the model to `level.the_bus`,
enables moving-platform support, sets stub link/origin parents, and sets
`equipment_can_move`, `isonbus`, `move_parent`.

The normal path notifies before this callback. Source order does not prove
relative execution of the newly awakened/started threads. In particular
`U::startturbinedeploy:274–275` only starts `turbinepowermove` if
`weapon.equipment_can_move` is already true. Do not infer a scheduler guarantee
from these adjacent source statements.

### B.3 Stock shortcut usable by a restore, and its limits

`E::equipment_drop_to_planted(equipment,player):628–658` is a useful **existing
composition entry point**, with no temporary missile needed:

1. If current equipment matches, `player equipment_to_deployed(equipment)`.
2. Call the registered placement function at **player.origin/player.angles**.
3. Set returned object's owner, original_owner and name.
4. Call the map's equipment_planted callback with `groundfrom = player`.
5. Notify the player `equipment_placed`.
6. Track the **replacement** in buildable statistics.

Unlike normal placement, this path finishes the map callback before notifying.
It has no transform parameters and no return statement. It therefore does not
provide a universal arbitrary-position, silent, state-preserving restore API.
A candidate replay can use it after carefully staging the player's transform
and current/deployed equipment, then resolve the new entity through
`player.buildableturbine`; that staging and completion handshake are **unverified**.
It can consume equipment on unsafe ground. Bus detection uses the player as
parent. It also emits live deployment and statistics effects.

For exact world transforms, `player U::placeturbine(origin,angles)` can reuse
model/trigger/damage/attraction setup, but its caller still owes ownership, name,
inventory transition, map callback and the player notification. Calling only
`startturbinedeploy` skips construction and map setup; calling only `placeturbine`
skips the owner watcher. Reusing these stock pieces is supported by their bodies;
no successfully replayed restore is claimed.

#### Operational state belongs partly to the player

`U::startturbinedeploy:239–281` starts cleanup, initializes health **1200** and
power level **4** only when health is undefined, initializes round_start to
`level.round_number` when absent, then starts decay and intermittent-power
threads, audio, animation, power/EMP handling, optional movement and disconnect
deletion. It waits for weapon `death`, starts poweroff and cancels cleanup.
`U::turbinepowerthink:307–340` starts the EMP watcher and responds to
`turbine_power_change`. `U::turbinepoweron:389–419` performs warmup before creating
local power at radius **335**; `P::add_local_power:248–262` creates a fresh source,
applies power and appends it to `level.local_power`. `P::end_local_power:297–312`
reverts and removes that source. Restoring a boolean cannot substitute for these
source registrations.

Preserve logical health/power level, intended power_on, round_start and EMP
remaining duration as candidate snapshot state, not entity pointers or old
`gettime()` values (`U::turbinewarmup:366–387`, `turbinedecay:560–635`). Decay spends
health every second while powered, with local-power cost, and intermittent
power uses randomized waits (`U::turbinepowerdiminish:665–702`). Exact phase and
random wait continuation are not reconstructed by the entry point.

Critical ordering constraint: `watchturbineuse` cleans the old turbine **before**
assigning the new one. `U::cleanupoldturbine:84–114` removes old local power and
stub, stops sound, deletes the old model, and clears health/EMP fields when an
old model exists unless preserve_state is true. Preloading saved health then
notifying while an old turbine still exists can erase that state. A clean
fresh-player case avoids that specific branch; runtime synchronization remains
open. Derived `localpower`, `turbine_power_is_on`, warming flags, model/stub and
clientfields must be rebuilt, not copied as live references.

Cleanup coverage: `U::watchforcleanup:116–124` waits for death_or_disconnect,
`equip_turbine_zm_taken` or `_pickup`; pickup preserves health/EMP. Generic
retrieve moves deployed inventory back, deletes the model, restores ammo, and
tracks retrieval (`E::equipment_retrieve:571–625`,
`equipment_from_deployed:788–814`); turbine drop/pickup transfer scalar fields
between item and player (`U::dropturbine:142–163`, `pickupturbine:166–181`).
Disconnect deletion also unregisters the stub (`B::delete_on_disconnect:2619–2637`).
Explosion and zombie damage use the owner's equipment_damage ledger with a
separate **1500** threshold (`E::player_damage_equipment:1336–1355`,
`item_damage:1358–1377`, `item_watch_explosions:1393–1412`). That ledger is separate
from turbine_health; restoring only decay health misses accumulated attack damage.

### B.4 Multiple/shared instances and a persistent identity contract

**Observed stock identity is reference identity, not a persistent ID.**

- The per-player watcher deletes the old turbine before assigning its one
  `buildableturbine` slot (`U:74–79,84–114`). Thus this stock path supports one
  currently referenced deployed turbine per player. Multiple players can have
  separate same-named models; two saved deployed turbines for the same solo
  owner cannot be replayed through that watcher without replacement. This is a
  stock-path bound, not a claim that other mods cannot spawn more.
- Transfer swaps turbine references, localpower and scalar state between players,
  emits `_taken`, rewrites original_owner and restarts deployment
  (`U::transferturbine:184–236`). Owner identity is mutable; an equipment name
  or original owner's current entity number is not a durable instance key.
- Table stubs store equipname, targetname, authored transform and buildablezone,
  then append to `level.buildable_stubs` (`B::setup_unitrigger_buildable_internal:
  1342–1425`). Their array ordinal is not proven stable across restarts.
- Part definitions store model/buildable names, authored spawn candidates and
  slot, defaulting max_instances to 256 (`B::generate_zombie_buildable_piece:
  206–246`). Zone construction either reuses generated_piece or generates
  another, and appends the selected reference to zone.pieces
  (`B::buildable_piece_unitriggers:1250–1299`). Generation can pick a random spawn
  (`B::generate_piece:1220–1247`); world origin is not an immutable identity.
- TranZit explicitly shares the battery definition between PaP and electric trap
  with can_reuse=0 (`TB::include_buildables:30,56,91`), allowing separate generated
  pieces. It shares the hatch definition between bus/diner with can_reuse=1
  (`TB:110,119,124`); `B::add_buildable_piece:290–310` mutates that same definition,
  and the reuse branch can point both zones to one generated_piece. Preserve
  aliasing rather than creating one physical piece per zone membership.

**Proposed persistence contract, not a verified stock API:** allocate snapshot
object IDs for distinct references during capture, and serialize all alias edges
against those IDs. Reconstruct an ID-to-new-entity map during replay. Identify
construction sites using map/content identity plus authored targetname, equipname,
transform and parent identity, with an explicit collision check; record part
membership as site + part descriptor and alias edges. Identify deployed objects
by their own snapshot ID plus equipment type, logical owner, world/bus parent and
transform. For the stock solo turbine, validate at most one deployed object for
that owner before replay. Do not use quest slot A/C, an array index, coordinate,
or equipname alone as the global object key. Stability across map revisions and
modded maps is not established; reject ambiguity rather than choose a match.

### B.5 Listener surface touching quests (re-entry deliberately not claimed)

`Q::maxis_sidequest_a:338–393` scans player.buildableturbine in the tower volume,
stores actual entities as A_turbine_1/2, attaches cleanup and power watchers, then
waits on `turbine_deployed` or `equip_turbine_zm_cleaned_up`.
`Q::maxis_sidequest_c:428–529` similarly stores C turbine references and distinct
screecher zone references. Both entry bodies reset references, so replaying a
notification or blindly restarting those functions is not proven to resume a
saved branch. `Q::turbine_power_watcher:311–335` derives entity.powered from the
player's power/EMP fields after waits. `Q::turbine_watch_cleanup:863–870` guards
against duplicate installation and waits for model death before notifying level.

These are necessary consumers to audit, not proof of quest reconstruction.
`turbine_deployed` does not install a quest branch that is absent or has ended.
No solo completion claim follows from observing the two turbine slots.

### Unverified

- No PC runtime replay, scheduler ordering, idempotence, readiness barrier or
  snapshot-ID collision test. Static entry points are established; a supported
  restore implementation is not.
- No Android/Wii U script-body match or in-game validation. The Android extraction
  `<APK>` is absent on this host at investigation time. PC bytecode
  and GSC source do not prove Android load compatibility or semantics.
- Quest branch re-entry, bus transform reconstruction, paused decay/intermittent
  phase, EMP duration rebasing and full non-turbine equipment coverage remain
  outside the established replay proof.

Next three concrete experiments:

1. In an explicitly planned isolated PC solo TranZit run, log normal placement
   and equipment_drop_to_planted at safe ground and on a moving bus: placement
   callback entry/exit, equipment_placed consumption, buildableturbine assignment,
   equipment_can_move test, local power creation, pickup and destruction. Repeat
   fresh-player and old-turbine cases with non-default health and damage ledger;
   verify no duplicate trigger/power source and no saved-health reset.
2. In a separate quest re-entry investigation, bind captured object IDs and zone
   identities to the A/C references and trace the owning branch threads before
   selecting a checkpoint entry. Include shared battery instances, aliased hatch
   membership and duplicate authored site keys in the identity test matrix.
   Prove listener attachment and post-replay pickup/death wakeups in-game.
3. Re-extract the Android acceptance build/content with recorded digests, compare
   these exact placement/watcher/callback bodies and registrations, then execute
   the same ground/bus, health/damage, pickup and cleanup matrix on Android.
   Only those results can establish acceptance-target replay.

## Part C: Craftables on Mob of the Dead and Origins: one shared layer, one table of rows


Owner: researcher, task t_56da5a70, 2026-11-11.
Static work only: extracted PC sources and
compiled script assets, the re-extracted stock mapents, the repo's offline
storage contract, and read-only `adb shell sha256sum` / `ls`. No game launch, no
write to the game, prefix or device, no `mod/` change.

**What this document does.** It defines the single craftables layer that both
maps use, and it is the layer that the two existing map designs plug into:

* **PC** = [prison.md](prison.md#part-b-mob-of-the-dead-capture-and-replay-of-the-craftables-pieces-shared-inventory-crafted-tables) (task t_9ffdb08e,
  branch `wt/t_9ffdb08e`, commit `0877950`). Its §5-§6 capture/replay machinery
  and §9.3 code layout are **superseded by §3 of this file** (the Mob behaviour is
  unchanged, the code becomes one interpreter plus Mob rows). Its Mob-only parts
  stay valid and owned there: key doors, plane away, fuel cycle, final quest,
  reveal gates, the Mob `prison.world` envelope and its 2048-byte finding.
* **S2** = [tomb.md](tomb.md#part-b-origins-zm_tomb-staffs-phase-s2-pieces-craft-held-charger-upgraded) (task t_1426f1e7, branch
  `wt/t_1426f1e7`, commit `95a6621`). The staffs, their pieces, gems, chargers
  and the `staffs` object stay owned there and are **not** redefined here. Two
  S2 items change hands (§5.3): the gramophone/record piece states and the
  craft-hold refusal.
* Also cited: **S1** = tomb.md (part C) (branch `wt/t_f1614089`, owner
  of `tomb.world` v1), **AL** = prison.md (part A) (branch `wt/t_2f692f41`),
  **DLC5** = research/dlc5.md (part A) + `mod/_savequit_dlc5_rows.gsc` (branch
  `wt/t_fafc736b`, commit `81667a4`, the "one interpreter, one table of rows"
  precedent).

### C.0 Executive summary (five lines)

1. **Common, to the byte**: the compiled `maps/mp/zombies/_zm_craftables.gsc` asset is the same 48 246 bytes in `zm_prison_patch.ff` and `zm_tomb_patch.ff` (SHA-256 `1de03f0c…33a1`; both FFs identical on the phone). Same bootstrap order, same state fields, same shared inventory, same `craftables_crafted` ledger. So the layer is one capture, one plan, one replay and one stock fixture, written once.
2. **Per map, only rows**: Mob gives 5 craftable rows (shield, acid kit, key, plane, fuel; 17 pieces) and Origins gives 3 (drone, shield, gramophone; 12 pieces). Each map also has one header row: its open-table count, one extension integer (Mob `keydoors`, Origins `drone`), and two hooks. The staffs stay in S2.
3. **Elo's solo case is already stock** for every row piece. On both maps shared pieces go to `in_shared_inventory`, with no slot and no limit. The only exceptions are Origins' 4 gems (S2) and Mob's plane and fuel outside forever-solo. Capture stores one letter per piece. Replay needs a single order rule: all crafts first, then all holds.
4. **Refusals: 14 in total.** 11 are common to both maps (4 at capture, 7 at restore), 3 are Mob-only (plane away, fuel before reset, final quest), and Origins' drone, shield and gramophone add none. That is 2 fewer than PC's 16, and S2 loses 2 more (the craft hold is merged into the common one, the gramophone table is lifted). **Schema**: one common `craft` object inside each map's world model. It costs +0 B on Mob (PC's shape) and +58 B on Origins, against +112 B for a per-map named model, with no schema bump.
5. **To measure on the device** (§9): `getfunction` of the 3 `_zm_craftables` entries on both maps; the solo carry (Mob forever-solo sharing, plus Origins drone, shield and records held together, then crafted); and the held drone (its table origin moves by -10000 and it is missing from the core rows), re-granted through the stock body. Separately, a late Origins save is already over the 2048-byte bank with S2 alone (2083 B), as Mob is (PC §9.2): this blocker is pre-existing.

### C.1 Evidence and notation

`P/` = `artifacts/map-compatibility/source/zm_prison_patch/maps/mp/`, `O/` =
`artifacts/map-compatibility/source/zm_tomb_patch/maps/mp/`, `OZ/` = `O/zombies/`
(gsc-tool decompiles, **[pc-bc]**: T6 PC x86 bytecode). `R/` =
`artifacts/map-compatibility/raw/` (the compiled script assets as Unlinker wrote
them). `C/` = `artifacts/pc-round-source-recovered/source/patch_zm/` (common
zone; `CZ/` = `C/maps/mp/zombies/`). `E-P/`, `E-O/` = scratch re-extractions `prison-ents/…/zm_prison.d3dbsp.ents`
and `tomb-ents/…/zm_tomb.d3dbsp.ents`. Line numbers of `_zm_craftables.gsc` hold
for both `P/zombies/` and `OZ/` (same file, §2.1).

| Artifact | SHA-256 |
|---|---|
| `zone/all/zm_prison_patch.ff` (PC, and phone 2026-11-11) | `9406051d93926944167af3824ddb9ba2f11c6b40b16df9d752dcb832b48ba109` |
| `zone/all/zm_tomb_patch.ff` (PC, and phone 2026-11-11) | `770d8a2c3558c9e4c981d8d6db6bd67698111f01e8be32423c66b71719b4c2ca` |
| `R/zm_prison_patch/maps/mp/zombies/_zm_craftables.gsc` (48 246 B) | `1de03f0c94a0dacc229e8b4fc31b41c0465f349f5c3ba83dc20dc76f075433a1` |
| `R/zm_tomb_patch/maps/mp/zombies/_zm_craftables.gsc` (48 246 B) | `1de03f0c94a0dacc229e8b4fc31b41c0465f349f5c3ba83dc20dc76f075433a1` |
| `P/zombies/_zm_craftables.gsc` and `OZ/_zm_craftables.gsc` (2921 lines) | `16c5a880008469730850ab2ed22a884ebb83269092693cc4a9a48af2825cc93a` |
| `O/zm_tomb_craftables.gsc` (1384 lines) | `d6a41e663e4ad42d98e354e8216467194ffbc74b1a0733a82dde2745b21fb07f` |
| `P/zm_alcatraz_craftables.gsc` (973 lines) | `b27a67f5…e820` (PC §1) |
| `E-P/` | `30a2a7f6d1fa055c916cecf4232e80c91df803c52fa615ddae8019672b72929b` |
| `E-O/` | `3085e6c9c263fac28335f5fee070da6b017f681ccf126ce57b3bc662a4069de9` |

Extraction tools: `artifacts/map-compatibility/manifest.json` (Unlinker
`fe36b530…`, gsc-tool `0b6ea1d2…`), whose two FF hashes equal the rows above.
Phone: `adb -s 192.168.1.134:40805 shell sha256sum` in
`/sdcard/Emu/pluto_t6_full_game/zone/all/` returned both hashes above;
`scripts/zm/` holds `reviveIconFIX.gsc`, the `sq_*` release and DLC5 folders,
no `zm_tomb`/`zm_prison` folder, and `find -iname '*craftable*'` returns nothing.
The port therefore loads these exact compiled bodies on both maps.

Size measurement: `research/evidence/craftables-shared/measure.py` (offline
contract `tools/lib/savequit_contract.py`, schema v8, bank 8 × 256 B). Reproduce:
`python3 research/evidence/craftables-shared/measure.py` from the worktree root
(output of this run: `research/evidence/craftables-shared/measure.out.txt`).

### C.2 The common base, proven at the source

#### C.2.1 What is identical

| Item | Mob | Origins | Proof |
|---|---|---|---|
| Framework `_zm_craftables` (compiled) | `zm_prison_patch.ff` | `zm_tomb_patch.ff` | same 48 246 bytes, same SHA-256 (§1). Not in the common zone (absent from `CZ/`): each map ships its own copy, and the two copies are byte-equal |
| Bootstrap order | `_zm_craftables::init`, map `include_craftables`, map `init_craftables` (`P/zm_alcatraz_classic.gsc:31-33`), `think_craftables` thread (`:46`) | same, with `randomize_craftable_spawns` (records) between `init` and `include` (`O/zm_tomb_classic.gsc:17-20,27`) | cited lines |
| Registries | `level.zombie_include_craftables[name]` (`include_zombie_craftable`, `:189-198`); the **same struct** aliased as `level.zombie_craftablestubs[name]` by `add_zombie_craftable` (`:141-181`, alias at `:171`); `level.a_uts_craftables` (stubs, `:1217`) | same | one framework |
| Map wrappers | `include_craftable`, `is_craftable`, `is_part_crafted`, `wait_for_craftable`, `check_solo_status` | same bodies, character for character | `P/zm_alcatraz_utility.gsc:14-36,443-449` vs `O/zm_tomb_utility.gsc:201-231` (function-level text compare) |
| Piece fields | `piecespawn.in_shared_inventory` (shared hold, `:694-695`), `.crafting` (`:1317-1332`), `.crafted` (`:1286-1315`), `player.current_craftable_piece` (personal hold, `:698`) | same | PC §2.2 lists writers; not repeated |
| Craft ledger | `craftablespawn.crafted`, `stub.crafted`, `level.craftables_crafted[name] = 1`, notify `<name>_crafted` (`player_finish_craftable`, `:1577-1584`; ledger declared `:25`) | same | |
| Shared inventory | a shared pickup never fills `current_craftable_piece` and never drops (`:672-700`, drop paths `:308-342,633-665` only touch `current_craftable_piece`) | same | |
| Craft rule | `need_all_pieces` craftables accept only when every piece is held; otherwise any held uncrafted piece (`craftable_can_use_shared_piece`, `:1257-1284`); one craft marks **every** held shared piece of that craftable (`:1305-1313`) | same | |
| Open tables | 3 `open_craftable_trigger` stubs (`opentablecraftable`, `:2337-2343`, trigger deleted); a craft copies the source stub's identity into the open table and removes the source (`craftable_transfer_data`, `:1434-1459`); the stub keeps its `origin` | 3 stubs as well (`E-O/`: `-888 2331 -196`, `2312 723 40`, `146.353 -2987.08 108`) | `E-P/` (PC §2.1) and `E-O/` |
| Source stubs of open craftables | `riotshield_zm_craftable_trigger` and `packasplat_craftable_trigger` at z = -1208 | `riotshield_zm_craftable_trigger` and `quadrotor_zm_craftable_trigger` at x = -7040 | `E-P/`, `E-O/`: both maps keep the dedicated stubs outside the playable space and build only on the open tables |
| Completion | `craftable_place_think` calls `onfullycrafted` with **no argument**, stops if it returns false, then removes a `persistent == 0` stub and unregisters it (`:2033-2051`); persistent 1 serves the item (`:2134-2213`) | same | |
| Gates | stats: `level.zm_disable_recording_stats` (`add_map_craftable_stat :2821`, `CZ/_zm_stats.gsc:529-551`); voice: `player.dontspeak` (`CZ/_zm_audio.gsc:479-480`) | same | |
| Shield item | `onbuyweapon_riotshield` | identical body | `P/zm_alcatraz_craftables.gsc:767-774` = `O/zm_tomb_craftables.gsc:767-774`; both shields are registered by `register_equipment_for_level` (`P/zm_prison.gsc:724`, `O/zm_tomb.gsc:947`, `CZ/_zm_utility.gsc:3396-3405`), so the core `equipment` row already captures a held shield on both maps |
| Shield modules | `_zm_riotshield_prison`, `_zm_weap_riotshield_prison` | `_zm_riotshield_tomb`, `_zm_weap_riotshield_tomb` | equal after renaming, except 3 lines outside the grant/health path (`endon("destroy_riotshield")`, ragdoll limit check, `get_round_enemy_array_wrapper`) |
| Shield piece HUD | world clientfields `piece_riotshield_dolly/door/clamp` | same three names (pieces named top/door/bracket) | `P/…craftables.gsc:140-142`, `O/…craftables.gsc:339-341` (versions 9000 vs 14000) |

#### C.2.2 What diverges (and how the layer absorbs it)

| Divergence | Mob | Origins | Absorbed by |
|---|---|---|---|
| Rows: names, pieces, `need_all_pieces`, `persistent`, triggers, callbacks | PC §2.1 | `O/zm_tomb_craftables.gsc:48-62` (add), `:198-318` (pieces), `:479-519` (triggers) | the row table (§3.2) |
| `craftable_piece_swap_allowed` | 0 (`P/…craftables.gsc:25`) | 1 (default, `:22`) | matters only for personal pieces; no row piece is personal in solo (§4) |
| Open-table prompt | Mob wrapper `prison_open_craftablestub_update_prompt` returns the stock function (`P:44,262-266`) | stock `open_craftablestub_update_prompt` (set by `init`, `:34-39`) | always called through the stub pointer `T.custom_craftablestub_update_prompt` (copied at `:1181-1182`) |
| `level.custom_craftable_validation` | Brutus table lock (`P/zombies/_zm_ai_brutus.gsc:127,2580-2610`; charges the score on a locked table) | `tomb_custom_craftable_validation`: records `level.quadrotor_status.pickup_trig = self.stub` (`O:1099-1131`, line 1103) | row field `precraft` (§3.2): only Origins' drone calls it |
| Persistent-item hooks | none | `level.zombie_craftable_persistent_weapon`, `level.zombie_custom_equipment_setup` (`O:64,66`) | the common grant mirrors the stock serve loop, hooks included (§3.3 G) |
| Piece callbacks | `onpickup_common`: sound + mover + owner (`P:208-216`) | sound + owner + a Samantha conversation thread (`O:605-635`) | identity check by `getfunction` + `!=` (V-callback); story VO named |
| Sharing of row pieces | plane and fuel shared only in forever-solo (`P:76-88,112-124`) | drone, shield, records shared in every mode (15th argument `1`, `O:199-201,211-213,710-716`) | capture reads live `is_shared` (C-not-shared) |
| Stub creation pace | immediate | 2 stubs per network frame (`craftable_wait_your_turn`, `O:457-477`) | readiness counts the row stubs (V-not-ready) |
| Late stub | `refuelable_plane` stub only after flag `spawn_fuel_tanks` (`P:182-197`) | none | row flag `late` (letter `N`) |
| Drone as an item | n/a | registered by `_zm_equipment::register_equipment` only (`OZ/_zm_ai_quadrotor.gsc:24`), **not** by `register_equipment_for_level`; `inventoryType item`, `offhandSlot Equipment` (OAT weapon dump `tombff/out/weapons/equip_dieseldrone_zm`, sha `760bc4ff…`) | the core `equipment` row never stores a held drone (`mod/_savequit_capture.gsc:246-259` reads `level.zombie_equipment_list`); it is flagged only as `unclaimed:equip_dieseldrone_zm` by `_savequit_offhand::cross_check` (`mod/_savequit_offhand.gsc:96-127`). Origins header extension `drone` (§5.2) |
| Table origin moves | never | a held or flying drone calls `trigger_off` on its **table stub** (`quadrotor_set_unavailable`, `O:1033-1038`), which moves `stub.origin` by -10000 in z and keeps the real one in `stub.realorigin` (`C/common_scripts/utility.gsc:1033-1041`) | table identity = `realorigin` when defined (guard G-origin) |

### C.3 The single layer

#### C.3.1 Files and functions (for the code card)

Shipped in `sq_maps` (stock BO2 map extensions, `mod/bundles.json`), with no new
release file. The fusion counts files, not sources: release-packaging.md (part C),
release-packaging.md (part B).

| File | Content |
|---|---|
| `mod/_savequit_craft_rows.gsc` | **the table**: `rows()` returns one header row per map and one row per craftable (§3.2). Rows are carried in a struct, not a plain array argument, like `_savequit_dlc5_rows.gsc` (a plain array argument is not shared on the T6Requiem VM, DLC5 rows comment); no struct subscript (RECON 2026-11-10 guest rule, S2 S20) |
| `mod/_savequit_craft_format.gsc` | the single declaration of the `craft` object (§7.1): builder and strict parser, lengths and ranges driven by the rows |
| `mod/_savequit_craft.gsc` | the interpreter: `capture(header)`, `plan(plan, data, header, player)` (called from the map's `plan_world`, `mod/_savequit_restore.gsc:102-106`), `replay(plan, player, hooks)`, `readback(plan, player)`, plus the primitives S2 may reuse: `guards_on/off`, `take(piecespawn, player)`, `craft_at(stub, player)` |

PC §9.3 planned `_savequit_prison_craft.gsc` and
`_savequit_prison_craft_format.gsc`: replaced by the three files above, plus the
Mob hooks (key doors, fuel projection, Mob-only capture checks), which live in
the Mob adapter next to AL's machines. Origins gets no craft file: its two hooks
are a few lines in the tomb adapter.

Lookups: `maps/mp/zombies/_zm_craftables::player_take_piece`, `::player_craft` and
`::craftablestub_remove` are resolved with `getfunction` only once the map key
matches a header row. `_zm_craftables` is outside the common zone, and an
unresolved qualified reference rejects the whole fused file on other maps (S2 §11
and RECON 2026-11-06, same rule as `_savequit_buildables_replay.gsc:16-17`).
Map callbacks are never called by name: the layer calls them through the pointers
the stock code already holds (`stub.craftablestub.onfullycrafted`,
`T.custom_craftablestub_update_prompt`, `level.custom_craftable_validation`,
`level.zombie_craftable_persistent_weapon`, `level.zombie_custom_equipment_setup`,
`level.zombie_include_craftables[x].onbuyweapon`). It looks them up by name only
for the identity check V-callback. Common modules (`_zm_unitrigger`,
`_zm_equipment`) stay static.

#### C.3.2 The table (one place; the map supplies nothing else)

**Header row** (one per map):

| Field | Mob | Origins |
|---|---|---|
| `map` | `zm_prison` | `zm_tomb` |
| `open_tables` | 3 | 3 |
| `ext` (name, range) | `keydoors`, 0-31 (PC §5.1) | `drone`, 0-1 (§5.2) |
| `hooks` (function pointers given by the map adapter at registration) | `ext_capture`, `ext_check` (PC C5 key/steering coherence, C6-C8), `ready` (PC §6.1 nixie + master-key side), `before_crafts` (PC §6.3 step 2, key doors), `after` (PC §8 fuel projection) | `ext_capture` (drone held), `ext_check` (drone flags, §5.2), `ready` (`level.quadrotor_status` defined) |

**Craftable rows** (row order and piece order define the `pieces` letters):

| Map | Craftable | Pieces (registration order) | Table | `need_all` | `persistent` | Flags | `precraft` | `grant` |
|---|---|---|---|---|---|---|---|---|
| Mob | `alcatraz_shield_zm` | dolly door clamp | open | 1 | 1 | | | `equipment` |
| Mob | `packasplat` | case fuse blood | open | 1 | 0 | `locate=blundergat_upgrade` | | |
| Mob | `quest_key1` | p6_zm_al_key | none (pieces only) | - | - | `early` | | |
| Mob | `plane` | cloth engine fueltanks steering rigging | fixed | 0 | 0 | | | |
| Mob | `refuelable_plane` | fuel1 fuel2 fuel3 fuel4 fuel5 | fixed | 0 | 0 | `late`, `replay=none` (PC §8 projection) | | |
| Origins | `equip_dieseldrone_zm` | body brain engine | open | 1 | 1 | | `validate` | `ext:drone` |
| Origins | `tomb_shield_zm` | top door bracket | open | 1 | 1 | | | `equipment` |
| Origins | `gramophone` | vinyl_player vinyl_master vinyl_air vinyl_ice vinyl_fire vinyl_elec | fixed | 0 | 1 | | | |

Sources: Mob PC §2.1. Origins: add/need_all at `O:48,51,62`; pieces at
`O:199-208,211-222,297-317` (`add_craftable_piece` order); persistent from the
trigger-think arguments `O:482,488,518`; open tables from `make_zombie_craftable_open`
`O:50,53`. `need_all` and `persistent` are **expectations**: the interpreter
reads the live `craftablestub.need_all_pieces` and `stub.persistent`, and a
mismatch is C-unobservable/V-live-mismatch. That turns a third-party or modified
map into a refusal instead of a wrong replay.

Field meanings (closed vocabulary, interpreted only by `_savequit_craft`):
`table` = `open` (built on one of the header's open tables), `fixed` (the
craftable's own stub, found by `equipname`), `none` (pieces only); `locate` =
targetname of the entity whose origin marks the table once a `persistent 0`
open stub left the registry (`P:733-741`); `early` = hold before
`before_crafts`; `late` = letter `N` allowed (stub not spawned yet); `replay=none`
= captured and validated, not replayed (the map hook names it); `precraft =
validate` = call `proxy [[level.custom_craftable_validation]](player)` with
`proxy.stub = T`, mirroring `:1979-1984`, and require `true`; `grant` = how a held
crafted item is restored (§3.3 G).

The staffs (`elemental_staff_*`) are deliberately **not rows**: their pieces have
reveal threads, a personal gem and a teleport plinth, all modeled by S2 §2-§3.
S2 calls the primitives `guards_on/off`, `take` and `craft_at` instead of
writing its own copies (§5.3).

#### C.3.3 Interpreter

**Capture** (round boundary, synchronous, before `start_of_round` as PC §5.2;
returns `undefined` with `level.sq_error` on the first failing rule):

1. For each row, check the live registry: the craftable exists, `a_piecestubs`
   names equal the row's in order, `generated_instances ≤ 1`, `need_all` and
   `persistent` match, the open-table origin set has exactly `open_tables`
   distinct points (live stubs with `targetname == "open_craftable_trigger"`
   plus `locate` origins). Else **C-unobservable**.
2. For each row piece: `is_shared != 1`, or `player.current_craftable_piece`
   belonging to a row craftable, gives **C-not-shared**. `crafting == 1` (on any
   craftable, staffs included) gives **C-crafting**. Then the letter:
   `crafted` → `C`; `in_shared_inventory` → `H`; model and unitrigger defined →
   `F`; no piecespawn on a `late` row → `N`; anything else → C-incoherent.
3. Tables: for each `open` row whose pieces are all `C`, take the stub with
   `targetname == "open_craftable_trigger"` and `equipname ==` the craftable, or
   the `locate` entity. Its point is `realorigin` if defined, else `origin`
   (**G-origin**). The table char is its index in the ascending order of the
   origin set; `-` when not all `C`.
4. Coherence (**C-incoherent**): a `need_all` row with 1 or 2 `C`; all `C`
   without a matching table; `craftables_crafted[name]` disagreeing with all `C`;
   `N` mixed with other letters; then the map's `ext_check`.
5. `ext = hooks.ext_capture()` (range-checked by the format).

**Plan** (read-only, from the map's `plan_world`): strict parse of `craft`
(**V-bad-shape**, which also rejects a shield id in the core `equipment` row
without its row's `CCC`); remove each `grant=equipment` row's id from
`plan.equipment`, so the core never `giveweapon`s a shield
(`mod/_savequit_restore.gsc:495-505` skips the shield health init); record the
grants for step G.

**Replay** (world phase, one transaction, all refusals before the first
mutation, then `rt.restore_irreversible`):

0. Readiness, polled up to 10 s: every row stub present (by `equipname`, open
   tables counted), every non-`late` piecespawn spawned, then `hooks.ready()`.
   Else **V-not-ready**. Live checks: V-live-not-fresh, V-live-mismatch,
   V-entry-unresolved, V-callback-unknown (§6).
1. `guards_on`: save, then set `level.zm_disable_recording_stats = 1` and
   `player.dontspeak = 1` (PC §6.3 step 0, now for both maps).
2. Early holds: `take` every `H` of `early` rows (Mob key).
3. `hooks.before_crafts()` (Mob: key doors 1→5, door 5 before steering, PC §6.3
   step 2).
4. **Crafts, one craftable at a time** (rule **R0**):
   * `open` row with `CCC`: `take` its pieces; `T` = the open table of the saved
     index (`equipname == "open_table"` in a fresh world); call
     `T [[T.custom_craftablestub_update_prompt]](player)`; require
     `T.n_open_craftable_choice == 0` and one available craftable (the prompt
     has now set `T.equipname` to the craftable, `:1791-1794`); **then**, for
     `precraft=validate`, call the validation proxy. That is the stock order: the
     prompt runs on trigger refresh, before the use that runs the validation, and
     `tomb_custom_craftable_validation` only records the table when
     `T.equipname` is already the drone (`O:1101-1103`). Then
     `player_craft(T.craftablespawn)`.
   * `fixed` row with any `C` (and `replay` not `none`): `take` exactly the `C`
     pieces; `player_craft(stub.craftablespawn)`.
   * Then, **in the same execution slice, no wait**, if the craftable is
     complete, mirror `:2033-2051` once: `b = stub [[stub.craftablestub.onfullycrafted]]()`
     when defined; stop if false; `persistent == 0` → `craftablestub_remove` +
     `unregister_unitrigger`. This is the stock order. The acid kit's machine
     reads `m_upgrade_machine` on resume (PC T12), and the drone's
     `onfullycrafted_quadrotor` (`O:756-765`) reads the `pickup_trig` that
     `validate` just set.
5. Holds: `take` every remaining `H` of every row (`replay=none` rows excepted).
6. **G, grants**, mirroring the stock serve loop `:2173-2210` without its
   `sethintstring` (there is no trigger entity remotely, the same rule S2 §6
   applies to staffs): `proxy.stub = T`. If `level.zombie_craftable_persistent_weapon`
   is defined and `proxy [[…]](player)` is true, stop. If `level.zombie_custom_equipment_setup`
   is defined and `proxy [[…]](player)` is true, stop. Otherwise `equipment_buy`,
   `giveweapon`, `setweaponammoclip(…, 1)`, then `onbuyweapon` (or action slot 1),
   and `T.hint_string = str_taken`. The shield goes through the last branch on
   both maps (both Origins hooks return false for it, `O:1135-1178`,
   `O:1057-1084`). The drone goes through `setup_quadrotor_purchase`, the stock
   body that gives the item, sets action slot 2, takes the table offline and
   starts `quadrotor_watcher` (`O:1055-1084`).
7. `hooks.after()` (Mob fuel projection, named).
8. `guards_off`: restore both saved values exactly, including `undefined`.
9. **Readback**, terminal on mismatch (`T1 restore: craft readback <detail>`):
   each piece letter equals the save; `craftables_crafted` per row; open tables'
   `equipname` and `persistent`; granted items held exactly once; then the map's
   readback (PC §6.3 step 7 plane fields; Origins `quadrotor_status.crafted`,
   `picked_up`, `pickup_trig == T`).

`take` = guarded `player_take_piece`: the piece's model and unitrigger must be
defined and the piece neither held nor crafted (each piece is taken at most once,
no duplicate possible); afterwards it reads `in_shared_inventory == 1` back.

### C.4 The solo case: carry every piece at once (treated once, both maps)

* **Stock already allows it** for every row piece. A shared pickup sets
  `in_shared_inventory` and never touches `current_craftable_piece`
  (`player_take_piece`, `:667-703`), so there is no slot, no limit and no swap,
  and nothing is dropped on down or death (`:308-342,633-665`). A `need_all`
  craftable (shields, acid kit, drone) is built in one hold with all its pieces
  (`:1264-1273`); a partial one (plane, fuel, gramophone) crafts every held piece
  in one hold (`:1276-1281,1305-1313`). Origins shares drone, shield and records
  in every mode. Mob shares shield, acid and key always, and plane and fuel in
  forever-solo (`check_solo_status`, identical on both maps, §2.1).
* **Not stock**: Origins' 4 gems are personal on every mode (one at a time; S2
  §10, gameplay option S2 Q3) and Mob's plane/fuel pieces are personal outside
  forever-solo. The round trips elo wants to avoid exist only there. A save in
  that state is refused (C-not-shared) rather than modeled, because v1 is solo.
* **Capture**: one letter per piece, no slot list, no owner (`piece_owner` is
  cosmetic, written by `onpickup_common` and cleared by `ondrop_common` on both
  maps). Multiple held pieces of several craftables are the normal case.
* **Replay**: the only consequence is R0 (§3.3 step 4 before 5). A held piece
  of craftable X would be consumed by X's craft (`:1305-1313`). And with two
  `need_all` open craftables fully held at once, the open prompt lists both and
  starts the `choose_open_craftable` HUD/input thread (`:1795-1799,1688-1753`)
  instead of choosing. Crafts first, one craftable at a time, then all holds.
* **Measure on the device** (§9 E-C2): Mob runtime `level.is_forever_solo_game`
  and plane `is_shared` (PC E2); Origins: hold the 3 drone, 3 shield and 2
  records at once, read `in_shared_inventory` and the `piece_*` world
  clientfields, craft the drone at an open table while the shield is fully held
  (expect the stock chooser: 2 available), then craft both. S2 E6 (staff parts)
  runs in the same session.

### C.5 What each map adds

#### C.5.1 Mob (owned by PC; listed, not restated)

Rows of §3.2. Hooks: `keydoors` extension and key-door replay (PC §5.1, §6.3
step 2, Q3); Mob capture checks C6 plane away, C7 fuel before reset, C8 final
quest (PC §5.2); fuel projection `prison-craft:fuel-cycle-projected` (PC §8,
Q1); readiness (nixie link, master-key side; PC §6.1); reveal gates and their
named omissions (PC §2.3, §6.4); the Brutus lock named `prison:brutus-lock:<table>`.
Mob never sets `precraft`: the Brutus validation would charge the score on a
locked table (`_zm_ai_brutus.gsc:2594-2606`), and a fresh world has none.

#### C.5.2 Origins: drone, shield, gramophone (new here)

**Drone `equip_dieseldrone_zm`** (`O:48-50,198-208,756-765,836-1084`).

| Live state at the boundary | Read | Saved | Replay |
|---|---|---|---|
| pieces F/H, not crafted | letters | letters, `drone 0` | holds |
| crafted, on its table, available | `quadrotor_status.crafted 1`, `picked_up 0`, flag `quadrotor_cooling_down` clear | `CCC` + table, `drone 0` | craft with `precraft=validate` (sets `pickup_trig`), `onfullycrafted_quadrotor` once |
| held by the player | `picked_up 1`, `player hasweapon("equip_dieseldrone_zm")` | `drone 1` | as above, then grant G → `setup_quadrotor_purchase` |
| flying or returning | `picked_up 1`, no weapon (`level.maxis_quadrotor` or a returning vehicle; flight ≤ 80 + 10 s, return ≤ 30 s, `O:960-996`) | `drone 0` | **projected**: on its table, available. Named `tomb-craft:drone-away-projected` |
| cooling down | `picked_up 0`, flag `quadrotor_cooling_down` (60 s, `O:998-1031`) | `drone 0` | **projected**: available now. Named `tomb-craft:drone-cooldown-dropped` |

`ext_check`: `drone 1` without `CCC`, or `picked_up 1` with `crafted 0`, is
C-incoherent. Flags `ee_maxis_drone_retrieved` and `ee_quadrotor_disabled` are
only written by EE steps 4, 5 and 8 (`O/zm_tomb_ee_main.gsc:468-485`,
`ee_main_step_4/5/8`), which S2's `tomb-ee-progress` already refuses (S2 §7, EE
accepted only up to `step_2`): no drone refusal is added. The flying/cooling
projection is the stock end state (the drone returns to its table, then cools
down), so the player resumes slightly ahead in time, never with a second drone.
`setup_quadrotor_purchase` refuses a second drone itself (`O:1059-1066`).

**Shield `tomb_shield_zm`**: a common `need_all` open-table row, the same case
as Mob's shield. Held → core `equipment` row → plan strip + grant G (stock
`equipment_buy` path, identical `onbuyweapon_riotshield`). Damage and a planted
shield are the common named omissions of §6.3.

**Gramophone `gramophone`** (a fixed table `gramophone_craftable_trigger`,
`need_all 0`, persistent 1, no `onfullycrafted`; `O:62,297-318,515-519`). Its six
pieces are the gramophone itself and the five records. The main quest consumes
them **only** through the pickup notifies `gramophone_<piece>_picked_up`
(`watch_part_pickup`, `O:718-726`; `watch_gramophone_vinyl_pickup`,
`O/zm_tomb_main_quest.gsc:209-234`) and flags (`gramophone_placed`, `:280-312`,
`:357-401`). No quest line reads `in_shared_inventory` or `crafted` (grep of `O/`).
So a record crafted at the gramophone table (`C`) is replayed exactly by the
common `fixed` path, and the door and portal threads see the same pickup notifies
in both cases. The table sits at `2716 5584 -328` (`E-O/`), next to a start-zone
window barrier (`zbarrier` `2720 5591 -337`, `initial_spawn_points` 86-89 u away).
It is plausibly reachable; reachability stays Unverified (S2 E6).

#### C.5.3 Staffs and the hand-over with S2

* Staff parts, gems, crafts, stages, charger, ammo, puzzles and the `staffs`
  object: **S2**, unchanged.
* S2 §4 step 1 ("`player_take_piece` on each taken `gramophone` piece") is
  executed by the common layer. The gramophone row's letters become the
  record/gramophone source of truth, and S2's `g[2]` records mask is derivable
  (`H` or `C` = taken). Q1 decides whether S2 drops it. The common replay runs
  inside S2's pipeline **at the start of S2 §9 step 5** (records before door),
  after S2 steps 3-4. Nothing in drone, shield or gramophone depends on
  generators or neutralisers, and staff crafts only consume staff pieces
  (`craftable_set_piece_crafted` iterates its own `a_piecespawns`).
* S2's `tomb-gramophone-table` refusal is **lifted** (crafted records replayed,
  §5.2), and `tomb-staff-crafting:<e>` becomes the common C-crafting (one check
  over every craftable).
* S2 §5 "craft through the stock path, `onfullycrafted` once, stub stays
  registered" is the common `craft_at` with a `fixed` stub; S2 §5's statement
  and the common step 4 are the same mirror of `:2033-2051`.
* Stats: the common guards apply to the whole Origins world replay, which
  removes S2's residual `tomb-stat-reincrement` and settles S2 Q1 the way PC
  already chose (Q2 below confirms).

### C.6 Refusals and named omissions

#### C.6.1 Common to both maps (11)

| # | Label | Side | Rule | Replaces |
|---|---|---|---|---|
| 1 | `refuse:craft-unobservable:<map>` | capture | §3.3 capture step 1 | PC C1 |
| 2 | `refuse:craft-not-shared:<craftable>.<piece>` | capture | §3.3 capture step 2 | PC C2 + C3 (merged: forever-solo only matters through live `is_shared`; one player is already enforced by the session, `mod/_savequit_session.gsc:87`) |
| 3 | `refuse:craft-crafting:<craftable>` | capture | any `crafting == 1` (transient, 3 s hold) | PC C4, S2 `tomb-staff-crafting:<e>` |
| 4 | `refuse:craft-incoherent:<craftable>` | capture | §3.3 capture step 4 (+ map `ext_check`) | PC C5 |
| 5 | `refuse:craft-bad-shape` | restore | strict parse (§7.1) | PC V1 |
| 6 | `refuse:craft-live-not-fresh` | restore | a live row piece held/crafted, a row stub crafted, an open table transferred, ledger non-empty, plus map extras (Mob doors/fuel stub, Origins `quadrotor_status.crafted`) | PC V2 |
| 7 | `refuse:craft-live-mismatch` | restore | live registry fails capture rule 1 or 2 | PC V3 + V4 (merged) |
| 8 | `refuse:craft-entry-unresolved:<fn>` | restore | a `getfunction` of §3.1 undefined (lookups only after the header map matches) | PC V5 |
| 9 | `refuse:craft-callback-unknown:<craftable>.<piece>` | restore | a piece `onpickup`/`oncrafted` or a stub `onfullycrafted` `!=` the `getfunction` of the name in the map's script | PC V6 |
| 10 | `refuse:craft-world-not-ready` | restore | readiness timeout (§3.3 step 0) | PC V7 |
| 11 | `refuse:craft-save-predates-craftables` | restore | a v6-v8 save of a header map, or a world model without `craft`: a full run and an empty one are indistinguishable. On Origins S1 R11 already fires first for v6-v8 | PC §9.1 |

#### C.6.2 Map-only

* **Mob (3)**: `prison-plane-away`, `prison-fuel-before-reset`,
  `prison-final-quest` (PC C6-C8; AL's own refusals stay AL's).
* **Origins drone, shield, gramophone (0)**: the drone states are projected or
  already refused by S2's EE rule (§5.2).
* Count: **14 labels for the layer** (11 + 3). PC had 16 (8 + 8); S2 drops 2
  (merged crafting, lifted gramophone table).

#### C.6.3 Named omissions (save accepted, listed in the report)

Common: `craft:floor-spawn-rerolled:<craftable>` (pieces with several spawn
structs are re-rolled on every load, `piece_pick_random_spawn :824-848`: Mob
shield and acid; Origins drone body/engine (brain has one struct), shield, and
records via `randomize_craftable_spawns`, which absorbs S2's
`tomb-record-respawn`); `craft:shield-damage-reset` (`shielddamagetaken` not
replayed, both shields); `craft:planted-shield` (owned by the `deployed` row,
buildables.md §B.3); `craft:story-vo-may-play` (map VO outside
`create_and_play_dialog`: Mob `escape_flight_vo`, Origins Samantha lines from
`piece_pickup_conversation` and `quest_progressed`).
Mob: PC §6.4 list. Origins: `tomb-craft:drone-away-projected`,
`tomb-craft:drone-cooldown-dropped`.

### C.7 Schema: one common object in the existing envelopes

#### C.7.1 Decision

* **The `craft` object is common**: `{"pieces": <string>, "tables": <string>,
  "<ext>": <int>}`. `pieces` has one letter per row piece in table order
  (alphabet `F H C N`, `N` only on `late` rows, all-or-none per row); `tables`
  has one char per `open` row (`0`..`open_tables-1` or `-`, two rows never share
  an index); `<ext>` is exactly the header's extension key in its range. No other
  key, no `null`. One format module parses it for both maps.
* **It lives inside each map's world model**, in the `power` envelope:
  `prison.world` v1 = `{perk, craft}` (PC §9.1, unchanged, its `craft` already
  has this shape) and `tomb.world` gains a `craft` key next to `gen`, `lost`,
  `staffs` (S1 §6 / S2 §11). No schema version, no row, no codec type, no
  fingerprint change (the `power` row text is unchanged, `mod/_savequit_schema.gsc:41`).
* Rejected: (a) a per-map model (two parsers, two behaviours, which is the
  divergence elo wants to avoid, and it costs more, §7.2); (b) the core `craftables`
  row (`level.buildables_built`, type `flags`, `mod/_savequit_schema.gsc:42`):
  carrying letters needs a new codec type, hence schema v9, a fingerprint
  change and edits to its two current readers (`_savequit_generic.gsc:145-152`,
  `_savequit_highrise.gsc:198-241`), for no byte gained.

#### C.7.2 Measured cost (offline, `measure.py`)

| Payload | Bytes |
|---|---:|
| `craft`, Mob worst (PC shape, now the common shape) | 58 (**+0** vs PC) |
| `craft`, Origins (any state, fixed lengths) | 49 |
| Origins per-map named alternative (`{"drone":{…},"shield":{…},"gramophone":…}`) | 103 |
| `tomb.world` S2 worst (my reproduction of S2 §11; S2 itself measured 359) | 406 |
| + common `craft` | 464 (**+58**) |
| + per-map named craft | 518 (+112) |

Whole save, synthetic late Origins solo (round 38, upgraded fire staff + 2
upgraded guns, 5 perks, shield, full offhand):

| Doors / debris opened | v8 today | + S2 typical `tomb.world` | + common `craft` | + S2 worst + `craft` |
|---|---:|---:|---:|---:|
| 0 / 0 | 1336 | 1511 | 1569 | 1735 |
| 3 / 3 | 1598 | 1773 | 1831 | 1997 |
| 7 / 6 (all) | 1908 | **2083** | 2141 | 2307 |

**Pre-existing blocker, not caused here**: a fully opened late Origins save
exceeds the 2048-byte bank with S2's object alone (2083 B), as a late Mob save
does in plain v8 (2240 B, PC §9.2; reproduced: 2240). The store refuses it
("payload exceeds fixed bank capacity", `mod/_savequit_store.gsc:327`).
Acceptance of both maps depends on BACKLOG P8 (capacity ×2), not on this layer,
which adds 0 B on Mob and 58 B on Origins.

### C.8 Tests that must bite (offline, `tools/lib/craft_tests.py`)

**One fixture for both maps**: `tools/lib/craftables_stock_fixture.js`
instruments the extracted `_zm_craftables.gsc` once, which is valid because both
copies are byte-identical (§2.1). It loads either map's `include_craftables` /
`init_craftables` bodies on top, like `turbine_stock_fixture.js`. This replaces
the planned `prison_craft_stock_fixture.js` (PC §10). Every test runs on **both**
header rows unless marked.

| Test | Guard / refusal | Red when |
|---|---|---|
| `craft_format_roundtrip` | §7.1 single declaration | any valid state of either map is not byte-identical after a round trip |
| `craft_format_rejects` | #5 bad-shape | wrong length/alphabet; `N` on a non-late row or mixed; `CHC` on a `need_all` row; a table char without `CCC`; two equal table chars; ext out of range or a foreign ext key; `null`; an extra key; a shield id in `equipment` without `CCC` |
| `craft_rows_match_stock_registration` | §3.2 table | a row's piece names or order differ from the extracted `include_craftables` of its map, or `need_all`/`persistent` differ from the extracted `add_zombie_craftable` / trigger-think arguments |
| `craft_capture_table_uses_realorigin` | G-origin | with the drone held (`trigger_off` applied to its table), the table index is computed from `origin` |
| `craft_capture_refuses_unobservable` | #1 | a missing row craftable, a 4-piece shield or an open-table set of size 2 yields a payload |
| `craft_capture_refuses_not_shared` | #2 | Mob `is_forever_solo_game = 0` (plane `is_shared 0`) or a row piece in `current_craftable_piece` yields a payload; an Origins gem in `current_craftable_piece` **does** refuse (must not: gems are S2's) |
| `craft_capture_refuses_crafting` | #3 | `crafting = 1` on any craftable, staffs included, yields a payload |
| `craft_capture_refuses_incoherent` | #4 | each listed incoherence alone (incl. Origins `drone 1` without `CCC`) yields a payload |
| `craft_restore_refusals_before_mutation` | #6-#10 | the mock records any mutation before each refusal |
| `craft_legacy_save_refused` | #11 | a v6-v8 save, or a world model without `craft`, of either map reaches mutation |
| `craft_replay_crafts_before_holds` | R0 | a held piece of the same craftable is consumed, or the open prompt sees two available craftables (Origins: drone `CCC` + shield `HHH`) |
| `craft_replay_onfullycrafted_once_same_slice` | §3.3 step 4 | a `wait` between `player_craft` and `onfullycrafted` (acid machine undefined), a second call by the layer, or a persistent-0 stub left registered |
| `craft_precraft_validate_sets_pickup_trig` | drone row | `onfullycrafted_quadrotor` runs with `pickup_trig` undefined |
| `craft_each_piece_taken_once` | `take` guard | a second `player_take_piece` on one piece |
| `craft_guards_gated_and_restored` | steps 1/8 | a stat or `create_and_play_dialog` call passes, or either value is not restored (incl. undefined) |
| `craft_grant_mirrors_serve_loop` | G | a shield id reaches the core `restore_equipment`; a shield or drone granted twice; `sethintstring` called on the proxy; the drone granted without `quadrotor_watcher` |
| `craft_readback_terminal` | step 9 | a flipped letter ends in a soft failure |
| `craft_no_static_craftables_ref` | §3.1 | a `_zm_craftables::` literal in `mod/`, or a lookup reachable while the map key matches no header row (merges PC T22 and S2 S4's craftables half) |
| `craft_world_models_keep_power_row` | §7.1 | `prison.world` accepts a third key, `tomb.world` lacks `craft`, or the `power` row text changes |
| `craft_rows_guest_safe` | guest rules | a plain array passed as argument or a struct subscript in the three craft files (S2 S20 rule) |
| Origins only: `tomb_drone_away_projected_named`, `tomb_drone_cooldown_dropped_named` | §5.2 | a flying/cooling drone is refused, restored held, or not named |
| Origins only: `tomb_gramophone_crafted_records_replayed` | §5.2/§5.3 | a `C` record is refused, or replay differs from the fixture's stock craft at the gramophone stub |
| Mob only | PC T8, T9, T13, T14, T19, T23 | as PC §10 |

PC T1-T7, T10-T12, T15-T18, T20-T22 are absorbed by the common rows above. S2
S10 (`tomb_craft_once_registered`) keeps its staff-specific mutations and runs on
the shared fixture.

### C.9 Next three device experiments (no write until a run card plans them)

1. **E-C1, lookups on both maps** (Android, then PC): on `zm_prison` and on
   `zm_tomb`, `getfunction("maps/mp/zombies/_zm_craftables", n)` for
   `player_take_piece`, `player_craft`, `craftablestub_remove`, plus each callback
   name the rows check (Mob: PC E1 list; Origins: `onpickup_common`,
   `ondrop_common`, `onfullycrafted_quadrotor`). Write `sq_gf_*` lab dvars,
   then read them with `adb -s 192.168.1.134:40805 shell grep sq_gf
   /sdcard/Emu/pluto_t6_full_game/players/config_zm.cfg`. Expected: all 1. A 0
   keeps #8 or #9 for that name.
2. **E-C2, solo carry** (§4): one Mob session (forever-solo flag and plane
   `is_shared` after `start_zombie_round_logic`, PC E2) and one Origins session
   (3 drone + 3 shield + 2 records held together, all `in_shared_inventory = 1`
   and `piece_*` clientfields at 1; drone craft while the shield is fully held
   shows the chooser; then both crafts succeed; S2 E6 in the same run).
   Expected: `1`, `1`, all held, chooser seen. A non-shared reading turns that
   map's rows into #2 refusals.
3. **E-C3, held drone**: Origins, craft and pick up the drone, then at the
   boundary log its table stub `origin`/`realorigin`, whether `equip_dieseldrone_zm`
   appears in `getweaponslistprimaries()` and in the save's `equipment`, and
   `level.sq_capture_unclaimed`. Then restore a lab save with `drone 1` and check
   the item in action slot 2, a deploy, the return to the same table and the
   cooldown. Expected: z shifted by -10000, absent from both core rows,
   `unclaimed:equip_dieseldrone_zm`, then a normal deploy and return.

### C.10 Closed questions for elo

* **Q1.** Gramophone/record piece states: owned by the common `craft.pieces`
  (default; S2 drops its `records` mask, and the `tomb-gramophone-table` refusal
  goes away), or left in S2 (the refusal stays)?
* **Q2.** Stats during replay: gated off on both maps (default; exact counters,
  PC's choice, closes S2 Q1), or accept `tomb-stat-reincrement` on Origins only?
* **Q3.** Drone flying or cooling at the boundary: projected to "available on
  its table" (default, named), or refused (transient, up to ~3 min)?
* **Q4.** Ship `craft` in the same `tomb.world` version as `staffs` (default),
  or later with a `tomb.world` version bump?

### C.11 Verified / Unverified

#### Verified (artifact cited)

* Byte identity of the compiled `_zm_craftables` asset in both patch FFs, and
  identity of the decompiled text (§1, SHA-256).
* Device FF parity for both patch FFs and the absence of any craftables or
  per-map script override on the phone (adb read-only, 2026-11-11).
* Identical bootstrap order; identical map wrappers (function-level compare);
  identical `onbuyweapon_riotshield`; shield modules equal except 3 lines
  outside the grant path (§2.1).
* Every divergence in §2.2 (cited lines), including the drone's table `trigger_off`
  moving the stub origin (`O:1033-1038`, `C/common_scripts/utility.gsc:1033-1041`)
  and the drone's absence from `level.zombie_equipment_list`.
* Origins rows: names, piece order, `need_all`, `persistent`, open/fixed tables,
  sharing argument (`O/` lines of §3.2); 3 Origins open tables and the off-map
  source stubs (`E-O/`).
* The main quest consumes gramophone pieces only through pickup notifies and
  flags (grep of `O/`).
* Drone EE flags written only by EE steps 4, 5 and 8.
* Stats and voice gates (`C/` lines); stock completion order (`:2033-2051`)
  and serve loop (`:2134-2213`).
* Payload sizes (offline contract, `measure.py`), including the late Origins
  overflow with S2's object.

#### Unverified

* U1. `getfunction` of the `_zm_craftables` entries and row callbacks on the
  guest for both maps (E-C1).
* U2. Runtime sharing in solo (Mob forever-solo, Origins drone/shield/records)
  and the chooser behaviour (E-C2).
* U3. `getweaponslistprimaries` excluding `equip_dieseldrone_zm` (inventory
  type `item`): inferred from the weapon file, not read at runtime (E-C3, S2
  E7).
* U4. A proxy struct as `self` for `level.custom_craftable_validation`,
  `zombie_craftable_persistent_weapon` and `zombie_custom_equipment_setup` on the
  guest VM: those bodies only read `self.stub` fields (`O:1055-1178`), but this
  was not run (E-C3).
* U5. Reachability of the gramophone table (S2 E6); harmless either way, since
  `C` records now replay.
* U6. Open-table stub origins identical across loads (PC U6; same formula
  `:1130-1139` on both maps).
* U7. That a level notify resumes a waiting thread only after the notifying
  thread yields (PC U3), which the no-wait rule of step 4 relies on.
* U8. My reproduction of S2's worst `staffs` object is 47 B larger than S2's own
  figure (3-decimal coordinates in `r`). The overflow conclusion holds with S2's
  typical object as well.
