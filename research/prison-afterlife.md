# Mob of the Dead: capture and replay of the afterlife state

Owner: researcher, task t_2f692f41, 2026-11-11. Static work only: extracted
sources, mapents and weapon files re-extracted into the scratch dir, read-only
`adb shell sha256sum` / `adb pull` of one loose script. No game launch, no
write to the game, prefix or device, no `mod/` change.

This document supersedes nothing. It turns two refusals of
[map-compatibility.md](map-compatibility.md) §Mob of the Dead
(`refuse:prison-afterlife-state`, and the perk-machine half of
`refuse:prison-afterlife-power` / `refuse:prison-machine-power`) into a design.
The other Mob refusals of that section (craftables, quest, special gate,
flight, transport) are untouched: **this design alone does not make Mob fully
resumable.**

## 0. Executive summary (five lines)

1. Afterlife is a script state machine with **3 states** (ALIVE, GHOST,
   REVIVED) and 3 transients; ALIVE, REVIVED (as ALIVE) and GHOST (idle or
   being revived) are **capturable: 4 situations, replayed as 2 states**.
2. **15 refusals**: 9 at capture (no save written), 6 at restore (before any
   mutation); 2 terminal failures after the irreversible re-entry; 9 named
   omissions that let the load continue.
3. **A live bug today**: the generic capture already runs on Mob and, during a
   ghost phase, writes `points=0`, `weapons=[lightning_hands_zm]`, `perks=[]`
   (§2.3). Guard C1-C9 is the first thing to ship, before any replay.
4. Mob perk machines are 5 per-perk shockboxes, not a switch; the trip reward
   lights all 5 at iteration 2. Capture the 5 box states plus
   `level.n_quest_iteration_count`; replay through the stock `notify("damage",
   1, level)` path and write the counter back, so no trip is replayed.
5. **Schema cost**: one new row `afterlife` (`optional_afterlife`, null off
   Mob), one codec type, one `power` model `prison.perk_shockbox` v1 (no
   fingerprint change), `version()` +1 (v9 if v8 `emulated_perks` lands first).
   Lives stay in the existing `solo_lives` row, which already holds them on Mob.

## 1. Evidence and notation

`P/` = `artifacts/map-compatibility/source/zm_prison_patch/maps/mp/` (PC x86
decompiled stock patch, as in map-compatibility.md). `C/` =
`artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/` (common zone).
`E/` = `zm_prison.d3dbsp.ents` re-extracted with OAT Unlinker from
`zone/all/zm_prison.ff`.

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
byte-identical to the PC files (stock-maps.md table). The port therefore runs
the same compiled Mob scripts; the only loose third-party script in
`scripts/zm/` is `reviveIconFIX.gsc`, whose strings show it reacts to
`entering_last_stand`, which the afterlife path never notifies.

Related documents, by section. [invulnerability-paths.md](invulnerability-paths.md)
§3 (`zm_prison` row: void on `afterlife`, `afterlife_revived`, `on_a_plane`)
and §4 E3/E4 give the same field brackets used here; this design does not
change the mention rule. [gate-release-stock-yield.md](gate-release-stock-yield.md)
§2.2 owns the window predicate. `notes/BACKLOG.md` §"Open, not blocking"
(per-map latches, `afterlife`/`on_a_plane`) and §"Deferred by the capture task"
(map-owned state needs a per-map adapter) are the entries this design answers
for the afterlife; the Mob tomahawk stays in §"TranZit bridge follow-up"
(map-owned tacticals).

Terms. *Capture refusal*: no save is written, `level.sq_error` names it.
*Restore refusal*: `validate()` returns 0 before any mutation. *Terminal*: after
the irreversible step, `terminal_failure` (`mod/_savequit_adapters.gsc`).
*Named omission*: the load continues, the name goes to `report.unsupported`.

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

Every read below is a plain GSC field or a builtin; line numbers are
`P/zombies/_zm_afterlife.gsc` unless prefixed.

### 2.2 Where each piece is written and read

