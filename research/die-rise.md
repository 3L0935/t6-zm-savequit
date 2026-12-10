# Die Rise (zm_highrise): mechanics, adapter design, step 2

Die Rise stock mechanics and the staged adapter design. Part C (step 2) amends part B where they disagree.

This file merges former standalone research documents, one part each. Section numbers carry the part letter (`§B.3` is section 3 of part B); a bare `§n` inside a part refers to that part. Short aliases defined in a part preamble (for example **AF**, **AL**) keep pointing at the part they name.

| Part | Former file | Subject |
|---|---|---|
| A | `die-rise-mechanics.md` | Die Rise mechanics and capture model |
| B | `die-rise-adapter-design.md` | Die Rise adapter design |
| C | `die-rise-step2-design.md` | Die Rise step 2: power, switch, elevators and machines |

## Part A: Die Rise mechanics and capture model


Research date: 2026-11-05. Task: 254a877f-01d1-406e-b5d8-dba933532084.
Scope: solo, inter-round adapter design; no mod changes, deployment or game run.

### Evidence boundary and notation

This is static analysis of recovered **PC T6 x86** stock GSC/CSC, not an
observation of the Android aarch64 runtime. All paths below are repository
relative. Abbreviations used in the citations:

- `H/` = `artifacts/map-compatibility/source/zm_highrise_patch/`
- `P/` = `artifacts/pc-round-source-recovered/source/patch_zm/`
- `E` = `H/maps/mp/zm_highrise_elevators.gsc`
- `M` = `H/maps/mp/zm_highrise.gsc`
- `C` = `H/maps/mp/zm_highrise_classic.gsc`
- `B` = `H/maps/mp/zm_highrise_buildables.gsc`
- `S` = `H/maps/mp/zombies/_zm_equip_springpad.gsc`

These are xensik/gsc-tool decompilations (headers at each file:1-2).
Relevant server and client scripts are present; map entity/struct values not
contained in those scripts remain **NE** (not established). Android launch dvars
were measured separately on 2026-11-05 (see "Launch identity" below). No REA
binary session was needed for this source-only question.
The sibling `raw/` and `assembly/` trees retain compiled/disassembled inputs.

### Launch identity

The zone manifest
`artifacts/map-compatibility/raw/zm_highrise_patch/zone_source/zm_highrise_patch.zone:5-12`
identifies `zm_highrise_patch` and its `zm_highrise` data dependency.
`H/maps/mp/zm_highrise_gamemodes.gsc:11-15` registers `zclassic`, with
location `rooftop`, against this map's classic precache/main callbacks;
`C:42` calls `setup_standard_objects("rooftop")`.
Thus the launch tuple is `zm_highrise` / `zclassic` / `rooftop`: registered by
the stock PC x86 dispatch, then measured concordant on the Android port on
2026-11-05 at script init and at the start of round 1
([measurement](evidence/die-rise-android-launch-2026-11-05.md)). Those two
instants are the whole measurement; later transitions such as elevator floors
are not covered. Launch discriminants beyond the five measured identity fields
remain NE.

### Sourced mechanics

| Mechanic | Stock evidence and consequence |
| --- | --- |
| Elevator identity | `E:291-300` sets `.name = elevatorname`, stores `level.elevators["bldg" + elevatorname]`, resolves `elevator_bldg<name>_body`. `C:56-72` initializes **1b, 1c, 1d, 3, 3b, 3c, 3d**. In particular the source key is `bldg3`, not an invented `bldg3a`. Trigger volumes elsewhere use `elevator_3a` (`E:154-163`); do not conflate those namespaces. |
| Floors/state | `E:312-354` associates body trigger, `current_level`, `starting_floor`, floor records by `script_location`, paths, `starting_position`, optional forced floor/origin offset. `E:482-501` cycles floor indexes and consumes a forced override. `E:85-103` records `door_state`; `E:526-531` records `is_moving` and PaP `level.pap_moving`. `E:615-688` handles departing/next level, paths, movement and movedone. These are live controller fields, not required saved coordinates. |
| Initial elevator variant | `C:54-72` raises bldg3b by 8 and randomly chooses between the bldg3/bldg3b starting-floor variants, including -1264 offset. This is separate from machine assignment randomness. |
| Distribution timing | `M:192-194` runs `init_elevator_perks` before `_zm::init`; `C:91-94` waits `start_zombie_round_logic`, then launches `random_elevator_perks`. Assignment is initialization work in these bodies, not a per-round draw. |
| Green building | `E:746-766,788-820`: Quick Revive uses the `force_quick_revive` target struct first; Who's Who (`specialty_finalstand`) and Speed Cola (`specialty_fastreload`) exchange order, and remaining green structs are shuffled. Quick Revive is forced, not freely randomized over all seven elevators. Actual forced elevator key is NE without entity data/runtime. |
| Blue building | `E:767-786,802-821`: Mule Kick, Juggernog, Double Tap and PaP are shuffled within the blue pool; green/blue slot groups remain separate (`script_parameters` containing `bldg1` selects green). No cross-building arbitrary permutation. |
| Machine-to-elevator anchor | `E:790-796` copies `script_parameters` and resolves `script_linkent = getent("elevator_" + parameters + "_body")`; `E:823-837` installs model, perk identity and activation notify on override structs. `E:964-985` resolves machine targetname to that struct's linked entity. Capture this observed relationship, never rerun the random selection. |
| Perk linkage | `E:840-885`: purchase trigger links to machine, bump links to machine, clip is deleted; machine links to elevator. Body gets `perk_type`. Machine gets `_linked_ent`, `_linked_ent_moves`, `_linked_ent_offset`; Quick Revive also gets level linkage fields. Moving the linked body carries the machine/trigger assembly. |
| PaP linkage and use | `E:888-912` resolves `specialty_weapupgrade` trigger, offsets/links it to machine, deletes clip, links machine to elevator and sets body `perk_type`. This branch does not set the perk `_linked_ent*` fields: capture PaP via override struct/link entity, not a perk-only field assumption. `E:514-520` delays departure during `pack_machine_in_use`; `P/maps/mp/zombies/_zm_perks.gsc:563` checks `pap_moving`. `C:139-204` makes the visible upgrade weapon follow machine Z during animation. |
| Power | `P/maps/mp/zombies/_zm.gsc:1133` initializes `power_on`; `P/common_scripts/utility.gsc:672-692` initializes an unspecified flag value to zero. `M:1112-1140` waits once on `use_elec_switch`, rotates `elec_switch`, unpauses perks, emits `electric_door`, client `power_on`, and sets flag `power_on`. No OFF loop in this switch body. `M:1089` gates zone_blue_level4b on power. |
| Power and elevators | `E:576-605`: wait for `perks_ready`, then wait for power except solo Quick Revive. `B:268-273` also gates elevator-key prompts on power. OFF/ON is sufficient for this stock switch's persistent progression; a replay must preserve its notifications and effects, not just assign a flag. |
| Quick Revive depletion | `E:28-55` waits for `revive_off`/`revive_hide`, locks/closes doors, unlinks and lowers the trigger by 10000, waits `revive_on`, then restores cached relative offsets and links. Depleted/available is distinct from temporary arrival at a floor; preserve the existing revive-use counter as well as assignment. |
| Trample Steam | `B:14-40,86-89` declares `springpad_zm`, four pieces, bench and `equip_springpad_zm`. `S:20` registers equipment callbacks. `S:117-155` creates placed/dropped equipment, transfers `springpad_kills`, sets pickup and attack callback. Same framework family as TranZit, different callbacks and behavior. |
| Sliquifier | `B:23-56,91-101` declares four-part `slipgun_zm`, on-buy and on-use callbacks; persistent bench argument is 2 normally, 1 under optional `slipgun_as_equipment`. `B:144-161` notifies `slipgun_bought`, then enables `zombie_include_weapons["slipgun_zm"]` and `.is_in_box` on first purchase. **Box unlock is first bench take, not merely craft completion or a loss event.** `M:935,947-948` initially excludes it and registers quota one. `P/maps/mp/zombies/_zm_weapons.gsc:725-783` counts holders/upgrades, PaP and chest presentations for quota. Loss removes a holder; box-unlocked remains a separate persistent fact. |
| Keys | `B:23-84,103-118` declares keys_zm/ekeys_zm sharing a key piece with four instances; benches target escape-pod or elevator consoles. `B:283-298` sets `force_starting_floor` and notifies `forcego`. These are not ordinary independent workbenches. |
| Quest buildable | `B:23-84,139-142` includes four-piece `sq_common` outside difficulty zero, hides its table model and stores `level.sq_buildable`. A springpad/Sliquifier-only adapter must explicitly report quest-state omission. |
| Dropped parts on elevators | `B:120-137,300-324` routes pickup/drop through map callbacks: model linked to player's elevator, `linked_to_elevator`, unitrigger `link_parent`, then unlink on pickup. World coordinates alone are insufficient on moving platforms. |
| Escape pod | `C:642-645,670-811` is a separate bldg1a controller with home origin, state, animation, blockers, path links, falling and reset (`escape_pod_needs_reset`). It is not an eighth perk elevator. Keys reset it (`B:196-199`). |
| Client effects | `H/clientscripts/mp/zm_highrise_classic.csc:13-18,34-94` initializes client buildables and floor indicators; `:98-146` handles escape-pod FX. `H/clientscripts/mp/zm_highrise_buildables.csc:8-16` includes springpad/keys client buildables. Server-only relinking is not evidence that indicator/FX state remains correct after replay. |

