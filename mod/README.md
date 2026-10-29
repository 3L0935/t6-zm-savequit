# Save & Quit v1 (storage core + capture + replay)

The GSC storage library implements the Python protocol in
`tools/lib/savequit_contract.py`. Live capture is implemented in
`_savequit_capture.gsc`, the replay in `_savequit_restore.gsc`, and the round
integration in `_savequit_resume.gsc` (load) and `_savequit_boundary.gsc`
(save). The generic core is proven in game on TranZit/Android; the intent panel
and the save hook's runtime ordering are not. See
[research/restore-replay.md](../research/restore-replay.md) for the runtime
evidence and the manual residue (power/craftables/character).

`main.gsc` installs the resume hook only when the map-start intent asks for it
(`sq_intent == "resume"` and a committed save exists); a fresh run leaves the
stock driver untouched. The intent surface itself is a separate task.

## Build and offline checks

```sh
timeout 600 tools/test_roundtrip
timeout 600 tools/build_mod.sh --compile-gsc
timeout 600 tools/test_build_mod.sh
```

Python 3 and Node (standard library only) run the tests. The GSC differential
runner executes a restricted source translation, not an engine VM. gsc-tool
separately parses/compiles every script. Existing OAT/gsc-tool installations
are discovered by the build; no dependency installation is necessary.

The build uses the existing OAT/gsc-tool installation and outputs to `build/mod`.
For loose-script deployment alongside DLC5, use the
[installer instructions](../tools/INSTALL_SAVEQUIT.md). The installer extracts
compiled scripts from the build container into PC `raw/scripts/zm/` or Android
`scripts/zm/`, and declares the archive keys in the target's config. No mod slot
is consumed. Android ZIP bundles contain a standalone Python installer, not a
config overlay. Build/installation checks do not prove Android execution or
turn this offline contract into a playable Save & Quit release.

Build output is `build/mod`. Deployment is a separate planned lab test with
profile backup. `tools/deploy_mod.sh --destination /absolute/path/to/lab/mod`
previews copying. The installer must first declare all 304 archived keys in
`players/config_zm.cfg` using `tools/install_save_keys.py`; runtime calls only
`setdvar`, and relies on the engine's automatic config flush. This task neither
writes a game/profile nor establishes that this IWD layout loads on Android.

## Live capture

`_savequit_capture.gsc` builds the schema tree from live state and publishes it
through the storage core. The caller must hold the round driver:

```c
// Synchronously, at the top of the round loop after the increment and the
// speed/delay update, before the spawner: _savequit_boundary::arm(player) makes
// the driver call it at exactly that point on the next round.
ok = scripts\zm\_savequit_capture::capture_and_write(players[0], 0);
if (!isdefined(ok)) { /* level.sq_error; do not quit */ }
```

`capture_state(player)` returns the validated tree and writes nothing.
`capture_and_write(player, pending)` writes it (pending for a fresh run's round
one) and returns undefined with `level.sq_error` on any required-field failure;
no key is written in that case. Read the field table, door identity and coverage
limits in [research/state-capture.md](../research/state-capture.md). Highlights:

- no per-map constants: map name, round, doors, craftables and equipment are
  discovered through stock level fields and `getentarray`;
- doors are stored as `label@x_cm_y_cm_z_cm` (open only); an entity whose id
  cannot be derived or duplicates another is skipped and counted in
  `level.sq_capture_skipped`, never fatal;
- `weapons` is exactly two slots; a third primary refuses the save instead of
  dropping it;
- `melee` stores the held melee weapon (Bowie knife, taser knuckles, a map's
  registered melee); without one, restore grants the map's initial melee;
- `debris` is `init snapshot - still present`, because an opened debris deletes
  its own trigger and cannot be enumerated afterwards; snapshotting happens in
  `main.gsc` (or `_savequit_capture::snapshot_debris()`);
- coordinates/angles are written as fixed 3-decimal strings chosen by the
  adapter, not by engine float formatting;
- path-dependent spawn scalars (`spawn_speed`, `spawn_delay`) are captured and
  must be re-applied before releasing the restore hold; wonder quest,
  distributed power, craftable pieces, remaining budget and persistent-upgrade
  flags are **not** captured in v1.

The bounded in-game probe and its procedure live in
`tools/probe/capture-boundary/`. It proves install/capture/read-back/release,
not the post-increment boundary; do not ship it as the hook.

## Restore (replay, not an engine snapshot)

`_savequit_resume::install("resume")` chains `level.initial_round_wait_func`;
the callback runs the map's own callback first, reads the save for
`getdvar("mapname")`, restores, and returns so the stock driver releases the
round. A refused plan applies nothing and sets `level.sq_restore_error`; the
session then continues as a fresh round 1.

