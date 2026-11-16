# T6 Zombies — Save & Quit (solo)

Research + mod project: add a **Save & Quit** to Call of Duty: Black Ops II
Zombies, **solo only**. The acceptance target is the **Android port
(T6Requiem)**; the PC Plutonium T6 client is the development and evidence target.

Inspired by BO3 Zombies, where Save & Quit ships as a mod (UEM, BO3 Reforged).

Full product spec: `docs/SPEC-v1.md`. Short version below.

**Resuming after a pause? Read `notes/HANDOFF.md` first** — one page, current state,
proofs, open items, environment traps.

## Scope of v1

Save, at the inter-round boundary, then restore on load:

- scoreboard (points, kills, downs, headshots, round reached)
- inventory (weapons in both slots, ammo in magazine + reserve, equipment)
- craftable / buildable state per map (turbine, plane parts, zombie shield, ...)
- map progression state (doors, power, perks, wonder weapon quest step)

Load = resume the same map at the **start of the round that was saved**.

Slots: **one save per map** (modded maps included), listed in a `Saved Games`
panel drawn **in game from GSC** (`mod/_savequit_panel.gsc`; the phone loads no
frontend Lua, `docs/SPEC-v1.md` §3.1/§3.5). Launching a map that already has a
save asks three ways: resume it, start fresh and replace it at the end of
round 1, or start fresh without saving.

Out of scope for v1: co-op, Grief, turned.

Modded maps are **in scope**, one save per map, with generic restore and
optional per-map adapters (`docs/SPEC-v1.md` §4.2). A map without an adapter
loads cleanly with the unhandled parts reported.

## Layout

| Path | Content |
|---|---|
| `research/` | feasibility notes, engine findings, BO3 reference, evidence |
| `mod/` | the GSC/data mod itself |
| `tools/` | scripts: fastfile unpacking, symbol dumps, save format helpers |
| `notes/` | working notes, status, decisions |
| `artifacts/` | local build outputs (git-ignored) |

## Ground truth (host paths)

See `research/RECON.md`. Short version:

- game data (PC + mobile share it): `/home/elo/SSD2TB/Games/pluto_t6_full_game`
- Plutonium client exe: `/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe`
- Plutonium prefix / mods / scripts: `/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/storage/t6`
- Android port (decompiled): `/tmp/opencode/t6/apk` (re-extract from the APK, see RECON)

Never modify the game install or the prefix scripts in place: copy into `mod/` and
deploy through the Pluto mod folder only when a test run is explicitly planned.
