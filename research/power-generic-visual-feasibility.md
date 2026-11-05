# Generic power and switch visuals: source feasibility
> Portability note (2026-11-05, commit 12ebe21): the `level flag_exists(...)`
> recommendation in this report is **not portable** to the Android guest; the
> shipped guard reads `level.flag` directly. The findings below are kept as written.


2026-11-05. Owner: owl. Task: ab1d9bd6-f4f1-4571-bac4-1754b28f663e.
Scope: recovered PC T6 GSC and DLC5 scripts only. No game execution, native
analysis, mod changes or deployment. No Android acceptance is implied.

The shared function is a useful **best-effort power-on primitive**, not a
complete generic replay of every map's power handler. A visual fallback is
possible for recognized switches, but neither a 0.5-second deadline nor the
absence of angle movement proves that a map listener will never run.

## Source notation and coverage

- `P` = `artifacts/pc-round-source-recovered/source/patch_zm/maps/mp`.
- `U` = `artifacts/pc-round-source-recovered/source/patch_zm/common_scripts/utility.gsc`.
- `D` = `artifacts/dlc5/extraction-probe`.
- `M` = `artifacts/map-compatibility/source`.
- `T` = `artifacts/deployed-replay-transit/source/zm_transit_patch/maps/mp`.
- `D/<map>` below means `D/maps/<map>-verified/source/maps/mp`.

Paths and line numbers refer to local generated GSC text, not original developer
source line numbers. All inspected source files identify gsc-tool as generator.
Asylum, Cosmodrome and Theater main scripts have extracted binary `.gsc` files
but no corresponding main `.gsc` in their `-verified/source/maps/mp` trees.
Their readable FX/helper scripts do not establish their main power handlers.
See also `research/dlc5-graywolf.md` (main recovery remains unsuccessful).
Searches covered `P`, `D` readable `.gsc`, `M`, and `T`; a missing match is not
proof of absence in the game or in arbitrary custom maps.

## 1. Flag declarations and safe reads

**An undeclared flag is not a safe false value.** `U:649-659`, `flag()`, asserts
that both the argument and `level.flag[flagname]` are defined. The exact runtime
handling of that assert is not established here; callers must satisfy it.
`flag_init()` creates `level.flag` and initializes the entry to 0 unless a true
value is supplied (`U:674-704`). `flag_set()` has an initialization assert inside
a `/# ... #/` debug block, then unconditionally writes 1, notifies `level`, and
updates trigger permissions (`U:706-714`). Do not present that debug assert as
an unconditional retail error.

`flag_exists()` is receiver-sensitive: `self == level` checks `level.flag`;
otherwise it checks `self.ent_flag` (`U:792-812`). The generic global guard must
therefore be **`level flag_exists("power_on")`**, before reading `flag("power_on")`.
Do not initialize an absent flag just to fabricate support.

`flag_wait()` waits for existence, then waits only while the stored value is
false (`U:733-739`); existence polling is `U:620-630`. It does not assert merely
because declaration is late, but can wait indefinitely if declaration never occurs.

Power-related declaration inventory (not an inventory of unrelated quest flags):

| Scope/map | Declaration and evidence |
| --- | --- |
| Shared stock zombies | `power_on`, `start_zombie_round_logic`, `initial_players_connected` are initialized by `_zm::init_flags`, `P/zombies/_zm.gsc:1127-1142`; `_zm::init()` calls it at line 125. Thus the normal shared path declares power, rather than every map declaring it separately. |
| TranZit | Additional `switches_on`, `T/zm_transit_power.gsc:43`; the handler later sets/clears it at 63/87. |
| Shangri-La | `left_switch_pulled`, `right_switch_pulled`, `left_switch_done`, `right_switch_done`, `D/zm_temple/zm_temple_power.gsc:13-16`. |
| Moon | Quest flags `sam_switch_thrown` and `switch_done`, `D/zm_moon/zm_moon_sq_sc.gsc:17`, `D/zm_moon/zm_moon_sq.gsc:40`; these are not substitutes for global power. |
| Cosmodrome | Helper flags `lander_power`, `rerouted_power`, `switches_synced`, `D/zm_cosmodrome/zm_cosmodrome_lander.gsc:17`, `D/zm_cosmodrome/zm_cosmodrome_eggs.gsc:24-25`; main unavailable. |
| Five / Der Riese / Die Rise / Buried | Inspected power handlers use the shared global `power_on`; no separate declaration in those handler bodies (locations in §3). This does not prove every launch variant uses identical initialization. |

