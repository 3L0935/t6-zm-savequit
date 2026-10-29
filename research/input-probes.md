# Runtime input probes E3 and E2 (task 1245b280)

2026-10-29/30. Runtime probe work continuing
[`gsc-input-and-pause.md`](gsc-input-and-pause.md) §5. PC evidence only in this
revision: Android is prepared and **BLOCKED** (see the runbook at the end).
Owner of this file: this task. It does not restate `frontend-menu.md`,
`resume-sequence.md` or `storage-core-gsc.md`.

## Verdicts

| Probe | Verdict |
|---|---|
| **E3** — are gameplay buttons readable under `freezecontrols(1)`? | **Yes for all three tested buttons, in gameplay, on PC.** `usebuttonpressed()` (`+activate`, keyboard E), `meleebuttonpressed()` (Q) and `adsbuttonpressed()` (right mouse) each produced edges *inside* the frozen window. The hudelem panel stays on screen under `freezecontrols(1)` with its highlight on the held row. |
| E3 — tap vs hold | **Distinguishable in samples** (tap 2–3 samples, hold 19+), but the exact release tail is **not** measured reliably: synthetic XTest input occasionally loses the key release and latches a bit for seconds. Needs a human-operated repeat. |
| E3 — button already held when the panel opens | **Not captured.** Every run logged `INIT value=0`; the first poll happens while the Buried intro cutscene is still playing, and gameplay input is ignored there. The guard (initial state is never a press) is covered by `tools/test_input_probe`, not by runtime. |
| **E2** — `precachemenu`/`openmenu` on the phone | **Not executed** (Android blocked). Scenario and commands ready below. |

This does **not** prove SPEC §3.4 visual acceptance, and it does not make the
input surface navigable: no builtin returns a direction, dpad, axis or key
state (`gsc-input-and-pause.md` §1.5). E3 says the *one-bit* fallback works, not
that a one-bit carousel is a menu.

## Evidence identities

| Item | Value |
|---|---|
| PC client | `…/Plutonium/games/t6zm.exe`, PE32 i386, SHA-256 `2aff340f22f0c68bf46511c7bbc6167e4bb84524817f54cae08e8f60e6f9afc3` |
| Prefix | `/home/elo/HDD/jeux/Plutonium` (GE-Proton 11-9, launched through `umu-run`) |
| Map / gametype | `zm_buried`, `zclassic` (solo, offline) |
| Probe source | `tools/probe/input/zzz_sq_input.gsc` + `_sq_input_edges.gsc`, SHA-256 `9ac616fa…08bda8` / `17ec166c…013a7` |
| Probe logic test | `tools/test_input_probe` (GSC source executed by `tools/lib/gsc_offline.js` against `tools/lib/input_edges.py`) |
| Raw trace | [evidence/input-probes-pc.log](evidence/input-probes-pc.log) |
| Panel screenshots | [evidence/input-probe-frozen.png](evidence/input-probe-frozen.png) (title `FROZEN`, melee row highlighted), [evidence/input-probe-open.png](evidence/input-probe-open.png) |

## E3 — scenario, as deployed

`zzz_sq_input.gsc` is one loose raw script plus the include that holds its state
machine. Sequence: find the player (`getplayers()`, fallback `level.player`) →
wait until `level.round_number >= 1` + 3 s → build a 3-row hudelem panel with a
highlight bar → `freezecontrols(1)` → **FROZEN 35 s** → `freezecontrols(0)` →
**OPEN 35 s** → summary → destroy.

Each row is polled every `wait 0.02` by its own thread through
`sq_edges_step()`: first sample = initial state (`INIT`, never a press), then
`DOWN` on the 0→1 edge and `UP <run>` on 1→0, where `run` is the number of
consecutive true samples. A heartbeat logs `HB` and a 20-sample `GRID` block
gives the tick grid: **50 ms per sample**, i.e. one server frame at `sv_fps` 20.

Deployment (PC, loose script, the same destination the installer uses for
scripts):

```sh
ROOT=~/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/storage/t6
cp tools/probe/input/zzz_sq_input.gsc tools/probe/input/_sq_input_edges.gsc "$ROOT/raw/scripts/zm/"
cp tools/probe/input/pc/zzz_sq_input_verbose.gsc "$ROOT/raw/scripts/zm/"   # PC only: logprint mirror
```

`logprint()` produced **no** sink on this PC build (nothing in `console.log`,
`console_zm.log` or `main/games_mp.log`), so the PC deployment adds
`zzz_sq_input_verbose.gsc`, whose `main()` sets `level.sq_input_verbose`; the
probe then mirrors every line through `println()`. That mirror must never be
deployed on the port (`println` is the reported crash candidate,
`android-port.md` §3). On the port `logprint` is the route that works.

