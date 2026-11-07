# Restore by replay: implementation and Android proof

## Legacy shifted door identities (2026-11-01)

The supplied Android TranZit v5 diagnostic reports the saved skip
`door:OnPriDoorYar2@-685100_505800_-1001400`; its first live inventory entries
were `OnGasDoorGar` and `OnGasDoorDin`. This is a user-supplied device report,
not a log collected in this worktree. The z cell corresponds to -10014 units;
the stock PC x86 source and digest in the next identity section establish the
-10000 trigger displacement. The saved label and both other coordinates must
still match: a z correction cannot resolve a different label.

`_savequit_ids::legacy_id_variants` keeps the saved id and adds exactly 1000000
centimetre cells to its signed z component, with integer bounds validation.
`resolve_doors` prefers an exact live id and otherwise matches the corrected id,
recording the original saved id as matched. It does not move entities during
resolution. The actual GSC offline transaction tests legacy replay and clean
recapture, clean replay, and named unmatched skip with no door operations.
The v6 diagnostic logs every trigger as `SQDIAG door[index]=...`; the existing
`sq_diag_doors` dvar remains a three-entry preview. Individual model lists
remain limited to three entries and include their full count.

### Unverified

Physical clearance and Android logging remain unverified. Device protocol:

1. Back up the device profile and legacy save and record the currently deployed
   scripts. Build the mod plus probe using `tools/build_mod.sh --compile-gsc`
   with a staging copy of `mod/*.gsc` and `tools/probe/android-diag/zzz_sq_diag_v6.gsc`;
   install the compiled scripts using the existing device lab procedure and
   preserve a restoration manifest. Do not overwrite the only legacy save.
2. Resume that exact TranZit save, collect the restore report and game log with
   all `SQDIAG door[` lines. Verify the live full id matches the saved label,
   x/y and corrected z; check no `door:<legacy id>` skip and physically walk
   through the formerly closed door. A missing label remains a named skip.
3. Save at the next boundary, inspect the published door id for clean z, then
   restart and physically cross again. Restore the prior scripts and profile
   from the manifest after collecting the evidence. Record device/build details,
   report, complete inventory, save before/after and video of both crossings.

## Door module extraction (2026-11-01)

Implemented: door resolution, support checks and ordered replay now live in
`mod/_savequit_restore_doors.gsc`, called through qualified references from
`_savequit_restore.gsc`. The offline harness loads this module and exercises the
same multi-model order and named unsupported-model skips; it tests the script,
not the engine effect. The stock music sting and hint remain omitted.

Approximated: `anim`, `physics` and unknown models remain explicitly skipped;
the engine calls expose no demonstrated error return to this script. The PC x86
stock source and exact references are recorded in the implementation section below.

### Unverified

Physical clearance, pathing and the hackable listener remain to be proved in a
save/resume run on PC and on the Android device; this extraction adds no runtime
evidence.

## Door identity after trigger disable (2026-11-01)

The recovered PC x86 game-data `common_scripts/utility.gsc:1019-1041`
(`artifacts/pc-round-source-recovered/source/patch_zm/`; raw asset SHA-256
`934d5dd5bb0b2df90630ef475540d643c68af04891cf4334a2669bbe40412778`)
shows `trigger_off_proc` saving `origin` in `realorigin`, moving the trigger
10,000 units down, and setting `trigger_off`; subsequent calls do nothing until
re-enabled. `entity_id` now uses `realorigin` when defined, otherwise `origin`,
so capture after replay retains the identity used by an untouched map. The
mock models this displacement and idempotence; the offline transaction test
restores, publishes a new save, and resolves it on a fresh synthetic world.
This tests script behavior, not engine effects. The model exclusions and device
acceptance limits below still apply.

## Door replay implementation (2026-11-01)

Implemented in `mod/_savequit_restore_doors.gsc`: preflight names and skips a whole
unsupported group, then disables all matching triggers, sets their open fields,
notifies them, sets comma-separated flags, and activates every model with
`notsolid`, brush `connectpaths` and the stock rotate/move parameters. Clip
models only receive collision/path operations. The stock music sting and hint
are intentionally omitted. Readback checks the trigger fields only; engine calls
have no demonstrated error return and their internal failures cannot be caught.

