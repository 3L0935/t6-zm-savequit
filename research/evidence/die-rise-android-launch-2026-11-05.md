# Android launch identity — Die Rise (zm_highrise)

Measured 2026-11-05 by the orchestrator on the acceptance target. This file
records the raw observation; it is not device acceptance of replay.

## Run

- Device: Samsung Fold SM-F971B, app `com.t6requiem.bo2arm`, game root
  `/sdcard/Emu/pluto_t6_full_game`.
- Probe: `tools/probe/android-map-identity` (declared and reset before the run),
  gate armed, run token `20261105T105505028145Z`. The probe samples at script
  init and again after the `start_of_round` notification of round 1.
- Two snapshots were written to `players/config_zm.cfg`: the init snapshot at map
  load and the round snapshot at the end of round 1.
- Run is valid: `sq_mi_round_done = "1"`, `sq_mi_ticks = "49"`,
  `sq_mi_repeat = ""` (no divergent second level observed).
- `sq_mi_run` and `sq_mi_probe_run` both equal the token above.

## Observed dvars

Identical on the init and round snapshots:

| Key | Init value | Round value |
| --- | --- | --- |
| `mapname` | `zm_highrise` | `zm_highrise` |
| `ui_gametype` | `zclassic` | `zclassic` |
| `ui_zm_mapstartlocation` | `rooftop` | `rooftop` |
| `level_mode` (`scr_zm_ui_gametype`) | `zclassic` | `zclassic` |
| `script` (`level.script`) | `zm_highrise` | `zm_highrise` |

Also observed, identical on both snapshots: `g_gametype = zclassic`,
`group` (`scr_zm_gamemodegroup`) = empty.

## What this proves

The Android port reports the launch tuple
`(asset, mode, location) = (zm_highrise, zclassic, rooftop)` when the map opens
and at the start of round 1, and that tuple coincides with the stock PC x86
dispatch registration
(`artifacts/map-compatibility/source/zm_highrise_patch/maps/mp/zm_highrise_gamemodes.gsc:11-15`,
`zclassic` registered with location `rooftop`). It is therefore the tuple the
`known_launch` allowlist and the save slot key may use.

## What this does not prove

The two sampled instants are the whole evidence. The measurement says nothing
about later transitions (elevator floors or travel phase), about the forced
Quick Revive lift, or about any replay path. It clears the launch-identity
prerequisite only; world replay, safety predicates and Save & Quit device
acceptance remain open (`research/die-rise-adapter-design.md`).

The raw `sq_mi_*` lines of `players/config_zm.cfg` are committed beside this
note as `die-rise-android-launch-2026-11-05.cfg.txt`, with their provenance
header. No other dvar of the device config is reproduced.
