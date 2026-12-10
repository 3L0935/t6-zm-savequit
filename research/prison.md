# Mob of the Dead (zm_prison): afterlife, craftables, quest

Capture and replay design for Mob of the Dead: afterlife and perk power, the craftables, and the quest/special gates/flight state at the inter-round boundary.

This file merges former standalone research documents, one part each. Section numbers carry the part letter (`§B.3` is section 3 of part B); a bare `§n` inside a part refers to that part. Short aliases defined in a part preamble (for example **AF**, **AL**) keep pointing at the part they name.

| Part | Former file | Subject |
|---|---|---|
| A | `prison-afterlife.md` | Mob of the Dead: afterlife state, refusal in the ghost phase, perk power |
| B | `prison-craftables.md` | Mob of the Dead: capture and replay of the craftables (pieces, shared inventory, crafted tables) |
| C | `prison-quest.md` | Mob of the Dead: quest, special gates, flight and transport at the inter-round boundary |

## Part A: Mob of the Dead: afterlife state, refusal in the ghost phase, perk power


> **Superseded in part (task t_06c8947f):** the power model of §5 is now
> `prison.world` v1, data `{perk, craft}`, with this document's §5.2 data
> unchanged under `perk` (research/prison.md §B.9.1). v6-v8 Mob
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
[stock-maps.md](stock-maps.md#part-b-stock-bo2-compatibility-beyond-green-run) §Mob of the Dead
(`refuse:prison-afterlife-state`, and the perk-machine half of
`refuse:prison-afterlife-power` / `refuse:prison-machine-power`) into a design.
The other Mob refusals of that section (craftables, quest, special gate,
flight, transport) are untouched: **this design alone does not make Mob fully
resumable.**

### A.0 Executive summary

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

### A.1 Evidence and notation

`P/` = `artifacts/map-compatibility/source/zm_prison_patch/maps/mp/` (PC x86
decompiled stock patch, as in stock-maps.md (part B)). `C/` =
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
| `E/` (matches stock-maps.md (part A)) | `30a2a7f6d1fa055c916cecf4232e80c91df803c52fa615ddae8019672b72929b` |
| `weapons/lightning_hands_zm` from `so_zclassic_zm_prison.ff` (`2ab9a8c2…`) | `f7a93a019064289abe4854fd511ad480e330f3ad71a020fa85fcd5955bb0b5ae` |
| device `scripts/zm/reviveIconFIX.gsc` (pulled read-only) | `8cd42f8d99b5f48a1b912d6fd2068ad8e6f5b40b1967bc0630ea9340d811c036` |

**Android parity of the scripts.** `adb shell sha256sum` on the SM-F971B:
`zm_prison_patch.ff` = `9406051d…a109` and `zm_prison.ff` = `ebfd5315…dcb1`,
byte-identical to the PC files (stock-maps.md (part A) table). The port runs the same
compiled Mob scripts; the only loose third-party script in `scripts/zm/` is
`reviveIconFIX.gsc`, whose strings show it reacts to `entering_last_stand`,
which the afterlife path never notifies.

Related documents. [hud.md](hud.md) §C.3
(`zm_prison` row) and §4 E3/E4 use the same field brackets.
[resume.md](resume.md) §E.2.2 owns the
window predicate and the guard's invulnerability; this design adds a prompt
predicate (§3.3) but does not change the guard. `notes/BACKLOG.md`
§"Open, not blocking" and §"Deferred by the capture task" are the entries this
design answers for the afterlife.

Terms. *Capture refusal*: no save is written, `level.sq_error` names it.
*Restore refusal*: `validate()` returns 0 before any mutation. *Terminal*: after
the irreversible step, `terminal_failure` (`mod/_savequit_adapters.gsc:126`).
*Named omission*: the load continues, the name goes to `report.unsupported`.
Line numbers without a prefix are `P/zombies/_zm_afterlife.gsc`.

### A.2 What the afterlife is, as state

#### A.2.1 State machine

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

#### A.2.2 Where each piece is written and read

| Piece | Written | Read | ALIVE | ghost phase | REVIVED |
|---|---|---|---|---|---|
| `player.lives` (afterlives left) | init 3 solo / 1 (:190-195), `afterlife_remove` -1 or 0 (:203-215), `afterlife_add` +1 to cap (:217-235), refill on `end_of_round`+2 s (:249-262), `_zm.gsc:327-330` sets 0 before init | damage cb (:349), kill point (:1681), hint (:1653), `zm_alcatraz_amb.gsc:560,588`, **mod** `capture.gsc:36` / `restore.gsc:485` | n | n (already decremented) | n |
| HUD `player_lives` clientfield (toplayer, 2 bits, `:41`) | same sites (:195,:214,:234), host migration (:1547) | client | = lives | = lives | = lives |
| `player.afterlife` | 0 init (:196), 1 at every entry (:353,:1702, classic:106, sq:1942, sq_final:436), 0 at leave (:479), end game (:83) | ~30 readers (map-compat, resume.md §E.2.2) | 0 | 1 | 0 |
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

#### A.2.3 The bug that motivates the refusal (static, high severity)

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

#### A.2.4 Lives on Mob, as captured today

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

### A.3 Refusal in the ghost phase

#### A.3.1 Predicate G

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

#### A.3.2 Coverage, transient by transient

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

#### A.3.3 Prompt side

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
resume.md (part E) owns. The capture refusal stays as the last line
for the frame race between confirm and capture.

#### A.3.4 What becomes of C1-C6 and C9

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

### A.4 Afterlives left: capture and replay

#### A.4.1 Table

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

#### A.4.2 Replay order (prison adapter `restore`)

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

### A.5 Mob power: perk shockboxes and the bridge return

#### A.5.1 The boxes (`E/`, re-listed for this revision)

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

#### A.5.2 Capture, box by box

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

#### A.5.3 Replay (irreversible step, §4.2 step 3)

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

#### A.5.4 Bridge return (plane bonus)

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
`refuse:prison-quest` / `refuse:prison-craftables` of stock-maps.md (part B).

### A.6 Final refusal table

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

### A.7 Position and doors

* Position: a ghost is never saved, so the saved `origin` is always a living
  point and the generic probe (restore.md §B.4) applies
  unchanged. The ghost-specific rules of the first version (position replay
  suspended for the ghost, corpse as revive point) are withdrawn.
* Doors: the 3 shockbox doors are `zombie_door` with `script_noteworthy
  afterlife_door` (`E/`; handler `zm_prison.gsc:1073-1150`). The generic door
  replay opens them (`mod/_savequit_restore_doors.gsc:5-39`) but leaves the
  door's shockbox off and its hint trigger alive. That stays under
  `refuse:prison-special-gate`; their boxes are not in `others` (§5.2).

### A.8 Schema decision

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
(release-packaging.md (part B)). The capture needs one adapter hook
`capture_refusal(player)` that runs before the generic rows, and the
`afterlife` row writer. The prompt needs `sq_player_in_afterlife` in
`main.gsc` (§3.3) and a reason argument on `boundary_notice(0)` /
`confirmation` (§6). No `getfunction`: the design calls no stock function by
lookup.

**Ship order (was Q3, now settled by elo's decision):** G + C9 + V2 and the
prompt predicate first, as the hotfix of §2.3; they need no schema change.
Lives resync, the `afterlife` row and §5 follow with the version bump.

### A.9 Named tests (`tools/lib/prison_afterlife_tests.py`, offline)

The card asks for "§6" tests: in this document they are §9 (the first version
numbered them §8).

#### A.9.1 One test per elo point, each with the mutation that turns it red

| Point | Test | Bites when |
|---|---|---|
| 1 | `test_ghost_phase_refused_with_one_name` (parametrised over the 9 ghost rows of §3.2) | any disjunct of G removed, a transient gets its own name, G evaluated after a generic row (a save is written with `lightning_hands_zm` or `points=0`) |
| 2 | `test_lives_hud_resynced_after_last_lives_write` (saved lives 0, 1, 2, 3; fixture HUD = 3 from the `:150` refill) | `prison_lives_resync` removed (HUD stays 3), or called before the final `restore_solo_counters` in the call trace |
| 3 | `test_non_perk_lit_box_named_never_notified` (fixture: gondola roof + tower lit, sleight lit, others off) | perk selector by `targetname afterlife_interact` only (gondola lands in `boxes`), `others` dropped (no name), or any notify sent to a non-perk box |
| 4 | `test_bridge_return_saves_five_lit_and_replays_without_reward` (fixture: `n = 2`, 2 boxes still `_off` mid-unlock) | normalisation removed (partial save), `unlock_all_perk_machines` or `intro_powerup_restored` notified, or `n` not written back |

#### A.9.2 Supporting tests kept or added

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

#### A.9.3 Tests of the first version: removed or rewritten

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

### A.10 Decisions left to elo (closed)

* **Q1.** At iteration ≥ 4, set `quest_completed_thrice` on resume (starts
  `zm_prison_sq_final.gsc:34` stage one), or keep the named omission? Default
  of this design: omission.
* **Q2.** Player sentences of §6: keep the reason on the same line as
  `ROUND N NOT SAVED`, or on a second line under it? Default: same line,
  `ROUND N NOT SAVED: IN AFTERLIFE`.

(The first version's Q2 "drop the window while a ghost" and Q3 "ship the guard
first" are settled by elo's decision: §3.3 and §8.)

### A.11 Device measurements still needed

1. **Ghost capture today** (proof of the motive on the acceptance target, no
   code change). Mob solo, use a kill point, confirm a save during the ghost
   phase, quit. Command:
   `adb shell grep -o '"points":[0-9]*\|lightning_hands_zm' <latest save key in config_zm.cfg>`
   (save keys: storage.md (part C)). Expected: `"points":0` and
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

### A.12 Risks

* `sq_maps` is 83 749 bytes and its device load is Unverified
  (release-packaging.md (part B)); measure with `bash tools/build_mod.sh --compile-gsc`
  and the `[mods] loaded` line before adding ~4 files.
* §5.3 holds the round gate up to 5 s (box spacing); the guard's
  invulnerability policy for that stretch is resume.md (part E)'s.
* The mod's window guard calls `enableinvulnerability()` on any alive, non-down
  player (`main.gsc:247`), a ghost included; G does not change that
  (hud.md (part C) U1, resume.md (part E)).
* The whole Mob resume stays refused by the other map-compatibility refusals
  until they are designed; this document only removes the afterlife and
  perk-power ones.

### A.13 Verified / Unverified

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
  (hud.md (part C) U1); no longer affects a save, still affects play.
* U-h. `codegetplayerstateclientfield` returns the value just set, and the
  client HUD follows it, on the guest (measurement 2).
* U-i. A script `notify("damage", 1, level)` sent by the mod inside the gate
  lights the box and the machine on the guest exactly as the stock sender
  (measurement 3).
* U-j. The bridge-return save on the device (measurement 4).
* U-k. V2's "three null slots" signature: no stock path is known that leaves a
  living Mob player with no primary at a boundary, but none was searched
  exhaustively; a false positive refuses a legitimate legacy save.

## Part B: Mob of the Dead: capture and replay of the craftables (pieces, shared inventory, crafted tables)


Owner: researcher, task t_9ffdb08e, 2026-11-11.
Static work only: extracted PC sources, the
re-extracted Mob mapents, the repo's offline storage contract, and read-only
`adb shell` (`sha256sum`, `ls`). No game launch, no write to the game, prefix or
device, no `mod/` change.

This document turns `refuse:prison-craftables` of
[stock-maps.md](stock-maps.md#part-b-stock-bo2-compatibility-beyond-green-run) §Mob of the Dead (row
"Buildables") into a design. It also absorbs the **key doors** half of
`refuse:prison-special-gate` (same section, row "Doors / debris": the master
key's five doors, `P/zm_alcatraz_sq.gsc:534-606`), because they are the only
consumers of a craftable (the key) and one of them is the only reveal of a plane
piece (§2.3). The afterlife doors, shockbox puzzles (dryer, generator, nixie,
docks gates) stay in `refuse:prison-special-gate`. It does not duplicate
[prison.md](prison.md#part-a-mob-of-the-dead-afterlife-state-refusal-in-the-ghost-phase-perk-power) (task t_2f692f41, branch
`wt/t_2f692f41`, commit `0bae35b`, cited **AL §n**): the trip iteration and the
perk shockboxes stay owned there (§7).

### B.0 Executive summary (five lines)

1. Mob has **5 craftables, 17 pieces** (shield 3, acid kit 3, key 1, plane 5,
   fuel 5); in solo **every piece is shared**, so the whole state is level-side
   (`in_shared_inventory`, `crafted`, stub transfer, `craftables_crafted`): **4
   craftables replayable** (shield, acid kit, key + its 5 doors, plane) through
   the stock dispatch units, crafts before holds, stats and voice gated off.
2. **Refused**: 8 capture refusals (mid-craft, plane away, incoherent registry,
   not forever-solo, ...) and 8 restore refusals (bad shape, live world not
   fresh, unresolved stock function, unknown callback, pre-craft legacy save,
   ...); the **fuel cycle**
   after the first flight is not replayed in v1 but **projected** (plane ready,
   full tank, named), pending elo's decision Q1.
3. Elo's solo case is **already stock**: plane and fuel pieces become shared in
   forever-solo (`P/zm_alcatraz_craftables.gsc:76-88,112-124`) and one hold at
   the plane crafts every carried piece (`P/zombies/_zm_craftables.gsc:1305-1313`);
   capture needs no slot or owner, replay needs one order rule (crafts, then holds).
4. **Schema**: no new version; one Mob model `prison.world` v1 in the existing
   `power` envelope, carrying AL §5's perk data unchanged next to a 58-byte
   `craft` object (+68 bytes over AL's `prison.perk_shockbox`). **Measured
   blocker, not caused here**: a late Mob save with 15+ of the 19 doors open
   already exceeds the 2048-byte bank today (2066-2240 bytes, §9.2).
5. **Measure on the device**: getfunction of the 6 Mob stock functions (E1),
   `level.is_forever_solo_game` and plane `is_shared` at runtime (E2), the
   effect of one stale dryer script error (E3).

### B.1 Evidence and notation

`P/` = `artifacts/map-compatibility/source/zm_prison_patch/maps/mp/` (PC x86
decompile of the stock patch, as in stock-maps.md (part B)). `C/` =
`artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/` (common zone).
`E/` = `zm_prison.d3dbsp.ents`, the re-extraction of AL §1 (scratch copy, same
SHA-256 as stock-maps.md (part A)).

| Artifact | SHA-256 |
|---|---|
| `P/zm_alcatraz_craftables.gsc` (973 lines) | `b27a67f57686bb3e36935de20d9bf688848a6c9fa46ae8160cff33b2b475e820` |
| `P/zombies/_zm_craftables.gsc` (2921 lines) | `16c5a880008469730850ab2ed22a884ebb83269092693cc4a9a48af2825cc93a` |
| `P/zm_alcatraz_sq.gsc` | `0ca5459b7b09ab61a6f10ca8289710a43db14ff5f17291b9548cc86c37e541fb` |
| `P/zm_alcatraz_classic.gsc` | `e638e5c54d984f3133e4493edf464156c91f6a9acee43b44a8c0bf0679474a6a` |
| `P/zm_alcatraz_utility.gsc` | `de22c06c9c35131d0b82596acfc064bbe83e8221159e92df53b4f4e47f6d1b0d` |
| `P/zm_alcatraz_sq_nixie.gsc` | `94f4ae69d585a4d040ffbaf434c228393868e8042f355e9ba6d1ea3d9d829287` |
| `P/zombies/_zm_ai_brutus.gsc` | `83e312fb0c483a3a0bf757f5e177f23d7601b2deb4e1284f25e602fbe97d67cc` |
| `P/zm_prison.gsc` | `c3a21139ad4aed9e041ba9ca5d7165026f65886cd9c6df90a7bb1fa3d8a07247` |
| `C/zombies/_zm.gsc` | `eecd7660136b90c904ec25ae6dd4d01a1b96feb0e5aa1a497fe003d6e2e4f0ce` |
| `C/zombies/_zm_equipment.gsc` | `7a2de813a6674c40e504f695be3d1779065886ceb97e1a3564fe3c33f377fdce` |
| `E/` | `30a2a7f6d1fa055c916cecf4232e80c91df803c52fa615ddae8019672b72929b` |

**Android parity, re-measured 2026-11-11** (`adb -s 192.168.1.134:40805`,
SM-F971B): `zm_prison_patch.ff` = `9406051d…a109` (identical to the PC file at
`<BO2>/zone/all/`), `zm_prison.ff` =
`ebfd5315…dcb1`; `scripts/zm/` holds `reviveIconFIX.gsc`, the `sq_*` release
and DLC5 map folders, **no `zm_prison` override**. The port runs these exact
compiled Mob scripts. All line citations below are PC-decompiled bodies.

Size measurement: `research/evidence/prison-craftables/measure.py` drives
`tools/lib/savequit_contract.py` (`serialize`, `dump`, `MAX_CHUNKS`,
`CHUNK_SIZE`) on a synthetic late Mob state whose 19 door ids are computed from
`E/` with the `_savequit_ids::entity_id` rule (`mod/_savequit_ids.gsc:11-30`).
Reproduce: `python3 research/evidence/prison-craftables/measure.py` (it reads
the worktree's `tools/lib` and the scratch mapents path written at its top;
re-extract `E/` per stock-maps.md (part A) if that copy was pruned).

Related documents, by section: [stock-maps.md](stock-maps.md#part-b-stock-bo2-compatibility-beyond-green-run)
§"What current v6 actually stores" and §Mob of the Dead; `notes/BACKLOG.md`
§"Deferred by the user (2026-11-01)" (craftables partial builds not captured),
§"Deferred by the capture task (2026-10-29)" (map-owned state needs an
adapter), §"TranZit bridge follow-up (2026-10-30)" (power/craftables replay,
map-owned tacticals) and line 16 (P8 capacity x2 not implemented);
[power.md](power.md#part-a-generic-power-replay-why-zm_ccube_u_waw-came-back-unbuilt-and-what-to-save) §Decision (do not widen the
generic path, use a per-map model) and §Q3 (per-map extension payload);
[perf-audit.md](perf-audit.md) §5.3 (2048-byte bank, TranZit over capacity).

### B.2 Inventory of the Mob craftables

#### B.2.1 Registration (`P/zm_alcatraz_craftables.gsc`)

`P/zm_alcatraz_classic.gsc:31-33` runs `_zm_craftables::init`, then
`include_craftables` (`:42-136`), then `init_craftables` (`:14-30`, which sets
`level.craftable_piece_swap_allowed = 0` at `:25`). The positional argument 15
of `generate_zombie_craftable_piece` (`P/zombies/_zm_craftables.gsc:200-265`) is
`is_shared`; argument 14 is a clientfield name when shared, a state number
otherwise (`:253-262`).

| Craftable | Pieces (registration order) | Shared | `need_all_pieces` | Table / trigger | `persistent` | Callbacks |
|---|---|---|---|---|---|---|
| `alcatraz_shield_zm` | `dolly`, `door`, `clamp` (`:46-53`) | always (arg 15 = 1), clientfield `piece_riotshield_*` | 1 (`:19`) | open table, source stub `riotshield_zm_craftable_trigger` at z -1208 (`E/`) | 1 (`:165`) | `onpickup_common`, `ondrop_common`; `onbuyweapon_riotshield` (`:54,767-774`) |
| `packasplat` (acid kit) | `case`, `fuse`, `blood` (`:58-65`) | always, clientfield `piece_packasplat_*` | 1 (`:22`) | open table, source stub `packasplat_craftable_trigger` at z -1208 | 0 (`:170`) | same pickup/drop; `onfullycrafted_packasplat` (`:733-741`) |
| `quest_key1` | `p6_zm_al_key` (piecename = model, `:34`) | always (`:34` arg 15) | n/a | none: pieces only (`setup_craftable_pieces`, `:38`) | n/a | `onpickup_key` (`:268-296`) |
| `plane` | `cloth`, `engine`, `fueltanks`, `steering`, `rigging` (`:97-101`) | **forever-solo only** (`:76-88`), else personal, `client_field_state` 1-5 | undefined (`:27`) | `plane_craftable_trigger` (`:173-180`) | 0 | `onpickup_plane`, `ondrop_plane`, `oncrafted_plane`, `onfullycrafted_plane` (`:303-731`) |
| `refuelable_plane` | `fuel1`..`fuel5` (`:106-132`) | forever-solo only (`:112-124`) | undefined (`:28`) | `plane_fuelable_trigger`, created only after flag `spawn_fuel_tanks` (`:182-197`) | 0 | `onpickup_fuel`, `ondrop_fuel`, `oncrafted_fuel`, `onfullycrafted_refueled` (`:609-760`) |

Spawn structs (`E/`, `targetname = <craftable>_<piece>`): shield clamp 4, dolly
3, door 3; acid case/fuse/blood 3 each; key, plane and fuel pieces 1 each. Open
tables: 3 `open_craftable_trigger` (origins `3363 9399 1392`, `423 6236 112`,
`1335 9733 1600`). Shield and acid pieces are placed by `piece_pick_random_spawn`
(`_zm_craftables.gsc:824-848,1009-1019`): **re-rolled on every load**.

#### B.2.2 Where the state lives (all plain GSC fields)

| State | Field / call | Written | Notes |
|---|---|---|---|
| piece on the floor | `piecespawn.model` and `.unitrigger` defined | `piece_spawn_in` / `piece_spawn_at` (`:858-979`) | the canonical piece is `level.zombie_include_craftables[name].a_piecestubs[i].piecespawn` (`:1065-1073`); it survives stub transfers and removals |
| piece held (shared inventory) | `piecespawn.in_shared_inventory = 1`, model/trigger undefined | `player_take_piece` (`:667-703`) | level-wide, no slot, no owner list; `piece_owner` is cosmetic (`:215`) |
| piece held (personal) | `player.current_craftable_piece` | `:698` | only for non-shared pieces: **never in forever-solo** |
| piece mid-craft | `piecespawn.crafting = 1` | `:1317-1332` | 3 s hold (`usetime 3000`) |
| piece crafted | `piecespawn.crafted = 1`, `in_shared_inventory = 0` | `craftable_set_piece_crafted` (`:1286-1315`) | crafts **every** held shared piece of that craftable |
| craftable crafted | `craftablespawn.crafted`, `stub.crafted`, `level.craftables_crafted[name] = 1`, notify `<name>_crafted` | `player_finish_craftable` (`:1577-1584`) | ledger declared at `:25` |
| open-table identity | the open-table stub receives `craftablestub`, `equipname`, `persistent` from the source stub; source unregistered and removed | `craftable_transfer_data` (`:1434-1459`) | stub `origin` never changes: table id = rounded stub origin |
| acid kit after craft | stub removed from `level.a_uts_craftables` (persistent 0, `:2046-2051`); `blundergat_upgrade` trigger moved to the stub origin (`:735-739`) | | capture reads the table from `getent("blundergat_upgrade").origin` |
| plane piece HUD | world clientfields `quest_state1..5` = 2 floor, 3 held, 4 crafted; fuel 5/6/7 (`:338,401,600,637,680,715`) | map callbacks | readable with `codegetworldclientfield` (AL §3 builtin table) |
| key | flag `key_found`, clientfield `piece_key_warden` (`:270,295`) | `onpickup_key` | the key is **never consumed** |
| key doors | `getstruct("key_door_<n>_trigger").unitrigger_stub.master_key_door_opened` | `P/zm_alcatraz_sq.gsc:516` | opening runs `open_custom_door_master_key(n, player)` (`:534-606`) |
| plane counters | `level.plane_pieces_picked_up`, `level.n_plane_pieces_found`, flags `<piece>_found`, `docks_gates_remain_open` | `onpickup_plane` (`:347-448`) | reproduced by the stock pickup |
| fuel count | `level.n_plane_fuel_count` | init 5 (`sq.gsc:94`), 0 after a flight (`:1497`), +1 per fuel crafted (`craftables.gsc:694`) | fly trigger requires 5 (`sq.gsc:1162`) |
| Brutus lock | `stub.is_locked`, `lock_fx` | `_zm_ai_brutus.gsc:1785-1801` | unlock cost 2000 |

#### B.2.3 Observable states and reveal gates

| Craftable | Observable states | Reveal of a piece in a fresh world |
|---|---|---|
| shield | each piece F (floor) / H (held); **no partial table**: `need_all_pieces` + shared means the three pieces are crafted in one hold (`:1264-1273,1305-1313`) → `CCC` at one open table | none |
| acid kit | same as shield, `CCC` at a different open table | none |
| key | F (hidden until the pulley shock, `sq.gsc:656-712`) / H | pulley shock (afterlife box); never C |
| plane | each piece F / H / C; partial crafting allowed; `CCCCC` = crafted | cloth: dryer (`sq.gsc:714-800`, spawn `1624 10572 1040`, 152 u under the dryer); steering: key door 5 (`sq.gsc:589-604`, spawn 512 u below the fake part); rigging: nixie elevator (`sq_nixie.gsc:22-24,428-447`); engine, fueltanks: none |
| fuel | not spawned before the first post-flight reset; then F / H / C per can | none (flag `spawn_fuel_tanks`, `sq.gsc:1368-1370`) |

Consumers of a piece model that a replayed pickup deletes (`piece_unspawn`,
`:981-995`): **cloth** at `sq.gsc:794-797` (unguarded: `m_sheets.origin = …`
on undefined if the dryer is re-run after resume), **steering** at
`sq.gsc:595-597` (unguarded, avoided by replaying door 5 first, §6.3), **key**
at `sq.gsc:704-711` and `:216-219,245-248` (guarded by `isdefined`), **rigging**
at `sq_nixie.gsc:22-24` (runs at map start, before the restore; see readiness
§6.1).

### B.3 Comparison with the buildables already handled

**What exists.** `mod/_savequit_buildables_*.gsc` (nine files, bundled in
`sq_maps`) is a `_zm_buildables` module: capture reads `level.buildable_stubs`,
`stub.buildablezone.pieces`, `piece.built`, and `player.current_buildable_pieces[slot]`
(`_savequit_buildables_capture.gsc:4-48`); replay calls
`_zm_buildables::player_take_piece`, `onuseplantobjectuts`, `player_build`
(`_savequit_buildables_replay.gsc:141-191`). Status per map:

* **TranZit**: count-only tables replayed for independent benches, turbine bench
  through an allowlist of map hooks resolved by `getfunction` and compared by
  `==` (`:4-43`), carried pieces per slot (`_savequit_buildables_carried.gsc`).
* **Die Rise**: *not* replayed today. The highrise extension refuses any table
  not in state `none` and any carried piece ("die-rise: map progression is not
  restorable in this version", `mod/_savequit_highrise.gsc:55-56,177-187`); the
  lift is designed in [die-rise.md](die-rise.md#part-c-die-rise-step-2-power-switch-elevators-and-machines) §Q4.
* **Buried**: no registry row; the generic plan retains the buildables payload
  without replay (`mod/_savequit_generic.gsc:156-158`).

**Why it cannot apply to Mob as is.**

| `_zm_buildables` assumption | Mob `_zm_craftables` fact |
|---|---|
| registry `level.buildable_stubs` | `level.a_uts_craftables`; undefined `buildable_stubs` on Mob, so capture writes `{"tables":[],"carried":[]}` and the graph is empty |
| per-player slots `current_buildable_pieces[slot]` | level-wide `in_shared_inventory`, no slot (§2.2) |
| piece flag `built` | `crafted`, plus `crafting` |
| a table keeps its identity | open tables change `equipname` on craft; the acid kit stub leaves the registry (§2.2) |
| partial table counts | shield/acid: all-or-nothing; plane: any subset |
| callback allowlist `onpickuputs` (`safe_piece`, `:73-78`) | every Mob piece has a map `onpickup` that writes flags, counters and clientfields: the TranZit allowlist would refuse all 17 |
| `craftables` row = `level.buildables_built` (`mod/_savequit_capture.gsc:315-336`) | Mob's ledger is `level.craftables_crafted`, never read by the mod: the row is always `{}` on Mob |

Today on Mob the generic path names only `map-extension-absent:zm_prison` and
`map-private-state-unobserved:zm_prison` (`mod/_savequit_generic.gsc:121-135`):
every piece and crafted table is lost on resume, named only generically.

**What is reused.** The transaction discipline (all refusals before the first
mutation, `_savequit_buildables_plan.gsc:1`), replay through stock dispatch
units instead of hand-written fields (`replay.gsc:138-191`), map hooks resolved
by `getfunction` after the map check and identified by `==`
(android-guest-gsc.md (part D), measured), the frozen-snapshot equality before
the irreversible phase (`replay.gsc:218-266`), the table id idea
`name@rounded origin` (`capture.gsc:84-94`), the report vocabulary
(`approximate`, named omissions), and the offline oracle that instruments the
extracted stock bodies (`tools/lib/turbine_stock_fixture.js`). No file of the
buildables module is modified: Mob gets its own files (§9.4).

### B.4 The solo case: carrying every piece at once

* **Stock already does it.** In forever-solo the plane and fuel pieces are
  marked shared and lose their per-player clientfield (`craftables.gsc:76-88,
  112-124`). A shared pickup sets `in_shared_inventory` and never fills
  `current_craftable_piece` (`_zm_craftables.gsc:672-700`), so there is no
  limit and no swap. The plane has no `need_all_pieces`, so the craft prompt
  accepts any held piece (`:1276-1281`) and one hold crafts **all** held plane
  pieces (`:1305-1313`). Shield, acid kit and key are shared in every mode. In
  co-op the plane pieces are personal and swapping is off (`:25`, `:436-439`):
  that is the round-trip behaviour elo wants to avoid, and it does not exist
  in solo.
* **Forever-solo source.** `check_solo_status` (`P/zm_alcatraz_utility.gsc:
  443-449`: one expected player and not an online private match), threaded from
  `P/zm_prison.gsc:222`. Its order against `include_craftables` (gametype
  precache) is not established from the sources: the design reads the live
  `piecestub.is_shared` instead of assuming it (E2).
* **Capture consequence.** One player, several pieces: the save is a per-piece
  state letter, not a slot list; there is no owner to store.
* **Replay consequence.** A stock craft consumes every held shared piece of the
  craftable, and the open-table prompt lists every craftable whose pieces are
  all held. Hence the order rule **R0: replay all crafts first, one craftable
  at a time, then all holds**. Each piece is picked up at most once (guard: model
  and trigger defined, not held, not crafted), so a duplicate is impossible.

### B.5 Capture

#### B.5.1 Payload: the `craft` object of `prison.world` v1 (§9)

```json
"craft": { "pieces": "CCCCCCHCCCCCCCHHF", "tables": "21", "keydoors": 31 }
```

* `pieces`: 17 letters, fixed order = registration order: shield
  `dolly door clamp`, acid `case fuse blood`, key, plane `cloth engine
  fueltanks steering rigging`, fuel `fuel1..fuel5`. Alphabet: `F` floor, `H`
  held, `C` crafted, `N` not spawned (fuel only, all five or none).
* `tables`: 2 characters, shield then acid: index `0`-`2` of the live open
  table in ascending order of the rounded stub origin `(x, y, z)`, or `-`.
* `keydoors`: integer 0-31, bit `n-1` set when key door `n` is open.
* Nothing else: no floor position, no counter, no flag. Counters, flags,
  clientfields and models are rebuilt by the stock calls of §6.

#### B.5.2 Capture predicate (adapter capture, at the round boundary)

Capture returns `undefined` with `level.sq_error = "prison: <label>"` on the
first failing rule (adapter contract, `mod/_savequit_adapters.gsc:8-15`). The
boundary calls the capture synchronously before `start_of_round`
(`C/zombies/_zm.gsc:3435-3460`).

| # | Label | Rule (all GSC reads) |
|---|---|---|
| C1 | `refuse:prison-craft-unobservable` | `level.zombie_include_craftables` or `level.a_uts_craftables` missing; one of the 5 names missing; piece counts not 3/3/1/5/5; a piece name outside §5.1; a piecestub with `generated_instances` > 1 |
| C2 | `refuse:prison-craft-not-solo` | `level.is_forever_solo_game != 1` or `getplayers().size != 1` |
| C3 | `refuse:prison-craft-personal-piece` | `player.current_craftable_piece` defined, or a plane/fuel piecestub with `is_shared != 1` |
| C4 | `refuse:prison-craft-crafting` | any piece `crafting == 1`, or `player.craftableaudio` defined (hold in progress) |
| C5 | `refuse:prison-craft-incoherent:<craftable>` | a piece in none of F/H/C (limbo); shield or acid with 1-2 `C`; `CCC` without a matching open table (shield: a registry stub named `alcatraz_shield_zm` with `crafted`; acid: `blundergat_upgrade.origin` equal to an open-table origin); ledger `craftables_crafted[name]` disagreeing with the pieces; key `C`; keydoors without key `H`; steering H/C without door 5 |
| C6 | `refuse:prison-plane-away` | `flag("plane_is_away")`: boarded, in flight, on the bridge, or post-return reset pending (`sq.gsc:1186,1404`) |
| C7 | `refuse:prison-fuel-before-reset` | fuel stub spawned while `level.n_quest_iteration_count == 1`, or not spawned while it is ≥ 2 |
| C8 | `refuse:prison-final-quest` | `flag("final_quest_plane_built")` or any `final_quest_*` flag of `sq.gsc:73-80` set |

AL §4.1 C5 (final flight), C7 (trip in progress) and C8 (reward pending) apply
too and are not repeated here. Named at capture, not refused:
`prison:brutus-lock:<table>` for a locked stub (lock and unlock cost dropped,
same family as AL §5 `prison:brutus-lock:<perk>`).

### B.6 Replay

#### B.6.1 Readiness and restore refusals (read-only, before any mutation)

Readiness (poll ≤ 10 s, else V7): the sidequest setup has passed the nixie link
(`level.a_nixie_tube_solution.size > 0`, set after `sq_nixie.gsc:22-24`),
`level.is_master_key_west` defined (`sq.gsc:639`), and `a_uts_craftables`
holds the plane stub, the key stub, the two source stubs and three open tables.

| # | Label | Rule |
|---|---|---|
| V1 | `refuse:prison-craft-bad-shape` | strict parse fails (§5.1 alphabet and lengths; shield/acid ∈ {`F`/`H` mixes, `CCC`}; table `-` iff not `CCC`; two tables distinct; keydoors 0-31; the C5 implications; fuel `NNNNN` iff the perk part's iteration is 1; iteration ≥ 2 implies plane `CCCCC`) |
| V2 | `refuse:prison-craft-live-not-fresh` | a live piece already held/crafted, a live stub crafted, an open table already transferred, a key door already open, or the fuel stub already spawned |
| V3 | `refuse:prison-craft-registry-mismatch` | live registry fails C1, or not exactly 3 open tables |
| V4 | `refuse:prison-craft-not-solo` | live C2/C3 |
| V5 | `refuse:prison-craft-entry-unresolved:<fn>` | a `getfunction` of §6.2 undefined (lookups only after `mapname == zm_prison`) |
| V6 | `refuse:prison-craft-callback-unknown:<craftable>.<piece>` | a piece's `onpickup`/`oncrafted`, or a stub's `onfullycrafted`, differs (`!=`) from the `getfunction` of the §2.1 name |
| V7 | `refuse:prison-craft-world-not-ready` | readiness timed out |

#### B.6.2 Stock functions used (resolved by `getfunction`, never hand-written state)

`maps/mp/zombies/_zm_craftables`: `player_take_piece`, `player_craft`,
`open_craftablestub_update_prompt`, `craftablestub_remove`;
`maps/mp/zm_alcatraz_sq`: `open_custom_door_master_key`. `_zm_craftables` is
not in the common zone (absent from `C/zombies/`), so a qualified reference
from `sq_maps` is not allowed (same rule as TranZit,
`_savequit_buildables_replay.gsc:16-17`). `_zm_unitrigger::unregister_unitrigger`
and `run_visibility_function_for_all_triggers` are common and called directly.
Stub-held pointers (`stub.craftablestub.onfullycrafted`,
`stub.custom_craftablestub_update_prompt`) are called through the stub after V6.

#### B.6.3 Order (world phase; one transaction)

0. **Guards on**: save and set `level.zm_disable_recording_stats = 1` (gates
   `add_map_craftable_stat` `_zm_craftables.gsc:2821`, `increment_client_stat`
   and `increment_player_stat` `C/zombies/_zm_stats.gsc:529-551`); save and set
   `player.dontspeak = 1` (`create_and_play_dialog` returns early,
   `C/zombies/_zm_audio.gsc:479-480`). Mark `rt.restore_irreversible`.
1. **Key** if `H`: `player_take_piece(key)`; readback `in_shared_inventory`,
   flag `key_found`.
2. **Key doors** 1→5 for each set bit, mirroring `sq.gsc:516-531`:
   `stub.master_key_door_opened = 1`, `run_visibility_function_for_all_triggers`,
   `level thread open_custom_door_master_key(n, undefined)` (the player argument
   is guarded at `:549,569,582,600`), `unregister_unitrigger(stub)`; readback
   `getent("masterkey_lock_"+n)` undefined within 1 s; door 4 also flags
   `docks_inner_gate_unlocked` and `docks_inner_gate_open`. Door 5 runs before
   step 3/4 so the steering model is raised and visible before its pickup.
3. **Crafts**, one craftable at a time (R0):
   * shield, then acid, if `CCC`: pick up the three pieces; on the saved open
     table stub `T` call `T [[T.custom_craftablestub_update_prompt]](player)`
     (Mob wraps the stock prompt, `craftables.gsc:262-266`); require
     `T.n_open_craftable_choice == 0` and exactly one available craftable;
     `player player_craft(T.craftablespawn)`; then, **in the same execution
     slice with no wait** (the acid kit's `blundergat_upgrade_station` resumes
     on `packasplat_crafted` and reads `m_upgrade_machine`,
     `zm_alcatraz_utility.gsc:168-173`), mirror the post-loop of
     `craftable_place_think` (`_zm_craftables.gsc:2033-2051`): call
     `onfullycrafted` if defined; persistent 0 and true → `craftablestub_remove`
     + `unregister_unitrigger`. Shield: nothing (persistent 1 is served by the
     stock trigger thread on its next spawn).
   * plane, if any `C`: pick up exactly the `C` pieces, `player_craft(plane
     stub's craftablespawn)`; if `CCCCC`, call `onfullycrafted_plane` once
     (returns false: the stub stays registered, as in stock).
4. **Holds**: pick up every `H` piece of shield, acid and plane.
5. **Fuel**: v1 projection, §8.
6. **Guards off**: restore both saved values exactly (including undefined).
7. **Readback** (terminal on mismatch, `T1 restore: prison craft readback
   <detail>`): every piece's F/H/C equals the save; `craftables_crafted` per
   name; shield table stub `equipname` and `persistent == 1`; acid
   `blundergat_upgrade.origin` equals the saved table origin and
   `m_upgrade_machine` defined; plane `quest_state1..5` = 2/3/4 per piece via
   `codegetworldclientfield`; `n_plane_pieces_found` and
   `plane_pieces_picked_up` = number of H + C plane pieces; stats and
   `dontspeak` restored.

Precedence with the rest of the Mob restore: after AL §5 (iteration write,
perk boxes) and the generic doors; **before** the position replay (key doors
change reachability; the prison adapter keeps `retain_position`, AL §6); before
AL R-G (the ghost re-entry saves and strips the loadout, so pickups must run on
the living player). A held shield in `equipment` is removed from
`plan.equipment` and granted after step 3 through the stock table grant
(`equipment_buy`, `giveweapon`, `setweaponammoclip 1`, `onbuyweapon_riotshield`:
`_zm_craftables.gsc:2188-2197`, `C/zombies/_zm_equipment.gsc:836-851`), instead
of the generic `giveweapon` (`mod/_savequit_restore.gsc:495-505`), which skips
the shield health init. A shield in `equipment` without shield `CCC` is V1.

#### B.6.4 Named omissions (the load continues)

`prison-craft:floor-spawn-rerolled` (shield/acid floor pieces re-randomized),
`prison-craft:reveal-not-replayed:<cloth|rigging|key>` (a revealed but unpicked
piece is hidden again), `prison-craft:dryer-rerun-hazard` (cloth H/C: re-running
the dryer ends in a stale-model script error at `sq.gsc:795-797`, E3),
`prison-craft:key-pulley-not-replayed` (pulley armed, guarded consumer; the
pickup also plays the pulley-up client anim), `prison-craft:shield-damage-reset`
(`shielddamagetaken` not replayed), `prison-craft:planted-shield` (owned by the
`deployed` row, research/buildables.md §B.3),
`prison-craft:story-vo-may-play` (map story VO outside `create_and_play_dialog`,
e.g. `escape_flight_vo`), `prison-craft:fuel-cycle-projected` (§8),
`prison:brutus-lock:<table>`.

### B.7 Link with local power, the trip reward and the afterlife

* No craftable needs power: no prompt or think in `_zm_craftables.gsc` reads
  `power_on` or a shockbox. The perk shockboxes, `level.n_quest_iteration_count`
  and the trip-2 unlock (`sq.gsc:1345-1357`, `classic.gsc:275-285`) are owned
  by AL §5 and live in the `perk` part of the same `prison.world` payload. The
  craft part **reads** that iteration for V1/C7 and never stores a copy.
* The replay never boards, never sets `plane_trip_to_nml_successful`, never
  notifies `unlock_all_perk_machines` and never writes the iteration: a reward
  cannot be granted twice through a craft replay (tests T13).
* Afterlife: shared pieces stay in the level inventory through a ghost phase
  (no drop path for shared pieces, `_zm_craftables.gsc:315-342` handles only
  `current_craftable_piece`). A ghost save keeps the same `craft` object; the
  held shield is projected from `loadout.equipment` by AL §4.4. Order: craft
  replay and shield grant before AL R-G (§6.3).

### B.8 The plane and its fuel

| Phase | World | v1 replay |
|---|---|---|
| P1: iteration 1, plane not away | plane pieces F/H/C; fuel `NNNNN`; `n_plane_fuel_count` 5 (init) | exact: §6.3. `CCCCC` notifies `plane_crafted`, so the stock `plane_fly_trigger_thread` (`sq.gsc:1152-1154`) moves the Brutus lock state build→fly and turns the fly trigger on |
| away | boarded … reset pending | capture refusal C6 (and AL C7/C8) |
| P2: iteration ≥ 2, plane not away | plane `CCCCC`; fuel stub spawned at the first reset; fuel F/H/C; count = crafted cans | **projection**: replay plane `CCCCC` as P1; fuel not replayed; the fresh world's count stays 5 and its fly trigger is on: the player resumes with the plane ready (up to five cans given). Named `prison-craft:fuel-cycle-projected` |

Why the projection is consistent: in a fresh world `track_quest_status_thread`
waits at its loop top for a passenger (`sq.gsc:1319-1320`); after the next
flight it runs the stock bestow (iteration n → n+1), `prep_for_new_quest` and
the fuel cycle (`:1325-1341`) exactly as in the original run.

**Faithful P2 (v2, not in v1).** Before step 4: call stock
`prep_for_new_quest` (threaded; it blocks on a story conversation, `sq.gsc:1403`),
poll until the fuel stub and its five pieces exist, set
`level.n_plane_fuel_count = 0` (the value `plane_flight_thread` wrote,
`:1497`), replay fuel crafts then holds as in §6.3, call
`onfullycrafted_refueled` once if `CCCCC`, and start a one-shot helper that
mirrors `sq.gsc:1338-1341` (wait `refuelable_plane_crafted`, transfer
fuel→fly, fly trigger on), because the stock thread that owns those lines is
parked at its loop top in a fresh world. Costs: one more `getfunction`, a VO
of unknown length inside the round gate, one mirrored stock segment.

### B.9 Schema decision

#### B.9.1 One Mob model in the existing envelope

* **No new schema version.** The `power` row (`map_state`,
  `mod/_savequit_schema.gsc:40`, codec `mod/_savequit_codec.gsc:132-140`) holds
  one `{model, version, data}`: Mob cannot carry AL's `prison.perk_shockbox`
  and a second craft model at once. Decision: **`prison.world` v1** =
  `{"perk": <AL §5 data, unchanged>, "craft": <§5.1>}`, exactly two keys. This
  renames AL §5's model and changes nothing else in AL (its `afterlife` row and
  v9 stay as designed). Precedent: `highrise.world` and `tomb.world` (branch
  `wt/t_f1614089`, tomb.md §C.6).
* Fingerprint: the `power` row text is unchanged, so no fingerprint changes.
* Compatibility: v6-v8 Mob saves carry `generic.switch` (or `{}`) and no craft
  part: a five-piece run and an empty run are indistinguishable, so the Mob
  adapter refuses their restore, `refuse:prison-save-predates-craftables`
  (same reasoning as tomb R11). A pre-prison build reading `prison.world` names
  `power-unrecognized:prison.world` (`mod/_savequit_power.gsc:47-55`) and loads
  without Mob state, as the generic path does today.

#### B.9.2 Measured cost (offline, `research/evidence/prison-craftables/measure.py`, 2048-byte bank = 8 × 256)

| Payload part | Bytes |
|---|---:|
| `craft` object (§5.1) | 58 |
| `prison.world` with AL's verbose perk data | 233 |
| AL's `prison.perk_shockbox` alone | 165 |
| **this design over AL** | **+68** |

Whole save, synthetic late Mob solo (round 38, 3 upgraded weapons, 5 perks,
shield, full offhand, AL `afterlife` row "alive"):

| Doors open (of 19) | v8 today | + AL (shockbox, alive) | + this design (alive) | + this design (ghost) |
|---:|---:|---:|---:|---:|
| 0 | 1358 | 1549 | 1617 | 1711 |
| 10 | 1844 | 2035 | 2103 | 2197 |
| 14 | 2024 | 2215 | 2283 | 2377 |
| 19 | **2240** | 2431 | 2499 | 2593 |

Mob door ids are long (`activate_basement_building@-27500_693700_11200`, 49
characters max): 19 doors = 894 bytes. **A late Mob save does not fit today**
(over 2048 from about 15 doors), as perf-audit.md §5.3 found for late TranZit;
the store refuses it ("payload exceeds fixed bank capacity",
`mod/_savequit_store.gsc:327`). The Mob designs add 191 (AL) + 68 (this) bytes.
Acceptance of Mob therefore depends on BACKLOG P8 (capacity x2, store v2), not
on this design. A further 16 bytes could be saved by AL storing its five boxes
as a string (`"boxes":"11111"`, measured 151 vs 233 for the whole model): a
suggestion to AL's owner, not decided here.

#### B.9.3 Code layout (for the code card)

`mod/_savequit_prison_craft.gsc` (capture C1-C8, validate V1-V7, replay §6.3),
`mod/_savequit_prison_craft_format.gsc` (the one declaration of §5.1, builder
and strict parser), the `prison.world` envelope builder shared with AL's
`_savequit_prison_machines.gsc`; registry row and bundle as in AL §7. Every
stock Mob function goes through `getfunction` after the map check.

### B.10 Tests that must bite (offline, `tools/lib/prison_craft_tests.py`)

Fixture: `tools/lib/prison_craft_stock_fixture.js`, instrumenting the extracted
`_zm_craftables.gsc` and `zm_alcatraz_craftables.gsc` bodies like the turbine
fixture. Each test names the mutation that turns it red.

| Test | Guard | Red when |
|---|---|---|
| T1 `craft_format_roundtrip` | §5.1 single declaration | any valid state does not round-trip byte-identical |
| T2 `craft_format_rejects` (V1) | strict parser | wrong length/alphabet, `CHC` shield, table without `CCC`, equal tables, keydoors 32, keydoors without key, steering without door 5, fuel `NNHNN`, iteration 2 with plane `CCCHC` is accepted |
| T3 `capture_refuses_unobservable` (C1) | C1 | a missing name or a 4-piece shield yields a payload |
| T4 `capture_refuses_not_solo` (C2) | C2 | `is_forever_solo_game = 0` yields a payload |
| T5 `capture_refuses_personal_piece` (C3) | C3 | `current_craftable_piece` set or plane `is_shared = 0` yields a payload |
| T6 `capture_refuses_crafting` (C4) | C4 | `crafting = 1` yields a payload |
| T7 `capture_refuses_incoherent` (C5) | C5 | each listed incoherence alone yields a payload |
| T8 `capture_refuses_plane_away` (C6) | C6 | `plane_is_away` yields a payload |
| T9 `capture_refuses_fuel_before_reset` (C7) and `capture_refuses_final_quest` (C8) | C7, C8 | either yields a payload |
| T10 `restore_refuses_live_not_fresh` (V2), `…_registry_mismatch` (V3), `…_not_solo` (V4), `…_entry_unresolved` (V5), `…_callback_unknown` (V6), `…_world_not_ready` (V7) | V2-V7 | the mock records any mutation before the refusal |
| T11 `replay_crafts_before_holds` | R0 | a held plane piece is crafted, or the open prompt sees two craftables |
| T12 `replay_no_wait_between_craft_and_onfullycrafted` | §6.3 step 3 | a `wait` is inserted: the instrumented `blundergat_upgrade_station` reads an undefined machine |
| T13 `replay_never_grants_trip_reward` | §7 | iteration written, `unlock_all_perk_machines` notified or `plane_trip_to_nml_successful` set by the craft code |
| T14 `replay_door5_before_steering` | step 2 | steering picked up before door 5: the stock moveto hits an undefined model |
| T15 `replay_each_piece_picked_once` | duplicates | a second `player_take_piece` on one piece |
| T16 `replay_stats_and_voice_gated_and_restored` | step 0/6 | a stat call passes, or either value is not restored (including undefined) |
| T17 `replay_readback_terminal` | step 7 | a flipped piece state ends in a soft failure instead of `terminal_failure` |
| T18 `shield_grant_uses_stock_path_once` | §6.3 | `alcatraz_shield_zm` granted by generic `giveweapon`, or granted twice |
| T19 `p2_projection_names_fuel_and_keeps_count` | §8 | fuel replayed, count written, or omission unnamed |
| T20 `legacy_mob_save_refused` | §9.1 | a v6-v8 Mob fixture reaches mutation |
| T21 `prison_world_two_keys_and_v8_fingerprint` | §9.1 | a third key is accepted or the `power` row text changes |
| T22 `no_getfunction_off_mob` | V5 | a Mob lookup is reachable with another `mapname` |
| T23 `late_mob_payload_size_reported` | §9.2 | the 19-door fixture is written instead of refused with the capacity error |

### B.11 Next three device experiments (no write until a run card plans them)

1. **E1, getfunction on Mob (Android, then PC)**: extend AL §10 experiment 1
   with the five names of §6.2 and `onpickup_common`,
   `onfullycrafted_packasplat`; result dvars read with
   `adb shell grep sq_gf /sdcard/Emu/pluto_t6_full_game/players/config_zm.cfg`.
   Expected: all 1. A 0 keeps V5 for that function.
2. **E2, forever-solo and sharing at runtime**: Mob solo, after
   `start_zombie_round_logic` write `level.is_forever_solo_game` and the plane
   cloth piecestub `is_shared` to lab dvars; pick up two plane pieces, write
   `in_shared_inventory` of both. Expected: `1`, `1`, `1 1`. Otherwise C2/C3
   refuse every Mob save and the solo design must be revisited.
3. **E3, stale dryer error**: Mob solo with cloth held by a lab-only call to
   `player_take_piece` before the dryer, then run the dryer; read
   `t6requiem_log.txt` for `server script error` lines at the end of the cycle
   and confirm the game continues. Expected: one or two errors, run continues
   (the guest survived 16 errors in RECON.md 2026-11-10). A crash turns the
   omission into a refusal of cloth H/C until the dryer end state is designed.

### B.12 Closed questions for elo

* **Q1.** After the first flight (P2): (a) projection, plane ready with a full
  tank, named (default); (b) refuse the load; (c) faithful P2 (§8, needs E1
  plus a VO-length measurement). (b) would also make AL §5's iteration ≥ 2
  path unreachable.
* **Q2.** Merge AL §5 into `prison.world` v1 (default), or keep
  `prison.perk_shockbox` and give craftables a new row (schema v10)?
* **Q3.** Key doors: replay them here (default, §6.3 step 2), or leave them in
  `refuse:prison-special-gate` and refuse steering H/C?

### B.13 Verified / Unverified

#### Verified (artifact cited)

Registration, sharing flags and `need_all_pieces` of the 5 craftables (§2.1);
spawn struct counts, open tables and hidden piece spawns (`E/`); every state
field and its writer (§2.2); open-table transfer and acid kit removal (§2.2);
all-or-nothing shield/acid craft and any-subset plane craft (§4); the four
stale piece-model consumers (§2.3); the key is never consumed; capture timing
before `start_of_round` (`C/_zm.gsc:3435-3460`); stats and VO gates (§6.3 step 0);
`_zm_craftables` absent from the common zone; the current module's assumptions
and per-map status (§3); the mod's `craftables` row never reads
`craftables_crafted`; generic `restore_equipment` uses `giveweapon` only; payload
sizes and the 2048-byte overflow of a late Mob save (offline contract, §9.2);
device `zm_prison*.ff` identical to PC and no Mob script override (adb,
2026-11-11); `getfunction` and `==` work on the guest (android-guest-gsc.md (part D)).

#### Unverified

* U1. Runtime order of `check_solo_status` against `include_craftables`; and
  that plane pieces are shared at runtime in solo on the port (E2).
* U2. `getfunction` for the Mob names on the guest and on PC (E1).
* U3. That a level notify resumes `blundergat_upgrade_station` only after the
  notifying thread yields: deduced from stock correctness (the stock
  `craftable_place_think` calls `onfullycrafted` after `player_craft` with no
  wait, `_zm_craftables.gsc:2026-2035`), not measured (T12 guards the order).
* U4. Effect of the stale dryer error on the guest (E3).
* U5. `codegetworldclientfield` returns the `quest_state*` values written by
  the map (builtin present per AL §3; values not read on the device).
* U6. Open-table stub origins are identical across loads (computed from mapents
  and `script_angles`, `_zm_craftables.gsc:1130-1139`; not read at runtime).
* U7. That the projected P2 world behaves as the stock first cycle after the
  next flight (read from `sq.gsc:1315-1405`, not played).
* U8. Whether the planted shield and held shield damage can be replayed with
  stock calls (not designed).

## Part C: Mob of the Dead: quest, special gates, flight and transport at the inter-round boundary


Owner: coder, task t_ec683509, 2026-11-16.
Static work only (decompiled stock sources), plus
the offline harness of this repo. No game launch, no write to the game, the
prefix or a device.

This document turns the half of [stock-maps.md](stock-maps.md#part-b-stock-bo2-compatibility-beyond-green-run)
§Mob of the Dead that the Mob adapter still named
`map-private-state-unobserved:zm_prison` (rows "Wonder weapons / quests",
"Doors / debris" special gates, "Position / spawn" flight, "Round /
counters", "Transits") into: one state machine read from the sources (§2-§3),
one verdict per mechanic (§4), the part that is implemented (`prison.world`
v2 `quest`, §5), and what Mob still cannot save (§6). It does not repeat
[prison.md](prison.md#part-a-mob-of-the-dead-afterlife-state-refusal-in-the-ghost-phase-perk-power) (**AL**: ghost refusal, lives,
perk shockboxes, trip iteration) nor [prison.md](prison.md#part-b-mob-of-the-dead-capture-and-replay-of-the-craftables-pieces-shared-inventory-crafted-tables)
(**CR**: the 17 pieces, the plane build, the key and its five doors, the fuel
projection); it cites them.

### C.0 Executive summary

1. **Four mechanics are saved and replayed now** (`prison.world` v2, data key
   `quest`): the **generator overload** (warden fence), the **soul catchers**
   (Hell's Retriever wolves), the **gondola power**, and the **Brutus schedule
   and health scaling**. Each is a plain level value at the boundary, replayed
   through the stock reaction (shockbox damage, wolf poll) or written back
   (Brutus ints), then read back; refusals are decided before any mutation.
2. **The final flight is solo-impossible**: `final_flight_trigger` drops the
   trigger with fewer than two players (`P/zm_prison_sq_final.gsc:386-387`),
   and stage two only turns the trigger on with two players and Arlington
   (`:263-292`). In solo the final quest stops after the audio tour; AL's C5
   (`final_flight_activated`) can only be reached through the devgui
   (`P/zm_alcatraz_sq.gsc:290`).
3. **The plane trip is never saved**: every frame between boarding and the
   first boundary after the reset is covered by AL C7/C8, G and CR C6
   (`plane_is_away` is cleared only by `prep_for_new_quest` at the next
   `start_of_round`, `sq:1332,1404`).
4. **Not saved, named** (§6): docks gates, dryer cycle, nixie code, the
   Blundergat macguffins, spoon/spork, the Retriever/Redeemer upgrade, the
   final quest audio tour, the cells' doors, the gondola location (resumes at
   the roof), the Brutus box alarm odds.
5. **Next measurements** (§8): the three generator panels' `script_string` and
   model at round 1; the soul catcher struct order across two loads; the
   gondola roof power on the device, timed.

### C.1 Evidence and notation

`P/` = `artifacts/map-compatibility/source/zm_prison_patch/maps/mp/` (PC x86
decompile of the stock `zm_prison_patch` fast file, gsc-tool 1.6.2.364; the
Android port runs the same compiled scripts, CR §1 "Android parity").
`C/` = `patch_zm/maps/mp/` of the recovered common zone
(`.worktrees/t_8565ac16/artifacts/gsc-sources/source/patch_zm/maps/mp/`,
`_zm.gsc` sha256 `eecd7660…f0ce`, the file CR cites). All findings below are
from the PC decompile; none is measured on a device.

| Artifact | SHA-256 |
|---|---|
| `P/zm_alcatraz_sq.gsc` (2156 lines) | `0ca5459b7b09ab61a6f10ca8289710a43db14ff5f17291b9548cc86c37e541fb` |
| `P/zm_prison_sq_final.gsc` (994) | `220d87cee754fde56d37a2ddf0b32f2da01a64903de92ca2980ace23890f8451` |
| `P/zm_prison_sq_bg.gsc` (284) | `9c70194c94464499ac47f49ce6cdc0ce00512cec07ac477b2d853910d0f2ccd5` |
| `P/zm_prison_sq_fc.gsc` (160) | `9c78b3044d819faced3fb44f72a5d702663ed017d195a1feeca625af990aa13c` |
| `P/zm_prison_sq_wth.gsc` (112) | `68ddc1f22efdebb8f611c8af39a9e9f6e36f72e2f85ba35755b3d869dcb80967` |
| `P/zm_prison_spoon.gsc` (292) | `2e0e9b749ebc6aec3246ca9a3f9d15f5557db4c2755cc856de0756d3332af935` |
| `P/zm_alcatraz_weap_quest.gsc` (643) | `c0b96d2b319ce9f45c01d956b294aa97e00bc20182b62af64b4447480c1d4c6a` |
| `P/zm_alcatraz_travel.gsc` (901) | `75e5506e66651845247265cec75ee0f5d9a1b7ee2824c09ff219d239ef9a63eb` |
| `P/zm_alcatraz_sq_nixie.gsc` (560) | `94f4ae69d585a4d040ffbaf434c228393868e8042f355e9ba6d1ea3d9d829287` |
| `P/zm_alcatraz_classic.gsc` (304) | `e638e5c54d984f3133e4493edf464156c91f6a9acee43b44a8c0bf0679474a6a` |
| `P/zm_prison.gsc` (1249) | `c3a21139ad4aed9e041ba9ca5d7165026f65886cd9c6df90a7bb1fa3d8a07247` |
| `P/zombies/_zm_ai_brutus.gsc` (2731) | `83e312fb0c483a3a0bf757f5e177f23d7601b2deb4e1284f25e602fbe97d67cc` |
| `P/zombies/_zm_afterlife.gsc` (2150) | (AL §1) |
| `P/zombies/_zm_weap_tomahawk.gsc` (631) | (read, lines cited) |

**Where the boundary sits.** `round_think` increments `round_number`
(`C/zombies/_zm.gsc:3508`), notifies `between_round_over` (`:3528`), loops,
and notifies `start_of_round` (`:3460`). The mod captures between the two (CR
§5.2). Any stock thread that wakes on `between_round_over` has already run its
synchronous part; any thread parked on `start_of_round` has not.

### C.2 The sidequest state machine, as the source writes it

`start_alcatraz_sidequest` waits `start_zombie_round_logic`
(`P/zm_alcatraz_sq.gsc:89`), then initialises `n_quest_iteration_count = 1`,
`n_plane_fuel_count = 5`, `n_plane_pieces_found = 0`,
`final_flight_activated = 0`, `characters_in_nml = []` (`:93-99`), runs
`setup_key_doors`, `setup_puzzles` (key pulley, dryer, generator, nixie, docks
gate, `:617-624`), `setup_quest_triggers`, and threads the electric chairs,
the plane flight and `track_quest_status_thread` (`:102-130`).
`final_flight_setup` is only armed when `level.gamedifficulty != 0`
(`:107-108`); on easy, stage one, the Blundergat quest and the spoon clean
themselves up (`sq_final:27-31`, `sq_bg:13-17`, `spoon:15-19`).

```
           build plane (CR)          board (sq:1183)       chair (sq:1837)
 P1 ──────────────────────────► ready ───────► away ─────────► bridge ─────► reward
 iter=1, fuel N, fly trig off   fly on        plane_is_away    alive,        bestow:
 (sq:1152-1154)                 fuel==5       characters_in_nml in_nml,      iter+1
                                (sq:1162)     on_a_plane       brutus bridge (sq:1345)
                                                                              │
     ┌────────────────────── start_of_round ── prep_for_new_quest ◄─ ghost ───┘
     ▼                        (sq:1332)        (sq:1358-1405):    (sq:1940-1943)
 P2 iter≥2, fuel spawned F/H/C, fly off until refuelled (sq:1338-1341),
 plane_is_away cleared last (sq:1404) after a story VO (sq:1403)
     iter==4 → quest_completed_thrice (sq:1354-1355) → final quest stage one
```

#### C.2.1 The plane, its pieces and the workbench

All piece, table and fly-trigger state is CR's (§2.2 there): five shared
pieces in forever-solo (`P/zm_alcatraz_craftables.gsc:76-88`), the
`plane_craftable_trigger` stub, `waittill_crafted("plane")` then the Brutus
lock state build→fly and the fly trigger on (`sq:1152-1154`). Reveals:
cloth by the dryer (`sq:794-797`), steering by key door 5 (`sq:589-604`),
rigging on the nixie elevator (`sq_nixie:22-24`, dropped by the solved
puzzle `:428-450`). Implemented by CR; not changed here.

#### C.2.2 Fuel and "energy"

The source has no energy meter: the plane is gated by **one integer**,
`level.n_plane_fuel_count`, initialised to 5 (`sq:94`), required to be 5 by
the fly trigger (`sq:1162`), zeroed after each flight (`sq:1497`) and
incremented per fuel can crafted (CR §2.2, `craftables.gsc:694`). The cans
spawn only at `prep_for_new_quest` (`spawn_fuel_tanks`, `sq:1368-1370`).
"Power" on Mob is the shockboxes (AL §5); the plane uses none. Implemented by
CR as the P2 projection (`prison-craft:fuel-cycle-projected`).

#### C.2.3 The Warden's key, its doors and the cells

* **Key**: piece `quest_key1`, hidden until the pulley box is shocked in
  afterlife (`sq:656-712`, `key_pulley`), side chosen at random
  (`level.is_master_key_west`, `sq:639`); never consumed (CR §2.2).
* **Key doors 1-5**: unitrigger stubs with `master_key_door_opened`
  (`sq:472-532`), opened by `open_custom_door_master_key` (`sq:534-606`).
  **Door 2 is invisible until the generator challenge completes**
  (`key_door_trigger_visibility`, `sq:492`). Replayed by CR (keydoors bits).
* **Generator challenge** (the "warden fence"): three panels
  `generator_panel_1..3`, each with `afterlife_interact_object_think`
  (`sq:1000`), waiting `generator_panel_<n>_afterlife` (`sq:1002`), then
  `n_generator_panels_active++` and model `p6_zm_al_power_station_panels_03`
  (`sq:1007-1008`); the main thread polls every 0.1 s and sets
  `generator_challenge_completed` at 3 (`sq:969-977`), then deletes the fence
  hurt trigger `warden_fence_damage` and sets clientfield `warden_fence_down`
  (`sq:984-987`).
* **Cells**: the intro cell and cells 1-2 are shockbox doors
  (`classic:222-256`): a level notify opens the door (`movex`, `opened = 1`);
  the intro cell also waits `intro_powerup_restored` and then drops an
  infinite powerup (`classic:231-233`). AL names these ids in `others`.
* **Afterlife doors**: three `zombie_door` with `script_noteworthy
  afterlife_door` whose box only reacts to a **player** with lightning hands
  (`P/zm_prison.gsc:1073-1135`, test at `:1117`, no `attacker == level` branch, unlike
  `afterlife_interact_object_think`); the generic door replay opens the door
  but not its box (AL §7).

#### C.2.4 The bridge and the final flight

* **Bridge trip** (any difficulty): boarding sets `plane_is_away`,
  `characters_in_nml`, `on_a_plane`, links the player to the plane
  (`sq:1183-1211`); the flight thread drives the vehicle through four
  flags (`sq:1407-1498`); at the bridge `spawn_zombies` is cleared for ~15 s
  (`sq:1264-1287`); bridge Brutuses spawn per round while the bridge is
  occupied (`sq:1510-1553`); the electric chair sets
  `plane_trip_to_nml_successful` (`sq:1837`) and sends the player into
  afterlife (`sq:1940-1943`); the reward and the reset follow (§2 diagram).
  `player_death_watcher` re-adds anyone still on the bridge at each
  `start_of_round` (`sq:2102-2114`).
* **Final quest** (not easy): stage one waits `quest_completed_thrice`,
  `spoon_obtained` and `warden_blundergat_obtained` (`sq_final:34-36`), then
  the nixie codes 386-481-101-872 (`:54-65`) and the audio tour
  (`stage_two`, `:234-257`). The final flight trigger
  `plane_fly_afterlife_trigger` then turns on **only with more than one player
  and Arlington present** (`:263-292`), and the trigger handler itself
  refuses fewer than two players (`:384-387`). **In solo the final flight is
  unreachable**; the final battle code (`final_flight_player_thread`,
  `:422-470`) runs only from the devgui (`sq:277-298`).

#### C.2.5 Wonder-weapon quests

* **Soul catchers** (Hell's Retriever): three structs `wolf_position`, each
  `souls_received` 0..6, `is_eating`, `is_charged` (`weap_quest:31-56`). A
  kill in a wolf's volume feeds it: the first feed notifies
  `first_zombie_killed_in_zone` (the wolf appears, `:285-288`, `:103`), the
  soul counts after ~3 s of eating (`:310-314`). `soul_catcher_check` polls
  0.05 s and charges the wolf at 6 (`:366-381`); `soul_catchers_charged` polls
  1 s and sets the flag at 3 (`:398-411`), which opens the tomahawk room and
  spawns the pickup (`_zm_weap_tomahawk.gsc:448-481`). The pickup grants the
  tomahawk alive (`:520-548`); the **upgraded** one is taken in afterlife
  (`:492-517`).
* **Redeemer upgrade**: per player, 15 tomahawk kills, then a full round on
  the bridge at round ≥ 10 killing only with the tomahawk, then the hellhole,
  then the next `end_of_round` (`weap_quest:471-546`). All state is in
  `self.tomahawk_upgrade_kills`, an ent flag and a parked thread.
* **Blundergat macguffins** (not easy): wait `bouncing_tomahawk_zm_aquired`
  (`sq_bg:38`), spawn the skulls, each shot in afterlife and caught by a
  tomahawk (`:62-129`); all collected → reward pickup (`:161-231`), which sets
  `warden_blundergat_obtained` (`:261`).
* **Spoon / spork** (not easy): bridge visited and wolves charged
  (`spoon:105-108`), poster, zap in afterlife (`:142-153`), tomahawk catch
  (`:161-185`, `spoon_obtained`), tub, 50 Blundersplat kills in the showers
  (`:77-97`), two more tub uses (`:239-271`).
* **`sq_fc`** ("don't move" game over) and **`sq_wth`** (the face on the
  roof): cosmetic; `sq_fc` is invalidated by any input after `al_all_setup`
  (`sq_fc:21-44`), so it is already invalid at any round boundary.

#### C.2.6 Transport: the gondola

`init_alcatraz_zipline` (`travel:13-98`): gondola at the roof (`:24,28`),
unpowered; it waits either gondola shockbox (`:81`). The roof box opens the
roof doors in place (`:83-87`); the docks box **moves** the gondola to the
docks (`move_gondola(1)`, `:88-91`; 10 s ride `:403`, `location` flips after
the doors and 1 s, `:425-440`). Either way the opposite box is damaged by the
map with `attacker == level` (`:100-112`) and `gondola_initialized` is set
(`:94`), then the move/call triggers start (`:96-97`). After that a ride
costs 750 from the inside, a call costs 0 (`:209`, `:273`).

#### C.2.7 Brutus at a round boundary

* **Schedule**: `brutus_round_tracker` draws `next_brutus_round = round + 4..6`
  at map init (`_zm_ai_brutus.gsc:757-759`; `init` runs in the gametype init,
  `classic:45`, `brutus:118`); on each `between_round_over` it skips solo rounds
  below 9 (`:768-769`), defers if the whole team is on the bridge
  (`:772-776`), else waits 10-60 s and spawns (`:778-786`). Box alarms also
  spawn him (`:797-830`).
* **Scaling**: `brutus_health_increases` raises `brutus_round_count` once per
  round and sets health `1000 × count`, capped 5000 in solo (`:468-490`). A
  fresh world has 0 (`:76`).
* **Locks**: perk machines, tables, box and the plane ramp (`is_locked`,
  `:1364-1453`; the plane trigger state moves through
  `transfer_plane_trigger`, `:2701`); unlock costs 2000 (`:142-175`).
* **Gates on a boundary**: a live Brutus (`brutus_count > 0`, `:331,407,643`)
  is an AI no row carries; a round-start draw (`next ≤ round`) has already
  begun its 10-60 s wait at the capture (`:765-778` vs `_zm.gsc:3528,3460`).

#### C.2.8 Afterlife interaction, mechanic by mechanic

| Mechanic | Needs afterlife | Where |
|---|---|---|
| perk, gondola, laundry, tower, cell, docks boxes | yes (lightning hands) or `attacker == level` | `afterlife:1773-1781` |
| afterlife doors (3) | yes, player only | `zm_prison:1115-1135` |
| key pulley | yes | `sq:675` |
| generator panels | yes, or `attacker == level` | `sq:1000`, `afterlife:1773` |
| nixie clue digits | visible only to ghosts | `sq_nixie:46-48` |
| macguffin skulls | shot in afterlife | `sq_bg:74` |
| spoon zap | lightning hands | `spoon:147` |
| upgraded tomahawk pickup | yes | `_zm_weap_tomahawk:494` |
| bridge return | the chair makes the player a ghost | `sq:1940-1943` |
| final flight | every passenger becomes a ghost | `sq_final:432-441` |
| soul catchers, gondola ride, Brutus, fuel, plane build | no | — |

A ghost is never saved (AL G), so every "yes" above is a step that ends before
a savable boundary; its **result** is what the save must carry.

### C.3 Boundary observability, mechanic by mechanic

(Short form; the verdict is §4.)

* **Generator**: `n_generator_panels_active` 0-3 and the flag are plain level
  values; the only transient is the 0.1 s poll between the third panel and
  the flag (`sq:969-977`).
* **Soul catchers**: `souls_received` per struct is exact; transients are a
  wolf eating (`is_eating`, ~3+ s), a count of 6 not yet charged (0.05 s
  poll), the level counter or flag not yet caught up (1 s poll).
* **Gondola**: `gondola_initialized`, `gondola_in_motion`, `e_gondola.location`
  and `is_moving`; transients are a ride and the power-up door move (a box lit
  before the flag).
* **Brutus**: three level ints and `brutus_count`.
* **Docks gates**: flags `docks_outer_gate_open`, `docks_inner_gate_open`,
  `docks_gates_remain_open` (`sq:59-62,1083,1131`); replay is a **toggle**
  through the docks panel whose current direction depends on the flags and on
  `docks_gates_remain_open`, which the plane piece pickup sets (CR §2.2).
* **Dryer**: `dryer_stage` clientfield 1-3 and `dryer_cycle_active`
  (`sq:723,750,766,781,791`); the cycle is 30 s of forced zombie teleports
  (`sq:813-845`) with a stale-model consumer at its end (CR §2.3, E3).
* **Nixie**: `a_nixie_tube_solution` is re-randomised on every load
  (`sq_nixie:111-150`); solved state is `nixie_puzzle_completed` plus an
  elevator moved 768 units and a gate rotated (`sq_nixie:428-480`).
* **Macguffins / spoon / Redeemer**: per-entity and per-player fields, parked
  threads and ent flags (`sq_bg:39-56`, `spoon:28-31,246-249`,
  `weap_quest:477-546`).
* **Plane trip**: never at a boundary in a savable state (§0 item 3).

### C.4 Verdict: savable cleanly / not savable

| Mechanic | Observable at the boundary | Stock replay primitive | Readback that proves it | Verdict, name |
|---|---|---|---|---|
| Generator overload | yes: count + flag | `panel notify("damage", 1, level)` → stock panel and main threads (`afterlife:1773-1781`, `sq:1002-1012,969-977`) | count == saved, flag ⇔ 3 | **saved**: `quest.generator`; transient → `refuse:prison-quest-in-motion`; panel identity not kept → `prison-quest:generator-panel-order` |
| Soul catchers | yes: three counts | write `souls_received` + stock first-feed notify; stock polls charge and flag (`weap_quest:285-288,366-411`) | counts, `is_charged`, level counter, flag | **saved**: `quest.wolves`; eating/poll pending → `refuse:prison-quest-in-motion`; all charged → `prison-quest:tomahawk-pickup-again` |
| Gondola power | yes | roof box `notify("damage", 1, level)` (`travel:81-94`, the map's own call `:109`) | `gondola_initialized`, location roof | **saved**: `quest.gondola`; ride/power-up → `refuse:prison-quest-in-motion`; docks → `prison:gondola-docks-resumed-at-roof` |
| Brutus schedule + scaling | yes: three ints, live count | none exists: written back (precedent: AL's iteration) | the three ints | **saved**: `quest.brutus`; Brutus alive → `refuse:prison-brutus-alive`; draw for the saved round → `prison:brutus-round-deferred` |
| Plane build, key, key doors, fuel | yes | CR | CR | saved by CR (`prison.world.craft`) |
| Perk boxes, trip iteration | yes | AL | AL | saved by AL (`prison.world.perk`) |
| Plane trip / bridge | no state between boarding and the reset is savable | — | — | refused: AL C7/C8, G, CR C6 |
| Final flight | unreachable in solo (`sq_final:384-387`) | — | — | refused if ever reached: AL C5 `refuse:prison-final-flight` |
| Final quest stage one/two | flags + parked threads + nixie codes | none (the nixie input is re-generated per load) | — | **not saved**: `refuse:prison-quest:quest_completed_thrice` (AL, at iteration ≥ 4) |
| Docks gates | yes (flags) | docks panel damage is a toggle whose direction depends on CR's plane pickups | flags | **not saved**: named via AL `prison:shockbox-unreplayed:cable_puzzle_gate_afterlife` when lit; `map-private-state-unobserved` otherwise |
| Dryer cycle / cloth reveal | yes | re-running the dryer hits a stale model (CR E3) | — | not saved: CR `prison-craft:reveal-not-replayed:cloth`, `prison-craft:dryer-rerun-hazard` |
| Nixie / rigging reveal | flags | none (solution re-randomised) | — | not saved: CR `prison-craft:reveal-not-replayed:rigging` |
| Cells (intro, 1, 2) | box model, `door.opened` | box damage would work (`classic:236-256`) | `opened` | **not saved**: a fresh world re-drops the three cell powerups at load (`classic:70,167-185`) behind the closed doors (grab check `classic:187-219`); replaying a door would hand the saved run a free re-grab of a powerup it may have taken. Kept behind the stock gate → AL `prison:shockbox-unreplayed:<cell>` |
| Afterlife doors' boxes | box model | none: player-only damage (`zm_prison:1117`) | — | not saved: AL §7 |
| Tomahawk held | weapon | map-owned offhand | — | not granted: offhand named omission; the room reopens with the wolves (`prison-quest:tomahawk-pickup-again`) |
| Redeemer progress | per-player fields + parked thread | none | — | not saved: `map-private-state-unobserved:zm_prison` |
| Blundergat macguffins | spawned models after a level notify | none | — | not saved: `map-private-state-unobserved:zm_prison` |
| Spoon / spork progress | flags + player fields + threads | none | — | not saved; the melee weapon itself is the core's `melee` row |
| Brutus locks | `is_locked` per stub | none | — | perk locks named: AL `prison:brutus-lock:<perk>`; the table lock is still not emitted (mod/README.md "Named omission deferred", SPEC §5.5 "Deferred") |
| Brutus box-alarm odds | two level ints (`brutus.gsc:802-827`) | — | — | not saved (minor, not named) |
| `sq_fc`, `sq_wth` | — | — | — | cosmetic, not saved |

### C.5 Implementation (prison.world v2, `quest`)

#### C.5.1 Format

`mod/_savequit_prison_format.gsc` (builder `build_quest`, strict parser
`parse_quest`), carried by `mod/_savequit_prison_world.gsc` v2:

```json
"power": { "model": "prison.world", "version": 2,
  "data": { "perk": {…AL…}, "craft": {…CR…},
            "quest": { "generator": 0, "wolves": "000", "gondola": 0,
                       "brutus": [0, 0, 5] } } }
```

* `generator` 0-3; `wolves` three digits 0-6 in `level.soul_catchers` order;
  `gondola` 0 unpowered, 1 roof, 2 docks; `brutus` `[round_count,
  last_spawn_round, next_round]` with `count == 0 ⇔ last == 0`,
  `last ≤ saved round`, `next ≥ 1`.
* Version rule: the shape changed, so the version is 2. v1 `{perk, craft}`
  and the pre-merge v1 `{craft}` stay readable; a v1 world resumes without
  the part and names `prison-quest:save-predates-quest`. Version 3, 0 or a
  string is `craft-bad-shape:prison.world version`; v2 without `quest` is
  `… data keys`. The `power` row text is unchanged (no fingerprint change).
* Size: the part adds 67 bytes (`"quest":{"generator":0,"wolves":"000","gondola":0,"brutus":[0,0,5]}`,
  measured with `wc -c`) to the `power` envelope.

#### C.5.2 Capture (after AL C5, C7, C8, C10; before the generic rows)

| Name | Rule |
|---|---|
| `refuse:prison-quest-unobservable` | generator count/flag/panels, wolf set (≠ 3) or fields, wolf counter/flag, gondola location/flags/boxes, Brutus tracker or ints unreadable |
| `refuse:prison-brutus-alive` | `level.brutus_count > 0` |
| `refuse:prison-quest-in-motion` | generator flag ≠ (count == 3); a wolf eating, a count of 6 uncharged, the counter or flag behind; gondola riding, `is_moving`, or a gondola box lit before `gondola_initialized` |

#### C.5.3 Restore

Planning (read-only, `plan_world` after the craft plan):
`refuse:prison-quest-bad-shape` (strict parser) and
`refuse:prison-quest-live-not-fresh` (live generator, wolves, gondola or
Brutus already moved, or the Brutus tracker not running). Named omissions:
`prison-quest:save-predates-quest`, `prison-quest:generator-panel-order`
(1-2 panels: the first n panels are lit), `prison-quest:tomahawk-pickup-again`,
`prison:gondola-docks-resumed-at-roof`, `prison:brutus-round-deferred`. On a
v2 world the machines planner stops naming the two gondola boxes (the quest
part owns them); on v1 it still names them.

Replay (Mob power slot, after the perk boxes and the craftables, irreversible):
generator panels 1..n (0.1 s apart, +0.2 s for the flag), wolves (count +
notify, 0.1 s for the charge, +1.1 s for the level flag), gondola (roof box,
≤ 3 s for the flag), Brutus (three writes). Any readback mismatch is terminal
`restore: prison quest readback (<detail>)`. Files:
`_savequit_prison_quest.gsc` (part, generator, wolves, order),
`_savequit_prison_transport.gsc` (gondola), `_savequit_prison_brutus.gsc`
(Brutus), all bundled in `sq_maps`. No qualified `maps\mp\zm_prison_*` call,
no `getfunction`.

### C.6 What Mob still does not save, and why

1. **Docks gates**: the panel is a toggle (`sq:1053-1093`) whose effect
   depends on `docks_gates_remain_open`, which CR's plane-piece replay can
   set; replaying it needs the toggle order proven against CR's order.
2. **Final quest** (nixie codes, audio tour): the nixie input is regenerated
   per load and the stage threads are parked on level notifies; the final
   flight itself is solo-unreachable.
3. **Blundergat macguffins, spoon/spork, Redeemer**: per-entity models and
   per-player threads with no stock re-entry point; the tomahawk itself is a
   map-owned offhand.
4. **Cells and the intro cell**: replayable by box damage, but a fresh world
   re-drops their powerups at load (`classic:70,167-185`); opening the doors
   would hand back a powerup the run may already have taken.
5. **Gondola at the docks**: resumes at the roof (the docks box would cost an
   11 s ride inside the restore).
6. **Brutus box-alarm odds and locks**: the odds are minor; the perk locks
   are named, the table lock is still not emitted (SPEC §5.5 "Deferred").

### C.7 Tests (offline, `tools/lib/prison_quest_tests.py`)

Fixture: `prisonQuestWorld` in `tools/lib/gsc_offline.js` (the panels and
their stock threads, the three wolves and their polls, the gondola and its
boxes, the Brutus ints; each with a `stuck` knob that drops the stock
reaction). 34 tests: one round-trip per field (format and live capture →
restore), one refusal per rule (format rules, each capture name, each restore
name, each readback as terminal), v1 compatibility, and six mutants that must
change the outcome (a save written, a mutation reached, a soft resume).

### C.8 Next three experiments (runnable, no write until a run card plans them)

1. **E-Q1 generator panels on the device** (Android, then PC): a lab script
   at round 1 logs, for `generator_panel_1..3`, `script_string`, `script_int`
   and `model`, and `level.afterlife_interact_dist`; then
   `panel notify("damage", 1, level)` on panel 1 and logs
   `n_generator_panels_active` after 0.2 s. Expected:
   `generator_panel_<n>_afterlife`, a model other than `…_03`, count 1. A
   different `script_string` keeps the readback terminal (the plan should then
   refuse instead: add it to `live_error`).
2. **E-Q2 soul catcher order and replay**: load Mob twice, log
   `level.soul_catchers[i].script_noteworthy` for i = 0..2; on the second load
   set `souls_received = 6` on wolf 0 and notify `first_zombie_killed_in_zone`,
   then log `is_charged`, `level.soul_catchers_charged` after 0.2 s and the
   wolf clientfield sequence. Expected: same order both loads, charged, the
   intro then outro clientfields (`weap_quest:119-147`).
3. **E-Q3 gondola roof power, timed**: in a fresh Mob world call the roof box
   with `notify("damage", 1, level)` and log the time to
   `gondola_initialized`, both box models and whether the call triggers show
   their hint. Expected: ≤ 1.5 s, both boxes `_on`, call trigger usable.

### Verified (artifact cited)

The state machine of §2 and every line cited there; the solo impossibility
of the final flight (`sq_final:263-292,384-387`); the boundary position
between `between_round_over` and `start_of_round` (`C/_zm.gsc:3508-3528,3460`);
the offline behaviour of §5 (`python3 tools/test_roundtrip`, 1096 tests OK of which 34 quest tests
plus the updated prison and craft suites, and `bash tools/build_mod.sh
--compile-gsc`, both green on this branch).

### Unverified

* U1. The generator panels' `script_string` is `generator_panel_<n>_afterlife`
  and their initial model is not `…_03` (inferred from `sq:1001-1008` and the
  hint branch `afterlife:1751`; mapents not re-read here) → E-Q1.
* U2. `level.soul_catchers` keeps the same order across loads (it is a
  `getstructarray` of the same BSP, `weap_quest:31-37`) → E-Q2.
* U3. A struct receives `notify` and wakes its waiter as an entity would
  (the stock waits on the struct, `weap_quest:103`) → E-Q2.
* U4. The roof power completes in about 1 s on the device (door moves of
  0.5 s, `travel:532-552`) → E-Q3.
* U5. Whether the player's original grab of a cell powerup is observable at
  the boundary (the powerups are infinite drops, `classic:258-268`; their
  pickup was not traced), which a future cell replay would need.
* U6. A Brutus that survives the round end keeps `brutus_count > 0` at the
  boundary (`:331,407,643` read; whether the round can end with him alive is
  not traced) — the refusal is safe either way.
* U7. Whether the core's start-of-round path ever notifies
  `between_round_over` before the resumed round (if it did, a deferred Brutus
  draw would spawn in the resumed round, and `prison:brutus-round-deferred`
  would be pessimistic).