### Stock grants: what the map gives for free

The map grants a few items without any player purchase. They reach the same
getters the generic capture reads, so an adapter that treats them as progression
refuses every honest save. Audit of every grant in the recovered sources,
checked against `_savequit_capture.gsc` and `_savequit_highrise.gsc::validate`:

| Grant | Source | Captured? | Adapter treatment |
| --- | --- | --- | --- |
| `specialty_fastmantle` | `C:113` (player connect), `C:126` (post-respawn), wired at `C:32-33` | yes, `player getperks()` | `stock_perks()`; accepted without a provider row or a machine; restore re-gives it with `setperk`, never `give_perk` |
| `knife_zm` melee | `M:667` (`givecustomloadout`) | yes, melee | no special case: `M:793-796` registers it in `level.zombie_melee_weapon_list`, so `validate` accepts it |
| `frag_grenade_zm` lethal | `M:787-788` (`offhand_weapon_overrride`: `register_lethal_grenade_for_level` then `level.zombie_lethal_grenade_player_init`) | no | the v6 schema has no lethal/tactical field, so it can never be mistaken for progression. Whether the restore's `takeallweapons()` (`_savequit_restore.gsc::restore_weapons()`) also removes the offhand is **not verified in game**: open risk, not a claim |
| `sticky_grenade_zm`, `cymbal_monkey_zm`, `emp_grenade_zm`, `claymore_zm` offhand | `M:789-792` (`register_lethal_grenade_for_level`, `register_tactical_grenade_for_level`, `register_placeable_mine_for_level`) | no | registered offhand/placeable identities only; v6 carries none of them, and the offhand question above stays open |
| `death_throe_zm` | `M:759` (`fall_down` thread, the falling animation — not the spawn loadout) | no | v6 has no lethal field; it is a fall-animation grant, never a spawn-loadout identity |
| `equip_springpad_zm` | `M:797` (`register_equipment_for_level`), `M:985` (`include_equipment`) | only when held (`equipment_ids`) | accepted because the id is in the live `level.zombie_equipment_list`; not a spawn grant (`M:798` sets `level.zombie_equipment_player_init = undefined`) |
| `slipgun_zm` optional equipment | `M:797-801`, `M:985-988` | only when held | same, conditional on `level.slipgun_as_equipment` |
| `unsetperk` quickrevive / finalstand | `C:307-310` | n/a | removal only; no restore treatment |

`player getperks()` is the engine's `PlayerCmd_GetPerks`, and the map's grant is
`PlayerCmd_SetPerk` in the PC client (`t6zm.exe`, image base `0x400000`, sha256
`2aff340f…afc3`): `PlayerCmd_SetPerk` `0x828740`, `PlayerCmd_GetPerks`
`0x828900`. A stock perk is accepted **outside** the machine allowlist on
purpose: `specialty_fastmantle` has no provider/HUD row and no elevator machine,
and putting it in `highrise_perks()` would demand a `perk_entry` line it cannot
have.

#### Character grant: shared socle, never a Die Rise stock perk

`survival_init()` sets `level.use_female_animations = 1` (`M:52-58`), and
`case 2` of the character switch calls `set_player_is_female(1)`
(`M:1178-1186`) for the farmgirl. `set_player_is_female()` then
`setperk`s `specialty_gpsjammer` (`P/maps/mp/zombies/_zm_utility.gsc:4679-4686`),
a real carried perk credited by `perk_gpsjammer_immune_kills`
(`P/maps/mp/_challenges.gsc:852-853`). Solo draws the character index at random
(`M:1231-1245`), so one match in four reports it from `getperks()`.

This is **character state, not map socle and not a purchase**: it belongs to the
live draw, so every save drops it and the readback excludes it on both sides
(`_savequit_schema::character_perks()`, one declaration read by
`_savequit_capture::perk_ids`, `_savequit_restore::sync_perks` and
`verify_player`). It must **not** be added to `stock_perks()`: that table is for
grants this map alone makes, while any map with a female model gets this one.

### Minimal proposed capture (design, not implemented)

Use a versioned Die Rise payload under the generic map-owned state, with:

1. Source/observed launch identity; power OFF/ON.
2. Seven machine records: stable **elevator key + machine identity + persistent
   availability**. Read the override struct's script_linkent/body association,
   cross-check body perk_type, enforce one machine per elevator, and preserve
   the green/blue partition and forced Quick Revive assignment. Machine IDs are
   the stock perk specialties, including `specialty_weapupgrade` for PaP.
3. Availability distinguishes enabled, power-disabled, and revive-exhausted
   where applicable. Power-disabled may be derived from power and solo revive
   rules; do not store ordinary doors-open or 'at this floor' as persistent
   machine availability. Buying a perk does not consume its vending machine.
   Player perks and revive exhaustion remain player/progression state, not a
   universal machine 'taken' boolean (`E:28-55,598-605`).
4. Sliquifier: per-piece bench progress, **built + first_taken/box_unlocked**;
   ownership/ammo from generic player weapons. For solo, unlocked plus absent
   from inventory represents lost/no longer held only when no PaP/chest/ground
   transfer is in flight. Do not infer unlock from built, or clear it on loss.
5. Trample Steam bench pieces, carried equipment and deployed instance state
   through a separately verified springpad replay contract. Key instances,
   carried parts and quest progression require their own explicit coverage or
   named refusal, not silent omission.

**No elevator XYZ, floor, movement timer, route phase or door animation is in
the saved machine anchor.** After resume the stock elevators may be at different
floors; the same machines must belong to the same elevators. This satisfies
the explicit requirement without trying to serialize controller locals.
Relative machine mounting geometry can be reconstructed from fresh stock
anchors; that is distinct from saving the elevator's old world position.

A player saved on a roof/platform cannot safely receive their old absolute XYZ
while the elevator restarts elsewhere. Candidate policy: resolve the saved
platform identity to a safe fresh floor/landing and report the approximation;
otherwise refuse. The same applies to loose parts and deployed equipment on a
platform. This policy is proposed, not accepted or tested. PaP processing,
Who's Who corpse/revive state, escape-pod travel/reset, keys and quest state
are not represented by the seven-machine model. Inter-round timing alone does
not exclude them: reject busy states until their contracts exist.

### Replay traps and reusable work

- **Initialization timing:** assignment exists before `_zm::init`, physical
  linking after `start_zombie_round_logic`, movement after `perks_ready`.
  The current round gate may therefore block the very linkage readiness needed
  for restore. Establish ordering before selecting an interception seam.
  Preferred design experiment: inject saved assignment before machine creation;
  a late migration must relocate every trigger, bump and revive linkage too.
- **Controller locals:** `E:568-694` has persistent local `next`, waits and an
  infinite loop with no top-level endon. `forcego` interrupts specific waits
  (`E:503-505,684`), not the controller itself. Do not invent a kill notify,
  launch duplicate controllers, or mutate body fields and assume local route
  state was synchronized. Let stock own motion after assignment reconciliation.
- **Private/export status:** the recovered assembly declares
  `sub:init_elevator_perks 0 0` at line 2838 and
  `sub:random_elevator_perks 0 0` at 3470 in
  `artifacts/map-compatibility/assembly/zm_highrise_patch/maps/mp/zm_highrise_elevators.gscasm`.
  No `private` keyword occurs in that map's recovered assembly files. This is
  not a runtime proof of getfunction/replacefunc reachability on Android;
  Nuketown's interception problem must not be assumed solved here.
