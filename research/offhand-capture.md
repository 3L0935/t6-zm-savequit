# Offhand capture and restore: lethal, tactical, placeable mine

Task 958b88c5, 2026-11-05. Research only: no change to `mod/` or tests, no
deployment. This file owns the offhand topic. **Implemented in schema v7 by
task d00d473c (2026-11-05)**: see "Implementation" at the end for where the code
follows this design and where it makes a choice the design left open. It answers the open risk recorded
in `research/die-rise-mechanics.md:78-80,200-206` and `MODLOG.md:24`.

Source abbreviations used below:

- `Z/` = `artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/zombies/`
  (the shared PC stock `patch_zm`, loaded by every map)
- `HR/` = `artifacts/map-compatibility/source/zm_highrise_patch/maps/mp/`.
  The same layout exists for `zm_buried_patch`, `zm_prison_patch`,
  `zm_nuked_patch`, `zm_tomb_patch`, `zm_transit_dr_patch`, and for
  `artifacts/deployed-replay-transit/source/zm_transit_patch/maps/mp/` (TranZit).
- `D5/` = `artifacts/dlc5/extraction-probe/maps/<map>/source/maps/mp/`
- `G` = the Android guest table `research/evidence/guest-server-builtins.tsv`
  (aarch64 `t6zm_guest.elf`, sha256 `6addeabe…`)
- `P` = the Plutonium PC table `research/evidence/pc-builtins.tsv` and the PC
  executable `t6zm.exe` (sha256 `2aff340f…`, `research/RECON.md` §1.1), i386

## Short answer

1. **`takeallweapons()` removes the offhand.** This is proven on PC from the
   native body and from the stock scripts. On Android it is very likely, and the
   in-game measurement is still to do (Q3). Today a resume ends with the
   **map's initial lethal ×2**, handed back by the stock round-start award. The
   saved lethal identity and count are lost, and the tactical and the claymore
   are lost entirely. This outcome is a prediction from the sources (Q7) and has
   not been observed in game.
2. Everything needed to read and write the offhand exists **on both targets**,
   under the same names and builtin ids: `hasweapon`, `getweaponammoclip`,
   `getweaponammostock`, `giveweapon`, `setweaponammoclip`,
   `setweaponammostock`, `setactionslot`, `getweaponslist`. The offhand
   identity itself is not an engine getter. It is a set of **script fields**:
   `player.current_lethal_grenade`, `current_tactical_grenade` and
   `current_placeable_mine`.
3. **Decision: schema v7** with one new field, `offhand`, of type
   `optional_offhand`. A v6 save decodes with `offhand = null`, and the restore
   then reports a **named omission** and does not refuse. Adding the field to v6
   without a bump would change the v6 fingerprint and break every existing v6
   save (Q6).

## Q1 — Reading the offhand

| API | Kind | Guest (`G`) | PC (`P`) | Usable for capture? |
|---|---|---|---|---|
| `player.current_lethal_grenade` | script field, written by `set_player_lethal_grenade` | — | — | **yes**, it is the identity (`Z/_zm_utility.gsc:3240-3253`) |
| `player.current_tactical_grenade` | script field | — | — | **yes** (`Z/_zm_utility.gsc:3287-3301`) |
| `player.current_placeable_mine` | script field | — | — | **yes** (`Z/_zm_utility.gsc:3335-3343`) |
| `get_player_lethal_grenade()` / `get_player_tactical_grenade()` / `get_player_placeable_mine()` | stock **script** helpers in `_zm_utility` | not builtins | not builtins | possible, but each call would need a `mod_stock_refs.tsv` row. They only read the field (the lethal and tactical getters return `""` when it is undefined, `:3242-3247`, `:3289-3294`), so read the field directly, as the mod already does for `current_melee_weapon` (`mod/_savequit_capture.gsc:222-223`) |
| `level.zombie_lethal_grenade_list` / `zombie_tactical_grenade_list` / `zombie_placeable_mine_list` | per-map registries | — | — | **yes**, to validate an identity (`Z/_zm_utility.gsc:3213-3229,3260-3276,3308-3324`) |
| `hasweapon(name)` | method | `0xa1874c` id `0x34b` | `0x515060` id `0x34b` | **yes**, to test whether the identity is held |
| `getweaponammoclip` / `getweaponammostock` | methods | `0x870d64` / `0x871184` | `0x825950` / `0x8259f0` | **yes** |
| `getweaponslist(1)` | method, 0..1 args | `0xa1782c` id `0x319` | `0x521780` | cross-check: list held weapons that no registry claims (stock use: `Z/_zm_laststand.gsc:241`) |
| `getcurrentoffhand()` | method | `0xa167d4` id `0x202` | `0x64f490` | **no**: it returns the one *selected* offhand weapon word (`ps+0x1a4`, `research/engine-notes.md:132`), not the loadout |
| `weaponinventorytype(name)` | function | `0x7a7414` id `0x836` | `0x84cc50` | diagnostics only; the return strings were not read from the binary |
| `getlethalgrenade`, `gettacticalgrenade`, `getweaponslistoffhands`, `getweaponslistall` | — | **absent** | **absent** | **never**: a name missing from the guest table rejects the whole script at load |

