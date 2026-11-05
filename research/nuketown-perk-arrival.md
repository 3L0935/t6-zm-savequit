# Nuketown perk arrival: replay the fall or recall the machine (2026-11-05)

Owner: task `c2e75a45` (research); implementation status appended by task
`4d125875` below. The research itself made no change to `mod/`, `tools/` or the
device. This report evaluates the `nuketown-machines` omission named by the
shipped player-only adapter (`mod/_savequit_nuketown.gsc:9,218`). It adds a
route that **does not need `replacefunc`**: park the stock delivery thread on its
own mutex. [nuketown-queue-design.md](nuketown-queue-design.md) still owns the
`replacefunc` interception experiment. This document does not edit it.

## Implementation status (task `4d125875`, 2026-11-05)

Step 2 implements this design in `mod/` (offline only, no device run yet):
`_savequit_nuketown_format.gsc` (payload §7), `_savequit_nuketown_machines.gsc`
(capture §1, parking §5, level B §8, recall §4) and
`_savequit_nuketown_schedule.gsc` (schedule §5/§4b as recall, probe for the
"To measure in game" list). Offline tests: `tools/lib/nuketown_world_tests.py`
(format refusals, capture refusals, in-flight postponement, recall per identity
with an independent offset oracle, idempotence, level B exchange and every
level A fallback, parking held / released, legacy save, schedule windows).
Deviations from the text below:

- **Level B is implemented**, not deferred. It exchanges bundles only between
  two machines that are both still in the sky with the lift settled; a saved
  key not drawn by this load, a cross-pool key, unreadable pools, a landed or
  still-lifting partner, or a PaP with a `pack_flag` model (ZP:3039-3046,
  `machine.target` set only then) fall back to level A with
  `nuketown-machine-location`. The warning also covers a machine still due
  whose saved key could not be restored.
- **Pools measured** (PC map entities `maps/mp/zm_nuked.d3dbsp.ents`, sha256
  `101b1786…0146`, extracted from `zone/all/zm_nuked.ff`): 10
  `zm_random_machine` structs with `script_int` 1..10, of which 4 are also
  `solo_revive` (keys 1..4). In solo the revive pool therefore has 4 structs
  (1 used, index 0, NP:55-60) and the other pool 6 (keys 5..10, 4 used at
  indices 1..4, NP:70-87): two keys of the second pool and three of the revive
  pool are free on every load, so a saved key is absent from a new draw with
  probability 1/3 for each non-revive machine and 3/4 for the revive. The live
  pool of a key is read from `level.random_revive_structs` /
  `level.random_perk_structs` (NP:55,79), never assumed.
- **Parking moment:** the lock is raised at extension registration (map init,
  before the gate) rather than at gate entry, when a committed save of the same
  launch carries a valid `nuketown.world`. It is released by the entry-loop tick
  once the gate completed without a resume taking ownership.
- **Late order** (stock revive landed before the lock): the machine keeps its
  stock landing, the others are recalled, and `nuketown-machines-late` names it.
- `anglestoforward` is not called: the offset uses `cos`/`sin` of the same
  angles (degrees). `exploder(500+n)` is not replayed (§4, still to measure).
- **`trigger_off` is not exclusive to "not arrived"** (review iter 2, see §1
  "Exhausted solo Quick Revive"). The revive reads arrived and disabled when the
  quota is spent; it is recalled disabled and never queued.

All stock citations come from the decompiled **PC x86** patch (gsc-tool output).
Android behaviour is inferred from shared script names (project rule: same
names, different capabilities) unless a row says "measured".

| Source | SHA-256 |
|---|---|
| `artifacts/map-compatibility/source/zm_nuked_patch/maps/mp/zm_nuked_perks.gsc` (abbrev. **NP**) | `2228824b…cdfad` |
| `…/zm_nuked_patch/maps/mp/zm_nuked.gsc` (**NM**) | `a051e784…a6ebc` |
| `…/zm_nuked_patch/maps/mp/zm_nuked_standard.gsc` (**NS**) | `061d9de1…9f5a` |
| `artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/zombies/_zm_perks.gsc` (**ZP**) | `03103404…200a75` |
| `…/patch_zm/maps/mp/zombies/_zm_power.gsc` (**PW**) | `5e451c25…8ae8c` |
| `…/patch_zm/common_scripts/utility.gsc` (**CU**) | `8eedb1f5…dcbf` |

