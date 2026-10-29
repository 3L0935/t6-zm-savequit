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
| Cheapest native shape | **1 patch site per target** (`CL_Disconnect`): save, then let the stock quit run. Keeps the stock death stat and the `end_game` notify. |
| Full-UX shape (save + straight to menu, no score pass) | **3 patch sites per target**: `LUI_CoD_LuaCall_SendMenuResponse`, `LUI_CoD_LuaCall_Exec`, one per-frame tick. ~48–96 B overwritten on the guest, 10–24 B on PC, plus ~0.5 KB of cave per target. |
| Can GSC run during the pause? | **No.** `SV_Frame` calls `SV_WaitServer()` instead of `SV_FrameInternal` while paused, and `G_RunFrame` has exactly one caller (`SV_RunFrame`) which runs on the dedicated server thread. Any design must unpause first. |
| Recommended first step | **Test the Lua asset route first** (§5.2). It needs 0 native bytes, and the Android loader tries mod Lua before stock Lua. |

Overall: **feasible with reservations, and not recommended as the first v2 step.**
The blocking reservations are not the code (which is small) but the packaging
(re-signing the APK for Android) and the per-release re-finding of three
functions on a stripped PC binary.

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
global is reached as `ldr wN,[GOT+off]; ldr wN,[xN]`). PC: `objdump -d -M intel`,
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
| `Engine.SetActiveMenu` | `0x1070178` | `0x96f600` | → `UI_SetActiveMenu` (see 2.4). |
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
`Cmd_MenuResponse_f` (guest `0xa1f818`), which starts an entity script thread with
two strings. That is the only part of the click that GSC can see today, and it
carries the stock `"endround"` branch (`_zm_gametype.gsc:1661`): `gamehistoryplayerquit`,
`add_weighted_down`, `closemenu`, `closeingamemenu`, `freeze_players(1)`,
`level notify("end_game")`. That branch runs **before** any script of ours can
react, and it is what §3.5 of the spec calls unclean.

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
| pause off | `UI_SetActiveMenu(client, 0)` branch at `0x101e720`: `Key_RemoveCatcher(client,-9)`, **`cl_paused = 0`** at `0x101e758`, `Menus_CloseAll 0xfd5110` | — |
| server side | `SV_Frame 0xf7af58` → `SV_CheckPaused 0xf78fd0`; that function reads `cl_paused` and **writes the `sv_paused` dvar** (dvar object `0x3c691c4`, GOT slot `0x1900ef8`): 1 when pausing is allowed, 0 when more than one client is paused or `CanPauseZombiesGame` is false | `sv_paused` **string absent from `t6zm.exe`** (`strings | grep -x` = 0), only `cl_paused` |

So pause is a client dvar (`cl_paused`) which the server thread derives
`sv_paused` from, every `SV_Frame`.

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
| native → GSC | `Scr_NotifyLevel(unsigned)` `0x923914` (+ `SL_GetString(char*,uint)` `0x912260` to intern `"savequit_quit"`); or reuse the existing `Cmd_MenuResponse_f` path | 1 call, 8 B of code |
| GSC → native | `setdvar` (server builtin, guest `0x79a120`) writing `sq_quit_ready`; native reads it with `Dvar_GetInt 0x9a657c` | 0 B (existing builtin) |
| GSC → quit | `cmdexec("disconnect")` — the Plutonium extension `scrpluto_cmdExec` `0x90b82c` is literally `Cbuf_AddText(0, snprintf(fmt, arg))` | 0 B (existing builtin) |

That last one is the useful find: GSC can push `disconnect` into the same client
command buffer as `Engine.Exec`, so the mod can perform its own quit once the
save is committed. No second native builtin, no second Lua binding.

### 3.2 Two patch shapes, with byte counts

**Variant 1 — one site, "save then quit".**

Hook `CL_Disconnect` (guest `0x8b3e54`; PC address not located, see Unverified).

```
if (sq_done) { sq_done = 0; goto original; }   // 2nd call (ours): real disconnect
sq_done = 1;                                   // 1st call (stock quit): hold the client
UI_SetActiveMenu(localClient, 0);              // cl_paused = 0, server thread resumes
Scr_NotifyLevel(SL_GetString("savequit_quit", 0));
return;
```

