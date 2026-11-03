# Startup choice before restoration — review and device handoff

This document supersedes the earlier version of this report. The candidate is `4fda1b7513d66a049ef39f326fa701a6f1066a79`, merged
into main at `cfb847b`. Its `mod/` and `tools/` match the independently built
candidate `6170ba3a812a68ab60de3b1d995344d5de8fd983`; the two commits differ
only in `research/RECON.md`. The earlier main baseline `2b1d7d0` disables
`hold_choice` and must not be used for this experiment.
The candidate changes the shared GSC source for PC x86 and Android aarch64;
this is source evidence, not a finding about either engine binary.

`_savequit_main::sq_map_start_hold` snapshots the initial player transform,
invokes `provider::hold_choice`, then `integration::map_start`.
`hold_choice` bypasses the question when a launch intent is already set; with
an existing save and no intent it waits for a choice or 90-second timeout.
`_savequit_transit::restore` records gate elapsed time and transforms; its
readback refusal includes actual and expected position and angles. Diagnostics
are held in the eight-entry `level.sq_runtime.trace` ring and `level.sq_error`
(`mod/_savequit_diag.gsc`), not automatically printed to logcat.

## Build to deploy in a later authorized experiment

From a clean checkout of the exact candidate, with the repository's extracted
stock `artifacts/` available, run:

```sh
git rev-parse HEAD
tools/build_mod.sh --compile-gsc
sha256sum build/mod/mod.ff build/mod/mod.iwd build/mod/mod.json
```

On 2026-11-03 this candidate compiled with GSC Tool 1.6.2.364 and OAT with
zero warnings/errors. The resulting hashes were `mod.ff`
`c7261de15b6faa3cc40ccc00f3b335736070c7ee9e711e809d80509b423ee69d`,
`mod.iwd` `edf9d8a5f7d5629bd7fbf8330cd12d6f77e856920088d02cce9ce19eafdae3f2`,
and `mod.json` `0367b0f94d44800344e8d2166a44fd07754bac3102421e9bb75c326fca02e6da`.
Record actual hashes again; use the compiled scripts from that package. Follow
`mod/README.md` and `tools/probe/restore-android/README.md` for the existing
Android lab installation and backup procedure. Do not use the reader probe: it
forces resume and changes the experiment. No deployment was performed here.

## Controlled Android replay protocol

Use an isolated offline lab profile with one known committed TranZit save. Back
up the complete `players/config_zm.cfg`, loose scripts and installer state
before deployment; record the device identity, candidate SHA, package hashes,
save map/round and the saved origin/angles decoded from the backup. Preserve a
read-only master copy outside the device. Run each case from an identical copy
of that config and the same compiled scripts. Stop the app before restoring the
config between cases; do not overwrite the master. Avoid finishing a round,
game-over, Save & Quit, or any action that can publish or destroy the save;
stop the app after observations and restore the backup after all cases. Verify
backup hashes before and after. Do not mistake a destructive NEW GAME replace
or later round boundary for a read-only action.

For each case, start a fresh app process from that same baseline, record the
screen and times, and collect a separate logcat and config copy. For example,
with the device selected via `ANDROID_SERIAL` and the actual game root checked
first:

```sh
out=artifacts/ask-before-restore
mkdir -p "$out"
adb devices -l > "$out/device.txt"
adb logcat -d -v threadtime > "$out/before.log"
adb pull /sdcard/Emu/pluto_t6_full_game/players/config_zm.cfg "$out/master-config.cfg"
sha256sum "$out/master-config.cfg" > "$out/master-config.sha256"
# After each case, substitute direct-resume, delayed-resume, or new-game:
adb logcat -d -v threadtime > "$out/CASE-logcat.txt"
adb pull /sdcard/Emu/pluto_t6_full_game/players/config_zm.cfg "$out/CASE-config.cfg"
```

Logcat is supplementary: the diagnostic ring is not a logcat stream. For
actual ring observations, build a separate diagnostic package from the same
candidate plus `tools/probe/android-diag/zzz_sq_diag.gsc` using the throwaway
source-root recipe in `tools/probe/restore-android/README.md`. Record its
package hash separately. The probe samples `sq_diag_entered`,
`sq_diag_restored`, `sq_diag_intent`, `sq_diag_open`, `sq_diag_error`,
`sq_diag_count`, and `sq_diag_trace0` through `sq_diag_trace7` every 50 ms for
120 seconds. Capture their live values at each checkpoint through an available
device dvar inspection method, with timestamp, into `CASE-dvars.txt`; the probe
does not itself print them or guarantee config persistence. If no live dvar
reader exists, explicitly record that gap: neither logcat nor a pulled config
alone proves the ring values. Capture the screen to `CASE.mp4` with the lab's
recording method and note any lobby return or loss of input.