## 0. Stock lifecycle, in order

1. `main` calls `init_nuked_perks()` **before** `_zm::init()` (NM:126-127).
   It creates the vehicle and the mutex flag (NP:13-15), builds the static
   `level.nuked_perks[0..4]` (NP:21-41), then randomises the locations. In solo
   the revive draws from the `solo_revive` pool. The other four (sleight,
   doubletap, jugg, PaP) draw from `zm_random_machine` minus that pool
   (NP:44-96, `array_exclude` at :71). Every chosen struct is retargeted to
   `zm_perk_machine_override`.
2. `_zm::init` → `perk_machine_spawn_init` spawns, for each override struct
   (ZP:2853-2854), one use trigger at `origin + 30z` (ZP:2887), a machine model,
   a bump trigger and a collision clip. It links them: `use_trigger.clip /
   .machine / .bump` (ZP:2913-2915) and `.blocker_model` (ZP:2918). The location
   key is copied: `perk_machine.script_int` (ZP:2921) and `.turn_on_notify`
   (ZP:2924). Targetnames: `vending_revive|sleight|jugg|doubletap|packapunch`
   (ZP:2935,2948,2975,3001,3038).
3. `main` threads `perks_from_the_sky()` (NM:169). With no wait it looks up the
   five machines and triggers, lifts each machine by `top_height = 8000` through
   `move_perk` (a 5 s `moveto`; it records `original_pos/original_angles`,
   NP:387-393) and turns each trigger off (NP:327-356).
4. `flag_wait("initial_blackscreen_passed")`, then `wait(5..15)` (NP:357-358).
   In solo it adds `wait 4` and then `bring_perk(revive)`, and removes index 0
   from its **local** arrays (NP:361-368).
5. Five windows follow, each `wait_for_round_range(a,b)` +
   `wait(randomintrange)` + `bring_random_perk` (NP:370-384).
   `randomintrange(a,b)` excludes `b` (NP:140), so a window fires when
   `round_number ≥` a round drawn from **3–4, 6–8, 10–13, 15–18, 20–24**. The
   wall-clock waits that follow are 30–59 s, 30–59 s, 60–119 s, 60–119 s and
   60–119 s. In solo four machines remain for five windows, so the fifth call is a
   no-op (`count <= 0`, NP:148-151).
6. Power is independent of landing: `zm_nuked_standard::main` sets `power_on`
   after the blackscreen (NS:19-20), and `turn_perks_on` calls
   `turn_power_on_and_open_doors` 3 s after start (NP:321-325). Global power
   reaches every vending trigger and the PaP through `watch_global_power` →
   `perk_power_on` / `pap_power_on`. These send `level notify("<perk>_on")` /
   `"Pack_A_Punch_on"` (PW:43-51,54-74,97,605-612,655-661). So the machines can
   already be "on" (on model, `power_on=1`) **while they are up in the sky**.
   The only thing that prevents use is the trigger moved 10000 units down.

## 1. Observable state at the round boundary

The stock queue (`machines` / `machine_triggers` in `perks_from_the_sky`) is
local to the thread (NP:331-332) and **not readable**. The state has to be read
from the entities.

