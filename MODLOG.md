## 2026-11-16 — Seamless install R3 in the build: drop-in cfg + one exec on first launch (t_e00204c2)

Implements the route decided in `research/install-seamless.md` §2/§5. No game
launch, no device: the runtime is proven offline only; the device run is card
`t_f46a6f32` (probe `tools/probe/install-seamless/`).

- `tools/render_declare_cfg.py`: renders `players/t6sq_declare.cfg` from
  `savequit_contract.install_declarations()` — 320 `seta <key> "<value>"` lines,
  contract order, `sq_ready "d"` last, no comment, no `;` (6913 bytes,
  sha256 `2f8156a0…7a`). `tools/build_mod.sh` writes it into `build/mod/players/`
  when the source tree carries `_savequit_declare.gsc`.
- `tools/regen_install_bundle.py`: the cfg is in `MANIFEST.sha256` (10 lines,
  containers then drop-in paths), in the ZIP, and `--check` verifies it is the
  contract rendering (55 checks).
- `mod/_savequit_declare.gsc` (fused into `sq_runtime.gsc`, no new autoexec
  slot): `sq_ready` `"1"` → nothing; `"d"` → `setdvar("sq_ready","1")`; else ONE
  `cmdexec("exec t6sq_declare")`, poll 0.05 s × 200 for `"d"`, flip, then
  `_savequit_integration::refresh()`. Timeout: inert level, 20 s HUD line
  `SAVE SETUP NOT FINISHED / RELAUNCH THE GAME ONCE`, `sq_declare|timeout|<ms>`.
  A refused session (online, co-op) never declares.
- `mod/main.gsc`: `init()` threads `sq_declare_then_init()` when the declaration
  is pending and returns; that thread re-enters `init()` once `sq_ready` is
  `"1"`. A profile with `"1"` (Python installer) arms in the same frame as before.
- `mod/_savequit_integration.gsc`: availability evaluation extracted into
  `evaluate(rt)`; `refresh()` re-runs it for a runtime cached as unavailable.
- Tests: `tools/lib/install_declare_tests.py` (20, in `test_roundtrip`):
  round-trip cfg ↔ contract, single literal exec, offline `declare_run()` per
  readiness value with the real cfg applied or dropped, two mutations proving
  the `"1"`/`"d"` guards stop the exec.

## 2026-11-14 — Saved Games panel: mapping grounded and enforced, no frame yet (t_d410a63a)

No deployment, no game launch, no device. This host has neither target:
`/home/elo/HDD` does not exist (the Plutonium prefix and `t6zm.exe` are on an
unmounted 931 GB disk), `find /home/elo/SSD2TB /home/elo/HDD -name t6zm.exe`
returns nothing, `adb devices` lists no device, and both `/tmp/opencode/t6` and
the T6Requiem APK are gone. The card's runtime acceptance is therefore not
claimed; `research/saved-games-panel.md` records why and the three experiments
that close it.

The branch changes documentation and offline guards only. Proof that behaviour is
untouched: `mod.iwd` is byte-identical before and after
(`e7741373f5426cebb0c106c9f79864ed269307d36100bfd4a0c2252c4484809b`), because the
only source edit is a comment block.

- `mod/_savequit_input.gsc`: an uncited claim removed. The file asserted
  "Measured on the port with a gamepad: the d-pad reads as actionslotone /
  actionslotthree but only partially (up and left)" — no Android input run
  exists (`notes/STATUS.md`, E3 blocked in `research/input-probes.md`). The
  header now cites only measured facts (`research/gsc-input-and-pause.md`
  §1.1/§1.4 handler addresses, the PC E3 edges of `research/input-probes.md`)
  and names what stays unproven. `bindings()` is unchanged: `aim`/`attack` =
  up/down, `use`/`melee` = confirm, `frag` = back.
- `tools/lib/hud_lint.py`: four guards turn "one bit per button, no directional
  reader" from prose into CI — no mod file may call `buttonpressed` (always 0),
  the three shared stubs or a `press*` bot-input writer (with a positive control
  so the regex cannot pass vacuously); every mapped button must be one of the
  sixteen real `*buttonpressed` reads, derived from both inventories so the count
  is checked; the table is one bit per button, its event vocabulary equals
  `_savequit_panel::action()`'s and all four events stay reachable; and the
  23-element pool must leave at least six of the guest's 31-per-category client
  copy slots for the stock HUD.
- Drift closed in `mod/README.md`, `tools/probe/panel/README.md`,
  `research/saved-games-panel.md` and `research/panel-hud-static-audit.md`: all
  four still described the pre-rework mapping (`actionslotone`/`actionslotthree`)
  and a 12/6 or 17-element budget. The binding table is now the single source and
  the two dated supersession notes carry the 23-pool arithmetic.

Evidence: `panel_tests` + `hud_lint` + `provider_tests` 98 green,
`tools/test_mod_builtins.py` 35 green, `tools/test_script_budget.py` 10 green,
`tools/build_mod.sh --compile-gsc` fuses 79 modules / 1068 functions into 6
compiled scripts with 0 warnings and 0 errors
(`mod.ff c7261de15b6faa3cc40ccc00f3b335736070c7ee9e711e809d80509b423ee69d`),
`tools/test_build_mod.sh` PASS, `git diff --check` clean. `tools/test_roundtrip`
is red on this host for a reason outside this branch: `artifacts/` is absent, so
the stock-oracle fixtures fail on missing
`artifacts/.../_zm_craftables.gsc` files (282 errors), and the panel tests do not
touch that tree.

## 2026-11-11 — Origins E1-E7 device probe, four v9 tomb fixtures and the phone protocol (merge 0d2c7df)

One `--no-ff` merge into `main` (`e733e41` → `0d2c7df`), no push, no deployment,
no game launch, no branch or worktree removed. `origin/main` stays `fd75baa`
(97 commits ahead). Card t_f25f8235 (Origins E1-E7 device probe), reviews
t_54a17a60 at `35108ee` and t_1329635b at `919f2eb` (the tip merged), 14 files,
+2129/−3, 9 added and 5 modified. The lane had already merged `main` `e733e41`
into itself (`83a4691`), so `git merge --no-ff` reported no conflicted path and
nothing was resolved by hand.

Content: `mod/_savequit_tomb_probe.gsc` (540 lines, E1-E7 capture and replay of
the Origins generators through the existing `tomb.world` v1 power envelope, no
schema change), registered in `mod/bundles.json` and threaded from
`mod/main.gsc`; four tomb fixtures regenerated in schema v9 (`e2-six`,
`e2-six-lost`, `e4-v2-fire-upgraded`, `e5-v2-pieces-taken`, payloads
1169/1168/1202/1169 bytes) with their generator `tools/tomb_fixtures.py` (303)
and six round-trip cases in `tools/lib/tomb_probe_tests.py` (140); the
2026-11-11 device GSC listing; `research/tomb-device-probe.md` (406 lines, the
phone protocol: v9 fixture sizes, build-version gate before install, merged
release).

The first merge attempt was blocked and reverted without a commit: the lane was
then based on `3eaac91`, so merging it into a `main` that already carried the
schema v9 (`b9690f7`) left the v8 fixtures unreadable and five
`tomb_probe_tests` cases red. The regeneration belongs to the probe document's
owner, so it landed upstream on the lane (`dab3d21` fixtures, `919f2eb`
protocol) after `main` was merged in, and this merge is the plain fast-forward
of that work.

Verification at the merged tree `0d2c7df`: `tools/build_mod.sh --compile-gsc`
finished with 0 warnings, 0 errors, `fused 79 modules, 1068 functions into 6
files (193 renamed); verified`, six scripts parsed (`sq_b2w`, `sq_interface`,
`sq_maps`, `sq_restore`, `sq_runtime`, `sq_storage`); `sh
tools/test_build_mod.sh --compile-gsc` PASS; `tools/test_roundtrip` 1037 tests
OK, 0 skip, 0 failure (`main` `e733e41`: 1031, +6 probe cases, no case lost);
`tools/test_mod_builtins.py` 35, `tools/test_release_fusion.py` 13,
`tools/test_script_budget.py` 10, `tools/test_install_savequit.py` 22, all OK.

The probe is in the delivered bundle, not only in the sources: `tp_start`,
`tp_tick_seconds` and `tp_watch_event` each occur once in
`build/mod/scripts/zm/sq_maps.gsc`, and the six release files are `sq_b2w`
22917, `sq_interface` 35014, `sq_maps` 154351, `sq_restore` 51168, `sq_runtime`
37574, `sq_storage` 43478. Budget identical to `e733e41` on both device
listings (2026-11-10 and 2026-11-11), 22 cases each (11 maps × with and without
`mods/DLC5`): `cmp` clean, 0 refused; `zm_tomb` demanded 7 (margin 57) without
fs_game and 25 (margin 39) with DLC5, `zm_transit` DLC5 25 (39), `zm_moon` DLC5
29 (35).

Fingerprints regenerated from the build measured on `0d2c7df`: `sq_maps` 154351
`1ac00b745ace9fb175416645e556d8140cbee008c26fe570f1d9e5ac24a7ed41`,
`sq_runtime` 37574
`08bd2d0c85b7fce3ae57c63ada7df5748ec3a0baa4a3e9fd7cdb3c7da2b59c28`,
`mod.iwd` 145247
`e7741373f5426cebb0c106c9f79864ed269307d36100bfd4a0c2252c4484809b`
(`sq_restore`, `sq_storage`, `sq_interface`, `sq_b2w`, `mod.ff` and `mod.json`
unchanged). `MANIFEST.sha256`
`0ae0845f135645a7da71c609012bcf135f671bea9d440d2b5107fbf600e78a16` (769 bytes,
`sha256sum -c` passes on its nine lines), `mod.iwd.entries.sha256`
`a5c3d160f6f7bd4c0ac187cadb48efba9bb60cbb118889048d31c3e08e23dea8` (680 bytes),
drop-in ZIP 145782 bytes
`f42524d03d643825e8742259440ca28e69900633613abdac7ac45bdf2667398d`.
`docs/INSTALL-BUNDLE.md` carries these values (measured on `0d2c7df`); the
control run against `build/mod` is 31 checks, 0 failure (nine table lines match
size and sha256 on disk, both manifest digests resolve, every ZIP entry is
byte-identical to disk). Load point unchanged and still unproven on hardware:
`sq_maps` grows 141211 → 154351 bytes while no size of it has ever been seen
loading on the phone.

## 2026-11-11 — Mob craftables and afterlife: one `prison.world` v1 `{perk, craft}` (merge b9690f7)

One `--no-ff` merge into `main` (`a47dbbf` → `b9690f7`), no push, no deployment,
no game launch, no branch or worktree removed. `origin/main` stays `fd75baa`
(56 commits ahead). Two cards ride this single merge commit: t_add09149 (common
craftables layer with the Mob table, review t_a488d7fc, tip `db690dd`) and
t_5e60cba3 (Mob afterlife, reviews t_1688ed32 at `82800bc` and t_1db813a9 at
`15f8729`). The port card t_06c8947f merged `wt/t_add09149` into the afterlife
branch (`0ae2f2f`, then `5631c12` … `efdbb0e`), so `db690dd` is an ancestor of
`15f8729` and a second merge would have landed it twice; the message keeps both
card ids for traceability. 45 files, +6679/−48, 21 added and 24 modified.

The design conflict that blocked the first attempt (two incompatible `power`
envelopes for `zm_prison`, add/add on the adapter, duplicate registry rows) is
resolved upstream, not in the merge: one `prison.world` v1 whose `data` is
exactly `{perk, craft}` (`_savequit_prison_world.gsc`, `_savequit_prison_format.gsc`
builds/parses the `perk` node), one adapter `mod/_savequit_prison.gsc` with a
single `extension_power` that replays the shockboxes before the craft, one
`extension_resync`, and one registry row `prison / zm_prison / zclassic /
"prison"` (`_savequit_registry.gsc:57`). The schema version is taken once:
`_savequit_schema.gsc` goes v8 → v9 and adds the `afterlife` row only; no
second bump and no competing model survives in the tree. No conflict occurred:
`git merge-tree --write-tree` was clean before the merge and `git merge --no-ff`
reported no conflicted path, so nothing had to be resolved by hand.

Verification at the merged tree `b9690f7`: `tools/build_mod.sh --compile-gsc`
finished with 0 warnings, 0 errors, `fused 78 modules, 1028 functions into 6
files (193 renamed); verified`, six scripts parsed (`sq_b2w`, `sq_interface`,
`sq_maps`, `sq_restore`, `sq_runtime`, `sq_storage`); `sh
tools/test_build_mod.sh --compile-gsc` PASS; `tools/test_roundtrip` 1031 tests
OK, 0 skip, 0 failure (`main` `a47dbbf`: 931, +100, no case lost). Budget over
the same 18 cases on the two builds (`--release build/mod/scripts`, 9 DLC5 maps
plus `zm_prison`, `zm_tomb`, `zm_transit`, `zm_moon`, `zm_highrise`, `zm_buried`,
`zm_nuked`, `zm_transit`): `cmp` identical, 0 refused; margins 35 (`zm_moon`
DLC5, demanded 29), 36 (asylum, cosmodrome, 28), 37 (factory, pentagon,
prototype, sumpf, temple, theater, 27), 39 (`zm_transit` DLC5, 25), 54
(`zm_moon` no fs_game, 10), 57 (the rest, demanded 7, Mob included).

Fingerprints regenerated after the rebuild, from the build measured on
`b9690f7`: `sq_maps` 141211
`255d3bbbdd94b8d054548934fa1c448e6bfa4cdf0f1953390e3d8584410269ef`,
`sq_runtime` 37542
`7a069397ccdeb7bfe4d1c2a94a2affa45750dbd3092ce6bea096b7dd3dd46cb2`,
`sq_restore` 51168
`81384155e654a8e1a5798337e9aece4a60d8d7adf08a0eda18e8347b91c17bb3`,
`sq_storage` 43478
`fb220f0f014cbd97c81083c7f2b59cdb92ae5b67e0f402afefadbcc7dcf3c646`,
`sq_interface` 35014
`165d077ffb13059feaedaac1ec537851f322835621625dd27da0080dd6dd9639`,
`mod.iwd` 139762
`677cfad7d55ede3a5247559165494059b68fc283508a992f7d3c6d67997aa17c`
(`sq_b2w` 22917, `mod.ff` 192 and `mod.json` 201 unchanged). `MANIFEST.sha256`
`4f665bb514387f5372ff2fd6f777d7a39e6cb63aa3f275c2ef65b8efb7fd8fb4` (769 bytes,
`sha256sum -c` passes on its nine lines), `mod.iwd.entries.sha256`
`3674fd9ddb2421aa44bf7123bba902e90fd2e9e340105d9a2dacf02404dc11ee` (680 bytes),
drop-in ZIP 140300 bytes
`df80f7c63040a3ec14f05664d1c8ce235c33a2e88ce708d8a24c9f1304ee6630`.
`docs/INSTALL-BUNDLE.md` carries these values (measured on `b9690f7`); the
control run against `build/mod` is 57 checks, 0 failure: the nine table lines
match size and sha256 on disk, both manifest digests are cited and resolve line
by line against disk and the IWD, and every ZIP entry is byte-identical to disk.

## 2026-11-11 — Five research designs landed: afterlife Mob, staffs S2, craftables, save bank limits (merge f99fa76)

Five `--no-ff` merges into `main` (`3eaac91` → `f99fa76`), no push, no
deployment, no game launch. `origin/main` stays `fd75baa`. Every branch tip is
unchanged (`a4682f7`, `95a6621`, `4de4a0a`, `0877950`, `4298eac`); no rebase, no
squash, no branch or worktree removed. 12 research files, +3635/−0
(`3eaac91`..`f99fa76`), plus this entry (whole range 13 files, +3692/−0);
`research/` goes from 337 to 348 tracked files, `research/RECON.md`
from 2135 to 2246 lines (111 insertions, 0 deletion).

Documents landed, one line each, with the original commit of each branch and the
merge commit that carries it into `main`:

- `research/prison-afterlife.md` (737 lines, Mob of the Dead afterlife
  capture/replay design, revision of card t_7837a3b6) — `0bae35b` + `a4682f7`,
  merge `8703846`.
- `research/tomb-staffs-s2.md` (746 lines, Origins staffs phase S2, supersedes
  §5 and R8-R10 of `tomb-generators-staffs.md`) — `95a6621`, merge `42f86ee`.
- `research/craftables-shared.md` (595 lines) with
  `research/evidence/craftables-shared/measure.py` (134) and
  `measure.out.txt` (22) — `4de4a0a`, merge `fd1ccdc`.
- `research/prison-craftables.md` (561 lines) with
  `research/evidence/prison-craftables/measure.py` (77) — `0877950`, merge
  `08574da`.
- `research/save-bank-extension.md` (385 lines) with
  `research/evidence/save-bank-extension/inspect_config.py` (93),
  `engine-bounds.txt` (144) and `config-audit-2026-11-11.txt` (30) — `4298eac`,
  merge `f99fa76`. `main` already cited this path in RECON; the file now exists.

Conflicts were confined to `research/RECON.md` (one per merge, both sides
appending an index section at EOF) and resolved as union: the `main` side is the
previous file byte for byte and the branch's added block is appended verbatim,
so each block appears exactly once and no `main` line is dropped (0 deletion on
the whole range). Resulting order is chronological, all five sections dated
2026-11-11, placed after the `t_6c62d048` implementation section. Five docs plus
six evidence files are byte-identical to their branch blobs (`git rev-parse` per
file). No branch touches `mod/`, `tools/`, `docs/` or `notes/`: `git diff
--name-only 3eaac91..f99fa76` filtered on non-`research/` paths is empty.

Evidence scripts executed from the merged tree, not merely inspected:
`python3 research/evidence/craftables-shared/measure.py` (late Mob 2240 →
2408 B, 6016-byte ceiling) and `python3
research/evidence/prison-craftables/measure.py` (`prison.world` compact, 19
doors 2240 → 2719 B) both run clean; the two are mode 644 because their own
documents invoke them through `python3`, `inspect_config.py` ships mode 755 and
is invoked directly. `inspect_config.py` was run against a synthetic single-slot
config (not a device dump) to exercise the legacy decode and the digest check:
digest OK, layout-2 projection 1 chunk / 70 stored chars, worst-case token 1018
chars.

Verification at the merged tree `f99fa76`: `sh tools/test_build_mod.sh
--compile-gsc` PASS (build still fails closed for missing tools, collisions,
unparsed IWD scripts and bad bundle plans), `tools/test_roundtrip` 931 tests OK,
0 skip — identical to `3eaac91`, no `.gsc`, `mod/` or `tools/` file moved, so no
fingerprint or release artifact in `docs/INSTALL-BUNDLE.md` changes. Working
tree clean, 0 conflict marker, no push.