| Piece | Written | Read | ALIVE | GHOST | REVIVED |
|---|---|---|---|---|---|
| `player.lives` (afterlives left) | init 3 solo / 1 (:190-195), `afterlife_remove` -1 or 0 (:203-215), `afterlife_add` +1 to cap (:217-235), refill on `end_of_round`+2 s (:249-262) | damage cb (:349), kill point (:1681), hint (:1653), `zm_alcatraz_amb.gsc:560,588`, **mod** `capture.gsc:36` / `restore.gsc:485` | n | n (already decremented) | n |
| HUD `player_lives` clientfield (toplayer, 2 bits) | same sites (:195,:214,:234), host migration (:1547) | client | = lives | = lives | = lives |
| `player.afterlife` | 0 init (:196), 1 at every entry (:353,:1702, classic:106, sq:1942, sq_final:436), 0 at leave (:479), end game (:83) | ~30 readers (map-compat, gate-release-stock-yield.md §2.2) | 0 | 1 | 0 |
| `player.e_afterlife_corpse` | spawn (:536), undefined at cleanup (:766) | leave (:441-478), travel:396,560 | undefined | entity | undefined after cleanup thread start |
| `corpse.revivetrigger.beingrevived` | 0 (:925,:1148), 1 (:1059) | mana (:644,:1586) | n/a | 0/1 | n/a |
| `player.manacur` (the only "spectral" resource) | 200 at enter (:608), `afterlife_reduce_mana` (:1564-1590), infinite (:1574) | mana watch (:630-640) | stale | 0<m≤200 | stale |
| `player.afterliferound`, `player.afterlifedeaths` (drain multiplier) | init (:197-198), enter (:597-606) | drain `0.05*deaths*3` per tick (:633) | kept | kept | kept |
| `player.keep_perks` | 1 at kill point (:1700), chair (sq:1940), final flight (sq_final:434); undefined after give (:1353) | downed stat (:390), deaths rule (:599), give perks (:1336) | undefined | 1 or undefined | undefined |
| `player.loadout` (living inventory while ghost) | `afterlife_save_loadout` (:1182-1249): score, weapons, clip/stock (+dw/alt), current, equipment, claymore, emp, tomahawk, perks, lethal | `afterlife_give_loadout` (:1251-1366) | undefined | struct | undefined (:770) |
| `player.afterlife_revived` | 1 (:553), undefined (:586) | travel:851 | undefined | undefined | 1 for 2 s |
| `player.infinite_mana` | `afterlife_infinite_mana` (:614-623), only from sq_final:441 | :1572 | – | final flight only | – |
| Identity transform | `enableafterlife` builtin (:380), ghost model/viewmodel (:381-384), visionset (:370-377), clientfields `player_in_afterlife`, `player_afterlife_fx` (:386-387) | undone at leave (:417-439) | living model | ghost | living model |
| Score / weapons / perks seen live | score 0 (:1417), `takeallweapons` (:1373), `lightning_hands_zm` (:1415), perks unset (:1529-1537), equipment taken (:1216-1219), lethal unset (:1248) | – | real | **fake** | real |
| Shield (riot shield) | equipment taken into `loadout.equipment` (:1216-1219), given back (:1303) | damage cb (:287-313) | held | in `loadout` | held |
| `level.zombiemode_using_afterlife` | 1 (:28) | discriminant | 1 | 1 | 1 |
| `level.is_forever_solo_game` (lives cap 3 vs 1) | `zm_alcatraz_utility.gsc:443-449`, threaded from `zm_prison.gsc:222` | :190, :219 | – | – | – |
| flag `afterlife_start_over` | set after the intro (:121-151) | :390, :527, :1397 | – | – | – |

There is no separate "spectral" counter: the ghost's resource is `manacur`.

### 2.3 What the mod captures today on Mob (static, high severity)

Mob has no registry row (`mod/_savequit_registry.gsc:25-47`), so the generic
capture (`mod/_savequit_capture.gsc:15-84`) runs. In GHOST it reads
`player.score` = 0 (:1417), `getperks()` = none (:1531-1534), and
`getweaponslistprimaries()` which includes `lightning_hands_zm`: its weapon file
says `inventoryType = primary`, `clipSize = maxAmmo = 0`. `weapon_slots`
(`capture.gsc:159-184`) has no filter. A save confirmed while a ghost therefore
resumes a living player with 0 points, lightning hands and no perks.
`lightning_hands_zm` is given only at `:1415` (grep over `P/`), which makes it an
exact discriminant for legacy saves (V2).