- **Offset accumulation is concrete:** `C:54-55` raises bldg3b; `E:869-872`
  raises that machine and applies forward offset (`E:915-945`); PaP shifts its
  trigger at `E:895-898`. Recalling random_elevator_perks on already linked
  machines compounds offsets. Rebuild from fresh anchors once, never add a
  correction to an already corrected saved world position.
- **Reuse:** generic player/round/schema/diagnostics and identity-keyed world
  planning are suitable foundations. TranZit supplies the stock bench replay
  pattern, readiness checks and explicit unsupported-state reports; Nuketown
  supplies machine identity/state reconciliation and single-owner reasoning.
  Neither supplies elevator mounting or a ready Die Rise power replay.
- **Not reusable as-is:** `mod/_savequit_buildables_replay.gsc:4-13,73-77`
  rejects nonstandard piece pickup callbacks; its exception at `:17-42` is
  explicitly TranZit turbine. Die Rise uses onpickup_common (`B:129-137`),
  and Sliquifier has an onuse callback. New coverage requires deliberate
  callback verification, not bypassing the guard. TranZit powerswitch crafting
  does not apply to Die Rise's pre-existing switch.

### Unverified

#### Non verifie — source gaps versus device evidence

Source-established: initialization assignment, stable elevator keys, linkage,
switch effects and buildable callbacks above. Entity-data values for the forced
revive elevator, concrete slot transforms and complete physical console layout
are NE. Android actual map/mode/location/start-location, source parity,
function export/interception timing, real linkage safety, power replay and
springpad replay are NE. No PC or Android session was launched by this task.
The proposed payload is not an accepted schema or a functioning adapter.

The offhand loadout is an **open risk, not a claim**: `frag_grenade_zm` is the
spawn lethal (`M:787-788`) and `sticky_grenade_zm`, `cymbal_monkey_zm`,
`emp_grenade_zm` and `claymore_zm` are registered as offhand identities
(`M:789-792`), but the v6 schema carries no lethal/tactical/placeable field.
After a resume, whether `takeallweapons()`
(`_savequit_restore.gsc::restore_weapons()`) also clears the offhand is **NE**: it must be observed
in game before claiming the spawn offhand survives a resume untouched.

#### Work order and next three experiments

1. **Readiness and identity probe (future separately planned run):** record
   Android launch dvars, all level.elevators keys/body targetnames, override
   script_parameters/script_linkent and machine identities; log preinit,
   start_zombie_round_logic/perks_ready ordering against the savequit gate.
   Repeat launches to prove randomized assignments and forced revive anchor.
2. **Assignment reconciliation experiment:** offline harness first, then a
   separately planned Android probe. Restore two different valid permutations
   before movement; assert a bijection, trigger/bump/QR associations, unchanged
   mounting offsets after repeated resumes, and stock movement/PaP behavior.
   Test power OFF/ON and depleted revive; never claim native export access from
   the assembly alone. This settles whether an early interception is required.
3. **Buildable/power experiment:** audit callback dispatch and run offline
   round-trip cases for partial/full/first-taken/lost Sliquifier, Trample Steam
   bench/carried/deployed, keys and moving-platform refusals. Only then plan
   device saves for each supported case, including power notifications, quota
   and box eligibility after loss. Escape pod and quest state remain explicitly
   refused/uncovered until their own model is proved.

Deliverable complete as a static research report; Android acceptance and an
adapter implementation remain open. Calling this map the simplest supported
next map is a planning judgment, not a result established by these sources.

## Part B: Die Rise adapter design