Approximation: `anim` and `physics` models are explicitly skipped, as are unknown
classes, missing models and missing movement fields; stock callbacks, solid
threads, level notification and effects are not replayed. The stock default
transition time of one second is used when the entity has no override. The PC
game-data evidence is `_zm_blockers.gsc:270-383,699-780` and
`common_scripts/utility.gsc:1019-1041` in the recovered tree named below.
The offline mock records calls and distinguishes model operations from flags;
this tests the script, not engine effects.

### Unverified

Physical clearance, animations, pathing and hackable listener behavior still
require a reproducible save/resume run on PC and then Android; no device or game
was run for this implementation.

## Door replay investigation (2026-11-01)

The reported Android run found that the saved bus-stop trigger reached
`_door_open == 1` while its model and collision remained closed. This corrects
the older door-open claim below: that claim did not establish physical clearance.
No new game or device run was made in this investigation.

The recovered **PC game-data** source, not Android runtime evidence, shows the
sequence in `artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/zombies/_zm_blockers.gsc`:
`door_opened:699-728` disables each trigger sharing `self.target`, sets
`has_been_opened` and `_door_open`, sends the trigger notification, plays a
music sting and sets each comma-separated flag. Lines 738-780 then handle the
hint, send the level notification, classify pathing and start `door_activate`
for each member of `self.doors`. `door_activate:270-315` calls `notsolid` and,
for brush models, `connectpaths`; lines 326-383 dispatch rotate, move, anim or
physics. Initialization and model classification are at lines 45-73 and
128-175. `_zm_hackables_doors.gsc:62-83` shows a listener using the trigger
notification to deregister hackables. The matching raw compiled artifacts have
SHA-256 `f2f1d3f377f09949887382f36dbfc2dff383325157443cdceaed4c4a89c638a5`
and `71b5b3e991bcd0d5f9a0b493e642d9217abd0058804f84c7a08045ba2662e3ef`.

At the time of this investigation, the offline mock (`tools/lib/gsc_offline.js`, `makeWorld`) implemented
`door_opened` by setting `_door_open` only. It therefore cannot distinguish the
reported physical failure from success. No replacement was delivered in that investigation: the
available evidence does not establish a readback for trigger state, delivered
notifications or model collision, or the bus-stop model's movement parameters.
The Android builtin inventory `research/evidence/guest-builtins.json` lists
traces and `notsolid` but does not by itself establish their semantics for this
door. Treating a call or a mock field as proof of its engine effect would repeat
the original false positive. In particular, a script error occurring inside an
engine call has no demonstrated route back to `sq_error` in these artifacts.

### Unverified

1. Inspect the bus-stop trigger and each `self.doors` member on Android, recording
   class, origin, angles, movement fields and clip relationships before opening.
2. Probe the proposed individual operations and their observable readbacks on a
   disposable test run, including trigger disable, flag, notification listener,
   collision/trace and resulting model transform. Record failures in the panel.
3. Implement the supported sequence with explicit refusal for unsupported model
   types, inject each detectable failure in the offline harness, compile it, then
   run the Android save/resume recipe and verify both visual and physical passage.

> Current status (2026-10-30): the historical Android evidence below proves
> only the standalone synthetic-save replay. The entry now registers the TranZit
> lifecycle adapter in `_savequit_transit.gsc`; its transaction is tested offline,
> not accepted in either runtime. Historical apply ordering below predates this
> split. Missing adapters on other maps still refuse cleanly.

## Transactional entry bridge (offline evidence)

`_savequit_main::arm` registers TranZit after the installer gate. Its validator
checks the codec, world identities and replay plan before any engine mutation.
Craftables without a proven replay are individually skipped and reported.
Power uses an opaque map-owned envelope (details below). Only a saved
TranZit built_on against an off/unbuilt world refuses before mutation;
already-on power needs no replay. Unknown power models/versions load with a visible skip,
without changing the map's power. This is a strict limit on unproven replay;
`_savequit_adapters::apply_restore` retains the
specific `sq_error`, and `_savequit_hud::draw` displays it through
`_savequit_panel::diagnostic`, including after cursor movement.

`_savequit_transit::capture("pre_restore")` JSON-clones the schema tree and keeps
exact origin/angles, first-round and spawn scalars separately. Replay first
requests perk synchronization through `<perk>_stop`, then applies round, scoreboard,
loadout, equipment, position and spawn scalars. Readback checks these before
opening doors/debris. A failure here restores the independent snapshot and
reports failure; it does not publish a successful resume.

