# Window release vs. stock invulnerable sequences: yield or override

Owner: researcher, task t_96e2f263 (2026-11-11). Read-only study: no mod code,
no build, no deploy, no game launch, no phone access needed (the bytecode
identity PC/phone is already established, see §1). Input for the code card
that would change `sq_gate_release_tick`.

This document does not repeat the audit of the stock paths
(`research/invulnerability-paths.md`, branch `wt/t_f917cc28`, commit `7a5369c`,
§2 table, §3 display rule, §4 E1-E10) nor the indicator design
(`research/hud-status-accuracy.md`, branch `wt/t_29322312`, commit `ace6271`,
§4 "no getter", §5.2 "paths the mod does not see"). Both files are cited by
section; neither is on `main` at `fd75baa`, although the code on `main`
already cites them (`mod/_savequit_status.gsc:5,92`).

## Executive summary

1. Six maps carry a stock invulnerable sequence that a script field brackets
   exactly and that plain GSC can read: Buried, Mob of the Dead, Origins,
   Die Rise, Shangri-La, Ascension. One map, Moon, has no field **and needs
   none**: its stock protection lasts zero game frames (§2.7). The other eight
   audited maps have no stock invulnerable span outside the game-over fake
   death, which the mod can only overlap for at most 0.1 s, after the game is
   lost (§2.8).
2. The fields of the audit §3 were chosen for the claim, where a too-broad
   field only silences the HUD. Used as-is for a yield they leak the mod's
   protection in four proven cases (§3.1): Buried side-quest round (flag stuck
   up to 60 s), Mob final flight and afterlife ghost phase, Origins robot
   entry. Pure option (a) is rejected.
3. Recommendation: **yield, in the form of a sliding bound**. When a window
   reaches its end while a tight per-map predicate is true, its end moves by
   one tick, re-checked on every tick and capped at +15 s past the original
   bound. Enforcer, claim and release keep reading the same
   `windows_open(now)`, so the mention stays true by construction.
4. Cost: one new pure file (`mod/_savequit_stock_yield.gsc`, about 70 lines,
   fused into `sq_runtime.gsc`, 0 script slot), +8 lines in
   `_savequit_main.gsc`, about 10 lines of harness, 17 named tests and
   17 mutations (§5).
5. Left open and only measurable on a device: whether invulnerability stops the
   damage callback (U1 of the audit), which decides whether Who's Who and the
   afterlife-by-damage can start inside a window, and three span durations
   (plane flight, lander ride, time bomb restore) that the cap may cut (§6).

## 1. Sources and platform

All stock line numbers are from gsc-tool decompiles of the **PC x86** T6
bytecode. The audit proved that the 15 BO2 zombies fastfiles carrying scripts
hash identically on PC and on the phone
(`research/evidence/invulnerability-paths/pc-zone-all.sha256` vs
`device-zone-all.sha256` on `wt/t_f917cc28`), and the DLC5 map FFs likewise
(`research/dlc5-reextraction.md` §1). The device overlays pulled by the audit
(40 files, `device-dlc5-pulled.sha256`) **read** `is_on_minecart` and `lander`
(`zm_temple_ffotd.gsc:43`, `_zm_weap_spikemore.gsc:161`,
`_zm_weap_black_hole_bomb.gsc:794`) but write none of the fields used below
(grep re-run for this card). So the findings hold for the Android port as
bytecode; their runtime is not measured (§6).