In ALIVE, `solo_lives` (`schema.gsc:48`, source `player.lives`) **already holds
the afterlife count** on Mob, and `restore_solo_counters` writes it back
(`restore.gsc:483-489`). Mob has no Quick Revive machine (`zm_prison.gsc:103-117`:
doubletap, jugg, sleight, deadshot, cherry), so nothing else writes
`player.lives`. What it misses: the HUD clientfield is never resynced.

## 3. Readable in pure GSC, missing builtin, illegible

| Item | Class | Android note |
|---|---|---|
| all fields of §2.2 | GSC field read | same bytecode as PC (§1) |
| `player_lives`, `player_in_afterlife`, `player_afterlife_mana` | builtin `codegetplayerstateclientfield` / `codesetplayerstateclientfield` | rows present in `research/evidence/guest-server-builtins.tsv`; the stock `setclientfieldtoplayer` is a script wrapper (`C/_utility.gsc:2587-2590`), call the builtin |
| corpse on gondola | builtin `islinkedto` | guest row `ScrCmd_IsLinkedTo` |
| ghost check | `hasweapon("lightning_hands_zm")`, `getcurrentweapon` | present |
| re-entry | `getfunction("maps/mp/zombies/_zm_afterlife", "afterlife_laststand")` | `guest-pluto-builtins.json`; measured working on guest for TranZit modules (android-getfunction-probe.md); **PC lookup Unverified** |
| engine afterlife flag set by `enableafterlife` | **builtin absent**: no getter on either target (`PlayerCmd_EnableAfterlife` only) | observable only through the script mirror `player.afterlife` |
| thread positions (which `wait` of `afterlife_laststand`, revive timer local `timer` :1057, fade timers) | **illegible**: GSC has no thread introspection | reason the transients are refused |
| unitrigger per-player visibility, visionset/overlay on the client | illegible from the server, not needed | re-created by stock on re-entry |

## 4. Capturable states, replay and refusals

### 4.1 Capture predicate (adapter, before the generic rows)

Evaluated in this order on the solo player, only when
`level.zombiemode_using_afterlife == 1`:

| Id | Predicate | Name |
|---|---|---|
| C9 | `lives`, `afterlife`, `afterliferound`, `afterlifedeaths`, `level.is_forever_solo_game` defined | `refuse:prison-afterlife-unobservable` |
| C5 | `level.final_flight_activated == 1` or `player.infinite_mana == 1` | `refuse:prison-final-flight` |
| C7 | `level.characters_in_nml.size > 0` or `player.on_a_plane == 1` | `refuse:prison-trip-in-progress` |
| C8 | `flag("plane_trip_to_nml_successful")` (bestow pending, `sq.gsc:1325-1329`) | `refuse:prison-trip-reward-pending` |
| C1 | `afterlife == 1` and corpse undefined | `refuse:prison-afterlife-entering` |
| C2 | `afterlife == 1` and `afterlife_revived` defined | `refuse:prison-afterlife-leaving` |
| C3 | `afterlife == 1` and `manacur <= 0` | `refuse:prison-afterlife-expiring` |
| C4 | `afterlife == 1` and (`loadout` or `loadout.weapons` undefined) | `refuse:prison-afterlife-loadout-absent` |
| C6 | `afterlife == 1`, `isdefined(level.e_gondola)` and `corpse islinkedto(level.e_gondola)` (`travel.gsc:396-397,560-561`) | `refuse:prison-afterlife-corpse-on-gondola` |

All transients last seconds; the next round boundary saves normally. The
prompt side should also drop the window while a ghost, as it already does for
`player.laststand` (`mod/_savequit_main.gsc:369-376`), because the capture
predicate decides at the later `zombie_round_change_custom` call.

### 4.2 The four situations

| Situation | Capture | Replay | Omissions |
|---|---|---|---|
| **ALIVE, lives 0-3** | `solo_lives`=lives; `afterlife` row `state:"alive"` | §4.3 R-A | – |
| **REVIVED** (afterlife 0, `afterlife_revived` 1) | as ALIVE: the loadout is back (:479-480 are synchronous) | R-A | `afterlife:grace-not-replayed` (2 s invulnerability, `seteverhadweaponall`) |
| **GHOST idle** | `afterlife` row `state:"ghost"` + generic rows projected from `player.loadout` (§4.4) | R-A then R-G | `afterlife:ghost-position-stock-spawn` |
| **GHOST being revived** (`beingrevived` 1) | as GHOST; mana is exact because it does not drain while revived (:1586-1587) | R-A then R-G | `afterlife:revive-progress-dropped` (≤ 1 s, :1048-1055) |