Portability: every builtin in the "yes" rows is a row of the guest table with
the same builtin id as on PC. None is a Plutonium-only extension, so
`tools/lib/mod_builtins.py` accepts them without an exception row. Script field
reads involve no name resolution.

Capture source (proposal):
`id = player.current_<class>`; `held = player hasweapon(id)`; then `clip` and
`reserve` through the two getters, only when the identity is held.

## Q2 — Writing the offhand: the stock sequences

The stock purchase path, `weapon_give(weapon, is_upgrade, magic_box, nosound)`
(`Z/_zm_weapons.gsc:2327`), handles an offhand like this:

1. **Lethal** (`:2363-2373`): take the old lethal (`takeweapon`), then
   `set_player_lethal_grenade(weapon)`.
   **Tactical** (`:2375-2385`): the same, then `set_player_tactical_grenade`;
   the setter notifies `new_tactical_grenade` (`Z/_zm_utility.gsc:3297-3301`).
   **Mine** (`:2387-2397`): the same, then `set_player_placeable_mine`.
2. A map hook can take over: `level.zombiemode_offhand_weapon_give_override(weapon)`
   (`:2424-2428`). Moon uses it for the black-hole and quantum bombs
   (`D5/zm_moon-verified/.../zm_moon.gsc:129,1150-1173`).
3. Cymbal monkey: `_zm_weap_cymbal_monkey::player_give_cymbal_monkey()`
   (`:2430-2436`). It calls `giveweapon`, the setter, and threads the
   **attraction watcher** `player_handle_cymbal_monkey`
   (`Z/_zm_weap_cymbal_monkey.gsc:31-36`).
4. Claymore: `thread _zm_weap_claymore::claymore_setup()` (`:2438-2442`). It
   calls `giveweapon`, `set_player_placeable_mine`, `setactionslot(4,"weapon",…)`,
   `setweaponammostock(…,2)`, and threads the **arming watcher**
   `claymore_watch` (`HR/zombies/_zm_weap_claymore.gsc:165-207`).
5. A per-weapon map callback can run instead:
   `level.zombie_weapons_callbacks[weapon]` (`:2445-2450`). Registrations:
   Buried `time_bomb_zm` (`_zm_weap_time_bomb.gsc:93`), Origins `beacon_zm`
   (`_zm_weap_beacon.gsc:33`), Buried `lsat_zm` (`zm_buried.gsc:162`).
6. Otherwise: `giveweapon`, then `givestartammo` (`:2458-2464`).

The direct **restore** sequence the stock uses after a `takeallweapons()`
(Who's Who, `Z/_zm_chugabud.gsc:278-362`; Tombstone,
`Z/_zm_tombstone.gsc:220-310`):

```
// lethal (chugabud_restore_grenades :349-362)
giveweapon(lethal); setweaponammoclip(lethal, saved_count)
// EMP (:351-355; its throw watcher is per-connect, _zm_weap_emp_bomb.gsc:27-33)
giveweapon("emp_grenade_zm"); setweaponammoclip("emp_grenade_zm", saved)
// claymore (chugabud_restore_claymore :364-373)
giveweapon("claymore_zm"); set_player_placeable_mine("claymore_zm");
setactionslot(4, "weapon", "claymore_zm"); setweaponammoclip("claymore_zm", saved)
// monkey (:338-346), only when the count is non-zero
player_give_cymbal_monkey(); setweaponammoclip("cymbal_monkey_zm", saved)
```