| Label | Path (ignored `artifacts/`, main checkout) | sha256 (16) |
|---|---|---|
| C `_zm.gsc` | `artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/zombies/_zm.gsc` | `eecd7660136b90c9` |
| C `_zm_chugabud.gsc` | same dir | `70c64dc929286931` |
| C `_zm_laststand.gsc` | same dir | `9e6a1286808eb5ca` |
| C `_zm_utility.gsc` | same dir | `46b944a9798510df` |
| P Buried `_zm_weap_time_bomb.gsc` | `artifacts/map-compatibility/source/zm_buried_patch/maps/mp/zombies/` | `e346677e5fcb06c2` |
| P Buried `zm_buried_sq_tpo.gsc` | `.../zm_buried_patch/maps/mp/` | `0d7c37b13ff74888` |
| P Buried `zm_buried_classic.gsc` | same | `cde13a9c66706af3` |
| P Mob `_zm_afterlife.gsc` | `.../zm_prison_patch/maps/mp/zombies/` | `4ba0bf5421fa068a` |
| P Mob `zm_alcatraz_sq.gsc` | `.../zm_prison_patch/maps/mp/` | `0ca5459b7b09ab61` |
| P Mob `zm_prison_sq_final.gsc` | same | `220d87cee754fde5` |
| P Origins `zm_tomb_giant_robot.gsc` | `.../zm_tomb_patch/maps/mp/` | `695e38a2d04cc8b9` |
| P Die Rise `zm_highrise_classic.gsc` | `.../zm_highrise_patch/maps/mp/` | `da2e3746672e91c1` |
| D Shangri-La `zm_temple_minecart.gsc` | `artifacts/dlc5/extraction-probe/maps/zm_temple-verified/source/maps/mp/` | `2a94a3e1f5f96e89` |
| D Shangri-La `zm_temple_pack_a_punch.gsc` | same | `99def148466ea77b` |
| D Ascension `zm_cosmodrome_lander.gsc` | `.../zm_cosmodrome-verified/source/maps/mp/` | `d975e1bf48ee2773` |
| D Moon `zm_moon_teleporter.gsc` | `.../zm_moon-verified/source/maps/mp/` | `5c502b004e3fc521` |

Mod side, `main` at `fd75baa` (this branch is cut from it):

- enforcer `mod/_savequit_main.gsc:244-248` (enables every tick while
  `windows_open(now)`, alive, not downed);
- S1 release `:254-262`, unconditional `disableinvulnerability` at `:258`
  unless the other window is open;
- S3 release `:266-274`, same at `:270`;
- `windows_open` `mod/_savequit_status.gsc:58-62`; S1 end = gate return +20 s
  on a resume (`:73-77`); S3 end = later of SAVING hold and notice, +2 s
  (`:84-89`), 14.5 s in practice (`notes/BACKLOG.md`, "Open, not blocking");
- the entry loop dies on `end_game` (`mod/main.gsc:75`).

**Correction to the card.** `flushed` and `minecart_splash_time` are
Shangri-La (`zm_temple`) fields, not Die Rise (audit §2, E7). Die Rise's only
sequence is Who's Who, and its bracket is `ignore_insta_kill` (§2.4), a field
the audit did not list.

## 2. Per map: field, when it is true, stock behaviour, our release today

"Span" = time between the stock `enableinvulnerability` and the stock
`disableinvulnerability` of the same sequence. "Cut" = what today's release
does when the window bound falls inside the span: it disables, so the player
loses the stock protection for the rest of the span (the later stock disable
is then a no-op). The enforcer is not the issue here: inside the window the
player is already invulnerable, so it changes nothing during a span.

| Map | Sequence | Tight predicate (plain GSC read) | Span, from code | Bracket quality | Today at the bound |
|---|---|---|---|---|---|
| Buried | time bomb overlay | `level.flag["time_bomb_restore_active"] && !level.flag["time_bomb_restore_done"]` | ≥ 4 s overlay + 2 s tail | exact on enable; stock disable 2 s after the predicate drops | cut |
| Mob | afterlife revive | `isdefined(p.afterlife_revived)` | 2 s | exact | cut |
| Mob | plane ride | `p.on_a_plane == 1 && p.afterlife != 1` | boarding + flight + 5 s | exact | cut |
| Mob | afterlife fake death, electric chair | none found | ≈ 1-3.5 s, ≈ 8 s | none | cut (residual) |
| Origins | robot head eject | `p.giant_robot_transition == 1` | ≈ 8 s (5 s on timeout) | exact; broader on two short non-invulnerable steps | cut |
| Die Rise | Who's Who | `isdefined(p.ignore_insta_kill)` | 5.0 s | exact, +0.1 s after | cut |
| Shangri-La | minecart ride + crash | `p.is_on_minecart == 1`, 1.5 s tail | ride + 2 s | exact on enable; stock disable 1.33 s after the field drops | cut |
| Shangri-La | PaP flush | `p.flushed == 1` | flush path | exact | cut |
| Ascension | lander ride, intro | `p.lander == 1` | 5-7 s move + doors | exact | cut |
| Moon | pad teleport | none | **0 frames** | n/a | nothing to cut |
| all maps | game-over fake death | none | until level end | n/a | ≤ 0.1 s overlap, game lost |

