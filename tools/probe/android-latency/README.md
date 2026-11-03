# Startup latency probe (Android guest)

Opt-in timeline for the 30–60 s of dead time observed around a match start on
the Android port (SM-F971B, 2026-11-03, build `322980a`): ~10 s blocked after
the loading screen with the character immobile, the menu appears, the menu
stays deaf to input, then another freeze during the replay/loading. This probe
answers **where the script spends that time**, not why the engine does.

It is instrumentation only. It never waits on the game, never reorders a seam,
never touches the player, the save or the godmode window, and it writes nothing
unless `sq_latency_gate` is `arm` before the level loads. It uses no
`PrintLine` / `println` / `iprintln` (reported to crash the port): every value is
an archived dvar read from `players/config_zm.cfg` after the run.

## What is measured, and where it lives

Eight points are requested. Five of them are inside the mod and need a one-line
insertion each; three are observable from a second script. Both halves are in
the tree:

| # | Point | Clock writer | Location |
|---|---|---|---|
| 1 | mod script init | `_savequit_latency::arm()` — `sq_lat_mod_init` | first line of `_savequit_main::arm()` |
| 2 | entry in the round gate | `_savequit_latency::gate_enter()` — `sq_lat_gate_enter` | first line of `sq_map_start_hold()` |
| 3 | panel open requested | `_savequit_latency::panel_request()` — `sq_lat_panel_request` | `_savequit_hud::open()`, after the row-count guard, before any HUD work |
| 4 | first `panel_loop` tick | `_savequit_latency::panel_first_tick()` — `sq_lat_panel_first_tick` | top of the loop, before the first counter increment |
| 5 | first non-empty input event | `_savequit_latency::panel_first_input()` — `sq_lat_panel_first_input` | after `input::step`, when `events.size` |
| 6 | gate exit | `_savequit_latency::gate_exit()` — `sq_lat_gate_exit` | after `level.sq_map_start_complete = 1`, before `return` |
| 7 | restore finished | `_savequit_latency::restore_end()` — `sq_lat_restore_end` | immediately after `integration::map_start()` returns |
| 8 | first entry-loop tick after the gate | `_savequit_latency::entry_tick()` — `sq_lat_entry_first_tick` | first tick of `sq_watch_entry()` where `level.sq_map_start_complete` exists |
| + | entry-loop tick counter | `_savequit_latency::entry_tick()` — `level.sq_lat_entry_ticks` | every tick of `sq_watch_entry()` |
| + | panel tick counter | already exists: `player.sq_panel_tick` | sampled by this probe |

Two extra clocks decompose the gate: `sq_lat_gate_ready` is a copy of the
existing `level.sq_gate_started`, written by the mod **after** the map-provided
`level.initial_round_wait_func` returns, and `sq_lat_probe_init` is stamped by
this probe's own `init()`. They are not required by the brief; they tell the
loading screen apart from the map callback.

The insertion is one qualified call per point, all of it in
`mod/_savequit_latency.gsc` (new) plus eight call sites in `_savequit_main.gsc`,
`_savequit_hud.gsc` and `main.gsc`. Nothing else in the mod changes; the shipped
build is inert without the arm dvar.

## Keys

Every key is declared empty by `tools/install_save_keys.py --latency-probe`; the
port drops a `setdvar` on a key that was never declared with the archive bit.

```
seta sq_latency_gate ""
seta sq_lat_probe_init ""
seta sq_lat_probe_mod ""
seta sq_lat_probe_ticks ""
seta sq_lat_probe_ms ""
seta sq_lat_probe_done ""
seta sq_lat_mod_init ""
seta sq_lat_gate_enter ""
seta sq_lat_gate_ready ""
seta sq_lat_panel_request ""
seta sq_lat_panel_first_tick ""
seta sq_lat_panel_first_input ""
seta sq_lat_restore_end ""
seta sq_lat_gate_exit ""
seta sq_lat_entry_first_tick ""
seta sq_lat_entry_ticks ""
seta sq_lat_panel_ticks ""
```

