# Save & Quit v1 (storage core, live capture, runtime wiring)

The GSC storage library implements the Python protocol in
`tools/lib/savequit_contract.py`. Live state capture is implemented in
`_savequit_capture.gsc`. `main.gsc` installs the engine hooks, exposes one
entry point per lifecycle seam and ships the in-world save entry; the TranZit
transactional restore adapter is wired and tested offline. This is not a
playable release. Android runtime acceptance is still required.

| Module | Role |
|---|---|
| `main.gsc` | engine entry point, the three loops |
| `_savequit_main.gsc` | arming: gate, callback chain, PC flush, intent dvar |
| `_savequit_integration.gsc` | the seams and the intent contract |
| `_savequit_registry.gsc` | static v1 registry: exact launch tuple → extension entry point |
| `_savequit_generic.gsc` | mandatory core fallback: player/doors/debris only, named world omissions |
| `_savequit_adapters.gsc` | adapter/panel/flusher registry, all-or-nothing restore |
| `_savequit_entry.gsc` | in-world use volume and confirmation |
| `_savequit_provider.gsc` | HUD provider: map-start intent question, loadout summary, list |
| `_savequit_status.gsc` | phase line and invulnerability indicator: pure decisions (LOADING until the gate returns, LOADED on `sq_map_start_complete`, the protection window and its bounds, `(invincible)` only while that window holds on a map the audit settled) |
| `_savequit_stock_yield.gsc` | per-map stock invulnerable sequences a window yields to at its bound: the sliding end, capped at +15 s (research/resume.md (part E)) |
| `_savequit_players.gsc` | the shared player lookups (one definition for entry, resume, transit) |
| `_savequit_capture.gsc` | live state capture at the round boundary |
| `_savequit_nuketown.gsc` | Nuketown adapter: measured launch tuple, player state + perk machines, named world warnings |
| `_savequit_nuketown_format.gsc` | the one declaration of the `nuketown.world` v1 payload (builder + strict parser) |
| `_savequit_nuketown_machines.gsc` | Nuketown machines: live read, parking of the stock delivery, level B location exchange, recall |
| `_savequit_nuketown_schedule.gsc` | Nuketown: mod-owned delivery schedule after a resume, parking release, `sq_nk` arrival probe |
| `_savequit_highrise.gsc` | Die Rise adapter: measured launch tuple, player state only, named world warnings |
| `_savequit_listing.gsc` | read side for the panel |
| `_savequit_diag.gsc` | error and trace ring, never a developer print |
| `_savequit_latency.gsc` | opt-in startup timeline, inert unless armed by the latency probe |
| `_savequit_store/codec/bytes/json/schema.gsc` | storage core |
| `_savequit_deployed.gsc` | deployed-equipment capture and stock-path replay |
| `_savequit_deployed_format.gsc` | structural validation of the `deployed` row |
| `_savequit_offhand.gsc` | offhand (lethal, tactical, mine): capture, plan, restore, readback |
| `_savequit_offhand_format.gsc` | structural validation of the `offhand` row |

The seam contract, the exact engine moments and the degradation matrix are in
[research/integration-seams.md](../research/integration-seams.md).

The Saved Games panel is provided by `_savequit_index.gsc`,
`_savequit_panel.gsc`, `_savequit_input.gsc` and `_savequit_hud.gsc`.
The native pause Quit is unchanged; `end_game` with `host_ended_game` preserves
the save. No script runs while the server frame is paused
(`research/input-and-quit.md` (part A)).

