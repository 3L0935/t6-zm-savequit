# Status — 2026-12-10

One page, rewritten from the tree by the hygiene (2026-11-16),
updated 2026-11-25 for T6Requiem 2.4.1, the loader audit and the Mob V1 rules, and
2026-12-10 for schema v10 (`pacing`) and the DLC5 `zstandard` rows. The dated
log it replaces (2026-10-29 → 2026-11-14 entries) is in git history:
`git show 330bdb6:notes/STATUS.md`. Each line says where its proof lives;
"offline" means `tools/test_roundtrip`, which never launches the game.

## Where each question stands

| Area | State | Evidence |
|---|---|---|
| Persistence route | **Settled statically, write half measured on the phone**: declared archived key + `setdvar` + the engine's own config flush. No `cmdexec`, no `writeconfig`, no per-command cap; script file IO is a stub on both targets, still on 2.4.1 (six builtins → a bare `ret`). A fresh process logging its own read-back on the phone is **not** measured. | `research/storage.md` §G.1-§G.2, `research/t6requiem-port.md` (part F), `research/t6requiem-port.md` §A.2b, `mod/_savequit_store.gsc` |
| PC persistence | Proven across a full process restart (2026-10-29, `cmdexec`/`writeconfig` probe) | `research/plutonium-gsc-api.md` |
| Resume injection point | Proven statically: `level.initial_round_wait_func`, synchronous inside `round_think` before the spawner thread | `research/resume.md` (part B), `tools/check_resume_seam.py` (PASS) |
| `startRound` gap | Measured and closed: the shipped late-round restore sets `level.round_number` and the saved scalars before the spawner; no v1 tolerance | `research/resume.md` (part C), `tools/startround_gap.py` |
| Save format | Schema **v10** (row `pacing`: box, drop pacing, dog schedule, every map), bank layout 2, one declaration (`_savequit_schema.gsc`); v6-v9 replayable | `docs/SPEC-v1.md` §4-§5.6, `tools/lib/pacing_tests.py`, round-trip tests offline |
| Build | Six fused `sq_*.gsc`, **compiled bytecode by default**, fails closed on a non-bytecode output | `tools/build_mod.sh`, `tools/test_build_mod.sh`, `docs/INSTALL-BUNDLE.md` |
| Install route | R3 in the build: drop-in `players/t6sq_declare.cfg` (320 `seta`, rendered from the contract) + one `exec` on first launch when `sq_ready` ∉ {1, d}. Offline-green, **not run on a device**; the installer stays the fallback | `docs/INSTALL-BUNDLE.md` §0, `research/release-packaging.md` (part A), `tools/lib/install_declare_tests.py` |
| Saved Games panel | In-game GSC panel, 23-element pool, one-bit button mapping, offline-green. **No engine frame ever captured** on PC or phone | `research/panel.md` (part A), `research/panel.md` (part C) |
| Port version | T6Requiem **Beta 2.4.1** (2026-11-23). 2.4 → 2.4.1: 8 APK members changed, native host libs identical, no script-facing change. Full local decompilation (both guests, `libt6*`, launcher Java): `artifacts/t6requiem-2.4.1/` | `research/t6requiem-port.md` (part A), `tools/requiem_dump/README.md` |
| Script loading on the phone | Since 2.4 no 64-script loader cap (growable table); the real limit (engine) is unmeasured. 2026-11-23 device logs: our six files loaded on TranZit and Kino, `sq_runtime` main+init; the first run's 32 `sq_interface` runtime errors (builtin shadowing) are gone in run2 | `tools/load_audit.py`, `research/evidence/script-cap/loader-log-2.4-2026-11-23-excerpt.txt`, `research/android-guest-gsc.md` (part F) |
| Voluntary end vs game over | Discriminated by `level.host_ended_game` (`final_death()`) | `research/input-and-quit.md` (part D) |

## Map coverage on `main`

