# Restore: replay, position, launch identity

How a save is restored: replay of the world state, safe position replay, launch identity (TranZit survival sublocations) and the inter-round prompt cache.

This file merges former standalone research documents, one part each. Section numbers carry the part letter (`§B.3` is section 3 of part B); a bare `§n` inside a part refers to that part. Short aliases defined in a part preamble (for example **AF**, **AL**) keep pointing at the part they name.

| Part | Former file | Subject |
|---|---|---|
| A | `restore-replay.md` | Restore by replay: implementation and Android proof |
| B | `position-restore-design.md` | Safe position replay for the generic core (collision probe design) |
| C | `zone-discriminant.md` | TranZit launch identity and survival sublocations |
| D | `launch-prompt-cache.md` | Initialized launch identity and inter-round prompt cache |

## Part A: Restore by replay: implementation and Android proof


### Legacy shifted door identities (2026-11-01)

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

#### Unverified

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

### Door module extraction (2026-11-01)

Implemented: door resolution, support checks and ordered replay now live in
`mod/_savequit_restore_doors.gsc`, called through qualified references from
`_savequit_restore.gsc`. The offline harness loads this module and exercises the
same multi-model order and named unsupported-model skips; it tests the script,
not the engine effect. The stock music sting and hint remain omitted.

Approximated: `anim`, `physics` and unknown models remain explicitly skipped;
the engine calls expose no demonstrated error return to this script. The PC x86
stock source and exact references are recorded in the implementation section below.

#### Unverified

Physical clearance, pathing and the hackable listener remain to be proved in a
save/resume run on PC and on the Android device; this extraction adds no runtime
evidence.

### Door identity after trigger disable (2026-11-01)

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

### Door replay implementation (2026-11-01)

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

#### Unverified

Physical clearance, animations, pathing and hackable listener behavior still
require a reproducible save/resume run on PC and then Android; no device or game
was run for this implementation.

### Door replay investigation (2026-11-01)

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

#### Unverified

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

### Transactional entry bridge (offline evidence)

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

### Review correction: map-owned power and skip taxonomy (2026-10-30)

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
Evidence already recorded in `research/stock-maps.md` (part A), “TranZit: power, built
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

### Unverified bridge acceptance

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
`research/resume.md` (part A); the runtime acceptance is on the Android port.

