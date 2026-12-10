# Generic core and optional map extensions

> **Status 2026-11-05 (v1 implementation).** The static registry of §3.1 is
> implemented by `_savequit_registry.gsc` and the mandatory fallback by
> `_savequit_generic.gsc`; `map_start` now checks tuple equality only. The
> section-1 sentence "it does not claim that today's implementation accepts
> unknown maps" described the pre-implementation baseline and is superseded by
> that code and its offline tests (`tools/lib/generic_plan_tests.py`).
>
> **Retention narrowed 2026-11-05 (iteration 3).** The §3 rule "retained ...
> never erase it on the next save" is scoped to data the core cannot observe.
> On the core-only path the next capture keeps the saved tree for
> quest milestones only (power retention superseded below); buildables, deployed equipment and craftables are
> re-observed from stock level fields (`level.buildable_stubs`,
> `deployed_equipment`/`level.zombie_equipment`, `level.buildables_built`),
> because substituting the retained tree would silently drop what the player
> built, deployed or crafted after the resume. Implementation:
> `_savequit_capture::retained_unobserved`; offline cover in
> `tools/lib/generic_plan_tests.py` and `mod/README.md`.

Owner: owl. Task: d4afe188-637b-4906-ab65-ad97ae6ee7d6. 2026-11-05.
Status: implementation design, not runtime acceptance. Scope: solo Zombies,
inter-round saves; Android is the acceptance target, PC the development target.
This document supersedes the map-allowlist policy for the next implementation;
it does not claim that today's implementation accepts unknown maps.

## 1. Decision and evidence baseline

Use one mandatory generic coordinator plus zero or one map extension. An
extension contributes capabilities and data; it never replaces the coordinator.
An unknown, well-formed launch identity gets exactly the same core path.

Alternatives considered: keeping a complete lifecycle adapter per map repeats
transactions and prevents core-only maps; statically referencing every optional
extension makes absence a link dependency. Self-registering optional scripts
retain file-presence installation and keep the core independent. Choose the last
approach, subject to the loader experiment in section 8.

Repository evidence (GSC source, not newly inferred engine behavior):

- `mod/_savequit_adapters.gsc::{adapter,capture,apply_restore}` currently selects
  one whole-map adapter, requires its validation and independent snapshot, and
  exits with the gate held after irreversible failure.
- `mod/_savequit_main.gsc::arm` directly registers TranZit and Nuketown.
  `mod/_savequit_integration.gsc::{map_start,known_launch}` implements both a
  map rejection list and a launch allowlist. Both must cease deciding support.
- `mod/_savequit_integration.gsc::{launch_identity,slot_key}` already freezes
  asset/mode/location; `mod/_savequit_store.gsc::{launch_key,state_key,read_slot}`
  derives identity keys and checks the payload. `rebuild` also contains a
  Buried-specific deletion path: migration must remove it without deleting saves.
- `mod/_savequit_schema.gsc::fields` is the v6 field authority.
  `mod/_savequit_capture.gsc::{capture_state,weapon_record,snapshot_debris}` and
  `mod/_savequit_restore.gsc::{plan_restore,verify_player,restore_position}`
  already contain reusable player/world work. The planner still calls
  TranZit survival/buildables logic; that dependency must move out.
- `mod/_savequit_restore_doors.gsc::{resolve_doors,restore_doors,
  door_model_supported}` recognizes trigger groups and model motions.
  `mod/_savequit_ids.gsc::entity_id` combines labels and initial coordinates;
  it is an entity matching convention, not proof of arbitrary custom semantics.
- `mod/_savequit_transit.gsc::{capture,restore}` duplicates transaction
  orchestration; `mod/_savequit_nuketown.gsc::{validate,capture,restore,
  report_world}` owns further player validation and names world omissions.
  Neither is an independent generic fallback today.