The flag is cleared on the pass-through so that a later quit in a later game is
intercepted again instead of sailing through unsaved.

GSC then saves and calls `cmdexec("disconnect")`, which re-enters
`CL_Disconnect` and passes through. Stock bookkeeping (death stat, `end_game`)
has already run by then, because `SendMenuResponse` was not intercepted.

**Variant 2 — three sites, full UX.**

| Site | Guest | PC | Why |
|---|---:|---:|---|
| `LUI_CoD_LuaCall_SendMenuResponse` entry | `0x1091cd4` | `0x96fe30` | if `menu=="popup_leavegame" && response=="endround"`: swallow, unpause, notify GSC, return 0. No `cmd mr`, so the stock `endround` branch never runs. |
| `LUI_CoD_LuaCall_Exec` entry | `0x10818a8` | `0x96d560` | swallow the `"disconnect"` that the same Lua function queues next frame-order; the real one comes from GSC. |
| per-frame tick | `Com_Frame_Try_Block_Function 0x1020b14` (or `CL_Client_Frame 0x100dac8`) | to locate | owns the watchdog: if `sq_quit_ready` stays 0 for N frames, disconnect anyway. |

Bytes actually overwritten:

| Target | Site patch | Trampoline / cave |
|---|---|---|
| Guest | 4 B per site if a `b` (±128 MB) reaches a cave — whole `.text` is 0x18e000–0x1178960, and a new segment after `.bss` (0x48dfcb4) is ~64 MB away, so yes. Or 16 B per site (`ldr x16,#8; br x16; .quad target`) if the cave has no fixed place. | ~64 B per site (replay `stp x29,x30,[sp,#-0xNN]!; mov x29,sp; …`, then `b back`), plus ~150 B of handshake/state. |
| PC | 5–8 B per site (`E9 rel32`), instruction-aligned: `0x96fe30` = `53 55 56 8b 74 24 10` → overwrite 8 B; `0x96d560` = `56 57 e8 …` → 5 B splits the `call`. | ~40 B per site; free executable space exists in `.conceal` (VA `0xb50000`, size 0x12db4) and in `0xCC` padding runs (longest measured: 221 B at `0xb41623`, `0xb3c923`). |

Totals: **Variant 1** ≈ 4–16 B of overwritten code + ~0.3 KB of cave per target.
**Variant 2** ≈ 12–48 B + ~0.6 KB per target.

Guest `.text` contains no run of ≥256 zero bytes (measured), so the guest cave
cannot be found in place; it must be appended (new `PT_LOAD`) or carved out of a
function that is provably dead in this build — another reason the Android side is
packaging work, not just code.

## 4. The safe execution order

### 4.1 Why nothing can run during the pause

Verified on the guest, with a better mechanism than `gsc-input-and-pause.md` §3.1
had:

```
SV_Frame (0xf7af58)
  0xf7b0a4  bl SV_CheckPaused           ; reads cl_paused, writes the sv_paused dvar
  0xf7b0b8  bl SV_WaitServer            ; paused  -> pump job queues, no game frame
  0xf7b0c8  bl SV_FrameInternal         ; unpaused -> 0x51f514
SV_RunFrame (0xf7cabc), called only from SV_ServerThread's lambda (0x526e48)
  0xf7cbd8  ldrb w0,[svs,#0x2fc] ; skip when non-zero
  0xf7cbf0  bl G_RunFrame(level.time)
G_RunFrame (0xa40438) — exactly one caller (0xf7cbf0)
```

Two independent gates, both on the **server thread**: `SV_Frame` (which chooses
`SV_WaitServer` over `SV_FrameInternal`), and the `svs+0x2fc` byte inside
`SV_RunFrame`. Note for the record: `svs+0x2fc` has exactly one writer in the
whole guest binary, `SV_Shutdown` (`0xf739f0`, clearing it); no setter was found,
so the byte gate is probably legacy and the *effective* gate is `SV_Frame`'s
choice. `Com_Quit_f` reads the same byte (`0x8f8e40`) for the same reason.

Consequences that shape the design:

