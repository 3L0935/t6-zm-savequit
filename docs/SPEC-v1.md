# SPEC v1 — Save & Quit, solo inter-round

Product spec for the first shippable version. Requirements come from the user
(2026-10-29) and are binding; anything not written here is not in v1.

## 1. Scope

- **Primary target: the Android port (T6Requiem).** PC (Plutonium T6) is the
  development and debugging target, not the acceptance target. A v1 that runs on
  PC but not on the phone does not ship.
- Solo zombies only.
- One save per map. A save holds the run state at the **start of a round**.

### 1.0 Runtime guard — the mod must be inert outside local solo zombies

Added 2026-11-01 on a user instruction. **Implemented 2026-11-07, merge
`36d9c2a`**: `mod/_savequit_session.gsc` (`refusal()`, `report()`, `disarm()`),
called from `mod/_savequit_main.gsc::arm` (`refusal("init")`,
`_savequit_main.gsc:32`) before `level.sq_armed = 1`, and re-checked at the
round gate before any panel, capture or restore (`refusal("gate")`,
`_savequit_main.gsc:81`).

A game that is not **local solo zombies** must never reach the save path. The
mod establishes all the facts below and stays inert otherwise (log a single
reason, arm nothing, touch no dvar):

1. **A zombies gametype**, not a multiplayer one. Read the live gametype
   `getdvar( "g_gametype" )` and require the zombies prefix
   (`refusal()`, `_savequit_session.gsc:68-72`), rather than assuming `zm_*` map
   names are enough: the port loads the same scripts for both modes.
2. **Not an online session.** Online zombies is out of scope even alone: the
   session owns persistence and sync, and the save path must not run there. The
   delivered code calls the builtins `sessionmodeisonlinegame` (0x595) and
   `sessionmodeisprivateonlinegame` (0x597), both present in
   `research/evidence/guest-builtins.json` and `pc-builtins.json`;
   `sessionmodeisprivate` (0x596) is present in both tables too but is not
   called. **`onlinegame` is not a builtin in either table**: it is the stock
   level variable `level.onlinegame`, set by `sessionmodeisonlinegame()` in the
   client script (`_zm.csc:30`), so the mod calls the builtin directly instead
   of trusting the field (`_savequit_session.gsc:38-42`).
3. **Exactly one client.** `getplayers()` yields one element per connected
   client (`mod/_savequit_players.gsc`); at init fewer or none may be visible
   but more than one expected client refuses (`_savequit_session.gsc:79-90`),
   and at the round gate stock has every client connected, so anything but
   exactly one refuses (same file, 85-89).

The checks are **fail-closed**: a builtin that answers nothing (undefined, which
a guest handler stub can produce) refuses the session
(`_savequit_session.gsc:9-13`). On refusal `report()` logs exactly one
`logprint "sq_session|inert|<phase>: <reason>"` per level whatever the phase,
and a gate refusal additionally runs `disarm()`, which sets
`level.sq_armed = 0` and marks the runtime unavailable so the seams main()
already started turn inert (`_savequit_session.gsc:110-120`).

**Unverified in game**: no co-op lobby, online zombies session (even with a
single player) or multiplayer match was ever launched with the mod installed,
so the refusing paths of this guard have not been exercised. Every test claim
stays out of scope for those sessions.
- Loading a save puts the player back on that map, at that round, with the
  scoreboard, inventory and craftable state restored.

### 1.1 Platform constraints on the port (from the T6Requiem authors)

The port is stricter than PC, and the mod must be built for the stricter one:

- **`PrintLine` crashes the game.** No developer print in shipped code.
  Diagnostics must go through a channel that does not crash: HUD prints, a dvar
  ring buffer, or the save file itself. Any logging helper that can reach
  `PrintLine`/developer print is banned.
- **Uncompiled GSC is not supported yet** (quoted as a known issue by the port's
  authors, along with PrintLine). A `.gsc` dropped as a raw file will not be
  loaded: the mod must ship as a **compiled fastfile** (`mod.ff` carrying the
  compiled scripts), not as loose scripts.
### 1.2 Installing the mod on the port (answered by the user, 2026-10-29)

The port keeps the PC folder convention:

- mods go in `<BO2 root on the phone>/mods`, and the port has a **toggle** to
  enable or disable each one;
- raw scripts go in `<BO2 root>/scripts/zm/` and are active as soon as you host.

Decision (revised 2026-10-29, after the user reported the limit): **ship compiled
scripts in `<BO2 root>/scripts/zm/`, not a mod.**

The port runs **one mod at a time**. The DLC5 package, which carries the ported
BO1/WaW maps, is a mod; our mod could therefore never be active on a DLC5 map.
That kills the "ship a mod" decision: a deliverable that silently does not exist
on half the map catalogue is not a deliverable. The raw-script route has none of
that problem, and it is the port's own convention: the mobile DLC5 ships its
per-map fixes as compiled bytecode in `scripts/zm/zm_<map>/`, not as a fastfile
rebuild.

What the port does load is compiled bytecode (`gsc-tool -m comp -g t6 -s pc`,
verified byte-identical header with the shipped DLC5 scripts). A plain-text
`.gsc` dropped on the phone is ignored; that is what "uncompiled GSC is a known
issue" means.

Consequences to accept, compared with the mod package:

- no launcher toggle and no per-mod player directory: the config namespace
  becomes the profile config (`players/config_zm.cfg`), which we share with the
  player's own settings. Our keys are prefixed, so no collision, but we no
  longer get a private config file;
- an install is a file drop, not an enable/disable switch, and an update
  overwrites the previous scripts;
- on the plus side, one install covers **every** map, stock and DLC5, and it
  composes with whatever mod the player has enabled.

The mod package (`mod.json` + `mod.ff` + `mod.iwd`) stays supported as the
development and PC shape, and is what the probes use on PC. For the phone, the
shipped artifact is the compiled script tree.

Still unknown: which exact directory is scanned for loose scripts on the port
(`scripts/zm/` is the documented convention), whether a per-map folder
(`scripts/zm/zm_<map>/`) is loaded for stock maps too, and whether the port
deduplicates a loose script against its packaged copy.