Engine/measurement references remain owned by their existing reports:
[resume.md](resume.md#part-g-android-round-gate-town-runtime-probe),
[integration-seams.md](integration-seams.md), and
[storage.md](storage.md#part-d-save-lifecycle-implementation-and-remaining-acceptance). They establish the existing stock route,
not universal compatibility with a map replacing that driver.
Android AArch64 guest lookup evidence is
[android-guest-gsc.md](android-guest-gsc.md#part-c-dynamic-function-lookup-and-function-equality),
`scrpluto_getFunction` VA `0x90b540`: it searches loaded objects, does not load
files. [android-guest-gsc.md](android-guest-gsc.md#part-d-android-guest-dynamic-function-probe) measures
successful lookup/equality only. PC PE32 x86 miss semantics remain unverified.
No missing-module lookup is required by this design.

## 2. Ownership boundary

| Element | Owner and contract |
| --- | --- |
| Solo check, inter-round boundary, startup choice, gate, quit/death policy | Core lifecycle; preserve existing semantics including choice before restoration and 90-second default. |
| Launch tuple, slots, transport, schema, migrations, diagnostics | Core; no map support allowlist or map-specific deletion. |
| Round, score, kills, downs, headshots, spawn speed/delay | Core capture/plan/apply/readback; only use observed supported runtime fields. |
| Weapon asset IDs, slot order, upgraded identity, clip/reserve, melee | Core; preserve IDs verbatim, no display-name lookup or stock-only weapon list. Validate against live registered/held capabilities before granting. |
| Perks, equipment, Quick Revive history and inventory shared by ordinary maps | Core; preserve observed IDs/counters and existing synchronization/readback. Unsupported setters produce named omissions, not map rejection. |
| Player position/angles | Core, with world dependency and safe-position guards below. |
| Ordinary doors/debris and associated flags | Core recognized trigger/model protocol, replay grouped once; no arbitrary callback invocation or flag guessing. |
| Power observation and capability arbitration | Core best-effort model/version/data envelope; unknown observations never imply permission to mutate. |
| Recognized ordinary one-way switch | Core provider only after its recognition predicate, action and readback are evidenced on both targets. Until then observation plus warning. |
| TranZit switch construction, benches, carried pieces, deployed buildables, bus/transit | TranZit extension; reusable helpers may remain separate modules but are invoked only by their owner. |
| Nuketown machine identities, randomized placements, landing state, PaP, delivery queue | Nuketown extension; includes PaP in the same machine model. See nuketown.md (part C). |
| Die Rise elevators, Buried Leroy/maze, private quest queues and one-shot milestones | Respective future extension. Absence produces named warnings. |
| Character identity or inventory with private map semantics | Extension; core may carry an opaque observation but must not raw-write private fields. |

“Global inventory” means inventory reachable through a shared, verified getter/
setter contract, including held equipment and counters; it does not mean copying
all `level` or player fields. Private pieces and benches remain extension data.
A carried unknown inventory entry is preserved and reported by ID when no safe
setter exists. Missing shared registries mean `inventory-observation-unavailable`,
not an empty inventory presented as a complete capture.

All persisted fields, including extension envelopes and omission observations,
are declared in the single schema and round-trip tested in `tools/`. Extension
code must not invent undeclared top-level save fields. Define a new schema
revision for the envelope rather than silently changing v6's fingerprint.

## 3. Optional file registration and invocation

Proposed installed extension file convention:
`scripts/zm/sq_ext_<asset>.gsc`. Presence means inclusion by the normal loose
script loader and execution of its `init()` registration entry; no user setting,
core edit or static import is needed. Its `main()` is inert. This is the required
installation behavior, **not a proven loader guarantee**. Stage 1 must establish
it on PC and Android before integration. A loader unable to do this requires an
installation-generated loader bridge containing references only to files present
in the package; missing files must never remain compiled dependencies. The
bridge is mechanical discovery, not an asset support allowlist. No native patch.

Each entry calls idempotent core `install()` then `register_extension(spec)`.
The spec contains `id`, `api_version`, supported exact launch predicate,
payload version, owned capability names, and function references for:

- `observe(context)` returns an independent extension payload and named gaps.
- `prepare(payload, context)` returns operations, dependencies, readback and
  reversible/irreversible classification; it performs no world mutation.
- `apply(operation, context)` and `verify(operation, context)` return explicit
  success/failure. Optional reversible compensation is declared per operation.

Registration performs no player/world reads. Core and extensions may initialize
in either order. Seal registration at map-start readiness, before planning, after
the loader registration barrier. A late extension cannot change an in-progress
plan; diagnose `extension-late:<id>`. Duplicate IDs, overlapping owners or wrong
API versions disable the conflicting capabilities and name them; do not select
by file enumeration order. Exactly one selected extension per tuple initially.
The mandatory core never registers as an alternative whole-map adapter.

Absent extension: core capture/restore still runs. Saved extension data is
retained unchanged with `extension-missing:<id>` and one warning per owned
capability; never reinterpret it as generic fields or erase it on the next save.
Unsupported payload revisions are similarly opaque. Recognized fields remain
available for a future compatible installation. New core observations replace
only fields the core actually owns; retained data is marked unapplied so the UI
cannot imply a full restore.

### 3.1 Orchestrator decision (2026-11-05): static registry for v1

The file-presence convention above is **not** the v1 delivery path. It stays the
target, but it depends on a loader guarantee that no evidence establishes yet
(see §7 stage 1 and §8). Shipping v1 behind that unproven barrier blocked the
implementation twice, so v1 uses a **static registry** instead:

- the core holds one explicit list mapping an accepted launch identity (asset,
  mode, location) to its extension entry point;
- adding a map with an extension is one line in that registry, not a file drop;
- a map absent from the registry gets the core alone, with named warnings — the
  unknown-map behaviour of §4 is unchanged;
- no dynamic discovery, no loader bridge, no fixture, no device session is a
  prerequisite for v1.

Selection is **retried until it resolves positively**. Only a matching row is
latched (`rt.extension_selected = 1`); a readable tuple with no row — or an
unreadable tuple — leaves the selection unresolved, because stale
`ui_gametype`/`ui_zm_mapstartlocation` from a previous game would otherwise
downgrade a map that owns an extension to core-only. A later read that matches a
row is adopted. A later read that matches a *different* row than an already
latched one is a contradiction between two reads of the same level: the first
extension is kept and the disagreement is named in the trace
(`registry: disagreement <a> vs <b>`), never swapped silently.

The file-presence route and its bridge remain an explicit TODO, to be revisited
once the loader barrier is proven on PC then Android (§7 stage 1). This section
overrides any reading of §3, §7 stage 1 or §8 that treats that proof as a v1
gate.

## 4. Identity, capability planning and partial coverage

Freeze measured asset/mode/location at actual map readiness and reuse it for
capture, lookup, metadata and equality. Unknown is accepted; malformed, missing
or contradictory identity is an integrity error. Never substitute Town, TranZit,
an old launch dvar or an empty default. Startup UI values must be checked against
runtime observations where available; source disagreement is named and prevents
using another tuple's save, while ordinary NEW GAME remains possible.

**TODO (stages 4/5): capture/restore identity agreement.** Today capture is
generic: `_savequit_capture::capture_and_write` records any well-formed identity
(and its unknown-tuple contract is tested), while the load gate
`_savequit_integration::known_launch` still refuses unregistered tuples. A save
written on an unknown tuple is therefore stored but cannot be resumed. The
registry/replay work in stages 4 and 5 owns the fix: make the gate accept exactly
the identities capture can write, rather than adding a second allowlist to the
write path. Do not narrow capture in the meantime.

Keep v6 keys for existing valid identities. Audit the current character and
length restrictions and introduce a versioned, injective length-prefixed encoding
for previously unrepresentable tuples if necessary. Compare the complete tuple
inside the payload even after key lookup; never truncate, sanitize into aliases,
or reuse an occupied slot on hash equality alone. Legacy map-only saves remain
inspectable and are never assigned a guessed tuple. Remove allowlists from
capture, restore, listing, resume launch and store rebuild together.

Capture observed facts, with unknown distinct from off/empty. The original
mechanism-recognition proposal below is superseded for the default switch
capability by the 2026-11-05 implementation note below.
`power_on` alone is insufficient to recognize a global switch. A provider must
match the actual live mechanism, prove the action's effects, and verify them.
Multiple/local/generator mechanisms or a transition get named omissions. Never
set `power_on` directly as a substitute for world replay. Already-conformant
always-on power needs observation/readback only. TranZit construction stays in
its extension. Only one provider owns power in a plan.

The coordinator builds the entire plan before mutation: core plus extension,
capability dependencies, unavailable operations and readbacks. Unknown map
mechanics do not veto core operations. Warning entries include capability,
entity/asset ID when observed, reason, and action (`skipped`, `retained`,
`restored`, `already-conformant`, `failed`). Examples:
`power-unrecognized:<mechanism>`, `door-protocol-unsupported:<id>`,
`inventory-setter-unavailable:<id>`, `extension-missing:nuketown`,
`map-private-state-unobserved:<asset>`. The last explicitly covers undetectable
private state; discovery cannot promise to enumerate arbitrary map variables.
Show a concise warning before apply and retain the full named report in the
existing diagnostic/UI route. RESUME, including the documented timeout, accepts
this declared coverage. NEW GAME makes no restore mutations.

Apply reversible player work with an independent snapshot, then dependency-
ordered world operations (power before dependent doors, world before relocation).
Preserve the existing Quick Revive irreversibility boundary: granting exhausted
history can trigger world callbacks, so classify it before applying perks.
Declare irreversible entry before the first such action. Verify every attempted
operation. Known unsupported operations are skipped *before* mutation and
reported; an unexpected apply/readback failure is never converted into a skip.
Before irreversible entry, compensate and verify; after entry or failed
compensation, exit with gate held using the existing terminal-failure route.
Keep the source save intact. This is explicit partial coverage, never silent
partial application and never global refusal merely because a map is unknown.
Corrupt data and unsafe transaction failure remain integrity failures.

## 5. Concrete risk guards

| Risk | Required guard |
| --- | --- |
| Same labels on different doors, or changed map geometry | Exact tuple plus unique trigger/group resolution and saved protocol fingerprint (target, initial transform, model kind/motion/flags). Ambiguity or fingerprint drift skips that group with its ID. Existing coordinate ID alone is insufficient. |
| Custom trigger uses a familiar field with different behavior | Recognize the whole supported protocol, including callback/dependency ownership where observable; never infer from `script_flag` alone. Unproven callback means skip. Extension may provide an evidenced handler. |
| Debris callbacks charge points or fire scripts twice | Resolve initial snapshot before deletion, plan grouped/idempotent actions, preserve/verify points and flags, no retry after irreversible failure. |
| Position inside locked region, moving elevator, bus or invalid collision | Defer relocation until required world effects verify. If dependencies cannot be established, retain the recorded safe launch position and warn `position-world-unproven`. Moving parents need extension support. A supported collision probe plus origin/angle readback is required before generic relocation is enabled; readback alone does not prove safety. |
| Power inferred incorrectly | Tri-state observation, positive protocol predicate, exclusive owner, transition check and bounded readback; unknown means no mutation and named warning. |
| Unknown asset not registered at runtime | Keep exact saved asset ID, validate live capability without granting a test weapon; skip/report unavailable item, never substitute a stock weapon. Keep a valid live fallback weapon. |
| Identity collision or stale launch metadata | Full tuple equality, injective key, measured launch cache, no map-only fallback and collision fixtures. Same-tuple map revisions also require world fingerprints for world operations. |
| Missing extension loses data or silently changes semantics | Preserve opaque payload and unapplied status, report each capability, reject ownership conflicts before mutation. |
| Custom map replaces round driver | Bound readiness/hook checks; report `round-hook-unavailable` and do not fabricate an inter-round snapshot. This is a missing runtime capability, not an identity allowlist. Never advertise universal runtime acceptance. |

## 6. Migration without moving map semantics into the core

1. Freeze current fixtures and evidence before changing dispatch. Audit all
   asset/mode checks in mod, tools, UI labels, launch commands and storage cleanup.
   Preserve lifecycle/transport contracts. Source baseline is the symbols above;
   runtime acceptance is limited to the measured routes in existing reports.
2. Introduce mandatory core composition with behavior-equivalent TranZit and
   Nuketown shims. Extract shared capture, score/weapons/perks/equipment,
   independent snapshots, plan/apply/readback and terminal handling. Register
   debris initial snapshots in the core, before map deletion.
3. Convert `_savequit_transit.gsc` into extension-owned buildables/power/transit
   operations. Move `is_survival`, survival payload validation and all map-specific
   assumptions out of the generic planner. Keep Green Run always-on semantics.
4. Convert `_savequit_nuketown.gsc` into extension-owned machine/queue/PaP work;
   move its reusable player checks into capability validators without the stock
   weapon/perk allowlist. Do not label machine replay complete merely because
   player restoration works. Preserve current named omissions until the separate
   queue/interception prerequisites are accepted.
5. Read v6 through an explicit migration: map existing player/world fields into
   core data and TranZit buildables/power into its extension envelope using exact
   tuple evidence. Unknown power envelopes remain opaque. Do not infer missing
   Nuketown machine state. Write only the new schema after successful capture;
   migration itself never overwrites the source slot.
6. Remove map rejection/cleanup branches and enable unknown-map core-only tests.
   Extension absence becomes a supported installation mode. Keep old saves and
   current Green Run/Nuketown fixtures throughout the rollout.

## 7. Deliverable stages and tests written first

| Stage | Tests required before implementation | Deliverable/exit evidence |
| --- | --- | --- |
| 1. Loading and registration | Core alone; core + extension; both init orders; absent file; duplicate/conflicting/late registration; API mismatch; no static optional dependency | Loader fixture and bounded PC then Android log proving presence loads and absence continues. If needed, installed-file bridge test. |
| 2. Core extraction | Existing player round trips and Quick Revive history; independent snapshot alias test; same Green Run/Nuketown operation order; reversible failure and irreversible terminal failure | Shared coordinator with compatibility shims; offline harness exercises actual GSC dispatch, not a parallel mock-only implementation. |
| 3. Schema/identity migration | Every new/old field round trip; unknown `zm_custom_test` tuple; two modes/locations separated; delimiter/length/case collisions; no legacy alias; Buried rebuild retains data; full slots/chunk overflow fails before writes | Versioned schema and v6 reader; storage/UI/resume no support allowlist. |
| 4. Capability planning | Unknown map with core only restores supported score/round/custom asset IDs/inventory; recognized doors/debris once; unknown power skipped by name; missing registries; invalid position falls back; dependency skip | Core-only fixture with exact restored/skipped/retained report and zero unsupported mutations. |
| 5. Extensions | Same fixture with extension adds only its capabilities; absence retains payload; version mismatch/conflict; power ownership unique; TranZit construction before doors; Nuketown private queue stays extension-owned | Converted modules; no map-specific dependency in core; no regression in existing fixtures. |
| 6. Runtime acceptance | Planned PC then Android sessions: simple custom map core-only and map with extension; save/quit/reload, custom weapon/ammo, inventory, doors, power omission, position, next round; Green Run regression and Nuketown current behavior; quit keeps/down-revive neutral/game-over destroys | Logs, tuple, artifact hashes, named report, before/after observations in research/evidence. Android success required before feature completion. |

Use `tools/test_roundtrip`, the existing executable GSC offline harness and the
repository build/builtin checks appropriate to changed modules. A missing stock
fixture, builtin inventory or loader fixture must fail loudly. Add tests in
`tools/` before the corresponding code change; this research task adds no mod
code or tests. Offline success cannot replace the device sessions.

## 8. Unverified

No new runtime or binary experiment was performed for this design. Optional
script init ordering/barrier on both targets, unknown-map driver compatibility,
a universally recognizable ordinary power protocol, safe-position probing,
and completeness of shared inventory observation remain unverified. Exact
extension payload fields will be enumerated in the schema implementation using
the existing field contracts; arbitrary private inventory is not promised.

Next three concrete experiments, in order:

1. Build a minimal core/extension loader fixture, test presence/absence and both
   initialization orders on PC then Android, recording continuation and seal
   timing. Establish the registration barrier or the generated bridge before
   coding dynamic dispatch; never probe absent modules through getfunction.
2. Run a separately planned simple custom-map capability probe: record actual
   launch tuple, round hook/readiness, held custom IDs, inventory getters,
   trigger/model/callback signatures and observable power mechanism. Compare a
   standard switch and an unrecognized switch; prove the latter is not mutated.
3. After offline transaction/migration tests pass, run paired PC/Android restore
   sessions for that core-only map and Green Run with extension, then Nuketown
   regression including its named machine limitations. Capture exact readbacks,
   save survival/deletion and next-round progression; do not equate player-only
   Nuketown success with acceptance of the separate machine queue replay.


## Generic switch implementation — 2026-11-05

Owner: forge, task 5549f632. This section supersedes power retention and the
requirement to recognize a switch model before any generic power observation.
Authority for engine behavior is `research/power.md` (part C)
(PC 32-bit T6 recovered scripts; no new Android claim).

`mod/_savequit_power.gsc::capture/plan/apply` implements the default capability;
`_savequit_capture::power_flags` first consults the selected adapter's
`capture_power`. Generic capture keeps the existing v6 opaque envelope contract:
`model="generic.switch", version=1, data={state:"on"|"off"|"unknown"}`.
Every generic read is guarded by
`isdefined(level.flag) && isdefined(level.flag["power_on"])` and reads
`level.flag["power_on"]`. `level flag_exists("power_on")` must not be used:
commit 12ebe21 replaced it after the Android guard failed with "method
flag_exists is not registered in any Android guest server method table". No
missing flag is initialized or presented as OFF. Only `wonder_quest` uses
`retained_unobserved`; power always reflects the live capture, including unknown.
Foreign/legacy envelopes remain readable but are omitted by name, never converted
to a generic switch or reported as retained power on a core-only resume.

Planning follows the extension hook first. `restore_power`, or a nonempty power
plan from an extension's `plan_world`, suppresses generic planning. Existing
TranZit envelopes remain map-owned; its survival policy and Nuketown's empty
power capture keep their behavior. Die Rise retains its player-only profile.
A generic ON request is consumed once and rechecks existence/live state at apply:
only OFF calls `maps/mp/zombies/_zm_game_module::turn_power_on_and_open_doors`.
Already ON never calls it. Saved OFF never forces power off. Unknown or absent
flags report `power-unobserved:<asset>`. The shared primitive is not assumed
idempotent; the implementation neither polls nor repeats it.

After a generic call, warnings are `power-generic-flag:<asset>` and
`power-visual-not-replayed:<asset>`; no unqualified `power` restored entry is
added. No cosmetic fallback is implemented: state-based stock listeners can
continue, but completed/trigger-only handlers are not restarted. Die Rise and
Factory need map extensions for their lever/full handler; TranZit/Trapu,
Shangri-La and Origins need extensions for their specific power mechanisms.
No map name is used to infer a generic replay protocol.

Offline evidence: `tools/lib/generic_plan_tests.py` executes real GSC capture,
planning, restore and repeated apply, covering declared true/false, missing flag,
ON/OFF/unknown, already ON, extension hook/plan priority and live retention.
`tools/test_roundtrip` also checks storage/schema round trips for all fields.
Verification re-run on 2026-11-05 in this worktree, after merging main 5e0082d
and dropping the unused utility include (no deployment):

- `timeout 600 tools/test_roundtrip`: 414 tests, OK.
- `python3 tools/test_mod_builtins.py`: 27 tests, OK (this Android guard is what
  caught the non-portable `flag_exists` call and must stay green).
- `timeout 600 tools/build_mod.sh --compile-gsc`: 45 GSC sources compiled;
  zone build reports 0 warnings and 0 errors.
- `git diff --check`: clean.

The minimal-world fixture now expects unknown power. The transaction harness
captures its comparison snapshot after adapter arming, so observing power cannot
select an extension before the registry-absence/late-dvar fixtures are installed.
Existing foreign-envelope warnings and map adapter profiles remain covered.

### Unverified

PC and Android runtime acceptance remains open, including custom-map module
availability, functional world effects, late stock listeners and visual results.
Use the three bounded experiments in the feasibility reference before claiming
acceptance; offline tests and compilation alone cannot establish it.


## Stage 5 implementation — 2026-11-05

Owner: forge, task 59962643. TranZit and Nuketown run as extensions selected by
`_savequit_registry::entries()` (4 TranZit tuples, 1 Nuketown tuple); the core
files (`_savequit_core`, `_generic`, `_capture`, `_restore`, `_main`, `_power`)
contain no map name and no call to `_savequit_buildables_plan`,
`_savequit_deployed::prepare/apply` or `_savequit_transit_power`
(source guard `tools/lib/extension_tests.py::CoreHasNoMapDependencyTests`).

- TranZit: `plan_world` owns survival, power envelope, craftables, benches,
  carried pieces and deployed items, and hands the bench/deployed apply to the
  core through `plan.apply_extension_world`. Power stays map-owned: a nonempty
  extension power plan suppresses the generic switch (single owner), and
  `restore` replays the stock switch before doors.
- Nuketown: `plan_world` names `nuketown-machines`/`nuketown-debris` before any
  mutation; machines and PaP are not restored, as before.
- A planner-less extension's default planner names recorded bench/deployed
  payloads `buildables`/`deployed` (unsupported + retained) rather than
  preparing them; the TranZit transit-gate diagnostic moved from `_main` into
  the extension.

Offline evidence (no deployment): `tools/test_roundtrip` 425 tests OK, including
`ExtensionMigrationTests` (same fixture with/without extension, absent extension
keeps payload opaque, power envelope version mismatch refused before mutation,
duplicate registry row registered once, unique power owner, Green Run + Town +
Farm + Bus Depot + Nuketown tuples still select their extension, Nuketown
omissions declared at planning); `tools/test_mod_builtins.py` 27 OK;
`tools/build_mod.sh --compile-gsc` 45 sources; `git diff --check` clean.

### Unverified

Device acceptance (PC then Android) of the migrated extensions is not done here:
Green Run bench/turbine replay and Nuketown player-only resume must be re-run in
game before the stage is called accepted.