## 2026-11-11 — Origins generators: tomb.world v1 in the power envelope (merge f2454b2)

One merge into `main` (`41d8840`), no push, no deployment, no game launch.
Branch `wt/t_6c62d048`, commits `c794d7d` + `7d61794` (review card t_daf36c03,
second pass, approved) rebased on `41d8840` to `5893327` + `7a52490`, base
`2ad6c7c`. 14 files, +1809/−8.

The six Origins generators are captured and replayed through the existing
`power` `map_state` row as `tomb.world` v1 — no row, codec type, fingerprint or
schema version change (highrise precedent). Three new modules,
`mod/_savequit_tomb.gsc` (adapter, capture refusals R1-R10, plan with R11,
restore-side R8), `mod/_savequit_tomb_power.gsc` (replay) and
`mod/_savequit_tomb_format.gsc` (payload), all fused into `sq_maps`; the release
stays six files. `staffs` is the literal `"pristine"` in phase S1 and any other
value is a parse error reserved for `tomb.world` v2; a staff in the saved
loadout is refused under R8 instead of `giveweapon`. Registry row
`tomb / zm_tomb / zclassic / *`: a mode other than `zclassic`, or the generic
core on Origins, is the documented residual risk named in
`research/tomb-generators-staffs.md` §Unverified and in `research/RECON.md`.

Conflicts with the newer `main` resolved as union, branch content otherwise
byte-identical to the reviewed `7d61794` (`git rev-parse` per file, `mod/`,
`tools/lib/`, `docs/`, `notes/` blobs identical): `tools/test_roundtrip` keeps
both import blocks (bank layout + tomb), `research/RECON.md` keeps the
bank-layout-2, design and implementation sections in that order,
`mod/bundles.json` auto-merged with the three tomb modules in `sq_maps`.

Verification at the merged tree `f2454b2`: `tools/test_roundtrip` 931 tests OK,
0 skip (`98107c6`: 879, `7d61794` on `2ad6c7c`: 907; the branch adds 52), and
the rebased worktree `7a52490` measured the same 931 before the merge;
`tools/build_mod.sh --compile-gsc` 0 warnings, 0 errors,
`fused 68 modules, 864 functions into 6 files (132 renamed)` (`035d60d`: 65 and
827); `tools/test_release_fusion.py` 13 OK, `tools/test_mod_builtins.py` 35 OK,
`tools/test_script_budget.py` 10 OK.

Budget over the ten DLC5 maps (`--release build/mod/scripts --fs-game
mods/DLC5`): 0 refused, margins unchanged from `035d60d` — 35 (`zm_moon`,
demanded 29), 36 (asylum, cosmodrome, 28), 37 (factory, pentagon, prototype,
sumpf, temple, theater, 27), 39 (`zm_transit`, `zm_origins` and the other two,
25). Origins has its own listing rows, so its margin is that 39; the three new
modules are fused, so no map gains a slot.

Fingerprints regenerated after this merge, from the build measured on
`f2454b2`: `mod.iwd` 122182 bytes
`dc600eb233dbcc82bad2e3702686a07dd9e9ba34744c736ed5ad3b497b57ecb7`,
`sq_maps` 96588 `9ceecfc9c247cc29b3a5bb80ee295d0b3fb7d730d0000292239c605a0692f480`,
`sq_runtime` 36878 `47c0d2bd59ff2f73d37317119b67f04d2d46037d8f5e7619077022cbb7c91ad8`
(`mod.ff` 192 `c7261de15b6faa3cc40ccc00f3b335736070c7ee9e711e809d80509b423ee69d`,
`mod.json` 201 `0367b0f94d44800344e8d2166a44fd07754bac3102421e9bb75c326fca02e6da`
and `sq_storage` 43190, `sq_interface` 34874, `sq_restore` 50740, `sq_b2w`
22917 unchanged). `MANIFEST.sha256`
`1d9f7abf228a081b621f190cff17a374e6f5bf5d105cda2e156f83ee75955843` (769 bytes,
`sha256sum -c` passes on its nine lines), `mod.iwd.entries.sha256`
`1346aa97cb0cac101453b82dad0137d799f7f35c532f35b4b76f788be220fab1` (679 bytes),
drop-in ZIP 123038 bytes
`9498aa00fe99d46a4ca8e0d61a05f18e240255c0d307e1bd2f2e5b4cc1af0592`.
`docs/INSTALL-BUNDLE.md` carries these values (measured on `f2454b2`); the
control run against `build/mod` is 87 checks, 0 failure: the nine table lines
exist with the cited size and sha256, both manifest digests are cited, both
manifests resolve line by line against disk and the IWD, and every ZIP entry is
byte-identical to disk. The same control run against a copy of `build/mod` with
one byte appended to `sq_maps.gsc` reports 5 failures.

## 2026-11-11 — Origins generators design landed in `research/` (docs only, 41d8840)

`research/tomb-generators-staffs.md` existed only on `wt/t_f1614089` (commit
`8f8df21`) although `docs/SPEC-v1.md` §5.4, `notes/BACKLOG.md` and the
`mod/_savequit_tomb*.gsc` headers cite that path. Landed the document verbatim
(the blob is identical to `8f8df21`) plus its pointer section at the end of
`research/RECON.md`, after the bank-layout-2 section — append-only union, no
section rewritten. 2 files, +482, docs only: no `mod/`, no `tools/`, and the
branch `wt/t_f1614089` was not merged, only its `research/` tree read.

The document owns the Origins generator/staff capture and replay design: the
six generators readable in pure GSC, the recapture round readable only as a
thread local (`zm_tomb_capture_zones.gsc:2141,2156`), `zm_tomb.ff` and
`zm_tomb_patch.ff` byte-identical between phone and PC, `staff_revive_zm` an
`item` weapon so the generic weapons row never saves it, and the decision to
ride `tomb.world` v1 inside the existing `power` envelope without a schema
bump with staffs refused beyond pristine in phase S1.

## 2026-11-11 — Save bank layout 2: 6016-byte saves, named refusal (merge 035d60d)

Second of two merges into `main` (`0595d2d`), no push, no deployment, no game
launch. Branch `wt/t_d6c91d69`, commit `10cdc0a` rebased to `727d3f9` on
`0595d2d` (the docs merge landed first), review card t_672781b4 (approved),
base `2ad6c7c`. 18 files, +1269/−76.

Layout 2 (`research/save-bank-extension.md`, `wt/t_8a60606f`): a chunk is
base64url of `"<generation>:"` plus a 752-byte slice, the marker reads
`"layout":2`, and eight slices give 6016 bytes per bank with the same 304 keys
and 11 rows per save. The value cap drops from 1024 to 1020 because the engine
keeps 1023 (`CleanDvarValue`). The serializer is now bounded:
`json::encode(n, budget)` checks every concatenation and is used by
`codec::serialize` and `core::independent_snapshot`, so an oversized state is
refused by name — `payload exceeds bank capacity (6016 bytes)` — before any
string nears the 8191 GSC bound and before the first `setdvar`. A marker
without `layout` still reads as layout 1; any other layout is refused; the
schema version is unchanged. Harness: the `setdvar` shim applies the engine
clean (1023, quote to apostrophe), an opt-in `string_guard` raises on any
returned string over 8191, and the new `tools/lib/bank_layout_tests.py` ships
the six phone saves (layout 1) and the 2240-byte late Mob state as fixtures.

Verification measured at the merged tree `035d60d`: `tools/test_roundtrip` 879
tests OK, 0 skip (`2ad6c7c`: 855; the branch adds 24);
`tools/build_mod.sh --compile-gsc` 0 warnings, 0 errors,
`fused 65 modules, 827 functions into 6 files (118 renamed)` (`2ad6c7c`: 817);
`tools/test_release_fusion.py` 13 OK, `tools/test_mod_builtins.py` 35 OK,
`tools/test_script_budget.py` 10 OK. The rebased worktree `727d3f9` gave the
same 879 tests and the same 827 functions, and its `mod/`, `tools/`, `docs/`,
`research/` and `notes/` trees are identical to `035d60d`.

Budget over the ten DLC5 maps (`tools/script_budget.py --listing
research/evidence/script-cap/device-gsc-sha256-2026-11-10.txt --release
build/mod/scripts --fs-game mods/DLC5`): 0 refused, worst margin 35 (`zm_moon`,
demanded 29), 36 (asylum, cosmodrome, 28), 37 (factory, pentagon, prototype,
sumpf, temple, theater, 27), 39 (transit, 25). Still six files, so no slot
added; identical to `0595d2d`.

Fingerprints regenerated after this merge, from the build measured on
`035d60d`: `mod.iwd` 117760 bytes
`de11ab125296e1922ac9b8a1d4523477238c721f34e80c07dcb5169f5d49a36f`,
`sq_runtime` 36790 `a01095c885cc6c65e1fd336164ac809361831c4af93eebf555eba50f5a9479fc`,
`sq_storage` 43190 `87213d8c64f447247fad9c0791005c292995b2356007dcd539934fceedf5f60f`
(`mod.ff` 192 `c7261de15b6faa3cc40ccc00f3b335736070c7ee9e711e809d80509b423ee69d`
and `mod.json` 201
`0367b0f94d44800344e8d2166a44fd07754bac3102421e9bb75c326fca02e6da`
unchanged; the other three scripts unchanged too). `MANIFEST.sha256`
`d95e7d2fc9ff3f965f8b34c0728f5b3e5be59dfe980b5968ff1aa4de61b92407` (769
bytes, `sha256sum -c` passes on its nine lines), `mod.iwd.entries.sha256`
`fbc7fb8d0296fe2cdd8b20cc3aa8dc05b9bc3eb76dbc28cc44705253755d7302` (679
bytes), drop-in ZIP 118300 bytes
`baf30ce68b6435544cd956750405873e25612e6c6a7a3d719fdd4bf20a0fedc4`.
`docs/INSTALL-BUNDLE.md` carries these values (measured on `035d60d`); the
control run against `build/mod` is 52 checks, 0 failure: every cited file
exists in `build/mod/scripts/zm`, every cited sha256 and size matches disk,
both manifests resolve line by line, and the ZIP entries are byte-identical to
disk.

## 2026-11-11 — INSTALL-BUNDLE §5: one (main yes, init yes) line, not six (merge 0595d2d)

First of two merges into `main` (`2ad6c7c`), no push, no deployment, no game
launch. Branch `wt/t_c4c959c5`, commit `5eb5c63`, review card t_c4c959c5,
base `2ad6c7c`. 1 file, +5/−3, `docs/INSTALL-BUNDLE.md` only.

§5 now expects six `loaded … sq_<name>.gsc` lines of which exactly one says
`(main yes, init yes)` — the `sq_runtime` line, the proof the fused entry file
was read — while the five other `sq_*` lines say `(main no, init no)` by
construction, since only `main.gsc`, fused at the head of `sq_runtime`, defines
`main()` and `init()`; the evidence is the loader log excerpt
`research/evidence/script-cap/loader-log-1255-excerpt.txt` lines 17-22. The
branch also regenerated the fingerprints on `2ad6c7c` and reproduced the
`d8df297` values byte for byte; those values were superseded immediately by
the bank merge, and the current set is the `035d60d` one in the entry above.

Verification: the diff between `2ad6c7c` and `0595d2d` outside `docs/` is
empty, so the 855 `tools/test_roundtrip` tests and the `fused 65 modules, 817
functions` build measured on `2ad6c7c` still describe this tree; the branch's
own doc control ran 14 checks, 0 failure. The final control against the merged
build is the 52-check run in the entry above.

## 2026-11-11 — DLC5 adapter: one adapter, nine table rows (merge d8df297)

Second of two merges into `main` (`9b48dd1`), no push, no deployment, no game
launch. Branch `wt/t_fafc736b`, commit `7c64455` rebased to `5a94a41`, review
card t_c510975e (second pass, F1 fixed), base before rebase `81667a4` on
`cb184a4`. 17 files, +1371/−25.

New `mod/_savequit_dlc5.gsc` (326 lines) and `mod/_savequit_dlc5_rows.gsc`
(159): one adapter for the DLC5 Zombies Declassified pack, nine table rows
(power mode, post-switch tail, machines, private state), no doubled primitive,
and the `refused:dlc5` fallback. A `flags` row's readback requires
`level.power_local_doors_globally`, written only by the stock primitive
(`_zm_game_module.gsc:122`), because Five sets `power_on` itself (review F1).
Harness `tools/lib/dlc5_tests.py` (492 lines), design
`research/dlc5-adapter.md` (87).

Rebase resolution: five additive conflicts with the v8 lane, all resolved by
union, never one lane against the other. `mod/bundles.json` keeps the two DLC5
modules and `_savequit_emulated_perks.gsc` (order `ccube`, `ccube_format`,
`ccube_power`, `dlc5`, `dlc5_rows`, `emulated_perks`), `tools/test_roundtrip`
both suites, `tools/test_release_fusion.py` both in `sq_b2w`,
`tools/lib/gsc_offline.js` `b2w` then `dlc5` at both sites, `research/RECON.md`
both dated sections. The DLC5 RECON section landed with a blank line at EOF,
trimmed so the LOW closed by `9b48dd1` stays closed. Rebased worktree:
`tools/test_roundtrip` 855 tests OK, `tools/build_mod.sh --compile-gsc` 0
warnings 0 errors.

Verification measured at the merged tree `d8df297`: `tools/test_roundtrip` 855
tests OK, 0 skip (`9b48dd1`: 829; the rebase adds the 26 `dlc5_tests`, the
branch was 770 on `cb184a4` = 744 + 26);
`tools/build_mod.sh --compile-gsc` 0 warnings, 0 errors,
`fused 65 modules, 817 functions into 6 files (118 renamed)`;
`tools/test_release_fusion.py` 13 OK, `tools/test_mod_builtins.py` 35 OK,
`tools/test_script_budget.py` 10 OK.

Final state of `main`: `tools/script_budget.py --release build/mod/scripts` on
the 2026-11-10 listing over 18 cases is 0 refused and no map above 64. Worst
margin 35 (`zm_moon` + DLC5, demanded 29: ours 6, third party 23), then 36
(asylum, cosmodrome, demanded 28), 37 (factory, pentagon, prototype, sumpf,
temple, theater, demanded 27), 39 (transit + DLC5, demanded 25), 51 (octagonal
with `--zone scripts/zm/=6`, demanded 13), 54 (`zm_moon` without fs_game),
57 (the other two no-fs-game cases, the three B2W conversions and octagonal,
demanded 7). The `-19` a coder-lite read is a measurement missing
`--release build/mod/scripts`: the 2026-11-10 listing still holds the 60
pre-bundle sources, so `--map zm_moon --fs-game mods/DLC5` alone reports
`demanded 83 (ours 60, third party 23), loaded 64, refused 19, margin -19`;
with the substitution the same case is 29 demanded, 0 refused, margin 35. The
bundle is still six files, so the lane adds no slot. Reproducible byte for
byte: `mod.ff` 192 bytes
`c7261de15b6faa3cc40ccc00f3b335736070c7ee9e711e809d80509b423ee69d`,
`mod.iwd` 117034 bytes
`9a2e320d2aa097d3638d20bc224e6d374aa35c1ff02435ad380e245b0358ca46`,
`mod.json` 201 bytes
`0367b0f94d44800344e8d2166a44fd07754bac3102421e9bb75c326fca02e6da`; scripts
`sq_b2w` 22917 `be2b0553…38fb`, `sq_interface` 34874 `02e50b3b…904`,
`sq_maps` 84549 `f7dbf50d…440`, `sq_restore` 50740 `c4b1e154…151`,
`sq_runtime` 36734 `a1193bab…f521`, `sq_storage` 41746 `0bc77ced…e527`
(full digests in the card handoff). `MANIFEST.sha256`
`bcec87c55890ca9323f2b61f49403e1ffd73c3f0ec5becc69b41433d8f6aa8fd` (769
bytes, `sha256sum -c` passes on its nine lines),
`mod.iwd.entries.sha256`
`e2898bf5ba7edeef718f059564b25439a2b208c51ee7140d5ec142f33c666393` (679
bytes), sorted `<sha256>  <name>` digest
`0681217d75db20c13de9c49d19668fed2fa3fe7f7d7ec5c42bf7065a223ea083`,
drop-in ZIP 117570 bytes
`5ceea6d6e6600da6d5d296b87998e269b9f4ea65d430f7eb141fb697bb19093e`.
`docs/INSTALL-BUNDLE.md` now carries these values instead of the `b6467d2`
ones.

## 2026-11-11 — v8 review LOWs closed, transit op injection reset (merge 9b48dd1)

First of two merges into `main`, no push, no deployment, no game launch. Branch
`wt/t_46ba4fe9`, commit `4a40033`, review card t_b3c553af (approved), base
`270f7c9`. 6 files, +86/−7, docs and coverage only: no `mod/*.gsc` touched.

`mod/README.md` gains the v8 section and `docs/SPEC-v1.md` follows,
`research/RECON.md` loses the stray blank line at EOF (LOW n.2 of review
t_36238226), `tools/lib/emulated_perks_tests.py` adds the replay member-check
and the `perk_think` thread mutants, and `tools/lib/gsc_offline.js` resets the
transit op injection to the thread-tracking `invoke_thread` (RunnerReuseTests
red on `d370d00`, green on `4a40033`).

Verification measured at the merged tree `9b48dd1`: `tools/test_roundtrip` 829
tests OK, 0 skip (`270f7c9`: 825; the branch adds 4);
`tools/build_mod.sh --compile-gsc` 0 warnings, 0 errors, the nine output
sha256 identical to `270f7c9`; `tools/test_mod_builtins.py` 35 OK. The rebase
of `wt/t_fafc736b` in the next merge started from this tree.

## 2026-11-11 — Octagonal: the script-spawned debris refusal is named (merge bbbad02)

Third of three merges into `main`, no push, no deployment, no game launch.
Branch `wt/t_c150e4ac`, commit `bc66fc7`, review card t_45a192b9 (approved),
base `cb184a4`. 5 files, +58/−1, label only: no store field, no save format, no
capture or restore path touched.

`family_refusal_additional(asset)` in `mod/_savequit_registry.gsc` now returns
`doors-outside-stock-scan:script-spawned-debris` for `zm_octagonal`, appended to
the existing `refused:native-bo2-usermap:zm_octagonal` reasons — no earlier
entry is replaced. `_savequit_buildables_report.gsc` carries the count (15
`add_debris_trigger` calls at `debris_triggers.gsc:20-34`, 15 distinct origins)
and `tools/lib/generic_plan_tests.py` pins the sentence.

