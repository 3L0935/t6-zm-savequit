# Input, pause menu and quit paths

The GSC input surface and pause-menu context, the runtime input probes, the native pause-menu hook study, and the voluntary end-of-match paths.

This file merges former standalone research documents, one part each. Section numbers carry the part letter (`§B.3` is section 3 of part B); a bare `§n` inside a part refers to that part. Short aliases defined in a part preamble (for example **AF**, **AL**) keep pointing at the part they name.

| Part | Former file | Subject |
|---|---|---|
| A | `gsc-input-and-pause.md` | GSC input surface and pause-menu script context (PC + Android) |
| B | `input-probes.md` | Runtime input probes E3 and E2 (task 1245b280) |
| C | `native-pause-hook.md` | Native hook on the pause menu's Quit — feasibility (PC i386 + Android guest aarch64) |
| D | `voluntary-end-paths.md` | Voluntary end-of-match paths in T6 Zombies |

## Part A: GSC input surface and pause-menu script context (PC + Android)


2026-10-29. Static binary and script analysis for task `b8406a41`. No game launch,
no phone interaction, no write to the game install, the Wine prefix or
`storage/t6`. Every claim below is tied to a symbol, an address or a
disassembled body; the generated excerpts are in
[`evidence/gsc-input-pause-excerpts.txt`](evidence/gsc-input-pause-excerpts.txt)
and the builtin filter in
[`evidence/gsc-input-builtins.txt`](evidence/gsc-input-builtins.txt).

Question owner: this file. It does not restate `panel.md` (part H),
`resume.md` (part A) or `engine-notes.md` beyond what this task needed.

### Verdicts

| Question | Verdict |
|---|---|
| 1. GSC input for a navigable panel | **No.** The T6 builtin surface has no directional, dpad, stick-axis, mouse or keyboard-state function on either target. What exists is 16 gameplay-button reads (true for the current or the previous frame), one device-class query, one label string, and a `buttonpressed` that is hard-wired to return `0`. |
| 2. `openmenu` as the menu route | **Viable for a stock-asset dialog, not for a designed panel.** `precachemenu` + `openmenu` registers and opens an arbitrary *name* at runtime, but the name must resolve to a menu asset (old UI) or a LUI element, and this project cannot author either one today. Responses do come back to GSC. |
| 3. Script during the native pause | **Server script does not run while the server frame is paused.** `SV_RunFrame` skips `G_RunFrame`, and `G_RunFrame` is what resumes script threads (the code that *sets* that byte is unlocated — see Unverified and E1). Consequence: a GSC reaction to a pause-menu action cannot execute *during* the pause. |
| 4. Hook on the pause menu's Quit | **None exists.** Bounded negative over both builtin tables and the guest body of `CG_CloseInGameMenu_ClientHook`. The only script-visible voluntary-quit path is the stock `menuresponse`/`"endround"` branch, and it writes death stats before notifying `"end_game"`. |

**This changes the panel design (§3.1 / §3.3 of `docs/SPEC-v1.md`).** Read
"Impact on the design" at the end before planning the panel work.

### Evidence identities

| Item | Value |
|---|---|
| Android guest | `<APK>/assets/guest/t6zm_guest.elf`, AArch64 ELF32, symbols present, SHA-256 `6addeabea61ded13dc3b33a82197f287d29288e0a39549886530a50876925c71` |
| PC client | `…/Plutonium/games/t6zm.exe`, PE32 i386, stripped, SHA-256 `2aff340f22f0c68bf46511c7bbc6167e4bb84524817f54cae08e8f60e6f9afc3` |
| Builtin inventories | `evidence/guest-builtins.json`, `evidence/pc-builtins.json` (2 069 rows each, 1 760 distinct builtin ids each, **identical id sets**) |
| PC scripts | `artifacts/pc-round-source-recovered/source/patch_zm` (recovered from `patch_zm.ff`, see `gsc-sources.md` (part A)) |

Method. Guest: `nm -S -C` + `llvm-objdump -d` (REA's GNU objdump cannot decode this
ELF32/AArch64 pair, already recorded in `panel.md` (part H)). PC: `objdump -d -M
intel` at the handler addresses taken from the inventory. The inventories were
built from the resolver bodies (`evidence/pc-resolvers.asm`,
`evidence/audit_pc_tables.py`), not from string greps.

Guest table names are lost (`methods__00acc988`, …); the PC inventory carries the
real names. Join is on the builtin id, the table's own second word. **Guest
handler symbols are not reliable labels**: several real handlers carry the symbol
of an unrelated function, e.g. `0x3941cc` is printed as `Recorder_GotoTime_f` but
is the shared dead stub. The table name string plus the PC twin is authoritative.

### A.1 The input builtin table

#### A.1.1 What the tables contain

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

#### A.1.2 `buttonpressed` is dead, and this is not a port regression

Guest `PlayerCmd_buttonPressedDEVONLY` (`0xa15b3c`) is five instructions:
`str x0,[sp,#0x18]`, `mov w1,#0`, `mov w0,#0`, `bl Scr_AddInt<…>(0,0)`, `ret`. It
never reads a parameter and never touches a client. PC `0x857ff0` is
`push 0; push 0; call Scr_AddInt; ret`. Same result on both targets: the call
always yields `0`. The `DEVONLY` suffix explains it — this was a developer-gui
hook that shipped disabled.

