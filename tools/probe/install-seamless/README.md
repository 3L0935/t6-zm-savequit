# install-seamless probe (lab, two launches)

Question: can the drop-in alone (scripts + one new file in `players/`) declare
the archived save keys, with **no edit of `players/config_zm.cfg`**?
Design and static evidence: [research/release-packaging.md](../../../research/release-packaging.md#part-a-seamless-install-drop-in-only-no-python-no-config-edit).

Nothing here edits the player's config: the protocol only **pulls** it, and the
restore pushes back the backup taken before launch 1.

## Files

| file | goes to (Android, BO2 root) | goes to (PC, `storage/t6`) |
|---|---|---|
| `build/install-seamless/scripts/zm/zzz_sq_declare.gsc` (compiled) | `scripts/zm/zzz_sq_declare.gsc` | `raw/scripts/zm/zzz_sq_declare.gsc` |
| `players/t6sq_dp.cfg` | `players/t6sq_dp.cfg` | `players/t6sq_dp.cfg` |

Expected hashes (rebuild and compare before pushing):

```
98537b7cf34391038805fc60b3cb650ffb56a284685ae1db2d65ca599e40279f  zzz_sq_declare.gsc (compiled, 2286 B)
3e25ed0c1796520ca32485f64fabd607e5a0cc4580ce87abf662c0022777a080  players/t6sq_dp.cfg
```

## Offline checks (no game)

```sh
python3 tools/probe/install-seamless/gen_cfg.py --check
python3 tools/probe/install-seamless/tests.py
bash tools/build_mod.sh --source tools/probe/install-seamless --output build/install-seamless
sha256sum build/install-seamless/scripts/zm/zzz_sq_declare.gsc tools/probe/install-seamless/players/t6sq_dp.cfg
```

## Android protocol

Needs adb trusted by the phone (re-pairing: `research/storage.md`
§G.4). `root=/sdcard/Emu/pluto_t6_full_game`, `out=artifacts/install-seamless-run`.
The production `sq_*` scripts may stay installed: on the port they issue no
`cmdexec` (`sq_flush` returns early off PC), so the probe's `cmdexec` is the
first of the run.

0. Game closed. Back up and record:
   ```sh
   mkdir -p $out
   adb pull $root/players/config_zm.cfg $out/config-before.cfg
   grep -c '^seta sq_dp_' $out/config-before.cfg   # must print 0
   adb shell ls $root/scripts/zm/ > $out/scripts-before.txt
   ```
1. Place the two files (this **is** the drop-in; no config edit):
   ```sh
   adb push build/install-seamless/scripts/zm/zzz_sq_declare.gsc $root/scripts/zm/
   adb push tools/probe/install-seamless/players/t6sq_dp.cfg $root/players/
   ```
2. **Launch 1.** Start the app, a solo Zombies map, stay in game ≥ 45 s, quit to
   the menu, close the app. Then:
   ```sh
   adb pull $root/players/config_zm.cfg $out/config-after1.cfg
   adb pull $root/t6requiem_log.txt $out/log1.txt
   adb shell find $root -name games_mp.log            # pull the newest one
   python3 tools/probe/install-seamless/check.py --stage 1 \
       --after $out/config-after1.cfg --before $out/config-before.cfg
   ```
   Expected: `PASS`, and in `games_mp.log`
   `SQDP start state=` → `SQDP exec applied ms=<n>` → `SQDP written n=320`.
   Also grep `log1.txt` for `t6sq_dp` (`execing t6sq_dp.cfg from disk` or
   `Exec From Disk failed to open t6sq_dp.cfg`); absence proves nothing.
3. Kill the process so launch 2 is a fresh one:
   `adb shell am force-stop <package>` (`adb shell pm list packages | grep -i t6`).
4. **Launch 2.** Same map, ≥ 15 s in game, quit, close. Then:
   ```sh
   adb pull $root/players/config_zm.cfg $out/config-after2.cfg
   python3 tools/probe/install-seamless/check.py --stage 2 \
       --after $out/config-after2.cfg --before $out/config-before.cfg
   ```
   Expected: `PASS`; log line `SQDP read verdict=PASS biglen=1020`.
5. Restore, game closed:
   ```sh
   adb push $out/config-before.cfg $root/players/config_zm.cfg
   adb shell rm $root/scripts/zm/zzz_sq_declare.gsc $root/players/t6sq_dp.cfg
   ```

## Reading the result

| stage 1 | log | meaning | next |
|---|---|---|---|
| PASS | `exec applied` | R3 works on the port: one `cmdexec` + drop-in file declared 320 archived keys | stage 2; then the production card |
| FAIL `sq_dp_ready absent` | `exec timeout` | file not found or command dropped | experiment 2 of the research file (`main/`, later `cmdexec`) |
| FAIL `sq_dp_ready absent` | no `SQDP` line | the probe did not run (64-script cap, load failure) | check `autoexec script(s) found`, `zzz_sq_declare` in `t6requiem_log.txt` |
| FAIL `"d"` | `exec applied`, no `written` | exec fine, writes not flushed before exit | longer stay in game; flush timing |
| FAIL `sq_dp_mem` present | — | `setdvar` archived an unknown name: contradicts `GScr_SetDvar 0x79dc98` | re-read the static finding |

Stage 2 FAIL with a stage-1 PASS means the config is written but not reloaded,
which is the question of `research/storage.md` (part G).

## PC variant

Same two files under `storage/t6` (table above), config
`storage/t6/players/plutonium_zm.cfg`; the probe's `SQDP` lines go to the
match log (`main/console_zm.log` / `games_mp.log`, see
`research/plutonium-gsc-api.md` §"PC restart round trip"). Pass the PC
config to `check.py`. A FAIL here with `exec timeout` means the PC search path
does not include `storage/t6/players/`; record which, it decides whether PC
shares the Android drop-in.
