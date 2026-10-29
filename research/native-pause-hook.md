# Native hook on the pause menu's Quit — feasibility (PC i386 + Android guest aarch64)

2026-10-29. Study for task `378bed41`. **No patch was applied, no byte written into
the game install, the Wine prefix, `storage/t6` or the APK.** Everything below is
read from the shipped binaries and the shipped Lua assets; the runtime experiments
are listed, not run.

This file owns the native-hook question only. The round lifecycle is owned by
`resume-sequence.md`, the GSC input surface and the pause context by
`gsc-input-and-pause.md`, the storage route by `storage-core-gsc.md`. It does not
re-argue `docs/SPEC-v1.md` §3.5 (route D for v1).

## Verdict

| Question | Answer |
|---|---|
| Is a native hook on the pause Quit possible? | **Yes on both targets** — the whole click path is in-module code, the Android guest is unstripped, the PC binding table is recoverable by pattern. |
| Is `CG_CloseInGameMenu_ClientHook` the intercept point? | **No.** It is the engine→LUI "close the menu" notification (`close_all_ingame_menus`), called while *closing* the menu. Hooking it observes every close, not the Quit decision. |
| Cheapest native shape | **No single-site shape works.** A `CL_Disconnect` hook (§3.2 Variant 1) cannot promise that the save precedes the stock `endround` branch, and `CL_Disconnect` carries no intent. The minimum viable native shape is Variant 2: `LUI_CoD_LuaCall_SendMenuResponse` + a save-flush handshake, 2 sites (3 with the watchdog tick). |
| Full-UX shape (save + straight to menu, no score pass) | **2–3 patch sites per target**: `LUI_CoD_LuaCall_SendMenuResponse`, `LUI_CoD_LuaCall_Exec`, one per-frame tick. Guest: `SendMenuResponse` is an **8 B pointer swap in file data** (relocation addend + slot, zero `.text`); `Exec` and the tick are `.text` patches (4–16 B each). PC: 7–14 B of `.text`. Plus ~0.6 KB of cave per target. |
| Can GSC run during the pause? | **No frame signal reaches the server thread while paused; the VM itself is observed in E1.** `wakeServerEvent` (`0x40e0890`, GOT `0x1903288`) has exactly one `SetEvent` site in the binary, `SV_FrameInternal+0x170` (`0x51f684`); `SV_Frame` (`0xf7af58`) reaches `SV_FrameInternal` only when `SV_CheckPaused` (`0xf78fd0`) returns 0 (`0xf7b0b4`) and otherwise calls `SV_WaitServer`, whose only `SetEvent` is on `allowServerNetworkEvent` (`0xf7d700`). The block that calls `SV_RunFrame` (`0x526e3c`) is reached from one site, `0x527958` inside `SV_ServerThread`, and no `jq*` path reaches it. Whether the thread loop gets to `0x527958` without the wake is not established — §4.1, E1. |
| Does `cl_paused = 0` resume the game by itself? | **Unknown, and not by itself.** The paused thread parks in `WaitForSingleObject(serverNetworkCompletedEvent, -1)`; no site on the unpause path signals that event. See §4.1 and E1. |
| Recommended first step | **Test the Lua asset route first** (§5.2). It needs 0 native bytes, and the Android loader tries mod Lua before stock Lua. |

Overall: **feasible with reservations, and not recommended as the first v2 step.**
The blocking reservations are not the code (which is small) but the packaging
(re-signing the APK for Android), the per-release re-finding of two or three
functions on a stripped PC binary, and the unproven resume of a paused frame
(§4.1, E1).

## 1. Targets, digests, method

| Target | Path | Identity |
|---|---|---|
| Android guest | `/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf` | AArch64 ELF32, symbols, SHA-256 `6addeabea61ded13dc3b33a82197f287d29288e0a39549886530a50876925c71` |
| PC client | `…/Plutonium/games/t6zm.exe` | PE32 i386, stripped, SHA-256 `2aff340f22f0c68bf46511c7bbc6167e4bb84524817f54cae08e8f60e6f9afc3` |
| Pause menu Lua | `ui_mp/t6/hud/class.lua` from PC `zone/all/patch_zm.ff` | 12 625 B, SHA-256 `8fa4bcf2d49d98a0f35b9fbdfd938f0133e0ed23ac9c1307c6f626faed75b921` |
| Leave-game popup Lua | `ui_mp/t6/hud/endgamepopup.lua` from the same FF | 6 767 B, SHA-256 `223520f1bfd4d34a9eeb35dadeb7d60cce1e70e4b76b647cc48d09bbcf92958d` |
| In-game menu framework | `ui_mp/t6/hud/ingamemenus.lua` | SHA-256 `6d9f2ef8b766ad9d3a7940202489871553762c73344ffb804deb4b41105395df` |

Method. Guest: `nm -S -C` for symbols, `llvm-objdump -d` for bodies, and a
relocation scanner over `.rela.dyn` to resolve GOT slots (a 32-bit PIE: every
global is reached as `ldr wN,[GOT+off]; ldr wN,[xN]`). **Symbol names in the guest
are heuristic**, not original: the ELF is a recompilation and carries
`ghidra_engine_tls_array` (`0x288f0c`), while the function labelled
`SV_InitSnapshot` (`0xf7b264`) is the frame handshake. Every claim below is tied
to an address and a body; treat the names as labels. PC: `objdump -d -M intel`,
plus a scan of the LUI binding-registration function for the
`push <func>; push <name>; call 0x97e290` pattern, which yields name→address
pairs without symbols. Lua: OAT 0.34.0 Unlinker on `patch_zm.ff`, then the string
table of the compiled chunks (Havok Script bytecode, `LuaQ` magic — `luac5.1`
rejects the header, so no decompilation was possible; conclusions that depend on
call *order* are marked as inferred).

The Lua assets are the PC data files, which is also what the phone reads: the
APK carries no game data (`RECON.md` §1.2, the port consumes the PC folder).

## 2. The interception point

### 2.1 Correction: the documented hook is the wrong end of the chain

`CG_CloseInGameMenu_ClientHook` (guest `0x101d118`, 0x98 B) does one thing:

```
0x101d118  stp x29,x30,[sp,#-0x30]! ; mov x29,sp
0x101d128  bl Com_LocalClient_GetControllerIndex
0x101d134  bl LUI_CoD_GetRootNameForController
0x101d158  bl LUI_BeginEvent        ; event name .rodata 0x17716a8 = "close_all_ingame_menus"
0x101d190  bl LUI_SetTableInt       ; key .rodata 0x1771578 = "controller"
0x101d1a0  bl LUI_EndEvent
```

It is the **engine → LUI** notification that the in-game menu is being closed.
Its only caller is `CG_DeployServerCommand` (`0x5d1678`, call site `0x5d1fd0`),
i.e. it fires on the server command that closes the menu, not on the button that
quits.

The PC build has no single-function twin: the same event is emitted from two
inline call sites that resolve the name `close_all_ingame_menus` (VA `0xc40cd8`,
the only two references in the exe) and then call a shared LUI helper:

```
0x404659  push 0xc40cd8 / call 0x64d990 / push eax / call 0x425ba0   (deploy-command path)
0x5d2b4d  push 0xc40cd8 / call 0x64d990 / push eax / call 0x425ba0   (UI_SetActiveMenu case 0x19)
```

