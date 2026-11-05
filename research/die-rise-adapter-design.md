# Die Rise adapter design

Date: 2026-11-05. Task: 9098672e-dbe4-4192-935d-3361e4a4fc0c.
Status: implementation specification; no mod code, deployment or runtime acceptance.
> **Amended 2026-11-05 (task 168fed0b):** [die-rise-step2-design.md](die-rise-step2-design.md)
> §8 replaces, with source evidence, the per-machine `state`, the `elevators` list
> shape, the stored `sliquifier.built`, the OFF->ON receiver and the pre-`_zm::init`
> seam (now a pre-linkage window), and degrades an unreplayable machine layout
> to a named warning. Everything else below stands.

Owner: owl. This document owns design decisions; [die-rise-mechanics.md](die-rise-mechanics.md)
continues to own the stock audit and its source citations.

## Evidence and decisions

All engine observations below come from recovered **PC T6 x86 GSC/CSC**;
none establishes Android aarch64 parity. Use the evidence aliases of the
mechanics report: `E` = `zm_highrise_elevators.gsc`, `M` = `zm_highrise.gsc`,
`C` = `zm_highrise_classic.gsc`, `B` = `zm_highrise_buildables.gsc`, under
`artifacts/map-compatibility/source/zm_highrise_patch/maps/mp/`.
The launch tuple is `zm_highrise / zclassic / rooftop`
(`zm_highrise_gamemodes.gsc:11-15`), registered by the stock PC x86 dispatch. It
became an Android allowlist entry only after the merged generic identity probe
measured the same tuple on 2026-11-05
([measurement](evidence/die-rise-android-launch-2026-11-05.md)); that run covers
the five identity fields at script init and at the start of round 1 only.

Product invariant: capture **which elevator owns each machine and its state**.
Never capture or replay an elevator world position, floor, path phase, door
animation, movement timer, starting-floor variant or controller local.
Fresh stock motion is allowed to differ after resume.

Three approaches considered:

1. **Selected:** v6 map-owned envelope, assignment reconciliation before
   machine creation, then stock linkage once. Preserves existing save families;
   needs a proven early seam on Android.
2. A dedicated v7 top-level map field. Cleaner naming than `power`, but no new
   representational ability for this contract and it would invalidate current
   saves under the exact-version restore gate. Do not choose it now.
3. Late migration of already linked machines. Requires moving triggers, bumps,
   QR cached offsets and PaP together while controllers run. Reject this as
   the initial implementation; do not use it as an automatic fallback.

## 1. Capture contract and compatibility

Keep the outer schema at **v6**. `mod/_savequit_schema.gsc::fields` declares
`power` as opaque `map_state`; `_savequit_codec.gsc::valid` (lines 129-136)
accepts exactly `model`, positive `version`, and object `data`, without limiting
its nested shape. Use `power` as the existing map-owned progression envelope;
do not add undeclared top-level fields or encode records into boolean flags.
Define the nested field registry ONCE in the future Die Rise format module,
shared by capture/validator and the offline reference tests.

Full profile wire shape (illustrative valid assignment, NOT a measured forced
QR anchor; real validation uses the fresh stock forced struct):

```json
{
  "model": "highrise.world",
  "version": 1,
  "data": {
    "power": "off",
    "elevators": {
      "bldg1b": [{"id":"specialty_quickrevive","state":"available"}],
      "bldg1c": [{"id":"specialty_finalstand","state":"power_disabled"}],
      "bldg1d": [{"id":"specialty_fastreload","state":"power_disabled"}],
      "bldg3": [{"id":"specialty_armorvest","state":"power_disabled"}],
      "bldg3b": [{"id":"specialty_rof","state":"power_disabled"}],
      "bldg3c": [{"id":"specialty_additionalprimaryweapon","state":"power_disabled"}],
      "bldg3d": [{"id":"specialty_weapupgrade","state":"power_disabled"}]
    },
    "sliquifier": {"built":false,"first_taken":false}
  }
}
```

