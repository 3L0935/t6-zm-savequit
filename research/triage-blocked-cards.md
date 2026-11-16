# Triage of the three blocked cards (t_d410a63a, t_c850ac89, t_b26aceda)

Owner: card `t_de2697d1`, 2026-11-16. Decision document only: nothing was
committed, merged, unblocked, archived or deleted. The orchestrator applies it.

Audited state:

- `main` = `680d675` (single root commit, 2026-11-11 snapshot; `origin/main` is
  the same commit). The integration card `t_01618032` was running in the main
  checkout during this audit and had not committed yet — re-run
  `git rev-parse --short main` before applying anything below.
- Each of the three branches is exactly **1 commit ahead of `main`, 0 behind**
  (`git rev-list --left-right --count main...<branch>` = `0 1`), merge base `680d675`.
- None of the three commits is reachable from any remote-tracking ref.

Board facts used: `hermes kanban --board t6-zm-savequit show <id>` for the three
cards plus `t_2007d793`, `t_e05f45cf`, `t_ec683509`, `t_b860fa01`, `t_01618032`.
`t_01618032` explicitly lists the three cards as **"A NE PAS INTEGRER (parkees,
GO d'elo requis)"**, so nothing below happens without elo's go.

## 1. Verdict table

| Card | Nature | In `main` (680d675) vs on the branch | Verdict | Justification | Exact action |
|---|---|---|---|---|---|
| `t_c850ac89` Origins: Panzer, staffs, gramophone, EE | Code (WIP, tests red) | Branch commit `f9136f9` (6 files, +1329/−157): `mod/_savequit_tomb_world.gsc` **absent from main**; `_savequit_tomb.gsc`, `_savequit_tomb_format.gsc`, `_savequit_tomb_power.gsc`, `bundles.json`, `tools/lib/gsc_offline.js` modified vs main. Same commit is also `wz/origins-staffs`. | **SUPPRIMABLE** (archive the card, keep the branch) | 100 % of its remaining scope is owned by open cards: world lane + harness repair → `t_2007d793` (running **in this very worktree/branch**, body quotes this card's handoff verbatim); staffs R8 / S2 → `t_e05f45cf` (todo). Keeping it only adds a second owner for the same branch. | `hermes kanban --board t6-zm-savequit comment t_c850ac89 "Superseded: world lane + harness -> t_2007d793 (same branch f9136f9), staffs R8/S2 -> t_e05f45cf. Branch and worktree are kept."` then `hermes kanban --board t6-zm-savequit archive t_c850ac89`. **Never** `archive --rm` before `t_2007d793` is done, never `git worktree remove` / `git branch -D` on it. |
| `t_d410a63a` Saved Games panel in GSC | Mixed: offline code (done) + device/PC experiment (acceptance) | Commit `7e0acc9` (8 files, +478/−84). Files exist in main, but **the commit's content is not in main**: `tools/lib/hud_lint.py` is 350 lines on main vs 465 on the branch (the 115 added lines are the one-bit enforcement); `mod/_savequit_input.gsc` comment block rewritten (fabricated "measured on the port" claim removed); `research/saved-games-panel.md` +168/−36, `research/panel-hud-static-audit.md`, `mod/README.md`, `tools/probe/panel/README.md`, `MODLOG.md`, `notes/STATUS.md`. Re-verified here: `cd .worktrees/t_d410a63a/tools/lib && python3 -m unittest panel_tests provider_tests hud_lint` → **98 tests OK**. | **A GARDER PARKEE** for the acceptance, **after** its code is put back in the integration queue | The code is finished, offline-green and (per its handoff) behaviour-neutral; leaving it off main lets a false "measured on the port" comment ship in `_savequit_input.gsc` on main. The card's acceptance is an engine-drawn frame, which needs the Plutonium disk or the phone — neither is present (see §3). | (a) create the integration card below; (b) `hermes kanban --board t6-zm-savequit comment t_d410a63a "Code 7e0acc9 moved to integration card <new id>. Card stays parked on the device run: PC t6zm.exe present OR phone paired."` Keep blocked. |
| `t_b26aceda` Prove a persistence route end to end | Device experiment (instrument already built) | Commit `a399c55` (7 files, +844, **additions only**): `research/android-persist-proof.md`, `tools/probe/android-persist/{README.md,check.py,prepare.py,tests.py,zzz_sq_persist.gsc}` all **absent from main**; `tools/probe/android/README.md` +10. Re-verified here: `python3 tools/probe/android-persist/tests.py` → **18 tests OK**, exit 0. | **A GARDER PARKEE** (needs elo + phone), after its instrument is put in main | Remaining work is one ~10-minute two-launch run on the phone, not code; it can never be dispatched blind. Its probe and doc overlap directly with `t_b860fa01` (todo), which is asked to ship "a `zzz_sq_*.gsc` probe + two-launch protocol" and will be cut from main **without** `a399c55` unless it is integrated first. | (a) put `a399c55` in the same integration card as `7e0acc9` (below); (b) `hermes kanban --board t6-zm-savequit comment t_b860fa01 "Before writing a new phone probe, read branch t6-zm-savequit/t_b26aceda-... commit a399c55: tools/probe/android-persist/ (two-launch probe, prepare/check, 18 tests) and research/android-persist-proof.md §1 (t6sq_ghost never declared -> absent from config_zm.cfg). Extend it, do not duplicate."`; (c) keep `t_b26aceda` blocked, condition in §3. |

### Proposed card (re-queue of the code parts of two parked cards)

- **Title:** `Integration: rentrer 7e0acc9 (panel one-bit lint) et a399c55 (android-persist probe) dans main`
- **Assignee:** `coder`
- **Parents:** `t_01618032` (the running 7-branch integration; this one must
  start from the `main` it produces).
- **Workspace:** `dir` @ `/home/elo/github/t6-zm-savequit` (same checkout and
  method as `t_01618032`); no new worktree.
- **Scope, exactly:**
  1. `git merge --no-ff t6-zm-savequit/t_b26aceda-prouver-une-route-de-persistance-de-bout`
     — new files + 10 lines in `tools/probe/android/README.md`; no path overlap
     with any of the seven `t_01618032` branches nor with `t9a503c31` (checked
     with `git diff --name-only main..<branch>` intersections).
  2. `git merge --no-ff t6-zm-savequit/t_d410a63a-panneau-saved-games-rendu-en-gsc`
     — expected conflicts: `notes/STATUS.md` (also touched by `t8565ac16`,
     `t8d3232b7`, `tc7f4c02e`) and `mod/README.md` (also `t8d3232b7`). Keep both
     sides; the `_savequit_input.gsc` `bindings()` body must stay byte-identical.
  3. Not in scope: re-running any device step, changing `bindings()`, touching
     `t_c850ac89`'s branch.
- **Success condition:** `git cat-file -e main:tools/probe/android-persist/check.py`
  and `main:research/android-persist-proof.md` succeed; `git show main:tools/lib/hud_lint.py | wc -l`
  = 465 (or more if conflict resolution adds lines); `cd tools/lib && python3 -m unittest panel_tests provider_tests hud_lint` OK;
  `python3 tools/probe/android-persist/tests.py` OK; `python3 tools/test_roundtrip`
  no new failures vs the pre-merge main; `bash tools/build_mod.sh --compile-gsc`
  exit 0 and `mod.iwd` sha256 unchanged by the `7e0acc9` merge (its handoff claims
  byte-identity, `e7741373…`).
- **Gate:** elo's GO, because `t_01618032` declares these branches parked pending
  that GO. The two parked cards stay blocked after the merge: only their code moves.

## Ce que je recommande de supprimer

Only **`t_c850ac89`**, by `archive` (not `archive --rm`, not `gc`).

What disappears with it: the board row only. Nothing in git.

- Branch `t6-zm-savequit/t_c850ac89-origins-panzer-staffs-gramophone-easter`
  is **kept**: it is `t_2007d793`'s working branch, and `wz/origins-staffs` points
  at the same commit `f9136f9`. No commit becomes orphaned.
- Worktree `.worktrees/t_c850ac89` is **kept**. Verified in the Hermes code, not
  assumed: `archive_task` (`hermes_cli/kanban_db.py:3789`) calls
  `_cleanup_workspace` (`:3832`), which for a `worktree` workspace first defers if
  another live task uses the path (`_defer_shared_worktree_cleanup`,
  `kanban_db_workspace.py:239` — `t_2007d793` has it as its `dir` workspace),
  and otherwise refuses removal when the tree is dirty or holds commits not
  reachable from a remote ref (`_cleanup_worktree_workspace`, `:449`). Today all
  three guards hold (tree dirty: `M tools/lib/gsc_offline.js` from the running
  `t_2007d793`; `f9136f9` unpushed). It never deletes a non-`wt/` branch (`:493`).
- Lost information: none — the handoff comment is quoted in `t_2007d793`'s body,
  and archived cards remain readable with `show`.

`t_d410a63a` and `t_b26aceda` are **not** deletable: each holds an
unintegrated, tested commit that exists nowhere else, and an acceptance test no
other card owns (`t_fcd495cd` panel-scale and `t_b860fa01` install are different
questions; they share the device session, not the criterion). Deleting their
branches today would orphan `7e0acc9` and `a399c55`.

## Ce qui doit attendre elo

Both remaining blocks are human/hardware gates, verified on this host on
2026-11-16:

- `/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe`
  → *No such file or directory* (the Plutonium disk is still not mounted).
- `/tmp/opencode/t6` → absent (port APK/ELF extraction gone).
- `adb devices` → empty list (no paired device; note: this command started a
  local adb server, nothing else was sent).

| Card | Human gesture | Order of magnitude | Then |
|---|---|---|---|
| `t_b26aceda` | Re-authorize this machine on the phone: USB cable + accept "Allow USB debugging", **or** toggle wireless debugging and `adb pair` with the 6-digit code (the handoff traced the failure to `~/.android/adbkey` regenerated on 2026-11-14 03:14, `SSLV3_ALERT_CERTIFICATE_UNKNOWN`). Then lend the phone with the game closed. | ~2 min of elo + ~10 min of phone time (README §1–§4: prepare → push → launch 1 → full app close → launch 2 → `check.py` = PASS). | Unblock `t_b26aceda`; it is then dispatchable to an agent while the phone stays paired. |
| `t_d410a63a` | Either mount the Plutonium disk (PC route: `tools/probe/panel.sh` on a throw-away profile, three screenshots + which physical input moves the marker for 5 buttons), or the same phone session as above with the panel probe build. | PC: one mount, ~15 min of play-through by elo (an agent cannot press the buttons). Phone: ~15 min of elo with a pad, same session. | Step 3 of its handoff (replace `bindings()` by the measured mapping) becomes a normal coder card. |

Recommended batching: **one** phone session for `t_b26aceda`, `t_d410a63a`, the
`t_fcd495cd` panel-scale probe and whatever probe `t_b860fa01` ships, so elo
pairs the phone once. Wait for `t_b860fa01` to finish first: if it finds a
self-declaring route, the persistence run should test that route too.

## How many of the three actually block the project

**Zero block current dispatchable work.** `t_c850ac89` is already being carried
by `t_2007d793` + `t_e05f45cf`; the code of the other two is finished and only
waits for integration (one card, above). What they do gate is the **final
acceptance on Android** (AGENTS.md: the port is the acceptance target): the
persistence survival-after-relaunch (`t_b26aceda`) and an engine-drawn panel
(`t_d410a63a`) are both required before v1 can be called done, and both need
elo with the phone (or the PC disk), not an agent.

## Unverified

- That `7e0acc9` leaves `mod.iwd` byte-identical (`e7741373…`): claimed in the
  card's handoff; not rebuilt here (no build run in this read-only triage). The
  proposed integration card makes it a success condition.
- `tools/test_roundtrip` on either branch: not run (`artifacts/` is absent in the
  `t_d410a63a` worktree; the handoff reports 282 stock-oracle fixture errors for
  that external reason).
- The phone's current pairing state beyond "no device in `adb devices`": not
  probed over the LAN (no mDNS/TLS attempt was made).
- Whether `t_2007d793` will finish green: it was running during this audit
  (`M tools/lib/gsc_offline.js`); the archive recommendation for `t_c850ac89`
  does not depend on its outcome, since the branch and worktree are kept.