So on PC the event name is resolved at the call site instead of inside a hook
body; the meaning is identical, and hooking either site would still observe a
menu *close*, including the one our own patch causes — useless as a trigger and
actively confusing.

### 2.2 The real chain, from the button to the engine

The in-game pause menu is LUI. `ui_mp/t6/hud/class.lua` builds the menu
`ingameClassMenu` and titles it `MPUI_PAUSE_MENU` (title string at chunk offset
`0x2671`); it inherits `CoD.InGameMenu` and `Class.PrepareClassButtonList` adds
the rows. The quit row is labelled `MENU_END_GAME_CAPS` / `MENU_LEAVE_GAME_CAPS`
and its handler is `EndGameButtonPressed` → `openPopup("EndGamePopup")`.

`ui_mp/t6/hud/endgamepopup.lua` is the confirmation popup
(`MPUI_END_GAME2`, `MENU_QUIT_GAME`, `CoD.EndGamePopup`). Its Yes button calls
`FinishEndGame`, whose string table (in constant order) contains, in this order:

```
CoD.isRankedGame / Engine.isHost / Engine.SendMenuResponse
  controller, "popup_leavegame", "endround"
UIExpression.InPrivateParty / PrivatePartyHost / PrivatePartyHostInLobby
Engine.UpdateStatsForQuit
Engine.Exec   controller, "disconnect"    ("xstopallparties" on the party branch)
Engine.GameModeSetMode / SessionModeSetPrivate / xstartprivateparty
```

So the click resolves to three engine calls, in this order (order inferred from
the constant table and from the fact that a `disconnect` would end everything;
see Unverified):

1. `Engine.SendMenuResponse(controller, "popup_leavegame", "endround")`
2. `Engine.UpdateStatsForQuit(controller)`
3. `Engine.Exec(controller, "disconnect")`

Call 1 is the one that reaches GSC. Call 3 is the one that leaves the game.

### 2.3 Where each call lands

| Lua call | Guest | PC | What the body does |
|---|---:|---:|---|
| `Engine.SendMenuResponse` | `0x1091cd4` (0x264) | `0x96fe30` | Scans server configstrings `0x80a..0x829` for the menu name (`I_stricmp`), then `Cbuf_AddText(localClient, va("cmd mr %i %i %s", idx, response))` (guest fmt `0x179a408`, `Cbuf_AddText` `0x8d6094`; PC fmt `0xc1a154`, `Cbuf_AddText` `0x6b9d20`). Same body both targets. |
| `Engine.Exec` | `0x10818a8` (0x128) | `0x96d560` | `Cbuf_AddText(localClient, cmd)` then `Cbuf_AddText(localClient, "\n")` (guest literal `0x1791db0`; PC `0xc372d0`). |
| `Engine.UpdateStatsForQuit` | `0x106b6ac` (0xb0) | `0x978590` | **No-op offline.** Returns 0 unless `LiveIsOnlineModeEnabled()` **and** (`GameModeIsMode(6)` or `GameModeIsMode(0)`) **and** `LocalClientIsBeingUsed()`. In solo offline zombies it never reaches the seam call. |
| `Engine.SetDvar` | `0x1068398` | `0x96d6b0` | dvar write by name (used by the Lua to clear `cl_paused` on close). |
| `Engine.SetActiveMenu` | `0x10700c0` (entry; its `bl UI_SetActiveMenu` is at `0x1070178`) | `0x96f600` | → `UI_SetActiveMenu` (see 2.4). |
| `Engine.CanPauseZombiesGame` | `0x1070188` | `0x976700` | → `Com_SessionMode_CanPauseZombiesGame`. |

PC addresses come from the binding-registration function at `0x4d8470…0x4da1xx`
(`push func; push name; call 0x97e290`); each pair below is that scanner's output
and can be re-derived after an update without symbols:

```
0x4d895c  "Exec"            0x96d560     0x4d8e96  "SendMenuResponse" 0x96fe30
0x4d896b  "ExecNow"         0x96d5f0     0x4d8ec3  "SetActiveMenu"    0x96f600
0x4d8989  "SetDvar"         0x96d6b0     0x4d9f28  "CanPauseZombiesGame" 0x976700
0x4da105  "UpdateStatsForQuit" 0x978590
```

Call 1 therefore becomes the console line `cmd mr <index> endround`, executed by
`Cmd_MenuResponse_f` (guest `0xa1f818`), which **only creates** an entity script
thread (`Scr_ExecEntThreadNum`, entry `0x920b3c`, call site `0xa1fc58`, after
`Scr_AddString` of the two arguments) and returns. That is the only part of the
click that GSC can see today, and the thread carries the stock `"endround"` branch
(`_zm_gametype.gsc:1661`): `gamehistoryplayerquit`, `add_weighted_down`,
`closemenu`, `closeingamemenu`, `level.host_ended_game = 1`,
`freeze_players(1)`, `level notify("end_game")`. Nothing of that body runs at
menu-click time: it runs when the VM next executes a frame, i.e. after the
unpause — which is exactly the constraint of §4.1, and the reason Variant 1
cannot bound when the save happens relative to it (§3.2).

### 2.4 Who decides to leave, and what it reads

`Engine.Exec("disconnect")` is only a command-buffer push. The stack below it:

| Layer | Guest | PC | Reads |
|---|---:|---:|---|
| command buffer | `Cbuf_AddText 0x8d6094` → `Cbuf_Execute 0x8d6374` | `0x6b9d20` | text + local client |
| console command `disconnect` | handler not located on either target (see Unverified) | — | — |
| client teardown | `CL_Disconnect(unsigned, bool)` `0x8b3e54`, 0xaa0 B, 14 callers | not located (stripped, no string) | `cls` state array (stride `0x458`, flags `&2`), `clc.demoplaying`, Steam user, cinematic, session data, then `SV_Shutdown` |
| process exit (other button) | `Com_Quit_f 0x8f8d7c` | — | **reads `svs+0x2fc`** at `0x8f8e40`; if paused it skips queueing `"quit"` and only sets the quit flag |

`CL_Disconnect` is the function that decides how the local client leaves: it is
the same entry used by `Com_Quit_f`, by `Com_ShutdownInternal`, by
`CL_LocalClient_SetActive` and by party code. It does not read a "should I quit"
flag — the *intent* is carried entirely by the console string. That matters for
the patch: there is no state to flip, only a call to divert.

Pause state, which the design has to manipulate:

