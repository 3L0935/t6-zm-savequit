# Android guest script surface: builtins, replacefunc, getfunction, extension loading

What GSC can call on the Android guest (aarch64 recompilation) and how it differs from PC: the call-surface failure, replacefunc and getfunction semantics, the optional extension loader probe and builtin shadowing by fusion.

This file merges former standalone research documents, one part each. Section numbers carry the part letter (`§B.3` is section 3 of part B); a bare `§n` inside a part refers to that part. Short aliases defined in a part preamble (for example **AF**, **AL**) keep pointing at the part they name.

| Part | Former file | Subject |
|---|---|---|
| A | `android-call-surface.md` | Android call surface: the `get_players` entry failure and the generic guard |
| B | `replacefunc-android.md` | replacefunc on the Android guest: prerequisites and decision rule |
| C | `getfunction-engine-semantics.md` | Dynamic function lookup and function equality |
| D | `android-getfunction-probe.md` | Android guest dynamic function probe |
| E | `extension-loader-probe.md` | Optional extension loader probe |
| F | `fusion-builtin-shadowing.md` | Fusion and builtin shadowing: why the choice rows were empty |

## Part A: Android call surface: the `get_players` entry failure and the generic guard


Owner: forge, task 3a6969f9. Date: 2026-11-01. Static/offline work only: no game
launch, no device deployment, no game or profile write, no dependency installed.
PC means the Plutonium x86 build; guest means the Android aarch64 recompilation
(`t6zm_guest.elf`, SHA-256 `6addeabe…`, `research/RECON.md` §1.2).

### A.1 The incident

`mod/_savequit_entry.gsc` `first_player()` called `get_players()`.

* `research/evidence/guest-server-builtins.tsv` (1,516 rows, conventional
  resolver tables of the guest) has **no** `get_players` row.
* `research/evidence/pc-builtins.tsv` has none either: it is not a builtin on
  either target.
* It is a **stock script helper**, not a builtin:
  `patch_zm/maps/mp/_utility.gsc:1574` is `get_players() { players = getplayers();
  return players; }`; `patch_zm/common_scripts/utility.gsc:261` is the
  one-argument variant. Source: the ignored extracted tree
  `artifacts/pc-round-source-recovered/` (`research/gsc-sources.md` (part B)).

Consequence on the guest: a script-function reference to a name that is neither
a guest builtin nor defined in the included scripts. The guest carries that
failure path as `Scr_GetFunction` (`0xa696ac`; symbol table
`research/evidence/guest-symbols.txt:22`, table reconstruction
`research/engine-notes.md:333`), which emits
`unresolved %s%s%s (%u arguments): not a builtin of this game and not in the
included scripts (Plutonium-only function?)` — `research/RECON.md` §1.2 quotes
the message only. `entry::arm()` calls `first_player()` on every install
attempt, so arming fails; when the installer marker is present but `arm()`
returns 0, `main.gsc` starts no loop and the whole device stays inert, panel
included. PC hid the bug because its script set ships the stock helper.

### A.2 The fix

Call the builtin the stock helper wraps: `getplayers()`.

| Target | Table row | Handler | Builtin id | Arity |
| --- | --- | --- | --- | --- |
| guest | `functions` `0x1ed8210` | `Scr_GetPlayers()` `0x4d14ac` | `0x2ae` | 0–1 |
| PC | `functions` `0xd42d90` | `0x847600` | `0x2ae` | 0–1 |

Semantics used by the entry:

* zero players (before the client exists, or an empty server) returns an empty
  array, so `first_player()` returns `undefined` and `arm()` logs
  `entry: no player` and returns 0;
* one element per connected client (stock iterates it, e.g. `_zm.gsc:3364`
  `players = getplayers();` then `players.size` / `players[i].pers[...]`, and
  `_zm.gsc:3462` in the round-start loop; `_zm_perks.gsc:2638` indexes
  `get_players()[j]`), so solo yields exactly one candidate, no duplicate to
  filter, and `players[0]` is the first client. `_zm.gsc:176` is *not* one of
  those sites: it reads `get_players().size` through the stock helper;
* the mod already used this primitive in `_savequit_resume::sq_first_player` and
  the map adapters. The lookup now lives once in `mod/_savequit_players.gsc`
  (`sq_players()` / `sq_first_player()` / `sq_solo_player()`), which the entry,
  the resume hook and the map adapters `#include`. The entry had its own copy of
  the same four lines, and so did resume and each map adapter; there is now one
  definition and one behaviour to maintain. `sq_solo_player()` is the adapter
  contract: one connected client, `undefined` otherwise.

