// E3 input probe (task 1245b280): are the gameplay-button builtins readable
// while the controls are frozen, and is a hold distinguishable from a tap?
//
// Research/gsc-input-and-pause.md §1.4 says usebuttonpressed/meleebuttonpressed/
// adsbuttonpressed OR the current and the previous button word, so a naive
// reader sees "true" for one frame after the physical release. This probe logs
// every edge with a monotonic ms stamp and a frame index, so the release tail
// can be measured against the operator's own press/release timestamps.
//
// Readable output, in order of preference:
//   1. logprint -> the port's games_mp.log / the PC console log
//   2. the on-screen panel (3 rows + highlight), captured by screenshot
// No PrintLine anywhere: it is reported to crash the port.
//
// Timeline: player ready -> panel -> freezecontrols(1) -> FROZEN 18 s ->
// freezecontrols(0) -> OPEN 18 s -> teardown. The operator holds each button
// ~1 s, then taps it, in each phase.
//
// Deployment: loose script, <root>/scripts/zm/zzz_sq_input.gsc (PC source is
// enough, the port needs gsc-tool bytecode). Nothing else is installed.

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
    // The player entity does not exist yet at custom-init time.
    for ( i = 0; i < 1200; i++ )
    {
        if ( isdefined( level.player ) )
            break;
        wait 0.05;
    }
    if ( !isdefined( level.player ) )
    {
        sq_log( "ABORT no-player t=" + gettime() );
        return;
    }

    sq_stats_init();
    sq_log( "BOOT frame=0 t=" + gettime() + " map=" + getdvar( "mapname" ) );
    sq_log( "FRAME_RATE_START t=" + gettime() );

    // Keep the operator alive while the controls are frozen; a down would end
    // the observation window. Gameplay only, no persistence.
    level.player.maxhealth = 5000;
    level.player.health = 5000;

    sq_panel_build( level.player );

    level.player freezecontrols( 1 );
    sq_phase( 0, "FROZEN" );

    wait 18.0;

    level.player freezecontrols( 0 );
    sq_phase( 1, "OPEN" );

    wait 18.0;

    sq_phase( 2, "DONE" );
    sq_summary();
    sq_panel_destroy();
}

// ---------------------------------------------------------------- phases

sq_phase( index, name )
{
    level.sq_phase = index;
    level.sq_phase_frame = level.sq_frame;
    sq_log( "PHASE " + name + " frame=" + level.sq_frame + " t=" + gettime() );
    if ( isdefined( level.sq_title ) )
        level.sq_title settext( "SQ INPUT PROBE - " + name );
}

// ---------------------------------------------------------------- readers

sq_read( slot )
{
    if ( slot == 0 )
        return level.player usebuttonpressed();
    if ( slot == 1 )
        return level.player meleebuttonpressed();
    if ( slot == 2 )
        return level.player adsbuttonpressed();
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
    prev = -1;
    run = 0;

    while ( true )
    {
        v = sq_read( slot );
        frame = level.sq_frame;

        if ( prev == -1 )
        {
            // First poll after panel creation. A button already held here is an
            // initial state, not a press edge: report it, never count it.
            sq_log( "INIT " + name + " value=" + v + " frame=" + frame + " t=" + gettime() );
            level.sq_init_true[slot] = v;
        }
        else if ( v != prev )
        {
            if ( v == 1 )
            {
                down = level.sq_down[slot] + 1;
                level.sq_down[slot] = down;
                sq_log( "DOWN " + name + " n=" + down + " frame=" + frame + " t=" + gettime() );
            }
            else
            {
                up = level.sq_up[slot] + 1;
                level.sq_up[slot] = up;
                if ( run > level.sq_maxrun[slot] )
                    level.sq_maxrun[slot] = run;
                sq_log( "UP " + name + " n=" + up + " run=" + run + " frame=" + frame + " t=" + gettime() );
            }
        }

        if ( v == 1 )
        {
            run += 1;
            level.sq_true[slot] = level.sq_true[slot] + 1;
        }
        else
        {
            run = 0;
        }

        sq_panel_state( slot, v, run );
        waittillframeend;
    }
}

