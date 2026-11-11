# 64-script cap: fusing our scripts into one drop-in `scripts/` folder

> **Superseded in part (2026-11-11):** the release layout of §2.2 (with
> `sq_transit.gsc`, and `ccube*` in `sq_maps`) is replaced by the family
> layout of `research/family-bundles.md` (`sq_maps` stock, `sq_b2w`
> waw2bo2). The fusion rules (§2.1), the gate re-chain (§2.4) and the
> budget model are unchanged.

Owner: card `t_0d52f8fe` (coder), 2026-11-10. This file owns the name
`research/script-cap-fusion.md`. It builds on
`research/t6requiem-2.3-opportunities.md` (card `t_71c0b5c7`, branch
`wt/t_71c0b5c7`, cited **OPP §n**) and `research/t6requiem-2.3-loader.md`
(card `t_4a3775fa`, cited **LOADER §n**).

Platform tags: **[guest]** T6Requiem 2.3 guest ELF (AArch64), **[log]**
2.3 runtime log on the phone, **[device]** read-only listing of the phone,
**[offline]** a tool of this repo run on this host.

## 1. Inventory before any fusion (measured)

### 1.1 How it is counted

`tools/script_budget.py` replays the loader's collection over a game-root
listing: pass (`scripts/`, `scripts/zm/`, `scripts/zm/<map>/`) outer loop, root
(game root, `raw/`, `mods/<fs_game>/`, `usermaps/<map>/`) inner loop,
case-insensitive name sort inside a directory, one shared 64 counter
(OPP §2.3, LOADER §4.2; model in `tools/lib/cap_model.py`).

Listing used: `research/evidence/script-cap/device-gsc-sha256-2026-11-10.txt`,
produced read-only on the phone (T6Requiem Beta 2.3) on 2026-11-10:

```sh
adb -s 192.168.1.134:40805 shell 'cd /sdcard/Emu/pluto_t6_full_game && \
  find scripts mods usermaps main -iname "*.gsc" -exec sha256sum {} +' | sort -k2
```

`mods/active_mod.txt` reads `DLC5`; there is no `raw/` folder on the phone.

**The model is checked against two real loader logs** before it is trusted
(`tools/test_script_budget.py`):

| Run | Log | Measured | Model on the same listing |
|---|---|---|---|
| `zm_transit`, `fs_game=mods/DLC5` | `t6requiem_log-1255.txt` (sha256 `3d0b2b21…eb36`) lines 5966-5996, 6128 | `64 autoexec script(s) found`, 15 `more than 64 scripts; ignoring …` | 79 demanded, 64 loaded, the **same 15 files** refused, in the same order |
| `zm_ccube_u_waw`, `fs_game=mods/zm_ccube_u_waw` | `t6-savequit-2026-11-10/t6requiem_log.txt` (sha256 `2b079e35…2e0c`) line 5342 | `61 autoexec script(s) found` | 61 demanded, 0 refused |

Excerpt of the first log: `research/evidence/script-cap/loader-log-1255-excerpt.txt`.

### 1.2 zm_transit and zm_moon, DLC5 active, as installed today

```sh
tools/script_budget.py --listing research/evidence/script-cap/device-gsc-sha256-2026-11-10.txt \
    --map zm_transit --map zm_moon --fs-game mods/DLC5
```

| Map | Pass | Root | Ours | Third party |
|---|---|---|---|---|
| zm_transit | `scripts/zm/` | game | 60 | 1 (`reviveIconFIX.gsc`) |
| zm_transit | `scripts/zm/` | `mods/DLC5` | 0 | 18 |
| **zm_transit total** | | | **60** | **19** → 79 demanded, 15 refused, margin −15 |
| zm_moon | `scripts/zm/` | game | 60 | 1 |
| zm_moon | `scripts/zm/` | `mods/DLC5` | 0 | 18 |
| zm_moon | `scripts/zm/` | `usermaps/zm_moon` | 0 | 1 (`zzz_zm_moonroundhud`) |
| zm_moon | `scripts/zm/zm_moon/` | game | 0 | 2 (`zzz_protoround`, `zzz_zm_roundfix`) |
| zm_moon | `scripts/zm/zm_moon/` | `mods/DLC5` | 0 | 1 (`moon_anyplayer_ee`) |
| **zm_moon total** | | | **60** | **23** → 83 demanded, 19 refused, margin −19 |

Our 60 = `main.gsc` + 54 `_savequit_*.gsc` + 5 probes `zzz_sq_*.gsc`. Pass
`scripts/` and root `raw/` are empty for both maps. Refused on Moon: the 15
TranZit refusals plus `zzz_zm_moonroundhud`, the two game-root per-map copies
and `moon_anyplayer_ee` (every pass-2 file).

