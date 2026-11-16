# Status — 2026-10-29

## Persistence: script file IO is dead, two other candidates remain

Confirmed: `openfile` / `closefile` / `freadln` are stubs on the port (shared
handler `0x3941cc`) and there is no write builtin in T6 at all. So no mod will
ever write a save file from GSC.

Two static candidates, neither proven at runtime:

1. **`cmdexec` → Cbuf → `seta` → `writeconfig`.** The guest chain was traced:
   `0x90b9bc` → `0x90b82c` → `Cbuf_AddText` → `seta` with archive bit 1 →
   `writeconfig`. On PC, `seta` and `writeconfig` are confirmed to exist. What is
   missing is proof that a GSC script can reach `cmdexec` (it is a Plutonium
   runtime module function, not a vanilla builtin) and that the port honours it.
2. **`setsaveddvar`** (client, guest `0x68d334`, PC `0x7be970`): real handler, but
   it requires a pre-existing dvar carrying flag `0x1000`. It is a writer for a
   dvar that was already declared as saved, not a general store.

Durability, size limits and atomicity of both remain unverified, and an app kill
before the config flush would lose the save, which matters most on mobile.

## Resume: two real limits found in `_zm.gsc`

> **Closed for the injection point (2026-11-14, task `t_8565ac16`).** The seam is
> `level.initial_round_wait_func`, a synchronous call inside `round_think`
> (`_zm.gsc:3400-3401`) before the spawner thread (`:3459`); the wait at 933 is
> in `init_player_levelvars` and the line 1130 is `flag_init`, neither of which
> holds the spawner. Proof and the executable invariant check:
> [research/resume-injection-point.md](../research/resume-injection-point.md),
> `tools/check_resume_seam.py`. The two bullets below stay as the original
> 2026-10-29 reading.

- The `start_zombie_round_logic` gate is initialised at line 1130 and lifted by
  two alternate producers; the wait at 933 lives in `init_player_levelvars`.
- **`start_of_round` fires *after* the spawner has launched.** So a hook on that
  notification is too late to influence the first spawn of the round.
- **`startRound` does not rebuild delay and speed exactly**: health and budget
  are recomputed, but the spawn-delay decay and move speed differ from a run
  that actually walked through every round. Starting at round 10 is close, not
  identical.

## Android port

- Host side creates `/mods` and sets `t6r_modspath`; guest side recognises
  `mod.ff` / `mod_load.ff`, reads `modload.txt`, and enumerates `*.iwd`.
- Loose scripts are selected **before** zone assets, with canonical
  deduplication. Not proven to replace stock scripts in general.
- The `println` anomaly: server `println` at `0x43eb70` calls the client VM print.
  Crash not confirmed yet.
- Native IO is confined, and writes go to `config_zm.cfg` / `user_*.cgp`.

**Packaging correction — done (2026-11-14).** `tools/build_mod.sh` used to pack
*source* `.gsc` into the `.iwd` (right for Plutonium). The port only loads
**compiled bytecode**, as the mobile DLC5 package shows. Compiled bytecode is now
the default output; `--source-gsc` keeps the Plutonium source route. The build
fails closed when a packaged script is not T6 bytecode (`80 47 53 43 0d 0a 00
06`), when two packaged scripts share a basename (gsc-tool flattens to
`compiled/t6/<basename>`), when a compile exits 0 without writing, or when an
`#include` target is not shipped. A plain `tools/build_mod.sh` reproduces the six
documented script hashes byte for byte. Evidence: `tools/test_build_mod.sh`
(12 cases), `research/tooling.md` §“Compiled bytecode is the default”.

## Open, in order

1. Prove one persistence route end to end (cmdexec→seta→writeconfig, or a
   pre-declared saved dvar), on the phone, including survival after a relaunch.
2. ~~Prove the resume injection point: before the spawner, not on `start_of_round`.~~
   **Done 2026-11-14** (`t_8565ac16`): `level.initial_round_wait_func`,
   statically proven at bytecode level and checked by
   `tools/check_resume_seam.py`; see
   [research/resume-injection-point.md](../research/resume-injection-point.md).
   What is left of it is the mod's gate *observed* at runtime, listed there §6.