The enable/disable toggle lives in the **launcher UI** (Plutonium's client on PC,
the Android app's own screen), not in the game. It is therefore not a candidate
for the diegetic `Saved Games` menu, which has to be built inside the game's
frontend. It is still useful as evidence: `libt6host.so` contains the `/mods`
path, so the port enumerates the mods folder natively, which supports the "same
layout as PC" hypothesis.

## 2. Slot model

**The first save is written by the player, not by the round.** The three intents
are only asked when a loadable save already exists for the map, because there is
nothing to protect otherwise. A map with no save does **not** start saving on its
own: at every inter-round boundary (§3.3) the game offers a ten second window,
and a round the player does not confirm writes nothing. This replaces the earlier
rule "a map with no save starts saving on its own" (2026-11-04): the automatic
write put the save freeze into every inter-round for players who only wanted to
keep playing. (The old rule itself came from a deadlock: gating the very first
write behind an answer the panel only offers when a save exists.)

Consequence, accepted with the rule: a brand-new run with no confirmed gesture
has no save, so the menu lists nothing for that map and there is nothing to
resume. The gesture needs no save, only a live round (`_savequit_integration::active()`).
A run that wrote its own first save keeps refreshing it at every later boundary
without asking; the unanswered-intent guard only protects a save that pre-existed
the level (`active()` tests `rt.writes`). Without that distinction a first run
would stop saving at round 2.

**One save per map**, keyed by the map's asset name, modded maps included
(the DLC5 add-on maps that ship BO1 maps into T6 are explicitly in scope).
That key is a **candidate, not an accepted value**, for the DLC5 ports: §7.2
states the candidate and the Android experiments that still have to confirm it.

- No global 3-slot cap. The menu lists **every active save**.
- The earlier "3 visible saves" idea is dropped: it was a UI constraint, not a
  product goal, and one-save-per-map is the preferred model per the user.
- A cap/pruning policy is still needed so the menu cannot grow forever; it is
  an open question below, not a blocker for the format.

## 3. UX

### 3.1 Entry point

A **Saved Games** panel reachable from the Zombies side, listing every active save
with at least map name, round and date. Selecting one launches that map with the
save loaded.

**The frontend is closed as a delivery route (measured 2026-10-29 on the phone).**
The port loads frontend Lua from the game's zones only. Four placement routes were
tried and each was ignored, with the requested path logged and no effect:
`ui/…` loose in the game root, loose inside the active mod folder, inside the
mod's `mod.iwd`, and inside a `mod_load.ff` built by the linker. Replacing the Lua
inside a stock zone is not available either: no tool here rebuilds a stock zone,
and it would be overwritten by any port update.

So the panel is drawn **in game**, by the game, from GSC: HUD elements at map
start, navigable with the controller and the keyboard, styled like the rest of
the game. It is still a game menu, not an external overlay: it must not look like
a separate app, and it must not need a mouse. The pause-menu list promised in
§3.2 is deferred, see §3.5.

**The GSC input surface is one-bit (measured 2026-10-29 on both targets,
`research/input-and-quit.md` §A.1).** The T6 builtin table registers the same
1 760 ids on PC and on the port, and none of them returns a direction, a dpad
state, an analogue axis, a mouse delta or a keyboard key state; the generic
`buttonpressed` returns `0` unconditionally. A panel is therefore driven by
gameplay-button reads, mapped through a single binding table
(`mod/_savequit_input.gsc`), never by a direction. That table is the only place a
proven directional mapping would ever be plugged in.

There is no panel and no save list before the map is launched. "Lobby" in this
document never means the pre-host Zombies frontend: the only contexts where GSC
exists are a hosted match and, behind a native pause screen, its pause menu
(§3.5: no script reaches that menu in v1).

The enable/disable toggle of a mod lives in the launcher UI, never in the game, so
it is not a candidate for this panel. `libt6host.so` contains the `/mods` path, so
the port enumerates the mods folder natively.

### 3.2 Launching a map that already has a save

Because the frontend is closed (§3.1), the question is asked **at map start**, not
before the launch: the player picks the map as usual, and if a save exists for
it the in-game panel offers the three intents before the round is released. The
`Saved Games` list for consulting and managing them is opened from the same
in-world entry (§3.3, §3.5), not from the pause menu.

The game asks which of three intents applies:

1. **Resume the saved game** — load the save, continue at its round.
2. **New game, replacing the save** — play a fresh run; the existing save is
   only replaced by the **first confirmed inter-round save** of the new run.
   A run that never confirms a save leaves the old save alive and restorable
   after a voluntary quit, even after round 1.
3. **New game, without saving** — play a fresh run with no save for this map
   written at any point. An existing save for that map is left as is.

### 3.3 Saving

- The **Save & Quit confirmation** is an in-world interaction at the inter-round
  boundary, not the pause menu (arbitration 2026-10-29, §3.5): a `trigger_use`
  volume placed by the mod, read with `usebuttonpressed()`, opens it. Both
  primitives are stock zombies ones (`common_scripts/utility.gsc:1099`,
  `_zm_equipment.gsc:149`, `_load.gsc:147`). The boundary write itself no longer
  goes through a panel: it is the gesture below.
- The boundary **offers** the save, it does not write it. A non-blocking ten
  second window draws `AIM + MELEE TO SAVE` in the phase banner; a held aim plus
  a melee rising edge runs the write. Expiry, a death, a down, an open panel or
  `end_game` drop the window and write nothing. The shared entry loop ticks the
  window every 50 ms, never the round driver, so it cannot delay the spawner. A melee
  already held when the window opens does not count as an edge.
- Snapshot is taken at the confirmation, inside the inter-round boundary: the
  round number and the spawn scalars already describe the round in progress, and
  the state holds no zombie, so the capture stays coherent (see the
  round-lifecycle research).
- The native pause menu is a compiled LUI/`.menu` surface with **no script hook**,
  and **no script runs at all while the server is paused** (`SV_RunFrame` skips
  `G_RunFrame`, measured). So the pause menu cannot gain an entry, cannot be
  intercepted, and cannot display an interactive panel: the earlier idea of
  catching its Quit to offer *Quit / Save & Quit* is **impossible in GSC** and is
  withdrawn. Renaming Quit and suppressing the scoreboard remain v2 work that
  needs a native client hook (§3.5).
- The stock voluntary quit writes a death, freezes the players, then notifies
  `end_game` (`_zm_gametype.gsc:1661`), which is also what a game over does. The
  two are still distinguishable: both stock quit branches set
  `level.host_ended_game` (`_zm_gametype.gsc:1637` and `:1669`) and **no
  game-over path sets it** (verified against the regenerated PC source). That
  flag, not the notification, is what tells the lifecycle code "the player left"
  and protects the save.
- Saving therefore always resumes at the start of the round in progress: that
  boundary is the restore granularity this design commits to, not a bound on
  what an interrupted config rewrite can lose (see §4.3).
- No mid-round save in v1.
- **Death still produces the real game over**, and that is what destroys the save
  (§4). The two paths must stay distinct: a voluntary quit preserves, a death
  destroys.

### 3.4 Diegetic constraint

The menu must look and behave like the rest of the game: same navigation
(controller and keyboard), no external overlay, no window, no third-party UI
toolkit. It is a game menu, not an app. Since it is drawn with HUD elements
(§3.1), the constraint is on the result, not on the primitive: readable at TV
distance, no mouse, no dead end, and the same "back" gesture as the rest of the
game.

### 3.5 Entry surface: arbitration (2026-10-29)

`research/input-and-quit.md` (part A) proves two blockers against the original §3.1 /
§3.3 wording, on PC (`t6zm.exe`, i386) and on the port (guest aarch64 ELF)
separately:

1. **No navigable HUD menu.** Neither builtin table has a direction, dpad, axis,
   mouse or key-state reader; `buttonpressed` is hard-wired to `0`
   (`research/input-and-quit.md` §A.1.2, §A.1.5).
   The best pure-GSC surface is a one-bit selection driven by gameplay buttons.
2. **No script hook on the pause menu's Quit.** The in-game menu is LUI and reaches
   the engine through the session layer (`research/input-and-quit.md` §A.3.3,
   §A.4.1). The only script-visible
   voluntary quit, `menuresponse == "endround"` (`_zm_gametype.gsc:1661`), writes a
   death (`gamehistoryplayerquit`, `add_weighted_down`) and freezes the players
   *before* `level notify("end_game")`, so it cannot carry a clean save-and-quit.
   While the server frame is paused, no script thread resumes at all
   (`research/input-and-quit.md` §A.3.1), so the write cannot happen from a
   pause-menu click either.

Decision, taken by the pilot:

- **Route D** for v1: the save entry is an in-world interaction at the inter-round
  boundary (§3.3), plus the existing one-bit panel for the map-start intent
  question. No menu asset (OAT cannot compile T6 `menu`/`menulist`, the phone
  ignores frontend Lua, the T6 menu dumper is disabled) and no native patch.
  The pause menu keeps its stock Quit.
- The 16-slot **Saved Games list is not reachable from the pause menu** in v1; it
  is reached from the same in-world entry, which opens either the intent question
  (map start) or the consultation list (in a running round).
- **Option A (native hook on Quit) is a v2 candidate**, not a v1 dependency. The
  blocker above justifies a native patch under `AGENTS.md`, but its cost and its
  fragility across Plutonium/port updates must be measured in a dedicated study
  before it is committed to.

Consequence for §4 and for the lifecycle code: "voluntary quit" now means "the
player used the in-world Save & Quit entry and the write was confirmed". A quit
from the stock pause menu is an ordinary game end and must never destroy the save
the in-world entry just wrote; the in-game acceptance must prove that distinction
explicitly.



## 4. Save lifecycle (binding rule)

A save does not forgive a death. Voluntary quit preserves the run, death
destroys it. That single sentence drives every case below.

States: `none` → `pending` → `committed` → destroyed.

| Situation | Effect on the save |
|---|---|
| Inter-round boundary of an active run | offers a 10 s window; `AIM + MELEE` writes/refreshes the save for that map, silence writes nothing |
| New run on a map that already has a `committed` save | writes `pending`; the old save is untouched |
| First confirmed inter-round save of that new run | `pending` promoted to `committed`, old save dropped |
| Voluntary quit without a confirmed save in the new run, even after round 1 | old save remains readable and restorable |
| Quit (Save & Quit or abandon) during round 1 of that new run | `pending` discarded, the old `committed` save survives: **that run never existed** |
| **Game over** of the run (final death, match ended), any round | the save for that map is **destroyed** (see 4.1) |
| Player downed, then revived (Quick Revive, self-revive) | nothing happens to the save |
| Voluntary Save & Quit after a completed round | save kept, that is the point of the feature |
| Voluntary end of the match (easter-egg completion: Origins in solo, Mob of the Dead in co-op) | treated exactly like a game over: save destroyed (`research/input-and-quit.md` (part D)) |
| "New game without saving" | no write, no delete; an existing save stays as is |

The normal in-world confirmation is armed by a boundary write. The
`sq_skip_write=1` diagnostic arms it without writing, so `keep_save()` can
acknowledge the previous readable save beneath a replacing run's pending marker;
it does not claim that the current run has been saved.

Consequences that must not be "fixed" later:

- The trigger is **game over**, not "the player went down" and not "the player
  died once". Going down with a Quick Revive charge, self-reviving, or bleeding
  out while a revive is still available must leave the save untouched. Only the
  transition that ends the match destroys it.
- Reaching game over in round 2 of a run whose save is at round 1 destroys the
  save. No reload-to-retry of the round. This is the anti save-scum rule.
- Loading a save and reaching game over in the round you loaded also destroys
  it. One run lost, not one round.
- A `committed` save is never overwritten in place by a new run's first save.

### 4.1 "Destroyed" does not require a delete primitive

Writing and deleting are separate primitives, and T6's FS layer has **no**
remove entry point: the guest ELF exports `FS_WriteFile`, `FS_CreatePath`,
`FS_FCloseFile`, `FS_TouchFile`, `FS_ReadFile`, but no `FS_RemoveFile` /
`FS_DeleteFile`, and `deletefile` / `removefile` appear in neither the script
name table nor the engine symbols. Only the platform layer can delete
(`DeleteFileA`, `dwDeleteFile`), and it is not script-reachable.

So "destroy" is implemented as a **tombstone**: the save is rewritten with a
dead marker (version 0 or a `state` field), which no loader accepts and the menu
does not list. Same observable behaviour, and it only needs the write primitive
we are already depending on.

**There is no per-map file to begin with.** The proven storage route writes
archived dvars through `writeconfig` into the mod's own config
(`players/mods/<modname>/plutonium_zm.cfg`), so a save lives in a *fixed slot*
inside a file the engine owns, not in a file of its own. "Destroy" therefore
means emptying that slot and flagging it dead, never unlinking anything: the
file belongs to the engine and is rewritten whole on every flush.

**Names must not derive from the map.** `getdvar` cannot enumerate keys, so a
map-derived namespace forces a directory of ordinals, counters and a free list,
and every map ever played leaves its own keys behind for good: the config grows
with the number of maps seen, not with the number of saves. That is unbounded
in principle and unmeasurable against an engine capacity nobody has verified.
The contract therefore uses a **fixed pool of physical slots** (§5.1): the keys
exist once, whatever the player does, and a slot carries the identity of the map
it currently holds. Nothing accumulates, and the design has no cleanup pass.

A real unlink is not even desirable here: it would mean owning the file, which
means a native hook. Emptying a slot is strictly cheaper and already covered by
the write primitive.

Known limitation to accept and document: if the process is killed between the
final death event and the tombstone write (alt-F4, crash, power loss), the save
may survive. Mitigation is to write on the death event itself, not from a menu
callback. A player who force-kills the game fast enough can still cheat that
window; v1 does not try to defeat it.

### 4.2 Load strategy: replay the consequences, do not restore the engine

T6 exposes no entry point that rebuilds a zombie match from a serialized
engine state. The load therefore **re-applies what the run had already caused**,
in an order where each step is legal at that point of the session.

Ordered sequence:

1. Launch the map normally, in solo, and hold the session before round 1 is
   released (the pre-spawn gate).
2. Restore the scoreboard: round, points, kills, downs, headshots.
3. Restore the player build: perks, equipment, and the two weapon slots with
   magazine + reserve ammo and their upgrade state.
4. Open what was open: doors, debris, gates, windows where relevant.
5. Restore map progression: power, and the crafted/built state per map
   (shield, turbine, plane parts, wonder weapon step).
6. Place the player: teleport to the saved origin and yaw. Zone-level placement
   only as a fallback when the exact spot is invalid.
7. Release the gate and let the round start.

Two consequences of this choice:

- **Fast-forwarding the round** means writing the script round value *before*
  the driver computes spawn budget, zombie health and count, then releasing the
  driver. If that gate is not reachable for an arbitrary round N, the HUD will
  say round N while the zombies behave like round 1. That mismatch is a
  rejection, not a cosmetic bug.
- **Doors, craftables and zones are per-map data, but not every map exposes it
  the same way.** Some maps keep their door logic in a dedicated file, and that
  file can be about a single door (`zzz_zm_theaterdoor.gsc` is 207 lines about
  the sound of one map's door set), others have it buried in the map's gameplay
  script, and some may have nothing recoverable.

  What saves us from a per-map door table: **doors are ordinary entities with a
  targetname**. `zzz_zm_theaterdoor.gsc` does
  `getentarray( "zombie_door", "targetname" )` and expects 12 of them on that
  map. So the door set can be enumerated at runtime, map-agnostically, and the
  save only has to record which ones were open. Per-map adapters then handle
  the exceptions (a door whose state lives in a script variable rather than on
  the entity), not the norm.

  **Power is per-map and never a boolean.** Measured against the shipped maps:

  - **TranZit**: built first (craft), then switched on, and it can be switched
    off again as a deliberate variant. Three states: not built / built and off /
    built and on. Restoring it means replaying the craft, then lighting only if
    the save says lit. Never default to on.
  - **Mob of the Dead**: tied to Trépas (afterlife) until the player reaches the
    bridge by plane; not a free switch.
  - **Origins**: localised per generator; Paper (PaP) lights when every generator
    is on, and a zombie event can shut them down if it is not stopped.
  - **Survival maps**: power is always on; nothing to capture or replay.
  - **Die Rise, Buried and most BO1 maps** (the DLC5 ports): a one-way switch,
    activated once, never switched off.
  - **Shangri-La**: two switches at the same place; both must be on for power.
  - **Every other stock map**: on/off, one-way, no craft and no off state.

  So the core stores an **opaque, versioned, map-specific structure** and never
  interprets it; each adapter owns the semantics above and documents what it
  cannot replay. A save whose power model has no adapter loads with that part
  reported as skipped, never with a guessed state.

  Design: **generic core plus optional per-map adapters**. The core always
  restores scoreboard, weapons, ammo, perks, equipment, round, player position,
  and every door it can enumerate and read. Anything not generically
  recoverable is restored only where an adapter exists, and a map without an
  adapter must still load cleanly with the unhandled parts reported, never a
  half-applied load and never an abort. The core never grows a per-map branch.

  **No per-map constants taken from the PC copy.** Loose scripts found on the PC
  side (`usermaps/*/scripts/zm/`, the DLC5 install) are *evidence of conventions*,
  not the shipped surface: the port ships adapted mods instead, so door names,
  counts and script variables may differ between the PC mod and the mobile mod.
  Everything map-specific must be discovered at runtime on the build that is
  actually running, never hardcoded from what the PC copy shows.

Why not store the exact position instead of zones: storing origin + yaw is
cheaper than authoring zone data for 30+ maps, and it is exact. Zones are only
the safety net for a spot that no longer exists.

### 4.3 Saving on a platform that kills apps

On Android the process is routinely killed: backgrounded app, low memory, battery
saver, a phone call during a long round. This is not an edge case there, it is
normal usage, and the design has to survive it without special-casing.

- **App killed mid-round is not a game over.** It never tombstones the save. The
  player resumes at the start of the round they were in. With a complete readable boundary save, replay starts at that round.
  This is the intended restore granularity, not a guarantee that a process
  interruption loses at most one round. Mid-round saves remain a v2 candidate.
- **Publication ordering is not disk atomicity.** GSC writes chunks before a
  final committed marker carrying schema, count and generation. The loader
  accepts only a complete matching generation. Two banks retain the previous
  logical snapshot while publishing the next; fallback requires that complete
  previous bank to survive in a readable config. `writeconfig` rewrites the
  whole mod config, and interruption or truncation can lose both banks.
  After logical publication the HUD delays one second of game time, then shows
  `ROUND N SAVED` for 2.5 seconds. Capture/publication failure shows
  `ROUND N NOT SAVED` immediately, with details in the existing diagnostic.
  The line has its own sort above the panel (1005, one above the panel's
  1002-1004 range) and is not drawn while the Saved Games panel is open, so a
  consultation inside the window never puts it over a save-list row; it comes
  back on the next poll if the window is still live.
  The delay is presentation timing only; it proves no flush or durability.
  PC queues `writeconfig`; Android uses its dirty-config route. Neither
  immediate quit safety nor loss limited to one round is guaranteed.
  See [storage.md](../research/storage.md#part-e-save-confirmation-bounded-publication-notice) for evidence and
  the outstanding PC/Android close/restart recipe.
- **The mobile flow is the normal flow.** Relaunching the app and being asked
  "resume or new game" is the common path, not the exception, which is why the
  prompt lives in the frontend before the map loads.

### 4.4 Persistence: what the engine actually allows

Statics now settle the storage question, and the answer is narrower than hoped.

- **There is no script file IO anywhere.** `openfile`, `closefile`, `freadln`,
  `fprintln`, `fprintfields` all resolve to one shared stub: `0x3941cc` on the
  port (literally `nop; ret`) and `0xa30d90` on PC (a bare `ret`). The names
  exist, the implementations do not. Claims that a write builtin exists are
  wrong, and so are claims that no write name exists.
- **`setsaveddvar` is not a general store.** It requires a dvar that already
  exists with flag `0x1000`, and there is no evidence it flushes to disk
  immediately.
- **The route that actually works on the port needs no console command at all**
  (verified 2026-10-29 on T6Requiem): the engine flushes archived dvars to
  `players/config_zm.cfg` by itself, on its own dirty-config path
  (`CL_WriteUserConfigIfModified`). So a key that already exists in the config,
  carrying the archive bit, persists when the script simply calls `setdvar` on
  it. A key that was never declared does not persist. `cmdexec` is not required,
  which removes the risk the port's author flagged ("many dvars are still set to
  read-only", "will require some testing"): we never create dvars from the
  console, we only update keys the installer declared.
- **Consequence on the delivered artifact: the installer declares the pool.**
  One block of `seta` lines, appended once to `players/config_zm.cfg`, gives every
  save key its archive bit. Runtime then writes with `setdvar` only. The block is
  idempotent (append if absent), never rewrites the player's own lines, and the
  empty values it writes are harmless.
- The console chain remains the PC route and a fallback: Plutonium's `cmdexec`
  (guest `0x90b9bc` → `0x90b82c`) queues text into `Cbuf_AddText`, from where
  `seta` (`0x9aa708`) sets the archive bit and `writeconfig` (`0x49ea70` on PC,
  `0x664bc0` on the port) writes the archived dvars out. On the port it is
  unreliable: in single-run probes only the first `cmdexec` pair ever applied,
  and `;` batches were rejected outright. Native `FS_WriteFile 0x8e2534` exists
  on the port but is not script-exposed.
- **The payload shape changes with the route.** Through `cmdexec` the cap is
  **1,022 bytes per command**, which forced chunking into sub-1 KB commands. With
  the `setdvar` route there is no per-command cap at all: one key carries one
  value, and the only limits are the dvar's own value length (1023 characters)
  and the GSC string length (8191), both measured since: see §4.5. Chunking stays in the schema as a robustness
  choice (a corrupt chunk costs less than a corrupt whole), not as a hard
  requirement.
- **Proven on PC (2026-10-29)**: the full round trip works, across a complete
  process restart. A nonce written with `seta` + `writeconfig` by one game
  process was read back with `getdvar` by a later process, after the game had
  been closed and restarted. Each mod has its own `players/mods/<modname>/`
  config, which is our namespace. See `notes/STATUS.md` and
  `research/plutonium-gsc-api.md`.
- Still unproven, and now with a named risk: the same chain on the port. A
  Requiem developer confirms `cmdexec` "will require some testing; many dvars are
  still set to read-only", so `seta` may simply be refused there. There is no
  fallback behind it, which is why the phone probe decides the architecture.
- Also unproven: the space allowed for archived dvars, and the ordering against a
  process kill mid-write.

### 4.5 Save bank layout 2: 6016 bytes per save (2026-11-11)

Design and evidence: `research/storage.md` (part A) (card t_8a60606f, branch
`wt/t_8a60606f`, commit `4298eac`). Implemented in `mod/_savequit_store.gsc`,
`_savequit_json.gsc`, `_savequit_codec.gsc`, mirrored by
`tools/lib/savequit_contract.py`, tested by `tools/lib/bank_layout_tests.py`.

- **Engine bounds** (the only real ones): a dvar value keeps at most **1023
  characters**, the rest is dropped silently (guest 2.3 `CleanDvarValue`
  `0x6428a4`, PC `0x83cf3a`); a GSC string is at most **8191 characters**,
  beyond that the concatenation is a script error (guest 2.3 `Scr_EvalPlus`
  `0x920ebc`). The old 2048-byte limit was our own `8 x 256`.
- **Layout 2**: same 304 installer keys (16 slots x `id`, `gen`, `meta`,
  `c0`..`c15`), same stride (bank b, chunk i is `c(b*8+i)`), same 11 rows per
  save. A chunk is base64url of `"<generation>:"` + a slice of at most **752**
  payload bytes; every chunk but the last is a full slice. The marker carries
  `"layout":2` (the nested pending marker too). Ceiling: **8 x 752 = 6016
  bytes**. Our per-value cap is **1020** characters (worst chunk token 1018);
  a longer `meta`, `gen` or chunk is refused (`value exceeds declared
  capacity`) at plan time, never written truncated.
- **Named refusal**: `payload exceeds bank capacity (6016 bytes)`. The
  serializer is bounded (`json::encode(n, budget)` checks every concatenation),
  so an oversized state is refused while it is encoded, at capture
  (`core::independent_snapshot`) or at `codec::serialize`, before any string
  can reach 8191 and before the first `setdvar`. The previous committed save
  stays readable and the HUD shows `ROUND N NOT SAVED`.
- **Compatibility**: a marker without `layout` is layout 1 (`[generation,
  "hex"]`, 256-byte slices), which every v1-v8 save written before this change
  uses; it stays readable. `layout` 2 is the only value written; any other
  value is refused (`unknown bank layout N`). A layout-1 committed bank and a
  layout-2 pending bank may share a slot. The schema version is **not** bumped:
  layout is a store property, a layout-2 save says so in its marker.
- **Downgrade is destructive**: a build older than layout 2 reads a layout-2
  slot as `missing/corrupt chunk`; do not ship a rollback after this change.
- The PC `console_command()` fallback (1022-byte `seta` command) cannot carry a
  full layout-2 chunk and refuses it by name; the store never uses it (both
  platforms write with `setdvar`, the one `cmdexec` is the PC `writeconfig`).

## 5. Data the menu needs

A lightweight index (map key, round, timestamp, schema version, character) so
the frontend can list saves without loading each one. The index is derived
state: it must be rebuildable by scanning the saves.

### 5.1 Storage is bounded by construction: a fixed pool of slots

The store is **N = 64 physical slots**, and N is the pruning cap. The pool is
created once; its keys exist whether or not a save does, and no action of the
player can add one.

- A slot carries the **identity of the map it currently holds**, its generation,
  its metadata and its payload chunks. Reading the map list means reading the 64
  slot identities, never scanning map-derived names.
- **A fresh install is the empty pool**: every slot is absent, which reads as
  free. There is no counter, no highwater and no bootstrap protocol, so a new
  profile and a profile whose metadata was lost cannot be confused with each
  other.
- **Destroying a save empties its slot** (dead marker, chunks cleared, identity
  cleared) and the slot returns to the pool for the next map. A map seen once and
  destroyed leaves the same 64 slots behind as a map never played.
- **Keys never grow with the number of maps.** Total key count is bounded by
  `N × (identity + generation + metadata + max chunks)`, a few hundred keys,
  whatever the player does and however long they play.
- A new map takes the first free slot; when none is free the oldest live save is
  tombstoned on write, which is the pruning policy and needs no delete primitive.
  Orphan saves whose map is no longer installed are emptied the same way, on the
  next launch.

A real `unlink` stays a native-only optional cleanup and is never a v1
dependency: it would only free the engine's own config file, which is not ours
to shorten.

### 5.2 Loadout coverage: grenades, tactical, mine (schema v7)

Since schema **v7** (decision in `research/RECON.md:1544-1547`; the field was
added on top instead of inside the v6 fingerprint so every v6 save would survive),
a save carries one top-level `offhand` row:
`{lethal,tactical,mine: {id,held,clip,reserve}|null} | null` — one entry per
stock offhand class, read from `player.current_lethal_grenade`,
`current_tactical_grenade` and `current_placeable_mine` (`_zm_utility.gsc:
3213-3345`), `null` meaning no identity. Capture is read-only
(`mod/_savequit_offhand.gsc::capture`); the row shape is validated by
`mod/_savequit_offhand_format.gsc`. A `null` offhand — the shape of every v1-v6
save — is a **planned omission, not a refusal**: the restore reports the named
unsupported entry `offhand` and warns "offhand not recorded in this save",
leaving grenades, tactical and mine to the map's defaults
(`mod/_savequit_offhand.gsc:174-178`).

Verified in game to 2026-11-10 (elo campaign on the Android port, report
consolidated in t_c9561423, evidence
`<EVIDENCE>/t6-savequit-2026-11-10-campagne/config_zm.cfg`):
basic lethal grenades only, with the HUD count identical before the save and
after the resume on a v7 save. The TranZit save reloaded during that same
campaign was pre-v7: `sq_diag_unsupported` carried `offhand` and the warning
above, which is the designed v6 omission, not a regression.

**Unverified**: semtex (`sticky_grenade_zm`), the cymbal monkey and the claymore
have never been captured then restored in game. Their restore routes exist in
code (raw grant for semtex, `player_give_cymbal_monkey`,
`claymore_setup`, `mod/_savequit_offhand.gsc:146-163`), but no held
semtex/monkey/claymore has gone through a save + resume cycle. Also unverified:
any map-owned offhand identity (time bomb, tomahawk, beacon, bouncing betty),
which the core deliberately records but omits from the replay unless a route
exists, surfacing as `offhand:<class>:<id>` — never a bare giveweapon
(`mod/_savequit_offhand.gsc:10-15`).

### 5.3 Emulated perks on waw2bo2 conversions (schema v8)

Since schema **v8** a save carries one more top-level row, `emulated_perks`
(type `optional_ids`, declared in `mod/_savequit_schema.gsc`): the perks a
waw2bo2 (B2W) conversion keeps outside the engine perk table, which
`getperks()` cannot return (research/emulated-perks.md §1). `null` = not
observed (no B1 marker `level.waw2bo2_compat_ready` at capture, every non-B2W
map, every v1-v7 save); `[]` = observed none; else the keys of
`player.waw2bo2_perks`. They are never mixed into `perks`. v6, v7, v8 and v9
(§5.5) are replayable; a v6/v7 save decodes the row as `null` (no migration,
the stored keys are not rewritten).

Replay runs the map's own purchase tail, resolved with `getfunction`:
`waw_setperk` (`maps/mp/waw/_waw2bo2_compat`) -> `perk_hud_create` ->
`thread perk_think` (`maps/mp/waw/_zombiemode_perks` for a `zombie_vending`
seller, `_zombiemode_perks_black_ops` for a `zombie_vending_black_ops` one),
never BO2 `give_perk`, in the irreversible phase after the reversible readback,
skipping an id the live table already holds; then the table must read back
equal to the saved list, with no emulated id in `getperks()`. Named outcomes
(`mod/_savequit_emulated_perks.gsc`), every refusal replays no emulated perk:

| Name | When |
|---|---|
| `emulated-perk-drift:<id>` (R1) | the live map's `waw_perk_emulated(id)` is false |
| `emulated-perks-no-b2w-marker` (R2) | saved ids, no B1 marker on the resumed map |
| `emulated-perk-vending-unresolved:<fn>:<id>` (R3) | no live trigger sells the id, or `getfunction` returns undefined for `waw_perk_emulated`, `waw_setperk`, `perk_hud_create` or `perk_think` |
| `emulated-perk-not-carried:<id>` (R4) | capture refusal: the live table is non-empty and the row cannot carry it (marker absent, or an id the codec cannot hold); no save is written |
| `emulated-perks-unknown` | a v6/v7 save resumed on a B2W map (omission, not a refusal) |
| `perk-retention-not-replayed:<asset>` | the resumed map's reward sets `player._retain_perks` (Moon, Shangri-La and Buried Easter-egg rewards, e.g. `zm_buried_sq.gsc:464`), captured as the `wonder_quest` flag `retain_perks`, never replayed, not a refusal |

DLC5 perma perks (`pers_upgrades_awarded`) have no save field: the map rebuilds
them from engine stats at connect; the save and the resume only note the
awarded keys in the diagnostic ring (`perma-perks save|resume: ...`).

### 5.4 Origins generators: `tomb.world` v1 in the power envelope (no schema bump)

Origins (`zm_tomb`, solo classic) saves its six generators as a map-owned
payload in the existing `power` row; the schema version is unchanged.

- `model` `"tomb.world"`, `version` `1`, `data` with exactly three keys:
  - `generators`: array of strings, a subset of the six registered names
    (`generator_start_bunker`, `generator_tank_trench`, `generator_mid_trench`,
    `generator_nml_right`, `generator_nml_left`, `generator_church`,
    `zm_tomb_capture_zones.gsc:330-345`), registration order, no duplicate;
    `[]` = observed, none held; never `null`.
  - `lost`: bool, copy of flag `generator_lost_to_recapture_zombies`.
  - `staffs`: the literal `"pristine"` (phase S1); any other value is a parse
    error, reserved for the staff lane as `tomb.world` v2.
- Single declaration: `mod/_savequit_tomb_format.gsc` (build/parse). Measured
  size: 225 bytes with six names and `lost=true` (`tools/lib/tomb_tests.py`
  T1); the store cap is 2048.
- No schema bump: the payload rides the existing `power` `map_state` row, so
  no row, codec type or fingerprint changes (highrise.world precedent).

Capture refuses, by name, every boundary that is not a stable checkpoint
(R1-R10: capture or recapture in progress, generator mid-state, unreadable
registry, Pack-a-Punch in use, Panzer alive or pending, any staff, gramophone
or Easter-egg progress). Restore refuses an Origins save without this payload
(R11 `tomb-save-predates-generators`) and a save holding a staff (R8).
Design: research/tomb.md (part C); evidence: research/RECON.md
"Origins generators implemented".

### 5.5 Mob of the Dead: afterlife, perk power, craftables and quest part (schema v9, `prison.world` v2)

Designs: research/prison.md (part A) (revision a4682f7, the afterlife and
the perk shockboxes), research/buildables.md (part C) (the shared
`_zm_craftables` layer) and research/prison.md (part B) (the Mob craft rows;
§9.1 the one Mob power model). One registry row,
`prison / zm_prison / zclassic / prison` (mode and location measured on the
stock registration, `zm_alcatraz_gamemodes.gsc:17`, `zm_prison.gsc:78-79`),
selects one adapter, `mod/_savequit_prison.gsc`; before it Mob ran on the
generic core and saved neither afterlife nor craftable state. Modules
`mod/_savequit_prison*.gsc` and `mod/_savequit_craft*.gsc`.

**No save in afterlife.** A ghost is never saved, whatever the transient
(entering, idle, being revived, leaving, expiring, final-flight ghost,
electric-chair ghost, corpse on the gondola): one capture refusal,
`refuse:prison-afterlife-ghost`, predicate G = `player.afterlife == 1`, or
`player.e_afterlife_corpse` defined, or `hasweapon("lightning_hands_zm")`. G
and C9 run in the **core** capture (`_savequit_capture::capture_state`) before
any row is read, keyed on `level.zombiemode_using_afterlife`, so the generic
adapter alone cannot write the pre-design ghost save (`points=0`,
`lightning_hands_zm`, no perk; design §2.3). The inter-round prompt is not
armed while G holds and a window armed alive is dropped when G starts; both
show `ROUND N NOT SAVED: IN AFTERLIFE`, the notice line a refused boundary
publishes.

**Schema v9.** One new top-level row, `afterlife`, type `optional_afterlife`:
`null` off an afterlife map and on every v1-v8 save, else exactly
`{"forever_solo":0|1,"round_offset":n,"deaths":n}` (`round_offset =
round_number - player.afterliferound`). No ghost field exists. Afterlives left
are the existing `solo_lives` row (`player.lives` is the afterlife count on Mob).
v6, v7, v8 and v9 pass the load gate; v1-v8 fingerprints are frozen (the codec
accepts revision 8 with the v8 fingerprint), a v9 payload under the v8
fingerprint is refused.

**One power model: `prison.world` v2.** The `power` row (no change to its
schema text) carries one envelope, declared once in
`mod/_savequit_prison_world.gsc`:

    {"model": "prison.world", "version": 2,
     "data": {"perk": <perk part>, "craft": <craft part>, "quest": <quest part>}}

`data` has exactly these three keys, all written by every capture. The parser
also reads the two older shapes of this model: v1 `{perk, craft}` (every Mob
save before the quest part; it resumes without the part and names
`prison-quest:save-predates-quest`) and the v1 `{craft}` alone (the
craftables lane's writer before the two lanes became one adapter): its craft
part replays and its boxes are named `prison:machines-unobserved`. No key,
`perk` alone, or a third v1 key never replays: a save without
`prison.world.craft` is refused by name, `craft-save-predates-craftables`
(below), and any other key set is `craft-bad-shape:prison.world data keys`.

- `perk` (`mod/_savequit_prison_format.gsc`, AL §5 data, unchanged):
  `{"iteration":n>=1,"boxes":{"sleight_on","electric_cherry_on","deadshot_on","doubletap_on","juggernog_on": 0|1},"others":[sorted ids]}`.
  `others` lists the lit non-perk, non-door boxes (gondola, laundry, tower,
  intro and cells, docks panel); they are named on resume, never replayed. At
  `iteration >= 2` (after the bridge return) the five boxes are saved at 1.
- `craft` (`mod/_savequit_craft_format.gsc`, buildables.md §C.7.1):
  `{"pieces": <17 letters>, "tables": <2 chars>, "keydoors": <0..31>}`.
  `pieces` holds one letter per row piece in table order (`F` floor, `H` held
  in the shared inventory, `C` crafted, `N` not spawned, only on the late fuel
  row and all-or-none). The identity of a piece is its row and its position in
  the stock registration order, never a runtime index. `tables` holds one char
  per open row (shield, acid kit): the index of its open table in origin order,
  or `-`. `keydoors` has bit n-1 set when key door n is open. The table is
  `mod/_savequit_craft_rows.gsc`.
- `quest` (`mod/_savequit_prison_format.gsc`, research/prison.md §C.5):
  `{"generator": 0..3, "wolves": <3 digits 0-6>, "gondola": 0|1|2,
  "brutus": [round_count, last_spawn_round, next_round]}`: the generator
  panels overloaded, the souls of each soul catcher in `level.soul_catchers`
  order, the gondola unpowered / powered at the roof / powered at the docks,
  and the Brutus tracker's three ints (`count == 0` iff `last == 0`,
  `last <= round`, `next >= 1`). On a v2 world the two gondola ids of
  `others` belong to this part and are not named by the perk planner.

Size: the craft part is 58 bytes at worst, the whole envelope 459 bytes with
the worst perk part (iteration 4, five boxes, eight `others`); a late Mob save
with it, 19 doors, 8 debris and the `afterlife` row serializes to 2444 bytes,
under the 6016-byte bank (§4.5; `test_t23_late_mob_payload_size_reported`).

**One replay slot, boxes then craft.** `plan_world` decides every refusal and
omission before the first mutation and installs one `plan.extension_power`
hook (`_savequit_prison::apply`), run once in the core power slot before doors
and debris. Power comes before the world and the key doors:

1. the perk boxes (AL §4.2 step 3): write `level.n_quest_iteration_count`,
   damage each box saved 1 and still off with `notify("damage", 1, level)` 1 s
   apart, never notify the reward (`unlock_all_perk_machines`,
   `intro_powerup_restored`), read back each box model and vending `power_on`;
   a miss is T-M, terminal, and the slot stops there;
2. the craftables (craft §6.3), through stock channels only, resolved by
   `getfunction` once the map key matched: `player_take_piece` per saved
   piece, the open-table prompt through the stub pointer, `player_craft`, the
   completion tail of `craftable_place_think` once in the same execution
   slice, the serve loop for a held shield, `open_custom_door_master_key` for
   each saved key door (door 5 before the steering pickup). Every craft is
   replayed before any hold (rule R0), so no held piece is consumed. Stats and
   voice are gated off and restored. A miss after the first mutation is
   terminal (`prison: craft-readback:<detail>`);
3. the quest part (prison.md §C.5.3): the first `generator` panels through
   `notify("damage", 1, level)` 0.1 s apart (the stock panel and main threads
   count them and set `generator_challenge_completed`); each fed wolf's
   `souls_received` and its stock `first_zombie_killed_in_zone` notify (the
   stock polls charge it and set `soul_catchers_charged`); a powered gondola
   through its roof box only; the three Brutus ints written. Every part is
   read back; a miss is terminal (`restore: prison quest readback (<detail>)`).

The solo carry needs nothing more: the stock already shares every Mob row piece
in solo (`is_shared = 1`, the plane through `is_forever_solo_game`), so several
pieces are held at once in one shared inventory; the mod writes only the
letters and replays them through the stock pickup.

**Afterlives HUD.** After the core's last `restore_solo_counters`, the
`extension_resync` hook calls `codesetplayerstateclientfield(player,
"player_lives", solo_lives)`, writes the v9 drain counters, and reads them back.

**Refusals**, each before the first mutation. Capture order: C9, G (core), C5,
C7, C8, C10 (adapter `capture_refusal`), then the rows, the craft capture
refusals inside the power slot. Restore order: V2, V3, V1, V5, #11, the
envelope, V6, then the craft refusals #5-#10.

| Name | Side | When |
|---|---|---|
| `refuse:prison-afterlife-unobservable` (C9) | capture | `lives`, `afterlife`, `afterliferound`, `afterlifedeaths` or `level.is_forever_solo_game` undefined |
| `refuse:prison-afterlife-ghost` (G) | capture, prompt | the ghost phase |
| `refuse:prison-final-flight` (C5) | capture | `level.final_flight_activated == 1` |
| `refuse:prison-trip-in-progress` (C7) | capture | `level.characters_in_nml.size > 0` or `player.on_a_plane == 1` |
| `refuse:prison-trip-reward-pending` (C8) | capture | flag `plane_trip_to_nml_successful` |
| `refuse:prison-power-unobservable` (C10) | capture | iteration undefined, not an int or < 1; perk box set not exactly the five ids; a model other than on/off; at iteration 1 a box model that disagrees with its vending `power_on` |
| `prison: refuse:craft-unobservable:zm_prison` | capture | the craftable registry is not the table, a key door struct is missing |
| `prison: refuse:craft-not-shared:<craftable>.<piece>` | capture | a row piece the stock does not share, or carried as a personal piece |
| `prison: refuse:craft-crafting:<craftable>` | capture | a 3 s hold in progress |
| `prison: refuse:craft-incoherent:<craftable>` | capture | letters, ledger, tables or the Mob implications disagree |
| `prison: refuse:prison-plane-away`, `prison-fuel-before-reset`, `prison-final-quest` | capture | plane boarded or away; fuel stub not matching iteration >= 2; a final-quest flag |
| `refuse:prison-quest-unobservable` | capture | generator, soul catchers, gondola or Brutus tracker unreadable |
| `refuse:prison-brutus-alive` | capture | `level.brutus_count > 0` |
| `refuse:prison-quest-in-motion` | capture | generator flag behind its count; a wolf eating or a charge/flag poll pending; gondola riding or powering up |
| `refuse:prison-afterlife-legacy-ghost` (V2) | restore | a saved `lightning_hands_zm`, or three null weapon slots on a v6-v8 save |
| `refuse:prison-afterlife-bad-shape` (V3) | restore | `afterlife` `{}`, a missing or extra key, `solo_lives` above the cap, `round_offset >= round`, negative `deaths` |
| `refuse:prison-afterlife-cap-mismatch` (V1) | restore | saved `forever_solo` differs from the live game |
| `refuse:prison-afterlife-live-not-settled` (V5) | restore | G on the live player |
| `prison: refuse:craft-save-predates-craftables` (#11) | restore | no `prison.world.craft`: every v6-v8 Mob save (`generic.switch` or `{}`), a `prison.world` with no key or `perk` alone, any other power model, including the afterlife lane's own pre-port `prison.perk_shockbox` saves. A full run and an empty one are indistinguishable |
| `prison: refuse:craft-bad-shape:prison.world <rule>` | restore | the envelope: version not the number 1 or 2, data not v2 `{perk, craft, quest}`, v1 `{perk, craft}` or v1 `{craft}` |
| `refuse:prison-quest-bad-shape` | restore | malformed `quest` part (keys, ranges, Brutus implications) |
| `refuse:prison-quest-live-not-fresh` | restore | live generator, soul catchers, gondola or Brutus already moved, or the Brutus tracker not running |
| `refuse:prison-machines-inconsistent` (V6) | restore | malformed `perk` part, a box at 0 with iteration >= 2, an unknown or unsorted `others` id |
| `prison: refuse:craft-bad-shape:<rule>`, `craft-live-not-fresh:<detail>`, `craft-live-mismatch:<detail>`, `craft-entry-unresolved:<fn>`, `craft-callback-unknown:<craftable>.<piece>`, `craft-world-not-ready` (#5-#10) | restore | the craft part or the live craftables world |
| `restore: prison perk power readback` (T-M) | terminal | iteration, a box or a machine does not read back |
| `prison: craft-readback:<detail>` | terminal | a craft replay step or the craft readback misses |
| `restore: prison lives readback` (T-L) | terminal | HUD, lives or drain counters do not read back |
| `restore: prison quest readback` | terminal | a generator, wolf, gondola or Brutus value does not read back |

**Named omissions** (load continues): `afterlife:grace-not-replayed` (save
taken in the 2 s REVIVED grace), `afterlife:round-deaths-unknown` (a v8
pre-merge `{craft}` save; every other v6-v8 Mob save is #11),
`prison:intro-powerup-restore-not-replayed` (iteration >= 2),
`refuse:prison-quest:quest_completed_thrice` (iteration >= 4),
`prison:brutus-lock:<vending target>` (a Brutus-locked machine at capture),
`prison:shockbox-unreplayed:<id>` (each `others` id),
`prison:machines-unobserved` (a pre-merge `{craft}` world: no perk part),
`prison:lives-hud-unverified` when the clientfield getter returns nothing on
the guest (design §11 measurement 2), `craft:floor-spawn-rerolled:<craftable>`,
`craft:reveal-not-replayed:<craftable>.<piece>`, `craft:shield-damage-reset`,
`craft:story-vo-may-play`, `prison-craft:fuel-cycle-projected`,
`prison-craft:dryer-rerun-hazard`, `prison-craft:key-pulley-not-replayed`,
`prison-quest:save-predates-quest` (a v1 world), `prison-quest:generator-panel-order`
(1-2 panels: the first n are lit), `prison-quest:tomahawk-pickup-again` (all
wolves charged: the room reopens, the tomahawk is picked up again),
`prison:gondola-docks-resumed-at-roof`, `prison:brutus-round-deferred` (a
Brutus round drawn for the saved round spawns one round later). Everything
else Mob keeps (docks gates, dryer, nixie and final quests, Blundergat
macguffins, spoon, Redeemer, cells; research/prison.md §C.6) stays
`map-private-state-unobserved:zm_prison`.

Deferred: `prison:brutus-lock:<table>` (PC §5.2, craftables-shared §5.1: a
craftable table Brutus locked at capture, `stub.is_locked`,
`_zm_ai_brutus.gsc:1801`; named, not refused). The restore cannot observe the
lock (a fresh world has none), so the name has to ride in the save; the
capture-note channel (`capture_notes`, `wonder_quest` flags row) is now in the
same adapter, but the table note is not written yet (notes/BACKLOG.md). Until
it is, a locked table comes back unlocked, lock and unlock cost dropped,
without the name. Origins rows arrive with the staff lane (S2); Origins keeps
R8.

Offline proof: `tools/lib/prison_afterlife_tests.py`,
`tools/lib/craft_tests.py` and `tools/lib/prison_quest_tests.py` (in
`tools/test_roundtrip`), the kill check
`tools/prison_afterlife_mutants.py`, `CraftMutationTests` and
`QuestMutationTests`. Not device
acceptance: measurements 1-4 of prison.md §A.11, the experiments of
buildables.md §C.9 and prison.md §C.8 remain. Evidence: research/RECON.md "Mob afterlife
implemented", "Mob craftables implemented", "Mob prison.world {perk, craft}".

### 5.6 Round pacing: Mystery Box, power-up drops, special rounds (schema v10)

**Schema v10.** One new top-level row, `pacing`, type `optional_pacing`, declared
in `mod/_savequit_pacing.gsc` (capture, format, plan, apply) and mirrored by
`valid_pacing` in `tools/lib/savequit_contract.py`. It is `null` on every v1-v9
save and otherwise exactly:

    {"box":   null | {"chest": id, "moves": n, "accessed": n, "ray": n|null, "tesla": n|null},
     "drops": null | {"increment": n, "index": n, "order": [ids]},
     "dogs":  null | {"next": n>=1, "count": n},
     "leapers": null | {"next": n>=1, "count": n}}

- `box`: the active chest by its entity id (`_savequit_ids::entity_id`, the
  door scheme), never `level.chest_index`: `treasure_chest_init` shuffles
  `level.chests` at load (`_zm_magicbox.gsc:86-88`, again on a move at `:717`). Then `level.chest_moves`,
  `level.chest_accessed` and the pity counters `pulls_since_last_ray_gun` /
  `pulls_since_last_tesla_gun` (`:599-605`). `null` with fewer than two chests,
  while `moving_chest_now` holds, or when two chests share the id.
- `drops`: `zombie_vars["zombie_powerup_drop_increment"]` as a whole number
  (start 2000, x1.14 per drop, `_zm_powerups.gsc:46,405`; `null` past 2e9) and
  the bag `zombie_powerup_array` with `zombie_powerup_index`
  (`get_next_powerup`, `:293-309`).
- `dogs`: `level.next_dog_round` and `level.dog_round_count`
  (`_zm_ai_dogs.gsc:311-347`), only where the tracker runs. `leapers`: the
  same pair for Die Rise's tracker, `level.next_leaper_round` and
  `level.leaper_round_count` (`zm_highrise_patch` `_zm_ai_leaper.gsc:540-565`,
  extracted 2026-12-10 into `artifacts/maps-pacing`).

**Replay** (`apply_restore`, after the spawn scalars, every extension): the
drop increment always; the bag and index only when the saved set equals the
map's registered set (else `pacing:drops-bag-differs`); each schedule only
when its saved next round is after the restored round (else
`pacing:dogs-pending` / `pacing:leapers-pending`: the tracker decides at
`between_round_over`); the box
by the stock pair `hide_chest()` on the chest drawn at load and `show_chest()`
on the saved one (`_zm_magicbox.gsc:284-331`), then the counters. A box that cannot be resolved
is named (`pacing:box-unresolved`, `-ambiguous`, `-absent`, `-not-stock`,
`-moving`) and left where the game drew it. A v6-v9 save names `pacing`.
Nothing here refuses a resume.

**Known limit.** `watch_for_drop` computes its first `score_to_drop` at
`begin_spawning`, in `round_start()`, before the resume seam (`_zm.gsc:3249`);
the first drop after a resume follows the stock gap, the later ones the saved
increment.

v6 to v10 pass the load gate; the v9 fingerprint is frozen like v6-v8. Size:
the late Mob save of §4.5 grows from 2460 to 2701 bytes with a box, a
five-entry bag and no special-round tracker (`bank_layout_tests`), under the 6016-byte
bank.

## 6. Non-goals for v1

- Co-op, Grief, turned.
- Mid-round saves.
- Gobblegum-like or per-map quest state beyond what the schema declares.
- Cloud sync, multiple profiles, save sharing.

## 7. Open questions

1. **Menu feasibility — closed for v1.** OAT 0.34.0 cannot build T6
   `.menu`/`.menulist` for T6 (loaders disabled in the pinned source); the phone
   loads frontend Lua from the game's zones only (four placement routes measured
   and ignored); `precachemenu` + `openmenu` register a name at runtime but still
   need the asset on the client; and no builtin on either target reads a
   direction, dpad or axis. v1 takes route D (§3.5). What remains open is the v2
   question: the cost and the update fragility of a native hook on the pause
   menu's Quit. Detail in `research/panel.md` (part H) and
   `research/input-and-quit.md` (part A).
2. **Map key for modded maps — candidate chosen, runtime acceptance open.** The
   candidate identity is `tolower(mapname)`. On the owned mobile DLC5 package
   its nine authored identities are fixed strings, not session IDs
   (`zm_asylum`, `zm_cosmodrome`, `zm_factory`, `zm_moon`, `zm_pentagon`,
   `zm_prototype`, `zm_sumpf`, `zm_temple`, `zm_theater`); all nine fit
   `[a-z0-9_]{1,64}` and their intersection with the seven stock BO2 base zones
   (`zm_transit`, `zm_transit_dr`, `zm_nuked`, `zm_highrise`, `zm_prison`,
   `zm_buried`, `zm_tomb`) is empty. The mod folder `dlc5` is unsuitable on its
   own — it is shared by all nine maps — and `level.script` is not established
   as a better identity by that inspection.

   **This is not accepted at runtime.** Static package content does not show
   what the port's native loader writes to `mapname` across two launches, nor
   when the integration first caches that value (`map_key()` reads its cached
   `level.sq_runtime.map` first, so a stale early cache is a failure even if a
   later dvar becomes correct). Three Android experiments decide the question: a
   first DLC5 launch on `zm_theater`, a cold relaunch of the same map, and a
   stock/DLC5 separation round trip; the ordered matrix then repeats for the
   other eight identities before catalogue-wide coverage is claimed. Procedure,
   probe source, expected values and the conditional fix estimate live in
   `research/dlc5.md` (part G).
3. **Cap / pruning** when many maps have saves. Proposal: keep all, prune
   oldest on write when above N (N=20). Needs a user decision later.
4. **Save file location** on PC and on Android, once the write primitive is
   confirmed.
5. **Localisation** of the three prompt options and the menu entry.
