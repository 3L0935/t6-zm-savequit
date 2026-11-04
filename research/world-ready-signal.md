# Android startup: can GSC observe “world ready”?

2026-11-04. Research only: no mod changes, deployment, or device run.

## Recommendation

**No examined signal is established as an Android client/world-load barrier. Do
not change restore scheduling yet.** Measure the stock intro completion first,
with spawn-generation and replay-dependency observations alongside it. Keep the
initial round callback held during measurement; do not release it to obtain a
“ready” event that is itself downstream of that release. Do not select a fixed
delay, an arbitrary N-frame quiet window, or “the second weapon raise”.

The best *candidate to test*, not an accepted implementation, is the conjunction
of stock `initial_blackscreen_passed`, completion of the preserved map callback,
a current spawned/playing/alive player, and the concrete dependencies required
by the selected replay plan. These establish server-side prerequisites only.
If the later visible raise occurs after that conjunction, reject it as a client
readiness barrier. A stable player position can be a diagnostic but cannot prove
that no future stock/client work will overwrite restored state.

The task brief reports two weapon raises and an earlier TranZit position-readback
failure on Android. These are reported observations, not a new captured trace
here. They do not establish that the second raise is a second server spawn.

## Evidence boundary and reproducibility

All extracted script findings below are **PC stock T6 bytecode decompilations**;
they are not proof of identical Android script execution. Android acceptance is
T6Requiem's aarch64 guest, not the PC i386 executable. Existing Android runtime
coverage is [round-gate-android.md](round-gate-android.md) and
[evidence/android-gate/markers.log](evidence/android-gate/markers.log): callback
entry at 2050 ms, startup flag at 3850 ms while the callback remained blocked.
This directly disproves equating startup-flag availability with callback return.

Source abbreviations (local extracted files, ignored by git):

- `Z`: `artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/zombies/_zm.gsc`;
  SHA-256 `eecd7660136b90c904ec25ae6dd4d01a1b96feb0e5aa1a497fe003d6e2e4f0ce`.
- `S`: same root, `maps/mp/gametypes_zm/_globallogic_spawn.gsc`;
  `869ae412cd3a4002823ad6ab2637367ef14eab7c3f4fd53c16bb5e66827078a6`.
- `M`: same root, `maps/mp/zombies/_zm_zonemgr.gsc`;
  `4858b5a81fce516041506ab89c0d4045d4d5071d323f955561a35a5482c5873b`.
- `T`: `artifacts/deployed-replay-transit/source/zm_transit_patch/maps/mp/zm_transit.gsc`;
  `a672629acc0d02b0ff097cef824b8a1bba120f627f468052d3878740bc46f752`.
- `Town`: same root, `maps/mp/zm_transit_standard_town.gsc`;
  `d4c98633dea9f40e7bce31495fbfb2496d8c1e5908038a006348a27c09e15a8a`.
- `B`: [guest-server-builtins.tsv](evidence/guest-server-builtins.tsv), SHA-256
  `c63a26f99c6205484a3cad5d6d8a3131acd565b603a35aae6ce99b21645b616b`.
  See [inventory scope](evidence/guest-server-builtins.scope.md) for guest image
  reconstruction and ELF SHA-256. These are guest virtual addresses, not offsets.

No native REA analysis was needed for these source/table findings; no REA Evidence
ID is claimed. The previously extracted guest ELF path is absent on this host
at investigation time, so no handler body was inspected anew.

## Candidate audit: proven offline semantics and limits

Costs below are algorithmic estimates, not device timing measurements. “O(1)”
means a field/flag or one builtin query, excluding scheduling and dvar recording.

