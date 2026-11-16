# GSC input surface and pause-menu script context (PC + Android)

2026-10-29. Static binary and script analysis for task `b8406a41`. No game launch,
no phone interaction, no write to the game install, the Wine prefix or
`storage/t6`. Every claim below is tied to a symbol, an address or a
disassembled body; the generated excerpts are in
[`evidence/gsc-input-pause-excerpts.txt`](evidence/gsc-input-pause-excerpts.txt)
and the builtin filter in
[`evidence/gsc-input-builtins.txt`](evidence/gsc-input-builtins.txt).

Question owner: this file. It does not restate `frontend-menu.md`,
`resume-sequence.md` or `engine-notes.md` beyond what this task needed.

## Verdicts

| Question | Verdict |
|---|---|
| 1. GSC input for a navigable panel | **No.** The T6 builtin surface has no directional, dpad, stick-axis, mouse or keyboard-state function on either target. What exists is 16 gameplay-button reads (true for the current or the previous frame), one device-class query, one label string, and a `buttonpressed` that is hard-wired to return `0`. |
| 2. `openmenu` as the menu route | **Viable for a stock-asset dialog, not for a designed panel.** `precachemenu` + `openmenu` registers and opens an arbitrary *name* at runtime, but the name must resolve to a menu asset (old UI) or a LUI element, and this project cannot author either one today. Responses do come back to GSC. |
| 3. Script during the native pause | **Server script does not run while the server frame is paused.** `SV_RunFrame` skips `G_RunFrame`, and `G_RunFrame` is what resumes script threads (the code that *sets* that byte is unlocated — see Unverified and E1). Consequence: a GSC reaction to a pause-menu action cannot execute *during* the pause. |
| 4. Hook on the pause menu's Quit | **None exists.** Bounded negative over both builtin tables and the guest body of `CG_CloseInGameMenu_ClientHook`. The only script-visible voluntary-quit path is the stock `menuresponse`/`"endround"` branch, and it writes death stats before notifying `"end_game"`. |

**This changes the panel design (§3.1 / §3.3 of `docs/SPEC-v1.md`).** Read
"Impact on the design" at the end before planning the panel work.

## Evidence identities

| Item | Value |
|---|---|
| Android guest | `/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf`, AArch64 ELF32, symbols present, SHA-256 `6addeabea61ded13dc3b33a82197f287d29288e0a39549886530a50876925c71` |
| PC client | `…/Plutonium/games/t6zm.exe`, PE32 i386, stripped, SHA-256 `2aff340f22f0c68bf46511c7bbc6167e4bb84524817f54cae08e8f60e6f9afc3` |
| Builtin inventories | `evidence/guest-builtins.json`, `evidence/pc-builtins.json` (2 069 rows each, 1 760 distinct builtin ids each, **identical id sets**) |
| PC scripts | `artifacts/pc-round-source-recovered/source/patch_zm` (recovered from `patch_zm.ff`, see `gsc-sources.md`) |

Method. Guest: `nm -S -C` + `llvm-objdump -d` (REA's GNU objdump cannot decode this
ELF32/AArch64 pair, already recorded in `frontend-menu.md`). PC: `objdump -d -M
intel` at the handler addresses taken from the inventory. The inventories were
built from the resolver bodies (`evidence/pc-resolvers.asm`,
`evidence/audit_pc_tables.py`), not from string greps.

Guest table names are lost (`methods__00acc988`, …); the PC inventory carries the
real names. Join is on the builtin id, the table's own second word. **Guest
handler symbols are not reliable labels**: several real handlers carry the symbol
of an unrelated function, e.g. `0x3941cc` is printed as `Recorder_GotoTime_f` but
is the shared dead stub. The table name string plus the PC twin is authoritative.

## 1. The input builtin table

### 1.1 What the tables contain

`evidence/gsc-input-builtins.txt` lists every builtin whose name matches
`button|press|key(s)|axis|stick|thumb|dpad|joy|mouse|input|controllertype|normalized|gamepad`
across all 14 tables of both inventories: **35 rows, no other match**. No name in
either binary contains `dpad`, `axis`, `stick`, `thumb`, `mouse` or `input`; the
only `key` names are the array-key helpers (`getarraykeys`,
`getfirstarraykey`, …) and the AI helper `sendaiscriptkeys`.

