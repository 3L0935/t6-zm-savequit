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
    if (!scripts\zm\_savequit_main::arm()) return;
    level thread sq_watch_round_boundary();
    level thread sq_watch_end_game();
    level thread sq_watch_entry();
}

sq_watch_round_boundary()
{
    level endon( "end_game" );
    for (;;)
    {
        level waittill( "between_round_over" );
        scripts\zm\_savequit_main::sq_on_round_boundary();
    }
}

sq_watch_end_game()
{
    level waittill( "end_game" );
    scripts\zm\_savequit_hud::confirmation_clear(scripts\zm\_savequit_players::sq_first_player());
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
        scripts\zm\_savequit_hud::confirmation_tick(scripts\zm\_savequit_players::sq_first_player(), gettime());
        scripts\zm\_savequit_entry::poll();
        scripts\zm\_savequit_provider::startup_timeout_tick();
        scripts\zm\_savequit_provider::startup_tick();
    }
}
