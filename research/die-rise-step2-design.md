# Die Rise step 2: power, switch, elevators and machines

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

This document extends [die-rise-adapter-design.md](die-rise-adapter-design.md)
(stage plan, fail-closed rules) and relies on the stock audit in
[die-rise-mechanics.md](die-rise-mechanics.md). Section 8 lists the points
where it **amends** the earlier design. The amendment always comes from a
source fact found here. It is not a change of product goal.

## Evidence boundary and notation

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

## Q1. Power: restore the capability without the player pressing the switch

### What the stock handler does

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

### Recommended route: wake the stock switch thread once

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
   die-rise-adapter-design.md §2 step 6.

**Why not the generic primitive `turn_power_on_and_open_doors`** (`ZG:119-138`)?
**[P]** It sets two door fields that Die Rise never sets
(`local_doors_stay_open`, `power_local_doors_globally`). It sets clientfield
`zombie_power_on` (the client callback notifies `ZPO`: `ZC:56,584-608`). It
notifies doors directly, without the trigger, the lever, the exploders or
`clientnotify("power_on")`. It also leaves `electric_switch` waiting: a later
press would replay the whole handler on a map that is already on. The
selected extension must therefore own power (`adapter.restore_power`), which
already disables the generic power path (`mod/_savequit_power.gsc:40`).

### State machine and readback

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
  (power-generic-visual-feasibility.md §4).

---

## Q2. Perk machines: placement, stock state, provable granularity

### How the map places and moves them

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

### Provable granularity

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
quick-revive-restore-v3.md). The Die Rise watcher that lowers the trigger
reacts to `revive_hide`, which stock emits from `revive_solo_fx` (`E:28-55`,
`ZP:1140-1207`). Storing a `state` per machine would create a second source
that can disagree with the counters. A purchase does not consume the machine.

### Minimal structure and resume check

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

### Q2bis. Replaying the layout: the pre-linkage window

The earlier design looked for a seam **before machine creation** (before
`_zm::init`). That needs `main()` + `replacefunc`, which is unproven on the
guest (replacefunc-android.md, "What is not established"). This audit finds a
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
  tuple unreadable at `init()` on the port, research/zone-discriminant.md E1),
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

## Q3. Elevators: what is observable, restorable, not proven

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

## Q4. Buildables: lifting the refusal without lying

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
     proven (getfunction-engine-semantics.md). The Die Rise targets still have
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

## Q5. Pack-a-Punch: the minimal "stays accessible" rule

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

## Q6. Resume order and the gate / godmode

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

## 7. Proposed map-owned payload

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

## 8. Amendments to die-rise-adapter-design.md

| Point | Before | Now | Reason |
| --- | --- | --- | --- |
| per-machine `state` | stored (`available/power_disabled/revive_exhausted`) | **derived** | a second source that contradicts the generic counters (Q2) |
| `elevators` → list of records | `bldg → [{id,state}]` | `machines: perk → bldg` | same information; the bijection is checked on the inverse |
| `sliquifier.built` | stored | derived from the v6 table | single source |
| `first_taken` | name | `bought` | the stock field `stub.bought` (`ZB:2089`) |
| power OFF→ON | "established stock input route with the player receiver" | `trig notify("trigger")` without `user` | omits the VO (`M:1125`) |
| early seam | before `_zm::init` (needs `main()` + `replacefunc`) | pre-linkage window `init()` → `C:92` | reachable without `replacefunc` (Q2bis) |
| layout not replayable | full profile unavailable | named warning `die-rise-machine-layout`, capability kept | two-level rule (project memory, Moon/excavators) |

## 9. Proven / hypothesis / not established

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

## 10. Implementation plan (3 testable lots)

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

## Reusing the anchor layout module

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
task (BO1 maps carried by the port, see research/dlc5-inventory.md). The only
input so far is the owner's description of both as random perk machine
placements (2026-11-04). Whether either has a pre-linkage window is the first
thing to establish.

## 11. Offline tests to write first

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

## Unverified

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