#### A.1.3 What the three "real but narrow" builtins actually do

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

#### A.1.4 Where the real input data lives (native only)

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

#### A.1.5 Bounded negative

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

### A.2 The `precachemenu` / `openmenu` route

#### A.2.1 The chain, both targets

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

#### A.2.2 What comes back

`Cmd_MenuResponse_f` (guest `0xa1f818`, traced in `panel.md` §H.2) validates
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

#### A.2.3 Verdict for the panel

- **Viable**: a *stock* menu asset opened by our script, with the selection
  returned to GSC as a string. Navigation is native (old-UI `menuDef` or LUI
  element), so keyboard and controller work without any input builtin. This is the
  only demonstrated route to a navigable surface from server GSC.
- **Not viable today as a designed panel or list**: the name must resolve to an
  asset, and this project cannot author one. PC: installed OAT 0.34.0 cannot
  compile T6 `menu`/`menulist` (`panel.md` §H.1, loader registration disabled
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

### A.3 Script context during the native pause

#### A.3.1 The server frame is gated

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

#### A.3.2 Pause state on the guest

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

#### A.3.3 The client side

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

#### A.3.4 PC difference worth flagging

The PC executable contains `cl_paused` (`0x811fe8`) and `cg_drawpaused`
(`0x819f9c`) but **no `sv_paused` string at all**. Either the PC pause is
client-side only, or the server pause dvar is registered outside `t6zm.exe`
(Plutonium/bootstrapper). The PC `svs+0x2fc`-equivalent gate was not traced on a
stripped binary. Do not transfer the Android conclusion to PC.

#### A.3.5 What script sees

- `setdvar` / `setdvarint` exist as **server** builtins (guest `0x79a120`,
  `0x79a3c4`); `makedvarserverinfo` at `0x791100`.
- There is **no `getdvar`** in either T6 table. The only dvar *readers* are
  `getdebugdvar`, `getdebugdvarint`, `getdebugdvarfloat`, and they live in the
  **client** table (guest `0x676900`/`0x676a4c`/`0x676ba8`, PC `0x7beaa0` for the
  first). `CScr_GetDebugDvar` hashes the name, calls `Dvar_FindMalleableVar`, and
  returns `Dvar_ValueToString(...)` or `""`; no developer flag is checked in the
  body. Server GSC therefore cannot read `sv_paused` or any other dvar today.

### A.4 Is there a script hook on the pause menu's Quit?

#### A.4.1 What does not exist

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

#### A.4.2 What does exist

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

#### A.4.3 Consequence for SPEC §3.3

"Turn the pause menu's Quit into Save & Quit" is not implementable from GSC: the
entry is native LUI, and the only script-visible voluntary quit already carries
the game-over bookkeeping the spec wants to avoid. The three candidate shapes are
listed under "Impact on the design".

### A.5 Three runtime experiments, in order

All three use the project's existing loose-script install path
(`tools/install_savequit.py`, see `release-packaging.md` (part D)), run on **Android
first** (acceptance target) then PC, and write only to the log and to a
project-owned dvar bank. None of them proves persistence.

#### E1 — Does the native pause freeze server script time?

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

#### E2 — Does `precachemenu` + `openmenu` reach a real menu on the phone?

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

#### E3 — Can a HUD panel be navigated with gameplay buttons?

> Runtime result (PC) and the Android runbook: [`input-and-quit.md` (part B)](input-and-quit.md#part-b-runtime-input-probes-e3-and-e2-task-1245b280).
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

### Impact on the design (message to the pilot)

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
   tooling. This is the same blocker `panel.md` (part H) found, now with the runtime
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

### Corrections to earlier notes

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

### Unverified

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

### 2026-11-01: map-start choice and restore ordering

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
`research/resume.md` (part G) observed the initial callback holding the intro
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

### Unverified

1. On Android, capture the current auto-resume baseline with the diagnostic probe
   and a screen recording, including callback and panel trace entries.
2. Instrument the synchronous spawner and boundary listener with ordered events;
   establish whether the listener completes before the next spawn on the phone.
3. Test a nonblocking question and the chosen proven seam with all three answers,
   timeout, dismissal, death, existing panel, no save and missing adapter. Capture
   the dvar trace and verify that no launch returns to the lobby.

### 2026-11-01: deferred in-world choice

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

### Unverified

1. Execute `tools/probe/android-diag/README.md` on Android with a supported save;
   record panel visibility, trace, all three choices and absence of lobby exit.
2. Verify archived `sq_intent` survives the intended relaunch and is consumed;
   repeat with explicit launch dvars.
3. Record timeout, dismissal, death, existing panel, no save and unsupported map
   on device; separately establish the PC behavior.

### 2026-11-01: restart probe safety dependency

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

### Unverified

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

### 2026-11-01: non-restarting Android disk-flush probe

The earlier proposed restart probe is superseded by
`tools/probe/android-flush/zzz_sq_flush.gsc` and its ADB protocol in the adjacent
README. The standalone script logs before and after one `setdvar` to the archived
`sq_diag_probe_write`, using a fresh `sq_diag_probe_nonce`; both keys are explicitly declared in the isolated lab config by the runbook.
It never restarts the map. `tools/probe/android-flush/test_declarations.py`
checks the actual dvar references against those runbook declarations. Android AArch64's config-write call path is
cited in `research/t6requiem-port.md` §F.4; that static path does not establish
when a particular write reaches disk.

No device run was made: before/after device config and log traces are absent.
In particular, a later observed disk flush would not establish that a restart
immediately following `setdvar` cannot preempt the flush. The earlier note's
reference to `t6requiem_log.txt` for `logprint` is corrected: the Android gate
runbook identifies the active match `games_mp.log` as the logprint destination;
the port log is a separate artifact.

### Unverified

1. Capture prepared config, live PID-stamped ADB samples, match log and port log
   on Android; determine whether the nonce reaches disk during the same process.
2. Establish an external single-command transport and use the isolated observer
   described below for one externally initiated map reload.
3. Separately measure production intent consumption and evaluate launcher relaunch
   or independently durable state if persistence is not established.

### 2026-11-01: externally controlled map-restart observer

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

### Unverified

1. Establish from existing evidence an external single-command transport on PC;
   under separately authorized conditions, capture before/after marker logs.
2. Establish the same transport on Android and repeat with the isolated probe,
   retaining continuous logs and package/device identities.
3. Separately test actual `sq_intent` consumption and the deferred choice on both
   targets; this test marker cannot establish production intent persistence.

## Part B: Runtime input probes E3 and E2 (task 1245b280)


2026-10-29/30. Runtime probe work continuing
[`input-and-quit.md` (part A)](input-and-quit.md) §A.5. PC evidence only in this
revision: Android is prepared and **BLOCKED** (see the runbook at the end).
It does not restate `panel.md` (part H),
`resume.md` (part A) or `storage.md` (part B).

### Verdicts

| Probe | Verdict |
|---|---|
| **E3** — are gameplay buttons readable under `freezecontrols(1)`? | **Yes for all three tested buttons, in gameplay, on PC.** `usebuttonpressed()` (`+activate`, keyboard E), `meleebuttonpressed()` (Q) and `adsbuttonpressed()` (right mouse) each produced edges *inside* the frozen window. The hudelem panel stays on screen under `freezecontrols(1)` with its highlight on the held row. |
| E3 — tap vs hold | **Distinguishable in samples** (tap 2–3 samples, hold 19+), but the exact release tail is **not** measured reliably: synthetic XTest input occasionally loses the key release and latches a bit for seconds. Needs a human-operated repeat. |
| E3 — button already held when the panel opens | **Not captured.** Every run logged `INIT value=0`; the first poll happens while the Buried intro cutscene is still playing, and gameplay input is ignored there. The guard (initial state is never a press) is covered by `tools/test_input_probe`, not by runtime. |
| **E2** — `precachemenu`/`openmenu` on the phone | **Not executed** (Android blocked). Scenario and commands ready below. |

This does **not** prove SPEC §3.4 visual acceptance, and it does not make the
input surface navigable: no builtin returns a direction, dpad, axis or key
state (`input-and-quit.md` §A.1.5). E3 says the *one-bit* fallback works, not
that a one-bit carousel is a menu.

### Evidence identities

| Item | Value |
|---|---|
| PC client | `…/Plutonium/games/t6zm.exe`, PE32 i386, SHA-256 `2aff340f22f0c68bf46511c7bbc6167e4bb84524817f54cae08e8f60e6f9afc3` |
| Prefix | `<WINE_PREFIX>` (GE-Proton 11-9, launched through `umu-run`) |
| Map / gametype | `zm_buried`, `zclassic` (solo, offline) |
| Probe source | `tools/probe/input/zzz_sq_input.gsc` + `_sq_input_edges.gsc`, SHA-256 `9ac616fa…08bda8` / `17ec166c…013a7` |
| Probe logic test | `tools/test_input_probe` (GSC source executed by `tools/lib/gsc_offline.js` against `tools/lib/input_edges.py`) |
| Raw trace | [evidence/input-probes-pc.log](evidence/input-probes-pc.log) |
| Panel screenshots | [evidence/input-probe-frozen.png](evidence/input-probe-frozen.png) (title `FROZEN`, melee row highlighted), [evidence/input-probe-open.png](evidence/input-probe-open.png) |

### E3 — scenario, as deployed

`zzz_sq_input.gsc` is one loose raw script plus the include that holds its state
machine. Sequence: find the player (`getplayers()`, fallback `level.player`) →
wait until `level.round_number >= 1` + 3 s → build a 3-row hudelem panel with a
highlight bar → `freezecontrols(1)` → **FROZEN 35 s** → `freezecontrols(0)` →
**OPEN 35 s** → summary → destroy.

Each row is polled every `wait 0.02` by its own thread through
`sq_edges_step()`: first sample = initial state (`INIT`, never a press), then
`DOWN` on the 0→1 edge and `UP <run>` on 1→0, where `run` is the number of
consecutive true samples. A heartbeat logs `HB` and a 20-sample `GRID` block
gives the tick grid: **50 ms per sample**, i.e. one server frame at `sv_fps` 20.

Deployment (PC, loose script, the same destination the installer uses for
scripts):

```sh
ROOT=<PLUTONIUM>/storage/t6
cp tools/probe/input/zzz_sq_input.gsc tools/probe/input/_sq_input_edges.gsc "$ROOT/raw/scripts/zm/"
cp tools/probe/input/pc/zzz_sq_input_verbose.gsc "$ROOT/raw/scripts/zm/"   # PC only: logprint mirror
```

`logprint()` produced **no** sink on this PC build (nothing in `console.log`,
`console_zm.log` or `main/games_mp.log`), so the PC deployment adds
`zzz_sq_input_verbose.gsc`, whose `main()` sets `level.sq_input_verbose`; the
probe then mirrors every line through `println()`. That mirror must never be
deployed on the port (`println` is the reported crash candidate,
`t6requiem-port.md` §F.3). On the port `logprint` is the route that works.

#### Raw trace, frozen window (t=3500 → 38500 ms)

```
SQIN INIT use value=0 frame=0 t=3500
SQIN INIT melee value=0 frame=0 t=3500
SQIN INIT ads value=0 frame=0 t=3500
SQIN BOOT map=zm_buried t=3500 frame=0
SQIN PHASE FROZEN frame=0 t=3500 health=5000 downed=0
SQIN GRID t=4000 … t=4950            (20 samples, 50 ms apart)
SQIN DOWN ads n=1 frame=410 t=24050
SQIN UP ads n=1 run=2 frame=412 t=24150
SQIN DOWN ads n=2 frame=434 t=25250
SQIN DOWN melee n=1 frame=460 t=26550
SQIN UP melee n=1 run=3 frame=464 t=26700
SQIN DOWN melee n=2 frame=478 t=27400
SQIN DOWN use n=1 frame=552 t=31100
SQIN UP use n=1 run=2 frame=554 t=31200
SQIN DOWN use n=2 frame=560 t=31500
SQIN PHASE OPEN frame=700 t=38500 health=5000 downed=0
```

Every one of those DOWN/UP lines is between `PHASE FROZEN` and `PHASE OPEN`:
the three builtins keep reporting while the controls are frozen, and the server
VM keeps running (`HB` lines continue through the window).

#### Raw trace, open window

```
SQIN UP melee n=2 run=337 frame=814 t=44250
SQIN UP use n=2 run=257 frame=816 t=44350
…
SQIN PHASE DONE frame=1400 t=73500 health=5000 downed=0
SQIN SUM use down=4 up=4 true_samples=286 max_run=257 last_run=22
SQIN SUM melee down=5 up=5 true_samples=367 max_run=337 last_run=16
SQIN SUM ads down=4 up=4 true_samples=428 max_run=385 last_run=32
```

The 257- and 337-sample runs correspond to a key physically held across the
phase boundary (E held ~17 s during match start). They are **too long for the
melee hold that was actually sent** (~2 s), which is the latch problem below.

#### What the screenshots show

`input-probe-frozen.png`: gameplay on Buried, panel at screen centre reading
`SQ INPUT PROBE - FROZEN`, rows `melee` (with the white highlight bar behind it
and the held marker), `use -`. `input-probe-open.png`: same panel with the
`OPEN` title. So the panel is drawn and legible under `freezecontrols(1)`, and a
held button is visually distinct from an idle one.

### What is proven, and what is not

Proven on PC (log + screenshots above):

1. A loose raw script in `raw/scripts/zm/` runs on Plutonium T6; `main()` and
   `init()` are executed (`Script source … loaded successfully from raw`).
2. `freezecontrols(1)` does **not** suppress `usebuttonpressed()`,
   `meleebuttonpressed()` or `adsbuttonpressed()` in gameplay.
3. The hudelem panel keeps rendering and updating under `freezecontrols(1)`.
4. Tap and hold produce different run lengths (2–3 vs 19+ samples) on the same
   poll loop.
5. `usebuttonpressed()` follows the keyboard `+activate` binding (E), not
   `+reload` (R): an R press produced no `use` edge in the same window.
6. The sample period is one 50 ms server frame (`GRID`, `sv_fps` 20).

Not proven / contaminated (see `Unverified` at the end):

- Exact release tails. Synthetic `xdotool` key events sometimes lose the
  release, so a bit can stay true for seconds (the 257/337-sample runs).
- The "already held at panel open" runtime case: input during the intro
  cutscene is ignored, and the probe's first poll always lands there.
- Anything on the phone.

Two probe bugs were found and fixed by these runs, worth keeping:

- `waittillframeend` in a tight `while (true)` loop **hangs the server** on
  Plutonium PC: `level.time` froze at 550 ms while the loop counter reached
  26 000 and the game had to be killed. Use a timed `wait` for polling.
- T6 copies arrays across a call boundary: `st = step(st, v)` must store the
  returned state back, otherwise the machine restarts at every sample (the
  first version logged `INIT` every frame).

### E2 — phone: scenario and commands (BLOCKED)

Not executed: the Android lab was locked/closed for most of this task. The
scenario below is the one from `input-and-quit.md` §A.5, made runnable.

```sh
# 1. build the two probes as port bytecode (one file, include is inlined)
tools/build_mod.sh --source tools/probe/input --output build/probe-input --compile-gsc
unzip -p build/probe-input/mod.iwd scripts/zm/zzz_sq_input.gsc > build/probe-input/zzz_sq_input.gsc
sha256sum build/probe-input/zzz_sq_input.gsc

# 2. deploy as a loose script next to the existing ones (backup first)
adb shell "sha256sum /sdcard/Emu/pluto_t6_full_game/players/config_zm.cfg"
adb pull /sdcard/Emu/pluto_t6_full_game/players/config_zm.cfg backup-config_zm.cfg
adb push build/probe-input/zzz_sq_input.gsc /sdcard/Emu/pluto_t6_full_game/scripts/zm/zzz_sq_input.gsc

# 3. launch, Zombies > Solo > Green Run > Town > Survival > Start Match
adb shell am start -n com.t6requiem.bo2arm/org.wiiucoop.bo2android.MenuActivity
# navigation coordinates measured in research/resume.md (part G) (2448x1848):
#   Zombies (1810,850)  Solo Play (960,770)  Green Run (1224,850)
#   Town (1290,690)     Survival heading (1660,575)  Start Match (260,250)

# 4. E3 inputs: touch buttons. Hold = one swipe with a duration, tap = input tap.
adb shell input swipe 2200 1500 2200 1500 1000   # hold the use/fire button 1 s
adb shell input tap 2200 1500                    # tap the same button
# repeat for the melee and ADS buttons at their measured coordinates

# 5. read the trace: logprint writes games_mp.log, not the guest log
adb shell "cat /sdcard/Emu/pluto_t6_full_game/mods/*/games_mp.log" | grep SQIN
adb shell screencap -p /sdcard/sq_e3.png && adb pull /sdcard/sq_e3.png

# 6. E2: second, separately enabled probe — precachemenu + openmenu + menuresponse
#    (same script skeleton, guarded thread), plus the stock name from
#    game["menu_leavegame"]; watch the phone screen and the same log.

# 7. cleanup
adb shell "rm /sdcard/Emu/pluto_t6_full_game/scripts/zm/zzz_sq_input.gsc"
adb push backup-config_zm.cfg /sdcard/Emu/pluto_t6_full_game/players/config_zm.cfg
```

Unknown before the run: the on-screen touch-button coordinates on the port (the
port's control overlay has never been captured), and whether touch buttons set
the same bits as the gamepad ones. Both are part of what E3 on Android answers.

### Next three experiments, in order

1. **Human-operated PC repeat** of the same run, hands on the keyboard, to get
   honest release tails and the "held at open" case (hold E before the cutscene
   ends, keep holding until `INIT`). Success: `INIT value=1` once, and
   `UP run` within a few frames of the physical release.
2. **Android E3** with the runbook above, after capturing the touch overlay
   layout. Success: the same three `DOWN`/`UP` lines inside the FROZEN window,
   plus a screenshot of the panel on the phone.
3. **E2 on Android** (`precachemenu`/`openmenu`), including the stock
   `popup_leavegame` name and the `LUI open_ingame_menu` error line. Success:
   a rendered popup and a logged `menuresponse` pair.

### Corrections to earlier notes

- **`logprint()` is not a PC trace sink** with a loose raw script: no line
  reached `console.log`, `console_zm.log` or `main/games_mp.log`. On the port it
  is the working route (`resume.md` (part G)). Use `println` for PC probes.
- **`waittillframeend` is not a safe poll yield** (see above). Stock uses it in
  client scripts and in waits that are already frame-paced.
- **`isdowned()` is BO3+**, not a T6 builtin: the first probe build died with
  `Unresolved external : "isdowned"` and `SV_Shutdown`. T6 stock tests
  `isdefined(self.revivetrigger)` (`_zm_laststand.gsc:56`).
- **`usebuttonpressed()` is bound to `+activate` (E)**, not `+reload` (R), on a
  keyboard-only bind set.

### Unverified

- Release tail in frames/ms on either target (synthetic input is unreliable).
- A button already held at the first poll (`INIT value=1`) — never observed.
- Whether `freezecontrols` suppresses any button on the port; PC says it does
  not for melee/ADS and did report use inside the window.
- Whether the port's touch buttons drive the same button bits at all.
- E2 in every respect: nothing was run.
- Whether the panel remains drawn during the *native pause* (a different
  question from `freezecontrols`; still open in `input-and-quit.md` (part A)).
- `sv_fps` was not read directly; 50 ms per sample is inferred from `GRID` and
  from the heartbeat (`HB` 1000 ms apart = 20 samples).

## Part C: Native hook on the pause menu's Quit — feasibility (PC i386 + Android guest aarch64)


2026-10-29. Study for task `378bed41`. **No patch was applied, no byte written into
the game install, the Wine prefix, `storage/t6` or the APK.** Everything below is
read from the shipped binaries and the shipped Lua assets; the runtime experiments
are listed, not run.

This file owns the native-hook question only. The round lifecycle is owned by
`resume.md` (part A), the GSC input surface and the pause context by
`input-and-quit.md` (part A), the storage route by `storage.md` (part B). It does not
re-argue `docs/SPEC-v1.md` §3.5 (route D for v1).

### Verdict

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

### C.1 Targets, digests, method

| Target | Path | Identity |
|---|---|---|
| Android guest | `<APK>/assets/guest/t6zm_guest.elf` | AArch64 ELF32, symbols, SHA-256 `6addeabea61ded13dc3b33a82197f287d29288e0a39549886530a50876925c71` |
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

### C.2 The interception point

#### C.2.1 Correction: the documented hook is the wrong end of the chain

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

#### C.2.2 The real chain, from the button to the engine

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

#### C.2.3 Where each call lands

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

#### C.2.4 Who decides to leave, and what it reads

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

#### C.2.5 The stock screen the spec wants to avoid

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

### C.3 What a patch should expose to GSC

#### C.3.1 Not a new builtin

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
[storage.md](storage.md#part-c-save-format-v1-executable-offline-contract); until an experiment shows that returning
from the command implies the bytes are on disk, the native side must key on a
GSC-set dvar that the mod writes *after* it has re-read its own file (or after a
second `cmdexec` returns), not on the first `setdvar` it sees. §4.2 step 5 is
written that way.

#### C.3.2 The patch shapes, with byte counts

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

### C.4 The safe execution order

#### C.4.1 Why nothing can run during the pause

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

#### C.4.2 The order that writes before quitting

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
   behaviour is `Unverified` in [storage.md](storage.md#part-c-save-format-v1-executable-offline-contract), so step 5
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

### C.5 Fragility

#### C.5.1 Nature of the hook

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

#### C.5.2 The cheap alternative that must be tested first

`ui_mp/t6/hud/endgamepopup.lua` is a **mod-replaceable asset**, not native code.
The Android loader explicitly tries mod Lua before stock Lua:
`hksL_loadfile_FastFile:0x1048cf0` → `hks_readModLuaFile:0x10485f0` at
`0x1048d48`, before the patch/raw/original/builtin fallbacks
(`panel.md` §H.3). Replacing `FinishEndGame` with a version that calls
`Engine.SetActiveMenu(controller, 0)`, sends a marker to GSC and otherwise does
nothing gives the same UX with **0 native bytes** on the phone.

That route is only a candidate: the gating dvar of the mod-Lua seam was never
resolved, the pause menu is loaded with `ui_mp/...` (is `ui_mp` even mounted from
mods on the phone?), and PC has no evidence of mod-Lua loading at all. It is
still the right thing to test before committing to a patch, because it is also
the only route that survives a port update.

### C.6 Verdict and cost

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

#### C.6.1 Three experiments, in order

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

### C.7 Corrections to earlier notes

- **`CG_CloseInGameMenu_ClientHook` is not a Quit hook.** It is the
  engine→LUI `close_all_ingame_menus` event, called from the server command
  handler `CG_DeployServerCommand` (guest `0x5d1fd0`). The PC build emits the
  same event from two inline sites (`0x404659`, `0x5d2b4d`) around the literal
  `close_all_ingame_menus` (`0xc40cd8`). `input-and-quit.md` §A.4.5 option A
  and `docs/SPEC-v1.md` §3.5 cite it as a candidate; it is not one.
- **The pause gate is `SV_Frame`, not the `svs+0x2fc` byte.**
  `SV_Frame` (`0xf7af58`) calls `SV_CheckPaused` (`0xf78fd0`) and then either
  `SV_WaitServer` (`0xf7d6a8`) or `SV_FrameInternal` (`0x51f514`). The byte gate
  inside `SV_RunFrame` exists but nothing in this binary sets it (only
  `SV_Shutdown` clears it). The *consequence* in `input-and-quit.md` §A.3.1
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

### Unverified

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
  the bytes reached the disk ([storage.md](storage.md#part-c-save-format-v1-executable-offline-contract) leaves it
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
  `input-and-quit.md` §A.3.2 is still the reference.

## Part D: Voluntary end-of-match paths in T6 Zombies


task `t_2f9ed939` ("Verifier si T6 zombies a une fin de
partie volontaire"). It answers the `notes/BACKLOG.md` open question and settles
the SPEC-v1 §3.3 row "Voluntary end of the match (exfill-style exit), if T6 has
one". It does not own the quit paths (`research/input-and-quit.md` (part A),
`research/input-and-quit.md` (part C)) or the per-map quest mechanics
(`research/prison.md` (part A), `research/buried.md` (part A),
`research/die-rise.md` (part A)).

Measured on 2026-11-14 against the **PC x86 retail fastfiles** in
`<BO2>/zone/all`, decompiled locally (see
[Reproduce](#reproduce)). No game was launched; nothing was written outside this
worktree's ignored `artifacts/`.

### Answer

**Yes, one exists, and it is reachable in solo: the Origins easter egg.** It is
not an exfil mechanic — it is the quest completion sequence, and it terminates
the match exactly like a game over: white fade, `game_over_ee` music, the
`_zombie_game_over` HUD state, then `level notify( "end_game" )`.

| Map (zone) | Voluntary end of the match | Reached in solo? | Evidence |
|---|---|---|---|
| Origins (`zm_tomb`) | **yes** — EE completion ends the match | **yes**, no player-count gate on the path | `zm_tomb_ee_main.gsc:230-247`, notified at `:246` |
| Mob of the Dead (`zm_prison`) | **yes** — "Pop Goes the Weasel" final showdown ends the match | **no**, co-op only | `zm_prison_sq_final.gsc:672`, gated at `:267` and `:386` |
| TranZit (`zm_transit`) | no — quest only notifies `transit_sidequest_achieved` | – | `zm_transit_sq.gsc:934` |
| Die Rise (`zm_highrise`) | no — quest only notifies `highrise_sidequest_achieved` | – | `zm_highrise_sq.gsc:714` |
| Buried (`zm_buried`) | no — quest notifies `buried_sidequest_achieved`, sets the Maxis/Richtofen completion flag and hands out rewards; the match continues | – | `zm_buried_sq.gsc:378-396`, rewards at `:431` |
| Nuketown (`zm_nuked`) | no — no `end_game` producer at all in the zone | – | `grep -rn end_game source/zm_nuked*` → empty |

Two secondary voluntary exits exist only through the pause menu; both are
already covered by the mod (see [Impact](#impact-on-save--quit)).

### Origins: the retail solo case

Path, end to end:

- `maps/mp/zm_tomb_ee_main.gsc:49` registers the side quest
  `little_girl_lost` with `::complete_sidequest` as the framework's
  `complete_func`.
- The eight steps declare themselves as stages
  (`zm_tomb_ee_main_step_1..8.gsc:11..16`), the last one calling
  `stage_completed( "little_girl_lost", ... )` (`step_8.gsc:66`).
- The framework fires the completion callback when every declared stage is
  complete: `_zm_sidequests.gsc:882-883`
  (`sidequest thread [[ sidequest.complete_func ]]()`).
- `complete_sidequest()` (`zm_tomb_ee_main.gsc:230`) then does, in this order:
  - `:232` `level.sndgameovermusicoverride = "game_over_ee"`
  - `:236-240` `freezecontrols( 1 )` + `fadetoblackforxsec( 0, 5, 0.5, 0, "white" )`
    per player
  - `:241` `playsoundatposition( "zmb_squest_whiteout", ... )`
  - `:243` `level.custom_intermission = ::player_intermission_ee`
  - `:244` `level setclientfield( "ee_ending", 1 )` (registered as a world
    clientfield at `:29`)
  - `:246` `level notify( "end_game" )`
- `player_intermission_ee()` (`:300`) is the ending screen and it notifies
  `_zombie_game_over` (`:307`), i.e. the engine's own game-over HUD state — the
  ending and a death present the same screen family.

Solo reachability: no `players.size`, `is_solo` or `forever_solo` gate appears
anywhere in `zm_tomb_ee_main*.gsc` (the only player loop is `:360`, a per-player
loop, not a minimum count). The stage predicates are the gates (all four staffs
crafted/upgraded/placed, the mech-zombie fight, the Maxis drone, souls, the
quadrotor), and those are the known solo-attainable Origins steps. **Not run in
game** — see [Unverified](#unverified).

There is a second, **dev-only** caller of `complete_sidequest()` at `:497`,
inside the `/# ... #/` block opened at `:434` and closed at `:510`
(`watch_devgui_ee_main`, driven by the debug dvar `ee_main_end_level`, registered
as a devgui command at `:427`). It is compiled out of retail behaviour and must
not be cited as the retail trigger.

### Mob of the Dead: real, but co-op only

The ending sequence is real and it terminates the match, but solo cannot enter
it:

- `zm_prison_sq_final.gsc:267` — `if ( players.size > 1 )` guards the
  Arlington presence check that arms the afterlife flight trigger; the `else if`
  at `:283-287` force-disables that trigger in solo.
- `:386` — `if ( players.size < 2 ) continue;` in `final_flight_trigger()`
  refuses the boarding attempt outright with one player.
- `final_flight_player_thread()` sets `level.final_flight_activated = 1` at
  `:442` and calls `stage_final()` at `:505`; `stage_final()` is only called
  from that thread. So in solo the whole final phase is unreachable.
- The showdown then ends with the ending message and fade
  (`:619-624` good ending, `:637-642` bad ending,
  `create_ending_message( &"ZM_PRISON_GOOD" / &"ZM_PRISON_BAD" )`,
  `sndgameovermusicoverride = "game_over_final_good" / "game_over_final_bad"`)
  and `:672` `level notify( "end_game" )`.

`level.final_flight_activated` has exactly one retail writer, `:442` (the other,
`zm_alcatraz_sq.gsc:290`, sits inside the devgui `alcatraz_final_battle`
watcher). The normal plane trip to the bridge — the Pack-a-Punch route, which
*solo* does use — runs `plane_boarding_thread()` and never sets it
(`zm_alcatraz_sq.gsc:1183+`, `on_a_plane = 1` without the final-flight flag).

### Impact on Save & Quit

The mod's contract is already the right one and needs no code change:

- `mod/_savequit_integration.gsc:489-492` (`host_ended`) treats
  `level.host_ended_game` as the *only* voluntary-exit marker, and
  `final_death()` (`:494+`) destroys the save for any `end_game` that does not
  carry it. Neither ending above sets `host_ended_game`: Mob's `stage_final`
  and Origins' `complete_sidequest` notify `end_game` bare, exactly like the
  death paths (`_zm.gsc:1284`, `:1518`, `:4295`, `:4308`, `:5423`).
- Consequence: finishing the Origins EE in a v1 run **destroys that map's
  save**, which is what `docs/SPEC-v1.md:323` already prescribes ("treated
  exactly like a game over: save destroyed"). No implementation gap, only the
  confirmation that the row is no longer conditional.
- No capture guard is needed for the Origins ending either: it freezes controls
  and notifies `end_game` within `wait_network_frame()`
  (`zm_tomb_ee_main.gsc:245-246`), so an inter-round boundary cannot be reached
  after it; and any boundary write that did land in that final frame is
  destroyed one notification later by `final_death()`.
- The Mob guard `refuse:prison-final-flight`
  (`mod/_savequit_prison_afterlife.gsc:66`, predicate
  `level.final_flight_activated == 1`) stays correct but is **unreachable in
  solo v1**: it can only fire in a co-op game. It costs nothing and keeps the
  co-op path honest if v1 ever grows; it is not evidence of a solo ending.

Menu-based voluntary exits, for completeness (both out of this question, both
already handled or scoped):

| Path | Script | Mod status |
|---|---|---|
| Pause menu quit / "End Game" (non-splitscreen PC) | `_zm_gametype.gsc:1661-1671`: sets `level.host_ended_game = 1` at `:1669`, notifies `end_game` at `:1671` | handled: `host_ended()` keeps the save |
| Splitscreen "endgame" menu response | `_zm_gametype.gsc:1625-1639`, same flag at `:1637` | handled by the same predicate |
| Pause menu "Restart Level" | `_zm_gametype.gsc:1646-1652` → `missionfailed()` (engine builtin, no GSC body in any extracted zone) | **not proven**: no `end_game` notify is visible in script; see Open items |

Modes that have their own win/loss endings are all multiplayer and out of v1
scope: `zcleansed.gsc:601` (`registertimelimit( 0, 1440 )`) → `:608` `end_game`,
`zgrief.gsc:121`, `zmeat.gsc`, and `_zm_game_module.gsc:305` (encounter/Grief
winner). None of them is on the solo classic path.

### Reproduce

```sh
cd <worktree>
Z=<BO2>/zone/all
python3 tools/gsc_sources.py \
  --unlinker <OAT>/Unlinker --gsc-tool <gsc-tool>/gsc-tool --timeout 300 \
  --output artifacts/gsc-maps \
  $Z/zm_prison.ff $Z/zm_transit.ff $Z/zm_buried.ff $Z/zm_highrise.ff $Z/zm_nuked.ff $Z/zm_tomb.ff
python3 tools/gsc_sources.py ... --output artifacts/gsc-mapspatch \
  $Z/zm_prison_patch.ff $Z/zm_buried_patch.ff $Z/zm_transit_patch.ff \
  $Z/zm_highrise_patch.ff $Z/zm_nuked_patch.ff $Z/zm_tomb_patch.ff \
  $Z/zm_transit_dr.ff $Z/zm_transit_dr_patch.ff
python3 tools/gsc_sources.py ... --output artifacts/gsc-patchzm $Z/patch_zm.ff $Z/common_zm.ff
```

Tool versions and digests verified against `research/tooling.md` before use:

| Tool | Version | SHA-256 |
|---|---:|---|
| OAT Unlinker | 0.34.0 | `f8a60b5bda51fa3e7eb2dda6494b42b2e7c6298b0fe1894d75db0c8eee660c22` (archive) |
| xensik gsc-tool | 1.6.2.364 | `ccd9f5062eccb26fe798f9a4d89bef71c019602aa2b90a4edd67011e2dcaf0b8` (archive) |

Runs: `zm_*` zones 153 scripts / 0 errors, `zm_*_patch` + `zm_transit_dr` zones
802 scripts / 4 errors — all four are the two `.gsh` include headers
`maps/mp/zm_tomb_giant_robot.gsh` and `maps/mp/zombies/_zm_ai_mechz.gsh`
(disasm and decomp both refused, `manifest.json` → `errors`); every `.gsc`
cited above decompiled and is present under `source/<zone>/maps/mp/`, and
`patch_zm` + `common_zm` ran 209 scripts / 0 errors.

The map entry and quest scripts (`zm_tomb_ee_main*`, `zm_prison_sq_final`,
`zm_buried_sq*`, `zm_transit_sq`, `zm_highrise_sq`) exist **only** in the map
`_patch.ff` zones, not in `patch_zm.ff`. The three core files this document
cites (`_zm.gsc`, `_zm_gametype.gsc`, `_zm_sidequests.gsc`) are byte-identical
between `patch_zm.ff` and `zm_transit_dr_patch.ff` (5425, 1933 and 1079 lines,
`diff -q` clean), so the line numbers hold whichever zone loads last.

### Unverified

- **No in-game run.** Everything above is script evidence. The Origins ending
  firing `end_game` in a real solo match of this Plutonium build, and the save
  actually disappearing from disk, are untested.
- Solo attainability of the Origins EE is inferred from the absence of a
  player-count gate and the stage predicates being per-player work; it is not a
  playtest.
- `missionfailed()` (pause menu "Restart Level") is an engine builtin with no
  GSC body in the 209 core scripts or the map zones. Whether the engine emits
  `end_game` for it — and therefore whether `final_death()` runs — is unknown.
- The Android port (T6Requiem) was not probed. It ships the same script assets;
  the *engine* side of `end_game`, of `_zombie_game_over` and of
  `missionfailed` is not covered by this document.
- Modded maps are not covered: a map that ends a match with something other
  than `end_game` (a bare `exitlevel()`, a custom intermission that keeps the
  level alive) would bypass the destruction rule entirely.

### Open items (also in `notes/BACKLOG.md`)

1. **Menu "Restart Level" vs the boundary save.** `_zm_gametype.gsc:1646-1652`
   calls `missionfailed()`, which is not script-visible. If it ends the level
   without `end_game`, the last boundary save survives and `map_start` would
   find a replayable save on a level the player asked to restart from scratch.
   Experiment: pause menu → Restart Level on a map with a committed save, then
   read the save bank and the mod's journal.
2. **In-game confirmation of the Origins ending.** One solo run to the EE end,
   checking `end_game` in the journal, the `game_over_ee` music, and that the
   map slot is empty afterwards.
