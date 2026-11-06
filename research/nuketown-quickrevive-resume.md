# Nuketown: Quick Revive "absent" after resuming a v7 save (2026-11-06)

Owner: task `t_81a27589` (research, diagnosis only). This note changes nothing in
`mod/`, `tools/` or `scripts/`, and nothing on the device (ADB was read-only:
three `adb pull`). Code citations are `file:line` on `main` `06fd700`. Stock
citations use the abbreviations of
[nuketown-perk-arrival.md](nuketown-perk-arrival.md): **NP** =
`zm_nuked_perks.gsc`, **ZP** = `_zm_perks.gsc`, both decompiled **PC x86**
sources. Device facts come from the **Android** port (T6Requiem 2.1.0-beta,
`SM_F971B`).

## 0. Answer

**The mod put the Quick Revive back, but not where elo left it.** The save had
the machine on solo-revive location **key 2**. The resumed load drew **key 4**
for the solo revive, and the resume recalled the machine there, about **1036
units** away. The old spot showed its crate pile again. Seen from the old spot,
the machine was gone.

This is the designed **level A** fallback of the Nuketown adapter, not a
regression in this build. For the solo revive it is the **normal** case. The
revive is alone in its draw pool (NP:47-60), so level B can never move it. A
fresh load draws the saved key only 1 time in 4. The design already said so
([nuketown-perk-arrival.md](nuketown-perk-arrival.md) lines 33-37: "absent from
a new draw with probability … 3/4 for the revive"). The N1 protocol lists it as
an "accepted degraded pass" (`notes/AUDIT-2026-11-06.md` §4 N1, branch
`wt/t_c9561423`). The player was never told: the `nuketown-machine-location`
warning was set, but no screen showed it (§5).

**Confidence: medium-high.** The game-server state is measured: device log,
recall event, coordinates. Two points are not measured. (1) Whether elo looked
at key 4. (2) Whether the client actually drew the machine there. The in-game
protocol (§7) settles both in one round-2 run.

## 1. Evidence that existed after all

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

## 2. The state path, capture to restore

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

## 3. Hypotheses from the card: verdicts

| # | Hypothesis | Verdict | Because | Trace that would have confirmed it |
|---|---|---|---|---|
| H1 | `revive_exhausted()` makes capture or resume read a landed revive as "not arrived" | **Ruled out** | `revive_exhausted()` needs `solo_lives_given >= 3` (`_savequit_nuketown_machines.gsc:57`). One purchase gives 1 (ZP:2027), and the buy trigger only goes off at ≥ 3 (ZP:1942-1944), so the landed revive read `off=0`, `landed=1` (`:89,94-95`). The device recall came from `resume()` itself, which only happens when `r.landed == 1` (`:569-570`): it shares `t=11850` with `resume` (seq 6 → 7). A saved `landed=0` would show as a schedule `recall` + `deliver` 9-19 s after the resume (`_savequit_nuketown_schedule.gsc:57,98-102`). | `sq_nk` `recall-disabled` (`:495`) or a late `deliver`; in `sq_diag_trace` no location note; at capture, `off=1xxxx` |
| H2 | The recall needs a `targetname`/entity (`vending_revive`, `zombie_vending`) that does not exist at `plan_world` time on this port | **Ruled out** | `plan_world` never touches the machines. It only declares report keys (`_savequit_nuketown.gsc:62-77`). The recall runs in `restore()` (`:246`). `live()` reaches machines through `getentarray("zombie_vending")` + `t.machine` (`_savequit_nuketown_machines.gsc:76,97`). The `vending_revive` lookup only serves the exhausted, replaced revive (`:106-111`). Device: `recall` reported the entity and its origin. | `sq_diag_fail 1` and `sq_diag_restore_err` with `nuketown: machines-unreadable (…)` (`:147-151`, resume returns 0 at `:557`, before `:558` so rollback is allowed) |
| H3 | The parking breaks, the schedule lifts the machine again (in flight, invisible) | **Ruled out** | Device: `park late=0` at t=0, no `release` (`:224`), no `lift` event (`_savequit_nuketown_schedule.gsc:234-236`). The mask stays `01111` until the next map. The release is impossible once owned (`_savequit_nuketown_machines.gsc:217`; tick guard `_savequit_nuketown_schedule.gsc:143-145`). The schedule only ever calls `recall`, which lands (`:98,128`); it lifts nothing. Limit: `observe()` tracks `trigger_off`, not the position. A stock move that leaves the trigger alone would not be logged. The only stock paths that move the revive this way need flag `solo_revive` (ZP:1059-1060, 1158-1170, 3319). | `sq_nk` `release`, then a stock flight (`arrive` at its stock time) or `lift`; `off=1xxxx` after the resume |
| H4 | The adapter refused, `nuketown-machines` raised and unseen | **Ruled out** | `resume … missing=0` means `nuketown-machines` was never added (`:585`), and `machines` is in `restored` (`:588`). A refusal before mutation would release the parking (`_savequit_nuketown_schedule.gsc:143-145`) and the stock would deliver QR again. | `sq_diag_unsupported` contains `nuketown-machines`; `sq_diag_fail`/`sq_diag_restore_err` set; `sq_nk` `release` |
| H5 | **Level A: the revive came back at this load's draw (key 4), not at its saved key (key 2)** | **Confirmed (server side)** | Device lines 68572 vs 68732-68733. The predicate is `_savequit_nuketown_machines.gsc:390-392`, and `:580,586` turn it into the warning. The offline replay gives the same outcome (§2). | `sq_diag_unsupported` contains `nuketown-machine-location`; `sq_diag_trace` contains `nuketown: location specialty_quickrevive location <saved> not drawn`; `sq_nk` `recall … loc=<new>` ≠ `arrive … loc=<old>` of the saving session |

### What the restored perk implies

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

## 4. Why it reads as "totally absent"

- Key 2's crate pile (`pf15_auto2908`) is back on screen: the blocker of an
  undrawn key is a map `script_model` that nothing hides. The machine now
  stands at key 4, behind the hidden crate pile `pf15_auto2911`.
- No fall, no sound, no sign: the recall skips transit and landing on purpose
  (`_savequit_nuketown_machines.gsc:16-17,409-412`), and the machine is already
  in place when control returns.
- Nothing on screen says "moved" (§5).

## 5. Why elo got no warning

`level.sq_restore_warning` is set **after** the restore
(`_savequit_nuketown.gsc:248`). By then the RESUME panel has closed. The
sentence can only be reached through a `VIEW WARNINGS` row of a panel
(`_savequit_panel.gsc:43-50`, `_savequit_hud.gsc:281-284`). The only channel
that copies it into the config is the device probe `zzz_sq_diag.gsc`
(`tools/probe/android-diag/zzz_sq_diag_v6.gsc`: `sq_diag_warn`,
`sq_diag_unsupported`, `sq_diag_trace`, written for about 43 s after load).
The next launch overwrote those keys (TranZit run, current config:
`sq_diag_map "zm_transit"`).

## 6. Offline coverage

`python3 tools/test_roundtrip`, run in this worktree:

| Condition | Result |
|---|---|
| fresh worktree (no `artifacts/`) | **543 run, 1 failure + 35 errors**, exit 1. All are in `buildables_tests.TransitTurbineTests` (missing stock `_zm_buildables.gsc`), as `notes/AUDIT-2026-11-06.md` §2 predicted |
| with an ignored, uncommitted link `artifacts -> /home/elo/github/t6-zm-savequit/artifacts` | **543 tests, OK**, 48.7 s |

Nuketown machine cases (`tools/lib/nuketown_world_tests.py`):

| Test | Lines | Covers this situation? |
|---|---|---|
| `test_level_a_for_the_solo_revive_pool` | 299-303 | **Yes, and it declares it correct.** Revive saved on key 3, drawn on key 1 → `unsupported == ['nuketown-machine-location']`, revive placed on key 1. The suite turns elo's observation into the spec |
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

## 7. Minimal fix design (not implemented)

**Decision for elo (closed question).** Should a machine that was standing at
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

## 8. In-game confirmation protocol (round 2, about 6 min)

This confirms H5 and rules out a rendering defect at the new spot. It uses the
helpers of `notes/AUDIT-2026-11-06.md` §4.0 (`pullcfg`, `pulllogs`, `sqdump`),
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
  the §7 fix (elo's decision).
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

## Open

- RECON should take in two facts from this run: on the port `logprint` lands in
  `mods/DLC5/games_mp.log`, and the four solo-revive keys with their
  coordinates. Writing them there is out of scope for this card (one file
  only).
- `notes/AUDIT-2026-11-06.md` §4 N1 (branch `wt/t_c9561423`) calls level A an
  accepted pass. If elo takes the fix, that line has to change.

## Unverified

1. That elo looked at key 4 (-842, 51) during session 2. That is the only fact
   separating "moved" from "not drawn by the client".
2. That the client draws a `script_model` whose `origin` was assigned after a
   finished `moveto`, **on the Android port**. The stock does it (ZP:3400,
   NP:215) and the server shows `at=(-841.873, 51.2787, -61)`, but no client
   observation exists.
3. Which landmark each key corresponds to (yard, garage, street). Only
   coordinates are measured. The crate-pile rule in §8 does not depend on it.
4. Whether any panel on the port offers `VIEW WARNINGS` after a resume.