| Piece | Guest | PC |
|---|---:|---:|
| open the pause menu | `CL_ToggleMenu 0x8b5438` → `UI_SetActiveMenu(client, 3)` at `0x8b551c`, gated by `CL_ShouldAllowInGameMenu 0x8b52ec` | (same function family; pause block at `0x5d28c0` in `0x5d2780`) |
| dispatcher | `UI_SetActiveMenu 0x100e884` (tail call) → `CL_Client_UI_SetActiveMenu 0x101e4a4` | `0x5d2780` (same pause block: `call 0x457df0`, compare `0x19`, store `+0x21d0` — structural match, no symbol) |
| "may I pause" | `Com_SessionMode_CanPauseZombiesGame 0x8eefc4` (session-mode flag `&0x10`, two dvars, session state) | `0x457df0` |
| pause on | `cl_paused` dvar object `0x1bd9420` (GOT slot `0x19017c0`), set to 1 by `Dvar_SetIntFromSource 0x9a7f64` at `0x101e908`, then `CL_ForceNewSnapshots` | same dvar, same idea |
| pause off | `UI_SetActiveMenu(client, 0)` branch at `0x101e720`: **guard `[uiInfoArray+0x14f4] > 0`** (`0x101e724`, `b.gt 0x101e738`), else `return 0` at `0x101e734` without touching the dvar; then `Key_RemoveCatcher(client,-9)`, **`cl_paused = 0`** (`Dvar_SetIntFromSource` at `0x101e758`), `Menus_CloseAll 0xfd5110` | — |
| server side | `SV_Frame 0xf7af58` → `SV_CheckPaused 0xf78fd0`; that function reads `cl_paused` and **writes the `sv_paused` dvar** (dvar object `0x3c691c4`, GOT slot `0x1900ef8`): 1 when pausing is allowed, 0 when more than one client is paused or `CanPauseZombiesGame` is false | `sv_paused` **string absent from `t6zm.exe`** (`strings \| grep -x` = 0), only `cl_paused` |

So pause is a client dvar (`cl_paused`) which the engine derives `sv_paused`
from, every `SV_Frame`.

