# BO1 (T5) reference: BlackOpsGameSaves

Source: <https://github.com/MidgetBlaster/BlackOpsGameSaves>, README read 2026-10-29.
Scope: reference only. Nothing here is a dependency, nothing was executed.

## What it is

A Windows manager for **Call of Duty: Black Ops (T5) Zombies** checkpoints. It
copies the **engine's in-memory checkpoint** to disk after a round, and later
re-injects a chosen checkpoint to resume the match. It also ships a small GSC
mod (`mod.ff` + `checkpoint.cfg`) that the manager drives with `exec`.

## Why it matters: it is a different route than ours

It does **not** serialise game state from GSC. It captures the engine's own save
buffer, which the README describes as retaining *"the engine's server script VM,
including saved level flags, map variables and threads"*. That is a real engine
save, not a replay of consequences.

The mechanics, from the README:

- an external process with admin rights reads the game's memory: "the save
  pointers, buffer header, and map identity", resolved through code signatures in
  `memory_signatures.json`, checked against a live checkpoint before any write;
- the buffer is written to disk after a round (default timing), with alternatives
  "Round Transitions" and "Start of Round";
- resuming asks the game to re-load that buffer, then patches a few client-side
  things that the server VM does not carry (equipped weapon per player, map power
  flag, Ascension vision, FoV, strafe speed);
- the GSC side is small: `exec checkpoint.cfg`, a mod.ff, and per-map adapters for
  client effects.

It also proves the **save trigger taxonomy** we were guessing at: end of round,
round transition, start of round are distinct, and end-of-round is the default
because it is the consistent one.

## What transfers to T6

1. **A schema reference.** Their saved checkpoint carries level flags, map
   variables and threads, plus per-player client state. Our v1 field list
   (round, points, kills/downs/headshots, weapons + ammo, perks, equipment,
   position, doors, power, craftables) is a subset of the same shape.
2. **The trigger decision.** "End of completed round" is validated as the sane
   instant, matching what we derived from `_zm.gsc`.
3. **The adapter pattern.** Server-side state restored by the engine, client-side
   leftovers patched per map by GSC. That is exactly our per-map adapter model,
   and it tells us what those adapters usually have to fix (vision, weapon in
   hand, power-gated effects).
4. **A question worth asking of T6:** does the zombies build ever *populate* a
   checkpoint buffer? T6 ships the readers (`G_PreLoadGame`, `VerifySaveGame`,
   `G_LoadMainState`, `G_LoadLevelState`) and no identified writer. If a buffer is
   nevertheless filled at some point, capturing it would beat our replay. Nobody
   has checked this.

## What does not transfer

- **The external process.** Reading and writing another process's memory is a
  Windows technique. On the Android port there is no equivalent we can ship:
  it would need root, or a patched game binary. So this route is PC-only by
  construction, and the port keeps needing either the `cmdexec` chain or a
  native patch inside the ELF.
- **Their address map.** Signature-resolved for one tested `BlackOps.exe`
  (SHA-256 `1141278c…`), T5 only. Nothing there applies to T6.
- **Co-op.** Their README still calls co-op restore unverified with the same host
  and players. We are solo-only, so it does not block us, but it sets expectations.

## Consequence for us

Our approach stays the same: replay the consequences from GSC with a chunked
save in the mod's own config. This reference does not replace it; it confirms the
field list, the save instant, and the per-map adapter shape, and it adds one new
question worth a cheap look: whether T6 ever materialises an engine checkpoint we
could simply capture.
