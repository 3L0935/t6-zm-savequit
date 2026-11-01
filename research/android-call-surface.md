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
failure path as `Scr_GetFunction 0xa696ac` with the message
`unresolved %s%s%s (%u arguments): not a builtin of this game and not in the
included scripts (Plutonium-only function?)` (`research/RECON.md` §1.2).
`entry::arm()` calls `first_player()` on every install attempt, so arming fails;
when the installer marker is present but `arm()` returns 0, `main.gsc` starts no
loop and the whole device stays inert, panel included. PC hid the bug because
its script set ships the stock helper.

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
* one element per connected client (stock iterates it, e.g. `_zm.gsc:176`,
  `_zm_perks.gsc:2638`), so solo yields exactly one candidate, no duplicate to
  filter, and `players[0]` is the first client;
* the mod already used this primitive in `_savequit_resume::sq_first_player` and
  `_savequit_transit::player`, so the entry now follows the same route.

Why not `getentarray("player", "classname")` (the fix left uncommitted in the
main working tree): it is registered on both targets, but it enumerates
*entities carrying that classname*, not the level's client list. In solo that is
one entity, yet the query no longer reproduces the stock helper, and the
classname/ordering assumption is unverified. `getplayers()` is the same call the
engine's own `get_players()` makes on both builds.

Shipped-artifact check: the compiled `scripts/zm/_savequit_entry.gsc` extracted
from `build/mod/mod.iwd` disassembles to
`OP_ScriptFunctionCall "" getplayers 0 2`; no `get_players` remains.

## 3. The guard

`tools/test_mod_builtins.py` (Python 3 standard library only). It tokenises
every `mod/*.gsc` and applies one rule per call kind:

| Kind | Must satisfy |
| --- | --- |
| bare global `name(` | defined in the same file or an `#include`d mod file, or a `functions`/`common_functions` row of the guest TSV, or a `pluto_functions` row of `guest-pluto-builtins.json`, or a declared exception with a reason |
| `path::name` | a `scripts\zm\_savequit_*` target must define `name`; a stock target must define it in the extracted stock tree when that tree is present (the port loads the same PC game data) |
| `receiver name()` | `name` must occur in some guest method table |

It fails on an exception row no call uses, so the allowlist cannot rot. Current
exceptions (`tools/lib/mod_builtins_exceptions.tsv`): `isdefined` (VM intrinsic)
and `getdvar` (VM opcode `OP_GetDvar`, `research/panel-hud-static-audit.md` §1).

Baseline on this tree: **1,565 call sites over 23 scripts**, all resolved; 10
qualified stock references verified against the extracted patch_zm tree; two
exceptions; every method name present in the guest method tables. Unit fixtures
plant `get_players()` in a synthetic module and assert the guard fails, so the
test demonstrably would have caught the incident.

The test checks **name existence**, not argument counts, entity-class ownership
or runtime behaviour.

## 4. What else the guard found

* `cmdexec` (`_savequit_main.gsc:76`) is **not** PC-only: it is absent from the
  conventional TSV but registered in the guest extension resolver
  (`research/evidence/guest-pluto-builtins.json`, `pluto_functions`, server
  wrapper `0x90b9bc`). It therefore needs no exception. Its guest binding is
  still unproven at runtime (`research/plutonium-gsc-api.md`), and it is only
  reached when `integration::target()` is `"pc"`.
* No other unresolved global call, qualified reference or method name exists in
  `mod/`.
* `research/integration-seams.md:415` lists `get_players` among engine
  primitives; it is a stock script helper. That file is not owned by this task
  and was not edited.
* The stale "storage read caveat" in `mod/README.md` (which claimed `getdvar`
  was a missing guest function) was corrected here, pointing at the opcode
  evidence.

## 5. Unverified

* Whether the guest rejects a script at load or resolves the name on first call.
  The error string lives in `Scr_GetFunction`, which the call path uses; the
  observable guarantee is that `arm()` cannot complete on the port, not that the
  file is refused while loading.
* No phone run was made: the entry's arming and the panel are not accepted.
* Name existence does not prove argument counts, entity-class ownership or
  behaviour. Method names are checked against the union of all guest method
  tables because static class inference is not implemented.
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