### 2.1 Buried, time bomb

- Readable: `level.flag[...]` is how `flag()` stores flags (C
  `common_scripts/utility.gsc:649-655`, `flag_init` `:672-678`), and the mod
  already reads it that way (`mod/_savequit_capture.gsc:457`,
  `_savequit_ccube_power.gsc:43`). Both flags exist only on Buried
  (`_zm_weap_time_bomb.gsc:84-85`); the predicate must test `isdefined`.
- When true: `time_bomb_restores_saved_data` sets `restore_active` (`:697`),
  `_time_bomb_show_overlay` clears `restore_done` (`:1275`) and enables every
  player (`:1283`) in the same frame; `_time_bomb_hide_overlay` waits until 4 s
  after the start (`:1295-1302`), sets `restore_done` (`:1309`) and threads
  `_disable_invulnerability`, which waits 2 s (`:1333`) and disables
  (`:1342`) unless the player is in last stand (`:1335`). `restore_active` is
  cleared at `:730`, right after the hide.
- Why not the audit's flag alone: with `level._time_bomb.functionality_override`
  set, `time_bomb_restores_saved_data` returns at `:699-700` **without**
  clearing `restore_active`. That is the side-quest path: `zm_buried_sq_tpo.gsc`
  sets the override (`:161`), enters the special round (`:123`), whose
  `fake_time_warp` (`:207`, `:257-264`) shows and hides the overlay without
  `n_time_start` (no 4 s wait), then hunts for up to 60 s
  (`start_item_hunt_with_timeout( 60 )`, `:125`) before `special_round_end`
  (`:266-276`) restores and clears. During those 60 s the flag is set and the
  stock protection is off. `restore_done` brackets the overlay on both paths.
- The other caller, `zm_buried_classic.gsc:989` (`b_show_fx = 0`, no overlay,
  no enable, no disable), has no caller of its own
  (`restore_worldstate_for_minigame`: definition `:979`, zero call sites in the
  Buried patch sources): dead code in these sources.
- Today: a bound inside the overlay disables while the player is frozen
  (`freezecontrols( 1 )`, `:1282`) among restored zombies.

### 2.2 Mob of the Dead, afterlife and plane

- Afterlife timeline (`_zm_afterlife.gsc`): entry sets `p.afterlife = 1`
  (`:353` lethal hit, `:1700` kill point, `zm_alcatraz_sq.gsc:1942` chair)
  then `afterlife_laststand`: fake death enables (`:1387`), waits 1-3.5 s
  (`:516-533`), spawns the corpse, `wait 0.5` (`:542`), **disables** (`:548`):
  the ghost phase is stock-vulnerable and can last until mana runs out
  (`:625-652`, then `afterlife_leave( 0 )` and `dodamage( 1000 )`, `:482-486`).
  On revive: enable (`:552`), `afterlife_revived = 1` (`:553`),
  `afterlife = 0` in `afterlife_leave` (`:479`), then
  `afterlife_revive_invincible`: `wait 2`, disable (`:584`),
  `afterlife_revived = undefined` (`:586`).
- So `afterlife_revived` brackets the 2 s revive span exactly, while
  `afterlife` (audit §3) is also true through the whole vulnerable ghost phase.
  The fake-death sub-phase (`:1387` → `:548`) has no field of its own:
  `ignoreme` (`:1386`, cleared by `afterlife_fake_revive` `:1413`) is generic.
- Plane (`zm_alcatraz_sq.gsc`): `on_a_plane = 1` (`:1201`), enable (`:1209`),
  no wait in between; after the crash, shellshock 5 s, disable (`:1277`) and
  `on_a_plane = 0` (`:1278`) in the same frame.
