# Safe position replay for the generic core (collision probe design)

Owner: card `t_99bba55e` (researcher). Date: 2026-11-10. This file name is
claimed by that card. Scope: solo Zombies, inter-round save, **generic
(core-only) path** (`mod/_savequit_generic.gsc`). Design only: no mod code,
test or tool was changed. Android (T6Requiem Beta 2.3 guest ELF) is the
acceptance target, PC (Plutonium `t6zm.exe`) the development target.

Supersedes, for the generic path only, the "retain the launch position" row of
`research/generic-core-design.md` §5. That row stays correct for the case
where the probe is not run (§6 below).

## 0. Decision (TL;DR)

1. **Replace** the unconditional `retain_position` on the generic path by a
   **read-only probe followed by a bounded, verified teleport**, run *after*
   the world replay and its readback (doors, debris, power), never in the
   player phase.
2. The probe uses only builtins whose registration is proven on **both** the
   Android 2.3 guest and the PC exe (§2): `playerphysicstrace`, `groundtrace`,
   `positionwouldtelefrag`, `spawn` + `istouching` + `delete`, `getentarray`,
   then `setorigin`, `setplayerangles`, `setvelocity`, `isonground`,
   `arecontrolsfrozen`, `freezecontrols`. No new builtin, no native patch, no
   second mod, no extra file to load: it is one GSC module of the existing
   mod, switched by a dvar.
3. **Any failed check keeps the player at the engine spawn** and names the
   failure: `position-unproven:<check>`. A failure *after* the teleport rolls
   the player back to the pre-teleport spawn transform before the gate opens.
   The legacy string `position-world-unproven` stays, with one meaning only:
   the probe was **not run** (mode off, or a prerequisite world step was not
   verified).
4. `plan.retain_position` **is kept** with a narrowed meaning: "the player
   phase does not relocate". The generic plan keeps it at 1 and adds
   `plan.position_probe = 1`; the stock-map adapters are unchanged.
   `"position"` is **removed from `report.retained`** on the generic path: the
   next capture records the live origin, so nothing is carried forward and the
   word "retained" was inaccurate.
5. The schema field `zone` (today always `""`) becomes an **observed** value
   at capture: the enabled zone the player's own entity touches. No new schema
   key.
6. Rollout is staged by dvar `sq_pos_probe`: `0` off, `1` dry-run (probe and
   log, never move), `2` live. The code card ships **default `1`**; the default
   becomes `2` only after experiment 3 (§9) passes on Android.

## 1. Why the current guard exists, and what the binaries add

`plan_world()` (`mod/_savequit_generic.gsc:151-155`) sets
`plan.retain_position = 1`, `add_retained(plan, "position")` and
`add_unsupported(plan, "position-world-unproven")`; `apply_restore()`
(`mod/_savequit_restore.gsc:243-246`) then skips `restore_position()`. The
2026-11-10 run on `zm_ccube_u_waw` shows exactly that (attachment
`/home/elo/.hermes/evidence/t6-savequit-2026-11-10/evidence-cheese-resume.md`:
`sq_diag_unsupported` contains `position-world-unproven`, `sq_diag_warn` ends
with `retained:position`, saved origin `[-127.684, 191.281, 117.148]`, angles
`[0, -13.764, 0]`).

New binary fact that justifies the guard: **`setorigin` never tests collision
and never clamps.** Both builds write the vector into the player state, add
exactly `1.0` to `z`, toggle the teleport bit `0x2` of `eFlags`, and relink
(guest 2.3 `PlayerCmd_setOrigin` `0x87d4f0`: `fadd` at `0x87d6cc` with the
float behind GOT `0x195ec8c` = `1.0`, `eor w1, w0, #0x2` at `0x87d6ec`;
PC `0x821d30`: `addss xmm0, [0xbfdd24]` = `0x3f800000` = `1.0f` at `0x821dc9`,
`xor [eax+0xfc], 0x2` at `0x821ddc`). Consequences:

* the readback in `restore_position()` (`distancesquared <= 4`) always passes,
  including inside a wall; it proves the write, not the safety;
