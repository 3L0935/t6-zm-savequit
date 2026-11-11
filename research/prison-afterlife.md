# Mob of the Dead: afterlife state, refusal in the ghost phase, perk power

> **Superseded in part (task t_06c8947f):** the power model of §5 is now
> `prison.world` v1, data `{perk, craft}`, with this document's §5.2 data
> unchanged under `perk` (research/prison-craftables.md §9.1). v6-v8 Mob
> saves are refused (`craft-save-predates-craftables`) instead of resuming
> with `prison:machines-unobserved`. Contract: docs/SPEC-v1.md §5.5.

Owner: researcher. First version t_2f692f41 (commit 0bae35b); **this revision
t_7837a3b6 (2026-11-11) applies elo's decisions and supersedes the ghost
capture and ghost replay of the first version**: the `state:"ghost"` capture,
the ghost projection of the generic rows (old §4.4), the re-entry replay R-G,
its `getfunction` lookup, refusals V4/T1/T2 and the getfunction device
experiment are withdrawn. A ghost is never saved; there is no ghost replay,
not even partial.

Static work only: extracted sources, mapents and weapon files in the scratch
dir, read-only `adb shell sha256sum` / `adb pull` of one loose script (first
version). No game launch, no write to the game, prefix or device, no `mod/`
change.

This document turns two refusals of
[map-compatibility.md](map-compatibility.md) §Mob of the Dead
(`refuse:prison-afterlife-state`, and the perk-machine half of
`refuse:prison-afterlife-power` / `refuse:prison-machine-power`) into a design.
The other Mob refusals of that section (craftables, quest, special gate,
flight, transport) are untouched: **this design alone does not make Mob fully
resumable.**

## 0. Executive summary

1. **No save in afterlife.** One capture refusal, `refuse:prison-afterlife-ghost`,
   fires whenever the player is in the ghost phase, whatever the transient
   (entering, idle, being revived, leaving, expiring, final flight, corpse on
   the gondola). The prompt is not armed in that phase and shows the same
   sentence. Old C1-C4 and C6 are folded into it.
2. **The motive is a live bug** (§2.3): today the generic capture runs on Mob
   and a ghost-phase save writes `points=0`, `weapons=[lightning_hands_zm]`,
   `perks=[]`. Restore refusal V2 keeps refusing such legacy saves.
3. **Afterlives left (0-3 solo)** are already captured in `solo_lives`
   (`player.lives`) and written back by `restore_solo_counters`. The missing
   piece is the HUD: after the final `restore_solo_counters`, call
   `codesetplayerstateclientfield(player, "player_lives", plan.solo_lives)` in
   `prison_lives_resync`, then read it back (§4).
4. **Perk shockboxes**: 5 boxes captured one by one, replayed by
   `notify("damage", 1, level)` 1 s apart. Lit non-perk boxes (gondola,
   laundry, tower, cells, docks panel) are carried in a new `others` list so
   the restore can **name** them; they are never replayed (§5).
5. **Bridge return**: the trip reward lands while the player is a ghost after
   the electric chair; any save after the return has `iteration >= 2` and all
   5 boxes at 1. The replay writes the counter back and lights the boxes
   without notifying the reward. C8 is kept for the "about to change" window;
   a new C10 refuses an undeterminable iteration or box set (§5.4).

Refusal count: 6 at capture, 5 at restore, 2 terminal, 7 named omissions
(§6).

## 1. Evidence and notation

`P/` = `artifacts/map-compatibility/source/zm_prison_patch/maps/mp/` (PC x86
decompiled stock patch, as in map-compatibility.md). `C/` =
`artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/` (common zone).
`E/` = `zm_prison.d3dbsp.ents` re-extracted with OAT Unlinker from
`zone/all/zm_prison.ff`. Hashes re-checked for this revision.

| Artifact | SHA-256 |
|---|---|
| `P/zombies/_zm_afterlife.gsc` (2150 lines) | `4ba0bf5421fa068ad9b6b4de4a286354f4b55d6dc189dc904651a7e2d1521f8f` |
| `P/zm_alcatraz_sq.gsc` | `0ca5459b7b09ab61a6f10ca8289710a43db14ff5f17291b9548cc86c37e541fb` |
| `P/zm_alcatraz_classic.gsc` | `e638e5c54d984f3133e4493edf464156c91f6a9acee43b44a8c0bf0679474a6a` |
| `P/zm_prison.gsc` | `c3a21139ad4aed9e041ba9ca5d7165026f65886cd9c6df90a7bb1fa3d8a07247` |
| `C/zombies/_zm_perks.gsc` | `031034049434329ef114570efffaa6d0f1d352bac952fe809fc1acf5d4200a75` |
| `E/` (matches stock-maps.md) | `30a2a7f6d1fa055c916cecf4232e80c91df803c52fa615ddae8019672b72929b` |
| `weapons/lightning_hands_zm` from `so_zclassic_zm_prison.ff` (`2ab9a8c2…`) | `f7a93a019064289abe4854fd511ad480e330f3ad71a020fa85fcd5955bb0b5ae` |
| device `scripts/zm/reviveIconFIX.gsc` (pulled read-only) | `8cd42f8d99b5f48a1b912d6fd2068ad8e6f5b40b1967bc0630ea9340d811c036` |

**Android parity of the scripts.** `adb shell sha256sum` on the SM-F971B:
`zm_prison_patch.ff` = `9406051d…a109` and `zm_prison.ff` = `ebfd5315…dcb1`,
byte-identical to the PC files (stock-maps.md table). The port runs the same
compiled Mob scripts; the only loose third-party script in `scripts/zm/` is
`reviveIconFIX.gsc`, whose strings show it reacts to `entering_last_stand`,
which the afterlife path never notifies.

Related documents. [invulnerability-paths.md](invulnerability-paths.md) §3
(`zm_prison` row) and §4 E3/E4 use the same field brackets.
[gate-release-stock-yield.md](gate-release-stock-yield.md) §2.2 owns the
window predicate and the guard's invulnerability; this design adds a prompt
predicate (§3.3) but does not change the guard. `notes/BACKLOG.md`
§"Open, not blocking" and §"Deferred by the capture task" are the entries this
design answers for the afterlife.

Terms. *Capture refusal*: no save is written, `level.sq_error` names it.
*Restore refusal*: `validate()` returns 0 before any mutation. *Terminal*: after
the irreversible step, `terminal_failure` (`mod/_savequit_adapters.gsc:126`).
*Named omission*: the load continues, the name goes to `report.unsupported`.
Line numbers without a prefix are `P/zombies/_zm_afterlife.gsc`.