Verification measured at the merged tree `bbbad02`: `tools/test_roundtrip` 825
tests OK, 0 skip (`5d651f5`: 824; the branch adds exactly the new
`test_octagonal_refusal_additionally_names_script_spawned_debris`);
`tools/build_mod.sh --compile-gsc` 0 warnings, 0 errors,
`fused 63 modules, 795 functions into 6 files (107 renamed)`; `tools/test_release_fusion.py`
13 OK, `tools/test_mod_builtins.py` 35 OK, `tools/test_script_budget.py` 10 OK,
`tools/test_build_mod.sh` PASS.

Final state of `main`: `tools/script_budget.py --listing
research/evidence/script-cap/device-gsc-sha256-2026-11-10.txt --release
build/mod/scripts` over 18 cases (ten DLC5 maps, three maps without fs_game, the
three B2W conversions, octagonal with and without `--zone scripts/zm/=6`) is
unchanged from `cb184a4`: our six files on every case, 0 refused, worst margin
35 (`zm_moon` + DLC5), then 36 (asylum, cosmodrome) and 37 (factory, pentagon,
prototype, sumpf, temple, theater); no map above 64, and the bundle layout is
still six files, so none of the three lanes added a slot. Build reproducible
byte for byte over two consecutive runs: `mod.ff` 192 bytes
`c7261de15b6faa3cc40ccc00f3b335736070c7ee9e711e809d80509b423ee69d`,
`mod.iwd` 113158 bytes
`b5f04f2bd2cca89748be6835ad94f7625d40f58d7bf906edcf81fa9d85a76220`,
`mod.json` 201 bytes
`0367b0f94d44800344e8d2166a44fd07754bac3102421e9bb75c326fca02e6da`;
scripts `sq_b2w` `a068a53f…cf1`, `sq_interface` `02e50b3b…904`, `sq_maps`
`f7dbf50d…440`, `sq_restore` `c4b1e154…151`, `sq_runtime` `e20bc018…551`,
`sq_storage` `0bc77ced…e527` (full digests in the card handoff); entry manifest
digest over the sorted `<sha256>  <name>` lines
`5daf4fa0da71672f1f04b723364a9ad2020d1c0a9a0f2eeda85c8f44615ffd1c`. The
`docs/INSTALL-BUNDLE.md` hash table is still the `b6467d2` one; card t_8b713532
regenerates it.

## 2026-11-11 — Sliding bound on a window's end while a stock invulnerable sequence holds (merge 5d651f5)

Second of three merges into `main`, no push, no deployment, no game launch.
Branch `wt/t_fad6777c`, commit `8ebef4d`, review card t_10af1904 (approved),
base `cb184a4`. 11 files, +821/−16.

New `mod/_savequit_stock_yield.gsc` (151 lines, fused into `sq_runtime.gsc`):
while a stock invulnerable sequence holds, the end of a restore window slides
one tick later, capped at +15 s, driven by a strict per-map predicate (Buried,
Mob, Origins, Die Rise, Shangri-La, Ascension; Moon has a zero-frame stock
protection and needs no guard). `_savequit_main.gsc` calls the guard before the
enforcer and both disable paths. Harness `tools/lib/stock_yield_tests.py` (417
lines) and `research/evidence/stock-yield/` (mutation run 17/17 red, budget
transcript).

Verification measured at the merged tree `5d651f5`: `tools/test_roundtrip` 824
tests OK, 0 skip (`6d56a2b`: 788; the branch adds 36);
`tools/build_mod.sh --compile-gsc` 0 warnings, 0 errors,
`fused 63 modules, 793 functions into 6 files (107 renamed)`; bundle layout
unchanged (the new module joins `sq_runtime.gsc`, no new slot).

## 2026-11-11 — Schema v8: `emulated_perks` row, B2W replay through the map's purchase tail (merge 6d56a2b)

First of three merges into `main` (base `cb184a4`), no push, no deployment, no
game launch. Branch `wt/t_893f691d`, commit `57612f9`, review card t_36238226
(approved). 21 files, +1185/−25.

Schema v8 adds the `emulated_perks` row with named refusals: new
`mod/_savequit_emulated_perks.gsc` (244 lines) and
`mod/_savequit_hidden_perks.gsc` (71), wired through capture, restore, codec,
store, schema, the generic plan and the buildables report; B2W replays the
perks through the map's own purchase tail, DLC5 perma perks are rebuilt from
dstats. Harness `tools/lib/emulated_perks_tests.py` (566 lines),
`tools/emulated_perks_mutants.py`, and the fixture
`tools/lib/fixtures/save-v7-ccube-u-device-2026-11-10.json` (byte for byte the
device save). `docs/SPEC-v1.md` §5.3, `research/RECON.md` (engine-table
`getperks` at guest `0x8743a4`, `_retain_perks` call sites) and
`notes/BACKLOG.md` follow.

Verification measured at the merged tree `6d56a2b`: `tools/test_roundtrip` 788
tests OK, 0 skip (`cb184a4`: 744; the branch adds 44);
`tools/build_mod.sh --compile-gsc` 0 warnings, 0 errors,
`fused 62 modules, 778 functions into 6 files (105 renamed)`; bundle layout
unchanged (six files, `sq_b2w` gains `_savequit_emulated_perks.gsc`).

## 2026-11-10 — Docs integration: MODLOG/RECON journal, SPEC 1.0, perk-HUD recon (merges 2e19f69, fb38214, 2e4d321)

Docs-only integration of three branches into `main` (base `87377ec`), no code, no
deployment, no push:

- `2e19f69` (`wt/t_93bf0904`, `8f5797c`): `MODLOG.md` journals the six
  2026-11-07 merges (`ef26034`, `b0f3995`, `a6aa50a`, `36d9c2a`, `d6f1dd6`,
  `87377ec`) plus an awaiting-review entry for the unmerged debris fix
  (`wt/t_21b9013c`, `e552908`+`9093b8e`); `research/RECON.md` absorbs the four
  2026-11-10 perk-HUD facts from the scout deliverable, PROVED/DEDUCTION labels
  and the Unverified list kept.
- `fb38214` (`wt/t_6d1c8e46`, `86a9ac2`): `docs/SPEC-v1.md` §1.0 now describes
  the implemented session guard (fail-closed refusal, one
  `sq_session|inert|<reason>` line per level, a gate refusal disarming
  `rt.available`/`disabled`), the builtin list is corrected (`sessionmode*`
  0x595/0x596/0x597; `onlinegame` is a level variable set at `_zm.csc:30`,
  absent from both builtin JSON tables) and co-op/online-single-player/multi are
  marked Unverified; the new §5.2 documents the v7 offhand row, the v6
  planned-omission warning and the 2026-11-10 in-game status.
- `2e4d321` (`wt/t_3f15c488`, `585e937`): new `research/perk-hud-materials.md`,
  the `specialty_*` material inventory and its display chain.

Deliberately not merged: `wt/t_21b9013c` (debris fix), whose review card
t_05794950 still sits in Backlog.

Verification measured at the merged tree: `tools/test_roundtrip` 574 tests OK
(no skips), `tools/test_mod_builtins.py` 35 OK, `tools/test_install_savequit.py`
22 OK, `tools/build_mod.sh --compile-gsc` compiles 55 sources with 0 warnings and
0 errors, `git diff --check` clean, `git status --short` shows only the untracked
`.worktrees/`. The compiled package is reproducible byte for byte (two
consecutive builds): `build/mod/mod.iwd` SHA-256
`992b84eb285b26e51ed654f3d1f671f0a18815a413ec80ca6880c2778acd041d`, 132216
bytes, 55 entries; entry manifest digest (SHA-256 over the sorted
`<sha256(entry)>  <name>` lines, newline-terminated)
`87d71e87fcac168833f70f46f4e0d39bb59fc9881e745706dbdaec8bf01349fc`;
`mod.ff` `c7261de15b6faa3cc40ccc00f3b335736070c7ee9e711e809d80509b423ee69d`,
`mod.json` `0367b0f94d44800344e8d2166a44fd07754bac3102421e9bb75c326fca02e6da`.
No push, no deployment, no game launch.

## 2026-11-10 — Debris capture on the guest VM: the keyed-struct registry is replaced (awaiting review — NOT merged)

Branch `wt/t_21b9013c`, commits `e552908` (fix) + `9093b8e` (RECON fact);
review card t_05794950 sits in Backlog (Opus gate), so nothing of this entry
is merged into `main` yet.

Measured on the 2026-11-10 `zm_ccube_u_waw` run (WaW→BO2 conversion): the
init `snapshot_debris` produced 16 server errors,
`_savequit_capture::snapshot_debris +133 / +195: struct is not an array`,
on 8 `zombie_debris` entities — the guest VM resolves a struct indexed by a
runtime key through Scr_EvalArray and throws; literal struct keys and
runtime keys on plain arrays ran error-free on the same load. The fix
(`e552908`) replaces the `spawnstruct()` registry on `level.sq_debris_flags`
with two parallel arrays `sq_debris_flag_ids` / `sq_debris_flag_flags`
scanned linearly by the new `debris_flag_at()`; an entity whose identity
cannot be resolved now increments `level.sq_debris_unresolved` and
`debris_ids()` refuses the whole capture with a named `level.sq_error`
instead of returning a half-trustworthy debris payload (no write runs when
capture fails undefined). The offline oracle models the raise
(`tools/lib/gsc_offline.js`, `guestDynamicAccess`) and the harness fails on
any return to a keyed struct. 3 files, +144/−9. `9093b8e` journals the guest
VM fact in `research/RECON.md` (+26).

Verification: measured at the `9093b8e` tree in a fresh worktree,
`tools/test_roundtrip` 576 tests OK, 25 skipped (stock oracle).

## 2026-11-07 — Cleanup: shared craftable/power helpers in the restore planner, transit leftovers removed (merge 87377ec)