`_savequit_restore::restore_state(state, player, adapter)` is plan/apply: every
required field, saved door/debris id and adapter craftable is checked before the
first write, so a bad save never half-applies. Apply order is round and
scoreboard, weapons + ammo + melee, perks and equipment, doors/debris, adapter
power/craftables, position, scoreboard re-assert, then the spawn speed/delay
last. The result is `level.sq_restore_report` with `restored`, `skipped`,
`unsupported`; use it to tell the player what stayed manual. Doors are opened
through the stock `_zm_blockers::door_opened(0, 1)` entry, once per target group,
and debris through the stock forced-purchase notification.

What is not generic goes through `_savequit_adapters::adapter(map)`, which
returns undefined in v1. The core never branches on a map name; a map without an
adapter loads with its unsupported fields named in the report.

Saving arms `_savequit_boundary::arm(player)`. The hook replaces
`level.zombie_round_change_custom` for one round, captures synchronously at the
top of the next round loop (after the increment and the speed/delay update,
before the spawner), removes itself, then runs the map's callback or replays the
stock branch. Do not arm it from a notification listener: `between_round_over`
does not hold the driver.

**Measured VM constraint:** a plain array passed to a function is not shared on
the T6Requiem build (structs are). Builders therefore take a struct and return
the array; `tools/lib/gsc_offline.js` copies array arguments to catch this
offline. See `research/restore-replay.md`.

## State API

`_savequit_schema.gsc` is the only field registry. `_savequit_json.gsc` provides
an explicit JSON tree so booleans, null weapons, objects, arrays, and decimal
numbers retain their wire types in GSC. A node has `kind`, `value`, `items`,
and `keys`; callers should use the constructors rather than mutate internals.

```c
// Illustrative direct caller; capture_state already fills every schema field.
state = scripts\zm\_savequit_json::obj();
scripts\zm\_savequit_json::put(state, "map", scripts\zm\_savequit_json::str("zm_test"));
scripts\zm\_savequit_json::put(state, "round", scripts\zm\_savequit_json::num(23));
// ...supply ALL remaining schema fields, then:
ok = scripts\zm\_savequit_store::write(state, 0);
```

Construct strings with `str`, numbers with `num`, containers with `obj`/`arr`,
booleans with `boolean`, empty weapon slots with `null_node`,
and append using `put`/`push`. `parse` can construct the tree from ASCII JSON;
`parse("true")`, `parse("false")`, and `parse("null")` construct distinct
boolean/null nodes. `num` accepts a validated decimal string when exact text
matters: e.g. `num("-123.125")`. Number lexemes are preserved rather than
rounding coordinates via GSC float-to-string conversion. The capture adapter
must choose its numeric conversion explicitly; this library cannot recover
precision already lost by that conversion. Object insertion order is retained,
matching Python's ordered JSON objects.

`_savequit_codec::serialize(state)` and `deserialize(payload)` drive the schema;
they validate required keys/types, ordered field pairs, version and the runtime
SHA-256 schema fingerprint. Defaults never fill a missing saved field.

`_savequit_store` exports:

- `write(state, pending)`: fully validate/encode a plan before applying it.
- `read(map)`: return a validated state tree, or undefined.
- `promote(fresh_state)`: write the fresh round-two snapshot as committed.
- `discard_pending(map)`: preserve committed state; clear its pending bank.
- `destroy(map)`: publish the tombstone first, then clear chunks, metadata, id.
- `rebuild()`: repair metadata from validated payloads, bury unreadable slots.
- `prune(installed)`: repair and optionally bury maps absent from an array of
  installed map strings; undefined means repair only.
- `plan(state, pending)`: return encoded write rows for diagnostics/testing;
  callers normally use `write`. Full-pool allocation may repair/bury slots.

Failures return undefined and leave a diagnostic in `level.sq_error`.
`write` clears it at entry; successful repair can leave a burial diagnostic.
A caller must inspect the return value, show/report errors through its safe UI,
and refuse to resume on failure. No PrintLine or command execution is used.
The library validates identifiers structurally; checking discovered craftable
identities belongs to the future replay adapter before applying game state.

## Pool and publication

There are 16 slots, each with `_id`, `_gen`, `_meta`, and `_c0` through `_c15`:
304 names total. Two banks of 8 chunks hold up to 2,048 payload bytes each.
Each raw 256-byte slice becomes `[generation, hex]`, then unpadded URL-safe
base64. All stored values are capped at 1,024 characters before writing.

Generation/chunk checks and SHA-256 reject mixed, incomplete, incompatible or
corrupt saves. Inactive chunks, identity and bank-indexed metadata precede the
publication marker. Pending saves reserve a slot and preserve an existing
committed marker. Allocation repairs a full pool, then replaces the oldest
committed timestamp (slot number breaks ties). Pending-only slots stay reserved.
All writers must be serialized; `plan`/`apply` contain no waits or threads.

These guarantees cover interruptions **between key assignments**. They do not
make whole-config rewrites atomic or acknowledge durable disk flush. See
[storage evidence and remaining experiments](../research/storage-core-gsc.md).