The adapter sets `rt.restore_irreversible` **before** world replay. Failure after
that point forbids rollback, disarms the entry, refuses retries, calls
`exitlevel(0)` and yields forever with the synchronous gate held. It cannot
claim to close doors or reconstruct deleted debris. Success requires world
readback before `map_start` marks restored and the next boundary publishes.

Evidence: `tools/lib/gsc_restore_tests.py::GSCRestoreTests` transaction tests
execute the actual GSC source through `tools/lib/gsc_offline.js`: nominal entry
through publication/readback; injected one-shot position failure with exact
snapshot restoration; injected debris failure with exit, held gate and retry
refusal; power-on refusal with no player/world mutation, plus nonfatal craftable skips. These
are source-level shim tests, not proof of VM or engine timing.

## Review correction: map-owned power and skip taxonomy (2026-10-30)

> **Superseded for the core-only path, 2026-11-05.** The generic core now owns a
> default switch capability: `mod/_savequit_power.gsc` reads
> `level.flag["power_on"]` without an adapter and, when the save says ON and the
> live flag is OFF, calls `_zm_game_module::turn_power_on_and_open_doors()` once.
> Power is therefore no longer "map-owned only", no longer "never turned on", and
> no longer retained on a core-only resume (only `wonder_quest` is). See
> `research/generic-core-design.md`, "Generic switch implementation". The
> TranZit-specific statements below remain authoritative **for the TranZit
> extension**; the general power statements do not.

This section supersedes historical references below to a global boolean power
field. The schema field remains `power`, with type `map_state`:

```json
{"model":"transit.switch","version":1,"data":{"state":"built_off"}}
```

The three TranZit values are `unbuilt`, `built_off`, `built_on`. Empty `{}`
means unrecorded, never off. The codec checks only the envelope (nonempty model,
positive version, object data). The schema fingerprint changes, so older saves
are refused rather than interpreting a boolean as a new power model.

Only `_savequit_transit::live_power` reads the map's built ledger
`level.buildables_built["powerswitch"]` (`level.flag["power_on"]` is also read by
the generic switch capability, `mod/_savequit_power.gsc`).
Evidence already recorded in `research/stock-maps.md`, “TranZit: power, built
items, quest inventory”: `T/zm_transit_power.gsc::electricswitch:42–104`,
`T/zm_transit_buildables.gsc:43–54` and
`C/_zm_buildables.gsc:1619–1623`. Capture refuses a power transition while
`level.power_event_in_progress` is true. These are stock script findings;
the new bridge has not been validated on PC x86 or Android aarch64.

**No craft/switch replay is claimed.** The iteration-4 arbitration supersedes
the earlier strict-equality rule:

| Saved state | Live state | Result |
|---|---|---|
| unbuilt | unbuilt/off | Load without power mutation |
| built_off | any | Load; report power-built-not-reproduced(craft-not-replayable) |
| built_on | built_on | Load, already conforming |
| built_on | off/unbuilt | Refuse before mutation: save with power on: not replayable |
| unknown model/version | any | Load with power skip |

The TranZit adapter never turns power on or off: built_off on a fresh world stays
off, and built_off on an on world leaves it on, with the warning. (The generic
core-only capability does turn power ON, once, when the save says ON and the live
flag is OFF; that is not the TranZit path.) Skipped power payloads stay opaque in
the save; on a core-only map power is no longer carried forward from the retained
tree — only `wonder_quest` is. The `powerswitch` craftable never appears as a
report entry: planning skips it, because the power envelope and the v4 table
data own its replay; there is no separate warning to suppress. Other craftable
ids are named individually as unsupported, never guessed or made fatal. Capture may still carry powerswitch
in the generic built ledger; its replay meaning belongs solely to TranZit.

A foreign model or unsupported version is not interpreted or compared against
TranZit. The rest loads, `unsupported=["power", ...]` names the skip, and
`level.sq_restore_warning` keeps “Skipped: power ...” visible in the panel
after cursor movement and later storage operations. Its opaque payload is kept
in the stored save instead of being replaced by a guessed local state, but on a
core-only resume power is re-observed live and is not part of the retained set. Actual errors take precedence over this warning.