Answers the four LOW findings of the base review (task t_3b450a99). The
craftable-ownership rule (a v4 table id `equipname@x_y_z` owns the replay;
`research/buildables.md:269`) and the power-envelope validation were written
out three times — generic `plan_world_default`, `_savequit_transit::plan_world`
and `_savequit_nuketown::plan_world` all re-scanned `buildables.tables` per
craftable and re-validated `power`. They are now two shared helpers of
`_savequit_restore.gsc`, `craftable_owned_by_tables()` and `map_power()`;
the three call sites only route and the failure text `restore: bad power` is
unchanged. The removed transit paths are genuinely unreachable: `restore()`
no longer strips `craftable:powerswitch` from the report (planning never
emits it, so there is no separate warning to suppress — pinned by the
`research/restore-replay.md` wording change), no longer stashes skipped
power into `rt.transit_skipped_power` (deleted, `capture_power()` returns
`live_power()`), and the `survival`/`survival_plan` adapter hooks are removed
because no registered extension sets them (survival policy lives inside the
extension's own `plan_world` since the registry merge). New test
`test_highrise_legacy_stock_tables_report_as_buildables` pins that a map
without `plan_world` (Die Rise) reports its stock `none` tables once, by the
socle, as `buildables` unsupported+retained and never as a
`buildable-table:*` key (5 files, +93/−67).

Verification: measured at the merge tree in a fresh worktree,
`tools/test_roundtrip` 574 tests OK, 25 skipped (stock oracle).

## 2026-11-07 — Gate-bypass guard: no map-start choice over a running round driver (merge d6f1dd6)

Follow-up to the spawn-hold research (merge `a6aa50a`): if a loose script
overwrites `level.initial_round_wait_func` without chaining it
(`zzz_protoround.gsc` does exactly that on nine DLC5 maps), the gate never
runs, `rt.entered` stays 0 and the in-world entry could open the map-start
choice panel mid-round, over a live spawner. `_savequit_integration.gsc`
gains `round_driver_started()` (stock zeroes `level.round_start_time` at
init, `_zm.gsc:840`, and stamps `gettime()` there at `:3454` right before it
threads the spawner), `choice_decidable()` (intent decidable AND driver not
past the gate) and `gate_bypassed()` (driver running, no
`level.sq_map_start_complete`, run not yet entered). `provider_panel()` now
serves the map-start question only when the choice is decidable; once the
driver passed a gate that never ran the request is served the consultation
list instead, with one `provider: gate bypassed` note per level (latched on
the player, `p.bypass_noted`). New provider tests pin the routing
(`tools/lib/provider_tests.py`, +56; 4 files, +104/−4).

Verification: measured at the merge tree in a fresh worktree,
`tools/test_roundtrip` 573 tests OK, 25 skipped (stock oracle).

## 2026-11-07 — Session guard: the mod is inert outside local solo zombies (merge 36d9c2a)

Implements SPEC §1.0 (task t_e01efc8b). New `mod/_savequit_session.gsc`
(127 lines), read-only and fail-closed, two phases. Signals: `g_gametype`
starting with `z` (`sessionmodeiszombiesgame` is NOT used — its t6zm handler
at `0x850f80` pushes the constant 1, so it cannot tell the modes apart);
`sessionmodeisonlinegame()` (builtin id 0x595, guest handler `0x4daaf8`) and
`sessionmodeisprivateonlinegame()` (0x597, `0x4dab70`); `getnumexpectedplayers()`
(0x299) and the `getplayers()` count. Anything undefined refuses the
session, because a guest stub that pushes no value read as "false" would arm
the mod unchecked. Phase `init` runs first in `arm()` before anything is
armed or read; phase `gate` runs at `sq_map_start_hold()`, where stock has
proved every expected client connected. A refusal writes exactly one
`sq_session|inert|<reason>` line per level, and a gate refusal disarms the
runtime (`rt.available = 0`, `disabled = 1`) so the threads already started
are inert while the map's own previous callback still runs and
`sq_map_start_complete` is set — an init-time Nuketown machine parking is
handed back to the stock queue silently (`release(quiet)`), and the boundary
protection/banner, the schedule tick and the machine parking all skip a
refused session. An admitted local solo session runs the same calls in the
same order as before (10 files, +673/−28).

Verification: measured at the merge tree in a fresh worktree,
`tools/test_roundtrip` 569 tests OK, 25 skipped (stock oracle).

## 2026-11-07 — Zombie spawn hold: the choice gate already holds the spawner (merge a6aa50a)

Docs-only, offline, PC x86 decompiled sources (`research/zombie-spawn-hold.md`,
+335; task t_b5c89cce). Verdict: on current `main` the round spawner is not
running while the map-start choice panel is open — the choice lives inside
the `level.initial_round_wait_func` callback and `round_think` cannot reach
the spawner thread (`_zm.gsc:3459`) before it returns — so
`start_zombie_round_logic` is the wrong lever for the parked card
t_5146ca8e. The 2026-11-01 complaint dates from the async deferred panel,
which opened after the gate. What remains exposed is (1) map actors spawned
outside the round driver, e.g. the TranZit inert zombies that wake on
proximity (covered by the gate invulnerability), and (2) the gate bypass a
loose script produces by overwriting `initial_round_wait_func` — which
became merge `d6f1dd6`'s guard the same day.

## 2026-11-07 — Journal backfill: six merges and the Android facts (merge b0f3995)

Docs-only (task t_af5be615): MODLOG gained the six 2026-11-05/06 merges
(7679934, 060ea08, 921dea9, 92443d6, 0c95efb, 58f0d9a) and
`research/RECON.md` gained "Facts measured on the Android port" (2026-11-06,
+66 lines): the per-map qualified-reference load rejection, the startup
latency timeline, the Nuketown machine census ring, the `sq_diag_*` key
reuse across runs, `games_mp.log` as the `logprint` sink, and the 1-in-4
solo Quick Revive draw.

## 2026-11-07 — Harness: test_roundtrip green in a fresh worktree (merge ef26034)

`tools/lib/gsc_testkit.py` (+30): only the two requests whose ops execute
extracted PC stock bodies (`transit_stock`, `transit_runtime`) are skipped,
and only when their gitignored source trees
(`artifacts/pc-round-source-recovered/source/patch_zm`,
(`artifacts/deployed-replay-transit/source/zm_transit_patch`) are absent —
`artifacts/` lives only in the primary checkout, so a fresh git worktree
ran those tests red for an environment reason it could not fix. The skip
reason names the
missing paths and the one-command fix (`ln -s ../../artifacts artifacts`).
A present-but-broken tree still runs and red-fails, so a red-free run is
never mistaken for a silent regression.

Verification: measured at the merge tree in a fresh worktree,
`tools/test_roundtrip` 553 tests OK, 25 skipped (exactly the stock-oracle
ones).

## 2026-11-06 — Nuketown Quick Revive missing after resume: diagnosis note (merge 58f0d9a)

Docs-only merge of `research/nuketown-quickrevive-resume.md` (task t_81a27589,
research only, three read-only `adb pull`): the Quick Revive that looked missing
after a v7 resume is the level A fallback working as designed. The resumed load
drew location key 4 for the solo revive while the save held key 2, `place()`
kept key 4 with reason `location 2 not drawn`
(`_savequit_nuketown_machines.gsc:390-392`), and the recall landed the machine
on key 4, about 1036 units from the saved spot. The revive is alone in its
draw pool (NP:47-60, 56-60), so a fresh load draws the machine 1 time in 4 on
the whole. The note also proves the diagnostic traces exist: they went to
`mods/DLC5/games_mp.log` (device SHA-256 `52269747…`), not to
`t6requiem_log.txt` where the card had looked. It states the level B fix
relocate-onto-a-free-saved-key implemented by merge `0c95efb` the same evening.

## 2026-11-06 — Nuketown level B: relocate a machine onto its free saved key, restart the solo FX (merge 0c95efb)

The level A fallback (`nuketown-machine-location`: machine back at this load's
draw) now applies only when relocation is impossible. When the saved location
key is free on this load, lies in the same live pool as the drawn one and the
standing holder is pristine, `place()` relocates the machine onto its saved key
instead of leaving it on the drawn one. A block for an undrawn key reads its
bundle from the live pool struct with the stock spawn geometry: machine and
collision on the struct origin/angles, use trigger 30 units up, bump trigger on
the origin, the entity the struct targets as blocker (ZP
`spawn_vending_machines` line citations in the module header). Capture must not
trust the stock draw after such a relocation: the solo revive's location is
recorded for the runtime so the next save writes where the machine actually
stands, not this load's draw.

Finding F1 of the diagnosis note, fixed in the same merge (`05b511f`):
`turn_revive_on` starts `revive_solo_fx` with the clip and blocker OF THE DRAWN
key (ZP:1104-1112) and that thread never re-reads `trigger.blocker_model`
(ZP:1204-1205). It is already waiting when `resume()` relocates the machine
(it starts after `start_zombie_round_logic`, ZP:1042, and the resume hold comes
later in round_think), so the saved key kept neither machine nor crate pile.
The relocated revive restarts `revive_solo_fx` with the relocated clip and
blocker; the new call notifies `revive_solo_fx`, and the level endon
(ZP:1155-1156) ends the old thread.

Verification: measured at the merge tree, `tools/test_roundtrip` 553 tests
passed (relocation onto the undrawn saved key of the revive pool and of a perk
machine); 54 sources. (The count drafted as 550 before the merge was
corrected to 553 by this run at the exact merge tree.)

## 2026-11-05 — Schema v7: offhand capture and restore (merge 92443d6)

Adds `mod/_savequit_offhand.gsc` (capture, plan, apply, verify) and
`_savequit_offhand_format.gsc` (row validation), wired into the shared
capture and restore path, so every extension (TranZit, Nuketown, Die Rise,
generic) gets the same offhand behaviour without writing an adapter path of
its own. Schema bumps to v7 with one field
`offhand {lethal,tactical,mine: {id,held,clip,reserve}|null} | null`.
`replayable()` now accepts revisions 6 and 7 and a v6 payload names `offhand`
as a planned omission; the former whole-revision refusal would have made every
v6 save unloadable, and `fingerprint(6)` stays pinned. Restore replays stock
grant paths with the notify/field ordering the stock listeners expect
(`set_player_tactical_grenade`, `player_give_cymbal_monkey`: one
`new_tactical_grenade` notify per slot), writes each identity exactly once,
never grants a slot whose weapon is already held (only its ammunition is
written), and the map-override hook is planned only for Moon's
`zombie_black_hole_bomb`/`zombie_quantum_bomb` (`zm_moon.gsc:1150-1173`).
Design and implementation precisions: `research/offhand-capture.md`
("Implementation (task d00d473c, schema v7)").

Verification: measured at the merge tree, `tools/test_roundtrip` 543 tests
passed; 54 sources. (This is the build that went to the phone and that the
2026-11-06 audit measured as aligned, `notes/AUDIT-2026-11-06.md` §1.)

## 2026-11-05 — Nuketown lot 2: restore perk machine arrivals (merge 921dea9)

Adds `_savequit_nuketown_format.gsc` (the map's world payload declaration),
`_savequit_nuketown_machines.gsc` (live machine reads, park, recall, place)
and `_savequit_nuketown_schedule.gsc` (deliveries still due after the resume).
At map start the save parks the stock delivery on its own mutex
(`perk_vehicle_bringing_in_perk`, NP:166) so machines that had landed do not
fall from the sky again; landed machines are recalled with the exact stock
sequence (blocker hidden, `land()` at the stock offset, trigger on, notifies
and lights); deliveries not yet made continue on their stock windows. A
quota-exhausted solo Quick Revive is read as arrived and disabled (commit
`06000e3`) instead of making the save unreadable. The Pack-a-Punch follows the
same route as the perks: offset 0, blocker deleted, `Pack_A_Punch_on` notify
(NP:353-356, 211-212, 41), with one unmeasured quirk on `pack_flag` lookup
(`ZP:3039-3046`), noted in `research/nuketown-perk-arrival.md` §6.

Verification: measured at the merge tree, `tools/test_roundtrip` 504 tests
passed; 52 sources.

## 2026-11-05 — Perf P1/P2/T1/T2: codec lookups, SHA-256 shifts, cheaper ticks (merge 060ea08)

~90 % of the script work at save and resume measured offline was
`_savequit_json::ord()` (95-step linear scan, 48 `getsubstr` per char) and
`_savequit_bytes::unb64()` (64 steps per char, no break): one heavy save is
about 1.0 M `getsubstr` in game, and the startup gate reads 0.9-2.5 M before
the panel can draw (`research/perf-audit.md`). P1 replaces the character scans
with lookup tables and must self-test: the port's string-array key case
handling is unverified, so a failing self-test logs `sq_lookup_fallback` and
the save or restore runs the slow path (F1 of the test protocol greps for that
marker). P2 inlines the base64/SHA-256 shift arithmetic; T1/T2 lighten the
50 ms entry tick and the boundary path. Stored bytes are identical to the
pre-merge codec, so saves stay compatible.

Verification: measured at the merge tree, `tools/test_roundtrip` 457 tests
passed (454 + 3, `research/perf-audit.md` line 460); 49 sources (unchanged;
no new script).

## 2026-11-05 — Die Rise lot 1: world capture, power and machine layout (merge 7679934)

Four modules. `_savequit_highrise_format.gsc` declares the map's world payload
`highrise.world` v1: power on/off, the 7 perk ids mapped to building keys,
sliquifier bought; no coordinates, floors or timers. `_savequit_highrise_power.gsc`
restores power by waking the stock switch handler once: no flag write, no
`turn_power_on_and_open_doors`, no hand FX; the flag table is read directly
because `flag_exists` has no method row on the guest; bounded readback on
`level.flag["power_on"]`. `_savequit_highrise_machines.gsc` reads the stock
draw and, after the blackscreen, the elevator assignment through
`body.perk_type` (set at linkage, `zm_highrise_elevators.gsc:867,906`).
`_savequit_anchor_layout.gsc` is a map-agnostic replay module: it moves each
occupant from its drawn anchor to the saved one and permutes the anchor
identity fields so the map's own stock linkage (`get_perk_elevator`,
`zm_highrise_elevators.gsc:964-985`) later finds each machine on the saved
anchor; a closed pre-linkage window is detected and refused instead of being
half-applied, and the module's four reuse conditions are written in
`research/die-rise-step2-design.md` ("Reusing the anchor layout module").
Capturing accepts the stock-exhausted solo Quick Revive machine
(`19b867d`). Design: `research/die-rise-step2-design.md` (Q1 power, Q2
machines).

Verification: measured at the merge tree, `tools/test_roundtrip` 454 tests
passed; 49 sources (four new scripts).

## 2026-11-05 — Die Rise: the character's gpsjammer is not save state (forge)

The farmgirl draw receives `specialty_gpsjammer` from the character, not from a
purchase: `survival_init` sets `level.use_female_animations`
(`zm_highrise.gsc:52-58`), `case 2` calls `set_player_is_female(1)`
(`:1178-1186`), and that helper `setperk`s the perk
(`_zm_utility.gsc:4679-4686`); it is a real carried perk
(`_challenges.gsc:852-853`) and solo draws the index at random (`:1231-1245`).
Capture wrote it into `perks`, so a farmgirl match could never save and a male
save resumed on a farmgirl draw failed the strict perk count. The fix is in the
shared socle, not the adapter: `_savequit_schema::character_perks()` declares the
perk once; capture drops it, `sync_perks` never stops it, `restore_perks` never
grants it from a legacy payload, and `verify_player` excludes it on both sides.
The Die Rise `validate` accepts it without adding it to `stock_perks()` — that
table is for grants this map alone makes, while any map with a female model gets
this one. This is what keeps a simple custom map working without a dedicated
extension.

Audit correction: `death_throe_zm` (`zm_highrise.gsc:759`) is the fall-animation
grant, not the spawn lethal. The spawn lethal is `frag_grenade_zm`, declared and
registered at `zm_highrise.gsc:787-788`, with `sticky_grenade_zm`,
`cymbal_monkey_zm`, `emp_grenade_zm` and `claymore_zm` registered as offhand
identities at `:789-792`. The v6 schema saves none of them. Whether
`takeallweapons()` (`_savequit_restore.gsc::restore_weapons()`) also clears the offhand is
**not verified in game**; it is recorded as an open risk, not claimed as safe.

Verification: `tools/test_roundtrip` 382 tests passed, including the six new
cases (farmgirl boundary save; male save on a farmgirl draw; farmgirl save on a
male draw; generic capture exclusion; generic male save on a female draw;
generic female save on a male draw — the last three run the shared player tail
with no map adapter). The four Die Rise/generic guards were checked against the
pre-fix sources and fail there. `tools/build_mod.sh --compile-gsc` compiles 42
sources with 0 warnings and 0 errors; `git diff --check` is clean. No deployment.
The remaining Die Rise limit is unchanged: map progression, stage 4
("Progression") of the staged design.

## 2026-11-05 — Die Rise: the map's stock perk is not progression (forge)

`specialty_fastmantle` is granted by the map with `setperk` at player connect
and after every respawn (`zm_highrise_classic.gsc:113,126`, wired `:32-33`), so
`player getperks()` reports it and the Die Rise adapter previously refused every
honest save with `die-rise: unsupported player perk`. The adapter now declares
it once in `stock_perks()`: `validate` accepts it outside `highrise_perks()`
(no provider/HUD row and no machine, by design) and `restore` re-gives it with
`setperk` — never `give_perk`, whose `perk_think` would let a later
`<perk>_stop` notify remove a perk nobody bought (`_zm_perks.gsc:2062,
2152-2176`). The audit of the other spawn grants found nothing else to change:
`knife_zm` is a registered melee id, `death_throe_zm` is not a v6 field, and
`equip_springpad_zm`/`slipgun_zm` are registered equipment captured only when
held. The offline harness now models `perk_think`, so a `setperk` perk survives
`<perk>_stop`. `_savequit_adapters::apply_restore` surfaces a named
`level.sq_error` from a failed pre-restore capture instead of replacing it with
"pre_restore snapshot absent".

Verification: `tools/test_roundtrip` 376 tests passed (five new Die Rise tests:
boundary save with the stock perk, resume keeping stock + machine perk, stock
only save with `setperk` re-grant, unknown perk still refused without mutation,
and fail-loud when a save contradicts the map socle);
`tools/build_mod.sh --compile-gsc` 42 sources, 0 warnings, 0 errors;
`git diff --check` clean. No deployment. The remaining Die Rise limit is map
progression (a built buildable or a carried piece still refuses; stage 4,
"Progression", of the staged design).

## 2026-11-04 — Nuketown player-state resume (forge)

`_savequit_integration::known_launch` now accepts the on-device measured
Nuketown tuple `zm_nuked` + `zstandard` + `nuked` (and no other combination), and
the new `_savequit_nuketown.gsc` registers on it. The adapter replays the player
and the round only: scoreboard, weapons and ammo, perks, equipment, position and
the spawn scalars, through the shared `plan_restore` / `apply_restore` /
`verify_player` path. It never touches the map's world.

The five perk machines and the Pack-a-Punch are stock-owned (`perks_from_the_sky`
delivery is not intercepted); a successful resume therefore always names
`nuketown-machines: perk machines and Pack-a-Punch not restored (...)` in the
restore warnings, shown under VIEW WARNINGS. Opened doors and cleared debris are
captured faithfully but not replayed by this version either, and are named
(`nuketown-doors`, `nuketown-debris`) instead of disappearing. The closed
`buildable-table:*` vocabulary is untouched; these keys are handled outside it.

Validation refuses before any mutation, with a `nuketown:` reason and no lobby
exit, when a saved player element cannot be represented on this map: a perk
absent from the Nuketown zone table, a weapon absent from
`level.zombie_weapons`/`level.zombie_weapons_upgraded`, or equipment absent from
`level.zombie_equipment_list`. Saved map progression this version does not
replay (buildable tables/carried pieces, power envelope, deployed equipment,
craftables, quest state) is refused the same way; a stock Nuketown save carries
none of it. The gate, post-resume invulnerability, aim + melee invitation and
90 s deadline are the unchanged `_savequit_main.gsc` ones.

The shared `sync_perks` / `verify_player` / `readback_fail` moved from
`_savequit_transit.gsc` into `_savequit_restore.gsc` so the transit and Nuketown
readbacks cannot drift; the transit restore calls the same functions and its
behaviour is unchanged.

Verification: `tools/test_roundtrip` 345 tests passed (Nuketown tuple acceptance
and rejection, nominal player replay with the machine warning, door/debris
warnings, unknown perk/weapon/equipment refusal without mutation, progression
refusal without mutation, plus the unchanged Green Run suites);
`tools/test_mod_builtins.py` 27 tests passed; `tools/build_mod.sh --compile-gsc`
40 sources, 0 warnings, 0 errors; `tools/test_build_mod.sh` passed;
`git diff --check` clean. No deployment: Android device acceptance of
save/quit/resume on Nuketown is the next gate, then the machine/Pack-a-Punch
delivery work described in `research/nuketown-queue-design.md`.

## 2026-11-04 — Prompt review follow-up (forge)

Clarified that a replacing run promotes its pending save at its first confirmed
inter-round write; a voluntary quit without confirmation preserves the previous
save even beyond round 1. The diagnostic `sq_skip_write` path can arm the entry
without a write and acknowledge that previous readable save. Offline tests cover
both cases and game over after a fresh run's first write. The prompt now checks
eligibility at arm time instead of scanning save slots every 50 ms; confirmation
still checks it before writing. Regenerated `research/evidence/integration-seams-offline.txt`.
PC and Android in-game gesture and timing acceptance remain open.

## 2026-11-04 — Inter-round save is a prompted gesture, not an auto-save (forge)

The boundary no longer writes on its own. `sq_watch_round_boundary()` arms a ten
second window (`_savequit_main::sq_boundary_prompt_arm()`); the 50 ms entry loop
ticks it and shows `AIM + MELEE TO SAVE` in the phase banner (kind `prompt`,
orange, own deadline). A held aim plus a melee rising edge runs the unchanged
write path (banner, one frame, capture, write, flush, notice, arm the entry), so
the stall lands when the player asked for it and an inter-round they spend doing
something else stays freeze-free. Expiry, death, a reviveable down
(`player.laststand`), an open panel and `end_game` disarm the window and write
nothing; not saving is a choice, not a failure, so nothing is logged. A melee
held at open is not an edge; a new boundary replaces a live window. The window
is polled by the entry loop, never by the round driver, so the spawner is never
held. Diagnostic runs (`sq_skip_write=1`, `sq_diag_keys=-1`) keep the eager
write through `sq_boundary_auto()`, because their probes measure the boundary
itself; documented in `mod/README.md`.

SPEC §2 now records the product consequence: a first run with no confirmed
gesture has no save at all, replacing the "saves on its own" rule.

While testing the window, a latent first-run bug surfaced: `active()` refused
every boundary of a run whose intent stayed `"none"` once its own first save
existed, so a fresh run stopped refreshing at round 2 (and the window would
never have armed again). `active()` now blocks only while the run has not
written and the save pre-existed the level (`rt.writes`), which keeps the
unanswered-intent protection and lets the first run save each round.

Verification: `timeout 600 tools/test_roundtrip` 333 tests passed (11 new
`InterRoundPromptTests`, a prompt-banner status case, the `main.gsc` wiring lint
and the first-run boundary guard); `tools/test_mod_builtins.py` 27 tests passed;
`tools/build_mod.sh --compile-gsc` 0 warnings, 0 errors. Not verified: the
gesture in game (PC and phone) and the invitation/banner timing on device.

## 2026-11-03 — Saved Games labels name the launch zone (forge)

The panel list and the choice header now derive the map label from the stored
launch identity instead of the asset name: `zm_transit` + `zclassic` + `transit`
is `TRANZIT`, `zstandard` + `transit` is `BUS DEPOT`, and `zstandard` with
`town`, `farm` or `diner` is `TOWN`, `FARM` or `DINER`. One labelling site,
`mod/_savequit_labels.gsc`, parses the same length-prefixed slot key the store
writes; an unknown combination falls back to the previous asset display
(uppercase, `zm_` removed, underscores as spaces) and never guesses a zone. The
panel cell and the header both consume it, so they cannot disagree. No schema,
payload, or new dvar read changed. Diner's launch identity is still unproven on
the port (`research/zone-discriminant.md`): the table labels the combination the
brief specifies, and any other value falls back rather than inventing an alias.

Verification: `tools/test_roundtrip` 314 tests passed (panel and provider cover
the five labels plus the unknown fallback); `tools/test_mod_builtins.py` 27 tests
passed; `tools/build_mod.sh --compile-gsc` exit 0, 38 sources, 0 warnings and 0
errors; `git diff --check` clean. No deployment was performed.

## 2026-11-03 — Interruption test index assertion

The interruption test now looks up metadata by the actual launch identity and
requires the index row to be visible before and after the complete write. It
checks the round for every intermediate cut where the row is visible. Evidence:
`tools/test_roundtrip`, `ContractTests.test_interruption_at_every_write`.
Android in-game acceptance remains open; no deployment was performed.

## 2026-11-03 — Launch-identity slot test completion

The offline model now derives the same length-prefixed launch identity as GSC;
v6 fixtures and panel/index checks use the exact stored identity. Historical
fixtures retain map-only identities and remain listable and inspectable. The
v5 replay gate refuses before mutation. An unreadable occupied marker is buried
by explicit repair. Identity keys are limited to 64 ASCII characters; 65 fails
with a named error before writes. Evidence: `tools/lib/launch_storage_tests.py`,
`tools/lib/gsc_storage_tests.py`, `tools/lib/clock_tests.py`, and `mod/README.md`.

Verification: `tools/test_roundtrip` 309 tests passed; `tools/test_mod_builtins.py`
27 tests passed; `tools/build_mod.sh --compile-gsc` compiled 37 sources with zero
warnings/errors. Android in-game acceptance and survival-zone replay remain open;
no deployment was performed.

# MODLOG

## 2026-11-02 — deployed replay stages the stock equipment state (forge, iteration 2)

Review 1 of the deployed-equipment increment found two defects, fixed here.
Replay now establishes the stock `current_equipment`/`deployed_equipment` state
instead of only the transform: a fresh world calls
`_zm_equipment::equipment_give` before `equipment_drop_to_planted`, so the
stock `equipment_to_deployed` transition runs and the model is owned according
to `_zm_utility::has_player_equipment`; success asserts that stock predicate,
exactly one owned model at the saved origin, and a matching watcher slot when it
has resumed inside a bounded 0.5 s wait. A watcher that never appears is
reported on screen (`buildable-table:deployed-watcher`), not claimed as powered.
A second carried equipment is refused before mutation rather than dropped by
the give path. Pre-v5 saves are now refused at the load gate: `_savequit_store::read_restore` (round hook and
map-start seam) rejects any marker revision other than 5 with a named reason
before the pre-restore snapshot and every write, and a null `deployed` row is
no longer a successful legacy load. Historical decoding remains for inspection
and index rebuild only.

Verification: `tools/test_roundtrip` 289 tests passed; mod builtins 27 tests
against the extracted stock tree (two new stock references declared);
`tools/build_mod.sh --compile-gsc` exit 0 with 0 warnings and 0 errors;
`git diff --check` clean, `build/mod/mod.iwd` SHA-256
`18f613f2a309f917fe8059900a69c8962d26547776c655cee044a4b0cb63c6d8`. No PC or
Android run: device turbine save/quit/resume remains the acceptance proof.

## 2026-11-02 — deployed equipment replay through the stock placement path (forge)

Schema v5 adds the `deployed` row: each placed equipment record stores the stock
name, saved owner, authored zone, transform and world/bus parent. Restore calls
the stock composition `_zm_equipment::equipment_drop_to_planted`, which invokes
the registered place function, sets ownership, runs the map callback, notifies
`equipment_placed` and lets the turbine watcher assign `buildableturbine`; the
mod never writes that slot itself. Bus-attached records, an existing turbine,
duplicate same-owner equipment, unknown registrations and owner/zone mismatches
are refused before mutation with `buildable-table:deployed-unsupported`; a
failed readback after the stock call is a terminal `replay-failed`. v4 keeps its
frozen fingerprint and decodes `deployed` as unknown. Operational health, decay,
local power and EMP are not reconstructed.

Verification: `tools/test_roundtrip` 285 tests passed (16 new); mod builtins 27
tests; `tools/build_mod.sh --compile-gsc` 0 warnings; `git diff --check` clean.
No PC or Android run: acceptance still needs the device turbine save/quit/resume.

## 2026-11-02 — buildable table replay ordering (forge)

The v3 restore report now explicitly names `buildable-table:missing` without
blocking other fields. Stock PC x86 take/build ordering and shared-piece
ambiguities are documented in `research/buildables.md`. This is partial work:
no table capture, replay, schema migration or quest-branch detection was added.
The three next experiments and the PC/Android device protocol are in that file.

## 2026-10-30 — E3 input probe, PC runtime (forge, 1245b280)

Probe: `tools/probe/input/zzz_sq_input.gsc` + `_sq_input_edges.gsc` (loose raw
scripts), state machine tested offline by `tools/test_input_probe`. Owned
report: research/input-probes.md. No native patch, no config key, no menu hook.

Runtime, PC, Plutonium, `zm_buried` solo: all three gameplay-button builtins
(`usebuttonpressed` = `+activate`/E, `meleebuttonpressed` = Q,
`adsbuttonpressed` = right mouse) report edges **inside** the
`freezecontrols(1)` window, and the hudelem panel stays drawn with the held row
highlighted (two screenshots in research/evidence/). Sample period is one 50 ms
server frame. Android (E3 and E2) not executed: prepared as a runbook in the
report.

Two probe bugs found by running it: `waittillframeend` in a tight loop freezes
the PC server (`level.time` stuck at 550 ms), and T6 copies arrays across a call
boundary so the state machine must store its result back.

Verification: `tools/test_input_probe` 5/5, `tools/test_roundtrip` 38/38,
`tools/build_mod.sh --compile-gsc` zero warnings, `tools/test_build_mod.sh`
PASS. Probe scripts removed from the PC install after capture (redeploy command
in the report); the game still holds them in its running process.

## 2026-10-29 — BO3 Save & Quit reference research

Produced `research/bo3-savequit.md`, which inspects the two references the task
named: **UEM** (Workshop 2942053577, Public and Beta) and **BO3 Reforged**
(3667377161, plus Beta 3694474709), both by Sphynx. What the material shows:

- UEM's inspected material demonstrates **persistent progression** (its site
  advertises cloud saves and an "IO Saving Method" credit), not an active-match
  save.
- Reforged Beta advertises **Save & Quit for an active match**, with weapons,
  perks, equipment, player progression and "match state" restored; the exact
  serialized fields, the persistence primitive and the resume choreography are
  not public.

The document records local package identities, the acquisition status (compiled
fastfiles only, no GSC source shipped), the persistence and choreography gaps,
and three concrete experiments that would close them.

Evidence: `research/bo3-savequit.md` (source URLs embedded per claim).
Open: controlled, authorised black-box validation of Reforged for individual
fields and resume ordering; T6's schema still needs T6-specific evidence.

## 2026-10-29 — offline build-chain tooling

- Route selected: Plutonium raw GSC in `mod.iwd`, plus an OAT-built T6
  `mod.ff` containing a project-owned marker rawfile.
- Exact commands, versions, digests, witness artifacts, and remaining runtime
  experiments are recorded in `research/tooling.md`.
- No game installation, prefix, or `storage/t6` path was modified. The game
  was not launched.
- Iteration 2 added one canonical, symlink-aware output guard shared by all
  tools. Build artifacts are now fully staged before publication, and symbol
  filters are validated before output creation. End-to-end and negative-path
  tests used temporary roots only; evidence and commands are in
  `research/tooling.md`.

## 2026-10-29 — retail Zombies GSC source recovery

- Selected route: list PC fastfiles with existing OAT, extract only script
  assets into ignored artifacts, disassemble/decompile with gsc-tool T6/PC.
  No native patch, game launch, installation change or profile write.
- Produced `tools/gsc_sources.py`; all 209 core script assets decompile and
  disassemble with zero errors. The first inventory check exposed an
  extensionless empty `common_scripts/default` object; the pipeline now
  retains it and normalizes only its temporary CLI input extension.
- `patch_zm.ff` contains `_zm.gsc`; public Plutonium dump has all 168 matching
  function names in order, with documented source-text differences.
- Evidence, offsets, hashes, commands and next three experiments:
  `research/gsc-sources.md`. Raw, source, assembly, logs and manifest remain in
  `artifacts/gsc-sources-verified/`, not Git. Owl was notified of the source.
## 2026-10-29 — Android port static compatibility audit

- Applied the mod-any-game source-of-truth and journal workflow within this
  research task; reused the installed APK and existing recon instead of
  installing a loader or changing the game. Route remains compiled data/GSC.
- Android is the acceptance target. Binary identities, loader/IO symbols,
  the server println VM mismatch candidate and profile/config write paths
  are documented in `research/android-port.md` and indexed in RECON §7.
- No mod launch, phone input, installation, dependency change or profile
  mutation occurred. Package compatibility and actual persistence remain
  runtime acceptance gates; the report specifies the next three experiments.

## 2026-10-29 — Saved Games frontend feasibility

- Route selected for the next vertical slice: Lua LUI frontend with the
  existing CoD.ListBox. Installed OAT cannot compile new T6 .menu assets;
  project-owned Lua rawfiles do build and extract byte-identically.
- PC script menu response and Android native player/menu/Lua handlers are
  documented separately in research/frontend-menu.md, indexed in RECON §9.
- Existing PC addon Lua and stock list bytecode are inspection witnesses,
  kept under ignored build/frontend alongside native disassemblies.
- No game launch, profile write, deployment or dependency installation.
  Next: isolated Android frontend list/input probe, then persistent index
  handoff, then stock/DLC5/custom map catalog and coexistence checks.

## 2026-10-29 — T6 / Plutonium GSC API consolidation

- Produced research/plutonium-gsc-api.md: build-specific function tables,
  CSC saved-dvar gates, archived-config route, official replacement/load order,
  stock-map boundaries and explicit unresolved experiments.
- Read-only probe config observation retained in
  research/evidence/gsc-api-pc-markers.txt. The claimed restart procedure in
  notes/STATUS.md conflicts with the probe v3 comment; restart round-trip is
  Unverified. Indexed in RECON §11. No new game test was run.
- Forum direct search met Cloudflare; queries, access gap, credibility and
  absence of archive/screenshot evidence are recorded in the API report.
- Remaining: phone restart probe, capacity/escaping sweep, interrupted-write
  durability tests. No installation, profile, dependencies or mod code changed.

## 2026-10-29 — recover native round evidence from superseded research

- Ported only the guest `setroundsplayed` store and bounded PC Moon callback
  attribution from `3c1d6c9` / `4ab42db`, preserving target identities, native
  offsets, script/log digests and exact log lines. Evidence:
  `research/engine-notes.md` §5 and `research/round-hook-attribution.md`, indexed
  in `research/RECON.md` §10. Current PC table evidence replaces the old
  unknown-handler statement; behavioral parity remains unconfirmed.
- `research/resume-sequence.md` remains the stock PC lifecycle authority; no
  obsolete cycle narrative, decompilation request or unproved resume claim was
  imported. No scripts, game/SDK roots or runtime profiles were modified.
- Verification: `git diff --check` and a four-document scope/link review. Open:
  counter semantics, Android/PC behavioral parity and the runtime installation
  and resume experiments already listed in `resume-sequence.md`.
## 2026-10-29 — BO3 compiled-mod internals

Selected route: existing OAT reader, then gsc-tool only if actual scripts can
be recovered; no native patch or tooling installation. Produced
`tools/probe_bo3_mods.py`, `research/bo3-mod-internals.md` and its retained JSON
evidence. OAT cannot create a factory for the requested T7 zones; no scripts
were extracted. `UEM/config.cfg:0x1144` assigns an empty `savedata` value;
T7Overcharged.ff is a PE DLL. These findings do not identify the Save & Quit
primitive. The report lists the next three experiments. No game launch,
profile write, dependency change, or deployment occurred.


## 2026-10-29 — API review correction: PC restart provenance

- Preserved both sides of MODLOG/RECON merge conflicts before this revision.
- Corrected research/plutonium-gsc-api.md and RECON §11: current config markers
  do not prove a restart. STATUS's dated v2 success account contradicts the v3
  source comment saying v2 left no trace. Neither attributes v3's marker to a
  logged separate process. Evidence: API report, Unverified section, and
  research/evidence/gsc-api-pc-markers.txt.
- Planned a fresh-nonce, separate writer/reader test with deployment hashes,
  process chronology, before/after config and an absent-key control. Next:
  isolated PC/Android restart test, capacity/escaping sweep, durability tests.
- No game launch, game/profile write, dependency change or mod-code change.

## 2026-10-29 — v1 save contract (forge, task 12542700)

Route: data/GSC schema plus standard-library offline protocol model; no native
patch, game launch or profile mutation. Owned document: research/save-format-v1.md.
Produced the unique schema, schema-driven reference codecs, fixed-bank dvar
lifecycle and test_roundtrip. Corrected the first transport test failure
(double hex command exceeded 1,022 bytes) with URL-safe base64 console tokens
and preflight command-budget rejection. Keep command framing in budget tests,
not only raw chunk length. Sources and unresolved getter/replay questions are
in the schema and owned report. Remaining: real codec/adapter, Android IO,
physical writeconfig interruption, pre-spawn integration and map adapters.

Verification: `timeout 600 tools/test_roundtrip` passed 15 tests;
`timeout 600 tools/build_mod.sh --compile-gsc` completed with zero OAT warnings
or errors and parsed/compiled both GSC scripts; `timeout 600
tools/test_build_mod.sh` passed its fail-closed guards. `git diff --check` clean.
These validate the offline contract and packaging only, not gameplay or Android.

## 2026-10-29 — save contract review iteration 2

- Empty weapon slots now use explicit JSON null; occupied records remain strict.
- Directory reads isolate holes, malformed entries and duplicates. Registration
  appends after the highwater bound; redundant counters tolerate interrupted
  publication and single-counter loss. Catalogue-assisted recovery remains
  read-only; loss of both bounds without a catalogue is explicitly unrecoverable.
- Evidence/contract: research/save-format-v1.md; regressions: tools/test_roundtrip.
  Directory scan is bounded at 4096 historical entries, not an engine capacity
  claim. No runtime state capture, deployment or game/profile mutation.
- Remaining: Android IO and execution, actual codec/adapter, physical config
  crash consistency, source TODOs and legal pre-spawn restore integration.

Verification: `timeout 600 tools/test_roundtrip` passed 19 tests;
`timeout 600 tools/build_mod.sh --compile-gsc` parsed/compiled both scripts with
zero OAT warnings/errors; `timeout 600 tools/test_build_mod.sh` passed.
`git diff --check` clean. These are offline/packaging checks only.

## 2026-10-29 — GSC storage core (forge, task 331ef24a)

Route: pure data/GSC library on the task-authorized predeclared archived-dvar
route; reuse existing engine evidence, no native patch or game/profile write.
Produced typed JSON/schema codec, script SHA-256/base64/hex, bounded bank plans,
strict reads, pending/committed promotion/discard, tombstones, repair and oldest
save eviction. The Python reference and sole schema remain unchanged.
Evidence: research/storage-core-gsc.md and research/evidence/storage-core-offline.txt.

Verification: 38 offline tests pass, including 10 actual-GSC-source differential
cases; six scripts parse/compile; OAT has zero warnings/errors; build guards
PASS. Corrected GSC path separators and offline function-definition detection
before this verification. No dependency install, deployment, game launch or
push. Open: actual T6/Android VM checks, restart/flush durability and capture/
restore integration. The owned report gives the next three runtime experiments.


# Android round gate probe

2026-10-29: scoped mission, data/GSC route. Observe startup flag and install a
chained synchronous initial_round_wait_func; hold 20 seconds, then set round 10.
No native changes. Phone config and existing probes backed up under ignored
artifacts/android-gate/backup before the planned solo test. Existing probes are
left intact. Only a new loose bytecode script is installed; remove it after test.
See research/round-gate-android.md for results and limitations.

Runtime result: two Android Town launches confirmed the callback hold, startup
flag reachability, round-10 HUD and actor health 1045. Second run measured
remaining budget 32, speed 1 and delay 2: round assignment alone is incomplete.
Probe removed, config restored with matching SHA-256. Fresh probe build passed
with zero OAT warnings/errors; git diff --check passed. Exact total budget,
actor movement and cross-map coverage remain open in the research report.

## 2026-10-29 — loose-script installer (forge, ae6e2c8a)

Route: compiled GSC copied from the existing build container, no native patch
and no mod slot. Own report: research/installer-packaging.md. Added a Python
installer with target-specific config/script paths, archive declarations from
the contract, pre-write snapshots, idempotence, verification, uninstall and a
standalone ZIP. Tests exercise filesystem lifecycles, not engine acceptance.
Real PC config was read and copied only; its original hash stayed unchanged.
Android phone application and gameplay acceptance remain open; next experiments
are in the owned report. No game launch, profile write or dependency changes.

## 2026-10-29 — inter-round state capture (forge, fb74dac5)

Route: GSC adapter over the existing storage core, no native patch, no game or
profile write. `mod/_savequit_capture.gsc` fills every schema field from live
state, validates through the codec and publishes with `_savequit_store::write`;
any required failure sets `level.sq_error` and writes no key. Doors and craftable
keys are runtime-discovered (no per-map table) and an unrepresentable one is
skipped individually and counted. Spawn speed and delay are first-class schema
fields because the Android Town probe showed that round assignment alone leaves
them at round 1. Own report: research/state-capture.md.

Iteration 2 fixed a fatal defect: the adapter measured vectors with `.size`,
which the T6 VM rejects with a script error (Scr_EvalSizeValue only accepts
strings and object refs), killing the round driver that calls capture
synchronously. Vectors are now indexed only, perk ids are de-duplicated, a
craftable key the codec cannot carry is skipped instead of failing, and an
out-of-range decimal is refused instead of silently wrapped.

Verification: `timeout 600 tools/test_roundtrip` -> 50 tests OK;
`timeout 600 tools/build_mod.sh --compile-gsc` -> six scripts parsed, zero OAT
warnings/errors. Offline only: no match was run, so capture, readback and the
behavioural spawn-scalar acceptance remain open.

## 2026-10-29 — runtime wiring and seam contract (forge, 36ccef6d)

Route: GSC only. `mod/main.gsc` is no longer inert: `init()` arms the hooks when
the installer marker is present and starts three loops (`between_round_over`,
`end_game`, 50 ms entry poll); `_savequit_main.gsc` holds every chainable body so
the offline harness executes them. One entry point per seam, per-map behaviour
only through `_savequit_adapters::register_adapter()`, and every seam degrades to
a no-op without the marker, without an intent, without a save or with an
unreadable payload. Own report: research/integration-seams.md.

Iteration 3 answered the review: the `trigger_radius_use` claim is now "nine
runtime spawn sites in the regenerated PC tree, six with
(origin, spawnflags, radius, height)", and the document states that the volume is
an anchor only — the press is read globally with `usebuttonpressed()` and the
radius that matters is `entry_radius()`. The evidence file is regenerated from
the current tree by `tools/collect_integration_evidence.sh` (digests, 81 tests,
13 scripts, current `mod.iwd`, real timestamp) and named in
`integration-seams.md` §8. The two `fail()` definitions (json returns
`undefined`, diag returns `0`) are documented as a hard include-graph invariant
and enforced by `test_gsc_json_and_diag_fail_are_never_in_one_script`. RECON
§19 replaces the old §15 text with the merged-tree counts, the requalified
stock-quit `end_game` finding (verified on PC, port unprobed) and the nine spawn
sites.

Verification: `timeout 600 tools/test_roundtrip` -> 81 tests OK;
`timeout 600 tools/build_mod.sh --compile-gsc` -> 13 scripts, zero warnings/errors;
`tools/test_build_mod.sh` PASS; `python3 tools/test_install_savequit.py` ->
22 tests OK. Offline only: no match run, so PC/Android runtime acceptance,
`exitlevel(0)` landing and the port's own quit path remain open.

## 2026-10-29 — panel iteration 2 (forge, 41237448)

Review of iteration 1 found the rendering and two runtime guards wrong: the
empty-list caption was created at alpha 0 and never shown, every element shared
`sort = 2`/`foreground = 1` including the backdrop, the columns sat at x ±350
outside the 640x480 HUD space (-320..320), long modded map keys crossed the
other columns, events queued in the same frame could reach a panel already
closed, and a held `use` confirmed on the first poll. The panel now: pins the
MAP/DATE columns to the safe-area edges (`horzalign` left + 40 / right - 40,
stock `_zm_timer.gsc:26-30`), keeps the footer above the bottom edge,
separates layers (backdrop 0, body 2, status 3; sort 2 is the chrono at
`_zm_timer.gsc:31`, `create_simple_hud` being sort 1 at `_zm_utility.gsc:329`),
truncates map keys to 16 characters, switches alpha for
empty strings, seeds the debounce with the buttons held at open and re-checks
`is_open` plus the session token before every event. Offline: 60 tests OK
(`panel::live`, open-state seeding, empty caption, 64-character key), plus
`tools/lib/hud_lint.py` which checks every engine call of `_savequit_hud.gsc`
against `research/evidence/{guest,pc}-builtins.json`. The iteration-1 input
citation was wrong for `actionslotone/threebuttonpressed` (absent from the PC
source dump) and is replaced by the table entries in both builds; the d-pad
semantics stay unverified. Compiled build: mod.iwd
1b2163cf5c7398261a3cf9168331d1de9ec676d53eba0c0f0b03cafdd86a573e. No game
launch, no write into the install, no dependency change.

The pilot's later arbitration (research/gsc-input-and-pause.md) annuls the
pause-menu proof: the menu is LUI, no script runs while the server frame is
paused, and no GSC hook exists on its Quit, so SPEC §3.5 moves both surfaces to
the in-world entry. Added the in-game proof path that needs neither the pause
menu nor the integration code: `tools/probe/panel.sh` assembles a probe from the
shipped library plus `tools/probe/panel/`, seeds two committed saves from the
schema's own fallbacks, opens the list at map start and the three-intent choice
at the next round boundary, and writes one logprint line per surface (no
PrintLine; cmdexec is not in either builtin table). The probe compiles; the
screenshots are the remaining step and need a host game session (this mission
has no display). Wiring it also showed that `_savequit_store::raw` reads with
`getdvar`, which is absent from the guest builtin table while `setdvar` is
present: the populated list on Android is blocked on that storage read path.

## 2026-10-29 — panel iteration 3 (forge, 41237448)

Review 2 verified the suite and the builds, then found the panel drawn inside
the stock HUD range. Checked against the local decompilation: persistent stock
elements sit from -3 to 21 (`_hud_util.gsc:490/545` backdrop -3, `506` bar -2,
`464/525` frame -1, `_zm_gametype.gsc:950` fade 0, `_zm_utility.gsc:329` and
`_zm_gametype.gsc:733/1162` sort 1, `_zm_timer.gsc:31` and
`_zm_laststand.gsc:1256` sort 2, `_zm_sidequests.gsc:711` sort 20), the game-over
background is 100 (`_zm.gsc:4784`) and the match-start banner 1001
(`_hostmigration.gsc:232/239`, `_hud_message.gsc:1229`). The panel now uses
1002/1003/1004, so the backdrop covers the chrono, team icons and get-up bar and
nothing shares a sort with a stock element; the map-start choice clears the 1001
banner it can coincide with. `hud_lint` asserts the backdrop is above 1001
instead of equal to 0.

The probe used to write into the real store without looking: `store::write`
reuses a same-map slot and evicts the oldest save on a full pool
(`_savequit_store.gsc:181-198`). It now refuses to seed when any slot is engaged
(non-empty identity, committed marker, pending wrapper) and otherwise snapshots
the 19 keys of the 16 slots as exact dvar strings and restores them at the end.
The "leaves no state behind" claim is gone: the README requires a disposable
profile and says an interrupted run leaves two fabricated rows.

A death exit left the panel open and never ran `on_close`, so the integration's
frozen controls and in-world trigger stayed captured. `panel_loop` now reads
`was_open` and `sq_panel_back` before `release()` and calls the callback when the
session token still matches; the predicate is `panel::restore_back`, executed by
the offline harness. The integration contract now also states that the panel does
not consume input: the caller freezes controls at open and restores them in
`on_close`, including on death, and E3 must show polling still works while frozen.

Corrected citations: `create_simple_hud` is `sort = 1` (`_zm_utility.gsc:329`),
sort 2 is the chrono (`_zm_timer.gsc:31`), and `_hud_util.gsc:490/545` is the
backdrop (-3), `506` the bar (-2), `464/525` the frame (-1). The probe README now
labels its 1/3/F/G mapping as expected PC defaults to confirm during the run.

Offline: `Ran 62 tests, OK`; `mod.iwd
4a634f1e050dfc18e78cd8fad83b3be7c1265b47e828d0914b6a0ceadd7027ff`;
`test_build_mod.sh` PASS; probe IWD
43a3c0f953ac29cbd3ca3ca80e47430bac1192a5e1b8e9e4bdb104f5235eb79d. No game
launch, no write into the install, no dependency change. In-game screenshots
remain absent (no display in this mission): PC then Android runtime proof is
still the acceptance gate.

## 2026-10-30 — integration review iteration 4 (forge, 36ccef6d)

Merged main first, preserving the panel, installer and SPEC contributions alongside
integration wiring. Applied the review mechanically: entry opening requires provider
success, an open entry cannot reopen, confirmation retains the consumed press until
release, and rearming closes the provider. Listing now checks marker version/schema
and metadata map/generation before exposing a row. Cached empty map keys can recover;
pending is published only after a successful write; ready means allocation only.
Updated the provider/degradation documentation and classified `_zm.gsc:5423` as a
PC server player-cap guard, not a solo game-over path. Historical iteration-3
evidence was generated at 2026-10-29T22:37:15Z; the current evidence carries its
own fresh timestamp.

Verification: all six requested regression cases fail on the pre-fix entry/listing
sources; the corrected tree passes `timeout 600 tools/test_roundtrip` (109 tests),
`timeout 600 tools/build_mod.sh --compile-gsc` (17 scripts, zero warnings/errors),
`timeout 600 tools/test_build_mod.sh` (PASS), and
`timeout 600 python3 tools/test_install_savequit.py` (22 tests).
Evidence: `research/evidence/integration-seams-offline.txt`, regenerated with
`tools/collect_integration_evidence.sh`. No game launch, install/profile write or
push. Runtime acceptance remains open on PC and Android, including persistence,
entry/provider interaction, stock quit and final-death lifecycle behaviour.

## 2026-10-30 — integration review iteration 5 (forge, 36ccef6d)

Applied the pilot's two prescribed corrections without changing the validated
panel lifecycle, listing filters or death/quit discrimination. `set_intent` now
checks the passed gate before changing intent/disabled/late: a refused late choice
leaves the accepted intent active, boundaries writable and game-over destruction
operational. `late` remains a compatibility status initialized to zero.

Restore now requires mutation-free validation and an independent world snapshot
from `capture("pre_restore")` before invoking the adapter. A failed application
restores that snapshot once and reports rollback success as a failed resume. A
failed rollback reports both adapter messages, latches `restore_failed`, disables
lifecycle seams, closes/disarms the entry and refuses restore/rearm retries for
this level. This residual failure is explicitly unrecoverable, not a claim of
atomic recovery for arbitrary broken adapters. The public contract is documented
in `mod/README.md` and `research/integration-seams.md` §4.2.

The offline harness now models a mutable restore world separately from its engine
capture fixture. Regression checks cover mutation-before-failure followed by
world restoration, missing validation/snapshot without a restore call, double
failure with both diagnostics and no retry/rearm, and late intent followed by a
successful boundary and game-over deletion. The three primary regression tests
fail against the two original HEAD sources (five failing assertions/subtests),
then pass with the fixes.

Verification: `timeout 600 tools/test_roundtrip` (113 tests, OK),
`timeout 600 tools/build_mod.sh --compile-gsc` (17 scripts, zero warnings/errors,
exit 0; no Bad system call/159 on this host), `timeout 600 tools/test_build_mod.sh`
(PASS), `timeout 600 python3 tools/test_install_savequit.py` (22 tests, OK).
Evidence regenerated at `research/evidence/integration-seams-offline.txt` with
`tools/collect_integration_evidence.sh`; `git diff --check` passes.
No game launch, game/profile write, dependency installation or push. PC x86 and
Android aarch64 runtime/restart acceptance remain open; source translation and
compilation do not establish VM or in-game atomic recovery.

## 2026-10-30 — Integration iteration 6: abort on failed rollback

Applied review 4e2c1a08 option B without changing the validated intent, panel,
listing or lifecycle discrimination paths. A double restore failure now records
both adapter errors and an explicit exit/held-gate diagnostic, calls engine
exitlevel(0) directly (bypassing the optional adapter exit hook), then yields in
a non-returning loop until level teardown. The synchronous map-start callback
cannot release the round driver into a partially restored world, even if the
exit call returns before teardown.

The source harness models a yielding call as suspended, while its exitlevel mock
deliberately returns. Tests cover successful rollback with the initial world
restored before the chained gate returns, failed rollback with a changed world
but no gate return or subsequent boundary, direct exit despite an adapter exit
override, and existing late-intent/game-over non-regression. Replacing only the
adapter source with the original HEAD makes the two double-failure regressions
fail; restoring the fix passes the complete suite.

Verification: timeout 600 tools/test_roundtrip (115 tests, OK);
timeout 600 tools/build_mod.sh --compile-gsc (17 scripts, 0 warnings, 0 errors,
exit 0; no Bad system call/159 on this host); timeout 600 tools/test_build_mod.sh
(PASS); timeout 600 python3 tools/test_install_savequit.py (22 tests, OK).
Evidence: research/integration-seams.md section 4.2,
research/RECON.md section 19 and regenerated
research/evidence/integration-seams-offline.txt. git diff --check passes.
No game launch, game/profile write, dependency install or push.
Open: PC x86 and Android aarch64 runtime acceptance of exit/teardown remains
unverified; the held gate and returning exit are tested at source level only.


## 2026-10-30 — panel HUD budget, boundary close and scroll probe

Task 3f6543c7. Kept the data/GSC route; no native changes or binary analysis.
The acquired Android engine evidence in research/panel-hud-static-audit.md
establishes 31 copied HUD elements per category/client, shared with stock/global
HUD. Reduced the panel to 5 fixed list elements plus min(rows,7), at most 12;
choice uses 3 fixed elements plus actual rows, at most 6. Each save row is one
composed map/round/UTC timestamp/committed-status text. Combined status/footer
texts preserve errors, prompts and scrolling; no invisible row cells are
allocated, including after a stale selection shrinks the index.

A list-only between_round_over watcher closes its owned session, invalidates
its token and calls on_close after release. Choice is explicitly excluded.
Offline tests execute the real renderer allocation/draw/close/boundary code
with HUD mocks; VM loops are excluded, with static guards for their wiring.
They cover exact budgets, destruction, stale-error resizing, scroll text and
both event orders for boundary versus confirm/back, plus choice survival.

The rendering probe now seeds eight distinct committed map/slot rows from the
single schema, retaining engaged-store refusal, exact snapshot and restoration.
A failed seed also restores before returning. Its README specifies seven DOWN
taps and the expected 2-8 / 8 capture. The PC deployment default now uses elo,
with disposable-profile overrides still required for an authorized real run.

Verification (all exit 0): timeout 600 tools/test_roundtrip (121 tests, OK);
timeout 600 tools/build_mod.sh --compile-gsc (17 scripts, zero warnings/errors;
no Bad system call or 159 on this host); timeout 600 tools/test_build_mod.sh
(PASS); timeout 600 python3 tools/test_install_savequit.py (22 tests, OK);
timeout 600 tools/probe/panel.sh --build-only (18 scripts, no deployment);
git diff --check. Full outputs: research/evidence/panel-budget-offline.txt.
Audit and mod/probe READMEs updated. No game/profile writes, game launch,
dependency installation or push.

Open: PC x86 then Android aarch64 rendering/input/lifecycle acceptance, same-tick
VM event ordering and actual stock category occupancy N. The 12-element budget
leaves 19 slots but is not proof that N+12 fits. Next authorized experiments:
(1) PC initial/scrolled/choice captures and physical input mapping;
(2) controlled boundary/confirm/back/death/replacement/disconnect with callbacks
and control restoration observed; (3) Android repetition with stock/global pool
occupancy and order recorded. Offline tests do not close runtime acceptance.

## 2026-10-30 — restore by replay on Android TranZit (forge, 0c979825)

Route: pure GSC, no native patch, no stock script replacement. Added the
plan/apply replay (`_savequit_restore.gsc`), the chained initial-round hold
(`_savequit_resume.gsc`), the one-round save hook on
`level.zombie_round_change_custom` (`_savequit_boundary.gsc`), the shared
entity identity module and the adapter dispatcher; schema gained `debris` and
`melee`. Own report: research/restore-replay.md.

Runtime proof on T6Requiem 2.1.0-beta / SM-F971B / TranZit: a synthetic round-10
save was written through the real storage core, the app was restarted, and the
resume replayed round 10 with 5400 points, the AK74u at 20/120, the Bowie knife,
Juggernaut, the saved door, position, speed 72 and delay 1.2605. Spawn behaviour
was verified, not just the HUD: zombie health 1045 at round 10, 10 actors nine
seconds after release, max one-second displacement-squared 1404.59. Evidence:
research/evidence/restore-android/.

Two defects found in game and fixed: `takeallweapons()` dropped the melee weapon
(now captured and restored, map-init fallback), and plain array arguments are
not shared on the port (schema/store builders now carry a struct; the offline
runner copies array parameters so it fails locally).

Verification: `timeout 600 tools/test_roundtrip` 59 tests OK;
`timeout 600 tools/build_mod.sh --compile-gsc` zero warnings/errors;
`timeout 600 tools/test_build_mod.sh` PASS; `git diff --check` clean. The probe
scripts were removed from the phone after the run. Open: the save hook's runtime
ordering, a naturally completed round, other maps, PC parity, and the phone's
config backup restore (probe declarations + save still in `config_zm.cfg`).

## 2026-10-30 — restore branch merge reconciliation

Preserved the integration entry and transactional apply_restore contract, along
with the standalone replay libraries and their historical Android proof. The
field-level provider is now replay_adapter(map), distinct from the lifecycle
registry. No production replay provider is registered; missing adapters refuse.
The merged harness covers both panel and replay operations, copies array
arguments and preserves float32 conversion and the suspended terminal gate.
This exposed two existing by-value array bugs: input bindings now build through
a struct; index sort returns its reordered array. Runtime claims remain limited
to the original standalone proof; see research/restore-replay.md merge status.

Merge verification: timeout 600 tools/test_roundtrip (124 tests, OK),
timeout 600 tools/build_mod.sh --compile-gsc (exit 0),
timeout 600 tools/test_build_mod.sh (PASS), timeout 600 python3
 tools/test_install_savequit.py (22 tests, OK), git diff --check (clean).
No game launch, profile write, dependency installation or push.


## 2026-10-30 — TranZit transactional lifecycle bridge

Route: existing data/GSC lifecycle adapter, no native changes or game writes.
Registered `_savequit_transit` from the installed entry. Retained strict
pre-mutation refusal for nonempty power/craftables per pilot arbitration.
Independent snapshot rollback covers reversible apply; world replay starts an
irreversible phase whose failure exits and holds the synchronous gate. Detailed
source-level evidence and next three runtime experiments are in
`research/restore-replay.md`. The historical Android standalone proof does not
accept this entry pipeline. No runtime launch or profile write in this step.

Verification: tools/test_roundtrip (129 tests OK), build_mod.sh --compile-gsc
(exit 0), test_build_mod.sh (PASS), test_install_savequit.py (22 tests OK),
git diff --check (clean), each test/build bounded with timeout 600. Additional
stock-mapents safety tests: 4 OK. Runtime evidence remains unchanged.

## 2026-10-30 — Review: map-owned power and conforming world state

Replaced the global boolean power contract with an opaque model/version/data
envelope in the existing schema field. TranZit alone captures unbuilt, built_off
and built_on; the core has no power semantics. Already conforming power needs
no mutation. Known differing states still refuse before mutation: construction
and stock switch replay remain unproven, never replaced with a flag write.
Nonempty craftables still refuse, including a saved powerswitch. Foreign power
models/versions skip visibly, retain their opaque payload across publication
and never change the live switch. Already-open doors are conforming results,
not skipped failures. Errors take precedence over persistent panel warnings.

Evidence and limits: research/restore-replay.md, review correction section;
GSCRestoreTests and PanelTests execute the changed GSC through the offline shim.
Tests cover three distinct captures/conforming restores, refusal without default
activation, malformed envelopes, transition capture refusal, foreign payload
publication and panel warning, and an already-open-door transaction. Existing
reversible rollback and irreversible failure/held-gate tests remain green.

Fresh verification: timeout 600 tools/test_roundtrip (136 tests, OK);
timeout 600 tools/build_mod.sh --compile-gsc (exit 0, OAT: 0 warnings/0 errors,
all shipped GSC parsed with gsc-tool 1.6.2.364);
timeout 600 tools/test_build_mod.sh (PASS);
timeout 600 python3 tools/test_install_savequit.py (22 tests, OK);
git diff --check (clean).
No game launch, game/profile write, dependency install or push. Runtime PC and
Android acceptance and actual power/craftable reconstruction remain open.

## 2026-10-30 — Iteration 4: nonfatal planning skips and bounded power fallback

Applied the pilot's replacement contract in the TranZit lifecycle adapter.
Built_off loads with an explicit craft-not-replayable warning and never switches
live power in either direction. Built_on requires live power already on;
otherwise validation refuses before player/world mutation with a panel error.
Unknown power models retain the existing opaque skip/publication behaviour.
The powerswitch ledger entry is power-owned, not a generic craftable failure.
Other craftables and unresolved door/debris identities are individually named
in the panel warning. Already-open doors remain conforming without an error.

Planning skips no longer fail validation or post-apply readback. New skips
during attempted debris replay still fail terminally; the existing irreversible
exit/held-gate/no-retry test remains active. Reversible failure still restores
the independent snapshot. No core map branch or schema change was added.

Evidence: research/restore-replay.md (updated contract and limits);
tools/lib/gsc_storage_tests.py transaction tests execute actual GSC. The shim
exposes live power_on separately from preserved skipped payloads, so tests catch
default activation or unintended shutdown. It only publishes after successful
map_start, preserving refusal diagnostics for inspection.

Verification: tools/test_roundtrip (138 tests, OK);
tools/build_mod.sh --compile-gsc (exit 0; GSC Tool 1.6.2.364 parses shipped
scripts; OAT completes); tools/test_build_mod.sh (PASS);
python3 tools/test_install_savequit.py (22 tests, OK); git diff --check clean.
No game launch, game/profile write, dependency install or push.
Open: real switch/buildable replay and PC/Android transactional runtime acceptance.

## 2026-10-30 — Split the offline GSC test harness

- Review iteration 3 rejected the branch on one blocking point: the single test
  module `tools/lib/gsc_storage_tests.py` had grown to 1285 lines, past the
  1000-line ceiling. The next two fixes added more cases to it instead of
  splitting it.
- Split by concern with no behaviour change: `gsc_testkit.py` (161 lines, the
  node subprocess runner plus the `state`/`tokens`/`world`/`restore_*` fixtures),
  `gsc_storage_tests.py` (677 lines, `GSCStorageTests`) and
  `gsc_restore_tests.py` (470 lines, `GSCRestoreTests` and `GSCCaptureTests`).
  `tools/test_roundtrip` imports each class from its own module; the evidence
  collector now digests the three files.
- Evidence: the same 138 tests run through the same shim
  (`tools/lib/gsc_offline.js`); no GSC source, contract or fixture changed.
- Verification: `timeout 600 tools/test_roundtrip` -> Ran 138 tests, OK;
  `git diff --check` clean. No game launch, game/profile write or push.

## 2026-11-01 — Restart-stable publication clock

Route: existing data/GSC pool only, with an optional `order` counter in `_gen`.
The writer scans committed and pending markers and publishes max+1. Purge and
listing use this order before the legacy uptime timestamp. No payload/schema
change, new dvar declaration, install change or native modification.

Evidence: `research/restart-stable-clock.md`; actual-GSC regressions in
`tools/lib/clock_tests.py` cover process uptime reset, 32 post-restart writes
against 16 slots, legacy v1 migration, rebuild, pending order and overflow.
The restart regression fails against baseline store/index in a disposable copy.
Verification: `timeout 600 tools/test_roundtrip` -> 153 tests OK;
`timeout 600 tools/build_mod.sh --compile-gsc` -> exit 0;
`timeout 600 tools/test_build_mod.sh` -> PASS; `git diff --check` clean.
Open: PC/Android in-game acceptance and engine flush durability. No game launch,
game/profile write, dependency installation or push.
## 2026-11-01 — TranZit power replay

Route: stock data/GSC primitives only, in the TranZit adapter. Verified static
PC source exposes pickup → placement callback → player_build, then the stock
power trigger. Implemented bounded prerequisite/readback checks and irreversible
failure handling; no stock power/build flags are assigned. Fresh built_off
builds without activating; built_on builds then activates; saved off can switch
an already-on world off. Power precedes dependent world replay.

Evidence: research/transit-power-replay.md and
research/evidence/transit-power-replay/before-after.json. The baseline refuses
the exact synthetic built_on transaction that the revised adapter completes.
Harness covers publication and a second fresh-world off resume, missing primitive,
craft failure and switch timeout. Stock primitives are shims, not runtime proof.
Open: the three PC/Android runtime experiments in the evidence document; no
runtime deployment or game/profile changes in this mission.

Verification: `timeout 600 tools/test_roundtrip` -> 153 tests, OK;
`timeout 600 tools/build_mod.sh --compile-gsc` -> exit 0, all scripts parsed
and compiled, OAT package produced; `timeout 600 tools/test_build_mod.sh` ->
PASS; `git diff --check` clean. The before/after trace was generated by running
both baseline and revised GSC against the same explicit synthetic world.

## 2026-11-01 — TranZit listener ordering correction

The independent buildable stub is not a switch listener readiness marker.
Preflight now observes the stock hand-to-lever link before crafting; the stock
straight-line path from that link to wait_for_buildable is documented in
research/transit-power-replay.md (PC x86 symbols and dual-target builtin
addresses). The offline shim now loses notifications sent before listener
registration. Added delayed-listener, no-mutation timeout and manual-on after
built_off cases. No game/profile writes. PC runtime and Android acceptance
remain open under the three experiments in that evidence document.

Iteration 2 verification: 155 tests OK; removing the preflight fix produced
two failing regression tests. GSC compile and packaging checks exit 0;
`git diff --check` clean. Synthetic trace:
research/evidence/transit-power-replay/listener-order.json.

## 2026-11-01 — Quick Revive counter investigation

Selected route: read stock GSC before changing the schema. Re-extracted 209
PC scripts, zero errors. Found current player.lives plus level.solo_lives_given
grant quota and stock machine expiry side effects. A player-only restoration
would be incomplete. Delivered a bounded read-only logprint/diagnostic-ring
probe, no flags or production save fields changed. Evidence and exact build
commands: research/quick-revive-counter.md; export/digest inventory under
research/evidence/quick-revive/. Hole remains open; next three experiments
are PC counter lifecycle, PC save/restart control, then Android parity.
No dependencies installed, game/profile written or game launched.

Verification: `timeout 600 tools/test_roundtrip` -> 155 tests, OK;
full mod + observer `tools/build_mod.sh --compile-gsc` -> exit 0;
`unzip -t build/quick-revive-lab/mod.iwd` -> no errors. These checks do not
prove runtime counters or close the replay hole.
## 2026-11-01 — Mule Kick format v2 (forge)

Data/GSC route: extend the existing nullable weapon array to three slots;
retain exact v1 fingerprint validation and append one null slot only after
validating a legacy two-slot array. No native changes or map rules needed.
Evidence: `research/mule-kick-v2.md`, frozen v1 fixture and full offline/build
logs under `research/evidence/mule-kick-v2/`. All 153 offline tests and compiled
GSC build passed. No game/prefix files touched. PC and Android live acceptance
remains open; the report lists the next three experiments.

## 2026-11-01 — Quick Revive review iteration 2

Corrected research/quick-revive-counter.md: the Android round-gate witness
installs loose bytecode, not an IWD or the full runtime. Added an explicitly
observer-only two-script build/deployment recipe, prior-file/absence backups,
players backup, match/port log collection and exact script restoration/removal.
The exact observer combination remains runtime-unverified. Android save/restart
experiments are explicitly blocked on a separately verified full-runtime
installation and cleanup manifest. Redeploying a package is no longer claimed
to remove loose probes. The Quick Revive replay hole remains OPEN.

Verification: timeout 600 tools/test_roundtrip (158 tests, OK); documented
observer-only compiled build (0 warnings/errors); unzip -t (two scripts, OK);
git diff --check clean. No dependencies installed, device deployment, game
launch or game/profile writes. Next experiments remain PC lifecycle, PC
save/restart control, then Android observer/full-runtime parity as gated above.

## 2026-11-01 — Android call surface: `get_players` (forge)

The entry module called `get_players()`, a stock *script* helper
(`patch_zm/maps/mp/_utility.gsc:1574`), not a builtin: it has no row in either
builtin table, so the guest cannot resolve it from a mod script and `arm()`
never completes on the phone (PC ships the helper, which hid it). Replaced with
`getplayers()` (builtin 0x2ae, guest 0x1ed8210 / PC 0xd42d90), the call the stock
helper itself makes; the mod already used it in `_savequit_resume` and
`_savequit_transit`.

Added the generic guard `tools/test_mod_builtins.py`: every bare global call
resolves through the file's include closure, the guest conventional table or the
guest Plutonium extension table, otherwise it must be an explicitly reasoned
exception; qualified references and method names are checked too. 1,565 call
sites over 23 scripts resolve; 10 stock references verified against the
extracted tree; exceptions are only `isdefined` and `getdvar`, both VM
operations. The guard also showed that `cmdexec` is a guest extension row, not a
PC-only name, so it was not allowlisted.

Evidence and limits: `research/android-call-surface.md`. Verification:
`tools/test_mod_builtins.py` 13 tests OK (with and without the stock tree);
`timeout 600 tools/test_roundtrip` 165 tests OK;
`tools/build_mod.sh --compile-gsc` -> "Finished with 0 warnings, 0 errors",
23 scripts, and the shipped `_savequit_entry.gsc` disassembles to
`OP_ScriptFunctionCall "" getplayers 0 2`. No game, prefix or device touched.
Android runtime arming and the panel remain unverified.

## 2026-11-01 — Restart clock review iteration 2

Resolved the main merge conflict by retaining both journals before code changes.
Empty identities now exclude orphan marker bytes from next_order and initialize
an empty marker when reused. Occupied corrupt markers still refuse before any
write; explicit existing rebuild/prune can bury them before a new publication.
Python reference aligned. Evidence: research/restart-stable-clock.md and actual
GSC cases in tools/lib/clock_tests.py (unrelated empty slot, selected empty slot,
occupied corruption with no writes and explicit repair). Both empty-slot cases
failed before the fix, then passed. Existing restart/capacity ordering tests pass.

Verification: timeout 600 tools/test_roundtrip (163 tests OK, 72.852 seconds);
timeout 600 tools/build_mod.sh --compile-gsc (exit 0, zero OAT warnings/errors);
timeout 600 tools/test_build_mod.sh (PASS);
timeout 600 python3 tools/test_install_savequit.py (22 tests OK);
git diff --check clean. No dependency install, game/profile write or launch.
Open: PC and Android runtime acceptance and physical flush durability.

## 2026-11-01 — Android call surface, review iteration 2 (forge)

The qualified-reference branch of the guard was only as strong as the extracted
stock tree, and `artifacts/` is gitignored: in a fresh worktree the ten stock
`path::function` references produced notes nobody asserted, so a typo in
`_savequit_restore.gsc` would have stayed green. Fixed fail-closed: the ten pairs
are now declared in the versioned `tools/lib/mod_stock_refs.tsv`; an undeclared
stock reference fails, a declared row no call uses fails, and when the extracted
tree is present (`--stock-source`, or the default path) every declared pair is
re-checked against it. Iteration 1's claim of "verified against the extracted
tree" was only true in the run that passed the tree explicitly.

The guard is now part of `tools/collect_integration_evidence.sh`, so the standard
offline gate runs it next to `tools/test_roundtrip`. Analysis moved to
`tools/lib/mod_builtins.py`; the test file keeps the suite and the CLI.

Player lookup deduplicated: `mod/_savequit_players.gsc` owns `sq_players()` /
`sq_first_player()` over `getplayers()`; the entry, the resume hook and the
transit adapter `#include` it. The entry's `first_player()` copy is gone (the
first attempt, delegating to `_savequit_resume`, broke the offline harness,
which never loads that engine-only module).