- Final flight (`zm_prison_sq_final.gsc`): `on_a_plane = 1` (`:425`) with **no
  stock enable**; the player is sent to afterlife in the same frame
  (`afterlife = 1` `:436`, `afterlife_laststand` `:437`, infinite mana `:441`)
  and `on_a_plane = 0` at `:504`. Hence `&& p.afterlife != 1` in the predicate.
- Electric chair: enable at trigger (`zm_alcatraz_sq.gsc:1834`) and in the
  player thread (`:1906`), effects 8.15 s (`:1821-1825`), disable (`:1941`)
  then `afterlife = 1`. Only `ignoreme`/`dontspeak` are set: no bracket.
- Start of game (resume included): every player starts in afterlife; the S1
  enable lands after it (audit E3, margin 0.5 s, its U3). S1 lasts 20 s, so no
  bound can fall inside the start sequence.
- Today: cut on revive (2 s, at the corpse, zombies possibly near) and on the
  plane (linked in the air, then at the bridge with `spawn_zombies` cleared,
  `:1264`).

### 2.3 Origins, robot head eject

- `giant_robot_head_player_eject_thread` (`zm_tomb_giant_robot.gsc:1167`):
  enable `:1177`, `giant_robot_transition = 1` `:1188`, no wait in between
  (`giant_robot_head_player_eject_start` is empty,
  `zm_tomb_giant_robot_ffotd.gsc:37-40`); waits `:1196` (3 s, skipped on
  timeout), `:1200`, `:1206`, `:1213`, `:1220`, `:1222`; disable `:1234` and
  `giant_robot_transition = 0` `:1249` with no wait in between.
- The same field is also 1 without stock protection in two short steps: head
  entry (`:1053` → `:1067`, `n_transition_time`) and the move to the eject tube
  (`:1520`, which flows into the eject). `in_giant_robot_head` (audit §3) is
  set for the whole stay in the head (`:805-818`) with no enable: unusable for
  a yield.
- Today: cut while ghosted and linked (`:1182-1184`), mostly in the air.

### 2.4 Die Rise, Who's Who

- Gate of the path: `_zm.gsc:4229-4235` (audit E1, no `laststand`).
  `chugabud_laststand`: `ignore_insta_kill = 1` (`_zm_chugabud.gsc:41`), fake
  death enables (`:384`), waits 0.1 + 0.9 (`:385-387`), `wait 3` (`:45`), fake
  revive teleports and disables after `wait 1` (`:432-433`), then `wait 0.1`
  and `ignore_insta_kill = undefined` (`:76-77`). Span 5.0 s; the field covers
  it plus 0.1 s.
- Other writer: `zm_highrise_classic.gsc:318-331` sets it before a
  `dodamage( self.health + 1000 )` for a Who's Who owner falling in an insta-kill
  volume. If that damage is absorbed by invulnerability (Unverified, U1 class),
  chugabud never runs and the field stays defined: a **stuck guard**, which
  the cap of §4 bounds.
- Kill brush (`_zm.gsc:1519-1524`) sets `lives = 0` before `dodamage`, so it
  cannot reach Who's Who (`self.lives > 0` at `:4229`).
- Can a span start inside a window? Only through lethal damage under the mod's
  invulnerability, which is exactly the audit's U1. A Who's Who running when S3
  opens (the prompt arms without `laststand`, `_savequit_main.gsc:313-314`)
  ends inside S3, since the span (5 s) is shorter than S3 (14.5 s).
- Today: cut during the fake death (frozen, `ignoreme = 1`) or the 1 s after
  the teleport to the spawn point.

### 2.5 Shangri-La, minecart and flush

- Ride: `player_minecart_ride` sets `is_on_minecart = 1`
  (`zm_temple_minecart.gsc:278`) and enables (`:293`/`:298`) in the same frame
  unless the player is in last stand (`:284-290`). Crash (`:698`):
  `minecart_splash_time = gettime() + 2000` (`:734`), enable (`:740`),
  `delay_thread( 2.0, ::minecart_remove_invulnerable )` (`:741`) → disable
  (`:772`). `minecart_unlink_passengers` (only caller `:757`, after
  `wait( 0.74 * 0.9 - 0.1 )` and `wait 0.1`, i.e. 0.666 s) clears
  `is_on_minecart` (`:356`). The stock disable therefore lands 1.33 s after the
  field drops: hence a 1.5 s tail. `minecart_splash_time` is zeroed by the
  splash trigger (`:1016-1020`), so it cannot carry the tail by itself. The ride
  always ends in the crash: `minecart_unlink_passengers` has no other caller.