## 2. What the afterlife is, as state

### 2.1 State machine

```
            lethal hit, lives>0 (:347-354)
            kill point use (:1693-1703)
            intro (classic.gsc:103-107), electric chair (sq.gsc:1940-1943),
            final flight (sq_final.gsc:432-437)
 ALIVE ───────────────────────────────► ENTERING (transient, 1-5.5 s)
   ▲   afterlife=0                         afterlife=1, corpse undefined,
   │                                       fake death, wait 1, cherry 2 s,
   │                                       fade 1.5 s (:491-540)
   │                                            │ corpse spawned (:536), enter (:540)
   │                                            ▼
   │                                        GHOST  afterlife=1, corpse defined,
   │                                            │  manacur 200→0 (:608,:625-640)
   │       revive done (:549-555)               │
   │   ┌────────────────────────────────────────┤ beingrevived=1 (:1059) is a
   │   ▼                                        │ sub-state of GHOST
   │ LEAVING (transient, ≥0 frames)             │ manacur<=0
   │ afterlife=1, afterlife_revived=1           ▼
   │ ismantling wait (:412-413)            EXPIRING (transient, ≥0.5 s)
   │   │ afterlife=0 (:479), loadout back       │ afterlife_leave(0): lives=0,
   │   ▼ (:480)                                 │ dodamage(1000) → stock laststand
   │ REVIVED  afterlife=0, afterlife_revived=1, │ (:642-652, :482-486)
   │   │ 2 s invulnerable (:552,:580-587)       ▼
   └───┘ afterlife_revived=undefined     DOWN (out of scope: solo laststand)
```

The **ghost phase** of this document is ENTERING + GHOST + LEAVING + EXPIRING
up to `:479`: every state where `player.afterlife == 1`. REVIVED and ALIVE are
living states.

### 2.2 Where each piece is written and read

| Piece | Written | Read | ALIVE | ghost phase | REVIVED |
|---|---|---|---|---|---|
| `player.lives` (afterlives left) | init 3 solo / 1 (:190-195), `afterlife_remove` -1 or 0 (:203-215), `afterlife_add` +1 to cap (:217-235), refill on `end_of_round`+2 s (:249-262), `_zm.gsc:327-330` sets 0 before init | damage cb (:349), kill point (:1681), hint (:1653), `zm_alcatraz_amb.gsc:560,588`, **mod** `capture.gsc:36` / `restore.gsc:485` | n | n (already decremented) | n |
| HUD `player_lives` clientfield (toplayer, 2 bits, `:41`) | same sites (:195,:214,:234), host migration (:1547) | client | = lives | = lives | = lives |
| `player.afterlife` | 0 init (:196), 1 at every entry (:353,:1702, classic:106, sq:1942, sq_final:436), 0 at leave (:479), end game (:83) | ~30 readers (map-compat, gate-release-stock-yield.md §2.2) | 0 | 1 | 0 |
| `player.e_afterlife_corpse` | spawn (:536), undefined at cleanup (:766, before the first wait of the thread) | leave (:441-478), travel:396,560 | undefined | entity from :536 | undefined |
| `lightning_hands_zm` held | given only at :1415 (grep over `P/`), removed by `takeallweapons` in `afterlife_give_loadout` (:1253) | box/gate/brutus checks (:1773, `zm_prison.gsc:1117`, `_zm_ai_brutus.gsc:2090`) | no | from :1415 to :479-480 | no |
| `player.manacur` | 200 at enter (:608), `afterlife_reduce_mana` (:1564-1590) | mana watch (:630-640) | stale | 0<m≤200 | stale |
| `player.afterliferound`, `player.afterlifedeaths` (drain multiplier) | init (:197-198), enter (:597-606) | drain `0.05*deaths*3` per tick (:633) | kept | kept | kept |
| `player.loadout` (living inventory while ghost) | `afterlife_save_loadout` (:1182-1249) | `afterlife_give_loadout` (:1251-1366) | undefined | struct | undefined (:770) |
| `player.afterlife_revived` | 1 (:553), undefined (:586) | travel:851 | undefined | 1 only in LEAVING | 1 for 2 s |
| Score / weapons / perks seen live | score 0 (:1417), `takeallweapons` (:1373), `lightning_hands_zm` (:1415), perks unset (:1529-1537) | – | real | **fake** | real |
| `level.zombiemode_using_afterlife` | 1 (:28) | discriminant | 1 | 1 | 1 |
| `level.is_forever_solo_game` (lives cap 3 vs 1) | `zm_alcatraz_utility.gsc:443-449` | :190, :219 | – | – | – |
| `level.final_flight_activated` | 0 (sq:97), 1 (sq_final:442), never reset (grep) | sq_final:763 | – | – | – |

### 2.3 The bug that motivates the refusal (static, high severity)

Mob has no registry row (`mod/_savequit_registry.gsc:25-47`), so the generic
capture (`mod/_savequit_capture.gsc:15-84`) runs on it today. In the ghost
phase it reads:

* `player.score` = 0: `afterlife_fake_revive` sets it at `:1417`;
* `getperks()` = none: `afterlife_save_perks` unsets every perk (`:1529-1537`);
* `getweaponslistprimaries()` = `[lightning_hands_zm]`: the weapon is given at
  `:1415` after `takeallweapons` (`:1373`), and its weapon file
  (`f7a93a01…`, re-read for this revision) says `inventoryType = primary`,
  `clipSize = 0`, `maxAmmo = 0`. `weapon_slots` (`capture.gsc:159-184`) has no
  filter.

A save confirmed in the ghost phase therefore resumes a **living** player with
0 points, lightning hands and no perks: the real inventory sits in
`player.loadout`, which no generic row reads. During ENTERING, before `:1415`,
the same capture sees real points but no weapon at all (`takeallweapons` at
`:1373`) and no perks. `lightning_hands_zm` has exactly one give site
(`:1415`), which makes it an exact discriminant for legacy saves (V2, §6).

Elo's decision: such a save is never written. §3 is the refusal; there is no
projection of `player.loadout` and no ghost replay.

### 2.4 Lives on Mob, as captured today

`solo_lives` (`mod/_savequit_schema.gsc:48`, source `player.lives`, type
`optional_natural`) is written by `capture.gsc:36`. On Mob it **is** the
afterlife count: `_zm.gsc:327-330` sets `solo_lives_given = 0` and
`lives = 0` for any solo game, then `init_player` (:186-195) sets `lives = 3`
when `level.is_forever_solo_game`, and Mob has no Quick Revive machine
(`zm_prison.gsc:103-117`: doubletap, jugg, sleight, deadshot, cherry), so
nothing else writes `player.lives`. At restore, `plan_restore` requires it
(`restore.gsc:61-67`), `restore_solo_counters` writes it (`restore.gsc:483-489`,
called at `:473` in the player phase and again at `:279`/`:291` after the
world), and `verify_player` reads it back (`restore.gsc:350`).

