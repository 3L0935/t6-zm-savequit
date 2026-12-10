# Android guest replacefunc semantics probe

Laboratory preparation only. **No device run, deployment or gameplay acceptance
is claimed by this task.** The probe decides whether the Nuketown machine
restore can intercept the stock delivery call before it runs
(`research/android-guest-gsc.md` (part B), `research/nuketown.md` (part C)). It
writes only declared `sq_rf_*` laboratory dvars; it never touches a save-pool
key, the player, the round gate or the stock delivery arrays.

Target of the probe: the **Android guest** `t6zm_guest.elf` (T6Requiem). The
documented PC contract (`research/plutonium-gsc-api.md`, "What Plutonium
documents adding") is not evidence for this build.

## What is measured

The stock PC x86 source
`artifacts/map-compatibility/source/zm_nuked_patch/maps/mp/zm_nuked_perks.gsc`
(SHA-256 `2228824b0399d8af5156a7663ca8697263cbfd509b78214554e48993df0cdfad`)
is the model: `zm_nuked.gsc:169` launches `perks_from_the_sky`, whose first
statement is `level thread turn_perks_on()` (`:329`). `turn_perks_on()` waits
3 s and calls `turn_power_on_and_open_doors()`
(`zm_transit_dr_patch/maps/mp/zombies/_zm_game_module.gsc:119-141`), whose first
two statements set `level.local_doors_stay_open = 1` and
`level.power_local_doors_globally = 1` (`:121-122`). Those two fields are
assigned **nowhere else** in the extracted trees, and `turn_perks_on` is their
only Nuketown path, so `sq_rf_doors=1` (both set) is the observable effect of
the original body. It is not a print line, and it is not the probe's own marker.

`level.flag["power_on"]` is **not** usable as that observable:
`zm_nuked_standard.gsc:21` sets it from the map gamemode, independently of
`turn_perks_on` (`research/RECON.md` §"Nuketown"; the port runs
`ui_gametype=zstandard`, location `nuked`). It is therefore published as
`sq_rf_power`, a secondary key that reads `1` in every Nuketown run and must
never be read as evidence. `StockObservable` in `test_declarations.py` fails if
either field gains a second setter, if the Nuketown patch gains a second caller,
or if `power_on` stops being set outside `turn_perks_on`.

| # | Question | Case |
| --- | --- | --- |
| 1 | `replacefunc` exists and accepts a target on this build | every non-`control` case; compiled call shape |
| 2 | does the replacement actually run **instead of** the original | `qual_nodelegate` (hit but `doors=0`) |
| 3 | can the replacement call the original, and does install timing hold | `qual_saved`, `getfn_saved`, `late` |
| 4 | what fails: missing target, refused install, accepted but never called | `missing`, `late`, `main_not_called` stage |
| + | positive control independent of Nuketown load order | `utility` |

## Capability guard and build

Before loading the script, verify the guest ELF on the device against the
audited digest (`research/RECON.md` §1.2) and confirm that the extension table
registers `replacefunc` (2–3 args, server handler `0x90b8a4`) and `getfunction`
(2 args). Sources: `research/evidence/guest-pluto-builtins.json`,
`research/evidence/replacefunc/`. If the digest differs, STOP — do not load the
script. **Registration is not semantics**: it only makes the experiment
loadable. A GSC `if` cannot protect against an unresolved builtin at link time;
the load log must be checked before interpreting any dvar.

```sh
tools/build_mod.sh --source tools/probe/android-replacefunc \
  --output build/android-replacefunc --compile-gsc
unzip -p build/android-replacefunc/mod.iwd scripts/zm/zzz_sq_replacefunc.gsc \
  > build/android-replacefunc/zzz_sq_replacefunc.gsc
sha256sum tools/probe/android-replacefunc/zzz_sq_replacefunc.gsc \
  build/android-replacefunc/zzz_sq_replacefunc.gsc
```

The compiled script is the deliverable: the port refuses source scripts. The
offline declaration test runs without any device:

```sh
python3 tools/probe/android-replacefunc/test_declarations.py
```

Expected digests for this revision: source `91a7356c4762ebee…`, compiled
`5dcf4c4e933b5361…` (full values in
`research/evidence/replacefunc/identities.json`). A build that does not match
means the source or the toolchain changed: re-run the offline test and update
the evidence before the run.

## Device protocol

One **cold launch per case**. The cases are not combinable: `main()` installs
once, and a second installation in the same process would answer the wrong
question.

1. Stop the app. Back up `players/config_zm.cfg`, the saves, the logs, and any
   existing loose script at the destination. Record guest digest, APK version,
   device, active package, map/mode and UTC times. Use an isolated lab profile
   and the production mod **disabled**. `control` and `utility` may run on any
   Zombies map (the observable and the redirection control do not depend on
   Nuketown); every `qual_*`, `getfn_saved`, `late` and `missing` case must run
   on Nuketown solo, because only there is `turn_perks_on` the stock target.
2. Pull the config to a lab copy and declare then reset before **every** run:

   ```sh
   python3 tools/install_save_keys.py --config config_zm.cfg --replacefunc-probe
   python3 tools/install_save_keys.py --config config_zm.cfg --replacefunc-reset
   ```

   Reset refuses without changing the file if any key is missing; it clears the
   arm key and every result key and stamps a fresh `sq_rf_run` token. Verify
   each `sq_rf_*` line appears exactly once and that no save-pool key is
   declared by this mode.
3. Set the three selector keys for the case — `sq_rf_gate "arm"`,
   `sq_rf_when` (`main`, `init`, `late`) and `sq_rf_mode` — then push the config
   and the compiled script while the app stays stopped:

   ```sh
   adb push config_zm.cfg /sdcard/Emu/pluto_t6_full_game/players/config_zm.cfg
   adb push build/android-replacefunc/zzz_sq_replacefunc.gsc \
     /sdcard/Emu/pluto_t6_full_game/scripts/zm/zzz_sq_replacefunc.gsc
   ```

4. Cold launch offline solo Nuketown, stay in the match at least 15 s, then
   quit normally and pull the config. Keep the prepared config, the pulled
   config, `t6requiem_log.txt` and the match log with the run token.
5. Remove the probe and restore the backup while the app is stopped. Repeat
   with a fresh reset for the next case. Keep every run in its own directory;
   a result without its token is unusable.

Run order matters: `control` first (it validates the observable), then
`utility` (does `replacefunc` redirect a call on this build at all), then
`qual_nodelegate`, `qual_saved`, `getfn_saved`, `late`, `missing`. If
`control` shows `sq_rf_doors` empty or `0`, stop: the observable is invalid and
every later conclusion is void. `sq_rf_power=1` in `control` proves nothing —
the map gamemode sets it on its own.

## Cases

| `sq_rf_when` | `sq_rf_mode` | Install | Replacement | Expected if the route works |
| --- | --- | --- | --- | --- |
| `main` | `control` | none | none | `main=1`, `init=1`, `stage=control`, `doors=1` |
| `main` | `utility` | `common_scripts\utility::flag_set` literal ref | reimplements flag_set, counts | `stage=installed_utility`, `utility>0`, game continues |
| `main` | `qual_nodelegate` | `maps\mp\zm_nuked_perks::turn_perks_on` literal ref | marker only | `stage=installed_qual`, `hit=<token>`, `calls=1`, `doors=0` |
| `main` | `qual_saved` | same literal ref | marker, then saved `getfunction` value | `found=1`, `hit=<token>`, `calls=1`, `delegate=returned`, `doors=1` |
| `main` | `getfn_saved` | `getfunction` value | marker, then that value | `found=1`, `hit=<token>`, `calls=1`, `delegate=returned`, `doors=1` |
| `init` | `qual_*` / `getfn_saved` | after stock map main | as above | `hit` empty, `stage=installed_*`, `doors=1` |
| `late` | `qual_nodelegate` | +5 s thread | marker only | `hit` empty, `stage=late_installed`, `doors=1` |
| `main` | `missing` | nonexistent export via `getfunction` | marker only | `found=0`; the `replacefunc` handler is not disassembled, so a fatal error that loses the run is possible — see below |

A detoured saved address re-enters twice (so `calls=3`) before the depth guard
fires; that pattern is the delegation failure, not a successful delegation.

The `missing` case sends `undefined` to `replacefunc`. Only the `getfunction`
handler was read (`research/android-guest-gsc.md` (part C)); the `replacefunc`
handler body was not, so an `Scr_Error` that kills the run before any dvar is
archived is a possible outcome, not a hypothetical to dismiss. Treat "no dvar
written, process died" as an unresolved failure mode rather than as a logged
refusal. Run it last.

`qual_*` under `sq_rf_when=main` also answers a second question: the compiled
form is `OP_GetFunction maps/mp/zm_nuked_perks turn_perks_on`, a module+name
reference resolved by the VM (`research/evidence/replacefunc/compiled-perk-calls.asm`).
If the module is not in the loaded-script table when custom `main()` runs, the
reference cannot resolve — `sq_rf_stage` and the load log say so. `getfn_saved`
reports that condition explicitly through `sq_rf_found`.

## Reading the keys

| Key | Meaning |
| --- | --- |
| `sq_rf_gate` | `arm` enables everything; empty in production. |
| `sq_rf_when` | `main`, `init` or `late`; selects the install point. |
| `sq_rf_mode` | case name; see the table. |
| `sq_rf_run` | UTC reset token (`--replacefunc-reset`). |
| `sq_rf_probe_run` | token copied by the first install; differs from `sq_rf_run` on a stale config. |
| `sq_rf_repeat` | `1`: freshness guard refused (stale result or missing token). |
| `sq_rf_main` / `sq_rf_init` | `1` when the port called that entry point of the loose script. |
| `sq_rf_stage` | last install step. Full set: `control`, `installing_utility`, `installed_utility`, `lookup_missing`, `replacing_missing`, `installed_missing`, `capture_original`, `installing_qual`, `installed_qual`, `lookup`, `not_found`, `installing_getfn`, `installed_getfn`, `late_installing`, `late_installed`, `main_not_called`, `invalid_mode`, `invalid_when`. |
| `sq_rf_found` | `isdefined` of the `getfunction` result (`missing`, `qual_saved`, `getfn_saved`). |
| `sq_rf_hit` | run token written **by the replacement body** when it is invoked. |
| `sq_rf_calls` | replacement invocation count at the last call. |
| `sq_rf_recursion` | `1`: the depth guard stopped a re-entry (saved original points at the detour). |
| `sq_rf_delegate` | `entered` / `returned` / `no_original` around the saved-original call. |
| `sq_rf_utility` | `flag_set` replacement call count (`utility` case). |
| `sq_rf_doors` | `1` when **both** `level.local_doors_stay_open` and `level.power_local_doors_globally` are set at +12 s — the effect of the original body only. |
| `sq_rf_power` | `isdefined(level.flag["power_on"])` at +12 s. **Secondary, non-discriminating**: the map gamemode sets the same flag, so it reads `1` in every Nuketown run. |
| `sq_rf_calls_final`, `sq_rf_ms`, `sq_rf_done` | final count, `gettime()` and `running`/`done` of the monitor thread. |

`setdvar` archival is asynchronous and a crash loses recent writes: a missing
final key does not prove the step was not reached. Cross-check `sq_rf_stage`
with the process survival, the load log and `t6requiem_log.txt`. A stage that
stops before `installed_*` with a logged script error is a rejected install, not
a silent one.

## Decision rules

- `probe_run` must equal a non-empty `run`, `repeat` must be empty, and `done`
  must be `done`; otherwise the run is unusable.
- `hit=<token>` proves the replacement ran; `doors=1` in the same run proves the
  original body also ran. `hit` and `doors` together (with `recursion` empty and
  `calls=1`) is the only accepted proof of delegation. `power=1` is expected in
  every case and adds nothing.
- `hit=<token>` with `doors=0` in `qual_nodelegate` is the accepted proof of
  **displacement** (the replacement replaced the call instead of adding one).
- `recursion=1` or `calls>1` means a saved function value points at the detour:
  the body never ran (`doors=0`), the replacement cannot delegate that way, and a
  full copy of the body is required.
- `main` empty with `main=1` absent and `init=1` present under `when=main`
  means the port does not call `main()` for a loose script in `scripts/zm` —
  the pre-map install point does not exist and the Nuketown route is closed.
- `stage=installed_qual` with `hit` empty under `when=init`/`late` means the
  replacement was accepted after the call had started: install must happen in
  `main()`.
- `stage=capture_original` with `found=1` and no later `installing_*` means the
  value could not be stored in a level field at that install point; it is a
  level-context failure, not a `replacefunc` refusal.

## Unverified

Everything the device run produces. On the development host the route is established only
by registration (`0x90b8a4`, 2–3 args), the documented PC contract, the compiled
call shape and the offline model; the handler body was not disassembled by this
task. Android `main()` execution for a loose script, function-reference
resolution timing, redirection semantics, delegation, error behaviour and
archival all remain unmeasured until the operator's cold launches are recorded.
