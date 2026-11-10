# Phase banner accuracy and an invulnerability indicator

Owner: task t_29322312 (2026-11-10). Research and design only: no code changed,
nothing deployed, no game launched. Baseline: `main` at `14d4e9e`. The code card
that follows takes section 7 as its input.

Request (elo, 2026-11-10): the LOADING / LOADED banner "sometimes appears too
early, too late, not accurate"; add a clean indicator of whether the player is
invulnerable, "a text like loading/loaded with (invincible) below it".

## 1. Decision

1. **LOADING ends on the gate's completion, not on the first button press.**
   The end condition becomes `isdefined(level.sq_map_start_complete)`, set by
   `mod/_savequit_main.gsc:127` right after `map_start()` returned (`:107`), in
   the frame where stock gives the controls back (`_zm.gsc:3400-3411`). The
   input test `interacted()` and the 16 s deadline stop being end conditions. A
   60 s fail-open bound clears the line **without** saying LOADED.
2. **The invulnerability state cannot be read from the engine** on either build
   (section 4). The indicator displays the state the mod holds
   (`level.sq_gate_protected*`, `level.sq_boundary_protected*`), and it only
   says "(invincible)" while no observable event can have revoked it. When in
   doubt it says nothing. It may under-report. It must never over-report.
3. **One HUD element, reused.** The existing phase element
   (`mod/_savequit_hud.gsc:554`) carries a composed text: the phase line, plus
   a second line `(invincible)` while the claim holds, or `INVINCIBLE` alone
   when no phase is live. Zero new elements: the per-client owned maximum stays
   25 of the 31-slot category (section 6.1).

## 2. Phase banner: what each line measures today

### 2.1 Every call site

| Site | Text / kind | Deadline passed | Ends on | What it really measures |
|---|---|---|---|---|
| `mod/_savequit_provider.gsc:185` (`hold_choice`, after the panel closed at `:174`) | `LOADING...` / `loading` | `gettime() + 16000` | `hud.gsc:579`: deadline **or** first press of attack/aim/use/frag/melee (`hud.gsc:601-609`) | "16 s of game time since the intent was decided, or a button was down". Neither the map callback (`main.gsc:106`) nor the restore (`main.gsc:107`) is consulted. |
| `mod/_savequit_hud.gsc:581` (`status_tick`) | `LOADED` / `loaded` | `now + 2000` | `hud.gsc:584-588` deadline | "The LOADING rule above fired", not "the restore is done". |
| `mod/_savequit_main.gsc:225` (`sq_boundary_prompt_arm`) | `AIM + MELEE TO SAVE` / `prompt` | `level.sq_boundary_until` (15 s, `:197`, `:220`) | deadline, or `sq_boundary_prompt_disarm` `:260-269` | Accurate: the banner and the window share one deadline and one disarm. |
| `mod/_savequit_main.gsc:308` (`sq_on_round_boundary_begin`) | `SAVING...` / `saving` | `gettime() + 600000`, replaced after the write by `gettime() + save_hold_ms()` = 10 s (`:318-319`, `integration.gsc:604`) | deadline; cleared at once on a refused save (`:322`) | Accurate by construction: raised one frame before the synchronous write (`main.gsc:77-80`), re-armed when it returns. |

`hud.gsc:552` and `:568-571` drop any line while the panel is open (`is_open`).
`status()` can therefore not be blocked at `provider.gsc:185`: the panel closes
before its select callback runs (`hud.gsc:289-295`).

### 2.2 The defects, with the exact line

**Too early, E1 (main cause): `mod/_savequit_hud.gsc:579`, `interacted(player)`.**
Any of the five buttons ends LOADING, whatever the gate is doing.
- The choice itself is a press of USE or MELEE (`_savequit_input.gsc:42,44`),
  emitted on the rising edge (`_savequit_input.gsc:94-99`). The read OR-s the
  current and the previous button word (`_savequit_entry.gsc:19-21`), so a tap
  stays true for at least two frames.