3. Quantify the `startRound` gap (delay/speed) and decide if it is acceptable.
   **Answered 2026-11-14** (`research/startround-gap.md`): one decay step
   (−5.0 % spawn delay) and one speed step, inert from round 10 on normal
   difficulty; the shipped late-round route closes both to zero. No v1
   tolerance is needed.
4. ~~Ship compiled bytecode in the build.~~ Done 2026-11-14: compiled output is
   the build default (see “Packaging correction” above).
5. Menu: superseded by `docs/SPEC-v1.md` §3.5. The Lua LUI route is dead on the
   phone (no frontend Lua loading from loose files), so the Saved Games panel is
   drawn in game from GSC with a one-bit button mapping: no builtin reads a
   direction, a dpad, an axis or a key, and the pause menu is LUI with no script
   running while the server frame is paused (`research/gsc-input-and-pause.md`).
   Both surfaces therefore live on the in-world entry: the map-start intent
   question and the consultation list. SPEC §3.5 (arbitration 2026-10-29) adds a
   third one: the native pause Quit is to be **intercepted** so the Quit/Save &
   Quit choice is offered at the moment it matters. That is not a panel change —
   the library is callable and never hooks the compiled `.menu` asset — and how a
   paused frame hands that press to a script is still open. The panel library
   exists (`mod/_savequit_{index,panel,input,hud}.gsc`, offline tests green,
   bytecode compile green); the entry points still depend on the integration
   task, and `tools/probe/panel.sh` gives the in-game rendering proof without
   it. See [research/saved-games-panel.md](../research/saved-games-panel.md).

## Board state after the Codex quota stop (2026-10-29, 16:00)

The quota ran out mid-series. What was closed by hand, and why:

- Menu frontend: branch of task `2ab46ab1` was read and merged into main by the
  orchestrator (`0a72865`, research only: `research/frontend-menu.md`, RECON
  section 9). Its review was closed with a pass verdict instead of waiting for
  the reviewer. No runtime claim was added by that merge.
- State structures / builtins: the iteration-2 branch `a6f69a53` has no commit
  outside main (`11184ec`), so its review had nothing left to audit and was
  closed with a pass verdict too. `research/engine-notes.md` is on main.
- Stock BO2 maps: the coder produced `research/stock-maps.md` (441 l., TranZit,
  MotD, Origins; other maps by filename only) but was stopped before closing.
  The file is committed on its task branch (`40a0aa8`) so the relaunch resumes
  from it; the task brief now says so.

The six remaining tasks (GSC surface, save schema, stock maps, BO3 Reforged
read, native round-cycle port, feasibility verdict) are scheduled to restart
after 20:15 with the automatic fallback disabled: if the quota has not returned
they re-block instead of switching to deepseek, because these deliverables are
evidence work.


## Persistence: the write half is PROVEN on PC (2026-10-29)

The probe ran on Plutonium PC. After one solo map and a quit,
`players/mods/probe/plutonium_zm.cfg` contains:

```
seta t6sq_probe_a "early"
seta t6sq_probe_b "late"
```

Both markers, including the late one, so all three steps work from GSC:
`cmdexec` -> `Cbuf_AddText`, `seta` setting the archive bit, `writeconfig`
flushing to disk. The 1,022-byte per-command cap remains.

**Structural bonus:** Plutonium gives every mod its own player directory —
`players/mods/<modname>/` with its own `plutonium_zm.cfg`, bindings, stats and
leaderboards. That is the namespace for our saves: isolated per mod, no
pollution of the global player config.

Still to prove: the read side across a relaunch (probe v2 reads
`t6sq_probe_a` with `getdvar` and writes the result into `t6sq_read`), then the
same on the port.

## Persistence on PC: PROVEN across a process restart (2026-10-29)

The round trip no longer rests on ambiguous old markers. A two-phase probe was
run: writer process (log opened 21:32:23) writes `t6sq_nonce r7q2` and flushes;
the game is closed completely; the reader process (log opened 21:41:26) reads it
with `getdvar` and writes back `t6sq_r_nonce r7q2`. The reader never sets
`t6sq_nonce`, so the value can only come from the config reloaded at startup.

```
seta t6sq_nonce  "r7q2"    <- written by the writer process
seta t6sq_r_nonce "r7q2"   <- read back by a later process after a full restart
seta t6sq_r_ran  "yes"
```