Mana accounting at the boundary: capture runs at the top of round N's loop,
after `round_over()` waited `zombie_between_round_time` = 10 s
(`C/zombies/_zm.gsc:872,3358-3386`), so the `end_of_round`+2 s refill (:257-259)
has always landed. Mob does not change that var (grep over `P/`).

### 4.3 Replay

Restore runs inside `initial_round_wait_func`, i.e. after
`round_prestart_func = afterlife_start_zombie_logic` returned (:67,
`C/zombies/_zm.gsc:3225-3226,3400-3401`): the intro ghost phase is over, flag
`afterlife_start_over` is set, lives were refilled to the cap (:150).

**R-A (every Mob save, after the generic restore and its `verify_player`).**
1. `player.lives = solo_lives` (already done by `restore_solo_counters`).
2. `codesetplayerstateclientfield(player, "player_lives", lives)`.
3. `player.afterliferound = level.round_number - round_offset`;
   `player.afterlifedeaths = deaths`.
4. Readback: lives, the clientfield via `codegetplayerstateclientfield`,
   `afterlife == 0`, both counters.

**R-G (GHOST only), mirrors the kill-point body `:1700-1703`.**
1. Precondition: the generic position replay put the living player at the
   saved corpse origin (the `origin` row of a ghost save, §4.4). If the probe
   kept him at the engine spawn, the corpse lands there: the revive point is
   then the spawn, like any unproven position.
2. `player.keep_perks = 1; player.afterlife = 1;` mark
   `rt.restore_irreversible = 1`; `player thread [[fn]]()` with `fn` the
   resolved `afterlife_laststand`. `keep_perks = 1` at entry avoids
   `increment_downed_stat` (:390, `C/zombies/_zm_laststand.gsc:137-151`), so
   `downs` stays as verified. Lives are not decremented: `afterlife_remove` is
   not called, lives were set in R-A.
3. Poll every 0.05 s, at most 8 s: `isdefined(player.e_afterlife_corpse) &&
   player.afterlife_visionset == 1 && player hasweapon("lightning_hands_zm")`.
   `afterlife_enter` has no wait (:368-405), so once seen it has completed.
   Timeout: terminal `T1 restore: prison afterlife re-entry timed out`.
4. Patch: `keep_perks` = saved (1, else undefined); `manacur` = saved mana;
   `afterliferound`/`afterlifedeaths` as R-A step 3 (create_mana_bar just
   rewrote them, :597-606).
5. Readback: `afterlife == 1`, `lives`/clientfield unchanged, corpse within
   2 units in x/y and 18 in z of the pre-entry origin, `0 < manacur <= saved`.
   Mismatch: terminal `T2`.

The ghost itself is placed by stock `afterlife_get_spawnpoint` (:1399-1404,
:1421-1468), ≥ 500 units from the corpse (:1508), as on a real death.

### 4.4 Ghost projection of the generic rows

The generic rows keep one meaning on every map: *the living inventory*. In a
ghost they are read from `player.loadout`, not from the live player.

| Row | Ghost source |
|---|---|
| `points` | `loadout.score` (:1189) |
| `weapons` | `loadout.weapons[i]`, `clipcount[i]`, `stockcount[i]`, upgrade from `level.zombie_weapons_upgraded` (same fidelity as `weapon_record`) |
| `perks` | `loadout.perks` if `keep_perks`, else `[]` (stock drops them at revive, :1327-1353; an empty list also avoids a replayed Electric Cherry blast, :510-523) |
| `equipment` | `[loadout.equipment]` when defined |
| `offhand` | lethal `loadout.lethal_grenade` + `loadout.grenade`; claymore `loadout.hasclaymore` + `claymoreclip`; tomahawk stays the named omission of offhand-capture.md Q5 |
| `melee` | unchanged: `current_melee_weapon` survives (:1300-1301) |
| `origin`, `angles` | corpse `origin`, `angles` (the revive point, :441-444, :478) |

## 5. Mob power: trip reward and perk machines

