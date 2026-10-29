# BO3 Zombies Save & Quit: two Sphynx mod dossiers

Research date: 2026-10-29. This is prior art, not a T6 specification.

The README's “inspired by BO3 Zombies ... UEM, BO3 Reforged” is accurate only as modded-BO3 provenance. The examined UEM release proves persistent progression, not an active-match resume; the match Save & Quit evidence is Reforged Beta. **Confidence: High.**

## 1. Acquisition, version, and authorship

### Dossier A: Ultimate Experience Mod (UEM)

| Item | Evidence and conclusion |
| --- | --- |
| Canonical item and author | [Workshop 2942053577](https://steamcommunity.com/sharedfiles/filedetails/?id=2942053577), titled *Ultimate Experience Mod [Public v1.3.4 Build-001]* locally. The credit list identifies **Sphynx** as “Mod Developer”; a Workshop discussion labels Sphynx developer. **Confidence: High.** Sources: [credit list](https://uem.wiki.gg/wiki/Creditlist), [Workshop discussion](https://steamcommunity.com/workshop/filedetails/discussion/2942053577/3815165632070518924/). |
| Exact examined version | Local Steam item 2942053577, examined 2026-10-29: Public v1.3.4 Build-001; zm_mod.ff mtime 2026-10-09 22:36:17 +0200, SHA-256 d1857aee6dbd16ae141c7de92f931a18bd490a46e7f4e95a3e146590489e639c. **Confidence: High.** Host evidence: [RECON.md](RECON.md). |
| Acquisition / readability | The installed package has compiled T7 fastfiles and assets, not .gsc. Its zm_mod.rar contains only one stale zm_mod.ff; a basic strings pass exposed no GSC identifiers. No public source archive, standalone Save & Quit extraction, or source fork was located. **Confidence: High** for the package inventory; it does not prove source never existed. |
| What is actually persistent | UEM says player level/progression is saved between games/devices and publishes cloud-backed lifetime statistics. This is account progression, not evidence that an active map run can resume. **Confidence: High.** Source: [UEM site](https://ultimate-experience-mod.com/). |
| “IO Saving Method” lead | UEM credits **Kingslayer Kyle** for “Lua Help, Pioneer of Lua Huds, IO Saving Method, Encryption Method.” It is a persistence lead, but does not expose a primitive, signature, path, or prove use by Reforged Save & Quit. **Confidence: Medium** (first-party credit, unseen implementation). Source: [credit list](https://uem.wiki.gg/wiki/Creditlist). |

### Dossier B: BO3 Reforged

| Item | Evidence and conclusion |
| --- | --- |
| Required public item and author | [Workshop 3667377161](https://steamcommunity.com/sharedfiles/filedetails/?id=3667377161), *BO3 Reforged Mod [Public 0.0.6-001]*, names **Sphynx** in its change notes. It contains “Save & Quit Slots.” **Confidence: High.** Source: [change notes](https://steamcommunity.com/sharedfiles/filedetails/changelog/3667377161). |
| Exact examined public version | Local 3667377161, examined 2026-10-29: Public 0.0.6-001; zm_mod.ff mtime 2026-10-09 22:24:58 +0200, SHA-256 93737870d052b67e3265e6453e5e01612efba098318919731960af79c8ac4b50. **Confidence: High.** [RECON.md](RECON.md). |
| Beta carrying advertised match Save & Quit | Local 3694474709, Beta-0.0.6-001, examined 2026-10-29; zm_mod.ff SHA-256 7360287d0707fe9e99e62ba793cf7a46f27b789650514ccba24acb8729a7f030. Its description explicitly promises continuation of an active game; the public description calls Save & Quit Beta-only until ready. **Confidence: High.** Sources: [Beta 3694474709](https://steamcommunity.com/sharedfiles/filedetails/?id=3694474709), [public 3667377161](https://steamcommunity.com/sharedfiles/filedetails/?id=3667377161). |
| Acquisition / readability | Both local Reforged packages contain compiled .ff/.xpak assets and no .gsc; inspected zm_mod.ff files have the T7 TAff0000 header. No standalone extraction or source fork was found. The code was not decompiled. **Confidence: High** for this acquisition status. |

## 2. Entry/menu and framework

Reforged change notes identify **Save & Quit Slots**. They say Player and Mutator preset slots open with O, but do not identify the active-run save entry, its function, or a script filename. **Confidence: High** for this documented gap. Source: [change notes](https://steamcommunity.com/sharedfiles/filedetails/changelog/3667377161).

In five lines, Reforged is a standalone multi-fastfile overhaul. Its published surface includes security/performance work, mutator and per-player settings, menus, map-specific settings, and compatibility. Local packages include frontend/Zombies fastfiles, UEM/config.cfg, and T7Overcharged assets. Save & Quit therefore sits inside a framework, not an inspectable isolated GSC module. **Confidence: Medium** (feature list plus package layout; no call graph). Sources: [Beta description](https://steamcommunity.com/sharedfiles/filedetails/?id=3694474709), [RECON.md](RECON.md).

## 3. Serialized-field matrix

“Restored” is only an author claim, not a proven byte-level schema.

| Requested field | UEM 2942053577 | Reforged evidence | Conclusion |
| --- | --- | --- | --- |
| Points, kills, downs, headshots, round | UEM lists many **lifetime** stats, including kills, headshots, downs, and points, but not a resumed match. | “Player progression” and “match state” have no individual scoreboard list. | **Unverified** for match Save & Quit. |
| Two slots, weapon identity, clip/reserve | No active-run claim. | “Weapons” only; no count, attachments, Pack-a-Punch, clip, or reserve detail. | **Unverified** beyond a broad weapons claim. |
| Equipment | No active-run claim. | “Equipment” is explicitly listed. | **Medium** that some equipment restores; exact fields **Unverified**. |
| Perks | Custom perks, but no active-run restore claim. | “Perks” is listed; a 3 March change note says “Save and Quit now saves Perk Change.” | **Medium** that perk changes are handled; exact list/order/effects **Unverified**. |
| Craftables, doors, power | UEM records door-related XP, not restoration. | No enumerated field. | **Unverified**. |
| Wonder-weapon quest step | No claim. | Beta says EE restoration is incomplete per map; notes add Nacht EE saving for “Barrels/Buttons/Samantha.” | **Medium** for named Nacht work; **Unverified** for generic quests. |

UEM source: [UEM site](https://ultimate-experience-mod.com/). Reforged broad fields/EE caveat: [Beta description](https://steamcommunity.com/sharedfiles/filedetails/?id=3694474709). Perk/Nacht details: [change notes](https://steamcommunity.com/sharedfiles/filedetails/changelog/3667377161).

## 4. Persistence: the decision-relevant gap

No inspected public material gives a GSC write primitive, signature, path, dvar, engine slot, format, or read-back operation for Reforged Save & Quit. Compiled fastfiles cannot substantiate such a claim without unpack/decompile or runtime trace. **Confidence: High.** Sources: [RECON.md](RECON.md), [Beta description](https://steamcommunity.com/sharedfiles/filedetails/?id=3694474709).

UEM’s “cloud” wording and credited “IO Saving Method” must not be converted into a claim of FileWrite, Lua IO, or archived dvars on T6. **Confidence: High.** Sources: [UEM site](https://ultimate-experience-mod.com/), [credit list](https://uem.wiki.gg/wiki/Creditlist).

## 5. Resume choreography

Reforged Beta promises continuation and says survival/high-round play has the strongest support. It does not publish snapshot timing, inter-round status, map-load staging, spawn order, restoration order, omitted state, or a mechanism that forces the round number. **Confidence: High** for both promise and omission. Source: [Beta description](https://steamcommunity.com/sharedfiles/filedetails/?id=3694474709).

The named Nacht EE work supports an explicit per-map layer, not a generic resume order. **Confidence: Medium.** Source: [change notes](https://steamcommunity.com/sharedfiles/filedetails/changelog/3667377161).

## 6. Limitations

The author says Beta features can vary between maps and retain unfinished edge cases; not every EE step may restore. **Confidence: High.** Source: [Beta description](https://steamcommunity.com/sharedfiles/filedetails/?id=3694474709).

The public page advertises compatible Treyarch and supported custom maps, but that is not proof that Save & Quit works on every custom map. A user report there describes a custom-map clientuimodel capacity error; it evidences a framework/map limit, not a Save & Quit defect. **Confidence: Medium.** Source: [public Workshop page](https://steamcommunity.com/sharedfiles/filedetails/?id=3667377161).

On 23 August 2026, Workshop user Glassy reported that Save & Quit would not work and displayed “file unfound” after a mutator bug was fixed. On 24 August, Sphynx replied that changes had introduced issues and that a fix was being worked on; the reply does not identify the missing file, cause, or a confirmed fix. **Confidence: High** that this report and reply were posted; **Low** as evidence of reproducibility or scope (one user report, no version hash or reproduction steps). Source: [Reforged Beta Workshop comments](https://steamcommunity.com/sharedfiles/filedetails/?id=3694474709), accessed 2026-10-29.

**Reproduction protocol (not yet run):** Use an isolated BO3 test profile and back up existing saves; record OS, game build, Workshop item, installed version/hash, map, solo/co-op, enabled mutators and full error text. In Beta 0.0.6-001, start a fresh solo game on a stock map with default mutators, create a save through the actual menu, restart the game and attempt to resume; record whether the error occurs at save or load. Repeat with the previously affected mutator configuration if the reporter supplies it, then with a fresh slot and an existing slot. Capture the game log and compare file creation/read attempts and paths with a filesystem monitor, without editing the game data. A successful baseline plus a repeatable failing configuration would narrow the trigger; the report alone does not establish whether the file was never written, missing at load, or inaccessible. **Confidence: High** as a proposed experiment, not a verified outcome. Evidence and build identity: [Reforged Beta Workshop comments](https://steamcommunity.com/sharedfiles/filedetails/?id=3694474709), [RECON.md](RECON.md).

No located source establishes Save & Quit co-op semantics, GobbleGum capture or restore, or an array bound. The change notes mention a GobbleGum UI change next to Save & Quit work but do not link them. **Confidence: High** for the absence of linkage. Source: [change notes](https://steamcommunity.com/sharedfiles/filedetails/changelog/3667377161).

## Unverified

| Question | Experiment that settles it |
| --- | --- |
| Exact persistence primitive/signature/path/read-back | With author authorisation, unpack 3694474709/zm_mod.ff using a T7 tool, decompile only its script bytecode, and trace the save-menu handler to write/load calls. Record arguments, path/dvar, format and failure path. |
| Scoreboard, both weapons, ammunition, equipment, perks | In an authorised Beta test, equip distinct upgraded weapons with unequal clip/reserve values; change every listed stat/item; save/load; compare HUD and weapon inspection. |
| Doors, power, craftables | Save after one door, power activation, and a completed buildable; after resume test prompts, collision, powered devices and world objects, per map. |
| Quest/wonder-weapon stages | Save each milestone on each map; test parts, actors, triggers, quest UI and reward weapon after load. Do not generalise Nacht. |
| Timing/round forcing | Frame-capture save/load with a round counter and stateful interaction; measure map-ready, first control, spawn, restoration and round banner. |
| Co-op | Test host save/resume with original and replacement clients; record ownership, inventories, scoreboards and host migration. |
| Custom maps | Repeat the protocol on a declared-supported and independent custom map; preserve clientfield/fastfile errors. |
| GobbleGums | Consume active and inactive GobbleGums before saving; inspect inventory, effects, cooldown and queue after load. |
| Array bounds | Test 0/1/max/max+1 saves while varying weapons, perks, buildables and quest entities; preserve logs and package hashes. |

## Queries and source assessment

Queries used: “Save & Quit” “Black Ops III” Zombies; “BO3 Reforged” “Save & Quit” sphynx; “IO Saving Method” sphynx “Ultimate Experience Mod”; targeted Workshop-ID searches for 2942053577 and 3667377161, and “BO3 Reforged” “file unfound” (Google rate-limited; report located directly in Beta Workshop comments).

Workshop descriptions/change notes and project sites are first-party claims: High confidence for advertised behaviour, never code-level proof. Local package inventory is reproducible host evidence in research/RECON.md. The UEM credit page was browser-blocked; its indexed text was used only for the explicit credit lead, so it is Medium confidence. No cited page needed archive replay, and no screenshots were needed because the evidence is textual.
