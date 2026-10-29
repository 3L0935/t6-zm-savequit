# Save & Quit v1 storage core

The GSC storage library implements the Python protocol in
`tools/lib/savequit_contract.py`. `main.gsc` installs the engine hooks and
exposes one entry point per lifecycle seam; the field capture/restore adapters,
the map replay and the HUD panel are still other tasks' deliverables, so this is
not a playable release. Android runtime acceptance is still required.

The seam contract, the exact engine moments and the degradation matrix are in
[research/integration-seams.md](../research/integration-seams.md).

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
previews copying. The installer must first declare all 304 archived keys plus
the `sq_ready "1"` readiness marker in `players/config_zm.cfg` using
`tools/install_save_keys.py`; runtime calls only `setdvar`, and relies on the
engine's automatic config flush. Without that marker the mod stays inert (it
cannot tell an undeclared key from a declared empty one). This task neither
writes a game/profile nor establishes that this IWD layout loads on Android.

## Runtime wiring

`main.gsc` installs the hooks and nothing else. It stays inert unless the
installer marker is present *and* the panel asked for a saving mode for this
launch; with no intent, or with `new_nosave`, no callback is chained and no
thread is started. Entry points in `_savequit_integration.gsc`:

| Call | When the engine reaches it | Effect |
|---|---|---|
| `round_boundary()` | `between_round_over`, after `round_number++` and before the next spawner | capture, write, flush |
| `map_start()` | chained `level.initial_round_wait_func`, before the first spawner | read a save and restore, or write the pending marker |
| `final_death()` | `end_game` (a reviveable down never emits it) | destroy the save |
| `voluntary_quit()` | Save & Quit action | flush, leave for the menu |
| `panel( open )` | panel action | forward to the HUD provider, never block |

A launch intent `sq_intent` (`resume`, `new_replace`, `new_nosave`) written by
the panel before the map load is required for any of this to act; without it the
game behaves exactly as today. Per-map behaviour is registered, never branched:

```c
spec = spawnstruct();
spec.map = "zm_transit";       // omit or "" for every map
spec.capture = ::my_capture;   // capture( phase ) -> state tree | undefined
spec.restore = ::my_restore;   // restore( state ) -> 1 | 0
register_adapter( spec );
```

## State API

`_savequit_schema.gsc` is the only field registry. `_savequit_json.gsc` provides
an explicit JSON tree so booleans, null weapons, objects, arrays, and decimal
numbers retain their wire types in GSC. A node has `kind`, `value`, `items`,
and `keys`; callers should use the constructors rather than mutate internals.

```c
// Illustrative caller; obtain every required field from a future capture adapter.
state = scripts\zm\_savequit_json::obj();
scripts\zm\_savequit_json::put(state, "map", scripts\zm\_savequit_json::str("zm_test"));
scripts\zm\_savequit_json::put(state, "round", scripts\zm\_savequit_json::num(23));
// ...supply ALL remaining schema fields, then:
ok = scripts\zm\_savequit_store::write(state, 0);
```

Construct strings with `str`, numbers with `num`, containers with `obj`/`arr`,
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