| Signal | Written by | Not arrived | Arrived | Verdict |
|---|---|---|---|---|
| `trigger.trigger_off` | `trigger_off_proc` sets 1 (CU:1033-1041, called at NP:340…356); `trigger_on_proc` sets `undefined` (CU:1011-1017, called at NP:227) | `1` | `undefined` | **Primary**. Exact, O(1), a stock field, independent of floating-point geometry. |
| `machine.origin` vs `machine.original_pos` | `move_perk` (NP:389-392); `bring_perk` assigns `origin = original_pos` exactly (NP:214-215) | z ≈ `original_pos.z + 8000` | equal | Corroborates. Needs a tolerance (`vibrate` NP:233, revive solo `moveto +40`, ZP:1170). |
| `trigger.blocker_model` | `delete()` for non-revive machines (NP:211-212); `hide()` for revive (NP:201) | defined | non-revive: `isdefined` false (deleted entity) | Corroborates for 4 of the 5 machines. |
| `level.revive_machine_spawned` | `0` (NM:74) → `1` (NP:239) | 0 | 1 | Revive only. |
| `level.quick_revive_final_pos` | NP:220 | undefined | defined | Revive only. |
| flag `perk_vehicle_bringing_in_perk` | set by `perk_follow_path` (NP:303), cleared at path end (NP:318) | — | — | Marks **a delivery in flight**, not a landed state. Only `zm_nuked_perks` uses it (repository grep). |

**Recommended method:** for each `T` in `getentarray("zombie_vending",
"targetname")` (ZP:2888), take `perk = T.script_noteworthy` and set
`landed = !(isdefined(T.trigger_off) && T.trigger_off)`. Also record
`loc = T.machine.script_int` (ZP:2914,2921). A save is refused or postponed
while `flag("perk_vehicle_bringing_in_perk")` is set and was **not** set by us:
the machine is then linked to the vehicle, `trigger_off` is still 1, and it
lands seconds later. The deliveries use wall-clock waits, so they can fall in
the inter-round interval.

*Implemented (review iter 1):* the first design proposed a bounded wait for
`flag_waitopen` before the snapshot. It was dropped: the save path runs on the
entry loop (`mod/main.gsc` `sq_watch_entry`), not in a held round driver, so the
round and the player keep moving while capture yields, and a delivery landing
inside the wait produced a save mixing the old player/round with the later
machines. The capture now refuses immediately, before its first snapshot read,
with `nuketown: perk-delivery-in-flight (save postponed)`, and nothing in the
capture yields. Offline proof:
`NuketownTransactionTests.test_boundary_during_a_foreign_delivery_publishes_nothing`
(fails on the waiting version).

### Exhausted solo Quick Revive: `trigger_off` qualified

*Corrected (review iter 2).* An earlier version of this section said the revive
use trigger "stays on" after the third solo use. It does not. The marker is
exact for the four other machines and for a revive below its quota, but on the
revive `trigger_off == 1` has two stock meanings:

| Stock step (ZP, PC x86) | Effect on the revive |
|---|---|
| `give_perk` QR in solo: `solo_lives_given++`, then `flag_set("solo_revive")` at 3 (ZP:2017-2030). The counter also grows on the power path, only for a player who holds QR (ZP:3236-3251). | — |
| `solo_revive_buy_trigger_move_trigger`, threaded by that grant: `if (level.solo_lives_given >= 3) revive_perk_trigger trigger_off()` (ZP:1937-1949) | **use trigger off for good**, also with QR held (third purchase) |
| `disable_quickrevive`, on a power cycle with `solo_revive` set: `trigger_off` on every revive trigger, machine `moveto +40`, `hide`, `ishidden = 1`, clip off, blocker `show` (ZP:3317-3385) | same marker |
| `revive_solo_fx` (threaded by `turn_revive_on` in solo, waits on `solo_revive`): `moveto +40`, clip `trigger_off` + `connectpaths`, blocker `show`, `notify revive_hide` (ZP:1141-1207) | machine flown 40 up |
| `turn_revive_on` on `revive_hide`: `turn_perk_off(1)` deletes the machine and spawns a hidden copy with the same targetname and none of its fields (ZP:1124-1136, 1496-1509) | `trigger.machine` no longer defined; `script_int` gone |

Arrival proof: `solo_lives_given` only grows through a held QR, and in solo the
revive machine is only usable once it has landed (its trigger is off while in
the sky, NP:340), so `solo_lives_given >= 3` with flag `solo_revive` proves the
arrival. Both counters are already in the save (`_savequit_schema`
`solo_lives_given`, `solo_free_quickrevive`) and the core restores them before
the machines (`restore_perks` seeds the grant so `give_perk` raises the flag
itself, or raises it and threads the buy-trigger move when QR is not held).
The same predicate therefore holds at capture and at resume.