1. **Direct resume control:** set the declared `sq_intent` to `resume` in the
   restored lab config before process launch. Launch solo TranZit and record
   gate and restore observations. The explicit intent bypasses the choice;
   expect restored state if replay succeeds.
2. **Delayed RESUME:** restore the same master config, set `sq_intent` empty,
   relaunch the app and map, leave the startup choice open for a measured
   interval shorter than 90 seconds, then choose RESUME. Before the choice,
   expect `entered=0`, `restored=0`; after successful replay expect both 1.
   Compare gate duration and both transforms with the control and saved values.
3. **NEW GAME without restart:** restore the same master config, clear intent,
   relaunch, wait the same interval, then select NEW GAME **without saving**.
   Observe round 1 and continued play in the same launch, with no replay and
   `restored=0`; record whether the process/map restarts. This choice preserves
   the existing save by design. Pull the post-case config and compare the save
   fields with the master; do not claim preservation solely from the HUD.

Expected ring strings on a successful TranZit replay are
`provider: gate choice resume` for the choice path and
`transit: gate elapsed=<ms> origin=<initial> -> <before replay> angles=<initial> -> <before replay>`.
The direct intent bypasses `hold_choice`, so it need not emit the choice line.
Position refusal produces `transit: readback failed: position actual=<vector>
expected=<vector> delta2=<number> angles actual=<vector> expected=<vector>
delta2=<number> gate_ms=<ms> gate_origin=<vector> gate_angles=<vector>`;
other failures carry the relevant refusal field. Position squared error must
be at most 4 and angle squared error at most 0.01 for that readback
(`mod/_savequit_transit.gsc::verify` at the candidate). Success does not emit
actual-versus-expected position/angle values: absence of a refusal is not a
numeric measurement. The gate line is conditional on an initial player and
may be evicted from the eight-entry ring; sample promptly. NEW GAME does not
run the Transit replay and therefore should not emit its replay diagnostic.
Archive the three videos, timestamped dvar captures, logcats, configs, master
hash, build hashes and a short observation table under the output directory.

## Offline verification

On 2026-11-03, candidate `6170ba3` passed `tools/test_roundtrip` (301 tests),
`python3 tools/test_mod_builtins.py` (27 tests), and
`tools/build_mod.sh --compile-gsc` (zero OAT warnings/errors). The integrated
`4fda1b7` has identical `mod/` and `tools/` trees. These checks exercise
source-level behavior and compilation, not a T6 VM or Android acceptance.
An additional run on the integrated tree at `c96667d` completed
`tools/test_roundtrip` with 301 tests passing in 108.851 seconds (exit 0).

## Result: question before the map callback (2026-11-03)

`04134a7` moves `hold_choice()` ahead of the chained
`level.initial_round_wait_func`. TranZit's own callback is only
`flag_wait("initial_blackscreen_passed")` (`zm_transit.gsc:2035`), so the
question used to open after the intro blackscreen.

One armed Android run on the SM-F971B (T6Requiem, token `20261103T222251Z`,
mod stamps read from `config_zm.cfg` with `read_latency.py` unable to validate
the run, see below):

| Stamp | Before `04134a7` | After |
|---|---|---|
| gate entry | 2050 | 2050 |
| panel requested | 7450 | **2050** |
| first panel tick | 7450 | 2050 |
| first accepted input | 17550 | 8000 |
| `map_start()` returned | 19900 | **8200** |
| gate exit | 19900 | 8200 |

The panel opens 5.4 s earlier and the replay behind it costs 200 ms: the map
callback had already returned while the player read the question. Input time is
human and not comparable between runs.

Two limits are recorded, not resolved:

- `sq_lat_entry_ticks` stayed at 0 and `sq_lat_probe_mod` stayed empty, so
  `read_latency.py` refuses the run (`INCOMPLETE RUN`). The eight mod stamps are
  complete and internally ordered; the table above is read from the raw keys,
  not from the reader.
- The 5-10 s after the teleport before the weapons are usable remains outside
  the script window: the gate has returned at 8200 ms. A first-`start_of_round`
  stamp and a first-usable-weapon stamp are the next measurement; the round
  driver is held by the gate, so its post-callback setup is included in what
  the change moved earlier, not what it shortened.

## Unverified

The cause of the reported Android position readback failure is unverified; no
new device trace was supplied. Whether the wait, player movement, a transform,
or another factor accounts for it remains open. Device HUD/input readiness,
full replay and non-destructive same-launch NEW GAME also remain unverified.
The three controlled experiments above are the next evidence needed. Offline
checks do not establish Android acceptance and missing device traces do not
block code review.
