# Inter-round capture probe (bounded, not a release hook)

Purpose: prove on a real build that the capture adapter (a) installs a
synchronous callback in the stock round driver, (b) captures the live state it
claims, (c) publishes and reads it back through the storage core, (d) leaves no
save behind, and (e) lets the round continue normally after release.

It does **not** prove the v1 save boundary. `level.round_wait_func` runs before
`level.round_number++`, so the probe saves the *completed* round. The release
hook must sit after the increment and before `round_over()`; installing that
point needs the loader experiment in `research/resume-sequence.md`
(Unverified). Do not ship this probe as the save hook.

## Build

The probe includes the mod scripts, so build from a throwaway source root that
contains both:

```sh
tmp=$(mktemp -d)
cp mod/*.gsc "$tmp/"
cp tools/probe/capture-boundary/zzz_sq_capture.gsc "$tmp/"
tools/build_mod.sh --source "$tmp" --output build/capture-probe --compile-gsc
```

`--compile-gsc` is mandatory for the Android port (compiled bytecode only).
Copy `build/capture-probe/mod.iwd` into a lab profile; never install over an
existing mod without a profile backup.

## Run (offline solo, planned lab test only)

1. Back up `players/config_zm.cfg` and the lab mod folder. Declare the save pool
   with `tools/install_save_keys.py --root <profile>` first; the probe writes
   through the same keys, so an undeclared key silently would not persist.
2. Start BO2 Zombies, Solo, TranZit, start match, let round 1 end normally.
3. Read `SQCAP` lines from the match log (`logprint`), e.g.
   `mods/<active-mod>/games_mp.log`, plus `t6requiem_log.txt` on Android.
4. Expected sequence: one `init installing` line, one `HOLD round=1` at the end
   of round 1, `SAVED` + `READBACK round=1 points=... doors=N`, `DESTROYED`,
   `RELEASE round=1 actors=0` (no zombie is alive at the round boundary), then
   `START round=2` and `ACTORS round=2 axis>0` exactly once.
5. A `FAIL ...` line with `level.sq_error` is a real result: record it, do not
   retry blindly.
6. Stop the app, remove the probe script, restore the profile backup.

## What each line proves

| Line | Claim |
|---|---|
| `init installing` | the mod entrypoint ran before the driver used the pointer |
| `HOLD` | the stock driver called the replacement synchronously |
| `CHAINED ...=yes` | the map's own callback was preserved, not silently replaced |
| `SAVED` / `READBACK` | capture + storage core round-tripped live state |
| `DESTROYED` | the probe left the pool clean |
| `START` once, `ACTORS>0` | release did not duplicate or suppress the spawner |

## Open questions this probe cannot close

- Post-increment boundary and the threaded per-player round-end upgrades
  (`_zm_pers_upgrades`, threaded after `round_wait_func`) that may still change
  perks/weapons after any pre-`round_over` capture.
- Android parity of `level.round_wait_func` installation; the proven Android
  test installed `level.initial_round_wait_func`, a different pointer.
- Persistence across a process restart: the probe destroys its save, so the
  restart read-back remains the storage task's own experiment.
- A 3-primary loadout (Mule Kick) is refused by design; see
  `notes/BACKLOG.md`.
- The captured `spawn_speed`/`spawn_delay` are the **completed** round's values:
  this callback runs before `round_think` updates them and increments the round
  (`_zm.gsc:3496-3508`). Another reason the probe is not the final save hook.
