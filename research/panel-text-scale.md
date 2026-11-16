# Panel text scale, anchors and residue: what the port's HUD renderer does

2026-11-02, task `5845c5ea`. Owner of this file: this task. It answers the three
questions the panel rework needs after the two rejected device captures, and it
owns the single probe that settles what static evidence cannot.

This is research only. No game was launched, the phone was not touched, nothing
was deployed, `mod/` and `notes/HANDOFF.md` are untouched.

It does **not** restate [hud-provider.md](hud-provider.md) (provider wiring),
[saved-games-panel.md](saved-games-panel.md) (model and HUD contract) or
[panel-hud-static-audit.md](panel-hud-static-audit.md) (element budget, pool
ceilings, stock citations). It corrects two of their layout assumptions and one
number in `research/evidence/panel-layout/README.md` (see §1.2 and §2.3).

## 0. Artifacts, method, and one missing artifact

| Id | Artifact | Identity |
| --- | --- | --- |
| A | `research/evidence/panel-layout/android-2327-rejected.jpg` | 900x679 frame, downscale of a 2448x1848 surface, build `49cc2a5` |
| B | `research/evidence/panel-layout/android-2340-rejected-after-fix.jpg` | same surface, build `288c592` |
| C | `mod/_savequit_hud.gsc`, `mod/_savequit_panel.gsc`, `mod/_savequit_provider.gsc` | as of `7466a93` |
| D | `…/Plutonium/games/t6zm.exe` (PC, PE32 i386, stripped, sha256 `2aff340f…`) | present on disk, read-only |
| E | `research/evidence/guest-panel-engine.asm`, `guest-reader-audit.asm`, `guest-focused.asm`, `guest-builtins.json`, `guest-server-builtins.tsv` | port disassembly captured 2026-10-30 from `t6zm_guest.elf`, sha256 `6addeabea61ded13dc3b33a82197f287d29288e0a39549886530a50876925c71` |

**The guest ELF is no longer on disk.** `/tmp/opencode` is empty (the extraction
directory is marked disposable in `research/RECON.md` §1.2), there is no
`t6zm_guest.elf` anywhere on the host and no local copy of
`T6Requiem-2.1.0-beta.apk` (sha256 `5f49507c…`, RECON §1.2):

```
$ find / -xdev -name 't6zm_guest.elf'      # nothing
$ find ~ -iname 'T6Requiem*.apk'           # nothing
```

Consequence: port-side claims below that come from E are cited to the archived
addresses; the three questions E cannot answer (`HECmd_Destroy`'s body at
`0x7abc9c`, the field setter for `fontscale`, the client-side text draw) are
named in §1.5 and §3.5 and are what the probe measures. Re-extraction is one
unzip and is part of the next experiment list, not a blocker for the probe.

Method for measurements: A and B are the only accepted rendering proof we have,
and they stay what they are — **rejected frames**. Nothing below is new
rendering evidence. Every number is a re-read of those two artifacts, used only
to bound hypotheses, at 2448/900 = 2.72 device px per image px; 1 HUD unit is
`679/480 = 1.4146` image px vertically (§2 shows x uses a different, measured
factor).

## 1. Text size — the port discards every `fontscale` below 1.0

### 1.1 What the panel asks for (source)

| Element | Created in | `fontscale` | x, y | Build |
| --- | --- | --- | --- | --- |
| choice title | `build` | 1.8 | 0, −150 | both |
| `ACTIONS` / `LOADOUT` | `build` / `show_inventory` | 1.0 | ∓105 (∓145) , −110 | both |
| choice message (3 lines) | `build` | 1.1 | 0, 188 | both |
| choice rows (2 lines each) | `sync_rows`, on every `draw` | 0.8 → **0.35** | −145 → −105, −70/−5/+60 | A → B |
| inventory rows | `show_inventory` | 0.8 → **0.35** | +145 → +105, −70…−10 | A → B |
| perk text labels | `show_inventory` | 0.8 → 0.35 | grid, y 30… | A → B |

Correction to the evidence README: the candidate change in `288c592` was **0.8 →
0.35** for choice rows, inventory rows and perk text (plus `choice_x` −145 → −105
and `inv_x` +145 → +105), not "1.1 → 0.35". `git show 288c592 -- mod/_savequit_hud.gsc`
carries both sides. The conclusion the README drew is unchanged and now stronger:
0.8 and 0.35 render the same size, so the value is not read at all.

### 1.2 OBSERVED — measured size of every population on screen

Cap height of the capital letters, image px, `÷1.4146` for HUD units:

| Element | `fontscale` | cap px | units | units ÷ `fontscale` |
| --- | --- | --- | --- | --- |
| title (1.8) | 1.8 | 19 | 13.4 | 7.5 |
| `ACTIONS` (1.0) | 1.0 | 11 | 7.8 | 7.8 |
| `LOADOUT` (1.0) | 1.0 | 11 | 7.8 | 7.8 |
| message line (1.1) | 1.1 | 12 | 8.5 | 7.7 |
| choice row A | **0.8** | 76 | 53.7 | 67 |
| choice row B | **0.35** | 73 | 51.6 | 147 |
| inventory row A / B | 0.8 / 0.35 | not isolated — white text of both columns shares the band | — | — |