Zone scripts (ScriptParseTrees under `scripts/` in an FF) also take slots and
cannot be seen in a listing. The two logs above match the model with zero zone
scripts; for DLC5 maps it is not measured (see Unverified).

### 1.3 Real duplicates

From the sha256 column of the listing:

| Script | Copies | sha256 | Where |
|---|---|---|---|
| `zzz_protoround.gsc` | 10, byte-identical | `517a5703…e1a6` | `mods/DLC5/scripts/zm/` + `scripts/zm/zm_<map>/` for the 9 DLC5 maps |
| `zzz_zm_roundfix.gsc` | 10, byte-identical | `ba316606…3700` | same layout |

On a DLC5 map both copies of each are collected: their canonical names differ
(`scripts/zm/zzz_protoround` vs `scripts/zm/zm_moon/zzz_protoround`), so the
loader's `skipped, already loaded` rule does not apply. They are third-party
files (elo, 2026-11-10: not ours, not to be removed); they cost 2 slots on a
DLC5 map, 0 elsewhere. **None of our scripts is duplicated**: no `_savequit_*`
or `main.gsc` exists in more than one root, and none is copied per map.

The real waste is ours: 60 files where one file per concern of *source* was
shipped as one file per concern of *release*, plus five probes.

## 2. Fusion plan (written before the code)

### 2.1 Decision: fuse at build time, keep the sources split

The cap counts files (`main no, init no` helpers take a slot exactly like an
entry file, `t6requiem_log-1255.txt:5998-6126`). A function costs nothing. So
the release must ship few files, but:

- `AGENTS.md` keeps "one file per concern, no 800-line script" for `mod/`;
- `_savequit_hud.gsc`, `_savequit_provider.gsc` (HUD lane) and
  `_savequit_capture.gsc` (debris lane) must not be edited by this card, yet
  they reference and are referenced by every other module;
- the offline harness (`tools/lib/gsc_offline.js`, 574 tests) executes the
  split sources by module name.

So `mod/` is unchanged in shape, and `tools/build_mod.sh` fuses it into the
release files declared in `mod/bundles.json` (`tools/lib/release_fusion.py`). The
fusion is a mechanical rewrite with three rules:

1. **References become explicit.** Every `#include scripts\zm\_savequit_*;`
   is dropped and every call it served is resolved the way the source resolves
   it (own file first, then its direct includes). A reference to a function of
   the same release file becomes a local call (`f(`) or local pointer (`::f`);
   a reference to another release file becomes `scripts\zm\<bundle>::f`. The
   source has no stock `#include`; the tool refuses one.
2. **Colliding names are renamed, nothing else.** Function names are unique per
   file in GSC (case-insensitive). When two modules of one release file define
   the same name (59 names collide across `mod/`, e.g. `capture`, `parse`,
   `fail`), every definition of that name in that release file is renamed
   `<module>_<name>` (`json_fail`, `diag_fail`) and each of its references is
   rewritten. A name also called as a builtin by another module of the release
   file would be shadowed, so it is renamed too. `main` and `init` are never
   renamed (the loader looks them up by name; the tool asserts it).
3. **Each definition carries its origin**, as a comment line
   `// sq-origin: <module>::<name>` right above it, so the symbol list after
   fusion is read from the release files themselves.

Link failure semantics do not get worse. The loader refuses a whole file on an
unresolved reference (`NOT loaded: unresolved …`, LOADER §4.2). Today every
module except `_savequit_boundary` and `_savequit_resume` is reachable from
`main.gsc` through qualified references, so one unresolved module already kills
the entry. The two unreachable modules are retained probe hooks with no caller;
they only reference `_zm` / `_zm_audio` (`patch_zm`, every map).

### 2.2 Target tree

Six files, grouped by concern, each below the compiled size of stock
`maps/mp/zombies/_zm.gsc` (105 301 bytes, `artifacts/pc-round-source-recovered/raw/patch_zm/maps/mp/zombies/_zm.gsc`).
Sizes are the sum of today's per-module compiled objects (gsc-tool 1.6.2
`-m comp -g t6 -s pc`); the real sizes are in §4.

