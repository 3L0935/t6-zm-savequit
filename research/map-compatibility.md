# Stock BO2 compatibility beyond Green Run

Owner: owl. Static audit, 2026-11-04. No mod changes or deployment.
This report extends, rather than supersedes, [stock-maps.md](stock-maps.md).
Green Run's device acceptance is the task's supplied baseline; no new device
acceptance is claimed here. **No other map is supported by current v6 on the
strength of this audit.**

## Evidence boundary and notation

The inspected scripts are decompiled **PC T6 x86 stock patch fastfiles**, not
Android aarch64 scripts or measured Android runtime behavior. The port is the
acceptance target. Its overrides, DLC5 overlay and initialization order must be
checked before implementing these conclusions. Static mechanisms below are
observations; adapter size/order and refusal policies are design proposals.

`R = artifacts/map-compatibility/source/`. Every abbreviated citation below
expands to a real file under R, with generated-source line numbers:

| Prefix | Directory relative to R |
|---|---|
| H | `zm_highrise_patch/maps/mp/` |
| B | `zm_buried_patch/maps/mp/` |
| P | `zm_prison_patch/maps/mp/` |
| O | `zm_tomb_patch/maps/mp/` |
| N | `zm_nuked_patch/maps/mp/` |
| D | `zm_transit_dr_patch/maps/mp/` |

For example `H/zm_highrise.gsc:1112–1140` identifies that exact file and body.
The tracked [inventory](evidence/map-compatibility-inventory.json) preserves
input/tool hashes, source hashes, line counts and extraction limitations.
Extraction read only the game installation and wrote ignored repo artifacts.
Reproduce into a **new** output directory:

```sh
python3 tools/gsc_sources.py --output artifacts/map-compatibility-repro \
  --unlinker /home/elo/.local/share/t6-savequit/tools/oat/Unlinker \
  --gsc-tool /home/elo/.local/share/t6-savequit/tools/gsc/gsc-tool \
  /home/elo/SSD2TB/Games/pluto_t6_full_game/zone/all/zm_{highrise,buried,prison,tomb,nuked,transit_dr}_patch.ff
```

The observed exit was **1**, with 697 script assets and four operation errors:
disassembly and decompilation each rejected the two Origins `.gsh` assets
`zm_tomb_giant_robot.gsh` and `zombies/_zm_ai_mechz.gsh`. Neither body is used
as evidence here. Source inventory contains 351 server `.gsc` files excluding
animscripts/createfx/createart. Counts include common scripts repeated in zones;
they are not counts of independent features. Base-zone-only code and mapents
were not re-extracted in this pass. Prior base mapents findings remain in
[stock-maps.md](stock-maps.md), with their own hashes and limitations.

The seven native base/patch names in that report's `zone-all.txt` inventory
are Green Run, Die Rise, Buried, Mob, Origins, Nuketown and `zm_transit_dr`.
The last is explicitly covered below. The nine BO1/WaW DLC5 assets are a separate
port overlay, not extra stock BO2 maps: [map-key-dlcs.md](map-key-dlcs.md) and
[evidence/map-key-dlcs.json](evidence/map-key-dlcs.json). Their internal FF
inventory was not recovered there; no per-mechanic compatibility is inferred.

## What current v6 actually stores

`mod/_savequit_schema.gsc:9–60` is the field registry: launch identity, map,
round, timestamp, character, scoreboard, player perks, up to three weapon
records/ammo, melee/equipment, transform, zone, door/debris IDs, opaque power,
craftable flags, quest flags, speed/delay, solo revive counters, buildable
pieces/tables and deployed equipment. It does **not** declare machine slot
assignments, future special-round schedules, generator ownership, plane trip
state, maze layout or a time-bomb snapshot. `zone` is currently captured empty
and `wonder_quest` is an empty object (`mod/_savequit_capture.gsc:51–61`).
Player perks and weapon slots are possession, not the world's machine state
(`:35–43,147–171`).

Only TranZit registers a lifecycle adapter (`mod/_savequit_main.gsc:39–40`,
`mod/_savequit_transit.gsc:5–15`); missing adapters return `capture: no adapter`
(`mod/_savequit_adapters.gsc:67–75`). Power dispatch also routes only to
TranZit (`:130–135`), and absent power getters produce an empty object
(`mod/_savequit_capture.gsc:258–262`). **Empty data on another map must not be
interpreted as an observed OFF state or absence of progression.**