The defect: no restore step writes the `player_lives` clientfield. The HUD
keeps the last stock write, which on a fresh load is `afterlife_add` at the end
of `afterlife_start_zombie_logic` (`:150` → `:234`), i.e. **3** in solo. A save
with 1 afterlife left resumes with `player.lives = 1` and a HUD showing 3.

## 3. Refusal in the ghost phase

### 3.1 Predicate G

Evaluated on the solo player, only when `level.zombiemode_using_afterlife == 1`,
after C9 (fields observable) and before every other Mob refusal and before any
generic row is read:

```
G(player) = player.afterlife == 1
         || isdefined(player.e_afterlife_corpse)
         || player hasweapon("lightning_hands_zm")
```

Name: **`refuse:prison-afterlife-ghost`**. Player sentence (§6).

Why three signals for one name. `afterlife == 1` alone covers the whole ghost
phase by construction (§2.1: set at every entry in the same frame as the
decision, back to 0 only at `:479`). The two others are belt and braces with a
precise meaning, each cheap and each impossible in a living state:

* the corpse is undefined in ALIVE and REVIVED: `afterlife_corpse_cleanup`
  clears it at `:766`, threaded from `:480` in the same frame as `:479`, before
  its first `wait_network_frame` (`:771`);
* `lightning_hands_zm` exists only between `:1415` and the `takeallweapons`
  of `afterlife_give_loadout` (`:1253`), which runs synchronously at `:480`
  (`afterlife_give_loadout` has no `wait`: grep of `:1251-1366`).

`player.loadout` is **not** a signal: `_zm_weap_tomahawk.gsc:515` writes
`player.loadout.hastomahawk` outside the ghost path, and the common
`_zm_chugabud.gsc` uses the same field name.

### 3.2 Coverage, transient by transient

| Situation | `afterlife` | corpse | lightning hands | Result |
|---|---|---|---|---|
| ENTERING, before `:536` (fake death, cherry, fade) | 1 | undefined | no (before `:1415`) | G |
| ENTERING, `:536`-`:540` | 1 | defined | yes | G |
| GHOST idle | 1 | defined | yes | G |
| GHOST being revived (`beingrevived` 1) | 1 | defined | yes | G |
| corpse linked to the gondola | 1 | defined | yes | G |
| LEAVING (`afterlife_revived` 1, mantling wait `:412-413`) | 1 | defined | yes | G |
| EXPIRING, mana 0, until `:479` | 1 | defined | yes | G |
| final-flight ghost (`infinite_mana`, sq_final:434-441) | 1 | defined | yes | G (before C5) |
| electric-chair ghost after a bridge trip (sq:1940-1943) | 1 | defined | yes | G |
| REVIVED (2 s grace) | 0 | undefined | no | captured as ALIVE, omission `afterlife:grace-not-replayed` |
| EXPIRING after `:479` → stock laststand | 0 | undefined | no | not afterlife: the existing down rule (`sq_player_downed`, `main.gsc:372-376`) |

### 3.3 Prompt side

The capture predicate decides at the later `zombie_round_change_custom` call,
so the prompt must agree with it, the way it already does for a down
(`mod/_savequit_main.gsc:314` at arm, `:332` at tick). Add a separate
predicate `sq_player_in_afterlife(player)` = G, returning 0 at once unless
`level.zombiemode_using_afterlife == 1` (no `hasweapon` call on other maps),
used **only** at those two sites:

* at arm: the save prompt is not armed; the status line shows the G sentence
  for the window duration instead of `AIM + MELEE TO SAVE`;
* at tick: a window armed while alive and entered into afterlife before the
  confirm is dropped and shows the same sentence.

Do not fold G into `sq_player_downed`: that function also drives the guard's
void latch and invulnerability (`main.gsc:235,247`), which
gate-release-stock-yield.md owns. The capture refusal stays as the last line
for the frame race between confirm and capture.

### 3.4 What becomes of C1-C6 and C9

| Old id | Old predicate | Verdict | Reason |
|---|---|---|---|
| C1 entering | `afterlife == 1` and corpse undefined | **folded into G** | conjunct `afterlife == 1` |
| C2 leaving | `afterlife == 1` and `afterlife_revived` defined | **folded into G** | same |
| C3 expiring | `afterlife == 1` and `manacur <= 0` | **folded into G** | same |
| C4 loadout absent | `afterlife == 1` and loadout undefined | **removed** | it guarded the loadout projection, which is withdrawn |
| C6 corpse on gondola | `afterlife == 1` and corpse linked | **folded into G** | same; the gondola position problem disappears with the ghost replay |
| C5 final flight | `final_flight_activated == 1` or `infinite_mana == 1` | **kept, own meaning, narrowed** to `level.final_flight_activated == 1` | after the final-flight ghost, `stage_final` waits until every player is alive again (sq_final:508-525) and the showdown runs with `afterlife == 0`; the sequence always ends with `level notify("end_game")` (sq_final:672). G does not see that phase, C5 does: it is the end-of-game refusal. `infinite_mana` is set only during the final-flight ghost (sq_final:441, same frame as :442), so that disjunct is redundant |
| C9 unobservable | `lives`, `afterlife`, `afterliferound`, `afterlifedeaths`, `is_forever_solo_game` undefined | **kept, own meaning** | G cannot decide when `afterlife` is undefined; the row needs the others |
| C7 trip in progress | `characters_in_nml.size > 0` or `on_a_plane == 1` | **kept, own meaning** | the normal plane trip and the bridge are lived **alive** (`plane_boarding_thread`, sq:1183-1280, never sets `afterlife`); only the chair ending turns into a ghost |
| C8 trip reward pending | flag `plane_trip_to_nml_successful` | **kept, own meaning** | the iteration-stability invariant, §5.4 |

## 4. Afterlives left: capture and replay

### 4.1 Table

Solo cap = 3 (`level.is_forever_solo_game == 1`, `:190-191`, `:219-224`),
otherwise 1. The clientfield is 2 bits wide (`:41`), so 0-3 fit.

