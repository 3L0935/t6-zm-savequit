# Save lifecycle: blockers, integration contracts, acceptance protocol

Task c374c500, audited 2026-10-29 in branch `timon/task/c374c500-...` based on
`915a9f8`; prerequisite states re-checked against `main` at `d87b9cc`.
This document is a source audit and a proposed lab protocol. It is **not**
runtime acceptance and claims no in-game result. No game install, Plutonium
prefix, installed script, save slot or Android device was modified by this task.

Owner: task c374c500 only.

## Prerequisite state (re-checked 2026-10-29)

| Task | Deliverable | Status seen | Integration SHA |
|---|---|---|---|
| fb74dac5 | Real boundary capture | IN_PROGRESS, no commit beyond `915a9f8` | none |
| 41237448 | GSC Saved Games panel + pause action | BLOCKED, only `6ef995e` (prerequisite doc) | none |
| ae6e2c8a | Installer / packaging | DONE | merged as `d87b9cc` (`1af9e54`) |

The panel task is blocked on an unresolved arbitration (lobby context and
whether GSC input/render runs before a host exists). Its own document,
`research/saved-games-panel.md`, states that no panel exists and that the
lobby context is unproven. The capture task has produced no branch commit, so
there is no snapshot function to call. The installer is merged but nothing in
its merge constitutes lifecycle acceptance: it deploys files, it does not
exercise quit, down/revive or game over.

Consequence: the checkout under audit cannot satisfy the task criteria. Its
`mod/main.gsc::main` and `init` are empty, and `mod/README.md` explicitly
excludes capture, round hooks, map replay and a menu.

## Verified repository state

Hashes at `a9344a0` (branch head, based on `915a9f8`):

- `mod/main.gsc`: `325cd6f9bbcb5b2da8bfe4783d2cad34cccb6891328e274edae6a8310eec699d`
  (23 lines, `main` and `init` empty).
- `mod/README.md`: `a03e86cb005204be597e078554f78029322d6827c668b07f54e3768ecd00cc4d`
  (states: storage library only, not a playable release).
- `mod/_savequit_store.gsc`:
  `322e5e7dc82f26cc05aa25b9c7e7f8f200c09d866656682a1dace9ced7f3e96a`.
  `destroy` applies `clear_plan`, publishing a dead generation marker before
  clearing chunks, metadata and slot identity. `discard_pending` preserves a
  live committed marker and removes only pending data. Neither installs an
  event listener.
- `research/frontend-menu.md` §2 and Unverified document the PC menu-response
  source witness only; the Android downstream callback, package loading and
  controller execution are unverified. That is not enough to choose a portable
  final-death or direct-return callback.

These are facts about project source, not about engine behavior. PC findings
concern 32-bit x86; the Android guest is a distinct recompiled AArch64 target.

## Offline contract versus acceptance

Two different things must not be conflated when this task is reported.

**Offline contract (green, provable without the game):**

- one field registry in `mod/_savequit_schema.gsc`, driving both writer and
  reader;
- `serialize -> deserialize -> compare` round trip in `tools/test_roundtrip`,
  runnable with synthetic data;
- version field plus refusal of a mismatching schema instead of a partial load;
- loud failure: missing field or unknown craftable id aborts the load;
- store publication order (identity, metadata, chunks, then marker) and
  `destroy` tombstone ordering;
- installer unit tests and `gsc-tool` compilation of every script.

All of that can be, and is, checked in `mod/` and `tools/` today. It proves the
save format, not the game.

**Acceptance (red, absent):**

- the pause Quit action in the real game publishes a snapshot and returns to
  the main menu directly, no scoreboard, no intermission;
- a voluntary quit survives a cold restart and resumes at the same map/round;
- a down followed by Quick Revive or a revive leaves every save key unchanged;
- a final death publishes the tombstone, and after restart the save is absent
  from the list and refused by the loader;
- an application kill mid-round does not destroy the committed save;
- each of the above is shown with screenshots/video, config excerpts and
  ordered logs, on PC **then** on Android.

No item in the second list exists. Offline tests must never be presented as
partial acceptance.

## Required integration contracts

These are the interfaces this task needs before experiment 2 can start.

From the capture task (fb74dac5):

1. A callable entry, invoked only at the inter-round boundary, that returns a
   complete state tree covering **every** field declared in
   `_savequit_schema.gsc`. Missing fields must be reported, never defaulted.
2. A positive signal that the boundary actually fired (round transition plus a
   log marker), so a saved state cannot be produced mid-round.
3. The explicit numeric conversion used per field (integer vs decimal string),
   especially coordinates.
