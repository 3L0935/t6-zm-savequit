# Optional extension loader probe

Owner: forge. Preparation only; no game or device run was performed. This
fixture is independent of production dispatch and does not establish loader
behavior. It writes no save keys and has no optional reference in the core.
Source: `tools/probe/extension-loader/{core,extension}/*.gsc`. It exercises a
minimal registry, not the production capability planner. The `invalid` flag
only records conflict detection; it does not implement capability arbitration.

## Unverified

Both targets must demonstrate that each loose file's `init` actually runs,
that core-only loading continues with no optional file, and when all init
registrations are complete. PC is PE32 x86; Android is AArch64. The fixture's
five-second timer is a measurement point, **not** a proven loader barrier.
Delays force call order only after both init entries are invoked; they do not
force loader enumeration order. A missing marker, compiler success, or an
unflushed log alone proves nothing about the loader. No absent-module lookup
is used. A failed or ambiguous trial blocks dispatch refactoring.

## Repository preparation

From the repository root, the following commands create two isolated source
sets and compiled packages without touching the installation or device:

```sh
mkdir -p build/extension-loader/absent build/extension-loader/present
cp tools/probe/extension-loader/core/*.gsc build/extension-loader/absent/
cp tools/probe/extension-loader/core/*.gsc tools/probe/extension-loader/extension/*.gsc build/extension-loader/present/
python3 tools/probe/extension-loader/check.py
tools/build_mod.sh --source build/extension-loader/absent --output build/extension-loader/compiled-absent --compile-gsc
tools/build_mod.sh --source build/extension-loader/present --output build/extension-loader/compiled-present --compile-gsc
sha256sum tools/probe/extension-loader/core/*.gsc tools/probe/extension-loader/extension/*.gsc build/extension-loader/compiled-{absent,present}/mod.iwd
```

Use fresh directories: remove any stale optional file from the *staging* absent
set before building. Inspect each archive with `unzip -l` to confirm its contents.
For PC the source files are the inputs; for Android extract compiled files:

```sh
mkdir -p build/extension-loader/android-absent build/extension-loader/android-present
unzip -o build/extension-loader/compiled-absent/mod.iwd 'scripts/zm/*.gsc' -d build/extension-loader/android-absent
unzip -o build/extension-loader/compiled-present/mod.iwd 'scripts/zm/*.gsc' -d build/extension-loader/android-present
```

## Future explicitly planned session

No deployment is authorized by this document. Before a separately authorized
session, record build hashes, versions, UTC times, exact script paths, map and
mode; stop the game, isolate the lab profile, back up config, saves, logs and
all destination scripts, and disable production scripts and other probes. Use
one offline solo map throughout. Restore backups after all trials. Configure
`sq_loader_order` and `sq_loader_case` in the lab config before each fresh
launch; collect a fresh full log and process status for each trial. Wait at
least 12 seconds after map entry, then exit normally. A log without both
`SQLOADER barrier` and `SQLOADER continued` is inconclusive. Record screen,
process survival and script load/link errors as independent evidence.

| Files | order | case | Expected fixture markers, if loaded |
| --- | --- | --- | --- |
| core only | core-first | normal | installed/core-init, barrier and continued count=0 invalid=0 |
| both | core-first | normal | core-init before extension-init; registered; barrier count=1 invalid=0 |
| both | extension-first | normal | extension-init before core-init; registered; barrier count=1 invalid=0 |
| both | core-first | duplicate | reject=conflict; barrier count=1 invalid=1 |
| both | core-first | conflict | reject=conflict; barrier count=1 invalid=1 |
| both | core-first | api | reject=api; barrier count=0 invalid=1 |
| both | core-first | late | barrier count=0; reject=late; continued count=0 |

Check actual marker ordering, including registration versus barrier, in the
complete fresh log; late rejection may follow `continued` at the same timestamp.
The conflict trials test two calls from one extension, not loading two files.
Repeat orders with real independently installed extensions in a follow-up if
loader ordering or multiplicity remains ambiguous. Any error or missing marker
is a stop condition, not a successful negative result.

For a planned session, copy each resulting full PC log into a fresh evidence
folder; do not overwrite the game's log. On Android, after verifying the actual
storage root and device selection, collect the guest log and process evidence
with the following read-only commands (replace SERIAL with the recorded serial):

```sh
mkdir -p research/evidence/extension-loader
adb -s SERIAL shell cat /sdcard/Emu/pluto_t6_full_game/t6requiem_log.txt > research/evidence/extension-loader/android-TRIAL.log
adb -s SERIAL logcat -d -v threadtime > research/evidence/extension-loader/android-TRIAL-logcat.txt
sha256sum research/evidence/extension-loader/android-TRIAL*.txt research/evidence/extension-loader/android-TRIAL.log
```

Replace TRIAL for every launch; check the actual guest log location first. Capture
and hash the pre-launch log too to identify stale records. Do not commit private
config, saves, identifiers, or unredacted logs; preserve a timestamped lab copy
outside git and publish only reviewed evidence. Record exact deployment and
rollback commands only after the destination and profile have been identified in
the authorized session; guessing them here risks overwriting existing files.

## Next three experiments

1. Run the complete matrix on PC, recording source hashes, exact launch setup,
   full logs and ordering. Establish absence and continuation first.
2. Repeat the same matrix on Android using compiled bytecode, recording guest
   version/hash and fresh guest and logcat evidence. Diagnose load failures before
   interpreting missing registrations.
3. Measure the proposed real map-start readiness against registration across
   repeated launches and independently loaded files on both targets. If no safe
   barrier is evidenced, evaluate an installation-generated bridge containing
   only installed files; do not change production dispatch before that evidence.