The `client+0x14f4`-style guard deserves a word. In `CL_Client_UI_SetActiveMenu`
the pointer at `[sp,#0x28]` is **`uiInfoArray`** (GOT slot `0x19063b8` →
`0x40bf968`), i.e. the per-local-client UI context, and `+0x14f4` is a counter
that `Menus_FindIndexByHash 0xfd5cd8`, `Menus_CloseAll 0xfd5110`, `Menu_PaintAll
0xfd3688`, `UI_KeyEvent 0xfbe260` and `UI_Refresh 0xfbf224` all read — the menu
count of the context, in this reading. So "close the menu to unpause" silently
does nothing when that count is already 0. Any hook that calls
`SetActiveMenu(c, 0)` must check the return value (0 means "no menu was open,
`cl_paused` untouched") instead of assuming the unpause happened.

### 2.5 The stock screen the spec wants to avoid

Two different things produce what the user sees after a stock Quit:

- the GSC `"endround"` branch (death stat, weighted-down, freeze, `end_game`
  notify), reached through `Cmd_MenuResponse_f`;
- `Engine.UpdateStatsForQuit`, which writes a **quit loss stat** — but only
  online/ranked (`0x106b6ac` gate above), so a no-op in solo offline.

The `end_game` notify is what drives the game-over sequence in `_zm.gsc`.
Whether a *visible* score summary is drawn before the disconnect is not settled
statically (see Unverified). What is settled is that the whole branch runs before
the client leaves, and that a patch which never emits `cmd mr … endround` cannot
show it.

## 3. What a patch should expose to GSC

### 3.1 Not a new builtin

GSC already has everything the handshake needs, so no builtin table row has to be
added (which would be the expensive, fragile shape: new name string, new handler,
patched table bounds — 3 more sites and a size check).

| Direction | Primitive already in the binary | Cost |
|---|---|---|
| native → GSC | `Scr_NotifyLevel(unsigned int)` `0x923914` (body: `Scr_NotifyId<...>(0, level, id, 3)`) plus `SL_GetString(char*, unsigned int)` `0x912260` to intern `"savequit_quit"`; or reuse the existing `Cmd_MenuResponse_f` path | ~20 B of code (`adrp`+`add` of the new string in `.rodata`, `mov w1,#0`, `bl SL_GetString`, `mov w0,w0`, `bl Scr_NotifyLevel`), plus the string bytes themselves |
| GSC → native | `setdvar` (server builtin, guest `0x79a120`) writing `sq_quit_ready`; native reads it with `Dvar_GetInt 0x9a657c` | 0 B (existing builtin) |
| GSC → quit | `cmdexec("disconnect")` — the Plutonium extension `scrpluto_cmdExec` `0x90b82c` is exactly: `Scr_GetString(0)` → `_snprintf(buf[0x400], 1022, "%s", arg)` (fmt `0x11da650`) → `buf[0x41e]=0` → `scrcustom_cat(buf, 1024, "\n")` (`0x11dac38`) → `Cbuf_AddText(0, buf)` (`0x8d6094`) | 0 B (existing builtin) |

That last one is the useful find: GSC can push `disconnect` into the same client
command buffer as `Engine.Exec`, so the mod can perform its own quit once the
save is committed. No second native builtin, no second Lua binding.

The handshake needs one more leg than the table shows: **the ack must mean
"durable", not "handed to the writer"**. `writeconfig` (the v1 route) is a config
rewrite whose flush behaviour is still `Unverified` in
[save-format-v1.md](save-format-v1.md); until an experiment shows that returning
from the command implies the bytes are on disk, the native side must key on a
GSC-set dvar that the mod writes *after* it has re-read its own file (or after a
second `cmdexec` returns), not on the first `setdvar` it sees. §4.2 step 5 is
written that way.

### 3.2 The patch shapes, with byte counts

**Variant 1 — one site on `CL_Disconnect`, "save then quit". Not viable as it
stands; keep it as the failure case to recognise.**

The idea was: hook `CL_Disconnect` (guest `0x8b3e54`; PC address not located, see
Unverified), hold the first call, unpause, notify GSC, and let the second call
(the one the mod makes after writing) through.

Three things break it, all established elsewhere in this document:

1. **The stock branch has already been *queued*, not run** (§2.3):
   `Cmd_MenuResponse_f` only calls `Scr_ExecEntThreadNum` (entry `0x920b3c`,
   call site `0xa1fc58`), so by hook time the `endround` thread *exists* but none
   of its body has executed — the VM is paused (§4.1). After the unpause, that
   thread (`level.host_ended_game = 1`, `freeze_players(1)`,
   `level notify("end_game")`) and our `savequit_quit` thread are both runnable,
   in no established order. A save written at that point can capture the frozen,
   post-`end_game` state that the spec wants out of the save. The death stat
   (`gamehistoryplayerquit`) is queued the same way; `UpdateStatsForQuit` really
   is a no-op offline (`0x106b6ac` gate), but that is the only part that is
   harmless.
2. **`CL_Disconnect` has no intent flag** (§2.4): 14 callers, the intent is
   carried only by the console string. A "first call wins" static flag therefore
   fires on a map change (`SV_MapRestart`/`CL_ConnectFromParty` paths), on
   shutdown (`Com_ShutdownInternal 0x100e250`, which calls `CL_Disconnect` then
   waits on the server events) and on any error teardown — spurious saves, and
   the wrong state.
3. **A swallowed quit with no answer hangs the client**: if the mod thread errors
   or is not loaded, the `endround` response was consumed, nothing re-issues the
   disconnect, and the player sits in a paused world with the button dead. The
   bounded-wait tick that Variant 2 carries is *not* in Variant 1's design.

A correct discriminator would have to read the intent, not the call count:

- hook `Cbuf_AddText 0x8d6094` (131 `bl` sites reach it, read-only filter)
  and set `sq_pending` when the pushed text is exactly `disconnect`; the prologue
  is `stp x29,x30,[sp,#-0x40]!` (4 B, clean `b` site) — or
- set `sq_pending` from the `LUI_CoD_LuaCall_Exec` intercept, i.e. borrow
  Variant 2's second site.

Either way Variant 1 is no longer a one-site shape, and it still cannot stop the
`endround` thread from running first. **It is therefore not a cheaper fallback**;
it is the shape to reject. E3 measures the Variant 2 side only; nothing in the
plan below tests whether the Variant 1 race is benign, and that is deliberate:
accepting a race that decides whether the save is pre- or post-freeze is not a
shipping criterion.

**Variant 2 — two or three sites, full UX.**

| Site | Guest | PC | Why |
|---|---:|---:|---|
| `LUI_CoD_LuaCall_SendMenuResponse` entry | `0x1091cd4` | `0x96fe30` | if `menu=="popup_leavegame" && response=="endround"`: swallow, unpause, notify GSC, return 0. No `cmd mr`, so the stock `endround` branch never even gets queued — this is the site that buys the guarantee Variant 1 lacks. |
| `LUI_CoD_LuaCall_Exec` entry | `0x10818a8` | `0x96d560` | swallow the `"disconnect"` that the same Lua function queues right after; the real one comes from GSC. Also the natural place to set `sq_pending`, since it is the only caller of this binding with that string. |
| per-frame tick (optional) | `Com_Frame_Try_Block_Function 0x1020b14` (or `CL_Client_Frame 0x100dac8`) | to locate | watchdog: if the ack dvar stays 0 after N frames, disconnect anyway (save lost, no hang). Can be replaced by a bounded wait *inside* the `SendMenuResponse` hook only if that thread is allowed to sleep — it is the client thread, so a sleep there freezes the client; prefer the tick. |

Byte accounting:

| Target | Site patch | Trampoline / cave |
|---|---|---|
| Guest, `SendMenuResponse` | **8 B of file data, zero `.text`**: the `.rela.dyn` addend at file `0x17ed7c` and, for safety, the slot word at file `0x18f32e0` (both currently `0x1091cd4`). The loader writes `base + addend` into `[0x19032e0]`, so the addend is the value that survives (§5.1). | none: the swapped pointer goes straight to the trampoline, no prologue to replay and no ±128 MB reach constraint. |
| Guest, `Exec` | 4 B per site if a `b` (±128 MB) reaches a cave — whole `.text` is 0x18e000–0x1178960, and a segment after `.bss` (0x48dfcb4) is ~64 MB away, so yes. Or 16 B per site (`ldr x16,#8; br x16; .quad target`) if the cave has no fixed place. Its address is built inline at `0x108a1cc` (`adrp 0x1081000` + `#0x8a8`), not through a pointer slot, so no swap is possible here. | ~64 B per site (replay `stp x29,x30,[sp,#-0xNN]!; mov x29,sp; …`, then `b back`), plus ~150 B of handshake/state. |
| Guest, tick | 4–16 B of `.text`, same two shapes as `Exec`. | shares the cave and the handshake block. |
| PC | 7 B per site at `0x96fe30` (`53 55 56 8b 74 24 10`, replay 7 B, resume `0x96fe37`) and at `0x96d560` (`56 57 e8 …`, the 5-byte `E9` splits the `call` at `0x96d562`, so the aligned patch is 7 B, resume `0x96d567`). | ~40 B per site; free executable space exists in `.conceal` (VA `0xb50000`, size 0x12db4) and in `0xCC` padding runs (longest measured: 221 B at `0xb41623`, `0xb3c923`). |

Totals: **Variant 2** = 8 B of file data (guest `SendMenuResponse` swap) + 4–16 B
of overwritten `.text` per remaining site (guest `Exec`, guest tick, PC `Exec`,
PC tick) + ~0.6 KB of cave per target. So 16–40 B on the guest (8 B of data plus
8–32 B of `.text`) and 7–14 B on PC; only the `.text` patches need a prologue
replay and the instruction-boundary re-check on every update.


Guest `.text` contains **no run of zero bytes longer than 3** (measured over the
whole 0xfea960-byte section, longest run at text+0xd768), so the guest cave cannot
be found in place; it must be appended (new `PT_LOAD`) or carved out of a function
that is provably dead in this build — another reason the Android side is
packaging work, not just code.

## 4. The safe execution order

### 4.1 Why nothing can run during the pause

Verified on the guest. The previous version of this subsection answered with the
`SV_RunFrame` byte gate and the job pump; both were the wrong level. The
evidence that matters is below:

```
SV_Frame (0xf7af58)
  0xf7b0a4  bl SV_CheckPaused           ; reads cl_paused, writes the sv_paused dvar
  0xf7b0b8  bl SV_WaitServer            ; paused   -> no wakeServerEvent, no game frame
  0xf7b0c8  bl SV_FrameInternal         ; unpaused -> 0x51f514
SV_FrameInternal (0x51f514)
  0x51f668  com_inServerFrame = 1
  0x51f684  SetEvent(wakeServerEvent)              ; the ONLY SetEvent on this event
  0x51f6a4  SetEvent(allowServerNetworkEvent)
SV_RunFrame (0xf7cabc), reached from the block at 0x526e3c (bl at 0x526e48),
itself reached only from 0x527958 inside SV_ServerThread
  0xf7cbd8  ldrb w0,[svs,#0x2fc] ; skip when non-zero
  0xf7cbf0  bl G_RunFrame(level.time)
G_RunFrame (0xa40438) — exactly one caller (0xf7cbf0)
```

The `svs+0x2fc` byte has exactly one writer in the whole guest binary,
`SV_Shutdown` (`0xf739f0`, clearing it); no setter was found, so the byte gate is
probably legacy and the *effective* gate is `SV_Frame`'s choice. `Com_Quit_f`
reads the same byte (`0x8f8e40`) for the same reason.

**Correction to the previous version of this section.** It said `SV_WaitServer`
"polls with a 0/1 ms wait, it is not blocked forever". That was wrong. The body
(`0xf7d6a8`, 0x114 B) is a two-event handshake:

```
0xf7d6b0  ldr w0,[com_inServerFrame]; if 0 -> return (0xf7d6c0)
0xf7d6cc  com_inServerFrame = 0
0xf7d6d0  WaitForSingleObject(serverNetworkCompletedEvent, INFINITE)   ; 0xf7d6e0, w1 = -1
0xf7d6e4  ResetEvent(allowServerNetworkEvent)
0xf7d6fc  sv+0x11 = 0
0xf7d700  SetEvent(allowServerNetworkEvent)
0xf7d710  loop: r = WaitForSingleObject(serverCompletedEvent, jqAreJobsQueued(0) ? 0 : 1)
0xf7d7a8    while r != 0 { Com_CheckSyncFrame(); jqAssistWithBatches(0x52bb9c); }   ; 0/1 ms only here
```

Globals, resolved through the GOT slots the body uses (`slot -> pointee`), with
the `symtab` names as labels:

| Global | Address | GOT slot | Signal / wait sites |
|---|---:|---:|---|
| `serverNetworkCompletedEvent` | `0x3b594a0` | `0x1901b94` | SetEvent: `SV_RunEventLoop+0xb8` (`0x52620c`), job-table lambda E2 (entry `0x526c20`, `SetEvent` at `0x526c38`), `SV_SpawnServer` (`0xf74a1c`), the `0x7c`-B helper at `0xf7b264` (`SetEvent` at `0xf7b2a8`, called from `SV_MapRestart` at `0xf5d48c`). ResetEvent: `SV_RunEventLoop+0x84`. Wait: `SV_WaitServer 0xf7d6e0`, `Com_SyncThreads 0x100dfd8`, `Com_ShutdownInternal 0x100e278` — all INFINITE. |
| `allowServerNetworkEvent` | `0x1ad93dc` | `0x1907514` | SetEvent: `SV_FrameInternal+0x184` (`0x51f698`), `SV_SpawnServer`, the same helper, `SV_WaitServer` itself, `Com_SyncThreads`, `Com_ShutdownInternal`. Wait: `SV_RunEventLoop 0x526174` (INFINITE). |
| `serverCompletedEvent` | `0x3b5949c` | `0x1906b08` | SetEvent: job-table lambdas E1 (entry `0x526bfc`, `SetEvent` at `0x526c50`) and E26 (entry `0x526f00`, `SetEvent` at `0x526f0c`), `Sys_Error`. ResetEvent: job-table lambdas, `SV_SpawnServer`, the helper. Wait: `SV_WaitServer`'s loop, `DB_Thread`, `Sys_DatabaseCompleted`, `DB_StopServerThread`. |
| `com_inServerFrame` | `0x1d050a8` | `0x1904e38` | read/written only by `SV_WaitServer` and `SV_ClearServer` (`0xf6de20`), `SV_FrameInternal` (`0x51f668`). |
| `wakeServerEvent` | `0x40e0890` | `0x1903288` | **SetEvent: exactly one site, `SV_FrameInternal+0x170` (`0x51f684`).** ResetEvent: `0x526bcc` and `0x526ef4` (server-thread blocks), `SV_SpawnServer` (`0xf749ec`), the restart helper (`0xf7b278`). Wait: four sites inside `SV_ServerThread` (`0x527408`, `0x527568`, `0x527614`, `0x527b3c`). This single-writer property is the load-bearing fact of §4.1: no code on the paused path can wake the server thread. |

Note on the wording: the "job-table lambda E1/E2/E5/E19/E26" names in the
disassembly are `_ZZ15SV_ServerThreadjENKUlvE*` blocks — inline code blocks of
`SV_ServerThread`, each invoked by a `reg_capture` wrapper, not entries of a job
queue. The names are the recompiler's, and the earlier "job-table" phrasing in
this document came from them.

Two consequences, and they are the substance of deliverable #3:

1. **Writing `cl_paused = 0` signals nothing.** No instruction on the unpause
   path (`CL_Client_UI_SetActiveMenu 0x101e4a4`, `cl_paused` write `0x101e758`,
   `UI_SetActiveMenu 0x100e884`, `Dvar_SetIntFromSource 0x9a7f64`) touches either
   event; the writers are all on the `SV_`/net/init side, and the only wait that
   matters to a paused `SV_Frame` is
   `WaitForSingleObject(serverNetworkCompletedEvent, INFINITE)`. The pause write
   changes what the *next* `SV_Frame` iteration would do; it does not release the
   one that is parked.
2. **`G_RunFrame` runs inside the server thread, in a block reached from one
   site — not in a job pumped by `jqAssistWithBatches`.** `SV_RunFrame`
   (`0xf7cabc`, `bl G_RunFrame` at `0xf7cbf0`) is reached from the block at
   `0x526e3c`, whose only caller is the `reg_capture` wrapper `0x528738`, itself
   called only from `0x527958` inside `SV_ServerThread` (`0x526f24`): one `bl`
   site in the whole `.text`. The `jq*` layer pumps jq batches (physics,
   `r_add_*` callbacks); no `jq*` path reaches `0x526e3c`. Corrected from the
   previous version, which called this block a job dispatched by the pump.
   What gates it is the thread's own loop, and the pause acts one level upstream:
   `wakeServerEvent` (`0x40e0890`, GOT `0x1903288`) has exactly one `SetEvent`
   site in the binary — `SV_FrameInternal+0x170` (`0x51f684`) — while the paused
   branch of `SV_Frame` calls `SV_WaitServer`, which never signals it. Whether
   the loop can still reach `0x527958` on a timed-out wait (the wait at
   `0x527408` uses a 0 ms timeout and the code continues past it) is **not
   established**: E1 logs `level.time` and a frame counter to settle it. Do not
   read this paragraph as proof that the VM is frozen; read it as proof that
   nothing *signals a frame* while the pause holds.

Naming caveat, because it bites: this guest ELF is a **recompilation**, and its
symbol names are heuristic. Evidence: `ghidra_engine_tls_array` (`0x288f0c`) is
called from `SV_RunEventLoop`, and the `0x7c`-byte function labelled
`SV_InitSnapshot` (`0xf7b264`) is the frame handshake (ResetEvent/SetEvent/`sv+0 =
2`), called only by `SV_MapRestart`. Every claim above is therefore tied to an
address and a body; the names are labels, not ground truth.

Consequences that shape the design:

- the GSC VM is driven by `G_RunFrame` (the `VM_Resume` sites at `0xa40fb0` and
  `0xa4132c`), which only runs inside the server thread's frame block;
- a LUI binding runs on the client thread, inside the client frame;
- therefore the notification cannot be delivered "during" the pause and expected
  to run: the pause must be cleared and the event handshake must advance before
  the VM resumes. Whether clearing `cl_paused` is *sufficient* for that second
  part is **not established here** (§ Unverified, E1). Design the order so that
  it does not depend on the answer: the native side must observe the resume (a
  `level.time`/frame-counter value that moved) before it treats the save as
  started, and must be able to give up if no resume is observed.

### 4.2 The order that writes before quitting

The order below is the only one that does not rely on an unproven wake-up; the
steps that are conditional are marked.

1. **The click is intercepted** (client thread, inside the
   `LUI_CoD_LuaCall_SendMenuResponse` hook). The stock `cmd mr … endround` is
   dropped — this is what keeps the `endround` thread out of the picture
   (§2.3) — and `sq_pending` is set. Nothing is saved yet.
2. **Unpause, and check that it happened**: `UI_SetActiveMenu(localClient, 0)`
   (`0x100e884` → `0x101e4a4`). The branch is guarded at `0x101e724` by
   `[uiInfoArray+0x14f4] > 0`; when that counter is 0 the function returns 0 at
   `0x101e734` **without** clearing `cl_paused` (§2.4). The hook must treat a 0
   return as "no menu to close": fall back to `Dvar_SetIntFromSource(cl_paused
   dvar 0x1bd9420, 0, 0)` itself, or abort the save and let the stock quit
   proceed.
3. **Notify GSC** on the level: `Scr_NotifyLevel(SL_GetString("savequit_quit",
   0))`. Nothing executes yet — the thread is only made runnable. This is a
   cross-thread touch of the script VM while the frame job is not running; see
   Unverified.
4. **The frame must actually run again** — *conditional*. Next `SV_Frame`,
   `SV_CheckPaused` sees `cl_paused == 0`, takes `SV_FrameInternal`, and the frame
   job reaches `SV_RunFrame` → `G_RunFrame` → `VM_Resume`, which wakes the mod
   thread. This requires the `serverNetworkCompletedEvent`/`allowServerNetworkEvent`
   handshake of §4.1 to advance; nothing in step 2 or 3 guarantees it. The hook
   therefore must not assume it: the mod's first action after wake-up is to write
   a `level.sq_alive`-style marker (or bump a counter dvar), and the native side
   waits for that marker to change. If it does not change within N client frames,
   disconnect (save lost, no hang).
5. **GSC writes the save** with the route v1 already has (dvar bank +
   `cmdexec("writeconfig")`), **then proves durability** before arming the quit:
   the flag the native side watches (`sq_quit_ready`) is set only after the mod
   has re-read what it wrote (or after a second `cmdexec` has returned). "The
   command was queued" is not "the bytes are on disk": `writeconfig`'s flush
   behaviour is `Unverified` in [save-format-v1.md](save-format-v1.md), so step 5
   must require the ack, not the call.
6. **The disconnect runs for real**: `Cbuf_AddText(0,"disconnect")` →
   `CL_Disconnect` → main menu, with no `endround`, no death stat, no `end_game`.

Time the player is back in the world: at least one client frame for the notify,
one or more frame jobs for the VM, plus the duration of the write. Expect a
visible unpause flash; that is the price of "save from a pause menu" when the
save is scripted.

Failure modes, and why the swallow rule needs a state value:

- if the mod thread errors or never wakes, the marker never changes → the
  per-frame tick disconnects after a bounded wait (save lost, but the client does
  not hang in a paused world with a dead button);
- if the mod's `cmdexec` were swallowed (it is not: `cmdexec` does not go through
  the Lua binding), the second call must pass — so the `Exec` swallow rule is
  keyed on "`sq_pending` and not `sq_quit_ready`", never on "any disconnect".

