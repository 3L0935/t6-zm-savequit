# Save & Quit v1 format contract

This phase defines the format before engine integration. `_savequit_schema.gsc`
is the sole field registry (key, candidate source, type, JSON default).
`tools/lib/savequit_contract.py` is the executable **offline reference** writer,
reader and key-set lifecycle model; both codecs iterate the GSC registry.
There is no live GSC capture, byte encoder, persistence adapter or restore hook.
`main.gsc` remains inert. This is not a playable Save & Quit release.

Run from the repository root, with Python 3 and no game:

```sh
tools/test_roundtrip
tools/build_mod.sh --compile-gsc
```

The build uses the existing OAT/gsc-tool installation, outputs to `build/mod`,
and installs nothing. To inspect deployment, run
`tools/deploy_mod.sh --destination /absolute/path/to/lab/mod` (dry run).
Actual PC/phone deployment requires a separately planned test, profile backup
and a supported mod-loader package. The current build compiles GSC into the IWD;
it does **not** prove the port accepts that layout or puts scripts in the FF.
Do not deploy this contract as a working mod.

## Fields and compatibility

The schema reserves round, scoreboard, two logical primary weapons (id, clip,
reserve, upgrade), perks, equipment, exact origin and angles, fallback zone,
opened doors, distributed power, crafted items and known wonder-weapon milestones.
Map, timestamp and character support menu metadata. Names in tests are synthetic,
not game constants. A weapon slot is `null` when empty, otherwise a four-member record; `flags` maps runtime
identities to booleans. Detailed piece/quest state must extend the schema once
owl supplies evidence; an arbitrary numeric quest stage is not invented.

Format version is 1. The schema fingerprint is SHA-256 of the ordered registry
including sources, types and defaults, encoded as compact JSON. A change of
registry or version rejects the save. Defaults are for constructing new state,
never for filling a missing saved field. The weapon default `[null,null]` represents two empty slots; replay skips
empty slots without giving a weapon or assigning ammo. Unknown fields, missing
fields, wrong types, duplicate keys and incompatible versions are errors before
any gameplay operation. A future adapter must report these through a safe HUD
or dvar diagnostic channel, never `PrintLine`.

See [the detailed storage contract](../research/save-format-v1.md) for bank
names, command encoding, generation checks, directory recovery and limitations.

The menu reference operation is `Store.list_saves()`: after restarting with the
same keys it reads only directory, head and persisted bank-index keys, never
payload chunks. Missing/corrupt entries are diagnosed; invoke `Store.rebuild()`
explicitly to validate payloads and repair their indexes. Dead directory entries
are reused before appending; corrupt or pending entries stay reserved. This
prevents directory growth from historical dead map identities. Payload dvar
names still derive from map identity and are cleared, not deleted.

## Restore dependency order (future engine adapter)

1. Launch the map solo and hold the driver at a verified pre-spawn gate.
2. Set script round **before** spawn budget, health and count calculations;
   then points, kills, downs and headshots through legal script setters.
3. Replay perks and equipment; give each occupied logical primary slot with upgrade
   state, then set clip and reserve ammo for the resulting weapon identities.
4. Replay opening doors, debris and gates through their legal callbacks.
5. Replay map power and buildables/known quest consequences through adapters.
6. Validate the exact origin, teleport and restore exact yaw/angles; use a
   discovered zone only when the exact spot is invalid.
7. Release the gate exactly once. Round-N HUD with round-1 spawns is a failure.

Resolve and validate the entire generic payload before step 1. Runtime-discover
map identities on the running build. An unknown door, craftable or zone id is
reported and skipped individually, as required by SPEC §4.2. This task-specific
rule supersedes the older generic instruction to abort on unknown craftables.
A missing required generic field still rejects the whole load. No PC map
constants are shipped. None of these steps is implemented in this phase.

## Unverified

TODO source questions are recorded directly beside their fields for owl. See
`research/save-format-v1.md` for exact source evidence and next experiments.
Android command permissions, archive capacity, restart durability, physical
config crash consistency, map identity and the legal pre-spawn gate remain open.