- `hold_choice` wakes at most one 50 ms wait after the intent changed
  (`provider.gsc:165-172`), raises LOADING (`:185`), and the entry loop ticks
  `status_tick` every 50 ms in parallel (`mod/main.gsc:60-91`, `:85`). The
  confirming press is therefore likely still down on the first tick: LOADING
  turns into LOADED before the map callback (`main.gsc:106`) and the restore
  (`:107`) have even started. Likely, not measured: experiment 1.
- Any later press during the callback or the restore does the same. Freezing
  does not stop it: the buttons stay readable under `freezecontrols(1)`
  (`research/gsc-input-and-pause.md:412-413`, PC runtime in `input-probes.md`).
- The offline test `tools/lib/gsc_storage_tests.py:133-140`
  (`test_loading_banner_yields_to_the_first_input_before_its_deadline`)
  encodes this behaviour as intended; it passes on `14d4e9e` (run 2026-11-10,
  5/5 status tests OK).

**Too early, E2 (rare): `mod/_savequit_provider.gsc:185`, deadline counted from
the choice.** If the map callback plus the restore take more than 16 s of game
time, `hud.gsc:574,579` shows LOADED while `map_start()` is still running.
The one measured timeline has 1150 ms from the first panel input to the gate
exit (`research/RECON.md:1635-1638`), so this branch is not the usual one.

**Too late, L1 (main cause): the same 16 s deadline, `provider.gsc:185` with
`hud.gsc:574`.** Without one of the five buttons, LOADING stays 16 s after the
choice, long after the restore ended. Moving or looking does not count: no
axis or direction read exists on either build (`_savequit_input.gsc:16-18`),
and walking is the most natural first action.
- Measured run (`RECON.md:1635-1638`): gate exit 1150 ms after the input, so
  about 14.85 s of LOADING over a game the player already controls.
- Port, Nuketown, 2026-11-10 campaign
  (`/home/elo/.hermes/evidence/t6-savequit-2026-11-10-campagne/dlc5_games_mp.log:71532-71595`):
  gate entered at 2050, `initial_blackscreen_passed` seen at 7300, the
  adapter's replay (`sq_nk|12|7350|resume`, emitted inside `map_start`,
  `_savequit_nuketown_machines.gsc:683`) at 7350. The choice is between 2050
  and 7350, so the banner deadline is between 18050 and 23350: 10.7 to 16 s of
  LOADING after the replay, without input.

**Missing, G1: no LOADING when the intent was decided before the gate.**
`hold_choice` returns 0 at `provider.gsc:158` when `rt.intent != "none"`, so
a launch that arrives with an intent restores with no banner at all.

**Stale, G2: `mod/main.gsc:50-56`.** `end_game` clears the prompt banner (only
kind `prompt`, `main.gsc:266-268`) and the notice, but not a LOADING, LOADED or
SAVING line. The entry loop dies on `end_game` (`main.gsc:62`), so such a line
can no longer expire. Minor for the phases, blocking for the indicator.

Cosmetic: the comment at `hud.gsc:76` says "30 units above the centre" for
`status_y() = -70`.

### 2.3 The freeze

The comment at `hud.gsc:546-548` says game time does not advance while the
engine is frozen. `RECON.md:1633-1634` states the same for the latency run; the
mechanism (no server frame, no `level.time` step, no script resume:
`gsc-input-and-pause.md:443-444`) is structural, not measured. Consequences:

- During a stall nothing in GSC runs, so no rule can end or update a line
  there. The last drawn frame stays (`hud.gsc:540-544`). That is the only
  reason the banner "survives" the freeze; it is not a measurement of it.
- A deadline-based LOADING cannot measure a stall either: it only shifts. Under
  the new rule (section 1) LOADING no longer depends on a deadline, except the
  fail-open bound.