Who's Who does not restart `claymore_watch`: its watcher survives on the same
player entity. A **fresh map after a resume has no watcher**, so restoring the
claymore must go through `claymore_setup()`, or the restored claymores never
arm.

The spawn sequence (`Z/_zm.gsc:1306-1312`, repeated at `:1349-1352`) is
`init_player_offhand_weapons()`, then
`giveweapon(get_player_lethal_grenade()); setweaponammoclip(…, 0)`. The initial
lethal is therefore held **with 0 grenades**. Its identity comes from
`level.zombie_lethal_grenade_player_init` (`Z/_zm_utility.gsc:3255-3258,3500-3507`).

## Q3 — Does `takeallweapons()` remove the offhand?

**PC, proven from the binary** (`t6zm.exe`, `objdump -d -M intel`):

- `PlayerCmd_takeAllWeapons` (`P` `0x6263c0`, id `0x7a8`): zeroes `ps+0x1b8` and
  `ps+0x5444`, then **loops over the 15 held records**:
  `edi = 0; …; edi += 0x1c; cmp edi, 0x1a4` (`0x626431-0x626468`), with record
  `[ps + 0x248 + edi]`. For each non-zero record it calls `0x52c320`.
- `0x52c320` is the same helper that `PlayerCmd_takeWeapon` (`0x461b40`, call at
  `0x461bd2`) uses. It looks the weapon up in the held records, then clears
  `ps+0x1b8` / `ps+0x1cc` when they hold that weapon (`0x52c34b-0x52c361`).
- `PlayerCmd_hasWeapon` (`0x515060`) calls `0x6d6d10`, which scans **exactly the
  same 15 records** (`ps+0x248`, stride `0x1c`, `cmp eax,0xf`,
  `0x6d6d26-0x6d6d3b`).

Conclusion (PC): any weapon for which `hasweapon` returns true sits in one of
the records that `takeallweapons` empties. A held grenade answers `hasweapon`
(stock relies on it: `Z/_zm.gsc:1309`, `Z/_zm_chugabud.gsc:265`), so
**`takeallweapons()` removes the lethal, the tactical and the claymore.** The
script fields `current_*` are not touched, because they are not engine state.

**Stock scripts, consistent with this:** Who's Who saves the lethal and its
count, the EMP, the claymore and the monkey count *before* (`chugabud_save_loadout`
`:221-257`, `chugabud_save_grenades` `:259-276`). It calls `takeallweapons()`
(`:280`) and then gives them all back (`:330-346`, `:349-373`). The re-grant
would be useless if offhands survived the call.

**Android guest:** same handler symbol, `PlayerCmd_takeAllWeapons(scr_entref_t)`
`0xa1b77c`, same id `0x7a8`. The held-record layout is the same (15 records at
`+0x248 + 0x1c*i`, `BG_GetHeldWeaponSlot 0x30d34c`, `research/engine-notes.md:128-140`).
`takeallweapons()` was observed dropping the melee knife on the phone
(`MODLOG.md:757`), and the knife is also a held record. The guest *body* has not
been disassembled: the extraction under `/tmp/opencode/t6/apk` no longer exists
on this host. See Unverified.

## Q4 — How offhand ammo is stored

- **Lethal and tactical: in the clip.** Every stock read and write uses
  `getweaponammoclip` / `setweaponammoclip`: the spawn (`Z/_zm.gsc:1312`), the
  round award (`:3541-3563`), Who's Who (`:263-275,344,353,360`) and Tombstone
  (`:129-138,299-304`). No stock reader looks at the reserve.
- **Claymore: ambiguous.** `claymore_setup` writes the **reserve**
  (`setweaponammostock(…,2)`, `HR/zombies/_zm_weap_claymore.gsc:206`). The
  round refill (`:445-448`), the pickup (`:233`) and Who's Who (`:371`) write
  the **clip**. Whether the engine shares a pool between the two
  (`BG_GetWeaponForAmmoClip 0x2e4580` / `BG_GetWeaponForAmmoPool 0x2e4684`,
  `engine-notes.md:136-139`) is not established for this asset.
  ⇒ **Capture `clip` AND `reserve` for every offhand class, restore both, and
  read back through the capture function**, never against literals.