| Release file | Role | Modules (`mod/`) | Est. compiled |
|---|---|---|---|
| `scripts/zm/sq_runtime.gsc` | entry (`main`/`init`, the only autoexec exports), arming, gate, seams, session guard, registry, generic core | `main.gsc`, `_savequit_main`, `integration`, `session`, `latency`, `diag`, `players`, `registry`, `adapters`, `entry`, `generic`, `core`, `power` | ~36 KB |
| `scripts/zm/sq_storage.gsc` | storage core and read side | `json`, `bytes`, `codec`, `schema`, `store`, `ids`, `labels`, `index`, `listing` | ~46 KB |
| `scripts/zm/sq_interface.gsc` | HUD, panel, input, provider | `hud`, `panel`, `input`, `provider` | ~34 KB |
| `scripts/zm/sq_restore.gsc` | capture and replay of the player and world rows | `capture`, `restore`, `restore_doors`, `offhand`, `offhand_format`, `deployed`, `deployed_format`, `boundary`, `resume` | ~47 KB |
| `scripts/zm/sq_transit.gsc` | TranZit extension and buildables | `transit`, `transit_power`, nine `buildables_*` | ~46 KB |
| `scripts/zm/sq_maps.gsc` | Nuketown and Die Rise extensions | four `nuketown*`, four `highrise*`, `anchor_layout` | ~55 KB |

(`_savequit_` prefix omitted in the module column.) No per-map copy: the static
registry already selects the extension at runtime from the launch tuple, and a
per-map folder would break the qualified references from `sq_runtime`.

The five probes `zzz_sq_*` are not part of the release: they live in
`tools/probe/` and the build never packaged them.

### 2.3 Correspondence table

Module → release file is the table above, declared once in `mod/bundles.json`
(the build refuses a module that is not listed, and a listed file that does not
exist). The per-symbol table (origin → release file → name after fusion) is
generated by `tools/gsc_bundle.py map` and committed as
`research/evidence/script-cap/bundle-map.txt`; §4 summarises it.

### 2.4 Gate re-chain (same delivery)

