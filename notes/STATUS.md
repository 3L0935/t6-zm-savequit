# Status — paused 2026-10-29 10:30, resumes 15:00

Codex quota exhausted. Every pending task is scheduled for 15:00 and set with
`fallback_backend_override: none`, so nothing can silently run on the deepseek
fallback. Two owl missions were in flight when we stopped; their worktrees keep
whatever they wrote and can be committed on resume.

## What is proven

| Question | Answer | Evidence |
|---|---|---|
| Is the round lifecycle script-controlled? | Yes. `_zm.gsc` decompiled, 5425 lines | `artifacts/gsc-sources-v2/` (task 4d4a9f94) |
| Can we start a match at round N? | Yes, natively: `level.start_round = getgametypesetting("startRound")` | `_zm.gsc:835-836` |
| Is there a hold before the first spawn? | Yes, a script flag: `flag_wait("start_zombie_round_logic")` | `_zm.gsc:933` |
| Round hooks | `level notify("start_of_round")` 3460, `end_of_round` 3477 | `_zm.gsc` |
| Can a script write a file? | **Almost certainly no, and not on the port.** `openfile`, `closefile` and `freadln` all resolve to the same handler `0x3941cc` on the guest ELF, which is the shared stub used by clearly unimplemented builtins. `freadln` is the only read, there is no write builtin at all. | `research/evidence/guest-builtins.json`, `pc-builtin-candidates.json` (task a6f69a53 wip commit 6da897b) |
| Is there another persistence primitive? | **Lead, unproven:** `setsaveddvar` exists in `client_functions` with a distinct, real handler `0x68d334` on the guest ELF. A "saved dvar" is written into the player profile by the engine, which would give persistence without any file IO. Also present: Plutonium's `cmdexec`, `setclientdvar`, `getdetour`/`replacefunc`. | same evidence, `guest-pluto-builtins.json` |
| Can a mod build and deploy? | Yes, PC path validated | `tools/`, merge `371724e` |

## Open, in priority order

1. **Persistence primitive.** The file route looks dead (see above). New first
   candidate: `setsaveddvar`, i.e. persist the save inside the player profile
   instead of a file. Must be verified in this order: does a saved dvar survive
   a relaunch on PC, does it survive on the port, what are the size limits, and
   when does the engine flush it (an app kill before the flush loses the save).
   If both routes fail, the fallback is a native hook.
2. **Mod installation on the Android port: ANSWERED.** `<BO2 root>/mods` with a
   toggle, `<BO2 root>/scripts/zm/` for raw scripts (active when hosting). We
   ship a mod. Remaining unknown: whether the port reads the same `mod.json` +
   `mod.ff` + `mod.iwd` shape as the PC.
3. **Menu feasibility** (`.menu` asset vs GSC HUD). UX risk, not a blocker.
4. Per-map data: doors, craftables, power. Long tail, no unknowns.

## Platform constraints to respect from now on

- Mobile is the acceptance target, PC is the dev target.
- No `PrintLine` in shipped code (crashes the port). Diagnostics via HUD, dvars,
  or the save file.
- The port does not load uncompiled GSC: ship a compiled fastfile.
- Save writes must be atomic; an app kill is not a game over.

## Next action at 15:00

Not a Kanban task: build the write probe and run it once. Everything downstream
(the schema, the native-hook decision, the port strategy) is waiting on that one
bit.