| Saved `solo_lives` | Meaning in game | Replay | HUD after resync |
|---|---|---|---|
| 3 | full | `player.lives = 3` | 3 |
| 2 | one afterlife used since the last refill | `player.lives = 2` | 2 |
| 1 | two used | `player.lives = 1` | 1 |
| 0 | none left: the next lethal hit goes to the stock laststand (`:349` needs `lives > 0`), kill points refuse (`:1681-1685`). Legitimate at a boundary: the refill (`end_of_round`+2 s) may be followed by an afterlife spent and revived during the 10 s intermission | `player.lives = 0` | 0 |
| > cap | impossible from stock | **V3** refuse | – |
| saved cap ≠ live cap (`forever_solo` differs) | – | **V1** refuse | – |

The stock refill keeps running after the resume: `afterlife_player_refill_watch`
(`:249-262`) is threaded by `init_player` at connect and adds 1 up to the cap
at the next `end_of_round`+2 s, as on an uninterrupted game.

Capture timing: capture runs at the top of round N, after `round_over()` waited
`zombie_between_round_time` = 10 s (`C/zombies/_zm.gsc:872,3358-3386`), so the
`end_of_round`+2 s refill has always landed. Mob does not change that var
(grep over `P/`).

### 4.2 Replay order (prison adapter `restore`)

The restore runs inside `initial_round_wait_func`, i.e. after
`round_prestart_func = afterlife_start_zombie_logic` returned: `round_start`
calls it without `thread` (`C/zombies/_zm.gsc:3224-3225`) before
`round_think` reaches `initial_round_wait_func` (`:3400-3401`). The intro ghost
phase is over and the `:150` refill (HUD 3) has landed.

1. **validate** (V1, V2, V3, V5, V6): no mutation before.
2. **player phase**, `scripts\zm\_savequit_core::apply_player`:
   `restore_perks` → `restore_solo_counters` writes `player.lives` (first
   write, `restore.gsc:473,485`).
3. **irreversible**: `adapter.restore_power` = §5.3 (counter, boxes, power
   readback).
4. **world**: `_savequit_power::apply`, `apply_world`, then the final
   `restore_solo_counters` (`restore.gsc:279`, or `:291` for a core-only plan).
   This is the **last writer** of `player.lives` in the restore.
5. **`prison_lives_resync(plan, player)`**, new, in
   `mod/_savequit_prison_afterlife.gsc`:
   * `codesetplayerstateclientfield(player, "player_lives", plan.solo_lives);`
     (the builtin behind the stock wrapper `setclientfieldtoplayer`,
     `C/_utility.gsc:2587-2590`; row 329 of
     `research/evidence/guest-server-builtins.tsv`, `GScr_CodeSetPlayerStateClientField`, 3 args);
   * v9 saves only: `player.afterliferound = level.round_number - round_offset;
     player.afterlifedeaths = deaths;`.
6. **readback**: `verify_player` (`restore.gsc:350`, lives and counters), then
   `prison_afterlife_verify`: `codegetplayerstateclientfield(player,
   "player_lives") == plan.solo_lives` (row 330, 2 args), `player.afterlife == 0`,
   both counters on v9. A mismatch is terminal **T-L** (after step 3 the
   rollback is forbidden).
7. position replay, as for every adapter.

Why step 5 sits after step 4: the HUD must equal the value of the last write
of `player.lives`. Today both writes carry the same saved value, but a resync
placed before step 4 would silently break the day a power or world step writes
`player.lives` (the comment at `restore.gsc:277-278` already documents that
power replay can call stock `reenable_quickrevive`). No stock writer runs
inside the gate: `afterlife_add` waits for `end_of_round`, `init_player` runs
at connect, the damage callback needs a lethal hit (no zombie spawned while
the gate holds), host migration (`:1547`) resyncs to `lives` itself.

## 5. Mob power: perk shockboxes and the bridge return

### 5.1 The boxes (`E/`, re-listed for this revision)

`E/` holds **16** shockbox models (`p6_zm_al_shock_box_off`). The capture must
tell them apart by their keys, not by their model:

| Group | Selector in `E/` | `script_string` | `script_int` | Role |
|---|---|---|---|---|
| **5 perk boxes** | `targetname afterlife_interact`, `script_noteworthy perk_afterlife_trigger` | `sleight_on`, `electric_cherry_on`, `deadshot_on`, `doubletap_on`, `juggernog_on` | 1 | perk power |
| gondola | `afterlife_interact`, no noteworthy | `gondola_powered_on_roof`, `gondola_powered_on_docks` | 1 | gondola call |
| laundry | `afterlife_interact` | `laundry_power_switch_afterlife` | 1 | quest (sq:722) |
| tower | `afterlife_interact`, `script_noteworthy tower_trap_upgrade_trigger` | `tower_trap_upgraded` | 0 (reusable) | trap upgrade (traps:590) |
| intro / cells | `afterlife_interact` | `intro_powerup_activate`, `cell_1_powerup_activate`, `cell_2_powerup_activate` | 1 | powerup cells (classic:225-250) |
| docks panel | `targetname docks_panel` | `cable_puzzle_gate_afterlife` | 0 | gate puzzle (sq:1091 resets it) |
| 3 door boxes | `script_noteworthy afterlife_door_shock_box` | `wires_admin_door`, `wires_shower_door`, none | – | afterlife doors (`zm_prison.gsc:1073-1150`), owned by `refuse:prison-special-gate` |

A box is hit by `lightning_hands_zm` within 256 units or by `attacker == level`
(`:1773-1781`, `level.afterlife_interact_dist = 256` at `:64`). It notifies
`level <script_string>` and switches to `p6_zm_al_shock_box_on` (`:1781-1803`).
With `script_int 1` the loop breaks after the first hit (`:1807-1831`). The
perk scripts wait for that notify and set `trigger.power_on = 1` in the same
frame (`array_thread(..., ::set_power_on, 1)`, `C/zombies/_zm_perks.gsc:991-1002`
for sleight, same shape for jugg `:1222`, doubletap `:1260`, deadshot `:1336`,
cherry `_zm_perk_electric_cherry.gsc:85`). Outside Grief
(`zm_alcatraz_grief_cellblock.gsc:404-412`, out of scope), nothing else
notifies a `*_on` perk string on Mob (grep over `P/` and `C/`).

### 5.2 Capture, box by box

Power row, model **`prison.perk_shockbox`, version 1**:

```
data = { "iteration": n,
         "boxes":  { "sleight_on":0|1, "electric_cherry_on":0|1, "deadshot_on":0|1,
                     "doubletap_on":0|1, "juggernog_on":0|1 },
         "others": [ sorted script_string of lit non-perk boxes ] }
```