Documentation corrected in `research/android-call-surface.md`: the
`Scr_GetFunction` address comes from `research/engine-notes.md:333` and
`research/evidence/guest-symbols.txt:22` (RECON §1.2 quotes the message only);
the stock `getplayers()` call sites are `_zm.gsc:3364` and `_zm.gsc:3462`
(`:176` is a `get_players().size` site); the exception rows cite the shipped
bytecode (`OP_IsDefined` / `OP_GetDvar` in `_savequit_store.gsc.raw()`); §5 now
records that the guard reads the **server** resolver only, so a client-only name
(`client_functions`, 250 rows; `client_project_functions`, 91) would not be
caught, and that a typo in both a call site and the declaration would pass
without the tree.

Verification: `tools/test_mod_builtins.py` 20 tests OK (default worktree, tree
absent, ten unverified pairs printed; and with
`--stock-source /home/elo/github/t6-zm-savequit/artifacts/pc-round-source-recovered/source`,
all ten re-verified); `timeout 600 tools/test_roundtrip` 170 tests OK;
`tools/build_mod.sh --compile-gsc` -> "Finished with 0 warnings, 0 errors",
24 scripts; `tools/test_build_mod.sh` PASS; `git diff --check` clean. Shipped
bytecode: `_savequit_entry.gsc` calls `sq_first_player` bare,
`_savequit_players.gsc` calls `getplayers`, and no `get_players` remains. No
game, prefix or device touched; Android runtime arming and the panel remain
unverified.