## 2. Shared function, availability, and repetition

`P/zombies/_zm_game_module.gsc:119-140`,
`turn_power_on_and_open_doors()`, is a concrete shared function, with no map
callback dispatch in its body. It writes `local_doors_stay_open = 1`,
`power_local_doors_globally = 1`, sets `power_on`, writes clientfield
`zombie_power_on = 1`, then notifies electric/local-electric zombie doors.
The normal shared init registers that clientfield at `P/zombies/_zm.gsc:127`.

Readable DLC5 callers include Nacht (`D/nacht-verified/source/maps/mp/zm_prototype.gsc:68-70`),
Shi No Numa (`D/zm_sumpf/zm_sumpf.gsc:124-127`), Five, Moon, Der Riese and
Shangri-La (§3). This proves reuse, **not universal loading by any custom map**.
The inspected source search found one definition in `P`; no per-map replacement
of this qualified function was established. Die Rise and Buried implement their
own trigger handlers instead of calling it (§3).

**No strict idempotence guarantee.** Assignments converge to the same values,
but there is no already-on guard: `flag_set` re-notifies, and every door is
notified on every invocation. Side effects of all notification recipients have
not been proven idempotent. Five's flag listener itself calls this primitive
(`D/zm_pentagon/zm_pentagon.gsc:305-306`), so even a single generic invocation
can cause a second map-driven invocation. The generic caller should skip its
own restore call when global power is already on, and should not poll-call it.

The shared power infrastructure supports a flag already on before its listener:
`P/zombies/_zm_power.gsc:54-98` waits for round logic, builds powered items,
then starts `watch_global_power()`; lines 43-51 use state-based `flag_wait`.
This supports a generic best-effort power route. It does not replay all
map-specific zone connections, animations, or quest machinery.

## 3. Switch inventory and handler ownership

Model names and trigger names are different roles; never rotate a trigger just
because its name contains “switch”. These are source references, not a BSP
entity inventory, and do not prove uniqueness of a targetname on custom maps.

