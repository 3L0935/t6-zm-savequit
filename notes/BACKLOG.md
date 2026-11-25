# Backlog

Out-of-scope findings and deferred decisions. Nothing here is coded without an
explicit GO.

## Carried from the Timon handoff t_677404ce (2026-11-10)

Open findings the archived Timon report could not be allowed to lose, re-measured
on `main` 14d4e9e by the 2026-11-10 audit
(`~/.hermes/evidence/t6-audit-2026-11-10/timon-blocked-2026-11-10.md` §10). Recorded
as facts, no plan attached.

- **Die Rise and the perf freeze remain untested in game**: no device trace after
  `research/evidence/die-rise-android-launch-2026-11-05.md`; the 2026-11-06 sessions
  covered Nuketown only (level B fix, `0c95efb`).
- ~~**P8 ("capacity ×2", store layer v2) is not implemented**~~ **Treated
  2026-11-11 (card t_d6c91d69)**: bank layout 2, 6016 bytes per save with zero new
  keys, named refusal `payload exceeds bank capacity (6016 bytes)`; design in
  `research/save-bank-extension.md` (wt/t_8a60606f `4298eac`), contract in
  `docs/SPEC-v1.md` §4.5. Open: device acceptance (a save over 2048 bytes across a
  cold restart, report §Next device measurements).
- **Die Rise lot 2 (springpad, Sliquifier) stays out of scope**:
  `mod/_savequit_highrise_format.gsc:10` captures only `sliquifier.bought`.
- **DLC5 extensions**: no DLC5 row in `mod/_savequit_registry.gsc` (rows: transit,
  nuketown, highrise, `:27-37`); perf P3–P8 not done (`research/perf-audit.md:330-335`).

## Deferred by the user (2026-11-01)

- **Buried: giant obstacles, the witch cycle and the time bomb** (user,
  2026-11-01).
  - The giant breaks obstacles: they behave like doors/debris, so they belong to
    the same replay family rather than a new mechanism.
  - Every 5 rounds counted from the moment the player reaches the mansion, the
    witch hands out a bonus perk. That is a **round-indexed cycle with a start
    anchor**, so the anchor (the round the player arrived) is the saved fact, not
    a counter that can be recomputed.
  - The **time bomb** sends the game back several rounds. The user's observation
    is the important part: it already does most of what a save-and-quit needs,
    except for duplicated bonuses/points and doors that stay open after the
    rewind — and some of that sloppiness is deliberate.
  - **Lead worth following at resume:** the time bomb is a stock, shipped
    "restore the world to an earlier round" implementation. Its script is the
    best available reference for which fields the game itself considers
    restorable, and for which ones it knowingly leaves drifted. Read it before
    inventing field lists for Buried.

- **In-flight state policy (decided by the user, 2026-11-01).** The stock-maps
  research says a save between rounds does not settle threads that are in flight.
  The user's arbitration, per family:
  - **Vehicle (TranZit bus): approximable.** If the bus was moving, resume it at
    its **last stop**. A restored bus in the wrong place is acceptable; a
    restored world state that contradicts the bus is not.
  - **Craft: depends on the build.** A finished buildable stays built; one that
    was not finished may fall back to the **player's inventory** (parts handed
    back) rather than trying to resume a half-finished assembly. Never leave a
    buildable in a state that neither exists nor can be completed.
  - **Quests: niche, deprioritised.** The user does not expect players to run
    easter eggs across sessions. Do not build checkpoint reconstruction for
    quest stages before the classic cases work; refuse loudly instead of
    pretending a partial quest restored.
  - Consequence: the boundary refuses only what it cannot approximate **and**
    cannot hand back safely. Everything else degrades with an explicit report,
    never silently.

- **Plutonium (PC) acceptance.** The code is already bi-target
  (`integration::detect_target`, `sq_flush` on the PC `cmdexec` path, installer
  `--target pc`), and the strongest persistence and input evidence in this repo
  came from PC runs. But the user's priority is explicit: **Android first**,
  including the **DLC5 maps**, until the phone build works cleanly on every map
  and the classic cases. PC is revisited after that, not before. Do not spend
  cycles on a PC run while a phone defect is open.

