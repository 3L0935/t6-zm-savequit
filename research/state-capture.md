# State capture at the inter-round boundary

Owner: forge, task `fb74dac5`. Status 2026-10-29: the capture adapter is
implemented in `mod/_savequit_capture.gsc`, wired to the storage core and
covered by offline round-trip tests. **No game was launched, no mod was
deployed, no profile was written.** PC source evidence only; Android runtime
acceptance is still pending. The save boundary itself is not installed: see
[Integration status](#integration-status).

Scope: solo Zombies, inter-round save, v1 schema. This document owns the
capture contract; `research/resume-sequence.md` owns the round lifecycle and
`research/storage-core-gsc.md` owns persistence.

## Evidence base

All paths are read-only extractions of owned PC game data (`T6 PC x86`, not the
Android/Wii U build). Ignored artifact roots:

| Root | Content | Manifest SHA-256 |
|---|---|---|
| `artifacts/state-capture/` | `patch_zm.ff` sources (199 scripts), 0 errors; `zm_transit` mapents | `d93d48e9d010cafa4bac4a25dc427967d515458a42c145d443e8eb8b435ad6ec` |
| `artifacts/state-capture-transit3/` | `zm_transit_patch.ff` sources (95 scripts), 0 errors | `0410da40dbcf64d05dc5210cef098dfb7be0a1fa56c95b74b5a28bbe46f7e927` |

`source/patch_zm/maps/mp/zombies/_zm.gsc` SHA-256
`eecd7660136b90c904ec25ae6dd4d01a1b96feb0e5aa1a497fe003d6e2e4f0ce`, identical
to `research/pc-round-source-recovery.md`. The TranZit mapents file
(`.../mapents/zm_transit/maps/mp/zm_transit.d3dbsp.ents`) SHA-256
`5fb889e397111c87fcc11e797d11dc1dae979ecadc558699a4715e38ec041ff5`.

Reproduce (fresh output directories):

```sh
python3 tools/gsc_sources.py --output <fresh-a> \
  --unlinker /home/elo/.local/share/t6-savequit/tools/oat/Unlinker \
  --gsc-tool /home/elo/.local/share/t6-savequit/tools/gsc/gsc-tool \
  /home/elo/SSD2TB/Games/pluto_t6_full_game/zone/all/patch_zm.ff
python3 tools/gsc_sources.py --output <fresh-b> \
  --unlinker /home/elo/.local/share/t6-savequit/tools/oat/Unlinker \
  --gsc-tool /home/elo/.local/share/t6-savequit/tools/gsc/gsc-tool \
  /home/elo/SSD2TB/Games/pluto_t6_full_game/zone/all/zm_transit_patch.ff
/home/elo/.local/share/t6-savequit/tools/oat/Unlinker --no-color \
  --include-assets mapents --output-folder <fresh-c> \
  /home/elo/SSD2TB/Games/pluto_t6_full_game/zone/all/zm_transit.ff
```

Tooling note: the Unlinker `--list` output marks six dependency entries as
`script, ,path` (empty second field); they are not extracted from that zone.
`tools/gsc_sources.py` now records them separately as `marked_not_extracted`
instead of failing the inventory comparison. Their empty-field semantics are
not documented here (Unverified).

## Capture contract

`capture_state(player)` builds the schema tree; `capture_and_write(player,
pending)` publishes it through `_savequit_store::write`. Both are synchronous,
allocation-light and read-only against the game. The tree is validated by
`_savequit_codec::validate`, so a schema field added without a capture path
fails the save instead of shipping a default. The schema `source` column is part
of the codec fingerprint: updating it invalidates saves written by an older
build of this work-in-progress schema (none shipped).

| Field | Getter | Source |
|---|---|---|
| `map` | `getdvar("mapname")` | `_zm_ffotd.gsc:10,13` compares it to `"zm_transit"` |
| `round` | `level.round_number` | `_zm.gsc:836`, `:3511` |
| `timestamp` | `gettime()` | common function on both builds; level-relative, see below |
| `character` | `player.characterindex` | `zm_transit.gsc:1090-1150` |
| `points`/`kills`/`downs`/`headshots` | `player.score`/`.kills`/`.downs`/`.headshots` | native client-field descriptors in `research/save-format-v1.md` |
| `perks` | `player getperks()` | `player_methods` row (PC `0x828900`, guest `0x8705e4`); semantics inferred, see Unverified |
| `equipment` | keys of `level.zombie_equipment_list` where `player hasweapon(name)` | `_zm_utility.gsc:3397`; `zm_transit.gsc:1854-1858`; `_zm_equipment.gsc:265,806` |
| `weapons` | `player getweaponslistprimaries()`, `getweaponammoclip`, `getweaponammostock` | `_zm_weapons.gsc:197,224,262,2580-2581`; upgrades `:546,742` |
| `origin`/`angles` | `player.origin` / `player.angles` | entity fields; converted by `decimal_text` |
| `zone` | not captured in v1 (`""`) | restore derives it from the origin |
| `doors` | `getentarray("zombie_door","targetname")`, `_door_open == 1` | `_zm_blockers.gsc:30,48,705,716`; `_zm_hackables_doors.gsc:83` |
| `power` | `level.flag["power_on"]` truthy | `zm_transit_power.gsc:68`; flag system in `common_scripts/utility` |
| `craftables` | truthy keys of `level.buildables_built` | `_zm_buildables.gsc:25,1622` (`0` at `:2237,2285`) |
| `wonder_quest` | not captured in v1 (`{}`) | map-owned milestones |

Order and emptiness are part of the contract: `weapons` is exactly two ordered
slots, each `null` or `{id, clip, reserve, upgrade}`. The `id` is the weapon name
the engine reports, which already distinguishes a Pack-a-Punched asset; the
`upgrade` flag is derived from `level.zombie_weapons_upgraded[id]` and is
informational.

### Numbers

`natural_node` applies `int()` before stringifying, so integer fields cannot be
rejected by the codec because of a float lexeme. `decimal_text` writes
coordinates and angles as fixed 3-decimal strings (millimetre / 0.001 degree)
with trailing zeros trimmed. Rationale: the engine's float-to-string formatting
is not part of any verified contract, and the codec deliberately preserves the
exact decimal lexeme. The adapter therefore chooses the representation instead
of depending on the engine's. Precision loss is bounded by 0.0005 units.

`timestamp` is `gettime()` (level-relative milliseconds). It orders saves within
one match but restarts at zero in a new process; the storage LRU therefore treats
newer saves as older across restarts. With 16 slots this only matters when the
pool is full. A restart-stable wall clock remains a schema TODO.

### Door identity

TranZit's mapents contain 22 `zombie_door` entities: all 22 have `target`, 18
have `script_flag`, 8 have `script_noteworthy`. The buy trigger is the entity
returned by `getentarray`; `_door_open` is initialised on it in
`door_init` (`_zm_blockers.gsc:48`) and flipped on every trigger that targets
the same door in `door_opened` (`:705,716`).

No per-map table is used. The runtime id is the first available map-authored
label (`script_flag`, else `target`, else `script_noteworthy`) plus the static
trigger position at centimetre precision:

```
<label>@<x_cm>_<y_cm>_<z_cm>          e.g. OnGasDoorGar@-483500_-749300_-1500
```

`(label, origin)` is unique for all 22 TranZit triggers. Closed doors are not
stored (closed is the default). A door whose id cannot be built (no label and no
origin) or whose id collides with an already captured door is skipped
individually and counted in `level.sq_capture_skipped`; capture never fails
because of one entity. Restore must re-derive the same ids and skip unknown ones
one by one, exactly like `replay_ids` in the offline contract.

### Craftables and equipment

`level.buildables_built` is an associative array keyed by map-authored
`buildable_name`; capture stores the truthy keys only (`0` means not built). Piece
progress and placement are not represented.

`level.zombie_equipment_list` is the map's registry of equipment weapon names.
Capture stores the registry names the player actually holds. An item already
occupying one of the two weapon slots is not duplicated in `equipment`, because
the slot record keeps its ammo and is authoritative on restore.

## Failure policy

Fail loud, never half-apply: a missing map, missing round, missing character
index, missing stat, missing origin/angles, an unknown map name, a negative or
unrepresentable ammo value, or a third primary aborts the capture with
`level.sq_error` set and **no key written**. A refused save must not be followed
by a quit. The storage core has the same contract for serialization failures.

## Offline verification

```sh
timeout 600 tools/test_roundtrip        # 46 tests, OK
timeout 600 tools/build_mod.sh --compile-gsc   # parses and compiles every script
```

`tools/lib/gsc_offline.js` executes the real capture source against a mock
world; the shim only supplies engine builtins (`getentarray`, `getweaponslist*`,
`hasweapon`, `getperks`, `getarraykeys`, `gettime`, `getdvar`). The Python side
never re-implements capture. Cases cover: every schema field filled, capture →
store → read equality, duplicate/unidentifiable door skip, eleven required-field
failures with zero writes, three primaries rejected, a minimal world, an
equipment weapon occupying a slot, and the 3-decimal conversion.

## Not capturable generically (v1)

These are deliberately out of the schema or recorded empty. Each one needs a
map-owned adapter or a schema change, not a guess:

- **Wonder-weapon quest milestones** (TranZit Maxis/Richtofen, Origins, Mob):
  map-owned flags and step callbacks; `wonder_quest` stays `{}`.
- **Distributed power**: TranZit power stations/switches (`power_station_zones`,
  `switches_on`) and Origins generators are not the stock `power_on` flag.
  `power` only records `power_on`.
- **Craftable piece progress / placement** and built-item positions; only the
  built/not-built bit is stored.
- **Round-derived spawning scalars** (`level.zombie_move_speed`,
  `level.zombie_vars["zombie_spawn_delay"]`, remaining `level.zombie_total`):
  capturable as values, but the v1 schema has no field for them. This is a real
  gap for an exact restore and needs a schema decision (see BACKLOG).
- **Persistent-upgrade effects** (perk bottles, Tombstone/Who's Who script
  flags such as `hasperkspecialtytombstone`) beyond the engine perk list.
- **World state**: box location/state, wall-buy purchases, traps, placed
  equipment entities, zombies alive at the boundary, drops.
- **Character identity mapping**: `characterindex` is captured; which character
  it names and how it is re-applied is map-owned.
- **Zone**: not captured; derived from the origin on restore.

## Integration status

The capture adapter exists and is tested, but nothing calls it in a match. The
coherent boundary is a synchronous point after end-of-round processing, after
`level.round_number++` and before `round_over()` (`_zm.gsc:3527`), with the
map's callback preserved; `start_of_round` is too late and a listener cannot
hold the driver (`research/resume-sequence.md`).

A bounded probe is prepared at
`tools/probe/capture-boundary/zzz_sq_capture.gsc` (README with build, run,
expected log lines and limits). It installs `level.round_wait_func`, the same
kind of pointer the proven Android gate installed one step earlier, and it
**labels the completed round**: it validates installation, capture, persistence,
read-back, cleanup and release, not the post-increment boundary. It must not be
shipped as the save hook.

## Unverified

- `getperks()` semantics (active perks vs another list) are inferred from the
  registered 0-arg player method and its neighbours (`setperk`, `hasperk`,
  `clearperks`); no handler body was decompiled. If a device run disagrees, the
  source-verified alternative is
  `player maps\mp\zombies\_zm_perks::get_perk_array()` (needs
  `level._custom_perks` to be initialised).
- Whether `getentarray("zombie_door","targetname")` and the `_door_open`
  trigger state behave identically on the Android/Wii U recompilation; all
  script evidence here is PC bytecode.
- Whether trigger order and door coordinates are stable across map load and
  process restart. `(label, origin)` uniqueness is measured in mapents, not at
  runtime.
- Whether `level.buildables_built` and `level.zombie_equipment_list` exist and
  are populated on modded maps; missing registries degrade to empty arrays by
  design, which loses state silently for those maps.
- Any live validation: no match was run, so capture, readback, the probe's
  installation and Android parity are all unproven in a running game.
