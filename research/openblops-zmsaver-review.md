# OpenBLOPS-NX ZMSaver (T5) — what transfers to t6-zm-savequit

Date: 2026-12-10. Source read: `github.com/Geekmaxxer/T5-NX-Mods`, branch
`zmsaver` @ `b1d1532` ("ZMSaver V1.0"), diffed against `main` @ `d1b7800`.
Related: `github.com/HDErick/BO2-Requiem-NX` (the Switch sibling of T6Requiem).

## 1. What ZMSaver is

- A **native C++** save/resume for **T5 (Black Ops 1)** solo zombies inside a
  source reconstruction (OpenBLOPS-NX). Core: `src/game_mp/g_zmsaver_sp.cpp`
  (45 302 lines), `src/game_mp/zmsaver_capture.{h,cpp}` (2 290 + 7 130),
  offline test `tools/nx/tests/zmsaver-capture.cpp` (3 282).
- It is **mid-round**: it hooks the script VM waits
  (`G_ZMSaverAdjustScriptWait_SP`, `G_ZMSaverObserveScriptWait_SP`), actor
  allocation, gait, pain, client flags (`g_zmsaver_sp.h`). Per-actor animation,
  path, torso damage, live box spin, window repair ticks are all serialized
  (`zmsaver_capture.h` structs `Actor*`, `ActiveBox`, `WindowRepair`).
- 10 slots per map, thumbnails, autosave each round, resume prompt on map
  select (release notes, user-pasted 2026-12-10).

## 2. What does NOT transfer

- **The mechanism.** It needs engine source. T6Requiem is a closed binary and
  `BO2-Requiem-NX` publishes no source: `Engine/`, `Game/`, `nx/`, `tools/`
  each hold only an empty `test.txt` (GitHub contents API, 2026-12-10); its
  README says source release is "still planned". Our data/GSC route (AGENTS.md
  scope rule) stands; nothing here is a blocker that justifies a native patch.
- **Mid-round fidelity.** Out of v1 scope (`notes/BACKLOG.md`).
- **Code.** GPL-3.0, T5 engine structs; not reusable verbatim.

## 3. What transfers: a checklist of game state our schema does not carry

`mod/_savequit_schema.gsc` fields (2026-12-10): map round timestamp character
points kills downs headshots perks equipment weapons melee origin angles zone
doors debris power craftables wonder_quest spawn_speed spawn_delay solo_lives
solo_lives_given solo_free_quickrevive buildables deployed launch offhand
emulated_perks afterlife. ZMSaver carries, and we do not:

| ZMSaver struct | T6 stock variable (PC `patch_zm`, oracle tree `artifacts/pc-round-source-recovered`) | Effect of not saving it |
|---|---|---|
| `BoxLayout{order, active, used}` | `level.chest_index` (`_zm_magicbox.gsc:92-140`, moved `:709`), `level.chest_moves` (`:54`, `:1200`), `level.chest_accessed` (`:83`, `:599`) | box reappears at a fresh start location; move-count rules restart (`:1139-1148`: min usage 4, first move after 8) |
| `BoxAnchor.rayGunPulls`, `teslaPulls` | `level.pulls_since_last_ray_gun` (`:602`, reset `:1248`), `level.pulls_since_last_tesla_gun` (`:605`) | pity counter resets |
| `DropBag{order, index, roundDrops}` | `level.zombie_powerup_array` (shuffled `_zm_powerups.gsc:295`), `level.zombie_powerup_index` (`:117`, `:305`), `level.powerup_drop_count` (`:477`) | drop cycle reshuffled; per-round cap reset (harmless at the round boundary) |
| `DropPacing{scoreThreshold, scoreIncrement}` | `level.zombie_vars["zombie_powerup_drop_increment"]` (start 2000 `:46`, ×1.14 per drop `:405`), `["zombie_drop_item"]` (`:407`) | drops come back at round-1 frequency after resume (2000 instead of 2000·1.14^n) |
| `SpecialRoundState` (dogs) | `level.next_dog_round` (`_zm_ai_dogs.gsc:314-333`) | re-rolled; only matters on maps that run `_zm_ai_dogs` (unchecked per map, see Unverified) |
| `Window`/`WindowBoard` | barrier chunks | low value at a round boundary; skip |

The **drop increment** and **box location/move count** are the cheapest wins:
plain `level` scalars, readable and writable from GSC, restorable from the
existing late-round resume seam (`research/resume.md part B`).

## 4. Other ideas worth copying

- **"Reset Mystery Box Hits" option**: restore location, zero the counters.
  A policy switch, not new capture.
- **Resume prompt at map select / autosave each round**: UX the panel
  (`research/panel.md part A`) could adopt; autosave = our boundary save
  without the input.
- **High-round integer health**: ZMSaver claims it avoids T5's insta-kill
  rounds after resume. On T6, zombie health is recomputed by the stock round
  logic from `level.round_number`, which we restore; no evidence yet that we
  diverge from stock there.

## 5. Implemented (2026-12-10)

The three cheapest rows of §3 shipped as schema v10, row `pacing`
(`mod/_savequit_pacing.gsc`, contract in `docs/SPEC-v1.md` §5.6, tests
`tools/lib/pacing_tests.py`): box location by chest identity plus its move and
pity counters, the drop increment and bag, and the dog schedule. The
`level.chests` question of §Unverified is settled by the stock body: the array
is reshuffled at load and on each move (`_zm_magicbox.gsc:88,717`), so the
chest is saved by identity. Window boards stay out. Not run in game yet.

## Unverified

- Which T6 stock maps run `_zm_ai_dogs` in `zclassic` (only `zstandard.gsc`
  of `zm_transit_patch` references it in our trees).
- ZMSaver behaviour claims (fidelity, no leaks) come from its release text,
  not from a run.

## Next three experiments

1. Done offline (§5). Device: save after a box move on TranZit, resume, check
   the box stands at the saved chest and `sq_` logs show no script error.
2. Grep each stock map tree for `_zm_ai_dogs::init` under `zclassic` to decide
   whether `next_dog_round` needs a field.
3. On device (TranZit): save after a box move and 3+ drops, resume, confirm
   the box tag and the next drop threshold by `iprintln`.