| Key | Meaning |
|---|---|
| `sq_latency_gate` | `arm` enables the whole probe. Empty in production. |
| `sq_lat_probe_init` | this probe's `init()`, the earliest script line it can see |
| `sq_lat_mod_init` | the mod's `arm()`, i.e. the mod's script init |
| `sq_lat_gate_enter` | first line of `sq_map_start_hold()`, before the map callback |
| `sq_lat_gate_ready` | copy of `level.sq_gate_started`: the map callback returned, the gate body starts |
| `sq_lat_panel_request` | the seam was asked to open a panel (`integration::panel(1)`) |
| `sq_lat_panel_first_tick` | first turn of `panel_loop` |
| `sq_lat_panel_first_input` | first non-empty event read by `panel_loop` |
| `sq_lat_restore_end` | `integration::map_start()` returned |
| `sq_lat_gate_exit` | `sq_map_start_hold()` is about to return |
| `sq_lat_entry_first_tick` | first `sq_watch_entry` tick after the gate returned |
| `sq_lat_entry_ticks` | entry-loop tick counter, sampled by the probe |
| `sq_lat_panel_ticks` | highest `player.sq_panel_tick` seen, sampled by the probe |
| `sq_lat_probe_ticks` | probe sampler iterations, flushed once a second |
| `sq_lat_probe_ms` | sampler elapsed game time, flushed once a second |
| `sq_lat_probe_done` | `1` when the 10-minute sampling window ended |
| `sq_lat_probe_mod` | `1` when the mod-side helper was armed in this level |

`sq_lat_probe_mod` empty while `sq_lat_gate_enter` is also empty means the run
used a mod build without the helper: every mod stamp is missing and the run is
invalid, not a measurement of zero.

## Protocol

1. Back up `players/config_zm.cfg`. Declare the keys and arm the probe:

   ```sh
   python3 tools/install_save_keys.py --config players/config_zm.cfg --latency-probe
   # then edit the declared line, or set it from the console of a disposable profile:
   # seta sq_latency_gate "arm"
   ```

   The probe reads the arm key once, at `armed()`. Arming after the level
   loaded does nothing: arm before launching the match.

2. Build the mod (ships `_savequit_latency.gsc`) and the loose probe:

   ```sh
   tools/build_mod.sh --compile-gsc
   python3 tools/install_savequit.py install --target android --root /path/to/BO2

   gsc-tool -m comp -g t6 -s pc tools/probe/android-latency/zzz_sq_latency.gsc
   adb push compiled/t6/zzz_sq_latency.gsc \
     /sdcard/Emu/pluto_t6_full_game/scripts/zm/zzz_sq_latency.gsc
   ```

   The probe is a loose script next to the mod, never part of `mod/iwd`. It
   loads at level start like the other `zzz_sq_*.gsc` probes.

3. Cold start the app (not a warm resume), then Zombies → Solo → the map, and
   **press immediately** when the intent panel appears, so
   `sq_lat_panel_first_input` is dominated by the game and not by human
   reaction time. Play about a minute after the first round starts.

4. Quit the app and pull the profile:

   ```sh
   adb pull /sdcard/Emu/pluto_t6_full_game/players/config_zm.cfg
   grep '^seta sq_lat' config_zm.cfg
   ```

5. Remove the loose script and restore the profile and the arm key:

   ```sh
   adb shell rm /sdcard/Emu/pluto_t6_full_game/scripts/zm/zzz_sq_latency.gsc
   ```

## Reading the result

All values are `gettime()` milliseconds, level-relative. Keep the subtraction
order; a missing key is `""`, never 0.