* The 5 perk shockboxes are `afterlife_interact` entities with
  `script_noteworthy = perk_afterlife_trigger` and `script_string` =
  `sleight_on`, `electric_cherry_on`, `deadshot_on`, `doubletap_on`,
  `juggernog_on` (`E/` lines 16539-16611), all `script_int 1` (one shot,
  :1721-1724, :1807-1831). Hit by `lightning_hands_zm` within 256 units or by
  `attacker == level` (:1773-1781), a box notifies `level <script_string>` and
  switches to `p6_zm_al_shock_box_on` (:1803). The perk scripts wait for that
  notify and set `trigger.power_on = 1` (`C/zombies/_zm_perks.gsc:979-1012,
  1210-1240, 1491-1494`; cherry `_zm_perk_electric_cherry.gsc:75-100`).
* Trip reward: `bestow_quest_rewards` increments `level.n_quest_iteration_count`
  (init 1, `sq.gsc:93`) and at 2 notifies `unlock_all_perk_machines` and
  `intro_powerup_restored` (`sq.gsc:1345-1356`); at 4 it sets
  `quest_completed_thrice`. `power_on_perk_machines` waits once for that notify
  and damages each box with `attacker = level`, 1 s apart
  (`classic.gsc:275-285`).

**Capture** (`power` row, model `prison.perk_shockbox`, version 1):
`data = { "iteration": n, "boxes": { the 5 ids: 0|1 } }`, a box being 1 when its
model is `p6_zm_al_shock_box_on`. When `n >= 2` the capture normalises all 5 to
1, since the stock thread finishes them within 5 s. C7/C8 guarantee `n` is
stable.

**Replay** (before the player phase):
1. `level.n_quest_iteration_count = n`. The next bestow goes to `n+1`, so the
   unlock at 2 is never replayed and `power_on_perk_machines` stays parked.
2. For each saved 1 whose live box is still `_off`: `box notify("damage", 1,
   level)`, `wait 1` between boxes (the stock spacing).
3. Readback per perk: `getentarray(<vending target>, "target")[i].power_on == 1`
   with targets `vending_sleight`, `vending_electriccherry`, `vending_deadshot`,
   `vending_doubletap`, `vending_jugg` (`_zm_perks.gsc:2933-3012`).

Restore refusal V6 `refuse:prison-machines-inconsistent`: `n < 1`, unknown or
missing box id, or `n >= 2` with a box at 0. Named omissions:
`prison:intro-powerup-restore-not-replayed` (n ≥ 2: replaying the notify could
duplicate a powerup already picked), `refuse:prison-quest` with detail
`quest_completed_thrice` (n ≥ 4, flag not set, see §9 Q1),
`prison:brutus-lock:<perk>` (`trigger.is_locked`, `_zm_ai_brutus.gsc:1777-1779`,
not captured), `prison:shockbox-unreplayed:<script_string>` for lit non-perk
boxes (gondola roof/docks, laundry, intro/cell powerups, tower trap).
A legacy `generic.switch` envelope on Mob gives `prison:machines-unobserved`
and no box replay.

## 6. Position and doors

* **Position replay is suspended for the ghost, not for the save.** The saved
  `origin` is the corpse, i.e. where the living player returns. The generic
  probe (position-restore-design.md §4) runs on that living point before
  re-entry; after R-G no step may relocate or re-check the player's origin
  (the ghost is at a stock spawnpoint). `verify_player`'s position check
  (`restore.gsc:342-349`) happens before R-G, so it compares living point with
  living point. The live ghost origin is never stored.
* The playable-area monitor exempts ghosts (`:169-172`), so the ghost spawn is
  never killed by it; the corpse point must pass K2 (enabled zone) like any
  living point.
* Doors: the 3 shockbox doors are `zombie_door` with `script_noteworthy
  afterlife_door` (`E/`; handler `zm_prison.gsc:1073-1150`). The generic door
  replay opens them (`mod/_savequit_restore_doors.gsc:5-39`) but leaves the
  shockbox off and its hint trigger alive. That stays under
  `refuse:prison-special-gate`. Door replay runs before the position probe, so
  a corpse behind such a door is reachable or the probe refuses.
* Re-entry runs `afterlife_doors_open` itself (:385): per-player visibility is
  rebuilt by stock.

## 7. Schema decision

| Option | Verdict |
|---|---|
| Reuse `solo_lives` for lives | **kept**: it already is `player.lives` on Mob; one source per field (AGENTS.md) |
| **New row `afterlife`, type `optional_afterlife`** | **chosen** |
| Put afterlife in `power` or `wonder_quest` | rejected: player state, not world state |
| Store the ghost origin | rejected: never replayed |