| Map | Model / trigger targetname | Handler evidence and behavior |
| --- | --- | --- |
| Five | `elec_switch` / `use_elec_switch` | `D/zm_pentagon/zm_pentagon.gsc:290-324`: trigger sets flag; separate `wait_for_power()` waits on global flag, calls shared primitive, rotates -90/0.3, sounds, perks, teleporter init, FX at `elec_switch_fx`. |
| Moon | `elec_switch` / `use_elec_switch` | `D/zm_moon/zm_moon.gsc:1203-1253`: trigger calls shared primitive; flag listener rotates -90/0.3 and sends perk/door/client notifications; FX struct `elec_switch_fx`. |
| Der Riese | `power_switch` / `use_power_switch` | `D/zm_factory/zm_factory.gsc:654-683`: **trigger-driven**, rotates -90/0.3, shared primitive, exploder, trigger deletion, FX at `power_switch_fx`, then zone connections. Global flag alone does not execute that trigger continuation. |
| Shangri-La | `elec_switch_left`, `elec_switch_right` / `power_trigger_left`, `power_trigger_right` | `D/zm_temple/zm_temple_power.gsc:9-25,36-98`: triggers set side flags; side listeners rotate -90/**0.5**; global `on_power_on()` sets both pulled flags; `wait_for_power()` waits both done flags plus 1 s before shared primitive. Two-stage water mechanism, not a single 0.3-second lever. |
| Die Rise | `elec_switch` / `use_elec_switch` | `M/zm_highrise_patch/maps/mp/zm_highrise.gsc:1112-1140`: **trigger-driven**; unpauses perks, rotates -90/0.3, sets power only after rotation, sends notifications/exploders. FX uses a hardcoded position, not a generic FX struct. |
| Buried | `elec_switch` / `use_elec_switch` | `M/zm_buried_patch/maps/mp/zm_buried_power.gsc:9-34`: **trigger-driven**, unpauses perks, rotates -90/0.3, sets flag/clientfield after rotation; FX uses model origin offset and angles. |
| TranZit | `powerswitch_p6_zm_buildable_pswitch_lever` / `powerswitch_buildable_trigger_power` | `T/zm_transit_power.gsc:32-87`: waits for the buildable, trigger-driven on/off loop, -90 then +90, `switches_on` lifecycle; also body/hand targetnames at 32-36. Not a generic single static lever. |
| Nacht / Shi No Numa | No manual global switch established in these startup paths | Nacht lines 68-70 and Sumpf lines 124-127 in §2 turn on after `start_zombie_round_logic`. Do not invent a switch. |
| Asylum / Cosmodrome / Theater | **Not established** | Main source unavailable in the requested decoded trees; FX declarations alone cannot supply targetnames or handler mode. |

Other switch-looking entities are not generic global-power candidates:
`punch_switch` in `D/zm_pentagon/zm_pentagon.gsc:473,712` (PaP),
`zip_line_switch` in `D/zm_sumpf/zm_sumpf_zipline.gsc:157`,
`switch_left/right` in `D/zm_sumpf/zm_sumpf_trap_pendulum.gsc:31-32`.

## 4. Reading angles and detecting rotation

**`.angles` is a stock readable entity field.** Strong relevant example:
`M/zm_buried_patch/maps/mp/zm_buried_power.gsc:18,27-28` rotates the model,
waits for `rotatedone`, then reads `master_switch.angles` for `anglestoforward()`.
`P/zombies/_zm_ai_dogs.gsc:209` also reads component `ai.angles[2]`.
No `getangles()` or `getroll()` is needed for this plan.

This establishes stock use of the final orientation of a rotated model. It
does **not** establish interpolation timing on Android, numeric wrap rules,
angle tolerances, or a universal “already powered” angle. Stock waits for
`rotatedone`; a listener starting late can still be pending after 0.5 s.
Compare wrapped orientation with a tolerance if implementing a probe; exact
vector equality and a magic timeout are not proven completion criteria.

A before/after comparison misses a switch already turned before the first
sample: no movement can mean **already dressed**, not **needs another -90**.
Conversely a future delayed listener can rotate after the fallback. A generic
angle-delta fallback is therefore heuristic, with a possible double rotation.
It cannot claim safe once-only dressing from these sources alone.

## 5. Sparks, sound, and undefined values

`switch_sparks` is map-initialized, not assigned by the shared power primitive.
Positive definitions:

- `D/zm_moon/zm_moon_fx.gsc:27`, `D/zm_pentagon/zm_pentagon_fx.gsc:26`,
  `D/zm_temple/zm_temple_fx.gsc:31`, `D/zm_sumpf/zm_sumpf_fx.gsc:40`.
- `D/zm_asylum/zm_asylum_fx.gsc:87`, `D/zm_cosmodrome/zm_cosmodrome_fx.gsc:42`,
  `D/zm_theater/zm_theater_fx.gsc:28` (readable FX, despite missing mains).
- `M/zm_highrise_patch/maps/mp/zm_highrise_fx.gsc:16` and
  `M/zm_buried_patch/maps/mp/zm_buried_fx.gsc:16` load a different FX asset
  under the same key from the common electrical burst used by the DLC5 examples.

These positives do not establish definition on every map. No such assignment
was found in the readable Nacht source tree or in `P/zombies/_zm.gsc`.
The native behavior of `playfx(undefined, ...)` is **not established by GSC
sources**, so no assertion about an engine exception or safe no-op is made.
Stock demonstrates the guard pattern explicitly:
`P/zombies/_zm_weap_cymbal_monkey.gsc:190-191` checks `isdefined` before `playfx`.

Require defined `level._effect`, the `switch_sparks` entry, FX spot, and spot
origin before the cosmetic call. FX location is not universally derivable from
lever origin (§3: two struct names, hardcoded position, Buried offset).
`zmb_switch_flip` is positively used in the listed handlers, but its availability
on arbitrary custom maps is unproven. A missing cosmetic must not undo power.

## 6. Startup order versus the mod's map_start

The mod calls `map_start()` from its synchronous initial-round callback after
its previous callback: `mod/_savequit_main.gsc:65-91`.
Stock `P/zombies/_zm.gsc:3400-3401` invokes `initial_round_wait_func` in
`round_think`; lines 3262-3265 allow `round_think_func` override.

Map-side launch sites are visible: Five `D/zm_pentagon/zm_pentagon.gsc:94,113,123`
calls `_zm::init()`, launches `electric_switch`, then launches `post_main`;
Moon `D/zm_moon/zm_moon.gsc:150,167-169` has the same local ordering.
Their electric handlers launch their flag listeners before waiting for use
(Five 295-296; Moon 1208-1210). Temple initialization itself first waits for
`initial_players_connected` (`D/zm_temple/zm_temple_power.gsc:11`).

These are source order facts, **not a proven cross-map happens-before relation**
between every listener reaching its wait and the mod's replay. Map init, common
round logic, threads, waits, and optional callback overrides are distinct paths;
missing main scripts and arbitrary custom code prevent a universal proof.
There is no shared “all power listeners ready” barrier established here. A
0.5-second delay cannot substitute for that contract.

## 7. Already-set flags and listener liveness

The premise needs a distinction. A thread that has **not reached** `flag_wait`
will still pass it later when the flag is true (`U:733-739`): no missed-edge
problem for that state-based wait. A thread that has **already completed** its
one-shot handler does not restart just because `flag_set` notifies again.
Five and Moon handlers end after the FX/sounds (§3); `_zm_power::watch_global_power`
instead loops, waiting for clear after on (`P/zombies/_zm_power.gsc:43-51`).

No stock general-purpose “is this thread still waiting on this flag?” query
was established in the inspected sources. Current flag state and model angle
are observations of state, not introspection of thread liveness. Replaying
visuals solely because liveness is unknown is not justified. Already-on power
and an already-dressed switch should remain untouched; a recognized trigger-only
map may need dressing, but the angle-delta test alone cannot prove that need.

## What is proven / what remains a hypothesis

Proven by the cited bodies: initialized-flag precondition; receiver-sensitive
existence check; state-based wait; shared primitive and its repeated notifications;
multiple handler architectures; stock `.angles` read after rotation; map-specific
FX initialization and placement; per-map extra functional effects.

Hypotheses to validate: universal custom-map availability of the module,
clientfield and sound; 0.5 s as sufficient; angle delta as safe once-only detection;
complete functional restore from shared power plus dressing; Android behavior.

## Consequence for 5549f632

**Keep:** generic on/off observation guarded by the `power_on` flag (read
`level.flag` directly — the `level flag_exists(...)` form is PC-only, see the
portability note at the top of this file); a shared primitive as **best-effort
ON restore** when initialized and currently OFF; extension ownership for special
mechanics; named omissions on unknown maps.
Saved OFF should not force a default-on map off with this ON-only primitive.
An absent flag is unsupported/unknown, not evidence of OFF.

**Remove as guarantees:** universal idempotence; “all listeners are ready at
map_start”; “no angle movement after 0.5 s means safe to rotate”; “shared power
plus rotation restores the complete map handler”. Do not expand the generic
recognizer to Temple's two-stage or TranZit's buildable switches by name alone.
Do not synthesize trigger events or delete/hide unknown triggers: handler use
of a player and per-map actions has not been generalized safely.

**Add guards:** global flag existence before reads/writes; skip own ON replay
when already ON; re-check model existence and `.angles` after any wait; require
a unique recognized model (not use trigger), a defined FX table/key and a defined
FX spot/origin before sparks. Keep cosmetics optional. A local once guard only
prevents the mod repeating itself; it does not stop a delayed stock listener.
Treat sound availability and animation safety as unverified unless map evidence
or runtime probes establish them. With the present evidence, shipping no forced
visual fallback and a named visual omission is safer than claiming the heuristic
is generic and safe. If retained experimentally, expose that limitation explicitly.

## Unverified

Three next concrete experiments, in order (not executed by this task):

1. On PC, instrument Five/Moon, Der Riese and a simple custom map: timestamp
   listener launch, initial-round gate, flag existence/value, trigger identity,
   and model angles before ON replay, then at bounded 50 ms steps for 2 s.
   Include already-ON startup and a deliberately delayed listener; detect double rotation.
2. On PC, compare normal activation with one shared ON replay and a repeated
   replay: perks/PaP access, electric/local doors, Der Riese zone reachability,
   trigger usability and switch orientation. Separately probe missing FX/sound
   in a disposable test map to establish native failure behavior without risking
   a real save. This distinguishes cosmetic success from functional completion.
3. Repeat the accepted PC cases on Android, including missing flag/effect,
   default-on maps, delayed listener and repeated replay. Log angle normalization,
   final orientation, warnings and functional state. Only then claim Android
   acceptance or retain a timed fallback as a measured capability.