## 5. Fragility

### 5.1 Nature of the hook

The previous version of this section said "no IAT/GOT hook is available: every
call in the chain is an intra-module `bl`/`call`". Half right, and the reason
matters, because it decides whether a 4-byte pointer swap is an option.

The Lua → native hop is **not** a direct call. Each `Engine.<Name>` binding is a
Havok Script C closure registered at init:

```
guest 0x108a974 (inside LUI_CoD_RegisterFunctions)
  ldr   w1,[GOT 0x19032e0]        ; -> 0x1091cd4 = LUI_CoD_LuaCall_SendMenuResponse
  add   w0, 0x1797000+#0x1e0     ; -> .rodata name string
  bl    LUI_CoD_RegisterFunction ; 0x10813d8
       -> hks_pushlstring(state, name, len)
       -> hks_pushcclosure(state, func, 0, ...)      ; 0x103ba8c
       -> hks_settable(table, key, value)            ; 0x1058654
```

So the GOT slot `0x19032e0` holds a static 4-byte pointer (`0x1091cd4`,
file offset `0x18f32e0`) and is **read exactly once**, at registration
(`0x108a974` is its only `adrp`+`ldr` site in `.text` — scanned by decoding every
`adrp` and its following access, exact address match). The slot is **relocated**,
which the previous version of this subsection ignored:

