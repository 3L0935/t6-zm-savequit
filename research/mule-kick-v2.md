# Mule Kick: three primary slots (format v2)

Owned by forge, task 39ffdcf9-3cb5-412b-a110-35581ba98fb8.
This extends the two-slot contract described in `save-format-v1.md` and
`state-capture.md`; those reports remain historical evidence, not the current
weapon-slot limit. No new engine finding is claimed here.

## Implementation evidence

- `mod/_savequit_schema.gsc::version/fields`: writes version 2 with a required
  `weapons3` array, default `[null,null,null]`. The same registry reconstructs
  the exact prior v1 fingerprint by changing only the weapons type/default.
- `mod/_savequit_codec.gsc::compatible/deserialize`: accepts only recognized
  version/fingerprint pairs. A v1 payload must contain exactly two valid weapon
  slots before one null slot is appended in memory. All other required fields
  still undergo normal validation. Reading does not rewrite storage; subsequent
  writes use v2. Unknown versions, fingerprints and malformed slots are refused.
- `mod/_savequit_store.gsc::read_slot` and
  `mod/_savequit_index.gsc::entry`: share the compatibility predicate. This is
  necessary to keep existing saves readable and visible. Metadata, ordering,
  panel rendering, generation checks and payload-free listing are unchanged.
- `mod/_savequit_capture.gsc::weapon_slots`: preserves up to three primaries
  in enumeration order with id, clip, reserve and upgrade marker; empty slots
  are null. A fourth primary refuses the save before any storage write.
- `mod/_savequit_restore.gsc::weapons_from_state/restore_weapons`: same replay
  contract for all three slots: clear inventory, grant saved/default melee,
  then each non-null primary in slot order with its own clip/reserve, then select
  the first non-null primary. Perks and equipment follow, as before. No map
  branch or native patch was introduced.

## Offline proof

`timeout 600 tools/test_roundtrip`: **153 tests passed**.
Full output: `research/evidence/mule-kick-v2/roundtrip.log`.

Tests execute the actual GSC through the existing Node harness as well as the
Python reference contract:

- `GSCStorageTests.test_two_and_three_weapons_roundtrip` checks Python/GSC
  serialization, deserialization and persisted read-back for two/three weapons.
- `GSCRestoreTests.test_capture_and_restore_three_primaries_in_order` checks
  capture and grant/ammo/selection order for three distinct weapons.
- `GSCStorageTests.test_v1_two_weapons_compatibility` reads a frozen prior-format
  save through Python and GSC, lists it through the metadata-only index, writes
  it as v2, reads it again, and rejects malformed v1 slots and wrong fingerprints.
- Existing empty-slot, malformed-field, corrupt-marker, interrupted-publication,
  lifecycle and panel tests pass with the v2 fixtures.

The frozen fixture `tools/lib/fixtures/save-v1-two-weapons.json` was generated
using the schema and Python contract at pre-change commit
`6152dc999eac3638f4ea1216e98558e1e6f6e920`, with two distinct synthetic weapons.
SHA-256: `a30aac0962a6241ec1f64712cc5c1c147dc6b4f39aaffcbf83507bc03dde83a6`.
It includes the original v1 marker, metadata and chunk bytes, rather than
constructing a legacy payload using the new migration code.

`timeout 600 tools/build_mod.sh --compile-gsc`: passed with existing OAT and
GSC Tool; no dependencies installed. Output: `research/evidence/mule-kick-v2/build.log`.
No game, prefix, profile or phone files were modified.

## Unverified

PC and Android runtime acceptance remains open. The offline runner does not
prove the live engine's three-primary capacity or Mule Kick perk interactions.
Next three experiments:

1. On PC solo, buy Mule Kick, hold three distinct primaries with different ammo,
   save at the boundary and quit; verify the committed save records all three.
2. Restart PC and resume: compare all three ids/ammo, first selected primary,
   melee and perk inventory; repeat with an existing v1 two-weapon save.
3. Repeat the same save/quit/restart/resume on Android, then verify the existing
   quit-preserves, down/revive-neutral and game-over-destroys lifecycle contract.