### Raw trace, frozen window (t=3500 → 38500 ms)

```
SQIN INIT use value=0 frame=0 t=3500
SQIN INIT melee value=0 frame=0 t=3500
SQIN INIT ads value=0 frame=0 t=3500
SQIN BOOT map=zm_buried t=3500 frame=0
SQIN PHASE FROZEN frame=0 t=3500 health=5000 downed=0
SQIN GRID t=4000 … t=4950            (20 samples, 50 ms apart)
SQIN DOWN ads n=1 frame=410 t=24050
SQIN UP ads n=1 run=2 frame=412 t=24150
SQIN DOWN ads n=2 frame=434 t=25250
SQIN DOWN melee n=1 frame=460 t=26550
SQIN UP melee n=1 run=3 frame=464 t=26700
SQIN DOWN melee n=2 frame=478 t=27400
SQIN DOWN use n=1 frame=552 t=31100
SQIN UP use n=1 run=2 frame=554 t=31200
SQIN DOWN use n=2 frame=560 t=31500
SQIN PHASE OPEN frame=700 t=38500 health=5000 downed=0
```

Every one of those DOWN/UP lines is between `PHASE FROZEN` and `PHASE OPEN`:
the three builtins keep reporting while the controls are frozen, and the server
VM keeps running (`HB` lines continue through the window).

### Raw trace, open window

```
SQIN UP melee n=2 run=337 frame=814 t=44250
SQIN UP use n=2 run=257 frame=816 t=44350
…
SQIN PHASE DONE frame=1400 t=73500 health=5000 downed=0
SQIN SUM use down=4 up=4 true_samples=286 max_run=257 last_run=22
SQIN SUM melee down=5 up=5 true_samples=367 max_run=337 last_run=16
SQIN SUM ads down=4 up=4 true_samples=428 max_run=385 last_run=32
```

The 257- and 337-sample runs correspond to a key physically held across the
phase boundary (E held ~17 s during match start). They are **too long for the
melee hold that was actually sent** (~2 s), which is the latch problem below.

### What the screenshots show

`input-probe-frozen.png`: gameplay on Buried, panel at screen centre reading
`SQ INPUT PROBE - FROZEN`, rows `melee` (with the white highlight bar behind it
and the held marker), `use -`. `input-probe-open.png`: same panel with the
`OPEN` title. So the panel is drawn and legible under `freezecontrols(1)`, and a
held button is visually distinct from an idle one.

## What is proven, and what is not

Proven on PC (log + screenshots above):

1. A loose raw script in `raw/scripts/zm/` runs on Plutonium T6; `main()` and
   `init()` are executed (`Script source … loaded successfully from raw`).
2. `freezecontrols(1)` does **not** suppress `usebuttonpressed()`,
   `meleebuttonpressed()` or `adsbuttonpressed()` in gameplay.
3. The hudelem panel keeps rendering and updating under `freezecontrols(1)`.
4. Tap and hold produce different run lengths (2–3 vs 19+ samples) on the same
   poll loop.
5. `usebuttonpressed()` follows the keyboard `+activate` binding (E), not
   `+reload` (R): an R press produced no `use` edge in the same window.
6. The sample period is one 50 ms server frame (`GRID`, `sv_fps` 20).

Not proven / contaminated (see `Unverified` at the end):

- Exact release tails. Synthetic `xdotool` key events sometimes lose the
  release, so a bit can stay true for seconds (the 257/337-sample runs).
- The "already held at panel open" runtime case: input during the intro
  cutscene is ignored, and the probe's first poll always lands there.
- Anything on the phone.

Two probe bugs were found and fixed by these runs, worth keeping:

- `waittillframeend` in a tight `while (true)` loop **hangs the server** on
  Plutonium PC: `level.time` froze at 550 ms while the loop counter reached
  26 000 and the game had to be killed. Use a timed `wait` for polling.
- T6 copies arrays across a call boundary: `st = step(st, v)` must store the
  returned state back, otherwise the machine restarts at every sample (the
  first version logged `INIT` every frame).

## E2 — phone: scenario and commands (BLOCKED)

Not executed: the Android lab was locked/closed for most of this task. The
scenario below is the one from `gsc-input-and-pause.md` §5, made runnable.