* the comment "The engine clamped the spot" in `restore_position()`
  (`_savequit_restore.gsc:554`) is not supported by `setorigin` itself; any
  later displacement comes from player movement on the next frames, which
  the settle check of §5 observes instead;
* the `+1.0` lift is why the probe evaluates the hull at `Q = P + (0,0,1)`,
  where `P` is the saved origin.

## 2. Lever inventory (item 1)

All rows below are registered in the **Android 2.3 guest** server tables
(reconstructed for this card, §8.1) and in the **PC** tables
(`research/evidence/pc-builtins.tsv`), with the same builtin id and argument
limits. "Body read" means the handler body was disassembled for this card.

| Lever | Guest 2.3 handler | PC handler | Id, args | What is proven | Role |
| --- | --- | --- | --- | --- | --- |
| `player setorigin(v)` | `PlayerCmd_setOrigin` `0x87d4f0` | `0x821d30` | `0x688`, 1 | Body read: no trace, no clamp, `z += 1.0`, teleport bit (§1) | the only mover |
| `player setplayerangles(v)` | `PlayerCmd_setAngles` `0x87bd9c` | `0x821ec0` | `0x695`, 1 | Registration only | facing |
| `player setvelocity(v)` | `PlayerCmd_SetVelocity` `0x87e3f0` | `0x821e30` | `0x700`, 1 | Registration only | zero momentum after the move |
| `playerphysicstrace(a, b)` | `Scr_PlayerPhysicsTrace` `0x4d8fdc` | `0x84e5d0` | `0x4ea`, 2 | Body read on both: `SV_TraceCapsule` (guest `0xfa1ef8`) with `playerMins (-15,-15,0)` / `playerMaxs (15,15,70)` (guest globals `0x33546a8`/`0x3354698`; PC `.rdata` `0xc8176c`/`0xc81778`), content mask `0x820011`, both pass-entity numbers `0x3ff` (none excluded); returns **only** `a + (b - a) * fraction` (guest `0x4d90e4-0x4d915c`) | standing-hull sweep: the collision probe |
| `physicstrace(a, b, [mins, maxs, ignore, mask])` | `Scr_PhysicsTrace` `0x4d82cc` | `0x84e230` | `0x4cc`, 2-6 | Body read (guest): args 2-5 are mins, maxs, ignore entity, int mask; `Scr_MakeArray` is unconditional after the trace, so it returns an **array** (stock reads `trace["position"]`, `_interactive_objects.gsc:176`); skips the entity field for `0x3ff`/`0x3fe` | not used in v1 (field set and default mask unverified) |
| `groundtrace(a, b, hitchars, ignore, ...)` | `Scr_GroundTrace` `0x4d3c88` | `0x84db50` | `0x33a`, 4-6 | Registration; `G_LocationalTrace` call; stock contract: `["position"]`, `["entity"]` undefined on world (`_zm_buildables.gsc:767-770`, `_zm_utility.gsc:3585`) | detect a mover/brushmodel underfoot |
| `bullettrace(...)` | `Scr_BulletTrace` `0x4cba10` | `0x85aac0` | `0x80`, 4-6 | Registration; stock `["fraction"]`, `["position"]`, `["normal"]` (`_zm_chugabud.gsc:527`) | not needed (ray, passes player clip) |
| `positionwouldtelefrag(v)` | `GScr_positionWouldTelefrag` `0x796cbc` | `0x84c550` | `0x502`, 1 | Body read: box `v ± (15,15)` x `[v.z, v.z + 70]`, `CM_AreaEntities` mask `0x2800000`, true only for a client entity passing a state test or an entity of type `14` (`_Scr_BoundsWouldTelefrag` `0x3de898`, tests at `0x3de980`, `0x3de9bc`). **Bodies only, not world geometry** | "nobody stands there" |
| `boundswouldtelefrag(mins, maxs)` | `GScr_BoundsWouldTelefrag` `0x77ca10` | `0x84c5f0` | `0x7b`, 2 | Same core as above | not needed |
| `spawn("script_origin", v)`, `ent istouching(vol)`, `ent delete()` | `GScr_Spawn` `0x7a582c`, `ScrCmd_IsTouching` `0x4e6094`, delete | `0x847aa0`, `0x849210` | `0x740`, `0x3db` | Registration; stock zone test pattern (`_zm_utility.gsc:447-474`, `_zm_zonemgr.gsc:48-62`) | zone membership of a point |
| `getentarray(v, k)` | `Scr_GetEntArray` (common) | `0x578c80` | `0x233`, 0-2 | Registration; already used by the mod | volumes, kill/life brushes |
| `player isonground()` | `GScr_IsOnGround` `0x78f794` | `0x858c10` | `0x3b2`, 0-1 | Registration only | settle check |
| `player getgroundent()` | `GScr_GetGroundEnt` `0x786c08` | `0x858cd0` | `0x887`, 0 | Registration only; world return value unverified | not used in v1 |
| `player arecontrolsfrozen()` / `freezecontrols(b)` | registered `methods__00acc988` | registered `player_methods` | `0x1c0` (freeze) | Registration only | no input during settle |
| `getnodesinradiussorted(...)` | `Scr_GetNodesInRadiusSorted` `0xe78a5c` | `0x619cc0` | `0x290`, 3-6 | Registration; stock spawn-search pattern (`_zm_chugabud.gsc:504-540`) | **not used**: see §6.3 |
| `linkto` / `unlink` | `ScrCmd_LinkTo` `0xa63f1c` | `0x439b60` | `0x41d` | Registration | not needed (no mover support in v1) |
| `teleport` | not a player method | | | Actor-only in stock usage | excluded |
| `getgroundposition`, `groundpos` builtin, navmesh queries, `capsuletrace`, point-contents query | **absent** from both tables | | | | excluded |

