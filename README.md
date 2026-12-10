# T6 Zombies — Save & Quit (solo)

A **Save & Quit** for Call of Duty: Black Ops II Zombies, **solo only**, written
entirely in GSC. It targets the Android port **T6Requiem** first and also runs
on the **Plutonium T6** PC client.

The game is saved at the **end of each round**. When you launch the same map
again, you can resume at the **start of the round you saved**: your points,
weapons, perks, and the map progress the mod knows how to restore come back.

> **Status: experimental.** The save format and the restore logic are covered
> by more than 1100 tests that run without the game. Device testing is
> **incomplete**, and several maps do not save cleanly yet (see
> [Map support](#map-support)). Back up your `players/` folder before you try
> it, and please report what you see.

## What is saved

On every map:

- round number, points, kills, downs, headshots
- weapons in every slot with magazine and reserve ammo, melee, lethal,
  tactical and placeable equipment
- perks, including the solo Quick Revive count
- position, opened doors and debris
- Mystery Box location and its move and Ray Gun counters, power-up drop
  pacing and order, and the next dog round (where the map has them)

On maps that have a map extension, also some of the map's world state:
power, buildables and carried parts, perk machine layout, quest steps. The
table below lists what each map saves.

Not saved (yet): window boards. Out of scope: co-op, Grief, Turned, saving in the middle of a
round.

## Map support

Device status is from the last test session on T6Requiem 2.4 (2026-11-23).
"Loads clean" means the six scripts load and start with no script error;
a full save → quit → relaunch → resume run is still to be confirmed on every
map.

| Map | What is saved beyond the basics | Status |
|---|---|---|
| TranZit | power, buildable tables, carried parts, placed turbine | loads clean on the phone |
| Nuketown | perk machine arrivals | not tested on this build |
| Die Rise | power, perk machine layout, Sliquifier | not tested on this build; springpad and elevators not saved |
| Mob of the Dead | afterlife, perk power, craftables, quest progress (generator, soul catchers, gondola, Brutus) | not tested on this build |
| Origins | generators, Panzer schedule, staffs (parts, gems, crafting, upgrade steps) | not tested on this build |
| `zm_ccube_u_waw` (custom) | power | not tested on this build |
| BO1/WaW DLC maps (Nacht, Verrückt, Shi No Numa, Der Riese, Kino, Five, Ascension, Shangri-La, Moon) | power and the work the map's switch does after it | not tested on this build; see below |
| Buried | basic save only | the giant, the witch and the time bomb are not saved |
| Other custom maps, Grief, Turned | basic save only | |

**BO1/WaW DLC maps on T6Requiem 2.4+.** Since 2.4 the port launches these
maps in `zstandard` instead of `zclassic`. Use an up-to-date DLC maps package:
older ones spawned no perk machine but Pack-a-Punch on Kino der Toten and Five
in that mode (a package issue, it happened without this mod). The map
extension now covers both modes; the `zstandard` side is new and not yet
confirmed in game. A DLC save made on 2.3 (`zclassic`) does not load on 2.4+.

On a map with a basic save only, everything in "What is saved" is restored
and the rest of the world starts fresh. When something cannot be restored,
the mod says so on screen instead of loading a broken state.

## Installation

You need a built package (see [Building](#building) below, or a release ZIP
if one is published). The package contains six scripts, `scripts/zm/sq_*.gsc`,
and one config file, `players/t6sq_declare.cfg`.

1. Close the game.
2. Extract the package into your BO2 game folder, the one that contains
   `zone/` and `players/`. It adds new files and replaces none of yours.
3. Start a solo Zombies game. The first time, the mod sets itself up once;
   if the screen says `SAVE SETUP NOT FINISHED / RELAUNCH THE GAME ONCE`,
   restart the game.
4. Play. Each round end saves. Quit from the pause menu as usual; launch the
   same map again and pick **Resume** in the prompt.

**If the setup message keeps coming back** (the automatic step is not yet
confirmed on every device), do it by hand once, with the game closed: open
`players/t6sq_declare.cfg`, change its last line to `seta sq_ready "1"`, and
append all its lines to the end of `players/config_zm.cfg`. This is exactly
what the optional installer (`tools/install_savequit.py`) writes.

Old loose files from a previous version (`main.gsc`, `_savequit_*.gsc`,
`zzz_sq_*.gsc`, any other `sq_*.gsc`) must be removed from `scripts/zm/`
first. Do not copy `mod.ff`, `mod.iwd` or `mod.json` on the phone: those are
the Plutonium PC containers.

Dying (game over) deletes the save for that map. There is one save per map.

**Upgrading, uninstalling, checking the files**: see
[docs/INSTALL-BUNDLE.md](docs/INSTALL-BUNDLE.md).

## Building

Requirements: Python 3, Bash, `gsc-tool` (T6 compiler) and the
OpenAssetTools `Linker` and `Unlinker`.

Host paths (your game folder, tools) go in a `.t6paths` file at the repo root,
which git ignores; copy `.t6paths.example` and fill it in. Environment
variables with the same names override it.

```sh
export GSC_TOOL=/path/to/gsc-tool
export OAT_LINKER=/path/to/Linker
bash tools/build_mod.sh            # writes build/mod/
python3 tools/regen_install_bundle.py   # manifests and the drop-in ZIP
```

Tests (no game needed):

```sh
python3 tools/regen_stock_oracle.py    # once; extracts stock scripts from your game
python3 tools/test_roundtrip
```

The tools are also found through `PATH` or `T6_MODTOOLS_DIR`. Without the
stock script trees, 27 tests are skipped and the run says so.

## Repository layout

| Path | Content |
|---|---|
| `mod/` | the GSC sources, one file per concern |
| `tools/` | build, tests, save-format helpers, device probes |
| `docs/` | the product spec (`SPEC-v1.md`) and the install reference |
| `research/` | engine and script findings, each with its evidence |
| `notes/` | project status, backlog, hand-off notes |

How the save works internally (storage, schema, map extensions, restore
order): [docs/SPEC-v1.md](docs/SPEC-v1.md) and [mod/README.md](mod/README.md).

## Reporting a problem

Say which map, which platform (T6Requiem version or Plutonium), the round you
saved at, and what came back wrong. The game log (`games_mp.log`) lines that
start with `sq_` help a lot.

## Credits

Inspired by the Save & Quit mods of BO3 Zombies. Thanks to the T6Requiem and
Plutonium projects, and to the authors of gsc-tool and OpenAssetTools.

This mod needs your own copy of the game; no game data is included.

## License

[MIT](LICENSE).
