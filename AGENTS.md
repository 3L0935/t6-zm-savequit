# AGENTS.md — t6-zm-savequit

Rules for every agent of this project. Read this before touching anything.

## Objective

Ship a **Save & Quit** for BO2 Zombies solo (Plutonium T6), then evaluate the
same feature on the Android port (T6Requiem). v1 saves at the inter-round
boundary and restores the same map at the start of that round.

## Language

Code, commits, docs in the repo: **English**. Reports to the user: **French**.

## Ground truth

`research/RECON.md` holds the verified paths, hashes and findings. Update it
when you learn something factual; never let a claim live only in a chat message.

Host paths are never written in the repo. Docs use placeholders; the real
values live in the gitignored `.t6paths` at the repo root (keys listed in
`.t6paths.example`, read by `tools/lib/local_paths.{sh,py}`):

| Placeholder | Meaning | `.t6paths` key |
|---|---|---|
| `<BO2>` | game data folder (`zone/`, `players/`) | `T6_GAME_DATA_ROOT` |
| `<WINE_PREFIX>` | Wine prefix holding Plutonium | `T6_PLUTONIUM_PREFIX` |
| `<PLUTONIUM>` | `<WINE_PREFIX>/drive_c/users/<user>/AppData/Local/Plutonium` | `T6_MODS_DIR` is its `storage/t6/mods` |
| `<APK>` | disposable T6Requiem APK extraction | `T6_APK_EXTRACT` |
| `<EVIDENCE>`, `<AGENT_CACHE>`, `<WORKTREE>`, `<SCRATCH>`, `<T6_SCRATCH>`, `<REQUIEM_DLC5>`, `<STEAMAPPS>`, `<GAMES_DISK>`, `<PLUTONIUM_DISK>` | host-only folders cited by old reports | none |

Evidence files whose sha256 is cited elsewhere keep their original bytes,
host paths included: rewriting them would break the cited digest.

- Game data (read-only): `<BO2>`
- Plutonium client exe (read-only): `<PLUTONIUM>/games/t6zm.exe`
  (sha256 `2aff340f…`, see `research/RECON.md` §1.1)
- Prefix + mods + scripts (read-only for agents):
  `<PLUTONIUM>/storage/t6`
- Android port extraction: `<APK>` (disposable, re-extractable)

Never write into the game install, the prefix, or `storage/t6` outside an
explicitly planned test run. Work in this repo; copy assets in.

## Evidence discipline

- A claim about the engine needs a symbol, a decompiled body, a log line or a
  byte offset. No "probably", no memory of how BO2 "usually" works.
- Cite the artifact (file + symbol/offset/digest) in `research/`.
- T6 is 32-bit x86 on PC and the mobile build is a recompiled aarch64 ELF with
  symbols: state which one a finding comes from.
- Anything unverified goes in a section literally named `Unverified`.

## Scope discipline

- v1 is **solo zombies, inter-round save**. Anything that drifts (co-op, Grief,
  mid-round saves) is written in `notes/BACKLOG.md`, not coded. Modded maps are
  in scope: generic restore first, optional per-map adapter when a map needs it.
- The **Android port is the acceptance target**; PC is the development target.
  Do not call a feature done on PC alone.
- Prefer a data/GSC solution that runs on both PC and Android over a native
  patch. A native patch must be justified by a blocker found on the data route.

## Code rules

- GSC lives in `mod/`, one file per concern, no 800-line script.
- Every save field must be declared in one place (the schema) and covered by a
  round-trip test in `tools/` that runs without launching the game.
- No secrets, no tokens, no credentials.

## Reporting

Each task closes with a comment stating: what was learned/produced, the evidence
path, what remains open. A research task that returns "it depends" without a
list of the next three experiments is a failed task.

## Merge tasks

A merge worktree is cut from `main` at the moment the code task finished, so it
can be older than the current `main`. **Merge `main` into the merge branch and
re-run the build before advancing `main`**, otherwise the guard builds against
stale tooling and fails for the wrong reason (this happened twice: `mod/` absent
from git, then the OAT/gsc-tool discovery path missing).

## Documents have one owner

Two tasks must never write the same research file: it produces two competing
versions, and a reviewer judging one of them against a scope the other now
covers. Before starting, check `research/` and claim a filename by mentioning it
in the task brief. If a document is superseded, say so at its top instead of
leaving a promise of future work.