Implemented rules (`_savequit_nuketown_machines.gsc`):

- `revive_exhausted()` = `solo_lives_given >= 3` and flag `solo_revive`. A revive
  with `trigger_off` and that predicate is `disabled` and `landed = 1`; below
  the quota `trigger_off` keeps meaning "not arrived".
- After `turn_perk_off` the trigger's machine is gone; the disabled revive is
  then read through `getent("vending_revive","targetname")` and its location
  is the stock draw `level.random_revive_structs[0].script_int` (NP:55-60,
  checked to carry `script_noteworthy == "specialty_quickrevive"`). It is alone
  in its pool, so level B never moves it.
- Resume: the disabled revive is recalled whatever its saved `landed` (an
  older payload saved it due): landing pose and `quick_revive_final_pos`, use
  trigger left off, clip off with paths open, blocker shown, machine hidden.
  No `trigger_on`, no `turn_on_notify`, no lights, no `moveto`. If the stock
  `revive_solo_fx` still runs after the restore raised the flag, it flies the
  recalled machine 40 up and replaces it, which is the stock end state.
- Schedule: an exhausted revive is never queued; a pending revive whose recall
  fails is retried without holding the windows, and only settled machines are
  drawn, so no unsatisfiable entry can starve the others.
- Parking: "late" means a use trigger already **on**, not `landed`.

Offline proof (`tools/lib/nuketown_world_tests.py`):
`test_capture_reads_an_exhausted_revive_as_arrived` (during the departure and
after the replacement), `test_a_revive_trigger_off_below_the_quota_is_still_due`,
`test_resume_recalls_an_exhausted_revive_disabled` (saved arrived and saved due),
`test_disabled_recall_is_idempotent_and_survives_the_stock_departure`,
`test_an_exhausted_revive_is_never_queued_and_others_arrive`,
`test_a_revive_that_cannot_be_recalled_never_starves_the_others`, and
`NuketownExhaustedReviveTransactionTests` (third purchase with QR held, all
lives spent without QR; remaining non-revive arrivals; a second save and a
reload of it). They fail on the iter-2 code.

## 2. `level.nuked_perks`

These are five static `spawnstruct`s: `model`, `script_noteworthy`,
`turn_on_notify` (NP:21-41). They are read only during the init draw
(NP:57-60,84-87,115-118) and copied into the override structs. Neither
`bring_perk`, `perks_from_the_sky` nor `turn_*_on` reads them afterwards.
Index 4 is the PaP (`specialty_weapupgrade`, `Pack_A_Punch_on`). **This is not a
state source.** It carries no landed bit, no location and no queue. It is only
useful as the closed list of the 5 identities and their `turn_on_notify` names.

## 3. Replay `bring_perk` at resume

**Not safe, and never through the stock function.**

- `bring_perk` begins with `flag_waitopen(mutex)` (NP:166). The vehicle is one
  entity (NP:13) and is shared, so two arrivals are serialised: the second one
  waits at :166. This is the only protection. There is no "already landed"
  guard.
- A second `bring_perk` on a landed machine applies the offset **again**
  (`original_pos += offset`, NP:214). That moves the machine 5–20 units. It
  calls `trigger.blocker_model delete()` on an already deleted entity
  (NP:212): a method call on `undefined` is a script error. It replays the
  landing damage (`radiusdamage` and prone on the player, NP:257-274). It
  re-runs `zombie_total++` for each knocked-down zombie (NP:296-297).
- The stock queue is local. Replaying an arrival from outside never removes the
  machine from that queue (RECON 2026-11-04 already says so). The stock thread
  will deliver it again.
- With the mutex parked (§5), **any** call to stock `bring_perk` from the mod
  blocks forever at NP:166.

Replaying a *visual* arrival is possible, but the mod must own it (§4b). It must
not go through `perk_follow_path`: that function sets and clears the mutex
(NP:303,318) and would release the stock thread.

## 4. Direct recall: the exact sequence