## 2026-11-01 — HUD provider: the panel is wired to the intent gate

`integration::panel(1)` returned 0 because no provider was ever registered. Added
`mod/_savequit_provider.gsc`, registered from `_savequit_main::arm()`. The
provider implements `panel(open)`, builds the three map-start intents from the
committed save and opens them from `sq_map_start_hold()` **before**
`integration::map_start()` passes the gate, so the selection's `set_intent()`
still applies. It holds the callback until the HUD closes (selection, back,
death) or 90 s elapse; a timeout keeps intent `none` and writes nothing.

Panel content: header `MAP - ROUND N`, two-line choice labels, and a loadout
summary (weapons with clip/reserve and UP, equipment when it fits, perk icons).
Perk materials are the `_zombies` shaders precached by `_zm_perks.gsc`; an
unknown id keeps its name as text. `_savequit_panel` gained an optional header,
`_savequit_hud` gained `set_header`/`show_inventory`; layouts stay on layers
1002-1004 and all text is English. No PrintLine. The mid-round entry now opens
the read-only consultation list through the same provider.

Evidence: research/hud-provider.md, evidence/hud-provider/{perk-materials,offline}.txt.
`timeout 600 tools/test_roundtrip` -> 186 tests OK; provider cases 16/16;
`tools/build_mod.sh --compile-gsc` -> 24 scripts, 0 warnings/errors, mod.iwd
0c8b8838…1859; `tools/test_build_mod.sh` PASS; installer 22 tests OK.
Open: no runtime frame. The Android lab is folded (`hinge_angle 0.00`); its
internal display reports ON but screencaps black, and the game renders there, so
no phone frame is possible without unfolding it. PC has a live session but the
mission is unattended and drive input would take over the user's keyboard/mouse.
Still unproven: panel under the held intro callback, input during the hold,
material rendering. The entry's Save & Quit confirmation is still unbound. No
game launch, game/profile write or push.

