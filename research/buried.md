# Buried: mechanics and the stock time bomb

Buried mechanics and capture model, and the stock save/restore the time bomb already ships.

This file merges former standalone research documents, one part each. Section numbers carry the part letter (`§B.3` is section 3 of part B); a bare `§n` inside a part refers to that part. Short aliases defined in a part preamble (for example **AF**, **AL**) keep pointing at the part they name.

| Part | Former file | Subject |
|---|---|---|
| A | `buried-mechanics.md` | Buried mechanics and capture model |
| B | `buried-time-bomb.md` | Buried's time bomb: the stock save/restore the game already ships |

## Part A: Buried mechanics and capture model


Owner: owl. Task d2808547-9666-4dbb-8b71-bb7846df8c01. Static research, 2026-11-05.
No mod changes, deployment or game tests. This expands the Buried row of
[stock-maps.md](stock-maps.md#part-b-stock-bo2-compatibility-beyond-green-run), not its acceptance status.

### Evidence boundary

These are generated sources from **PC T6 x86 stock fastfiles**, not observations
of Android aarch64 execution. `B` below expands to
`artifacts/map-compatibility/source/zm_buried_patch/maps/mp/`; `P` expands to
`artifacts/pc-round-source-recovered/source/patch_zm/`. Line numbers refer to
those files. The input/tool/source hashes and extraction limitations are in
[evidence/map-compatibility-inventory.json](evidence/map-compatibility-inventory.json)
and [gsc-sources.md](gsc-sources.md#part-b-pc-round-source-recovery). Assets are ignored
by git; reproduce the extraction before following these citations in a clean checkout.
No new native REA analysis was necessary: the question concerns available GSC bodies.

### Source-backed findings

| Concern | Observation and exact source | Capture/replay implication (proposal) |
|---|---|---|
| Launch identity | `B/zm_buried.gsc:218-219` assigns default game mode `zclassic`, start location `processing`. `B/zm_buried_classic.gsc:60-75` sets up standard objects for `processing` and starts the classic controllers. `artifacts/map-compatibility/raw/zm_buried_patch/zone_source/zm_buried_patch.zone:62` names `maps/mp/zm_buried.gsc`. | Use map `zm_buried`, mode `zclassic`, location `processing` as the evidenced classic identity. Preserve the actual launch discriminants; do not treat Grief/Turned as aliases. This is script identity, not a tested frontend command. |
| Leroy barrier enumeration | `B/zombies/_zm_ai_sloth.gsc:616-626` enumerates `sloth_barricade` triggers and remembers their target labels in `level.barricade_ents`. `:628-646` accepts a berserk running sloth, with a developer-only alternative. | Inventory triggers and their target groups before any deletion. Use authored label + origin (and flag when present), never an entity number across sessions. |
| Leroy barrier transition | `B/zombies/_zm_ai_sloth.gsc:668-714` sets an existing `script_flag`, emits `jail_barricade_down` for `jail_door1`, emits `courtyard_fountain_open` for the fountain, runs `exploder(script_int)`, deletes target pieces and trigger, or applies the no-delete path. `:632-635` selects no-delete via `script_string == "no_delete"`. | Open is not represented by one universal boolean. Deleted trigger must be recognized against the initial inventory; remaining no-delete triggers have `is_hidden`. Replay must handle navigation and dependent notifications as well as geometry. Do not simulate a booze charge or award its score again. |
| Retained barrier representation | `B/zombies/_zm_ai_sloth.gsc:722-741` sets `is_hidden`, notsolid/ghost, and connects paths for pieces marked `clip`; reverse clears hidden, makes solid/shown and disconnects paths. | Capture hidden state for retained instances; replay the matching branch for each target group. Generic zombie-door enumeration alone misses this family. |
| Leroy progression | `B/zombies/_zm_ai_sloth.gsc:3705-3709` maintains `level.jail_barricade_down` after the notification. `:3971-3993` registers time-bomb hooks, but its save body is empty; restore only requests jail opening if a player is inside and `level.cell_open` is false. | Barrier state alone does not prove Leroy remains usable. Stock rewind is not a durable actor snapshot. Jail/free behavior, carried items and actions require a separate adapter contract. |
| Maze state | `B/zm_buried_maze.gsc:57-80` maps `script_noteworthy` IDs to blocker structs, defines six permutations over `blocker_1` through `blocker_14`, randomizes their order and starts `_active_perm_list` empty. `:82-102` builds a reusable model pool. | Capture semantic blocker IDs, not pool entity identities. The active set is directly readable; capture shuffled permutation order and cursor too if preserving the subsequent cycle matters. |
| Maze movement | `B/zm_buried_maze.gsc:135-138,155-170,188-243` tracks `_perms`, `_cur_perm`, `_active_perm_list`, lowers/raises models, updates clientfields and links/unlinks navigation nodes. `:277-319` prevents mutation while a player is in the volume or looking from the visibility volume, otherwise tries every ten seconds. | Inter-round timing alone does not stabilize the maze. `_active_perm_list` is assigned while movement threads are still running. Restore layout and navigation before player transform; gate concurrent mutation. Clientfield `maze_blocker_*` is a movement effect, not a durable open/closed bit. |
| Power default and transition | `P/maps/mp/zombies/_zm.gsc:1133` initializes `power_on`; `P/common_scripts/utility.gsc:672-692` defaults an unspecified flag to zero. `B/zm_buried_classic.gsc:71-74` starts the switch controller. `B/zm_buried_power.gsc:9-34` waits once for `use_elec_switch`, rotates `elec_switch`, unpauses perks, notifies `electric_door` and client `power_on`, sets `power_on` and world clientfield `zombie_power_on`. | Classic starts OFF through the shared flag initialization; this switch body has no construction prerequisite and no OFF loop. OFF/ON is the persistent switch state, but flag assignment alone omits consumers/visuals. |
| Power shortcut caveat | `B/zm_buried_gamemodes.gsc:229-247` deletes the switch trigger and optionally rotates/sets power, without the full classic notification sequence. `B/zm_buried.gsc:155` enables `disable_free_perks_before_power`. | Do not use the alternate-mode shortcut as a proven classic restore callback. Preserve earned but paused perks while power is OFF. |
| Perks enabled | `B/zm_buried.gsc:256-266` enables Double Tap, Juggernog, Quick Revive, Speed Cola, Mule Kick, Stamin-Up and, for classic, PhD/Vulture support. | Reuse generic actual player perk capture and solo revive depletion; do not truncate to four or infer ownership from machine availability. |
| Piano one-shot | `B/zm_buried_ee.gsc:128-173,180-183` exposes the reward only when `got_easter_egg_reward` is false, charges ten points, sets `player.got_easter_egg_reward = 1`, then grants a random perk and optionally pauses it before power. | Persist this per-player consumed bit independently of current perks: losing the perk must not renew the reward. `player_piano_song_active` (`:25,81-96`) is transient performance state, not the consumed bit. |
| More than four perks | `P/maps/mp/zombies/_zm_perks.gsc:2515-2546` selects a vending perk not already held/paused (excluding PaP/current purchase), then calls `give_perk`; this body contains no four-perk guard. The piano calls this function directly. | Free awards can extend the actual perk set without establishing a separately increased purchase cap. Preserve earned perks and consumption/provenance; do not invent a Buried `max_perks` field from that behavior. |
| Ghost reward is recurring | `B/zombies/_zm_ai_ghost.gsc:1672-1698` allows the first ghost round or a reached `next_ghost_round_number`, schedules the next at current round + `randomintrange(4,6)`. `:1840-1856` clears active state and marks first completion. `:1875-1886` conditionally drops `free_perk`. | Store first-completion and the already-drawn next round. This is not a once-per-game secret. Do not reset it on load and permit an early bonus. A pending drop is an additional transient state, not equivalent to an earned perk. |
| Ghost stock snapshot | `B/zombies/_zm_ai_ghost.gsc:2572-2594` saves/restores ghost count, started, first done, next round and zombie total. | Reuse the field contract as evidence, not its session-local implementation. Refuse active ghost encounters until a safe boundary/complete replay exists. |
| Quest reward | `B/zm_buried_sq.gsc:378-399` sets `level.buried_sq_maxis_complete` or `level.buried_sq_richtofen_complete`, updates stats, grants rewards and clears `sq_started`. `:431-475` grants every vending perk except PaP, sets `player._retain_perks = 1` and re-grants on spawn/revive. `:1415-1421` separately retains Mule Kick through `_retain_perks_array`. | Current perk list is insufficient for completed quest rewards. These are concrete reward/completion carriers; they do not constitute a complete quest serializer or establish solo attainability. Preserve retention semantics or refuse that progression. |
| Paralyzer and box | `B/zm_buried.gsc:1157,1236-1237,1249-1250` registers `slowgun_zm`/`slowgun_upgraded_zm`, includes base in box and excludes upgraded, and limits both to one. `B/zombies/_zm_weap_slowgun.gsc:14-35` initializes handlers/FX only if included; `:80-100` distinguishes firing variants. | Unlike Die Rise's bench unlock, the base weapon is box-included from setup. Reuse held weapon/upgraded ID and ammo capture. No craft-complete flag is evidenced for this weapon. “Only obtainable from box” remains a bounded conclusion pending all alternate grant paths. |
| Paralyzer transient state | `B/zombies/_zm_weap_slowgun.gsc:208-219` caches targets/time; `:581,675-683` sets/clears `slowgun_flying` and player FX. | Target lists and flight are not durable weapon ownership. Require grounded idle player; exact heat/native weapon state is NE here. |
| Leroy changes box progression | `B/zombies/_zm_ai_sloth_magicbox.gsc:174-199` locks current `level.chests[level.chest_index]` via `magic_chest_movable = "0"` and unregisters lock/move candy contexts. `:202-246` selects destination; `:284-330` carries box with `level.sloth_moving_box` and action state. | Capture current chest by authored identity and movable/locked state, restore context availability consistently. Do not persist chest index as a cross-version identity. Refuse box movement/use during capture. |
| Fountains | `B/zm_buried_fountain.gsc:10-14,24-44,69-79,119-129` initializes broken/transport flags, consumes courtyard notification, destroys maze fountain and enables transport after both conditions. | Store both fountain broken states; transport activation is derived but must be replayed with geometry and watchers. It is not just another purchased door. |

### Minimal proposed capture model

This is a design, not a schema implementation or acceptance claim. Use a
versioned Buried-owned payload alongside existing generic fields:

- Actual launch identity, round, scoreboard, full perk set, revive uses, weapon
  records, equipment and stable door/debris IDs remain generic.
- `power`: OFF/ON with a map callback reproducing the switch's consumer effects.
- `barriers`: an initial inventory keyed by target/flag/origin, with each retained
  hidden or removed state. Store jail progression and both fountain states.
  Absent instances are only meaningful against a complete initial inventory.
- `maze`: active blocker IDs, permutation order and cursor. Coordinates are
  authored by those IDs. Runtime pool entries and node pointers are rebuilt.
- `rewards`: piano-consumed bit; ghost first-completion and next eligible round;
  retained-perk policy and quest completion carriers when that feature is allowed.
- `box`: authored current chest identity and movable/locked state, plus a proven
  reconstruction of candy contexts. Weapon quota uses actual restored holders.
- Buildables/chalk/items and Leroy jail/free/interaction state need their own
  completed contracts. Do not label an adapter complete merely because the
  above scalar fields serialize.

Capture requires stable maze, idle chest/PaP, no ghost encounter or pending
reward, grounded player, and no Leroy action/carry transition. These are proposed
gates: an inter-round notification alone proves none of them. Restore map
progression before player transform, and restore reward suppression before
exposing reward interactions. Replaying score/stat awards is not restoration.

### Work order and capability reuse

1. Reuse the generic player/identity/door capabilities from
   [stock-maps.md](stock-maps.md#part-b-stock-bo2-compatibility-beyond-green-run); add power OFF/ON semantics and
   piano-consumption/ghost scheduling fields. Keep the existing named refusals
   for actor/maze/quest/time-bomb paths until each is covered.
2. Inventory Leroy trigger/target groups and fountain effects; build replay
   semantics for deleted and retained groups. Then establish usable jail/free
   Leroy behavior, held booze/candy/keys, buildable callbacks and chalk placement.
3. Add maze mutation synchronization, semantic layout and node/clientfield
   replay; then box identity/lock/context replay. Integrate map position only
   after reachability can be restored. Time bomb and quest retention are later
   explicit contracts, not implied support from generic equipment/perk capture.

### Unverified

Non vérifié / NE means not established by this source pass, not absent in the game.

- Android overrides, identical authored entity inventories, builtin availability
  and successful replay: NE. No runtime or device acceptance is claimed.
- Exact barrier instance census and all authored flags require base mapents;
  patch script bodies do not enumerate those values. Base mapents were not
  re-extracted here. All required cited server bodies exist; no missing body was
  silently treated as a negative result. `zm_buried_saloon.gsc` was not present;
  the piano mechanism was found in `zm_buried_ee.gsc` instead.
- Exclusive Paralyzer acquisition, native heat persistence, every persistent
  upgrade/stat variant, full quest stages and solo attainability: NE. Box
  registration proves a route, not exhaustive exclusion of alternate grants.
- Full Leroy actor inventory/state machine, chalk assignments, buildable/deployed
  equipment closure and pending ghost drops are not representable by the minimal
  payload above. Empty stock sloth time-bomb save hook supplies no missing proof.
- The examined maze is a moving-blocker layout. No exhaustive claim that all
  other map zones are stationary follows. Client scripts are present (31 `.csc`
  files); a bounded scan of `clientscripts/mp/zm_buried*.csc` found presentation
  handlers, but their complete post-replay contract remains NE.

Next three concrete experiments (future work; none executed here):

1. Offline extract base Buried mapents and join every `sloth_barricade` trigger
   to its target pieces, flag, no-delete marker and fountain/jail consumers;
   verify IDs are unique and census remains complete after deletion.
2. Offline trace shared box/weapon grant paths, ghost reward pickup state and
   quest/player initialization resets; enumerate the exact additional fields
   needed for suppression, retention, quota and box context reconstruction.
3. In a separately authorized PC then Android probe, record event changes for
   one deleted barrier, one retained barrier, piano reward, ghost schedule,
   maze transition and locked box. Compare pre-save/post-reload topology,
   interaction availability and duplicate-reward suppression, including OFF power.

## Part B: Buried's time bomb: the stock save/restore the game already ships


Owner: Capri, 2026-11-01. Reference reading for the Save & Quit project, not
code to port.

### Where it lives and how it was read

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

### What it saves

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

### What it restores, and in which order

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

### How it handles doors — and where it disagrees with us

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

### What it does not save (and why that matters)

- No machine placement: perk machines, PaP position, elevator state. Buried
  does not move them; the maps that do (NukeTown, Die Rise, Moon, Shangri-La,
  Shi No Numa) get no help from this reference, because it rewinds within a
  session where placement never changed.
- No craftable part state. Buried's buildables are not in the global block;
  anything map-specific goes through `custom_data`.
- No wall-clock time, so no time-scaled strength.
- Nothing durable: everything lives in `level.time_bomb_save_data`, i.e. in RAM.

### Consequence for the project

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