`others` is an addition to the first version's `{iteration, boxes}`: without it
the restore has no way to know that a non-perk box was lit, so it cannot name
it (the first version promised a name it could not produce). It is a list of
ids, never replayed.

Per perk box, read in this order (`getentarray("perk_afterlife_trigger",
"script_noteworthy")`, keyed by `script_string`):

| Live situation | `n` | Box model | Vending `power_on` | Saved |
|---|---|---|---|---|
| never hit | 1 | `_off` | 0 | 0 |
| lit by the player's lightning hands | 1 | `_on` | 1 | 1 |
| lit by `open_sesame` (devgui, classic:277) | 1 | `_on` | 1 | 1 |
| lit by the trip reward | ≥2 | `_on` | 1 | 1 |
| trip reward still lighting it (≤5 s after the bestow) | ≥2 | `_off` | 0 | **1** (normalised) |
| lit by the player before the trip, reward passed over it | ≥2 | `_on` | 1 | 1 |
| model `_on` and `power_on` 0, or `_off` and `power_on` 1, with `n == 1` | 1 | – | – | **C10** refuse |
| missing, duplicate or unknown id, other model | any | – | – | **C10** refuse |

Normalisation at `n >= 2` is exact, not a guess: `power_on_perk_machines`
is threaded at `start_zombie_round_logic` (classic:69), waits once for the
notify (`:277`), has no `endon`, and damages each of the 5 boxes with
`attacker = level`, 1 s apart (`:278-284`); a box already lit by the player has
ended its loop and ignores the hit.

Non-perk boxes: for each id of the 8 non-perk, non-door rows above whose model
is `p6_zm_al_shock_box_on`, add its `script_string` to `others`. The three door
boxes are not listed: their state is the door's, under
`refuse:prison-special-gate` (§7).

### 5.3 Replay (irreversible step, §4.2 step 3)

1. `level.n_quest_iteration_count = n`. The single writer is
   `bestow_quest_rewards` (sq:1347); the next bestow yields `n+1`, so the
   unlock at 2 is never replayed. `power_on_perk_machines` stays parked: the
   mod never notifies `unlock_all_perk_machines` nor `intro_powerup_restored`
   (their only senders are sq:1351-1352; only listeners classic:277 and
   classic:231).
2. For each perk id saved 1 whose live box is still `_off`:
   `box notify("damage", 1, level)`, then `wait 1` before the next one (the
   stock spacing, classic:282-283). A box saved 0 is not touched. A box already
   `_on` is not touched.
3. Readback per perk: `getentarray(<vending target>, "target")[i].power_on`
   equals the saved value, with targets `vending_sleight`,
   `vending_electriccherry`, `vending_deadshot`, `vending_doubletap`,
   `vending_jugg` (`_zm_perks.gsc:2933-3012`), and the box model matches. A
   mismatch is terminal **T-M**.
4. For each id in `others`: named omission
   `prison:shockbox-unreplayed:<id>`, **no notify** sent to that box. A
   replayed `level notify("gondola_powered_on_roof")` would move the gondola,
   `laundry_power_switch_afterlife` would advance the quest,
   `tower_trap_upgraded` would upgrade the trap, the cell ids would open cells
   and drop powerups: all world consequences outside this design.

### 5.4 Bridge return (plane bonus)

Stock sequence in solo, all from `P/zm_alcatraz_sq.gsc`:

1. The player rides the plane and fights on the bridge **alive**
   (`on_a_plane`, `characters_in_nml`, sq:1200-1201): C7.
2. He sits in the electric chair: `flag_set("plane_trip_to_nml_successful")`
   (sq:1837). C7 and C8.
3. 8.15 s later (163 server frames on both threads: `wait 6.15` + `wait 2` at
   sq:1919-1937, `4 + 0.15 + 2 + 2` at sq:1821-1880) the same frame sees
   `keep_perks = 1; afterlife = 1; thread afterlife_laststand(1)`
   (sq:1940-1943) and `arrayremovevalue(level.characters_in_nml, …)`
   (sq:1890). From here G holds.
4. `track_quest_status_thread` polls `characters_in_nml.size` once a second
   (sq:1322-1323), so within ≤ 1 s it calls `bestow_quest_rewards()` and
   `flag_clear` in the same frame (sq:1325-1328): `n` goes 1 → 2,
   `unlock_all_perk_machines` and `intro_powerup_restored` are notified
   (sq:1349-1352), and the 5 boxes light over the next 4-5 s.
5. The chair ghost lasts at least 2 s before a revive is even possible
   (`wait 1` :530, `wait 0.5` :532, `wait 0.5` :542). So the bestow (≤ 1 s)
   always lands **during** the ghost phase.

Consequences:

* **No save exists between the chair and the reward**: C7 then G cover it, and
  C8 covers it independently of the timing argument.
* **A save taken after the return** (first boundary after the revive) reads
  `n = 2` and, by §5.2, saves all 5 boxes at 1, lit or still lighting.
* **The replay** writes `n = 2`, lights every box still `_off` through the
  level-damage path and never notifies the reward. Result: 5 machines powered,
  no new trip, no second reward, and `intro_powerup_restored` named
  (`prison:intro-powerup-restore-not-replayed`), because replaying it would
  spawn an infinite powerup drop (classic:231-233) the player may already have
  taken.
* "Everything lit" means the 5 perk machines. The reward does not touch the
  gondola, laundry, tower, cell or door boxes.

**How the capture establishes the iteration.** It reads
`level.n_quest_iteration_count` directly: a plain level int, initialised to 1
at `start_zombie_round_logic` (sq:93), written only by sq:1347. It is
determinable iff defined, an integer and ≥ 1, and stable iff
`plane_trip_to_nml_successful` is clear.

**Is C8 enough?** For stability, yes: the counter changes only inside
`bestow_quest_rewards`, which runs only while that flag is set and clears it in
the same frame (no `wait` in sq:1345-1357). In solo, C7 and G already cover the
window by timing (steps 3-5), but C8 is the only guard that does not depend on
that timing, for the price of one flag read: kept. For determinability, **no**:
C8 says nothing about an undefined or malformed counter or an unreadable box
set. Hence **C10 `refuse:prison-power-unobservable`**: `n` undefined, not an
integer or < 1; perk box set not exactly the 5 ids; a model other than
`_on`/`_off`; or, at `n == 1`, a box model that disagrees with its vending
`power_on`.

