# Nuketown: perk machine arrival, Quick Revive after resume, delivery queue

Nuketown's falling perk machines: how they are replayed, the Quick Revive diagnosis after a v7 resume, and the earlier conditional delivery-queue design.

This file merges former standalone research documents, one part each. Section numbers carry the part letter (`§B.3` is section 3 of part B); a bare `§n` inside a part refers to that part. Short aliases defined in a part preamble (for example **AF**, **AL**) keep pointing at the part they name.

| Part | Former file | Subject |
|---|---|---|
| A | `nuketown-perk-arrival.md` | Nuketown perk arrival: replay the fall or recall the machine (2026-11-05) |
| B | `nuketown-quickrevive-resume.md` | Nuketown: Quick Revive "absent" after resuming a v7 save (2026-11-06) |
| C | `nuketown-queue-design.md` | Nuketown delivery reconciliation: conditional design (2026-11-04) |

## Part A: Nuketown perk arrival: replay the fall or recall the machine (2026-11-05)


Owner: task `c2e75a45` (research); implementation status appended by task
`4d125875` below. The research itself made no change to `mod/`, `tools/` or the
device. This report evaluates the `nuketown-machines` omission named by the
shipped player-only adapter (`mod/_savequit_nuketown.gsc:9,218`). It adds a
route that **does not need `replacefunc`**: park the stock delivery thread on its
own mutex. [nuketown.md](nuketown.md#part-c-nuketown-delivery-reconciliation-conditional-design-2026-11-04) still owns the
`replacefunc` interception experiment. This document does not edit it.

### Implementation status (2026-11-05)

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

### A.0 Stock lifecycle, in order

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

### A.1 Observable state at the round boundary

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

#### Exhausted solo Quick Revive: `trigger_off` qualified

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

### A.2 `level.nuked_perks`

These are five static `spawnstruct`s: `model`, `script_noteworthy`,
`turn_on_notify` (NP:21-41). They are read only during the init draw
(NP:57-60,84-87,115-118) and copied into the override structs. Neither
`bring_perk`, `perks_from_the_sky` nor `turn_*_on` reads them afterwards.
Index 4 is the PaP (`specialty_weapupgrade`, `Pack_A_Punch_on`). **This is not a
state source.** It carries no landed bit, no location and no queue. It is only
useful as the closed list of the 5 identities and their `turn_on_notify` names.

### A.3 Replay `bring_perk` at resume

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

### A.4 Direct recall: the exact sequence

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

#### 4b. Arrivals still due after the resume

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

### A.5 Collision with the stock schedule: park the thread on its own mutex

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
  [resume.md](resume.md#part-g-android-round-gate-town-runtime-probe)). The current hold (prompt)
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

### A.6 Pack-a-Punch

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

### A.7 Payload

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

### A.8 Recommended resume sequence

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

### A.9 Genericity (DLC5, not implemented)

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

### Proven / hypothesis / to measure in game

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

### Offline tests to write first (before any code)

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

### Unverified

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

## Part B: Nuketown: Quick Revive "absent" after resuming a v7 save (2026-11-06)


Owner: (research, diagnosis only). This note changes nothing in
`mod/`, `tools/` or `scripts/`, and nothing on the device (ADB was read-only:
three `adb pull`). Code citations are `file:line` on `main` `06fd700`. Stock
citations use the abbreviations of
[nuketown.md](nuketown.md#part-a-nuketown-perk-arrival-replay-the-fall-or-recall-the-machine-2026-11-05): **NP** =
`zm_nuked_perks.gsc`, **ZP** = `_zm_perks.gsc`, both decompiled **PC x86**
sources. Device facts come from the **Android** port (T6Requiem 2.1.0-beta,
`SM_F971B`).

### B.0 Answer

**The mod put the Quick Revive back, but not where the maintainer left it.** The save had
the machine on solo-revive location **key 2**. The resumed load drew **key 4**
for the solo revive, and the resume recalled the machine there, about **1036
units** away. The old spot showed its crate pile again. Seen from the old spot,
the machine was gone.

This is the designed **level A** fallback of the Nuketown adapter, not a
regression in this build. For the solo revive it is the **normal** case. The
revive is alone in its draw pool (NP:47-60), so level B can never move it. A
fresh load draws the saved key only 1 time in 4. The design already said so
([nuketown.md](nuketown.md#part-a-nuketown-perk-arrival-replay-the-fall-or-recall-the-machine-2026-11-05) lines 33-37: "absent from
a new draw with probability … 3/4 for the revive"). The N1 protocol lists it as
an "accepted degraded pass" (the 2026-11-06 audit (unpublished) §4 N1). The player was never told: the `nuketown-machine-location`
warning was set, but no screen showed it (§5).

**Confidence: medium-high.** The game-server state is measured: device log,
recall event, coordinates. Two points are not measured. (1) Whether the maintainer looked
at key 4. (2) Whether the client actually drew the machine there. The in-game
protocol (§7) settles both in one round-2 run.

### B.1 Evidence that existed after all

The card says "no usable `sq_nk|`". That is true of `t6requiem_log.txt`. But
`logprint` writes to **`mods/DLC5/games_mp.log`**, and that file still held
both Nuketown sessions of 2026-11-06.

| File (device → host copy, scratch) | Bytes | SHA-256 |
|---|---:|---|
| `/sdcard/Emu/pluto_t6_full_game/mods/DLC5/games_mp.log` (mtime 21:53) | 9,538,458 | `52269747be8c55f50441463bb35ddfeeac9d499a3448b1083ff67f16f03c148d` |
| `…/players/config_zm.cfg` (mtime 21:56) | 70,918 | `4e8512c8035bfa4eb3f66babbd51de8b92d67511cd2a7564f307631efb56396c` |
| `…/t6requiem_log.txt` (mtime 21:56) | 123,771 | `65bea31025dc529a5f0e291b5ed153912a87b65925fec104fb26ba3d08176e14` |

The host copies sit in the profile scratch directory (pruned after 24 h). The
lines below are verbatim, so this note does not depend on them.

**Session 1: NEW GAME (`InitGame zm_nuked` at line 68128).** There is no `park`
event. The slot then held a v6 player-only save, so the decision was
`no-world-payload` (`_savequit_nuketown_machines.gsc:251`).

```
68130  0:00 sq_nk|1|100|observe|round=1|off=11111|
68132  0:02 sq_nk|2|2100|gate|round=1|off=11111|entered=2050
68187  0:07 sq_nk|3|7300|blackscreen|round=1|off=11111|
68572  0:39 sq_nk|4|39300|arrive|round=1|off=01111|specialty_quickrevive loc=2 at=(-73.3238, 745.518, -68)
```

**Session 2: RESUME (`InitGame zm_nuked` at line 68616).** Here the parking
happens at init. This proves that a committed v7 save with a valid
`nuketown.world` existed for this launch identity
(`_savequit_nuketown_machines.gsc:244-255`).

```
68618  0:00 sq_nk|1|0|park|round=1|off=11111|late=0
68619  0:00 sq_nk|2|100|observe|round=1|off=11111|
68621  0:02 sq_nk|3|2100|gate|round=1|off=11111|entered=2050
68676  0:07 sq_nk|4|7300|blackscreen|round=1|off=11111|
68731  0:11 sq_nk|5|11850|swap|round=2|off=11111|specialty_weapupgrade=8 specialty_rof=6
68732  0:11 sq_nk|6|11850|recall|round=2|off=01111|specialty_quickrevive loc=4 at=(-841.873, 51.2787, -61)
68733  0:11 sq_nk|7|11850|resume|round=2|off=01111|missing=0 location=3 late=0
68734  0:11 sq_nk|8|11900|arrive|round=2|off=01111|specialty_quickrevive loc=4 at=(-841.873, 51.2787, -61)
```

The next `InitGame` (line 69108) is `zm_transit`, and no other `sq_nk|` line
follows. So after the resume the revive trigger never went off again: the
`off=` mask stays `01111`.

**Location keys.** These were measured in the PC map entities. I re-extracted
`maps/mp/zm_nuked.d3dbsp.ents` from `zone/all/zm_nuked.ff` with the OAT
Unlinker (`--include-assets mapents`, output to scratch). Its SHA-256 is
`101b17866e9abcd30940ed8bbd953af495aca067a86a145c1bdafd2f10760146`, the same
digest as `research/RECON.md`. Each `solo_revive` struct targets a ground
struct, which targets one `p6_zm_cratepile` blocker:

| Key | Ground struct (`origin`, `angles`) | Blocker (crate pile) | Landed pose seen on device |
|---:|---|---|---|
| 1 | `pf15_auto2907` (-455.42, 617.4, -68), yaw 155 | `pf15_auto2910` | — |
| 2 | `pf15_auto2906` (-82.07, 740.67, -68), yaw 299 | `pf15_auto2908` | (-73.32, 745.52, -68), session 1 |
| 3 | `pf15_auto2901` (804.1, -56.86, -71), yaw 284.2 | `pf15_auto2909` | — |
| 4 | `pf15_auto2903` (-844.93, 60.8, -61), yaw 197.8 | `pf15_auto2911` | (-841.87, 51.28, -61), session 2 |

Both landed poses lie 10 units from their struct, which is the revive offset of
NP:197-203. So the recall reproduced the stock landing at key 4 exactly. The
horizontal distance between the two poses is 1035.7 units.

### B.2 The state path, capture to restore

**Capture** (at the round boundary, `_savequit_nuketown.gsc:185-216`):

1. `postpone_if_in_flight()` runs before any snapshot read
   (`_savequit_nuketown.gsc:189` → `_savequit_nuketown_machines.gsc:157-163`).
2. `capture_world()` (`_savequit_nuketown_machines.gsc:167-176`) → `live()`
   (`:73-121`). Each `zombie_vending` trigger gives `off = trigger_off` (`:89`)
   and `disabled = off && revive && revive_exhausted()` (`:91`). Then
   **`landed = 1` unless `off && !disabled` (`:94-95`)**, and `loc =
   t.machine.script_int` (`:97-99`).
3. The payload `nuketown.world` v1 persists **three fields per machine**:
   `perk`, `landed` (0/1), `loc` (1..10)
   (`_savequit_nuketown_format.gsc:11,54-74`). The parser is strict
   (`:99-136`). Nothing else is saved: no origin, no blocker state, no
   `quick_revive_final_pos`.

In session 1 the revive had landed by stock (`bring_perk`, NP:227
`trigger_on`), and its quota was untouched. So this save held **revive
`landed=1, loc=2`**.

**Restore** (RESUME, `_savequit_nuketown.gsc:218-250`):

1. At init, `register()` calls `park_for_saved()`
   (`_savequit_nuketown.gsc:54` → `_savequit_nuketown_machines.gsc:232-255`).
   It raises `perk_vehicle_bringing_in_perk`, and the stock solo delivery stays
   blocked at NP:166 (device: event `park … late=0`).
2. `apply_player` comes first (`_savequit_nuketown.gsc:241` →
   `_savequit_core.gsc:24-33`). It re-grants the Quick Revive **perk** whatever
   the machine state (`_savequit_restore.gsc:436-442`) and reads it back
   (`:329-343`, `:321-322` for the counters).
3. `resume(world, report)` (`_savequit_nuketown.gsc:246` →
   `_savequit_nuketown_machines.gsc:539-592`) runs these steps:
   - `park()` reports "already parked" (`:542`, `:185`);
   - `wait_settled()` waits for the stock lift (`:556`, `:516-529`);
   - the irreversible phase starts and the adapter takes the schedule
     (`:558-560`);
   - **`place()` (`:561` → `:379-405`)** handles the revive (saved key 2, live
     key 4). `holder(entries, 2)` is `undefined`, because nothing occupies an
     undrawn key. So the revive keeps key 4 with reason **`"location 2 not
     drawn"` (`:390-392`)**;
   - the recall loop (`:563-571`) runs because `r.landed == 1`. `recall(e)`
     (`:413-444`) hides the key-4 blocker (`:423`), lands the machine with
     `land()` (`:448-468`, offset 10), turns the trigger on (`:427`), sends
     notifies and lights, and sets `level.revive_machine_spawned = 1`
     (`:436`);
   - `e.loc (4) != r.loc (2)` gives `location++` (`:580`), then
     **`nuketown-machine-location`** (`:586`), `machines` restored (`:588`),
     and the event `resume missing=0 location=3 late=0` (`:590`).
4. `_savequit_buildables_report::warning` writes the sentence
   `nuketown-machine-location: a perk machine is back at this match's drawn
   location, not its saved one` into `level.sq_restore_warning`
   (`_savequit_nuketown.gsc:248`, `_savequit_buildables_report.gsc:38,53`).

**The predicate that makes the revive "disappear" from its spot:**
`_savequit_nuketown_machines.gsc:390-392`.

```
h = holder(entries, r.loc);                         // :390
...
if (!isdefined(h)) reason = "location " + r.loc + " not drawn";   // :392
```

For the solo revive this branch runs every time the saved key differs from the
live one. Only one struct in the revive pool carries a machine (NP:56-60), and
the other three stay empty on every load. `_savequit_nuketown_machines.gsc:103-105`
states it: "it is alone in its pool, so level B never moves it". Nothing
touches the blocker of the saved key, so the `p6_zm_cratepile` at key 2 reads
as "no machine here".

**Offline reproduction (no change to `tools/`).** A scratch script ran the
existing harness (`gsc_testkit.GSCRunner`, op `transaction`, fixture
`nuketown_machines(draw={…revive: 4})`). The save had the revive `landed=1,
loc=2`, QR held, `solo_lives=1`, `solo_lives_given=1`. Result:

- `map_start 1`, `nuketown_park: parked`;
- `restored` ends with `machines`, and `unsupported` is
  `["nuketown-machine-location"]`;
- trace: `nuketown: location specialty_quickrevive location 2 not drawn`;
- revive `loc 4, pose landed, hidden false`, `blocker_4 hidden`;
- `sq_nk|…|recall|…|specialty_quickrevive loc=4`.

This matches the device run. The fixture creates no blocker for undrawn keys,
which is part of the coverage gap (§6).

### B.3 Hypotheses from the card: verdicts

| # | Hypothesis | Verdict | Because | Trace that would have confirmed it |
|---|---|---|---|---|
| H1 | `revive_exhausted()` makes capture or resume read a landed revive as "not arrived" | **Ruled out** | `revive_exhausted()` needs `solo_lives_given >= 3` (`_savequit_nuketown_machines.gsc:57`). One purchase gives 1 (ZP:2027), and the buy trigger only goes off at ≥ 3 (ZP:1942-1944), so the landed revive read `off=0`, `landed=1` (`:89,94-95`). The device recall came from `resume()` itself, which only happens when `r.landed == 1` (`:569-570`): it shares `t=11850` with `resume` (seq 6 → 7). A saved `landed=0` would show as a schedule `recall` + `deliver` 9-19 s after the resume (`_savequit_nuketown_schedule.gsc:57,98-102`). | `sq_nk` `recall-disabled` (`:495`) or a late `deliver`; in `sq_diag_trace` no location note; at capture, `off=1xxxx` |
| H2 | The recall needs a `targetname`/entity (`vending_revive`, `zombie_vending`) that does not exist at `plan_world` time on this port | **Ruled out** | `plan_world` never touches the machines. It only declares report keys (`_savequit_nuketown.gsc:62-77`). The recall runs in `restore()` (`:246`). `live()` reaches machines through `getentarray("zombie_vending")` + `t.machine` (`_savequit_nuketown_machines.gsc:76,97`). The `vending_revive` lookup only serves the exhausted, replaced revive (`:106-111`). Device: `recall` reported the entity and its origin. | `sq_diag_fail 1` and `sq_diag_restore_err` with `nuketown: machines-unreadable (…)` (`:147-151`, resume returns 0 at `:557`, before `:558` so rollback is allowed) |
| H3 | The parking breaks, the schedule lifts the machine again (in flight, invisible) | **Ruled out** | Device: `park late=0` at t=0, no `release` (`:224`), no `lift` event (`_savequit_nuketown_schedule.gsc:234-236`). The mask stays `01111` until the next map. The release is impossible once owned (`_savequit_nuketown_machines.gsc:217`; tick guard `_savequit_nuketown_schedule.gsc:143-145`). The schedule only ever calls `recall`, which lands (`:98,128`); it lifts nothing. Limit: `observe()` tracks `trigger_off`, not the position. A stock move that leaves the trigger alone would not be logged. The only stock paths that move the revive this way need flag `solo_revive` (ZP:1059-1060, 1158-1170, 3319). | `sq_nk` `release`, then a stock flight (`arrive` at its stock time) or `lift`; `off=1xxxx` after the resume |
| H4 | The adapter refused, `nuketown-machines` raised and unseen | **Ruled out** | `resume … missing=0` means `nuketown-machines` was never added (`:585`), and `machines` is in `restored` (`:588`). A refusal before mutation would release the parking (`_savequit_nuketown_schedule.gsc:143-145`) and the stock would deliver QR again. | `sq_diag_unsupported` contains `nuketown-machines`; `sq_diag_fail`/`sq_diag_restore_err` set; `sq_nk` `release` |
| H5 | **Level A: the revive came back at this load's draw (key 4), not at its saved key (key 2)** | **Confirmed (server side)** | Device lines 68572 vs 68732-68733. The predicate is `_savequit_nuketown_machines.gsc:390-392`, and `:580,586` turn it into the warning. The offline replay gives the same outcome (§2). | `sq_diag_unsupported` contains `nuketown-machine-location`; `sq_diag_trace` contains `nuketown: location specialty_quickrevive location <saved> not drawn`; `sq_nk` `recall … loc=<new>` ≠ `arrive … loc=<old>` of the saving session |

#### What the restored perk implies

`restore_perks` grants the perk before the machines, whatever their state
(`_savequit_nuketown.gsc:241` before `:246`; `_savequit_restore.gsc:436-442`).
`verify_player` then makes the held perk a readback condition
(`_savequit_restore.gsc:341-343`): without QR the resume rolls back. So after
any successful resume **the QR icon is there**. Its presence says nothing about
the machine. If the icon is missing, look at `sq_diag_restore_err`, not at the
machines.

The re-grant also runs the stock `solo_revive_buy_trigger_move`, which hides
the revive's use trigger from that player while he holds QR (ZP:1940, threaded
by ZP:2032). A machine with **no purchase prompt** is therefore the stock state
while QR is held, not a defect.

### B.4 Why it reads as "totally absent"

- Key 2's crate pile (`pf15_auto2908`) is back on screen: the blocker of an
  undrawn key is a map `script_model` that nothing hides. The machine now
  stands at key 4, behind the hidden crate pile `pf15_auto2911`.
- No fall, no sound, no sign: the recall skips transit and landing on purpose
  (`_savequit_nuketown_machines.gsc:16-17,409-412`), and the machine is already
  in place when control returns.
- Nothing on screen says "moved" (§5).

### B.5 Why the maintainer got no warning

`level.sq_restore_warning` is set **after** the restore
(`_savequit_nuketown.gsc:248`). By then the RESUME panel has closed. The
sentence can only be reached through a `VIEW WARNINGS` row of a panel
(`_savequit_panel.gsc:43-50`, `_savequit_hud.gsc:281-284`). The only channel
that copies it into the config is the device probe `zzz_sq_diag.gsc`
(`tools/probe/android-diag/zzz_sq_diag_v6.gsc`: `sq_diag_warn`,
`sq_diag_unsupported`, `sq_diag_trace`, written for about 43 s after load).
The next launch overwrote those keys (TranZit run, current config:
`sq_diag_map "zm_transit"`).

### B.6 Offline coverage

`python3 tools/test_roundtrip`, run in this worktree:

| Condition | Result |
|---|---|
| fresh worktree (no `artifacts/`) | **543 run, 1 failure + 35 errors**, exit 1. All are in `buildables_tests.TransitTurbineTests` (missing stock `_zm_buildables.gsc`), as the 2026-11-06 audit (unpublished) §2 predicted |
| with an ignored, uncommitted link `artifacts -> artifacts` | **543 tests, OK**, 48.7 s |

Nuketown machine cases (`tools/lib/nuketown_world_tests.py`):

| Test | Lines | Covers this situation? |
|---|---|---|
| `test_level_a_for_the_solo_revive_pool` | 299-303 | **Yes, and it declares it correct.** Revive saved on key 3, drawn on key 1 → `unsupported == ['nuketown-machine-location']`, revive placed on key 1. The suite turns the maintainer's observation into the spec |
| `test_level_a_when_the_saved_location_is_not_drawn` | 290-297 | The same rule for the other pool (jugg saved on 9, not drawn). Same visual effect, with probability 1/3 per non-revive machine |
| `test_resume_recalls_the_landed_machines_on_the_same_draw` | 252-265 | Lets it pass: the saved revive key equals the draw (`NUKETOWN_DRAW` revive 1), the 1-in-4 case |
| `NuketownTransactionTests.test_world_save_parks_at_init_and_resumes_the_machines` | 564-584 | Lets it pass: same draw for the revive; only doubletap and jugg are moved, inside their own pool |
| `NuketownExhaustedReviveTransactionTests` | 668-729 | Lets it pass: revive saved on its drawn key |
| `test_capture_reads_an_exhausted_revive_as_arrived`, `test_a_revive_trigger_off_below_the_quota_is_still_due` | 445-462 | Rule out H1 |
| `test_parking_holds_for_the_whole_resumed_session`, `test_release_after_ownership_is_refused` | 586-593, 225-229 | Rule out H3 |
| `test_a_refused_resume_releases_the_parking`, `test_invalid_world_payload_refuses_before_mutation`, `test_a_lift_that_never_settles_keeps_the_named_omission` | 606-616, 647-656, 341-346 | Cover H4 and the `missing` path |

**The gap.** No test checks visual continuity: "a machine standing at save time
stands at the **same world position** after the resume". Three limits hide it:

1. Every **transaction-level** test reuses the saved revive key as the draw. The
   real case (a different key, 3 loads in 4) only exists as a unit test that
   asserts level A.
2. The fixture (`tools/lib/gsc_offline.js:616-638`) only creates blockers for
   **drawn** keys, and its structs have no `target`
   (`nuketownLoc`, `:598-600`). No test can see the saved spot's crate pile
   come back, and no fix could take the blocker from an undrawn struct.
3. No oracle compares the landed origin before and after the resume. Tests
   compare location keys against the **live** draw (`placed()`, `:237-250`).

### B.7 Minimal fix design (not implemented)

**Decision for the maintainer (closed question).** Should a machine that was standing at
save time come back **at the same spot** (fix below), or does level A stay
acceptable for v1, with only the warning made visible? This note recommends the
fix. Level A breaks the "same map state" promise for the QR on 3 resumes in 4,
and for 1/3 of the other machines.

**File:** `mod/_savequit_nuketown_machines.gsc`, `place()` (`:379-405`).

**Predicate to change:** `:392`, `!isdefined(h) → "location N not drawn"`. When
the saved key is **free** on this load, **in the same live pool**
(`pool_of(e.loc) == pool_of(r.loc)`, `:307-320`), and `e` is `pristine()`
(`:294-303`), move `e` to that struct instead of falling back:

- the struct comes from the live pool array (`level.random_revive_structs` /
  `level.random_perk_structs`, NP:51-55,75-79). It already carries `origin`,
  `angles`, `script_int` and `target`;
- a new `struct_bundle(s)` builds the bundle that `bundle()` (`:323-337`) reads
  from a spawned machine, following the stock spawn geometry:
  - `pos = s.origin`, `angles = s.angles`, `loc = s.script_int`;
  - `real = s.origin + (0,0,30)` (ZP:2887);
  - `clip_origin`/`clip_angles = s.origin`/`s.angles` (ZP:2908-2909);
  - `bump = s.origin` (ZP:2899);
  - `blocker = getent(s.target, "targetname")` (NP:58,85);
- apply it with the same `connectpaths` / `write_bundle` (`:339-357`) /
  `disconnectpaths` sequence as `swap()` (`:362-373`). Log a new `sq_nk` event
  `relocate`. The old key's blocker stays shown, which is the stock state of an
  unused key.

**Risk to cover in the same change.** `solo_revive_loc()` (`:124-131`) reads
the location of an **exhausted, replaced** revive from
`level.random_revive_structs[0]`, the load's draw. After a relocation, a
capture of that revive would write the drawn key instead of the relocated one.
Keep the relocated key on `rt` and read it there first, or move the relocated
struct to index 0.

**Tests for the fix card** (pseudo-code; `tools/` is not touched here):

```
# fixture (gsc_offline.js nuketownWorld): every pool struct carries
#   target -> blocker_<loc>, and blocker(loc) exists for undrawn keys too.

test_revive_returns_to_its_saved_undrawn_key:
    world   = nuketown_machines(draw={REVIVE: 4, ...})
    payload = saved_rows(landed=(REVIVE,), locs={REVIVE: 2})
    step    = resume(payload, world)
    assert step.unsupported == [] and 'machines' in step.restored
    assert placed(step)[REVIVE] == 2 and machines[REVIVE].pose == 'landed'
    assert blockers[2].hidden == 1 and blockers[4].hidden == 0 and not blockers[4].deleted
    assert connectpaths(at key 4) precedes disconnectpaths(at key 2)
    assert logs contain '|relocate|' then '|recall|specialty_quickrevive loc=2'

test_non_revive_returns_to_its_saved_undrawn_key:     # jugg saved 9, drawn 7
    ... blockers[9].deleted == 1, blockers[7] untouched

test_device_replay_2026_11_06 (transaction):          # this note, section 2
    saved revive landed=1 loc=2, QR held, solo_lives=1, solo_lives_given=1; draw revive=4
    assert report.unsupported has no 'nuketown-machine-location'
    assert readback.power revive loc == 2           # a second save keeps key 2

test_relocated_exhausted_revive_capture_keeps_the_saved_key:
    relocate revive 4 -> 2, then exhaust (solo_lives_given=3, flag), stock replacement
    assert capture row revive == {landed: 1, loc: 2}

# These two encode the old spec and must be inverted:
test_level_a_for_the_solo_revive_pool               (nuketown_world_tests.py:299)
test_level_a_when_the_saved_location_is_not_drawn   (nuketown_world_tests.py:290)
# Level A stays only for: cross-pool, unreadable pools, PaP flag, landed/lifting holder.
```

`nuketown-machine-location` then only marks the real level-A cases. Also update
N1 in the audit protocol: the "accepted degraded pass" goes away for an undrawn
key.

### B.8 In-game confirmation protocol (round 2, about 6 min)

This confirms H5 and rules out a rendering defect at the new spot. It uses the
helpers of the 2026-11-06 audit (unpublished) §4.0 (`pullcfg`, `pulllogs`, `sqdump`),
and every command only reads.

1. `adb shell wc -l /sdcard/Emu/pluto_t6_full_game/mods/DLC5/games_mp.log`
   → note **N**.
2. Nuketown → **NEW GAME REPLACE THE SAVE**. Wait for the QR to land (the stock
   delivery starts 9-19 s after the blackscreen, NP:357-365, then flies; on
   2026-11-06 it landed 32 s after it) and **remember the spot**. Buy it.
3. At the end of round 1 do **AIM + MELEE** and wait for `ROUND 2 SAVED`.
   Quit with the pause menu.
4. Relaunch Nuketown → **RESUME** within 30 s. Wait **60 s** in game: the
   `zzz_sq_diag` probe writes for about 43 s after load.
5. Look before you pull:
   - Is the **QR icon** there? (expected: yes, §3)
   - Is there a **crate pile** at the old QR spot? (expected: yes, if the key
     changed)
   - Visit the four solo-QR spots (§1 table). Exactly **one** of the four has
     no crate pile: that is where the machine must stand. Is it there and lit?
     (no purchase prompt: expected while QR is held)
6. Pull and read:

```sh
adb pull /sdcard/Emu/pluto_t6_full_game/players/config_zm.cfg /tmp/nk.cfg
grep '^seta sq_diag_' /tmp/nk.cfg
adb pull /sdcard/Emu/pluto_t6_full_game/mods/DLC5/games_mp.log /tmp/nk-games.log
tail -n +N /tmp/nk-games.log | grep -a 'sq_nk|'
```

| Key / line | Expected (H5) | Suspect, and what it means |
|---|---|---|
| `sq_diag_map` | `zm_nuked` | other map: the keys come from another run. Quit to the menu, pull again |
| `sq_diag_intent` | `resume` | anything else: not a resume |
| `sq_diag_fail` | `0` | `1`: terminal failure. Read `sq_diag_restore_err` (H2 if `machines-unreadable`) |
| `sq_diag_restore_err` | empty | non-empty: refusal or rollback. QR icon and machines are then both stock |
| `sq_diag_restored` | ends with `machines` | no `machines`: `missing > 0` (`_savequit_nuketown_machines.gsc:585,588`) |
| `sq_diag_unsupported` | `nuketown-machine-location` when the key changed; nothing Nuketown when it did not (1 in 4) | `nuketown-machines`: H4 or a lift that never settled; `nuketown-machines-late`: the stock delivered before the parking |
| `sq_diag_warn` | `Restore warnings: nuketown-machine-location: a perk machine is back at this match's drawn location, not its saved one …` | as above, as sentences |
| `sq_diag_trace` (last 8 notes, `_savequit_diag.gsc:15`) | `nuketown: park parked` and `nuketown: location specialty_quickrevive location <K_save> not drawn` | `nuketown: park no-world-payload` / `refused: …`: the save is not a valid v7 world save |
| `sq_nk` session 1 | `arrive … specialty_quickrevive loc=<K_save>` | — |
| `sq_nk` session 2 | `park … late=0`, then `recall … specialty_quickrevive loc=<K_new> at=(…)`, `resume missing=0 location≥1`, `arrive … loc=<K_new>` | `release`, `lift`, `recall-disabled`, or no `recall`: H3/H1/H4, see §3 |

**Reading the result:**

- `K_new ≠ K_save` and the machine stands at `K_new`: **H5 confirmed**. Go to
  the §7 fix (the maintainer's decision).
- `K_new ≠ K_save`, `recall` logged, **no machine and no crate pile** at
  `K_new`: the game server placed it, but the client does not draw it. That is
  a new defect: open a rendering card. Stock precedent for assigning `origin`
  after a `moveto`: ZP:3359 then ZP:3400.
- `K_new == K_save` (1 in 4) and the machine stands there: consistent with H5.
  Run the variant.

**Variant (no new save needed):** quit and **RESUME again** two or three
times. Each load redraws the revive key, and the saved key stays `K_save`. H5
predicts that the machine changes spot from launch to launch and stands at
`K_save` about 1 time in 4, with no `nuketown-machine-location` on those
launches. Note the QR icon on each launch too (always present, §3).

### Open

- RECON should take in two facts from this run: on the port `logprint` lands in
  `mods/DLC5/games_mp.log`, and the four solo-revive keys with their
  coordinates. Writing them there is out of scope for this card (one file
  only).
- the 2026-11-06 audit (unpublished) §4 N1 calls level A an
  accepted pass. If the maintainer takes the fix, that line has to change.

### Unverified

1. That the maintainer looked at key 4 (-842, 51) during session 2. That is the only fact
   separating "moved" from "not drawn by the client".
2. That the client draws a `script_model` whose `origin` was assigned after a
   finished `moveto`, **on the Android port**. The stock does it (ZP:3400,
   NP:215) and the server shows `at=(-841.873, 51.2787, -61)`, but no client
   observation exists.
3. Which landmark each key corresponds to (yard, garage, street). Only
   coordinates are measured. The crate-pile rule in §8 does not depend on it.
4. Whether any panel on the port offers `VIEW WARNINGS` after a resume.

## Part C: Nuketown delivery reconciliation: conditional design (2026-11-04)


> **v6 refusal superseded for the player-only route (2026-11-05).** The
> "Keep the existing `v6-map-unsupported` refusal" decision below still applies
> to a machine-restoring adapter, but the whole-map refusal is gone with the
> static registry: the shipped player-only `_savequit_nuketown` adapter accepts
> the measured tuple, and the four machines and Pack-a-Punch remain named
> omissions (`nuketown-machines`), not a resume refusal.

> **Status update 2026-11-04 (later the same day).** The user scoped a first,
> player-only Nuketown step: `mod/_savequit_nuketown.gsc` now ships that adapter
> and the measured launch tuple is accepted. It replays the player and the round
> only; the four perk machines and the Pack-a-Punch are still **not** restored and a
> resume names that gap (`nuketown-machines`). The "no production adapter"
> decision below applied to a machine-restoring adapter and remains true for it:
> this document still owns the queue/interception experiment and its Android
> protocol. A later machine-restoring adapter must not treat the player-only
> adapter as evidence that delivery interception works.

### Decision

Keep the existing `v6-map-unsupported` refusal. No production adapter is
justified by these experiments. The stock source below is the decompiled **PC
x86** patch; Android runtime equivalence is not established. This report owns
the design experiment; `RECON.md` indexes the finding.

### Experiment 1: thread interception

`artifacts/map-compatibility/source/zm_nuked_patch/maps/mp/zm_nuked.gsc:126,169`
calls `init_nuked_perks` separately, then starts `perks_from_the_sky` directly as
a level thread. In `zm_nuked_perks.gsc:327-385`, that same delivery function
initializes machine positions and disables triggers before waiting; it contains
no `endon` registration. Sending a new notification cannot be assumed to stop
it, and killing it after it has entered `bring_perk` risks leaving the vehicle,
flag, FX, or linked machine in flight (`:159-252,308-325`).

The documented PC `replaceFunc` redirects calls when installed before the first
call; the Android extension table registers `replacefunc`, but registration is
not proof of equivalent semantics or installation timing. See
`research/plutonium-gsc-api.md`, “What Plutonium documents adding”, and
`research/evidence/guest-pluto-builtins.json`. The candidate replaces the whole
`perks_from_the_sky` call before it starts, reproduces its initialization and
`turn_perks_on` launch, then owns the remaining delivery schedule. It does not
kill an already running thread. The separate map initialization and vehicle
are represented as retained prerequisites, not replaced.

Experiment 1 executes this candidate as a **discrete lifecycle model** in
`tools/probe/nuketown_queue.gsc`, dispatched by `tools/lib/gsc_offline.js` and
asserted in `tools/lib/nuketown_queue_tests.py`. The model explicitly chooses
one owner at dispatch, records initialization and activation of `turn_perks_on`,
and preserves the vehicle marker. Its unsafe control actually executes both
replacement and stock delivery paths: machine 1 receives two landing events,
one from each owner. With interception the stock path is not dispatched and the
model records one owner. This establishes the model's invariant conditional on
pre-call interception, not VM behavior: the offline translator does not emulate
threads, waits, function replacement, or device scheduling.

### Experiment 2: conditional queue and landing model

The same GSC model partitions five machine/trigger pairs by saved state, replays
landed machines and removes each subsequent delivery from the remaining queue.
For all 32 landed subsets the test verifies five total landing events, no second
landing, preserved trigger association, and exhaustion. It records symbolic
markers for the vehicle path, offset, trigger, blocker (hidden for revive,
deleted otherwise), machine/level notifications, landing FX and revive state.
These markers model effects described by stock `bring_perk` (:159-252); they do
not execute those operations or establish their ordering, geometry, or gameplay
behavior. The offline result is therefore insufficient to implement a safe
production adapter. In particular, replaying a landed machine through stock
`bring_perk` would animate the arrival and apply its positional offset; preserving
an already offset saved position and its linked trigger/blocker needs an exact,
verified reconstruction. Initialization and `turn_perks_on` ordering relative
to the resume gate also remain unproved. The existing named refusal stays in
place and schema v6 is unchanged.

### Experiment 3: proposed Android protocol, not executed

Only after an instrumented candidate exists and is installed by the device
operator in an isolated test profile, record the build digest, device log and
save slot. With the candidate's structured event log capture machine identity,
original position and angles, trigger and blocker identity, landing count, and
each queue removal. Verify no unresolved builtin or failed script load first.

1. Start solo Nuketown repeatedly until two different revive locations are
   observed. Record all five actual machine locations and trigger/blocker
   associations before saving at an inter-round boundary; record each machine's
   landed state. Include one run where additional machines have landed.
2. Save, quit, restart the same launch identity and choose RESUME. Compare all
   five identity/location/landed tuples and usable trigger behavior with the
   recorded state, particularly the randomized revive location. Retain logs and
   screenshots for both location variants. A mismatch, missing machine or
   refusal is a failed run, not an accepted approximation.
3. Continue beyond all remaining delivery windows, logging every landing and
   queue removal. Each previously landed machine must receive zero subsequent
   landings; each remaining machine must land exactly once and have a working
   associated trigger. Observe the PaP and revive-specific notifications and
   interactions. Compare the final event counts with the pre-resume record.
   Also run NEW GAME to check normal stock scheduling. Stop and preserve logs on
   double delivery or incomplete interaction.

### Unverified

1. On PC and Android, test a minimal pre-map `replacefunc` probe against this
   exact stock call, recording ordering, original function resolution and
   whether initialization continues. Do not infer success from registration.
2. Verify the real initialization and `turn_perks_on` ordering against the
   resume gate, and determine exact location/trigger/blocker relocation and
   offset handling without a duplicate stock arrival.
3. Perform the Android protocol above, including repeated randomized revive
   locations and all remaining delivery windows, before acceptance.