Why not `getentarray("player", "classname")` (the fix left uncommitted in the
main working tree): it is registered on both targets, but it enumerates
*entities carrying that classname*, not the level's client list. In solo that is
one entity, yet the query no longer reproduces the stock helper, and the
classname/ordering assumption is unverified. `getplayers()` is the same call the
engine's own `get_players()` makes on both builds.

Shipped-artifact check: in the compiled `build/mod/mod.iwd`,
`scripts/zm/_savequit_entry.gsc` disassembles to
`OP_ScriptFunctionCall "" sq_first_player 0 2` (a bare call resolved by its
`#include`), `scripts/zm/_savequit_players.gsc` to
`OP_ScriptFunctionCall "" getplayers 0 2`, and the compiled
`_savequit_store.gsc` `raw()` emits `OP_GetDvar` and `OP_IsDefined` directly (no
`ScriptFunctionCall`), which is what makes the two exception rows VM operations
rather than script references. No `get_players` remains in any script.

### A.3 The guard

`tools/test_mod_builtins.py` (analysis in `tools/lib/mod_builtins.py`, Python 3
standard library only). It tokenises every `mod/*.gsc` and applies one rule per
call kind:

| Kind | Must satisfy |
| --- | --- |
| bare global `name(` | defined in the same file or an `#include`d mod file, or a `functions`/`common_functions` row of the guest TSV, or a `pluto_functions` row of `guest-pluto-builtins.json`, or a declared exception with a reason |
| `path::name` | a `scripts\zm\_savequit_*` target must define `name`; a stock target must be declared in `tools/lib/mod_stock_refs.tsv` **and**, when the extracted stock tree is present, must define `name` there (the port loads the same PC game data) |
| `::name` | the current file or its `#include` closure must define `name`. The token is emitted with or without `(`, because a function pointer is a bare reference: the reviewer's repro is `::sq_round_change` → `::sq_round_chang` in `_savequit_boundary.gsc`, which the guard used to pass and which `gsc-tool -m comp` compiles without an error. A renamed seam function now fails here instead of at runtime. |
| `receiver name()` | `name` must occur in a guest **server** method table of the TSV (`methods__*`, `s_methods__*`) or in the extension dump's `pluto_methods` |

It fails on an exception row no call uses and on a declared stock reference no
call uses, so neither allowlist can rot, and it fails on a stock reference that
is not declared at all. That last rule is what makes the guard fail-closed in a
fresh worktree: `artifacts/` is gitignored, so a typo in a stock `path::function`
would otherwise only produce a diagnostic note. Exception rows accept only
`language` and `opcode` kinds: a `plutonium` row would allowlist a name that is
absent from the guest, that is, exactly the incident class, so
`read_exceptions()` rejects that kind with an explicit message. Current rows:
`tools/lib/mod_builtins_exceptions.tsv` (`isdefined` = VM intrinsic
`OP_IsDefined`, `getdvar` = VM opcode `OP_GetDvar`, both proven directly by the
shipped bytecode) and `tools/lib/mod_stock_refs.tsv` (the ten stock helpers
listed below).

Baseline on this tree: **1,591 call sites over 24 scripts**, all resolved; 10
qualified stock references, each declared and each re-verified against the
extracted patch_zm tree when it is present (in this worktree it is absent, so
the run prints the ten names as unverified); two exceptions; every method name
present in the guest server method tables; two relative function pointers
(`::sq_round_change`, `::sq_initial_wait`), each defined in its own module. Unit
fixtures plant `get_players()` in a synthetic module and assert the guard fails;
a fixture types `give_perkk` in the real `_savequit_restore.gsc` source and
asserts the guard fails *without* the stock tree; another types
`::sq_round_chang` in the real `_savequit_boundary.gsc` source and asserts the
same for a relative pointer, so the fail-closed path is tested, not assumed.

The ten declared stock helpers (`tools/lib/mod_stock_refs.tsv`):
`_zm_audio::change_zombie_music`, `_zm::round_one_up`,
`_zm_perks::give_perk`, `_zm_perks::solo_revive_buy_trigger_move`,
`_zm_blockers::door_opened`, `_zm_buildables::player_get_buildable_piece`,
`_zm_buildables::player_take_piece`, `_zm_buildables::onuseplantobjectuts`,
`_zm_buildables::player_build`, `common_scripts\utility::flag_set`.