- **"Held with 0" must be saved.** For the lethal this is the normal state (the
  spawn grants 0, `Z/_zm.gsc:1309-1312`), and its identity drives the
  round-start award (Q7). For a monkey at 0, the possession has a gameplay
  effect: the mystery box will not offer a weapon the player holds
  (`treasure_chest_canplayerreceiveweapon`, `Z/_zm_magicbox.gsc:885-891`,
  `has_weapon_or_upgrade`). Restoring a 0-count monkey as absent would change
  the box. Who's Who drops it (`Z/_zm_chugabud.gsc:341`), which is a
  simplification of that path, not a rule. ⇒ save `held` + `clip` + `reserve`
  as observed, including 0.

## Q5 — Special cases: what to save and what is a map grant

| Identity | Class | Generic restore | Why |
|---|---|---|---|
| `frag_grenade_zm`, `sticky_grenade_zm` | lethal | **yes** — field + `giveweapon` + ammo | no script watcher; same as the stock restore (`Z/_zm_chugabud.gsc:356-360`); registered by TranZit (`zm_transit.gsc:1836-1838`), Nuketown (`zm_nuked.gsc:833-835`), Die Rise (`HR/zm_highrise.gsc:787-789`), Origins (`zm_tomb.gsc:934-936`), Moon (`D5/zm_moon-verified/.../zm_moon.gsc:1134-1136`) |
| `cymbal_monkey_zm` | tactical | **yes** — through `player_give_cymbal_monkey` | the watcher is required (`Z/_zm_weap_cymbal_monkey.gsc:31-36`) |
| `emp_grenade_zm` | tactical | **yes** — field (with the notify) + `giveweapon` + ammo | per-connect watcher (`zm_transit_dr_patch/.../_zm_weap_emp_bomb.gsc:27-33`); stock raw restore `Z/_zm_chugabud.gsc:351-355` |
| `claymore_zm` | placeable mine | **yes** — through `claymore_setup()` and then ammo | `claymore_watch` is required on a fresh map (`HR/zombies/_zm_weap_claymore.gsc:165-207`). **Claymores planted in the world are not restored** (world objects, `self.claymores`); this omission is named |
| `zombie_black_hole_bomb`, `zombie_quantum_bomb` (Moon) | tactical | through `level.zombiemode_offhand_weapon_give_override` when the map defines it, otherwise a named omission | specific give and watcher (`D5/zm_moon-verified/.../zm_moon.gsc:1150-1173`) |
| `mine_bouncing_betty` (Der Riese) | mine | **named omission** until its give path is read | registered at `D5/zm_factory-verified/.../zm_factory.gsc:313`; give path not read |
| `time_bomb_zm` (Buried), `beacon_zm` (Origins), `bouncing_tomahawk_zm` / `upgraded_tomahawk_zm` (Mob) | tactical | **map-owned: named omission in the core, extension later** | time bomb: callback (`_zm_weap_time_bomb.gsc:93`) plus `new_tactical_grenade` listeners (`:262`, `zm_buried_ffotd.gsc:626`) and world state (`research/buried-time-bomb.md`); beacon: callback (`_zm_weap_beacon.gsc:33`); tomahawk: quest state (`zm_alcatraz_weap_quest.gsc:534-603`, `_zm_weap_tomahawk.gsc:114-146`) |
| `death_throe_zm` | none | **never** | grant inside the death animation, after a `takeallweapons()` (`HR/zm_highrise.gsc:700,759-760`; also `zm_buried.gsc:1035`, `zm_prison.gsc:686`, `zm_transit.gsc:2181`). It is registered in no offhand list, so a capture keyed on `current_*` and the registries cannot pick it up, and no living player at the round boundary holds it |
| equipment (`riotshield_zm`, `jetgun_zm`, `equip_*`) | equipment | unchanged: already the `equipment` field | `level.zombie_equipment_list` (`mod/_savequit_capture.gsc:229-243`) |
| melee | melee | unchanged: already the `melee` field | `mod/_savequit_capture.gsc:205-226` |