Exact allowed data keys are those three. Every one of the seven elevator keys
is required; each list has exactly one record with exactly `id` and `state`.
Lists allow an explicit ownership representation; multiple machines per
platform are unsupported, not future data silently accepted. Machine IDs are
the seven stock specialties above, each present exactly once. Three `bldg1*`
slots contain QR/Who's Who/Speed; four `bldg3*` slots contain Mule/Jugg/Double
Tap/PaP. QR MUST use the elevator resolved from `force_quick_revive` on the
fresh map, never a guessed `bldg1b`. Evidence: `C:56-72`, `E:746-837`.
Unknown/missing/duplicate keys, IDs or versions are hard refusals.

`power` is exactly `off|on`. Machine state is exactly:

- `available`: power on, or solo QR not exhausted while power is off;
- `power_disabled`: power off, any machine other than solo QR;
- `revive_exhausted`: QR only, consistent with generic saved solo-life counters.

These mean persistent eligibility, never availability at the player's current
floor. Exhaustion takes precedence over power. Derive and cross-check these
values from power plus the verified stock QR-counter/exhaustion rule; reject
ambiguous counters or transient hide/revive activity rather than inferring an
extra life. Buying a perk does not consume its machine. `E:28-55,576-605`
establishes the distinctions; generic `solo_lives*` remains authoritative.
The exact Android counter/readback mapping is an acceptance prerequisite.

Capture association by override struct `script_linkent` -> elevator body ->
stable `level.elevators` key, cross-check actual machine parent and body
`perk_type` through the stock vending-name mapping. PaP needs its separate
trigger/override path; it lacks perk `_linked_ent*` fields (`E:840-912,964-985`).
Never infer association by closest position or by array enumeration order.
Read all records synchronously at the inter-round boundary; if identities or
relationships are incomplete or change during capture, refuse publication.

`built` is Sliquifier bench completion; `first_taken` is the persistent first
bench take / box-unlock milestone (`B:144-161`), not inventory presence.
Reject `first_taken=true,built=false`. Full bench/piece state still belongs in
v6 `buildables`, with consistency checks against this milestone; all missing
or unsupported callback coverage refuses before mutation. Cases: partial
(false/false), completed on bench (true/false), first taken (true/true), lost
(true/true with no held weapon). Weapon/ammo ownership remains generic.
No inventory absence implies loss while PaP/chest/transfer is busy.
Capture must observe box inclusion and `.is_in_box` consistently; never
synthesize `first_taken` from `built` (`M:935,947-948`, `B:144-161`).

Compatibility policy:

- Full profile requires `highrise.world` version 1. Empty `{}`, unknown envelope,
  or player-only envelope is refused by full restore, with
  `die-rise: incompatible map-state`; never invent an assignment for old saves.
- Player-only stage uses distinct `highrise.player` version 1, `data:{}`.
  It accepts only this profile and reports omitted world state. Moving from
  that stage to full support does not silently upgrade those saves.
- v1-v5 remain non-restorable under `_savequit_store.gsc::read_restore`;
  no migration is introduced. Existing Green Run/Nuketown v6 saves retain
  their current validation and model semantics. No global v7 refusal.
- Structural fit is established; arbitrary payload size fit is NOT.
  `_savequit_store.gsc::chunks` is 8 and its write planner caps serialized data
  at **2048 bytes** (256 x 8). Measure complete min/max fixtures including
  weapons/buildables/doors, not just this envelope. Overflow must preserve the
  previous committed bank and refuse Save & Quit. Do not enlarge storage or
  change schema implicitly; if realistic fixtures overflow, a separately
  scoped storage/compact-format decision precedes the full profile release.

## 2. Replay algorithm and ownership

Early assignment and normal restore are two distinct phases. Do not run the
entire player transaction during map precache. An early coordinator may read
and validate a committed payload read-only, then stage the saved assignment;
NEW GAME stages nothing and stock initialization runs unchanged. The normal
adapter transaction still validates the entire state before player mutation.

1. Validate launch tuple, schema/profile, complete assignment, fresh forced QR
   struct, supported state/callbacks and size. Resolve all fresh anchors and
   build a mutation-free plan. Early validation checks only schema, launch and fresh anchor invariants;
   player registries/readiness are checked later, before any player mutation.
   No waits for events the held round gate itself must emit. Pre-restore snapshots are independent JSON trees, as in
   `_savequit_nuketown.gsc::capture`.