| Builtin (id) | Guest | PC | Body verdict |
|---|---:|---:|---|
| `usebuttonpressed` (0x7f9) | `0xa1bef4` | `0x5db660` | real: tests a button bit |
| `attackbuttonpressed` (0x68) | `0xa159e4` | `0x6b74f0` | real |
| `adsbuttonpressed` (0x26) | `0xa149d0` | `0x5f63e0` | real |
| `meleebuttonpressed` (0x454) | `0xa19324` | `0x431670` | real |
| `fragbuttonpressed` (0x1bb) | `0xa16534` | `0x52f930` | real |
| `throwbuttonpressed` (0x7c8) | `0xa1bac8` | `0x50d1d0` | real |
| `secondaryoffhandbuttonpressed` (0x58e) | `0xa19bf8` | `0x5be210` | real |
| `inventorybuttonpressed` (0x375) | `0xa18914` | `0x507f50` | real |
| `sprintbuttonpressed` (0x754) | `0xa1acf8` | `0x490700` | real |
| `stancebuttonpressed` (0x9b8) | `0xa1afb4` | `0x6493c0` | real |
| `jumpbuttonpressed` (0x3f7) | `0xa18cfc` | `0x454f30` | real |
| `changeseatbuttonpressed` (0x9f) | `0xa15db8` | `0x690560` | real |
| `actionslotone..fourbuttonpressed` (0x7–0xa) | `0xa14590` `0xa14870` `0xa146f0` `0xa14430` | `0x44aa10` `0x5e9f10` `0x537090` `0x4d7ba0` | real |
| `buttonpressed` (0x83) | `0xa15b3c` | `0x857ff0` | **returns 0 unconditionally** |
| `getnormalizedmovement` (0x293) | `0x3941cc` | `0xa30d90` | **stub** |
| `getnormalizedcameramovement` (0x292) | `0x3941cc` | `0xa30d90` | **stub** |
| `getcontrollertype` (0x975) | `0x3941cc` | `0xa30d90` | **stub** |
| `gamepadusedlast` (0x980) | `0xa16694` | `0x5caa00` | real, device class only |
| `getenterbutton` (0xa0a) | `0x7827fc` | `0x83c150` | real, returns a **label string** |
| `pressusebutton` `pressattackbutton` `pressdtpbutton` `pressads` `pressmelee` | `0x867914` `0x86719c` `0x86745c` `0x863c48` `0x8676b8` | `0x822e50` `0x823500` `0x8235f0` `0x823830` `0x823780` | **write** bot input; they never read the local player |

Stub bodies: guest `0x3941cc` is `nop; ret`; PC `0xa30d90` is `ret`. Both are the
same generic stub already recorded for `openfile`/`fprintln` in `RECON.md` §2.3.

### 1.2 `buttonpressed` is dead, and this is not a port regression

Guest `PlayerCmd_buttonPressedDEVONLY` (`0xa15b3c`) is five instructions:
`str x0,[sp,#0x18]`, `mov w1,#0`, `mov w0,#0`, `bl Scr_AddInt<…>(0,0)`, `ret`. It
never reads a parameter and never touches a client. PC `0x857ff0` is
`push 0; push 0; call Scr_AddInt; ret`. Same result on both targets: the call
always yields `0`. The `DEVONLY` suffix explains it — this was a developer-gui
hook that shipped disabled.

### 1.3 What the three "real but narrow" builtins actually do

- `gamepadusedlast` (guest `0xa16694`): resolves the player entity
  (`gentity + i*0x31c`, `client = gentity+0x154`), then reads one `u16` at
  `client+0x4000+0x146e` (guest) / `client+0x5466` (PC) and returns `1` when it is
  zero, else `0`. It answers "was the last input a gamepad", nothing more. The
  `0x8` offset delta is the same client-struct shift already measured in
  `engine-notes.md` (`gclient_t` stride `0x5808` vs `0x57f8`).
- `getenterbutton` (guest `0x7827fc`): loads a pointer at `[GOT+0x998]+4`; when it
  is null it copies a 5-byte literal from `.rodata:0x11c1b48` (`"0x01"`) into a
  buffer and returns it through `Scr_AddString`. It produces the *text* of the
  enter-button prompt, not a pressed state.
- `getmovedelta` (guest `0x785a00`, PC `0x84fe10`): reads 1–3 float arguments,
  range-checks them against `[0,1]` and returns a float. It dereferences no
  client, gentity or dvar — it is maths for scripted movers.

### 1.4 Where the real input data lives (native only)

`PlayerCmd_useButtonPressed` (guest `0xa1bef4`) shows where the bits live and how
narrow the exposure is. It OR-s five terms and returns one bool:

| # | address | expression |
|---|---|---|
| 1 | `0xa1c008` | `client+0x0c      & 0x00200000` |
| 2 | `0xa1c02c` | `*(client+0x56b4) & 0x10000000` |
| 3 | `0xa1c04c` | `*(client+0x569c) & 0x10000000` |
| 4 | `0xa1c05c` | `*(client+0x56b4) & 0x04000000` |
| 5 | `0xa1c06c` | `*(client+0x569c) & 0x04000000` |

(`0x56b4`/`0x569c` are the `+0x4000` block of `gclient_t`: `0x16b4`/`0x169c`.)
The current *and* a previous button word are included, so the result is "pressed
this frame or the one before" — a script that wants one action per click has to
debounce across at least two frames. That word is where dpad and stick data would
be read natively; **no builtin exposes direction or axis**.