- **Map coverage on Android: all maps, DLC5 included.** Only TranZit registers
  an adapter today (`mod/_savequit_transit.gsc` via
  `_savequit_adapters::register_adapter`); every other map, stock or DLC5,
  refuses cleanly because `adapter()` finds no generic and no matching entry.
  DLC5 is not a loading problem: the mod ships as loose compiled scripts in
  `scripts/zm/` precisely because the port runs one mod at a time and DLC5 is a
  mod (SPEC §1.2). The gap is adapter coverage, not packaging.

  Correction from the user (2026-11-01): the **base survival maps are not
  separate maps**. Town, Farm, Bus Depot and Diner load `zm_transit` with a mode
  zone (`so_zsurvival_zm_transit.ff`, see `research/stock-maps.md`), so the
  TranZit adapter registers there too — the layout differs (closed areas, perks
  and doors elsewhere), the map key does not. What is unproven is whether the
  TranZit-specific `validate` parts (power model, craftables, bus) accept a
  survival state; a refusal there is clean but still a refusal. Verify on device
  through `sq_diag_map` / `sq_diag_warn` before claiming the survival zones work.

- **Maps whose world is placed by the map, not by the player** (user, 2026-11-01
  — recorded because it decides the adapter design):
  - **NukeTown** (`zm_nuked`): power is on for the whole match, and the perk
    machines and the Pack-a-Punch appear at locations chosen pseudo-randomly,
    switching at pseudo-random rounds.
  - **Die Rise** (`zm_highrise`): the perk machines are placed in the
    **elevators**, so the location is not only chosen but moves with the lift.
    Capture must record which elevator, which floor, and the machine's live
    origin; the restore has to put it back there rather than re-roll the lift.
  - **Shangri-La and Shi No Numa** (DLC5): the perk machines have several
    possible spawn slots per machine, chosen at map start.
  - Consequence: the capture must record **where each machine and the
    Pack-a-Punch actually are** (entity, origin, which slot) and which round they
    were placed for, and the restore must put them back there. Recomputing a
    placement — replaying a random roll, or assuming the stock default — is
    forbidden: the roll happened before the save and is not recoverable. This is
    the generic rule: capture observed state, never re-derive it.
  - Also a power-model consequence: a map whose power is always on must be
    captured as `built_on` and restored as conforming, never as "nothing to
    replay"; the 2026-11-01 Town run proved that a power mismatch is currently
    detected too late (after the irreversible entry, see the pitfall in memory).

- **Moon (DLC5): alternating perk and time-scaled zombies** (user, 2026-11-01).
  - No Man's Land alternates the perk machine between **Speed Cola and
    Juggernog**. The capture must record which one is standing there; a restore
    that assumes either is wrong half the time.
  - The zombies get **stronger with elapsed game time**. That makes a
    restart-stable clock load-bearing for the first time: `gettime()` is uptime
    and resets with the process, which is exactly why the schema carries
    `timestamp  "gettime();TODO:owl:restart-stable wall clock"`
    (`mod/_savequit_schema.gsc`), and `research/restart-stable-clock.md` solved
    the *write ordering* with a logical clock, not a wall clock. Restoring the
    strength needs the elapsed time to be recovered or a proven lever to set it.
    If neither exists, record the limit and refuse to claim a faithful resume
    rather than guessing.

- **DLC5 (BO1 ports): machine and PaP dependencies** (user, 2026-11-01).
  - **Der Riese**: the Pack-a-Punch is unlocked by linking the three
    teleporters; the link state, not just "PaP exists", is the saved fact.
  - **Kino der Toten**: the PaP requires linking the teleporter before use, so
    the teleporter link is part of the saved world state again.
  - The pattern is the same on every port: a machine is behind a chain of
    switches/links, and the restore has to reproduce the chain's **current**
    position, not merely the machine's presence.
  - **Nothing is inventoried here.** These mechanics live in the port's own
    script packages (`mods/DLC5/*.sabs|sabl` on the phone), which have never been
    extracted: the 209 recovered scripts in `research/gsc-sources.md` are the
    stock BO2 map patches, not the DLC5 ports. A DLC5 mechanics inventory is its
    own research task, not something to infer from BO1 habits.

- **Craftables: partial builds are not captured today** (user, 2026-11-01).
  `_savequit_capture::craftable_flags()` reads `level.buildables_built` only: a
  table of finished builds, as booleans. On every BO2 map except the survival
  ones, a buildable can be **in progress** — parts carried or inserted — and the
  whole point is to resume with the same parts already in place. The capture must
  read the per-buildable part state (and which parts are held by the player), and
  the restore must put them back, again without replaying the build animation.

