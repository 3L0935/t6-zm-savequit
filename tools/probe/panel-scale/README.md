# Panel text scale probe — six pages, one loose script

The single probe specified by [`research/panel.md` §C.5](../../../research/panel.md#part-c-panel-text-scale-anchors-and-residue-what-the-ports-hud-renderer-does).
It settles the three questions that document leaves open — whether the port
discards a sub-1.0 `fontscale` and why, whether `font` is a usable smaller-size
lever, and whether `destroy()` reaches the client — because the guest ELF that
would answer them statically is gone (§0 of that document).

`zzz_sq_scale.gsc` here **is** the §5.2 listing, byte for byte: the document and
this file hash to the same value (checked below). Nothing in this directory
ships — it is a probe, never part of `mod/`, and it draws only: no dvar, no
store, no profile write, no `logprint`, no `PrintLine` (that call is reported to
crash the port, see [../panel/README.md](../panel/README.md)).

| Artifact | sha256 |
| --- | --- |
| source `tools/probe/panel-scale/zzz_sq_scale.gsc` (283 lines) | `c23abc658772998fccac2de50386bddd06b5387974f33a33e42b5f59d953439f` |
| compiled bytecode as shipped in `mod.iwd` (7 658 bytes) | `c183504dac070ae3d1918573b9d1b5fe57fc4ba918cdb74c4114af81cd84fe9d` |
| listing as it sits in `research/panel.md` §C.5.2 | same as the source, `c23abc65…` |

Both values are the ones §5.2 of the document already recorded, reproduced here
through the project pipeline (`tools/build_mod.sh --compile-gsc`, gsc-tool
1.6.2.364) rather than a bare `gsc-tool` run in a scratch directory. The build is
deterministic: two consecutive builds produce the bytecode hash above.

## The six pages

The sequence loops forever; every page carries `P<n> <name> <countdown>` at
`y = −230` so a screenshot identifies itself without a log line.

| Page | ~10 s | What it answers |
| --- | --- | --- |
| `P1 SIZE` | 12 rows, two columns, tokens `S0.01 … S6.00`, identical witness string | where the sub-1.0 boundary is, and whether any sub-1 value differs from another (`§1.4` H1/H2/H3) |
| `P2 FONT` | `default`/`small`/`big` at 1.0, `small`+0.9, one element created early vs recreated mid-page at the same 1.0, three `alignx` values on two-line labels | the font lever (the only proven sub-1.0 alternative) and H3 (same value, two lifetimes) |
| `P3 ANCHOR` | 5 corner markers (`left/top`, `right/top`, `left/bottom`, `right/bottom`, `center/middle`) + 5 x-ticks at −300/−150/0/150/300 | anchor semantics, the ±320 × ±240 field, no safe-area inset |
| `P4 DESTROY` | `GEN1` → `destroy()` → `GEN2` → empty text → `GEN4` on the same anchor | whether `destroy()` removes the element, whether empty text keeps glyphs |
| `P5 WIDTH` | `gettextwidth` per scale written *into* the label of the row, witness drawn next to it | whether the engine's metric follows `fontscale` when the glyphs do not |
| `P6 POOL` | 40 labelled elements in one category | whether the 31-per-category client cap actually drops elements on the port |

`step()` is 70 units against the 52-unit cap measured in §1.2, so P1's rows
cannot touch each other even when a sub-1.0 value is discarded, and P1's tokens
are left-aligned so an overflowing line still shows which scale it *is*.

## Build, and what ships

```sh
tools/build_mod.sh --source tools/probe/panel-scale --output build/probe-panel-scale --compile-gsc
unzip -l build/probe-panel-scale/mod.iwd
unzip -p build/probe-panel-scale/mod.iwd scripts/zm/zzz_sq_scale.gsc > build/probe-panel-scale/zzz_sq_scale.gsc
sha256sum build/probe-panel-scale/zzz_sq_scale.gsc
```

Observed 2026-11-14 (gsc-tool 1.6.2.364, OpenAssetTools Linker from
`~/.local/share/t6-savequit/tools/oat`):

```
Finished with 0 warnings, 0 errors
GSC Tool 1.6.2.364 created by xensik
parsed t6/zzz_sq_scale.gsc
```

The IWD holds exactly one member, the compiled script; `file` calls it `data`,
not text — the probe ships as bytecode because the port loads nothing else:

```
Archive:  build/probe-panel-scale/mod.iwd
  Length      Date    Time    Name
---------  ---------- -----   ----
     7658  1980-01-01 00:00   scripts/zm/zzz_sq_scale.gsc
---------                     -------
     7658                     1 file
c183504dac070ae3d1918573b9d1b5fe57fc4ba918cdb74c4114af81cd84fe9d  zzz_sq_scale.gsc
```

Build artifacts, same run (they change with the toolchain, the two hashes above
do not):

| Artifact | sha256 |
| --- | --- |
| `build/probe-panel-scale/mod.ff` | `c7261de15b6faa3cc40ccc00f3b335736070c7ee9e711e809d80509b423ee69d` |
| `build/probe-panel-scale/mod.iwd` | `75aab008b0c58be8292ad68ab855b4cdf632e9ad07f681007e107c09ab190bab` |
| `build/probe-panel-scale/mod.json` | `be62fe81f4c7617fdf90142725bd6793e05841c3aa4cc94a66462a134bed5a64` |

`build/probe-panel-scale/zzz_sq_scale.gsc` (the extracted member) is what the
`adb push` below sends. It decompiles back to the six pages, which is the
offline check that the shipped bytes still carry the probe:

```sh
cd "$(mktemp -d)" && cp /path/to/build/probe-panel-scale/zzz_sq_scale.gsc .
gsc-tool -m decomp -g t6 -s pc zzz_sq_scale.gsc     # → decompiled/t6/zzz_sq_scale.gsc
grep -E 'P[1-6] [A-Z]+' decompiled/t6/zzz_sq_scale.gsc
```

That grep must list `P1 SIZE`, `P2 FONT`, `P3 ANCHOR`, `P4 DESTROY`, `P5 WIDTH`
and `P6 POOL`, and the decompiled file must define `main`, `init`, `sq_scale`,
`page_size`, `page_font`, `page_anchor`, `page_destroy`, `page_width` and
`page_pool`.

## The document and this file must stay identical

The source is not a copy made by hand: it is the code fence of §5.2. Re-check
that after any edit to either side — the two hashes in the first table must
match:

```sh
awk '/^```c$/{f=1;next} /^```$/{f=0} f' research/panel.md (part C) | sha256sum
sha256sum tools/probe/panel-scale/zzz_sq_scale.gsc
```

## Deploy, capture, cleanup — Android

Requires the phone (it is the acceptance target; the PC run below is the cheap
reference). Nothing here was executed by the task that created this directory:
no device was attached, no game was launched.

```sh
# 0. the frame set and the surface size land here
mkdir -p artifacts/panel-text-scale

# 1. compile the loose script (same pipeline as tools/probe/input)
tools/build_mod.sh --source tools/probe/panel-scale --output build/probe-panel-scale --compile-gsc
unzip -p build/probe-panel-scale/mod.iwd scripts/zm/zzz_sq_scale.gsc > build/probe-panel-scale/zzz_sq_scale.gsc
sha256sum build/probe-panel-scale/zzz_sq_scale.gsc

# 2. deploy next to the stock scripts, nothing else touched
adb get-state
adb push build/probe-panel-scale/zzz_sq_scale.gsc /sdcard/Emu/pluto_t6_full_game/scripts/zm/zzz_sq_scale.gsc
adb shell "ls -l /sdcard/Emu/pluto_t6_full_game/scripts/zm/"

# 3. surface geometry, to convert every measurement later
adb shell wm size > artifacts/panel-text-scale/wm-size.txt

# 4. launch, then Zombies > Solo > Green Run > Town > Survival > Start Match
adb shell am start -n com.t6requiem.bo2arm/org.wiiucoop.bo2android.MenuActivity
# navigation coordinates (2448x1848), from research/resume.md (part G)
# "Reproduction and safety":
#   Zombies (1810,850)  Solo Play (960,770)  Green Run (1224,850)
#   Town (1290,690)     Survival heading (1660,575)  Start Match (260,250)

# 5. capture one full cycle: 6 pages x 10 s = 60 s, one shot every 2 s
for i in $(seq 1 35); do
  adb shell screencap -p /sdcard/sq_scale_$i.png
  adb pull /sdcard/sq_scale_$i.png artifacts/panel-text-scale/ > /dev/null
  sleep 2
done

# 6. cleanup: remove the loose script, nothing else
adb shell "rm /sdcard/Emu/pluto_t6_full_game/scripts/zm/zzz_sq_scale.gsc"
```

Notes the procedure relies on:

- The port scans loose `scripts/zm/*.gsc` before the loaded zones and runs what
  it finds (`research/t6requiem-port.md` §F.2, `scrcustom_load 0x90a2e4`), which is
  how every `zzz_sq_*` probe has run so far. One file, one canonical path, no
  collision with a stock script.
- Step 5's 35-frame burst is ≥ 70 s wall time (2 s sleep plus capture) against a
  60 s cycle, so the loop's seam is covered with margin and a missed page is
  retaken on the next cycle — the probe never ends by itself.
- `adb exec-out screencap -p` returned undecodable PNG bytes on the round-gate
  connection; shell file + `adb pull` worked there, hence step 5.
- The probe logs nothing. The six status lines are the only run identity, so a
  frame without a `P<n> …` header is not attributable to a page.

## What to read on each capture

Read the token at the left of each row (always visible), the cap height in device
px, and `units = px / (H_device/480)` with `H_device` from `wm size`.

| Page | Reading | Verdict |
| --- | --- | --- |
| P1 left | heights of `S0.01 … S0.99` vs `S1.00` | all equal to each other and ~6.6–6.9× `S1.00` → sub-1.0 discarded (reproduces §1.2, H1 or H2). Strictly proportional → the port honours sub-1.0 and the giant rows come from element identity, not the value (H3). Tiny/invisible → sub-1.0 truncates to 0. |
| P1 right | `S1.01 … S6.00` | linear in `fontscale` → confirms the ≥ 1.0 half of the rule; a plateau above some value gives the engine's clamp. |
| P2 | `Fdefault` / `Fsmall` / `Fbig` at 1.0 | different heights per font → `font` is a usable smaller-size lever; `Fsmall0.9` shows whether font + sub-1 combine. `M1.0 LATE` equal to `Fdefault` → lifetimes are not the cause (H3 out). |
| P2 alignx | the three two-line labels | per-line alignment differs → `alignx` works per line; identical → it aligns the block only, so a right-aligned column is not achievable this way. |
| P3 | corner marker pixels and ticks | corners land inside their quadrants at 20-unit insets, ticks on `W/2 + x·W/640` → anchors and the 640-wide field confirmed on device, no safe-area inset. Any corner outside its quadrant names the failing `horzalign`/`vertalign` value. |
| P4 | `GEN1 ALIVE` after S2 | gone → `destroy()` is honoured server and client. Still visible → `destroy()` does not reach the client (the §3.4 hypothesis, and the residue's cause). Reappears when `GEN4` is created → the freed slot's client copy is stale. `GEN2` still visible after S4 (empty text) → empty text keeps glyphs, and the mod's alpha-to-0 rule is required. |
| P5 | `W=` next to the drawn witness | `W` scales with 0.50/1.00/2.00 while the glyphs do not → the metric reads `fontscale` but the draw does not: the defect is in the draw path, not the field (H2). `W` also constant for 0.50 → the field never holds our value (H1). |
| P6 | how many of `E0…E39` are on screen | 31 → the client cap is real and the panel's 12 elements must stay clear of stock's occupancy; 40 → no cap on the port. |

What the run buys, once it happens: §1.4, §2.4 and §3.5 of the document are
decided, and the frames become the first accepted rendering evidence of this
feature. Until then the panel's glyph advance stays a declared bound and the
compact three-weapon inventory variant stays closed.

## Same probe on PC first (reference, cheap)

```sh
tools/build_mod.sh --source tools/probe/panel-scale --output build/probe-panel-scale --compile-gsc
tools/deploy_mod.sh --build build/probe-panel-scale --destination "$T6_MODS_DIR/panel-scale" \
  --write --allow-storage-write
```

Enable `panel-scale` on a solo map and screenshot the same six pages. PC is
where the mapping *should* be proportional all the way down; ten minutes there
removes the "is this port-specific" doubt before the phone run.

## Boundaries

- Nothing in this directory has been run: not on PC, not on a phone. The build
  and the round-trip through `gsc-tool -m decomp` are what was verified offline.
- No page has an exit condition and the script never removes itself; the run
  ends with the app stopped and the loose file deleted (step 6).
- The probe writes no dvar and touches no save slot, so it needs no disposable
  profile — unlike [../panel/README.md](../panel/README.md), which seeds saves.
  Keep the game closed while pushing so the port does not half-load a file.
- `units = px / (H_device/480)` assumes the stretch-to-fill mapping measured in
  §2.1 on a 4:3 panel; another aspect ratio is unmeasured territory (the
  document's `Unverified` section).