// One heartbeat thread frames the run: it proves the server VM keeps ticking
// under freezecontrols, and gives the frame->ms ratio the analysis divides by.
sq_heartbeat()
{
    while ( true )
    {
        if ( level.sq_frame % 60 == 0 )
            sq_log( "HB frame=" + level.sq_frame + " t=" + gettime() + " phase=" + level.sq_phase );
        waittillframeend;
    }
}

sq_frame_clock()
{
    while ( true )
    {
        waittillframeend;
        level.sq_frame = level.sq_frame + 1;
    }
}

// ---------------------------------------------------------------- stats

sq_stats_init()
{
    level.sq_frame = 0;
    level.sq_phase = 0;
    level.sq_phase_frame = 0;
    level.sq_down = [];
    level.sq_up = [];
    level.sq_true = [];
    level.sq_maxrun = [];
    level.sq_init_true = [];
    for ( i = 0; i < 3; i++ )
    {
        level.sq_down[i] = 0;
        level.sq_up[i] = 0;
        level.sq_true[i] = 0;
        level.sq_maxrun[i] = 0;
        level.sq_init_true[i] = 0;
    }
    level thread sq_frame_clock();
    level thread sq_heartbeat();
    for ( i = 0; i < 3; i++ )
        level.player thread sq_watch( i );
}

sq_summary()
{
    for ( i = 0; i < 3; i++ )
    {
        sq_log( "SUM " + sq_slot_name( i ) + " down=" + level.sq_down[i] +
                " up=" + level.sq_up[i] + " true_frames=" + level.sq_true[i] +
                " max_run=" + level.sq_maxrun[i] + " init_true=" + level.sq_init_true[i] );
    }
}

sq_log( message )
{
    logprint( "SQIN " + message + "\n" );
    // PC mirror: logprint is silent on this build (no server log sink). The
    // verbose switch is a PC-only loose script; it is never set on the port,
    // where println() is the reported crash candidate.
    if ( isdefined( level.sq_input_verbose ) )
        println( "SQIN " + message );
}

// ---------------------------------------------------------------- panel

sq_panel_build( player )
{
    level.sq_title = newclienthudelem( player );
    sq_panel_style( level.sq_title, -196, 1.2, 1, 1, 1, 1 );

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
    level.sq_row[0] = newclienthudelem( player );
    sq_panel_style( level.sq_row[0], -160, 1.3, 1, 1, 1, 1 );
    level.sq_row[0] settext( "USE    -" );
    level.sq_row[1] = newclienthudelem( player );
    sq_panel_style( level.sq_row[1], -182, 1.3, 1, 1, 1, 1 );
    level.sq_row[1] settext( "MELEE  -" );
    level.sq_row[2] = newclienthudelem( player );
    sq_panel_style( level.sq_row[2], -204, 1.3, 1, 1, 1, 1 );
    level.sq_row[2] settext( "ADS    -" );

    level.sq_title settext( "SQ INPUT PROBE - FROZEN" );
}

sq_panel_style( elem, y, scale, r, g, b, a )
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
    elem.color = ( r, g, b );
    elem.alpha = a;
    elem.hidewheninmenu = 1;
    elem.sort = 20;
}

sq_panel_state( slot, value, run )
{
    if ( !isdefined( level.sq_row ) )
        return;
    label = "USE  ";
    if ( slot == 1 )
        label = "MELEE";
    if ( slot == 2 )
        label = "ADS  ";

    mark = " -";
    if ( value == 1 )
        mark = " HOLD";
    level.sq_row[slot] settext( label + mark );
    if ( value == 1 && isdefined( level.sq_hi ) && isdefined( level.sq_row[slot] ) )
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
