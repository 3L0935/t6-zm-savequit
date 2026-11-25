# T6Requiem Beta 2.4: what changed for the mod

Partly superseded by `research/t6requiem-2.4.1-delta.md` (2026-11-25): finding
5 is read there (the fixed 64-slot loader table is gone since 2.4; the real
script limit is not measured).

Owner: session 2026-11-23. Static read of the APK pulled from elo's phone, plus
the first device log produced by 2.4. Scope: only what touches Save & Quit.
The 2.3 inventory (`research/t6requiem-2.3-apk-inventory.md`) is the baseline;
its extracted ELF is no longer on this host, so "new" below means "absent from
the 2.3 inventory's string and builtin lists", not a binary diff.

## Identity

| field | value | source |
|---|---|---|
| versionName / versionCode | `Beta 2.4` / `28` (2.3 was 27) | `adb shell dumpsys package com.t6requiem.bo2arm` |
| lastUpdateTime | 2026-11-23 01:15:15 | same |
| APK | 104 248 632 B, sha256 `3f21b9e28341c9b4e96d72807f55422e3691bf1029f316f1dc1910a81bb33ae8`, 127 files | `/home/elo/.hermes/evidence/t6requiem-2.4-apk/` (`apk-sha256.txt`, `apk-listing.txt`) |
| guest ELF | `assets/guest/t6zm_guest.elf` sha256 `41254eea11f187306cd39a2c14d0ef3e251585bb9fe6095124fe32590dc07dd6` (ELF32, AArch64) | `so-sha256.txt` |
| host build | "host built Nov 18 2026 13:05:49" | `t6requiem_log.txt` line 1 |

The APK grew from 38 MB to 104 MB: `res/raw/*.mp4|mp3` (new launcher UI) and
`assets/compressor/t6pack.wasm` (the "compressed game files" feature).

## Findings that matter here

1. **Script runtime errors are now logged with function and bytecode offset**
   (`WARNING: %s script error in %s: %s`, e.g.
   `server script error in sq_interface::draw +313: type int is not a vector`).
   This is what exposed the fused-name shadowing bug
   (`research/fusion-builtin-shadowing.md`). Every device run should now grep
   `t6requiem_log.txt` for `script error in sq_`.
2. **New Plutonium builtin `notifyonplayercommand`** in the pluto table (next to
   `replacefunc`, `cmdexec`, `setclientdvars`, `isdedicated`). It accepts a
   fixed list of button commands: `speed_throw toggleads_throw frag smoke
   gostand jump melee_zoom breath_sprint activate usereload throw actionslot
   1..4`, and refuses others (`"%s" is not a button command this build knows`)
   or past a per-client cap (`too many commands for client %d`). The panel
   input today polls `*buttonpressed()` every 50 ms
   (`mod/_savequit_hud.gsc` `read_buttons`); event-driven input is now possible.
3. **Gametype substitution**: when a map has no script for the requested
   gametype the port loads "Requiem's shared Survival (base-game zstandard)"
   (`[mods] maps/mp/gametypes_zm/zstandard.gsc: in no zone, loose file or
   search path; using Requiem's shared Survival`). The 2026-11-23 Kino run hit
   it: `g_gametype zstandard`, `mapname zm_theater` (`mods/DLC5/games_mp.log`).
   The registry only lists `zm_theater` under `zclassic`, so the mod ran the
   generic core only there.

   **Measured 2026-11-23 (second run)**: on 2.4 the launcher offers no other
   mode for DLC5; Kino and Five start in `zstandard`, TranZit in `zclassic`
   (`artifacts/device-2026-11-23/run2/games_mp.log`). Every DLC5 session
   before 2.4 in the same log is `zclassic`. Kino's perk structs are tagged
   only `zclassic_perks_default zclassic_perks_theater`
   (`research/evidence/dlc5-theater-perk-structs-2.4.txt`, six structs;
   no `zstandard_*` token anywhere in the zone), and stock
   `_zm_perks::perk_machine_spawn_init` keeps a tagged struct only when a
   token equals `level.scr_zm_ui_gametype + "_perks_" + location`. Under
   `zstandard` Quick Revive, Speed Cola, Double Tap, Jugger-Nog and Mule Kick
   are therefore skipped; only Pack-a-Punch (untagged) spawns. Quick Revive
   missing on Kino and Five is the port's 2.4 launch mode, not the mod.
   Consequence for Save & Quit: every DLC5 registry row is `zclassic`, so the
   `dlc5` extension never engages on 2.4 until the port launches `zclassic`
   again or rows for `zstandard` are added.
4. **Mod switching without restart**: `[mods] script-only mod mods/%s active
   (not mounted through fs_game; switchable in-process)` and `[mods] script file
   cache: %d object(s) freed, %d still linked and kept`. Our `level.*` state is
   per-map, but anything assuming a fresh process per mod change is now wrong.
5. **Script ceiling message changed**: `ERROR: no room for script %d (ceiling
   %d, or out of memory)` replaces the old fixed "more than 64 scripts". The
   ceiling may no longer be 64; `tools/lib/cap_model.py` still assumes 64.
6. **Native perma perks and bank**: `players\zm_permaperks.txt`,
   `players\zm_bank_locker.txt` written by the host (`[zm bank] saving
   permaperk progress offline`). Native file IO exists for the port's own
   features; script `openfile`/`fprintln` were stubs in 2.3 and are not
   re-checked here.
7. Patch note "Fixed an issue with saving game settings": possibly the config
   flush our persistence route depends on. Not traced in the binary.

## Unverified

- Whether the script ceiling value changed (finding 5).
- Whether script file IO is still a stub (finding 6).
- Whether `notifyonplayercommand` fires while the player is frozen
  (`freezecontrols`), which the panel needs.
- Whether the shared Survival substitute adds perks of its own: the static
  read says no machine but Pack-a-Punch spawns on Kino under `zstandard`;
  elo saw Quick Revive missing, the other four are not confirmed in game.
- Five's structs were not read (only Kino's zone was decompressed).

## Next experiments

1. Report upstream (T6Requiem): DLC5 maps launch `zstandard` since 2.4 and
   lose their `zclassic`-tagged perks. A local workaround (a script retagging
   the structs before `perk_machine_spawn_init`) is possible but belongs
   outside the Save & Quit mod.
2. Read the ceiling constant at the `no room for script` call site in the 2.4
   guest ELF and update `cap_model.py` if it moved.
3. A probe GSC calling `self notifyonplayercommand("sq_use", "activate")` (the name as listed in the ELF; whether a `+` prefix is expected is not read) while
   frozen, logging the notify, before rewriting panel input on it.