## 2026-11-01 — HUD provider, review iteration 2

Resolved the merge with `main` first by keeping both journals and both module
rows (no blob-level ours/theirs). Then answered all six review points.

Player lookup: the provider called the stock script helper `get_players()`, which
the Android guest does not register. It now uses the shared
`_savequit_players::sq_first_player()` (the module main introduced), so
`_savequit_players.gsc` is the only file calling the builtin `getplayers()`. The
offline mock keeps only `getplayers`, so a stray `get_players` fails there too,
and `hud_lint` gained three fail-closed checks: the provider's engine surface is
exactly `{getsubstr, spawnstruct, toupper}`, `_savequit_players` is exactly
`{getplayers}`, and no mod script may call the stock helper (with a negative
control proving the detector fires).

Real paths tested: `provider_tests` now drives `main::sq_map_start_hold` with a
spy on `level.sq_previous_round_wait`, asserting previous -> question -> gate
order through the trace, and runs the real `hud::panel_loop` with `isalive`
false so its death tail (`restore_back` -> `close` -> `choice_dismissed`) really
executes. The harness no longer strips `panel_loop` for that; `self` is bound and
`endon` is translated as a no-op method.

Perk content is one table: `perk_table()` holds id, label, material and the maps
whose fastfile holds that material. Every label is the localized string the stock
machine prints (`_zm_perks.gsc::reset_vending_hint_string`, `:1602-1640`, plus
`_zm_perk_electric_cherry.gsc:14`), read from `en_patch_zm.str` /
`en_zm_prison.str` — file:line per row, reproduced in the evidence. Materials are
drawn only on maps that list them (TranZit has no Mule Kick and no Deadshot
icon), and everything else keeps its text label. `specialty_zomblood` and
`specialty_flakjacket` have no proven label and fall back to the id text instead
of the invented names used before. Modded maps get text for every perk.

`shorten()` now cuts on a word boundary and the old test that enshrined a
mid-word cut was replaced by two: a multi-word key that must end on a boundary
and a single 60-char token that is cut at the limit. That needed the
`getsubstr` semantics settled: `t6zm.exe 0x840150` (`Scr_GetSubStr`) loops while
`start < arg2` and defaults `arg2` to `0x7fffffff`, so the third argument is an
exclusive end index. `make_icon` sets `hidewheninmenu = 0`; the README sentence
claiming the provider owns the only `wait` in the mod was false (the HUD poll and
the restore replay wait too) and is corrected here and in the research note.

Evidence: `research/hud-provider.md`, `evidence/hud-provider/{offline,perk-materials}.txt`,
both regenerated by `tools/collect_{hud_provider,perk}_evidence.sh` with content
digests. `timeout 600 tools/test_roundtrip` -> 195 tests OK;
`tools/build_mod.sh --compile-gsc` -> 24 scripts, "Finished with 0 warnings, 0
errors"; `tools/test_build_mod.sh` PASS; installer 22 tests OK.

Runtime acceptance is NOT claimed. Review iteration 2 asks for a PC frame of the
map-start panel, the RESUME selection and the re-read save; this mission is
unattended, so driving the game would take over the user's mouse and keyboard,
and the phone lab is folded (internal panel off, screencap black). The exact PC
procedure and the artifacts it must produce are written in
`research/hud-provider.md` §"Runtime acceptance: not claimed". No game launch,
no game/profile write, no device, no push.

## 2026-11-01 — HUD provider, review iteration 3

Five points, all answered in code and tests.

1. Perk text moved off the 40-unit icon step. `show_inventory()` now splits the
   perk list once: icons keep a centred row, labels without a proven material go
   to a dedicated 2 x 4 grid (y 138/154, fontscale 0.9, 150-unit columns). The
   fallback layout moves the icon row to y 112 with 28-unit icons and caps the
   weapon block at two lines, because the band between the choice rows and the
   footer is 66..163 at the declared line height. The label budget is one
   constant, `provider::perk_text_max()` (14 characters), applied through the
   existing word-boundary `shorten()`. The cost is explicit and in
   `notes/BACKLOG.md`: a fallback label owns the third weapon line, so the third
   weapon is not shown in that layout.
2. `p.surface` and `p.waiting` deleted; the provider state is `open` + `player`.
3. `provider_panel(0)` returns `_savequit_hud::close()`'s own result, so a panel
   already destroyed by death or the boundary watcher reports 0.
4. `provider::release_entry()` clears `rt.entry_open` in every provider close
   path. Before, the entry opened the list, the provider closed it (selection,
   back, death, boundary) and `entry::poll()` refused to reopen for the rest of
   the round because its latch survived. Driven through the real
   `entry::arm()` / `entry::poll()` in the offline harness.
5. New offline op `confirm`: it calls `_savequit_hud::handle(player, 'confirm')`,
   the same call the poll loop makes, and asserts the default RESUME intent. A
   `down` op covers one navigation step, and `hudclose` covers point 3.

The harness now exposes `elements` (x, y, fontscale, shader size) in every
provider step and models `getsubstr`-free placement checks against the declared
glyph advance (8 units at fontscale 1) and line height (15 units), both written
in `research/hud-provider.md` §"Text fallback block". Tests:
`test_eight_text_perks_stay_inside_the_declared_budget`,
`test_perk_text_fallback_leaves_the_icon_step`,
`test_text_fallback_owns_the_third_weapon_line`,
`test_close_reports_what_the_hud_did`, `test_confirm_*`,
`test_provider_close_releases_the_entry_latch`.

Evidence: `timeout 600 tools/test_roundtrip` -> 210 tests OK;
`tools/build_mod.sh --compile-gsc` -> 24 scripts, 0 warnings, 0 errors;
`tools/test_build_mod.sh` PASS; installer 22 tests OK. Provider evidence
regenerated in `research/evidence/hud-provider/offline.txt`.

Runtime acceptance stays deferred as the review allowed: no game launch, no
device, no game/profile write, no push. The PC procedure and the artifacts it
must produce remain in `research/hud-provider.md`.

## 2026-11-01: door replay investigation

Read the recovered PC stock door and hackable-door source and corresponding raw
artifacts. The stock code disables the trigger and changes flags before invoking
the separate model/pathing activation; the current offline mock models only the
door flag. The reported Android symptom shows that the flag is insufficient as
physical evidence. See `research/restore-replay.md`, Door replay investigation,
for source locations, digests, limits and three next experiments. No GSC change,
game launch, device test or game/profile write was made. A fail-loud replacement
still needs observable engine outcomes and bus-stop model data.

