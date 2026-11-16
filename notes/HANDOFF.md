# HANDOFF — resume here

One page to restart the project. Read this, then `notes/STATUS.md`,
`docs/SPEC-v1.md`, `research/RECON.md`. Rewritten from the tree on 2026-11-16
(hygiene card `t_9e74d04d`); the previous diary-style version is in git
history (`git show 330bdb6:notes/HANDOFF.md`). The commits it cited
(`4b500ef`, `ef45d97`, `6c8cf2e`) no longer exist: history was squashed into
`680d675`.

## Where `main` is

- Repo `/home/elo/github/t6-zm-savequit`, remote `origin`
  (`github.com:3L0935/t6-zm-savequit`). `main` = `680d675` + the three
  2026-11-16 integration passes (up to `d72a0f9`/`0258581`) + this hygiene
  pass. **Nothing of it is pushed.**
- Save schema **v9** (`mod/_savequit_schema.gsc:4`); v6-v8 stay replayable
  (`replayable()`), v1-v5 readable for inspection only.
- `mod/`: `main.gsc` + 79 `_savequit_*` modules, fused by `tools/build_mod.sh`
  into **six** release scripts (`mod/bundles.json`): `sq_runtime`,
  `sq_storage`, `sq_interface`, `sq_restore`, `sq_maps`, `sq_b2w`.
- The build ships **compiled T6 bytecode by default** (`--compile-gsc`
  accepted, `--source-gsc` = Plutonium-only route). Install procedure and the
  nine per-file fingerprints: `docs/INSTALL-BUNDLE.md`.
- Map extensions (registry `mod/_savequit_registry.gsc`, 18 rows): `transit`
  (TranZit + buildables/turbine), `nuketown`, `highrise` (Die Rise), `prison`
  (Mob: afterlife, perk power, craftables, `prison.world` v1), `tomb` (Origins:
  generators, Panzer schedule, staffs, `tomb.world` v2), `ccube`
  (`zm_ccube_u_waw`), `dlc5` ×9 (only `zm_factory`'s tuple measured). No row for
  `zm_buried`, Grief or Turned: generic core only.
- Each extension names what it does not save: capture refusals written before
  any row (`refuse:*`, `tomb-*`) and restore omissions shown in the warnings
  panel. Exhaustive list: `research/AUDIT-2026-11-16.md` §3.4; Origins v2 adds
  `tomb-portal-building`, `tomb-disc-rotating`, `tomb-player-teleporting`,
  `tomb-chamber-door-opening`, `tomb-gramophone-placement`,
  `tomb-record-respawn`, `tomb-staffs-unreadable`, `tomb-mechz-schedule-unread`.

## Verify without the game

```sh
python3 tools/regen_stock_oracle.py      # once: the two stock oracle trees
python3 tools/test_roundtrip             # 1086 tests OK, 0 skipped (~4 min)
bash tools/build_mod.sh --compile-gsc    # 0 warnings, six sq_*.gsc
python3 tools/regen_install_bundle.py && python3 tools/regen_install_bundle.py --check
python3 tools/check_resume_seam.py       # VERDICT: PASS on the pinned _zm.gsc
```

Without the oracle trees `test_roundtrip` prints the regen command and skips
27 cases. `tools/{prison_afterlife,emulated_perks}_mutants.py` rewrite `mod/`
in place: they refuse without `SQ_OFFLINE_MUTATION=1` and run in a scratch copy
(recipe in their docstrings).

## Device facts recorded earlier (not re-run since)

From the 2026-11-01 handoff, phone, build of that day: full resume (round,
scoreboard, weapons, ammo, perks, equipment, position, spawn scalars) and the
capture → resume → save loop surviving a full app close; `setdvar` on a
declared archived dvar reaching the config during the match; `logprint` lands in
`mods/DLC5/games_mp.log`. `research/android-persist-proof.md` §2 still lists
"a fresh process logging its own read-back" as unmeasured: its two-launch probe
is the instrument that settles it.

## Open lanes (branches not in `main`)

- `t_ec683509` Mob quest part, `prison.world` v2; `t_b860fa01`, `t_e00204c2`
  install seamless (route R3). `mod/_savequit_tomb*.gsc` and
  `mod/_savequit_prison*.gsc` belong to running lanes: do not edit elsewhere.

## Environment traps

- OAT + gsc-tool live in `~/.local/share/t6-savequit/tools/{oat,gsc}`;
  `build_mod.sh` finds them. Do not re-download into `/tmp`.
- The Plutonium exe path in `AGENTS.md` (`/home/elo/HDD/...t6zm.exe`) is absent
  when the HDD is not mounted (2026-11-16): no PC reference run then.
- The phone no longer trusts this host's adb key since 2026-11-14
  (`research/android-persist-proof.md` §4): re-pairing needs a human. Before
  any phone session: `adb shell dumpsys window | grep -E 'isKeyguardShowing|inputRestricted'`.
- `artifacts/` is gitignored; a mass "offline runner exited" means a missing
  tree, not node. In a worktree, `ln -s ../../artifacts artifacts`.
- Merge worktrees are cut from an older `main`: merge `main` in and rebuild
  before advancing `main` (`AGENTS.md`).

## Decisions already taken by elo

Android first, all DLC5 maps included; PC deferred; solo local only; capture
what is observed, never recompute; approximate explicitly and refuse loudly;
generic core + per-map adapter.

## Next three actions

1. Android two-launch persistence probe, `tools/probe/android-persist/README.md`
   (needs elo + phone).
2. One save → quit → relaunch → resume on TranZit on the phone with this build,
   then the panel-scale frames of `research/panel-text-scale.md` §5.
3. Push `main` on elo's go, then device runs per extension (Nuketown, Die Rise,
   Mob, Origins, ccube, DLC5 `zm_factory`).