Two facts follow, and they are the whole of §1:

1. **At or above 1.0 the size is linear and exact**: 19/11 = 1.73 against a
   declared 1.8, 12/11 = 1.09 against 1.1, i.e. `cap ≈ 7.8 × fontscale` units
   (±4 %, which is one pixel of band detection on a 679 px frame). `fontscale`
   *is* the lever — for those elements.
2. **Below 1.0 the value is discarded.** 0.8 and 0.35 — a factor 2.3 apart —
   render within 4 % of each other, at **6.6–6.9 × the 1.0 size**. No element
   with a sub-1 value is smaller than any element at 1.0; the smallest declared
   value produces the largest text on screen. That is the "a smaller value
   renders bigger" symptom, and it is not monotonic at all: every sub-1 value
   lands on the same large size.

`e.font = "default"` is set identically in `make()` for both populations
(C:383-398), so the split is not a font-name difference in the source.

Line step scales with the size, so it is not a second defect. The clean
measurement is the choice row: its two cap bands are 115–116 px apart at a
73–76 px cap, i.e. **step ≈ 1.53 × cap**. The footer's three lines are only
12 px tall and overlap, so band detection there is ambiguous (apparent spacing
15–22 px); it is not the basis of any claim below.

### 1.3 OBSERVED — the element fields both builds share (layout parity)

Port (E, `HudElem_Alloc 0xa2aaec`, `guest-panel-engine.asm:179-678`):

* stride `0x88` (`a2ad20..a2ad28`), pool `g_hudelems 0x281f1d0`, size `0x250e0`
  → **1116 slots**, address taken from GOT slot `0x1905e54`;
* active/type byte `+0x70` set to 1 (`a2b014..a2b018`), `+0x71..+0x73` cleared;
* **`fontScale` is the float at `+0xC`**, initialised from a static default
  (`a2b0b0..a2b0b4`, `ldr s31,[sp,#0x14]` / `str s31,[x0,#0xc]`, default loaded
  at `a2ab00` from GOT slot `0x1904840`);
* **font index is the halfword at `+0x64`**, zeroed on allocation
  (`a2ad58..a2ad64`, `strh wzr,[x0,#0x4]` with `x0 = base+0x60`);
* word `+0x84` set to 1 on allocation (`a2b0d0..a2b0e4`); the category word the
  client copy filters on is `+0x80`, written by `GScr_NewClientHudElem`
  (panel-hud-static-audit.md §2), and the owner `+0x7c` is written there too.

PC (D): same pool geometry and stride — `0x2196d40`, `imul …,0x88`, type byte
`+0x70` (`0x82d778`, `0x4e3fcf`). `gettextwidth 0x4e3fb0` reads **font index
`int16 [elem+0x64]`** (`0x4e3fff`) and **`fontScale float [elem+0xc]`**
(`0x4e4034`) before measuring, so the two offsets are confirmed from a *named*
GSC method on the reference build as well.

The GSC surface is identical on both: the 29-row hud method table is
name-for-name the same (`pc-builtins.tsv` rows 782-810 `hud_methods` at
`0xc6a0e8`; guest `methods__00acc670` at `0xacc670`), with the same builtin ids:
`settext 0x6df`, `setshader 0x6b6`, `destroy 0x119`, `gettextwidth 0x2e5`,
`changefontscaleovertime 0x9d`, `scaleovertime 0x583`. The port's
`HudElem_GetMethod 0xa2b58c` walks that table with stride `0x18` and a bound of
`0x2b7` (= 29 rows), matching the PC table size `0x2b8`.

Two consequences worth writing down for the rework:

* **There is no `setScale` / `setPoint` in T6.** They are BO3-era API. The only
  size levers in this engine are the `fontscale` field, the `font` field
  (`"default"`, `"small"`, `"big"` — stock uses all three,
  `_zm_equipment.gsc:450`, `_zm_laststand.gsc:1251`), `settext`, and the two
  animated methods (`scaleovertime` = shader scale, `changefontscaleovertime` =
  text scale, which takes **one** argument: the duration, PC `0x82e140`
  validating it as `0 < t <= 60` against `"scale time %g <= 0"` at `0xc37b70`
  and `"scale time %g > 60"` at `0xbf5d5c`).
* **The port's HUD helpers sit in one contiguous block**, `0xa2a584`
  (`GScr_NewClientHudElem`), `0xa2a908` (`gettextwidth`), `0xa2aaec`
  (`HudElem_Alloc`), `0xa2b2a0` (`HudElem_ClientDisconnect`), `0xa2b3e0`
  (`HudElem_DestroyAll`), `0xa2b7b4` (`HudElem_UpdateClient`), while the PC
  equivalents are spread over `0x4e3fb0`, `0x6186a0` and `0x82d7xx–0x82e7xx`.
  A port-specific HUD layer is where a sub-1.0 branch can diverge, and stock GSC
  never exercises it: the recovered stock tree uses `fontscale` 1.0…3.2 plus a
  single `0.01` at `gametypes_zm/_hud.gsc:81`, where `0.01` is the stock idiom
  for "shrink to invisible", not for small text.