The test checks **name existence**, not argument counts, entity-class ownership
or runtime behaviour.

The guard is part of the standard offline gate:
`tools/collect_integration_evidence.sh` runs it next to `tools/test_roundtrip`,
captures its exit status and refuses to finish green when the guard failed: the
bundle records `CALL-SURFACE GUARD FAILED (exit N)` and the script itself exits
non-zero (the other sections still run, so the bundle stays complete). Verified
by running the script with a `python3` shim that makes only the guard fail:
exit 1, marker present. No global `pipefail` is set, because the existing
`| grep` pipelines legitimately exit 1 on "no match".

### A.4 What else the guard found

* `cmdexec` (`_savequit_main.gsc:76`) is **not** PC-only: it is absent from the
  conventional TSV but registered in the guest extension resolver
  (`research/evidence/guest-pluto-builtins.json`, `pluto_functions`, server
  wrapper `0x90b9bc`). It therefore needs no exception. Its guest binding is
  still unproven at runtime (`research/plutonium-gsc-api.md`), and it is only
  reached when `integration::target()` is `"pc"`.
* No other unresolved global call, qualified reference or method name exists in
  `mod/`.
* The relative-pointer rule sees exactly two function pointers,
  `::sq_round_change` (`_savequit_boundary.gsc:30`) and `::sq_initial_wait`
  (`_savequit_resume.gsc:24`), both defined in their own module. The other `::`
  occurrences under `mod/` are inside comments (`_savequit_diag.gsc:10`,
  `_savequit_json.gsc:6`, `_savequit_main.gsc:45`,
  `_savequit_integration.gsc:369`, `_savequit_panel.gsc:145`), which the scanner
  drops before tokenising, and the qualified stock paths, which stay one token.
* `research/integration-seams.md:415` lists `get_players` among engine
  primitives; it is a stock script helper. That file is not owned by this task
  and was not edited.
* The stale "storage read caveat" in `mod/README.md` (which claimed `getdvar`
  was a missing guest function) was corrected here, pointing at the opcode
  evidence.

### A.5 Unverified

* **Resolver scope.** The guard reads the guest **server** tables only: for
  globals `functions` and `common_functions`, for methods `methods__*` and
  `s_methods__*` of `research/evidence/guest-server-builtins.tsv`, plus the
  server rows of the Plutonium extension dump (`pluto_functions`,
  `pluto_methods`). `research/evidence/guest-builtins.json` also holds 250
  `client_functions`, 91 `client_project_functions`, 166 `client_methods` and 46
  `client_project_methods` rows; none of them is read (142 method names and 218
  function names exist only on the client side). `getplayers` exists under
  `functions`, so the fix is unaffected.
  The direction of the resulting error is conservative for the mod: a name
  registered only on the client resolver is reported as unresolved (a false
  failure, to fix by reading the client tables) rather than accepted and left to
  fail in game. That matters because the mod runs in the server script set, as do
  the stock scripts that call `getplayers()` (`_zm.gsc:3364`, `_zm.gsc:3462`).
  Reading the client tables is a separate change to the guard's table model.
* Whether the guest rejects a script at load or resolves the name on first call.
  The error string lives in `Scr_GetFunction`, which the call path uses; the
  observable guarantee is that `arm()` cannot complete on the port, not that the
  file is refused while loading.
* No phone run was made: the entry's arming and the panel are not accepted.
* Name existence does not prove argument counts, entity-class ownership or
  behaviour. Method names are checked against the server method tables because
  static class inference is not implemented, so a method that exists only on a
  client class is reported as a failure.
* The stock-reference declaration is only re-verified when the extracted tree is
  present, and `artifacts/` is gitignored. In a fresh worktree the guard fails on
  an undeclared reference and on an unused row, but a typo present in *both* the
  call site and `tools/lib/mod_stock_refs.tsv` would pass on the declaration
  alone. Reading the stock body before adding a row is the compensating control;
  running `tools/test_mod_builtins.py --stock-source <tree>` closes it.
* `getplayers()` availability at map init on the guest is a table fact, not a
  runtime capture.

### A.6 Next three experiments

1. Deploy the compiled build with the installer marker to the phone and confirm
   `entry: armed at round N` in the diagnostic ring at the first boundary, then
   that the volume opens the panel.
2. Confirm `t6r_modspath` is defined on the phone (`integration::target()`
   returns `"port"`), so `sq_flush` never reaches `cmdexec`; if it is absent,
   `target()` says `"pc"` and the extension call is attempted on a guest
   binding that is not proven.