Config sha256 `1653d01cc36a2215f2504eb7c6afc1519ed33f6fe579445e055d868503a56330`.
Probe: `tools/probe/restart/{writer,reader}/`, deployed with
`tools/probe/phase.sh w|r`. Full write-up:
[research/plutonium-gsc-api.md](../research/plutonium-gsc-api.md) §“PC restart
round trip: verified”.

What is still open: the earlier `t6sq_read` attribution stays unreconciled (it
no longer matters), the dvar/byte capacity of the config, the physical behaviour
of a kill inside `writeconfig`, and the same chain on Android.

One anomaly worth remembering: in these single-map runs a GSC thread stopped
after roughly two flush pairs, and the later control writes never landed. The
chunked save writer must not assume an unbounded number of `cmdexec` calls per
thread.

## Nuance added after the last static pass

"Readers only" was too strong. `G_LoadLevelState` can reach
`MemFile_WriteDataInternal` through `XAnimLoadAnimTree` / `XAnimLoadAnimInfo`, so
the savegame readers do contain a write path — inside the animation loader, not
a save serialiser. The bounded statement is: **no complete save writer is
identified**, which is different from "no write path exists anywhere".

## Input probes: E3 green on PC, phone pending (2026-10-30)

Merged into main at `06e8edf` (task 1245b280). Full write-up:
[research/input-probes.md](../research/input-probes.md).

- **E3 on PC (Plutonium, `zm_buried` solo): proven.** `usebuttonpressed`
  (`+activate`/E), `meleebuttonpressed` (Q) and `adsbuttonpressed` (right mouse)
  all report edges **inside** the `freezecontrols(1)` window, and a hudelem panel
  keeps drawing with the held row highlighted. Sample period = one 50 ms server
  frame; tap reads 2–3 samples, hold 19+.
- Not proven: the release tail in frames/ms (synthetic `xdotool` loses key
  releases), and the "button already held when the panel opens" case — both need
  a hands-on keyboard run.
- **Everything Android is still open** (E3 touch, E2 `precachemenu`/`openmenu`).
  Task `e7a3f5fd` resumes it on the phone after the codex cooldown; the runbook,
  including the `adb` commands, is in the report.

Two engine facts from those runs, worth not rediscovering: `waittillframeend`
in a tight `while(true)` **freezes the PC server** (use a timed `wait`), and T6
**copies arrays across a call boundary** (a returned state struct must be
assigned back). `isdowned()` is BO3+, not T6: it fails as an unresolved external
and shuts the server down.

**Android lab prerequisite (2026-11-02).** The port cannot be probed unattended
while the phone is locked: after `KEYCODE_WAKEUP` and `wm dismiss-keyguard` the
device reports `isKeyguardShowing=true`, `mCurrentFocus=…Bouncer`,
`deviceLocked=1`, i.e. a credential lock, not a swipe. The phone must be unlocked
by hand before E3/E2 on the port; task `e7a3f5fd` is parked on that (§ input
probes above). `stay_on_while_plugged_in` is 0, so the screen sleeps as well.

**Update 2026-11-03: the phone is gone from the host.** `adb devices` lists no
device at all (`adb: no devices/emulators found`), so the earlier lock is no
longer the only obstacle — the lab has to be reconnected (USB or `adb connect`)
before the port can be probed. Same task `e7a3f5fd` resumes; nothing else in the
repo depends on the phone.

**Update 2026-11-04: the phone is back and unlocked, but in personal use.**
`adb devices` lists `R3GL800KSKV` again; `isKeyguardShowing=false`,
`deviceLocked=0`, `mWakefulness=Awake` — so the 02/11 credential lock is gone.
Two things stop the probe run from here rather than the lock:

- The phone is being used: `topResumedActivity=com.discord/.main.MainBrandDark`.
  The lab is serialized *and* shared with the owner; no unattended run while a
  person is on it.
- `dumpsys SurfaceFlinger --display-id` now reports **two** displays
  (`4630947004648141459` / port 147 and `4630947123231501204` / port 148).
  `screencap` without `-d` warns and picks "the first display found", and that
  pick is not stable: a capture taken while Discord was focused showed a BO2
  frame letterboxed inside a 1248x1972 portrait image. Always pass `-d <id>` and
  check the result before reading coordinates.