General rule: the core restores an identity only when the **current map
registers it** in the matching list, **and** it is either in the known set
(frag/sticky/EMP raw, monkey, claymore) or handled by the map hook
`zombiemode_offhand_weapon_give_override`. Any other identity is a named
omission (`offhand:<class>:<id>`), never a refusal and never a bare
`giveweapon` (a grenade without its watcher would be a dud with no warning).

## Q6 — Schema impact

What the code does today:

- `fingerprint(revision)` is the sha256 of the field table of that revision
  (`mod/_savequit_codec.gsc:5-21`). `compatible()` requires `schema ==
  fingerprint(revision)` (`:235-239`).
- `validate()` requires `state.keys.size == rows.size` (`:183`).
- `deserialize()` fills every field added after the payload's revision with
  `null_node()` (`:226-230`) and only validates fully from v6 on (`:231`).

⇒ Adding a row to the v6 table **changes `fingerprint(6)`**, and every existing
v6 save fails with `incompatible version/schema` (`:209`). **A bump to v7 is
required**:

- `version()` becomes 7 (`mod/_savequit_schema.gsc:4`); the row is added under
  `if (!isdefined(revision) || revision >= 7)`, following the pattern at
  `:41-48`. `compatible()` gains `revision == 6`; the condition at `codec:231`
  becomes `< 7`.
- Proposed shape, **a single field** `offhand` (one atomic validation, one
  meaning for `null`, and the third stock class, the mine, included):

```json
"offhand": null
"offhand": {
  "lethal":   {"id":"sticky_grenade_zm","held":true,"clip":3,"reserve":0} | null,
  "tactical": {"id":"cymbal_monkey_zm","held":true,"clip":0,"reserve":0} | null,
  "mine":     {"id":"claymore_zm","held":true,"clip":2,"reserve":0} | null
}
```

  Type `optional_offhand`: `null`, or an object with **exactly** these three
  keys. Each value is `null` (the `current_*` field is undefined or `""`) or an
  object with exactly `id` (non-empty text), `held` (bool), `clip` and
  `reserve` (natural), where `held=false` forces `clip=reserve=0`. Two classes
  cannot share an id.
