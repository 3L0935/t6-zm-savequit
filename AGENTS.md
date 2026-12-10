# AGENTS.md — t6-zm-savequit

Contribution rules, for people and coding agents alike. Read this before
touching anything.

## Objective

Ship a **Save & Quit** for BO2 Zombies solo (Plutonium T6 on PC, T6Requiem on
Android). v1 saves at the inter-round boundary and restores the same map at the
start of that round.

## Language

Code, commits and docs in the repo are in **English**.

## Ground truth

`research/RECON.md` holds the verified paths, hashes and findings, and
`research/README.md` indexes the topic documents. Update them when you learn
something factual; never let a claim live only in a chat or an issue.

Machine paths are never written in the repo. Docs use placeholders; your real
values go in a gitignored `.t6paths` at the repo root (copy
`.t6paths.example`), read by `tools/lib/local_paths.{sh,py}`. The environment
overrides that file.

| Placeholder | Meaning | `.t6paths` key |
|---|---|---|
| `<BO2>` | BO2 game folder (`zone/`, `players/`) | `T6_GAME_DATA_ROOT` |
| `<PLUTONIUM>` | Plutonium's own folder (`%LOCALAPPDATA%\Plutonium` on Windows) | `T6_PLUTONIUM_PREFIX`; `T6_STORAGE_ROOT` is its `storage/t6`, `T6_MODS_DIR` its `storage/t6/mods` |
| `<PLUTONIUM_ROOT>` | the folder (or Wine prefix) that holds Plutonium | `T6_PLUTONIUM_PREFIX` |
| `<APK>` | a disposable T6Requiem APK extraction | `T6_APK_EXTRACT` |
| `<EVIDENCE>`, `<SCRATCH>`, `<T6_SCRATCH>`, `<AGENT_CACHE>`, `<WORKTREE>`, `<REQUIEM_DLC5>`, `<STEAMAPPS>`, `<GAMES_DISK>`, `<PLUTONIUM_DISK>` | folders of the machine an old report was written on | none |

Evidence files under `research/evidence/` whose sha256 is cited elsewhere keep
their original bytes: rewriting them would break the cited digest.

Treat the game data, the Plutonium client (`<PLUTONIUM>/games/t6zm.exe`, sha256
`2aff340f…`, `research/RECON.md` §1.1) and `storage/t6` as read-only. Write
there only for a test run you planned; work in this repo and copy assets in.
`tools/lib/path_guard.sh` refuses writes under the configured roots.

## Evidence discipline

- A claim about the engine needs a symbol, a decompiled body, a log line or a
  byte offset. No "probably", no memory of how BO2 "usually" works.
- Cite the artifact (file + symbol/offset/digest) in `research/`.
- T6 is 32-bit x86 on PC and the mobile build is a recompiled aarch64 ELF with
  symbols: state which one a finding comes from.
- Anything unverified goes in a section literally named `Unverified`.

## Scope discipline

- v1 is **solo zombies, inter-round save**. Anything that drifts (co-op, Grief,
  mid-round saves) goes in `notes/BACKLOG.md`, not in code. Modded maps are in
  scope: generic restore first, optional per-map adapter when a map needs it.
- The **Android port is the acceptance target**; PC is the development target.
  Do not call a feature done on PC alone.
- Prefer a data/GSC solution that runs on both PC and Android over a native
  patch. A native patch must be justified by a blocker found on the data route.

## Code rules

- GSC lives in `mod/`, one file per concern, no 800-line script.
- Every save field is declared in one place (the schema) and covered by a
  round-trip test in `tools/` that runs without launching the game
  (`tools/test_roundtrip`).
- Every qualified stock call is declared in `tools/lib/mod_stock_refs.tsv`;
  the Android builtin guard checks it.
- Before merging, bring your branch up to date with `main` and rebuild
  (`tools/build_mod.sh --compile-gsc`): the guards must run against current
  tooling.
- No secrets, no tokens, no credentials.

## Reporting

A change or a research note states what was learned or produced, where the
evidence is, and what remains open. A research note that ends in "it depends"
lists the next three experiments.

## One topic, one document

Each research topic has one file in `research/`. Extend it rather than writing a
competing one; two people editing the same document at once should agree first.
If a document is superseded, say so at its top instead of leaving a promise of
future work.