**Verdict: the restore is functional on TranZit and proven in game for the
generic core** (round, scoreboard, weapons + ammo, melee weapon, perks,
equipment, doors, position, spawn scalars, actor cadence and movement). Power,
craftables and character identity are reported as unsupported, not
half-applied. The save-boundary hook (`zombie_round_change_custom`) is
implemented and compiles, but its runtime ordering was **not** part of this
proof: the resume was fed by a synthetic save written through the real storage
core (see [Unverified](#unverified)).

### What was implemented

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

### In-game proof (Android, TranZit)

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

### The capture window (pilot note)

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

### Platform finding: plain array arguments are not shared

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

### What remains manual on TranZit (reported, not applied)

- **power**: TranZit owns power in `zm_transit_power.gsc` (switch position,
  `switches_on`, event consumers, cycling). Setting the stock `power_on` flag
  alone would be a half-apply (`research/stock-maps.md` (part A) §TranZit), so the core
  reports it unsupported.
- **craftables**: `level.buildables_built` keys without their spawn/placement
  and callback state; a per-map adapter must rebuild the item. The core reports
  each saved id as unsupported when no adapter exists, and refuses the load if
  an adapter does not know a saved id.
- **character identity**: `characterindex` is recorded but the mapping back to a
  character is map-owned; reported unsupported.
- **wonder quest / persistent upgrades / spawn budget / world state** (box,
  traps, drops, placed equipment): out of v1, unchanged from
  `research/capture.md` (part A).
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

### Unverified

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

### Reproduce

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

## Part B: Safe position replay for the generic core (collision probe design)


Owner: card `t_99bba55e` (researcher). Date: 2026-11-10.
Scope: solo Zombies, inter-round save, **generic
(core-only) path** (`mod/_savequit_generic.gsc`). Design only: no mod code,
test or tool was changed. Android (T6Requiem Beta 2.3 guest ELF) is the
acceptance target, PC (Plutonium `t6zm.exe`) the development target.

Supersedes, for the generic path only, the "retain the launch position" row of
`research/generic-core-design.md` §5. That row stays correct for the case
where the probe is not run (§6 below).

### B.0 Decision (TL;DR)

1. **Replace** the unconditional `retain_position` on the generic path by a
   **read-only probe followed by a bounded, verified teleport**, run *after*
   the world replay and its readback (doors, debris, power), never in the
   player phase.
2. The probe uses only builtins whose registration is proven on **both** the
   Android 2.3 guest and the PC exe (§2): `playerphysicstrace`, `groundtrace`,
   `positionwouldtelefrag`, `spawn` + `istouching` + `delete`, `getentarray`,
   then `setorigin`, `setplayerangles`, `setvelocity`, `isonground`,
   `arecontrolsfrozen`, `freezecontrols`. No new builtin, no native patch, no
   second mod, no extra file to load: it is one GSC module of the existing
   mod, switched by a dvar.
3. **Any failed check keeps the player at the engine spawn** and names the
   failure: `position-unproven:<check>`. A failure *after* the teleport rolls
   the player back to the pre-teleport spawn transform before the gate opens.
   The legacy string `position-world-unproven` stays, with one meaning only:
   the probe was **not run** (mode off, or a prerequisite world step was not
   verified).
4. `plan.retain_position` **is kept** with a narrowed meaning: "the player
   phase does not relocate". The generic plan keeps it at 1 and adds
   `plan.position_probe = 1`; the stock-map adapters are unchanged.
   `"position"` is **removed from `report.retained`** on the generic path: the
   next capture records the live origin, so nothing is carried forward and the
   word "retained" was inaccurate.
5. The schema field `zone` (today always `""`) becomes an **observed** value
   at capture: the enabled zone the player's own entity touches. No new schema
   key.
6. Rollout is staged by dvar `sq_pos_probe`: `0` off, `1` dry-run (probe and
   log, never move), `2` live. The code card ships **default `1`**; the default
   becomes `2` only after experiment 3 (§9) passes on Android.

### B.1 Why the current guard exists, and what the binaries add

`plan_world()` (`mod/_savequit_generic.gsc:151-155`) sets
`plan.retain_position = 1`, `add_retained(plan, "position")` and
`add_unsupported(plan, "position-world-unproven")`; `apply_restore()`
(`mod/_savequit_restore.gsc:243-246`) then skips `restore_position()`. The
2026-11-10 run on `zm_ccube_u_waw` shows exactly that (attachment
`<EVIDENCE>/t6-savequit-2026-11-10/evidence-cheese-resume.md`:
`sq_diag_unsupported` contains `position-world-unproven`, `sq_diag_warn` ends
with `retained:position`, saved origin `[-127.684, 191.281, 117.148]`, angles
`[0, -13.764, 0]`).

New binary fact that justifies the guard: **`setorigin` never tests collision
and never clamps.** Both builds write the vector into the player state, add
exactly `1.0` to `z`, toggle the teleport bit `0x2` of `eFlags`, and relink
(guest 2.3 `PlayerCmd_setOrigin` `0x87d4f0`: `fadd` at `0x87d6cc` with the
float behind GOT `0x195ec8c` = `1.0`, `eor w1, w0, #0x2` at `0x87d6ec`;
PC `0x821d30`: `addss xmm0, [0xbfdd24]` = `0x3f800000` = `1.0f` at `0x821dc9`,
`xor [eax+0xfc], 0x2` at `0x821ddc`). Consequences:

* the readback in `restore_position()` (`distancesquared <= 4`) always passes,
  including inside a wall; it proves the write, not the safety;
* the comment "The engine clamped the spot" in `restore_position()`
  (`_savequit_restore.gsc:554`) is not supported by `setorigin` itself; any
  later displacement comes from player movement on the next frames, which
  the settle check of §5 observes instead;
* the `+1.0` lift is why the probe evaluates the hull at `Q = P + (0,0,1)`,
  where `P` is the saved origin.

### B.2 Lever inventory (item 1)

All rows below are registered in the **Android 2.3 guest** server tables
(reconstructed for this card, §8.1) and in the **PC** tables
(`research/evidence/pc-builtins.tsv`), with the same builtin id and argument
limits. "Body read" means the handler body was disassembled for this card.

| Lever | Guest 2.3 handler | PC handler | Id, args | What is proven | Role |
| --- | --- | --- | --- | --- | --- |
| `player setorigin(v)` | `PlayerCmd_setOrigin` `0x87d4f0` | `0x821d30` | `0x688`, 1 | Body read: no trace, no clamp, `z += 1.0`, teleport bit (§1) | the only mover |
| `player setplayerangles(v)` | `PlayerCmd_setAngles` `0x87bd9c` | `0x821ec0` | `0x695`, 1 | Registration only | facing |
| `player setvelocity(v)` | `PlayerCmd_SetVelocity` `0x87e3f0` | `0x821e30` | `0x700`, 1 | Registration only | zero momentum after the move |
| `playerphysicstrace(a, b)` | `Scr_PlayerPhysicsTrace` `0x4d8fdc` | `0x84e5d0` | `0x4ea`, 2 | Body read on both: `SV_TraceCapsule` (guest `0xfa1ef8`) with `playerMins (-15,-15,0)` / `playerMaxs (15,15,70)` (guest globals `0x33546a8`/`0x3354698`; PC `.rdata` `0xc8176c`/`0xc81778`), content mask `0x820011`, both pass-entity numbers `0x3ff` (none excluded); returns **only** `a + (b - a) * fraction` (guest `0x4d90e4-0x4d915c`) | standing-hull sweep: the collision probe |
| `physicstrace(a, b, [mins, maxs, ignore, mask])` | `Scr_PhysicsTrace` `0x4d82cc` | `0x84e230` | `0x4cc`, 2-6 | Body read (guest): args 2-5 are mins, maxs, ignore entity, int mask; `Scr_MakeArray` is unconditional after the trace, so it returns an **array** (stock reads `trace["position"]`, `_interactive_objects.gsc:176`); skips the entity field for `0x3ff`/`0x3fe` | not used in v1 (field set and default mask unverified) |
| `groundtrace(a, b, hitchars, ignore, ...)` | `Scr_GroundTrace` `0x4d3c88` | `0x84db50` | `0x33a`, 4-6 | Registration; `G_LocationalTrace` call; stock contract: `["position"]`, `["entity"]` undefined on world (`_zm_buildables.gsc:767-770`, `_zm_utility.gsc:3585`) | detect a mover/brushmodel underfoot |
| `bullettrace(...)` | `Scr_BulletTrace` `0x4cba10` | `0x85aac0` | `0x80`, 4-6 | Registration; stock `["fraction"]`, `["position"]`, `["normal"]` (`_zm_chugabud.gsc:527`) | not needed (ray, passes player clip) |
| `positionwouldtelefrag(v)` | `GScr_positionWouldTelefrag` `0x796cbc` | `0x84c550` | `0x502`, 1 | Body read: box `v ± (15,15)` x `[v.z, v.z + 70]`, `CM_AreaEntities` mask `0x2800000`, true only for a client entity passing a state test or an entity of type `14` (`_Scr_BoundsWouldTelefrag` `0x3de898`, tests at `0x3de980`, `0x3de9bc`). **Bodies only, not world geometry** | "nobody stands there" |
| `boundswouldtelefrag(mins, maxs)` | `GScr_BoundsWouldTelefrag` `0x77ca10` | `0x84c5f0` | `0x7b`, 2 | Same core as above | not needed |
| `spawn("script_origin", v)`, `ent istouching(vol)`, `ent delete()` | `GScr_Spawn` `0x7a582c`, `ScrCmd_IsTouching` `0x4e6094`, delete | `0x847aa0`, `0x849210` | `0x740`, `0x3db` | Registration; stock zone test pattern (`_zm_utility.gsc:447-474`, `_zm_zonemgr.gsc:48-62`) | zone membership of a point |
| `getentarray(v, k)` | `Scr_GetEntArray` (common) | `0x578c80` | `0x233`, 0-2 | Registration; already used by the mod | volumes, kill/life brushes |
| `player isonground()` | `GScr_IsOnGround` `0x78f794` | `0x858c10` | `0x3b2`, 0-1 | Registration only | settle check |
| `player getgroundent()` | `GScr_GetGroundEnt` `0x786c08` | `0x858cd0` | `0x887`, 0 | Registration only; world return value unverified | not used in v1 |
| `player arecontrolsfrozen()` / `freezecontrols(b)` | registered `methods__00acc988` | registered `player_methods` | `0x1c0` (freeze) | Registration only | no input during settle |
| `getnodesinradiussorted(...)` | `Scr_GetNodesInRadiusSorted` `0xe78a5c` | `0x619cc0` | `0x290`, 3-6 | Registration; stock spawn-search pattern (`_zm_chugabud.gsc:504-540`) | **not used**: see §6.3 |
| `linkto` / `unlink` | `ScrCmd_LinkTo` `0xa63f1c` | `0x439b60` | `0x41d` | Registration | not needed (no mover support in v1) |
| `teleport` | not a player method | | | Actor-only in stock usage | excluded |
| `getgroundposition`, `groundpos` builtin, navmesh queries, `capsuletrace`, point-contents query | **absent** from both tables | | | | excluded |

No builtin returns a trace's `startsolid`/`allsolid` flag: the 2.3 guest has
no `startsolid` or `allsolid` string at all (`strings -a`, 0 hits), and
`playerphysicstrace` returns only a vector. §4 is built around that limit.

Mask cross-reference: the same constant `0x820011` (built as
`mov #0x11; movk #0x82, lsl #16`) occurs in only 10 guest functions, among
them `BG_CheckProne` (player movement), `node_droptofloor` and
`Actor_DropPointToFloor`; `0x2800000` occurs only in `_Scr_BoundsWouldTelefrag`
and `SpawnSystem_SpotWouldTelefrag`. This ties the probe mask to the player
movement code, not to bullets (which pass player clip).

### B.3 The life-or-death rule the probe must mirror

Stock `player_out_of_playable_area_monitor()` (`patch_zm/maps/mp/zombies/_zm.gsc:1467-1531`,
copied verbatim in the converted map, `zm_ccube_u_waw/maps/mp/waw/_waw2bo2_zm.gsc:1395-1440`,
enabled at `_waw2bo2_zm.gsc:46`) runs every 3 s and, when
`!in_life_brush() && (in_kill_brush() || !in_enabled_playable_area())`, kills
the player; in solo with `waiting_to_revive` it ends the game. The playable
predicate is "touching a `player_volume` (`script_noteworthy`) whose
`targetname` is an enabled zone" (`_zm.gsc:1442-1456`). Zones are enabled by
the zone manager when their door flags are set (`ccube` declares
`start_zone` → `zone1..8` through `enter_zone1..8`,
`zm_ccube_u_waw.gsc:572-582`).

So "inside the geometry" is not the only way to lose the player: a valid
floor in a zone whose door was not reopened kills him within 3 s. Zone
membership is therefore a mandatory check, evaluated after the door replay.

### B.4 Minimum proof before the teleport (item 2)

Notation: `P` saved origin, `A` saved angles, `Q = P + (0,0,1)` (the hull
`setorigin` will actually produce), `S`/`Sa` the live spawn origin/angles
read just before the move. Constants are design values, named in the module
and covered by tests; none is claimed as an engine constant except the hull.

`U = 8` (sweep length), `EPS = 0.25` (endpoint tolerance), `STEP = 18`
(max drop to ground), `GROUND_SCAN = 64`, `ZONE_SETTLE = 20` polls of 0.05 s,
`SETTLE = 3` frames, `SETTLE_TOL = 4` units.

Checks, in this order; the first failure decides and nothing is moved:

| # | Check | Proof | Source of truth | Reason name |
| --- | --- | --- | --- | --- |
| K1 | Self overlap | The live player box at `S` (`±15` x `±15` x `[S.z, S.z + 70]`) must not intersect the probe column around `Q` (`±15` x `±15` x `[Q.z - GROUND_SCAN, Q.z + U + 70]`); boxes overlap when `abs(dx) < 30`, `abs(dy) < 30` and the vertical ranges intersect | `playerphysicstrace` excludes no entity (pass `0x3ff`), so the player's own body could cut the sweeps | `self-overlap` |
| K2 | Zone | `spawn("script_origin", Q + (0,0,40))`, then: touches >= 1 `player_volume` whose zone `level.zones[targetname].is_enabled`; touches no `kill_brush` unless it touches a `life_brush`; if the save's `zone` is not `""`, that zone is among the touched enabled ones. Poll up to `ZONE_SETTLE` while the only failure is "zone known but not yet enabled". Always `delete()` the probe entity | Monitor predicate (§3); `+40` offset copied from stock `check_point_in_enabled_zone` (stricter than the monitor, which uses the whole player) | `zone-none`, `zone-disabled`, `zone-mismatch`, `kill-brush` |
| K3 | Bodies | `positionwouldtelefrag(Q)` is false | §2 row, body read | `occupied` |
| K4 | Hull free (pair sweep) | `d = playerphysicstrace(Q + (0,0,U), Q)` with `distance(d, Q) <= EPS` **and** `u = playerphysicstrace(Q, Q + (0,0,U))` with `distance(u, Q + (0,0,U)) <= EPS` | See the argument below | `hull` |
| K5 | Ground | `g = playerphysicstrace(Q, Q - (0,0,GROUND_SCAN))`, require `Q.z - g.z <= STEP + 1` | hull trace with the movement mask, so player-clip floors count | `ground` |
| K6 | Static ground | `r = groundtrace(Q + (0,0,4), Q - (0,0,GROUND_SCAN), 0, player)`; refuse when `isdefined(r["entity"])` and `r["position"][2] >= g.z - 4` | stock `["entity"]` contract (§2) | `ground-entity` |

Why two opposite sweeps (K4). The traces expose no start-solid flag. Under
convex-brush trace semantics (a trace starting inside a brush and leaving it
is not cut by that brush; one that starts and ends inside it is all-solid
with fraction 0), let `B` be any solid overlapping the hull at `Q`:

* if the hull at `A = Q + (0,0,U)` is outside `B`, the down sweep enters `B`
  before `Q`, so `d` stops short of `Q`: refused;
* if the hull at `A` is inside `B` too, both ends of the up sweep are inside
  the same convex solid: all-solid, `u = Q`: refused.

A single down sweep is not enough: starting inside a closed door that reaches
the floor, the sweep leaves no cut and lands on the floor at `Q`, a false
pass. This argument is a **hypothesis about T6 collision** (brushes, patches,
terrain, xmodel collision and brush-model entities); experiment 1 (§9) is
what turns it into evidence. Until then the live mode stays off by default.

What is provable in GSC alone, and what needs the engine (as the card asks):

| Proof | Status |
| --- | --- |
| Decision logic, ordering, constants, reasons, rollback | Pure GSC, testable offline |
| Zone membership / enabled state / kill-life brushes | GSC over proven builtins (`spawn`, `istouching`, `getentarray`) and stock level fields |
| Hull clear and ground distance | Proven builtin (`playerphysicstrace`), but its *meaning* (startsolid behaviour) rests on engine collision semantics: experiment 1 |
| No body at the point | Proven builtin, body read |
| Mover underfoot | Proven builtin (`groundtrace`), field semantics from stock usage only |
| A true "is this point inside solid" query, the start-solid flag, a navmesh/pathing reachability test, simulating the next `Pmove` frames | **Exige un appel moteur**: no registered builtin on either target. Not used; if experiment 1 fails, the fix is a different builtin combination or a native patch justified by that failure, never a guess |

### B.5 Teleport, verification and the failure contract (item 3)

After K1-K6 pass and only in mode `2`:

1. `f = player arecontrolsfrozen()`; `player freezecontrols(1)`.
2. Record `S = player.origin`, `Sa = player.angles`.
3. `player setorigin(P)`; `player setplayerangles(A)`; `player setvelocity((0,0,0))`.
4. Readback: same rule as today (`distancesquared(origin, P) <= 4`,
   `distancesquared(angles, A) <= 0.01`); expected to pass by construction
   (§1), kept as a write check.
5. Settle: `wait 0.05` x `SETTLE`; then require `player isonground()`,
   `distancesquared(player.origin, P) <= SETTLE_TOL^2`, and the K2 zone
   predicate evaluated with the player entity itself (`player istouching`).
6. `player freezecontrols(f)` in every path.

Failure handling, by construction never silent and never "inside":

* **Any K check fails** (modes 1 and 2): no `setorigin` call at all. The
  player stays at the spawn the engine chose (a legal spawn by definition).
  Report `position-unproven:<reason>` in `report.unsupported`.
* **Step 4 or 5 fails**: `setorigin(S)`, `setplayerangles(Sa)`,
  `setvelocity((0,0,0))`, readback against `S` (same tolerance), report
  `position-unproven:settle`. `setorigin` cannot refuse (§1), so the rollback
  write cannot fail; if its readback still fails, use the existing terminal
  route (`_savequit_diag::fail("position: rollback readback failed")`, gate
  held) rather than open the round with an unknown transform.
* The position step runs **inside the gate** (before the round is released),
  after `apply_core_world` and the door readback in
  `_savequit_generic::restore()`, so zombies are still held and a refusal is
  shown in the same warning route as every other omission.
* **Mode 1 (dry-run)**: run K1-K6, never move, report
  `position-dryrun:pass` or `position-unproven:<reason>`.
* **Mode 0, or a prerequisite world step was skipped/failed**: no probe, report
  `position-world-unproven` (unchanged legacy meaning).
* Every run writes one diagnostic line (dvar `sq_diag_position`, through
  `_savequit_diag`): mode, `P`, `S`, each check's raw value (`d`, `u`, `g`,
  `r` entity/defined, zone names touched/enabled, telefrag) and the verdict.
  This line is what experiments 1-3 read.

After a refusal the next capture records where the player really is (the
live origin); nothing is carried forward, consistent with "capture the
observed state".

### B.6 What happens to the current contract (item 4)

#### B.6.1 Flags

| Field | Today | After |
| --- | --- | --- |
| `plan.retain_position` | 1 on the generic plan: skip relocation | Kept, narrowed to "the player phase does not relocate" (`apply_restore`/`verify_player` unchanged). Still 1 on the generic plan |
| `plan.position_probe` | absent | New, 1 on the generic plan only. `_savequit_generic::restore()` calls the probe module after the world readback |
| `report.retained` `"position"` | added | **Removed** (inaccurate: the next capture overwrites the origin) |
| `report.unsupported` | `position-world-unproven` always | `position-world-unproven` (not run), `position-unproven:<reason>` (refused), `position-dryrun:pass` (dry-run) |
| `report.restored` `"position"` | never on generic | Added on a verified live teleport |

#### B.6.2 Names that say "position not replayable"

* `position-world-unproven`: the probe was not run. Kept for continuity with
  existing reports and tests.
* `position-unproven:<reason>`, `<reason>` in `self-overlap`, `zone-none`,
  `zone-disabled`, `zone-mismatch`, `kill-brush`, `occupied`, `hull`,
  `ground`, `ground-entity`, `settle`: the probe ran and refused.

#### B.6.3 Deliberately out of v1 (to `notes/BACKLOG.md`)

* **Nearest safe node fallback** (stock `getnodesinradiussorted` + telefrag +
  zone + trace, as `_zm_chugabud.gsc:504-540`): it would place the player at
  a point that was never observed. The product rule prefers an explicit
  refusal over a re-derived state.
* **Stance replay** (`getstance`/`setstance` exist): a crouched/prone save
  under a low ceiling fails K4 with the standing hull and is refused.
* **Map extensions** (TranZit, Nuketown, Die Rise) keep their current
  player-phase relocation; adopting the probe there is a separate decision.

#### B.6.4 Capture change (schema field already declared)

`mod/_savequit_schema.gsc:37` declares `zone` ("TODO: runtime fallback zone
identity; v1 captures empty") and `_savequit_capture.gsc:51` writes `""`.
Capture records the enabled zone whose `player_volume` the **player entity**
touches; `""` when there is no `level.zones`, no touched enabled zone, or more
than one (ambiguity is not resolved by guessing). Restore treats `""` as "no
recorded zone" (legacy saves included): K2 then only requires an enabled
volume. The schema comment and the round-trip fixture change with it.

#### B.6.5 Packaging constraint (product invariant, 2026-11-10)

The probe is **a GSC module of the already-loaded Save & Quit mod**
(proposed `mod/_savequit_position.gsc`, one concern), activated by the dvar
`sq_pos_probe` (plus `sq_pos_probe_selftest` for experiment 1). It is never a
`mods/<other>/`, an `.iwd`, a separate `mod.ff`, or an "install then load"
step: on the port a custom map consumes the single mod slot. No PC-only
throwaway mod is part of this plan; the PC and Android experiments run the
same shipped module.

Script budget: the 2.3 port loads at most **64 custom scripts per VM**
(`research/t6requiem-port.md` (part D) on branch `wt/t_4a3775fa`, not yet on
`main`). `mod/` holds 55 `.gsc` today; the new module makes 56. The code card
must recount the deployed set (probes included) and stay under the cap; if
it cannot, the probe goes into `_savequit_generic.gsc` (182 lines) instead
of a new file.

### B.7 Offline verification plan (item 5)

New suite `tools/lib/position_probe_tests.py`, driven by the existing
offline harness `tools/lib/gsc_offline.js`, run by `tools/test_roundtrip`.
The harness gets a small world model: axis-aligned solids (world and
brush-model entities), `player_volume` / `kill_brush` / `life_brush` boxes
mapped to `level.zones`, bodies, and stubs implementing the semantics of §4
(`playerphysicstrace` as a swept AABB with the convex start-inside rule,
`groundtrace` with `entity`, `positionwouldtelefrag`, `spawn`/`istouching`/
`delete`, `isonground`, `arecontrolsfrozen`/`freezecontrols`, `setvelocity`).
The stubs model the *hypothesis*; the suite tests the *decision*.

Required cases (each asserts the report and the exact call log):

1. Open floor, enabled zone, mode 2: one `setorigin(P)`; all probes before
   it; `restored` has `position`; no `position-*` in `unsupported`; freeze
   state restored.
2. Closed door brush through the hull at `Q` (touching the floor): `hull`;
   no `setorigin(P)`; origin still `S`.
3. Thick solid containing both `A` and `Q`: `hull` (up sweep).
4. Solid containing `A` only (low ceiling): `hull` (refusal direction).
5. No ground within `STEP + 1`: `ground`.
6. Ground is a brush-model entity: `ground-entity`.
7. Zone disabled for the whole bound: `zone-disabled`; zone enabled at poll
   `k < ZONE_SETTLE`: pass.
8. Saved zone differs: `zone-mismatch`; saved zone `""`: pass on any
   enabled volume.
9. Kill brush without life brush: `kill-brush`; with life brush: pass.
10. Body at `Q`: `occupied`. Player hull near `Q`: `self-overlap`.
11. Settle failure (`isonground` false, or drift): rollback `setorigin(S)`,
    `position-unproven:settle`, final origin `S`.
12. Mode 0: no trace called, `position-world-unproven`. Mode 1: traces
    called, no `setorigin`, `position-dryrun:pass`.
13. Probe entity always deleted (count of live `script_origin` unchanged),
    including on early failure.
14. `report.retained` never contains `position` on the generic path (update
    `generic_plan_tests.py:96-103,250-258` and `extension_tests.py`).
15. Capture: one touched enabled zone recorded; zero or two → `""`.
16. Call-surface guard `tools/test_mod_builtins.py` passes with the new names
    (all present in the guest TSV; the 2.3 TSV is identical, §8.1).

What offline cannot prove, left to the device: the real trace semantics
(K4), the timing of zone enabling after door replay, `isonground` after a
teleport, and whether a map's own monitor callback agrees with K2.

### B.8 Evidence

#### B.8.1 Android 2.3 builtin tables reconstructed (new)

* Target: `<EVIDENCE>/t6requiem-2.3-apk/extracted/assets/guest/t6zm_guest.elf`,
  SHA-256 `ea0004e48e55d75da037fd951726faf648a9a595f61ae3a8b05a84447ed0eeba`.
* Script: `research/evidence/position-restore/guest23_tables.py`, adapted
  from `research/evidence/extract_guest_tables.py` with the 2.3 constants read
  from `ghidra_copy_image_data` (`0x1007644`): 46,357 copy records at
  `0x183c2b8`, blob base `*(u32*)0x1956be8 = 0x126e238`, fixups at `0x18c63f8`
  (36,724 applied), table bases from the ELF symbols (`functions` `0x2106108`,
  `common_functions` `0x1f33370`, `methods__*`). 2.3 adds an x87 branch for
  10-byte records (`ghidra_is_x87_value`); 9-character NUL-terminated names
  are copied raw, the 25 other 10-byte records are skipped (none is a table
  name).
* Output: `research/evidence/position-restore/guest23-server-builtins.tsv`,
  1,516 rows, SHA-256 `905fcd06…98b9` (full digests in `SHA256SUMS`).
  **The (table, name, builtin id, min, max) set is identical to the 2.1 TSV
  `research/evidence/guest-server-builtins.tsv`** (`diff` empty). The call
  surface proven for 2.1 therefore holds for the 2.3 build on the phone;
  handler addresses differ.

#### B.8.2 Bodies read

`research/evidence/position-restore/guest-2.3-asm/` (guest 2.3):
`Scr_PlayerPhysicsTrace`, `Scr_PhysicsTrace`, `Scr_GroundTrace`,
`PlayerCmd_setOrigin`, `GScr_positionWouldTelefrag`,
`GScr_BoundsWouldTelefrag`, `_Scr_BoundsWouldTelefrag`.
`research/evidence/position-restore/pc-asm/` (PC `t6zm.exe`, SHA-256
`2aff340f…`): `playerphysicstrace` `0x84e5d0` (push `0x820011`, `0x3ff`,
bounds `0xc8176c`/`0xc81778`), `positionwouldtelefrag` `0x84c550`,
`setorigin` `0x821d30`, and the `.rdata` dumps of the bounds
(`-15,-15,0` / `15,15,70`) and of the `1.0f` lift.

#### B.8.3 Stock and map scripts

PC stock tree `artifacts/pc-round-source-recovered/source/patch_zm` (ignored
by git, see `research/gsc-sources.md` (part B)): `_zm.gsc:1396-1531`
(life/kill brushes, playable predicate, monitor), `_zm_utility.gsc:431-474`
(point-in-zone pattern), `_zm_zonemgr.gsc:23-150`,
`_zm_chugabud.gsc:500-540` (stock safe-node search), `_zm_buildables.gsc:767-770`
(`groundtrace` entity contract), `_gameobjects.gsc:655`
(`playerphysicstrace` returns a vector). Converted map:
`artifacts/ccube/gsc/source/zm_ccube_u_waw/maps/mp/waw/_waw2bo2_zm.gsc:46,1395-1440`,
`maps/mp/zm_ccube_u_waw.gsc:572-582`.

#### B.8.4 Repository

`mod/_savequit_generic.gsc:151-155`, `mod/_savequit_restore.gsc:243-246,
339-349, 546-558`, `mod/_savequit_capture.gsc:44-51`,
`mod/_savequit_schema.gsc:37`, `mod/_savequit_deployed.gsc:313-317`.

### B.9 Next three experiments

All three use the shipped mod only (no second mod, no separate pack), on PC
first then on the phone (`adb -s 192.168.1.134:40805`, root
`/sdcard/Emu/pluto_t6_full_game`, dvars read from `players/config_zm.cfg`).

1. **Trace semantics self-test** (`sq_pos_probe_selftest 1`). At the next
   boundary, with the player standing still, run K4/K5 on targets derived
   from the live origin `L`: (a) `L` itself (expected pass, or `self-overlap`
   if the player's body cuts the sweeps, which fixes K1's need), (b) `L - (0,0,40)`
   (inside the floor: expected `hull`), (c) the origin of one *closed*
   `zombie_door` brush model at floor height (expected `hull`: proves brush
   models block the hull trace), (d) `L + (0,0,2000)` (expected `ground` or
   `hull`). Record raw `d`, `u`, `g` per target. Pass criterion: every
   expectation holds on PC and on Android. A false pass on (b) or (c) blocks
   the live mode and reopens §4.
2. **Dry-run on the real save** (`sq_pos_probe 1`): resume the
   `zm_ccube_u_waw` slot of 2026-11-10 (origin `[-127.684, 191.281, 117.148]`)
   and one Green Run save taken behind an opened door. Read
   `sq_diag_position`: verdict, zone touched/enabled (and the poll count
   before enabling), `d`, `u`, `g`. Expected `position-dryrun:pass` for both;
   any refusal is analysed against elo's in-game observation of that spot.
3. **Live acceptance** (`sq_pos_probe 2`, Android): resume the same two saves,
   confirm the player stands at the saved spot facing the saved yaw, stays
   alive more than 6 s (two monitor periods), completes the next round, and
   the next save records the new live origin. Negative case: a test slot whose
   origin is moved 40 units down (written with the existing save tooling)
   must give `position-unproven:hull` and the player at spawn. Only after
   this run does the default of `sq_pos_probe` move from `1` to `2`.

### B.10 Risks and what invalidates them

| Risk | Invalidated by |
| --- | --- |
| T6 collision does not follow the convex start-inside rule (false pass of K4) | Experiment 1 (b)/(c) |
| The player's own body blocks the probe (pass entity none) | Experiment 1 (a); K1 already refuses the near-spawn case |
| Zone enabling after door replay is slower than `ZONE_SETTLE` | Experiment 2 poll count |
| A map installs `level.player_out_of_playable_area_monitor_callback` or its own kill rule | Settle zone check, plus the 6 s survival in experiment 3; per-map extension if needed |
| A mover underfoot missed by the ray (ledge on an elevator) | Accepted residual; movers are at their load position on resume, map extensions own moving parents |
| Script cap (64) exceeded by one more file | Recount in the code card (§6.5) |

### Unverified

* The start-inside / all-solid behaviour of `SV_TraceCapsule` for every T6
  collision kind (brush, patch, terrain, xmodel collision, brush-model
  entity). Argued, not measured: experiment 1.
* Which bodies have content `0x800000` (shared by the probe mask `0x820011`
  and the telefrag mask `0x2800000`); whether the live player's body cuts a
  `playerphysicstrace`.
* The client field tested by `_Scr_BoundsWouldTelefrag` (`<= 9` at
  `0x3de980`) and the meaning of entity type `14`; only "bodies, not world"
  is claimed.
* `groundtrace` result fields beyond the stock `position`/`entity` usage;
  `physicstrace` field set and default mask.
* `isonground()` and `setvelocity()` semantics right after `setorigin`; the
  number of frames the player needs to settle.
* `getgroundent()` return value on world ground.
* PC: only `playerphysicstrace`, `positionwouldtelefrag` and `setorigin`
  bodies were read; other PC rows are registration only.
* That the saved `zm_ccube_u_waw` origin lies in `start_zone`: the volumes are
  brush models whose bounds are not in the extracted map entities.

## Part C: TranZit launch identity and survival sublocations


2026-11-03. Owner: task `e534f76d-bed2-48c7-9ad8-3175ee92b81a`.
Implementation update 2026-11-03: schema v6 stores raw asset, UI mode and location; the map-start gate compares them before restore. Device validation remains open. The original research below describes the evidence and experiments.

### Decision

Use **asset key + effective mode + effective start location**, not mapname alone
and not location alone. The stock dispatch explicitly maps both TranZit and
Bus Depot to location `transit`: their modes differ (`zclassic` versus
`zstandard`). Town and Farm use `town` and `farm`. Diner's Android launch
identity is **not established by this PC corpus**; refuse an unrecognized
combination before restore rather than invent a `diner` alias.

This is an offline-supported design, not Android acceptance. The three ordered
experiments below must establish actual launch values and availability at the
round gate. Version 6 deliberately refuses replay of earlier saves; no migration is provided.

### Evidence boundary and source notation

These are decompiled **PC x86 T6 fastfile script assets**, not decompiled
Android aarch64 code and not proof of which override the port loads.
All line references below are to the actual extracted files under `artifacts/`.
The abbreviated roots are:

- `P = artifacts/pc-round-source-recovered/source/patch_zm/maps/mp`
- `T = artifacts/deployed-replay-transit/source/zm_transit_patch/maps/mp`

Thus `T/zm_transit_gamemodes.gsc:23` means
`artifacts/deployed-replay-transit/source/zm_transit_patch/maps/mp/zm_transit_gamemodes.gsc:23`.
Recovery provenance: `research/gsc-sources.md` (part B),
`research/gsc-sources.md` (part A) and the two corresponding `artifacts/*/manifest.json`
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

### Offline-proven launch matrix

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

### Closed candidate inventory

This table closes the candidate set for this investigation. New candidates
require their own evidence; none of the rejected fallbacks authorizes restore.
Costs describe algorithmic reads, not measured timings. `?` means no static
value is established, not absence or false. Columns list TranZit / Town / Farm /
Bus Depot / Diner / arbitrary mod in that order.

| # | Candidate and expected values | Source and interpretation | Stability / read cost / decision |
|---|---|---|---|
| C1 | `getdvar("mapname")`, `level.script`: common `zm_transit` context for first four; Diner runtime ?, mod package key ? | `P/gametypes_zm/_zm_gametype.gsc:76` uses `level.script` as map name. `research/dlc5.md` (part G), Evidence, documents the mobile-supplied nine-name `mapname` guard and its limits. Shared context cannot separate survival. No independent mapname variant is established here. | Asset scope only; gate timing requires E1. One dvar/field read. Retain base key, reject as sole discriminator. |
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
| C12 | DLC/zone/package key: nine authored DLC5 basenames distinct from stock, arbitrary mod collision unknown; no survival sublocation separation | `research/dlc5.md` (part G), Evidence (manifest `research/evidence/map-key-dlcs.json`); mobile-supplied `zzz_protoround` mapname read :11, guard :13, callback :16 as recovered there | One base-key read; loader assignment and mount provenance not established by basename. Folder `dlc5` collides across nine maps. E3; never substitute package folder for sublocation. |

### Proposed save identity and refusal point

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

### Unverified

No device experiment below has been run by this task. Each proposed probe is
a separate, explicitly planned test-run change, not permission to deploy now.
Log with `logprint` into the active match's `games_mp.log`; use tagged lines
with build/package digest, launch label, stage and timestamp. Represent
undefined fields explicitly, guard all flags/fields, and do not initialize
missing game state just to inspect it. Do not alter launch dvars during a run.

#### E1 (first): launch-key and timing matrix, C1-C6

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

#### E2 (second): consequences and negative discriminants, C7-C11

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

#### E3 (third): custom/DLC identity and safe mismatch

For C12 write the C1-C6 diagnostic records on two launches of the same DLC5
map, then a different DLC5 map, recording loaded package/zone paths when the
loader exposes them. Repeat with an intentionally missing context signal in a
controlled custom-map fixture. Read raw and effective values and package
hashes; require stable distinct keys or leave provider unverified. Never assign
a package from its display name alone. This extends the three loader tests in
`research/dlc5.md` (part G), it does not claim they already passed.

Once a future implementation exists, use copies of a committed save to test
TranZit -> Town/Farm/Bus Depot/Diner, reverse direction, and absent-provider
cases. Read refusal logs before any restore-entry marker, confirm no player or
world replay and no forced lobby exit, then verify the original committed
payload/generation is unchanged and still resumes in its matching launch.
These are acceptance requirements; this document fixes neither the measured
failure nor the Android implementation.

## Part D: Initialized launch identity and inter-round prompt cache


Owned by task `6b52ff7c-3651-4b71-9bc1-85be14feb648`.
Scope: shared PC/Android GSC integration; no engine or generic-power change.

### Reported device evidence

The task brief reports a Factory committed slot
`10_zm_factory_8_zclassic_7_factory`, generation 1, followed by a launch without
RESUME / NEW GAME. In that run `sq_diag_map` was `zm_factory`, while
`sq_diag_warn` named `no-save-for-launch: 11_zm_highrise_8_zclassic_7_rooftop`.
These are transcribed observations from the brief, not a new device capture.

### Source evidence and fix

- `mod/_savequit_integration.gsc::launch_identity`: previously returned any
  cached tuple. It now rejects a cached asset different from `map_key()` and
  retries `live_launch()`, accepting only the current asset.
- `mod/_savequit_main.gsc::sq_map_start_hold`: the startup choice runs **before**
  the stock wait callback and `integration::map_start`. Refreshing only inside
  `map_start` would therefore leave the missing-menu bug intact. The hook now
  calls `refresh_launch` before `provider::hold_choice`.
- `mod/_savequit_integration.gsc::map_start`: explicitly refreshes again after
  the stock callback. Slot lookup and payload equality use that refreshed tuple.
- `refresh_launch` overwrites the previous tuple even on an unreadable live
  value. It caches `has_readable_save(slot_key())` as `rt.save_known`; another
  refresh with the same tuple reuses that answer. A changed tuple invalidates
  the answer and scans for the new identity.
- `active` previously called `has_readable_save`, which invokes
  `_savequit_listing::saves`. It now reads only the runtime flag. An unresolved
  flag keeps an unanswered intent inert until the initialized gate runs.
- `round_boundary` marks the flag present only after a successful real store
  write; diagnostic skipped writes do not change it. `final_death` clears it
  after successful destruction. The existing writes counter still distinguishes
  this run's own save from an unanswered pre-existing save.

### Executable offline evidence

`tools/lib/gsc_storage_tests.py` covers foreign-asset rejection, a stale
same-asset location refreshed directly by `map_start`, refreshed slot lookup
and payload restore, unanswered existing-save protection, fresh-run prompt
arming, expiry, and a following prompt after the first write.

`tools/lib/provider_tests.py::test_gate_refreshes_factory_identity_before_opening_menu`
executes the actual gate, provider, HUD and store with stale Factory/rooftop,
Die Rise/rooftop and unchanged Factory/factory tuples. It checks that the choice
opens before entry and that RESUME reaches the restore callback.

`tools/lib/gsc_offline.js` records each prompt arm's exact `getdvar` calls.
The new prompt tests require an empty list, including marker/metadata reads,
and inspect the flag changing from absent to present after the write. Direct
seam fixtures now prepare the initialized launch gate by default; `raw_launch`
opts out for early-cache tests. No replacement of `active` or store algorithms
is used.

### Unverified

No deployment or game launch is part of this task. PC and Android acceptance of
the corrected menu and reduction of the pre-prompt stall remain open. The
separate write/flush stall is outside this fix. The reported device dvars have
not been independently recollected here.

### Regression sensitivity

Five independent source mutations were exercised in a disposable copy of `mod/`
and the offline harness (the task worktree was not modified for this check):

1. Removing the cached-asset guard reproduces the wrong
   `11_zm_highrise_8_zclassic_7_rooftop` key instead of Factory's key.
2. Removing the pre-choice refresh bypasses the startup menu.
3. Replacing the `map_start` refresh with `launch_identity` refuses the Factory
   restore with the stale same-asset location.
4. Restoring `active`'s store scan causes the prompt read-counter assertion to
   fail (slot reads occur).
5. Removing the successful-write flag update leaves `save_known` false and fails
   the post-write cache assertion.

Each mutation produced its expected assertion failure; restoring the fixes made
all five tests pass. No missing-input or harness exception counted as evidence.

### Verification result (2026-11-05)

- `timeout 600 tools/test_roundtrip`: **407 tests passed**, 178.858 s.
- `timeout 600 tools/test_mod_builtins.py`: **27 tests passed**; the shared
  scripts still resolve against the Android guest call tables.
- `timeout 600 tools/build_mod.sh --compile-gsc`: **44 scripts compiled**, full
  package built; linker reported **0 warnings, 0 errors**.
- `git diff --check`: clean.
- `mod.iwd` SHA-256:
  `1b1ad0d0a9250d3c67dc99b7b97b18b18493ee709ec8c9e07f6d4183ee218885`.

The first full run exposed the restore-status probe's hand-built partial runtime
(`{entered, restored}`): the real gate refresh needs the normal runtime fields.
The harness now calls the real `integration::install` for that probe before its
stubbed restore callback. The full passing run above includes this fixture fix
and all six new tests. The game runtime allocation was not changed.