4. The same entry compiled and reachable on PC and Android, with its deployed
   path and log line format.
5. Round-one semantics left to the store: the capture returns a snapshot, the
   caller chooses `pending`.

From the panel task (41237448):

1. The actual pause-menu hook that replaces Quit, with its verified scope on
   each target (this task will not invent a pause callback).
2. A callback `on_save_and_quit` that: obtains the current map identity, calls
   `write`/`promote` with the capture snapshot, inspects the return value, and
   returns to the main menu **directly** only on success.
3. On failure: no menu transition, player stays in the match, `level.sq_error`
   is surfaced through the panel's safe UI.
4. No call to `destroy` from any menu, panel close, back action or disconnect.
5. A direct-return primitive that does not pass through scoreboard or
   intermission, proven on both targets.

From the installer (ae6e2c8a), already available: `tools/install_savequit.py`
plus `tools/install_save_keys.py` declaring the archived dvar pool. Its merge
at `d87b9cc` fixes only file deployment; the run still needs a planned lab.

## Lab state

`research/round-gate-android.md` documents the only Android setup with a known
reproduction path: Samsung SM-F971B, package `com.t6requiem.bo2arm`, game root
`/sdcard/Emu/pluto_t6_full_game`, Town/Survival, GSC built with `gsc-tool` T6 PC
bytecode. Config was backed up, sha256
`d4e6b0b69b3c798a3f9d3bdc8a3e740870c591efde52461b3de418a4d1997f11`, then
restored; the loose probe script was removed afterwards.

That precedent neither reserves the phone nor authorises concurrent writes.
No runtime reservation exists for this wake. Before a planned run, these exact
paths must be named and backed up:

- PC: `.../Plutonium/storage/t6/scripts/zm/` (deployed bytecode),
  `.../Plutonium/storage/t6/players/config_zm.cfg`, `.../Plutonium/storage/t6/mods/`;
  game data under `/home/elo/SSD2TB/Games/pluto_t6_full_game` stays read-only.
- Android: `/sdcard/Emu/pluto_t6_full_game/scripts/zm/`,
  `/sdcard/Emu/pluto_t6_full_game/players/config_zm.cfg`,
  `/sdcard/Emu/pluto_t6_full_game/mods/`, log `t6requiem_log.txt`, and the
  mod log `mods/<probe>/games_mp.log`.

## Unverified

- Exact final-match-ending notification, its ordering against Quick Revive and
  the death/revive script paths, on each target.
- The supported custom-map voluntary-ending (exfill) route and its callback.
- Pause Quit replacement, safe direct return without intermission, and config
  flush before leaving.
- Whether GSC input/render exists in the pre-host lobby at all (panel blocker).
- Real capture integration, and all three lifecycle outcomes.
- Lab/device access and the prerequisite branch containing these integrations.

## Next three experiments

Exactly three, in this order. Experiments 2 and 3 are blocked until the
contracts above are delivered.

1. **Static check of death notifications, then one controlled probe.**
   On the extracted scripts (PC zone/source witness and the Android guest
   extraction), locate and cite the notifications/callbacks for down, revive,
   Quick Revive and final death, with file plus symbol/offset/line, separately
   per target. Deduce the one candidate match-ending transition. Only then run
   one controlled PC probe that performs down+revive, final death, and a
   supported voluntary match-ending exit, recording each notification with
   timestamps; confirm the candidate fires for final death only. No destructive
   write during this experiment.
2. **Integrate the real snapshot and the panel callback; verify commit before
   the direct return.** On the prerequisite branch, take the capture snapshot
   and the panel's `on_save_and_quit`, seed a committed boundary save, then
   choose Save & Quit. Assert, in order: write returns a value, the committed
   marker and metadata are visible, and only then does the game return to the
   main menu without scoreboard or intermission. Then inject a write failure
   (no free slot or refused write): the player must remain in the match with
   the diagnostic shown.
3. **Prove the three lifecycle paths separately, after restart, PC then
   Android.** From independent identical baselines: (a) voluntary quit, cold
   restart, save present and resumes at the same map/round; (b) down then Quick
   Revive/revive, all save keys unchanged before and after restart; (c) final
   death, tombstone published, save absent from the list and rejected by the
   loader after restart. Also cover app kill mid-round (committed save intact)
   and a no-saving run (existing save untouched). Retain screenshots/video,
   config excerpts and ordered logs per target.

## Exit criteria for this task

This task moves out of BLOCKED only when experiments 2 and 3 produce the PC and
Android evidence above. A merged capture, panel or installer branch without
that evidence leaves it BLOCKED.
