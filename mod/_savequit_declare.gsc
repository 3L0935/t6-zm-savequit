// T6 Save & Quit — drop-in declaration of the save keys (route R3).
//
// `setdvar` on an unknown dvar never sets the archive bit (guest 2.3
// GScr_SetDvar 0x79dc98), so the mod cannot declare its own keys. The drop-in
// ships players/t6sq_declare.cfg (tools/render_declare_cfg.py: one `seta` per
// key of the contract, `seta sq_ready "d"` LAST). On the first launch this
// module issues ONE console command, `exec t6sq_declare`; the engine reads the file
// from players/ (Cmd_Exec_f 0x655548 -> Cmd_ExecFromDisk 0x655900), its `seta`
// lines create the keys with the archive bit (Dvar_SetA_f 0x9b0a68), and the
// engine flushes them itself from then on. research/release-packaging.md §A.2, §A.5.
//
// Data-loss invariant: `seta k ""` overwrites a key, so the file is executed
// only when sq_ready is neither "1" nor "d". Every store write needs
// sq_ready == "1" (_savequit_integration::ready_key), so in that state no save
// can exist. A Python-installed profile holds "1" and is never touched.
//
//   "1"   declared (installer or an earlier launch): nothing to do
//   "d"   the file ran, the flip did not: sq_ready is set to "1"
//   else  one exec, poll every 0.05 s up to 10 s for "d", then flip
//
// The flip goes through setdvar on a declared key, which dirties the config
// (CL_WriteUserConfigIfModified). On a timeout nothing is flipped: the level
// stays inert, the HUD asks for one relaunch, and the next launch finishes it
// (the key is then "d" or still empty; nothing can be lost).
//
// No PrintLine / println / iprintln (they crash the port): logprint only.

// Readiness value as the store gate reads it; an undefined read (PC, unknown
// dvar) is the empty, undeclared state.
declare_ready_value()
{
    value = getdvar( "sq_ready" );
    if (!isdefined( value )) return "";
    return value;
}

// What this launch does with the readiness value it found.
declare_action( value )
{
    if (!isdefined( value )) return "exec";
    if (value == "1") return "none";
    if (value == "d") return "flip";
    return "exec";
}

// The level must run the declaration before it can arm.
declare_pending()
{
    return declare_action( declare_ready_value() ) != "none";
}

// 200 polls of 0.05 s: the 10 s bound of the design.
declare_poll_ticks()
{
    return 200;
}

declare_timeout_text()
{
    return "SAVE SETUP NOT FINISHED\nRELAUNCH THE GAME ONCE";
}

// Thread body (main.gsc). Returns 1 once sq_ready is "1" and availability was
// re-evaluated, 0 when the level must stay inert.
declare_run()
{
    action = declare_action( declare_ready_value() );
    if (action == "none") return 1;
    // A refused session (online, co-op, not zombies) never declares: arm()
    // refuses it anyway, and its HUD must not ask for a relaunch.
    if (scripts\zm\_savequit_session::refusal( "init" ).size) return 0;

    if (action == "exec")
    {
        start = gettime();
        cmdexec( "exec t6sq_declare" );
        for (i = 0; i < declare_poll_ticks(); i++)
        {
            wait 0.05;
            if (declare_ready_value() == "d") break;
        }
        waited = gettime() - start;
        if (declare_ready_value() != "d")
        {
            logprint( "sq_declare|timeout|" + waited + "\n" );
            declare_report_timeout();
            return 0;
        }
        logprint( "sq_declare|applied|" + waited + "\n" );
    }

    setdvar( "sq_ready", "1" );
    logprint( "sq_declare|ready|" + action + "\n" );
    // install() may already have cached "not declared": the gate and every
    // seam read the cached runtime, so it is re-evaluated before arm().
    scripts\zm\_savequit_integration::refresh();
    return 1;
}

// One status line, then gone: the inert level runs no entry tick to expire it.
declare_report_timeout()
{
    player = scripts\zm\_savequit_players::sq_first_player();
    if (!isdefined( player )) return 0;
    scripts\zm\_savequit_hud::status( player, declare_timeout_text(), "declare", undefined );
    wait 20;
    player = scripts\zm\_savequit_players::sq_first_player();
    if (isdefined( player )) scripts\zm\_savequit_hud::status_clear( player );
    return 1;
}
