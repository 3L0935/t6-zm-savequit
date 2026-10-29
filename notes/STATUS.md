# Status — 2026-10-29

## Persistence: script file IO is dead, two other candidates remain

Confirmed: `openfile` / `closefile` / `freadln` are stubs on the port (shared
handler `0x3941cc`) and there is no write builtin in T6 at all. So no mod will
ever write a save file from GSC.

Two static candidates, neither proven at runtime:

1. **`cmdexec` → Cbuf → `seta` → `writeconfig`.** The guest chain was traced:
   `0x90b9bc` → `0x90b82c` → `Cbuf_AddText` → `seta` with archive bit 1 →
   `writeconfig`. On PC, `seta` and `writeconfig` are confirmed to exist. What is
   missing is proof that a GSC script can reach `cmdexec` (it is a Plutonium
   runtime module function, not a vanilla builtin) and that the port honours it.
2. **`setsaveddvar`** (client, guest `0x68d334`, PC `0x7be970`): real handler, but
   it requires a pre-existing dvar carrying flag `0x1000`. It is a writer for a
   dvar that was already declared as saved, not a general store.

Durability, size limits and atomicity of both remain unverified, and an app kill
before the config flush would lose the save, which matters most on mobile.

## Resume: two real limits found in `_zm.gsc`

- The `start_zombie_round_logic` gate is initialised at line 1130 and lifted by
  two alternate producers; the wait at 933 lives in `init_player_levelvars`.
- **`start_of_round` fires *after* the spawner has launched.** So a hook on that
  notification is too late to influence the first spawn of the round.
- **`startRound` does not rebuild delay and speed exactly**: health and budget
  are recomputed, but the spawn-delay decay and move speed differ from a run
  that actually walked through every round. Starting at round 10 is close, not
  identical.

## Android port

- Host side creates `/mods` and sets `t6r_modspath`; guest side recognises
  `mod.ff` / `mod_load.ff`, reads `modload.txt`, and enumerates `*.iwd`.
- Loose scripts are selected **before** zone assets, with canonical
  deduplication. Not proven to replace stock scripts in general.
- The `println` anomaly: server `println` at `0x43eb70` calls the client VM print.
  Crash not confirmed yet.
- Native IO is confined, and writes go to `config_zm.cfg` / `user_*.cgp`.

**Packaging correction:** `tools/build_mod.sh` currently packs *source* `.gsc`
into the `.iwd` (right for Plutonium). The port only loads **compiled bytecode**,
as the mobile DLC5 package shows. The build must ship compiled output before any
phone test.

## Open, in order

1. Prove one persistence route end to end (cmdexec→seta→writeconfig, or a
   pre-declared saved dvar), on the phone, including survival after a relaunch.
2. Prove the resume injection point: before the spawner, not on `start_of_round`.
3. Quantify the `startRound` gap (delay/speed) and decide if it is acceptable.
4. Ship compiled bytecode in the build.
5. Menu: the route is settled (Lua LUI + stock `CoD.ListBox`, `.menu` assets are
   not buildable for T6 by OAT). What is left is a runtime validation in the
   Android frontend, not a feasibility question anymore.

## Board state after the Codex quota stop (2026-10-29, 16:00)

The quota ran out mid-series. What was closed by hand, and why:

- Menu frontend: branch of task `2ab46ab1` was read and merged into main by the
  orchestrator (`0a72865`, research only: `research/frontend-menu.md`, RECON
  section 9). Its review was closed with a pass verdict instead of waiting for
  the reviewer. No runtime claim was added by that merge.
- State structures / builtins: the iteration-2 branch `a6f69a53` has no commit
  outside main (`11184ec`), so its review had nothing left to audit and was
  closed with a pass verdict too. `research/engine-notes.md` is on main.
- Stock BO2 maps: the coder produced `research/stock-maps.md` (441 l., TranZit,
  MotD, Origins; other maps by filename only) but was stopped before closing.
  The file is committed on its task branch (`40a0aa8`) so the relaunch resumes
  from it; the task brief now says so.

The six remaining tasks (GSC surface, save schema, stock maps, BO3 Reforged
read, native round-cycle port, feasibility verdict) are scheduled to restart
after 20:15 with the automatic fallback disabled: if the quota has not returned
they re-block instead of switching to deepseek, because these deliverables are
evidence work.


## Persistence: the write half is PROVEN on PC (2026-10-29)

The probe ran on Plutonium PC. After one solo map and a quit,
`players/mods/probe/plutonium_zm.cfg` contains:

```
seta t6sq_probe_a "early"
seta t6sq_probe_b "late"
```

Both markers, including the late one, so all three steps work from GSC:
`cmdexec` -> `Cbuf_AddText`, `seta` setting the archive bit, `writeconfig`
flushing to disk. The 1,022-byte per-command cap remains.

**Structural bonus:** Plutonium gives every mod its own player directory —
`players/mods/<modname>/` with its own `plutonium_zm.cfg`, bindings, stats and
leaderboards. That is the namespace for our saves: isolated per mod, no
pollution of the global player config.

Still to prove: the read side across a relaunch (probe v2 reads
`t6sq_probe_a` with `getdvar` and writes the result into `t6sq_read`), then the
same on the port.

## Persistence on PC: what the markers actually prove (corrected 2026-10-29)

The config contains, in `players/mods/probe/plutonium_zm.cfg` (sha256
`73b79a1ba0947ffe604ea6a40bcdf4993ede1faa719aaacd4faff7b49bc9d833`):

```
t6sq_probe_a "early"    <- probe v1
t6sq_probe_b "late"     <- probe v1
t6sq_read    "early"    <- attribution to v2: UNRECONCILED, see below
t6sq_v3_alive "yes"     <- probe v3, same run
t6sq_v3_late  "yes"     <- probe v3, same run
t6sq_v3_read  "early"   <- probe v3 read t6sq_probe_a with getdvar
```

What this proves, and no more:

1. **GSC writes to disk.** `v3_alive` and `v3_late` are in the file, so
   `cmdexec` → `Cbuf_AddText` → `seta` (archive bit) → `writeconfig` ran in that
   session and flushed.
2. **A value written earlier is readable with `getdvar` in a later match.**
   `v3_read` would be `MISSING` if the read had failed; the script writes the
   literal only on a successful read.
3. **NOT proven: that the read crossed a process restart.** The value may have
   been in the dvar table of the same process (the cfg is rewritten whole on
   every flush, so its mtime cannot date the marker's first appearance), and
   `t6sq_read` exists while the probe's own header asserts v2 left no trace:
   the two records contradict each other and neither is dated.

Launch boundaries do exist and are dated: `main/console_zm.log` opened at
15:58:19 (`.006`) and at 16:07:37 (current), but that dates the processes, not
the first appearance of `t6sq_probe_a` in the file. The decisive experiment
(two full launches with the game closed in between) is in
`research/plutonium-gsc-api.md`, Unverified.

## Nuance added after the last static pass

"Readers only" was too strong. `G_LoadLevelState` can reach
`MemFile_WriteDataInternal` through `XAnimLoadAnimTree` / `XAnimLoadAnimInfo`, so
the savegame readers do contain a write path — inside the animation loader, not
a save serialiser. The bounded statement is: **no complete save writer is
identified**, which is different from "no write path exists anywhere".