There is no stock "recall" function. The closest one is `unhide_quickrevive`
(ZP:3388-3400), which handles the solo revive only. The landed end state is
fully described by the second half of `bring_perk` (NP:182-247). Recall on
machine `M` / trigger `T`:

| # | Action | Stock source | Keep? |
|---|---|---|---|
| 0 | Preconditions: mutex parked by us; `T.trigger_off == 1`; `M.original_pos` defined; lift finished (z ≈ `original_pos.z+8000`) | NP:339-356,389 | **required**. Otherwise the lift `moveto` (5 s) may override the assignment. |
| 1 | `offset` by `issubstr(M.targetname, …)`: doubletap 20, sleight 5, revive 10, along `-anglestoforward(original_angles − (0,90,0))` | NP:183-209 | **yes, copied exactly** |
| 1b | **Quirk:** jugg (`vending_jugg`, ZP:2975) does not contain `"jugger"`, so its offset is 0. PaP (`vending_packapunch`): offset 0. | NP:204 | reproduce the quirk; do not fix it |
| 2 | revive: `T.blocker_model hide()`; otherwise `T.blocker_model delete()` | NP:201,211-212 | yes |
| 3 | `M.original_pos += (off.x, off.y, 0)`; `M.origin = M.original_pos`; `M.angles = M.original_angles` | NP:214-216 | yes |
| 4 | revive: `level.quick_revive_final_pos/angles = M.origin/angles` | NP:218-222 | yes. Read by `turn_revive_on` (ZP:1064-1065) and `unhide_quickrevive` (ZP:3399-3400). |
| 5 | `T trigger_on()` | NP:227 | yes |
| 6 | `M notify(M.turn_on_notify)`; `level notify(M.turn_on_notify)` | NP:231-232 | yes. Harmless if power already sent it: the `turn_*_on` loops then wait for `_off` (ZP:1222-1237). |
| 7 | `M perk_fx(undefined, 1)` + `M thread perk_fx("<x>_light")` (revive / doubletap / sleight; not jugg, quirk 1b) | NP:235-247, ZP:1525-1537 | yes (lights) |
| 8 | revive: `level.revive_machine_spawned = 1` | NP:239 | **yes**: `reenable_quickrevive` returns early otherwise (ZP:3159-3160) |
| — | intro sounds/clientfield, `fx` entity, path, `linkto/unlink` | NP:167-182,224-226,229-230 | skip |
| — | `bring_perk_landing_damage` (earthquake, `radiusdamage`, forced prone, shellshock, zombie gibs + `zombie_total++`) | NP:228,257-299 | **skip**: it would damage the player and change the round budget |
| — | `exploder(500 + script_int)`, `exploder(511)` | NP:262-263 | **to measure**: a persistent scorch mark (then replay it) or a one-shot FX (then skip) |
| — | `vibrate`, `playsound("zmb_perks_power_on")` | NP:233-234 | optional |

The visual result is accepted on purpose: during the resume blackscreen or hold
the machine **appears in place**, with no fall. The DLC5 port already ships the
same compromise for Shi No Numa: `sumpfshuf_pin_start` pins the QR "instantly …
(no reveal)" (`artifacts/dlc5/iwd/usermaps/zm_sumpf/scripts/zm/zzz_zz_zzzzzzzsumpfshuffle.gsc:91-119`).

### 4b. Arrivals still due after the resume

For machines **not** yet landed at save time, the mod's scheduler (§5) has two
options:

- **Recall** (the sequence above) when the window comes up. This is the
  simplest choice, with no visual cue.
- **Mod-owned fall**: `M moveto(final, t)` from +8000 + `setclientfield(
  "clientfield_perk_intro_fx", 1/0)` (the clientfield is registered at ZP:3128,
  client side the meteor fx at `_zm_perks.csc:45,155-160`), then steps 1–8.
  There is no vehicle and no mutex. On the guest, `moveto`
  (`ScriptEntCmd_MoveTo`) is in `research/evidence/guest-server-builtins.tsv`.
  `setclientfield` and `anglestoforward` are not in the inventoried tables
  (their scope is partial, see `guest-server-builtins.scope.md`). Stock
  `zm_nuked_perks` loads on the port and uses them, so they resolve there in some
  form. This is an inference, not a measurement.