2. **Before `_zm::init` creates machines**, after stock assignment structs exist
   (`M:192-194`), reconcile the identity/model/turn-on-notify triple at each
   fresh override anchor according to saved elevator ownership. Keep that
   anchor's fresh origin/angles/script_parameters/script_linkent; move identity,
   not the elevator. Keep stock lookup arrays coherent, with exactly one
   override per specialty. Use stock descriptor triples from `E:746-837`, not
   hand-invented models or notify strings. If this seam cannot be intercepted,
   full restore is unavailable; never rewrite already-created machine entities.
3. Allow stock machine creation, then exactly one normal
   `random_elevator_perks` call after `start_zombie_round_logic` (`C:91-94`).
   It links trigger/bump -> machine -> elevator, deletes clip, fills body and
   QR linkage metadata and sets `perks_ready` (`E:840-912`). Keep the initial
   round held while letting these prerequisite initialization threads finish.
   If the existing gate prevents that event, implement a separately verified
   initialization seam; do not release spawning just to satisfy readiness.
4. Read back the complete attachment graph at `perks_ready`. All elevator
   controllers remain single stock owners. No restoring controller state,
   no killing/restarting controllers, no `forcego` to seek a saved floor.
5. At the normal adapter gate, validate the complete restore plan again,
   including stable landing and callback capabilities. Apply/verify generic
   player state, preserving pre-restore origin/angles/scalars for rollback as
   Nuketown does. QR exhaustion is irreversible: set the runtime transaction
   marker BEFORE the grant that wakes stock effects. If required linkage/QR
   listener readiness is absent, refuse before granting it.
6. Replay saved power **after linkage readiness**, before dependent doors,
   benches and final world verification. OFF -> OFF does nothing; ON -> ON
   verifies; OFF -> ON activates `use_elec_switch` through its established stock
   input route with the player receiver. ON -> OFF is refused before mutation.
   Require the listener-ready milestone, not an arbitrary delay; bounded waits
   time out with `die-rise: power-not-ready`. `M::electric_switch` at 1112-1140
   owns rotation, perk unpause, electric_door, client power_on, flag and FX.
   Never write `level.flag["power_on"]`, replay just the notifications, or
   call a second copy of that waiting switch thread.
7. Restore supported door/debris and buildable progression only after all
   callbacks have dedicated preflight and readback coverage. For first-taken
   Sliquifier use a verified stock callback route with its correct receiver and
   arguments; do not call a purchase callback just to toggle box state if it
   also duplicates a weapon or spends points. Until that route is proven,
   first-taken progression is refused. Reconcile generic saved inventory and
   final score after verified stock side effects; no extra grants/box quota.
8. Verify power, seven machine associations, trigger/bump/QR/PaP parentage,
   machine eligibility, counters, inventory and milestones. Report omissions;
   release the initial-round hold only after successful verification.

The early phase alters only the fresh initialization layout, before player
restore; it is not rollback of a previous live world. Mark normal irreversible
entry before any world mutation or exhaustion effect. On failure after that
boundary, use `_savequit_adapters.gsc::terminal_failure`: exit with gate held,
no retry, preserve committed save. A pre-mutation refusal changes neither
entities nor player; diagnostic fields may change. Failures during early
assignment abort the level with its gate held rather than playing a half
reconciled map. Do not claim this source design proves the seam exists.

## 3. Implementation rules from the traps

- Readiness is a dependency graph: assignment -> creation -> start logic ->
  physical links/perks_ready -> power eligibility. Log each milestone with
  time and gate state. A bounded timeout is an error, not a reason to skip.
- `E:568-694` retains local route state in an infinite loop without a global
  kill endon; `forcego` interrupts selected waits only. Never notify an invented
  kill event, duplicate the controller or write current_level to synchronize it.
- Fresh stock anchors are used once. `C:54-55` adds 8 to bldg3b; `E:869-872`
  adds mounting offsets; `E:895-898` offsets PaP's trigger. Never call the linker
  twice, accumulate saved-world offsets or reapply elevator initialization.
- Every buildable callback remains rejected unless its exact Die Rise receiver,
  arguments, side effects and verification are covered. Preserve
  `_savequit_buildables_replay.gsc::callbacks` guards, including pickup and
  onuse guards; the TranZit turbine exception is not a general permission.
- Stock calls such as notify/linkto have no adapter error return. Verify
  observable identity/parentage/flags and assert call order offline; physical
  motion, collision and client FX need device acceptance, not invented exceptions.

