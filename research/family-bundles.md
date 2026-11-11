# Release files by map family: sq_maps (stock), sq_b2w (waw2bo2), native usermap refusal

Owner: card `t_2a607cb1` (coder), 2026-11-11. This file owns the name
`research/family-bundles.md`. It applies two audits to `mod/bundles.json`:
`research/adapter-families.md` (card `t_ec461486`, branch `wt/t_ec461486`,
commit `18792fe`, cited **AF §n**) and `research/adapter-families-b2w-sample.md`
(card `t_445192cd`, branch `wt/t_445192cd`, commit `90cb8d3`, cited **B2W §n**).
It supersedes the layout table of `research/script-cap-fusion.md` §2.2; the
fusion rules of that file (§2.1) are unchanged.

Platform tags: **[offline]** a tool of this repo run on this host, **[pc-bc]**
decompiled from the `.ff` files the phone loads (B2W §9 evidence).

## 1. Source to bundle

Base: `main` `fd75baa` (60 modules, 758 functions, six files). The change is
`mod/bundles.json` only for the sources; the `mod/` files are not merged.

| Release file | Family / role | Sources (`mod/`, `_savequit_` prefix dropped) | Change |
|---|---|---|---|
| `sq_runtime.gsc` | entry, gate, seams, registry, generic core | `main.gsc`, `main`, `integration`, `session`, `latency`, `diag`, `players`, `registry`, `adapters`, `entry`, `generic`, `core`, `power` | none (registry gains `families()`, §3) |
| `sq_storage.gsc` | storage core, read side | `json`, `bytes`, `codec`, `schema`, `store`, `ids`, `labels`, `index`, `listing` | none |
| `sq_interface.gsc` | HUD, panel, input, provider | `hud`, `status`, `panel`, `input`, `provider` | none |
| `sq_restore.gsc` | capture and replay of player and world rows | `capture`, `restore`, `position`, `restore_doors`, `offhand`, `offhand_format`, `deployed`, `deployed_format`, `boundary`, `resume` | none |
| `sq_maps.gsc` | **stock BO2 maps** | `transit`, `transit_power`, nine `buildables_*` (from the removed `sq_transit`), four `nuketown*`, four `highrise*`, `anchor_layout` | absorbs `sq_transit`, loses the three `ccube*` |
| `sq_b2w.gsc` | **waw2bo2 conversion layer** | `ccube`, `ccube_format`, `ccube_power` | new (moved out of `sq_maps`) |

Files shipped: **6** (`sq_transit.gsc` removed, `sq_b2w.gsc` added). AF closed
question 4 (moving `buildables_capture/format/report` to `sq_restore` /
`sq_storage`) is not applied: the card keeps those bundles unchanged in role.

## 2. Measurements [offline]

All on `research/evidence/script-cap/device-gsc-sha256-2026-11-10.txt` (the
read-only device listing; its 120 paths are the same as
`artifacts/b2w-sample/device-gsc-listing-2026-11-10.txt`, the "fresh listing"
of B2W §7, checked with `diff`).

| Check | Command | Result |
|---|---|---|
| Fusion | `tools/gsc_bundle.py build --source mod --output OUT/scripts/zm` | `fused 60 modules, 763 functions into 6 files (99 renamed); verified` |
| Symbols, source vs release | `diff <(tools/gsc_bundle.py symbols --source mod) <(tools/gsc_bundle.py symbols --release OUT/scripts/zm)` | empty, 763 lines |
| Symbols, move only (bundles.json changed, nothing else) | same, against the `fd75baa` release | empty, 758 lines |
| Symbols, before vs after | release of `fd75baa` vs this branch | only `+registry::{families,family,family_for,family_refusal,native_usermap_family}` |
| Compile | `bash tools/build_mod.sh --compile-gsc` | six `parsed t6/sq_*.gsc`; `sq_b2w` 10 667, `sq_interface` 34 862, `sq_maps` **83 749**, `sq_restore` 49 433, `sq_runtime` 32 954, `sq_storage` 41 486 bytes |
| Release suite | `tools/test_release_fusion.py` | 13 tests OK |
| Suites | `tools/test_roundtrip` | 744 OK, 0 skip (`fd75baa`: 740 OK, 0 skip, with the `artifacts` symlink) |

Between the two releases, `sq_interface` is byte-identical; `sq_storage` and
`sq_restore` differ only by the bundle name in five qualified references
(`scripts\zm\sq_transit::` becomes `scripts\zm\sq_maps::`).

**Script budget** (`tools/script_budget.py --listing … --map M --fs-game F
--release build/mod/scripts`), six files:

| Map | fs_game | Demanded (ours + third party) | Margin under 64 |
|---|---|---|---|
| zm_transit | mods/DLC5 | 25 (6 + 19) | **39** |
| zm_moon (worst) | mods/DLC5 | 29 (6 + 23) | **35** |
| zm_asylum, zm_cosmodrome | mods/DLC5 | 28 (6 + 22) | 36 |
| zm_factory, zm_pentagon, zm_prototype, zm_sumpf, zm_temple, zm_theater | mods/DLC5 | 27 (6 + 21) | 37 |
| zm_transit, zm_nuked, zm_highrise | none | 7 (6 + 1) | 57 |
| zm_ccube_u_waw, zm_ccube_waw, zm_rancid_waw | mods/`<map>` | 7 (6 + 1) | **57** |
| zm_octagonal | mods/zm_octagonal | 7 (6 + 1) | **57** |
| zm_octagonal, `--zone scripts/zm/=6` | mods/zm_octagonal | 13 (6 + 7) | **51** |