Freeing slots brings back `zzz_protoround` on the nine DLC5 maps, twice (§1.3).
Its `init()` runs after ours (game root before `mods\DLC5\`, pass
`scripts/zm/` before `scripts/zm/<map>/`, OPP §2.3) and assigns
`level.initial_round_wait_func = ::proto_initial_round_wait` without chaining
(decompile `decomp/decompiled/t6/zzz_protoround.gsc`, OPP evidence). Our gate
would never run: no question, no resume (`MODLOG.md:94-97`).

Fix, in `_savequit_main.gsc` (`main.gsc` only gains one thread):

- `sq_gate_rechain()`: when we are armed and the gate has not been entered,
  and `level.initial_round_wait_func` is no longer `sq_map_start_hold`, keep the
  current callback as the one we chain (`level.sq_previous_round_wait`) and put
  ours back on top. DLC5's waiter therefore still runs, inside our gate, after
  the question and before `map_start()`, exactly where the map's own callback
  ran before.
- It is called once at the end of the init frame (`waittillframeend` in a
  thread started by `main.gsc::init()`, i.e. after every third-party `init()`
  that `scrcustom_run` executes in the same loop, OPP §2.3 item 3), and on every
  50 ms entry tick until the gate is entered (a third party that assigns later
  is caught too, long before `round_think` calls the callback).
- `sq_map_start_hold()` runs its body once: a third-party waiter that itself
  chains our callback (and that we then wrap) would otherwise call it again.

Function pointer equality (`current == scripts\zm\...::sq_map_start_hold`) is
used by compiled third-party code that runs on this port
(`artifacts/ccube/gsc/source/zm_ccube_u_waw/maps/mp/waw/_waw2bo2_compat.gsc:135`,
decompiled from the shipped object of the map elo plays on the phone).

## 3. Implementation (as built)

- Fusion: `mod/bundles.json`, `tools/lib/release_fusion.py`, `tools/gsc_bundle.py`.
  `tools/build_mod.sh` packages only the release files when `bundles.json`
  exists and publishes `build/mod/scripts/` (the drop-in folder).
- Gate re-chain: `mod/_savequit_main.gsc` `sq_gate_rechain()`,
  `sq_map_start_nested()`, re-entry guard at the top of `sq_map_start_hold()`,
  call at the end of `sq_gate_release_tick()`; `mod/main.gsc`
  `sq_rechain_after_init()` (`waittillframeend`, then the re-chain), started
  right after `arm()`. One `logprint` line per re-chain: `sq_gate|rechained|<n>`.
- Probes: never packaged (they live in `tools/probe/`).

## 4. Measurements after fusion (offline, 2026-11-10)

| Check | Command | Result |
|---|---|---|
| Fusion | `tools/gsc_bundle.py build --source mod --output OUT/scripts/zm` | `fused 55 modules, 667 functions into 6 files (83 renamed); verified` |
| Symbols | `diff <(tools/gsc_bundle.py symbols --source mod) <(tools/gsc_bundle.py symbols --release OUT/scripts/zm)` | empty; vs `14d4e9e` only `+sq_gate_rechain`, `+sq_map_start_nested`, `+sq_rechain_after_init` |
| Compile | `bash tools/build_mod.sh --compile-gsc` | six objects, 30 918 to 47 281 bytes |
| Budget | `tools/script_budget.py --listing research/evidence/script-cap/device-gsc-sha256-2026-11-10.txt --map zm_transit --map zm_moon --fs-game mods/DLC5 --release build/mod/scripts` | transit 25 demanded (6 ours, 19 third party), margin 39; Moon 29 (6, 23), margin 35; 0 refused |
| Previously refused | `tools/test_release_fusion.py` | the 15 files of `t6requiem_log-1255.txt` and the 19 Moon refusals all load |
| DLC5 init order | `tools/lib/gate_rechain_tests.py` (wiring) | on the nine DLC5 maps both `zzz_protoround` copies load after `sq_runtime.gsc` |
| Suites | `tools/test_roundtrip` | 590 OK, 0 skip (main `14d4e9e`: 574) |

Per-symbol table: `research/evidence/script-cap/bundle-map.txt`.

## 5. Installation (drop-in, Android acceptance target)

Build once: `bash tools/build_mod.sh --compile-gsc` (the port loads compiled
objects only). Then, in the BO2 game root (`/sdcard/Emu/pluto_t6_full_game`):

1. Delete our old files: `scripts/zm/main.gsc`, `scripts/zm/_savequit_*.gsc`,
   `scripts/zm/zzz_sq_*.gsc`. Touch nothing else (`scripts/zm/reviveIconFIX.gsc`,
   `scripts/zm/zm_*/`, `mods/`, `usermaps/` are third party).
2. Paste `build/mod/scripts/` over the game root's `scripts/` (adds the six
   `scripts/zm/sq_*.gsc`). Same folder for vanilla and custom maps: the
   registry selects the extension at runtime, nothing is per map.
3. Config unchanged: the storage declarations and `sq_ready "1"` written by the
   installer stay valid. A fresh profile without them leaves the mod inert
   (`main: inert (no installer)`), never broken; `tools/install_savequit.py`
   writes them once.

Log lines to check after a launch (`t6requiem_log.txt`): no
`more than 64 scripts`, `[mods] 29 autoexec script(s) found for zm / zm_moon`
(25 on `zm_transit`), `loaded C:\t6zm\scripts\zm\sq_runtime.gsc`,
`loaded C:\t6zm\mods\DLC5\scripts\zm\zzz_protoround.gsc`. In `games_mp.log`
on a DLC5 map: `sq_gate|rechained|1`.

PC: same six files under `storage/t6/raw/scripts/zm/` (installer destination,
`tools/INSTALL_SAVEQUIT.md`).

## 6. Merging the other lanes

`bundles.json` fails closed on an unassigned module. Dry run on 2026-11-10
(this branch + `wt/t_12fbd7b9`, `wt/t_6c40f998`, `wt/t_32e7cd5b`, `wt/t_21b9013c`,
all merged without conflict): adding `_savequit_status` to `sq_interface`,
`_savequit_position` to `sq_restore` and the three `_savequit_ccube*` to
`sq_maps` gives `fused 60 modules, 752 functions into 6 files (101 renamed);
verified`, empty symbol diff, all six compile (largest `sq_maps` 57 131 bytes),
builtin guard OK. Still six slots.

## 7. Annex: client VM (CSC), not part of the delivery

The client VM has its own 64 cap (`[mods/csc]` lines), so moving code there
frees nothing on the server side unless whole server files move. Our HUD is
hudelem-based server code driven by server state (panel, store, gate); none of
the 1079 stock `.csc` uses hudelems, and the mod plays no sound. The only
server-to-client channels are `clientsyssetstate`/`registersystem` (strings),
which would add a protocol to sync the panel model. Risk high, gain zero slots
today (we use 6 of 64). Conclusion: **non**.

## Unverified

- Zone scripts of DLC5 maps (ScriptParseTrees inside FFs) are not counted; the
  margin (35 on Moon) absorbs them unless a map ships more than 35.
- Largest loose compiled file measured loading on the port is 38 KB (zmeat);
  `sq_maps` is 47 KB (57 KB after the lane merges). No size limit is known.
- That `waittillframeend` in a thread started by a custom `init()` resumes after
  every other `init()` of the same `scrcustom_run` loop. The 50 ms tick covers
  it; the in-game proof is the `sq_gate|rechained|1` line.