### 1.5 Bounded negative

Within the inspected surface — 2 069 inventory rows, 1 760 builtin ids, both
targets, identical id sets — **there is no GSC function that returns a direction,
a dpad state, an analogue axis, mouse movement, or the state of a keyboard key.**
The negative is bounded by the inventory's own construction (resolver bodies, 14
table bounds) and by the fact that the two targets register the same id set. It is
not a claim about Plutonium runtime extensions: the guest carries
`PlutoGetFunction_NotRetail`, so a *plutonium-added* function could exist outside
these tables, but none is needed for anything below and none was found.

Consequence for a HUD-element panel: **GSC can draw a menu but cannot navigate
one.** The only script-visible inputs are gameplay buttons, which are also
consumed by gameplay (and `freezecontrols` may or may not suppress them — see
experiment 3).

## 2. The `precachemenu` / `openmenu` route

### 2.1 The chain, both targets

`PlayerCmd_OpenMenu` — guest `0x874b80`, PC `0x825210`. Identical instruction
sequences:

1. Resolve the player: `gentity[clientNum]` at `0x21c13c0` (PC) / `GOT+0x7d4`
   (guest), stride `0x31c`; `client = gentity+0x154`.
2. Require `client+0x5428 == 2` (guest `0x874c8c`, PC `0x825269`), i.e. the client
   must be *in game*; otherwise push `0` and return.
3. `arg0` is a const string (menu **name**), resolved by
   `GScr_GetScriptMenuIndex` — guest `0xa60444`. That function walks
   configstrings `0x80a … 0x829` (32 slots, `SV_GetConfigstring` +
   `I_stricmp`) and **raises a script error when the name is not there**.
4. Build `"%c %i"` with `0x4e` (`'N'`) and the index, then
   `SV_GameSendServerCommand(clientNum, 1, buf)` — guest `0xf6c0ec`, PC `0x40d450`.
   That is the old-UI "open menu by index" command.
5. `G_FindConfigstringIndex("open_ingame_menu", 0x1e8, 0x200, 0, …)` (guest
   `0xa8e6e4`, PC `0x682b70`). If found, send a second command
   `"%c %d 1 %d"` with `0x44` (`'D'`) carrying the configstring index and the menu
   index — the LUI notify for the `open_ingame_menu` event. If not found, script
   error *"Error sending LUI notify event: LUI event name open_ingame_menu is not
   precached."* (`0x11d22e8`; the PC executable keeps only the label
   `"LUI NOTIFY EVENT ERROR:"` at `0x7dcfa0`, which is the string passed to
   `G_FindConfigstringIndex`).

`GScr_PrecacheMenu` — guest `0x7942c0`, PC `0x84c680` — is what fills that block:
it scans `0x80a … 0x829` for a case-insensitive match, and if absent writes the
name into the first **empty** slot with `SV_SetConfigstring`. When all 32 slots are
taken it errors with *"Too many menus precached. Max allowed menus is %i"*
(`0x11c3220`, PC `0x7d6454`).

**So a server script can publish an arbitrary menu name at runtime and open it,
without touching the zone's menu list.** That is the part that was previously
assumed to require a rebuild.

### 2.2 What comes back