## 4. Coverage, warnings and refusals

Warning identifiers below are NEW design requirements: add their user-facing
sentences and test rendering when implementing. A warning describes a declared
omission; it never authorizes replay of a hazardous saved state.

| State not represented | Policy and named warning/refusal |
| --- | --- |
| Elevator floor/phase/platform trajectory | Always warn `die-rise-elevator-phase`: platforms restart on stock routes; machine ownership is retained only by the full profile. No old elevator coordinates. |
| Player attached to/on a moving platform, shaft or unsafe landing | Refuse capture and restore with `die-rise: unsafe-player-anchor`; diagnostic `die-rise-player-anchor`. Only a verified static safe landing permits generic XYZ replay. No silent relocation. |
| PaP weapon processing, displayed/in-flight upgrade | Refuse `die-rise: pap-busy`; diagnostic `die-rise-pap-processing`. PaP machine identity/eligibility IS in full schema; processing is not. `E:514-520`, `C:139-204`. |
| Who's Who corpse/active revive, downed/respawning player | Refuse `die-rise: revive-busy`; diagnostic `die-rise-revive-state`. Ordinary held perk alone is generic state. |
| Escape pod travel/reset and shared elevator/escape keys | Warn `die-rise-escape-pod` for default untracked controller phase; active transit/reset, carried/used keys or nondefault key progression refuse `die-rise: keys-or-pod-state`. Pod is not an eighth machine elevator (`C:642-811`, `B:196-199,283-298`). |
| Quest milestones / sq_common bench | Warn `die-rise-quest-state`; refuse observed nondefault progression. Generic wonder_quest currently captures empty, so an empty object is NOT proof that no quest happened. Until a stock read-only default-state predicate is verified, full-world saves cannot claim this exclusion is enforced. |
| Loose pieces or deployed springpad attached to elevator | Refuse `die-rise: platform-object`; diagnostic `die-rise-platform-objects`. Existing deployed parent vocabulary is world/bus (`_savequit_deployed_format.gsc`), not elevator. |
| Unverified springpad/Sliquifier callbacks or bench/carried pieces | Refuse `die-rise: buildable-callback-unsupported`; diagnostic `die-rise-buildables`. Never bypass the shared guards. |

Player-only profile always warns `die-rise-machines`, `die-rise-power`,
`die-rise-quest-state`, `die-rise-escape-pod`, `die-rise-elevator-phase`, and
adds `die-rise-doors` / `die-rise-debris` only when the save holds some: fresh
world is stock, even if saved player stats/round are restored. It drops the
map's own stock socle instead of treating it as progression — the
unconditional `level.buildables_built["pap"] = 1` (`C:38`) and the state-`none`
`level.buildable_stubs` rows created for every trigger (`_zm_buildables.gsc`
:1259,1342-1424) — while still refusing any non-stock craftable, any
table with state `partial`/`complete`, any carried piece, any deployed item and
any nonempty `wonder_quest` rather than claiming progression replay. Its
platform/PaP/revive safety checks still apply; missing safety evidence keeps
this profile disabled in production. Clearly label it partial support, and
state the practical limit: a real buildable in progress refuses the save while
progression replay remains stage 4.

The stock perk `specialty_fastmantle` follows the same rule: the map grants it
with `setperk` at connect and after every respawn (`C:113,126`, wired at
`C:32-33`), so `player getperks()` reports it on every honest capture
(`t6zm.exe` `PlayerCmd_SetPerk` `0x828740` / `PlayerCmd_GetPerks` `0x828900`,
image base `0x400000`). Declare it once in `stock_perks()`
(`_savequit_highrise.gsc`): `validate` accepts it without a provider/HUD row or
an elevator machine, and `restore` re-gives it with `setperk`, never
`give_perk` — `give_perk` starts a `perk_think`, and a later `<perk>_stop`
notify would remove a perk the player never bought (`_zm_perks.gsc:2062,
2152-2176`). Never add it to `highrise_perks()`: that list is the machine
allowlist and requires a `provider::perk_entry` row.

## 5. Deliverable stages and release gates