```sh
# 1. build the two probes as port bytecode (one file, include is inlined)
tools/build_mod.sh --source tools/probe/input --output build/probe-input --compile-gsc
unzip -p build/probe-input/mod.iwd scripts/zm/zzz_sq_input.gsc > build/probe-input/zzz_sq_input.gsc
sha256sum build/probe-input/zzz_sq_input.gsc

# 2. deploy as a loose script next to the existing ones (backup first)
adb shell "sha256sum /sdcard/Emu/pluto_t6_full_game/players/config_zm.cfg"
adb pull /sdcard/Emu/pluto_t6_full_game/players/config_zm.cfg backup-config_zm.cfg
adb push build/probe-input/zzz_sq_input.gsc /sdcard/Emu/pluto_t6_full_game/scripts/zm/zzz_sq_input.gsc

# 3. launch, Zombies > Solo > Green Run > Town > Survival > Start Match
adb shell am start -n com.t6requiem.bo2arm/org.wiiucoop.bo2android.MenuActivity
# navigation coordinates measured in research/round-gate-android.md (2448x1848):
#   Zombies (1810,850)  Solo Play (960,770)  Green Run (1224,850)
#   Town (1290,690)     Survival heading (1660,575)  Start Match (260,250)

# 4. E3 inputs: touch buttons. Hold = one swipe with a duration, tap = input tap.
adb shell input swipe 2200 1500 2200 1500 1000   # hold the use/fire button 1 s
adb shell input tap 2200 1500                    # tap the same button
# repeat for the melee and ADS buttons at their measured coordinates

# 5. read the trace: logprint writes games_mp.log, not the guest log
adb shell "cat /sdcard/Emu/pluto_t6_full_game/mods/*/games_mp.log" | grep SQIN
adb shell screencap -p /sdcard/sq_e3.png && adb pull /sdcard/sq_e3.png

# 6. E2: second, separately enabled probe — precachemenu + openmenu + menuresponse
#    (same script skeleton, guarded thread), plus the stock name from
#    game["menu_leavegame"]; watch the phone screen and the same log.

# 7. cleanup
adb shell "rm /sdcard/Emu/pluto_t6_full_game/scripts/zm/zzz_sq_input.gsc"
adb push backup-config_zm.cfg /sdcard/Emu/pluto_t6_full_game/players/config_zm.cfg
```

Unknown before the run: the on-screen touch-button coordinates on the port (the
port's control overlay has never been captured), and whether touch buttons set
the same bits as the gamepad ones. Both are part of what E3 on Android answers.

## Next three experiments, in order

1. **Human-operated PC repeat** of the same run, hands on the keyboard, to get
   honest release tails and the "held at open" case (hold E before the cutscene
   ends, keep holding until `INIT`). Success: `INIT value=1` once, and
   `UP run` within a few frames of the physical release.
2. **Android E3** with the runbook above, after capturing the touch overlay
   layout. Success: the same three `DOWN`/`UP` lines inside the FROZEN window,
   plus a screenshot of the panel on the phone.
3. **E2 on Android** (`precachemenu`/`openmenu`), including the stock
   `popup_leavegame` name and the `LUI open_ingame_menu` error line. Success:
   a rendered popup and a logged `menuresponse` pair.

## Corrections to earlier notes

- **`logprint()` is not a PC trace sink** with a loose raw script: no line
  reached `console.log`, `console_zm.log` or `main/games_mp.log`. On the port it
  is the working route (`round-gate-android.md`). Use `println` for PC probes.
- **`waittillframeend` is not a safe poll yield** (see above). Stock uses it in
  client scripts and in waits that are already frame-paced.
- **`isdowned()` is BO3+**, not a T6 builtin: the first probe build died with
  `Unresolved external : "isdowned"` and `SV_Shutdown`. T6 stock tests
  `isdefined(self.revivetrigger)` (`_zm_laststand.gsc:56`).
- **`usebuttonpressed()` is bound to `+activate` (E)**, not `+reload` (R), on a
  keyboard-only bind set.

## Unverified

- Release tail in frames/ms on either target (synthetic input is unreliable).
- A button already held at the first poll (`INIT value=1`) — never observed.
- Whether `freezecontrols` suppresses any button on the port; PC says it does
  not for melee/ADS and did report use inside the window.
- Whether the port's touch buttons drive the same button bits at all.
- E2 in every respect: nothing was run.
- Whether the panel remains drawn during the *native pause* (a different
  question from `freezecontrols`; still open in `gsc-input-and-pause.md`).
- `sv_fps` was not read directly; 50 ms per sample is inferred from `GRID` and
  from the heartbeat (`HB` 1000 ms apart = 20 samples).