`afterlife` source text: `player.lives cap, afterliferound/afterlifedeaths,
afterlife+e_afterlife_corpse+manacur+keep_perks when level.zombiemode_using_afterlife`.

* `null`: not observed. Every map without `level.zombiemode_using_afterlife`,
  and every v1-v8 save.
* object: `{"state":"alive"|"ghost", "forever_solo":0|1, "round_offset":n,
  "deaths":n, "ghost":null|{"keep_perks":0|1, "mana":decimal(0,200],
  "corpse":vector3, "corpse_angles":vector3}}`. `ghost` is null iff state is
  alive. **No empty object**: `{}` is invalid (V3), never "nothing to say".
* Version: `version()` +1. If `emulated_perks` (emulated-perks.md §4) ships as
  v8 first, this is **v9**; otherwise it takes the next number and the other
  card rebases. `replayable` accepts 6..current.

Compatibility per revision:

| Save | Mob behaviour |
|---|---|
| v1, v2 | not replayable (unchanged) |
| v3-v5 | inspection only (unchanged) |
| v6, v7, v8 | replayable; afterlife row decodes as null; `solo_lives` drives lives + clientfield resync; `round_offset`/`deaths` unknown → `afterlife:round-deaths-unknown`; `lightning_hands_zm` in `weapons` → **V2 refuse** |
| v9 | full design |
| v9 read by a v8 build | refused by version (safe direction) |

Restore refusals: V1 `refuse:prison-afterlife-cap-mismatch` (saved
`forever_solo` ≠ live); V2 `refuse:prison-afterlife-legacy-ghost`; V3
`refuse:prison-afterlife-bad-shape` (lives > cap, `round_offset >= round`,
mana outside (0,200], ghost/state mismatch, `{}`); V4
`refuse:prison-afterlife-entry-unresolved` (ghost save and `getfunction`
undefined); V5 `refuse:prison-afterlife-live-not-settled` (live `afterlife == 1`
or corpse defined at validate); V6 §5.

Code layout (for the code card): `mod/_savequit_prison.gsc` (register, plan),
`_savequit_prison_afterlife.gsc` (C/V/R-A/R-G), `_savequit_prison_machines.gsc`
(§5), `_savequit_prison_format.gsc` (shapes); registry row
`entry(rows, "prison", "zm_prison", "zclassic", "prison", …)` (location from
`zm_prison.gsc:79`, `zm_alcatraz_gamemodes.gsc:17`); bundle `sq_maps`
(family-bundles.md; size check below). The capture needs one new adapter hook
`capture_player(player, state)` allowed to replace the rows of §4.4 and add
`afterlife`, and one `capture_refusal(player)` for §4.1.

## 8. Named tests (`tools/lib/prison_afterlife_tests.py`, offline)

One per guard and per refusal; each with a mutation that turns it red.

| Test | Bites when |
|---|---|
| `test_alive_lives_roundtrip_and_clientfield_resync` | R-A step 2 removed |
| `test_round_offset_and_deaths_roundtrip` | counters not restored |
| `test_revived_grace_captures_as_alive_with_grace_omission` | grace captured as ghost |
| `test_ghost_generic_rows_come_from_loadout` | capture reads live score/weapons |
| `test_ghost_without_keep_perks_saves_no_perks` | `loadout.perks` copied anyway |
| `test_ghost_origin_is_corpse_not_ghost` | live origin stored |
| `test_ghost_reentry_sets_keep_perks_before_thread` | downs incremented |
| `test_ghost_reentry_marks_irreversible_before_thread` | rollback attempted after entry |
| `test_ghost_reentry_timeout_is_terminal` (T1) | timeout returns 0 instead of terminal |
| `test_ghost_readback_mismatch_is_terminal` (T2) | mana/corpse not checked |
| `test_ghost_being_revived_drops_progress_and_names_it` | refused or unnamed |
| `test_refuse_unobservable` (C9) … `test_refuse_corpse_on_gondola` (C6): `test_refuse_final_flight`, `test_refuse_trip_in_progress`, `test_refuse_trip_reward_pending`, `test_refuse_entering`, `test_refuse_leaving`, `test_refuse_expiring`, `test_refuse_loadout_absent` | predicate removed: a save is written |
| `test_refuse_cap_mismatch` (V1), `test_refuse_legacy_ghost` (V2), `test_refuse_bad_shape_including_empty_object` (V3), `test_refuse_entry_unresolved` (V4), `test_refuse_live_not_settled` (V5), `test_refuse_machines_inconsistent` (V6) | validate mutates or accepts |
| `test_afterlife_row_null_off_mob` | row written on another map |
| `test_v6_v7_v8_mob_saves_replay_lives_and_name_unknown_counters` | legacy refused or silent |
| `test_iteration_written_back_and_unlock_not_renotified` | `unlock_all_perk_machines` notified |
| `test_boxes_replayed_through_level_damage_only_when_off` | box hit twice / player attacker |
| `test_iteration_two_normalises_all_boxes` | partial unlock saved |
| `test_power_model_prison_does_not_change_v7_fingerprint` | schema text of `power` reworded |
| `test_no_getfunction_off_mob` | lookup reachable on another map (missing-module lookups are untested, android-getfunction-probe.md) |

