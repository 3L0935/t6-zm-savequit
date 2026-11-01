# DLC5 map identity: static decision and Android acceptance plan

2026-11-01. Owner: task `1a87a692-cb31-4b22-905d-97f2931ba95e`.
Scope: the owned **mobile DLC5 overlay**, not PC x86 execution and not a
native Android aarch64 loader decompilation. No game launch, adb mutation,
code fix, or installation was performed for this task.

## Decision for SPEC §2 / §7.2

Retain `tolower(mapname)` as the **candidate** asset key for this particular
DLC5 package. Its nine authored identities are fixed strings, not session IDs.
All nine satisfy `[a-z0-9_]{1,64}` and none collide with the seven stock BO2
base-zone names inventoried in `stock-maps.md`. No evidence here establishes
that the current implementation is wrong. **Do not close §7.2 as runtime
accepted:** static content does not demonstrate what the port's native loader
actually writes to `mapname` on two launches, or when the integration first
caches that value. Run the three experiments below before accepting it.

The mod folder `dlc5` alone is unsuitable: it is shared by all nine maps.
`level.script` is not independently established as a better identity by this
package inspection. A directory basename is the package's authored identity;
it is not by itself evidence of a runtime dvar value.

## Evidence

Root `R=/home/elo/Downloads/Requiem_DLC5`. The committed manifest
[evidence/map-key-dlcs.json](evidence/map-key-dlcs.json) records relative input
paths, sizes and SHA-256 digests, source ZIP-member digests, and the exact
stock/DLC5 name intersection. No extracted game scripts are committed.

For **every** row, `R/usermaps/<key>/` contains `<key>.ff` and
`en_<key>.ff`, and `R/scripts/zm/<key>/zzz_protoround.gsc` exists:

| Authored asset / usermap basename | Base zone filename |
|---|---|
| `zm_asylum` | `zm_asylum.ff` |
| `zm_cosmodrome` | `zm_cosmodrome.ff` |
| `zm_factory` | `zm_factory.ff` |
| `zm_moon` | `zm_moon.ff` |
| `zm_pentagon` | `zm_pentagon.ff` |
| `zm_prototype` | `zm_prototype.ff` |
| `zm_sumpf` | `zm_sumpf.ff` |
| `zm_temple` | `zm_temple.ff` |
| `zm_theater` | `zm_theater.ff` |

This is how the **overlay names its zone files**; an internal zone header name
or the runtime loader's selected zone is not inferred from a filename.
Stock comparison: `zm_transit`, `zm_transit_dr`, `zm_nuked`, `zm_highrise`,
`zm_prison`, `zm_buried`, `zm_tomb` (`stock-maps.md`, Fastfile inventory).
The exact set intersection is empty. This says nothing about arbitrary third
party packages reusing a name, nor stock sublocations sharing a base zone.

All nine loose `zzz_protoround.gsc` files have SHA-256
`517a5703a6b58d9cc81bc2a128775f10ce58e373cc113472e8fe90dfd0b2e1a6`.
Their header starts `80 47 53 43 0d 0a 00 06` (compiled T6 bytecode).
Decompiling the Theater copy with gsc-tool 1.6.2.364 gives `init()` reading
`m = getdvar("mapname")`, returning unless `m` matches one of exactly the
nine keys above, then assigning `level.initial_round_wait_func`.
In the generated output, the read is line 11, guard line 13, assignment line 16.
This is executable mobile-supplied content expecting those exact dvar values,
not a proof that the expectation is met in every session.

Important correction to RECON §2.7's blanket bytecode description:
`R/mods/dlc5/mods.iwd!scripts/zm/zzz_protoround.gsc` is **712 bytes of source
text**, SHA-256 `e668ba53216c17f490bf4d2838f6935edd1fd11dac81ac7ecc30803fcb502632`.
Its `init()` lines 5–9 use the same nine-name guard. The archive's
`zzz_protonames.gsc`, `main()` lines 3–5, separately tests `mapname` against
`zm_prototype` and `zm_factory`. This does not show those source ZIP members
execute on Android; the compiled loose copy is the relevant mobile witness.
The mod metadata says `Zombies Declassified BETA 2`, version `2.0`.

Reproduce read-only inspection (run compiler tools from an ignored lab folder
because gsc-tool emits `decompiled/` relative to its working directory):

```sh
R=/home/elo/Downloads/Requiem_DLC5
mkdir -p artifacts/map-key-dlcs/repro
(cd artifacts/map-key-dlcs/repro && \
  /home/elo/.local/share/t6-savequit/tools/gsc/gsc-tool \
  -m decomp -g t6 -s pc "$R/scripts/zm/zm_theater/zzz_protoround.gsc")
unzip -p "$R/mods/dlc5/mods.iwd" scripts/zm/zzz_protoround.gsc
sha256sum "$R"/scripts/zm/*/zzz_protoround.gsc
/home/elo/.local/share/t6-savequit/tools/oat/Unlinker --list \
  "$R/usermaps/zm_theater/zm_theater.ff"
```