At `n >= 4` the stock sets `quest_completed_thrice` (sq:1354-1355), which
starts the final quest (sq_final:34). The restore writes `n` but not the flag:
named omission `refuse:prison-quest` with detail `quest_completed_thrice`
(decision Q1, §10). The rest of the post-trip world (fuel tanks, chairs, plane
fly trigger, `prep_for_new_quest` at sq:1358-1405) stays under
`refuse:prison-quest` / `refuse:prison-craftables` of map-compatibility.md.

## 6. Final refusal table

Evaluation order at capture: C9, G, C5, C7, C8, C10, then the generic rows.
Player sentences are HUD text (uppercase like every mod string): capture
refusals extend the existing `ROUND N NOT SAVED` notice
(`mod/_savequit_panel.gsc:352`, published by `boundary_notice(0)`,
`_savequit_integration.gsc:368`) with a reason; restore refusals and terminal
failures are the `sq_error` text the panel already shows on a refused resume
(`_savequit_entry.gsc:121`).

| Id | Name | Side | Predicate | Player sees |
|---|---|---|---|---|
| C9 | `refuse:prison-afterlife-unobservable` | capture | `lives`, `afterlife`, `afterliferound`, `afterlifedeaths` or `level.is_forever_solo_game` undefined | `ROUND N NOT SAVED: AFTERLIFE STATE UNREADABLE` |
| **G** | **`refuse:prison-afterlife-ghost`** | capture (and prompt, §3.3) | §3.1 | **`ROUND N NOT SAVED: IN AFTERLIFE`** |
| C5 | `refuse:prison-final-flight` | capture | `level.final_flight_activated == 1` | `ROUND N NOT SAVED: FINAL BATTLE, GAME ENDING` |
| C7 | `refuse:prison-trip-in-progress` | capture | `level.characters_in_nml.size > 0` or `player.on_a_plane == 1` | `ROUND N NOT SAVED: PLANE TRIP IN PROGRESS` |
| C8 | `refuse:prison-trip-reward-pending` | capture | flag `plane_trip_to_nml_successful` | `ROUND N NOT SAVED: TRIP REWARD PENDING` |
| C10 | `refuse:prison-power-unobservable` | capture | §5.4 | `ROUND N NOT SAVED: PERK POWER UNREADABLE` |
| V1 | `refuse:prison-afterlife-cap-mismatch` | restore | saved `forever_solo` ≠ live `level.is_forever_solo_game` | `RESUME REFUSED: SAVE MADE IN ANOTHER PLAYER MODE` |
| V2 | `refuse:prison-afterlife-legacy-ghost` | restore | v6-v8 Mob save whose `weapons` holds `lightning_hands_zm`, or whose 3 weapon slots are all null (ENTERING signature, §2.3) | `RESUME REFUSED: SAVE TAKEN IN AFTERLIFE` |
| V3 | `refuse:prison-afterlife-bad-shape` | restore | `afterlife` row `{}`, missing or extra key (including `state`/`ghost` of the withdrawn draft), `solo_lives` > cap, `round_offset` ≥ round, negative `deaths` | `RESUME REFUSED: AFTERLIFE DATA INVALID` |
| V5 | `refuse:prison-afterlife-live-not-settled` | restore | G holds on the **live** player at validate (stock order makes it impossible: `afterlife_start_zombie_logic` waits for every player alive, `:121-150`; kept because it checks the live game, not the save) | `RESUME REFUSED: AFTERLIFE STILL ACTIVE` |
| V6 | `refuse:prison-machines-inconsistent` | restore | `n` < 1 or not an int, box set ≠ the 5 ids, a value not 0/1, `n >= 2` with a box at 0, unknown id in `others` | `RESUME REFUSED: PERK POWER DATA INVALID` |
| T-L | `restore: prison lives readback` | terminal | §4.2 step 6 | `RESUME FAILED: AFTERLIFE COUNT NOT RESTORED` |
| T-M | `restore: prison perk power readback` | terminal | §5.3 step 3 | `RESUME FAILED: PERK POWER NOT RESTORED` |

Withdrawn: C1, C2, C3, C6 (into G), C4, V4 `refuse:prison-afterlife-entry-unresolved`,
T1, T2 (no re-entry, no `getfunction`).

Named omissions (load continues, listed in `report.unsupported`):

| Name | When |
|---|---|
| `afterlife:grace-not-replayed` | save taken in REVIVED (2 s invulnerability and `seteverhadweaponall`, `:551-587`) |
| `afterlife:round-deaths-unknown` | v6-v8 save: no `afterlife` row, drain counters keep their stock values |
| `prison:intro-powerup-restore-not-replayed` | `n >= 2` |
| `refuse:prison-quest` detail `quest_completed_thrice` | `n >= 4` (Q1) |
| `prison:brutus-lock:<perk>` | `trigger.is_locked` (`_zm_ai_brutus.gsc:1777-1779`) is not captured |
| `prison:shockbox-unreplayed:<id>` | each id of `others` |
| `prison:machines-unobserved` | v6-v8 Mob save (no `prison.perk_shockbox` model, or a legacy `generic.switch` envelope): no box replay |

Withdrawn omissions: `afterlife:ghost-position-stock-spawn`,
`afterlife:revive-progress-dropped`.

## 7. Position and doors

* Position: a ghost is never saved, so the saved `origin` is always a living
  point and the generic probe (position-restore-design.md §4) applies
  unchanged. The ghost-specific rules of the first version (position replay
  suspended for the ghost, corpse as revive point) are withdrawn.
* Doors: the 3 shockbox doors are `zombie_door` with `script_noteworthy
  afterlife_door` (`E/`; handler `zm_prison.gsc:1073-1150`). The generic door
  replay opens them (`mod/_savequit_restore_doors.gsc:5-39`) but leaves the
  door's shockbox off and its hint trigger alive. That stays under
  `refuse:prison-special-gate`; their boxes are not in `others` (§5.2).

## 8. Schema decision

| Option | Verdict |
|---|---|
| Reuse `solo_lives` for lives | **kept**: it already is `player.lives` on Mob; one source per field (AGENTS.md) |
| **New row `afterlife`, type `optional_afterlife`** | **chosen**, reduced to the living state |
| Put afterlife in `power` or `wonder_quest` | rejected: player state, not world state |
| Any ghost field (`state`, mana, corpse, `keep_perks`) | **rejected**: a ghost is never saved |

`afterlife` source text: `player.lives cap (level.is_forever_solo_game),
afterliferound/afterlifedeaths when level.zombiemode_using_afterlife`.

* `null`: not observed. Every map without `level.zombiemode_using_afterlife`,
  and every v1-v8 save.
