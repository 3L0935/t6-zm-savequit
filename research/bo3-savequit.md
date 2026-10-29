# BO3 Zombies Save & Quit: public evidence

Research date: 2026-10-29.

## Scope and correction of the premise

**Retail Black Ops III Zombies is not a Save & Quit reference.** Activision
described BO6's Solo Zombies save/load capability as available "for the first
time in Zombies". That is primary-source evidence that this feature was not a
retail BO3 Zombies feature. **Confidence: High.**

Source: [Activision, *Black Ops 6 Multiplayer Guide — COD 101* (section
"Pause, Save, and Come Back")](https://www.callofduty.com/guides/blackops6/getting-started/call-of-duty-guides-blackops6-multiplayer-guide-cod-101-read-this-first?f0deS9=QpYyk).

The useful public BO3 prior art is **BO3 Reforged**, a third-party mod whose
Save & Quit implementation is explicitly described as beta / under active
development. It is not evidence of retail BO3 engine behaviour. Unless a claim
below is labelled retail BO3, it concerns the public statements of that mod.

Sources:

- [BO3 Reforged project page](https://reforgedmod.com/)
- [BO3 Reforged beta Workshop description](https://steamcommunity.com/sharedfiles/filedetails/?id=3667377161&l=hungarian)

## Snapshot timing and resume staging

BO3 Reforged says a player can save an active run and later select that save
from a Save & Quit entry in the map-selection menu. Its project page says the
player may play to any round before choosing to save, rather than stating an
inter-round-only restriction. **Confidence: Medium** (first-party mod claim,
not independently reproduced).

Source: [BO3 Reforged project page](https://reforgedmod.com/).

The public documentation says the save is selected from map selection and the
match resumes with restored state. It does **not** specify whether loading
begins at a round boundary, whether the player is respawned before restoration,
or the ordering of map/quest and player-state reapplication. **Confidence:
High for this documentation gap.**

Sources: [BO3 Reforged project page](https://reforgedmod.com/), [BO3 Reforged
beta Workshop description](https://steamcommunity.com/sharedfiles/filedetails/?id=3667377161&l=hungarian).

For contrast only, the official BO6 design permits a Solo save at any time
when the player is at full health and not downed, dead, or exfilling; it later
loads that save to continue. This is **not** proof of BO3/Reforged timing, but
is a documented modern design constraint worth testing for T6. **Confidence:
High.**

Source: [Activision, *BO6 Zombies: Terminus launch-map intel*](https://www.callofduty.com/blog/2024/08/call-of-duty-black-ops-6-zombies-deep-dive-terminus-map-intel).

## Scoreboard and round

The Reforged beta description only promises restoration of "player
progression", "match state", and unspecified "additional gameplay
information". It does not enumerate points, kills, downs, headshots, the
current round, or a scoreboard object. Therefore none of those individual
fields can be claimed as saved from public evidence. **Confidence: High for
the absence of enumeration; Low for any inference about implementation.**

Source: [BO3 Reforged beta Workshop description](https://steamcommunity.com/sharedfiles/filedetails/?id=3667377161&l=hungarian).

## Weapons, ammunition, and equipment

Reforged explicitly lists weapons and equipment among the major match parts it
can restore, and its project page says loading restores weapons, perks,
equipment, and player position. **Confidence: Medium** (author statement for a
beta feature).

Sources: [BO3 Reforged project page](https://reforgedmod.com/), [BO3 Reforged
beta Workshop description](https://steamcommunity.com/sharedfiles/filedetails/?id=3667377161&l=hungarian).

The public sources do not say whether this covers exactly two weapon slots,
weapon identity/attachments/camo/Pack-a-Punch state, magazine ammunition,
reserve ammunition, grenades, shields, or individual equipment cooldowns.

## Perks

The Reforged project page expressly lists perks as restored. A published
Workshop changelog also records a Save & Quit change described as saving a
perk change, which is corroborating evidence that perk state is part of the
feature and has had implementation defects. **Confidence: Medium.**

Sources: [BO3 Reforged project page](https://reforgedmod.com/), [BO3 Reforged
Workshop changelog](https://steamcommunity.com/sharedfiles/filedetails/changelog/3667377161).

The number/order of perks, temporary perk effects, and what happens after a
perk change during an active save are not specified beyond that changelog note.

## Craftables, doors, and power

No public Reforged source located for this research enumerates craftables,
door purchases/open states, power switches, Pack-a-Punch configuration, or
map-specific buildable state as saved fields. The broad term "match state" is
insufficient to turn any of those into a verified field. **Confidence: High
for the gap; no implementation conclusion.**

Source: [BO3 Reforged beta Workshop description](https://steamcommunity.com/sharedfiles/filedetails/?id=3667377161&l=hungarian).

## Wonder-weapon quest and Easter Egg state

Reforged says Easter Egg state support is still being expanded and may not
restore every Easter Egg step on every supported map. It says normal survival
and high-round play currently have the strongest support. **Confidence:
Medium.**

Source: [BO3 Reforged beta Workshop description](https://steamcommunity.com/sharedfiles/filedetails/?id=3667377161&l=hungarian).

One map-specific data point exists: a Reforged Workshop changelog says it
added Nacht der Untoten Easter Egg saving for "Barrels/Buttons/Samantha".
This shows that quest state is treated as per-map explicit work, not as a
proven generic restore mechanism. **Confidence: Medium.**

Source: [BO3 Reforged Workshop changelog](https://steamcommunity.com/sharedfiles/filedetails/changelog/3667377161).

No source located establishes that a wonder-weapon quest step, its parts, its
upgrade state, or its scripted actors are saved generically across BO3 maps.

## Consequence for the T6 v1 design

Public BO3 evidence supports only a conservative reference: a usable resume
needs at least player weapons, perks, equipment, position, and some match
state, while quest state needs map-specific treatment. It does **not** justify
claiming that a correct T6 save must reproduce an undisclosed BO3 retail
schema, because no retail BO3 Zombies Save & Quit schema exists.

For T6 v1, the project scope remains the independently specified inter-round,
solo snapshot. Keep each field in the T6 schema justified by T6 evidence and
round-trip tests, rather than copying undocumented Reforged behaviour.

## Unverified

The following requested claims have no adequate public source and must not be
implemented as facts:

| Claim | Why unverified | Experiment that resolves it |
| --- | --- | --- |
| Exact scoreboard fields: points, kills, downs, headshots, current round | Reforged publishes only broad labels. | With an authorised Reforged beta test installation, record every HUD/scoreboard value, save at a known state, load it, and compare a before/after capture. Repeat after a down and a headshot. |
| Two slots, weapon identity/upgrades/attachments, clip and reserve ammo | "Weapons" is the only public granularity. | Equip distinct upgraded weapons with deliberately different clip/reserve counts, save/load, and record the HUD plus weapon inspection before/after. |
| Exact equipment and craftable schema | "Equipment" is not decomposed; craftables are not mentioned. | Save/load with each equipment item and one completed map buildable; compare inventory, world object state, and interaction prompts. |
| Doors and power | Neither is enumerated. | Buy one door and activate power, save/load, then test traversal, prompts, and powered devices. |
| Resume choreography: round start, spawn, and reapplication ordering | Documentation says only map-selection load and restored position. | Capture a save/load video with a zombie counter and a stateful world interaction. Time first player control, spawn location, round banner, and state transitions frame-by-frame. |
| Generic wonder-weapon quest restoration | Vendor says Easter Egg support remains incomplete and map-specific. | On each target map, save at each quest milestone and validate all relevant triggers, parts, actors, and progression after resume. |

## Queries used

- `"Save & Quit" "Black Ops III" Zombies`
- `"Save and Quit" "Black Ops 3" Zombies points weapons`
- `site:callofduty.com Black Ops 3 Zombies "Save & Quit"`
- `site:reddit.com/r/CODZombies "Save and Quit" "Black Ops 3"`
- `"Black Ops 3" "Save and Quit" zombies mod`
- `"BO3 Reforged" "Save and Quit"`
- `site:callofduty.com/blog Black Ops 6 Zombies Save and Quit save file`
- `"BO3 Reforged" easter egg save progress`

## Source assessment and archive check

- Activision pages are primary publisher documentation and are used only for
  their stated BO6/retail-Zombies claims.
- Reforged's site, Workshop description, and changelog are primary statements
  by the mod author, but beta claims have not been independently reproduced;
  they receive Medium confidence.
- Search-result snippets, Reddit, and videos were treated as leads only, not
  as support for field-level claims.
- No high-value source used here was dead or returned 404, so an Internet
  Archive replay was not needed. No screenshots were captured: each relevant
  claim is textual and has a stable page URL.
