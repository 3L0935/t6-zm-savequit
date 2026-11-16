# Voluntary end-of-match paths in T6 Zombies

**Owner of this file:** task `t_2f9ed939` ("Verifier si T6 zombies a une fin de
partie volontaire"). It answers the `notes/BACKLOG.md` open question and settles
the SPEC-v1 §3.3 row "Voluntary end of the match (exfill-style exit), if T6 has
one". It does not own the quit paths (`research/gsc-input-and-pause.md`,
`research/native-pause-hook.md`) or the per-map quest mechanics
(`research/prison-afterlife.md`, `research/buried-mechanics.md`,
`research/die-rise-mechanics.md`).

Measured on 2026-11-14 against the **PC x86 retail fastfiles** in
`/home/elo/SSD2TB/Games/pluto_t6_full_game/zone/all`, decompiled locally (see
[Reproduce](#reproduce)). No game was launched; nothing was written outside this
worktree's ignored `artifacts/`.

## Answer

**Yes, one exists, and it is reachable in solo: the Origins easter egg.** It is
not an exfil mechanic — it is the quest completion sequence, and it terminates
the match exactly like a game over: white fade, `game_over_ee` music, the
`_zombie_game_over` HUD state, then `level notify( "end_game" )`.

| Map (zone) | Voluntary end of the match | Reached in solo? | Evidence |
|---|---|---|---|
| Origins (`zm_tomb`) | **yes** — EE completion ends the match | **yes**, no player-count gate on the path | `zm_tomb_ee_main.gsc:230-247`, notified at `:246` |
| Mob of the Dead (`zm_prison`) | **yes** — "Pop Goes the Weasel" final showdown ends the match | **no**, co-op only | `zm_prison_sq_final.gsc:672`, gated at `:267` and `:386` |
| TranZit (`zm_transit`) | no — quest only notifies `transit_sidequest_achieved` | – | `zm_transit_sq.gsc:934` |
| Die Rise (`zm_highrise`) | no — quest only notifies `highrise_sidequest_achieved` | – | `zm_highrise_sq.gsc:714` |
| Buried (`zm_buried`) | no — quest notifies `buried_sidequest_achieved`, sets the Maxis/Richtofen completion flag and hands out rewards; the match continues | – | `zm_buried_sq.gsc:378-396`, rewards at `:431` |
| Nuketown (`zm_nuked`) | no — no `end_game` producer at all in the zone | – | `grep -rn end_game source/zm_nuked*` → empty |

Two secondary voluntary exits exist only through the pause menu; both are
already covered by the mod (see [Impact](#impact-on-save--quit)).

## Origins: the retail solo case

Path, end to end:

- `maps/mp/zm_tomb_ee_main.gsc:49` registers the side quest
  `little_girl_lost` with `::complete_sidequest` as the framework's
  `complete_func`.
- The eight steps declare themselves as stages
  (`zm_tomb_ee_main_step_1..8.gsc:11..16`), the last one calling
  `stage_completed( "little_girl_lost", ... )` (`step_8.gsc:66`).
- The framework fires the completion callback when every declared stage is
  complete: `_zm_sidequests.gsc:882-883`
  (`sidequest thread [[ sidequest.complete_func ]]()`).
- `complete_sidequest()` (`zm_tomb_ee_main.gsc:230`) then does, in this order:
  - `:232` `level.sndgameovermusicoverride = "game_over_ee"`
  - `:236-240` `freezecontrols( 1 )` + `fadetoblackforxsec( 0, 5, 0.5, 0, "white" )`
    per player
  - `:241` `playsoundatposition( "zmb_squest_whiteout", ... )`
  - `:243` `level.custom_intermission = ::player_intermission_ee`
  - `:244` `level setclientfield( "ee_ending", 1 )` (registered as a world
    clientfield at `:29`)
  - `:246` `level notify( "end_game" )`
- `player_intermission_ee()` (`:300`) is the ending screen and it notifies
  `_zombie_game_over` (`:307`), i.e. the engine's own game-over HUD state — the
  ending and a death present the same screen family.

Solo reachability: no `players.size`, `is_solo` or `forever_solo` gate appears
anywhere in `zm_tomb_ee_main*.gsc` (the only player loop is `:360`, a per-player
loop, not a minimum count). The stage predicates are the gates (all four staffs
crafted/upgraded/placed, the mech-zombie fight, the Maxis drone, souls, the
quadrotor), and those are the known solo-attainable Origins steps. **Not run in
game** — see [Unverified](#unverified).

There is a second, **dev-only** caller of `complete_sidequest()` at `:497`,
inside the `/# ... #/` block opened at `:434` and closed at `:510`
(`watch_devgui_ee_main`, driven by the debug dvar `ee_main_end_level`, registered
as a devgui command at `:427`). It is compiled out of retail behaviour and must
not be cited as the retail trigger.

## Mob of the Dead: real, but co-op only

The ending sequence is real and it terminates the match, but solo cannot enter
it:

- `zm_prison_sq_final.gsc:267` — `if ( players.size > 1 )` guards the
  Arlington presence check that arms the afterlife flight trigger; the `else if`
  at `:283-287` force-disables that trigger in solo.
- `:386` — `if ( players.size < 2 ) continue;` in `final_flight_trigger()`
  refuses the boarding attempt outright with one player.
- `final_flight_player_thread()` sets `level.final_flight_activated = 1` at
  `:442` and calls `stage_final()` at `:505`; `stage_final()` is only called
  from that thread. So in solo the whole final phase is unreachable.
- The showdown then ends with the ending message and fade
  (`:619-624` good ending, `:637-642` bad ending,
  `create_ending_message( &"ZM_PRISON_GOOD" / &"ZM_PRISON_BAD" )`,
  `sndgameovermusicoverride = "game_over_final_good" / "game_over_final_bad"`)
  and `:672` `level notify( "end_game" )`.

`level.final_flight_activated` has exactly one retail writer, `:442` (the other,
`zm_alcatraz_sq.gsc:290`, sits inside the devgui `alcatraz_final_battle`
watcher). The normal plane trip to the bridge — the Pack-a-Punch route, which
*solo* does use — runs `plane_boarding_thread()` and never sets it
(`zm_alcatraz_sq.gsc:1183+`, `on_a_plane = 1` without the final-flight flag).

## Impact on Save & Quit

The mod's contract is already the right one and needs no code change:

- `mod/_savequit_integration.gsc:489-492` (`host_ended`) treats
  `level.host_ended_game` as the *only* voluntary-exit marker, and
  `final_death()` (`:494+`) destroys the save for any `end_game` that does not
  carry it. Neither ending above sets `host_ended_game`: Mob's `stage_final`
  and Origins' `complete_sidequest` notify `end_game` bare, exactly like the
  death paths (`_zm.gsc:1284`, `:1518`, `:4295`, `:4308`, `:5423`).
- Consequence: finishing the Origins EE in a v1 run **destroys that map's
  save**, which is what `docs/SPEC-v1.md:323` already prescribes ("treated
  exactly like a game over: save destroyed"). No implementation gap, only the
  confirmation that the row is no longer conditional.
- No capture guard is needed for the Origins ending either: it freezes controls
  and notifies `end_game` within `wait_network_frame()`
  (`zm_tomb_ee_main.gsc:245-246`), so an inter-round boundary cannot be reached
  after it; and any boundary write that did land in that final frame is
  destroyed one notification later by `final_death()`.
- The Mob guard `refuse:prison-final-flight`
  (`mod/_savequit_prison_afterlife.gsc:66`, predicate
  `level.final_flight_activated == 1`) stays correct but is **unreachable in
  solo v1**: it can only fire in a co-op game. It costs nothing and keeps the
  co-op path honest if v1 ever grows; it is not evidence of a solo ending.

Menu-based voluntary exits, for completeness (both out of this question, both
already handled or scoped):

| Path | Script | Mod status |
|---|---|---|
| Pause menu quit / "End Game" (non-splitscreen PC) | `_zm_gametype.gsc:1661-1671`: sets `level.host_ended_game = 1` at `:1669`, notifies `end_game` at `:1671` | handled: `host_ended()` keeps the save |
| Splitscreen "endgame" menu response | `_zm_gametype.gsc:1625-1639`, same flag at `:1637` | handled by the same predicate |
| Pause menu "Restart Level" | `_zm_gametype.gsc:1646-1652` → `missionfailed()` (engine builtin, no GSC body in any extracted zone) | **not proven**: no `end_game` notify is visible in script; see Open items |

Modes that have their own win/loss endings are all multiplayer and out of v1
scope: `zcleansed.gsc:601` (`registertimelimit( 0, 1440 )`) → `:608` `end_game`,
`zgrief.gsc:121`, `zmeat.gsc`, and `_zm_game_module.gsc:305` (encounter/Grief
winner). None of them is on the solo classic path.

## Reproduce

```sh
cd <worktree>
Z=/home/elo/SSD2TB/Games/pluto_t6_full_game/zone/all
python3 tools/gsc_sources.py \
  --unlinker <OAT>/Unlinker --gsc-tool <gsc-tool>/gsc-tool --timeout 300 \
  --output artifacts/gsc-maps \
  $Z/zm_prison.ff $Z/zm_transit.ff $Z/zm_buried.ff $Z/zm_highrise.ff $Z/zm_nuked.ff $Z/zm_tomb.ff
python3 tools/gsc_sources.py ... --output artifacts/gsc-mapspatch \
  $Z/zm_prison_patch.ff $Z/zm_buried_patch.ff $Z/zm_transit_patch.ff \
  $Z/zm_highrise_patch.ff $Z/zm_nuked_patch.ff $Z/zm_tomb_patch.ff \
  $Z/zm_transit_dr.ff $Z/zm_transit_dr_patch.ff
python3 tools/gsc_sources.py ... --output artifacts/gsc-patchzm $Z/patch_zm.ff $Z/common_zm.ff
```

Tool versions and digests verified against `research/tooling.md` before use:

| Tool | Version | SHA-256 |
|---|---:|---|
| OAT Unlinker | 0.34.0 | `f8a60b5bda51fa3e7eb2dda6494b42b2e7c6298b0fe1894d75db0c8eee660c22` (archive) |
| xensik gsc-tool | 1.6.2.364 | `ccd9f5062eccb26fe798f9a4d89bef71c019602aa2b90a4edd67011e2dcaf0b8` (archive) |

Runs: `zm_*` zones 153 scripts / 0 errors, `zm_*_patch` + `zm_transit_dr` zones
802 scripts / 4 errors — all four are the two `.gsh` include headers
`maps/mp/zm_tomb_giant_robot.gsh` and `maps/mp/zombies/_zm_ai_mechz.gsh`
(disasm and decomp both refused, `manifest.json` → `errors`); every `.gsc`
cited above decompiled and is present under `source/<zone>/maps/mp/`, and
`patch_zm` + `common_zm` ran 209 scripts / 0 errors.

The map entry and quest scripts (`zm_tomb_ee_main*`, `zm_prison_sq_final`,
`zm_buried_sq*`, `zm_transit_sq`, `zm_highrise_sq`) exist **only** in the map
`_patch.ff` zones, not in `patch_zm.ff`. The three core files this document
cites (`_zm.gsc`, `_zm_gametype.gsc`, `_zm_sidequests.gsc`) are byte-identical
between `patch_zm.ff` and `zm_transit_dr_patch.ff` (5425, 1933 and 1079 lines,
`diff -q` clean), so the line numbers hold whichever zone loads last.

## Unverified

- **No in-game run.** Everything above is script evidence. The Origins ending
  firing `end_game` in a real solo match of this Plutonium build, and the save
  actually disappearing from disk, are untested.
- Solo attainability of the Origins EE is inferred from the absence of a
  player-count gate and the stage predicates being per-player work; it is not a
  playtest.
- `missionfailed()` (pause menu "Restart Level") is an engine builtin with no
  GSC body in the 209 core scripts or the map zones. Whether the engine emits
  `end_game` for it — and therefore whether `final_death()` runs — is unknown.
- The Android port (T6Requiem) was not probed. It ships the same script assets;
  the *engine* side of `end_game`, of `_zombie_game_over` and of
  `missionfailed` is not covered by this document.
- Modded maps are not covered: a map that ends a match with something other
  than `end_game` (a bare `exitlevel()`, a custom intermission that keeps the
  level alive) would bypass the destruction rule entirely.

## Open items (also in `notes/BACKLOG.md`)

1. **Menu "Restart Level" vs the boundary save.** `_zm_gametype.gsc:1646-1652`
   calls `missionfailed()`, which is not script-visible. If it ends the level
   without `end_game`, the last boundary save survives and `map_start` would
   find a replayable save on a level the player asked to restart from scratch.
   Experiment: pause menu → Restart Level on a map with a committed save, then
   read the save bank and the mod's journal.
2. **In-game confirmation of the Origins ending.** One solo run to the EE end,
   checking `end_game` in the journal, the `game_over_ee` music, and that the
   map slot is empty afterwards.
