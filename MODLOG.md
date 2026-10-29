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