Driving the vehicle ourselves (`attachpath`/`startpath`, present on the guest
as `CMD_VEH_AttachPath` / `CMD_VEH_StartPath`) would be the faithful copy. It is
not needed and not recommended.

## 5. Collision with the stock schedule: park the thread on its own mutex

At every map load (NEW GAME as well as RESUME) `perks_from_the_sky` restarts
from zero. After a resume at round N, its windows whose drawn round is ≤ N fire
one after another, separated only by the waits. The stock code therefore
"catches up" on its own, but **with a fresh random draw of identities**: it
diverges from the save and would deliver a machine we recalled a second time
(§3).

**Proposed mechanism (no `replacefunc`):** `flag_set("perk_vehicle_bringing_in_perk")`
**before** the stock solo delivery. The stock thread then enters
`bring_perk(revive)` and blocks at its **first** statement with an effect,
`flag_waitopen` (NP:166, CU:774-778). Nothing has been done at that point
(NP:161-165 are locals). It stays parked and holds its local arrays. All later
deliveries go through the same entry, so they never run. The flag is only read
by `bring_perk` and `perk_follow_path` (grep across artifacts: no other user).

Timing:

- The mutex exists from `init_nuked_perks` (NP:15), before `_zm::init`.
- The stock solo delivery comes at `initial_blackscreen_passed + 9…19 s` (NP:357-365).
- On Android, `initial_blackscreen_passed` was measured to be released **while**
  the gate callback is still held (t=3850 ms against callback entry at 2050 ms,
  [round-gate-android.md](round-gate-android.md)). The current hold (prompt)
  can exceed 9 s, which matches what the user observes: "the Revive drops ~4 s
  after load".
- **So: park when the gate callback is entered** (`sq_map_start_hold`,
  `mod/_savequit_main.gsc:52-53`) whenever a Nuketown save exists. **Release**
  with `flag_clear` on NEW GAME or on refusal: CU:760-772 notifies, and the
  stock thread resumes exactly as stock, only later. On RESUME the thread
  **stays parked for the whole session**, and the adapter owns the schedule.
- If the gate comes too late (the stock revive already landed): `T.trigger_off`
  is undefined, the recall skips it (idempotent through precondition 0), and the
  stock thread parks on the next call.

Mod-owned schedule after a resume (the stock behaviour reproduced as a pure
function): `d = |landed \ {revive}|` deliveries already done in solo; the next
window is `windows[d]`. Draw its round in its range. Once `round_number ≥ draw`,
apply the window's wait, then pick a random machine among the ones not landed.
Repeat until the list is empty. If the save was taken in the middle of a
`wait(30..119)` (window passed, machine not delivered yet), the resume simply
redraws it. The distribution stays the stock one.

Residual risk: a resume after `flag_clear` but before the stock thread
re-evaluates (NEW GAME path only) is not a problem, because the flag is not set
again on that path. Clearing and then re-setting the flag in the same frame must
**never** be relied on: whether a `waittill` resumes synchronously is not
established.

## 6. Pack-a-Punch

It follows the same route. `machine_triggers[4] = getent("specialty_weapupgrade",
"script_noteworthy")`, `machines[4] = getent(T.target)` → `vending_packapunch`
(NP:353-356, ZP:3033-3038), the same lift and the same `bring_perk`. Its
specifics: offset 0 (no branch at NP:185-209), blocker **deleted** (NP:211-212),
`turn_on_notify = "Pack_A_Punch_on"` (NP:41). That notify is consumed by
`turn_packapunch_on` (on model, ZP:911-952) and by `vending_weapon_upgrade`
when it is waiting for power (ZP:520-525). In solo the PaP is one of the four
random draws. Its activation also arrives through power (`pap_power_on`,
PW:655-661), so the trigger usability (`trigger_off`) is still the only landed
criterion. Possible quirk: `perk_machine_spawn_init` looks for a `pack_flag`
through `getstruct(pos.target)` (ZP:3039-3046). On an override struct, `target`
names the blocker entity (NP:85), so the flag probably does not exist. This is
not measured and has no effect on the payload. **Same treatment as the perks.**
The landed criterion and the recall sequence do not change.