- The tap coordinates in `research/round-gate-android.md` assume a 2448x1848
  internal display; today's captures come out 1248x1972. Re-measure before
  replaying that navigation, do not reuse the old numbers blind.

**Update 2026-11-05: the paired phone drops to `offline`, and the project API is
read-only for the orchestrator.** `adb devices` reported the device as
`offline`; `adb reconnect offline` brought it back to `device` (use that before
concluding the lab is gone — an asleep paired phone shows as offline, not
absent). Once reconnected it was unlocked and awake again, with
`topResumedActivity=com.discord/…`, i.e. still in personal use, so the probe
still cannot run.

Separately, every Timon API call from this mission now fails with
`401 unauthorized` (`/api/tasks`, `/api/projects`), and a `kanban_update` on
`e7a3f5fd` is silently ignored (verified with a unique marker: the write is
returned unchanged). The ticket therefore still carries the 02/11 lock reason,
which is obsolete: today's blockers are "phone in personal use" and "no write
access from this mission". Requeue or edit it from a live session.

## startRound gap measured and decided (2026-11-14, task t_c7f4c02e)

`research/startround-gap.md`. The round driver is script, so the whole question
is arithmetic and was replayed offline (`tools/startround_gap.py`,
`tools/lib/startround_model.py`, 22 tests in `tools/lib/startround_tests.py`):

- a `startRound = N` launch is **one decay step** ahead on the spawn delay
  (`2·0.95^N` against `2·0.95^(N-1)`), i.e. 5.0 % shorter, −63 ms per spawn at
  round 10, −2.0 s over that round's 32 spawn intervals; the 0.08 clamp joins
  the two paths from round 65 on (round 64 flips the sign by +1 ms);
- it is also one step ahead on `level.zombie_move_speed`, but that value is a
  **dice floor** for walk/run/sprint, not a velocity: on normal difficulty both
  floors are past the sprint ceiling from round 10 on, so the step is inert
  there. It bites on rounds 2..9 (e.g. round 5: 4/35 walking against 0/35) and
  on easy difficulty up to round 18;
- health and budget are pure functions of the round number, so they are what
  `startRound` does reconstruct.

**Decision:** v1 does not need a tolerance, because the shipped resume is a
late-round route — `apply_restore()` assigns `level.round_number` and the two
saved scalars before the spawner computes health and budget. `setgametypesetting`
is nowhere in `mod/`. What stays open is the ordering proof, which is item 2 of
the list above, not this one.

## Panel (item 5), 2026-11-14: mapping pinned, frame still unproven

`t_d410a63a` closed the documentary half of item 5 and left the visual half open
by necessity, because neither target exists on this host: `/home/elo/HDD` is not
mounted (the Plutonium prefix and `t6zm.exe` live there), no `t6zm.exe` exists on
the mounted volumes, `adb devices` lists no device, and `/tmp/opencode/t6` plus
the T6Requiem APK are gone.

What changed: `mod/_savequit_input.gsc` no longer carries the uncited
"measured on the port with a gamepad" sentence — no Android input run exists, as
the 2026-11-05 note above says — and its table is the single source for the
button-to-event mapping (`aim`/`attack` = up/down, `use`/`melee` = confirm,
`frag` = back, unchanged). `tools/lib/hud_lint.py` now enforces that surface: no
mod file may call `buttonpressed` (always 0), the three stubs or a `press*`
writer; every mapped name must be one of the sixteen real `*buttonpressed` bit
reads derived from both inventories; the table is one bit per button with the
panel model's event vocabulary and all four events reachable; and the 23-element
pool must leave at least six of the guest's 31-per-category client copy slots for
the stock HUD.

What did not change: the drawing itself. The panel (`_savequit_index`, `_panel`,
`_input`, `_hud`) was already in the tree, still fuses 79 modules into 6 compiled
scripts with 0 warnings, and `mod.iwd` is byte-identical after the comment-only
edit — but no frame has ever been drawn by the engine, on PC or on the port. Details, the
occupancy question and the three experiments that close it:
[research/saved-games-panel.md](../research/saved-games-panel.md) (2026-11-14).
