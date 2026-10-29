# Backlog

Out-of-scope findings and deferred decisions. Nothing here is coded without an
explicit GO.

## Deferred by the user (2026-10-29)

- **Pause-menu surface.** The native pause menu's Quit cannot be scripted: no
  builtin observes it, the menu is LUI, and the server script VM is frozen while
  the pause is up (`research/gsc-input-and-pause.md` §3–4). v1 keeps the stock
  Quit and puts both the save entry and the Saved Games list behind an in-world
  interaction (SPEC §3.5). A native hook that turns the pause Quit into Save &
  Quit is a v2 candidate, to be judged on its measured cost and on its fragility
  across Plutonium and port updates (`research/native-pause-hook.md`, task
  378bed41).
- **A directional mapping for the panel.** No T6 builtin reads a direction, dpad
  or axis on either target; the panel runs on a one-bit carousel over gameplay
  buttons. `mod/_savequit_input.gsc` is the single table to change if a
  directional is ever proven.
- **Rage-quit window.** Quitting during a round keeps the save from the last
  inter-round boundary, so a player can leave a dying run and reload at the
  start of the round. Accepted for v1, closed later if ever. A fix would need a
  grace window after the round start during which the save is not yet valid,
  which costs a full round replay on any legitimate crash.
- **Real unlink of save files.** T6 exposes no delete primitive. Tombstoning
  covers the product need; deleting from disk would require a native hook on PC
  (and a different one on Android). Only worth it if storage ever matters,
  which it does not at the current sizes.

## Open, not blocking

- `tools/gsc_sources.py:175` does not save the manifest immediately if an export
  is malformed and raises, so the failure path can lose the manifest while the
  doc claims it is preserved. Raised by the review of the GSC sources task, kept
  as minor debt.
- Whether T6 zombies has a voluntary end-of-match path at all (exfill-style).
  If it does, it counts as a game over.