1. **Offline player foundation, no device measure required to write it:**
   implement profile format/fixtures, adapter registration scaffold, pure
   validation, capture/player replay/readback, snapshot and rollback using
   Nuketown's pattern. Exercise synthetic registered-map weapons/perks/equipment
   and warnings. The measured launch tuple is now allowlisted for the
   player-only profile; the full-world production route stays closed and no
   claim that Die Rise world replay is supported.
2. **Measured launch and safety:** the generic identity probe measured the
   launch tuple on Android on 2026-11-05
   ([evidence](evidence/die-rise-android-launch-2026-11-05.md)). Before the full
   profile, still inspect safe static player landing plus PaP/revive/default-
   state detection. Only then permit the matching full profile with explicit
   omissions. PC then Android save/quit/resume/lifecycle acceptance is required.
3. **Elevators/machines:** measure all seven key/body/override mappings, forced
   QR anchor, timing relative to gate, callable early seam and stock single
   linkage. Deliver full envelope capture + early assignment + power replay,
   still refusing unverified progression. A failed seam experiment leaves
   stage 2 intact; it does not relax product ownership requirements.
4. **Progression:** add springpad and Sliquifier callback coverage separately,
   including built/first-taken/lost, box quota and partial pieces. Keys/quests/
   moving-platform objects remain refused until a separate proven contract.
   Full profile is releasable only when all its refusal predicates and supported
   states have device evidence, payload capacity and regression checks.

## 6. Reuse and refactor decision

Copy only the small map-specific orchestration patterns from
`_savequit_nuketown.gsc`: register/validate/capture/restore, independent snapshot,
player readback, local registry allowlists and warning deduplication. Substitute
Die Rise registries and safe-anchor policy; do not copy Nuketown's four perks,
weapon assumptions or world exclusions as if equivalent.

From `_savequit_transit.gsc` copy the opaque envelope dispatch pattern,
read-only preflight/readback and irreversible-boundary ordering. Reuse existing
shared player/schema/store/transaction code directly. From
`_savequit_transit_power.gsc` copy the bounded readiness/input/readback pattern,
NOT powerswitch crafting, three-state power or its 30-second timing.
Neither adapter supplies elevator reconciliation or springpad callbacks.

**Do not reopen the parked refactor now.** First implement map-local modules
(format, player adapter, elevator plan/replay, power/progression) within project
file-size rules. Extract a shared helper only when two concrete implementations
have identical inputs, side effects and failure policy, plus shared tests
showing no map branches are needed. Evidence for extraction can be repeated
snapshot bookkeeping or warning insertion; differing world lifecycles alone
are not evidence. Keep lifecycle gates and schema ownership single-owner.

## 7. Tests to write before implementation is accepted

Run these through the existing offline tools/harness, extending
`tools/test_roundtrip`, `tools/lib/gsc_restore_tests.py`, buildables and launch
storage tests as appropriate. Fixtures with missing stock trees, callback
tables or builtin inventories MUST fail loudly, never skip to green.

- Round-trip every new nested field in both profiles; all seven elevator keys,
  every machine ID/state, off/on, QR exhausted and all legal Sliquifier pairs.
  Assert no elevator coordinates/floors/timers are serialized. Deterministic
  key ordering and no alias with live structs after capture.
- Valid constrained permutations including multiple blue/green shuffles,
  forced QR, power off QR exception, power on and depleted QR. Reject
  duplicate/missing elevators or specialties, bldg3a, cross-building assignment,
  moved forced QR, extra fields, malformed states and inconsistent counters.
- Restore same assignment against different fresh elevator floors/variants;
  assert identical ownership and untouched controller route fields. Repeat
  resume on fresh levels; offsets remain equal to one stock installation.
- Assert assignment-before-creation, linkage-once-before-power and all graph
  readbacks. Simulate missing listeners/readiness and gate dependency cycle;
  bounded refusal, no spawning release, no extra controller/linker invocation.
- Power OFF/OFF and ON/ON no-ops, OFF/ON single stock input and effects readback,
  ON/OFF refusal. Failure after irreversible input exits with gate held;
  preflight failure leaves a byte-equivalent mocked world/player and no stock
  mutation call. Snapshot rollback tested before the irreversible boundary.
- Partial/full/not-taken/first-taken/lost Sliquifier fixtures; no false unlock,
  lost does not relock box, no duplicate weapon or quota violation. Unsupported
  pickup/onuse callbacks stay rejected; springpad has dedicated receiver tests.
