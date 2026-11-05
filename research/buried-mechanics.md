# Buried mechanics and capture model

Owner: owl. Task d2808547-9666-4dbb-8b71-bb7846df8c01. Static research, 2026-11-05.
No mod changes, deployment or game tests. This expands the Buried row of
[map-compatibility.md](map-compatibility.md), not its acceptance status.

## Evidence boundary

These are generated sources from **PC T6 x86 stock fastfiles**, not observations
of Android aarch64 execution. `B` below expands to
`artifacts/map-compatibility/source/zm_buried_patch/maps/mp/`; `P` expands to
`artifacts/pc-round-source-recovered/source/patch_zm/`. Line numbers refer to
those files. The input/tool/source hashes and extraction limitations are in
[evidence/map-compatibility-inventory.json](evidence/map-compatibility-inventory.json)
and [pc-round-source-recovery.md](pc-round-source-recovery.md). Assets are ignored
by git; reproduce the extraction before following these citations in a clean checkout.
No new native REA analysis was necessary: the question concerns available GSC bodies.

## Source-backed findings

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

## Minimal proposed capture model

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

## Work order and capability reuse

1. Reuse the generic player/identity/door capabilities from
   [map-compatibility.md](map-compatibility.md); add power OFF/ON semantics and
   piano-consumption/ghost scheduling fields. Keep the existing named refusals
   for actor/maze/quest/time-bomb paths until each is covered.
2. Inventory Leroy trigger/target groups and fountain effects; build replay
   semantics for deleted and retained groups. Then establish usable jail/free
   Leroy behavior, held booze/candy/keys, buildable callbacks and chalk placement.
3. Add maze mutation synchronization, semantic layout and node/clientfield
   replay; then box identity/lock/context replay. Integrate map position only
   after reachability can be restored. Time bomb and quest retention are later
   explicit contracts, not implied support from generic equipment/perk capture.

## Unverified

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
