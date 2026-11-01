# Buried's time bomb: the stock save/restore the game already ships

Owner: Capri, 2026-11-01. Reference reading for the Save & Quit project, not
code to port.

## Where it lives and how it was read

`maps/mp/zombies/_zm_weap_time_bomb.gsc` inside `zm_buried_patch.ff`
(`zone/all/`, read-only game data). Extracted with the repo's own pipeline:

```sh
tools/extract_ff.sh --unlinker ~/.local/share/t6-savequit/tools/oat/Unlinker \
  --output <tmp> --search-path <zone/all> <zone/all>/zm_buried_patch.ff
gsc-tool -m decomp -g t6 -s pc _zm_weap_time_bomb.gsc
```

Unlinker 0.34.0 finished with 0 warnings and 0 errors; the decompiled body is
2,087 lines. Line references below are to that decompilation. The extracted
artifacts stay outside git, like every other game file in this repo.

This is **the only stock implementation in T6 of "put the world back the way it
was"**. It is not a Save & Quit: it rewinds within one session, and it only
covers one map, but it is written by the people who own the engine contract.

## What it saves

`time_bomb_saves_data` fills `level.time_bomb_save_data` in two blocks.

**Global** (`time_bomb_saves_global_data`, ~316):

| Field | Why it matters here |
|---|---|
| `n_time_id = gettime()` | Session-local uptime, never a wall clock. The bomb can only rewind inside one process — which is exactly the limit Moon's time-scaled zombies will hit. |
| `round_number` | The round being restored to. |
| `round_initialized` | Whether the round had finished initialising; the restore decrements the target round when set. |
| `round_type` | Which enemy set the round uses, and therefore which enemy save/respawn functions run. |
| `enemies` | Per-enemy data via registered per-type functions. |
| `door_states` | Only when the flag `time_bomb_stores_door_state` is set. |
| `custom_data` | Filled by per-map functions registered with `time_bomb_add_custom_func_global_save` / `_restore`. This is the map-specific escape hatch, not a generic field list. |

**Players** (`time_bomb_saves_player_data`, ~478): one entry per player, keyed by
`player getentitynumber()`, filled by `_time_bomb_save_internal`.

## What it restores, and in which order

`time_bomb_restores_saved_data` (~689) is the ordering contract:

1. set `time_bomb_restore_active`, slow all actors, show the overlay;
2. `time_bomb_restores_global_data`, then **wait for `time_bomb_round_killed`**;
3. restore player data;
4. wait for `time_bomb_global_restore_done`;
5. hide overlay, clear the flag, resume actor speed, `notify("time_bomb_detonation_complete")`.

`time_bomb_restores_global_data` (~737) does, in order: change the round if it
differs, **kill every active enemy**, respawn the saved enemies, restore door
states, force any in-flight Pack-a-Punch sequence to end
(`_pack_a_punch_sequence_ends`), close the magic boxes, then run the registered
custom restore functions.

Two things worth stealing outright:

- **End the in-flight interactions before restoring.** PaP and the box are
  closed explicitly, because a half-open machine is exactly the "neither exists
  nor can be completed" state the project bans.
- **Kill before respawn.** Enemies are removed first, then recreated from saved
  data; nothing is patched in place.

`timebomb_change_to_round` (~1190) is a proven way to *set the round and restart
the round machine* inside a live session: it zeroes the round delays, notifies
`end_of_round`, sets `end_round_wait`, recalculates AI health for the target
round, assigns `level.round_number`, calls `setroundsplayed(n)`, waits for
`between_round_over`, then restores the delays. The Save & Quit mod uses the
gametype's `startRound` setting at load instead, which is the right choice for a
map start; this function is the reference if a mid-session round jump is ever
needed.

## How it handles doors — and where it disagrees with us

`_time_bomb_saves_door_states` (~344) walks `getentarray("zombie_door",
"targetname")` and, per trigger, stores `state` (0 or 1) plus, for every member
of `self.doors`, `saved_angles` and `saved_origin`. The key is
`self getentitynumber()` — **session-local**, which is why the bomb cannot
survive a relaunch and our `entity_id` (label plus stable origin) stays the
right identity for us.

`restore_door_state` (~403) is the interesting part. It does **not** call
`_zm_blockers::door_opened`, does not disable triggers, does not notify
`door_opened`, and does not touch flags:

- opening: `rotateto(saved_angles, 0.05)` for rotate models, `notsolid()`,
  `disconnectpaths()`, then `_door_open = 1`, `has_been_opened = 1`,
  `setinvisibletoall()`, `notify("kill_door_think")`;
- closing: `rotateto(og_angles, 0.05)`, `solid()`, `disconnectpaths()`,
  `_door_open = 0`, `has_been_opened = 0`, `setvisibletoall()`,
  `notify("kill_door_think")`, then re-runs `_zm_blockers::door_init()`.

Two discrepancies against `mod/_savequit_restore_doors.gsc` to resolve by
evidence, not by preference:

1. **`disconnectpaths()` in both branches.** Our replay calls `connectpaths()` on
   brush models when opening, following `door_activate`. The stock rewind calls
   `disconnectpaths()` even when it opens a door. One of the two is context
   specific: the bomb restores a world whose paths were already connected, our
   replay restores a fresh map. Do not "align" the code until one of the two
   behaviours is observed on the device.
2. **Visibility and door_think.** The stock sets `setinvisibletoall()` on open
   and kills the door think thread. Our replay does neither. If a restored door
   shows a closed model or keeps its own think running, this is the first place
   to look.

Neither discrepancy invalidates the current implementation: the TranZit run
proved our sequence opens the door physically. What it proves is that a second,
simpler path exists, and the difference deserves a measurement before the
generic adapter copies either one.

## What it does not save (and why that matters)

- No machine placement: perk machines, PaP position, elevator state. Buried
  does not move them; the maps that do (NukeTown, Die Rise, Moon, Shangri-La,
  Shi No Numa) get no help from this reference, because it rewinds within a
  session where placement never changed.
- No craftable part state. Buried's buildables are not in the global block;
  anything map-specific goes through `custom_data`.
- No wall-clock time, so no time-scaled strength.
- Nothing durable: everything lives in `level.time_bomb_save_data`, i.e. in RAM.

## Consequence for the project

- A stock, engine-blessed precedent exists for **door restore by direct field
  assignment plus solidity/visibility toggles**, without the `door_opened`
  chain. That lowers the risk of the door replay path considerably.
- The **ordering** it uses (freeze actors, kill enemies, change round, restore
  world objects, end in-flight interactions, run map hooks) is a template worth
  copying for the generic adapter.
- The **hooks** (`time_bomb_add_custom_func_global_save/_restore`) are the same
  shape as this project's adapters, which is reassuring: per-map custom save
  functions are how the game itself separates the generic contract from map
  specifics.
- Its limits (session-local keys, RAM-only state, no placement, no wall clock)
  are exactly the delta this project has to cover, which is a good sign: the
  hard part the engine does for us is the ordering, not the storage.