- Flush (`zm_temple_pack_a_punch.gsc`): enable `:758`, `flushed = 1` `:769`
  with no wait between; `flushed = 0` `:817`, disable `:818`, same frame.
- Today: cut on a moving cart (zombies ride it too, `:265`) or in the splash.

### 2.6 Ascension, lander

- `lock_players` (`zm_cosmodrome_lander.gsc:745-747`) and
  `lock_players_intro` (`:796-798`): link, enable, `lander = 1` in one frame.
  `unlock_players` (`:803-814`): disable (`:810`), `lander = 0` (`:813`), same
  frame. Move 5-7 s (`movetime`, `:856-880`).
- S1 may open during the intro (audit E8) but lasts 20 s, longer than the
  intro: no bound inside it.
- Today: cut while linked in flight; the arrival disables anyway.

### 2.7 Moon, no field and none needed

`teleporter_function` runs `teleporter_starting` (enable, `:220`) at `:76`,
then the teleport loop (`:78-82`, `teleport_player_to_target` `:173-201` has
no wait), the state change and `level thread nml_dogs_init()`, then
`teleporter_ending` (disable, `:319`) at `:88`, all without a wait. The stock
protection begins and ends in the same frame; a bound cannot fall inside it.
The other Moon calls are disables only (pad abort `:60`, game start
`zm_moon_wasteland.gsc:57`), which the enforcer overrides inside the window
and which the release cannot "cut". No other `enableinvulnerability` exists in
the Moon sources nor in the pulled Moon overlays.

### 2.8 The fake deaths (every map)

`_zm.gsc:4761-4772` (`player_fake_death`, enable `:4770`) and the custom ones
(`zm_prison.gsc:620-631`, Buried `zm_buried.gsc:969-980`, DLC5
`zzz_dlc5_deathfall.gsc:96`) only run on the game-over branch: the player is
already put in last stand (`:4269` → `_zm_laststand.gsc:172`), then
`pre_end_game`, `wait_network_frame()` (solo: `wait 0.1`,
`_zm_utility.gsc:3717-3728`), `end_game` (`_zm.gsc:4289-4295`), which kills
the entry loop (`mod/main.gsc:75`). A release can overlap it for one tick at
most, after the game is lost. No guard: it would protect nothing.

## 3. The two options of the card, costed

### 3.1 (a) Yield as stated: skip the disable when a stock field is true

Cost: about 20 lines (predicate + two conditions). Behaviour: the mod's
invulnerability stays on after the bound, and it is only removed if a later
stock disable happens. With the audit's fields, this leaks in these proven
cases (field true, stock protection off, no stock disable to follow soon):

| Case | Field | Evidence | Leak |
|---|---|---|---|
| Buried side-quest round | `restore_active` | `_zm_weap_time_bomb.gsc:699-700`, `zm_buried_sq_tpo.gsc:123-126` | up to 60 s of round-115 zombies (`zm_buried_sq_tpo.gsc:223-234`) |
| Mob final flight | `on_a_plane` | `zm_prison_sq_final.gsc:425-504`, no enable | whole flight, then afterlife |
| Mob ghost phase | `afterlife` | `_zm_afterlife.gsc:548`, `:625-652` | until revive; on mana out, `dodamage( 1000 )` (`:485`) lands on an invulnerable player (effect Unverified) |
| Origins head entry | `giant_robot_transition` | `zm_tomb_giant_robot.gsc:1053-1067` | until the next stock disable (the next eject) |
| Die Rise stuck field | `ignore_insta_kill` | `zm_highrise_classic.gsc:326-328` | permanent if the damage is absorbed (Unverified) |

Rejected: a yield must never hand the mod's protection to a stock sequence
that does not own one. That needs tight predicates **and** a mod-owned final
release, which is §4.