## Deferred by the user (2026-10-29)

- **Pause-menu surface.** The native pause menu's Quit cannot be scripted: no
  builtin observes it, the menu is LUI, and the server script VM is frozen while
  the pause is up (`research/gsc-input-and-pause.md` §3–4). v1 keeps the stock
  Quit and puts both the save entry and the Saved Games list behind an in-world
  interaction (SPEC §3.5). A native hook that turns the pause Quit into Save &
  Quit is a v2 candidate, to be judged on its measured cost and on its fragility
  across Plutonium and port updates (`research/native-pause-hook.md`, task
  378bed41).
- **A directional mapping for the panel.** No T6 builtin reads a direction, dpad
  or axis on either target; the panel runs on a one-bit carousel over gameplay
  buttons. `mod/_savequit_input.gsc` is the single table to change if a
  directional is ever proven.
- **Rage-quit window.** Quitting during a round keeps the save from the last
  inter-round boundary, so a player can leave a dying run and reload at the
  start of the round. Accepted for v1, closed later if ever. A fix would need a
  grace window after the round start during which the save is not yet valid,
  which costs a full round replay on any legitimate crash.
- **Real unlink of save files.** T6 exposes no delete primitive. Tombstoning
  covers the product need; deleting from disk would require a native hook on PC
  (and a different one on Android). Only worth it if storage ever matters,
  which it does not at the current sizes.

## Open, not blocking

- **Panel: third weapon under a text fallback — implemented offline (2026-11-14,
  card `t_9a503c31`).** When a saved perk has no proven icon material, the panel
  now really reserves its third inventory line for the perk text: two weapon
  lines, no equipment line
  (`mod/_savequit_provider.gsc` `inventory()`, limits `weapon_max()` 3 /
  `fallback_weapon_max()` 2; `research/hud-provider.md`, "Text fallback block").
  On TranZit this is exactly the Mule Kick case, and the cost is the saved third
  weapon, normally Mule Kick's own. Pinned by
  `tools/lib/provider_tests.py::test_text_fallback_owns_the_third_weapon_line`
  with the icon-only control and the no-perk case. **Open:** runtime acceptance —
  no accepted phone frame exists for this panel (the two captures are rejected).
- **Compact three-weapon variant under a text fallback: still closed.** It needs
  a measured line height *and* glyph width first. The line height now has a ratio
  (≈ 1.53 x cap, `research/panel-text-scale.md` §1.2) and the cap is measured
  (≈ 7.8 units per fontscale unit); the glyph advance is not — the `gettextwidth`
  ladder (P5, same document §5.5) has never run. Reopen after that page, then
  re-budget the column instead of tightening the numbers by eye. The probe that
  would measure both is `tools/probe/panel-scale/zzz_sq_scale.gsc` (pages P1/P5):
  it compiles and its bytecode is fixed as of 2026-11-14 (card `t_fcd495cd`), but
  it has not run — no frame exists, so the variant stays closed.
- `tools/gsc_sources.py:175` does not save the manifest immediately if an export
  is malformed and raises, so the failure path can lose the manifest while the
  doc claims it is preserved. Raised by the review of the GSC sources task, kept
  as minor debt.
  **Resolved (2026-11-14, task t_657b5acd).** The raising call was `exports()`
  at what is now line 196: a v6 header with an unusable export table escaped
  `main()` as a `ValueError`, and the manifest on disk was still the one written
  after the listing phase. A malformed export table is now recorded as an
  `errors` entry and the run continues (raw bytes and digest kept, decompilers
  still attempted); the manifest is written by `os.replace` and flushed from
  `atexit`, so any other escaping exception also leaves it on disk.
  `tools/test_gsc_sources.py` (3 cases, fake Unlinker/gsc-tool, no game data)
  red before the fix, green after; a real `common_zm.ff` run is unchanged
  (10 scripts, 0 errors, exit 0). Documented in `research/gsc-sources.md`.
- **Voluntary end-of-match path: answered (2026-11-14, task t_2f9ed939).** Yes,
  one is reachable in solo: the Origins easter egg ends the match
  (`zm_tomb_ee_main.gsc:230-247`, `end_game` at `:246`, `game_over_ee` music and
  the `_zombie_game_over` HUD state). Mob of the Dead has one too but it is
  co-op only (`zm_prison_sq_final.gsc:386` refuses the final flight under two
  players). TranZit, Die Rise, Buried and Nuketown have no end path. No code
  change: `final_death()` destroys the save for any `end_game` without
  `host_ended_game`, which is what `docs/SPEC-v1.md:323` prescribes. Evidence:
  `research/voluntary-end-paths.md`.