The replay library (`_savequit_restore.gsc`) and standalone probe hooks
(`_savequit_resume.gsc`, `_savequit_boundary.gsc`) are retained. The Android
synthetic-save proof in [restore.md](../research/restore.md#part-a-restore-by-replay-implementation-and-android-proof)
exercises those hooks, not the merged entry pipeline. The shipped entry uses
`_savequit_main` and `_savequit_adapters::apply_restore` (validate, independent
pre_restore snapshot, apply, rollback or terminal exit). TranZit registers
`_savequit_transit`: unsupported craftables and unresolved door/debris ids load
with individual panel warnings. The powerswitch craftable belongs to power;
it does not trigger a separate generic refusal or warning. Power is an opaque,
versioned `{model,version,data}` envelope. TranZit's `transit.switch` v1 data is
`{state:"unbuilt"|"built_off"|"built_on"}`; the core never interprets it.
Survival ignores the saved power envelope and does not read live power.
In TranZit, a saved built_off reconstructs the switch without activating it; built_on
reconstructs then activates through stock interactions. Listener readiness is
checked before construction. Missing prerequisites refuse before mutation.
For TranZit, a foreign power model/version refuses the resume before mutation. Parsing and
indexing still preserve opaque envelopes. A door already open is conforming,
not a failure. Planning skips never block the rest of the restore. See
[the limits and evidence](../research/restore.md#review-correction-map-owned-power-and-skip-taxonomy-2026-10-30). A map without a registered extension now resumes through the generic core: the player state and recognized doors/debris are replayed, power is observed through the stock `power_on` flag (see "Generic switch power" below), and every other world capability it cannot prove is named and retained — `power` itself is no longer in the retained set. A reversible failure restores an independent snapshot;
a failure after entering door/debris replay exits with the round gate held and
forbids rollback/retry. This bridge has no PC or Android runtime acceptance. Do not install the
standalone resume hook alongside the shipped gate.

## Nuketown (zm_nuked), player state and perk machines

`_savequit_nuketown.gsc` registers on the measured launch tuple
`zm_nuked` + `zstandard` + `nuked` and replays the player and his round:
scoreboard, weapons and ammo, perks, equipment, position and the spawn scalars.

**Perk machines (step 2).** A boundary capture also writes the map-owned
payload `nuketown.world` v1 in the power envelope (Nuketown's power is forced
on, so the envelope is free): `{perk, landed, loc}` for each of the five
machines (revive, sleight, doubletap, juggernaut, Pack-a-Punch). `landed` is
the stock arrival marker (use trigger switched back on), `loc` the location key
the map drew (`machine.script_int`). One exception: once the solo Quick Revive
quota is spent (`solo_lives_given >= 3` and flag `solo_revive`, the counters the
core already saves), the stock turns the revive use trigger off for good and
flies the machine away; that revive is read **arrived and disabled**, never as a
delivery still due. Design and evidence:
[nuketown.md](../research/nuketown.md#part-a-nuketown-perk-arrival-replay-the-fall-or-recall-the-machine-2026-11-05).

- **Capture** refuses a missing, duplicate or unknown machine identity. A stock
  delivery in flight (lock `perk_vehicle_bringing_in_perk` raised, not by us) is
  refused at once, before any snapshot read, with
  `nuketown: perk-delivery-in-flight (save postponed)`: the save waits for a
  later boundary instead of writing a transitional state. Capture never yields,
  because the save path runs on the entry loop while the round driver and the
  player keep moving; a wait between the player/round snapshot and the machine
  read could publish a mixed save.
- **Parking.** At extension registration, when a committed save of this launch
  carries a valid `nuketown.world`, the mod raises the stock delivery lock: the
  stock `perks_from_the_sky` thread parks at its first effectful statement
  (`flag_waitopen`, NP:166). No `replacefunc`. NEW GAME or a refused resume
  gives the lock back once the gate has finished, and the stock delivery runs
  as stock, only later. A player-only save (empty envelope) is never parked.
- **Resume.** After the player replay: wait (bounded) for the stock 8000-unit
  lift to settle; **level B** exchanges location bundles (machine
  `original_pos/original_angles/script_int`, trigger `realorigin`, clip with
  `connectpaths`/`disconnectpaths`, bump, blocker reference) between machines
  of the same draw pool so each one stands on its saved key; then the landed
  machines are **recalled**: the end state of stock `bring_perk` (offsets
  doubletap 20 / sleight 5 / revive 10 / jugg 0 / PaP 0, blocker hide for the
  revive and delete otherwise, `trigger_on`, `turn_on_notify`, perk lights,
  `revive_machine_spawned`, `quick_revive_final_pos`) without the fall, the
  sounds or the landing damage. The recall is idempotent. An exhausted revive
  is recalled **disabled**: put on its landing pose (`quick_revive_final_pos`)
  in the stock disabled end state (use trigger left off, clip off and paths
  open, blocker shown, machine hidden); it is never turned on, notified, lit or
  flown, and never queued.
- **Level A fallback** (named `nuketown-machine-location`): the saved key is not
  drawn by this load (six keys for four machines in the non-revive pool), it
  belongs to the other pool (the solo revive pool is separate), the pools are
  unreadable, or one of the two machines is not exchangeable (already landed,
  still lifting, or a PaP carrying a flag model). The machine then comes back at
  this load's drawn key; the capability (what can be bought, PaP usable) stays
  exact.
- **Remaining deliveries** follow a mod-owned copy of the stock schedule: the
  revive 9-19 s after the resume if it was still due, then one random pending
  machine per window (rounds 3-4, 6-8, 10-13, 15-18, 20-24 plus the stock
  wall-clock waits), starting at the window of the landed count. Arrival is a
  recall. A revive that cannot be recalled yet is retried without holding the
  windows, and only machines whose lift has settled are drawn, so no entry can
  starve the others.
- **Other named outcomes:** `nuketown-machines` (a saved landed machine was not
  put back, the lock could not be raised, or a player-only save),
  `nuketown-machines-late` (the stock delivery landed a machine before the lock
  was raised: it keeps its stock landing and is reported).
- **Probe.** Every gate entry, `initial_blackscreen_passed`, machine arrival or
  lift, park, release, swap, recall, postponement and resume writes one
  `logprint` line `sq_nk|<seq>|<gettime>|<event>|round=<n>|off=<mask>|<detail>`
  (`off` = trigger_off of revive, sleight, doubletap, jugg, PaP). It answers the
  device-ordering measurements of the design.

Opened doors and cleared debris are captured but not replayed; they are named
in the warnings (`nuketown-doors`, `nuketown-debris`) instead of disappearing
silently. Debris capture reads the `script_flag` the stock custom debris
function sets at purchase: Nuketown keeps the trigger in place, so the generic
"trigger disappeared" diff alone would miss it.

Validation refuses before any mutation, with a `nuketown:` reason, when a saved
player element is not representable on this map: a perk with no machine on this
map (the four machine perks are revive, sleight, doubletap and juggernaut; the
Pack-a-Punch is not a player perk), a weapon the map never registered in
`level.zombie_weapons`/`level.zombie_weapons_upgraded`, a melee weapon absent
from `level.zombie_melee_weapon_list` (Nuketown registers `knife_zm`,
`bowie_knife_zm` and `tazer_knuckles_zm`, with `knife_zm` as the default), or
equipment absent from `level.zombie_equipment_list`. An empty saved melee keeps
its stock meaning — the map's declared initial melee — and that default is
validated against the same registry. Map progression that this version does not
replay (buildable tables or carried pieces, a power envelope other than empty
or a valid `nuketown.world`, deployed
equipment, craftables, quest state) is refused the same way; a stock Nuketown
save carries none of it. A refusal keeps the player, the level and every entity
untouched and never exits to the lobby.

The gate, the post-resume invulnerability window, the aim + melee invitation
and the 90 s deadline are the shared `_savequit_main.gsc` ones. The adapter
adds one per-tick hook (`sq_map_tick`, a single `isdefined` on other maps) for
the schedule, the parking release and the probe. The machine step is offline
tested only (`tools/lib/nuketown_world_tests.py`); nothing of it is
device-accepted yet.

## Generic core and the static extension registry (v1)

`_savequit_registry.gsc` is the only place that decides which extension a launch
gets. Its table maps the complete measured tuple (`asset`, `mode`, `location`)
to one registration entry point; adding an extension is one row. There is **no**
map support allowlist and no dynamic file discovery in v1: an identity absent
from the table is a supported installation mode, not a refusal. The dynamic
file-presence route remains a backlog item until a loader guarantee is measured
on PC then Android.

A positive selection latches the complete `asset/mode/location` registry key.
Later positive reads of a different row keep the first extension, even when both
rows share an extension id. `extension_disagreement` and the
`registry: disagreement <first tuple> vs <later tuple>` trace name both tuples;
repeated reads do not replace the selection or repeat the diagnostic.

A second, asset-keyed table, `families()`, names the family of the known custom
maps; it selects nothing. `b2w` rows (`zm_ccube_u_waw`, `zm_ccube_waw`,
`zm_rancid_waw`) are inert: they record the waw2bo2 layer that ships in
`sq_b2w`. The nine `dlc5` rows (Zombies Declassified) are refused only when the
generic core runs on one of them (`refused:dlc5:<asset>`); their extension is
the `dlc5` rows of `entries()` (research/dlc5.md (part A)). The `native-bo2-usermap` row (`zm_octagonal`), and any level the
`_zm_usermap` template marked (`level._usermap == 1`), is refused by name: the
generic core adds `refused:native-bo2-usermap:<asset>` to the restore report
and still restores only what it owns (research/release-packaging.md §B.3). The
measured map additionally names what sits outside every stock scan: the
`doors-outside-stock-scan:script-spawned-debris` label and its count (15,
`debris_triggers.gsc:20-34`) travel with the refusal; a label only, never
replay logic.

`_savequit_generic.gsc` is the mandatory fallback adapter, always registered.
`map_start` only checks that the saved tuple equals the live one; it no longer
asks whether the map is "supported". An unknown map therefore resumes with the
core alone:

- restored: round, scoreboard, weapon ids/ammo and slot order, perks,
  equipment, and recognized stock doors/debris (once per trigger group);
- power: the generic switch capability below observes the stock flag and
  performs best-effort ON replay; foreign envelopes are named
  `power-unrecognized:<model>`, absent observations `power-unobserved:<asset>`;
- named and retained, never mutated: craftables (`craftable:<name>`), buildable tables, deployed equipment, quest
  state, character identity (named `unsupported`, not retained), and
  `map-extension-absent:<asset>` when no extension owns the tuple;
- position: the player phase never relocates (`plan.retain_position`, narrowed
  meaning). After the world readback, still inside the gate,
  `_savequit_position.gsc` runs a read-only probe (enabled playable zone, kill
  and life brushes, bodies, two opposite `playerphysicstrace` sweeps of the
  standing hull, ground within one step, static ground) and, only in live mode,
  teleports then verifies the write, the settle (`isonground`, drift, zone) and
  rolls back to the engine spawn on any deviation. Dvar `sq_pos_probe`: `0`
  off, `1` or empty dry-run (the default: probe and log, never move), `2` live.
  Report names: `position-world-unproven` (probe not run: mode 0, or a door,
  debris or debris protocol the restore did not replay),
  `position-unproven:<check>` (refused; `<check>` in `self-overlap`,
  `zone-none`, `zone-disabled`, `zone-mismatch`, `kill-brush`, `occupied`,
  `hull`, `ground`, `ground-entity`, `settle`), `position-dryrun:pass`, and
  `restored: position` on a verified teleport. One line per resume goes to
  `sq_diag_position`. Design and evidence:
  `research/restore.md` (part B). The map adapters keep their measured
  position replay through the shared `restore_position` clamp-and-report path.

`level.sq_restore_report` carries `restored`, `skipped`, `unsupported` and
`retained`. `retained` means the payload is not applied during this resume. The
next capture uses the retained tree only for quest milestones, which the core
cannot observe. Power always uses its live observation (including unknown). Buildables, deployed
equipment and craftables are observed through stock level fields
(`level.buildable_stubs`, `deployed_equipment`/`level.zombie_equipment`,
`level.buildables_built`) that also exist on a custom map, so the live
observation is authoritative. Substituting the retained tree there would
silently discard what the player built, deployed or crafted during the resumed
round. A fresh game on the same identity writes the live observation (empty when
the map has nothing). Unsupported mutations are never attempted: a named skip
happens during planning,
while an unexpected apply/readback failure remains a transaction failure with the
existing rollback/terminal rules. After `apply_core_world` the generic path
compares the skip count with the planning skips and reads every resolved door
back (`_door_open`, `has_been_opened`); either difference exits with the round
gate held. Registry absence and the retry of extension selection after late
launch dvars are covered by `tools/lib/generic_plan_tests.py` (core fallback,
exact report, recognized doors/debris once, unknown power named, unobserved power
named, only quest retained across the next capture, live
buildables/deployed/craftables winning over a retained tree, an extension
ignoring the retained tree, apply failures terminal, spawn kept without probe
proof). The probe decisions, the teleport, the rollback and one mutation per
guard are in `tools/lib/position_probe_tests.py`, on a collision model that
encodes the design's trace hypothesis. This is
offline evidence only; no PC or Android session was run for this step.

## Buildable progression (schema v4)

`buildables` records each table as `equipname@rounded_x_rounded_y_rounded_z`,
its none/partial/complete state and positive installed counts per model. Carried
pieces record slot/buildable/model. Physical part locations are reset to fresh
map spawns. Accepted tables show “Parts restored by count; ground locations
reset”. The live graph includes unsaved tables: any shared component is excluded
in full; malformed discovery excludes all generic tables. Unknown map callbacks,
unreachable counts and occupied carried slots are reported individually.

Replay uses stock pickup, placement and build, then reads back counts and
completion. Power owns powerswitch and finishes before doors/debris, generic
tables and carried pieces. Unbuilt partial power is explicitly refused until
its adapter supports it. A power conflict refuses the whole plan. Failed
readback after mutation exits with the round gate held. Legacy v1/v2/v3 retain
their historical fingerprints and decode buildables as unknown, with a missing
data warning; v1/v2 retain the Quick Revive history refusal. Save capacity is
unchanged: overflow never replaces a committed save. Quest branches and exact
part positions are outside this implementation.

These are offline-tested code paths, not PC or Android device acceptance.
See [the replay contract and evidence](../research/buildables.md#part-a-buildables-pc-stock-evidence-and-remaining-work).

## Deployed equipment (schema v5)

The `deployed` row records each equipment the player placed in the world: stock
equipment name, saved owner, authored zone, transform and a `world`/`bus` parent.
No entity reference is serialized. Restore first re-checks the stock state, then
uses the stock give path `_zm_equipment::equipment_give` when the player carries
nothing so `current_equipment` exists, and the composition
`_zm_equipment::equipment_drop_to_planted` after staging the player transform:
the registered place function creates the model, `equipment_to_deployed` moves
the name to `deployed_equipment`, the stock path sets ownership, runs the map
callback, notifies `equipment_placed` and tracks the buildable, and the turbine
watcher assigns `buildableturbine` and starts deployment. The mod does not write
those fields itself; it requires the stock `has_player_equipment` predicate and
exactly one owned model at the saved origin, waits up to 0.5 s for the turbine
watcher, and stops with `buildable-table:replay-failed` when the readback is
wrong. A watcher that has not resumed is reported on screen with
`buildable-table:deployed-watcher` rather than treated as powered. Fresh (nothing
carried), matching-current and another-carried-equipment states are all
exercised offline: the last one is refused before mutation because the stock
give path would take the carried item. Bus-attached records, an existing
turbine, duplicate same-owner equipment, an already-deployed name without a
model, unknown registrations and owner/zone mismatches are named and refused
before mutation with `buildable-table:deployed-unsupported`.

Schema v6 freezes earlier fingerprints and requires a launch identity. Older saves still decode for inspection
(`deployed` is unknown, never an inferred empty list), but the load gate
`read_restore` refuses any revision other than 6, 7, 8 and 9
(`_savequit_schema::replayable`)
before the pre-restore snapshot and every mutation, and a null `deployed` row is
refused the same way.
Operational turbine health, decay phase, local power and EMP duration are not
reconstructed: stock defaults and stock threads rebuild them. The transform
staging and watcher handshake are unverified in game; the device protocol is in
[research/buildables.md](../research/buildables.md#part-a-buildables-pc-stock-evidence-and-remaining-work).

## Offhand: lethal, tactical, placeable mine (schema v7)

`takeallweapons()` empties every held record, offhands included (PC
`PlayerCmd_takeAllWeapons` 0x6263c0), so before v7 a resume ended with the
map's initial lethal handed back by the round-start award, and lost the
tactical and the claymore. The `offhand` row (`_savequit_offhand.gsc`) records
the three stock classes:

```json
"offhand": {"lethal":   {"id":"sticky_grenade_zm","held":true,"clip":3,"reserve":0},
            "tactical": {"id":"cymbal_monkey_zm","held":true,"clip":0,"reserve":0},
            "mine":     null}
```

- **Capture** (read-only, after melee/equipment): the identity is the stock
  script field `current_lethal_grenade` / `current_tactical_grenade` /
  `current_placeable_mine`; undefined or `""` is `null`. `held` is
  `hasweapon(id)`; `clip`/`reserve` are read only when held (0 otherwise; a held
  0-count monkey is kept, the box depends on it). An identity the codec cannot
  carry, or one already claimed by an earlier class, is a counted skip. A held
  weapon claimed by no row (not a primary, the melee, an equipment or an
  offhand identity, e.g. `death_throe_zm`) is counted too and named in
  `level.sq_capture_unclaimed`.
- **Plan** (before any mutation): a slot is replayed only when the current map
  registers the identity in its stock list (`level.zombie_lethal_grenade_list`,
  `zombie_tactical_grenade_list`, `zombie_placeable_mine_list`) **and** the core
  knows its give path: frag, semtex and EMP raw (`giveweapon`), the cymbal
  monkey through `player_give_cymbal_monkey()`, the claymore through
  `claymore_setup()`, Moon's black hole and quantum bombs through the map hook
  `level.zombiemode_offhand_weapon_give_override`. Anything else (time bomb,
  beacon, tomahawk, bouncing betty, a custom grenade, a map without the
  registry) is the named omission `offhand:<class>:<id>`, never a bare grant.
- **Apply** (after `restore_weapons` and `restore_equipment`): the three
  identity fields first (the tactical through the stock setter, with its
  `new_tactical_grenade` notify; the monkey give writes it itself), so the
  stock round-start award reads the saved lethal and does not hand out a second
  one; then each held slot through its route (never re-granted when already
  held); then `setweaponammoclip` and `setweaponammostock` last. A `null` slot
  clears the field.
- **Readback** (`verify_player`, shared by every extension): the offhand capture
  is rerun and must equal the plan on every planned slot; an omitted slot is
  excluded on both sides. Any held weapon registered as an offhand of a class
  must be that class's identity, so an extra lethal fails the readback
  (fail-closed rollback).
- **v6 saves stay replayable.** Their offhand decodes as `null`: the restore
  names `offhand` ("offhand not recorded in this save") and does not touch the
  offhand; the stock award then gives the initial lethal back as before.
  Losing grenades does not justify refusing every existing save.

Planted claymores (world objects in `self.claymores`) are not saved. Design,
binary and source evidence: [research/capture.md](../research/capture.md#part-b-offhand-capture-and-restore-lethal-tactical-placeable-mine).
Offline-tested only; the in-game checks M1-M3 of that document are pending.

## Emulated perks (schema v8)

Since schema v8 the save also carries `emulated_perks`: the perks a waw2bo2
(B2W) conversion keeps outside the engine perk table, which `getperks()` cannot
return. Capture reads `player.waw2bo2_perks` (null when the B1 marker
`level.waw2bo2_compat_ready` is absent, `[]` when observed empty); the replay
runs the map's own purchase tail (`waw_setperk` -> `perk_hud_create` ->
`thread perk_think`, with `perk_think` always spawned as a thread), skips ids
the live table already holds, and the table must read back equal to the saved
list. Every refusal is named; the full contract, the guard table (R1-R4) and
the device experiments are in [docs/SPEC-v1.md §5.3](../docs/SPEC-v1.md) and
[research/emulated-perks.md](../research/emulated-perks.md).

## Build and offline checks

```sh
timeout 600 tools/test_roundtrip              # storage, lifecycle, restore and panel tests
timeout 600 tools/test_mod_builtins.py        # every global call resolves on the guest
timeout 600 tools/build_mod.sh                # compiled bytecode, 0 warnings/errors
timeout 600 tools/test_build_mod.sh
```

The build ships **compiled T6 bytecode** by default: the Android port ignores
source scripts, so a source package runs on Plutonium and nowhere else. Use
`--source-gsc` for the PC route only. A compiled build fails closed when a
packaged script is not bytecode, when two packaged scripts share a basename, when
a compile writes nothing, or when an `#include` target is not shipped
(`research/tooling.md` §Build).

`tools/test_mod_builtins.py` is the call-surface guard. It resolves every bare
global call in `mod/*.gsc` against the file's `#include` closure and the Android
guest tables (`research/evidence/guest-server-builtins.tsv`, plus the extension
rows in `guest-pluto-builtins.json`), and fails on a name neither table holds. A
name that is neither a builtin nor a script function is a VM intrinsic/opcode and
must be declared with a reason in `tools/lib/mod_builtins_exceptions.tsv`; an
unused row also fails the test.

Qualified `path::function` references are fail-closed too. A reference into
another `mod/` module must be defined there. A reference into the stock script
set must be declared in the versioned `tools/lib/mod_stock_refs.tsv`, and the
guard fails on an undeclared stock reference as well as on a declared row no
call uses. When the extracted PC source tree is present (`--stock-source DIR`,
default `artifacts/pc-round-source-recovered/source`, which is gitignored) every
declared pair is re-verified against that tree and a pair the tree does not
define fails; without the tree the guard prints the unverified pairs as a note
and passes on the declaration alone. A relative function pointer `::name` (the
form registered in `level.zombie_round_change_custom` and
`level.initial_round_wait_func`) must be defined in the file or its `#include`
closure: the compiler accepts an unknown pointer target, so only this check
catches a renamed seam function. Method names are checked against the guest
**server** method tables.

This is the guard that catches a PC-only stock helper such as `get_players()`
before a phone run; the incident, limits and evidence are in
[research/android-guest-gsc.md](../research/android-guest-gsc.md#part-a-android-call-surface-the-get_players-entry-failure-and-the-generic-guard). It
checks name existence in the **server** resolver only: a client-only name is out
of scope (§5 of that document), and argument counts are not checked.

Python 3 and Node (standard library only) run the tests. The GSC differential
runner executes a restricted source translation, not an engine VM. gsc-tool
separately parses/compiles every script. Existing OAT/gsc-tool installations
are discovered by the build; no dependency installation is necessary. The panel
index, model, date formatting, empty-list rendering, session guard and input
repeat run in that harness too (`tools/lib/panel_tests.py`); the provider, its
deferred startup choice and the panel content run in `tools/lib/provider_tests.py`.
`_savequit_hud.gsc`
allocation/draw/close execute with mock HUD methods, while its VM loops remain
excluded from the source runner. Its engine surface is
linted against the extracted builtin tables of both builds
(`tools/lib/hud_lint.py`), so every function and method it calls is known to be
registered on PC and in the Android guest; that is not a runtime rendering
proof.

The build uses the existing OAT/gsc-tool installation and outputs to `build/mod`.
For loose-script deployment alongside DLC5, use the
[installer instructions](../tools/INSTALL_SAVEQUIT.md). The installer extracts
compiled scripts from the build container into PC `raw/scripts/zm/` or Android
`scripts/zm/`, and declares the archive keys in the target's config. No mod slot
is consumed. Android ZIP bundles contain a standalone Python installer, not a
config overlay. Build/installation checks do not prove Android execution or
turn this offline contract into a playable Save & Quit release.

Build output is `build/mod`. Deployment is a separate planned lab test with
profile backup. `tools/deploy_mod.sh --destination /absolute/path/to/lab/mod`
previews copying. The installer must first declare all 304 archived keys plus
the `sq_ready "1"` readiness marker in `players/config_zm.cfg` using
`tools/install_save_keys.py`; runtime calls only `setdvar`, and relies on the
engine's automatic config flush. Without that marker the mod stays inert (it
cannot tell an undeclared key from a declared empty one). This task neither
writes a game/profile nor establishes that this IWD layout loads on Android.

## Runtime wiring

`main.gsc` is the engine entry point and owns the engine loops (`thread` /
`waittill`). `_savequit_provider.gsc` owns the only `wait` on the map-start path:
the bounded hold inside the chained callback, so `_savequit_main.gsc` stays
plainly executable offline. Two other files wait on a frame budget as part of
their own loop: `_savequit_hud.gsc` (the 20 Hz panel poll) and the restore
replay (`_savequit_restore.gsc`, `_savequit_transit*.gsc`). `init()` calls
`_savequit_main::arm()` and, when the
installer marker is present and the session is admitted (see "Session guard"
below), starts three loops (round boundary, `end_game`, in-world entry).
`arm()` chains the map's `level.initial_round_wait_func`, registers the PC flush,
registers the HUD provider and clears the launch dvar. Without the installer
marker nothing is chained and no thread starts. Entry points:

| Call | When the engine reaches it | Effect |
|---|---|---|
| `_savequit_main::sq_boundary_prompt_arm/tick()` | `end_of_round`, then every 50 ms of the entry loop | arm the 15 s window, confirm on held aim + melee edge, expire silently |
| `_savequit_integration::round_boundary()` | confirmed gesture inside the inter-round window (or the diagnostic branch) | capture, arm the entry, write, flush |
| `_savequit_integration::map_start()` | chained `level.initial_round_wait_func`, before the first spawner | restore a save or defer replacement |
| `_savequit_integration::final_death()` | `end_game` **without** `level.host_ended_game` | destroy the save (a real game over) |
| `_savequit_integration::keep_save()` | in-world entry confirmed | flush the last boundary write, keep playing |
| `_savequit_integration::voluntary_quit()` | panel, after a confirmed Save & Quit | `keep_save()`, then leave for the menu |
| `_savequit_integration::panel( open )` | panel action | forward to the HUD provider, never block |
| `_savequit_provider::hold_choice()` | synchronous round gate, before the map's own wait callback and `map_start()` | ask for an intent; timeout defaults to RESUME |
| `_savequit_provider::startup_tick()` | asynchronous entry loop | legacy deferred-choice compatibility; the startup gate does not schedule it |
| `_savequit_provider::provider_panel( open )` | registry and panel action | open/close the HUD, 1 only when it really did |
| `_savequit_entry::arm/poll/confirm/close()` | boundary and entry loop | place the use volume, open/confirm the confirmation |
| `_savequit_listing::saves()` / `status()` | panel | read-only listing and snapshot, including the trace |

A stock pause-menu quit also notifies `end_game`, but the `"endround"` branch
sets `level.host_ended_game = 1` first (`_zm_gametype.gsc:1669`, notify at
`:1671`), so it is an abandon and **keeps** the save. The pause menu's Quit itself
is untouched: the
save entry is an in-world `trigger_radius_use` volume plus `usebuttonpressed()`
at the inter-round boundary (SPEC §3.3), never a menu asset.

Diagnostic modes (`sq_skip_write` and `sq_diag_keys`) retain their eager write at `between_round_over`; normal play only writes after the aim + melee gesture.

### Session guard (SPEC §1.0)

The mod runs only in a **local solo zombies** game. `_savequit_session.gsc`
checks, read-only, in this order: the live `g_gametype` starts with `z`;
`sessionmodeisonlinegame()` and `sessionmodeisprivateonlinegame()` are both 0;
`getnumexpectedplayers()` is at most 1; `getplayers()` shows at most one client.
It runs twice:

- **`arm()` (script init)**, before anything else, the latency stamp included.
  A refused session chains nothing, starts no thread, reads no store key and
  writes no dvar. A solo game can show 0 clients here (custom init runs before
  any client connects), so 0 is admitted at this phase.
- **The round gate**, first line of `sq_map_start_hold()`, where stock has every
  client playing: exactly one client is required. A refusal here runs the map's
  own wait callback and nothing else (no question, no protection, no restore),
  then clears `rt.available` so every seam goes inert. `sq_intent` was already
  consumed by `arm()`; nothing else is written. On Nuketown, a delivery queue
  parked at init for a saved world (its `sq_nk|…|park|` line comes before the
  co-op is visible) is handed back to stock once the map callback returns,
  without a journal line, and the arrival probe stops: the refusal stays the
  last line the mod writes.

A builtin that returns nothing (a guest `nop; ret` stub) refuses the session
instead of reading as "not online": a solo player losing the mod is visible,
a co-op or online session running it is not. The refusal is logged once per
level as the `logprint` line `sq_session|inert|<phase>: <reason>`; the gate
refusal also lands in the trace as `session: inert (<reason>)`. The signal
evidence (builtin ids, guest and PC handlers) is in the file header. Only a
real co-op lobby, online session and multiplayer match can prove the engine
returns what the offline harness mocks (`tools/lib/session_guard_tests.py`).

### Intent at launch and before restore

A launcher can set `sq_intent` to `resume`, `new_replace`, or `new_nosave`
before loading a map (for example, a supported launcher's `+set sq_intent
new_replace`). `install()` reads it once and `arm()` clears it. New-game launch intents suppress the question.

With a committed save and RESUME (explicit or the automatic default), the
synchronous round callback protects the player and opens the three-choice HUD
before calling the map's own wait callback. It waits for the choice or timeout,
then runs that map callback before any replay. The
player can resume, start a replacing game, or start without saving. New-game
choices apply to this launch without restoring or restarting. NEW GAME, REPLACE SAVE leaves storage untouched until the first successful boundary capture, then writes a new generation for the same identity without an explicit clear. Quitting or dying before that first save leaves the previous save intact. NEW GAME WITHOUT SAVING leaves the slot untouched. Timeout after 90 seconds, BACK, or death
keeps the default RESUME. Reading a warning refreshes the 90-second gate timeout.
The inventory is a read-only preview of the save; an unreadable payload leaves
it empty and does not suppress the question. A subsequent RESUME still passes
through the strict replay validation. No save means no startup question.

A run started with no save keeps a `"none"` intent, so nothing asks and the
inter-round gesture is free to write the first save. `active()` blocks only while
the run has not written and a save already exists for the map: that protects a
save the player did not agree to replace, without gagging the run's own refresh
on later boundaries (`rt.writes`).

See `research/panel.md` (part G) for source evidence and device checks.

### HUD provider (`_savequit_provider.gsc`)

The provider registers with the panel registry. Its choice includes the saved
map, round and a loadout summary; the in-world entry also offers a read-only
saved-games list.

Perk icons come from ONE table (`_savequit_provider::perk_table()`): perk id,
on-screen name, stock material, and the maps whose fastfile holds that material.
The name is the stock machine hint string (`_zm_perks.gsc:1602-1648` →
`en_patch_zm.str`) and the material is a `_zombies` shader the map zones list
(`specialty_armorvest` → `specialty_juggernaut_zombies`, ...). A material is
drawn only on a map that holds it — TranZit has no Mule Kick or Deadshot icon,
for instance — and everywhere else the perk keeps its text label. A perk id
with no row (`specialty_zomblood`, `specialty_flakjacket`) also falls back to
its id-derived name. Nothing is ever drawn with an unresolved shader, and no
icon is loaded from an external file. Modded maps are absent from the table on
purpose: their zone content is unknown, so every perk is text there. Layers stay
1002/1003/1004 and every text is English.

The same provider serves the consultation list when the in-world entry calls
`panel(1)` outside the map-start window (intent already set, or gate passed).
That surface is read-only in this task: selecting a row closes the list and
reports the identity, and the Save & Quit confirmation of the entry is not bound
yet. Opening/closing is fully released, including on death (`panel_loop` tail),
on `end_game` (`provider_shutdown()`); closing also clears the
entry's own `rt.entry_open` latch, so the entry can reopen the list later in the
same round. `panel(0)` returns what the HUD did, not what the provider assumed.

**Unverified in game:** deferred choice opening and input, dormant TranZit
zombies remaining asleep when firing on the panel, and all three choices plus
the 90-second default on PC and Android.

Without an intent, or with `new_nosave`, lifecycle seams are inert.
`voluntary_quit()` refuses to leave if `keep_save()` fails; stock Quit stays
available. Confirmation checks that the last boundary save is readable before
requesting the platform flush. This confirms publication in dvars, not durable
disk acknowledgement. A failed entry confirmation leaves the panel open with
`level.sq_error` for its provider to display. A successful `keep_save()` does not
set a death-protection flag: a later real game over still destroys the save.
Normally the entry is armed after capture for this run's boundary write. The `sq_skip_write=1` diagnostic also arms it without writing; confirmation can acknowledge an older readable save.
`panel()` forwards to its provider. Per-map behaviour is registered, never branched:

```c
spec = spawnstruct();
spec.map = "zm_transit";       // omit or "" for every map
spec.validate = ::my_validate; // validate( state ) -> 1 | 0, before any write
spec.capture = ::my_capture;   // capture( phase ) -> state tree | undefined
spec.restore = ::my_restore;   // restore( state ) -> 1 | 0, all or nothing
spec.exit = ::my_exit;         // optional: leave the match without exitlevel
scripts\zm\_savequit_adapters::register_adapter( spec );
```

An extension is installed only through `_savequit_registry.gsc` (static v1):
the registry row selects it by exact launch tuple. The mandatory
`_savequit_generic` fallback is registered by `_savequit_main::arm` for every
identity and is never an alternative whole-map adapter.

`validate` is mandatory and must not mutate the world. Before calling `restore`,
the seam requires an independent `capture("pre_restore")` snapshot covering every
world field restore can change. Missing validation or snapshot refuses before any
restore call. If application fails, `restore(snapshot)` runs once; successful
rollback still reports failure with a rollback diagnostic. If rollback fails too,
both errors are recorded and the world is declared unrecoverable: lifecycle seams
are disabled, the entry is disarmed, and restore/rearm attempts are refused for
this level. The seam calls engine `exitlevel(0)` directly, bypassing the optional
adapter exit hook, then yields forever until teardown. It never returns to the
synchronous round gate, even if the exit call returns before teardown. Thus a
partially changed world cannot start its first round. Arbitrary broken adapters
cannot be guaranteed atomic recovery; double failure aborts the level instead. See `research/integration-seams.md` §4.2.
A panel provider is registered with
`_savequit_adapters::register_panel( fn )`. The provider returns 1 when it has
opened/closed the HUD, 0 otherwise. The entry marks itself open only after
`panel(1)` returns 1; failed openings consume the press until release.
`status.ready` only means runtime allocation; `status.available` is the sole
availability verdict.

## Live capture

`_savequit_capture.gsc` builds the schema tree from live state and publishes it
through the storage core. The caller must hold the round driver:

```c
// Synchronously, at the top of the round loop after the increment and the
// speed/delay update, before the spawner: _savequit_boundary::arm(player) makes
// the driver call it at exactly that point on the next round.
ok = scripts\zm\_savequit_capture::capture_and_write(players[0], 0);
if (!isdefined(ok)) { /* level.sq_error; do not quit */ }
```

`capture_state(player)` returns the validated tree and writes nothing.
`capture_and_write(player, pending)` writes it and returns undefined with `level.sq_error` on any required-field failure;
no key is written in that case. Read the field table, door identity and coverage
limits in [research/capture.md](../research/capture.md#part-a-state-capture-at-the-inter-round-boundary). Highlights:

- no per-map constants: map name, round, doors, craftables and equipment are
  discovered through stock level fields and `getentarray`;
- doors are stored as `label@x_cm_y_cm_z_cm` (open only); an entity whose id
  cannot be derived or duplicates another is skipped and counted in
  `level.sq_capture_skipped`, never fatal;
- `weapons` is exactly three nullable slots (format v2), preserving primary
  order, weapon ids, upgrade markers and clip/reserve ammo, including Mule Kick;
  more than three primaries refuses the save instead of dropping one;
- `melee` stores the held melee weapon (Bowie knife, taser knuckles, a map's
  registered melee); without one, restore grants the map's initial melee;
- `perks` is `player getperks()` minus the perks the **character draw** grants
  (`specialty_gpsjammer` on a female model, `set_player_is_female`,
  `_zm_utility.gsc:4679-4686`). They are live character state, not progression:
  `_savequit_schema::character_perks()` declares them once, restore never grants
  or stops them, and the readback compares both sides without them, so a
  different solo draw cannot refuse a resume;
- `debris` is `init snapshot - still present`, because an opened debris deletes
  its own trigger and cannot be enumerated afterwards; the snapshot is taken
  once per level at init (`main.gsc` → `arm()`, or
  `_savequit_capture::snapshot_debris()`), and a later adapter registration
  (launch tuple readable only after `arm()`) must not retake it;
- coordinates/angles are written as fixed 3-decimal strings chosen by the
  adapter, not by engine float formatting;
- path-dependent spawn scalars (`spawn_speed`, `spawn_delay`) are captured and
  must be re-applied before releasing the restore hold; wonder quest,
  distributed power, craftable pieces, remaining budget and persistent-upgrade
  flags are **not** captured in v1.

The bounded in-game probe and its procedure live in
`tools/probe/capture-boundary/`. It proves install/capture/read-back/release,
not the post-increment boundary; do not ship it as the hook.

## Restore (replay, not an engine snapshot)

`_savequit_main::arm()` chains `level.initial_round_wait_func`; the callback
asks for the intent before the map callback runs (TranZit's is only the intro
blackscreen wait), then runs that callback, then invokes the single restore
gate. The historical `_savequit_resume::install()` delegates to this same hook.
After a successful restore the entry loop opens the deferred choice; new-game
selections apply on the next launch. Device acceptance remains open.

`_savequit_restore::restore_state(state, player, adapter)` is plan/apply: every
required field, saved door/debris id and adapter craftable is checked before the
first write, so a bad save never half-applies. Apply order is round and
scoreboard, weapons + ammo + melee, perks and equipment, doors/debris, adapter
power/craftables, position, scoreboard re-assert, then the spawn speed/delay
last. The result is `level.sq_restore_report` with `restored`, `skipped`,
`unsupported` and `retained`; use it to tell the player what stayed manual.
Doors replay trigger disable, open flags, notification and model activation once per target group; unsupported model types are named in the skip report. Debris uses the stock forced-purchase notification.

What is not generic goes through the static registry then the selected
adapter; `_savequit_generic` is always the fallback, so `adapter(map)` never
returns undefined. The core planner does not branch on a map name: map-owned
survival policy is an extension hook (`survival`/`survival_plan`) and map-owned
world work stays in the extension's `plan_world`/`restore`. A map without an
extension loads with its unsupported fields named in the report.

TranZit and Nuketown are registered extensions (stage 5 of
`research/generic-core-design.md`). `_savequit_transit::plan_world` owns the
survival policy, the `transit.switch`/`transit.always_on` power envelopes,
craftable ownership, bench tables, carried pieces and deployed items; it sets
`plan.apply_extension_world` so the core runs the bench/deployed replay at its
slot (after the switch is built and powered, after doors/debris, before the
final counter/score re-assertion) without naming those helpers. Its `restore`
replays the stock switch before calling the core world apply, so construction
still precedes doors. `_savequit_nuketown::plan_world` declares the
`nuketown-machines` omission (player-only save) and `nuketown-debris` before the
first mutation; the machine recall and the delivery schedule stay in the extension. A planner-less extension gets
`plan_world_default`, which names recorded bench/deployed payloads as
`buildables`/`deployed` (unsupported + retained) instead of preparing them.
`tools/lib/extension_tests.py` guards that the core files name no map and call
no TranZit-owned helper.

Saving arms `_savequit_boundary::arm(player)`. The hook replaces
`level.zombie_round_change_custom` for one round, captures synchronously at the
top of the next round loop (after the increment and the speed/delay update,
before the spawner), removes itself, then runs the map's callback or replays the
stock branch. Do not arm it from a notification listener: `between_round_over`
does not hold the driver.

**Measured VM constraint:** a plain array passed to a function is not shared on
the T6Requiem build (structs are). Builders therefore take a struct and return
the array; `tools/lib/gsc_offline.js` copies array arguments to catch this
offline. See `research/restore.md` (part A).

## State API

`_savequit_schema.gsc` is the only field registry. `_savequit_json.gsc` provides
an explicit JSON tree so booleans, null weapons, objects, arrays, and decimal
numbers retain their wire types in GSC. A node has `kind`, `value`, `items`,
and `keys`; callers should use the constructors rather than mutate internals.

```c
// Illustrative direct caller; capture_state already fills every schema field.
state = scripts\zm\_savequit_json::obj();
scripts\zm\_savequit_json::put(state, "map", scripts\zm\_savequit_json::str("zm_test"));
scripts\zm\_savequit_json::put(state, "round", scripts\zm\_savequit_json::num(23));
// ...supply ALL remaining schema fields, then:
ok = scripts\zm\_savequit_store::write(state, 0);
```

Construct strings with `str`, numbers with `num`, containers with `obj`/`arr`,
booleans with `boolean`, empty weapon slots with `null_node`,
and append using `put`/`push`. `parse` can construct the tree from ASCII JSON;
`parse("true")`, `parse("false")`, and `parse("null")` construct distinct
boolean/null nodes. `num` accepts a validated decimal string when exact text
matters: e.g. `num("-123.125")`. Number lexemes are preserved rather than
rounding coordinates via GSC float-to-string conversion. The capture adapter
must choose its numeric conversion explicitly; this library cannot recover
precision already lost by that conversion. Object insertion order is retained,
matching Python's ordered JSON objects.

`_savequit_codec::serialize(state)` and `deserialize(payload)` drive the schema;
they validate required keys/types, ordered field pairs, version and the runtime
SHA-256 schema fingerprint. Defaults never fill a missing saved field. Exact
v1 fingerprints migrate two weapon slots to three; v1/v2 normalize unknown solo
counters, and v1/v2/v3 normalize unknown buildables to null. New writes use v7;
legacy storage is not rewritten on read. The metadata-only list recognizes all
seven versions, but replay is refused for every revision below v6:
`read_restore` is the map-start load gate and names the mismatch before any
mutation. A v6 save replays with its unknown offhand named (`offhand`). Legacy
saves stay visible and selectable; missing Quick Revive history still refuses
restore, and every pre-v6 revision is refused for replay.

`_savequit_store` exports:

- `write(state, pending)`: fully validate/encode a plan before applying it.
- `read(map)`: return a validated state tree, or undefined (historical decode).
- `read_restore(map)`: `read` plus the replay gate: undefined unless the marker
  revision is the current schema.
- `promote(fresh_state)`: write the fresh round-two snapshot as committed.
- `discard_pending(map)`: preserve committed state; clear its pending bank.
- `destroy(map)`: publish the tombstone first, then clear chunks, metadata, id.
- `rebuild()`: repair metadata from validated payloads, bury unreadable slots.
- `prune(installed)`: repair and optionally bury maps absent from an array of
  installed map strings; undefined means repair only.
- `plan(state, pending)`: return encoded write rows for diagnostics/testing;
  callers normally use `write`. Full-pool allocation may repair/bury slots.
  Allocation can also perform destructive repair while constructing the plan;
  see the interruption policy under Pool and publication.

Failures return undefined and leave a diagnostic in `level.sq_error`.
`write` clears it at entry; successful repair can leave a burial diagnostic.
A caller must inspect the return value, show/report errors through its safe UI,
and refuse to resume on failure. No PrintLine or command execution is used.
The library validates identifiers structurally; checking discovered craftable
identities belongs to the future replay adapter before applying game state.

## Saved Games panel

Five modules, one responsibility each:

- `_savequit_index.gsc` — metadata-only index. `scan()` reads `_id`, `_gen` and
  `_meta` for the 16 slots, validates committed state, version/schema, live
  generation and bank-indexed metadata, sorts newest first and returns rows
  (`slot`, `key`, `map`, `round`, `timestamp`, `character`, `generation`). It never
  reads a payload chunk, never repairs and never writes; an inconsistent slot is
  skipped, counted in `level.sq_index_corrupt` and explained in
  `level.sq_index_diag`. `recheck(row)` re-reads one slot and fails if its
  generation changed. `find(rows, map)` is the integration helper for "is there
  a save for this map?"; it searches the rows it is given and never touches the
  store again.
- `_savequit_panel.gsc` — pure model and view: cursor, window of 7 rows (3 for
  the short choice), selection marker, scroll label, columns, footer prompts,
  UTC date formatting, map-label truncation and the text-opacity rule. No HUD
  call and no IO, so the offline harness runs it.
- `_savequit_labels.gsc` — the only map-labelling site. It parses the stored
  launch identity key (`<len>_<asset>_<len>_<mode>_<len>_<location>`, the same
  encoding `_savequit_store::launch_key` writes) and names the save from that
  identity, never from the asset alone: `zm_transit` + `zclassic` + `transit` is
  `TRANZIT`, `zstandard` + `transit` is `BUS DEPOT`, and `zstandard` with `town`,
  `farm` or `diner` is `TOWN`, `FARM` or `DINER`. Any other combination falls
  back to the pre-identity asset display (uppercase, `zm_` removed, underscores
  as spaces); no zone is guessed. The panel list and the choice header both call
  `map_label(key, asset)`.
- `_savequit_input.gsc` — the single button-to-event table (`bindings()`) plus
  press/repeat/debounce (`step()`), driven by a frame counter so it does not
  depend on an unpaused game clock. `state(rows, down)` seeds the debounce with
  the buttons already held when the panel opens, so a held `use` cannot confirm
  an intent on its own.
- `_savequit_hud.gsc` — engine adapter only: `newclienthudelem` pool, texts,
  colours, button polling and the 20 Hz think loop. Element names and calls are
  copied from PC stock scripts; there is no PrintLine.

The list uses one composed text element per visible save (map label truncated to
16 characters, round, UTC timestamp, `SAVED` committed status), left anchored at
`x = 40` in the 640x480 HUD space. Scale 1.1 leaves more horizontal space than
the old three-cell layout; actual glyph width/readability still needs capture.
The footer ends at y = 212. The status element combines scroll range, error or
empty-list text; choice combines its status and both prompts into one footer.
No headers or transparent spare choice rows are allocated.

The hard panel budget is **12 list / 6 choice** in the default category:
list = backdrop + title + status + 2 prompts + min(rows, 7), choice = backdrop +
title + status/prompts + min(rows, 3). Empty lists allocate 5, empty choices 3.
Rows are resized on index replacement; complete destruction covers the current
pool. Offline tests execute the renderer with HUD mocks and count allocations.
Android `HudElem_UpdateClient` (`0xa2b7b4`, checks `0xa2b930..978`) copies only
**31 elements per category per client**, shared with stock/global HUD. The stock
occupancy N is unknown, so 12 deliberately leaves 19 places but does not prove
N + 12 <= 31. Only in-game inventory can establish the actual margin. Evidence:
`research/panel.md` (part B) and `research/evidence/guest-panel-engine.asm`.

Nothing hides the stock gameplay
HUD, so the panel must outrank it: observed stock sorts in the local
decompilation are `-3..-1` (`_hud_util.gsc:490/545` backdrop, `506` bar, `464/525`
frame), `0` (`_zm_gametype.gsc:950` fade-to-black), `1` (`_zm_utility.gsc:329`
`create_simple_hud`, `_zm_gametype.gsc:733/1162` team icons), `2`
(`_zm_timer.gsc:31` chrono, `_zm_laststand.gsc:1256` get-up bar), `3`
(`_zm_timer.gsc:39` chrono glass), `20` (`_zm_sidequests.gsc:711` stage text),
`21`, `50` (`_hud.gsc:109`), `100`
(`_zm.gsc:4784` game-over background) and `1001` for the transient match-start
banner (`_hostmigration.gsc:232/239`, `_hud_message.gsc:1229`) that can coincide
with the map-start choice. The panel therefore uses `sort = 1002` for the
full-screen `black` backdrop (shape from `_zm_gametype.gsc:946/950`), `1003` for
body text and `1004` for the status lines, `1005` for the boundary notice and
`1006` for the phase banner ("SAVING…"/"LOADING…"); two elements at the same
sort have no defined order, so layers never share one.
Map labels are truncated to 16
characters (`...` suffix) because modded map names are in scope and a
64-character asset would exceed the composed row's width. The shared status drops its alpha when
empty, so an empty caption does not retain the previous text.

```c
ok = scripts\zm\_savequit_hud::open_list( player, ::on_select, ::on_close );
ok = scripts\zm\_savequit_hud::open_choice( player, entries, ::on_select, ::on_close );
scripts\zm\_savequit_hud::close( player );
is_open = scripts\zm\_savequit_hud::is_open( player );
```

`on_select(player, map, generation)` fires for a list row after its persisted
generation has been rechecked; `on_select(player, key)` fires for a choice entry;
`on_close(player)` fires on back **and when the loop ends undecided** (the player
died, or a consultation list reached `between_round_over`). Both callbacks run
after the panel has destroyed its own HUD elements, so
the caller owns the next screen. Callbacks may be `undefined`, but then
confirmation is a no-op. Choice entries are structs with `key` and `label`; the
panel does not know what the intents mean.

The panel **does not consume game input**. Its four polling methods read the
player's action state; the same `use`/`frag`/action-slot presses therefore still
reach the game underneath (weapon swap, reload, interaction) while the panel is
open. The integration must freeze the player's controls before or at `open_*`
and restore them in `on_close`, which is now also the restore point on death.
The panel does not know how the freeze is implemented (a client dvar, an input
lock, a script flag) and must not be given one: it only guarantees that
`on_close` runs on back, on a replacing panel and on an undecided exit. The E3
run must show that the panel's polling still works while those controls are
frozen.

The panel never pauses, never sets a match flag and never touches the native
pause menu. It opens only where a live player and the gameplay HUD exist; the
pre-host frontend has no GSC/player/input/render bridge (SPEC §3.1) and is out of
scope. Cleanup runs when the loop ends: on confirm, on back, on death, and when
a callback replaces the panel. A list-only boundary watcher closes through the
same path, increments the session token and invokes `on_close` once. Choice
has no boundary watcher and survives its opening boundary. A stale watcher or
queued input cannot close/release another session. A death exit leaves the panel open, so the old
loop destroys its HUD and then calls `on_close` itself (guarded by the session
token so a replacing panel is never disturbed). Every event of a think tick is
re-checked against `is_open` and the session token before it is handled: a
callback that closes the panel or opens another one stops the old loop instead
of letting a queued event act on a model it no longer owns.

**Input caveat.** `bindings()` in `_savequit_input.gsc` is the single source for
the button-to-event mapping; it is not repeated here on purpose (the prose and
the code drifted apart twice). Today it binds `aim` = up, `attack` = down, `use`
and `melee` = confirm, `frag` = back, with press edge, 8-tick delay and 3-tick
repeat on a frame counter so a paused clock cannot freeze the debounce.

Every one of those five resolves to a real `*buttonpressed` read registered on
**both** builds, and `tools/lib/hud_lint.py` now enforces the whole surface
instead of only registration:

- no mod file may call `buttonpressed` — hard-wired to `0` (guest `0xa15b3c`,
  PC `0x857ff0`) — the three shared stubs (`getnormalizedmovement`,
  `getnormalizedcameramovement`, `getcontrollertype`; guest `0x3941cc`, PC
  `0xa30d90`) or one of the five `press*` writers that inject bot input;
- each mapped name must be one of the 16 real reads, derived from the two
  inventories (`research/evidence/{guest,pc}-builtins.json`) so the count is
  checked, not trusted;
- the table is one bit per button, its event vocabulary equals
  `_savequit_panel::action()`'s, and all four events stay reachable.

What that does **not** establish is which physical control each name is on the
port, and whether `attack`/`frag` can be pressed at all: E3 on PC
(`research/input-and-quit.md` (part B)) observed edges only for `use` (`+activate`/E),
`melee` (Q) and `aim` (right mouse), and no Android input run exists yet
(`notes/STATUS.md`). The mapping is therefore a design decision over a proven
surface, not a measurement; replacing `bindings()` with a measured one changes
nothing else, and the model, the HUD and the tests stay as they are. There is no
mouse path, and the footer prints action names (`UP`, `DOWN`, `USE`, `FRAG`), not
the localized glyphs the stock HUD uses.

**Storage read.** `_savequit_store::raw` reads every key with `getdvar`. That
name has no conventional guest table row, but it is not a missing function: the
guest VM dispatches `getdvar` as opcode `OP_GetDvar` (guest `0x57c8ac`, helper
`Scr_GetDvar 0x4cfb50`) and resolves a missing dvar to the empty string
(`research/panel.md` (part B), "getdvar: present as VM opcode"). The
Android read-through is still an in-game check, not an offline guarantee.

## Pool and publication

There are 16 slots, each with `_id`, `_gen`, `_meta`, and `_c0` through `_c15`:
304 names total. Two banks of 8 chunks hold up to 2,048 payload bytes each.
Each raw 256-byte slice becomes `[generation, hex]`, then unpadded URL-safe
base64. All stored values are capped at 1,024 characters before writing.

Generation/chunk checks and SHA-256 reject mixed, incomplete, incompatible or
corrupt saves. Inactive chunks, identity and bank-indexed metadata precede the
publication marker. Pending saves reserve a slot and preserve an existing
committed marker. Allocation repairs a full pool, then replaces the oldest
committed publication order (slot number breaks ties). Each write publishes a
logical counter greater than all retained committed/pending markers, so process
uptime resets do not affect listing or eviction. Old v1 markers without this
counter remain readable and rank before new writes, ordered by their old
timestamps. The payload timestamp remains informational uptime. Counter overflow
refuses the write. See [clock evidence](../research/storage.md#part-f-restart-stable-save-ordering).
Pending-only slots stay reserved.
All writers must be serialized; `plan`/`apply` contain no waits or threads.

For an existing identity, a committed update writes the other bank and publishes
its marker last. An interruption between assignments leaves the previous
committed payload readable and complete until the new marker is published.
When a full pool reuses a slot for a different identity, the oldest committed
generation is deliberately evicted: its tombstone is written before the new
chunks, so an interruption can leave that slot empty. The evicted save is not
guaranteed to survive; the reader must never accept a mixture of the two saves.
Other valid slots remain intact. Full-pool allocation can also repair metadata
or bury an unreadable slot before the replacement plan is applied. The offline
GSC harness exercises every write cut for both publication cases.

These guarantees cover interruptions **between key assignments**. They do not
make whole-config rewrites atomic or acknowledge durable disk flush. See
[storage evidence and remaining experiments](../research/storage.md#part-b-gsc-storage-core-offline-implementation-evidence).

## Generic switch power

`_savequit_power.gsc` supplies a default capability without a registry row.
Capture prefers the selected adapter's `capture_power`; otherwise it writes
`{"model":"generic.switch","version":1,"data":{"state":"on"}}`, with
`off` and `unknown` as the other states. The power schema remains an opaque
versioned envelope under v6; extension envelopes keep their own interpretation.
Generic reads are guarded by `isdefined(level.flag) && isdefined(level.flag["power_on"])`,
then read `level.flag["power_on"]`. `level flag_exists(...)` is **not portable**:
the Android guest has no such method row and `tools/test_mod_builtins.py` rejects
it (commit 12ebe21) — do not reintroduce it. Absence is unknown, never off, and
never causes flag initialization. Live capture wins over retained power. Only
`wonder_quest` uses core-only unobserved retention.

An adapter that deliberately captures an envelope with no power state, or
empties it during planning (Nuketown, Die Rise, TranZit survival), therefore
reports `power-unobserved:<asset>` on resume: accurate, mutates nothing, and no
generic switch is applied. Die Rise is the second case: its capture stores a
`highrise.player` envelope and `player_plan` replaces it with an empty object
before generic planning.

Restore prefers `restore_power` or a nonempty extension power plan. Otherwise,
saved ON plus a declared, currently OFF flag calls the shared
`turn_power_on_and_open_doors()` once before doors/debris. Already ON calls
nothing (including the Pentagon startup case). Saved OFF never turns a map off;
unknown or missing flags produce `power-unobserved:<asset>` without action.
Foreign envelopes are omitted by name, never reinterpreted as a switch.
The ON call reports both `power-generic-flag:<asset>` (best-effort capability)
and `power-visual-not-replayed:<asset>` (no map-specific source/animation replay),
without claiming a complete power restore. The flag is read back right after
the stock call: if `level.flag["power_on"]` is still off, the first marker is
replaced by `power-flag-readback-failed:<asset>`. No forced lever rotation, sparks,
sound, trigger notification or timed visual fallback is installed. State-based
stock flag listeners may run their own sequence; completed handlers do not restart.

An extension that plans its own power without `restore_power` leaves its
mutation in `plan.extension_power` (a function taking the plan); the core power
slot (`_savequit_power::apply`, same point of the dependency order on both world
routes) runs it once instead of the generic switch. `switch_on(plan)` is the
generic ON with its readback, callable by such an extension as a fallback.

TranZit/Trapu buildable switches, Shangri-La's two stages and Origins generators
require extensions; asset names never opt them into the generic switch model.
The Origins one is the `zm_tomb generators` section below.
Die Rise and Factory have trigger-only handlers: generic flag replay cannot
replay their lever or full handler. The existing Die Rise player-only extension
keeps its own profile and named omissions pending its power extension work.
Nuketown deliberately owns an empty power envelope; TranZit keeps its provider.
Evidence: [source feasibility](../research/power.md#part-c-generic-power-and-switch-visuals-source-feasibility).
Offline tests execute the real GSC through `tools/test_roundtrip`; they do not
establish PC or Android runtime acceptance. Build with
`timeout 600 tools/build_mod.sh --compile-gsc`; deployment remains a separate,
explicitly planned game test using the deployment instructions in this document.

## TranZit power replay

The map adapter reconstructs the powerswitch through stock piece pickup,
placement and build functions before replaying dependent world effects. A
`built_off` save stays off on a fresh map; `built_on` then triggers the stock
power event (about 30 seconds). Missing prerequisites refuse before mutation;
a failed attempted craft/switch exits with the round gate held. Other craftables
keep their existing unsupported warnings. The opaque power schema is unchanged.
Build with `tools/build_mod.sh --compile-gsc`; use the deployment instructions
above only for a planned test. Offline proof and the pending PC/Android runtime
recipe: [power.md](../research/power.md#part-b-tranzit-power-replay).

## zm_ccube_u_waw power: `ccube.power` v1 (offline only)

Custom map (WaW conversion), registry row `zm_ccube_u_waw / zclassic / default`
(the tuple of the 2026-11-10 device save). Its power is a private three-part
build (panel, handle, wire) plus a lever, which sets the WaW flag
`electricity_on`; the map's own bridge then sets `power_on`. The generic switch
only set `power_on` and left the build fresh. Design and map evidence:
[power.md](../research/power.md#part-a-generic-power-replay-why-zm_ccube_u_waw-came-back-unbuilt-and-what-to-save) (Q2-Q4).

`_savequit_ccube.gsc` is the core adapter with two hooks: `capture_power`
(`_savequit_ccube_power::capture`) and `plan_world`, which keeps the core-only
payload policy (`_savequit_generic::plan_payloads`) and owns power only.
Validation, capture, restore, rollback and position retention are the core's.
`_savequit_ccube_format.gsc` is the one declaration of the payload:

    {"model":"ccube.power","version":1,"data":{"counter":0..3,
     "parts":{"panel"|"handle"|"wire":"floor"|"carried"|"placed"},
     "switch":"locked"|"ready"|"pulled","lever":[x,y,z],"cage":<n>,
     "arm":"locked"|"open"|"taken","electricity_on":0|1,"power_on":0|1}}

A build the capture cannot observe (no `level.power_build`, no `handle_build`,
no declared flags) is written as `generic.switch` instead, and so is every save
written before this extension: both resume through the generic switch, as before.

`_savequit_ccube_power::classify` is the one replay decision:

- `fresh` (nothing built, lever locked): nothing to do.
- `complete` (3 placed, lever pulled, cage gone, arm open, both flags on):
  after a read-only preflight, the end state of `build_part`/`power_ready` is
  put back without a trigger event or a player (pick triggers and pieces
  deleted, placed models shown, `level.power_build = 3`, switch deleted, lever
  at its saved origin, cages deleted, arm trigger re-enabled with stock
  `enable_trigger`), then `flag_set("electricity_on")` so the map's bridge
  sets `power_on` in its native order. A bounded readback (2 s) names any
  miss as `ccube-power-readback-failed:<field>`; success reports `power`.
- the arm already taken: `ccube-ironman-unobserved`, nothing mutated.
- anything else (a part carried or partly built, built but not pulled, the
  template switch, any impossible mix): `ccube-power-partial:<field>`, nothing
  mutated, where `<field>` is the first guard that failed. With the lever
  pulled: `counter` (not 3), `parts` (not all placed), `cage` (left),
  `flags` (`electricity_on` or `power_on` off), `arm` (locked). Otherwise:
  `counter` (not 0), `parts` (not all on the floor), `switch` (not locked),
  `cage` (none left), `arm` (not locked), `flags` (either on). The full
  observation goes to the journal (`ccube: power partial (<field>): ...`).
  One guard per line, one isolated case per guard; removing any guard alone
  turns its case into a replay, a silent fresh or another name, and a test
  fails.

The preflight waits up to 5 s for the map's listeners (every place trigger and
the arm trigger disabled by `lets_build`), then checks the fresh build is in
place, the switch locked, the live lever within 16 units of the saved one and
both flags off. A failure is `ccube-power-not-ready:<reason>` (`listeners`,
`counter`, `part <name>`, `switch`, `lever`, `flags`, `power-on`): the build is
left untouched and the saved ON falls back to the generic switch, so the
functional flag is never lost. Offline proof: `tools/lib/ccube_power_tests.py`
(each refusal is also removed by mutation and its case must notice). Not yet
seen in game: the replayed build on screen (parts shown, lever down, cage gone),
the arm trigger usable, perks/Pack-a-Punch powered, and after a partial refusal
the build still completable by hand (parts pickable, lever usable).

## zm_tomb generators: tomb.world v1 (offline only)

Origins, solo classic mode (`zm_tomb`), registry rows `tomb / zm_tomb /
zclassic / *`: every location of the classic mode selects the extension. The
payload and refusal contract is not restated here: [SPEC §5.4](../docs/SPEC-v1.md)
holds `tomb.world` v1 in the power envelope and
[tomb.md](../research/tomb.md#part-c-origins-zm_tomb-capture-and-replay-design-for-the-six-generators-and-the-staffs) the design
and stock evidence (device status: research/RECON.md, "Origins generators
implemented").

`_savequit_tomb_format.gsc` is the one declaration of the payload. The adapter
`_savequit_tomb.gsc` adds `capture_power` (the six-zone registry, refused by
name) and `plan_world` (the restore refusals, decided before the first
mutation), and `_savequit_tomb_power.gsc` provides the `restore_power` slotted
into `plan.extension_power`: the generic switch capability never runs on
Origins and no stock ON primitive is called. The replay resolves the one stock
`set_player_controlled_area` transition with `getfunction` and calls it per
saved generator, then a bounded readback names the first miss as
`origins: tomb-replay-readback:<pap or zone name>`; a readback miss is
terminal, like Die Rise and TranZit (gate held, level exited).

Capture refusals R1-R10, each named `origins: <label>` before any mutation:
`tomb-capture-in-progress`, `tomb-recapture-in-progress`,
`tomb-generator-midstate:<name>`, `tomb-zones-unreadable` (the registry is
anything but exactly the six known zones: missing, five keys, an extra or an
unknown name, unreadable flag tables), `tomb-pap-in-use`, `tomb-mechz-alive`,
`tomb-mechz-pending`, `tomb-staff-progress:<element>`,
`tomb-gramophone-progress`, `tomb-ee-progress`. Restore refuses
`tomb-save-predates-generators` (a v6-v8 save without the payload, R11),
`tomb-staff-progress:<element>` (a staff in the saved loadout) and
`tomb-replay-world-not-fresh:<detail>` (the fresh map is not the checkpoint
the replay expects: zones, init, an event, a per-zone detail or the stock
transition). The staff lane stays at S1: pristine staffs are the only payload.
Named residuals, never silently dropped: `tomb-recapture-schedule-reset` (from
round 10 with four or more held generators) and `tomb-mechz-schedule-reset`
(from round 8) — the stock restarts those thread-local schedules on a fresh
map — and `map-private-state-unobserved:zm_tomb` for everything else the map
keeps.

Offline proof: `tools/lib/tomb_tests.py` runs the real sources through the
offline runner (`tools/test_roundtrip`): twelve generator round-trips, every
refusal reachable and naming itself, one mutant per guard each shown to bite.
It does not establish device acceptance: experiments E1 and E2 of the design
remain to be run. Build with `timeout 600 tools/build_mod.sh --compile-gsc`.

## zm_prison: afterlife, perk power, craftables and quest part (schema v9, prison.world v2, offline only)

Mob of the Dead, solo classic mode (`zm_prison`), registry row `prison /
zm_prison / zclassic / prison` (one row, location measured at
`zm_prison.gsc:78-79`). The contract (the `afterlife` row, the `prison.world`
v2 `{perk, craft, quest}` power payload, every refusal and named omission) is
[SPEC §5.5](../docs/SPEC-v1.md); the afterlife design and stock evidence are
[prison.md](../research/prison.md#part-a-mob-of-the-dead-afterlife-state-refusal-in-the-ghost-phase-perk-power), the quest part's
[prison.md](../research/prison.md#part-c-mob-of-the-dead-quest-special-gates-flight-and-transport-at-the-inter-round-boundary).

- A ghost is never saved. `_savequit_prison_afterlife::capture_refusal` (C9,
  then G) runs from the core capture before any row is read, on any level with
  `level.zombiemode_using_afterlife`, so the generic path cannot write the old
  ghost save either; the same predicate keeps the inter-round prompt disarmed
  (`_savequit_main::sq_player_in_afterlife`) and the refused boundary shows
  `ROUND N NOT SAVED: IN AFTERLIFE`. Every capture refusal of the design
  extends that notice with its own sentence (`_savequit_prison_format::sentence`).
- `_savequit_prison.gsc` is the one Mob adapter: `capture_refusal` (C5, then
  C7, C8, C10 from `_savequit_prison_machines.gsc`, then the quest refusals
  of `_savequit_prison_quest.gsc`), `capture_power` (`perk`, then the craft
  capture, then the quest part, into `prison.world` v2), `validate` (awaits the
  craftables), `plan_world` (V2, V3, V1, V5, #11, the envelope, V6, the craft
  refusals, the quest refusals, every omission before the first mutation) and
  the two core hooks it installs: `plan.extension_power` (the one power slot:
  the box replay, readback T-M named through `plan.extension_failure`, then
  the craft replay, then the quest replay; the first failure stops the slot) and
  `plan.extension_resync` (after the core's last `restore_solo_counters`:
  `player_lives` clientfield, drain counters, readback T-L).
- `_savequit_prison_format.gsc` is the one declaration of the `afterlife` row,
  the `perk` and `quest` parts, the labels and HUD sentences;
  `_savequit_prison_world.gsc` the one declaration of the envelope.

Offline proof: `tools/lib/prison_afterlife_tests.py` (68 tests in
`tools/test_roundtrip`, every Mob world combined with the craftables fixture)
and `python3 tools/prison_afterlife_mutants.py`, which applies each guard
mutant to `mod/` in place and prints the red tests (43 mutants including the
pre-port model and slot order, 0 survivors). Because it rewrites `mod/`, it
refuses to run without `SQ_OFFLINE_MUTATION=1`: run it in a scratch copy of
the repo (same for `tools/emulated_perks_mutants.py`).
Device measurements 1-4 of the design §11 are still open, as is the load of
`sq_maps.gsc` (141 211 bytes compiled) on the phone.

### Craftables layer files

Designs: [buildables.md](../research/buildables.md#part-c-craftables-on-mob-of-the-dead-and-origins-one-shared-layer-one-table-of-rows) (one layer,
one table) and [prison.md](../research/prison.md#part-b-mob-of-the-dead-capture-and-replay-of-the-craftables-pieces-shared-inventory-crafted-tables) (the
Mob hooks).

| File | Concern |
|---|---|
| `_savequit_craft_rows.gsc` | the table: one header per map, one row per craftable (Mob only; Origins rows come with the S2 card) |
| `_savequit_craft_format.gsc` | the one declaration of the `craft` object (build, strict parse) |
| `_savequit_craft.gsc` | live readers, capture rules 1-4, readiness, the plan (refusals #5-#10 before mutation, named omissions) |
| `_savequit_craft_replay.gsc` | gates, guarded take, R0 crafts then holds, completion tail, serve-loop grant, terminal readback |
| `_savequit_prison_craft.gsc` | Mob hooks: key doors, plane away, fuel before reset, final quest, implications, Mob readback |
| `_savequit_prison_world.gsc` | the `prison.world` envelope: writes v2 `data` = `{perk, craft, quest}`, reads v1 `{perk, craft}` and the pre-merge `{craft}` |

All seven files ship in `sq_maps` (no script slot added). No `_zm_craftables::`
or `zm_alcatraz_*` qualified reference exists in `mod/`: every stock entry is a
`getfunction` reached only after the map key matched the Mob header
(`craft_no_static_craftables_ref`). The four qualified core references the
replay uses (`unregister_unitrigger`, `run_visibility_function_for_all_triggers`,
`equipment_buy`, `getstruct`) are declared in `tools/lib/mod_stock_refs.tsv`.

Refusals, one label per case, each decided before the first mutation:
capture `craft-unobservable:zm_prison` (registry not the table, a key door
struct or the quest iteration missing), `craft-not-shared:<craftable>.<piece>`
(a row piece the stock does not share, or a row piece carried as a personal
piece), `craft-crafting:<craftable>` (a 3 s hold in progress, any lane),
`craft-incoherent:<craftable>` (letters, ledger, tables or Mob implications
disagree), `prison-plane-away`, `prison-fuel-before-reset`,
`prison-final-quest`; restore `craft-bad-shape:<rule>`,
`craft-world-not-ready` (10 s readiness), `craft-live-mismatch:<detail>`,
`craft-live-not-fresh:<detail>`, `craft-entry-unresolved:<fn>`,
`craft-callback-unknown:<craftable>.<piece>`,
`craft-save-predates-craftables` (v6-v8 Mob saves and any `prison.world`
without `craft`). After the first mutation a miss is terminal:
`prison: craft-readback:<detail>` (gate held, level exited).

Named omission deferred: `prison:brutus-lock:<table>` (a Brutus-locked
craftable table at capture, PC §5.2) is not emitted yet. The capture-note
channel (`capture_notes`, `wonder_quest` flags row) is now in the same
adapter; the table note is notes/BACKLOG.md work. Until then a locked table
restores unlocked and unnamed (SPEC §5.5).

Offline proof: `tools/lib/craft_tests.py` (32 tests in `tools/test_roundtrip`)
on `tools/lib/craftables_stock_fixture.js`, which executes the extracted stock
`_zm_craftables.gsc` and `zm_alcatraz_craftables.gsc` bodies. 36 mutants, one
per guard (the trip reward, the step 9 readback common and Mob, every
unknown-state refusal, the named omissions, the envelope version), each shown
red (research/evidence/craft-layer/mutants.txt). Not
device acceptance: research/buildables.md §C.9 lists the experiments.

### Quest part files

Design: [prison.md](../research/prison.md#part-c-mob-of-the-dead-quest-special-gates-flight-and-transport-at-the-inter-round-boundary) (§4 the savable /
not savable table, §6 what Mob still does not save).

| File | Concern |
|---|---|
| `_savequit_prison_quest.gsc` | the part: generator overload and soul catchers (read, capture refusals, plan, replay, readback); orders the gondola and Brutus files |
| `_savequit_prison_transport.gsc` | the gondola: power through the roof box only, docks named |
| `_savequit_prison_brutus.gsc` | the Brutus round schedule and health scaling ints; a live Brutus refuses the capture |

All three ship in `sq_maps`; no `getfunction`, no qualified Mob reference.
Capture `refuse:prison-quest-unobservable`, `refuse:prison-brutus-alive`,
`refuse:prison-quest-in-motion`; restore `refuse:prison-quest-bad-shape`,
`refuse:prison-quest-live-not-fresh`; terminal `restore: prison quest
readback (<detail>)`. Offline proof: `tools/lib/prison_quest_tests.py`
(`QuestMutationTests` holds the guard mutants). Not device acceptance:
research/prison.md §C.8 lists the experiments.

## Inter-round save window

The boundary no longer writes by itself. `sq_watch_round_prompt()` arms a fifteen
second window (`_savequit_main::sq_boundary_prompt_arm()`); the 50 ms entry loop
ticks it (`sq_boundary_prompt_tick()`) and the phase banner shows
`AIM + MELEE TO SAVE` (kind `prompt`, orange, deadline in game time). A held aim
plus a melee rising edge runs the unchanged write path: `SAVING…` banner, one
frame, capture, write, flush, notice, arm the entry. The capture happens at the
confirmation; the state holds no zombie. The PC stock round counter increments
after `end_of_round` (`_zm.gsc:3477,3508`), so an immediate gesture can capture
the pre-increment round. Its gameplay effect remains unverified on PC and Android.

The initialized round gate refreshes the launch tuple before opening the startup
choice, then `map_start()` refreshes it again after the stock wait callback.
This replaces a tuple cached while the previous launch's UI dvars were still
visible. Slot selection and payload comparison use the refreshed identity.
The gate scans save availability once per resolved tuple and caches the result;
`active()` and prompt arming never scan slots, markers or metadata. A successful
write sets that cache to present; a successful game-over deletion clears it.
Before availability is resolved, an unanswered intent remains inert.
See [launch/prompt cache evidence](../research/restore.md#part-d-initialized-launch-identity-and-inter-round-prompt-cache).

Nothing else writes: expiry, a death (`isalive` false), a down
(`player.laststand`, set at `_zm_laststand.gsc:172`, cleared at `:985`), an open
panel or `end_game` drop the window and arm nothing. Not saving is a legitimate
round, so it is not an error and nothing is logged. A melee already held when
the window opens is not an edge, and a new boundary replaces a live window. No
`wait` is added to the round driver: `end_of_round` is only a
notification, so the spawning round keeps running.

**Diagnostic exception, deliberate:** `sq_skip_write=1` and `sq_diag_keys=-1`
runs keep the eager boundary (`sq_boundary_auto()` in `main.gsc`). Those probes
measure the boundary write itself, so an opt-in window would make them depend on
a gesture. The invitation is untested against those probes on device.

## Boundary notice

An active inter-round save publishes its committed marker, requests a platform
flush where available, then waits `save_hold_ms()` (ten seconds of game time,
the same window as the `SAVING…` banner) before showing the green
`ROUND N SAVED` for 2.5 seconds. This bounded window is not a disk
acknowledgement.
Capture/publication refusal shows `ROUND N NOT SAVED` immediately and retains
failure details in `level.sq_error` and the existing trace; a capture that fails
without a diagnostic reports `capture failed: unspecified` rather than echoing
an earlier seam's message. No controls are taken. The line has its own sort
(1005) and is dropped while the Saved Games panel is open, so it never covers
the save list; it returns on the next poll if its window is still live.

### Phase banner

Both phases the engine freezes get a line of their own: `SAVING…` from just
before the write until `save_hold_ms()` (ten seconds of game time) after it
returns, and `LOADING…` from the moment the startup panel closes (or, for a
resume decided before the gate, from the gate itself) until the round gate
returns. The save line is raised one frame (`wait 0.1` in `main.gsc`) before
the write starts, so it is drawn before the engine freezes. The element is
drawn at the call site, not by a loop, because a frozen engine keeps drawing
its last frame while a script loop stops updating; the 50 ms entry poll only
decides when it changes.

`LOADING…` ends on `level.sq_map_start_complete`, set right after
`map_start()` returned, in the frame where stock gives the controls back. It
turns into the green `LOADED` for two seconds, except after a resume the gate
did not restore, where it goes without `LOADED`. No button press ends it (the
confirming press is still down when the line appears, and buttons stay
readable while frozen). Without a gate exit, it is cleared after
`loading_bound_ms()` (60 s) without ever saying `LOADED`. `SAVING…` is followed
by the green `ROUND N SAVED` notice, delayed by the same `save_hold_ms()` so it
arrives after the write and the stall that follows it. Neither line is drawn
while the panel is open, and `end_game` drops the line for the rest of the
level. Decisions: `_savequit_status.gsc`; design and evidence:
`research/hud.md` (part B).

The same element carries the invulnerability indicator: a second line
`(invincible)` under the phase, or `INVINCIBLE` alone (light blue) when no
phase is live. The engine state is not readable on either build (no getter, no
field; `isgodmode` is a release stub), so nothing can observe it: the mention is
either made true by the mod or proved by the audit of every stock
`disableinvulnerability` call, map by map
([hud.md](../research/hud.md) §C.3,
). The rule is read once at the gate
(`_savequit_main::sq_claim_rule_init`, `_savequit_status::claim_rule`):

- **Enforcer, every window, every audited map.** While a mod window is open
  (below), the 50 ms entry tick re-asserts `enableinvulnerability`, player
  frozen or moving (the maintainer's decision, 2026-11-11), and the mention is true by
  construction (at most one tick late after a stock disable). It stops only at
  the window's bounded end, where the protection is removed unless the other
  window is still open, or unless a stock sequence holds the player (below).
- **MENTION VRAIE** (`zm_transit`, `zm_nuked`, `zm_pentagon`, `zm_prototype`,
  `zm_asylum`, `zm_sumpf`, `zm_factory`, `zm_theater`) and **MENTION FAUSSE**
  (`zm_buried`, `zm_prison`, `zm_tomb`, `zm_moon`, `zm_temple`,
  `zm_cosmodrome`, where a stock path removes the protection with the player
  standing): the whole window is claimed. The enforcer gives back what such a
  path removed (afterlife entry, plane, robot head, time bomb, pad, lander)
  until the window ends; that is the accepted cost of the maintainer's decision.
- **Silent** (`zm_highrise`, `zm_coast`, custom and unknown maps, any gametype
  but `zclassic`/`zstandard`): never claimed, the enforcer still protects.

The window (`_savequit_status::windows_open`, read by the enforcer and by the
claim with the same clock) covers the mod's visible phases, each with a bounded
margin of `window_margin_ms()` (2 s):

- **Gate (S1).** From the gate's entry, through LOADING, to its bound counted
  from the gate return (`load_window_end`): 20 s after a resume (a restore onto
  the TranZit sleepers must not kill a player who cannot move yet); LOADED
  (2 s) plus the margin otherwise, a NEW GAME or a game without a save
  included.
- **Save (S3).** From `SAVING…` to the end of the `ROUND N SAVED` notice plus
  the margin, counted from the write's return (`save_window_end`): 10 s of
  SAVING, 2.5 s of notice, 2 s, so 14.5 s; a refused save, 12 s. A save inside
  the resume tail opens its own window and outlasts it instead of being cut
  mid-SAVING.

Each bound is tested on both sides (held one 50 ms tick before, gone at it)
through the real seams (`tools/lib/hud_status_tests.py`). Without an open
window nothing is enforced or claimed.

**The bound yields to a stock sequence** (`_savequit_stock_yield.gsc`,
[resume.md](../research/resume.md) §E.3.3,
the maintainer's decisions of 2026-11-11). A window that reaches its bound while a tight
per-map predicate is true does not disable: its end moves one step (100 ms)
ahead, re-checked every tick, never past the original bound + 15 s. The
enforcer and the claim read the same `windows_open`, so both follow the slide.

| Map | Predicate (player `p`) | Tail after it drops |
|---|---|---|
| `zm_buried` | `level.flag["time_bomb_restore_active"] && !level.flag["time_bomb_restore_done"]` | 2.1 s |
| `zm_prison` | `isdefined(p.afterlife_revived)`, or `p.on_a_plane == 1 && p.afterlife != 1` | none |
| `zm_tomb` | `p.giant_robot_transition == 1` | none |
| `zm_highrise` | `isdefined(p.ignore_insta_kill)` | none |
| `zm_temple` | `p.is_on_minecart == 1` (1.5 s tail), or `p.flushed == 1` | 1.5 s / none |
| `zm_cosmodrome` | `p.lander == 1` | none |

Moon has no guard (its stock protection lasts zero frames), nor has any other
map. Still overridden at the bound, by decision: the Mob afterlife fake-death
sub-phase and the electric chair (no field brackets them), spans longer than
the cap, custom maps (`notes/BACKLOG.md`). Tests: `tools/lib/stock_yield_tests.py`.

A death or a last stand inside a window withdraws the mention until the next
window opens. The open panel hides it (it comes back once the panel closes);
`end_game` drops it for good. It may under-report; it never claims a state the
mod has neither enforced nor proved.

Previous-bank recovery requires a complete readable bank to survive the config
rewrite. Truncation can lose both banks; neither immediate quit safety nor loss
limited to one round is guaranteed. The first save has no previous snapshot. The
PC and Android screenshot, close/restart and restore acceptance remains open; see
[storage.md](../research/storage.md#part-e-save-confirmation-bounded-publication-notice).

## Quick Revive (schema v3)

The save records current solo lives, granted quota and the optional free-grant
value independently. Restore uses stock perk/trigger exhaustion paths and then
reasserts the saved counters, including after world/power replay. Saves v1/v2
still decode and list, but resume is refused with an explicit missing-history
message: those saves cannot supply a trustworthy Quick Revive allowance.
No allowance is inferred from downs, perks or revive statistics. Undefined
values remain null, including the distinction between absent and defined-zero
free grants. See [v3 evidence and runtime checks](../research/quick-revive.md#part-a-quick-revive-restore-schema-v3).
Offline checks and compilation do not prove machine FX or Android acceptance.

### Launch identity storage

New saves use a length-prefixed asset, UI mode and location as their slot key.
The 16 slots share a publication clock: the oldest order is evicted first,
with timestamp and physical slot as deterministic tie breakers. Legacy
map-only saves remain listed and inspectable but are not automatically migrated
or selected for a v6 launch. Older schemas are refused for replay. The encoded
identity is limited to 64 ASCII characters including length prefixes and
separators; longer identities fail with `launch identity exceeds slot key
capacity` before any storage write. Survival-zone restoration has offline coverage only; see the device protocol below.


## Survival-zone replay (offline; device validation pending)

The cached launch identity selects `zstandard` Town, Farm, or Transit (Bus
Depot). The survival plan never reads or replays live power, bus or buildables.
It restores the player, round and resolvable doors/debris. Nonempty quest,
crafted, carried or deployed progression and unresolved doors/debris refuse
before mutation; v6 refuses Buried, Mob of the Dead and Origins.
The saved power envelope is ignored in survival. Character identity is reported
as unsupported. These guarantees have only been exercised in the offline GSC VM.

Android verification (orchestrator deployment only): start a solo Town run,
change points, weapons/ammunition, perks and equipment, open a door, then save
at a round boundary. Restart Town and resume its slot; compare those fields,
position and round. Check diagnostics for an absence of power replay or refusal.
Repeat with an unsupported saved progression fixture and confirm a named refusal
leaves the session and save intact without an exit to lobby. Repeat for Farm and
Bus Depot, and verify each excluded DLC map refuses before replay. Record device,
build, logs and results; no device acceptance is claimed yet.

## Die Rise player replay (offline only)

`_savequit_highrise.gsc` prepares the distinct `highrise.player` v1 profile,
player replay, preflight and named omissions. The launch tuple
`zm_highrise / zclassic / rooftop` is the stock PC x86 dispatch registration
(`zm_highrise_gamemodes.gsc:11-15`) and was then measured concordant on the
Android port on 2026-11-05 at map open and at the start of round 1
([measurement](../research/evidence/die-rise-android-launch-2026-11-05.md),
[raw dvars](../research/evidence/die-rise-android-launch-2026-11-05.cfg.txt)).
Those two instants are the whole measurement; later transitions such as
elevator floors are not covered. The adapter is selected by one row in
`_savequit_registry::entries()`, like TranZit and Nuketown: id `highrise`,
asset `zm_highrise`, mode `zclassic`, location `rooftop`, entry point
`_savequit_highrise::register`. Adding a map extension requires one registry
row; no changes to the main, integration or core dispatch are needed. Capture
and restore share one `profile()` declaration, and the offline test proves that
a capture written under the measured tuple is accepted by the load gate for the
same tuple. A legacy `highrise.player` save restores the player only: power,
buildables, elevators, machines and PaP are reported as named warnings with
user-facing sentences (machines, power, buildables, pap, quest state, escape
pod, elevator phase; doors and debris are named only when the save holds some).
Saves written by this version carry the `highrise.world` payload below, which
adds power and the perk machine layout.

### Die Rise world: power and machine layout (step 2 lot 1, offline only)

Design and stock evidence: [die-rise.md](../research/die-rise.md#part-c-die-rise-step-2-power-switch-elevators-and-machines).
The map-owned payload is declared once in `_savequit_highrise_format.gsc`:

```json
{"model": "highrise.world", "version": 1,
 "data": {"power": "off" | "on",
          "machines": {"<7 perk ids>": "<bldg1b|bldg1c|bldg1d|bldg3|bldg3b|bldg3c|bldg3d>"},
          "sliquifier": {"bought": false | true}}}
```

No coordinate, floor, timer or per-machine state is saved. The parser refuses a
missing, extra or duplicated id or key, a blue perk on a `bldg1*` elevator (or a
green one on `bldg3*`), an unknown key, a wrong version and any extra field.

- **Capture** (`_savequit_highrise_machines::read_linked`, at the boundary):
  for each of the seven perks, the unique anchor in `level.random_perk_structs`,
  its `script_parameters` key, the elevator body of that key, the machine
  `islinkedto` that body and the body's `perk_type`. Any break refuses the save
  with `die-rise: machine-layout-unreadable (<detail>)`. `sliquifier.bought`
  copies the stock `stub.bought`; a missing Sliquifier stub is refused
  (`die-rise: sliquifier-unreadable`).
- **Power** (`_savequit_highrise_power.gsc`): the extension declares
  `restore_power`, so the generic switch capability never runs on Die Rise. At
  resume, after the player is restored and verified, saved `on` with a fresh
  `off` map sends ONE argument-less `trigger` notify to `use_elec_switch`: the
  stock `electric_switch` thread does the lever, sounds, FX, lights and flag
  itself. A bounded readback then requires `power_on` and every vending
  trigger's powered item on. Saved `off` with a fresh `on` map is refused before
  mutation (`die-rise: power-on-unexpected`); saved `on` on a map already on
  sends nothing. A readback timeout after the notify is terminal (gate held,
  level exited), like TranZit.
- **Machine layout** (`_savequit_highrise_machines::apply_saved`, at custom
  `init()`, when the extension registers): if a **committed, replayable save of
  this exact launch identity** holds a valid `highrise.world`, the saved layout
  is put back in the pre-linkage window (machines spawned, not yet linked to
  their elevators) through the reusable `_savequit_anchor_layout.gsc` module:
  each moving machine, its use trigger and its bump trigger are moved to the
  saved anchor, then the anchor identities are permuted so the stock
  `random_elevator_perks` links each machine to the saved elevator. Quick
  Revive never moves. Without such a save nothing is touched and the stock draw
  stays random. A closed window (`perks_ready` already set), a refused plan or a
  Pack-a-Punch with a flag model leaves the draw untouched; the status is
  recorded in `level.sq_runtime.highrise_layout` and the diagnostic trace.
- **Resume check**: the fresh linked layout is compared with the saved one.
  Equal: `machines` is reported restored. Different (window closed): the resume
  continues with this match's draw and the warning `die-rise-machine-layout`.
  A save whose Quick Revive is not on this map's forced anchor is refused
  before mutation (`die-rise: forced-revive-moved`).
- **Exhausted solo Quick Revive**: after the third solo grant the stock
  unlinks and hides the Quick Revive machine. The capture still reads its
  elevator from the anchor and the linkage body (`_linked_ent`) the stock
  leaves on the machine, but only when `flag solo_revive` is raised and
  `level.solo_lives_given >= 3`. Any other unlinked machine is refused
  (`die-rise: machine-layout-unreadable`). No machine state is saved: the solo
  counters already carry it and the stock re-exhausts Quick Revive on resume.
- Benches, carried pieces, deployed items and quest state stay refused (lot 2),
  as do `sliquifier.bought = true` without a complete Sliquifier table.

**Accepted cost (owner decision, 2026-11-05):** the layout is applied
speculatively at `init()`, before the player chooses RESUME or NEW GAME. While a
Die Rise save exists for this identity, a **new game also inherits the saved
machine layout**. Deleting the save (game over, or replacing it) makes the next
draw random again.

**Open risk, to check in game before acceptance:** stock threads started
between machine spawn and linkage may remember an origin (`vending_trigger_think`,
the Pack-a-Punch rollers and timer, bump sounds, `turn_*_on`). They were not all
audited line by line. The in-game check must confirm that every moved machine
can be bought, that bump sounds come from the machine, and that the
Pack-a-Punch works. If that fails, the fallback is option (a) of the design:
replay the layout only for a launch-time resume.

### Die Rise limits (player-only profile)

The map's own stock socle is not player progression and is handled instead of
being refused:

- `specialty_fastmantle` is granted by the map with `setperk` at connect
  (`zm_highrise_classic.gsc:113`), after every respawn (`:126`, wired at
  `:32-33`), so `player getperks()` always reports it (`t6zm.exe`
  `PlayerCmd_SetPerk` `0x828740` / `PlayerCmd_GetPerks` `0x828900`, image base
  `0x400000`). `stock_perks()` declares it once: validation accepts it without a
  provider/HUD row or an elevator machine, and restore re-gives it with
  `setperk`, never `give_perk` (which would start a `perk_think` whose
  `<perk>_stop` notify removes a perk the player never bought).
- `specialty_gpsjammer` is not map socle: `survival_init` sets
  `level.use_female_animations` (`zm_highrise.gsc:52-58`) and the farmgirl
  character (`case 2`, `:1178-1186`) calls `set_player_is_female(1)`, which
  `setperk`s it (`_zm_utility.gsc:4679-4686`). Solo draws the character index at
  random (`:1231-1245`), so one match in four carries it. It is **character
  state**, declared once and shared by every map in
  `_savequit_schema::character_perks()`: capture drops it, sync never stops it,
  restore never grants it, and the perks readback ignores it on both sides.
  A male save resumed on a farmgirl draw therefore succeeds, and a farmgirl save
  resumed on a male draw invents nothing.
- `zm_highrise_classic.gsc:38` writes `level.buildables_built["pap"] = 1`
  unconditionally in the zclassic/rooftop main, and
  `_zm_buildables.gsc:1259,1342-1424` creates one `level.buildable_stubs` row per
  registered trigger (springpad, slipgun, keys, ekeys, sq_common —
  `zm_highrise_buildables.gsc:88-141`) in state `none` until a piece is built.
  Both are dropped at capture, not replayed.
- Melee `knife_zm` (`zm_highrise.gsc:667`) needs no special case: it is a
  registered melee id. The **spawn lethal** is `frag_grenade_zm`, declared and
  registered at `zm_highrise.gsc:787-788` together with the offhand identities
  `sticky_grenade_zm`, `cymbal_monkey_zm`, `emp_grenade_zm` and `claymore_zm`
  (`:789-792`). Since schema v7 they are saved and restored by the shared
  offhand row (see "Offhand" above); `takeallweapons()` clearing the offhand
  is proven on the PC binary and still to be measured on Android. `death_throe_zm`
  (`zm_highrise.gsc:759`) is the **fall-animation** grant, not the spawn lethal.
  `equip_springpad_zm` (`zm_highrise.gsc:797,985`) is a registered equipment id
  captured only when the player holds it.

A saved Die Rise state therefore carries empty `craftables` and empty
`buildables.tables` on a fresh map, and older payloads holding only that socle
still resume.

**The remaining limit is map progression, stage 4 ("Progression") of
[the staged design](../research/die-rise.md#part-b-die-rise-adapter-design).** As soon as the player
has built one piece (a springpad, the Sliquifier, the keys) or carries a piece,
or has deployed equipment, the boundary capture is refused fail-closed with
`die-rise: map progression is not restorable in this version`. On Die Rise, Save
& Quit works only while nothing has been constructed, carried or deployed.
Replaying buildables is that next player-visibility stage, not part of this
player-only profile. That refusal is
deliberate, not a bug: a half-applied buildable table would silently corrupt
the run.

Unsupported player state is refused before mutation. Platform, PaP and revive
safety predicates belong to the future full map profile. This player-only
profile has offline coverage only and is not device acceptance. See
[the staged design](../research/die-rise.md#part-b-die-rise-adapter-design).
