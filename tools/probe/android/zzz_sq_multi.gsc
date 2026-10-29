// T6Requiem multi-probe, one install, two launches.
//
// Phase W (first launch after install): proves what can be written at all and
// what the port accepts. Phase R (any later launch): reads back what survived.
// The phase is chosen by t6sq_runs, so the mod is never redeployed.
//
// Everything is written as archived dvars with cmdexec -> seta -> writeconfig,
// the only script-reachable disk route. No PrintLine: it is reported to crash
// the port. A HUD line is printed when the player exists, as a convenience.
//
// Key map, read this after the run:
//   t6sq_runs         1 = the writer phase ran and its flush reached the file
//   t6sq_nonce        k9w3 = the value phase R must read back
//   t6sq_bs1..bs3     three dvars set by ONE cmdexec separated by semicolons
//                     (absent beyond bs1 = ';' batching is not supported)
//   t6sq_len500       a 500-character value, proves long values survive
//   t6sq_len980       a 980-character value, near the 1022-byte command cap
//   t6sq_r_nonce      in phase R: "k9w3" means the dvar survived a restart,
//                     "MISSING" means the config is written but not restored
//   t6sq_r_batch      in phase R: "yes" if t6sq_bs3 was readable
//   t6sq_r_len        in phase R: "yes" if t6sq_len980 was readable
//   t6sq_r_runs       in phase R: the run counter it saw

main()
{
}

init()
{
    level thread sq_probe();
}

sq_probe()
{
    wait 1.5;

    runs = sq_text( "t6sq_runs" );
    if ( runs == "" )
        sq_writer();
    else
        sq_reader( runs );
}

sq_writer()
{
    // 1. Any write at all, then the value the reader must find after a restart.
    sq_set( "t6sq_runs", "1" );
    sq_set( "t6sq_nonce", "k9w3" );
    sq_flush();

    // 2. Three dvars in a single command, separated by semicolons.
    sq_send( "seta t6sq_bs1 one;seta t6sq_bs2 two;seta t6sq_bs3 three" );
    sq_flush();

    // 3. Long values, well inside and close to the documented 1022-byte cap.
    sq_set( "t6sq_len500", "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa" );
    sq_flush();

    sq_set( "t6sq_len980", "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa" );
    sq_flush();

    sq_hud( "W done: runs, nonce, batch, len500, len980" );
}

sq_reader( runs )
{
    found = sq_text( "t6sq_nonce" );
    if ( found == "" )
        found = "MISSING";

    // The answer goes first: it lands even if the thread stops after one write.
    sq_set( "t6sq_r_nonce", found );

    batch = "no";
    if ( sq_text( "t6sq_bs3" ) != "" )
        batch = "yes";
    sq_set( "t6sq_r_batch", batch );

    long = "no";
    if ( sq_text( "t6sq_len980" ) != "" )
        long = "yes";
    sq_set( "t6sq_r_len", long );

    sq_set( "t6sq_r_runs", runs );
    sq_flush();

    sq_hud( "R: nonce=" + found + " batch=" + batch + " len980=" + long );
}

sq_text( key )
{
    value = getdvar( key );
    if ( !isdefined( value ) )
        return "";
    return value;
}

sq_set( key, value )
{
    cmdexec( "seta " + key + " " + value );
    wait 0.4;
}

sq_send( text )
{
    cmdexec( text );
    wait 0.4;
}

sq_flush()
{
    cmdexec( "writeconfig" );
    wait 0.6;
}

sq_hud( text )
{
    wait 1.0;
    if ( isdefined( level.player ) )
        level.player iprintlnbold( "^2T6SQ " + text );
}
