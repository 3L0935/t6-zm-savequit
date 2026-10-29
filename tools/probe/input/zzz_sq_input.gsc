// E3 input probe (task 1245b280): are the gameplay-button builtins readable
// while the controls are frozen, and is a hold distinguishable from a tap?
//
// research/gsc-input-and-pause.md section 1.4: usebuttonpressed /
// meleebuttonpressed / adsbuttonpressed OR the current and the previous button
// word, so a reader sees "true" for at least one frame after the physical
// release. This probe stamps every edge with a monotonic ms value and a frame
// index, so the release tail can be measured against the operator's own
// press/release timestamps.
//
// Outputs, in order of preference:
//   1. logprint  -> the port's games_mp.log (that route is proven there)
//   2. println   -> the PC console log, only when level.sq_input_verbose is set
//                   by the PC-only companion script (never on the port:
//                   println() is the reported crash candidate there)
//   3. the on-screen panel (3 rows + highlight), captured by screenshot
// No PrintLine anywhere.
//
// Timeline: player ready -> first round live -> 3 s settle -> panel ->
// freezecontrols(1) -> FROZEN 35 s -> freezecontrols(0) -> OPEN 35 s -> teardown. In each phase the operator holds
// each button ~1 s, then taps it.
//
// Deployment: loose scripts under scripts/zm/.
// PC: zzz_sq_input.gsc + _sq_input_edges.gsc (source, the include is resolved
//     from raw at parse time).
// Port: zzz_sq_input.gsc only (gsc-tool inlines the include into the bytecode).

#include scripts\zm\_sq_input_edges;

main()
{
}

init()
{
    if ( isdefined( level.sq_input_started ) )
        return;
    level.sq_input_started = 1;
    level thread sq_input_main();
}

sq_input_main()
{
    player = sq_wait_player();
    if ( !isdefined( player ) )
    {
        sq_log( "ABORT no-player t=" + gettime() );
        return;
    }
    level.sq_player = player;

    // The spawn point exists during the intro cutscene, where input is not
    // gameplay input. Wait for the first round to be live, then settle.
    for ( i = 0; i < 600; i++ )
    {
        if ( level.round_number >= 1 )
            break;
        wait 0.5;
    }
    wait 3.0;

    sq_stats_init();
    sq_log( "BOOT map=" + getdvar( "mapname" ) + " t=" + gettime() + " frame=0" );

    // Keep the operator alive while the controls are frozen: a down would end
    // the observation window. Gameplay only, nothing persisted.
    player.maxhealth = 5000;
    player.health = 5000;

    sq_panel_build( player );

    player freezecontrols( 1 );
    sq_phase( 0, "FROZEN" );

    wait 35.0;

    player freezecontrols( 0 );
    sq_phase( 1, "OPEN" );

    wait 35.0;

    sq_phase( 2, "DONE" );
    sq_summary();
    sq_panel_destroy();
}

// T6 zombies does not guarantee level.player (stock only uses it under ismp());
// getplayers() is a documented builtin on both targets (id 0x2ae).
sq_wait_player()
{
    for ( i = 0; i < 1200; i++ )
    {
        if ( isdefined( level.player ) )
            return level.player;
        players = getplayers();
        if ( isdefined( players ) && players.size > 0 && isdefined( players[0] ) )
            return players[0];
        wait 0.05;
    }
    return undefined;
}

// ---------------------------------------------------------------- phases

sq_phase( index, name )
{
    level.sq_phase = index;
    level.sq_phase_frame = level.sq_frame;
    sq_log( "PHASE " + name + " frame=" + level.sq_frame + " t=" + gettime() +
            " health=" + level.sq_player.health + " downed=" + sq_downed( level.sq_player ) );
    if ( isdefined( level.sq_title ) )
        level.sq_title settext( "SQ INPUT PROBE - " + name );
    if ( isdefined( level.sq_hi ) )
        level.sq_hi.alpha = 0.25;
}

// ---------------------------------------------------------------- readers

sq_read( slot )
{
    if ( slot == 0 )
        return level.sq_player usebuttonpressed();
    if ( slot == 1 )
        return level.sq_player meleebuttonpressed();
    if ( slot == 2 )
        return level.sq_player adsbuttonpressed();
    return 0;
}

sq_slot_name( slot )
{
    if ( slot == 0 )
        return "use";
    if ( slot == 1 )
        return "melee";
    if ( slot == 2 )
        return "ads";
    return "?";
}

sq_watch( slot )
{
    name = sq_slot_name( slot );

    while ( true )
    {
        v = sq_read( slot );
        frame = level.sq_frame;
        st = sq_edges_step( level.sq_edge[slot], v );
        level.sq_edge[slot] = st;
        event = st[7];

        if ( event == "init" )
        {
            // First poll after panel creation: a button already held here is an
            // initial state, not a press edge. Reported, never counted as one.
            sq_log( "INIT " + name + " value=" + v + " frame=" + frame + " t=" + gettime() );
        }
        else if ( event == "down" )
        {
            sq_log( "DOWN " + name + " n=" + st[2] + " frame=" + frame + " t=" + gettime() );
        }
        else if ( event == "up" )
        {
            sq_log( "UP " + name + " n=" + st[3] + " run=" + st[6] + " frame=" + frame + " t=" + gettime() );
        }

        sq_panel_state( slot, v );
        wait 0.02;
    }
}

