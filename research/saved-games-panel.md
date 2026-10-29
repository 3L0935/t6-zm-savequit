# Saved Games GSC panel: integration prerequisites

2026-10-29. Repository inspection only; no deployment or runtime test.

## Verified repository state

- `mod/main.gsc`, `main()` and `init()`, are empty. No panel entry hook is
  installed in this checkout.
- `mod/_savequit_store.gsc`, `metadata()`, persists map, round, timestamp,
  character and generation in bank-indexed slot metadata. `plan()` writes
  metadata before publishing the generation marker.
- `read_slot()` reads payload chunks; `rebuild()` calls `read_slot()` and
  mutates slots. Neither is suitable for the panel's metadata-only read path.
- `research/frontend-menu.md`, sections 2 and 4, distinguishes hosted player
  HUD/menu evidence from the unproven pre-host GSC execution context. Its Lua
  recommendation predates the current task's instruction to use GSC and is
  not adopted by this task.

## Proposed implementation for pilot review

Use a centered safe-area panel with seven visible rows, selected-row highlight,
scroll indicator, map/round/date columns and persistent input prompts. Keep
index reading, navigation model, HUD rendering and input handling separate.
Read only id, generation marker and metadata for each of the 16 physical
slots declared by the current store. Validate committed state, version/schema,
bank, metadata generation and identity; never call repair or read payloads.
Recheck the selected generation on confirmation before handing intent to the
caller. Back destroys panel-owned HUD elements and returns to the actual
caller. Polling must yield and cleanup must cover disconnect/session teardown.

Alternatives requiring an explicit integration decision:

1. An already hosted waiting room supplies a player/GSC context. This needs
   a concrete entry hook and must not be described as the pre-host lobby.
2. The actual pre-host lobby needs a proven GSC execution/input/render bridge
   before the same panel can be offered there.

## Unverified

No panel is implemented. Lobby execution, pause input delivery, controller and
keyboard bindings, HUD appearance, cleanup, date formatting and Android runtime
behavior remain unverified. No in-game screenshot or video was produced.

### Next three experiments

1. Establish the intended lobby context and run a minimal HUD plus button-event
   probe there on Android; retain deployment plan, logs and screenshot.
2. Probe the same input and HUD while the native solo pause menu is active;
   show whether script time/input continue and prove return to that menu.
3. After those integration hooks are established, exercise a metadata-only
   seven-row panel with all 16 slots: scroll to the last row, select, reject a
   stale generation, back, reopen, and repeat on keyboard and controller.

The pilot was asked to arbitrate lobby context and review the proposed design
via Timon message `30d68cc0-aa5d-4b84-8168-29dca9bdd2d3`. No response to that
request was present when the task was parked.
