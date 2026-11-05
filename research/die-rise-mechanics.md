# Die Rise mechanics and capture model

Research date: 2026-11-05. Task: 254a877f-01d1-406e-b5d8-dba933532084.
Scope: solo, inter-round adapter design; no mod changes, deployment or game run.

## Evidence boundary and notation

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

## Launch identity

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

## Sourced mechanics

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

## Stock grants: what the map gives for free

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

### Character grant: shared socle, never a Die Rise stock perk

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

## Minimal proposed capture (design, not implemented)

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

## Replay traps and reusable work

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

## Unverified

### Non verifie — source gaps versus device evidence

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

### Work order and next three experiments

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