Date: 2026-11-05. Task: 9098672e-dbe4-4192-935d-3361e4a4fc0c.
Status: implementation specification; no mod code, deployment or runtime acceptance.
> **Amended 2026-11-05 (task 168fed0b):** [die-rise.md](die-rise.md#part-c-die-rise-step-2-power-switch-elevators-and-machines)
> §8 replaces, with source evidence, the per-machine `state`, the `elevators` list
> shape, the stored `sliquifier.built`, the OFF->ON receiver and the pre-`_zm::init`
> seam (now a pre-linkage window), and degrades an unreplayable machine layout
> to a named warning. Everything else below stands.

Owner: owl. This document owns design decisions; [die-rise.md](die-rise.md#part-a-die-rise-mechanics-and-capture-model)
continues to own the stock audit and its source citations.

### Evidence and decisions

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

### B.1 Capture contract and compatibility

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

### B.2 Replay algorithm and ownership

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

### B.3 Implementation rules from the traps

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

### B.4 Coverage, warnings and refusals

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

### B.5 Deliverable stages and release gates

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

### B.6 Reuse and refactor decision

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

### B.7 Tests to write before implementation is accepted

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

### Unverified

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


### Static registry integration (iteration 6)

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

## Part C: Die Rise step 2: power, switch, elevators and machines


Date: 2026-11-05. Task: 168fed0b-cd3f-40c6-b874-a88fc59a0e5a. Owner: owl.
Status: research and design only. No mod code, no test, no deployment, no game run.

**Implementation status (2026-11-05, task 4ba97dde, forge):** lot 1 and the
layout replay of lot 3 are implemented together, offline only (no game run, no
deployment). Code: `mod/_savequit_highrise_format.gsc` (payload),
`mod/_savequit_highrise_machines.gsc` (Die Rise layout read and init replay),
`mod/_savequit_highrise_power.gsc` (switch replay), the reusable
`mod/_savequit_anchor_layout.gsc`, wired by `mod/_savequit_highrise.gsc`.
Tests: `tools/lib/highrise_world_tests.py`. The owner's decision on Q2bis is
recorded in that section; the reuse contract is in "Reusing the anchor layout
module" below. Lot 2 (benches) is unchanged.

This document extends [die-rise.md](die-rise.md#part-b-die-rise-adapter-design)
(stage plan, fail-closed rules) and relies on the stock audit in
[die-rise.md](die-rise.md#part-a-die-rise-mechanics-and-capture-model). Section 8 lists the points
where it **amends** the earlier design. The amendment always comes from a
source fact found here. It is not a change of product goal.

### Evidence boundary and notation

All stock facts below are **PC T6 x86 GSC/CSC**, decompiled by xensik/gsc-tool
(header line 1-2 of each file). None of them proves Android aarch64 parity.
The only Die Rise runtime measurement so far is the launch identity
([evidence](evidence/die-rise-android-launch-2026-11-05.md)).

Aliases (repository-relative, under the gitignored `artifacts/`):

- `M` = `artifacts/map-compatibility/source/zm_highrise_patch/maps/mp/zm_highrise.gsc`
- `C` = `…/zm_highrise_patch/maps/mp/zm_highrise_classic.gsc`
- `E` = `…/zm_highrise_patch/maps/mp/zm_highrise_elevators.gsc`
- `B` = `…/zm_highrise_patch/maps/mp/zm_highrise_buildables.gsc`
- `HC` = `…/zm_highrise_patch/clientscripts/mp/zm_highrise.csc`
- `Z` = `artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/zombies/_zm.gsc`
- `ZP` = `…/patch_zm/maps/mp/zombies/_zm_perks.gsc`
- `ZW` = `…/patch_zm/maps/mp/zombies/_zm_power.gsc`
- `ZB` = `…/patch_zm/maps/mp/zombies/_zm_buildables.gsc`
- `ZG` = `…/patch_zm/maps/mp/zombies/_zm_game_module.gsc`
- `ZC` = `…/patch_zm/clientscripts/mp/zombies/_zm.csc`
- `U` = `…/patch_zm/common_scripts/utility.gsc`

Tags: **[P]** stated by the cited source body. **[D]** my deduction from
several [P] facts (the reasoning is given). **[H]** hypothesis that needs a
measurement. **[NE]** not established.

---

### Q1. Power: restore the capability without the player pressing the switch

#### What the stock handler does

`M:243` starts `electric_switch()` as a thread from map `main()`. Its body
(`M:1112-1140`) runs these steps:

| Line | Effect | Replay decision |
| --- | --- | --- |
| 1114-1118 | resolves `use_elec_switch` / `elec_switch`, makes the lever notsolid, sets the hint, makes the trigger visible | already done on the fresh map |
| 1119 | `trig waittill("trigger", user)` | **entry point of the replay** |
| 1120 | `trig setinvisibletoall()`: the prompt disappears | replay (otherwise a later press re-runs the handler) |
| 1121 | `rotateroll(-90, 0.3)`: lever visual | replay |
| 1122-1123 | two lever sounds | replayed by the stock route; cosmetic |
| 1125-1126 | `user` VO "power on", only `if (isdefined(user))` | **omit** (send no `user`) |
| 1128 | `perk_unpause_all_perks()` | replay (stock order; no-op at resume, see below) |
| 1129 | waits `rotatedone` | stock |
| 1130-1133 | `switch_sparks` FX at a hardcoded position | replayed by the stock route; cosmetic |
| 1134 | `zmb_turn_on` sound | cosmetic |
| 1135 | `level notify("electric_door")` | replay; no listener found in `M`/`C`/`E`/`B` or in `patch_zm` (only `case "electric_door"` script_noteworthy tests in `_zm_blockers.gsc:540,606`) |
| 1136 | `clientnotify("power_on")`: client lights and fog (`HC:208-229`, waits `"power_on"`) | replay |
| 1137 | `flag_set("power_on")` | replay; this is the capability itself |
| 1138-1139 | `stop_exploder(10)`, `exploder(11)`: lighting | replay |

**[P] What the flag drives.** `flag_set` writes `level.flag` and notifies the
level (`U:706-714`). These consumers wake up:

- global power: `ZW:43-51` `watch_global_power` →
  `set_global_power(1)` (`ZW:365-380`). It calls each powered item's
  `power_on_func` once (`ZW:382-396`), with a `wait_network_frame()` between items.
  Perk items are built from `zombie_vending` triggers (`ZW:54-66`). Their
  `perk_power_on` notifies `<vendingnotify>_on` and calls `perk_unpause`
  (`ZW:605-612`). For PaP, `pap_power_on` notifies `Pack_A_Punch_on`
  (`ZW:654-661`). Electric doors go through `door_power_on` (`ZW:76-98`).
- zone `zone_blue_level4b` (`M:1089`, `enable_zone_on_flag`).
- every perk elevator except solo QR leaves its first floor only after power
  (`E:597-603`). Co-op QR also waits (`E:690-691`).
- elevator-key prompts are hidden while power is off (`B:268-273`).
- `survivor_vox` (`M:1715`), quest VO (`zm_highrise_sq.gsc:242`), and the
  "power off until round 10" achievement (`zm_highrise_achievement.gsc:138-146`).

**[P] Die Rise never turns power off.** There is no OFF loop in the handler
and no `flag_clear("power_on")` in the Die Rise tree (grep over
`zm_highrise_patch`, no hit). `perk_pause` is reached only from
`perk_power_off` (`ZW:614-631`), which runs only when the global flag is
cleared (`ZW:49-50`).

**[D] "Perk unpause first" is not an ordering constraint at resume.**
`perk_unpause` acts only on a player whose `disabled_perks[perk]` is set
(`ZP:2673-2700`). `disabled_perks` is written only by `perk_pause`
(`ZP:2633-2671`), and that never runs on Die Rise (previous point). A player
whose perks come back from the generic socle before power is replayed
therefore has no paused perk. `M:1128` and `ZW:611` are no-ops for that
player, whatever the order. What actually turns the **machines** on is the
`ZW` cascade above, not `M:1128`. The requirement that stays: never call
`perk_pause*`, and never clear the flag.

#### Recommended route: wake the stock switch thread once

```
trig = getent("use_elec_switch", "targetname");
trig notify("trigger");          // no user argument → M:1125 skips the VO
```

Why this route:

1. **[D] The listener is ready before any mod code runs.** `M:243` threads
   `electric_switch`. `M:1114-1119` has no wait before the `waittill`, so the
   thread is waiting in the same frame, inside map `main()`. Plutonium's
   documented order runs custom `init()` after map main
   ([plutonium-gsc-api.md:200-202](plutonium-gsc-api.md)). The resume runs
   even later (Q6). [H] on Android: the order custom main → map main → init
   is documented for PC only.
2. **[P] Precedents.** The project already replays TranZit power with
   `trigger notify("trigger", who)` (`mod/_savequit_transit_power.gsc:97-98`).
   Debris uses the same form (`mod/_savequit_restore.gsc:462`). A stock
   argument-less form exists (`zm_transit_dr.gsc:501`, `trig notify( "trigger" )`).
   [H] The `waittill("trigger", user)` receiver gets `undefined` when no
   argument is sent. If that fails offline or on the guest, pass the player:
   the only extra effect is one VO line.
3. **It runs every effect in the table in the stock order, exactly once.**
   No extra copy of the switch thread, no flag write, no partial
   notifications. This matches the earlier design rule in
   die-rise.md §B.2 step 6.

**Why not the generic primitive `turn_power_on_and_open_doors`** (`ZG:119-138`)?
**[P]** It sets two door fields that Die Rise never sets
(`local_doors_stay_open`, `power_local_doors_globally`). It sets clientfield
`zombie_power_on` (the client callback notifies `ZPO`: `ZC:56,584-608`). It
notifies doors directly, without the trigger, the lever, the exploders or
`clientnotify("power_on")`. It also leaves `electric_switch` waiting: a later
press would replay the whole handler on a map that is already on. The
selected extension must therefore own power (`adapter.restore_power`), which
already disables the generic power path (`mod/_savequit_power.gsc:40`).

#### State machine and readback

| Saved | Fresh | Action |
| --- | --- | --- |
| off | off | nothing |
| on | on | readback only (cannot happen on a fresh map; refuse if seen at the gate, see Q6) |
| on | off | preflight → `trig notify("trigger")` → bounded readback |
| off | on | refuse before mutation `die-rise: power-on-unexpected` |

- **Preflight (read-only):** `trig` and `elec_switch` are defined. The flag
  table holds `power_on` and it reads 0. The table is read directly, never
  through `level flag_exists` (not on the guest, RECON 2026-11-05).
  `flag("perks_ready")` is 1 (Q6).
- **Readback (bounded, no fixed delay):** `level.flag["power_on"] == 1` within
  about 0.3 s of rotation plus margin (`M:1121,1129`). Then, for each of the
  seven machines, its `level.powered_items[i]` (the one whose `.target` is the
  machine trigger) has `.power == 1`. For PaP, `trigger.powered.power == 1`
  (`ZW:73,663-669`). The cascade waits one network frame per item
  (`ZW:377`), so poll with a bounded timeout. A timeout after the notify is a
  terminal failure with the gate held (`die-rise: power-readback`). The world
  has been mutated, so there is no rollback
  (`_savequit_adapters.gsc::terminal_failure`).
- Lever `.angles` may be logged as a diagnostic, never used as a predicate
  (power.md §C.4).

---

### Q2. Perk machines: placement, stock state, provable granularity

#### How the map places and moves them

1. **[P] Draw, before machines exist.** `M:192` calls `init_elevator_perks()`
   (`E:740-837`) before `_zm::init()` (`M:194`).
   - The green list is QR at index 0, plus Who's Who and Speed Cola in random
     order (`E:746-766`). The blue list is Mule Kick, Jugg, Double Tap and
     PaP, shuffled (`E:767-784`).
   - Anchor structs come from `zm_random_machine` (`E:790-797`). Each one gets
     `script_parameters` (for example `bldg3b`) and
     `script_linkent = getent("elevator_<p>_body")`. It is green when
     `script_parameters` contains `bldg1` (`E:800-812`).
   - QR always takes the `force_quick_revive` struct (`E:788-789,816-821`).
     The other green and blue structs are shuffled within their own building
     only (`E:816-818`).
   - The result is written into `level.random_perk_structs[i]`: model,
     script_noteworthy and turn_on_notify, with targetname
     `zm_perk_machine_override` (`E:823-837`).
2. **[P] Creation.** `_zm::init` → `_zm_perks::init` → `perk_machine_spawn_init`
   (`ZP:32,2842-2920`). It reads `level.override_perk_targetname` structs
   (`ZP:2853-2854`) and spawns, per struct, a `zombie_vending` use trigger at
   `origin + (0,0,30)`, a script_model machine at the struct origin and
   angles, a bump trigger and a clip (`ZP:2887-2913`). The machine targetnames
   are `vending_revive`, `vending_sleight`, `vending_jugg`,
   `vending_doubletap`, `vending_chugabud`, `vending_additionalprimaryweapon`
   and `vending_packapunch` (`ZP:2935,2948,2975,3001,3014,3027,3038`).
3. **[P] Linkage, after the blackscreen.** `C:73` waits
   `initial_blackscreen_passed`, then `C:91-92` waits
   `start_zombie_round_logic` and threads `random_elevator_perks()`
   (`E:840-912`). For each of the six perks and PaP: elevator =
   `machine get_perk_elevator()` (`E:964-985`: struct whose `script_noteworthy`
   matches the machine targetname → its `script_linkent`). Then the trigger
   and bump are linked to the machine, the clip is deleted, a +8 is added on
   `3b`, `elevator_perk_offset` runs, and the machine is linked to the body.
   `body.perk_type` is set, as are the `machine._linked_ent*` fields (not for
   PaP). QR also writes the `level.quick_revive_linked_*` fields. At the end
   comes `flag_set("perks_ready")` (`E:912`). The body has **no wait**.
4. **[P] Motion.** Each `elevator_think` waits `perks_ready` (`E:576`), then
   power, except solo QR (`E:597-603`). After that the controller owns all
   motion.

**[P] `level.zombie_perk_machines` does not exist** in the recovered Die Rise
or `patch_zm` trees (grep, no hit). The state to rely on is:

- `level.random_perk_structs[]` (`E:819-821,828`): `.script_noteworthy` (perk)
  and `.script_linkent` (elevator body);
- the machine entities by targetname (list above), the PaP trigger by
  `script_noteworthy == "specialty_weapupgrade"` (`E:889`);
- `level.elevators["bldg<x>"].body` (`E:291-300`) and `body.perk_type`
  (`E:867,906`).

#### Provable granularity

**[D] Machine identity → elevator key, captured without any coordinates.** At
the inter-round boundary (after `perks_ready`), for each of the seven perks:

1. `s` = the struct of `level.random_perk_structs` with
   `s.script_noteworthy == perk`. It must be exactly one.
2. `key` = the `level.elevators` key whose `.body == s.script_linkent`.
   Exactly one, among `bldg1b, bldg1c, bldg1d, bldg3, bldg3b, bldg3c, bldg3d`
   (`C:56-72`).
3. Cross-check: the machine (by targetname) `islinkedto(s.script_linkent)`,
   and `s.script_linkent.perk_type` equals the machine's vending name
   (`E:867`) or `"specialty_weapupgrade"` (`E:906`).
4. Global invariants: a bijection of 7 perks onto 7 keys. QR is on the key of
   the fresh `force_quick_revive` struct. The three green perks are on `bldg1*`
   and the four blue ones on `bldg3*` (`E:800-821`).

Any break means refuse the capture (`die-rise: machine-layout-unreadable`).
`islinkedto` is already used by the mod (`_savequit_transit_power.gsc:57`),
so this is a known builtin.

**Amendment (2026-11-05, review of lot 1): the linkage cross-check of step 3
is not unconditional.** A solo match legitimately unlinks one machine: the
exhausted Quick Revive. Stock chain (PC x86 GSC):

- `give_perk` raises `flag solo_revive` once `level.solo_lives_given >= 3`
  (`ZP:2017-2030`);
- `revive_solo_fx`, threaded on the QR machine model at spawn (`ZP:1112`),
  waits on that flag, then `unlink()`s the machine when `_linked_ent` is set,
  lifts it 40 units and poofs it (`ZP:1141-1207`); `disable_quickrevive`
  also unlinks it from `level.quick_revive_linked_ent` and hides it
  (`ZP:3317-3384`);
- the Die Rise watcher `quick_revive_solo_watch` then unlinks the use trigger
  and drops it 10000 units on `revive_hide` (`E:28-47`);
- `unlink()` does not clear `machine._linked_ent`, the body that
  `random_elevator_perks` stored at linkage (`E:874-875`).

Updated predicate (`_savequit_highrise_machines.gsc::exhausted_revive`): a
machine that is not `islinkedto` its anchor body is accepted **only** when it
is Quick Revive, `flag solo_revive` is raised, `level.solo_lives_given >= 3`
and `machine._linked_ent` is still that anchor's body. Steps 1, 2, the
`perk_type` check and the invariants of step 4 still apply. Any other
unlinked machine, or a QR unlinked without those counters or without its
linkage body, stays `machine-layout-unreadable` (fail-closed). No machine
state field is added (see [D] below): the exhausted state is carried by the
generic solo counters, and on resume the stock re-exhausts QR from them, so
the next boundary capture reads the same predicate. Covered offline by
`highrise_world_tests.py` (`test_boundary_accepts_the_stock_exhausted_quick_revive`,
`test_boundary_refuses_an_unexplained_unlinked_machine`,
`test_exhausted_quick_revive_roundtrips_through_a_resume`). In-game check
still open: a Die Rise solo save after the third QR purchase.

**[D] The machine state is not stored.** Every availability fact can be
derived from data that already exists. Power-off unavailability comes from
saved power (Q1). QR exhaustion comes from the generic solo counters
(`mod/_savequit_restore.gsc:432-438`; replayed by the stock route
`flag solo_revive` + `solo_revive_buy_trigger_move`, see
quick-revive.md (part A)). The Die Rise watcher that lowers the trigger
reacts to `revive_hide`, which stock emits from `revive_solo_fx` (`E:28-55`,
`ZP:1140-1207`). Storing a `state` per machine would create a second source
that can disagree with the counters. A purchase does not consume the machine.

#### Minimal structure and resume check

```json
"machines": {
  "specialty_quickrevive": "bldg1c",
  "specialty_finalstand": "bldg1b",
  "specialty_fastreload": "bldg1d",
  "specialty_additionalprimaryweapon": "bldg3",
  "specialty_armorvest": "bldg3d",
  "specialty_rof": "bldg3b",
  "specialty_weapupgrade": "bldg3c"
}
```

(illustrative values, not measured; the real QR key comes from the fresh
`force_quick_revive`, which is entity data [NE].)

**Resume check:** after `perks_ready`, read the fresh layout with the same
procedure and compare.

- **Same layout:** report `restored: machines`.
- **Different layout, without the step-3 replay of Q2bis:** keep the fresh
  layout and add the named warning `die-rise-machine-layout`. **The
  capability is preserved:** seven machines on stock elevators, availability
  derived from restored power and counters. This is the "global state" level
  of the project rule on multi-instance mechanics.
- **Different QR key:** refuse `die-rise: forced-revive-moved`, because the
  forced struct is supposed to be invariant [H].

#### Q2bis. Replaying the layout: the pre-linkage window

The earlier design looked for a seam **before machine creation** (before
`_zm::init`). That needs `main()` + `replacefunc`, which is unproven on the
guest (android-guest-gsc.md (part B), "What is not established"). This audit finds a
later window that needs neither:

- **[D] Window:** from the custom `init()` (documented after map main, so
  after creation `ZP:32`) up to `C:92`, which comes after
  `initial_blackscreen_passed` (`C:73`). The blackscreen needs the players
  connected plus at least 5 + 1.6 s (`Z:340-343,216-276`). In this window the
  machines exist **unlinked** at their anchor, and every controller is
  blocked on `perks_ready` (`E:576`).
- **[H] Mutation (before linkage only):** for each machine that moves from
  anchor A to anchor B, move the unlinked entities (`machine.origin/angles` ←
  B, use trigger ← `B.origin + (0,0,30)`, bump ← `B.origin`). Then permute
  `script_noteworthy/model/turn_on_notify` among the structs, so that
  `get_perk_elevator` (`E:964-985`) resolves to B's elevator. The clip stays
  in place: stock deletes it anyway (`E:857,902`).
  - Stock itself writes these fields: `machine.origin` (`E:870,945`) and
    trigger origin (`E:897`).
  - QR is never moved (forced struct).
  - `random_elevator_perks` then applies its offsets **once**, from the new
    anchors.
- **[P] Product limit:** the intent is known at `init()` only from the launch
  dvar `sq_intent` (`_savequit_integration.gsc:157-161`). The usual case is
  the in-game panel at the gate, which comes **after** the linkage
  (`_savequit_provider.gsc:145-172`, Q6), so the window has already closed.
  Two options:
  - (a) replay the layout only for a launch-time resume;
  - (b) apply the saved layout **speculatively** at `init()` whenever a
    committed Die Rise save exists in the slot.

  **[D]** For (b), a saved layout satisfies the stock constraints by
  construction (QR forced, green/blue partitions), so a NEW GAME would get a
  valid layout. Its cost: that draw is no longer random. **Product decision
  for the owner**, not made here.

  **Decision (2026-11-05, owner, relayed by the orchestrator): option (b) is
  retained.** The owner wants their machines back where they were and accepts
  the cost: while a committed Die Rise save exists for the launch identity, a
  NEW GAME on that identity also inherits the saved layout; the draw becomes
  random again once the save is deleted. A launch identity without a committed
  `highrise.world` save is never touched (stock draw intact). Implemented in
  `_savequit_highrise_machines::apply_saved`, called once when the extension
  registers (`_savequit_highrise::register`, reached from `init()` through
  `_savequit_registry::select`). If registration only happens later (launch
  tuple unreadable at `init()` on the port, research/restore.md (part C) E1),
  the window may be closed: the replay is then skipped with the status
  `window-closed` and the resume keeps the fresh draw with the warning
  `die-rise-machine-layout`.
- **[NE]** Whether any `_zm_perks` thread (`vending_trigger_think`, the
  `turn_*_on` threads, bump sounds) caches an origin between creation and
  linkage. The QR cache (`ZP:1060-1073`) is out of scope (QR does not move).
  The other threads have not been audited line by line. **Rejected:**
  migrating machines after linkage (unchanged decision, adapter design §
  "Three approaches").
  Partial reading done for the implementation (PC x86, not exhaustive):
  - **[P]** `thread_bump_trigger` (`ZP:3145-3154`) reads no stored origin: it
    plays `script_sound` on the touching player. Moving the bump is enough.
  - **[P]** `vending_weapon_upgrade` (`ZP:481-491`) waits 0.01 s, then spawns
    `packa_rollers` and `packa_timer` at the PaP trigger origin and links them
    to the trigger. **[H]** If they exist before the relocation they follow the
    trigger through the link; if the relocation runs first they spawn at the
    new place. Either way they should stand with the trigger; not measured.
  - **[P]** A PaP anchor with a `target` gets a `pack_flag` model at the
    target struct (`ZP:3040-3049`). Die Rise anchor data is not established, so
    the implementation **refuses** to move a PaP whose machine has a `target`
    (status `refused: die-rise: machine-layout pap flag`, stock draw kept).
  - `vending_trigger_think` and the `turn_*_on` threads are **not** audited:
    the in-game acceptance must check that every moved machine can be bought
    and lights up with power, and that bump sounds come from the machine. **If
    that fails, fall back to option (a)** (replay only for a launch-time
    resume) and record it here.

---

### Q3. Elevators: what is observable, restorable, not proven

| State | Owner | Observable | Restorable without coordinates |
| --- | --- | --- | --- |
| identity `bldg<x>` → body | map (`E:291-300`) | yes | n/a (fixed) |
| owning machine | map (`E:867,906`) | yes (`body.perk_type`) | see Q2 / Q2bis |
| current floor `body.current_level`, `starting_floor` | map (`E:327-328,670`) | yes | **no**: the only floor-call route is the elevator key (`B:283-298`, `force_starting_floor` + `forcego`), a player action; the earlier design forbids forcing a floor |
| start variant of 3/3b (random) | map (`C:59-68`) | indirectly | **no** (drawn in `main()`, before the mod) |
| moving / departing | map (`E:526-531`, `body.is_moving`, `.departing`, `level.pap_moving`) | yes | no; a boundary capture must refuse an elevator that is **moving with the player on board** (adapter design §4) |
| door `body.door_state`, `lock_doors` | map (`E:85-103`, `E:41,53`) | yes | no; derived from QR / power by stock |
| "parked forever" vs "running" | map (`E:597-603`) | yes | **yes, through power**: power OFF → parked at the first floor; ON → running |
| controller (local `next`, waits) | map (`E:568-694`) | no | no (adapter design §3) |
| escape pod | map (`C:642-811`) | partial | no; warning `die-rise-escape-pod` |

Everything above is map script (`zm_highrise_*`). The only stock (`patch_zm`)
pieces involved are `_zm_power` and `_zm_perks` (machines/PaP) and the
`setmovingplatformenabled` / `linkto` / `moveto` builtins (`E:301,317-318,678`).
**Nothing beyond the identity → machine link and the parked/running macro
state (a consequence of power) should be restored.** The warning
`die-rise-elevator-phase` stays.

**[NE]** Android timing of the first move after a power replay. The floors
seen at resume for each variant. The player's safety on a platform at the
moment the gate releases.

---

### Q4. Buildables: lifting the refusal without lying

**[P] Stock facts.**

| Table | Persistence (`ZB:2003-2019`) | Pieces / callbacks | Stock consequence |
| --- | --- | --- | --- |
| `springpad_zm` | `1` persistent (`B:86-89`) | 4 pieces, `onpickup_common` / `ondrop_common` (`B:23-34`) | built → `bptrigger_think_persistent`: repeated take, `equipment_buy` + `giveweapon` + ammo + action slot (`ZB:2109-2170`) |
| `slipgun_zm` | `2` one-use-and-fly (`B:91-101`), or `1` if `slipgun_as_equipment` | 4 pieces, `onpickup_common`, `onuseplantobject_slipgun` (cosmetic showpart/hidepart, `B:326-348`), `onbuyweapon_slipgun` (`B:144-149`) | first take: `stub.bought = 1`, model flies away, `weapon_give`, notify `slipgun_bought` → box (`ZB:2034-2105`, `B:151-162`) |
| `keys_zm` / `ekeys_zm` | `3` unbuild (`B:103-118`) | a single shared piece, 4 instances (`B:57-58`) | after use, `stub_unbuild_buildable(stub, 1)` puts the piece back (`ZB:2229-2268`): **a tool, not progression** |
| `sq_common` | `0` | 4 pieces (`B:72-84`) | quest |

`level.buildable_build_custom_func` (`M:57,1773-1785`) is VO only, and it is
called only from the hold-to-build path (`ZB:1876`), not by `player_build`
(`ZB:1535`). That is the path the replay uses.

**Replayable (to implement, lot 2):**

1. **Springpad and Sliquifier on the bench, partial or complete:** same stock
   route as TranZit (`player_take_piece` → `onuseplantobjectuts` →
   `player_build`, `_savequit_transit_power.gsc:79-86`). It needs a
   **map-scoped Die Rise whitelist** in `_savequit_buildables_replay.gsc::callbacks`,
   modeled on `transit()`.
   - Accept `onpickup_common` / `onuseplantobject_slipgun` and
     `level.buildable_build_custom_func` by equality with
     `getfunction("maps/mp/zm_highrise_buildables", …)` /
     `("maps/mp/zm_highrise", "buildable_build_custom_func")`.
   - Per-piece preconditions, read-only (a `highrise_world` modeled on
     `transit_world`): `linked_to_elevator` undefined,
     `unitrigger.link_parent` undefined, no `piece_owner` on a piece that is
     not built, no `building`.
   - [D] `onpickup_common` on a piece that is not on an elevator only plays a
     sound and sets `piece_owner` (`B:129-137,312-324`).
   - **The shared guards are not relaxed.** `getfunction` on the guest is
     proven (android-guest-gsc.md (part C)). The Die Rise targets still have
     to be measured [H].
2. **Sliquifier taken at least once:** a map-owned field
   `sliquifier.bought` (copy of the stock `stub.bought`, `ZB:2089`). The v6
   table carries `complete` but not `bought`. Replay = **the stock
   `level waittill("slipgun_bought")` path**: `wait_for_slipgun` (`B:151-162`)
   flips `zombie_include_weapons` and `.is_in_box`.
   - Writing those two fields directly would bypass the thread. Sending
     `level notify("slipgun_bought", who)` once, after the bench is rebuilt,
     wakes the stock thread. [H] To be checked offline: no other listener
     (grep shows only `B:148,157`).
   - Then set `stub.bought = 1` on the stub and refresh the prompt through
     the stock `buildabletrigger_update_prompt` [H]. Never call
     `bptrigger` / `onbuyweapon`: that would give the weapon a second time.
   - The weapon and its ammo come from the generic inventory.
   - Invariants: refuse `bought = true` when the table is not `complete`, and
     refuse under `slipgun_as_equipment` (persistence 1, no `bought` path).
3. **Springpad held as equipment:** today the generic restore only does
   `giveweapon` + ammo (`mod/_savequit_restore.gsc:440-451`), whereas the
   stock take does `equipment_buy` → `equipment_give` (`_zm_equipment.gsc:836-851`).
   **[NE]** Whether the springpad can be deployed after this generic restore.
   This gap is shared by every map that has held equipment (not specific to
   Die Rise). Test it in game before claiming it works. Otherwise go through
   `equipment_give`, as `_savequit_deployed.gsc:216-222` does.

**Still refused (named refusals unchanged):** deployed springpad (its
callbacks differ from the turbine's, and the platform is undefined:
`die-rise: platform-object`); any piece `linked_to_elevator` or carried;
non-empty `sq_common` / quest; a carried key and the escape pod in transit
(`die-rise: keys-or-pod-state`). **[H] Possible relaxation, later:** a carried
key could become a dropped non-progression item with a warning, since stock
gives it back after use (`ZB:2256-2265`). That needs an in-game proof that a
key is available again on a fresh map.

---

### Q5. Pack-a-Punch: the minimal "stays accessible" rule

**[P]** PaP is a machine of the blue draw (`E:779-782`), linked to an elevator
by `random_elevator_perks` (`E:889-910`). Its start state is off
(`ZP:3087-3098`, unless `vending_machines_powered_on_at_start`). It waits for
`Pack_A_Punch_on` (`ZP:514-524,926`), which comes from the power cascade
(`ZW:68-74,654-661`). Its use is blocked while `level.pap_moving` is set
(`ZP:563`, `E:526-531`). The bench marker is stock (`C:38`). The PaP elevator
waits for power before it moves (`E:597-603`).

**Rule:** "PaP accessible" ⇔ saved power `on` is restored (Q1) **and** the
fresh readback holds:

- exactly one `zombie_vending` trigger with `script_noteworthy ==
  "specialty_weapupgrade"`;
- its machine `vending_packapunch` `islinkedto` a `bldg3*` body whose
  `perk_type == "specialty_weapupgrade"`;
- `trigger.powered.power == 1` (`ZW:663-669`).

The PaP's elevator is a Q2 matter (warning or Q2bis), never a reason to
refuse. Saved power `off` ⇒ PaP off, exactly as in stock. A capture with PaP
busy stays refused (`die-rise: pap-busy`, adapter design §4). The map gives
no direct read of "weapon inside" beyond `flag("pack_machine_in_use")`
(`ZP:49`, `E:514-516`). Use that flag as the predicate [H: its reliability at
the boundary has not been measured].

---

### Q6. Resume order and the gate / godmode

**[P] Stock order (PC):**

1. Map `main()`: `init_elevator_perks` (`M:192`) → `_zm::init` → machines
   spawned (`ZP:32`) → `electric_switch` thread waiting (`M:243`).
   Classic main: `init_elevator(...)` (`C:56-72`), then blocked on blackscreen
   (`C:73`).
2. Custom `init()` (documented, PC): `mod/main.gsc:14-25`.
   **Pre-linkage window open.**
3. Players connected → +3 s `start_zombie_round_logic` (`Z:340,346-350`).
   `standard_powered_items` builds the powered items and starts
   `watch_global_power` (`ZW:54-98`).
4. Intro ≥ 5 + 1.6 s → `initial_blackscreen_passed` (`Z:216-276,343`).
5. On that same flag, **two threads wake up:**
   - `C:73→92` (`random_elevator_perks` → `perks_ready`, no wait);
   - `round_think` → `level.initial_round_wait_func`, that is our gate
     `sq_map_start_hold` (`Z:3400-3401`, `mod/_savequit_main.gsc:52-53,65-117`).
     It first opens the panel (`hold_choice`), then calls the chained Die Rise
     callback `flag_wait("initial_blackscreen_passed")` (`M:160,780-783`),
     then `map_start()`.
   - **[NE]** Which of the two runs first when the panel is answered before
     the blackscreen.

**Constraints derived [D]:**

1. **Every machine/power/PaP read or mutation waits (bounded) for
   `perks_ready`.** Reason: the race in step 5. On timeout, refuse before
   mutation (`die-rise: perks-not-ready`). Do not release the gate to obtain
   it: `perks_ready` does not depend on the gate (step 5 is independent of
   `round_think`), so there is no cycle.
2. **Q2bis layout before linkage**, so in step 2, never at the gate.
3. **Player before power** (existing order: `apply_restore` then
   `apply_irreversible`, `mod/_savequit_restore.gsc:174-235`). This order is
   valid because nothing pauses perks (Q1). Power **before** doors, benches
   and the final readback (`_savequit_restore.gsc:207-214`), because the
   electric doors and the key prompts depend on it.
4. **Sliquifier: bench, then `slipgun_bought`, then the generic inventory
   reconciliation** (no weapon given twice). Lot 2 must check that this
   adapter's inventory restore does not run after a stock `weapon_give`.
   The replay never calls `weapon_give`, so this holds by construction [D].
5. **Godmode/protection:** the gate already makes the player invulnerable,
   and keeps that 20 s after a resume (`mod/_savequit_main.gsc:70-109`).
   Starting the elevators (power ON) happens **inside** that window. [H] It
   covers the case where a restored player stands in a shaft. Even so,
   `squashed_death_init` (`C:78-85`, `instant_death` triggers) may kill
   through invulnerability [NE]. So the refusal of an unsafe position (adapter
   design §4) stays required. Invulnerability is not a safety argument.
6. **Rollback:** everything before `trig notify("trigger")` is reversible:
   player snapshot as today (`_savequit_highrise.gsc:277-306`). The notify is
   the irreversible boundary. After it, any failure goes to `terminal_failure`
   with the gate held.

---

### C.7 Proposed map-owned payload

Inside the existing v6 `power` envelope (opaque `map_state`,
`_savequit_codec.gsc::valid`), with a **new model id**:

```json
{
  "model": "highrise.world",
  "version": 1,
  "data": {
    "power": "off" | "on",
    "machines": { "<7 perk ids>": "<bldg key>" },
    "sliquifier": { "bought": false | true }
  }
}
```

- Exactly 3 keys in `data`. `machines` has exactly the 7 ids
  `specialty_quickrevive, specialty_finalstand, specialty_fastreload,
  specialty_additionalprimaryweapon, specialty_armorvest, specialty_rof,
  specialty_weapupgrade`. The values are an injection into the 7 keys
  `bldg1b, bldg1c, bldg1d, bldg3, bldg3b, bldg3c, bldg3d`, with the green
  perks on `bldg1*` and the blue ones on `bldg3*`.
- No coordinates, floors, timers or per-machine states.
  `sliquifier.bought = true` requires a `complete` table
  `slipgun_zm@…` in v6 `buildables`.
- Size: about 330 bytes serialized [D, estimate], well under the 2048-byte
  cap of the store (`_savequit_store.gsc`). The full fixture must still be
  measured (adapter design §1).
- `highrise.player` v1 stays readable by the player-only profile. A save
  `highrise.player` is **never** promoted to `highrise.world` (adapter design
  §1, compatibility).
- **Single declaration:** one format module `_savequit_highrise_format.gsc`
  (builder + validator), read by capture, validate and the tests, as
  `profile()` does today (`_savequit_highrise.gsc:119-126`).

### C.8 Amendments to die-rise.md (part B)

| Point | Before | Now | Reason |
| --- | --- | --- | --- |
| per-machine `state` | stored (`available/power_disabled/revive_exhausted`) | **derived** | a second source that contradicts the generic counters (Q2) |
| `elevators` → list of records | `bldg → [{id,state}]` | `machines: perk → bldg` | same information; the bijection is checked on the inverse |
| `sliquifier.built` | stored | derived from the v6 table | single source |
| `first_taken` | name | `bought` | the stock field `stub.bought` (`ZB:2089`) |
| power OFF→ON | "established stock input route with the player receiver" | `trig notify("trigger")` without `user` | omits the VO (`M:1125`) |
| early seam | before `_zm::init` (needs `main()` + `replacefunc`) | pre-linkage window `init()` → `C:92` | reachable without `replacefunc` (Q2bis) |
| layout not replayable | full profile unavailable | named warning `die-rise-machine-layout`, capability kept | two-level rule (project memory, Moon/excavators) |

### C.9 Proven / hypothesis / not established

**Proven by source (PC x86):**

- the handler's effects and lines;
- the flag consumers;
- no OFF path on Die Rise;
- the global power cascade and its pacing;
- draw before creation, creation in `_zm::init`, linkage after blackscreen,
  `perks_ready` with no wait;
- no `level.zombie_perk_machines`;
- the machine targetnames;
- buildable persistences, `stub.bought`, `wait_for_slipgun`, keys unbuilt
  after use;
- `buildable_build_custom_func` absent from `player_build`;
- PaP off until `Pack_A_Punch_on`, blocked by `pap_moving`;
- the gate chained after the Die Rise blackscreen wait.

**Deductions [D]:**

- unpause is a no-op at resume;
- the switch listener is ready before init;
- the pre-linkage window;
- the per-machine state can be derived;
- capture without coordinates;
- no cycle between gate and `perks_ready`;
- a saved layout is a valid stock layout;
- payload size.

**Hypotheses [H]:**

- argument-less `notify("trigger")` → `user` undefined, on PC and guest;
- relocating unlinked entities is safe;
- `slipgun_bought` replay plus prompt refresh;
- invulnerability during elevator start-up;
- Die Rise `getfunction` targets resolvable on the guest;
- the forced QR is invariant;
- `pack_machine_in_use` as the busy predicate.

**Not established [NE]:**

- Android order of the custom init versus map main / blackscreen;
- the order of the two threads woken by the blackscreen;
- an origin cached by `_zm_perks` threads between creation and linkage;
- whether a springpad equipment is usable after the generic restore;
- `instant_death` through invulnerability;
- entity data (forced QR key, anchor transforms);
- client parity of lights/exploders after replay.

### C.10 Implementation plan (3 testable lots)

**Lot 1: world capture + power (no layout replay).**
- Format module, capture of `power`, `machines` (Q2 procedure) and
  `sliquifier.bought`.
- The adapter defines `restore_power` (generic power disabled) and runs
  preflight → `trig notify("trigger")` → readback (Q1), after a bounded wait
  for `perks_ready`.
- Fresh layout compared with the saved one: either `restored: machines` or
  the warning `die-rise-machine-layout`.
- `progression()` still refuses every non-`none` table (benches stay
  refused).
- The player-only profile is kept for reading.
- Exit criterion: offline tests green, then in-game PC → Android, power off/on.

**Lot 2: benches.**
- Map-scoped Die Rise whitelist in `callbacks()` (springpad and Sliquifier),
  plus `highrise_world` preconditions.
- Partial and complete replay; `slipgun_bought` replay.
- `progression()` now refuses only the cases that stay refused (Q4).
- In-game check of held equipment.
- Exit criterion: one fixture per bench state, in-game Sliquifier
  not taken / taken / lost.

**Lot 3 (optional, gated): layout replay (Q2bis).** *Merged into lot 1 by the
orchestrator (2026-11-05), option (b).*
- Read the committed save in `init()`, then relocate before linkage.
- Option (a) or (b) to be chosen by the owner: (b) retained.
- Gated by an Android probe: init happens before the blackscreen, no
  cached-origin drift, the three moved triggers can be used. This probe is now
  the in-game acceptance of lot 1 (power off/on, machines on their saved
  elevators, every moved machine usable, bump sounds in place).

### Reusing the anchor layout module

`mod/_savequit_anchor_layout.gsc` holds the map-agnostic part of Q2bis: move
unlinked occupants between anchors, then permute the identity fields of the
anchor structs so the map's own resolver links each occupant to the saved
anchor. Die Rise only supplies a spec (`_savequit_highrise_machines::spec`):
slots = `level.random_perk_structs` with `script_parameters` as key and
`script_linkent` as carrier; occupants = machine (oriented), use trigger, bump;
identity = `model`, `script_noteworthy`, `turn_on_notify`; fixed = Quick Revive.

The owner wants the same mechanism for **Shi No Numa (`zm_sumpf`)** and
**Shangri-La (`zm_temple`)** once they have an extension (not implemented
here). A map can reuse the module only if all of the following hold, each
proven from its own stock sources first:

1. **The draw is finished and readable before linkage.** The random result is
   stored on anchor structs (or an equivalent the extension can read) when the
   extension's registration runs, so `identity_of(anchor)` names the occupant.
2. **There is a pre-linkage window reachable from custom `init()`.** The
   occupants already exist at their anchors, nothing has linked or moved them
   yet, and the linkage step waits on something (a flag, the blackscreen) that
   comes after `init()`. Each slot names the carrier (`parent`) the occupant
   will be linked to, so the module can refuse a closed window. A map that
   spawns and places its machines in one step with no wait has no window: the
   module does not apply, and only the "global state" warning remains.
3. **The stock linkage resolves identity from the anchor fields** that the
   extension permutes (Die Rise: `get_perk_elevator` compares
   `script_noteworthy` with the machine targetname). If the map instead keeps
   the draw in a private array or a local variable, the permutation cannot
   redirect it.
4. **Every part stands at its anchor plus a vertical offset only.** The module
   moves by translation in world axes; a part with a horizontal offset is
   refused because the module does not rotate offsets. Extra parts tied to the
   anchor (Die Rise's possible PaP flag) must be either listed as parts or
   refused by the extension.
5. **No thread caches an origin** between spawn and linkage, or the cached
   value is harmless. This is the open risk above; each map needs its own
   reading and an in-game check.
6. **A bijection and fixed members.** One occupant per anchor, one anchor per
   occupant; anything the map forces (Die Rise's Quick Revive) is listed in
   `fixed` and never moved.

[NE] for both maps: their machine placement code has not been read for this
task (BO1 maps carried by the port, see research/dlc5.md (part B)). The only
input so far is the owner's description of both as random perk machine
placements (2026-11-04). Whether either has a pre-linkage window is the first
thing to establish.

### C.11 Offline tests to write first

In `tools/lib/gsc_restore_tests.py` / `tools/test_roundtrip`, with a mocked
world that matches the map: the stock socle `pap`, `none` stubs, fastmantle,
7 structs and 7 bodies. They must fail loudly when `artifacts/` or the builtin
table is missing.

1. Format round-trip `highrise.world` v1, both power values; 2 valid layouts
   (Who's Who/Speed permutation and a blue shuffle).
   - Refuse each of: missing/duplicate id or key, blue on `bldg1*`, `bldg3a`,
     extra key, `bought=true` without a complete table, wrong version.
   - Assert that no numeric vector is present.
2. Capture: the procedure reads `random_perk_structs` / `script_linkent` /
   `perk_type` / `islinkedto`.
   - Refuse on an inconsistent cross-check, and before `perks_ready`.
   - No write into the mocked world.
3. Power:
   - OFF/OFF: no stock call.
   - ON/OFF fresh: exactly one `notify("trigger")` on `use_elec_switch`, with
     no argument, zero `flag_set` / `turn_power_on_and_open_doors` / `setclientfield`
     calls from the mod.
   - OFF saved / ON fresh: refuse before mutation.
   - Readback timeout: `terminal_failure`, gate held.
   - The generic power path is not called when the adapter is selected.
4. Order: `perks_ready` waited before any read; player restored before the
   notify; doors and benches after it.
   - A failure before the notify leaves the mocked player/world unchanged
     (snapshot).
5. Layout: same layout → `restored: machines`; different layout → warning
   `die-rise-machine-layout` and no entity mutation; QR moved → refusal.
6. Regression: the `highrise.player` profile is still accepted by its own
   path and not promoted. Green Run / Nuketown fixtures are unchanged.
   Fastmantle and gpsjammer are unchanged.
7. Lot 2: the whitelist accepts exactly the Die Rise functions, by
   `getfunction` equality, and refuses a substituted callback.
   - Pieces `linked_to_elevator` or with an owner are refused.
   - `slipgun_bought` is sent once after the bench, and `weapon_give` is
     never called.

### Unverified

Everything tagged [H] and [NE] in section 9. No PC or Android session was run
for this task.

Next three concrete experiments, in order:

1. **Android ordering probe (Die Rise, solo, production mod off):** use
   `sq_*` lab dvars with timestamps for custom `init()`,
   `start_zombie_round_logic`, `initial_blackscreen_passed`, `perks_ready`,
   gate entry and `map_start`. Also record the 7 pairs perk → `bldg` and the
   `force_quick_revive` key, over 3 cold launches. This settles the Q6 race,
   the forced QR key and the existence of the Q2bis window on the guest.
2. **Power probe:** on a fresh map with power off, send
   `getent("use_elec_switch","targetname") notify("trigger")` without an
   argument at the gate. Record the flag, `trigger.powered.power` for PaP and
   the time until each machine is on. Check visually the lever, the lights
   (exploder 11) and the elevators leaving. Repeat with the player as the
   argument to compare the VO.
3. **Sliquifier/springpad offline then in-game:** rebuild a complete
   Sliquifier through `player_build` with the Die Rise whitelist, send
   `slipgun_bought` and confirm the box contains it. Separately, check that a
   springpad restored through `giveweapon` can be deployed, compared with
   `equipment_give`.