```
.rela.dyn entry 130651, file offset 0x17ed74 (DT_RELA 0x130, DT_RELASZ 0x18deb4,
DT_RELAENT 0xc, DT_RELACOUNT 135823):
  r_offset 0x19032e0   r_info 0xb7 (R_AARCH64_P32_REL)   r_addend 0x1091cd4
  -> the loader writes base + 0x1091cd4 into [0x19032e0] at load
  -> the editable value is the addend at file 0x17ed7c; the word at 0x18f32e0
     already equals it and is overwritten (or ignored) by the loader
```

That makes the **pointer swap a real option for this one site**: patch the
addend (4 B) and, for safety, the slot word (4 B) — 8 B of file data, no `.text`,
no trampoline, no prologue replay, no ±128 MB reach problem. The addend is written
as a base-relative VA (the loader adds the load base), and the new pointer can
target any mapped segment, including a cave appended as a new `PT_LOAD`. The "the write must
land before `LUI_CoD_RegisterFunctions` runs" objection that the previous version
used to rule this out was wrong on its own terms: the Android route *is* a file
patch (repack + re-sign of the APK, "Distribution" row of the table below), and a
file patch is in place before the image is loaded, hence before registration. The
only residual doubt is an integrity control over `.data`/`.rela.dyn`, and the
port's own signature check (§5.1 "Integrity"), not the load order.

The second binding is **not** swappable: `LUI_CoD_LuaCall_Exec` is registered at
`0x108a1cc` with its address materialised inline (`adrp 0x1081000` +
`add #0x8a8`), never stored through a pointer slot — no `.rela.dyn` entry has
`0x10818a8` as its addend, and no word in the image holds it (the only occurrence
of that value in the file is its own `.symtab` entry). It therefore needs the
`.text` byte patch with a prologue replay, exactly like the tick. On PC both
bindings go through the same helper (`0x97e290` loads `hksState` from
`ds:0x32203a0`, pushes the name (`0x590430`), `hks_gettable` (`0x532090`), then
pushes the function and `hks_settable`-s it), so a pointer swap is possible there
too if the hks table entry can be located — not done here.

Consequences:

- **Two patch shapes, chosen per site.** `SendMenuResponse` (guest) = 8 B of file
  data by relocation swap. `Exec` (both targets) and the watchdog tick = `.text`
  byte patch with a trampoline. On the guest only two of the three sites
  therefore carry the instruction-boundary fragility; on PC all of them do.
