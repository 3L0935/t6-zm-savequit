# Mod log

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

## 2026-10-29 — Android port static compatibility audit

- Applied the mod-any-game source-of-truth and journal workflow within this
  research task; reused the installed APK and existing recon instead of
  installing a loader or changing the game. Route remains compiled data/GSC.
- Android is the acceptance target. Binary identities, loader/IO symbols,
  the server println VM mismatch candidate and profile/config write paths
  are documented in `research/android-port.md` and indexed in RECON §6.
- No mod launch, phone input, installation, dependency change or profile
  mutation occurred. Package compatibility and actual persistence remain
  runtime acceptance gates; the report specifies the next three experiments.