The same envelope can carry MotD afterlife/bridge milestones, Origins generator
arrays and PaP requirements, Shangri-La's N switches plus an all-required rule,
one-way switches, or a constant “always on” survival model. These are possible
payloads, **not implemented adapters**. No core/schema rewrite is needed for
those payloads; model/version interpretation belongs to their future adapters.

Skip taxonomy:

- Already conforming: a door already open is recorded under `restored`, never
  `skipped`; it is not toggled, never fails validation.
- Unsupported: unknown power model/version loads with the warning above.
- Unsupported: unresolved door/debris identities and unknown craftables load
  with their exact ids in the panel warning. No planning skip is fatal.
- Invalid plans or malformed power data refuse before mutation. A saved
  built_on on an off world also refuses explicitly.
- A failed attempted debris mutation is distinguished from planning skips by
  comparing skip counts before/after apply; door open state is read back.
  Neither failure may be downgraded to a warning.
- Failed irreversible replay: exits, gate held, no retry, as before.

Offline evidence is in `GSCRestoreTests` and `PanelTests`: all three captures
and conforming loads remain distinct through publication/readback;
`built_off` against unbuilt/on worlds loads without switching either way;
`built_on` against an unbuilt world refuses without mutation;
foreign payload survives skip/publication; already-open door completes the
transaction; existing rollback and terminal-exit tests remain active.
The three-state conforming test does **not** prove building a switch in game.

Verification results are recorded in MODLOG after the final checks.

## Unverified bridge acceptance

1. PC: entry → restore → natural round boundary → quit → process restart → read
   back, observing actors, cadence and movement, not just HUD fields.
2. PC then Android: inject reversible and irreversible failures and prove the
   original state or terminal gate hold respectively, including perk threads.
3. Android: repeat the complete installed pipeline and lifecycle acceptance
   (quit preserves, down/revive is neutral, game over destroys). Power/craftable
   stock replay remains deferred in `notes/BACKLOG.md`.

Owner: forge, task `0c979825`. 2026-10-29/30. Target: T6Requiem 2.1.0-beta,
Samsung SM-F971B, package `com.t6requiem.bo2arm`, offline solo TranZit,
Original difficulty. PC code paths come from the PC x86 sources quoted in
`research/resume-sequence.md`; the runtime acceptance is on the Android port.