## 7. Payload

A minimal payload, in the existing `world` envelope of the extension
(`nuketown.world`, schema v6 **unchanged**: a typed object inside the extension
data, following the Die Rise model `highrise.world`):

```
nuketown.world = { v: 1,
  machines: [ { perk: "specialty_quickrevive", landed: 1, loc: <int> }, … 5 entries ] }
```

- **One landed boolean per identity** (revive, sleight, doubletap, jugg, pap)
  is enough to restore the **capability** (the perk can be bought, PaP usable)
  and to rebuild the stock schedule (`d`, §5).
- `loc = machine.script_int` (ZP:2921) is one integer that costs nothing to
  capture. It is the per-location key used by the map itself
  (`perk_arrival_path_<script_int>` NP:177, `exploder(500+script_int)` NP:262).
  The new draw at reload (NP:55,79) puts the machines at **other** locations. So
  the payload carries `loc` from v1, even if the first replay ignores it (§8
  "level A").
- Refusals: an unknown identity, a duplicate, a missing entry, or a `landed`
  value outside {0,1} each give a named refusal before mutation.
- **Old saves** (player-only adapter, before this payload): no
  `nuketown.world`, so the planner keeps the named omission `nuketown-machines`
  (`_savequit_nuketown.gsc:218`) and never invents a state. The stock route
  must then **not be parked** (otherwise no machine would ever arrive). Today's
  behaviour, where stock delivers its own machines, stays in place. Note:
  `nuketown-machines` is a **warning key**, not a payload. No saved field
  carries it.

## 8. Recommended resume sequence

**Recall directly, no replayed fall.** Two levels (project rule for
multi-instance mechanics: identity + state when the identity is proven,
otherwise a conservative global state):

- **Level A (recommended first):** park at gate entry → wait for the lift to
  finish → for each `landed=1`, recall at the **new** location drawn by this
  load → mod-owned schedule for the others. If a recalled machine's `loc`
  differs from the saved one, emit a named warning (`nuketown-machine-location`).
  The capability (which perks can be bought, PaP) is exact. The location may
  differ.
- **Level B (exact location, later):** before the recall, swap the **location
  bundles** between machines of the same pool so that `script_int` matches the
  save. The bundle is `M.original_pos/original_angles/script_int`, `T.realorigin`
  (the trigger is off: change `realorigin`, not `origin`, CU:1011-1017,1037),
  `T.clip` (`connectpaths` at the old position, move, `disconnectpaths`),
  `T.bump`, and the reference `T.blocker_model`. The `turn_*_on` threads hold
  **entity references** (ZP:1214-1215…), so moving entities keeps them valid.
  Two blockers: a saved location may be **unused** in the new draw (the solo
  pool has more structs than machines: index 0 and ≥5 are unused, NP:79-81).
  The number of structs per pool has not been extracted. A swap is impossible
  across pools (solo revive against the others, NP:47-71).

Visual compromise accepted at both levels: machines already landed are in place
when control returns. There is no fall, no landing shake and no stun.

## 9. Genericity (DLC5, not implemented)

The concept transposes in two parts:

1. **"Park the stock delivery on its own lock."** This works only when the
   delivery starts with a wait on a script-visible lock and has no side effect
   before it. Otherwise a new interception method is needed, case by case.
2. **"Recall to the final pose = second half of the stock routine, without the
   transit"**. This works for any one-shot "arrival / reveal" mechanic whose end
   state is deterministic given (identity, location key). The Shi No Numa
   precedent above already pins a machine without a reveal. The Kino / Der Riese
   / Five teleporters (for Five, the client script `zm_pentagon_teleporter.csc`)
   are **multi-state** mechanics, not arrivals. Only part 2 applies there, as a
   coarse state ("ready / not ready"). Moon (excavators) does not apply: it is a
   cycling mechanic, not a one-shot arrival.

## Proven / hypothesis / to measure in game

