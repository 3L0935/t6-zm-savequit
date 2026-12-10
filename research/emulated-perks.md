# Emulated and hidden perks on the B2W and DLC5 maps

Owner: researcher, card `t_3a5b4b1d`, 2026-11-11.
Static, read-only audit: decompiles already in
`artifacts/`, the DLC5 overlay copy already pulled by `t_f917cc28`, the public
converter clone, the PC client and the 2.3 guest ELF. Phone: `adb shell
sha256sum` / `ls` only. No game launch, no build, no deployment, no change in
`mod/`.

It extends, and does not repeat, `research/map-families.md` (part B)
(branch `wt/t_445192cd`, commit `90cb8d3`, cited **BS**),
`research/map-families.md` (part A) (branch `wt/t_ec461486`, commit `18792fe`,
cited **AF**) and [dlc5.md](dlc5.md#part-b-dlc5-mechanics-inventory-from-recovered-bodies) (cited **DI**).

Platform tags: **[pc-bc]** T6 PC bytecode decompiled on this host (same `.ff`
the phone loads), **[guest]** T6Requiem 2.3 `t6zm_guest.elf` (AArch64, sha256
`ea0004e4…d0eeba`, `<EVIDENCE>/t6requiem-2.3-apk/extracted/assets/guest/`),
**[pc]** `t6zm.exe` (sha256 `2aff340f…afc3`), **[device]** read-only listing of
the phone (SM-F971B, `adb -s 192.168.1.134:40805`), **[conv]** converter clone
`github.com/Ticass/B2W` at `16dc7b7`, **[mod]** this repo at `main` `fd75baa`.

Paths: `U/` = `artifacts/ccube/gsc/source/zm_ccube_u_waw/maps/mp/`, `C/` =
`artifacts/b2w-sample/zm_ccube_waw/gsc/source/zm_ccube_waw/maps/mp/`, `R/` =
`artifacts/b2w-sample/zm_rancid_waw/gsc/source/zm_rancid_waw/maps/mp/`, `S/` =
`artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/zombies/` (stock
BO2), `D/<map>/` = `artifacts/dlc5/extraction-probe/maps/zm_<map>-verified/source/maps/mp/`,
`O/` = `.worktrees/t_f917cc28/artifacts/invuln-audit/device-dlc5/` (DLC5
overlay `mods/DLC5`, hashes re-checked on the phone today, §8).

## Executive summary

1. **Capturable today (v7, `getperks()` only): 10 of 12 maps** for every perk
   the player owns: the 9 DLC5 maps (all sold perks are engine perks given by
   stock `give_perk`) and Rancid House (no machine). Two maps lose perks:
   Cheese Cube Unlimited (`specialty_shades`) and THE CHEESE CUBE
   (`specialty_leadfoot`, `specialty_boost`, the latter doubles kill points).
2. **Refuse today on those 2 maps** when `player.waw2bo2_perks` is non-empty at
   capture: the perk is paid and real, and a v7 save cannot carry it. With v8
   the refusal shrinks to version drift and an unresolvable map channel (§4).
3. **What `getperks()` misses on DLC5 is not a perk**: perma perks
   (`pers_upgrades_awarded`, rebuilt from engine stats at connect, no save field)
   and the Moon / Shangri-La Easter-egg flag `_retain_perks` (readable, its
   watcher is map-private: named, not replayed).
4. **Schema decision: v8 with one new optional field `emulated_perks`**
   (`null` = not observed, `[]` = observed none). Never mix emulated names into
   `perks`: they reach `setperk`, which raises `Unknown perk` on both builds.
5. **Cost of v8**: one schema row, one codec type, a B2W-only capture and
   replay branch in the future `_savequit_b2w`, the Python contract mirror and a
   round-trip test; the v7 offhand bump (`da2495c`, 21 files) is the upper
   bound, this one is smaller (no new format module). No new release file.

## 1. What `getperks()` can see, by binary proof

`PlayerCmd_GetPerks` [guest] `0x8743a4` (size `0x1f0`, registered as method
`getperks` id `0x2a7`): it makes an array, loops perk index 0 to 62
(`cmp w0,#0x3e` at `0x87457c`), and pushes `bg_perkNames[i]` (`Scr_AddString`
`0x874544`) when the player-state perk bit is set (`and w0,w1,w0` at
`0x8744e0`) **or** the viewmodel weapon grants that perk (`BG_WeaponHasPerk`
`0x874504`). It returns only names in the engine perk table. Disassembly digest:
`llvm-objdump -d --start-address=0x8743a4 --stop-address=0x874594` =
sha256 `1f326afd…bc98c730`.

`PlayerCmd_SetPerk` [guest] `0x87d76c` resolves the name with
`BG_GetPerkIndexForName` (`0x2bd620`) and errors otherwise; the format string
`Unknown perk: %s` is in both builds ([guest] rodata `0x11f1d50` and 5 more,
[pc] `strings` line 77675). The names `specialty_boost`, `specialty_shades`,
`specialty_leadfoot` exist in **neither** binary's strings, while every BO2 zm
perk name does (`specialty_longersprint`, `_flakjacket`, `_deadshot`,
`_additionalprimaryweapon`, `_bulletaccuracy`, `_extraammo`,
`_detectexplosive`, …).

The converter states the same rule and builds on it [conv]:
`src/waw2bo2/perktable.py:1-11` ("T6 SetPerk/HasPerk/UnsetPerk raise 'Unknown
perk' for a name outside the engine's perk table … those perks live in a
script-side table").

**Consequence:** a perk is invisible to `getperks()` exactly when the script
keeps it outside the engine bit field. Three such channels exist on the 12
maps: the B2W emulated table, perma perks, and paused perks (none active here).

## 2. Per-map table

"Lisible GSC pur" = a script field or array readable without any extension
builtin. `getfunction` is a Plutonium extension, present on 2.3
(`scrpluto_getFunction_sv` [guest] `0x910b14`), measured working on a stock
module ([android-guest-gsc.md](android-guest-gsc.md#part-d-android-guest-dynamic-function-probe)); a lookup
of a **missing** module was never run on the guest.

| Map | `getperks()` returns | What the map keeps outside it | Where | Readable | Class |
|---|---|---|---|---|---|
| `zm_ccube_u_waw` (B2W 0.2.14+) | engine perks bought from WaW machines (raw `setperk`, `U/waw/_waw2bo2_compat.gsc:1391-1393`) | **`specialty_shades`** in `self.waw2bo2_perks[perk] = 1` (`:1401-1404`); WaW HUD `self.perk_hud[perk]` (`U/waw/_zombiemode_perks.gsc:770-828`); loss on down `perk_think` (`:762-768`) | 1 `zombie_vending` `specialty_shades` (mapents `zm_ccube_u_waw.d3dbsp.ents:813-817`), purchase `_zombiemode_perks.gsc:646` | field: GSC pure. HUD/think: map functions, `getfunction` | **B2W-emulated** |
| `zm_ccube_waw` (B2W 0.2.15) | engine perks from 4 `zombie_vending` + 4 `zombie_vending_black_ops` | **`specialty_leadfoot`** ("Dr Dagger", 3000) and **`specialty_boost`** ("Double-Dew", 5000, kill points ×2 at `C/waw/_waw2bo2_score_rules.gsc:10-11`, wired `C/waw/_waw2bo2_score.gsc:166`) in `self.waw2bo2_perks` (`C/waw/_waw2bo2_compat.gsc:2008-2011`); HUD `_zombiemode_perks_black_ops.gsc:304-349`; `perk_think` `:291-302` clears all six black-ops perks on down | mapents `zm_ccube_waw.d3dbsp.ents:1064-1082`, purchase `_zombiemode_perks_black_ops.gsc:244` | same as above | **B2W-emulated** |
| `zm_rancid_waw` (B2W 0.2.15) | nothing to buy | nothing: 0 `zombie_vending*` in mapents, 0 `waw_setperk` caller outside compat (grep) | n/a | n/a | **complete** |
| 9 DLC5 maps (all) | every sold perk: machines run stock `_zm_perks` (AF D2), Moon NML machines hand over through `vending_trigger_post_think` (`O/scripts/zm/zzz_nmlperks.gsc:732`) | **perma perks**: `player.pers_upgrades_awarded[name]` (`S/_zm_pers_upgrades_system.gsc:82,135`), source of truth the engine stat `getdstat("PlayerStatsList", stat)` (`S/_zm_stats.gsc:353-355`); enabled by `O/scripts/zm/zzz_dlc5_permaperks.gsc:61-81` (13 flags) + nube `:125` | player field + engine stats | field: GSC pure; stats: `getdstat` (stock builtin `0x785d1c` [guest]) | **complete for perks**; perma perks rebuilt, not saved (§3.2) |
| `zm_moon` | as above | **`self._retain_perks = 1`** + `watch_for_respawn` (jugg health on respawn/revive) after the Easter-egg reward: `O/scripts/zm/zm_moon/moon_anyplayer_ee.gsc:136-161`; zone copy `D/moon/zm_moon_sq.gsc:118-143` (DI §4) | player field | flag: GSC pure; watcher: map-private thread | **complete for perks, reward named** |
| `zm_temple` | as above | same flag + a watcher that re-gives all `_sq_perk_array` perks on every spawn: overlay `O/maps/mp/zm_temple_sq.gsc:123-174` (replaces the zone copy `D/temple/zm_temple_sq.gsc:77,151-159`) | player field | same | **complete for perks, reward named** |
| `zm_cosmodrome` | as above, including the all-perk reward | nothing: `sq_give_player_all_perks` uses `give_perk` and sets no flag (`O/scripts/zm/zm_cosmodrome/cosmodrome_anyplayer_ee.gsc:768-790`) | n/a | n/a | **complete** |
| `zm_prototype`, `zm_asylum`, `zm_sumpf`, `zm_factory`, `zm_theater`, `zm_pentagon` | as above | perma perks only | — | — | **complete** |

Channels checked and **not** used on these 12 maps:

- **Paused perk** (`player.disabled_perks[perk]`, engine bit cleared by
  `perk_pause`, `S/_zm_perks.gsc:2633-2670`): owned yet invisible. Callers are
  local power off (`S/_zm_power.gsc:633`) and a free perk before power when
  `level.disable_free_perks_before_power` (`S/_zm_powerups.gsc:1993-2020`, set
  only by Buried `zm_buried.gsc:155`). No DLC5 or B2W script calls `perk_pause`
  (grep of `D/`, `O/`, `U/`, `C/`, `R/`); B2W only unpauses
  (`U/waw/_waw2bo2_compat.gsc:204`, `C/…:298`).
- **Clientfields** `perk_*` (`set_perk_clientfield`, `S/_zm_perks.gsc:2216+`):
  a display mirror written after the bit, never a source. A server reader
  exists (`codegetplayerstateclientfield` [guest] `0x77f4a4`) but adds nothing.
- **Owned `_zm_perks.gsc` on B2W** (BS §2.3 B4): byte-identical copy, but the
  map initialises `_waw2bo2_perks` (`U/waw/_waw2bo2_zm.gsc:154`, `C/…:160`,
  `R/…:161`) and no zone script references `maps\mp\zombies\_zm_perks::`
  (grep, 0 hits). Its `give_perk` body is identical to `_waw2bo2_perks`'s
  (`diff` of `U/zombies/_zm_perks.gsc:1963-2200` vs
  `U/waw/_waw2bo2_perks.gsc:1874-2111`: empty). It stores nothing extra.
- **`level.waw2bo2_stock_perks`**: read by `waw_setperk` but assigned nowhere
  on the three maps (grep `waw2bo2_stock_perks *=`: 0), so the WaW path
  (raw `setperk`, WaW HUD, WaW `perk_think`) is the live one on all three.

## 3. Strategy per family

### 3.1 B2W (waw2bo2): read the table, replay through the map's own tail

**Capture.** Guard on the B1 marker `level.waw2bo2_compat_ready` (BS §5). Then
`getarraykeys(player.waw2bo2_perks)`: `waw_unsetperk` writes `undefined`
(`U/waw/_waw2bo2_compat.gsc:1417-1418`), which removes the key, so the keys are
exactly the held emulated perks. This needs no emulated list, so it works with
the hard-coded 15-name switch of 0.2.14/0.2.15 (`U:1358-1381`, `C:1965-1985`)
and with the per-map table of later builds (`level.waw2bo2_emulated_perks`,
[conv] `src/waw2bo2/compat/_waw2bo2_compat.gsc:2320-2323`,
`perktable.py:45-64`). `perks` keeps `getperks()` unchanged.

**Replay, same channel.** The map's purchase tail is, in order:
`waw_setperk(perk)` → `perk_hud_create(perk)` → `thread perk_think(perk)`
(`U/waw/_zombiemode_perks.gsc:646,661,666`; `C/waw/_zombiemode_perks_black_ops.gsc:244,256,258`).
Replay must call those three, resolved with `getfunction`:

| Step | Module | Why not inline |
|---|---|---|
| `waw_setperk` | `maps/mp/waw/_waw2bo2_compat` (present whenever B1 is set) | follows the map's own routing, whatever its version (table or switch, `altmelee` side effect at [conv] `:2343-2344`) |
| `perk_hud_create` | the module that sells the perk: `_zombiemode_perks` for a `zombie_vending`, `_zombiemode_perks_black_ops` for a `zombie_vending_black_ops` with that `script_noteworthy` | Iron Man suits call `perk_hud_destroy` on every held perk (`U/waw/_iron_man_mk16.gsc:899-917`, same in mk3/4/5/6, `_war_machine.gsc:866`); without the map's `self.perk_hud[perk]` that call runs `destroy()` on `undefined` (`destroy_hud`, `S/_zm_utility.gsc:334-338`) |
| `perk_think` | same module | the map's loss-on-down rule (C clears all six black-ops perks and resets max health, `:291-302`) |

**Never double:** skip a perk when `waw_hasperk(perk)` is already true (it is
the machines' own purchase guard, `U/waw/_zombiemode_perks.gsc:576`,
`C/waw/_zombiemode_perks_black_ops.gsc:203`). No B2W script grants an emulated
perk outside a purchase (grep of `waw_setperk` callers: the two purchase lines
only), so at a fresh spawn the table is empty.

**Readback:** `waw2bo2_perks` keys equal the saved list (count and members),
next to the existing `getperks()` readback, which must keep **excluding** any
emulated name.

**REFUSE, never guess, when:**

- R1. A saved emulated id is not emulated on the live map
  (`waw_hasperk` would route it to `hasperk` → `Unknown perk`, or the map now
  sells it as an engine perk). Test before any mutation: the saved id must be
  a key the live map treats as emulated. With a table build, read
  `level.waw2bo2_emulated_perks[id]`; with a switch build, accept only ids sold
  by a live machine (`script_noteworthy` of a `zombie_vending*` trigger) and
  absent from `getperks()` after `waw_setperk`. Otherwise refuse.
- R2. `emulated_perks` is non-empty but B1 is absent on the resumed map.
- R3. `getfunction` returns `undefined` for any of the three steps (only
  modules proven present by B1 or by a live `zombie_vending_black_ops` trigger
  may be looked up; a missing-module lookup is untested on the guest).
- R4. Under v7 (before the field exists): capture sees a non-empty
  `player.waw2bo2_perks` → refuse the save (`emulated-perk-not-carried`).

Side finding, same family: today the restore grants B2W **engine** perks with
BO2 `give_perk` (`mod/_savequit_restore.gsc:471`), not the WaW tail. It works
for the bit and for loss on down (BO2 `perk_think`, `S/_zm_perks.gsc:2152-2214`),
but no WaW HUD entry is built, so the Iron Man hazard above already applies to
restored Jugg/Speed/Double Tap/Revive/PhD on Cheese Cube Unlimited. Routing
every saved perk through the WaW tail on B2W closes both gaps at once.

### 3.2 DLC5 perma perks: rebuilt by the map, verify only

The awarded set is derived from engine stats, not from match state:
`check_pers_upgrade_stat` reads `get_global_stat` = `getdstat("PlayerStatsList", …)`
(`S/_zm_pers_upgrades_system.gsc:214-222`, `S/_zm_stats.gsc:353-355`). At
connect the stats init sets `pers_upgrade_force_test = 1` and empties
`pers_upgrades_awarded` (`S/_zm_stats.gsc:192-196`), and the monitor awards
every upgrade whose stat still meets its threshold on its first pass
(`S/_zm_pers_upgrades_system.gsc:63-122`). On DLC5 the overlay starts the
monitor late (`O/scripts/zm/zzz_dlc5_permaperks.gsc:116-133`); the force flag is
only cleared by a monitor pass (`:139`), so the late monitor still sees it.
Stats are uploaded at every `end_of_round` (`S/_zm.gsc:3477-3479`), which is
our save boundary.

Strategy: **no save field, no replay**. Writing `pers_upgrades_awarded` would
race the monitor and skip the award side effects (`upgrade_active_func`
threads, `:119-120`). A diagnostic snapshot of the keys may be logged at save
and compared after resume, never used to refuse. Jugg replay stays consistent:
`perk_set_max_health_if_jugg` adds the perma bonus when it is already awarded
(`S/_zm_perks.gsc:2065-2104`, `pers_jugg_active` `S/_zm_pers_upgrades_functions.gsc:280-288`),
and `pers_upgrade_jugg_active` re-applies it once awarded
(`S/_zm_pers_upgrades.gsc:372-380`), so the order does not matter.

Note: perma perks exist on DLC5 only when `zzz_dlc5_permaperks` loads. Under
the old 55-file layout it was refused by the 64 cap
(`research/t6requiem-port.md` (part C) on `wt/t_71c0b5c7`, §2.1); with the
fused release it fits (BS §7, margin 34 on Moon). B2W calls
`pers_upgrade_init` (`U/waw/_waw2bo2_zm.gsc:183`) but sets no
`level.pers_upgrade_*` flag, so it registers none (`S/_zm_pers_upgrades.gsc:67-75`).

### 3.3 DLC5 Easter-egg retention (`_retain_perks`): name, do not replay

The perks themselves are engine perks and restore through `getperks()`. The
flag changes what a down does (stock `perk_think` returns early,
`S/_zm_perks.gsc:2152-2173`; Moon astro skips the perk theft,
`O/maps/mp/zombies/_zm_ai_astro.gsc:395`), and its watcher is a map-private thread
(Moon jugg health, Shangri-La re-give on spawn). Setting the field alone would
replay half of the reward; calling the watcher needs a `getfunction` into a
loose overlay script (`scripts/zm/zm_moon/moon_anyplayer_ee`), whose lookup path
is unverified. The Easter-egg progress is not saved either (`wonder_quest` is
empty in v7). Decision for v1: capture `isdefined(player._retain_perks)` as a
`wonder_quest` flag (existing field, no schema bump) and report
`perk-retention-not-replayed:<asset>` on resume. Not a refusal: no state is
doubled or corrupted, the player only loses a reward he can see named.

## 4. Save contract: v8

| Option | Verdict | Why |
|---|---|---|
| Put emulated ids in `perks` (stay v7) | **rejected** | `restore_perks` hands each id to `give_perk` → `setperk` (`S/_zm_perks.gsc:1982-1984`) → `Unknown perk` script error; `verify_player` compares `perks` to `getperks()` (`mod/_savequit_restore.gsc:358-372`), which can never return them; and an older v7 reader would do the same with a new save |
| Opaque envelope like `power` (`map_state`) | rejected | the content is a plain id list with a uniform rule across the family; a typed field is checkable by the codec and the Python mirror |
| **New row `emulated_perks`, type `optional_ids`, v8** | **chosen** | source `player.waw2bo2_perks keys when level.waw2bo2_compat_ready, else null`; `null` = not observed (every non-B2W map, and every v6/v7 save), `[]` = B2W observed none; ids unique, non-empty text (same rule as `ids`, `mod/_savequit_codec.gsc:119-127`) |

Load rules: `replayable` accepts 6, 7, 8 (`mod/_savequit_schema.gsc:10-13`);
a v6/v7 save decodes the row as `null`, and on a B2W map the restore names
`emulated-perks-unknown` instead of refusing (precedent: offhand on v6,
[capture.md](capture.md#part-b-offhand-capture-and-restore-lethal-tactical-placeable-mine) Q6). A v7 build reading a v8 save
refuses by version, which is the safe direction.

Work for the code card (not this one): `mod/_savequit_schema.gsc` row +
`version() { return 8; }`; `mod/_savequit_codec.gsc` type `optional_ids`;
`tools/lib/savequit_contract.py` (`VERSION`, `V7_ROWS`, `compatible`,
`REPLAYABLE`); capture/restore branch in the future `_savequit_b2w`
(bundle `sq_b2w`, BS §7, no new file); round-trip tests in `tools/` (null, [],
one id, duplicate rejected, v7 → null). `_retain_perks` rides in
`wonder_quest` and needs no bump.

## 5. Next two experiments

1. **B2W emulated perk on the device (needs elo's GO; probe build only).** Add
   one line `SQDIAG b2w=` to `tools/probe/android-diag/zzz_sq_diag_v6.gsc`
   printing `isdefined(level.waw2bo2_compat_ready)`, the keys of
   `player.waw2bo2_perks`, the keys of `player.perk_hud`, `player getperks()`,
   and `isdefined(getfunction("maps/mp/waw/_zombiemode_perks_black_ops","perk_hud_create"))`.
   THE CHEESE CUBE: switch on, buy Double-Dew and Stamin-up, wait for round
   end, quit.
   ```sh
   adb -s 192.168.1.134:40805 shell 'cd /sdcard/Emu/pluto_t6_full_game && \
     grep -E "SQDIAG b2w=|Unknown perk" t6requiem_log.txt mods/zm_ccube_waw/games_mp.log'
   ```
   Expected: `waw2bo2_perks=[specialty_boost]`, `perk_hud=[specialty_longersprint,specialty_boost]`,
   `getperks` holds `specialty_longersprint` and **not** `specialty_boost`,
   `getfunction=1`, no `Unknown perk`. Any other `getperks` content falsifies §1;
   `getfunction=0` turns R3 into the rule for this map.
2. **DLC5 perma perks across a save and quit (needs elo's GO).** Same probe, line
   `SQDIAG pers=` printing the truthy keys of `player.pers_upgrades_awarded` and
   `player getdstat("PlayerStatsList","pers_jugg","StatValue")`, once at the
   save boundary and once 5 s after resume. Kino: earn one perma perk (e.g.
   Jugg: take hits without dying for 3 rounds), save at round end, quit, resume.
   ```sh
   adb -s 192.168.1.134:40805 shell 'cd /sdcard/Emu/pluto_t6_full_game && \
     grep -E "SQDIAG pers=|PERMAPERKS >>" t6requiem_log.txt'
   ```
   Expected: `PERMAPERKS >> on - 14 perma perks on zm_theater`, and the same
   awarded set before save and after resume, with an equal stat value. A smaller
   set after resume means the port does not persist dstats across sessions,
   and §3.2 then needs a save field after all.

## Unverified

- **Any device behaviour above.** All map statements are [pc-bc] from the
  same files the phone loads; the binary statements are [guest]/[pc] static.
- **Weapon-granted perks in `getperks()`** (`BG_WeaponHasPerk` branch, §1):
  whether any zm weapon definition grants a perk was not checked; one would be
  captured as a purchase and replayed with `give_perk`.
- **Severity of `undefined destroy()`** in the Iron Man `perk_hud_destroy`
  thread on Plutonium/T6Requiem (thread ends vs fatal). The hazard itself is
  source-backed (§3.1).
- **B2W solo Quick Revive through BO2 `give_perk`** on a map whose purchase
  path sets `self.lives = 1` itself (0.2.14, `U/waw/_waw2bo2_compat.gsc:1395-1396`)
  or delegates to a dormant policy (0.2.15, `C/…:2002-2003`).
- **`getfunction` on loose overlay scripts** (`scripts/zm/zm_moon/…`): path
  form and resolution not measured; §3.3 does not depend on it.
- **ccube_waw `mule_kick` loop** (`C/waw/nazi_zombie_ccube.gsc:184-245`, every
  0.1 s) takes a third weapon when `specialty_extraammo` is absent; the restore
  gives weapons before perks (`mod/_savequit_restore.gsc:233-235`) with no
  `wait` between them as read, so no window is expected. Not measured.
- **Dstats persistence on the port** across sessions (experiment 2).

## 8. Evidence

- Overlay copy `O/` re-hashed on the phone today, all equal:
  `zzz_dlc5_permaperks.gsc` `f1a0a140…e65`, `zzz_nmlperks.gsc` `6e1af64f…1f6`,
  `zzz_temple_specials.gsc` `683bc0e1…e30`, `zzz_zm_moona51power.gsc`
  `6b70f825…500`, `zzz_dlc5_extras.gsc` `266b1791…b14`, `zzz_zm_moonnml.gsc`
  `16598c35…13d` (`adb shell sha256sum`, `mods/DLC5/scripts/zm/`);
  `mods/DLC5/mod.json` = "Zombies Declassified BETA 2" 2.0.5; `active_mod.txt` = `DLC5`.
- Guest: `nm -S -C t6zm_guest.elf` → `PlayerCmd_GetPerks` `0x8743a4/0x1f0`,
  `PlayerCmd_SetPerk` `0x87d76c/0x240`, `BG_GetPerkIndexForName` `0x2bd620`,
  `bg_perkNames` `0x1d1f6e0/0xfc`, `scrpluto_getFunction_sv` `0x910b14`;
  `strings -a -t x` for `Unknown perk: %s`. SetPerk disassembly sha256
  `47dda7b1…cb17`.
- PC: `strings -a t6zm.exe | grep -n "Unknown perk"` → line 77675; the
  specialty list in §1 from the same dump.
- Converter: `src/waw2bo2/perktable.py:1-64`, `t6bridge.py:1995-2006`,
  `compat/_waw2bo2_compat.gsc:2316-2427` at `16dc7b7`.