### 3.2 (b) Override: release at the bound (today)

Cost: 0 lines. Risk "invulnerable longer": none, the window is bounded by
construction. Risk "break a stock sequence": every span of §2 except Moon and
the fake death can be cut. For a cut, the stock enable must land in the last
`span` seconds of the window: the player triggers a lander, a kill point, a
time bomb, a robot or a minecart within 20 s of a resume or 14.5 s of a save.
Rare, not measured (§6). Severity per sequence, from what the stock does to
the player during the span:

| Sequence | Player during the span | Exposure after a cut |
|---|---|---|
| Buried time bomb | frozen (`:1282`), zombies restored around | moderate |
| Mob afterlife revive | free, at the corpse | moderate |
| Shangri-La minecart | linked, zombies on the cart, then thrown | moderate |
| Die Rise Who's Who | frozen, `ignoreme = 1`, then teleported | low to moderate |
| Shangri-La flush | linked to a mover | low |
| Mob plane, Ascension lander, Origins eject | linked in the air, ghosted (Origins) | low |
| Mob fake death sub-phase, chair | frozen or linked, `ignoreme = 1` | low |

### 3.3 Variant retained: (a′) sliding bound, tight predicates, capped

At the start of `sq_gate_release_tick`, before the enforcer: for each window
whose bound is reached (`now >= until`), if `stock_yield::busy(map, player,
now)` is true and `now < bound + cap`, set `until = now + 100` (two ticks, so
the enforcer of the next tick still sees the window). Otherwise leave it, and
the existing release runs unchanged (`:254-274`).

- Same function for all three readers: enforcer, claim and release keep
  calling `windows_open(now)`; the HUD says INVINCIBLE during the slide only
  while the enforcer makes it true.
- No leak beyond the predicate: when it drops (stock disable already done in
  the same frame for the exact brackets), the next tick releases; the release
  disable is then a no-op on the exact brackets and removes the mod's leftover
  on a misfire. Tails (Buried 2.1 s, minecart 1.5 s) cover the two sequences
  where the stock disable comes after the field drops; during a tail the
  enforcer re-enables for at most two ticks after the stock disable.
- Bounded: cap 15 s past the original bound (known spans: Who's Who 5.0 s,
  afterlife revive 2 s, robot eject ≈ 8 s, time bomb ≥ 6 s). A stuck field
  (Die Rise) costs at most the cap.
- Per-map: the predicate is selected by `mapname` once, like `claim_rule`
  (`_savequit_main.gsc:141-146`); another map's field never extends anything.
- Residual, still overridden: Mob fake-death sub-phase and electric chair
  (§2.2), spans longer than the cap (plane flight, possibly a long time bomb
  restore), and every sequence on an unknown or custom map.

## 4. Recommendation

**Yield, as the sliding capped bound of §3.3.** Not the literal option (a)
(§3.1 leaks), and not the status quo (b): (b) removes the stock protection in
exactly the sequences where the stock deliberately protects a player who
cannot defend himself (frozen, linked, teleported), while (a′) gives the mod's
window a bounded extension during which the stock already wanted him
invulnerable.

Shape for the code card (a sketch, not code):

```
// mod/_savequit_stock_yield.gsc  (fused into sq_runtime.gsc)
cap_ms() { return 15000; }
busy(map, p, now)
  zm_buried     : flag_on("time_bomb_restore_active") && !flag_on("time_bomb_restore_done"), tail 2100
  zm_prison     : isdefined(p.afterlife_revived) || (p.on_a_plane == 1 && p.afterlife != 1)
  zm_tomb       : p.giant_robot_transition == 1
  zm_highrise   : isdefined(p.ignore_insta_kill)
  zm_temple     : p.is_on_minecart == 1 (tail 1500) || p.flushed == 1
  zm_cosmodrome : p.lander == 1
  anything else : 0
slide(window, now)  // records the original bound once, cleared on release
```

`flag_on` tests `isdefined(level.flag) && isdefined(level.flag[name])` first.
Every field read guards `isdefined` (a struct read of an absent field is
undefined, not an error, for `player.laststand` already, `_savequit_main.gsc:374`).
The tail needs one timestamp per guard (`level.sq_stock_busy_last`).