**Proven (PC sources, cited):** lifecycle §0; NP:166 is the first effectful
statement of `bring_perk`; the queue is local; the offset is applied once per
arrival and the jugg quirk (offset 0); `trigger_off` as an exact marker; power
independent of landing; `level.nuked_perks` is static; the mutex is used only
by `zm_nuked_perks`; the round windows and their draws.

**Hypotheses:** the PC→Android equivalence of these scripts (shared names); the
guest resolves `setclientfield` / `anglestoforward` (used by stock scripts that
do load); the parked thread costs nothing for the whole session; an assignment
to `origin` after the lift is final (no residual mover).

**To measure in game (Android first, PC for comparison):**
1. Order on the device: gate entry (`sq_map_start_hold`) against
   `initial_blackscreen_passed` against the stock revive arrival. The parking
   must come first. The probe should log `gettime()` at all three, plus
   `T.trigger_off` for all five triggers.
2. Parking: with the flag set at gate entry, no machine arrives for ≥ 3 minutes
   at round ≥ 5. After `flag_clear` (NEW GAME), the revive arrives, then the
   stock windows run normally.
3. Recall of each identity (all 5, the revive at both solo locations): position
   identical to a stock arrival (compare `origin` with a stock-landed run), perk
   can be bought, PaP usable, lights, no damage. Also check whether
   `exploder(500+script_int)` leaves a persistent mark, and whether the light
   FX shows without `vibrate`.
4. Inter-round in-flight case: force a save while the mutex is set (not by us).
   The immediate postponement has to apply (no save published, named reason).

## Offline tests to write first (before any code)

In `tools/` following the existing offline model (`tools/lib/gsc_offline.js`,
`nuketown_queue_tests.py`), with guards that fail loudly when their inputs are
missing:

1. **Capture**: a trigger fixture with `trigger_off` = 1/undefined plus
   `machine.script_int` → payload `{perk, landed, loc}` × 5. A missing, extra or
   duplicate identity is refused.
2. **Codec round-trip** `nuketown.world` v1, plus every refusal case (landed
   outside {0,1}, non-integer `loc`, unknown `perk`).
3. **Recall sequence**: for each identity, assert the offset (doubletap 20 /
   sleight 5 / revive 10 / jugg 0 / pap 0), blocker hide against delete,
   `revive_machine_spawned`, `quick_revive_final_pos`, notify `turn_on_notify`,
   and **no** effect marker for landing damage. Idempotence: a second recall on
   a landed machine does nothing (precondition 0).
4. **Schedule**: for every subset of landed machines × round N ∈ {1…26}, the
   remaining deliveries are exactly the machines not landed, each one once,
   starting at `windows[d]`.
5. **Old save**: no `nuketown.world` → the `nuketown-machines` omission is
   present, parking is **not** requested, and no machine state is produced.
6. **Static guard**: every qualified stock reference introduced (`flag_set`,
   `flag_clear`, `trigger_on`, `_zm_perks::perk_fx`, `exploder` if kept) is in
   `tools/lib/mod_stock_refs.tsv`, and no Plutonium-only builtin is used.

## Unverified

1. Real device ordering of gate entry, blackscreen and stock revive arrival
   (experiment 1 above). Without it, parking at gate entry is not proven to
   come first.
2. Effective parking and release on Android (experiment 2), and the absence of
   a side effect from a thread parked for a whole session.
3. A Quick Revive granted without the machine (a free-perk path) before the
   solo revive lands would break the arrival proof of §1 "Exhausted solo Quick
   Revive". The stock `free_perk` powerup (`give_random_perk`,
   `_zm_powerups.gsc:1976-1996`) is registered with `func_should_never_drop`
   (`_zm_powerups.gsc:103`); whether a Nuketown path makes it drop was not
   established. Even then three such grants would be needed before the revive
   lands (9-19 s after the blackscreen, NP:357-365).
4. Recall fidelity for each identity, plus the nature of `exploder(500+n)`
   (experiment 3). Then extract the Nuketown mapents (`tools/extract_stock_mapents.py`
   on `zm_nuked`) to count the structs of the `solo_revive` and
   `zm_random_machine` pools, which level B requires.
