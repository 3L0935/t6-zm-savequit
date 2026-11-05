# Android call surface: the `get_players` entry failure and the generic guard

Owner: forge, task 3a6969f9. Date: 2026-11-01. Static/offline work only: no game
launch, no device deployment, no game or profile write, no dependency installed.
PC means the Plutonium x86 build; guest means the Android aarch64 recompilation
(`t6zm_guest.elf`, SHA-256 `6addeabe…`, `research/RECON.md` §1.2).

## 1. The incident

`mod/_savequit_entry.gsc` `first_player()` called `get_players()`.

* `research/evidence/guest-server-builtins.tsv` (1,516 rows, conventional
  resolver tables of the guest) has **no** `get_players` row.
* `research/evidence/pc-builtins.tsv` has none either: it is not a builtin on
  either target.
* It is a **stock script helper**, not a builtin:
  `patch_zm/maps/mp/_utility.gsc:1574` is `get_players() { players = getplayers();
  return players; }`; `patch_zm/common_scripts/utility.gsc:261` is the
  one-argument variant. Source: the ignored extracted tree
  `artifacts/pc-round-source-recovered/` (`research/pc-round-source-recovery.md`).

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

## 2. The fix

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

## 3. The guard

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

## 4. What else the guard found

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

## 5. Unverified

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

## 6. Next three experiments

1. Deploy the compiled build with the installer marker to the phone and confirm
   `entry: armed at round N` in the diagnostic ring at the first boundary, then
   that the volume opens the panel.
2. Confirm `t6r_modspath` is defined on the phone (`integration::target()`
   returns `"port"`), so `sq_flush` never reaches `cmdexec`; if it is absent,
   `target()` says `"pc"` and the extension call is attempted on a guest
   binding that is not proven.
3. Add argument-count checking against the TSV `min_args`/`max_args` columns
   once a call-site parser handles nested calls and vectors reliably.