No builtin returns a trace's `startsolid`/`allsolid` flag: the 2.3 guest has
no `startsolid` or `allsolid` string at all (`strings -a`, 0 hits), and
`playerphysicstrace` returns only a vector. §4 is built around that limit.

Mask cross-reference: the same constant `0x820011` (built as
`mov #0x11; movk #0x82, lsl #16`) occurs in only 10 guest functions, among
them `BG_CheckProne` (player movement), `node_droptofloor` and
`Actor_DropPointToFloor`; `0x2800000` occurs only in `_Scr_BoundsWouldTelefrag`
and `SpawnSystem_SpotWouldTelefrag`. This ties the probe mask to the player
movement code, not to bullets (which pass player clip).

## 3. The life-or-death rule the probe must mirror

Stock `player_out_of_playable_area_monitor()` (`patch_zm/maps/mp/zombies/_zm.gsc:1467-1531`,
copied verbatim in the converted map, `zm_ccube_u_waw/maps/mp/waw/_waw2bo2_zm.gsc:1395-1440`,
enabled at `_waw2bo2_zm.gsc:46`) runs every 3 s and, when
`!in_life_brush() && (in_kill_brush() || !in_enabled_playable_area())`, kills
the player; in solo with `waiting_to_revive` it ends the game. The playable
predicate is "touching a `player_volume` (`script_noteworthy`) whose
`targetname` is an enabled zone" (`_zm.gsc:1442-1456`). Zones are enabled by
the zone manager when their door flags are set (`ccube` declares
`start_zone` → `zone1..8` through `enter_zone1..8`,
`zm_ccube_u_waw.gsc:572-582`).

So "inside the geometry" is not the only way to lose the player: a valid
floor in a zone whose door was not reopened kills him within 3 s. Zone
membership is therefore a mandatory check, evaluated after the door replay.

## 4. Minimum proof before the teleport (item 2)

Notation: `P` saved origin, `A` saved angles, `Q = P + (0,0,1)` (the hull
`setorigin` will actually produce), `S`/`Sa` the live spawn origin/angles
read just before the move. Constants are design values, named in the module
and covered by tests; none is claimed as an engine constant except the hull.