- **Old payload (v1-v6) ⇒ `offhand = null` ⇒ the plan adds
  `report.unsupported += "offhand"` (named omission: "offhand not recorded in
  this save") and does not touch the offhand.** It does not refuse, unlike
  `deployed` (`mod/_savequit_deployed.gsc:151`): losing grenades does not
  justify making every existing save unusable. The live behaviour then stays
  the one described in Q7.
- Two separate fields `lethal` and `tactical` would leave the claymore out, and
  give a partial `null` two meanings. Rejected.

## Q7 — Double-grant risk

Sources of offhand grants around a resume, in order:

1. **Spawn** (`Z/_zm.gsc:1306-1312`): the initial lethal with 0. It happens
   before the restore, and `takeallweapons()` wipes it.
2. **Restore** at the initial-wait hold (`mod/_savequit_main.gsc:52-53`, stock
   `Z/_zm.gsc:3400-3401`). It runs before the first loop iteration of `round_think`.
3. **Round-start award** `award_grenades_for_survivors`
   (`Z/_zm.gsc:3447-3448`, body `:3533-3563`). It is threaded **after** the
   restore, on round N. It gives `get_player_lethal_grenade()` if it is missing,
   then sets the clip to 2, 3 or 4 depending on `getfractionmaxammo`.
4. **Claymore refill** `give_claymores_after_rounds` on `between_round_over`
   (`HR/zombies/_zm_weap_claymore.gsc:431-450`).

Parity: the save is captured in `zombie_round_change_custom`
(`Z/_zm.gsc:3435-3436`, `mod/_savequit_boundary.gsc:9-12`), so **before** the
award of round N (`:3448`) and **after** the claymore refill of the N-1→N
transition (`:3528`, then the loop). On resume, the award for N runs exactly
once (non-restart iteration) and no `between_round_over` precedes round N.
⇒ **Restoring the exact captured value and then letting the stock award run
reproduces the original timeline. No correction is needed and no duplicate
grant occurs, under one condition:**

- **`current_lethal_grenade` must be written to the saved identity before
  returning from the hold.** Otherwise the award reads the initial identity
  (`frag`, written at spawn) and gives a **second** lethal next to the restored
  `sticky`. The same holds for `current_placeable_mine`: without it the
  claymore refill ignores the player (`is_player_placeable_mine`, `HR/zombies/_zm_weap_claymore.gsc:443`).
- The tactical setter must notify `new_tactical_grenade`
  (`Z/_zm_utility.gsc:3299`). On Buried, two listeners depend on it.

Current behaviour (v6, no offhand), predicted from the above: `takeallweapons()`
removes the frag, the `current_lethal_grenade` field stays `frag`, and the award
gives it back with clip = 2 (fraction 0 < 0.25, `:3549-3552`). **Result: frag ×2
whatever was saved; tactical and claymore lost.** To be confirmed in game (M1).

Taking something away by mistake: the restore only gives after the
`takeallweapons()` (`mod/_savequit_restore.gsc:390`), and on a lethal it takes
nothing beyond what `takeallweapons` already removed. No `takeweapon` is
needed. The readback compares the full set (see below), so a remaining extra
offhand fails the readback, which is fail-closed.

## Capture and restore sequence (proposal)

**Capture** (in `capture_state`, after `melee`/`equipment`; read-only):

```
for class in (lethal, tactical, mine):
  id = player.current_<class>                      // script field
  if !isdefined(id) || id == "": slot = null
  else if !text(id): skip + level.sq_capture_skipped++   // same rule as craftables
  else held = player hasweapon(id)
       clip/reserve = held ? getweaponammoclip/stock(id) : 0
```

Diagnostic cross-check (no save field): `getweaponslist(1)` minus primaries,
melee, equipment and the three ids gives held weapons that no registry claims.
Each one is counted as a named skip so it never goes unnoticed.

**Restore** (plan, then apply, after `restore_weapons` and `restore_equipment`):

- *Plan* (no mutation): `null` ⇒ named omission. For each slot: identity
  registered in the current map's list and route known ⇒ planned; otherwise
  named omission `offhand:<class>:<id>`. Invalid shape ⇒ plan refused (codec).
- *Apply*: write the 3 `current_*` fields first (tactical with its notify).
  Then, for each held slot, the route from the Q5 table:
  - lethal / EMP: `giveweapon(id, 0)`;
  - monkey: `player_give_cymbal_monkey()`;
  - claymore: `claymore_setup()`, which is synchronous (no `wait` in its body).

  Then `setweaponammoclip(id, clip)` and `setweaponammostock(id, reserve)`, in
  that order: last write wins over the 2 that `claymore_setup` sets.
- *Readback* (`verify_player`, shared by every extension,
  `mod/_savequit_restore.gsc:297-358`): rerun the offhand capture and require
  **strict equality** with the planned value for every planned slot. A slot
  dropped as a named omission is excluded on both sides (the same pattern as
  the character perks).

New qualified stock references to declare in `tools/lib/mod_stock_refs.tsv`:

| path | function | verifiable in the default tree? |
|---|---|---|
| `maps\mp\zombies\_zm_weap_cymbal_monkey` | `player_give_cymbal_monkey` | yes (`Z/_zm_weap_cymbal_monkey.gsc:31`) |
| `maps\mp\zombies\_zm_utility` | `set_player_tactical_grenade` (optional: the notify plus the field can be written inline) | yes (`Z/_zm_utility.gsc:3297`) |
| `maps\mp\zombies\_zm_weap_claymore` | `claymore_setup` | **no**: the file is not in `patch_zm`. It ships in each map patch, byte-identical (md5 `209429aa…` on buried, highrise, nuked, prison, tomb, transit_dr, transit). `_zm_weapons.gsc:2440` holds the same static reference. ⇒ the checker must accept this row against a map-patch tree (tooling change first) |

Reminder: a builtin missing from the guest makes the guest **reject the whole
script at load** (logged by the port as `NOT loaded: unresolved <name> … not a builtin of this game` in `t6requiem_log.txt`; the `get_players` incident, `tools/lib/mod_builtins.py:1-12`). Every builtin
listed above is in `G`. The only new risk is the qualified `claymore_setup`
reference on a custom map without `_zm_weap_claymore`. It is mitigated by the
stock `_zm_weapons` carrying the same reference, but this has not been measured
(M3).

The level hooks (`zombiemode_offhand_weapon_give_override`) are pointers, not
names: no table row and no load-time risk, guarded by `isdefined`.

## Offline tests to write first (before any code)

1. **Codec v7**: v6 fingerprint unchanged; a real v6 payload decodes with
   `offhand=null`; a v7 payload round-trips; rejections: an extra or missing
   key, an empty `id`, a negative or non-natural `clip`, `held=false` with
   clip>0, the same id in two classes.
2. **Capture**: a fixture player with `current_lethal_grenade="sticky_grenade_zm"`
   held clip 3; the field set but not held (`held=false`); an undefined field
   (`null`); a 0-count monkey kept; `death_throe_zm` held but in no field (not
   captured).
3. **Pre-v7 plan**: `offhand=null` ⇒ `unsupported` contains `offhand`, no
   offhand write, readback passes.
4. **No double grant**: after the restore, run the stock body
   `award_grenades_for_survivors` (fixture from `Z/_zm.gsc:3533-3563`). With a
   saved `sticky`, assert exactly one lethal held; then, without writing the
   field (mutant), assert that the test **fails** (two lethals).
5. **Routes**: the monkey calls `player_give_cymbal_monkey` once; the claymore
   calls `claymore_setup` and then ends at the saved clip/reserve; an
   unregistered identity or `time_bomb_zm`, `beacon_zm`, `bouncing_tomahawk_zm`
   gives a named omission with zero `giveweapon`; Moon passes through the
   override hook.
6. **Readback**: fails on a different clip, an extra held lethal, or a
   `current_*` field that differs; passes when a named omission is excluded on
   both sides.
7. **Call-surface guard**: the new `mod_stock_refs.tsv` rows are checked against
   the tree, and must fail loudly when the tree (or the map-patch tree for the
   claymore) is missing, per the project rule.

## Proven / hypothesis / to measure in game

**Proven (sources + PC binary)**

- The stock offhand identity lives in three script fields with per-map
  registries (`Z/_zm_utility.gsc:3213-3345`).
- PC `takeallweapons` empties the 15 held records that `hasweapon` scans
  (`0x6263c0`, `0x52c320`, `0x6d6d10`).
- The stock restores offhands explicitly after `takeallweapons`
  (`_zm_chugabud.gsc:278-373`).
- The read/write builtins exist in `G` and `P` with the same ids.
- `getlethalgrenade`/`gettacticalgrenade`/`getweaponslistoffhands` exist on
  neither target.
- Capture precedes the round-N award; restore precedes it as well
  (`Z/_zm.gsc:3400-3448`).
- The monkey and the claymore need their watcher thread; the EMP does not.
- v6 cannot take a new field without breaking its fingerprint.

**Hypothesis**

- The guest `takeAllWeapons` body behaves like the PC one (same symbol, id and
  layout; melee loss observed on the phone).
- The current resume ends at "initial frag ×2".
- The claymore uses a pool shared between clip and reserve.
- A qualified `claymore_setup` reference is safe on any map that loads
  `_zm_weapons`.

**To measure in game (PC, then Android)**

- **M1, current state, no code**: Die Rise or TranZit, buy a monkey (or EMP)
  and a Semtex, save at the boundary, resume. Note what the HUD shows (lethal
  and count, tactical). Expected per Q7: frag ×2, no tactical. Read
  `t6requiem_log.txt` on Android.
- **M2, takeallweapons probe** (dvar instrumentation, lab only): log
  `hasweapon` for frag, monkey and claymore before and after `takeallweapons()`
  in the hold. Expected: 1 then 0. This closes the guest hypothesis.
- **M3, claymore ammo and resolution**: after `claymore_setup()` and then
  `setweaponammoclip(…,c)` + `setweaponammostock(…,r)`, read both getters back;
  plant a claymore after the resume (it must arm). On Android, check that the
  script loads (`t6requiem_log.txt`, no `NOT loaded`).

## Unverified

- Guest body `PlayerCmd_takeAllWeapons 0xa1b77c`: not disassembled (APK
  extraction missing; re-extract from the sha256 `5f49507c…` APK and run
  `llvm-objdump --start-address=0xa1b77c`). Next experiment: M2.
- Clip/reserve pooling for `claymore_zm`, and the meaning of PC fields
  `ps+0x1b8`, `ps+0x1cc`, `ps+0x5444` cleared by the take path. Next experiment: M3.
- Give path for `mine_bouncing_betty` (Der Riese) and for DLC5 tacticals other
  than Moon's: not read. Next step: read `D5/zm_factory-verified` and the DLC5
  weapon modules before including them in the known set.
- Planted claymores (world objects) are lost on resume: only a named
  omission. Persisting them is out of scope (`notes/BACKLOG.md` to be filed by
  whoever implements this).

## Implementation (task d00d473c, schema v7)

Code: `mod/_savequit_offhand.gsc` (capture, plan, apply, verify) and
`mod/_savequit_offhand_format.gsc` (row validation), wired into
`_savequit_capture::capture_state`, `_savequit_restore::plan_restore`,
`apply_restore` (after `restore_equipment`) and `verify_player`. Every extension
(TranZit, Nuketown, Die Rise, generic) goes through these, so no adapter has an
offhand path of its own. Offline tests: `tools/lib/offhand_tests.py`.

The design is followed as written, with these precisions:

- **Replay gate.** `_savequit_schema::replayable()` accepts revisions 6 and 7.
  Before v7, `read_restore` refused every revision other than the current one,
  so the bump alone would have made v6 saves unloadable; the gate now lets v6
  through and the plan names `offhand`. `fingerprint(6)` is pinned in the tests
  (`a8c84803…`, the value `main` shipped). Store `rebuild()` reindexes v6 too.
- **Skipped identity.** A `current_*` value the codec cannot carry, or an id
  already claimed by an earlier class, is a counted skip and the slot is
  recorded `null`. `null` means "no identity" and the restore clears that field:
  this is a choice for a case the stock never produces (identities are short
  ASCII asset names and the stock give path takes the old offhand first).
- **Unclaimed held weapons** are counted in `level.sq_capture_skipped` and
  their names kept in `level.sq_capture_unclaimed` (`unclaimed:<name>`);
  a held melee registered in `level.zombie_melee_weapon_list` is claimed.
- **Tactical notify.** The field write uses the stock
  `set_player_tactical_grenade` (notify, then field). For a held monkey the
  field is not pre-written when the monkey give will run:
  `player_give_cymbal_monkey` calls the same setter, so the listeners see
  exactly one `new_tactical_grenade`. A monkey the map already handed back is
  not given again (next point), so its identity goes through the setter like
  any other tactical: field and notify are always written exactly once.
- **Map hook.** The override route is planned only for Moon's
  `zombie_black_hole_bomb` and `zombie_quantum_bomb` (the two ids its body
  handles, `zm_moon.gsc:1150-1173`), and only when the hook is defined. Calling
  it for another id would return false and grant nothing.
- **No second grant.** A slot whose weapon is already held when the restore
  reaches it (a map that hands an offhand back after the take) is not given
  again; only its ammunition is written. Skipping the grant never skips the
  identity write.
- **Readback.** Besides strict equality per planned slot, every held weapon
  that a class registers must be that class's live identity; this is the check
  that catches an extra lethal (`offhand extra lethal <id>`).
- **Tooling.** `tools/lib/mod_stock_refs.tsv` takes an optional fourth column
  `map-patch`. Such a row is verified by `tools/lib/mod_builtins.py` against
  every extracted `<map>_patch` zone carrying the script
  (`artifacts/map-compatibility/source`, `artifacts/deployed-replay-transit/source`):
  all copies must define the function and be byte-identical. With those trees
  present, `_zm_weap_claymore::claymore_setup` verifies on the seven patches
  (md5 `209429aac9a1abddae4ef0ec4a1c717a` each); with `patch_zm` present but no
  map patch, the repository test fails on the mixed verified/declared set.

Still open: M1-M3 in game (PC then Android), especially the claymore
clip/reserve pooling (a clamped write fails the readback and rolls back) and
the guest `takeAllWeapons` body. Planted claymores and map-owned tacticals are
in `notes/BACKLOG.md`.