Current diagnostics include `power`, `craftable:<id>`, and `character`
(`mod/_savequit_restore.gsc:92–140`),
`buildable-table:quest-unsupported` (`mod/_savequit_buildables_plan.gsc:23–25`),
and `buildable-table:shared-instances`
(`mod/_savequit_buildables_graph.gsc:45–47`). Some are report entries, not
terminal refusal. The `refuse:*` labels below are **proposed named hard gates**,
not diagnostics falsely claimed to exist. Detect them before any irreversible
world replay. Unsupported state must never disappear behind an empty capture.

## Matrix legend and shared acceptance

**G**: same generic mechanism can be reused, conditional on the stated check;
this means static reuse, never runtime acceptance. **A**: map adapter required.
**X**: outside current v6; proposed refusal label given. **U**: unverified,
withheld from compatibility claims. Each table row gives both evidence and a
remaining device check. Mixed labels distinguish ordinary possession from
world/quest state.

For every map, verify launch identity and map callback readiness before the
round gate; compare captured state before quit and after cold Android resume;
prove quit preserves, down/revive preserves, and game-over destroys the save.
Check NEW GAME never writes before a save, and saves cannot cross map/mode keys.
These are acceptance requirements, not experiments performed here.

## Die Rise (`zm_highrise`)

| Element | Classification, evidence and required work | Remaining in-game measurement |
|---|---|---|
| Power | A, X in v6: single switch waits for trigger then rotation, perk unpause, notifications and `power_on`; `H/zm_highrise.gsc:1112–1140`. No construction gate in this body. Proposed `refuse:highrise-power`. | Fresh OFF, saved OFF/ON, machine lighting and door consumers after replay; no double activation. |
| Buildables | A: same `_zm_buildables` family as TranZit; registers springpad, slipgun, keys, ekeys, sq_common, 13 declared pieces; `H/zm_highrise_buildables.gsc:8–19,23–55`. Custom trigger/buy/plant callbacks require audit, not a copied allowlist. | Partial/complete/held pieces, randomized placement identity, callbacks and surviving pickup after resume. |
| Wonder weapons / quests | G candidate for held slipgun weapon/ammo, A for constructed availability (`H/zm_highrise_buildables.gsc:35–50`); X for quest progression (`sq_common`, same file:19). Proposed `refuse:highrise-quest`; weapon restoration alone is insufficient. | Held/dropped/built-but-not-taken Sliquifier; quest state detection before save. |
| Doors / debris | G candidate for ordinary blockers; elevator doors are A, with distinct animation state (`H/zm_highrise_elevators.gsc:60–76,93–100`). Generic IDs/replay in `mod/_savequit_restore.gsc:320–335,375–395` do not cover those animations. | Inventory all ordinary door/debris IDs at init; compare collision/pathing and elevator door cycles. |
| Perks / machine slots | G player perks; A world assignment: randomized elevator perk structs, per-elevator `perk_type`, PaP and `perks_ready` (`H/zm_highrise_elevators.gsc:800–912`). | Freeze observed mapping, resume every slot, buy/use PaP and test Who's Who down/revive separately. |
| Special equipment | A springpad deployment: `triggerthink`, four parts (`H/zm_highrise_buildables.gsc:23–34`); current deployed replay requires a stock `place_fn` (`mod/_savequit_deployed.gsc:75–80`). Proposed X `refuse:highrise-deployed` until proven. | Place/pick up/use after resume; ownership and collision. |
| Position / spawn | G on stationary safe floor; A on elevator: machine/player transport cannot be represented by a world transform alone (`H/zm_highrise_elevators.gsc:36–52,293–299`). Proposed X `refuse:highrise-moving-elevator`. | Save on every floor, elevator cabin/roof, falling edge; choose explicit safe landing policy and validate it. |
| Round / counters | G scoreboard/round; A special schedule: `level.leaper_round_count`, `level.next_leaper_round` initialized and randomized after rounds (`H/zombies/_zm_ai_leaper.gsc:540–565`), absent from v6 schema. | Save before/after leaper rounds; next occurrence, count, free-perk reward and spawn speed/delay. |
| Transits | A elevators and keys, not a TranZit bus; elevator registry `H/zm_highrise_elevators.gsc:293–299`, keys `H/zm_highrise_buildables.gsc:51–55`. X moving transport until checkpoint policy approved. | Floor, direction, key usage and reachable paths across cold resume. |