- Open: whether the server catches up `level.time` after a long stall (section
  9). If it does, a deadline expires right after the stall. The new design only
  keeps deadlines where the clock also drives the thing being shown (LOADED's
  2 s, the 20 s and 10 s protection windows), so the line and the release stay
  consistent either way.

## 3. What can say "the player has the game back"

Every name below was looked up in both builtin tables. Line numbers:
`G` = `research/evidence/guest-server-builtins.tsv` (Android aarch64 guest),
`P` = `research/evidence/pc-builtins.tsv` (PC i386), with the JSON line in
`guest-builtins.json` / `pc-builtins.json`.

| Candidate | Registration | Pure GSC? | What it proves | Verdict |
|---|---|---|---|---|
| `level.sq_map_start_complete` | mod field, `main.gsc:127` (`:141` on a refused gate) | yes | `map_start()` returned (`:107`), so the restore, including any adapter yield, is over; in the same thread and frame, stock unfreezes the controls (`_zm.gsc:3400-3411`). Already read by `_savequit_latency.gsc:106` and `_savequit_nuketown_schedule.gsc:146,153`. | **Adopted** as the LOADED trigger. |
| `level.flag["initial_blackscreen_passed"]` | stock flag, set at `_zm.gsc:276` after the intro fade and the unfreeze at `:265` | yes (field read, as `_savequit_nuketown_schedule.gsc:224`) | Intro over. Observed on the port at 7300 ms (campaign log `:68187`, `:71090`). Not a restore signal. | Not needed: on TranZit the callback waits for it before the restore (`world-ready-signal.md:71`). Kept as a diagnostic. |
| `arecontrolsfrozen` | `G:932` `PlayerCmd_AreControlsFrozen 0x862cd0`, json 17799; `P:932` `0x8270f0`, json 13128 | yes, if its return means what its name says | Would read the engine's frozen bit set by `freezecontrols` (`G:930`, `P:930`). No stock script uses it in the extracted trees (grep, 0 hits); handler body not inspected. | Candidate for experiment 3, not adopted. |
| `isswitchingweapons` | `G:825` `0x87302c`, json 9175/16301; `P:825`, json 11630 | yes | Unknown coverage of the weapon raise (`world-ready-signal.md:75`). | Rejected. |
| `aretexturesloaded` | `G:81` routed to `Scr_isPC() 0x4d3410`, json 1111; `P:81`, json 1214 | yes | Shared handler, return semantics unknown (`world-ready-signal.md:69`). | Rejected. |
| First gameplay input (`interacted`) | `usebuttonpressed` and co. (`_savequit_input.gsc:4-14`) | yes | Only that a finger is down, also while frozen. | **Removed** as an end condition (defect E1). |
| Client presentation done (second weapon raise, streaming) | none found | no | Would need a client-load handshake; none is registered (`world-ready-signal.md:7-12`, `:146-148`). | Out of reach in GSC. LOADED means "the restore is done and the server gave control back", not "the client finished streaming". |

## 4. Can the invulnerability be read?

No, on either build.

- **No getter.** Searching `invulner|godmode|demigod|takedamage` in both JSON
  tables finds only the two setters: `enableinvulnerability` (`G:1050`
  `PlayerCmd_EnableInvulnerability 0x86c28c`, json 19451; `P:1050` `0x828b00`,
  json 14780) and `disableinvulnerability` (`G:1051` `0x86b410`, json 19465;
  `P:1051` `0x828b70`, json 14794).
- **`isgodmode` is a release stub.** It is registered (`G:429`, json 5983;
  `P:429`, json 6086), but its handler is shared with `is_ps3`, `is_xenon`,
  `is_wiiu`, `ispregameenabled` and `shouldmonitorai` on both builds (`G:429-439`
  handler `0xa15b3c`, named `PlayerCmd_buttonPressedDEVONLY`; `P:429-439`
  handler `0x857ff0`). A handler shared with `is_xenon` on PC cannot return a
  per-player invulnerability state. Its stock callers test the dev god cheat
  (`zm_transit_bus.gsc:1527`, `zm_moon_teleporter.gsc:27`).
