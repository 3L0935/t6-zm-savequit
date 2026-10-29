# Save & Quit v1 (storage core, live capture, runtime wiring)

The GSC storage library implements the Python protocol in
`tools/lib/savequit_contract.py`. Live state capture is implemented in
`_savequit_capture.gsc`. `main.gsc` installs the engine hooks, exposes one
entry point per lifecycle seam and ships the in-world save entry; the field
restore adapter and the HUD panel provider are still other tasks' deliverables,
so this is not a playable release. Android runtime acceptance is still required.

| Module | Role |
|---|---|
| `main.gsc` | engine entry point, the three loops |
| `_savequit_main.gsc` | arming: gate, callback chain, PC flush, intent dvar |
| `_savequit_integration.gsc` | the seams and the intent contract |
| `_savequit_adapters.gsc` | adapter/panel/flusher registry, all-or-nothing restore |
| `_savequit_entry.gsc` | in-world use volume and confirmation |
| `_savequit_capture.gsc` | live state capture at the round boundary |
| `_savequit_listing.gsc` | read side for the panel |
| `_savequit_diag.gsc` | error and trace ring, never a developer print |
| `_savequit_store/codec/bytes/json/schema.gsc` | storage core |

The seam contract, the exact engine moments and the degradation matrix are in
[research/integration-seams.md](../research/integration-seams.md).

## Build and offline checks

```sh
timeout 600 tools/test_roundtrip              # 81 tests
timeout 600 tools/build_mod.sh --compile-gsc  # 13 scripts, 0 warnings/errors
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
previews copying. The installer must first declare all 304 archived keys plus
the `sq_ready "1"` readiness marker in `players/config_zm.cfg` using
`tools/install_save_keys.py`; runtime calls only `setdvar`, and relies on the
engine's automatic config flush. Without that marker the mod stays inert (it
cannot tell an undeclared key from a declared empty one). This task neither
writes a game/profile nor establishes that this IWD layout loads on Android.

## Runtime wiring

`main.gsc` is the engine entry point and owns the only `thread`/`waittill`/`wait`
in the mod: `init()` calls `_savequit_main::arm()` and, when the installer marker
is present, starts three loops (round boundary, `end_game`, in-world entry).
`arm()` chains the map's `level.initial_round_wait_func`, registers the PC flush
and clears the launch dvar. Without the installer marker nothing is chained and
no thread starts. Entry points:

| Call | When the engine reaches it | Effect |
|---|---|---|
| `_savequit_integration::round_boundary()` | `between_round_over`, after `round_number++` and before the next spawner | capture, write, flush, arm the entry |
| `_savequit_integration::map_start()` | chained `level.initial_round_wait_func`, before the first spawner | read a save and restore it, or write the pending marker |
| `_savequit_integration::final_death()` | `end_game` **without** `level.host_ended_game` | destroy the save (a real game over) |
| `_savequit_integration::keep_save()` | in-world entry confirmed | flush the last boundary write, keep playing |
| `_savequit_integration::voluntary_quit()` | panel, after a confirmed Save & Quit | `keep_save()`, then leave for the menu |
| `_savequit_integration::panel( open )` | panel action | forward to the HUD provider, never block |
| `_savequit_entry::arm/poll/confirm/close()` | boundary and entry loop | place the use volume, open/confirm the confirmation |
| `_savequit_listing::saves()` / `status()` | panel | read-only listing and snapshot, including the trace |

A stock pause-menu quit also notifies `end_game`, but the `"endround"` branch
sets `level.host_ended_game = 1` first (`_zm_gametype.gsc:1669`, notify at
`:1671`), so it is an abandon and **keeps** the save. The pause menu's Quit itself
is untouched: the
save entry is an in-world `trigger_radius_use` volume plus `usebuttonpressed()`
at the inter-round boundary (SPEC §3.3), never a menu asset.

### Intent, decided in game (SPEC §3.2)

The three intents are asked at map start, in game. Two writers:

- `sq_intent` (`resume`, `new_replace`, `new_nosave`) written before a launch by
  the Saved Games path; `install()` reads it once and `arm()` clears it;
- `_savequit_integration::set_intent( value )` from the panel, accepted **until
  the round gate has passed**. Afterwards it is refused (`rt.late`) instead of
  restoring into a running round; `intent_decidable()` / `status()` say whether
  the question is still open.

Without an intent, or with `new_nosave`, every seam is a no-op and the level is
the stock one. Per-map behaviour is registered, never branched:

```c
spec = spawnstruct();
spec.map = "zm_transit";       // omit or "" for every map
spec.validate = ::my_validate; // validate( state ) -> 1 | 0, before any write
spec.capture = ::my_capture;   // capture( phase ) -> state tree | undefined
spec.restore = ::my_restore;   // restore( state ) -> 1 | 0, all or nothing
spec.exit = ::my_exit;         // optional: leave the match without exitlevel
scripts\zm\_savequit_adapters::register_adapter( spec );
```

`restore` must validate before its first write: the seam itself writes nothing,
so a refusal leaves the level exactly as stock (SPEC §4.2, never a half-applied
load). A panel provider is registered with
`_savequit_adapters::register_panel( fn )`.

## Live capture

`_savequit_capture.gsc` builds the schema tree from live state and publishes it
through the storage core. The caller must hold the round driver:

```c
// In the round driver, after the round counter increment and before round_over().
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
- coordinates/angles are written as fixed 3-decimal strings chosen by the
  adapter, not by engine float formatting;
- path-dependent spawn scalars (`spawn_speed`, `spawn_delay`) are captured and
  must be re-applied before releasing the restore hold; wonder quest,
  distributed power, craftable pieces, remaining budget and persistent-upgrade
  flags are **not** captured in v1.

The bounded in-game probe and its procedure live in
`tools/probe/capture-boundary/`. It proves install/capture/read-back/release,
not the post-increment boundary; do not ship it as the hook.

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