A bounded adapter project is plausible for stationary checkpoints, ordinary
progression and a switch. Full fidelity also needs persistent machine mapping
and leaper schedule fields. This is not a one-function power patch.

## Buried (`zm_buried`)

| Element | Classification, evidence and required work | Remaining in-game measurement |
|---|---|---|
| Power | A, X in v6: one-way switch body, no build gate; `B/zm_buried_power.gsc:9–34` rotates switch, unpauses perks, notifies doors/client and sets power/clientfield. Proposed `refuse:buried-power`. | OFF/ON resume and all electrical consumers. |
| Buildables | A same buildable family, but many extra objects: `B/zm_buried_buildables.gsc:79–155,190–216,280–306` registers turbine/springpad/subwoofer/headchopper plus booze/candy/chalk/sloth/keys and quest objects. No blanket callback approval. | Partial/completed tables, each held piece, remaining spawn positions; prevent actor/inventory items being misclassified as benches. |
| Wonder weapons / quests | G candidate for held `slowgun_zm` (Paralyzer FX and registration: `B/zombies/_zm_weap_slowgun.gsc:14–29`); X time-bomb snapshot/quest state. Time-bomb custom enemy contract and saved globals: `B/zombies/_zm_weap_time_bomb.gsc:23–35,316–340,742–759`; detailed bodies in [buried-time-bomb.md](buried-time-bomb.md). Proposed `refuse:buried-timebomb`, `refuse:buried-quest`. | Paralyzer heat/flight behavior, armed bomb, carried bomb, quest progress and refusal detection. |
| Doors / debris | G ordinary blockers; A Leroy barriers: separate `sloth_barricade` inventory and flags (`B/zombies/_zm_ai_sloth.gsc:588–624,628–701`). Generic zombie_door/debris scan misses that namespace. | Broken jail/other barriers remain traversable; reconstruct initial inventory and flag consumers. |
| Perks / machine slots | G player possession; A custom Vulture callbacks (`B/zombies/_zm_perk_vulture.gsc:23,180–182`), X unrepresented world reward/machine progression until inventoried. Random-slot mechanism is U, not assumed identical. | All machine/PaP identities, slots if any, Vulture behavior and free-perk/reward persistence. |
| Special equipment | A turbine plus springpad/subwoofer/headchopper (`B/zm_buried_buildables.gsc:109–128,190–216,280–306`); same ID is not proof of same callbacks. X active Leroy state (`B/zm_buried.gsc:2034–2108`). Proposed `refuse:buried-sloth-state`. | Deployment owner/health/use; Leroy jail/free/booze/candy actions, carried crawler and ability to continue interacting. |
| Position / spawn | G stationary transform; A maze layout affects reachability: randomized permutations and blocker pool (`B/zm_buried_maze.gsc:60–102`). Proposed X `refuse:buried-maze-state` until observed layout captured. | Save inside/outside maze and mansion; no entombment or reset of opened passages. |
| Round / counters | G round/score; A time-bomb round integration/custom registrations (`B/zombies/_zm_weap_time_bomb.gsc:23–35`) and map/actor state. Global round number is not that snapshot. | First resumed wave and ghost/reward timing; cross-check time-bomb refusal before mutation. |
| Transits | A fountain flags/teleports (`B/zm_buried_fountain.gsc:69–79,129,172–208,259–274`). Proposed X `refuse:buried-fountain-state`. | Both fountain directions, destroyed/intact state and safe destination during transition. |

The switch itself is cheap. A useful Buried run also changes barriers, actor
state, chalk and maze/fountains. Calling full Buried support a simple switch
adapter would hide those obligations. Start with a restricted adapter only if
all omitted progression can be detected and refused explicitly.

## Mob of the Dead (`zm_prison`)

