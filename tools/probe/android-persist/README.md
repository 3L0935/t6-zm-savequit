# Android persistence probe — two launches, one verdict

Proves the only route the port supports end to end: **`setdvar` on a dvar that
already exists with the archive bit, flushed by the engine itself**, read back
by a later process after the app is killed and relaunched.

No `cmdexec`, no `writeconfig`: on the port `cmdexec` applied once per run at
best, dropped the second pair and rejected `;` batches, and `writeconfig` is a
console-only command that does not exist there
([research/t6requiem-port.md](../../../research/t6requiem-port.md#part-f-t6requiem-android-port-loader-printing-and-persistence), "Persistence on
the port"). The engine writes dirty archived dvars on its own; an undeclared dvar
is never archived at all (probe key `t6sq_ghost` never reached the config).

Everything below runs against the phone, one map per launch, ~20 s each.

## What the probe proves, and what it cannot

| Question | Answer | Where |
|---|---|---|
| Does `setdvar` on a declared key reach the config file on the port? | Already observed (`g_banIPs`, `t6sq_probe_key`) | t6requiem-port.md (part F) |
| Does a value in `config_zm.cfg` get **read at boot** so a later process sees it? | **This probe** | verdict `MATCH` |
| Does a 1020-character value survive that round trip? | **This probe** | `t6sq_p_biglen` |
| Would a *real* save round-trip? | Follows once the route is green: production uses the same `setdvar`/declared-key route (`mod/_savequit_store.gsc`, `apply()`), so the acceptance run is a save + relaunch + panel check | card on the Saved Games panel |

The probe is deliberately dumb: a fixed nonce baked into the compiled script, so
nothing has to be rebuilt between the two launches, and the reader can never
learn the answer from anywhere but the reloaded config.

## Keys (six, all declared empty by `prepare.py`)

| Key | Writer | Reader |
|---|---|---|
| `t6sq_p_phase` | `""` → `w` (written last) | `w` → `r` |
| `t6sq_p_nonce` | `k9w3-persist-v1` | — |
| `t6sq_p_big` | 1020 chars (our store's cap) | — |
| `t6sq_p_stamp` | writer's `gettime()` | — |
| `t6sq_p_reply` | — | `MATCH` / `MISSING` / `OTHER:<value>` |
| `t6sq_p_biglen` | — | length the reader saw of `t6sq_p_big` |

One key is deliberately **not** declared: `sqp_p_mem`. Undeclared dvars are never
archived (that is the `t6sq_ghost` result), so it lives in memory and dies with
the process. The writer sets it; any later instance of the script in the same
process sees it and stays silent. Without it, a second level load before the app
restart would "read back" its own write and report a meaningless `MATCH`.

Phase 3 (any launch after the reader) does nothing, so an accidental extra
launch cannot muddy the evidence.

## 1. Prepare (host, no game)

```sh
A="adb -s adb-R3GL800KSKV-kwQgf5._adb-tls-connect._tcp"   # serial from `adb devices -l`
R=/storage/emulated/0/Emu/pluto_t6_full_game
out=artifacts/android-persist-run
mkdir -p "$out"

$A shell dumpsys package com.t6requiem.bo2arm | grep -E "versionName|versionCode" | tee "$out/version.txt"
$A pull "$R/players/config_zm.cfg" "$out/config-before.cfg"
$A shell ls "$R/scripts/zm/" > "$out/scripts-before.txt"   # no other zzz_sq_* probe may be there

python3 tools/probe/android-persist/prepare.py \
    --config "$out/config-before.cfg" --output "$out/lab-config.cfg"
python3 tools/probe/android-persist/prepare.py --check "$out/lab-config.cfg"

# compile: the port loads only PC-format T6 bytecode
g=${GSC_TOOL:-gsc-tool}
w=$PWD/build/probe-persist
mkdir -p "$w"
cp tools/probe/android-persist/zzz_sq_persist.gsc "$w/"
(cd "$w" && "$g" -m comp -g t6 -s pc "zzz_sq_persist.gsc")
ls -l "$w/compiled/t6/zzz_sq_persist.gsc"      # magic must be 80 47 53 43 0d 0a 00 06
xxd -l 8 "$w/compiled/t6/zzz_sq_persist.gsc" | tee "$out/bytecode-magic.txt"
```

`prepare.py` only prepends `seta t6sq_p_* ""` lines for the keys the config does
not already carry, keeps every original byte and the file's newline style, and
refuses a copy where a probe key already holds a value. It is idempotent.

## 2. Install the lab state

```sh
$A push "$out/lab-config.cfg" "$R/players/config_zm.cfg"
$A push "$w/compiled/t6/zzz_sq_persist.gsc" "$R/scripts/zm/zzz_sq_persist.gsc"
$A shell "cd $R/scripts/zm && ls -l zzz_sq_persist.gsc && sha256sum zzz_sq_persist.gsc"
sha256sum "$w/compiled/t6/zzz_sq_persist.gsc"     # must match the line above
$A shell "grep -c 'seta t6sq_p_' $R/players/config_zm.cfg"   # 6
```

## 3. Launch 1 — the writer

Start the app, enter one **offline solo** map, stay 20 s (the probe writes at
t+3 s), quit the match to the main menu, then **close the app completely** (swipe
it out of the recents; do not just background it).

```sh
$A pull "$R/players/config_zm.cfg" "$out/after-writer.cfg"
python3 tools/probe/android-persist/check.py --after "$out/after-writer.cfg"
```

Expected here: `INCONCLUSIVE` with `t6sq_p_phase "w"` — that is the *write* side
landing, nothing more. If `t6sq_p_phase` is still empty, the write never reached
disk: stay longer in the match and quit through the menu before closing (the
engine flushes the config on its own schedule).

## 4. Launch 2 — the reader, after a full app restart

Relaunch the app, enter one offline solo map, stay 20 s, close the app.

```sh
$A pull "$R/players/config_zm.cfg" "$out/after-reader.cfg"
python3 tools/probe/android-persist/check.py \
    --after "$out/after-reader.cfg" --before "$out/lab-config.cfg"
```

`--before` is not decoration: a lab copy that already held a phase or a reply
would make a green verdict meaningless, so the verifier refuses it.

| Exit | Verdict | Meaning |
|---:|---|---|
| 0 | `PASS` | the nonce written before the restart was read after it, and a 1020-character value came back whole. The route is proven on the port. |
| 1 | `FAIL` | the route died: `OTHER:` = something else came back, `MISSING` with the nonce on disk = the config is written but never reloaded (route match-scoped), empty nonce = the write side failed. |
| 2 | `INCONCLUSIVE` | the run is unusable: reader never completed (`phase != "r"`), dirty lab copy, or unreadable config. Re-run, do not interpret. |

## 5. Restore

```sh
$A push "$out/config-before.cfg" "$R/players/config_zm.cfg"
$A shell "rm -f $R/scripts/zm/zzz_sq_persist.gsc"
$A shell "cd $R/scripts/zm && ls -l"
```

Keep `$out` (both configs, the version line, the bytecode hash): it is the whole
evidence for the card.

## Offline checks (no phone, no game)

```sh
python3 tools/probe/android-persist/tests.py     # 18 tests: declarations, idempotency, every verdict path
```

The tests pin the two failures that would otherwise be silent: a key the script
writes but the lab config never declares, and a verdict that is green on a run
that proves nothing.
