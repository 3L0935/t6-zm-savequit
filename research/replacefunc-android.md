# replacefunc on the Android guest: prerequisites and decision rule

Owner: forge, task 9e3935f6. **Offline and protocol work only: no game launch, no
device deployment, no mod change, no gameplay acceptance.** PC means the
Plutonium x86 build; guest means the Android aarch64 recompilation
(`t6zm_guest.elf`, SHA-256 `6addeabe…`, `research/RECON.md` §1.2).

This report owns one question — whether `replacefunc` can intercept a map
function before its first call on the guest — and the decision rule that closes
or opens the Nuketown machine route. The delivery/queue design stays owned by
[nuketown-queue-design.md](nuketown-queue-design.md); nothing here replaces its
conclusions.

## Why the route depends on this

`nuketown-queue-design.md` proves offline that two owners of the stock delivery
thread produce two landings for the same machine, and that pre-call interception
yields one. The offline model cannot choose between them: interception is
assumed there, not executed. `research/plutonium-gsc-api.md:195-203` documents
the mechanism from Plutonium's own page, and
`research/evidence/guest-pluto-builtins.json` registers it on the guest. Neither
is evidence that the guest's handler behaves the same way, or that a custom
script can install before the map calls the target.

The stock target, on PC x86 source
`artifacts/map-compatibility/source/zm_nuked_patch/maps/mp/zm_nuked_perks.gsc`
(SHA-256 `2228824b0399d8af5156a7663ca8697263cbfd509b78214554e48993df0cdfad`):

* `zm_nuked.gsc:169` launches `perks_from_the_sky` after `init_nuked_perks`;
* `perks_from_the_sky` (`:327-329`) starts with `level thread turn_perks_on()`,
  which owns the power-on and the machine delivery schedule;
* `turn_perks_on` (`:321-325`) waits 3 s, then calls
  `turn_power_on_and_open_doors()`;
* that function (`zm_transit_dr_patch/maps/mp/zombies/_zm_game_module.gsc:119-141`)
  starts with `level.local_doors_stay_open = 1` and
  `level.power_local_doors_globally = 1` (`:121-122`), then runs
  `flag_set( "power_on" )`.

The two door fields are assigned nowhere else in the two extracted stock trees,
and `turn_perks_on` is their only Nuketown path — a fact now enforced by the
`StockObservable` guard in `tools/probe/android-replacefunc/test_declarations.py`
(which fails, never skips, when `artifacts/` is absent). `sq_rf_doors=1` (both
fields set) is therefore a measurable effect of the original body that does not
require a print line and does not depend on the probe's own marker. It is the
observable the probe uses.

`level.flag["power_on"]` is **not** such an observable:
`zm_nuked_standard.gsc:21` sets it from the map gamemode's `main()`, outside
`turn_perks_on`, and the port runs `ui_gametype=zstandard` (location `nuked`,
`RECON.md:1161`), so it reads `1` in every Nuketown run, including a run where
the body never executed. The probe still publishes it as `sq_rf_power`, a
secondary key explicitly documented as non-discriminating.

## What is established

1. **Guest registration.** The extension table registers `replacefunc`
   (`0x17e1090`, server handler `0x90b8a4`, client `0x90b8c0`, 2–3 arguments)
   and `getfunction` (`0x17e10a4`, handler `0x90b8dc`, exactly 2 arguments).
   Copied row: `research/evidence/replacefunc/guest-builtin-rows.json`.
   Registration only proves the names resolve at link time on an audited build.
2. **PC contract, documented.** The first argument is the exact function, given
   as a `module::name` reference; the second is the replacement; the call must
   be installed before the target runs; custom-script `main()` runs before
   gametype and map `main()`; engine-direct callbacks, gametype/map `main()` and
   `gamemode_callback_setup()` cannot be replaced. Source:
   `research/plutonium-gsc-api.md`, "What Plutonium documents adding".
3. **Compiled shape of both install forms.** `replacefunc(
   maps\mp\zm_nuked_perks::turn_perks_on, ::sq_rf_replacement )` compiles to
   `OP_GetFunction maps/mp/zm_nuked_perks turn_perks_on`, i.e. a module+name
   reference the VM resolves, not a baked code address. The
   `getfunction("maps/mp/zm_nuked_perks", "turn_perks_on")` form compiles to a
   runtime builtin call. Both are accepted by the project's T6 compiler with
   zero warnings; the probe source and the shipped bytecode are hashed in
   `research/evidence/replacefunc/identities.json`, and the emitted calls are in
   `compiled-perk-calls.asm` and `compiled-utility-call.asm`.
4. **The lookup walks the loaded-script object table.** `getfunction` resolves a
   canonicalized path plus an export in the currently loaded script objects and
   returns `undefined` on a miss without calling `Scr_Error`
   ([getfunction-engine-semantics.md](getfunction-engine-semantics.md)). The
   compiled `OP_GetFunction` reference has the same module+name shape. A direct
   consequence, not a runtime observation: **install correctness depends on
   whether the target module is already in that table when custom `main()`
   runs** — which is exactly what the probe measures.
5. **The mod's entry points today.** `mod/main.gsc` has an empty `main()` and
   does all wiring in `init()`. If the stock delivery call has already started
   when `init()` runs, an interception placed there cannot affect it. This is a
   code fact; whether `main()` is even called for a loose script on the guest is
   *not* established.