`U = 8` (sweep length), `EPS = 0.25` (endpoint tolerance), `STEP = 18`
(max drop to ground), `GROUND_SCAN = 64`, `ZONE_SETTLE = 20` polls of 0.05 s,
`SETTLE = 3` frames, `SETTLE_TOL = 4` units.

Checks, in this order; the first failure decides and nothing is moved:

| # | Check | Proof | Source of truth | Reason name |
| --- | --- | --- | --- | --- |
| K1 | Self overlap | The live player box at `S` (`±15` x `±15` x `[S.z, S.z + 70]`) must not intersect the probe column around `Q` (`±15` x `±15` x `[Q.z - GROUND_SCAN, Q.z + U + 70]`); boxes overlap when `abs(dx) < 30`, `abs(dy) < 30` and the vertical ranges intersect | `playerphysicstrace` excludes no entity (pass `0x3ff`), so the player's own body could cut the sweeps | `self-overlap` |
| K2 | Zone | `spawn("script_origin", Q + (0,0,40))`, then: touches >= 1 `player_volume` whose zone `level.zones[targetname].is_enabled`; touches no `kill_brush` unless it touches a `life_brush`; if the save's `zone` is not `""`, that zone is among the touched enabled ones. Poll up to `ZONE_SETTLE` while the only failure is "zone known but not yet enabled". Always `delete()` the probe entity | Monitor predicate (§3); `+40` offset copied from stock `check_point_in_enabled_zone` (stricter than the monitor, which uses the whole player) | `zone-none`, `zone-disabled`, `zone-mismatch`, `kill-brush` |
| K3 | Bodies | `positionwouldtelefrag(Q)` is false | §2 row, body read | `occupied` |
| K4 | Hull free (pair sweep) | `d = playerphysicstrace(Q + (0,0,U), Q)` with `distance(d, Q) <= EPS` **and** `u = playerphysicstrace(Q, Q + (0,0,U))` with `distance(u, Q + (0,0,U)) <= EPS` | See the argument below | `hull` |
| K5 | Ground | `g = playerphysicstrace(Q, Q - (0,0,GROUND_SCAN))`, require `Q.z - g.z <= STEP + 1` | hull trace with the movement mask, so player-clip floors count | `ground` |
| K6 | Static ground | `r = groundtrace(Q + (0,0,4), Q - (0,0,GROUND_SCAN), 0, player)`; refuse when `isdefined(r["entity"])` and `r["position"][2] >= g.z - 4` | stock `["entity"]` contract (§2) | `ground-entity` |

Why two opposite sweeps (K4). The traces expose no start-solid flag. Under
convex-brush trace semantics (a trace starting inside a brush and leaving it
is not cut by that brush; one that starts and ends inside it is all-solid
with fraction 0), let `B` be any solid overlapping the hull at `Q`:

* if the hull at `A = Q + (0,0,U)` is outside `B`, the down sweep enters `B`
  before `Q`, so `d` stops short of `Q`: refused;
* if the hull at `A` is inside `B` too, both ends of the up sweep are inside
  the same convex solid: all-solid, `u = Q`: refused.

A single down sweep is not enough: starting inside a closed door that reaches
the floor, the sweep leaves no cut and lands on the floor at `Q`, a false
pass. This argument is a **hypothesis about T6 collision** (brushes, patches,
terrain, xmodel collision and brush-model entities); experiment 1 (§9) is
what turns it into evidence. Until then the live mode stays off by default.

What is provable in GSC alone, and what needs the engine (as the card asks):

| Proof | Status |
| --- | --- |
| Decision logic, ordering, constants, reasons, rollback | Pure GSC, testable offline |
| Zone membership / enabled state / kill-life brushes | GSC over proven builtins (`spawn`, `istouching`, `getentarray`) and stock level fields |
| Hull clear and ground distance | Proven builtin (`playerphysicstrace`), but its *meaning* (startsolid behaviour) rests on engine collision semantics: experiment 1 |
| No body at the point | Proven builtin, body read |
| Mover underfoot | Proven builtin (`groundtrace`), field semantics from stock usage only |
| A true "is this point inside solid" query, the start-solid flag, a navmesh/pathing reachability test, simulating the next `Pmove` frames | **Exige un appel moteur**: no registered builtin on either target. Not used; if experiment 1 fails, the fix is a different builtin combination or a native patch justified by that failure, never a guess |

