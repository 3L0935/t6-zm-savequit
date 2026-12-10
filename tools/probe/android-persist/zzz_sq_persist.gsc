// Persistence route proof, one install, two app launches.
//
// Route under test: setdvar on a PRE-DECLARED archived dvar, flushed by the
// engine itself. No cmdexec, no writeconfig: on the port cmdexec applied once
// per run at best and rejected ';' batches, and the engine writes dirty
// archived dvars on its own (research/t6requiem-port.md, "Persistence on the
// port"). An undeclared dvar is never archived (probe key t6sq_ghost was
// absent from the config), so tools/probe/android-persist/prepare.py must have
// added the six t6sq_p_* declarations to players/config_zm.cfg before the run.
//
// Launch 1: phase is empty -> writer. It stamps a fixed nonce, a 1020-character
// value and a phase marker, then leaves them to the engine.
// Launch 2: phase is "w"  -> reader. It compares what it reads to the nonce it
// was built with and records the verdict. It never writes the nonce, so a MATCH
// can only come from the config reloaded at startup.
// Launch 3+: phase is "r"  -> nothing, so a repeated launch cannot muddy the
// evidence.
//
// One guard: the writer also sets `sqp_p_mem`, which is NOT declared in the
// config, so it lives in memory and dies with the process. A later instance of
// this script in the same process sees it and stays silent; without that, a
// second level load before the app restart would "read back" its own write.
//
// Keys (all declared by prepare.py, all empty at boot):
//   t6sq_p_phase   "" -> writer, "w" -> reader, "r" -> reader already ran
//   t6sq_p_nonce   written by the writer only
//   t6sq_p_big     1020 chars, the largest token our store emits (cap 1020/1023)
//   t6sq_p_stamp   writer session time, informational
//   t6sq_p_reply   reader verdict: MATCH | MISSING | OTHER:<value>
//   t6sq_p_biglen  reader's view of t6sq_p_big length ("1020" when intact)

sqp_nonce() { return "k9w3-persist-v1"; }
sqp_big() { return 1020; }
// A key that is deliberately NOT declared in the config: an undeclared dvar
// lives in memory only and dies with the process (that is how `t6sq_ghost` was
// proven never archived). It tells a later instance of this script whether the
// writer already ran in this same process, which is the one way a reader could
// report a false MATCH.
sqp_mem() { return "sqp_p_mem"; }

main()
{
}

init()
{
    level thread sqp_probe();
}

sqp_probe()
{
    // Late enough that the map's own init has settled, early enough that the
    // player can quit the match after the runbook's 20 s dwell.
    wait 3.0;

    phase = sqp_text( "t6sq_p_phase" );
    if ( phase == "" )
        sqp_writer();
    else if ( phase == "w" )
    {
        // Same process as the writer (the script can run once per level load):
        // reading back here would prove nothing, so stay silent and leave the
        // phase at "w" for the next launch.
        if ( sqp_text( sqp_mem() ) == "" )
            sqp_reader( phase );
    }
}

sqp_writer()
{
    // Volatile process marker first: it must be set whatever happens next.
    setdvar( sqp_mem(), "1" );
    setdvar( "t6sq_p_nonce", sqp_nonce() );
    setdvar( "t6sq_p_big", sqp_padding( sqp_big() ) );
    setdvar( "t6sq_p_stamp", "" + gettime() );
    // Phase last: a run interrupted before this line must not look like a
    // completed writer to the next launch.
    setdvar( "t6sq_p_phase", "w" );

    wait 5.0;
    sqp_hud( "W: nonce=" + sqp_nonce() + " big=" + sqp_big() );
}

sqp_reader( phase )
{
    seen = sqp_text( "t6sq_p_nonce" );
    verdict = "MISSING";
    if ( seen != "" )
    {
        if ( seen == sqp_nonce() )
            verdict = "MATCH";
        else
            verdict = "OTHER:" + seen;
    }

    biglen = 0;
    big = getdvar( "t6sq_p_big" );
    if ( isdefined( big ) && big.size )
        biglen = big.size;

    setdvar( "t6sq_p_reply", verdict );
    setdvar( "t6sq_p_biglen", "" + biglen );
    setdvar( "t6sq_p_phase", "r" );

    wait 5.0;
    sqp_hud( "R: " + verdict + " big=" + biglen + " from=" + phase );
}

// getdvar returns undefined for a key the installer never declared; never let
// that reach a comparison or a .size.
sqp_text( key )
{
    value = getdvar( key );
    if ( !isdefined( value ) )
        return "";
    return value;
}

// Build the token by doubling, so no intermediate string approaches the 8191
// concatenation bound (guest Scr_EvalPlus) and the final value stays at the
// documented per-value cap.
sqp_padding( count )
{
    unit = "abcdefghijklmnopqrstuvwxyz0123456789";
    text = unit;
    while ( text.size < count )
        text = text + text;
    return getsubstr( text, 0, count );
}

sqp_hud( text )
{
    if ( isdefined( level.player ) )
        level.player iprintlnbold( "^2T6SQP " + text );
}
