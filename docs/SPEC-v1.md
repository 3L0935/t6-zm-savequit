# SPEC v1 — Save & Quit, solo inter-round

Product spec for the first shippable version. Requirements come from the user
(2026-10-29) and are binding; anything not written here is not in v1.

## 1. Scope

- Solo zombies only, on the Plutonium T6 PC client. Android port parity is a
  follow-up, not a v1 acceptance criterion.
- One save per map. A save holds the run state at the **start of a round**.
- Loading a save puts the player back on that map, at that round, with the
  scoreboard, inventory and craftable state restored.

## 2. Slot model

**One save per map**, keyed by the map's asset name, modded maps included
(the DLC5 add-on maps that ship BO1 maps into T6 are explicitly in scope).

- No global 3-slot cap. The menu lists **every active save**.
- The earlier "3 visible saves" idea is dropped: it was a UI constraint, not a
  product goal, and one-save-per-map is the preferred model per the user.
- A cap/pruning policy is still needed so the menu cannot grow forever; it is
  an open question below, not a blocker for the format.

## 3. UX

### 3.1 Entry point

A **Saved Games** entry in the Zombies frontend, next to the map selection,
before launching a map. Listed saves show at least: map name, round, date.
Selecting one launches that map with the save loaded.

### 3.2 Launching a map that already has a save

The game asks, before the match starts, which of three intents applies:

1. **Resume the saved game** — load the save, continue at its round.
2. **New game, replacing the save** — play a fresh run; the existing save is
   only replaced **when round 1 is completed**. Quitting during round 1 leaves
   the old save untouched and playable.
3. **New game, without saving** — play a fresh run with no save for this map
   written at any point. An existing save for that map is left as is.

### 3.3 Saving

- Snapshot is taken at the **inter-round boundary** (state is consistent there,
  see the round-lifecycle research).
- `Save & Quit` from the pause menu writes the save for the current map and
  returns to the frontend.
- No mid-round save in v1.

### 3.4 Diegetic constraint

The menu must look and behave like the rest of the game: same widget style,
same navigation (controller and keyboard), no external overlay, no window, no
third-party UI toolkit. It is a game menu, not an app.

## 4. Replace semantics (detail)

The "replace only after round 1" rule needs a two-state file model:

- `committed` save: the one that can be loaded, exposed in the menu.
- `pending` save for the same map: written while the new run is in round 1,
  promoted to `committed` when round 1 ends, discarded if the player quits,
  dies, or the run is abandoned before that point.

A committed save is never overwritten in place by a new run's first save.

## 5. Data the menu needs

A lightweight index (map key, round, timestamp, schema version, character) so
the frontend can list saves without loading each one. The index is derived
state: it must be rebuildable by scanning the saves.

## 6. Non-goals for v1

- Co-op, Grief, turned.
- Mid-round saves.
- Gobblegum-like or per-map quest state beyond what the schema declares.
- Cloud sync, multiple profiles, save sharing.

## 7. Open questions

1. **Menu feasibility.** T6 frontend menus are `.menu` assets referenced by path
   (`ui/default.menu` and 66 menu-ish names in the guest ELF); `openmenu` /
   `closemenu` exist in both binaries. Whether a mod can ship a new `.menu`
   asset with a list widget, and whether script can open it, decides the whole
   UX. Owner: `ghost`.
2. **Map key for modded maps.** Which identifier is stable across a relaunch
   (`level.script`? the mod folder? the zone name). Owner: `owl`.
3. **Cap / pruning** when many maps have saves. Proposal: keep all, prune
   oldest on write when above N (N=20). Needs a user decision later.
4. **Save file location** on PC and on Android, once the write primitive is
   confirmed.
5. **Localisation** of the three prompt options and the menu entry.
