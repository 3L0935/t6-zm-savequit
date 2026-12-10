# Startup latency probe (Android guest)

Opt-in timeline for the 30–60 s of dead time observed around a match start on
the Android port (SM-F971B, 2026-11-03, build `322980a`): ~10 s blocked after
the loading screen with the character immobile, the menu appears, the menu
stays deaf to input, then another freeze during the replay/loading. This probe
answers **where the script spends that time**, not why the engine does, and it
never claims more than the counters it actually read (see "One snapshot is not
a time series").

It is instrumentation only. It never waits on the game, never reorders a seam,
never touches the player, the save or the godmode window, and it writes no dvar
unless `sq_latency_gate` is `arm` before the level loads. It uses no
`PrintLine` / `println` / `iprintln` (reported to crash the port): every value is
an archived dvar read from `players/config_zm.cfg` after the run.

## What is measured, and where it lives

Eight points are requested. All eight are stamped by the mod helper, one
qualified call per seam; a second script adds the clocks that decompose the
gate and samples the two tick counters. Both halves are in the tree:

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
existing `level.sq_gate_started`, written by the mod as soon as the gate has its
player and has taken its bookkeeping (origin, angles, protection), before the
intent question; `sq_lat_probe_init` is stamped by this probe's own `init()`.
They are not required by the brief; they separate the loading screen from the
gate body.

The insertion is one qualified call per point, all of it in
`mod/_savequit_latency.gsc` (new) plus eight call sites in `_savequit_main.gsc`,
`_savequit_hud.gsc` and `main.gsc`. Nothing else in the mod changes; without the
arm dvar the helper is inert and creates only one level field, the cached
verdict (see Limits).

## Keys

Every key is declared empty by `tools/install_save_keys.py --latency-probe`; the
port drops a `setdvar` on a key that was never declared with the archive bit.

```
seta sq_latency_gate ""
seta sq_lat_mod_init ""
seta sq_lat_gate_enter ""
seta sq_lat_panel_request ""
seta sq_lat_panel_first_tick ""
seta sq_lat_panel_first_input ""
seta sq_lat_restore_end ""
seta sq_lat_gate_exit ""
seta sq_lat_entry_first_tick ""
seta sq_lat_run ""
seta sq_lat_probe_run ""
seta sq_lat_probe_init ""
seta sq_lat_probe_mod ""
seta sq_lat_probe_ticks ""
seta sq_lat_probe_ms ""
seta sq_lat_probe_done ""
seta sq_lat_probe_repeat ""
seta sq_lat_gate_ready ""
seta sq_lat_entry_ticks ""
seta sq_lat_panel_ticks ""
```

| Key | Meaning |
|---|---|
| `sq_latency_gate` | `arm` enables the whole probe. Empty in production. |
| `sq_lat_mod_init` | the mod's `arm()`, i.e. the mod's script init |
| `sq_lat_gate_enter` | first line of `sq_map_start_hold()`, before the map callback and the question |
| `sq_lat_gate_ready` | copy of `level.sq_gate_started`: the gate found its player and took its bookkeeping, before the question |
| `sq_lat_panel_request` | the seam was asked to open a panel (`integration::panel(1)`) |
| `sq_lat_panel_first_tick` | first turn of `panel_loop` |
| `sq_lat_panel_first_input` | first non-empty event read by `panel_loop` |
| `sq_lat_restore_end` | `integration::map_start()` returned |
| `sq_lat_gate_exit` | `sq_map_start_hold()` is about to return |
| `sq_lat_entry_first_tick` | first `sq_watch_entry` tick after the gate returned |
| `sq_lat_entry_ticks` | entry-loop tick counter, sampled by the probe |
| `sq_lat_panel_ticks` | highest `player.sq_panel_tick` seen, sampled by the probe |
| `sq_lat_run` | UTC run token written by `--latency-reset`, e.g. `20261103T101500Z` |
| `sq_lat_probe_run` | copy of `sq_lat_run` made by this probe's `init()` |
| `sq_lat_probe_init` | this probe's `init()`, the earliest script line it can see |
| `sq_lat_probe_ticks` | probe sampler iterations, flushed once a second |
| `sq_lat_probe_ms` | sampler elapsed game time, flushed once a second |
| `sq_lat_probe_done` | `1` when the 10-minute sampling window ended |
| `sq_lat_probe_repeat` | `1` when this probe instance found an older timeline and refused to overwrite it; the mod helper is inert for that level |
| `sq_lat_probe_mod` | `1` when the mod-side helper was armed in this level |

`sq_lat_probe_mod` empty while `sq_lat_gate_enter` is also empty means the run
used a mod build without the helper: every mod stamp is missing and the run is
invalid, not a measurement of zero.

## Protocol

The archived dvars persist in `config_zm.cfg`, and the declaration pass
preserves existing values on purpose. **A run therefore inherits the previous
run's stamps unless it starts from a reset config.** That is why step 2 is
mandatory, not housekeeping.

1. Stop the app (force-stop or quit; a config copied while it runs can be a
   stale file). Back up `players/config_zm.cfg` and declare the keys:

   ```sh
   python3 tools/install_save_keys.py --config players/config_zm.cfg --latency-probe
   ```

2. Reset every result key and stamp a fresh run token, **with the app stopped**:

   ```sh
   python3 tools/install_save_keys.py --config players/config_zm.cfg --latency-reset
   # cleared 20 latency keys, run token 20261103T101500Z
   ```

   This rewrites all twenty latency lines to empty (the arm key included) and
   writes the current UTC time into `sq_lat_run`. It refuses to write anything
   if a key is not declared, so a run can never start with half a clear key
   set. Run it before **every** run; if it is skipped, the probe itself refuses
   to sample (`sq_lat_probe_repeat = 1`) instead of overwriting the older
   timeline, because a reset inside the probe would race the mod's own stamps
   (script load order).

3. Arm the probe by editing the declared line (the reset cleared it):

   ```
   seta sq_latency_gate "arm"
   ```

   The probe reads the arm key once, at `init()`. Arming after the level loaded
   does nothing: arm before launching the match.

4. Build the mod (ships `_savequit_latency.gsc`) and the loose probe:

   ```sh
   tools/build_mod.sh --compile-gsc
   python3 tools/install_savequit.py install --target android --root /path/to/BO2

   gsc-tool -m comp -g t6 -s pc tools/probe/android-latency/zzz_sq_latency.gsc
   adb push compiled/t6/zzz_sq_latency.gsc \
     /sdcard/Emu/pluto_t6_full_game/scripts/zm/zzz_sq_latency.gsc
   ```

   The probe is a loose script next to the mod, never part of `mod/iwd`. It
   loads at level start like the other `zzz_sq_*.gsc` probes.

5. Cold start the app (not a warm resume), then Zombies → Solo → the map, and
   **press immediately** when the intent panel appears, so
   `sq_lat_panel_first_input` is dominated by the game and not by human
   reaction time. Load one map only: a second level in the same process
   invalidates the run (see "A second level invalidates the run"). Play about a
   minute after the first round starts.

6. Quit the app, pull the profile and read it:

   ```sh
   adb pull /sdcard/Emu/pluto_t6_full_game/players/config_zm.cfg
   python3 tools/probe/android-latency/read_latency.py --config config_zm.cfg
   ```

7. Remove the loose script and restore the profile and the arm key:

   ```sh
   adb shell rm /sdcard/Emu/pluto_t6_full_game/scripts/zm/zzz_sq_latency.gsc
   ```

## A second level invalidates the run

Level fields are per level, so both writers initialise again on every map load
of the same process. Both therefore refuse the second level instead of mixing
it with the first: the probe sees its own keys already populated and sets
`sq_lat_probe_repeat = 1`; the mod helper finds `sq_lat_mod_init` non-empty and
stays inert for the whole level (its `stamp()` is also one-shot per key, so no
point can be rewritten). The archive keeps the first level's values, and a point
the first level never reached stays empty rather than being filled by the
second. The reader rejects such a run with `PROBE REFUSED`: run
`--latency-reset` and measure again. A second level is not a second measurement.

## Reading the result

`read_latency.py` is the only supported way to turn the keys into a timeline.
It refuses anything short of a complete, fresh run instead of substituting 0:

| Exit | Meaning |
|---|---|
| 2 | the config does not declare every latency key; run `--latency-probe` |
| 1 | armed but no run, a skipped reset (`sq_lat_probe_repeat = 1`), a token mismatch, a run that stopped before every point, or a non-monotonic timeline. The offending keys are printed by name |
| 0 | complete timeline, intervals printed |

All stamps are `gettime()` milliseconds, level-relative. The intervals it
prints:

| Delta | What the interval contains (and nothing more) |
|---|---|
| `gate_enter − mod_init` | script init → round gate: the VM time of the map load and loading screen |
| `gate_ready − gate_enter` | the gate body before the question: player lookup, origin/angle capture, protection |
| `panel_request − gate_ready` | up to the accepted open: save read, row and loadout build |
| `panel_first_tick − panel_request` | panel model, HUD build and draw up to the first observed `panel_loop` iteration. The panel may well be drawn during it; the probe only dates the loop |
| `panel_first_input − panel_first_tick` | from that first iteration to the first non-empty event. Meaningful only because the protocol asks to press at once |
| `restore_end − panel_first_input` | upper bound from the first input to `map_start()` returning: the map-provided wait callback (`level.sq_previous_round_wait`), the intent callback, validation, replay, plus the provider close and intent write |
| `gate_exit − restore_end` | the invulnerability bookkeeping after `map_start()`, before the gate returns |
| `entry_first_tick − gate_exit` | from the gate's return to the first observed iteration of `sq_watch_entry` |

Two derived numbers, printed but not conclusions: the entry-loop average rate
(`entry_ticks ÷ probe_ms`) and the highest panel-loop counter sampled.

## What each result would prove, and what it would not

Everything here is a statement about **loop progress observed inside the
script**, never about the engine's state or the player's playability.

- `panel_first_tick − panel_request` is a bound on the delay between the seam
  asking for a panel and the first iteration of its loop. A large value is
  consistent with HUD construction, thread scheduling, or the engine not
  running the thread for a while; this probe cannot tell them apart. What it
  does establish is that the panel's loop had not iterated by the time the
  clock was read.
- `entry_first_tick − gate_exit` is a bound on the delay before the entry loop
  iterates again. It does **not** prove the game is playable in between, and it
  does not prove input is dead: no input is injected or read by the probe.
- An entry counter that does not grow between two snapshots shows that the
  loop completed no iteration over that interval. Alternatives: the loop is
  blocked inside one of the calls in its body (a slow engine builtin), the
  thread was not scheduled, the thread ended (`sq_watch_entry` ends on
  `end_game` only), or the sampler itself stopped. Only a snapshot where
  `sq_lat_probe_ticks` grew over the same interval rules out the last one.
- A panel counter that stops growing is **expected as soon as the panel
  closes** (`panel_loop` runs while `live()` holds). It only means something
  when the panel is known to be open, e.g. a first tick was seen and no input
  arrived yet. `sq_lat_panel_ticks = 0` means "never observed", not "the panel
  loop is dead": the sampler may have missed a panel that opened and closed
  between two samples.
- `sq_lat_probe_ticks` frozen across snapshots is consistent with a whole-VM
  stall **and** with the sampler having ended; `sq_lat_probe_done = 1` or a
  `probe_ms` that stopped short of the sample window separates the two. Even
  then, a stall of the VM says nothing about which thread caused it.
- `restore_end − panel_first_input` bounds the replay but mixes the human
  answer, the provider close and the intent write. It ranks the phase; it does
  not time `map_start()` in isolation.
- The probe never proves a wall-clock duration. `gettime()` is level-relative
  and its behaviour inside a single synchronous engine call is unverified
  (`research/storage.md` (part C), "Unverified"). `getrealtime` and
  `getsystemtime` exist in the guest table only under `client_functions`, and
  the extracted stock tree calls them from client scripts (`.csc`) only, so a
  server-side probe cannot use them without its own validation first.

## One snapshot is not a time series

The documented pull happens after quit, so **one run yields one snapshot**: the
values last flushed, not an interval. That snapshot cannot establish that a
freeze happened, nor how long it lasted. It dates the phase boundaries the mod
stamped exactly and it gives the last flushed counter values; a run that says
`panel_first_tick − panel_request = 8000` says the loop had not iterated for
8 s of game time, which is a measurement of that interval, but a flat counter
in the same snapshot does not say "the game froze for N seconds".

To conclude anything about a stall, two pieces of evidence are needed:

1. **A series of samples.** The probe flushes its counters into dvars once a
   second, but whether the engine rewrites `config_zm.cfg` during play is
   unverified. Test it with two `adb pull`s five minutes apart during one run
   and compare the file's content and mtime. If the file changes, mid-run pulls
   give a series and the counters can be read as a function of time. If it does
   not, each run yields exactly one snapshot: run the same protocol several
   times and compare the snapshots, and report the counter values, not a
   duration.
2. **An independent wall clock.** A screen recording with a visible clock (for
   example `adb shell screenrecord`) dates the immobile character, the panel
   appearance and the deaf menu independently of `gettime()`. Correlating the
   video with the run token is what turns "the counter had not advanced" into
   "the interface stopped responding for N seconds".

Without both, the honest report is: at the instant of the snapshot, the entry
counter had advanced to N and the panel counter to M.

## Limits

- One process, one level, solo Zombies, Android only. Nothing here is a PC
  result.
- The sampler runs 12000 iterations at `wait 0.05` (~10 min of game time). After
  that it stops and leaves `sq_lat_probe_done = 1`; the mod stamps stay valid,
  but the counters are frozen from then on by design.
- Sampled counters are read at 20 Hz and flushed once a second: their value can
  lag the last instant before a crash by up to one second. The eight timeline
  stamps written by the mod are exact call-site values.
- `sq_lat_gate_enter` is written at the first line of the gate, even when no
  player exists; `sq_lat_gate_ready` needs a player and stays empty otherwise.
- `sq_lat_panel_first_input` fires on any non-empty event, including a release
  edge that does not correspond to a deliberate press. A panel that closes
  without any input (timeout) leaves it empty, and the reader then reports an
  incomplete run.
- The probe adds a 20 Hz sampling thread. While armed, each measured point costs
  one `getdvar` per stamp attempt (a point already stamped returns at once).
  An **unarmed** build reads `sq_latency_gate` once per level, caches the verdict
  in `level.sq_lat_armed`, and then pays one `isdefined()` per seam call with no
  dvar read — the 20 Hz entry loop included. That is the cost of the measurement;
  compare rates, not absolute playability, against an unarmed build.

## Evidence run for this source

The probe source compiles with the project toolchain:

```sh
gsc-tool -m comp -g t6 -s pc zzz_sq_latency.gsc   # compiled t6/zzz_sq_latency.gsc
tools/test_mod_builtins.py                         # every mod call is a guest builtin
tools/test_roundtrip                               # offline suite unchanged
```

`test_declarations.py` next to this file checks the lab keys stay outside the
save pool, that this README declares them, that the probe is inert without
`sq_latency_gate`, that it refuses to overwrite an older timeline, that the mod
helper writes no level field before its armed() guard, that every point is
stamped once per launch, and that the reset and the reader reject a stale or
incomplete run (including the exact sequence "populated prior results → reset →
run that dies at the gate").