- Each unsafe state in the coverage table: capture refuses without publishing,
  restore refuses before mutation. Unknown detection is a refusal. Warning
  rendering/deduplication tested; no restored claim for omitted world state.
- Version/profile mismatch, old saves, wrong measured launch, corrupt payload,
  overflow and maximum realistic complete payload: preserve committed bank,
  identity slot and NEW GAME behavior. Keep total size <=2048 or refuse.
- Green Run survival/TranZit and Nuketown fixtures retain v6 fingerprint,
  envelope dispatch, accepted weapons/perks, power/callback policy, three weapon
  slots, QR counters, rollback, separate save identities and warning vocabulary.
  Re-run existing roundtrip/build/builtin checks after actual code changes.
- Planned in-game evidence on PC then Android: actual identity, static-safe
  player resume, two different assignment permutations restored to the same
  elevator owners despite changed floors, trigger/bump/QR/PaP usable while moving,
  power off/on, QR exhausted, PaP idle vs busy refusal, repeated resumes without
  drift, springpad/Sliquifier milestones once covered. Verify client indicators,
  FX, collisions and stock motion. Lifecycle: quit preserves, down/revive neutral,
  game-over destroys. Offline success never counts as Android acceptance.

## Unverified

No new runtime observations were made beyond the 2026-11-05 launch-identity
measurement. Android identity at later transitions (elevator floors), forced
QR mapping, source parity, safe anchor/default quest detection, callable early
seam, gate ordering, stock switch listener readiness, QR exhaustion mapping,
physical linkage/client effects, callback replay and realistic total payload
headroom remain unverified. Design choices above are settled fail-closed
contracts; these unknowns block activation, not document completion.

Next three concrete experiments, in order:

1. Planned Android identity/readiness probe: record full identity plus seven
   elevator bodies/overrides, forced QR target and milestone times under the
   existing gate, on repeated launches. Attach logs and hashes in research.
2. Offline permutation harness, then planned device early-seam trial with two
   saved permutations: verify creation/linkage exactly once, changed fresh
   floors, correct QR/PaP parents, no offset drift and power OFF/ON input/readback.
   Failure keeps full-world support disabled; do not attempt late migration.
3. Audit/probe safe-state predicates and progression callback routes: static
   landing vs moving platform, PaP/Who's Who, default quest/key/pod detection,
   partial/full/first-taken/lost Sliquifier and springpad. Measure complete
   serialized payload sizes. Only proven predicates/routes enter the allowlist.


## Static registry integration (iteration 6)

The effective entry point is `_savequit_registry.gsc::entries`: id `highrise`,
asset `zm_highrise`, mode `zclassic`, location `rooftop`, register callback
`_savequit_highrise::register`. Main and integration use the shared registry
selection and generic fallback with no Die Rise branch. The selected extension
owns the player-only profile; it does not take the core-only fallback.

Offline evidence: `tools/lib/gsc_restore_tests.py` tests
`test_highrise_measured_launch_selects_extension` and
`test_highrise_registry_uses_tuple_in_both_row_orders` execute production
`row_for`, `register_for`, selection and restore. Two hypothetical rows sharing
an asset and entry point but differing in location select the matching tuple
in both orders. `test_unregistered_dlc_map_resumes_core_only_with_named_omissions`
uses an unregistered Die Rise location and verifies `map-extension-absent:zm_highrise`.
Existing fastmantle, gpsjammer and refusal-before-mutation tests remain required.
These are script execution checks, not new PC x86 or Android aarch64 engine
measurements. Device acceptance remains open; no deployment is part of this task.

Validation for iteration 6: `timeout 600 tools/build_mod.sh --compile-gsc`
compiled/parsed 44 sources (43 from the registry baseline plus the Die Rise
adapter), with 0 warnings and 0 errors. `git diff --check` is clean. A source
scan of main, integration, core, generic, capture and restore contains no
`highrise` reference; `known_launch` has been removed rather than restored.

The final full `timeout 600 tools/test_roundtrip` run passed all 401 tests
(234.401 s), including measured-tuple selection without `core_only`, hypothetical
same-asset/different-location rows in both orders, absent-row fallback,
fastmantle/gpsjammer and refusal-before-mutation regressions. No deployment or
in-game acceptance was performed.