* object: `{"forever_solo":0|1, "round_offset":n, "deaths":n}`, all three
  required, no other key. `round_offset = level.round_number -
  player.afterliferound` at capture. **No empty object**: `{}` is invalid (V3).
* `power` row on Mob: model `prison.perk_shockbox` v1, data of §5.2. The
  schema text of `power` is unchanged, so no fingerprint change.
* Version: `version()` +1. If `emulated_perks` (emulated-perks.md §4) ships as
  v8 first, this is **v9**; otherwise it takes the next number and the other
  card rebases. `replayable` accepts 6..current.

| Save | Mob behaviour |
|---|---|
| v1, v2 | not replayable (unchanged) |
| v3-v5 | inspection only (unchanged) |
| v6, v7, v8 | replayable if V2 passes; `afterlife` decodes as null; `solo_lives` drives lives + HUD resync; omissions `afterlife:round-deaths-unknown`, `prison:machines-unobserved` |
| v9 | full design |
| v9 read by a v8 build | refused by version (safe direction) |

Code layout (for the code card): `mod/_savequit_prison.gsc` (register, plan,
`restore` in the §4.2 order), `_savequit_prison_afterlife.gsc` (C9, G, C5, V1,
V2, V3, V5, `prison_lives_resync`, `prison_afterlife_verify`),
`_savequit_prison_machines.gsc` (C7, C8, C10, V6, §5.3),
`_savequit_prison_format.gsc` (shapes); registry row
`entry(rows, "prison", "zm_prison", "zclassic", "prison", …)` (location from
`zm_prison.gsc:79`, `zm_alcatraz_gamemodes.gsc:17`); bundle `sq_maps`
(family-bundles.md). The capture needs one adapter hook
`capture_refusal(player)` that runs before the generic rows, and the
`afterlife` row writer. The prompt needs `sq_player_in_afterlife` in
`main.gsc` (§3.3) and a reason argument on `boundary_notice(0)` /
`confirmation` (§6). No `getfunction`: the design calls no stock function by
lookup.

