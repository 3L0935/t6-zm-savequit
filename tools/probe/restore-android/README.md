# Android restore proof probes (not shipped)

Two one-shot probes exercise the restore path on T6Requiem without replaying a
whole round by hand. `diag/` keeps the probe that found the VM array-argument
behaviour; it is not part of the restore run.

- `writer/zzz_sq_write.gsc` captures the live TranZit state at map start, then
  overwrites the progression fields with a round-10 snapshot (round, points,
  kills, downs, headshots, one perk, one wall weapon, the Bowie knife, the
  nearest door) and writes it through the real storage core. Spawn speed and
  delay are derived the way the stock driver derives them: speed = 9 × the
  difficulty multiplier, delay = the round-1 base reduced nine times by 0.95
  (the values the start of round 10 carries in a naturally progressed game;
  research/resume-sequence.md §2).
- `reader/zzz_sq_restore.gsc` installs the resume hook before the round driver
  reads it and explicitly sets the canonical resume intent. It observes the
  canonical gate's entered/restored result and reports refusals, then prints the
  restored state, the spawn observation, actor count/health and a one-second
  displacement sample.

Both write only through the dvars the installer declares. This is a probe, not
the shipped entry point: it uses `iprintln` for observation and writes a
synthetic progression on purpose. The save is synthetic: this proves restore,
not capture at a live boundary.

## Build and deploy

Build from a throwaway source root containing the shipped scripts and the probe;
`--compile-gsc` is mandatory on the port:

```sh
tmp=$(mktemp -d)
cp mod/*.gsc "$tmp/"
cp tools/probe/restore-android/writer/zzz_sq_write.gsc "$tmp/"   # or reader/ or diag/
tools/build_mod.sh --source "$tmp" --output build/restore-writer --compile-gsc
python3 - <<'PY'
import zipfile
z = zipfile.ZipFile('build/restore-writer/mod.iwd')
for name in z.namelist():
    if name.startswith('scripts/zm/') and name.endswith('.gsc'):
        open('/tmp/push-' + name.rsplit('/', 1)[1], 'wb').write(z.read(name))
PY
```

The compiled script references its includes (`_savequit_*`) by script path, so
every module must be pushed too, not only the probe.

Declare at least the keys the store writes (`sq_slot00_*`, 19 names from
`tools/lib/savequit_contract.declarations()`) in `players/config_zm.cfg`; the
full 304-key pool is the installer's job. Back up the config before adding them.

## Navigation used (SM-F971B, 2448×1848, screenshots 2048×1536)

`adb shell input tap` uses physical coordinates (screenshot × 1.1953):

| Step | Tap |
|---|---|
| launch | `am start -n com.t6requiem.bo2arm/org.wiiucoop.bo2android.MenuActivity`, wait ~8 s |
| launcher → Zombies | (1820, 1080), then ~45 s for the BO2 boot |
| Zombies → Solo Play | (960, 770) |
| Green Run globe | (1224, 850) |
| TranZit region (diner) | (478, 358) |
| region heading (enter lobby) | (920, 287) |
| START MATCH | (260, 250) |

Capture the right display: `screencap -p -d 4630947004648141459 …` (two displays
exist; display 0 is the game).

## Result (2026-10-29)

```
SQ RESTORED round=10 points=5400 weapon=ak74u_zm melee=bowie_knife_zm speed=72 delay=1.2605 restored=8 skipped=0 unsupported=1
SQ SKIPPED - | UNSUPPORTED character
SQ SPAWNED round=10 zombie_health=1045 actors=10 max_health=1045 speed=72 delay=1.2605 moved2=1404.59
```

The save decoded from the phone config with the offline contract. Evidence:
`research/restore-replay.md` and `research/evidence/restore-android/`.

## Cleanup

Stop the app, remove every pushed script (`main.gsc`, `_savequit_*.gsc`, the
probe), then restore the config backup. The probe leaves its 19 declarations and
the save in `players/config_zm.cfg` until that restore; nothing auto-resumes
unless the startup flow selects resume or a launcher supplies `sq_intent=resume`.