**Verdict: the restore is functional on TranZit and proven in game for the
generic core** (round, scoreboard, weapons + ammo, melee weapon, perks,
equipment, doors, position, spawn scalars, actor cadence and movement). Power,
craftables and character identity are reported as unsupported, not
half-applied. The save-boundary hook (`zombie_round_change_custom`) is
implemented and compiles, but its runtime ordering was **not** part of this
proof: the resume was fed by a synthetic save written through the real storage
core (see [Unverified](#unverified)).

## What was implemented

| File | Role |
|---|---|
| `mod/_savequit_restore.gsc` | plan/apply replay, ordered by SPEC §4.2 |
| `mod/_savequit_ids.gsc` | shared runtime entity identity (capture + restore) |
| `mod/_savequit_resume.gsc` | chained `level.initial_round_wait_func`, read + restore + release |
| `mod/_savequit_boundary.gsc` | one-shot save hook on `level.zombie_round_change_custom` |
| `mod/_savequit_adapters.gsc` | optional per-map adapter dispatcher (none installed) |
| `mod/main.gsc` | installs the resume hook when the intent asks for it; debris snapshot |
| `mod/_savequit_schema.gsc` | added `debris` and `melee` fields (one registry) |
| `mod/_savequit_capture.gsc` | captures both new fields; debris via init snapshot |

`restore_state(state, player, adapter)` splits into `plan_restore` and
`apply_restore`. Planning validates every required field, resolves every saved
door/debris id against the live world and asks the adapter about every saved
craftable **before the first engine write**. A refused plan returns undefined
with `level.sq_error` and mutates nothing.

Apply order, as measured in the runtime log and covered by
`tools/test_roundtrip`:

1. round + scoreboard (points early so world replay is affordable);
2. weapons (two saved slots), ammo, then the melee weapon;
3. perks (`_zm_perks::give_perk`), equipment;
4. doors (`_zm_blockers::door_opened(0,1)` on one trigger per target group) and
   debris (`notify("trigger", player, 1)`, stock path, score topped up);
5. power through the selected adapter, else through the generic switch
   capability (core-only); craftables only through an adapter;
6. teleport (`setorigin` + `setplayerangles`), clamped spot reported;
7. scoreboard re-asserted (debris opening spends points);
8. spawn speed and delay last, right before the driver is released.

Report: `level.sq_restore_report` with `restored`, `skipped`,
`unsupported`. A map without an adapter loads cleanly and names what was left
manual in `unsupported`; it never aborts the run and never half-applies.

## In-game proof (Android, TranZit)

Two sessions, with the app force-stopped between them:

1. **Writer probe** (`tools/probe/restore-android/writer/zzz_sq_write.gsc`)
   captured the live state, then overwrote round/points/loadout/melee with a
   round-10 snapshot and wrote it through the real storage core.
2. **Reader probe** (`.../reader/zzz_sq_restore.gsc`) installed the resume hook
   before the driver read it, let the restore run at the initial-round hold,
   then printed the restored state and the first spawn observation.

Markers (`research/evidence/restore-android/markers.log`):

```
SQ RESTORED round=10 points=5400 weapon=ak74u_zm melee=bowie_knife_zm speed=72 delay=1.2605 restored=8 skipped=0 unsupported=1
SQ SKIPPED - | UNSUPPORTED character
SQ SPAWNED round=10 zombie_health=1045 actors=10 max_health=1045 speed=72 delay=1.2605 moved2=1404.59
```

Readings:

- `round=10`, `points=5400`, `weapon=ak74u_zm`, `melee=bowie_knife_zm`: the
  loadout and the melee upgrade were replayed, not downgraded.
- `zombie_health=1045` and `max_health=1045`: the round-derived actor health
  proves the driver computed round 10, not a relabelled HUD.
- `speed=72`, `delay=1.2605`: the saved path-dependent scalars survived the
  release (round 1 would be `8` and `2`; see the Town gate probe).
- `actors=10` nine seconds after the restore, and `moved2=1404.59` (~37.5 units
  in one second): actors appear at the restored round's cadence and move. This
  is the behavioural acceptance the brief requires, not a HUD reading.
- `restored=8 skipped=0`: round, scoreboard, weapons, perks, equipment, doors,
  debris, position. `unsupported=character` is by design.

Screenshots: `research/evidence/restore-android/restored-overlay.png` (the
overlay plus the HUD at 5400 points), `restored-hud.png` (AK74u in hand,
20/120, Juggernog icon, 5400). The save itself was decoded from the phone's
`players/config_zm.cfg` with the offline contract
(`research/evidence/restore-android/phone-save-decoded.json`, digest verified):

```
round=10 points=5400 weapons=[ak74u_zm 20/120, null] melee=bowie_knife_zm
perks=[specialty_armorvest] doors=[OnPriDoorYar2@-685100_505800_-1400]
debris=[] spawn_speed=72 spawn_delay=1.2605
```

This also re-proves the Android persistence route on this build: 19 declared
`sq_slot00_*` keys written with `setdvar` survived a complete app restart,
generation 2, bank 1, payload digest valid.

## The capture window (pilot note)

`between_round_over` is a notification: a listener races the next iteration and
the spawner, so a write could land after the spawner started with the wrong
budget. The integration therefore does **not** use a notification. It installs
`level.zombie_round_change_custom` for one round only:

- `round_think` calls that pointer synchronously at the top of the round loop,
  after the previous round's increment and after the speed/delay update, and
  before `level thread [[level.round_spawn_func]]()` (`_zm.gsc:3435-3459`);
- the pointer is removed inside the callback before anything else runs, so every
  other round keeps the stock behaviour;
- a map-owned callback is chained, never dropped; without one the stock branch
  (`change_zombie_music("round_start")` + `round_one_up()`) is replayed exactly;
- the capture is synchronous, so no notification race exists.

Choosing `_zm.gsc` replacement instead would ship a copied game script (a
redistribution problem and a per-update breakage); this route needs no native
change and no stock file.

Status: the hook compiles and is wired, but the in-game save in this task came
from the writer probe, so the hook's runtime ordering (markers SAVE before
ROUND_ONE_UP before SPAWN) is **Unverified**. It must not be presented as proven
until that run exists.

## Platform finding: plain array arguments are not shared

Measured on T6Requiem, 2026-10-29. A helper that appends to a plain array
received as an argument does not modify the caller's array:

```
SQDIAG add_row=0
SQDIAG field=0
SQDIAG sq_field=0
SQDIAG version=1
SQDIAG fields=0
SQDIAG fp=4f53cda18c2baa0c0354bb5f9a3ecbe5ed12ab4d8e11ba873c2f11161202b945
```

The three append helpers are identical apart from their names, and `fields()`
returned an empty table while `version()` worked. The first runtime symptom was
`capture failed missing/unexpected field: 21/0`, i.e. capture built 21 fields
against a schema that reported 0. Structs are shared (the JSON `put()` path
works), plain arrays are not. The stock idiom agrees:
`common_scripts/utility.gsc:add_to_array()` returns the array and callers assign
the result.

Consequences applied here:

- `_savequit_schema::fields()` builds into a struct-held array;
- `_savequit_store` plans into a struct-held array and returns the array for
  read-only `apply`;
- `tools/lib/gsc_offline.js` now copies every array parameter on entry, so this
  class of bug fails offline instead of only on the phone.

## What remains manual on TranZit (reported, not applied)

- **power**: TranZit owns power in `zm_transit_power.gsc` (switch position,
  `switches_on`, event consumers, cycling). Setting the stock `power_on` flag
  alone would be a half-apply (`research/stock-maps.md` §TranZit), so the core
  reports it unsupported.
- **craftables**: `level.buildables_built` keys without their spawn/placement
  and callback state; a per-map adapter must rebuild the item. The core reports
  each saved id as unsupported when no adapter exists, and refuses the load if
  an adapter does not know a saved id.
- **character identity**: `characterindex` is recorded but the mapping back to a
  character is map-owned; reported unsupported.
- **wonder quest / persistent upgrades / spawn budget / world state** (box,
  traps, drops, placed equipment): out of v1, unchanged from
  `research/state-capture.md`.
- **melee upgrade capture**: the held melee is found through
  `level.zombie_melee_weapon_list` (map registrations) or
  `player.current_melee_weapon`. On TranZit only `knife_zm` and
  `bowie_knife_zm` are registered by stock; a map that registers more is
  covered by the same loop.
- **door hint warning**: opening the bus-stop door `OnPriDoorYar2` through the
  stock `door_opened()` path produced the engine message
  `UNDEFINED!! PLEASE SET THE SCRIPT_HINT ON THE ENT PROPERLY!` on screen. The
  door opened and the run continued; the warning is cosmetic but should be
  understood before calling doors done on every map.

## Unverified

1. **Save-hook ordering in game.** Run an armed save on Android and check the
   marker order `SAVE round=N speed/delay` → stock round music / `round_one_up`
   → first spawner, with zero actors at capture. Success: the write precedes the
   spawner and the captured scalars are the ones the round uses.
2. **Capture on a naturally completed round**, including the threaded
   per-player round-end upgrades that may still change perks after any
   pre-`round_over` point; the synthetic save bypassed them.
3. **Door/debris coverage on other maps.** Open and close behaviour differs per
   map (`local_electric_door`, `afterlife_door`), and the hint warning above is
   one observed residue. Repeat on Mob of the Dead and a DLC5 map.
4. **Power/craftable adapters.** None installed; the dispatcher and the
   unknown-id refusal are exercised offline only.
5. **PC parity.** No PC launch in this task. The restore uses only stock
   functions (`door_opened`, `give_perk`, `giveweapon`, `setorigin`, …); the
   array-argument semantics were measured on the port and are the one language
   difference to re-check on PC.

## Reproduce

```sh
timeout 600 tools/test_roundtrip            # 138 tests, includes transaction plan/apply
timeout 600 tools/build_mod.sh --compile-gsc
timeout 600 tools/test_build_mod.sh
```

Probe build, deployment and navigation: `tools/probe/restore-android/README.md`.
Phone config before/after: `config_zm.cfg` SHA-256
`d4e6b0b69b3c798a3f9d3bdc8a3e740870c591efde52461b3de418a4d1997f11` (pristine,
matches the round-gate backup) → the test config added the 19 slot-0
declarations and the save. The probe scripts were removed after the run; the
config restore is listed in the task comment.