- **No entity or client field.** `guest-entity-fields.json` has `health` (line
  4) and `maxhealth` (18); `guest-client-fields.json` has `maxhealth` (49).
  Nothing about invulnerability or `takedamage`.
- **Stock HUD consumes nothing.** The stock flag `player_is_invulnerable`
  (`_zm_playerhealth.gsc:112-116`, `:248-286`) is the regeneration shield
  timer set by `playerinvul()`; no `enableinvulnerability` call touches it.
  Using it would show a different concept.

Consequence: the indicator shows the mod's own bookkeeping, and the design must
make that bookkeeping impossible to over-claim.

## 5. Every path that sets or ends the protection

### 5.1 Mod paths (complete: `grep -n invulnerab mod/` finds only these)

| # | Path | Engine call | Mod state | Indicator must |
|---|---|---|---|---|
| S1 | Gate entry with a player, `main.gsc:84-96` | `enableinvulnerability` `:94` | `sq_gate_protected = 1` `:95`, no `until` | claim (hidden anyway while the panel is open, `hud.gsc:568`) |
| S2 | Resume decided, `main.gsc:113-116` | none | `sq_gate_protected_until = now + 20000` | claim until `until` |
| S3 | Boundary save, `main.gsc:299-304`, only when neither flag is set | `enableinvulnerability` `:301` | `sq_boundary_protected = 1`; `until = now + 10000` after the write `:317` | claim until `until` |
| R1 | Gate ends with any other intent (`new_replace`, `new_nosave`, `none`), `main.gsc:117-122` | `disableinvulnerability` `:120` | `sq_gate_protected` undefined | stop, same frame |
| R2 | Gate window over, `main.gsc:160-167` | `disableinvulnerability` `:164` | both gate fields undefined | stop, same tick |
| R3 | Boundary window over, `main.gsc:172-180` | `disableinvulnerability` `:176` | both boundary fields undefined | stop, same tick |

Every engine call is paired with its field write in the same function, and no
field is cleared without the call. The refused session never reaches S1/S3:
init refusal arms nothing (`main.gsc:32-38`), gate refusal returns before `:94`
(`:81-82`), boundary begin returns at `:296`. No player at the gate means no S1
(`:85`).

### 5.2 Paths the mod does not see

| Path | Reachable in solo classic? | Effect on truth | Rule |
|---|---|---|---|
| Out of playable area, `_zm.gsc:1521`: `disableinvulnerability`, then `dodamage(health + 1000)` | yes | engine no longer invulnerable while the mod flag is set | the down/death that follows in the same frame is observable: latch `void` |
| Who's Who, `_zm_chugabud.gsc:384` enable, `:433` (`chugabud_fake_revive`) disable | Die Rise, Buried | `:433` strips the mod's protection | entered from `chugabud_laststand` (`:35-44`), i.e. a down: latch `void` |
| Map fake deaths (`zm_nuked.gsc:352`, `zm_highrise.gsc:699`, `zm_buried.gsc:975`, `zm_prison.gsc:626`, `zm_transit.gsc:2098`), `player_fake_death` `_zm.gsc:4770` | yes | stock enables, then the game ends | `end_game` clears the line (G2 fix) |
| Turned (`_zm_turned.gsc:149,224`), Meat (`zmeat.gsc:210`), host migration (`_hostmigration.gsc:66,208`) | no (refused or not solo, SPEC §6) | n/a | none |
| Death | solo death is `end_game` (`main.gsc:13-15`) | game over | clear on `end_game` |
| Map change / restart | level struct and HUD die with the level (`HudElem_DestroyAll` from `G_ShutdownGame`, `panel-hud-static-audit.md:153-157`) | fresh level, flags undefined | none |
| Entry loop dead (`zombie-spawn-hold.md:183-185`) | only on a script error | R2/R3 never run: the player stays invulnerable; the indicator stops updating and keeps showing the claim | the frozen claim is true: release and indicator share the loop |