6. **The probe is inert and bounded.** `tools/probe/android-replacefunc/`
   (source SHA-256 `91a7356c…`, bytecode `5dcf4c4e…`) writes only declared
   `sq_rf_*` laboratory dvars, refuses a stale token, writes no save-pool key,
   uses no `PrintLine`/`println`/`iprintln`, and guards delegation with a depth
   limit so a detoured saved address cannot recurse without bound. Offline
   declarations, reset, refusal-on-missing-key, source invariants, the stock
   observable guard (single setter, single Nuketown caller) and a simulation of
   the replacement body pass (`tools/probe/android-replacefunc/test_declarations.py`,
   16 tests; full `test_roundtrip`, `test_mod_builtins` and
   `test_install_savequit` suites still green).

## What is not established

Runtime behaviour on the guest, entirely:

1. whether the port calls `main()` for a loose script dropped in `scripts/zm`
   (every earlier probe had an empty `main()`, so none observed this);
2. whether `replacefunc` accepts a module+name reference and/or a type-10
   `getfunction` value, and what it returns or throws on a target that does not
   resolve;
3. whether it redirects **future** calls, including a call already launched as a
   thread before install;
4. whether a function value captured by `getfunction` before install still
   reaches the original body afterwards, or re-enters the replacement;
5. dvar archival and capacity for the 20 `sq_rf_*` keys on this build.

## Decision rule (what the probe run decides)

Run order and per-case expectations are in
`tools/probe/android-replacefunc/README.md`. One cold launch per case, Nuketown
solo, production mod disabled. A run is usable only when `sq_rf_probe_run`
equals the reset token, `sq_rf_repeat` is empty and `sq_rf_done` is `done`.

| Observation | Conclusion |
| --- | --- |
| `control` gives `main=1`, `init=1`, `doors=1` | the observable and both entry points are valid |
| `control` gives `doors` empty or `0` | observable invalid: stop, no conclusion is allowed |
| `utility` reaches `installed_utility` and `utility>0` | `replacefunc` redirects script calls on this build |
| `qual_nodelegate` gives `stage=installed_qual`, `hit=<token>`, `doors=0` | the replacement ran **instead of** the original |
| `qual_saved`/`getfn_saved` give `hit`, `calls=1`, `delegate=returned`, `doors=1`, no `recursion` | the original is reachable through the saved value: delegation is available |
| `recursion=1` or `calls>1` | a saved value points at the detour (and `doors=0`): delegation needs a full body copy or is unavailable |
| `stage=installed_*` with empty `hit` under `when=init` or `late` | accepted after the call started: install must move to `main()` |
| `stage=main_not_called` (or `main` empty under `when=main`) with `init=1` | the port does not call `main()` for a loose script: no pre-map install point exists |
| `stage` stops at `replacing_missing` / `lookup_missing` without a logged error | unresolved target: the `replacefunc` handler is not disassembled, so a fatal error that loses the run is possible; absence of dvars is not a silent no-op |

`sq_rf_power=1` is expected in every Nuketown run and is never read as evidence
(the map gamemode sets `flag("power_on")` on its own).

## Verdict on the Nuketown machine route

> **Revision note 2026-11-05 (static registry, task `9ae71744`).** The first
> bullet of the conclusion below is superseded. The global
> `v6-map-unsupported` refusal no longer exists: an unknown map resumes through
> the mandatory generic core and names its omissions, and Nuketown has a
> player-only adapter (`mod/_savequit_nuketown.gsc`, static registry row
> `nuketown / zm_nuked / zstandard / nuked`). What stays refused on Nuketown is
> its map **progression** — the four randomized perk machines and the
> Pack-a-Punch — reported as `nuketown-machines`. The probe verdict on machine
> interception itself is unchanged by this revision.

**The route is not closed. It is conditionally open, and still unproven.** No
static fact forbids it: the guest registers the builtin, the compiler emits the
documented call, and the target call and its observable are identified on the
extracted stock source. But every property that decides *effectiveness* —
`main()` execution, resolution timing, redirection, delegation — is a runtime
property of the port, and none has been measured. The probe in this task is the
gate, not the answer.

Revision note (iter 2): the first version of this report used
`level.flag["power_on"]` as the observable. That was wrong as an exclusive
observable: `zm_nuked_standard.gsc:21` also sets it from the map gamemode, so
`qual_nodelegate` could never show `power=0` and delegation could be reported
without the original body running. The observable is now the two door fields set
only by `turn_power_on_and_open_doors`; `StockObservable` fails if either gains a
second setter, if the Nuketown patch gains a second caller, or if `power_on`
stops being set outside `turn_perks_on`.

Consequently:

* the map keeps its `v6-map-unsupported` refusal and no adapter is enabled;
* a successful probe run only clears the **interception prerequisite**. The
  remaining blockers from `nuketown-queue-design.md` (replaying a landed machine
  through `bring_perk` with its identity-dependent offset, trigger/blocker
  relocation, initialization and `turn_perks_on` ordering against the resume
  gate) stay open and still require their own device protocol;
* the route becomes **closed** on this build if either `main()` is not called
  for loose scripts, or an install from every available pre-map point is
  accepted but never invoked. In that case a native or full-script-override
  route is the only remaining option, and that is a separate decision.

## Next three experiments

1. Run the probe's `control` and `utility` cases on the audited guest build;
   without them no later case is interpretable.
2. Run `qual_nodelegate` then `qual_saved` on Nuketown solo, in `main()`; record
   process survival, `t6requiem_log.txt` and the match log with the token.
3. If `main()` is not called, run `init` and `late` to bound what an
   `init()`-time install can still affect, then decide between a
   full-script-override route, a native detour, or dropping the map.