The final command was attempted with OAT 0.34.0 and **exited 1**:
`Zone referenced offset 17422 of block T6::XFILE_BLOCK_DELAY_PHYSICAL which
is larger than its size 0`. No internal zone/script inventory was recovered.
Attempting to decompile the source ZIP members also exited 1 (unsupported
script format); reading their text, rather than treating them as bytecode,
resolved that inspection error. No loader behavior is inferred from either error.

## Unverified

- Equality of `mapname`, `level.script` and the authored basename at integration
  initialization, after player connection, after returning to the frontend,
  and after killing/restarting the Android process.
- Internal fastfile zone name and native loader assignment; mount/override
  order between the shared mod and usermap content.
- Namespaces for other mods, revisions replacing content under the same basename,
  and stock modes/submaps sharing one base map. The observed disjoint sets are
  not a universal content identity scheme.
- The current `map_key()` returns cached `level.sq_runtime.map` first
  (`mod/_savequit_integration.gsc`, `map_key()`). Its early cached value must
  also be measured; checking only a later dvar is insufficient.

## Next three experiments: exact adb procedure, in order

These are a **future isolated solo test plan**, not commands executed here.
Use the phone/package/root already documented in `round-gate-android.md`:
`com.t6requiem.bo2arm`, root `/sdcard/Emu/pluto_t6_full_game`.
Do not use `PrintLine`. Use GSC `logprint`, whose Android log destination was
measured in that report. Back up the profile before launching (the engine may
flush it). Retain screenshots of the selected map and full logs, not just grep
matches. Record APK/version, enabled mods and overlay hashes with the results.

Shared preparation, performed once for experiment 1: in an isolated test
installation of the current compiled Save & Quit tree, build a uniquely named
`zzz_sq_mapkey_probe.gsc` using the existing build toolchain. Its `init()`
logs immediately, after `getplayers().size > 0`, and five seconds later.
Each line must start `SQMAPKEY|` and contain phase, raw `getdvar("mapname")`,
`level.script` or `<undefined>`, `level.sq_runtime.map` or `<undefined>`,
`scripts\zm\_savequit_integration::map_key()`, and `getdvar("fs_game")`.
This is a diagnostic requirement for the future probe, not an existing file
claimed to be in this task. Compile it before deploying; an absent probe or
absent marker is a failed experiment, never evidence of an empty map key.

Create the future diagnostic as `build/map-key-probe/input/zzz_sq_mapkey_probe.gsc`
with this source (the integration dependency must already be installed):

```c
main() {}
init()
{
    sample( "init" );
    while ( !getplayers().size ) wait 0.05;
    sample( "players" );
    wait 5;
    sample( "late" );
}
sample( phase )
{
    script = "<undefined>";
    cached = "<undefined>";
    if ( isdefined( level.script ) ) script = level.script;
    if ( isdefined( level.sq_runtime ) )
        if ( isdefined( level.sq_runtime.map ) ) cached = level.sq_runtime.map;
    key = scripts\zm\_savequit_integration::map_key();
    logprint( "SQMAPKEY|" + phase + "|mapname=" + getdvar( "mapname" )
        + "|script=" + script + "|cached=" + cached + "|key=" + key
        + "|fs_game=" + getdvar( "fs_game" ) + "\n" );
}
```

Compile from the lab directory, then copy the compiler output to the exact
push source used below. This diagnostic recipe has not been built or run in
this research-only task; compilation failure must be resolved before testing.

```sh
(cd build/map-key-probe && \
  /home/elo/.local/share/t6-savequit/tools/gsc/gsc-tool \
  -m comp -g t6 -s pc -w ../../mod input/zzz_sq_mapkey_probe.gsc)
cp build/map-key-probe/compiled/t6/zzz_sq_mapkey_probe.gsc build/map-key-probe/zzz_sq_mapkey_probe.gsc
```

```sh
mkdir -p artifacts/map-key-dlcs/adb
adb get-state
adb shell dumpsys package com.t6requiem.bo2arm > artifacts/map-key-dlcs/adb/package.txt
adb pull /sdcard/Emu/pluto_t6_full_game/players artifacts/map-key-dlcs/adb/players-before
adb shell test ! -e /sdcard/Emu/pluto_t6_full_game/scripts/zm/zzz_sq_mapkey_probe.gsc
# Only after that absence check succeeds and the diagnostic has been built:
adb push build/map-key-probe/zzz_sq_mapkey_probe.gsc /sdcard/Emu/pluto_t6_full_game/scripts/zm/zzz_sq_mapkey_probe.gsc
```

