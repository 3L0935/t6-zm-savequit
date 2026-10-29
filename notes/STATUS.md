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
| Can a script write a file? | **Unknown. This is the gate.** | `openfile`/`closefile` builtins exist, `Scr_ReadFile` exists, `FS_WriteFile` exists in engine, no `writefile` name |
| Can a mod build and deploy? | Yes, PC path validated | `tools/`, merge `371724e` |

## Open, in priority order

1. **Write primitive (blocks everything).** PC or mobile, script or native.
   Proposed decisive experiment: a three-line probe mod that opens a file for
   writing at map start and checks whether the file appears. Needs one game run.
2. **Mod installation on the Android port.** Where, in what form, loaded at
   launch? No mod route = no mobile target.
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