- the GSC VM is driven by `G_RunFrame` (the `VM_Resume` sites at `0xa40fb0` and
  `0xa4132c`), on the server thread;
- a LUI binding runs on the client thread;
- therefore the notification cannot be delivered "during" the pause and expected
  to run; the pause must be cleared first, and the server thread picks it up on
  its next `SV_Frame` iteration (`SV_WaitServer` polls with a 0/1 ms wait, it is
  not blocked forever).

### 4.2 The only order that writes before quitting

1. **The click is intercepted** (client thread, inside a LUI binding). The stock
   `cmd mr … endround` and the stock `"disconnect"` are dropped; a flag says
   "pending".
2. **Unpause**: `UI_SetActiveMenu(localClient, UIMENU_NONE=0)`
   (`0x100e884` → `0x101e4a4`), which is the engine's own branch: `cl_paused = 0`
   at `0x101e758`, `Menus_CloseAll`. This is the same call the game makes when
   the player presses Back.
3. **Notify GSC** on the level: `Scr_NotifyLevel(SL_GetString("savequit_quit"))`.
   Nothing executes yet — the thread is only made runnable.
4. **The server thread resumes**: next `SV_Frame`, `SV_CheckPaused()` now sees
   `cl_paused == 0`, `SV_FrameInternal` runs, `SV_RunFrame` passes its byte gate,
   `G_RunFrame` resumes the VM, and the mod thread wakes.
5. **GSC writes the save** with the route v1 already has (dvar bank +
   `cmdexec("writeconfig")`), then sets `sq_quit_ready = 1` with `setdvar`, then
   calls `cmdexec("disconnect")`.
6. **The disconnect runs for real**: `Cbuf_AddText(0,"disconnect")` → `CL_Disconnect`
   → main menu, with no `endround`, no death stat, no `end_game`.

Time the player is back in the world: 1–3 frames for the notify plus the duration
of the write (a synchronous config rewrite, milliseconds). Expect a visible
unpause flash; that is the price of "save from a pause menu" when the save is
scripted.

Failure modes, and why step 6 has to be armed twice:

- if the mod thread errors, `sq_quit_ready` never arrives → the per-frame tick
  disconnects after a bounded wait (save lost, no hang);
- if the mod's `cmdexec` is swallowed by rule 2 of Variant 2 (it is not: `cmdexec`
  does not go through the Lua binding), the second call must pass — which is why
  the swallow rule is keyed on a state value, not on a bare "any disconnect".

## 5. Fragility

### 5.1 Nature of the hook

No IAT/GOT hook is available: every call in the chain is an intra-module
`bl`/`call` (the LUI binding table holds absolute function pointers; the Lua
engine calls them directly). So it is a **byte patch at function entry**, with a
trampoline replaying the displaced instructions. Pattern-based location, not
hard-coded addresses:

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
| Game/port update | `.text` shifts, binding-registration function is rebuilt: all three addresses must be re-derived; trampolines must be re-checked against the new prologues | guest ELF is recompiled from the Wii U build on every port release: symbols survive, addresses do not; cheap to re-find, but the APK must be rebuilt |
| Distribution | Plutonium loads its own exe from `…/Plutonium/games/`: replacing it is a local hack that any client update overwrites | the guest ELF is an **asset inside the signed APK**: patching it means repacking and re-signing the APK, which breaks the port's own update path and any signature check |
| Integrity | Plutonium may verify its exe (unknown) | the APK signature is necessarily verified at install; the port also ships `libhook_impl.so`/`libmain_hook.so`, i.e. its own hook surface, but those exports are file/dlopen hooks (`hook_fopen`, `hook_android_dlopen_ext`, `hook_gsl_memory_*`), not a generic detour API |
| Cross-thread | `Scr_NotifyLevel` from the client thread while the server thread runs `G_RunFrame` is a race the engine itself avoids (it delivers script notifications on the server thread) | same |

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
| **Variant 1** — `CL_Disconnect`, save then stock quit | 4–16 B × 2 targets + ~0.3 KB cave | PC 2–4 days; Android +1–2 weeks (repack, sign, re-find) | keeps the death stat and `end_game`; PC address not located yet |
| **Variant 2** — SendMenuResponse + Exec + tick | 12–48 B × 2 targets + ~0.6 KB cave | PC 4–6 days; Android +2–3 weeks | cross-thread notify, unpause flash, 3 patterns to maintain |
| New GSC builtin | +3 sites (name, handler, table row/bounds) | not justified | worst of all |