**Ship order (was Q3, now settled by elo's decision):** G + C9 + V2 and the
prompt predicate first, as the hotfix of §2.3; they need no schema change.
Lives resync, the `afterlife` row and §5 follow with the version bump.

## 9. Named tests (`tools/lib/prison_afterlife_tests.py`, offline)

The card asks for "§6" tests: in this document they are §9 (the first version
numbered them §8).

### 9.1 One test per elo point, each with the mutation that turns it red

| Point | Test | Bites when |
|---|---|---|
| 1 | `test_ghost_phase_refused_with_one_name` (parametrised over the 9 ghost rows of §3.2) | any disjunct of G removed, a transient gets its own name, G evaluated after a generic row (a save is written with `lightning_hands_zm` or `points=0`) |
| 2 | `test_lives_hud_resynced_after_last_lives_write` (saved lives 0, 1, 2, 3; fixture HUD = 3 from the `:150` refill) | `prison_lives_resync` removed (HUD stays 3), or called before the final `restore_solo_counters` in the call trace |
| 3 | `test_non_perk_lit_box_named_never_notified` (fixture: gondola roof + tower lit, sleight lit, others off) | perk selector by `targetname afterlife_interact` only (gondola lands in `boxes`), `others` dropped (no name), or any notify sent to a non-perk box |
| 4 | `test_bridge_return_saves_five_lit_and_replays_without_reward` (fixture: `n = 2`, 2 boxes still `_off` mid-unlock) | normalisation removed (partial save), `unlock_all_perk_machines` or `intro_powerup_restored` notified, or `n` not written back |

### 9.2 Supporting tests kept or added

| Test | Bites when |
|---|---|
| `test_ghost_each_signal_sufficient` | `afterlife == 0` with a corpse, or with lightning hands, is captured |
| `test_prompt_not_armed_in_afterlife_and_shows_reason` | prompt armed while G holds, or the window not dropped when G starts mid-window |
| `test_revived_grace_captures_as_alive_with_grace_omission` | REVIVED refused or unnamed |
| `test_final_flight_alive_showdown_refused` (C5) | C5 removed: the alive showdown is saved |
| `test_refuse_unobservable` (C9), `test_refuse_trip_in_progress` (C7), `test_refuse_trip_reward_pending` (C8), `test_refuse_power_unobservable` (C10: `n` undefined, `n = 0`, 4 boxes, `_on` with `power_on` 0 at `n = 1`) | predicate removed: a save is written |
| `test_refuse_cap_mismatch` (V1), `test_refuse_legacy_ghost` (V2, both signatures), `test_refuse_bad_shape_including_empty_object_and_ghost_keys` (V3), `test_refuse_live_not_settled` (V5), `test_refuse_machines_inconsistent` (V6) | validate mutates or accepts |
| `test_lives_hud_readback_mismatch_is_terminal` (T-L) | mismatch returns 0 instead of terminal |
| `test_perk_power_readback_mismatch_is_terminal` (T-M) | same |
| `test_perk_box_capture_state_by_state` | a row of the §5.2 table yields another value |
| `test_boxes_replayed_through_level_damage_only_when_off` | box hit twice, saved-0 box hit, player attacker |
| `test_round_offset_and_deaths_roundtrip` | counters not restored on v9 |
| `test_afterlife_row_null_off_mob` | row written on another map |
| `test_v6_v7_v8_mob_saves_replay_lives_and_name_unknowns` | legacy refused (outside V2) or silent |
| `test_power_model_prison_does_not_change_v7_fingerprint` | schema text of `power` reworded |
| `test_prison_files_call_no_getfunction` | a `getfunction` lookup appears in a prison file |

### 9.3 Tests of the first version: removed or rewritten

| First-version test | Fate |
|---|---|
| `test_ghost_generic_rows_come_from_loadout` | **removed** (no projection) |
| `test_ghost_without_keep_perks_saves_no_perks` | **removed** |
| `test_ghost_origin_is_corpse_not_ghost` | **removed** |
| `test_ghost_reentry_sets_keep_perks_before_thread` | **removed** (no re-entry) |
| `test_ghost_reentry_marks_irreversible_before_thread` | **removed** |
| `test_ghost_reentry_timeout_is_terminal` (T1) | **removed** |
| `test_ghost_readback_mismatch_is_terminal` (T2) | **removed** |
| `test_ghost_being_revived_drops_progress_and_names_it` | **rewritten** as a row of `test_ghost_phase_refused_with_one_name` |
| `test_refuse_entering`, `_leaving`, `_expiring`, `_corpse_on_gondola` | **rewritten** as rows of `test_ghost_phase_refused_with_one_name` |
| `test_refuse_loadout_absent` (C4) | **removed** |
| `test_refuse_entry_unresolved` (V4) | **removed** |
| `test_no_getfunction_off_mob` | **rewritten** as `test_prison_files_call_no_getfunction` |
| `test_refuse_final_flight` | **rewritten** as `test_final_flight_alive_showdown_refused` (alive phase; the ghost phase is G) |
| `test_alive_lives_roundtrip_and_clientfield_resync` | **rewritten** as point-2 test (order and values 0-3) |
| `test_refuse_bad_shape_including_empty_object` | **rewritten** for the reduced row (ghost keys now invalid) |
| `test_iteration_written_back_and_unlock_not_renotified`, `test_iteration_two_normalises_all_boxes` | **merged** into the point-4 test |
| `test_v6_v7_v8_mob_saves_replay_lives_and_name_unknown_counters` | **rewritten** (adds `prison:machines-unobserved`) |
| others (`test_round_offset_and_deaths_roundtrip`, `test_revived_grace_…`, `test_refuse_unobservable`, `test_refuse_trip_in_progress`, `test_refuse_trip_reward_pending`, V1, V2, V5, V6, `test_afterlife_row_null_off_mob`, `test_boxes_replayed_…`, `test_power_model_…`) | kept |

## 10. Decisions left to elo (closed)

* **Q1.** At iteration ≥ 4, set `quest_completed_thrice` on resume (starts
  `zm_prison_sq_final.gsc:34` stage one), or keep the named omission? Default
  of this design: omission.
* **Q2.** Player sentences of §6: keep the reason on the same line as
  `ROUND N NOT SAVED`, or on a second line under it? Default: same line,
  `ROUND N NOT SAVED: IN AFTERLIFE`.

(The first version's Q2 "drop the window while a ghost" and Q3 "ship the guard
first" are settled by elo's decision: §3.3 and §8.)

## 11. Device measurements still needed

1. **Ghost capture today** (proof of the motive on the acceptance target, no
   code change). Mob solo, use a kill point, confirm a save during the ghost
   phase, quit. Command:
   `adb shell grep -o '"points":[0-9]*\|lightning_hands_zm' <latest save key in config_zm.cfg>`
   (save keys: save-format-v1.md). Expected: `"points":0` and
   `lightning_hands_zm`. Closes U-a.
2. **`player_lives` clientfield on the guest.** Lab probe after the restore
   point: write 1 with `codesetplayerstateclientfield`, read it back with
   `codegetplayerstateclientfield`, write both to a dvar
   (`adb shell grep sq_lives_cf /sdcard/Emu/pluto_t6_full_game/players/config_zm.cfg`,
   expected `sq_lives_cf 1 1`), and look at the HUD: one afterlife icon, not
   three. Closes U-h. If the getter returns nothing, T-L must become the named
   omission `prison:lives-hud-unverified` instead of a terminal failure, or
   every Mob resume fails.
3. **Box replay inside the gate.** Resume a save with sleight saved 1: within
   the gate the box turns `_on` and the vending trigger reads `power_on 1`;
   after the gate the machine sells Speed Cola. Closes U-i.
4. **Bridge return on device.** One real trip in solo, then the first boundary
   after the chair revive: the saved `power` data must read `iteration 2` and
   five 1. Long run; it can wait for the rest of the Mob adapter. Closes U-j.

The getfunction experiment of the first version is withdrawn.

## 12. Risks

* `sq_maps` is 83 749 bytes and its device load is Unverified
  (family-bundles.md); measure with `bash tools/build_mod.sh --compile-gsc`
  and the `[mods] loaded` line before adding ~4 files.
* §5.3 holds the round gate up to 5 s (box spacing); the guard's
  invulnerability policy for that stretch is gate-release-stock-yield.md's.
* The mod's window guard calls `enableinvulnerability()` on any alive, non-down
  player (`main.gsc:247`), a ghost included; G does not change that
  (invulnerability-paths.md U1, gate-release-stock-yield.md).
* The whole Mob resume stays refused by the other map-compatibility refusals
  until they are designed; this document only removes the afterlife and
  perk-power ones.

## 13. Verified / Unverified

**Verified (static, cited, PC x86 decompile, bytecode identical on the
device):** state machine and every write/read site of §2; the 3 G signals are
mutually consistent and absent in ALIVE/REVIVED (`:479-480`, `:766` before
`:771`, `:1253`, `:1415`, no `wait` in `:1251-1366`); only one give site of
`lightning_hands_zm`; its weapon file is `primary`, 0 ammo; generic capture
without filter; `solo_lives` = afterlife count on Mob, captured at
`capture.gsc:36`, written at `restore.gsc:485`, read back at `:350`; no restore
step writes `player_lives`; the stale HUD value is 3 (`:150` → `:234`);
restore runs after `afterlife_start_zombie_logic` returned (`_zm.gsc:3224-3225`,
`:3400-3401`); final flight always ends in `end_game` and its showdown is
alive; normal trip is alive; chair ghost and reward timing (§5.4: 163 frames
on both threads, ≤ 1 s poll, ≥ 2 s ghost); 16 shockboxes and their keys
(`E/`); one-shot loop; `attacker == level` path; perk `power_on` set in the
notify frame; no non-Grief sender of `*_on` on Mob; iteration single writer;
`unlock_all_perk_machines` / `intro_powerup_restored` single sender and
listener; builtin rows on the guest (329, 330); device Mob fastfiles identical
to PC; `reviveIconFIX.gsc` strings.

**Unverified:**
* U-a. `getweaponslistprimaries()` lists `lightning_hands_zm` at runtime
  (follows from `inventoryType primary`; measurement 1).
* U-b. Withdrawn (was `getfunction`).
* U-c. Moot: the replay never hits a lit box.
* U-d. Launch tuple location value `prison` on the device dvars.
* U-e, U-f. Withdrawn (ghost spawn point, re-entry inside the gate).
* U-g. Whether the guard's `enableinvulnerability` changes ghost mana loss
  (invulnerability-paths.md U1); no longer affects a save, still affects play.
* U-h. `codegetplayerstateclientfield` returns the value just set, and the
  client HUD follows it, on the guest (measurement 2).
* U-i. A script `notify("damage", 1, level)` sent by the mod inside the gate
  lights the box and the machine on the guest exactly as the stock sender
  (measurement 3).
* U-j. The bridge-return save on the device (measurement 4).
* U-k. V2's "three null slots" signature: no stock path is known that leaves a
  living Mob player with no primary at a boundary, but none was searched
  exhaustively; a false positive refuses a legitimate legacy save.
