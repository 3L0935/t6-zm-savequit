# Deployed buildables: stock PC replay boundary

Owner: owl. Investigated 2026-11-02. This document refines the deployed-equipment
paragraph of `buildables.md` at commit `25f9535`; it does not supersede its other
construction findings. Scope: TranZit turbine creation, ownership, lifetime and
shared identity. Quest branch re-entry is a separate investigation.

## Evidence identity and coverage

All findings below are **static PC x86 T6 GSC bytecode decompilation**. No game
was launched, no native runtime observed, and no Android parity established.
The pre-existing core extraction is `artifacts/pc-round-source-recovered/`.
The old `artifacts/buildables-evidence/` map extraction was absent here; a new
read-only extraction into `artifacts/deployed-replay-transit/` returned **97
scripts, zero errors**, with unchanged before/after FF digests in its manifest.

Reproduction (output directory must not exist):

```sh
python3 tools/gsc_sources.py \
  --unlinker /home/elo/.local/share/t6-savequit/tools/oat/Unlinker \
  --gsc-tool /home/elo/.local/share/t6-savequit/tools/gsc/gsc-tool \
  --output artifacts/deployed-replay-transit \
  /home/elo/SSD2TB/Games/pluto_t6_full_game/zone/all/zm_transit.ff \
  /home/elo/SSD2TB/Games/pluto_t6_full_game/zone/all/zm_transit_patch.ff
```

`research/gsc-sources.md` describes the extraction/export-table checks. Evidence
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

## 1. Registration and prerequisites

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

## 2. Exact normal placement call order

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

### Player watcher and map callback are both required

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

## 3. Stock shortcut usable by a restore, and its limits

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

### Operational state belongs partly to the player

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

## 4. Multiple/shared instances and a persistent identity contract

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

## 5. Listener surface touching quests (re-entry deliberately not claimed)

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

## Unverified

- No PC runtime replay, scheduler ordering, idempotence, readiness barrier or
  snapshot-ID collision test. Static entry points are established; a supported
  restore implementation is not.
- No Android/Wii U script-body match or in-game validation. The Android extraction
  `/tmp/opencode/t6/apk` is absent on this host at investigation time. PC bytecode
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