`Cmd_MenuResponse_f` (guest `0xa1f818`, traced in `frontend-menu.md` §2) validates
an integer against engine state and starts an entity script thread with two
strings. The LUI twin is `LUI_CoD_LuaCall_SendMenuResponse` (guest `0x1091cd4`);
PC carries the warning string *"LUI WARNING: Menu %s not precached! Unable to send
menu response."* (`0x8133b0`). Script receives `waittill("menuresponse", menu,
response)`.

Stock proof that the whole contract is used by the game itself, not only by mods —
`artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/gametypes_zm/_zm_gametype.gsc`:

- lines 1510–1529: `game["menu_leavegame"] = "popup_leavegame"`,
  `game["menu_restartgamepopup"] = "restartgamepopup"`, then 18
  `precachemenu(...)` calls (1512–1529), including `precachemenu("scoreboard")`.
- line 1540: every connecting player starts `menu_onmenuresponse()`.
- line 1550: `self waittill("menuresponse", menu, response)`; lines 1562–1620
  reopen menus; line 1625 `"endgame"`; line 1646 `"restart_level_zm"`;
  line 1655 `"killserverpc"`; line 1661 `"endround"`.
- `_menus.gsc` (MP) has the same shape with the same response strings.

### 2.3 Verdict for the panel

- **Viable**: a *stock* menu asset opened by our script, with the selection
  returned to GSC as a string. Navigation is native (old-UI `menuDef` or LUI
  element), so keyboard and controller work without any input builtin. This is the
  only demonstrated route to a navigable surface from server GSC.
- **Not viable today as a designed panel or list**: the name must resolve to an
  asset, and this project cannot author one. PC: installed OAT 0.34.0 cannot
  compile T6 `menu`/`menulist` (`frontend-menu.md` §1, loader registration disabled
  at `ObjLoaderT6.cpp:411-412`). Phone: the frontend ignores mod Lua in all four
  placement routes (SPEC §3.1, measured). The `.menu` payload inside
  `ui_zm.ff`/`patch_zm.ff` is compressed, and the T6 menu *dumper* is disabled
  (`ObjWriterT6.cpp:61-62`), so the stock assets cannot even be inspected or
  patched here.
- **Hazard**: the notify is a broadcast. Any script that opens a stock popup will
  also run the stock `menu_onmenuresponse` branch for that response, and
  `"endround"`, `"restart_level_zm"` and `"endgame"` all write death stats and
  call `add_weighted_down()` before notifying. A mod cannot "borrow" the leave-game
  popup without inheriting that behavior.

## 3. Script context during the native pause

### 3.1 The server frame is gated

`SV_RunFrame` (guest `0xf7cabc`) reads a server-state byte before running the game
frame:

```
f7cbd0  ldr  x0,[GOT(0x18fd000)+0x4dc]   ; svs
f7cbd8  ldrb w0,[x0,#0x2fc]
f7cbdc  cmp  w0,#0
f7cbe0  b.ne 0xf7cc10                    ; skip the game frame
f7cbf0  bl   G_RunFrame(level.time)
```

`G_RunFrame` (guest `0xa40438`) is the only driver of the server script VM and of
hud-element replication in that frame:

| callee | address | role |
|---|---:|---|
| `VM_Resume(0, …)` | `0xa40fb0` | resumes script threads |
| `VM_Resume(0, …)` | `0xa4132c` | second resume site |
| `G_UpdateHudElemsToClients` | `0xa41628` | pushes hud elem changes to clients |
| `ClientEndFrame` | `0xa416a0`, `0xa41738` | per-client frame |

Therefore, while that byte is non-zero, `level.time` does not advance, no script
`waittill` can be satisfied, and no hud-element update is produced. A save action
triggered *by* a pause-menu click cannot execute during the pause; it can only
execute before or after it.

### 3.2 Pause state on the guest

`sv_paused` (`0x3c691c4`), `cl_paused` (`0x1bd9420`), `cg_paused` (`0x1bcde88`),
`cg_drawpaused` (`0x1bc4d58`) exist as dvar storage, with descriptions *"Pause the
server"* (`0x11b5310`), *"Pause the client"* (`0x11b5320`) and *"Draw paused
screen"* (`0x11b3c8`). `SV_CheckPaused` (guest `0xf78fd0`) parses `sv_paused` and
gates on a `0x10` client flag plus a further `Dvar_GetInt`.

The **setter** of the `svs+0x2fc` byte was not located. Across the whole
disassembly there are 215 non-stack references to offset `0x2fc`; only 14 are
stores, and 13 of them are word stores in unrelated structs (`CG_ShutdownEntity`,
`VEH_UpdateAim`, `CG_AllocClientVehicle`, `CL_InitKeyCommands`, `Load_GfxWorld`,
`VEH_InitVehicle`, `NitrousVehicle__unpause_physics`, `hksi_lua_newstate`). The
single byte store is the clear inside `SV_Shutdown` (`0xf739f0`). So the code path
that turns the `sv_paused` dvar into that byte is not proven, and the guest could
even be a build where the server side of the pause is inert.

### 3.3 The client side

The in-game menu is client-side and guarded: `CL_ShouldAllowInGameMenu`
(`0x8b52ec`) combines a client flag (`cgs->… & 0x20`), a `cg+0x68958 & 0x1000`
test, and two dvars; `CL_ToggleMenu` sits at `0x8b5438`,
`CG_CloseInGameMenu_ClientHook` at `0x101d118`. `LUI_CoD_LuaCall_CanPauseZombiesGame`
(`0x1070188`) forwards to `Com_SessionMode_CanPauseZombiesGame` (`0x8eefc4`), which
checks a session-mode flag, two dvars and the session state — i.e. whether pause is
allowed is a session-mode decision, not a script one.

Whether hudelems keep *rendering* under the paused splash is a client draw
question; the `cg_drawpaused` dvar existing does not answer it. It is not settled
statically here, and experiment 1 settles it.

### 3.4 PC difference worth flagging

The PC executable contains `cl_paused` (`0x811fe8`) and `cg_drawpaused`
(`0x819f9c`) but **no `sv_paused` string at all**. Either the PC pause is
client-side only, or the server pause dvar is registered outside `t6zm.exe`
(Plutonium/bootstrapper). The PC `svs+0x2fc`-equivalent gate was not traced on a
stripped binary. Do not transfer the Android conclusion to PC.

### 3.5 What script sees

- `setdvar` / `setdvarint` exist as **server** builtins (guest `0x79a120`,
  `0x79a3c4`); `makedvarserverinfo` at `0x791100`.
- There is **no `getdvar`** in either T6 table. The only dvar *readers* are
  `getdebugdvar`, `getdebugdvarint`, `getdebugdvarfloat`, and they live in the
  **client** table (guest `0x676900`/`0x676a4c`/`0x676ba8`, PC `0x7beaa0` for the
  first). `CScr_GetDebugDvar` hashes the name, calls `Dvar_FindMalleableVar`, and
  returns `Dvar_ValueToString(...)` or `""`; no developer flag is checked in the
  body. Server GSC therefore cannot read `sv_paused` or any other dvar today.

## 4. Is there a script hook on the pause menu's Quit?

### 4.1 What does not exist

- No builtin named or shaped like `notifyonmenuresponse`; the notify name is the
  literal event string `"menuresponse"` delivered by `Cmd_MenuResponse_f`.
- Closing is reachable, opening and intercepting are not. `closemenu` (guest
  `0x86b0a4`) sends the server command `"M"` (`mov w3,#0x4d` at `0x86b168`) and
  `closeingamemenu` (guest `0x86afa4`) sends `"@"` (`mov w3,#0x40` at
  `0x86b070`), both through `SV_GameSendServerCommand(clientNum, 1, …)`. There is
  no counterpart that *opens* the native pause menu and none that reports what the
  player chose in it.
- The pause menu is LUI; its Quit button runs LUI code and reaches the engine
  through the session layer, not through GSC. Nothing in either builtin table can
  observe that click.

### 4.2 What does exist

`exitlevel` (functions id `0x17f`) — guest `0x77ffe0`, PC `0x852f70`, same body:

```
Scr_KillProbe_NotRetail("GScr_ExitLevel")
if (level+0x2b10 != 0) -> script error   ; "map_restart already called" when it is 1,
                                         ; "exitlevel already called" otherwise
level+0x2b10 = 3
level+0x1234 = 0
if (an argument is present) level+0x1234 = Scr_GetInt(0)
SV_MatchEnd()
ExitLevel()
```

(The guest tests `[level+0x2b10]` at `0x780000` and skips to the state change when
it is zero; PC tests `ds:0x233b290` at `0x852f75` the same way, and both error
strings exist in the PC executable at `0x855e60` and `0x83ec44`.) PC and guest
agree on both field offsets (`0x2b10`, `0x1234` relative to the level base recorded
in `RECON.md` §6b), which is a useful independent confirmation of that base. Stock
zombies uses this path for game over only (`_zm.gsc:2064`, `:3242`, `:4709`).

The **only** script-visible voluntary-quit event is the stock menu response
`"endround"` in `_zm_gametype.gsc:1661`:

```gsc
if ( response == "endround" )
{
    if ( !( isdefined( level.gameended ) && level.gameended ) )
    {
        self maps\mp\gametypes_zm\_globallogic::gamehistoryplayerquit();
        self maps\mp\zombies\_zm_laststand::add_weighted_down();
        self closemenu();
        self closeingamemenu();
        level.host_ended_game = 1;
        maps\mp\zombies\_zm_game_module::freeze_players( 1 );
        level notify( "end_game" );
    }
    ...
}
```

A mod can `level waittill("end_game")`, but that fires **after** the quit stat,
the weighted-down bookkeeping and the freeze. It cannot prevent them, and it
cannot suppress the summary that follows.

### 4.3 Consequence for SPEC §3.3

"Turn the pause menu's Quit into Save & Quit" is not implementable from GSC: the
entry is native LUI, and the only script-visible voluntary quit already carries
the game-over bookkeeping the spec wants to avoid. The three candidate shapes are
listed under "Impact on the design".

## 5. Three runtime experiments, in order

All three use the project's existing loose-script install path
(`tools/install_savequit.py`, see `installer-packaging.md`), run on **Android
first** (acceptance target) then PC, and write only to the log and to a
project-owned dvar bank. None of them proves persistence.

### E1 — Does the native pause freeze server script time?

- Deploy: one diagnostic script started at map start that `iprintln`s
  `tick <n> level.time <t>` every 0.5 s, then keeps running to the round-2
  boundary.
- Action: play to round 2 start, open the **native** pause menu, wait 20 s, close
  it, then reach the next round boundary. Repeat once with the pause opened for
  2 s.
- Proves: whether ticks stop during the pause, whether `level.time` advanced during
  the pause window (a frozen clock is the expected answer if `svs+0x2fc` is set),
  and whether a `wait` that was pending at pause time fires immediately on unpause
  or late. On the phone it also proves whether the server pause byte is ever set
  at all (see §3.2).
- Does not prove: hud-element rendering under the paused splash, client→server
  command delivery, or anything about PC's client-only pause.

### E2 — Does `precachemenu` + `openmenu` reach a real menu on the phone?

- Deploy: at map start, `precachemenu("savequit_probe")` then
  `self openmenu("savequit_probe")` in a guarded thread, plus a
  `waittill("menuresponse", menu, response)` logger; and a second, separately
  enabled probe that opens the stock name read from `game["menu_leavegame"]`.
- Action: watch the screen and the log; press back/escape, then confirm.
- Proves: whether the phone client renders old-UI menus at all (the port ships the
  old-UI code: `UI_OpenMenu_f 0x549464`, `UI_LoadIngameMenus 0xfbe5ec`,
  `Menus_SetupOpenMenu 0xfd6860`, `Script_ScriptMenuResponse 0x4f8484`), whether
  the second (`LUI open_ingame_menu`) command errors, and which response strings
  the stock popup emits.
- Does not prove: that we can author a custom menu asset — that stays blocked — nor
  that a response can be acted on *while paused* (E1 decides that).

### E3 — Can a HUD panel be navigated with gameplay buttons?

> Runtime result (PC) and the Android runbook: [`input-probes.md`](input-probes.md).
> Short version: the three buttons stay readable under `freezecontrols(1)`
> in gameplay, so the one-bit fallback is viable; the panel is not a menu.

- Deploy: a hudelem panel with three rows and a highlight, `freezecontrols(true)`
  on entry, a debounced reader for `usebuttonpressed()` /
  `meleebuttonpressed()` / `adsbuttonpressed()` (the body OR-s two consecutive
  button words, so the debounce must span at least two frames), each transition
  logged.
- Action: press and hold each button for 1 s, then tap; release controls and
  repeat.
- Proves: whether the gameplay-button builtins still report while controls are
  frozen and while no menu is open, whether a hold is distinguishable from a tap,
  and how many frames the value stays true after release.
- Does not prove: usability of a one-bit carousel, visual acceptance (SPEC §3.4),
  or that such a panel looks like a game menu rather than an overlay.

## Impact on the design (message to the pilot)

Three findings change the plan and should be decided before any panel code:

1. **A HUD-element menu cannot be navigated from GSC.** SPEC §3.1 asks for a panel
   "navigable with the controller and the keyboard"; no builtin returns a
   direction, dpad, axis or key state on either target, and the one generic
   `buttonpressed` returns `0`. The best pure-GSC fallback is a *one-bit* carousel
   driven by gameplay buttons (E3), which is a design regression, not a menu.
2. **The only native navigation route is a menu asset, and we cannot author one.**
   `openmenu` itself is fine — names are registered at runtime — but a name must
   resolve to a `menuDef` or a LUI element. OAT cannot compile T6 menus, the phone
   ignores frontend Lua, and the stock assets cannot be dumped with the installed
   tooling. This is the same blocker `frontend-menu.md` found, now with the runtime
   registration half removed from the list of unknowns.
3. **The pause is a bad place to run a save.** While the server frame is paused,
   no script thread resumes. So "user clicks Save & Quit in the pause menu, script
   writes the save" is not available: the write must happen before pausing, on
   resume, or in the quit path — and the only script-visible quit path already
   writes a death and freezes the players before notifying `"end_game"`.

Ranked options for the pilot:

- **A. Native hook, keep the UX of SPEC §3.3.** Hook the LUI pause menu's Quit or
  `CG_CloseInGameMenu_ClientHook:0x101d118`, and expose one GSC builtin that runs
  the save. Highest fidelity, needs a patch on both targets, and AGENTS.md requires
  a data-route blocker first — this report is that blocker for the input half and
  for the quit half.
- **B. Script-issued stock popup** (E2), accepting that the popup is a stock asset
  with stock labels and possibly destructive responses. Cheap to try, poor fit for
  §3.4 and for a *list* of saves.
- **C. HUD carousel with gameplay buttons** (E3), no patch, weak UX, and it does
  not solve the list either.
- **D. Move the entry out of the pause menu entirely.** Keep the save at the
  inter-round boundary the spec already chose, and trigger it from an in-world
  interaction instead of a menu: a `trigger_use` volume plus
  `usebuttonpressed()` is enough, and both are stock zombies primitives
  (`common_scripts/utility.gsc:1099` defines `trigger_use`,
  `_zm_equipment.gsc:149` waits on `"trigger"`, `_load.gsc:147` creates
  `"trigger_use"`). It needs no menu asset, no new input builtin and no patch, and
  it runs while the server frame is alive. Cost: SPEC §3.3's literal wording ("the
  pause menu's Quit becomes Save & Quit") and its "reachable from the pause menu"
  clause are given up; the quit itself would still be the stock one.

## Corrections to earlier notes

- **`getdvar` is not a builtin.** `RECON.md` §2.4 counted the *string* `getdvar` in
  both binaries and implied a script read path. Neither inventory registers it:
  server side has only `setdvar`/`setdvarint`/`makedvarserverinfo`; the readers are
  the client-only `getdebugdvar*`. Any design that reads a saved dvar from server
  GSC needs a different mechanism.
- **Guest handler symbols are unreliable.** The shared stub `0x3941cc` is labelled
  `Recorder_GotoTime_f`; the table rows `quitlobby`/`quitparty` also point at it.
  Cite the table name string (and the PC twin) instead of the guest symbol for any
  builtin handler.
- **`openmenu` no longer needs a zone-level menu list.** It needs a *name* in the
  32-slot precache block, which `precachemenu` can create at runtime. The residual
  requirement is the asset on the client, which is the known blocker.

## Unverified

- Whether the guest ever sets the `svs+0x2fc` pause byte (no setter found; E1
  decides). Until then "server script freezes on pause" is a structural
  consequence of `SV_RunFrame`, not an observed behavior.
- Whether hud elements keep rendering under the paused splash on either target.
- Whether client→server commands (`menuresponse`, `openmenu`) are still accepted
  while the server frame is skipped.
- The PC-side pause gate: `sv_paused` is absent from the PC executable's strings,
  and the stripped binary was not traced for the equivalent frame gate.
- Which stock menu emits which response string. `ui_zm.ff`/`patch_zm.ff` are
  compressed and the T6 menu dumper is disabled, so `popup_leavegame`'s action
  table (`scriptmenuresponse endround`?) is inferred from the GSC handler, not read.
- Whether the phone client renders old-UI menus at all, and whether
  `LUI open_ingame_menu` resolves there (E2).
- Whether `freezecontrols` suppresses the button bits read by `usebuttonpressed`
  (E3).
- Any Plutonium runtime extension that might add an input builtin; the guest
  carries `PlutoGetFunction_NotRetail` but no extension inventory exists.

## 2026-11-01: map-start choice and restore ordering

This investigation predates the deferred implementation below.

> **Correction (2026-11-16, audit §2.4/§3.3).** The next paragraph and the
> first paragraph of "deferred in-world choice" describe a call chain that no
> longer exists. `sq_map_start_hold`
> (`mod/_savequit_main.gsc`) calls `_savequit_provider::hold_choice()` /
> `loading_decided()` and then `_savequit_integration::map_start()`;
> `resume_if_saved` had no caller anywhere in `mod/` and was deleted as dead
> code. Nothing in `mod/` sets `startup_pending = 1` any more, so
> `provider::startup_tick` returns at its first test.

The current `mod/_savequit_main.gsc::sq_map_start_hold` calls
`_savequit_provider::resume_if_saved` and then `_savequit_integration::map_start`
synchronously. The latter sets `rt.entered` before restoring; `set_intent`
refuses subsequent choices. Therefore a background question started after this
call cannot affect the current restore. The Android Town experiment in
`research/round-gate-android.md` observed the initial callback holding the intro
black screen, and `research/evidence/android-gate/markers.log` contains its
measurements. The task report also describes later phone runs where waiting in
the callback returned to the lobby; their raw trace is not present here.

The alternative `main.gsc::sq_watch_round_boundary` waits on
`between_round_over` and runs asynchronously. The source ordering cited in
`_savequit_integration.gsc::round_boundary` does not establish scheduling of
that listener relative to the next spawner. Moving a restore there without such
proof could apply world state after spawning. No restore seam or default intent
has been changed on that basis. The diagnostic snapshot probe and its three-step
procedure are in `tools/probe/android-diag/`.

## Unverified

1. On Android, capture the current auto-resume baseline with the diagnostic probe
   and a screen recording, including callback and panel trace entries.
2. Instrument the synchronous spawner and boundary listener with ordered events;
   establish whether the listener completes before the next spawn on the phone.
3. Test a nonblocking question and the chosen proven seam with all three answers,
   timeout, dismissal, death, existing panel, no save and missing adapter. Capture
   the dvar trace and verify that no launch returns to the lobby.

## 2026-11-01: deferred in-world choice

The chosen implementation retains the existing synchronous restore seam.
`mod/_savequit_main.gsc::sq_map_start_hold` calls `resume_if_saved` then
`integration::map_start`; `mod/main.gsc::sq_watch_entry` later calls
`provider::startup_tick` and `startup_timeout_tick`. The provider requires
`rt.restored` and a live player, keeps the request pending while restoration is
in progress, discards it on `restore_failed` or `disabled`, preserves an existing
panel, and writes a new
intent to the archived `sq_intent` for the next launch. `resume` leaves the
current run unchanged. The offline provider harness uses a synthetic successful
restore fixture and exercises all choices and cancellation paths; it does not
model thread scheduling or actual spawn. The earlier Android aarch64 gate
observation remains `research/evidence/android-gate/markers.log`; it does not
prove this new panel.

## Unverified

1. Execute `tools/probe/android-diag/README.md` on Android with a supported save;
   record panel visibility, trace, all three choices and absence of lobby exit.
2. Verify archived `sq_intent` survives the intended relaunch and is consumed;
   repeat with explicit launch dvars.
3. Record timeout, dismissal, death, existing panel, no save and unsupported map
   on device; separately establish the PC behavior.

## 2026-11-01: restart probe safety dependency

The Android AArch64 builtin inventory `research/evidence/guest-server-builtins.tsv`
identifies `map_restart` as id `0x444`, handler `0x791758`. This is a table
entry, not a runtime observation. No before/after restart trace was collected
for this task.

A dvar counter alone cannot guarantee the requested one-restart limit while the
survival of `setdvar` across that same restart is the unknown. Starting from
counter `0`, the probe could write `1`, restart, and read `0` again if the
write is lost; the identical entry state would request another restart. The
same problem applies to a second dvar used as an arm flag unless its survival
is established independently. A `logprint` record does not itself provide a
script-readable guard. Consequently no restart probe or production restart
call has been added, and the deferred next-launch behavior remains in place.
The trace before and after the proposed restart is unavailable, not negative
proof of persistence.

## Unverified

1. Establish an independently persistent, script-readable one-shot guard on
   Android, or arrange an external watchdog that disables the probe after its
   first restart request. Verify the guard even when a dvar write is lost.
2. With that guard and a backed-up isolated profile, capture the pre-restart
   marker, restart request and subsequent entry in `t6requiem_log.txt`, plus
   `players/config_zm.cfg`; test a declared intent marker separately from the
   guard and identify lobby exit or hang with a bounded watchdog.
3. Only if the marker survives, implement and exercise the production intent
   and counter cleanup path. Otherwise retain the next-launch message and test
   a launcher relaunch or independently durable state as an alternative.

## 2026-11-01: non-restarting Android disk-flush probe

The earlier proposed restart probe is superseded by
`tools/probe/android-flush/zzz_sq_flush.gsc` and its ADB protocol in the adjacent
README. The standalone script logs before and after one `setdvar` to the archived
`sq_diag_probe_write`, using a fresh `sq_diag_probe_nonce`; both keys are explicitly declared in the isolated lab config by the runbook.
It never restarts the map. `tools/probe/android-flush/test_declarations.py`
checks the actual dvar references against those runbook declarations. Android AArch64's config-write call path is
cited in `research/android-port.md` §4; that static path does not establish
when a particular write reaches disk.

No device run was made: before/after device config and log traces are absent.
In particular, a later observed disk flush would not establish that a restart
immediately following `setdvar` cannot preempt the flush. The earlier note's
reference to `t6requiem_log.txt` for `logprint` is corrected: the Android gate
runbook identifies the active match `games_mp.log` as the logprint destination;
the port log is a separate artifact.

## Unverified

1. Capture prepared config, live PID-stamped ADB samples, match log and port log
   on Android; determine whether the nonce reaches disk during the same process.
2. Establish an external single-command transport and use the isolated observer
   described below for one externally initiated map reload.
3. Separately measure production intent consumption and evaluate launcher relaunch
   or independently durable state if persistence is not established.

## 2026-11-01: externally controlled map-restart observer

Pilot arbitration retains the production deferred in-world choice unchanged.
The standalone source `tools/probe/map-restart-observer/zzz_sq_restart_observer.gsc`
reads and logs `t6sq_map_entry_marker` on every entry, then writes and logs the
fixed test marker `sq_probe_written`. The marker is separate from `sq_intent`
and save storage. The script has no branch, callback, thread, external command,
include or restart call. `tools/probe/map-restart-observer/check.py` checks the
entire source and rejects missing or additional probe GSC files. The runbook
requires an isolated package and confirmation that no other custom scripts load.
The external operator must issue a single restart through an already-proven
transport; if none is established for the target, the procedure stops before
any deployment. The runbook declares the marker only in the lab config, not
in the production installer. It limits each observation phase to 60 seconds,
starting at map entry and at the single command respectively; timeout ends log
collection without another process action. The external one-shot action and
restart-free source, not the timers or marker survival, prevent a restart loop.

Offline evidence: the source guard passed and the isolated source compiled with
GSC Tool 1.6.2.364; the generated IWD contained one script. Source SHA-256
`1d410362b3dc1bb96b58bd6129bf75ca1af06f65747b3cd2194a10ed0ece848c`;
IWD SHA-256 `bde70e15dae40f4c25e883c5a9760c75cea757296b2bab97a7ced3123f42fb9f`.
These are build and source observations, not PC x86 or Android aarch64 runtime
results. No game, device, deployment or process interaction was performed.
The detailed protocol and stop conditions are in
`tools/probe/map-restart-observer/README.md`.

## Unverified

1. Establish from existing evidence an external single-command transport on PC;
   under separately authorized conditions, capture before/after marker logs.
2. Establish the same transport on Android and repeat with the isolated probe,
   retaining continuous logs and package/device identities.
3. Separately test actual `sq_intent` consumption and the deferred choice on both
   targets; this test marker cannot establish production intent persistence.