// One heartbeat frames the run: it proves the server VM keeps ticking under
// freezecontrols and gives the frame->ms ratio the analysis divides by.
sq_heartbeat()
{
    while ( true )
    {
        wait 1.0;
        sq_log( "HB frame=" + level.sq_frame + " t=" + gettime() + " phase=" + level.sq_phase );
    }
}

sq_frame_clock()
{
    while ( true )
    {
        wait 0.02;
        level.sq_frame = level.sq_frame + 1;
    }
}

// T6 has no isdowned() builtin (that is BO3+); stock _zm_laststand.gsc tests the
// revivetrigger field instead. Checked against evidence/pc-builtins.json.
sq_downed( player )
{
    if ( !isdefined( player ) )
        return true;
    return isdefined( player.revivetrigger );
}

// Top up the player so a down cannot silently change what the button bits mean.
// The down flag is logged with every phase so a contaminated window is visible.
sq_keepalive()
{
    while ( true )
    {
        if ( isdefined( level.sq_player ) && !sq_downed( level.sq_player ) )
            level.sq_player.health = 5000;
        wait 0.5;
    }
}

// Twenty level.time samples: the repeated values give the server tick grid,
// which is what converts an observed tail in ms into server frames.
sq_frame_grid()
{
    wait 0.5;
    for ( i = 0; i < 20; i++ )
    {
        sq_log( "GRID t=" + gettime() );
        wait 0.005;
    }
}

// ---------------------------------------------------------------- stats

sq_stats_init()
{
    level.sq_frame = 0;
    level.sq_phase = 0;
    level.sq_phase_frame = 0;
    level.sq_edge = [];
    for ( i = 0; i < 3; i++ )
        level.sq_edge[i] = sq_edges_init();

    level thread sq_frame_clock();
    level thread sq_heartbeat();
    level thread sq_frame_grid();
    level thread sq_keepalive();
    for ( i = 0; i < 3; i++ )
        level.sq_player thread sq_watch( i );
}

sq_summary()
{
    for ( i = 0; i < 3; i++ )
    {
        st = level.sq_edge[i];
        sq_log( "SUM " + sq_slot_name( i ) + " down=" + st[2] + " up=" + st[3] +
                " true_samples=" + st[5] + " max_run=" + st[4] + " last_run=" + st[6] );
    }
}

sq_log( message )
{
    logprint( "SQIN " + message + "\n" );
    if ( isdefined( level.sq_input_verbose ) )
        println( "SQIN " + message );
}

// ---------------------------------------------------------------- panel

sq_panel_build( player )
{
    level.sq_title = newclienthudelem( player );
    sq_panel_style( level.sq_title, -196, 1.2 );
    level.sq_title settext( "SQ INPUT PROBE - FROZEN" );

    level.sq_hi = newclienthudelem( player );
    level.sq_hi.foreground = 0;
    level.sq_hi.horzalign = "center";
    level.sq_hi.vertalign = "middle";
    level.sq_hi.x = 0;
    level.sq_hi.y = -160;
    level.sq_hi.alignx = "center";
    level.sq_hi.aligny = "middle";
    level.sq_hi.hidewheninmenu = 1;
    level.sq_hi setshader( "white", 260, 20 );
    level.sq_hi.color = ( 1, 1, 1 );
    level.sq_hi.alpha = 0.25;
    level.sq_hi.sort = 10;

    level.sq_row = [];
    for ( i = 0; i < 3; i++ )
    {
        level.sq_row[i] = newclienthudelem( player );
        sq_panel_style( level.sq_row[i], -160 - i * 22, 1.3 );
        level.sq_row[i] settext( sq_slot_name( i ) + "  -" );
    }
}

sq_panel_style( elem, y, scale )
{
    elem.foreground = 1;
    elem.horzalign = "center";
    elem.vertalign = "middle";
    elem.x = 0;
    elem.y = y;
    elem.alignx = "center";
    elem.aligny = "middle";
    elem.font = "default";
    elem.fontscale = scale;
    elem.color = ( 1, 1, 1 );
    elem.alpha = 1;
    elem.hidewheninmenu = 1;
    elem.sort = 20;
}

sq_panel_state( slot, value )
{
    if ( !isdefined( level.sq_row ) || !isdefined( level.sq_row[slot] ) )
        return;

    mark = " -";
    if ( value == 1 )
        mark = " HOLD";
    level.sq_row[slot] settext( sq_slot_name( slot ) + mark );

    if ( value == 1 && isdefined( level.sq_hi ) )
        level.sq_hi.y = level.sq_row[slot].y;
}

sq_panel_destroy()
{
    if ( isdefined( level.sq_hi ) )
        level.sq_hi destroy();
    if ( isdefined( level.sq_title ) )
        level.sq_title destroy();
    if ( isdefined( level.sq_row ) )
    {
        for ( i = 0; i < 3; i++ )
        {
            if ( isdefined( level.sq_row[i] ) )
                level.sq_row[i] destroy();
        }
    }
    level.sq_row = undefined;
    level.sq_hi = undefined;
    level.sq_title = undefined;
}