**Recommendation: feasible with reservations; do not start v2 with the hook.**
Run the Lua-override discriminator first (§6.1 E2). If it fails on the phone,
Variant 2 is the only shape that delivers "save + no score pass"; Variant 1 is a
cheaper fallback if the stock bookkeeping is accepted.

### 6.1 Three experiments, in order

1. **E1 — is `cl_paused` the only gate? (PC, no patch, no save).**
   Deploy the existing diagnostic script that logs `level.time` and a frame
   counter to a dvar ring every 0.25 s (the `tools/probe` harness, no `PrintLine`).
   Play to round 2, open the native pause menu, wait 10 s, then in the console
   `set cl_paused 0` and close nothing. Observe: does the counter resume, does
   `level.time` jump, does the pause splash stay? Repeat with the menu closed
   normally. Proves whether step 2 of §4.2 is sufficient on PC, and whether the
   flash is as short as predicted. Fails closed: if ticks do not resume, the
   design needs `SV_CheckPaused`/`sv_paused` manipulation too.
2. **E2 — does mod Lua replace a stock in-game Lua file? (Android, no patch).**
   Ship `ui_mp/t6/hud/endgamepopup.lua` in the mod package with one changed
   localized label id on the Yes button (no print, no save). Open the pause menu,
   press Leave Game, screenshot the popup. If the label changes, the data route
   exists and the native hook is unnecessary; if it does not, record which loader
   branch was taken (log the resolved path from the host `nxhost_file_open`
   hook, not from GSC).
3. **E3 — single-site instrumentation (PC, patch, no save).**
   Patch only `LUI_CoD_LuaCall_Exec` (`0x96d560`, 5 B JMP into `.conceal`) with a
   trampoline that writes the received command string into a spare dvar and calls
   the original. Press Quit once. Observe the dvar: it must contain
   `disconnect`, and `cmd mr` must not appear in it (different binding). Swallow
   the command (`mov eax,0; ret`) and confirm the client stays in game, paused,
   with no disconnect. Proves the intercept point, the swallow semantics and the
   trampoline replay in one run, without touching the save path.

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

## Unverified

- **PC pause gate.** `sv_paused` does not exist as a string in `t6zm.exe`
  (0 occurrences; `cl_paused` 1). Either the PC pause is client-only (and the
  GSC VM keeps running during the pause) or the server pause is registered by
  the Plutonium bootstrapper. E1 decides; do not transfer the Android ordering
  to PC before it does.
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
- **Whether the stock path draws a score/summary screen** before the disconnect,
  and what `_zm.gsc` does on `end_game` in solo. The patch that never emits
  `cmd mr … endround` cannot show it; what the *stock* flow displays is untested.
- **Cross-thread safety of `Scr_NotifyLevel`** from the client thread. The
  alternative (queue a server command and let `Cmd_MenuResponse_f`-style code
  deliver it) is safe by construction but not written.
- **Whether `cl_paused = 0` alone resumes the server thread**, or whether the
  unpause event also has to be signalled (`SV_WaitServer` waits on events set by
  another thread). E1 answers it on PC; the guest needs its own run.
- **Mod-Lua override of `ui_mp/t6/hud/endgamepopup.lua`**: gating dvar of
  `hks_readModLuaFile`, whether `ui_mp` is on the mod mount path on the phone,
  and whether PC has any equivalent. E2.
- **Integrity checks**: Plutonium exe verification, APK signature enforcement
  beyond the installer, and whether the port tolerates a re-signed APK.
- **`svs+0x2fc` has no setter** in the guest (single writer: `SV_Shutdown`
  clearing it). Whether some build path writes it through a wider store was not
  exhaustively re-proven here; the earlier 215-reference/14-store count in
  `gsc-input-and-pause.md` §3.2 is still the reference.