### 1.4 INFERRED — three candidates for the sub-1.0 path

Ranked by how much of the observation they explain without extra assumptions.
None is established; each has a discriminator inside the probe (§5 P1/P5).

* **H1 — the sub-1 value never reaches `+0xC`.** If the field write for
  `fontscale` is rejected/rounded for values < 1, the element keeps whatever
  `+0xC` held. The port default is a static float (E `a2ab00`), and the observed
  size is a *constant* (~52 units cap both builds), which fits "the element is
  drawn from a default/other value, not from ours". A halfword or fixed-point
  store of `fontscale` would also produce this. Discriminator: P5's
  `gettextwidth` ladder — if the engine's own width for a sub-1 element equals
  that of a 1.0 element, the stored field is not ours; if it scales, the field
  is fine and the draw ignores it.
* **H2 — the renderer clamps/reclassifies below a threshold.** A separate draw
  branch for "small text" that does not read `+0xC` and uses a fixed large
  font. Discriminator: P1's ladder shows where the discontinuity is (0.99 vs
  1.00) and whether *any* sub-1 value differs from another.
* **H3 — the split is not the value but the element's lifetime.** The rows are
  the only elements the renderer destroys and recreates on every `draw`
  (`sync_rows`, C:345-366); the fixed elements are created once in `build`.
  If the client draws an element created after the last client-side copy from
  stale slot data, both the constant size and the residue in §3 come from one
  cause. Discriminator: P2's font page creates its rows at page start with a
  **1.0** fontscale *and* recreates one row mid-page at 1.0 — same value, two
  lifetimes; if they differ, H3 is the mechanism.

### 1.5 INCONNU

* Whether `fontscale` is stored as a float at `+0xC` **on the port when written
  from GSC** (the offset is certain in the allocator and on PC; the port's field
  setter is not in the archive).
* Which of H1/H2/H3 holds; the port's client-side text draw is not in the
  archive at all.
* Whether `font = "small"` and `font = "big"` work on the port. They are the only
  sub-1.0 alternative if H1/H2 hold (P2).

### 1.6 PC comparison

On PC the same field, method table and pool layout exist, and stock relies on
`0.01` being *tiny* (`_hud.gsc:81`). So the divergence is port-specific: the
reference build honours sub-1 values, the port collapses them to one large size.
That is why "compare with PC" cannot fix this by reading: PC's behaviour is the
one the source assumes.

## 2. Anchors and geometry — correct, and not the cause

### 2.1 OBSERVED — the mapping, from known positions

Two builds place `ACTIONS`/`LOADOUT` at different x, so each frame is an
independent measurement of the horizontal factor:

| Frame | declared x | measured text centres | separation | px per unit |
| --- | --- | --- | --- | --- |
| A (`49cc2a5`) | ∓145 | 245.5 and 653.5 | 408.0 | **1.4069** |
| B (`288c592`) | ∓105 | 301.5 and 597.0 | 295.5 | **1.4071** |

`900/640 = 1.40625` matches to 0.06 %; `679/480 = 1.41458` is 0.5 % off and
excluded. Origin: `x = 0` puts the title's centre at 448.5–449.0 px against a
450 px half-width.

Vertical: title (y −150) at 127.0 px, `ACTIONS` (−110) at 184.0, message
(+188) at 606.0. `(606−127)/(188+150) = 1.417` against `679/480 = 1.41458`
(0.2 %, within band-detection error), origin 339.5 = the vertical centre.

So the port maps

```
px_x = W/2 + x · (W/640)        px_y = H/2 + y · (H/480)
```

— a **stretch-to-fill of the 640x480 space over the whole surface, origin at the
screen centre, no safe-area inset, no letterbox**. On the 2448x1848 panel this
is 3.825 px per unit horizontally and 3.850 vertically, i.e. a 0.65 %
anisotropy (glyphs 0.35 % taller than the design aspect). Nothing else.

### 2.2 OBSERVED — multi-line text hangs below the anchor

The message element is created at `y = 188` with `vertalign = "middle"` and
three lines; the **first** line's cap band is 599–613 px, centre 606, against a
predicted 605.4 for `y = 188` — the anchor sits on the first line, not on the
block's centre, and the remaining two lines fall below it (their bands overlap
at 12 px cap, so only the direction is claimed here). The choice row at `y = −70`
puts its first line centre at 241 px (predicted 239) and its second 116 px
lower. In both populations the **first line sits on the anchor and the block
extends downward**; `vertalign = "middle"` does not centre the block.