| Candidate | Source and established meaning | Stability / read cost | What it does not prove |
|---|---|---|---|
| Alive, playing, position/weapon unchanged for N samples | `S::spawnplayer`, 149–195 sets `sessionstate="playing"`, health and `hasspawned` during setup. `B`: `isalive` → `GScr_IsAlive` `0x78ae08`, `getvelocity` → `ScrCmd_GetVelocity` `0x4e44c0`, `getcurrentweapon` → `PlayerCmd_getCurrentWeapon` `0xa1697c`. | Snapshot only; respawn, movement, physics or weapon setup can invalidate it. O(1) per sample, O(N) observations. | Being alive/quiet is not client loading completion. Frozen controls manufacture apparent stability. No evidenced value of N makes it sufficient. |
| `level.inGame` | Case-insensitive word search `\bingame\b` in the two extracted source roots above returned no matches. | No producer or lifecycle established. Existence query O(1); treating undefined as false could wait forever. | No basis to use it as a stock barrier; a similarly named mod field would not establish stock semantics. Bounded search, not proof that no other asset defines it. |
| `spawned` / `player_spawned` | `S::spawnplayer` 149–157 notifies these **before** session/health setup. | Event, not latched readiness. O(1) observer; listener must exist before event. | End of spawn, client presentation, later reset. |
| `spawned_player` / end of spawn | `S::spawnplayer` 367–385 performs `waittillframeend`, then notifies at 369; perk max-health work still follows. `Z::spectator_respawn` 2599–2618 notifies and then starts post-respawn, melee/perk work. | Repeats on respawn; track generation and entity, not a one-time boolean. O(1) per event. | Completion of all threaded callbacks or weapon animation/render/streaming. Missing a notification is not a false state. |
| `initial_players_connected` | `Z::onallplayersready` 281–343 checks counts and playing state, sets flag at 335 **before** texture check and intro fade. | Latched startup fact in examined path. O(1). | Texture/intro/map completion. |
| `aretexturesloaded()` | `Z` 337–338 polls it. `B` row 81, entry `0x1ed87b0`, routes to `Scr_isPC()` `0x4d3410`. | Registered callable, O(1) call count; handler complexity/return semantics not established here. | The table name cannot establish actual texture readiness. Shared handler is a warning requiring body/run evidence, not proof it always returns true. |
| `initial_blackscreen_passed` / `passed_introscreen` | `Z::fade_out_intro_screen_zm` 220–276 sets intro alpha 0, waits, sets `passed_introscreen`, restores control/UI and finally sets the flag. | Startup latch in this body, O(1). | Fade scheduling is not a client acknowledgement. The stock time waits do not become a justified new restore delay. |
| Map initial callback returned | `T::initial_round_wait_func` 2035–2038 waits only on `initial_blackscreen_passed`. `Z::round_think` 3397–3401 calls callback synchronously. | O(1) wrapper marker, once per initial path. Preserve original callback. | On TranZit this is not independent corroboration of intro flag; it is the same condition. Android Town callback control was measured, not streaming. |
| No round transition / startup flag / `start_of_round` | `Z::round_think` 3454–3477 starts spawner at 3459 **before** notification at 3460. Startup flag producer `Z` 346–350 is a timer. | Event/counter observations O(1). “No event yet” is not readiness. | Cannot wait for `start_of_round` while holding the gate upstream, nor release it without allowing round work. No round transition says nothing about client loading. |
| `zones_initialized` | `M::manage_zones` 652–703 initializes/enables initial zones, installs flag waits, creates keys/newzones, then sets flag at 702, **before** `begin_spawning` wait and scanning loop. Old implementation also sets it at 867. | Initialization latch; zone membership/activity remains dynamic. O(1) flag, O(zones) full validation. | Current zone scan/occupancy, replay targets, physics or rendering completion. |
| Required entities/map state | `Town::main` 28–53 creates collision and chest state before intro flag, then turns on power/doors after flag and issues perk notifications later. Existing adapter `mod/_savequit_transit_power.gsc::preflight`, 20–47 checks powerswitch stub, buildablezone, pieces and trigger. | O(targets) field checks; entity searches may scan entities. Cache references only with validity checks. | A generic flag does not prove these asynchronous operations finished. Existing preflight is an example, not a complete readiness contract or Android proof. |
| `isswitchingweapons()` | `B` row 825 → `PlayerCmd_IsSwitchingWeapons` `0x87302c`. | O(1) calls; actual covered weapon states require body inspection. | Name/registration does not prove it covers raising or detects the second visible raise. No generic “all loading done” builtin is established by this bounded inventory audit. |

Important dependency: `Town` starts post-intro work on another script thread.
An intro flag and callback return can therefore coexist with unfinished map
work. Waiting on a flag is a prerequisite check, not a join of all its consumers.
Current addon `mod/_savequit_main.gsc::sq_map_start_hold` already preserves and
calls the previous callback before `map_start()`. Adding that same callback
wait again would not supply a new readiness guarantee.

## Device experiment for every candidate (proposal, not executed)

Use a separate diagnostic-only probe in a future authorized test. No TP, give/
take weapon, replay, config persistence, changed fade, or new delay. Observe stock
startup first, then repeat with the initial callback held to expose dependencies.
Record before the earliest spawn via the existing early init seam; report
`missed/undefined`, never infer that an unobserved event did not happen.

