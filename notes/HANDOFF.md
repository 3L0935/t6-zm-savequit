# HANDOFF — resume here

One page to restart the project without replaying the conversation. Read this,
then `docs/SPEC-v1.md`, then `research/RECON.md`. Everything else is detail.

Repo: `/home/elo/github/t6-zm-savequit` (branch `main`, no remote, nothing pushed).

## Goal

Add a **Save & Quit** to Call of Duty: Black Ops II Zombies, **solo only**.
The **acceptance target is the Android port (T6Requiem)**; the PC Plutonium T6
client is the development and evidence target.

- One save per map (modded maps included), listed in a diegetic `Saved Games`
  menu in the Zombies frontend, built in **Lua LUI** with the stock `CoD.ListBox`.
- Snapshot at the inter-round boundary; loading resumes at the start of that round.
- Launching a map that already has a save asks three ways: resume / new game that
  replaces it at the end of round 1 / new game without saving.
- **Voluntary quit keeps the save, a game over destroys it.** Being downed and
  revived is not a game over. Details in `docs/SPEC-v1.md` §4.
- Pause menu's Quit becomes **Save & Quit** and returns straight to the menu, no
  scoreboard, no intermission screen.

## What is proven (with evidence)

| Fact | Evidence |
|---|---|
| The PC T6 round driver is script, fully read | `research/resume-sequence.md`, 5,425-line decompiled `_zm.gsc` |
| Starting at round N is native: `level.start_round = getgametypesetting("startRound")` | `_zm.gsc:835-836` |
| There is a hold before the first spawn: `flag_wait("start_zombie_round_logic")` | `_zm.gsc:933`, set at 349/513, init 1130 |
| `start_of_round` fires **after** the spawner launches | `_zm.gsc:3459-3460` |
| `startRound` is close but not identical (spawn-delay decay and speed differ) | `research/resume-sequence.md` |
| **GSC can write to disk on PC**: `cmdexec("seta k v")` + `cmdexec("writeconfig")` lands archived dvars in the mod's own `players/mods/<mod>/plutonium_zm.cfg` | file read 2026-10-29, lines 203-208, sha256 `73b79a1b…c9d833` |
| **A value written earlier is readable with `getdvar` in a later match**: `t6sq_v3_read = "early"`, and `t6sq_v3_alive`/`t6sq_v3_late` prove the flush of that same run | same file; `tools/probe/zzz_sq_probe.gsc` |
| **That read crosses a process restart — NOT proven.** The marker may have lived in the dvar table of the same process, and the cfg is rewritten whole on every `writeconfig`, so its date cannot date the first appearance. `t6sq_read` (line 205) also contradicts the probe's own header, which says v2 left no trace | `main/console_zm.log` (`logfile opened 16:07:37`) vs `console_zm.log.006` (`15:58:19`); experiment in `research/plutonium-gsc-api.md` Unverified |
| Each mod gets its own player dir on PC: `players/mods/<modname>/` | same evidence |
| **A save is a key set, not a file**: archived dvars land in the mod's own config, so "destroy" empties that map's keys and the next run reuses the same slot verbatim. Atomicity comes from write ordering plus a generation/committed marker, not from temp-file+rename (unreachable, the file is the engine's) | `docs/SPEC-v1.md` §4.1 and §4.3 |
| No script file IO anywhere: `openfile`/`closefile`/`freadln`/`fprintln`/`fprintfields` are one shared stub (`0x3941cc` port, `0xa30d90` PC) | `research/engine-notes.md` §4 |
| Doors are ordinary entities: `getentarray("zombie_door","targetname")` | `zzz_zm_theaterdoor.gsc` (DLC5) |
| Menu route is Lua LUI, `.menu` assets are not buildable for T6 | `research/frontend-menu.md` |
| The port loads **PC T6 bytecode**: DLC5 scripts decompile with `gsc-tool -s pc`, and `-m comp -g t6 -s pc` produces the same header | `research/android-port.md` |
| Mod toolchain works: build, deploy, FF extract, GSC decompile, 209 scripts recovered | `research/tooling.md`, `research/gsc-sources.md` |

## What is open, in priority order

0. **PC: does the archived dvar survive a process restart, or only a match
   restart?** Cheap and decisive, no new code: launch 1 writes `t6sq_r1` then
   `writeconfig` and the game is fully closed; launch 2 reads `t6sq_r1` into
   `t6sq_r2`. Keep both `console_zm.log` files (their `logfile opened` lines
   must straddle the write) and the cfg with its sha256. If `t6sq_r2` holds the
   value, the disk round trip is proven; if it holds `MISSING`, the whole
   storage route is match-scoped and the design has to change. Until then,
   treat "survives a relaunch" as unproven.

1. **Phone probe: does the persistence chain exist on the port?** A Requiem dev
   says `cmdexec` "will require some testing; many dvars are still set to
   read-only". Nothing behind it if it fails. `build/probe-android/` is ready to
   copy into `<BO2 root>/mods/`. Check `players/mods/probe/` (or the port's
   equivalent) for `t6sq_v3_alive`, `t6sq_v3_read`, `t6sq_v3_late`.
2. **1,022-byte per-command cap** (`cmdexec` formats at most that much). The save
   format must be chunked; this constrains the schema design, not just the code.
3. **Atomicity under an app kill.** Android kills apps routinely; a half-written
   config must never read as valid. Unknown whether temp-file+rename is possible.
4. **Stock BO2 map conventions.** Our door/craftable knowledge comes from the
   DLC5 (BO1/WaW) maps only. Stock maps are unextracted: `zm_<map>.ff` under
   `zone/all/` have never been opened. Task parked.
5. **Reforged/UEM `.ff` decompile** — low priority, reference only.
6. **Verdict document** (`research/FEASIBILITY.md`) never written; it now depends
   only on item 1.

## Board state

All eight tasks are **BLOCKED** with an explicit reason, all pinned to
`backend_override: codex`, `fallback_backend_override: none`. Nothing runs.
To resume: unblock the ones you want and clear `model_override` if the quota is
back (or set it explicitly to `gpt-6.1-sol`).

## Environment gotchas (each one cost a cycle)

- **OAT + gsc-tool** live in `~/.local/share/t6-savequit/tools/{oat,gsc}` and
  `tools/build_mod.sh` finds them automatically. Do not re-download them into
  `/tmp`; they vanish and break merges.
- **Ghidra 12.1.4** is installed in `~/Applications/ghidra_12.1.4_PUBLIC`, but
  `GHIDRA_INSTALL_DIR` only exists in the fish config, so daemon-spawned shells
  do not see it. Prefix any `rea` CLI call with
  `GHIDRA_INSTALL_DIR=... JAVA_HOME=/usr/lib/jvm/java-25-microsoft-openjdk`.
  An `~/.config/environment.d/ghidra.conf` was written but needs a Timon restart.
- **A code mission can close DONE without committing.** Commit its worktree
  yourself before the review runs, or the review sees an empty branch.
- **A fallback that fired is baked into the task**: Timon writes
  `backend_override`/`model_override`. Setting `fallback_backend_override: none`
  does not undo it; rewrite the two overrides.
- **Merge worktrees are cut from an older `main`.** Merge `main` into the merge
  branch and re-run the build before advancing `main`.
- **Documents have one owner.** Two tasks once wrote `research/engine-notes.md`
  and a reviewer judged the weaker copy. `AGENTS.md` now says so.
- After a fast-forward merge, the "branch has no commits beyond its base" gate
  fires as a **false positive**.

## Where things are

```
mod/            entry stub only (main.gsc + mod.json), deliberately empty logic
tools/          build_mod.sh (--compile-gsc for the port), deploy_mod.sh,
                extract_ff.sh, dump_guest_symbols.sh, gsc_sources.py, probe/
docs/SPEC-v1.md the product contract
research/       RECON (ground truth), + one file per topic, + evidence/
notes/STATUS.md current state      notes/BACKLOG.md deferred items
```

Game paths: data `/home/elo/SSD2TB/Games/pluto_t6_full_game`; PC exe
`/home/elo/HDD/jeux/Plutonium/drive_c/users/*/AppData/Local/Plutonium/games/t6zm.exe`;
mods `…/storage/t6/mods/`; mobile DLC5 reference `/home/elo/Downloads/Requiem_DLC5`.

## The probe (how to run it again)

`tools/probe/zzz_sq_probe.gsc` writes three markers via
`cmdexec("seta …")` + `cmdexec("writeconfig")`, staggered at 0.5 s and 4.5 s, and
reports what `getdvar` returned across a relaunch.

- PC: `tools/build_mod.sh --source tools/probe --output build/probe`, copy to
  `storage/t6/mods/probe/`, start a solo map, wait ~10 s, quit.
- Port: same with `--compile-gsc --output build/probe-android`, copy to
  `<BO2 root>/mods/probe/`.

## Next three actions, in order

1. Run the Android probe (item 1 above). It decides everything else.
2. If it works, design the chunked save format (≤1 KB per command, versioned,
   pending/committed states) and write `research/FEASIBILITY.md`.
3. Then resume the stock-map extraction to size the per-map adapter work.