Registry `mod/_savequit_registry.gsc`, 18 rows. "Offline" = capture, replay,
readback and refusals tested without the game; no extension is device-proven
with this build.

| Map | Extension | Saves (beyond the generic core) | Refuses or names |
|---|---|---|---|
| TranZit | `transit` | power, buildable tables, carried parts, placed turbine | `buildable-table:*` |
| Nuketown | `nuketown` | `nuketown.world`: perk machine arrivals (landed, location) | `nuketown-*` |
| Die Rise | `highrise` | `highrise.world` (power, machine layout, sliquifier), `highrise.player` | `die-rise-*`, `power-*` |
| Mob of the Dead | `prison` | `prison.world` v2 `{perk, craft, quest}`: afterlife lives, perk power, craftables (V1 bound to the saved iteration since 2026-11-25), quest (generator, soul catchers, gondola, Brutus schedule; `research/prison.md` (part C)) | `refuse:prison-*`, `prison:*`, `prison-craft:*`, `prison-quest:*` |
| Origins | `tomb` | `tomb.world` v2: generators, Panzer schedule, staffs (parts, gems, craft, upgrade steps, charger; `research/tomb.md` (part A)) | `tomb-*` (capture refusals before any row) |
| `zm_ccube_u_waw` | `ccube` | `ccube.power` | `ccube-*` |
| DLC5 ×9 | `dlc5` | power and tail flags (only `zm_factory` measured). 18 rows since 2026-12-10: `zclassic` plus `zstandard` with the location open, because 2.4+ launches DLC5 in `zstandard` (`research/t6requiem-port.md` §B.3). The updated DLC5 package runs there (owner report, not measured); the `zstandard` side is offline-tested only | `dlc5-*` |
| `zm_buried`, Grief, Turned, other usermaps | none | generic core only | `map-extension-absent`, `map-private-state-unobserved` |

Exhaustive refusal list: `research/AUDIT-2026-11-16.md` §3.4, plus the Origins
v2 labels `tomb-portal-building`, `tomb-disc-rotating`,
`tomb-player-teleporting`, `tomb-chamber-door-opening`,
`tomb-gramophone-placement`, `tomb-record-respawn`, `tomb-staffs-unreadable`,
`tomb-mechz-schedule-unread`, and the `tomb-staff-*` labels of `research/tomb.md`.

## Offline baseline (2026-12-10, the development host)

- `python3 tools/test_roundtrip`: 1196 tests OK, 0 skipped once
  `python3 tools/regen_stock_oracle.py` has built the two stock oracle trees
  (27 skipped without them, and the run prints that command).
- `bash tools/build_mod.sh --compile-gsc`: exit 0, 0 warnings;
  `python3 tools/regen_install_bundle.py --check`: 55 checks, 0 failure.
- Mutation kill scripts (scratch copy, `SQ_OFFLINE_MUTATION=1`): emulated perks
  20 mutants and Mob afterlife 43 mutants, 0 survivors; pacing 8 mutants
  (`tools/lib/pacing_tests.py` guards), 0 survivors.

## Open, in order

1. Phone: two-launch persistence probe (`tools/probe/android-persist/`), then
   one real save → quit → relaunch → resume on TranZit. Needs the maintainer + phone; the
   host's adb key is no longer trusted (re-pair by hand).
2. Phone: panel frames (`research/panel.md` §C.5) and HUD occupancy.
3. Device runs per extension: Nuketown, Die Rise, Mob, Origins, ccube, DLC5.
4. PC reference runs once `<PLUTONIUM_DISK>` (Plutonium exe) is mounted.
5. R3 install route on a device: probe `tools/probe/install-seamless/`
. No lane is outside `main` since integration 4
   (`f92af80`, `2c766b7`, `c3d5275`).
6. Deferred work is in `notes/BACKLOG.md` (co-op, Grief, mid-round, `zm_buried`).