This contradicts the footer budget in `hud-provider.md` ("the footer's three
lines centred at 188 start at 163"), which assumed a centred block. It is not a
visible defect for the current footer (188 + 2 steps = 214 < 240), but any
rework that anchors a multi-line label near the bottom edge must budget for the
block below `y`, not around it.

### 2.3 INFERRED — the 4:3-versus-16:9 theory is retired

Because x is `W/640` and y is `H/480`, the visible field is **±320 × ±240 units**
by construction: on this panel that is measured (§2.1), and the same formula on
another aspect would keep ±320/±240 while stretching glyphs instead of widening
the field. A 4:3 panel therefore does not shrink the horizontal room, and a 16:9
panel would not widen it. The evidence README's "the geometry note assumed 16:9
but the panel is 4:3" does not explain anything on screen, and neither does the
mod's ±280 budget being computed for 16:9.

What *does* explain the two geometric symptoms is the size in §1:

* **left clipping**: a row centred at x = −105 with a 470-unit-wide line spans
  −340…+130, so 20 units fall off the left edge, and the label's beginning —
  the part that identifies the action — is what disappears;
* **column overlap**: the rows are centred at −105 and the inventory at +105,
  210 units apart, while a line at the observed size is ~470 units wide, so the
  two columns share ~260 units. At `fontscale = 1.0` the same strings are ~69
  units wide and the two columns are 210 apart: the layout arithmetic in C is
  sound, the size is what breaks it.

### 2.4 INCONNU

* `horzalign`/`vertalign` values other than `center`/`middle` on the port
  (`left`, `right`, `top`, `bottom`, `user_*`, `fullscreen`): stock uses all of
  them, the panel uses only centre and two `"left"` `alignx`; not observed on
  device. P3 measures the four corners.
* Safe-area behaviour on a notched device: this panel is a 4:3 tablet with no
  inset, so nothing is proven for other devices.

## 3. Destruction and residue — `destroy()` is the open end, not the GSC

### 3.1 OBSERVED — the script side is exhaustive

`release(player)` (C:440-460) discards the backdrop, title, heading, message,
every row cell, every prompt and every inventory element, then clears the
session fields; `sync_rows` discards the previous generation before recreating
choice rows (C:353-365); `discard_elem` sets alpha 0 then calls `destroy()`
(C:462-467). `tools/lib/panel_tests.py` asserts exact counts and full
destruction under the offline harness. There is no element the script creates
that `release` does not enumerate, so a residue cannot come from a forgotten
handle in the source as it stands.

### 3.2 OBSERVED — the engine's free path, and what the port archive is missing

PC `destroy` (`HECmd` `0x82d760`) calls the free helper `0x6186a0(elem)` and then
**clears the type byte**: `mov byte [elem+0x70],0` at `0x82d787`. The helper
computes the slot from the address (`(elem − 0x2196d40)/0x88`), calls
`0x664770(index, 1, <global 0x24b71cc>, 0)` — a generic send helper that funnels
into `0x48e050` / `0x4bc0d0`, called *before* the free and keyed on the slot
index, which is what a per-slot invalidate to the client looks like (not proven
to be one) — then `0x51f3e0(elem)` and `0x6b2670(0, index, 1)` to mark the slot
free.

Port: the same `+0x70` type byte is what `HudElem_Alloc` tests for a free slot
(`a2ab10..a2ab30`) and what the two bulk teardown paths clear —
`HudElem_DestroyAll 0xa2b3e0` (`Scr_NotifyId 0xa2b4d4`,
`Scr_FreeHudElemConstStrings 0xa2b4ec`, `Scr_FreeEntityNum 0xa2b51c`, type byte
cleared `a2b538`, `memset` of the pool `a2b57c`) and
`HudElem_ClientDisconnect 0xa2b2a0` (notify, free strings, free entity, clear
type). So a correctly destroyed element *is* reusable and disconnected clients
are cleaned by the engine even when `endon("disconnect")` skips `release`.

What the archive does **not** contain is `HECmd_Destroy`'s own body on the port
(`0x7abc9c`, from `guest-server-builtins.tsv` entry `0x3088d80`) — the handler
behind `e destroy()`. That single function decides §3: whether it replicates
PC's notify-then-free, or only clears a field.

### 3.3 OBSERVED — one frame cannot isolate "stale"

Both rejected frames show a *bounded* number of giant lines (a contiguous
205–485 px mass plus one line at 504–577 in B), which is what 3 choice rows × 2
lines **plus** 4 inventory rows at the size of §1 look like: they are concurrent,
not necessarily stale. The live observation recorded in the evidence README
("captions from earlier frames stay superimposed") cannot be confirmed or refuted
from a single frame, and at 6.6× size every generation lands on the same band,
so one extra generation is indistinguishable from a neighbour.

### 3.4 INFERRED

If the port's `destroy` skips the client notification that PC's helper performs,
the server slot frees and is reused while the client keeps drawing the stale
copy — which produces exactly the residue symptom, and would also explain why
the residue is confined to the elements that are destroyed and recreated in
`draw` (the rows), never to the fixed elements.

### 3.5 INCONNU

* The port's `HECmd_Destroy 0x7abc9c` body.
* The port's client copy/rebuild cadence for destroyed elements
  (`HudElem_UpdateClient 0xa2b7b4` rebuilds the per-client arrays and caps each
  category at 31 — panel-hud-static-audit.md §2 — but the archive does not show
  what the *draw* does with entries between updates).

## 4. What the rework may rely on today

1. **Size**: `fontscale` is honoured and linear at and above 1.0 (1.0, 1.1, 1.8
   measured). Every value below 1.0 is discarded and renders at one large
   constant. Until P1 explains the boundary, a sub-1.0 fontscale is not a
   size control on this port.
2. **Geometry**: anchors, the 640x480 space, `alignx`-by-centre, the origin and
   the fill mapping are correct as measured; clipping and column overlap are
   consequences of (1), not separate layout bugs. Do not re-tune x/y before the
   size is fixed — the correct x for a 69-unit line at 1.0 is the current one.
3. **Residue**: the script releases everything. Do not add more `discard_elem`
   calls; the open question is engine-side (`destroy` notify) and is P4.

Order for the rework: fix size first (and re-measure one frame), then re-check
anchoring on the fixed-size layout, then treat residue only if it survives a
correct size.

## 5. The single probe

One loose script, six pages (the last optional), one run on the phone, same file
on PC first. It answers §1.4's three candidates, §2.4's corners and §3.5's
destroy question, and it prints the engine's own width next to the drawn width so
a metric/renderer disagreement is visible without guessing.

### 5.1 Page map

| Page | 10 s | What it settles |
| --- | --- | --- |
| `P1 SIZE` | 12 rows, two columns, tokens `S0.01 … S6.00`, identical witness string | the sub-1.0 boundary and whether any sub-1 value differs from another |
| `P2 FONT` | `default`/`small`/`big` at 1.0, `small`+0.9, and one element created early vs recreated mid-page at the same 1.0 | the font lever (the only proven sub-1.0 alternative), and H3 (same value, two lifetimes) |
| `P3 ANCHOR` | 5 corner markers (`left/top`, `right/top`, `left/bottom`, `right/bottom`, `center/middle`) + 5 x-ticks at −300/−150/0/150/300 | anchor semantics, the ±320/±240 field, no safe-area inset |
| `P4 DESTROY` | `GEN1` → `destroy()` → `GEN2` → `settext("")` → `GEN4` on the same anchor | whether `destroy()` removes the element, and whether empty text keeps glyphs |
| `P5 WIDTH` | `gettextwidth` per scale written *into* the label of the same row, witness drawn next to it | whether the engine's metric follows fontscale when the glyphs do not (separates a field problem from a draw problem) |
| `P6 POOL` (optional) | 40 labelled elements in one category | whether the 31-per-category client cap actually drops elements on the port |

Every page carries `P<n> <name> <countdown>` at y = −230 so each screenshot
identifies itself, and the whole sequence loops: a missed shot is retaken by
waiting one cycle.

### 5.2 Listing — `zzz_sq_scale.gsc`

Loose script, no includes, no `PrintLine` (it crashes the port, per
`tools/probe/panel/README.md`). Everything is drawn.

The listing below ships verbatim at
`tools/probe/panel-scale/zzz_sq_scale.gsc` (materialised 2026-11-14, task
`t_fcd495cd`; the probe directory's `README.md` carries the build identity, the
page table and the operator protocol). The document and the file hash to the
same value, and the project pipeline reproduces both hashes below — this
supersedes the scratch-directory compile originally recorded here:

```
gsc-tool -m comp -g t6 -s pc -w . zzz_sq_scale.gsc
  → "compiled t6/zzz_sq_scale.gsc", exit 0, no warning
  source  sha256 c23abc658772998fccac2de50386bddd06b5387974f33a33e42b5f59d953439f
  bytecode sha256 c183504dac070ae3d1918573b9d1b5fe57fc4ba918cdb74c4114af81cd84fe9d
```

`tools/build_mod.sh --source tools/probe/panel-scale --output build/probe-panel-scale
--compile-gsc` builds with 0 warnings / 0 errors, ships one IWD member
(`scripts/zm/zzz_sq_scale.gsc`, 7 658 bytes, exactly the bytecode hash above),
and that bytecode decompiles back to the six pages. Invariant for any later edit
on either side — these two hashes must stay equal:

```sh
awk '/^```c$/{f=1;next} /^```$/{f=0} f' research/panel-text-scale.md | sha256sum
sha256sum tools/probe/panel-scale/zzz_sq_scale.gsc
```

That proves syntax, the builtin names it calls and the shipped bytes, not that
the port loads it or that any page draws.

```c
// HUD text scale / anchor / destroy probe. Spec: research/panel-text-scale.md.
// Not part of mod/. Deployed as a loose scripts/zm/ script, compiled bytecode.

main()
{
}

init()
{
    level thread sq_scale();
}

edge()    { return -310; }
top()     { return -210; }
step()    { return 70; }
witness() { return "|XXXXXXXXXX|"; }

sq_player()
{
    players = getplayers();
    if (!isdefined( players ) || !players.size) return undefined;
    return players[0];
}

sq_elem(player, x, y, scale, ha, va, ax, sort)
{
    e = newclienthudelem( player );
    e.foreground = 1;
    e.sort = sort;
    e.font = "default";
    e.horzalign = ha;
    e.vertalign = va;
    e.alignx = ax;
    e.aligny = "middle";
    e.x = x;
    e.y = y;
    e.fontscale = scale;
    e.alpha = 1;
    e.color = (1, 1, 1);
    e.hidewheninmenu = 0;
    return e;
}

sq_status(player, text)
{
    e = sq_elem(player, 0, -230, 1.0, "center", "middle", "center", 1004);
    e.color = (1, 0.82, 0.35);
    e settext( text );
    return e;
}

sq_drop(list)
{
    for (i = 0; i < list.size; i++)
    {
        if (isdefined( list[i] ))
        {
            list[i].alpha = 0;
            list[i] destroy();
        }
    }
}

sq_scale()
{
    wait 2.0;
    while (1)
    {
        page_size();
        page_font();
        page_anchor();
        page_destroy();
        page_width();
        page_pool();
    }
}

// P1 — the ladder. Left column sub-1, right column >= 1, 70-unit rows so a
// 52-unit cap never touches its neighbour. Left-aligned: even an overflowing
// line keeps its token on screen.
page_size()
{
    player = sq_player();
    if (!isdefined( player )) { wait 1.0; return; }
    s = sq_status(player, "P1 SIZE 10");
    els = [];
    els[els.size] = sq_row(player, edge(), top() + 0 * step(), 0.01, "S0.01 ");
    els[els.size] = sq_row(player, edge(), top() + 1 * step(), 0.30, "S0.30 ");
    els[els.size] = sq_row(player, edge(), top() + 2 * step(), 0.60, "S0.60 ");
    els[els.size] = sq_row(player, edge(), top() + 3 * step(), 0.90, "S0.90 ");
    els[els.size] = sq_row(player, edge(), top() + 4 * step(), 0.99, "S0.99 ");
    els[els.size] = sq_row(player, edge(), top() + 5 * step(), 1.00, "S1.00 ");
    els[els.size] = sq_row(player, -10, top() + 0 * step(), 1.01, "S1.01 ");
    els[els.size] = sq_row(player, -10, top() + 1 * step(), 1.20, "S1.20 ");
    els[els.size] = sq_row(player, -10, top() + 2 * step(), 1.80, "S1.80 ");
    els[els.size] = sq_row(player, -10, top() + 3 * step(), 2.00, "S2.00 ");
    els[els.size] = sq_row(player, -10, top() + 4 * step(), 3.00, "S3.00 ");
    els[els.size] = sq_row(player, -10, top() + 5 * step(), 6.00, "S6.00 ");
    wait 7.0;
    s settext( "P1 SIZE 3" );
    wait 3.0;
    sq_drop( els );
    sq_drop_one( s );
}

sq_row(player, x, y, scale, token)
{
    e = sq_elem(player, x, y, scale, "left", "top", "left", 1003);
    e settext( token + witness() );
    e.color = (1, 1, 1);
    return e;
}

sq_drop_one(e)
{
    if (!isdefined( e )) return;
    e.alpha = 0;
    e destroy();
}

// P2 — font lever, and one row recreated mid-page at the same fontscale.
page_font()
{
    player = sq_player();
    if (!isdefined( player )) { wait 1.0; return; }
    s = sq_status(player, "P2 FONT 10");
    els = [];
    e = sq_elem(player, edge(), -180, 1.0, "left", "top", "left", 1003);
    e.font = "default"; e settext( "Fdefault WITNESS " + witness() ); els[els.size] = e;
    e = sq_elem(player, edge(), -120, 1.0, "left", "top", "left", 1003);
    e.font = "small";   e settext( "Fsmall   WITNESS " + witness() ); els[els.size] = e;
    e = sq_elem(player, edge(), -60, 1.0, "left", "top", "left", 1003);
    e.font = "big";     e settext( "Fbig     WITNESS " + witness() ); els[els.size] = e;
    e = sq_elem(player, edge(), 0, 0.9, "left", "top", "left", 1003);
    e.font = "small";   e settext( "Fsmall0.9 WITNESS " + witness() ); els[els.size] = e;
    // three alignx values on one x, two-line text: reveals per-line alignment
    e = sq_elem(player, 0, 70, 1.0, "center", "top", "left", 1003);
    e settext( "ALLEFT\nXXXXXXXX" ); els[els.size] = e;
    e = sq_elem(player, 0, 120, 1.0, "center", "top", "center", 1003);
    e settext( "ALCENTER\nXXXXXXXX" ); els[els.size] = e;
    e = sq_elem(player, 0, 170, 1.0, "center", "top", "right", 1003);
    e settext( "ALRIGHT\nXXXXXXXX" ); els[els.size] = e;
    // lifetime control: same fontscale 1.0, created early vs recreated mid-page
    m = sq_elem(player, -10, -210, 1.0, "left", "top", "left", 1003);
    m settext( "M1.0 EARLY " + witness() );
    wait 4.0;
    s settext( "P2 FONT 6" );
    m.alpha = 0;
    m destroy();
    m = sq_elem(player, -10, -210, 1.0, "left", "top", "left", 1003);
    m.color = (1, 0.82, 0.35);
    m settext( "M1.0 LATE " + witness() ); els[els.size] = m;
    wait 3.0;
    s settext( "P2 FONT 3" );
    wait 3.0;
    sq_drop( els );
    sq_drop_one( s );
}

// P3 — four corners + centre, then five ticks at known x.
page_anchor()
{
    player = sq_player();
    if (!isdefined( player )) { wait 1.0; return; }
    s = sq_status(player, "P3 ANCHOR 10");
    els = [];
    els[els.size] = sq_marker(player, "left",   "top",    20, 20, 2.0, "TL");
    els[els.size] = sq_marker(player, "right",  "top",    20, 20, 2.0, "TR");
    els[els.size] = sq_marker(player, "left",   "bottom", 20, 20, 2.0, "BL");
    els[els.size] = sq_marker(player, "right",  "bottom", 20, 20, 2.0, "BR");
    els[els.size] = sq_marker(player, "center", "middle",  0,  0, 2.0, "C");
    els[els.size] = sq_tick(player, -300);
    els[els.size] = sq_tick(player, -150);
    els[els.size] = sq_tick(player,    0);
    els[els.size] = sq_tick(player,  150);
    els[els.size] = sq_tick(player,  300);
    wait 7.0;
    s settext( "P3 ANCHOR 3" );
    wait 3.0;
    sq_drop( els );
    sq_drop_one( s );
}

sq_marker(player, ha, va, x, y, scale, text)
{
    e = sq_elem(player, x, y, scale, ha, va, "center", 1003);
    if (ha == "left")  e.alignx = "left";
    if (ha == "right") e.alignx = "right";
    e settext( text );
    e.color = (1, 0.82, 0.35);
    return e;
}

sq_tick(player, x)
{
    e = sq_elem(player, x, 200, 1.0, "center", "middle", "center", 1003);
    if (x < 0) e settext( "T" + x );
    else e settext( "T+" + x );
    return e;
}

// P4 — destroy, recreate on the same anchor, empty text, reuse.
page_destroy()
{
    player = sq_player();
    if (!isdefined( player )) { wait 1.0; return; }
    s = sq_status(player, "P4 DESTROY S1");
    a = sq_elem(player, 0, 120, 1.5, "center", "middle", "center", 1003);
    a settext( "GEN1 ALIVE" );
    wait 2.0;
    s settext( "P4 DESTROY S2" );
    a.alpha = 0;
    a destroy();
    b = sq_elem(player, 0, 120, 1.5, "center", "middle", "center", 1003);
    b.color = (1, 0.82, 0.35);
    b settext( "GEN2 AFTER DESTROY" );
    wait 2.0;
    s settext( "P4 DESTROY S3" );
    c = sq_elem(player, 0, 165, 1.5, "center", "middle", "center", 1003);
    c settext( "GEN3 THIRD" );
    wait 2.0;
    s settext( "P4 DESTROY S4" );
    b settext( "" );              // empty text must leave nothing painted
    wait 2.0;
    s settext( "P4 DESTROY S5" );
    d = sq_elem(player, 0, 120, 1.5, "center", "middle", "center", 1003);
    d.color = (1, 0.3, 0.3);
    d settext( "GEN4 REUSE" );
    wait 2.0;
    sq_drop_one( a );
    sq_drop_one( b );
    sq_drop_one( c );
    sq_drop_one( d );
    sq_drop_one( s );
}

// P5 — the engine's own metric next to the drawn glyphs.
page_width()
{
    player = sq_player();
    if (!isdefined( player )) { wait 1.0; return; }
    s = sq_status(player, "P5 WIDTH 10");
    els = [];
    els[els.size] = sq_width_row(player, top() + 0 * step(), 0.50, "W0.50 ");
    els[els.size] = sq_width_row(player, top() + 1 * step(), 1.00, "W1.00 ");
    els[els.size] = sq_width_row(player, top() + 2 * step(), 2.00, "W2.00 ");
    wait 7.0;
    s settext( "P5 WIDTH 3" );
    wait 3.0;
    sq_drop( els );
    sq_drop_one( s );
}

sq_width_row(player, y, scale, token)
{
    e = sq_elem(player, edge(), y, scale, "left", "top", "left", 1003);
    e settext( token + witness() );
    w = e gettextwidth();
    e settext( token + "W=" + w + " " + witness() );
    return e;
}

// P6 — 40 elements in one category: does the client cap drop any?
page_pool()
{
    player = sq_player();
    if (!isdefined( player )) { wait 1.0; return; }
    s = sq_status(player, "P6 POOL 10");
    els = [];
    for (i = 0; i < 40; i++)
    {
        x = -300 + (i % 10) * 66;
        y = -180 + int( i / 10 ) * 60;
        e = sq_elem(player, x, y, 1.0, "center", "middle", "center", 1003);
        e settext( "E" + i );
        els[els.size] = e;
    }
    wait 7.0;
    s settext( "P6 POOL 3" );
    wait 3.0;
    sq_drop( els );
    sq_drop_one( s );
}
```

Notes on the listing: `x = -300 + (i % 10) * 66` keeps 40 labels inside ±320;
`step()` 70 > the 52-unit cap measured in §1.2, so P1's rows cannot touch even if
a value is discarded; P1's tokens are left-aligned so an overflowing line still
shows which scale it *is*, which is what the rejected frames could not do.

### 5.3 Deploy and capture — Android

The listing ships at `tools/probe/panel-scale/zzz_sq_scale.gsc`, with its build
identity and this protocol repeated in `tools/probe/panel-scale/README.md`. One
file is enough: `tools/build_mod.sh` compiles every top-level `*.gsc` of
`--source`, and the `tools/probe/android-cap/` probe is a one-file precedent.
Not run on a device yet — the run below needs the operator.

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
# navigation coordinates (2448x1848), from research/round-gate-android.md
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

No dvar, no store, no mod swap, no profile write: the probe only draws. The
35-frame burst covers the 60 s cycle with overlap, so a page is never missed.

### 5.4 Same probe on PC first (reference, cheap)

```sh
tools/build_mod.sh --source tools/probe/panel-scale --output build/probe-panel-scale --compile-gsc
tools/deploy_mod.sh --build build/probe-panel-scale --destination "$T6_MODS_DIR/panel-scale" \
  --write --allow-storage-write
```

Launch a solo map with `panel-scale` enabled and screenshot the same six pages
(any desktop capture). PC is where the mapping *should* be proportional all the
way down; it costs ten minutes and removes the "is this port-specific" doubt
before the phone run.

### 5.5 What to read on each capture, and the verdict

Read the token at the left of each row (always visible), the cap height in
device px, and `units = px / (H_device/480)` with `H_device` from `wm size`.

| Page | Reading | Verdict |
| --- | --- | --- |
| P1 left | heights of `S0.01 … S0.99` vs `S1.00` | all equal to each other and ~6.6–6.9× `S1.00` → sub-1.0 discarded (reproduces §1.2, H1 or H2). Strictly proportional → the port honours sub-1.0 and the giant rows come from element identity, not the value (H3). Tiny/invisible → sub-1.0 truncates to 0. |
| P1 right | `S1.01 … S6.00` | linear in `fontscale` → confirms the ≥ 1.0 half of the rule; a plateau above some value gives the engine's clamp. |
| P2 | `Fdefault` / `Fsmall` / `Fbig` at 1.0 | different heights per font → `font` is a usable smaller-size lever; `Fsmall0.9` shows whether font + sub-1 combine. `M1.0 LATE` equal to `Fdefault` → lifetimes are not the cause (H3 out). |
| P2 alignx | the three two-line labels | per-line alignment differs → `alignx` works per line; identical → it aligns the block only, so a right-aligned column is not achievable this way. |
| P3 | corner marker pixels and ticks | corners land inside their quadrants at 20-unit insets, ticks on `W/2 + x·W/640` → anchors and the 640-wide field confirmed on device, no safe-area inset. Any corner outside its quadrant names the failing `horzalign`/`vertalign` value. |
| P4 | `GEN1 ALIVE` after S2 | gone → `destroy()` is honoured server and client. Still visible → `destroy()` does not reach the client (the §3.4 hypothesis, and the residue's cause). Reappears when `GEN4` is created → the freed slot's client copy is stale. `GEN2` still visible after S4 (`settext("")`) → empty text keeps glyphs, and the mod's alpha-to-0 rule is required. |
| P5 | `W=` next to the drawn witness | `W` scales with 0.50/1.00/2.00 while the glyphs do not → the metric reads `fontscale` but the draw does not: the defect is in the draw path, not the field (H2). `W` also constant for 0.50 → the field never holds our value (H1). |
| P6 | how many of `E0…E39` are on screen | 31 → the client cap is real and the panel's 12 elements must stay clear of stock's occupancy; 40 → no cap on the port. |

One run, six pages, and §1.4/§2.4/§3.5 are decided. The run also produces the
first accepted rendering evidence this feature needs: the frames become the
reference for the rework, and they replace nothing that exists today.

## Unverified

* Whether the port's `destroy()` notifies the client (§3.2/§3.4) — P4.
* The port body of the `fontscale` field setter and of the client text draw —
  needs the guest ELF, which is gone; re-extraction is one command:
  `unzip -p T6Requiem-2.1.0-beta.apk assets/guest/t6zm_guest.elf > /tmp/opencode/t6/t6zm_guest.elf`
  then verify `sha256sum` = `6addeabe…`, then
  `llvm-objdump -d --start-address=0x7abc90 --stop-address=0x7abe00` for
  `HECmd_Destroy`, and `--start-address=0xa2a8f0 --stop-address=0xa2aa40` for
  the port's `gettextwidth`.
* Whether the port honours `font = "small"` / `"big"` — P2.
* The 31-per-category client cap as observed at runtime — P6.
* Multi-line vertical layout on PC (first line on the anchor vs block centred):
  measured on the port (§2.2), not reproduced on PC.
* Anything on a device whose aspect is not 4:3; nothing here was measured off
  the 2448x1848 panel.

Next three experiments, in order: (1) PC run of the probe, same six pages, to
have the reference column; (2) the Android run above, six pages, frames kept
under `artifacts/panel-text-scale/`; (3) if P4 shows `GEN1` surviving, re-extract
the guest ELF and read `HECmd_Destroy` at `0x7abc9c` before touching `mod/`. Both
runs are executable as written: the probe ships compiled, and its two hashes and
the page table are in `tools/probe/panel-scale/README.md`.
