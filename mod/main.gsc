// T6 Save & Quit — engine entry point.
//
// Deliberately tiny: the wiring lives in _savequit_main.gsc so the offline harness
// can execute it (this file owns the only `thread` / `waittill` / `wait` in the
// mod, and those need a VM). Each loop is three lines and calls one tested
// function of _savequit_main.gsc.
//
// No PrintLine, no println, no iprintln: they are reported to crash the port.

main()
{
}

init()
{
    // Drop-in first launch (research/install-seamless.md §5): the save keys
    // are declared by one exec before anything arms. An installed profile
    // (sq_ready "1") never takes this branch and arms in this frame as before.
    if (scripts\zm\_savequit_declare::declare_pending())
    {
        level thread sq_declare_then_init();
        return;
    }
    if (!scripts\zm\_savequit_main::arm()) return;
    level thread sq_rechain_after_init();
    if (scripts\zm\_savequit_main::sq_boundary_auto())
        level thread sq_watch_round_boundary();
    else
        level thread sq_watch_round_prompt();
    if (getdvar("sq_skip_write") == "1" || getdvar("sq_diag_keys") == "-1")
        level thread sq_watch_diag_round();
    level thread sq_watch_end_game();
    level thread sq_watch_entry();
    // Origins device probe (research/tomb-device-probe.md): returns at once
    // off zm_tomb; read-only logprint journal otherwise.
    level thread scripts\zm\_savequit_tomb_probe::tp_start();
}

// The declaration runs in its own thread (it waits for the exec). Once
// sq_ready is "1" init() is entered again and arms; declare_pending() is then
// false, so this cannot recurse. A timeout leaves the level inert. A "d" left by
// an earlier launch flips without waiting, so it still arms in this frame.
sq_declare_then_init()
{
    scripts\zm\_savequit_declare::declare_run();
    if (scripts\zm\_savequit_declare::declare_pending()) return;
    init();
}

// Every custom init() of the frame runs after ours (DLC5's zzz_protoround
// replaces the round wait callback there): put the gate back on top once they
// are done. The entry tick keeps doing it until the gate is entered.
sq_rechain_after_init()
{
    waittillframeend;
    scripts\zm\_savequit_main::sq_gate_rechain();
}

sq_watch_round_boundary()
{
    level endon( "end_game" );
    for (;;)
    {
        level waittill( "between_round_over" );
        held = scripts\zm\_savequit_main::sq_on_round_boundary_begin();
        wait 0.1;
        scripts\zm\_savequit_main::sq_on_round_boundary_write( held );
    }
}

// Normal play opens the invitation at the end of the round, before intermission.
sq_watch_round_prompt()
{
    level endon( "end_game" );
    for (;;)
    {
        level waittill( "end_of_round" );
        scripts\zm\_savequit_main::sq_boundary_prompt_arm();
    }
}

sq_watch_end_game()
{
    level waittill( "end_game" );
    scripts\zm\_savequit_main::sq_boundary_prompt_disarm();
    scripts\zm\_savequit_hud::confirmation_clear(scripts\zm\_savequit_players::sq_first_player());
    // The entry loop dies on end_game: a phase line or the indicator left
    // drawn here could never expire.
    scripts\zm\_savequit_hud::status_end(scripts\zm\_savequit_players::sq_first_player());
    scripts\zm\_savequit_main::sq_on_end_game();
}

// The in-world entry polls one bit; the seam returns immediately when nothing is
// armed, so an idle round costs one comparison per tick.
sq_watch_entry()
{
    level endon( "end_game" );
    for (;;)
    {
        wait 0.05;
        scripts\zm\_savequit_main::sq_gate_release_tick();
        scripts\zm\_savequit_main::sq_map_tick();
        // One player lookup and one clock read per tick, shared by the ticks
        // below (perf-audit T2); refreshed only after the write's wait.
        player = scripts\zm\_savequit_players::sq_first_player();
        now = gettime();
        // The save gesture is polled here, on the 50 ms loop: the inter-round
        // window must never hold the round driver. A confirm runs the write
        // path in this thread, exactly as the eager boundary used to.
        if (scripts\zm\_savequit_main::sq_boundary_prompt_tick( player, now ) == 1)
        {
            held = scripts\zm\_savequit_main::sq_on_round_boundary_begin();
            // One frame draws "SAVING..." before the write freezes the engine.
            wait 0.1;
            scripts\zm\_savequit_main::sq_on_round_boundary_write( held );
            player = scripts\zm\_savequit_players::sq_first_player();
            now = gettime();
        }
        scripts\zm\_savequit_hud::confirmation_tick( player, now );
        scripts\zm\_savequit_hud::status_tick( player, now );
        scripts\zm\_savequit_entry::poll();
        scripts\zm\_savequit_provider::startup_timeout_tick();
        scripts\zm\_savequit_provider::startup_tick();
        scripts\zm\_savequit_latency::entry_tick();
    }
}

// Only emit a marker for a boundary that enabled diagnostics.
sq_watch_diag_round()
{
    level endon( "end_game" );
    for (;;)
    {
        level waittill( "start_of_round" );
        if (isdefined(level.sq_diag_next_round))
        {
            logprint("sq_diag_next_round boundary=" + level.sq_diag_next_round + " round=" + level.round_number + "\n");
            level.sq_diag_next_round = undefined;
        }
    }
}