1. **First DLC5 launch, timing and actual zone name.** Enable DLC5 in the
   launcher, select the entry backed by `zm_theater`, host solo, wait for all
   three phase markers. Menu selection is manual: no measured Theater tap
   coordinates exist in this report. Start/capture commands:

   ```sh
   adb shell am start -n com.t6requiem.bo2arm/org.wiiucoop.bo2android.MenuActivity
   # Select Theater and host; then:
   adb shell screencap -p /sdcard/sq-mapkey-1.png
   adb pull /sdcard/sq-mapkey-1.png artifacts/map-key-dlcs/adb/1.png
   adb pull /sdcard/Emu/pluto_t6_full_game/mods/dlc5/games_mp.log artifacts/map-key-dlcs/adb/1-games.log
   adb pull /sdcard/Emu/pluto_t6_full_game/t6requiem_log.txt artifacts/map-key-dlcs/adb/1-port.log
   rg 'SQMAPKEY\||zm_theater|zone' artifacts/map-key-dlcs/adb/1-*.log
   ```

   Expected: raw mapname and computed/cached key are `zm_theater` at the
   integration phase and remain so; record `level.script` rather than assuming
   its equality. The port log must identify the loaded Theater zone/path; if
   it omits zone names, that part remains open and requires loader tracing.
   A missing `games_mp.log` means locate/record the actual active-mod log path
   first; do not switch to unsafe developer printing.

2. **Cold relaunch of the same DLC5 map.** Quit normally, then fully stop the
   app and relaunch. Keep DLC5 enabled and select exactly the same map/mode.

   ```sh
   adb shell am force-stop com.t6requiem.bo2arm
   adb shell am start -n com.t6requiem.bo2arm/org.wiiucoop.bo2android.MenuActivity
   # Select the same Theater entry and host; wait for three new markers:
   adb pull /sdcard/Emu/pluto_t6_full_game/mods/dlc5/games_mp.log artifacts/map-key-dlcs/adb/2-games.log
   adb pull /sdcard/Emu/pluto_t6_full_game/t6requiem_log.txt artifacts/map-key-dlcs/adb/2-port.log
   rg 'SQMAPKEY\||zm_theater|zone' artifacts/map-key-dlcs/adb/2-*.log
   ```

   Expected: the **new session's** three markers reproduce experiment 1's
   `zm_theater` raw/computed/cached key, with the same loaded zone. Logs may
   append: distinguish sessions by their game-start boundaries; old markers
   do not count. A divergent early cache is a failure even if the late dvar
   becomes correct.

3. **Stock/DLC5 separation and return.** Quit; disable DLC5, launch stock
   TranZit solo, collect logs; quit, enable DLC5, launch Theater again.
   Keep the same profile and global probe throughout.

   ```sh
   adb shell am force-stop com.t6requiem.bo2arm
   adb shell am start -n com.t6requiem.bo2arm/org.wiiucoop.bo2android.MenuActivity
   # Disable DLC5, host stock TranZit, wait for markers:
   adb pull /sdcard/Emu/pluto_t6_full_game/games_mp.log artifacts/map-key-dlcs/adb/3-stock-games.log
   adb pull /sdcard/Emu/pluto_t6_full_game/t6requiem_log.txt artifacts/map-key-dlcs/adb/3-stock-port.log
   adb shell am force-stop com.t6requiem.bo2arm
   adb shell am start -n com.t6requiem.bo2arm/org.wiiucoop.bo2android.MenuActivity
   # Enable DLC5, host Theater again, wait for markers:
   adb pull /sdcard/Emu/pluto_t6_full_game/mods/dlc5/games_mp.log artifacts/map-key-dlcs/adb/3-dlc-games.log
   adb pull /sdcard/Emu/pluto_t6_full_game/t6requiem_log.txt artifacts/map-key-dlcs/adb/3-dlc-port.log
   rg 'SQMAPKEY\||zm_transit|zm_theater|zone' artifacts/map-key-dlcs/adb/3-*.log
   ```

   Expected: stock `zm_transit`, returned DLC5 `zm_theater`, distinct keys and
   matching zone paths, no stale cache. The stock log path is a test candidate;
   if absent, locate the actual log as in experiment 1. Repeat this ordered
   three-experiment matrix for the other eight authored DLC5 identities before
   claiming catalogue-wide runtime coverage.

After testing, force-stop the app and remove only the uniquely added probe:
`adb shell rm /sdcard/Emu/pluto_t6_full_game/scripts/zm/zzz_sq_mapkey_probe.gsc`.
Keep the profile backup and compare changes before any selective restoration;
never overwrite the user's intervening settings wholesale.

## Conditional correction and estimate

No production fix is justified by the static result. If the experiments show
an early stale/empty key, change integration initialization to resolve and
validate identity at the proven map-ready seam, before slot lookup, then freeze
it for that match. Budget **0.5–1 engineering day** including offline timing
fixtures and rerunning the three Android cases. This is a planning estimate,
not measured implementation time.

If two different loaded assets actually share a key, use an explicit stable
content namespace plus asset identifier provided by a verified loader surface
or a small shipped per-map identity manifest. Validate both before save lookup;
do not substitute `fs_game` alone (one mod contains nine maps), a display title,
or a session-dependent path. Budget **1–2 engineering days** for resolver,
fail-loud ambiguity checks, schema/index compatibility policy and offline tests,
plus **one device test day** for the nine-map matrix. Existing ambiguous saves
must be refused unless a migration can uniquely identify their content. If the
port exposes no verified discriminator, that is a blocker to research first;
the estimate excludes native loader research/patching. No such collision or
native blocker was demonstrated here.