## 9. Decisions left to elo (closed)

* **Q1.** At iteration ≥ 4, set `quest_completed_thrice` on resume (starts
  `zm_prison_sq_final.gsc:34` stage one), or keep the named omission? Default
  of this design: omission.
* **Q2.** Prompt: drop the boundary window while a ghost, like a down
  (`main.gsc:369-376`)? Default: yes.
* **Q3.** Ship C1-C9 + V2 alone first, as a hotfix of §2.3, before R-G? Default: yes.

## 10. Next two device experiments

1. **getfunction on Mob (Android, then PC).** Lab key like the TranZit probe:
   `getfunction("maps/mp/zombies/_zm_afterlife", "afterlife_laststand")`
   resolved after `start_zombie_round_logic`, result written to a dvar.
   Command after the run:
   `adb shell grep sq_gf /sdcard/Emu/pluto_t6_full_game/players/config_zm.cfg`.
   Expected: `sq_gf_stock 1`. A 0 or a crash moves R-G to the `dodamage` entry
   (stock lethal path, needs U1 of invulnerability-paths.md) or keeps V4.
2. **Ghost capture today (no code change, read-only diagnosis).** Mob solo,
   use a kill point, confirm a save during the ghost phase, quit. Command:
   `adb shell grep -o '"points":[0-9]*\|lightning_hands_zm' <latest save key in config_zm.cfg>`
   (save keys: save-format-v1.md). Expected: `"points":0` and
   `lightning_hands_zm`, proving §2.3 on the acceptance target.

## 11. Risks

* `sq_maps` is 83 749 bytes and its device load is Unverified
  (family-bundles.md); measure with `bash tools/build_mod.sh --compile-gsc`
  and the `[mods] loaded` line before adding ~4 files.
* R-G holds the round gate ~3.5-5.5 s (plus 5 s of box spacing); the stock
  re-entry calls `freezecontrols(0)` and `disableinvulnerability()` (:546-548)
  inside the gate.
* Electric Cherry held with `keep_perks` replays its blast at re-entry
  (:519-523); no zombie is spawned while the gate holds.

## 12. Verified / Unverified

**Verified (static, cited):** state machine and every write/read site of §2;
5 perk boxes and their ids (`E/`); one-shot boxes; `attacker == level` path;
iteration/unlock link; capture timing after the refill; generic capture
without filter and `lightning_hands_zm` primary with 0 ammo; only one give
site of `lightning_hands_zm`; Mob has no Quick Revive; `solo_lives` = afterlife
count on Mob; restore runs after `afterlife_start_zombie_logic`; builtin rows
on guest and PC; device Mob fastfiles identical to PC; `reviveIconFIX.gsc`
strings.

**Unverified:**
* U-a. `getweaponslistprimaries()` lists `lightning_hands_zm` at runtime (follows
  from `inventoryType primary`; experiment 2).
* U-b. `getfunction` on PC; on the guest for `_zm_afterlife` (experiment 1).
* U-c. That a `script_int 1` box loop really ends after its first hit at
  runtime and ignores a second `level` damage (read from :1807-1831 only).
* U-d. Launch tuple location value `prison` on the device dvars.
* U-e. Ghost spawnpoint always found (`afterlife_get_spawnpoint` falls back to
  initial spawns, :1431-1465).
* U-f. Brutus or the gondola reacting to a re-entry inside the gate.
* U-g. Whether `enableinvulnerability` from the mod's window changes ghost
  mana loss on zombie hits (invulnerability-paths.md U1).