## 2026-11-01: door replay implementation

Replaced the stock door-open call with an ordered trigger, flag and model replay.
The offline mock records model operations separately; unsupported model groups
are named before mutation. See `research/restore-replay.md` for source evidence,
the animation/physics exclusions and remaining PC and Android physical tests.
No game, prefix, device or save was touched.

## 2026-11-01: stable door identity after replay

Recovered PC stock `trigger_off_proc` preserves `realorigin` and displaces the
trigger once; the offline mock now models both and repeated calls. Door identity
uses that original position when available. A transaction restores a door,
publishes again and resolves the new save against a fresh synthetic map. Evidence
and digest: `research/restore-replay.md` and `research/RECON.md`. Physical door
clearance and listener behavior remain unverified on PC and Android.

## 2026-11-01: door replay module extraction

Moved door resolution and replay into `mod/_savequit_restore_doors.gsc`; the
general restore calls its entry points through qualified references. Existing
offline tests exercise ordering, each model and named unsupported skips. See
`research/restore-replay.md` for the stock PC evidence, approximations and
remaining PC/Android physical acceptance. No game, device or profile was touched.

## 2026-11-01: map-start intent ordering investigation

The current synchronous entry auto-resumes and closes the intent gate; the
existing Android gate trace also documents a black screen while held. The
asynchronous boundary listener has no device evidence proving it precedes the
spawner. Added a bounded diagnostic snapshot probe and a three-step device
procedure, but did not change restore ordering or claim a working choice. See
`research/gsc-input-and-pause.md`, dated section and Unverified experiments.
No game, device, profile or save was touched.

## 2026-11-01: deferred startup choice

The nonblocking callback still resumes at the original seam. The entry loop
offers a next-launch intent after successful restore; the installer declares
the intent as archived. Offline harness and Android diagnostic procedure are
described in `research/gsc-input-and-pause.md`. Device behavior and durable
persistence remain unverified; no game files or device were touched.

## 2026-11-01: legacy shifted door ids

Added read-only matching for the stock trigger_off z offset, exact-id priority,
clean recapture and named missing-id coverage. Copied the local untracked v5
Android diagnostic into the worktree and changed it to log every door; the dvar
remains a bounded preview. Evidence, device protocol and the distinction between
reported OnPriDoorYar2 and observed OnGas labels: research/restore-replay.md.
No device or game/profile writes. Physical passage and complete live identity
matching remain open on Android.
Verification: `tools/test_roundtrip` 223 tests OK (plus the separately run
exact-match priority test); `tools/test_mod_builtins.py` 27 tests OK with the
stock-tree caveat; `tools/test_build_mod.sh` PASS; mod and v6 probe compiled.

## 2026-11-01: pending startup choice during restore

The provider now retains the deferred question while `entered` is set but
`restored` is not, and still discards it on a definitive restore failure or
disabled runtime. An offline regression exercises a tick before and after the
restore fixture and verifies one opening. See `research/gsc-input-and-pause.md`.
Device scheduling, panel visibility and durable intent remain unverified.


## 2026-11-01: boundary profiling preparation

Added boundary phase and volume diagnostics and a consecutive payload-slice
comparison. The save format and publication order are unchanged. Device
measurements and hotspot optimization remain open: the detected Android device
was at its launcher and no instrumented match was run. `gettime()` resolution
within one synchronous frame also requires validation against wall time. See
`research/save-format-v1.md` for metrics, limitations and the next experiments.
## 2026-11-01 — post-restore startup choice timeout

The existing asynchronous startup panel now closes after 10 seconds of game
time, using its HUD session identity and the ordinary cleanup path; the legacy
synchronous gate timeout remains separate. Offline scenarios exercise expiry,
early selection, death and subsequent consultation. See
`research/saved-games-panel.md` §2026-11-01 for evidence and the PC/Android
protocol. `freezecontrols` has no demonstrated protection against zombie damage,
so the player remains exposed until the panel closes. Runtime validation on both
targets remains open.

## 2026-11-01: restart probe safety dependency

The requested dvar-only counter cannot establish its own one-restart safety if
`setdvar` survival is the measurement under test: a lost counter write restores
the initial state and can repeat the restart. No probe was deployed or restart
called. The Android AArch64 builtin table does list `map_restart`; no runtime
trace exists for this task. See `research/gsc-input-and-pause.md` for evidence,
the missing before/after trace, and three experiments including an independent
one-shot guard. Production remains deferred to the next launch.

## 2026-11-01: Android non-restarting flush probe

Added a standalone compiled-loose-script probe, lab-only declarations, an
actual-reference declaration test and a bounded ADB sampling protocol in
`tools/probe/android-flush/`. See `research/gsc-input-and-pause.md` for the
Android AArch64 evidence and remaining experiments. No device run or before/after
trace was collected. Live disk visibility alone cannot prove that an immediate
restart waits for the flush, so production remains deferred to the next launch.

## 2026-11-01 — standalone map-entry marker observer

Prepared `tools/probe/map-restart-observer/`: one reviewed GSC script reads and
logs a dedicated marker, writes it once per entry, and cannot restart the map.
Its fail-closed source guard passed and the isolated script compiled offline;
`research/gsc-input-and-pause.md` records hashes, the runbook and three remaining
experiments. No deployment, device input, process action or restart occurred.
Production deferred choice remains unchanged; marker survival is unverified.

### Review correction (2026-11-01)

Removed all three lab dvars from the production installer contract. The observer
source guard now checks its explicit lab-only runbook declaration; the flush
probe retains its own declaration test. The runbook sets separate 60-second
observation deadlines from map entry and from the single external command.
Offline verification: observer guard PASS; flush declaration test 1/1; isolated
GSC Tool 1.6.2.364 compile PASS (bytecode SHA-256
`b6344835e3894fef6fac68afb69cacc33fbfd116b4c9789b12db77074e324676`);
installer tests 22/22 and runtime declaration contract test 1/1 PASS. No device,
process, deployment or restart action occurred. Runtime persistence remains
unverified; next experiments are listed in `research/gsc-input-and-pause.md`.

## 2026-11-01: opt-in boundary log profiling

Added one-boundary SQPROF markers around capture, serialization, planning,
encoding, each key assignment including the publication marker, flush,
diagnostic writes, notice and arm. The predeclared `sq_diag_keys=-1` sentinel
enables the trace and is replaced by the successful profile's key count. No save
ordering or persistence guarantees changed. `research/save-format-v1.md`
records the device's earlier zero timings and volume, corrects the log location,
and gives the extraction protocol. A timestamped device trace and the hotspot
remain open; no performance improvement is claimed.

## 2026-11-02 — HUD text scale, anchors and residue (owl, 5845c5ea)

Research only: `research/panel-text-scale.md`. No game, no device, no deploy,
`mod/` untouched.

What the two rejected frames actually measure, re-read at 900x679 (they are
re-reads of existing artifacts, not new rendering evidence):

- **Size**: `fontscale` is linear at and above 1.0 (caps 11/12/19 px for
  1.0/1.1/1.8, `cap ≈ 7.8 × fontscale` units), and **every value below 1.0 is
  discarded**: 0.8 (`49cc2a5`) and 0.35 (`288c592`) render the same size,
  6.6–6.9× the 1.0 size. That is the whole "smaller value renders bigger"
  symptom. The evidence README's "1.1 → 0.35" is a 0.8 → 0.35 change.
- **Geometry**: the panel's assumptions are correct. Measured `px_x = W/2 +
  x·(W/640)`, `px_y = H/2 + y·(H/480)`, origin at the screen centre, no
  safe-area inset (two independent frames, ±0.06 %). The visible field is
  ±320×±240 on any aspect, so 4:3-versus-16:9 is not the cause; the left
  clipping and the column overlap are consequences of the size. Multi-line text
  hangs *below* its anchor, contradicting the footer budget in
  `research/hud-provider.md`.
- **Residue**: the script releases every element; the open end is the engine.
  PC `destroy` clears the pool type byte `+0x70` after a per-slot send; the
  port's `HECmd_Destroy 0x7abc9c` body is not in the archived disassembly, and
  a single frame cannot separate "stale generation" from concurrent elements at
  6.6× size.

Element layout parity recorded with offsets: stride `0x88`, `fontScale` float
`+0xC`, font index `int16 +0x64`, type `+0x70`, 1116 slots; the 29-row hud method
table is identical on PC and guest (`destroy 0x119`, `gettextwidth 0x2e5`), and
T6 has no `setScale`/`setPoint`.

Blocked item: the guest ELF is gone from `/tmp` and no APK copy exists on the
host, so the port's `fontscale` field setter, `destroy` body and client draw
could not be read. Re-extraction recipe (one unzip, sha256 `6addeabe…`) and the
three exact disassembly ranges are in the document.

Deliverable includes one probe, `zzz_sq_scale.gsc`, six pages, with adb deploy
and capture commands and a per-page verdict table. The listing was compiled with
`gsc-tool -m comp -g t6 -s pc` (exit 0, no warning; bytecode
`c183504d…`), so its syntax and builtin names are checked; rendering is not.

## 2026-11-02 — boundary write isolation (forge, 74eeefa8)

Added an opt-in `sq_skip_write` boundary diagnostic and ordered log markers.
The simulated success notice does not indicate a published save. The protocol
and interpretation are in `research/save-format-v1.md`; device timing and the
source of the correction remain open. No game or device was touched.

## 2026-11-02 — buildables stock-path investigation (forge)

Recovered the PC TranZit script sources into ignored
`artifacts/buildables-evidence` (97 scripts, zero extraction errors). Mapped
stock table/piece state, stock construction, deployed turbine and quest
references in `research/buildables.md`. No buildable restoration was added or
validated. Next: trace deployment/quest replay and stable identities, then
implement schema migration and test on PC and Android. Existing unrelated
worktree edits were left intact.

## 2026-11-02 — unknown buildable reporting (forge)

The restore planner reports an adapter-unknown craftable by name and continues
planning the known entries. The offline regression covers both in the same
restore. This does not capture or reconstruct table pieces, carried pieces, or
deployed equipment. The PC stock evidence and remaining device protocol are in
`research/buildables.md`; the full bounded implementation remains open.

## 2026-11-03 — launch identity gate (forge)

Schema v6 records raw `mapname`, `ui_gametype`, and `ui_zm_mapstartlocation` in `launch`. The map-start gate compares the saved and live identity before restore and rejects unrecognized TranZit dispatch combinations. Older revisions remain inspectable but cannot be replayed. See `research/zone-discriminant.md` for the PC stock dispatch evidence and the remaining Android measurements. No deployment or game launch was performed.

## 2026-11-03 — launch identity storage (in progress)

GSC store keys now derive from the captured launch identity; the existing 16-slot
publication order remains the eviction clock. No installation or game launch.
`tools/test_mod_builtins.py` passes and `tools/build_mod.sh --compile-gsc`
compiled 37 sources before the final small edits. `tools/test_roundtrip` is not
passing: existing GSC/storage tests and Python reference model assume map-only
keys. Adapt the reference and all callers/tests, then verify legacy v5 refusal,
coexistence, eviction, lifecycle and panel before deployment. Survival replay
remains out of scope and unvalidated.

### Offline continuation (unfinished)

The Python store now derives length-prefixed launch keys, and the GSC offline
harness carries the selected index key through recheck. Three targeted tests in
`tools/lib/launch_storage_tests.py` pass: coexistence and listing, isolated
removal and missing lookup, and eviction after 17 publications. The Python
`ContractTests` pass (29 tests). With stock sources linked, the builtin checks
pass (27 tests) and `tools/build_mod.sh` compiles 37 GSC sources. No deployment.

The full round-trip suite remains failing: the latest complete run reported
34 failures and 39 errors before the recheck harness correction; a focused panel
run after that correction still reported 4 failures and 3 errors. Remaining work
includes updating map-only fixtures and panel expectations, checking long identity
capacity, v5 refusal and all lifecycle consumers, then rerunning the complete
suite and build. No Android or PC in-game acceptance is claimed.


## 2026-11-03 — survival replay isolation

Survival launch identities route player and door/debris replay around TranZit
power and buildable planning. Unsupported progression refuses before mutation;
the four dynamic-power DLC assets receive a named v6 refusal. Offline GSC tests
exercise Town, forbidden power access, refusal and DLC routing. See
`mod/README.md` for the Android device protocol. No deployment or in-game
acceptance was performed.

## 2026-11-05 — generic switch power (forge)

`mod/_savequit_power.gsc` adds a default power capability for every identity
without an extension. Capture observes `level.flag["power_on"]` directly (guarded
by `isdefined(level.flag) && isdefined(level.flag["power_on"])`; the Android guest
has no `flag_exists` method row, commit 12ebe21) and stores the opaque v6 envelope
`{"model":"generic.switch","version":1,"data":{"state":"on"|"off"|"unknown"}}`.
An absent flag is `unknown`, never `off`, and is never initialized. Restore
consumes the plan once: a saved OFF or `unknown` mutates nothing, and a saved ON
with a live OFF calls the stock
`_zm_game_module::turn_power_on_and_open_doors()` exactly once, named
`power-generic-flag:<asset>` plus `power-visual-not-replayed:<asset>`. Extension
hooks (`capture_power`, `restore_power`, nonempty extension power plans) keep
priority; TranZit, Nuketown and Die Rise keep their explicit profiles. No forced
cosmetic replay: maps that wait on the flag dress themselves. Power is now
observed live, so only `wonder_quest` remains in the retained carry-forward.
See `research/generic-core-design.md`, "Generic switch implementation", and the
feasibility report `research/power-generic-visual-feasibility.md`.

## 2026-11-05 — static registry and core-only capability planning (forge)

Step 4 of the generic core. `_savequit_registry.gsc` replaces the hard-coded
TranZit/Nuketown dispatch with one static table: exact `(asset, mode, location)`
→ extension entry point. `_savequit_generic.gsc` is the mandatory fallback for
every identity without an extension. `map_start` now checks only full tuple
equality; the `v6-map-unsupported` refusal and the launch allowlist are gone.

The core planner takes map-owned survival policy from an adapter hook
(`survival`/`survival_plan`) and map-owned world work from `plan_world`; it no
longer calls `_savequit_transit::is_survival`. `_savequit_restore::apply_world`
splits recognized doors/debris replay from extension buildables/deployed replay.
A core-only plan restores round, scoreboard, weapon ids/ammo, perks, equipment
and recognized doors/debris, and reports every other capability as named
`unsupported` plus `retained` (power, craftables, buildables, deployed, quest).
Character id is captured by the core but named `unsupported` only: it is not a
retained payload. Generic relocation stays disabled (`position-world-unproven`)
until a supported collision probe exists; the launch position is retained.

Evidence: `tools/test_roundtrip` 367 tests green (8 new in
`tools/lib/generic_plan_tests.py`), `tools/test_mod_builtins.py` 27 green,
`tools/test_install_savequit.py` 22 green, `tools/build_mod.sh --compile-gsc`
compiles 43 sources. No deployment, no game launch, no device acceptance.

### Review corrections (iteration 2)

- The generic restore now treats a new `skipped` entry after
  `apply_core_world` as a terminal world failure and reads every resolved door
  back (`_door_open`, `has_been_opened`). `apply_world` only claims `doors` /
  `debris` when at least one operation was resolved, so a failed application is
  never reported as restored. Offline cover: the `fail_debris` and
  `fail_door_open` fixtures end in the terminal path.
- Retained map-owned payload is no longer lost on the next save: a core-only
  resume stores an independent copy of the saved tree, and the next
  `capture_state` reuses `power`, `craftables`, `buildables`, `deployed` and
  `wonder_quest` from it instead of writing empty live observations
  (research/generic-core-design.md §3).
- Extension selection is retried by `registry::select()` from `arm()`,
  `map_start()` (through `adapter()`) and the first adapter use, so a port that
  cannot read `ui_gametype`/`ui_zm_mapstartlocation` at script init still gets
  its extension at the gate. A readable tuple with no row stays core-only.
- An empty power node on the fallback is named `power-unobserved:<asset>`
  instead of disappearing from the report (unknown is not off/empty, design §4).
- `id_for` is now used by the selection diagnostic; the one-extension-per-asset
  v1 constraint is documented in `_savequit_registry` and `_savequit_adapters`.

Evidence after the corrections: `tools/test_roundtrip` 371 tests green (12 in
`tools/lib/generic_plan_tests.py`), `tools/test_mod_builtins.py` 27 green,
`tools/test_install_savequit.py` 22 green, `tools/build_mod.sh --compile-gsc`
compiles 43 sources. No deployment, no game launch, no device acceptance.

### Review corrections (iteration 3)

- **Retention narrowed to genuinely unobservable fields.** A core-only resume
  still records the saved tree, but `_savequit_capture::retained_unobserved`
  substitutes it only for `power` and `wonder_quest`. Buildables, deployed
  equipment and craftables now always use the live observation: the stock level
  fields (`level.buildable_stubs`, `deployed_equipment`/`level.zombie_equipment`,
  `level.buildables_built`) exist on a custom map too, and a retained
  substitution silently discarded what the player built, deployed or crafted in
  the round after a generic resume. A fresh game still writes the live
  observation (empty when the map has nothing).
- Non-resurrection coverage: the capture harness accepts a `retained` seed,
  applied after the real arming path so an extension still wins. Three tests
  execute it: a Transit extension ignores the retained tree, a core-only map
  takes only power/quest from it, and a core-only map with live
  buildables/deployed/craftables writes those live values.
- The core-only tests no longer assert on call names the harness cannot emit.
  They assert the actually emitted buildables/power names and, at plan level,
  that no `power`/`craftables`/`buildables`/`deployed` field was planned and
  `has_craftables`/`has_power`/`replay_power` are zero (the transaction now
  exposes a projection of the plan).
- The weapon-registry test now ships `level.zombie_weapons` and
  `level.zombie_weapons_upgraded` entries instead of popping fields the fixture
  never defined; the custom asset id is asserted to survive beside a stock
  registry.
- `research/RECON.md` carries dated notes on both stale sections: the Nuketown
  tuple is a static-registry row (not `known_launch`), and the "current source
  still selects complete adapters / no mod behavior changed" paragraph is
  superseded by the registry, the core-only path and the narrowed retention.
  `research/generic-core-design.md`'s status block records the narrowed
  retention so the design authority no longer contradicts the code.

Evidence after the corrections: `tools/test_roundtrip` 374 tests green (15 in
`tools/lib/generic_plan_tests.py`), `tools/test_mod_builtins.py` 27 green,
`tools/test_install_savequit.py` 22 green, `tools/build_mod.sh --compile-gsc`
compiles 43 sources, `git diff --check` clean. No deployment, no game launch,
no device acceptance.