| Element | Classification, evidence and required work | Remaining in-game measurement |
|---|---|---|
| Power | A design, X v6 `refuse:prison-afterlife-power`: independent interactions emit script-specific notifications (`P/zombies/_zm_afterlife.gsc:1717–1838`). Trip reward increments iteration and at 2 emits `unlock_all_perk_machines` (`P/zm_alcatraz_sq.gsc:1345–1357`); consumer damages all perk shockboxes (`P/zm_alcatraz_classic.gsc:275–285`). This proves all-perk unlock, not every electrical circuit. | Before/after first bridge round trip; distinguish all-perk unlock, local doors/gondola/laundry and any port-wide power behavior. |
| Buildables | A new capture traversal, X v6 `refuse:prison-craftables`: shield, packasplat, quest key, plane/refuel registrations (`P/zm_alcatraz_craftables.gsc:14–29`); framework stores `craftables_crafted`, `zombie_craftablestubs`, `.crafted` and shared inventory (`P/zombies/_zm_craftables.gsc:160–197,1286–1312,1579–1597`). Not TranZit `.built` state. | Solo shared part pickup, partial plane/fuel and complete shield/acid upgrade tables. |
| Wonder weapons / quests | G ordinary weapon possession only; X quest ownership `refuse:prison-quest`: Blundergat macguffins (`P/zm_prison_sq_bg.gsc:20,39–55`), soul catchers (`P/zm_alcatraz_weap_quest.gsc:17–55,398–404,471`). | Blundergat variants, Retriever/upgraded reward ownership and repeat acquisition prevention. |
| Doors / debris | G ordinary groups; A afterlife custom door handler (`P/zm_prison.gsc:124,1073–1156`) and nixie dock/key gates (`P/zm_alcatraz_sq.gsc:562–587`). X `refuse:prison-special-gate`. | Key, shockbox and quest door collision/pathing plus ordinary purchased groups. |
| Perks / machine slots | G player possession conditional on map revive semantics; A machine clientfields (`P/zm_prison.gsc:458–465`) and trip unlock above. X `refuse:prison-machine-power`. | Each local perk before/after unlock; down/afterlife/revive allowance and machine use, not just HUD perk icons. |
| Special equipment | A shield/craftables, afterlife identity and resources; `P/zm_alcatraz_craftables.gsc:45–57`, `P/zombies/_zm_afterlife.gsc:1717–1838`. X `refuse:prison-afterlife-state`; v6 solo revive fields cannot establish afterlife equivalence. | Shield health/owner, live versus afterlife transform, remaining afterlives and revival continuation. |
| Position / spawn | G candidate on prison floor; A bridge/player transport (`P/zm_alcatraz_sq.gsc:1186–1283`). X `refuse:prison-flight-state`. | Prison/bridge/afterlife spawn checkpoints; restore world gates before moving player. |
| Round / counters | G round/score; A trip iteration, fuel/piece/bridge state (`P/zm_alcatraz_sq.gsc:47–57,93–99,1345–1357`). Brutus-specific spawn handling (`P/zm_prison.gsc:1211–1226`) needs independent scheduling audit. | First resumed wave, Brutus locks and subsequent bridge/fuel cycles. |
| Transits | A designed checkpoint model for plane/return/fuel and gondola; plane state `P/zm_alcatraz_sq.gsc:1186–1244,1338–1360`; local interact model above. X `refuse:prison-transport-state`. | Each trip/return boundary and gondola stop; no duplicate plane or unusable return route. |

Needs a design before coding: local power plus unlock milestone, afterlife,
craftables and trip ownership. Preserve the project requirement of global power
after the first bridge visit as a port acceptance criterion; PC evidence here
establishes the narrower all-perk reward and its iteration condition.

## Origins (`zm_tomb`)