## 5. Teleport, verification and the failure contract (item 3)

After K1-K6 pass and only in mode `2`:

1. `f = player arecontrolsfrozen()`; `player freezecontrols(1)`.
2. Record `S = player.origin`, `Sa = player.angles`.
3. `player setorigin(P)`; `player setplayerangles(A)`; `player setvelocity((0,0,0))`.
4. Readback: same rule as today (`distancesquared(origin, P) <= 4`,
   `distancesquared(angles, A) <= 0.01`); expected to pass by construction
   (§1), kept as a write check.
5. Settle: `wait 0.05` x `SETTLE`; then require `player isonground()`,
   `distancesquared(player.origin, P) <= SETTLE_TOL^2`, and the K2 zone
   predicate evaluated with the player entity itself (`player istouching`).
6. `player freezecontrols(f)` in every path.

Failure handling, by construction never silent and never "inside":

* **Any K check fails** (modes 1 and 2): no `setorigin` call at all. The
  player stays at the spawn the engine chose (a legal spawn by definition).
  Report `position-unproven:<reason>` in `report.unsupported`.
* **Step 4 or 5 fails**: `setorigin(S)`, `setplayerangles(Sa)`,
  `setvelocity((0,0,0))`, readback against `S` (same tolerance), report
  `position-unproven:settle`. `setorigin` cannot refuse (§1), so the rollback
  write cannot fail; if its readback still fails, use the existing terminal
  route (`_savequit_diag::fail("position: rollback readback failed")`, gate
  held) rather than open the round with an unknown transform.
* The position step runs **inside the gate** (before the round is released),
  after `apply_core_world` and the door readback in
  `_savequit_generic::restore()`, so zombies are still held and a refusal is
  shown in the same warning route as every other omission.
* **Mode 1 (dry-run)**: run K1-K6, never move, report
  `position-dryrun:pass` or `position-unproven:<reason>`.
* **Mode 0, or a prerequisite world step was skipped/failed**: no probe, report
  `position-world-unproven` (unchanged legacy meaning).
* Every run writes one diagnostic line (dvar `sq_diag_position`, through
  `_savequit_diag`): mode, `P`, `S`, each check's raw value (`d`, `u`, `g`,
  `r` entity/defined, zone names touched/enabled, telefrag) and the verdict.
  This line is what experiments 1-3 read.

After a refusal the next capture records where the player really is (the
live origin); nothing is carried forward, consistent with "capture the
observed state".

## 6. What happens to the current contract (item 4)

### 6.1 Flags

| Field | Today | After |
| --- | --- | --- |
| `plan.retain_position` | 1 on the generic plan: skip relocation | Kept, narrowed to "the player phase does not relocate" (`apply_restore`/`verify_player` unchanged). Still 1 on the generic plan |
| `plan.position_probe` | absent | New, 1 on the generic plan only. `_savequit_generic::restore()` calls the probe module after the world readback |
| `report.retained` `"position"` | added | **Removed** (inaccurate: the next capture overwrites the origin) |
| `report.unsupported` | `position-world-unproven` always | `position-world-unproven` (not run), `position-unproven:<reason>` (refused), `position-dryrun:pass` (dry-run) |
| `report.restored` `"position"` | never on generic | Added on a verified live teleport |

### 6.2 Names that say "position not replayable"

* `position-world-unproven`: the probe was not run. Kept for continuity with
  existing reports and tests.
* `position-unproven:<reason>`, `<reason>` in `self-overlap`, `zone-none`,
  `zone-disabled`, `zone-mismatch`, `kill-brush`, `occupied`, `hull`,
  `ground`, `ground-entity`, `settle`: the probe ran and refused.

### 6.3 Deliberately out of v1 (to `notes/BACKLOG.md`)

