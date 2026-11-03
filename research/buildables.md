> Update 2026-11-03: schema v6 supersedes the historical v5 replay gate described below; v5 saves are also refused for replay. See `research/zone-discriminant.md`.

# Buildables: PC stock evidence and remaining work

This document combines static PC x86 script evidence and offline implementation
notes. Neither establishes an in-game result or Android runtime behaviour.

The core source root `C` is
`/home/elo/github/t6-zm-savequit/artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/zombies/`.
The TranZit source root `T` is
`artifacts/buildables-evidence/source/zm_transit_patch/maps/mp/`. Both are
ignored generated artifacts, not shipped game code. Regenerate `T` with
`tools/gsc_sources.py` and the two TranZit FFs as described in
`research/stock-maps.md`; this run extracted 97 scripts with zero errors.

## Stock representation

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

## Historical implementation status (superseded by Implementation increments below)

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


### Count-based replay constraints (PC x86)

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

### Replay ordering still to establish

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

## Unverified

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

## Replay contract, 2026-11-02 (normative, task 2555ec95)

This section supersedes the **design questions** in “Replay ordering still to
establish”; it does not supersede the implementation status or claim runtime
acceptance. Scope: count-based route A, stock PC x86 evidence cited above;
Android remains an acceptance target. MUST means an implementation requirement.

### 1. Shared instances: choose conservative exclusion (option b)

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

### 2. Ownership, transaction and order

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
`transit-power-replay.md` (PC `zm_transit_power.gsc:30-104,382-424`);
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

### 3. Exact, approximate, refused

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

### 4. Candidate schema v4 (description only)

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

### 5. Closed buildables report vocabulary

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

### Unverified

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

## Implementation increments, 2026-11-02

### TranZit callback audit, 2026-11-02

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

### Unverified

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

### Unverified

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

### Offline verification, 2026-11-02

- `tools/test_roundtrip`: 267 tests passed in 104.580 seconds.
- `tools/test_mod_builtins.py`: 27 tests passed; stock/guest call surface checked.
- `tools/build_mod.sh --compile-gsc`: exit 0, 0 warnings, 0 errors.
- Compiled `build/mod/mod.iwd` SHA-256:
  `05f6e277c220e0a9692a5f3c6f94e10daf0c629dcaf294e8efba08956949e3cc`.
- `git diff --check`: clean. No game/prefix files or shared dependencies changed.

These checks validate source execution, framing and compilation, not device
acceptance. The three experiments in the Unverified section remain required.


### Review iteration 2: carried identity across excluded components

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

## Deployed equipment replay, 2026-11-02 (task 336d13fd, forge)

Owner: forge. Scope: equipment the player placed in the world (the TranZit
turbine is the stock case), restored through the stock placement composition.
This section supersedes the deployed-equipment non-goal statements above for
schema v5 only; the table/carried contract is unchanged. Quest branch re-entry
stays out of scope. Evidence is the static PC x86 source
already cited above and in `research/buildables-deployed-replay.md`; this task
did not launch the game.

### Capture: schema v5 row `deployed`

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

### Replay: stock composition, no hand-written state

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
(`research/buildables-deployed-replay.md` §1). A record whose equipment is not
registered live, or has no `place_fn`, is named as
`buildable-table:deployed-unsupported` and skipped.

### Refusals and limits

- **Bus parent**: refused before mutation. The stock entry places at the player
  transform and the map callback detects bus contact through the player; a
  saved bus turbine cannot be reconstructed by this route
  (`research/buildables-deployed-replay.md` §3, "Unverified").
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

### Offline verification, 2026-11-02

- `tools/test_roundtrip`: 285 tests passed in 107.498 seconds (16 new deployed
  capture/replay/schema tests).
- `tools/test_mod_builtins.py --stock-source artifacts/pc-round-source-recovered/source`:
  27 tests passed; the two new stock references exist in the extracted tree.
- `tools/build_mod.sh --compile-gsc`: exit 0, 0 warnings, 0 errors.
- Compiled `build/mod/mod.iwd` SHA-256:
  `77cffeb33d04005bf097bb9306b900c98f6686e357420bbd119ab362b478f1c7`.
- `git diff --check`: clean. No game/prefix files or shared dependencies changed.

### Review iteration 2: stock state staging and pre-v5 refusal, 2026-11-02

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
- `tools/test_mod_builtins.py --stock-source /home/elo/github/t6-zm-savequit/artifacts/pc-round-source-recovered/source`:
  27 tests passed; `equipment_give` and `has_player_equipment` are declared in
  `tools/lib/mod_stock_refs.tsv` and exist in the extracted tree.
- `tools/build_mod.sh --compile-gsc`: exit 0, 0 warnings, 0 errors.
- Compiled `build/mod/mod.iwd` SHA-256:
  `18f613f2a309f917fe8059900a69c8962d26547776c655cee044a4b0cb63c6d8`.
- `git diff --check`: clean. No game/prefix files or shared dependencies changed.

### Unverified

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

## Normative TranZit bench replay contract, 2026-11-02

This section resolves the design questions in the callback audit above. It is
an implementation specification, not an implemented allowlist or a runtime
acceptance claim. It supersedes any interpretation that merely allowing a
plant callback makes TranZit count replay safe. Scope: independent turbine
benches only; other TranZit benches keep their existing refusals. No mod or
schema change is made here.

### Evidence and boundaries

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

### Hook identity allowlist and isolation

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

### Identity gate, amended 2026-11-02: equality, not provenance

The guest registers `getfunction` (two arguments, server handler `0x90b8dc`)
and `getfunctionname` (`0x90b914`) in
`research/evidence/guest-pluto-builtins.json`. Measured on the audited Android
guest on 2026-11-02 (`research/android-getfunction-probe.md`): the two-argument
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

### Live preconditions and quest decision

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
(`research/buildables.md`, review verdict). The replay leaves the flag alone and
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

### Exact offline trace to implement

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

### Transaction and readback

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

### Required offline fixtures (not written by this research task)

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

### Unverified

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
`research/android-getfunction-probe.md`, “Measured”.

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

### Review verdict and revert, 2026-11-02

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

### Contract amendment, 2026-11-02: tag visibility is not an assertion

Implementation task 0a1b57d4 stopped on this contract's own rule that missing
fixture inputs must fail loudly: it asked the readback to assert `tag_part_02`
visibility, and **no visibility reader has been identified in the inspected
evidence** on either target (commit `e8e2732` in the task branch; the
inventories list only the `hidepart`/`showpart` mutators, and the recovered
stock body calls them without reading back). The contract now asserts the
recorded mutator sequence instead of an unobservable value, and keeps every
other readback: stock flags, ledger, model, trigger and slot state. This removes
an impossible assertion; it does not lower the acceptance bar.

### Implementation increment: turbine bench replay (task 0a1b57d4), 2026-11-02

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
