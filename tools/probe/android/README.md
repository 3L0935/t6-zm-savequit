> **Superseded (2026-11-14, card `t_b26aceda`).** The route this probe tests —
> `cmdexec` → `seta` → `writeconfig` — is not the port's route: `cmdexec`
> applied once per run at best, dropped the second pair and rejected `;`
> batches, and `writeconfig` does not exist there (`research/t6requiem-port.md` (part F)
> §"Persistence on the port"). Use `tools/probe/android-persist/` instead: it
> tests the route the port and the production mod actually use (`setdvar` on a
> pre-declared archived key, flushed by the engine) and turns the two launches
> into a `PASS`/`FAIL` verdict. This folder is kept for the PC restart run and
> for the history it records.

# Android multi-probe — one install, two launches

Answers every open persistence question on the port in a single session pair.
The phase is chosen at runtime by `t6sq_runs`, so the mod is installed **once**
and never swapped.

## Install

The port runs **one mod at a time**, so the probe cannot be active together with
the DLC5 package. Two equivalent ways to install it:

- **Stock map, no DLC5 needed** (simplest): copy `build/probe-android/` to
  `<BO2 root>/mods/probe` (`mod.ff`, `mod.iwd`, `mod.json`) and enable `probe`.
- **Any map, including the ported DLC5 ones**: unzip the compiled script out of
  `build/probe-android/mod.iwd` (`scripts/zm/zzz_sq_multi.gsc`, already bytecode)
  into `<BO2 root>/scripts/zm/`. Loose scripts coexist with a mod, which is how
  the mobile DLC5 itself ships its fixes. No enable/disable step.

Either way that is the only file operation. Everything below is launching maps.

## Launch 1 — writer

Start one solo map, stay ~15 s, then **close the app completely** (swipe it out
of the recents, do not just return to the menu).

What it does: sets a run counter and a nonce, then three dvars in a single
command separated by `;`, then a 500-character and a 980-character value, each
followed by a flush.

## Launch 2 — reader

Relaunch the app, start one solo map, stay ~15 s, close the app.

It reads `t6sq_nonce` and writes the answer back, plus two flags.

## Reading the result

Either the HUD line `T6SQ R: …` shown in game, or the mod's config file
(`players/mods/probe/…` on the port's equivalent of the PC layout), which is
authoritative. Look for:

| Key | Meaning |
|---|---|
| `t6sq_runs` = `1` | the write path works at all: `cmdexec` → `seta` → `writeconfig` reached the file |
| `t6sq_nonce` = `k9w3` | the nonce survived the first session |
| `t6sq_r_nonce` = `k9w3` | **the dvar survived a full app restart**: persistence is proven on the port |
| `t6sq_r_nonce` = `MISSING` | the config is written but not restored at startup: the route is match-scoped |
| `t6sq_bs1` but no `t6sq_bs2`/`bs3` | `;` batching is not supported, one command per dvar is required |
| `t6sq_bs1..bs3` all present | a save can be written in batches, which matters because a GSC thread stopped after a couple of flush pairs on PC |
| `t6sq_len500` / `t6sq_len980` present | long values are accepted; compare their stored length to the source to find the real cap |
| `t6sq_r_batch` / `t6sq_r_len` | what the reader could see of the batch and of the 980-character value after the restart |

## If nothing at all appears

Then `cmdexec` is absent or refused on the port, which is the named risk: a
Requiem developer said it "will require some testing; many dvars are still set
to read-only". There is no fallback behind it, so that outcome means the storage
route needs a different backend, not a different script.