0 refused on every map. Slot order on Moon (`--order`): our six files take
slots 2 to 7, after `reviveIconFIX.gsc`.

**The audit's figures, re-measured.** B2W §7 announced, for a 7-file layout
(six of `t_0d52f8fe` plus `sq_b2w`): 56 on the three conversions, 50 on
octagonal with its six in-FF scripts, 34 on Moon. The same command on a 7-name
release folder gives exactly that (and 38 on TranZit + DLC5, 56 on octagonal
without zone scripts). The card brief attributed 56 to TranZit, 50 to Moon and
34 to the conversions; that attribution is wrong. With `sq_transit` folded into
`sq_maps` the layout is six files and every margin is one higher.

## 3. Native BO2 usermap: the refusal row

`mod/_savequit_registry.gsc` gains `families()`, an asset-keyed table that
selects nothing (no launch tuple needed):

| Row | Family | Effect |
|---|---|---|
| `zm_ccube_u_waw` | `b2w` | none; its extension stays the `ccube` tuple row of `entries()` (bundle `sq_b2w`) |
| `zm_ccube_waw` | `b2w` | none; generic core (B2W §4: emulated perks, switch tail are the open gaps) |
| `zm_rancid_waw` | `b2w` | none; generic core (B2W §4: nothing found) |
| `zm_octagonal` | `native-bo2-usermap` | **refused**: `refused:native-bo2-usermap:zm_octagonal` |

`family_refusal(asset)` returns the label of a refused row, and for an asset in
no row returns `refused:native-bo2-usermap:<asset>` when `level._usermap == 1`.
That field is set by the community template every such map is built on:
`maps/mp/maptypes/_zm_usermap.gsc:43` (`setup_zombie_defaults()`, called from
`zm_octagonal.gsc:45`) [pc-bc]. It is absent from the decompiled B2W maps
(`artifacts/b2w-sample/zm_{ccube,rancid}_waw`, `artifacts/ccube`) and from the
stock sources (`artifacts/map-compatibility/source`), checked with `grep`. A
`b2w` row is matched first, so a B2W map is never refused through the marker.

The only caller is `_savequit_generic.gsc::plan_world`, after the two existing
`map-*` labels: the label joins `report.unsupported` and the restore warning.
Refuse-only means what AF §5 and B2W §6 proposed: no replay of the map's own
state (15 script-spawned debris, flame boss, play-time HUD), the core still
restores what it owns. The generic module keeps its rule of never branching on
an asset name; the registry owns the match.

Tests (`tools/lib/generic_plan_tests.py`, offline runner):
`test_native_usermap_row_refuses_octagonal_by_name`,
`test_usermap_marker_refuses_an_unlisted_map_of_that_type`,
`test_b2w_family_rows_change_nothing_on_the_generic_path`,
`test_family_table_has_one_row_per_known_custom_map`. Seven mutants, each one
run against those four tests, all go red: octagonal row set to `0`, octagonal
row deleted, marker check `if (0)`, marker check without `== 1`, rancid row
set to `1`, `refused` flag ignored, generic call removed.

Launch tuple of octagonal used by the test fixture: `zm_octagonal` /
`zstandard` / `zm_octagonal` (`zm_octagonal.gsc:39,42` sets `g_gametype` and
`ui_zm_mapstartlocation`) [pc-bc]. Not measured on the device; the family row
does not depend on it.

## Unverified

- **`sq_maps.gsc` at 83 749 bytes loading on T6Requiem 2.3.** The largest loose
  compiled file seen loading on the port is 38 KB (script-cap-fusion.md
  Unverified); `sq_maps` was 57 KB before. AF §4 recommended keeping
  `sq_transit` until an ~86 KB object is seen loading; this card folds it as
  the brief asked. The check is the `[mods] loaded …\sq_maps.gsc` line in
  `t6requiem_log.txt` after one launch (docs/INSTALL-BUNDLE.md §5).
- Load order: the loader now collects `sq_b2w` first in `scripts/zm/` (name
  sort). `sq_interface` already came before `sq_runtime` with qualified
  references into it, so this is not a new kind of forward reference, but the
  2.3 link behaviour for it is not measured.
- Octagonal's six in-FF `scripts/zm/` and the 64 cap (B2W Unverified, both
  margins given above).
- That `level._usermap` is set before our restore plan runs on the device
  (it is set in the map's `main()` before `start_zombie_mode`, [pc-bc]).

## Next three experiments

1. **Size and link on the phone (needs elo's GO).** Install the six files per
   docs/INSTALL-BUNDLE.md §3, launch `zm_transit` with DLC5, then
   `grep -E "autoexec script\(s\) found|more than 64|sq_" t6requiem_log.txt`.
   Expected: `25 autoexec script(s) found`, six `loaded … sq_*.gsc` lines
   including `sq_maps` (83 749 bytes) and `sq_b2w`, no `NOT loaded`.
2. **Octagonal refusal in game (needs elo's GO).** Launch `zm_octagonal`,
   open one debris, save at round end, resume. Expected in `games_mp.log` /
   the restore warning: `refused:native-bo2-usermap:zm_octagonal`, and the
   debris closed again (B2W experiment 2 also gives the slot count).
3. **B2W family module.** The first code card on `sq_b2w` beyond ccube
   (B2W closed question 2, emulated perks) adds `_savequit_b2w.gsc` to the
   `sq_b2w` bundle and keys on the `b2w` rows of `families()`; rerun
   `tools/script_budget.py` (still six files, margins unchanged).