- **No heap walk needed.** The runtime alternative (walk the hks table and
  rewrite the closure's `f` field) would need the hks object layout and is not
  cheaper than the relocation swap for the one site where it would apply.
- The registration sites *are* a stable re-finding handle: on PC, the
  `push <func>; push "<Name>"; call 0x97e290` pattern gives the address of each
  binding without symbols (that is how `0x96fe30` / `0x96d560` were recovered);
  on the guest, `LUI_CoD_RegisterFunctions` (entry `0x1089b5c`; `0x108a974` is
  `+0xe18` inside it, not a function entry) gives the same mapping if a port
  update moves everything.
- Pattern-based location, not hard-coded addresses:
  - **Guest**: the ELF is unstripped — locate by symbol (`LUI_CoD_LuaCall_Exec`,
    `CL_Disconnect`), zero guesswork. Cost of a port update: re-read the symbol
    table.
  - **PC**: no symbols. Locate the LUI bindings by the registration pattern
    (`push <func>; push "<Name>"; call 0x97e290`) and the string table; locate
    `CL_Disconnect` by its shape (the only function that references the
    `"disconnect"` message string, calls `SV_Shutdown`, and has 14 callers) —
    not yet done here. Cost of a Plutonium update: re-run the scanner, re-check
    the trampoline instruction boundaries (they moved).

What breaks, concretely:

| Event | PC | Android |
|---|---|---|
| Game/port update | `.text` shifts, binding-registration function is rebuilt: the two or three addresses must be re-derived (the registration scanner gives them back); trampolines must be re-checked against the new prologues | guest ELF is recompiled from the Wii U build on every port release: symbols survive, addresses do not; cheap to re-find, but the APK must be rebuilt |
| Distribution | Plutonium loads its own exe from `…/Plutonium/games/`: replacing it is a local hack that any client update overwrites | the guest ELF is an **asset inside the signed APK**: patching it means repacking and re-signing the APK, which breaks the port's own update path and any signature check |
| Integrity | Plutonium may verify its exe (unknown) | the APK signature is necessarily verified at install; the port also ships `libhook_impl.so`/`libmain_hook.so`, i.e. its own hook surface, but those exports are file/dlopen hooks (`hook_fopen`, `hook_android_dlopen_ext`, `hook_gsl_memory_*`), not a generic detour API |
| Cross-thread | `Scr_NotifyLevel` from the client thread while a frame job could run `G_RunFrame` is a race the engine itself avoids (it delivers script notifications from the frame job) | same |

### 5.2 The cheap alternative that must be tested first

`ui_mp/t6/hud/endgamepopup.lua` is a **mod-replaceable asset**, not native code.
The Android loader explicitly tries mod Lua before stock Lua:
`hksL_loadfile_FastFile:0x1048cf0` → `hks_readModLuaFile:0x10485f0` at
`0x1048d48`, before the patch/raw/original/builtin fallbacks
(`frontend-menu.md` §3). Replacing `FinishEndGame` with a version that calls
`Engine.SetActiveMenu(controller, 0)`, sends a marker to GSC and otherwise does
nothing gives the same UX with **0 native bytes** on the phone.

That route is only a candidate: the gating dvar of the mod-Lua seam was never
resolved, the pause menu is loaded with `ui_mp/...` (is `ui_mp` even mounted from
mods on the phone?), and PC has no evidence of mod-Lua loading at all. It is
still the right thing to test before committing to a patch, because it is also
the only route that survives a port update.

## 6. Verdict and cost

| Option | Native bytes | Effort | Risk |
|---|---:|---|---|
| **Lua asset override** (`endgamepopup.lua`) | 0 | 1–2 days to a yes/no, per target | unknown loader gate; PC side unproven |
| **Variant 1** — `CL_Disconnect`, save then stock quit | 4–16 B + ~0.3 KB cave (plus a second site for a real intent discriminator) | PC 2–4 days; Android +1–2 weeks (repack, sign, re-find) | **rejected**: the `endround` thread is only queued at click time and races the save; no intent in `CL_Disconnect`; PC address not located |
| **Variant 2** — SendMenuResponse (+ Exec, + tick) | guest: 8 B of file data (relocation swap) + 4–16 B of `.text` per remaining site; PC: 7–14 B of `.text`; + ~0.6 KB of cave per target | PC 4–6 days; Android +2–3 weeks | cross-thread notify, unproven VM resume during pause, unpause flash, one pattern per `.text` site to maintain |
| New GSC builtin | +3 sites (name, handler, table row/bounds) | not justified | worst of all |

**Recommendation: feasible with reservations; do not start v2 with the hook.**
Run the Lua-override discriminator first (§6.1 E2). If it fails on the phone,
Variant 2 is the **only** shape that delivers "save + no score pass", because the
`SendMenuResponse` intercept is what keeps the stock `endround` thread from ever
being queued. Variant 1 is not a cheaper fallback: it saves into a state that the
stock branch may already have frozen (§3.2), and its single-site version cannot
even tell a Quit from a map change.

### 6.1 Three experiments, in order

1. **E1 — does clearing `cl_paused` resume the frame, and what releases the
   wait? (PC, no patch, no save).**
   Deploy the existing diagnostic script that logs `level.time` and a frame
   counter to a dvar ring every 0.25 s (the `tools/probe` harness, no `PrintLine`).
   Play to round 2, open the native pause menu, wait 10 s, then in the console
   `set cl_paused 0` and close nothing. Observe: does the counter resume, does
   `level.time` jump, does the pause splash stay? **If ticks do not resume, the
   hypothesis to test next is §4.1's handshake**: the paused thread is parked in
   `WaitForSingleObject(serverNetworkCompletedEvent, -1)`, so check whether the
   counter resumes only when something else pokes the frame loop — on PC, compare
   a run where the console command is typed (`Cbuf` path, which calls
   `SV_WaitServer` from `0x8d6510`/`0x8d77b0` on the guest) against a run where
   `cl_paused` is forced from a `setdvar` that no command drives. Repeat with the
   menu closed normally. Proves (or kills) step 4 of §4.2 on PC and tells whether
   the flash is as short as predicted. Fails closed: if the frame never resumes,
   the design needs `SV_CheckPaused`/`sv_paused` manipulation too. Run E1 on PC
   first, then repeat it on Android: the handshake evidence of §4.1 is guest
   evidence, and PC is the fallback experiment, not the acceptance target.
2. **E2 — does mod Lua replace a stock in-game Lua file? (Android, no patch).**
   Ship `ui_mp/t6/hud/endgamepopup.lua` in the mod package with one changed
   localized label id on the Yes button (no print, no save). Open the pause menu,
   press Leave Game, screenshot the popup. If the label changes, the data route
   exists and the native hook is unnecessary; if it does not, record which loader
   branch was taken (log the resolved path from the host `nxhost_file_open`
   hook, not from GSC).
3. **E3 — one-site instrumentation that also measures the race (PC, one patch,
   no save).**
   Patch only `LUI_CoD_LuaCall_SendMenuResponse` (`0x96fe30`, 8 B JMP into
   `.conceal`) with a trampoline that, for `popup_leavegame`/`endround`: unpauses
   via `UI_SetActiveMenu(c,0)`, notifies `savequit_quit` with `Scr_NotifyLevel`,
   and returns 0 without emitting `cmd mr`. The mod-side probe answers by logging
   three values into a dvar ring: the frame it woke on, `level.time`, and
   `isdefined(level.host_ended_game)`. One press then answers four questions at
   once: (a) does the notify get delivered and the mod thread run at all, (b) has
   `level.time` advanced (the resume of §4.2 step 4), (c) is `host_ended_game`
   still undefined when our thread runs (the guarantee Variant 2 claims and
   Variant 1 cannot give — if it is already 1, the race of §3.2 is real), (d) does
   swallowing the response leave the client stable and in-world. It never touches
   the save path.

## 7. Corrections to earlier notes

- **`CG_CloseInGameMenu_ClientHook` is not a Quit hook.** It is the
  engine→LUI `close_all_ingame_menus` event, called from the server command
  handler `CG_DeployServerCommand` (guest `0x5d1fd0`). The PC build emits the
  same event from two inline sites (`0x404659`, `0x5d2b4d`) around the literal
  `close_all_ingame_menus` (`0xc40cd8`). `gsc-input-and-pause.md` §4.5 option A
  and `docs/SPEC-v1.md` §3.5 cite it as a candidate; it is not one.
- **The pause gate is `SV_Frame`, not the `svs+0x2fc` byte.**
  `SV_Frame` (`0xf7af58`) calls `SV_CheckPaused` (`0xf78fd0`) and then either
  `SV_WaitServer` (`0xf7d6a8`) or `SV_FrameInternal` (`0x51f514`). The byte gate
  inside `SV_RunFrame` exists but nothing in this binary sets it (only
  `SV_Shutdown` clears it). The *consequence* in `gsc-input-and-pause.md` §3.1
  (no script during the pause) stands; the mechanism was one level too low, and
  the "server pause may be inert" caveat in its Unverified list is answered: the
  pause is real, it is enforced by `SV_Frame`.
- **`sv_paused` is written by `SV_CheckPaused`.** It is derived from `cl_paused`
  every server frame; the earlier note read that dvar as if it were the input.
- **The Quit button is "Leave Game"/"End Game", not a `Quit` label.** On zombies
  the row is `MENU_END_GAME_CAPS`/`MENU_LEAVE_GAME_CAPS` and the confirm popup
  re-labels itself `MENU_QUIT_GAME`/`ZOMBIE_LEAVE_GAME_RANKED`.
- **`SV_WaitServer` is a two-event handshake, not a poll** (self-correction of
  this document's first version, §4.1). First wait on
  `serverNetworkCompletedEvent` is INFINITE; the 0/1 ms loop only follows a
  signalled return. Writing `cl_paused` signals nothing.
- **`G_RunFrame` is neither a thread body nor a job.** `SV_RunFrame` is reached
  from the block at `0x526e3c` (`bl` at `0x526e48`), whose only caller is
  `0x528738`, itself called only from `0x527958` inside `SV_ServerThread`. No
  `jq*` path reaches it, so the earlier "dispatched by `jqAssistWithBatches`"
  wording was wrong. The frame is gated by `wakeServerEvent`, whose only
  `SetEvent` site in the binary is `SV_FrameInternal+0x170` (`0x51f684`) — the
  branch `SV_Frame` takes when it is *not* paused (§4.1).
- **The `Engine.*` bindings are Havok Script closures, not GOT thunks.** The
  `0x19032e0` slot is read once, at `0x108a974` inside
  `LUI_CoD_RegisterFunctions`, then handed to `hks_pushcclosure`/`hks_settable`
  (`0x10813d8`). The slot carries `R_AARCH64_P32_REL` (`.rela.dyn` entry 130651,
  addend at file `0x17ed7c`), so a **pointer swap in file data** is available for
  that binding: a file patch lands before load and before registration. The other
  binding, `LUI_CoD_LuaCall_Exec`, is registered inline at `0x108a1cc` and has no
  slot to swap (§5.1).
- **`Cmd_MenuResponse_f` only queues the thread** (`Scr_ExecEntThreadNum`, entry
  `0x920b3c`, call site `0xa1fc58`). Any statement that the `endround` body "has
  already run" at menu-click time — including this document's own first version —
  is false: it runs after the unpause, in the same resumed frame as any script of
  ours.

## Unverified

- **PC pause gate.** `sv_paused` does not exist as a string in `t6zm.exe`
  (0 occurrences; `cl_paused` 1). Either the PC pause is client-only (and the
  GSC VM keeps running during the pause) or the server pause is registered by
  the Plutonium bootstrapper. E1 decides; do not transfer the Android ordering
  to PC before it does.
- **What releases `serverNetworkCompletedEvent` on a paused frame.** The
  SetEvent sites are `SV_RunEventLoop+0xb8` (`0x52620c`), the `0x526c20` block
  (`0x526c38`), `SV_SpawnServer` (`0xf74a1c`) and the restart helper
  (`0xf7b2a8`); none is on the unpause path. Which of them fires while the game
  is paused in solo, and therefore whether clearing `cl_paused` is *sufficient*
  to resume the frame, is not established. E1 on PC, then an Android run. Design
  consequence is already in §4.2 (observe the resume, do not assume it).
- **Whether `SV_ServerThread` can run its frame block without `wakeServerEvent`.**
  The event has a single `SetEvent` site (`0x51f684`, `SV_FrameInternal`) and four
  waits inside the thread, but the wait at `0x527408` uses a 0 ms timeout and the
  code continues past it, so reachability of `0x527958` on a timed-out wait is
  not resolved here. E1's `level.time`/frame-counter probe settles it.
- **PC `CL_Disconnect` address.** Not located on the stripped exe; Variant 1 is
  therefore proven on Android only. Variant 2 does not need it.
- **The console handler of `disconnect`.** Neither target yielded a registration
  site for the literal command name (`Cmd_FindCommand`/`Cmd_AddCommandInternal`
  scans over both binaries). The teardown entry (`CL_Disconnect`) is known; the
  one-line dispatcher between them is not.
- **Exact call order inside `FinishEndGame`.** Inferred from the Lua constant
  table and control-flow plausibility; the HKS bytecode is not decompilable with
  the installed tools (`luac5.1` rejects the `LuaQ` header, no HKS decompiler on
  the host). A wrong order would move `UpdateStatsForQuit` before
  `SendMenuResponse` in §2.2 — it would not change the patch sites.
- **Order of our `savequit_quit` thread vs the stock `endround` thread** after an
  unpause, when both are runnable in the same resumed frame. Variant 2 is
  designed not to create the `endround` thread at all; if a build or a mod path
  still queues it, the order is unknown and the save can capture a frozen state.
  E3 tests the Variant 2 side of this (`level.host_ended_game` undefined at
  notify time); the Variant 1 side is untested and is why it is rejected.
- **Whether the stock path draws a score/summary screen** before the disconnect,
  and what `_zm.gsc` does on `end_game` in solo. The patch that never emits
  `cmd mr … endround` cannot show it; what the *stock* flow displays is untested.
- **Cross-thread safety of `Scr_NotifyLevel`** from the client thread. The
  frame job is not running while the pause holds, which is the best window
  available, but no lock proves it. The alternative (queue a server command and
  let `Cmd_MenuResponse_f`-style code deliver it) is safe by construction but not
  written.
- **Meaning of `uiInfoArray+0x14f4`.** Read as the UI context's menu count from
  its five readers (`Menus_FindIndexByHash`, `Menus_CloseAll`, `Menu_PaintAll`,
  `UI_KeyEvent`, `UI_Refresh`); the struct is not laid out in any document yet,
  and the field being 0 is what makes `SetActiveMenu(c,0)` a silent no-op.
- **Durability of the v1 save flush.** `writeconfig` returning is not proof that
  the bytes reached the disk ([save-format-v1.md](save-format-v1.md) leaves it
  `Unverified`); §4.2 step 5 therefore requires a read-back ack before the
  disconnect.
- **Location of the hks closure for a binding**, if a future variant wanted to
  swap the pointer instead of patching the entry: the table is in the hks state
  (guest: read through GOT slot `0x190101c`; PC: `ds:0x32203a0`) and the closures
  are heap objects. Not mapped here.
- **Mod-Lua override of `ui_mp/t6/hud/endgamepopup.lua`**: gating dvar of
  `hks_readModLuaFile`, whether `ui_mp` is on the mod mount path on the phone,
  and whether PC has any equivalent. E2.
- **Integrity checks**: Plutonium exe verification, APK signature enforcement
  beyond the installer, and whether the port tolerates a re-signed APK.
- **`svs+0x2fc` has no setter** in the guest (single writer: `SV_Shutdown`
  clearing it). Whether some build path writes it through a wider store was not
  exhaustively re-proven here; the earlier 215-reference/14-store count in
  `gsc-input-and-pause.md` §3.2 is still the reference.