Closed questions for elo:

1. Accept that a window's end slides while a stock sequence holds the player,
   capped? yes / no (no = keep (b), today's code).
2. Cap: 10 s / **15 s** / 20 s.
3. Ship the Die Rise guard now (cap bounds the stuck case) or after U1? **now** / after U1.
4. Accept the Mob residual (fake-death sub-phase, chair) as overridden? **yes** / no.

## 5. Tests that must bite

Harness: `window_run` ticks (`tools/lib/hud_status_tests.py:207-235`,
`tools/lib/gsc_offline.js:1866-1880`) gain `fields={...}` (player fields) and
`flags={...}` (`level.flag`) applied before the release tick, plus the
existing `stock_disable` (no down). New file `tools/lib/stock_yield_tests.py`.
Each map test runs twice, as subTests: S1 (resume window) and S3 (save
window).

| # | Test | Scenario | Must fail if |
|---|---|---|---|
| T1 | `test_buried_overlay_slides_the_bound_then_releases_after_the_tail` | active=1, done=0 at the bound; done=1 at +3000; `stock_disable` at +5000 | invulnerable=0 at the bound; or invulnerable=1 at +5150 |
| T2 | `test_buried_side_quest_round_does_not_slide` | active=1, done=1 at the bound | invulnerable=1 at the bound |
| T3 | `test_buried_before_any_time_bomb_does_not_slide` | active=0, done=0 | invulnerable=1 at the bound |
| T4 | `test_prison_afterlife_revive_slides_the_bound` | `afterlife_revived`=1; cleared with `stock_disable` at +2000 | 0 at the bound; 1 at +2100 |
| T5 | `test_prison_ghost_phase_does_not_slide` | afterlife=1, no revived | 1 at the bound |
| T6 | `test_prison_plane_slides_the_bound` | on_a_plane=1, afterlife=0; cleared with `stock_disable` at +6000 | 0 at the bound; 1 at +6100 |
| T7 | `test_prison_final_flight_does_not_slide` | on_a_plane=1, afterlife=1 | 1 at the bound |
| T8 | `test_tomb_robot_eject_slides_the_bound` | transition=1; cleared with `stock_disable` at +5000 | 0 at the bound; 1 at +5100 |
| T9 | `test_highrise_whos_who_slides_the_bound` | ignore_insta_kill=1; cleared at +4000, `stock_disable` at +3900 | 0 at the bound; 1 at +4100 |
| T10 | `test_temple_minecart_slides_through_the_crash_tail` | is_on_minecart=1; cleared at +3000; `stock_disable` at +4330 | 0 at the bound or at +3050; 1 at +4550 |
| T11 | `test_temple_flush_slides_the_bound` | flushed=1; cleared with `stock_disable` at +3000 | 0 at the bound; 1 at +3100 |
| T12 | `test_cosmodrome_lander_slides_the_bound` | lander=1; cleared with `stock_disable` at +6000 | 0 at the bound; 1 at +6100 |
| T13 | `test_moon_releases_at_the_bound` | any of the fields set on `zm_moon` | 1 at the bound |
| T14 | `test_a_guard_field_on_another_map_is_ignored` | every field set on `zm_transit` | 1 at the bound |
| T15 | `test_a_stuck_guard_is_cut_at_the_cap` | Die Rise, ignore_insta_kill stays 1 | 0 at bound + cap - 50; 1 at bound + cap; claim back later |
| T16 | `test_the_claim_follows_the_slide` | Buried T1 path, `zm_buried` rule "enforced" | claim absent while invulnerable during the slide, or present after the release |
| T17 | `test_a_downed_player_is_not_reasserted_during_the_slide` | lander=1, laststand=1 after the bound, `stock_disable` | enforcer re-enables the downed player |

Regression: every existing test of `hud_status_tests.py` (notably
`test_the_resume_window_holds_to_its_bound_and_not_past_it`, `:538`, and
`test_a_moving_player_stays_protected_and_claimed_until_the_bound`, `:553`)
stays green unchanged, since no field is set there.

Mutations (`SQ_OFFLINE_MUTATION`, one fragment each, `gsc_offline.js:23-34`):

| Mutation | Fragment removed or changed | Killed by |
|---|---|---|
| M1 buried-active | drop the `restore_active` clause | T3 |
| M2 buried-done | drop `!restore_done` | T2 |
| M3 buried-tail | tail 2100 → 0 | T1 |
| M4 prison-revived | drop the `afterlife_revived` clause | T4 |
| M5 prison-plane | drop the plane clause | T6 |
| M6 prison-final-flight | drop `&& p.afterlife != 1` | T7 |
| M7 prison-afterlife-broad | replace `afterlife_revived` by `afterlife` | T5 |
| M8 tomb | drop the robot clause | T8 |
| M9 highrise | drop the Who's Who clause | T9 |
| M10 temple-minecart | drop the minecart clause | T10 |
| M11 temple-tail | tail 1500 → 0 | T10 |
| M12 temple-flush | drop the flush clause | T11 |
| M13 cosmodrome | drop the lander clause | T12 |
| M14 map-key | evaluate every clause on every map | T13, T14 |
| M15 cap | cap removed | T15 |
| M16 gate-slide | S1 release ignores `busy` (today's code) | T1-T12, S1 subTests |
| M17 boundary-slide | S3 release ignores `busy` | T1-T12, S3 subTests |

## 6. Verified / Unverified

| Claim | Status |
|---|---|
| Per-map spans, field writes and their ordering (§2), from the PC decompile | Verified (source reading, line cited) |
| Same bytecode on the phone | Verified by the audit (§1 hashes), not re-run here |
| No device overlay writes a guard field | Verified (grep over the 40 pulled files) |
| Moon's stock protection lasts zero frames | Verified (no wait between `:76` and `:88`) |
| Fake death overlaps a release for ≤ 0.1 s, game already lost | Verified (`_zm.gsc:4269-4295`, `_zm_utility.gsc:3717-3728`, `main.gsc:75`) |
| §3.1 leak cases exist in the code | Verified; their reachability in solo for the Mob final flight: Unverified |
| `restore_worldstate_for_minigame` is dead | Verified in the Buried patch sources only; the base `zm_buried` FF has 0 scripts (audit §1) |
| Field reads (`player.lander`, `level.flag[...]`) behave on the port as on PC | Unverified at runtime; same mechanism as reads the mod already ships (`player.laststand`, `level.flag`) |
| Whether invulnerability blocks the damage callback (Who's Who, afterlife by damage inside a window) | Unverified (audit U1) |
| Whether `dodamage` is absorbed under invulnerability (Die Rise stuck field, Mob mana-out `:485`) | Unverified |
| Durations of the plane flight, lander ride total, minecart ride, flush, time bomb restore upper bound | Unverified (vehicle paths and flag waits, not in script constants) |
| How often a bound falls inside a span in real play | Unverified (no measurement) |
| Who's Who ownable on Buried | Unverified (audit U2) |
| Engine-side resets of the godmode bit | Unverified (audit U5) |

Not verifiable off-device: the five Unverified runtime rows above (U1,
`dodamage`, durations, frequency, port field reads).

## 7. Next three experiments

1. **U1 and the stuck field, Die Rise (PC, then phone).** Resume with Who's
   Who bought, drop into an elevator-shaft insta-kill volume inside S1, then a
   probe card logs `sq_probe|<t>|iik=<isdefined(ignore_insta_kill)>` every
   second for 30 s. Expected: either a Who's Who clone (callback runs; T9
   scenario is real) or no clone and `iik=1` persisting (stuck guard; the cap
   is load-bearing). Command: `grep -n "sq_probe\|chugabud" games_mp.log`.
2. **Buried time bomb timing.** Probe logging `restore_active`, `restore_done`
   transitions with `gettime()`, then a normal detonation. Expected: done set
   ≥ 4000 ms after active; confirms the 2.1 s tail and measures the restore
   upper bound against the cap.
3. **Mob plane duration.** Probe logging `on_a_plane` transitions on a solo
   plane ride. Expected: a span in seconds; if it exceeds the remaining window
   plus 15 s, raise question 2 (cap) with the number.