- Pause menu "Restart Level" (`_zm_gametype.gsc:1646-1652` → `missionfailed()`,
  an engine builtin with no GSC body) may end the level without notifying
  `end_game`, in which case the boundary save survives and `map_start` would
  restore it on a run the player asked to restart. Unverified; one pause-menu
  test with a committed save answers it. See
  `research/voluntary-end-paths.md` "Open items".
- **Blind disable at the end of a mod protection window: resolved (2026-11-11,
  task t_fad6777c).** The gate and boundary windows used to end with an
  unconditional `disableinvulnerability` (`mod/_savequit_main.gsc`,
  `sq_gate_release_tick`), which also removed a stock protection running at
  that moment. Decided and measured in `research/gate-release-stock-yield.md`
  (§3.3, §4; elo's answers: slide yes, cap 15 s, Die Rise now, Mob residual
  accepted). `mod/_savequit_stock_yield.gsc` (fused into `sq_runtime.gsc`, no
  extra script slot) now slides a window's end by one step while a tight
  per-map predicate holds, re-checked every tick, never past the original bound
  + 15 s: Buried time bomb overlay (2.1 s tail), Mob afterlife revive and plane
  ride, Origins robot eject, Die Rise Who's Who, Shangri-La minecart (1.5 s
  tail) and flush, Ascension lander. Moon has no guard on purpose (its stock
  protection lasts zero frames). Tests: `tools/lib/stock_yield_tests.py`
  (17 guard tests T1-T17, the no-predicate case, 17 mutations M1-M17).
  **Accepted residual, still overridden at the bound** (no field brackets
  them, so no guard is guessed): the Mob afterlife fake-death sub-phase
  (`_zm_afterlife.gsc:1387` to `:548`, about 1-3.5 s) and the Mob electric
  chair (`zm_alcatraz_sq.gsc:1834` to `:1941`, about 8 s); likewise any span
  longer than the cap and every sequence of an unknown or custom map. The
  game-over fake death (`_zm.gsc:4770`) overlaps a release for at most one tick
  after the game is lost (report §2.8). Open, device only: report §6/§7 (U1,
  span durations against the cap).
- **Per-map latches for the INVINCIBLE mention.** Superseded for the mention by
  elo's decision of 2026-11-11: the enforcer re-asserts the protection over the
  whole bounded window, player moving or not, so the MENTION FAUSSE maps
  (Buried, Mob, Origins, Moon, Shangri-La, Ascension) claim the whole window.
  The yield question (should the window give way to the stock sequences
  instead of overriding them) is answered by the sliding bound above; the
  claim follows the slide since both read `windows_open`. Die Rise is guarded
  by the slide but its mention stays silent until U1 (damage callback under
  invulnerability) is measured.
- **`speed_change_*` replay for custom maps (2026-11-14, from
  `research/startround-gap.md` §5).** `level.zombie_move_speed` is a dice floor
  for the walk/run/sprint roll (`_zm_utility.gsc:214-234`). No script in the
  extracted zones sets `level.speed_change_round`, so stock maps never drive
  `level.speed_change_max`/`_num` and a restore that leaves them at 0
  (`_zm.gsc:927-928`) is exact there. A custom map that defines
  `speed_change_round` accumulates `speed_change_num` from deaths in
  `change_zombie_run_cycle()`; those two counters are not saved, so such a map
  would resume with a different forced walk/sprint mix. Not v1 (no stock map
  uses it); needs a save row pair and a device run on a map that does.

## Deferred by the capture task (2026-10-29)

- **Three primaries (Mule Kick): implemented offline in format v2.** Capture
  and replay preserve three slots; exact v1 two-slot saves remain readable.
  Evidence and remaining PC/Android runtime acceptance: `research/mule-kick-v2.md`.
- **Spawn-scalar restore acceptance.** `spawn_speed`/`spawn_delay` are now
  captured, but the restore order (write both inside the held callback before
  releasing the gate) and the behavioural acceptance (actor movement and spawn
  cadence at the restored round) are unproven. That is experiment 2 of
  `research/round-gate-android.md`.