Each launch gets a nonce. Clear only `sq_wr_*` diagnostic dvars; write a small
fixed set of event records using `setdvar` (`B`: `GScr_SetDvar` `0x79a120`) and
`gettime` (`GScr_GetTime` `0x786a20`). Values carry
`nonce|event|first_time|last_time|count|spawn_generation|value`. Keep separate
first/last/count fields if values exceed the accepted size. Do not overwrite the
first occurrence when later spawn events arrive. Repeated launch nonce prevents
stale dvar readings from being mistaken for fresh evidence. Read dvars through
the already verified device config/console route; `setdvar` alone does not prove
disk persistence. Use the game log for detailed transition records and capture
video with visible diagnostic time for correlation: GSC time is not wall time.

| Candidate | Proposed dvar / when to write | What reading it would establish |
|---|---|---|
| Alive/stable | `sq_wr_player`: first alive/playing and every change to entity, health, origin, velocity, weapon; `sq_wr_quiet`: current consecutive unchanged sample count. Sample once per distinct server frame, not a tight same-frame loop. | Server observation interval and late resets. Compare quiet counts at both visual raises; no N is accepted in advance. |
| `level.inGame` | `sq_wr_ingame`: `undefined` at init, then any definedness/value change through visible completion. | Whether field exists on this map/build and its timing, not its semantics without a producer. |
| Spawn start/end | `sq_wr_spawn_begin` for `spawned`/`player_spawned`; `sq_wr_spawn_end` for each `spawned_player`, with generation and entity. | Whether the second raise correlates with another server spawn. No extra event means investigate client/weapon path, not add “wait for spawn #2”. |
| Connected | `sq_wr_connected`: initial state and first flag transition. | Position in actual startup order, particularly whether it precedes both raises. |
| Textures | `sq_wr_textures`: first value and every change, including first frame where callable. | Return-value chronology only. Constant true before visible loading finishes rejects this signal. |
| Intro completion | `sq_wr_intro`: separately timestamp `passed_introscreen` and `initial_blackscreen_passed`. | Whether intro completion precedes/follows late raise; a prior timestamp falsifies it as a sufficient barrier on that run. |
| Map callback | `sq_wr_callback`: entry and return of preserved callback, plus diagnostic hold entry/exit separately. | Callback duration and relationship to intro/second raise, without confusing wrapper completion with original callback return. |
| Round lifecycle | `sq_wr_round`: startup flag, gate entry/return, round number and `start_of_round`/`end_of_round` counts, registered early. | Whether proposed wait depends on releasing the gate or starts zombie work too early. |
| Zones | `sq_wr_zones`: first zones flag, key count and relevant zone definitions/activity changes. | Server graph versus scan availability; flag alone is insufficient. |
| Replay targets | `sq_wr_targets`: missing-mask and first all-present time for the exact saved-plan references, including collision model/doors/buildable stubs/zone/pieces/trigger as applicable. Only query; do not invoke replay callbacks. | Existence and identity of inspected prerequisites, not successful restoration. Later disappearance invalidates readiness. |
| Weapon transition | `sq_wr_weapon`: current weapon and switching boolean on every change, tied to generation. | Whether that builtin observes either visible raise. Unchanged values cannot identify a renderer-only transition. |

The probe must not wait for readiness before starting its observers. A timeout
may terminate diagnosis with a missing-condition report; it must never turn into
“timeout means ready”. Sampling cadence is measurement resolution, not a restore
delay. Run overhead should be measured against an uninstrumented control; avoid
per-frame dvar writes when no state changes. A finite trace cannot prove all
future overwrites absent; validate any accepted condition with later replay
readbacks in a separately authorized implementation test.

## Unverified

1. **First experiment: Android chronology without restoration.** Town and TranZit,
   cold process and warm map reload, repeated runs; correlate every candidate
   above with both visible raises. Pass for further study: no late spawn/reset
   after proposed readiness, and the signal remains reachable while the initial
   round callback is held. A single earlier readiness observation falsifies a
   universal barrier. No count of successes proves all maps.
2. **Second experiment: resolve texture/weapon semantics.** Recover the exact
   acceptance ELF and inspect `Scr_isPC` `0x4d3410` and
   `PlayerCmd_IsSwitchingWeapons` `0x87302c`; correlate their sampled outputs with
   the first experiment. If no server observable matches the late raise, trace
   the port/client completion path and seek an existing GSC-visible handshake.
   Do not justify a native patch until the data route blocker is established.
3. **Third experiment: prerequisite and overwrite audit.** With a candidate
   supported by experiments 1–2, record all targets used by real Town/TranZit
   plans, the final stock spawn generation and origin/weapon changes across the
   gate. Only then propose implementation and a separate device replay test
   checking position immediately and after the late startup activity. Preserve
   existing position tolerance/readback; never suppress the TranZit failure.

Still open: cause of the late raise, Android parity of each PC script body,
handler return semantics, complete per-map dependency sets, and any reliable
client-load handshake. No Android readiness acceptance is claimed.