`zombie-spawn-hold.md:183-185` still describes the code correctly: R2 and R3
have a single caller, `mod/main.gsc:66`, inside `sq_watch_entry`. Its line
references (`:101-106`, `:128-139`) are stale; the current ones are
`main.gsc:113-123` and `:156-182`. That file belongs to another task and is not
edited here.

Side effect noted for `notes/BACKLOG.md`, not part of this design: R2/R3 call
`disableinvulnerability` blindly, so a mod window ending inside a stock
invulnerable sequence (Who's Who revive, a fake death) removes the stock
protection too.

### 5.3 Failure direction

The indicator says `(invincible)` only when all of these hold, else it says
nothing:

1. a mod window is open: `sq_gate_protected` or `sq_boundary_protected` is
   defined, and its `until` is undefined or `now < until`;
2. the window has not been voided: no tick since S1/S3 saw the player dead or
   in last stand (`player.laststand`, the stock flag already read by
   `main.gsc:275-279`). The latch is never cleared inside a window: after a
   solo Quick Revive self-revive, the stock path that caused the down may have
   removed the invulnerability, so the claim does not come back;
3. the player is alive and not in last stand now;
4. the panel is closed (the panel owns the screen; hiding is the safe side);
5. `end_game` has not fired.

Rejected alternative: re-calling `enableinvulnerability` every tick to make
the claim true by force. That changes gameplay (it would fight the stock kill
in 5.2) for a HUD feature.

## 6. Indicator design

### 6.1 Budget

Owned elements per client today: the panel pool, built once at the first open
and kept with alpha 0 afterwards (`hud.gsc:111`, `:466-481`), is
`pool_limit() = 15 + perk_slots() = 23` (`hud.gsc:330`, `:331-345`); the notice
1 (`hud.gsc:516`); the phase line 1 (`hud.gsc:554`). Maximum 25 of the 31 per
category per client (`panel-hud-static-audit.md:120-131`; stock occupancy
unknown, `:188`). The copy filter reports owner, client state, category and
mask tests, no alpha test (`android-hud-pool-probe.md:16-23`), so the hidden
pool probably counts (inference).

- Reuse (chosen): +0, stays at 25.
- A separate `(invincible)` element: +1, 26, leaving 5 for stock and the map.
  It would allow a smaller font, but costs budget for nothing measurable.

### 6.2 Text and colour (closed set, 9 strings)

| Phase | Claim | Text | Colour |
|---|---|---|---|
| `loading` | 0 / 1 | `LOADING...` / `LOADING...\n(invincible)` | amber `(1, 0.82, 0.35)` |
| `loaded` | 0 / 1 | `LOADED` / `LOADED\n(invincible)` | green `(0.35, 1, 0.45)` |
| `saving` | 0 / 1 | `SAVING...` / `SAVING...\n(invincible)` | amber |
| `prompt` | 0 / 1 | `AIM + MELEE TO SAVE` / same + `\n(invincible)` | amber |
| none | 1 | `INVINCIBLE` | light blue `(0.55, 0.85, 1)` (proposed) |
| none | 0 | element destroyed | |

- Multi-line text is already used in shipped HUD (`provider.gsc:229-230`).
  The first line sits on the anchor and the block extends downward
  (`panel-text-scale.md:230-239`), so LOADING/LOADED do not move when the
  second line appears. At fontscale 1.5 the second line lands near y = -47
  (15 units per line at scale 1, a declared input, `hud-provider.md:95`); the
  stock match-start banner title is at -40 (`hud.gsc:69-72`). Whether both are
  ever on screen together is checked in experiment 2.
- No countdown: every distinct `settext` string may take an engine string slot
  (`HECmd_SetText` `G:782 0x7adac4`, body not inspected). The set above is
  constant.
- No `PrintLine` / `println` / `iprintln` (SPEC §1.1, `mod/main.gsc:8`).

### 6.3 State machine (pure, offline-testable)

Phase step, evaluated each tick (`now`, `complete = isdefined(level.sq_map_start_complete)`):

```
loading:  complete                    -> loaded, until = now + 2000
          now - started >= 60000      -> none   (fail-open, never says LOADED)
          else                        -> loading
other:    defined(until) && now >= until -> none
          else                        -> unchanged
```

Claim: section 5.3, computed from `level.sq_gate_protected(_until)`,
`level.sq_boundary_protected(_until)`, `level.sq_guard_void`, `isalive`,
`player.laststand`, `is_open`.

Raising LOADING: keep `provider.gsc:185` (every intent decided at the panel,
since the line now ends at the real gate exit); add one raise in
`sq_map_start_hold` after `hold_choice()` when it returned 0 and
`rt.intent == "resume"` (fixes G1). `started = gettime()` at the raise.

### 6.4 No flicker, no stuck line

- One element for the whole sequence: created when the composed text is not
  empty, destroyed only when it becomes empty. LOADED -> INVINCIBLE is a text
  change, not a destroy/create.
- `settext` only when the text changes (as `confirmation_tick`, `hud.gsc:520-526`).
- Tick order: `sq_gate_release_tick` is the first call of the loop
  (`main.gsc:66`) and the HUD tick comes later with the same `now`
  (`main.gsc:71`, `:85`). The tick that calls `disableinvulnerability` is the
  tick that drops `(invincible)`. The order must stay that way.
- Freeze: nothing runs, the last frame stays. Damage is not processed by a
  frozen server either, so a frozen `(invincible)` is not a false promise.
- `end_game`: `sq_watch_end_game` clears the line (G2).

## 7. Input for the code card

Files and ordered steps, each with its check:

1. `mod/_savequit_status.gsc` (new, pure, no engine call): `phase_step`,
   `guard_claim`, `compose`, constants `loading_bound_ms() = 60000`,
   `loaded_hold_ms() = 2000`. Check: offline tests of section 8.1 pass.
2. `mod/_savequit_main.gsc`: set `level.sq_guard_void = undefined` at `:95` and
   `:302`; latch it at the top of `sq_gate_release_tick` when a window is open
   and the first player is dead or `laststand`. Raise LOADING for a pre-decided
   resume after `hold_choice()` (G1). Check: `session_guard_tests.py` and the
   boundary tests (`gsc_storage_tests.py:1417+`) still pass; new latch test.
3. `mod/_savequit_hud.gsc`: `status_tick` uses `phase_step` + `guard_claim` +
   `compose`; remove `interacted()` (`:601-609`) and its use at `:579`; record
   `level.sq_status_started` in `status()`. Check: `hud_lint.py` updated,
   14 tests plus new ones pass.
4. `mod/main.gsc:50-56`: `status_clear` on `end_game`. Check: lint asserts the
   call is present.
5. `tools/lib/gsc_storage_tests.py`: replace `:133-140` (it encodes E1) with
   the tests of 8.1; adapt `:119-131` (LOADED now follows completion).
6. `tools/lib/gsc_offline.js` `op === 'status'` (`:1217-1235`): add
   `complete`, `gate`, `boundary`, `alive`, `laststand` event fields and a
   `use`/`melee` press, return `text`.
7. `notes/BACKLOG.md`: the blind-disable side effect of 5.2.
8. Build (`tools/build_mod.sh`), then the in-game check of 8.2.

## 8. Verification plan

### 8.1 Offline (no engine)

Through the existing `op: 'status'` harness (`gsc_offline.js:1217`) and the
gate harness (`gsc_offline.js:1480-1495` already returns `invulnerable`):

1. A press of USE, MELEE or attack during LOADING keeps `LOADING...` (E1 gone).
2. LOADING without completion stays LOADING past 16 s and clears at 60 s with
   no `LOADED` step (E2/L1 gone, fail-open).
3. Completion at tick t gives `LOADED` at t and none at t + 2000, whatever the
   presses.
4. Resume path: `invulnerable` and `(invincible)` are equal on every tick from
   gate entry to release; at the release tick both drop together.
5. NEW GAME path: no `(invincible)` after the gate tick (R1).
6. `laststand = 1` for one tick inside the window: `(invincible)` disappears and
   does not return when `laststand` goes back to 0, while `invulnerable` (mock)
   may still be 1 (under-report allowed, over-report never).
7. Boundary save: `SAVING...\n(invincible)`, then `INVINCIBLE` alone, then
   nothing at write + 10 s.
8. Panel open: nothing drawn; closed again: the claim comes back if still valid.
9. `end_game`: element destroyed.
10. Text set: every produced text belongs to the 9 strings of 6.2; `settext`
    is called once per text change.

Invariant asserted over every generated step: `claim == 1` implies
`invulnerable == 1` in the mock.

### 8.2 In game (Android, after the code card)

Gesture for elo, Nuketown solo, a save at round >= 2:

1. Launch, choose RESUME by **holding** USE for about one second.
   Expected: `LOADING...\n(invincible)` until the moment the player can move,
   then `LOADED\n(invincible)` for 2 s, then `INVINCIBLE` alone, gone about
   20 s later. Holding the button must not turn LOADING into LOADED earlier.
2. Same launch, choose with a tap, then only walk (no button).
   Expected: LOADED appears when movement is possible, not 16 s after the tap.
3. Finish the round, AIM + MELEE to save.
   Expected: `SAVING...\n(invincible)`, then `INVINCIBLE`, gone 10 s after the
   freeze ends.
4. A NEW GAME launch: never `(invincible)` after the panel closes.

Capture: screen recording, plus `mods/DLC5/games_mp.log` and
`players/config_zm.cfg` pulled read-only.

## 9. Evidence

- Mod source at `14d4e9e`: `mod/_savequit_hud.gsc:39-42,76-82,111,330-345,466-481,500-609`;
  `mod/_savequit_main.gsc:77-130,156-182,211-324`; `mod/main.gsc:8,27-91`;
  `mod/_savequit_provider.gsc:153-187,272-290`; `mod/_savequit_input.gsc:16-18,40-44,94-99`;
  `mod/_savequit_entry.gsc:19-21`; `mod/_savequit_integration.gsc:167-193,604`;
  `mod/_savequit_nuketown_schedule.gsc:146-153,224`; `mod/_savequit_nuketown_machines.gsc:683`.
- PC stock source (`artifacts/pc-round-source-recovered/source/patch_zm/`,
  `_zm.gsc` SHA-256 `eecd7660…e4f0ce`): `_zm.gsc:220-276` (intro, unfreeze at
  265, flag at 276), `:298` (freeze), `:343`, `:1521`, `:3399-3411`, `:4770`;
  `_zm_chugabud.gsc:35-44,384,433`; `_zm_playerhealth.gsc:112-116,248-286`;
  `gametypes_zm/_hostmigration.gsc:66,208`.
- Map sources: `artifacts/map-compatibility/source/*/maps/mp/zm_*.gsc` fake
  deaths cited in 5.2; `artifacts/deployed-replay-transit/source/zm_transit_patch/maps/mp/zm_transit_bus.gsc:1527`.
- Builtin tables: `research/evidence/guest-server-builtins.tsv` rows 81, 429-439,
  782, 825, 930, 932, 1050, 1051; `research/evidence/pc-builtins.tsv` same
  rows; `guest-builtins.json` lines 1111, 5983, 9175, 16301, 17771, 17799,
  19451, 19465; `pc-builtins.json` lines 1214, 6086, 11630, 13100, 13128,
  14780, 14794; `guest-entity-fields.json:4,18`; `guest-client-fields.json:49`.
- Runtime: `research/RECON.md:1632-1640` (latency run `20261105T104321Z`);
  `/home/elo/.hermes/evidence/t6-savequit-2026-11-10-campagne/dlc5_games_mp.log`
  lines 68132, 68187, 68733, 71035, 71090, 71194, 71532, 71587, 71595.
- Offline baseline, 2026-11-10 on `14d4e9e`: `cd tools/lib && python3 -m unittest`
  on the five `GSCStorageTests` status tests: 5 OK; `python3 -m unittest hud_lint`: 14 OK.

## 10. Unverified

- That the confirming tap is still read on the first `status_tick` after
  `provider.gsc:185` (E1 by the choice press itself). The mechanism is proven
  in code, the timing is not. Experiment 1.
- Whether the server catches up `level.time` after a long engine stall
  (section 2.3). Experiment 3.
- The return semantics of `arecontrolsfrozen` and `isgodmode` (handlers not
  inspected; the `isgodmode` rejection rests on its shared handler only).
- That `enableinvulnerability` makes a down impossible, which is what makes a
  down inside a window a sign of revocation. If false, the latch only hides
  the indicator more often (safe side).
- Whether the hidden panel pool counts toward the 31-slot copy (6.1).
- Overlap of the second line (y about -47) with any stock banner (6.2).
- Whether a script error kills `sq_watch_entry` on this port (5.2, last row).

## 11. Next three experiments

1. **Confirm the diagnosis on the current build (no code change).** Phone, the
   installed build, Nuketown solo with a save. Run A: choose RESUME by holding
   USE about 1 s. Run B: choose with a short tap, then only move the stick for
   20 s. Record the screen (`adb -s 192.168.1.134:40805 shell screenrecord
   /sdcard/sq_banner.mp4`, pulled afterwards). Expected on `14d4e9e`: in A,
   LOADED within about 0.1 s of the choice, before the Quick Revive
   recall/arrival (`sq_nk|...|resume` and `arrive` lines in
   `mods/DLC5/games_mp.log`); in B, LOADING about 16 s after the tap, while the
   player already walks. Either result contradicting this changes section 2.2.
2. **Code card verification.** After steps 1-8 of section 7: the 10 offline
   tests of 8.1 (`cd tools/lib && python3 -m unittest gsc_storage_tests hud_lint
   -v`), then the four gestures of 8.2 with a screen recording. Expected:
   LOADED on the first tick after the gate exit, `(invincible)` gone exactly
   when the window ends (20 s / 10 s of game time), never shown after a NEW
   GAME, no overlap of the second line with a stock banner on the recording.
3. **Clock and frozen-bit probe (diagnostic only).** A probe file under
   `tools/probe/hud-status/` (opt-in dvar, `logprint` to
   `mods/DLC5/games_mp.log`, no developer print) logging per entry tick
   `gettime()`, `player arecontrolsfrozen()`, `isdefined(level.sq_map_start_complete)`
   and `level.flag["initial_blackscreen_passed"]` from gate entry to 30 s
   after, and `gettime()` on both sides of a boundary save. Expected:
   `arecontrolsfrozen` 1 before the intro end and 0 after the gate exit; across
   the save freeze, a `gettime()` step of about one tick (no catch-up) or of the
   freeze length (catch-up). Decides whether `arecontrolsfrozen` can join the
   LOADED trigger and whether the 2 s / 20 s / 10 s windows lose time after a
   freeze.

## 12. Closed questions for elo

1. When LOADED has faded and the window is still open: `INVINCIBLE` alone
   (default) or `(invincible)` alone?
2. Show `(invincible)` during the save window too (default yes), or only after
   a resume?
3. Colour of the `INVINCIBLE`-only line: light blue (default), or the same
   green as LOADED?