* **Nearest safe node fallback** (stock `getnodesinradiussorted` + telefrag +
  zone + trace, as `_zm_chugabud.gsc:504-540`): it would place the player at
  a point that was never observed. The product rule prefers an explicit
  refusal over a re-derived state.
* **Stance replay** (`getstance`/`setstance` exist): a crouched/prone save
  under a low ceiling fails K4 with the standing hull and is refused.
* **Map extensions** (TranZit, Nuketown, Die Rise) keep their current
  player-phase relocation; adopting the probe there is a separate decision.

### 6.4 Capture change (schema field already declared)

`mod/_savequit_schema.gsc:37` declares `zone` ("TODO: runtime fallback zone
identity; v1 captures empty") and `_savequit_capture.gsc:51` writes `""`.
Capture records the enabled zone whose `player_volume` the **player entity**
touches; `""` when there is no `level.zones`, no touched enabled zone, or more
than one (ambiguity is not resolved by guessing). Restore treats `""` as "no
recorded zone" (legacy saves included): K2 then only requires an enabled
volume. The schema comment and the round-trip fixture change with it.

### 6.5 Packaging constraint (product invariant, 2026-11-10)

The probe is **a GSC module of the already-loaded Save & Quit mod**
(proposed `mod/_savequit_position.gsc`, one concern), activated by the dvar
`sq_pos_probe` (plus `sq_pos_probe_selftest` for experiment 1). It is never a
`mods/<other>/`, an `.iwd`, a separate `mod.ff`, or an "install then load"
step: on the port a custom map consumes the single mod slot. No PC-only
throwaway mod is part of this plan; the PC and Android experiments run the
same shipped module.

Script budget: the 2.3 port loads at most **64 custom scripts per VM**
(`research/t6requiem-2.3-loader.md` on branch `wt/t_4a3775fa`, not yet on
`main`). `mod/` holds 55 `.gsc` today; the new module makes 56. The code card
must recount the deployed set (probes included) and stay under the cap; if
it cannot, the probe goes into `_savequit_generic.gsc` (182 lines) instead
of a new file.

## 7. Offline verification plan (item 5)

New suite `tools/lib/position_probe_tests.py`, driven by the existing
offline harness `tools/lib/gsc_offline.js`, run by `tools/test_roundtrip`.
The harness gets a small world model: axis-aligned solids (world and
brush-model entities), `player_volume` / `kill_brush` / `life_brush` boxes
mapped to `level.zones`, bodies, and stubs implementing the semantics of §4
(`playerphysicstrace` as a swept AABB with the convex start-inside rule,
`groundtrace` with `entity`, `positionwouldtelefrag`, `spawn`/`istouching`/
`delete`, `isonground`, `arecontrolsfrozen`/`freezecontrols`, `setvelocity`).
The stubs model the *hypothesis*; the suite tests the *decision*.

Required cases (each asserts the report and the exact call log):

1. Open floor, enabled zone, mode 2: one `setorigin(P)`; all probes before
   it; `restored` has `position`; no `position-*` in `unsupported`; freeze
   state restored.
2. Closed door brush through the hull at `Q` (touching the floor): `hull`;
   no `setorigin(P)`; origin still `S`.
3. Thick solid containing both `A` and `Q`: `hull` (up sweep).
4. Solid containing `A` only (low ceiling): `hull` (refusal direction).
5. No ground within `STEP + 1`: `ground`.
6. Ground is a brush-model entity: `ground-entity`.
7. Zone disabled for the whole bound: `zone-disabled`; zone enabled at poll
   `k < ZONE_SETTLE`: pass.
8. Saved zone differs: `zone-mismatch`; saved zone `""`: pass on any
   enabled volume.
9. Kill brush without life brush: `kill-brush`; with life brush: pass.
10. Body at `Q`: `occupied`. Player hull near `Q`: `self-overlap`.
11. Settle failure (`isonground` false, or drift): rollback `setorigin(S)`,
    `position-unproven:settle`, final origin `S`.
12. Mode 0: no trace called, `position-world-unproven`. Mode 1: traces
    called, no `setorigin`, `position-dryrun:pass`.
13. Probe entity always deleted (count of live `script_origin` unchanged),
    including on early failure.
14. `report.retained` never contains `position` on the generic path (update
    `generic_plan_tests.py:96-103,250-258` and `extension_tests.py`).
15. Capture: one touched enabled zone recorded; zero or two → `""`.
16. Call-surface guard `tools/test_mod_builtins.py` passes with the new names
    (all present in the guest TSV; the 2.3 TSV is identical, §8.1).

What offline cannot prove, left to the device: the real trace semantics
(K4), the timing of zone enabling after door replay, `isonground` after a
teleport, and whether a map's own monitor callback agrees with K2.

## 8. Evidence

### 8.1 Android 2.3 builtin tables reconstructed (new)

* Target: `/home/elo/.hermes/evidence/t6requiem-2.3-apk/extracted/assets/guest/t6zm_guest.elf`,
  SHA-256 `ea0004e48e55d75da037fd951726faf648a9a595f61ae3a8b05a84447ed0eeba`.
* Script: `research/evidence/position-restore/guest23_tables.py`, adapted
  from `research/evidence/extract_guest_tables.py` with the 2.3 constants read
  from `ghidra_copy_image_data` (`0x1007644`): 46,357 copy records at
  `0x183c2b8`, blob base `*(u32*)0x1956be8 = 0x126e238`, fixups at `0x18c63f8`
  (36,724 applied), table bases from the ELF symbols (`functions` `0x2106108`,
  `common_functions` `0x1f33370`, `methods__*`). 2.3 adds an x87 branch for
  10-byte records (`ghidra_is_x87_value`); 9-character NUL-terminated names
  are copied raw, the 25 other 10-byte records are skipped (none is a table
  name).
* Output: `research/evidence/position-restore/guest23-server-builtins.tsv`,
  1,516 rows, SHA-256 `905fcd06…98b9` (full digests in `SHA256SUMS`).
  **The (table, name, builtin id, min, max) set is identical to the 2.1 TSV
  `research/evidence/guest-server-builtins.tsv`** (`diff` empty). The call
  surface proven for 2.1 therefore holds for the 2.3 build on the phone;
  handler addresses differ.

### 8.2 Bodies read

`research/evidence/position-restore/guest-2.3-asm/` (guest 2.3):
`Scr_PlayerPhysicsTrace`, `Scr_PhysicsTrace`, `Scr_GroundTrace`,
`PlayerCmd_setOrigin`, `GScr_positionWouldTelefrag`,
`GScr_BoundsWouldTelefrag`, `_Scr_BoundsWouldTelefrag`.
`research/evidence/position-restore/pc-asm/` (PC `t6zm.exe`, SHA-256
`2aff340f…`): `playerphysicstrace` `0x84e5d0` (push `0x820011`, `0x3ff`,
bounds `0xc8176c`/`0xc81778`), `positionwouldtelefrag` `0x84c550`,
`setorigin` `0x821d30`, and the `.rdata` dumps of the bounds
(`-15,-15,0` / `15,15,70`) and of the `1.0f` lift.

### 8.3 Stock and map scripts

PC stock tree `artifacts/pc-round-source-recovered/source/patch_zm` (ignored
by git, see `research/pc-round-source-recovery.md`): `_zm.gsc:1396-1531`
(life/kill brushes, playable predicate, monitor), `_zm_utility.gsc:431-474`
(point-in-zone pattern), `_zm_zonemgr.gsc:23-150`,
`_zm_chugabud.gsc:500-540` (stock safe-node search), `_zm_buildables.gsc:767-770`
(`groundtrace` entity contract), `_gameobjects.gsc:655`
(`playerphysicstrace` returns a vector). Converted map:
`artifacts/ccube/gsc/source/zm_ccube_u_waw/maps/mp/waw/_waw2bo2_zm.gsc:46,1395-1440`,
`maps/mp/zm_ccube_u_waw.gsc:572-582`.

### 8.4 Repository

`mod/_savequit_generic.gsc:151-155`, `mod/_savequit_restore.gsc:243-246,
339-349, 546-558`, `mod/_savequit_capture.gsc:44-51`,
`mod/_savequit_schema.gsc:37`, `mod/_savequit_deployed.gsc:313-317`.

## 9. Next three experiments

All three use the shipped mod only (no second mod, no separate pack), on PC
first then on the phone (`adb -s 192.168.1.134:40805`, root
`/sdcard/Emu/pluto_t6_full_game`, dvars read from `players/config_zm.cfg`).

1. **Trace semantics self-test** (`sq_pos_probe_selftest 1`). At the next
   boundary, with the player standing still, run K4/K5 on targets derived
   from the live origin `L`: (a) `L` itself (expected pass, or `self-overlap`
   if the player's body cuts the sweeps, which fixes K1's need), (b) `L - (0,0,40)`
   (inside the floor: expected `hull`), (c) the origin of one *closed*
   `zombie_door` brush model at floor height (expected `hull`: proves brush
   models block the hull trace), (d) `L + (0,0,2000)` (expected `ground` or
   `hull`). Record raw `d`, `u`, `g` per target. Pass criterion: every
   expectation holds on PC and on Android. A false pass on (b) or (c) blocks
   the live mode and reopens §4.
2. **Dry-run on the real save** (`sq_pos_probe 1`): resume the
   `zm_ccube_u_waw` slot of 2026-11-10 (origin `[-127.684, 191.281, 117.148]`)
   and one Green Run save taken behind an opened door. Read
   `sq_diag_position`: verdict, zone touched/enabled (and the poll count
   before enabling), `d`, `u`, `g`. Expected `position-dryrun:pass` for both;
   any refusal is analysed against elo's in-game observation of that spot.
3. **Live acceptance** (`sq_pos_probe 2`, Android): resume the same two saves,
   confirm the player stands at the saved spot facing the saved yaw, stays
   alive more than 6 s (two monitor periods), completes the next round, and
   the next save records the new live origin. Negative case: a test slot whose
   origin is moved 40 units down (written with the existing save tooling)
   must give `position-unproven:hull` and the player at spawn. Only after
   this run does the default of `sq_pos_probe` move from `1` to `2`.

## 10. Risks and what invalidates them

| Risk | Invalidated by |
| --- | --- |
| T6 collision does not follow the convex start-inside rule (false pass of K4) | Experiment 1 (b)/(c) |
| The player's own body blocks the probe (pass entity none) | Experiment 1 (a); K1 already refuses the near-spawn case |
| Zone enabling after door replay is slower than `ZONE_SETTLE` | Experiment 2 poll count |
| A map installs `level.player_out_of_playable_area_monitor_callback` or its own kill rule | Settle zone check, plus the 6 s survival in experiment 3; per-map extension if needed |
| A mover underfoot missed by the ray (ledge on an elevator) | Accepted residual; movers are at their load position on resume, map extensions own moving parents |
| Script cap (64) exceeded by one more file | Recount in the code card (§6.5) |

## Unverified

* The start-inside / all-solid behaviour of `SV_TraceCapsule` for every T6
  collision kind (brush, patch, terrain, xmodel collision, brush-model
  entity). Argued, not measured: experiment 1.
* Which bodies have content `0x800000` (shared by the probe mask `0x820011`
  and the telefrag mask `0x2800000`); whether the live player's body cuts a
  `playerphysicstrace`.
* The client field tested by `_Scr_BoundsWouldTelefrag` (`<= 9` at
  `0x3de980`) and the meaning of entity type `14`; only "bodies, not world"
  is claimed.
* `groundtrace` result fields beyond the stock `position`/`entity` usage;
  `physicstrace` field set and default mask.
* `isonground()` and `setvelocity()` semantics right after `setorigin`; the
  number of frames the player needs to settle.
* `getgroundent()` return value on world ground.
* PC: only `playerphysicstrace`, `positionwouldtelefrag` and `setorigin`
  bodies were read; other PC rows are registration only.
* That the saved `zm_ccube_u_waw` origin lies in `start_zone`: the volumes are
  brush models whose bounds are not in the extracted map entities.