| Element | Classification, evidence and required work | Remaining in-game measurement |
|---|---|---|
| Power | A design, X v6 `refuse:tomb-generators`: six registered IDs (`O/zm_tomb_capture_zones.gsc:330–345`), ownership/counter/clientfield transitions (`:1362–1468`), PaP enable/disable (`:301–325`). Never a single boolean. | Every subset, lost/recaptured generator, PaP when all six held; save during capture/attack must refuse or reach a defined checkpoint. |
| Buildables | A craftables family, X `refuse:tomb-craftables`: drone, shield, four staffs, gramophone (`O/zm_tomb_craftables.gsc:38–72,198–315`); random gramophone item locations (`:17–33`). | Partial/shared/carried parts, randomized locations and complete callback effects. |
| Wonder weapons / quests | X `refuse:tomb-staff-quest`: staff owner/clientfield (`O/zm_tomb_craftables.gsc:1333–1342`), charger insertion/charge/ammo (`O/zm_tomb_main_quest.gsc:71–144`); four upgrade puzzles and eight-stage EE detailed in [stock-maps.md](stock-maps.md#origins-generator-power-craftables-and-quest-stages). | Every staff held/inserted/upgraded, owners, charger/reward state; detect partial EE before capture. |
| Doors / debris | G ordinary door/debris mechanism; map-specific bunker cleanup and price changes (`O/zm_tomb_utility.gsc:1432–1470`). A for quest gates/portals. | Initial inventory, deleted debris, flags, collision and generator-dependent routes. |
| Perks / machine slots | G player perks; A generator-enabled machines and box/PaP (`O/zm_tomb_capture_zones.gsc:1362–1426,301–325`); random perk pool/weights (`O/zm_tomb.gsc:1193–1202`). X unrepresented machine state `refuse:tomb-machine-state`. | Actual slots/pool outcome, power per machine, purchases and PaP after generator loss/recapture. |
| Special equipment | A drone and shield lifecycle; drone counters and state (`O/zm_tomb_craftables.gsc:67–72,198–221`); X `refuse:tomb-drone-state` until checkpoint defined. | Deployed/returning drone, shield health, pickup and later redeployment. |
| Position / spawn | G stationary transform only; A portal/gramophone dependency (`O/zm_tomb_craftables.gsc:290–315`), custom spawn failsafe (`O/zm_tomb.gsc:592–627`). X `refuse:tomb-portal-state`. | Main map versus elemental realm, safe exit availability, tank/robot hazard positions. |
| Round / counters | G round/score; A generator totals and map enemy selection (`O/zm_tomb.gsc:283,386`, `O/zm_tomb_capture_zones.gsc:1362–1468`). Mech body unavailable in this extraction. | Generator attack cadence and Panzer cadence before/after resume; do not derive schedules from round alone without proof. |
| Transits | A design for portal dependencies and moving transport; gramophone registration above is verified, tank state closure remains U. Proposed X `refuse:tomb-transport-state`. | Realm entrance/exit, tank stops/cooldown and in-motion save refusal. |

Origins requires a new checkpoint/state design for reversible generator
ownership, craftables and staff ownership/charging. It remains outside v6 even
if all six generators happen to be ON in a particular save.

## Nuketown Zombies (`zm_nuked`)

> **Shipped 2026-11-04: player-state-only adapter.** The measured launch tuple
> `zm_nuked` + `zstandard` + `nuked` is accepted and
> `mod/_savequit_nuketown.gsc` replays the player and the round (scoreboard,
> weapons, perks, equipment, position, spawn scalars). Machines/Pack-a-Punch are
> not restored and are named (`nuketown-machines`); doors and debris are named
> (`nuketown-doors`, `nuketown-debris`). Debris capture reads the `script_flag`
> the stock custom debris function sets, because Nuketown keeps the trigger in
> place; the mapents extraction in `RECON.md` shows every Nuketown debris
> declares one. Unrepresentable player loadout and all
> saved map progression are refused before mutation. The table below still
> describes the work needed for a full world restore; none of its U rows is
> closed by this step.

| Element | Classification, evidence and required work | Remaining in-game measurement |
|---|---|---|
| Power | A small map model: standard mode sets `power_on` (`N/zm_nuked_standard.gsc:21`); machine availability still independent. Proposed v6 gate `refuse:nuked-machine-state`, not a fabricated buildable power switch. | Fresh solo power and every delivered machine; actual port mode selection. |
| Buildables | U: no map buildables owner in this patch's inventoried server filenames; absence from patch is not absence from loaded base/common scripts (inventory JSON). X `refuse:nuked-uninventoried-buildables` if runtime discovery finds any. | Enumerate all runtime buildable/craftable registries; absence must be observed. |
| Wonder weapons / quests | G candidate for ordinary weapon/ammo registry; U map-specific quest completeness: patch inventory contains map/perk/standard modules but no dedicated quest owner. X `refuse:nuked-uninventoried-quest` for any discovered state. | Actual weapon registry, variants/ammo, map extras and no repeat acquisition caused by resume. |
| Doors / debris | G candidate ordinary blocker route (`mod/_savequit_restore.gsc:320–335,375–395`); N patch inventory is not a mapents inventory. No exact group counts asserted. | Capture initial authored/runtime IDs, buy each door/debris and compare flags/collision/pathing. |
| Perks / machine slots | A mandatory: five machine definitions, randomized solo revive and other machine structs (`N/zm_nuked_perks.gsc:21–40,46–94`); random selection/delivery (`:138–164`), physical placement/trigger/power (`:166–240`). Player perks alone are insufficient. | Preserve observed machine→slot mapping and delivered set, Quick Revive removals, future arrival and PaP. |
| Special equipment | G candidate ordinary equipment IDs; U extras until runtime registry audit (same patch inventory and v6 schema). Proposed X `refuse:nuked-unknown-equipment`. | Carry/use/replenish every registered item; distinguish unsupported special deployables. |
| Position / spawn | G candidate fixed-floor transform; initial gate callback exists (`N/zm_nuked.gsc:102,372`). Machine blockers change placement (`N/zm_nuked_perks.gsc:205–220`). | Cold resume each accessible area, avoid in-flight arrival damage and recreated blockers. |
| Round / counters | G round/score; A delivery schedule: thread-local random target round (`N/zm_nuked_perks.gsc:138–143`) and five arrival ranges plus random wall-time delays (`:370–384`), absent from schema. | Resume between and at arrival thresholds; no instant catch-up burst, duplicate or reordered machines. |
| Transits | U: no dedicated map transport owner in patch inventory; delivery vehicle is verified (`N/zm_nuked_perks.gsc:166–199`) and is not proof of player transport. Proposed X `refuse:nuked-unknown-transit` if discovered. | Inventory usable player transport; delivery continues from a defined stationary checkpoint. |

Best first candidate for a **bounded map adapter**, conditional on runtime
inventory closing the U rows. It still needs machine mapping/delivery state
and control over stock initialization. Current v6 has no such fields; a clean
versioned extension or explicit map checkpoint payload is required. Do not
re-roll machine positions on resume.

## Additional native asset: `zm_transit_dr`

Do not conflate this distinct asset with the already validated Green Run Diner
survival zone. `D/zm_transit_dr.gsc:199` sets default `zcleansed`;
`D/zm_transit_dr_gamemodes.gsc:14–16` registers `zcleansed` at `diner`.
`D/zm_transit_dr.gsc:40–53` declares weapon progression and `:232` installs its
initial wait callback. Thus it is an additional mode-bearing asset, not
proof of another solo classic survival map.

| Element | Classification and evidence | Remaining in-game measurement |
|---|---|---|
| Power | X mode out of scope; no power behavior inferred from filename (`D/zm_transit_dr_gamemodes.gsc:14–16`). | Identify any Android solo survival override and its actual power model. |
| Buildables | X same mode gate; common `_zm_buildables` appears in inventory but does not establish live map registration (inventory JSON). | Runtime registry only if scope changes. |
| Wonder weapons / quests | X weapon progression differs (`D/zm_transit_dr.gsc:40–53`). | Verify mode's progression rules if ever admitted. |
| Doors / debris | X mode gate; no mapents extracted for D (inventory limitation). | Initial runtime inventory if scope changes. |
| Perks / machine slots | X mode gate; common perk script inventory is not a slot layout. | Actual machines/power if a solo override is supplied. |
| Special equipment | X mode gate; included common equipment scripts do not prove possession rules (inventory JSON). | Runtime registry for any admitted override. |
| Position / spawn | X mode gate despite initial wait callback (`D/zm_transit_dr.gsc:232,731`). | Spawn/team identities and actual map key. |
| Round / counters | X progression mode does not establish the solo inter-round contract (`D/zm_transit_dr.gsc:40–53,199`). | Confirm whether an inter-round save boundary exists in any override. |
| Transits | X mode gate, no transport proof from shared TranZit script names. | Actual traversability only if scope changes. |

Proposed named refusal for all these rows: `refuse:mode-zcleansed`. Grief,
Turned and co-op remain outside this task; no code for them is proposed.

## Work order and explicit v6 decision

This is a relative engineering order inferred from the evidence, not measured
implementation time or a promise of map acceptance:

1. **Nuketown**: close runtime inventory gaps, then adapter for observed machine
   mapping/delivery and fixed-floor checkpoints. Smallest evidenced subsystem
   set; not supportable by replaying a global power flag alone.
2. **Die Rise**: reuse buildable capture selectively; adapter for switch,
   machine assignments, elevator checkpoints and special-round schedule.
   Restrict moving elevators/quests with detectable hard refusals first.
3. **Buried**: switch adapter is small, but full usable-map support is larger:
   Leroy barriers/state, chalk/inventory, maze/fountains, equipment callbacks
   and time bomb exclusions. A restricted adapter is possible only after
   detecting every omitted state; otherwise design the extra checkpoint data.
4. **Mob**: design afterlife/local power plus trip unlock, craftables and plane
   return loop, then implement adapters. Not a simple extension of TranZit.
5. **Origins**: design generator loss/recapture, staffs/charging/ownership,
   craftables and realm/transport checkpoints first. Broadest dependency set.

**Simple-adapter candidates:** Nuketown and a deliberately bounded Die Rise,
where “adapter” includes explicit persistent map data and initialization hooks,
not merely a boolean setter. Buried's power-only slice fits this category;
full Buried does not yet have proven closure. **Design required:** Mob and
Origins, plus full Buried if actor/maze/time-bomb progression is included.
**Outside current v6:** all five unaccepted maps, especially Die Rise/Buried
power, Mob and Origins; `zm_transit_dr`/Turned remains outside solo scope.
No native patch blocker is demonstrated. Continue on the GSC/data route.

## Unverified

- Android's actual scripts/overrides and live registries for every non-Green-Run
  map; all G/A classifications remain conditional on those observations.
- Base-zone-only state outside the six inspected patch zones, exact door/debris
  inventories for Die Rise/Buried/Nuketown, and world machine slot mechanisms
  not evidenced above. Missing artifact/body is not evidence of no mechanic.
- PC all-perk unlock versus the user's stronger MotD global-power requirement
  on the port; exact first-visit versus return/reward timing and circuit scope.
- Full closure for box/PaP transactions, perks with death/afterlife behavior,
  special-round scheduling, held/deployed equipment health, and quest progress.
  Quest capture currently empty cannot enforce the proposed hard refusals.
- No reviewed map can yet be said to need *only* an adapter with zero schema,
  initialization, or capture changes. All proposed refusal labels need detection
  paths before a limited-support release can be accepted.

### Next three concrete experiments

1. **Android inventory/parity census, Nuketown first.** In a separately planned
   diagnostic run, record package/mod hashes, launch map/mode/startlocation,
   initial gate callback, both buildable/craftable registries, equipment/weapon
   lists, live door/debris identities and machine→slot/power/delivery state.
   Compare to this PC inventory. Missing diagnostics fail the experiment.
   Repeat the same census on Die Rise/Buried/Mob/Origins before adapters.
2. **Nuketown and Die Rise random-state checkpoint probe.** Record machine
   assignment and next-arrival/leaper scheduling before an inter-round quit;
   cold restart, compare initialized state at the held gate without replay.
   Then, in the future adapter test, require exact saved assignment and next
   event after resume. Record thread ownership to determine which stock
   initializer must be held/replaced. Do not accept random regeneration.
3. **Map-specific state transition probes.** On Buried compare barriers/Leroy,
   maze/fountain before/after a change; on Mob compare each powered machine,
   shockbox, door and gondola before plane, at bridge and after return/reward;
   on Origins record all six generator flags/counters, PaP and machine power
   before loss and recapture. Choose stationary checkpoints from observed
   transitions, then test quit/down/game-over lifecycle and cold Android replay
   separately for each admitted state. No deployment was executed by this task.