- **Round-stable timestamp.** `gettime()` restarts at zero per process, so the
  payload timestamp cannot order saves across restarts. Storage and listing now
  use a persisted publication counter; offline evidence and compatibility limits
  are in `research/restart-stable-clock.md`. PC/Android runtime acceptance remains open.
- **Map-owned state**: wonder quest milestones, distributed power (TranZit
  stations, Origins generators), craftable piece progress and placement,
  persistent-upgrade script flags, box/wall-buy/trap/world state. Each needs a
  per-map adapter; v1 stores `{}`/nothing.
- **`getperks()` semantics** — treated (card t_893f691d): it returns engine-table
  perks only (guest `PlayerCmd_GetPerks` 0x8743a4, research/emulated-perks.md
  §1). B2W emulated perks ride in the schema v8 row `emulated_perks` and replay
  through the map's purchase tail; DLC5 perma perks are rebuilt by the map
  (verify only); `_retain_perks` is named `perk-retention-not-replayed`
  (docs/SPEC-v1.md §5.3). Still open: device runs of research §5 (experiments
  1 and 2), and B2W engine perks still go through BO2 `give_perk`, which builds
  no WaW HUD entry (research §3.1 side finding).

## TranZit bridge follow-up (2026-10-30)

- **Power and craftables replay:** the lifecycle adapter skips unsupported
  craftables and reports each id; powerswitch belongs to the power model.
  Power capture distinguishes unbuilt/built_off/built_on in an opaque
  model/version/data envelope. A saved built_off loads with a craft-not-replayable
  warning and never toggles live power. A saved built_on refuses only when live
  power is off. Unknown models skip visibly and keep their opaque payload in the
  save; since 2026-11-05 the core-only path re-observes power live instead of
  retaining it (only `wonder_quest` is retained).
  Prove switch construction first, then optional activation and consumers,
  preserving built_off without activation; prove buildable creation/placement
  before replacing warnings with replay. No native patch is justified yet.
- **Transactional runtime acceptance:** run the three experiments in
  `research/restore-replay.md` before calling the installed pipeline playable;
  offline rollback and terminal-gate tests do not establish engine recovery.
- **Planted claymores and map-owned offhands (schema v7 follow-up):** the
  `offhand` row restores the held lethal, tactical and claymore, but claymores
  planted in the world (`player.claymores`, stock `claymore_watch`) are not
  saved, and map-owned tacticals (Buried time bomb, Origins beacon, Mob
  tomahawk, Der Riese bouncing betty) are named omissions
  `offhand:<class>:<id>`. Each needs its own give path read from the stock
  before it joins the known routes (research/offhand-capture.md Q5).

## Position replay beyond v1 (2026-11-10, design `research/position-restore-design.md` §6.3)

- **Nearest safe node fallback:** when the saved point is refused, the stock
  safe-node search (`getnodesinradiussorted` + `positionwouldtelefrag` +
  enabled zone + trace, `_zm_chugabud.gsc:500-540`) could place the player
  near it. Not in v1: the point was never observed, and an explicit refusal
  beats a re-derived state.
- **Stance replay:** a crouched/prone save under a low ceiling is refused by
  the standing-hull probe; `getstance`/`setstance` are registered but a
  stance-aware hull is not designed.
- **Map extensions adopting the probe:** TranZit, Nuketown and Die Rise keep
  their player-phase relocation; moving parents (bus, elevators) stay
  extension-owned.

## Origins generators (2026-11-11, task t_6c62d048)

- **`refuse:tomb-generators`** — treated: the six generators are captured and
  replayed as `tomb.world` v1 (research/tomb-generators-staffs.md, RECON
  "Origins generators implemented"); transients are named refusals R1-R5.
- **`refuse:tomb-machine-state`** — treated: perk machines, random perk
  machines, boxes and Pack-a-Punch follow the replayed generators through the
  stock transition and are read back (terminal `tomb-replay-readback:*`).
- **Generic-path defect 1** (`generic.switch` "on" calling the stock power
  primitive on Origins) — closed: `restore_power` declared, v6-v8 Origins saves
  refused by R11 `tomb-save-predates-generators`.
- **Generic-path defect 2** (staffs given back as raw weapons) — closed by
  refusal: R8 `tomb-staff-progress:<element>` at capture and at restore, until
  the staff lane (S2) replays them.