3. Add argument-count checking against the TSV `min_args`/`max_args` columns
   once a call-site parser handles nested calls and vectors reliably.

## Part B: replacefunc on the Android guest: prerequisites and decision rule


Owner: forge, task 9e3935f6. **Offline and protocol work only: no game launch, no
device deployment, no mod change, no gameplay acceptance.** PC means the
Plutonium x86 build; guest means the Android aarch64 recompilation
(`t6zm_guest.elf`, SHA-256 `6addeabe…`, `research/RECON.md` §1.2).

This report owns one question — whether `replacefunc` can intercept a map
function before its first call on the guest — and the decision rule that closes
or opens the Nuketown machine route. The delivery/queue design stays owned by
[nuketown.md](nuketown.md#part-c-nuketown-delivery-reconciliation-conditional-design-2026-11-04); nothing here replaces its
conclusions.

### Why the route depends on this

`nuketown.md` (part C) proves offline that two owners of the stock delivery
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

### What is established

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
   ([android-guest-gsc.md](android-guest-gsc.md#part-c-dynamic-function-lookup-and-function-equality)). The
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

### What is not established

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

### Decision rule (what the probe run decides)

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

### Verdict on the Nuketown machine route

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
  remaining blockers from `nuketown.md` (part C) (replaying a landed machine
  through `bring_perk` with its identity-dependent offset, trigger/blocker
  relocation, initialization and `turn_perks_on` ordering against the resume
  gate) stay open and still require their own device protocol;
* the route becomes **closed** on this build if either `main()` is not called
  for loose scripts, or an install from every available pre-map point is
  accepted but never invoked. In that case a native or full-script-override
  route is the only remaining option, and that is a separate decision.

### Next three experiments

1. Run the probe's `control` and `utility` cases on the audited guest build;
   without them no later case is interpretable.
2. Run `qual_nodelegate` then `qual_saved` on Nuketown solo, in `main()`; record
   process survival, `t6requiem_log.txt` and the match log with the token.
3. If `main()` is not called, run `init` and `late` to bound what an
   `init()`-time install can still affect, then decide between a
   full-script-override route, a native detour, or dropping the map.

## Part C: Dynamic function lookup and function equality


Owner: owl. 2026-11-02. Scope: binary evidence for the identity gate in
`buildables.md:761–782`. No deployment, game launch, prefix write, or changes to
the Android probe. **Android lookup and equality are established statically;
PC equality is established; PC extension lookup remains unverified.** Static
findings are not runtime acceptance.

> **Superseded on one point (2026-11-02, orchestrator).** This document asks the
> provider to stay `callback-unsupported` until provenance is bounded. The
> identity gate was then amended (commit `2caf81d`, `buildables.md` (part A)
> §« Identity gate, amended ») to accept equality with the installed hook and to
> refuse only a failed or differing resolution; the measured guest run
> (`android-guest-gsc.md` (part D)) supplies that equality. The turbine bench
> route is implemented on that basis (`29ff0d5`). PC lookup parity stays out of
> scope for the increment. The binary evidence below is unchanged and remains
> the reference for what a lookup may return.

### Artifacts and evidence

All new evidence is in [evidence/getfunction-engine](evidence/getfunction-engine/).
`identities.json` records full file digests and lengths:

| Target | SHA-256 | Architecture |
| --- | --- | --- |
| Android `t6zm_guest.elf` | `6addeabea61ded13dc3b33a82197f287d29288e0a39549886530a50876925c71` | ELF32, AArch64 instructions, 32-bit guest values |
| PC `games/t6zm.exe` | `2aff340f22f0c68bf46511c7bbc6167e4bb84524817f54cae08e8f60e6f9afc3` | PE32, x86 |
| PC `bin/plutonium-bootstrapper-win32.exe` | `684e8844ec6a7451e13a68afcf12a23436404a63ed6f1b4099cf3329205c257c` | PE32, x86 |

The historical `<APK>` extraction was absent. A **read-only**
`adb shell pm path com.t6requiem.bo2arm`, then `adb pull` of its installed
`base.apk`, recovered the APK into `/tmp/owl-getfunction-base.apk`. Its digest
is `5f49507caf46e6f3e00c5cc03a62c5768cb0d2d33bb692e367e219ccb6e2f628`.
Local ZIP extraction of `assets/guest/t6zm_guest.elf` produced
`/tmp/owl-getfunction-guest.elf`, 32,187,732 bytes, with the exact historical
guest digest. This justifies reuse of the historical registration table;
neither pull nor extraction executes the game or probe.

Primary evidence is `nm -S -C`, `llvm-objdump -d --demangle` for guest and
`objdump -d -Mintel` for PC, plus direct PE table reads. Complete selected guest
bodies are in `guest-handlers.asm`, with symbol sizes in `guest-symbols.txt`
and file offsets/body digests in `guest-locations.json`. PC bodies and table
entries are in `pc-equality.asm`, `pc-equality-types.json`, and
`pc-locations.json`. Addresses below are **virtual addresses**, not file offsets.

REA `open_binary` identified the PC artifact, but the first native query
(`search_strings`, literal `cannot compare`) hit the host's 300-second deadline.
The session log observed before close reported `java.lang.OutOfMemoryError:
Java heap space` in Ghidra constant propagation. No successful native-query
Evidence ID was returned. The unchanged query was not repeated; `close_binary`
returned `result:null`. Accordingly, no REA decompilation is cited as evidence.

### Android: missing module/export is a normal undefined result

Registration: existing `evidence/guest-pluto-builtins.json` gives `getfunction`
two arguments and server handler `0x90b8dc`. The newly captured
`guest-wrapper.asm` proves `scrpluto_getFunction_sv()` passes instance **0** to
`scrpluto_getFunction(int)` at `0x90b540`.

The complete handler (`0x90b540`, size `0x1d4`) establishes:

1. `Scr_GetString(instance, 0)` supplies the script path, then
   `scrcustom_canonicalPath` (`0x90873c`) normalizes it into a 128-byte buffer.
   `Scr_GetString(instance, 1)` supplies the export name (`0x90b54c–0x90b578`).
2. It iterates an existing object table: stride 24 bytes, instance stride
   20,000 bytes. Null objects are skipped (`0x90b584–0x90b5c4`). An object's
   path string is obtained from the 16-bit field at object `+0x30`, normalized,
   and compared using `scrcustom_equals` (`0x90b5c8–0x90b610`).
3. For a matching path, the export table starts at object plus the 32-bit
   offset at `+0x1c`. Export count is the 16-bit field at object `+0x34`;
   entries are 12 bytes. The export name index is at entry `+8`, and comparison
   calls `scrcustom_iequals` (`0x90852c`), not a name-only global lookup
   (`0x90b614–0x90b664`, `0x90b694–0x90b6c0`).
4. Success computes **object base + entry's 32-bit code offset at `+4`** and
   passes that address to `scrpluto_addFunction` (`0x90b668–0x90b68c`).
5. Exhausting all objects, or exhausting exports in the first matching object,
   reaches `0x90b704`: `Scr_AddUndefined(instance)` at `0x90b708`, followed by
   return. There is no missing-module/export `Scr_Error` call and no loader
   call on this path. A script present on disk but absent from this table is
   not loaded by this builtin. Duplicate matching paths do not cause a search
   of later objects after the first path match's export search fails.

This is a nonfatal **lookup miss for valid string arguments and a valid VM**.
It is not a guarantee that every malformed invocation is nonfatal:
`Scr_GetString` delegates argument conversion to `Scr_GetConstString`
(`0x9229c0`, call at `0x9229d8`), and return-value allocation can exhaust the
VM stack. The successful allocator itself calls `Sys_Error` at `0x90af54`
when its stack boundary is reached. These are distinct from a lookup miss.

Path normalization creates additional aliases, independently of same-path
replacement. The complete `scrcustom_canonicalPath` body is at VA/file offset
`0x90873c`, size `0x170`, SHA-256
`48af51dd2d00f2691fc471c71ad8030cc035b175a7d3b1ec2f26fb0aadf041be`.
Its helper `scrcustom_lower` (`0x9084f0–0x908528`) folds ASCII `A` through `Z`
only. The path loop changes backslash to slash (`0x908784–0x9087c4`). After
normalization, paths longer than four bytes lose a trailing `.gsc` or `.csc`
(`0x9087fc–0x90889c`); the literal bytes are at VA/file offsets `0x11da630`
and `0x11da628`, recorded in `lookup-static-followup.json`.

Consequently, `MAPS\\ZM_EXAMPLE.GSC`, `maps/zm_example.csc` and
`maps/zm_example` have the same normalized lookup key (static derivation,
not a runtime test). Both the requested path and object path take this route.
The helper copies into a size-limited buffer via `scrcustom_cat`
(`0x90869c–0x908738`), keeping at most size minus one bytes; the handler uses
128-byte buffers. Different longer inputs sharing their first 127 normalized
bytes can therefore also alias. The body contains no dot-segment resolution
or repeated-slash collapse. Do not equate this helper with filesystem
canonicalization or infer loader precedence from it.

Export comparison is separately ASCII case-insensitive through
`scrcustom_iequals` (`0x90852c–0x9085e0`), which uses the same lower helper.
These are verified **Android guest lookup** properties; PC lookup parity is
not established. A canonical stock-looking spelling is not stock provenance.

### Android: equality compares the exact 32-bit code address

`scrpluto_addFunction(int, unsigned char*)` (`0x90aec0`, size `0x18c`) writes
type **10** at the new `VariableValue +0`, then the supplied code address at
`+4` (`0x90b010–0x90b03c`). The value occupies an eight-byte VM slot; native
AArch64 instruction width does not turn its payload into a 64-bit pointer.

`Scr_EvalEquality(int, VariableValue*, VariableValue*)` is `0x9194f0`, size
`0x644`. Equal operand types bypass `Scr_CastWeakerPair2`; its type-10 branch
at `0x91956c–0x919570` goes to `0x919a9c`. That branch writes result type 7,
loads both payloads with `ldr w`, compares with `cmp w1,w0` at `0x919ab8`,
and writes `cset eq` as the result (`0x919abc–0x919ad0`). Thus two function
values compare equal exactly when their current 32-bit code addresses match.
No name comparison, tolerance, serialization, or source hash participates.

### PC x86: exact function equality; extension lookup unresolved

The type-name pointer table at `0xd64d38` maps index **10** to the NUL string
`function` at `0xc50e1c`. The comparison routine at `0x5add50` first compares
operand types (`0x5add62–0x5add6e`), then indexes the table at `0x5adf78`.
Entry 10, at file offset `0x1ad3a0`, is `0x5adf4c`.

At `0x5adf4c–0x5adf64`, the code writes result type **7**, loads the first
32-bit payload at `+4`, executes `cmp eax,[esi+4]` (`0x5adf57`) and `sete cl`
(`0x5adf5a`), then stores that Boolean at `+4`. This is the same exact
function-value equality rule as the guest. `pc-vm-callsite.asm` additionally
records the interpreter call at `0x8f6b5e` with two adjacent eight-byte stack
values. The PC function name is inferred from its behavior and guest parity;
the stripped PE has no observed `Scr_EvalEquality` symbol.

A bounded search for the complete NUL-terminated strings `getfunction` and
`getfunctionname` finds neither in this `t6zm.exe`. It finds them in the
bootstrapper at file offsets **`0x7df8c` / `0x7df98`**. This does **not** prove
registration, a handler address, or failure semantics. The bootstrapper's
section inventory includes `.payload`, `.cld`, `.clr`, `.main`, `.themida`,
and `.boot`; a simple search for absolute pointers to the strings did not
identify a handler. PC nonfatal absence semantics therefore remain open.

A further bounded offline search is captured in `lookup-static-followup.json`:
the two bootstrapper strings map through `.clr` to VAs `0x1274e98c` and
`0x1274e998`. Scanning all file bytes for their exact little-endian 32-bit
VA, RVA and file-offset representations finds zero occurrences. This rules
out those direct encodings in this file only; it does not rule out computed,
relative, decoded or runtime-installed references. No PC handler body was
recovered, so miss semantics and path/export normalization remain unverified.

### Consequence for the buildables identity gate

Guest evidence supports resolving an export on the intended loaded map,
checking `isdefined`, then comparing two function values for exact address
identity. PC equality is also supported, but PC miss behavior is not proven.
Keep `callback-unsupported`; no provider or fallback is enabled by this report.

**Separate trust limitation (derived from the lookup body):** the handler
resolves an export from the currently loaded script object. It does not check
stock script bytes or provenance. If a replacement script occupies the same
canonical path and export, resolving that path returns the replacement's
address. Comparing a live hook to that result can detect a hook redirected
elsewhere, but cannot certify stock provenance of a same-path replacement.
The contract's claim that lookup excludes **all same-path/export overrides is
invalidated** by this body: same-key replacement and normalization aliases
remain outside what address equality can reject. Additional provenance
evidence or a narrower explicitly reviewed trust boundary is required.
**The global identity/provenance gate is not cleared.** RECON and the contract
remain owned by main; this report supplies evidence for their correction.

### Unverified

- PC extension registration, actual handler, valid-string miss result, and
  path/export normalization, and whether runtime patches change the on-disk
  comparison branch.
- Android runtime continuation on misses and comparison against live stock
  hook values: owned by forge's existing probe, not duplicated here.
- Stock provenance of same-path replacement exports and effects of detours
  on loaded export addresses versus invocation; equality alone cannot prove it.

Next three experiments, in order:

1. Consume forge's existing Android probe logs, tied to this exact guest
   digest, for success, absent module, absent export, same/different function
   comparison and continuation. Do not launch a second Android probe.
2. In a separately planned PC test, capture the loaded Plutonium registration
   entry for `getfunction`, its handler bytes and module digest; follow its
   missing-module/export branches. Compare live VM equality bytes with the
   on-disk `0x5adf4c` body before transferring this static result to runtime.
3. In an isolated, planned fixture, replace one same-path script/export while
   preserving its public name; compare its live hook with independent lookup.
   Include case, separator and `.gsc`/`.csc` aliases and duplicate canonical
   object keys, recording object order and the selected code address.
   Use the outcome to establish a provenance gate or revise the identity
   contract before enabling the turbine provider.

## Part D: Android guest dynamic function probe


`tools/probe/android-getfunction/` prepares isolated device trials of dynamic
lookup and equality; its README specifies capability preflight, controls,
artifacts and interpretation. The guest aarch64 extension inventory
`research/evidence/guest-pluto-builtins.json` records `getfunction` with two
arguments and server handler `0x90b8dc`. The required dynamic-resolution and
exact-equality gate is specified in `research/buildables.md` (part A), “Normative
TranZit bench replay contract”. This is static registration evidence only.

### Measured on the audited Android guest, 2026-11-02

One launch on the Samsung SM-F971B (`com.t6requiem.bo2arm`), TranZit, probe case
`safe` which chains the three non-fatal trials in a single run. Values read from
`players/config_zm.cfg` after the session, `sq_gf_stage = safe_returned`:

| Key | Value | Meaning |
|---|---|---|
| `sq_gf_stock` | 1 | `getfunction("maps/mp/zm_transit_sq", "builable_built_custom_func")` resolves: the two-argument form works on the guest |
| `sq_gf_first` / `sq_gf_second` | 1 / 1 | both lookups defined |
| `sq_gf_equal` / `sq_gf_unequal` | 1 / 0 | two resolutions of the same function compare **exactly equal**, and the negation is consistently false |
| `sq_gf_hook` | 1 | `level.buildable_built_custom_func` is installed by the map at map start |
| `sq_gf_hook_resolved` | 1 | the dynamic lookup returns a defined value for the installed hook |
| `sq_gf_hook_equal` / `sq_gf_hook_unequal` | 1 / 0 | the resolved function **equals the installed hook**, so a replay can identify a map hook by resolution + `==` |

This lifts the identity half of the TranZit bench replay contract prerequisite:
a map hook can be found by path without a static script reference to that map,
and identified by exact equality. It does not depend on a missing-path lookup,
which the contract only needs to probe *optional* hooks; a hook guarded by
`isdefined(level.<hook>)` never requires one.

### Unverified

Missing-module and missing-export lookups (`sq_gf_case = module` / `function`, one
case per launch, opt-in through `sq_gf_enable`) were **not** run: a fatal engine
reaction there would be lost with the crash, so they stay isolated. Whether the
guest tolerates them is unknown; no code may rely on a failed lookup. PC x86 is
outside this experiment.

The probe keys stay lab-only: `tools/install_save_keys.py --getfunction-probe`
declares them outside the production save pool, and `sq_gf_enable` must be
cleared after a session.

## Part E: Optional extension loader probe


Owner: forge. Preparation only; no game or device run was performed. This
fixture is independent of production dispatch and does not establish loader
behavior. It writes no save keys and has no optional reference in the core.
Source: `tools/probe/extension-loader/{core,extension}/*.gsc`. It exercises a
minimal registry, not the production capability planner. The `invalid` flag
only records conflict detection; it does not implement capability arbitration.

### Unverified

Both targets must demonstrate that each loose file's `init` actually runs,
that core-only loading continues with no optional file, and when all init
registrations are complete. PC is PE32 x86; Android is AArch64. The fixture's
five-second timer is a measurement point, **not** a proven loader barrier.
Delays force call order only after both init entries are invoked; they do not
force loader enumeration order. A missing marker, compiler success, or an
unflushed log alone proves nothing about the loader. No absent-module lookup
is used. A failed or ambiguous trial blocks dispatch refactoring.

### Repository preparation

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

### Future explicitly planned session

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

### Next three experiments

1. Run the complete matrix on PC, recording source hashes, exact launch setup,
   full logs and ordering. Establish absence and continuation first.
2. Repeat the same matrix on Android using compiled bytecode, recording guest
   version/hash and fresh guest and logcat evidence. Diagnose load failures before
   interpreting missing registrations.
3. Measure the proposed real map-start readiness against registration across
   repeated launches and independently loaded files on both targets. If no safe
   barrier is evidenced, evaluate an installation-generated bridge containing
   only installed files; do not change production dispatch before that evidence.

## Part F: Fusion and builtin shadowing: why the choice rows were empty


Owner: session 2026-11-23 (device on T6Requiem Beta 2.4, versionCode 28).
Target: Android port, guest `t6zm_guest.elf` sha256 `41254eea…` (2.4).

### Symptom (the maintainer, device)

The map-start choice panel opens (backdrop, title, LOADOUT column on the
right) but the three buttons on the left (RESUME / NEW GAME REPLACE / NEW GAME
NO SAVING) never render, with saves present in `config_zm.cfg`.

### Evidence

`artifacts/device-2026-11-23/t6requiem_log.txt` (pulled 2026-11-23, gitignored),
TranZit session at t=39.2 s, the exact moment the panel draws:

```
WARNING: server script error in sq_interface::draw +313: type int is not a vector
WARNING: server script error in sq_interface::bounded +43: size cannot be applied to undefined
...  (bounded +44/+45/+60/+73/+74/+93, once per row)
WARNING: server script error in sq_interface::text_elem +15: cannot cast undefined to string
```

The device copy of `sq_interface.gsc` (sha256 `165d077f…`, build of
2026-11-12) disassembled with gsc-tool 1.6.2 (`-m disasm -g t6 -s pc`) calls
the row text as a bare local function:

```
OP_ScriptFunctionCall "" line 2 2      ; in sub:draw, text = line( m, pos )
```

`line` is also a global builtin of the guest VM:
`research/evidence/guest-server-builtins.tsv`, `common_functions 0x1d05388
line GScr_line() min 2 max 6`. The error is raised inside `draw` itself (not
in `panel::line`), with a vector type check, and the call returns undefined:
that is `GScr_line(start, end, ...)` receiving `(m, pos)`, not the mod
function. So on the port a bare call to a name that is a global builtin links
to the builtin **even when the calling file defines that name**.

In the split sources the call was qualified
(`scripts\zm\_savequit_panel::line(m, pos)`, `mod/_savequit_hud.gsc:448`), so
the bug only exists in the fused release: `tools/lib/release_fusion.py` turns
every same-bundle reference into a bare call and assumed "own function before
builtin" (true for method names like `destroy`, see below; false for globals).

### Fix

`release_fusion.Fusion._rename_all` renames every definition whose name is a
global builtin (tables other than `methods*` in the TSV) to
`<module>_<name>`. On the current tree that is two functions:

| source | release name | surface it broke |
|---|---|---|
| `_savequit_panel.gsc::line` | `sq_interface.gsc::panel_line` | choice and list rows (this bug) |
| `_savequit_prison_transport.gsc::box` | `sq_maps.gsc::prison_transport_box` | Mob gondola/quest replay (added after the device build, never shipped) |

Guard: `tools/test_release_fusion.py::test_no_release_function_shadows_a_global_builtin`.

### Unverified

- Method-name collisions (`destroy`, `launch`, `teleport`, `ghost`, called as
  bare functions in the release) are left as they are: the method tables are
  separate and nothing on the device shows them misrouted, but no device frame
  proves them either. `store::destroy` runs on every save replacement; a
  device save that replaces an existing slot and reads back clean is the proof.
- The rows rendering after the fix was confirmed by the maintainer on the device
  (2026-11-23, TranZit, bundle sha256 `90778ca7…` for `sq_interface.gsc`);
  the run's `t6requiem_log.txt` holds no `script error in sq_` line
  (`artifacts/device-2026-11-23/run2/`). No screenshot was captured.

### Next experiments

1. Done 2026-11-23: rows render on TranZit, no `sq_interface` error in the log.
2. Grep every later device log for `server script error in sq_` (2.4 prints
   function + bytecode offset, which makes this class of bug visible at once).
3. One Mob of the Dead run reaching the gondola before shipping prison v2.
