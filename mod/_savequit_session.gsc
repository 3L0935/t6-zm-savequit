// T6 Save & Quit — session admission (docs/SPEC-v1.md §1.0).
//
// The mod only runs in a LOCAL SOLO ZOMBIES game. A co-op lobby, an online
// zombies session or a multiplayer match must never reach a capture, a restore,
// the panel or a write. refusal() states the first fact that does not hold; an
// empty string means the session is admitted at that phase. Read-only: it calls
// four builtins and one dvar read, and never writes anything.
//
// Fail-closed: a builtin that answers nothing (undefined) refuses the session.
// A guest handler can be a shared `nop; ret` stub that pushes no value (guest
// 0x3941cc, research/gsc-input-and-pause.md:74-81); reading that as "false"
// would arm the mod on a session nobody checked. A solo player losing the mod
// is a visible incident; the opposite is silent.
//
// Signals, rows of the Android guest server tables
// (research/evidence/guest-server-builtins.tsv) and of the PC tables
// (research/evidence/pc-builtins.tsv), same builtin ids on both:
//   - gametype  getdvar("g_gametype"), the live gametype the stock zombies init
//               reads too (_zm.gsc:77). Measured on the port at script init:
//               `g_gametype = zclassic` (research/evidence/
//               die-rise-android-launch-2026-11-05.md:31). Every zombies
//               gametype starts with "z" (zclassic, zstandard, zgrief,
//               zcleansed); no multiplayer one does. sessionmodeiszombiesgame()
//               is NOT used: in t6zm.exe its handler (0x850f80) pushes the
//               constant 1, so it cannot tell the modes apart.
//   - online    sessionmodeisonlinegame() (id 0x595; guest tsv:483, handler
//               0x4daaf8; PC tsv:483, handler 0x840e10 -> 0x656100, bit 2 of
//               the session mode word 0x2534644) and
//               sessionmodeisprivateonlinegame() (id 0x597; guest tsv:484,
//               handler 0x4dab70; PC tsv:484, handler 0x840e30 -> 0x602ec0,
//               bits 2 and 3). Stock server scripts call both:
//               _serversettings.gsc:32, and precache_zombie_leaderboards
//               (_zm.gsc:103,5261, skipped on system link at 5245). The two
//               guest handlers are distinct addresses carrying the matching
//               Scr_SessionModeIs* symbol, not the shared stub; their bodies
//               were not disassembled (guest ELF absent from the host this was
//               written on), which the undefined checks cover.
//               `onlinegame` is not a builtin in either table: it is the stock
//               field level.onlinegame, set by the client script
//               (_zm.csc:30) and read by server scripts (_zm_stats.gsc:987)
//               whose setter is not in the recovered server sources, so the
//               builtin is called directly instead of trusting the field.
//   - clients   getplayers() through _savequit_players (guest tsv:21, handler
//               0x4d14ac), one element per connected client, and
//               getnumexpectedplayers() (id 0x299; guest tsv:549, handler
//               0xa5cc7c; PC tsv:549, 0x615f50). Stock onallplayersready()
//               loops until the playing count equals it (_zm.gsc:190,283-340),
//               so a level that reaches its round logic on the port proves the
//               guest returns a usable count.
//
// Two phases, because the clients are not all known at script init:
//   "init"  _savequit_main::arm(). Custom init() runs after startgametype and
//           before any client connects (research/plutonium-gsc-api.md:200-202,
//           the documented Plutonium order), so a solo game can show 0
//           players here. Refused: a non-zombies gametype, an online session,
//           more than one visible client, more than one expected client, or
//           any of these facts unreadable.
//   "gate"  the round gate (_savequit_main::sq_map_start_hold). Stock only
//           calls it from round_think, after onallplayersready() saw every
//           expected client playing (_zm.gsc:291-340), and before the panel,
//           the capture and the restore. Refused additionally: anything but
//           exactly one client.

#include scripts\zm\_savequit_players;

refusal( phase )
{
    gametype = getdvar( "g_gametype" );
    if (!isdefined( gametype )) gametype = "";
    gametype = tolower( gametype );
    if (!gametype.size || getsubstr( gametype, 0, 1 ) != "z")
        return "gametype \"" + gametype + "\" is not zombies";
    online = sessionmodeisonlinegame();
    if (!isdefined( online )) return "online state unreadable";
    if (online) return "online session";
    private_online = sessionmodeisprivateonlinegame();
    if (!isdefined( private_online )) return "private online state unreadable";
    if (private_online) return "private online session";
    expected = getnumexpectedplayers();
    if (!isdefined( expected )) return "expected clients unreadable";
    if (expected > 1) return "" + expected + " expected clients";
    count = 0;
    players = sq_players();
    if (isdefined( players )) count = players.size;
    if (phase == "gate")
    {
        // Stock has every client connected here: solo is exactly one.
        if (count != 1) return "" + count + " clients";
    }
    else if (count > 1) return "" + count + " clients";
    return "";
}

// One line per level, whatever the phase that refused: the reason is kept on
// the level and logged once. logprint is the project's log channel, already
// shipped by main.gsc diagnostics and the Nuketown journal, and observed in
// the port's games_mp.log (research/RECON.md:1657); developer prints crash the
// port (SPEC §1.1).
report( phase, reason )
{
    if (isdefined( level.sq_session_refused )) return 0;
    level.sq_session_refused = phase + ": " + reason;
    logprint( "sq_session|inert|" + level.sq_session_refused + "\n" );
    return 1;
}

// Gate refusal after arm() already admitted the init phase: every seam reads
// rt.available (provider, entry) or active() (boundary, death, keep, map
// start), so clearing it makes the threads main.gsc started inert.
disarm( reason )
{
    report( "gate", reason );
    level.sq_armed = 0;
    rt = level.sq_runtime;
    if (!isdefined( rt )) return 0;
    rt.available = 0;
    rt.disabled = 1;
    scripts\zm\_savequit_diag::note( "session: inert (" + reason + ")" );
    return 1;
}

// 1 once either phase refused the session. For the seams that act before they
// reach active(): the diagnostic eager boundary's protection and banner.
refused()
{
    return isdefined( level.sq_session_refused );
}