- Still open: Panzer state (R6/R7), staffs (R8, own lane), gramophone/chamber
  (R9), Easter egg (R10), recapture and Panzer schedules (named residuals
  `tomb-recapture-schedule-reset`, `tomb-mechz-schedule-reset`), device runs
  E1/E2.

## Origins world v2 (2026-11-16, tasks t_c850ac89 / t_2007d793)

- **R9 `tomb-gramophone-progress`** — removed. Records, chamber door,
  gramophone location (held / door / portal 1-4), crypt zone and the four
  crypt discs are captured into `tomb.world` v2 `staffs.g` and replayed
  through stock channels (`_savequit_tomb_world.gsc`, RECON "Origins world v2").
  Only the transients stay refused: `tomb-chamber-door-opening`,
  `tomb-portal-building:<n>`, `tomb-player-teleporting`,
  `tomb-gramophone-placement`, `tomb-disc-rotating`.
- **R10 `tomb-ee-progress`** — corrected: refused only past the automatic
  prefix (`level._cur_stage_name` beyond `step_2`, or a staff planted,
  O/zm_tomb_ee_main.gsc:70-81). `n_ee_step` / `ee_all_staffs_crafted` alone are
  no longer a refusal.
- **`tomb-mechz-schedule-reset`** — replaced: the cadence
  `[next_mechz_round, mechz_round_count]` is captured and written back over
  the stock restart once the tracker has published. Residual renamed
  `tomb-mechz-schedule-unread`, named only when the save holds no cadence
  (round >= 8, tracker never published, or a v1 save). Open: a tracker that
  publishes more than 2 s after the gate keeps the stock value (bounded wait).
- **R8 refinement** — `quest_state<n> == 1` with its element record held is a
  taken record, not staff progress (watch_part_pickup); any higher value stays
  `tomb-staff-progress:<element>`. The staff lane itself (R8) is still its own
  card.
- `tomb-record-respawn` is now named whenever one of the six records is still
  untaken (all six re-roll at load), not only when none is.
- Still open: device runs of the chamber replay (door, portal, discs, Panzer
  cadence) on PC and T6Requiem; the `Unverified` list of RECON "Origins world
  v2".

- ~~Mob: emit `prison:brutus-lock:<table>` through the afterlife capture notes
  (`_savequit_prison_afterlife::capture_notes`), now that both lanes are one
  adapter (SPEC §5.5 Deferred). And wire the perk iteration into the craft
  plan's V1 implications (`_savequit_prison_craft::ext_shape`, PC §5.1).~~
  **Treated.** The Brutus lock note was already emitted
  (`_savequit_prison_afterlife::brutus_note`, test
  `test_brutus_lock_noted_at_capture_and_named_on_resume`). The V1 iteration
  rules are wired 2026-11-25: `_savequit_prison::plan_world` sets the perk
  part's iteration on the craft hooks, `ext_shape` refuses fuel spawned at
  iteration 1, no fuel at iteration ≥ 2 (`refuelable_plane`) and an uncrafted
  plane at iteration ≥ 2 (`plane`); a pre-merge `{craft}` save keeps the
  iteration-free rules (`craft_tests.test_saved_iteration_bounds_the_fuel_and_the_plane`).

## T6Requiem 2.4.1 and Project Kennel (2026-11-25)

Facts and evidence: `research/t6requiem-2.4.1-delta.md`.

- **Project Kennel save & quit**: Kennel is an MP gametype (`k9`, 4 players,
  launcher-installed, own Lua HUD), run by the MP guest; our `scripts/zm`
  bundle never loads there. A save would be a separate MP-side mod built on
  `level.surv` and the `surv_wave_end` boundary (`k9.gsc:1604`). Not planned.
- **DLC5 under `zstandard`**: the nine `dlc5` rows are `zclassic` only and 2.4+
  launches DLC5 in `zstandard`, so the extension never engages and a 2.3-era
  DLC5 save no longer matches its launch tuple. Adding `zstandard` rows waits on
  the map sources (not on this host) and the measured location (delta note,
  Next experiments 1).
- **`tools/lib/cap_model.py` and the 2.4+ loader**: treated 2026-11-25. The
  model takes the port (`PORTS`: 2.3 cap 64, 2.4 none binds); the measurement
  for ≥ 2.4 is the device log, read by `tools/load_audit.py`. Open: the real
  script limit on ≥ 2.4 (engine variables, strings, memory), unmeasured.