| Delta | What it isolates |
|---|---|
| `gate_enter − mod_init` | script init → round gate: map load and the part of the loading screen that the VM spends running |
| `gate_ready − gate_enter` | the map-provided wait callback (`level.sq_previous_round_wait`) before the gate body |
| `panel_request − gate_ready` | `hold_choice()` up to the accepted open: save read, row and loadout build |
| `panel_first_tick − panel_request` | panel model, HUD build and draw, plus thread scheduling. This is the "menu appears but does not answer" window: the panel is drawn, its loop has not polled yet |
| `panel_first_input − panel_first_tick` | time until the first event; only meaningful if the tester presses at once |
| `restore_end − panel_first_input` | upper bound of `map_start()`: the intent callback, validation and replay. It also contains the provider close and the intent write |
| `gate_exit − restore_end` | the invulnerability bookkeeping after `map_start()`, before the gate returns |
| `entry_first_tick − gate_exit` | delay before the entry loop is scheduled again: the second freeze / "menu deaf" window |
| `entry_ticks ÷ (probe_ms / 1000)` | entry-loop rate. Stock expectation is ~20 Hz (`wait 0.05`); much lower = the VM starves the loop |
| `panel_ticks` over time | panel-loop rate; flat after the first tick = the panel thread stopped or is not scheduled |

The counters answer the question the timestamps cannot: **the script runs
slowly** (counters grow, rate below 20 Hz) versus **the script does not run**
(a counter is frozen while `sq_lat_probe_ticks` still grows). If the probe's own
`sq_lat_probe_ticks` is frozen too, the whole VM was stopped, and no script
measurement — this probe included — can place that interval.

## What each result would prove, and what it would not

- A large `panel_first_tick − panel_request` with a normal entry rate proves the
  delay is in HUD construction or thread start, not in the round gate.
- A large `entry_first_tick − gate_exit` proves the gate returns before the entry
  loop is scheduled again: the game is playable but the in-world entry is dead.
- A frozen `entry_ticks` while `sq_lat_probe_ticks` grows proves the entry thread
  is blocked or dead, not merely slow. A frozen `sq_lat_probe_ticks` proves a
  whole-VM stall and says nothing about which thread.
- `restore_end − panel_first_input` bounds the replay, but it mixes the human
  answer, the provider close and the intent write. It ranks the phase; it does
  not time `map_start()` in isolation.
- The probe never proves a wall-clock duration. `gettime()` is level-relative
  and its behaviour inside a single synchronous engine call is unverified
  (`research/save-format-v1.md`, "Unverified"). `getrealtime` and
  `getsystemtime` exist in the guest table only under `client_functions`, and
  the extracted stock tree calls them from client scripts (`.csc`) only, so a
  server-side probe cannot use them without its own validation first.

## Limits

- One process, one map, solo Zombies, Android only. Nothing here is a PC
  result.
- The sampler runs 12000 iterations at `wait 0.05` (~10 min of game time). After
  that it stops and leaves `sq_lat_probe_done = 1`; the mod stamps stay valid.
- Sampled counters are read at 20 Hz and flushed once a second: their value can
  lag the last instant before a crash by up to one second. The eight timeline
  stamps written by the mod are exact call-site values.
- `sq_lat_gate_enter` is written at the first line of the gate, even when no
  player exists; `sq_lat_gate_ready` needs a player and stays empty otherwise.
- `sq_lat_panel_first_input` fires on any non-empty event, including a release
  edge that does not correspond to a deliberate press.
- The probe adds a 20 Hz sampling thread and one `getdvar` per measured point.
  That is the cost of the measurement; compare rates, not absolute playability,
  against an unarmed build.

## Evidence run for this source

The probe source compiles with the project toolchain:

```sh
gsc-tool -m comp -g t6 -s pc zzz_sq_latency.gsc   # compiled t6/zzz_sq_latency.gsc
tools/test_mod_builtins.py                         # every mod call is a guest builtin
tools/test_roundtrip                               # offline suite unchanged
```

`test_declarations.py` next to this file checks the lab keys stay outside the
save pool, that this README declares them, that the probe is inert without
`sq_latency_gate`, and that the mod helper writes only these keys.
