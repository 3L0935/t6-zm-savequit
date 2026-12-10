// T6 Save & Quit — install-seamless probe (lab only, two launches).
//
// Question: can the drop-in alone declare the archived save keys, with no
// edit of players/config_zm.cfg? Route under test: the drop-in places
// players/t6sq_dp.cfg; this script issues ONE cmdexec("exec t6sq_dp") on the
// first launch; the file's `seta` lines create the keys with the archive bit
// (Dvar_SetA_f, guest 2.3 0x9b0a68, ORs flag 1 at 0x9b0ae8); later setdvar
// calls dirty them and the engine flushes the config itself
// (CL_WriteUserConfigIfModified, research/t6requiem-port.md).
//
// Launch 1 (sq_dp_ready is ""): exec the file, wait for "d", write 320 values
// (one of 1020 characters), then flip sq_dp_ready to "1" last.
// Launch 2 (sq_dp_ready is "1"): read every value back, write the verdict.
//
// sq_dp_mem is deliberately undeclared: it lives in memory only, so a second
// level load inside the launch-1 process cannot pass for a relaunch, and its
// absence from the config after launch 1 is the runtime check of the static
// finding that setdvar never archives an unknown name (GScr_SetDvar 0x79dc98).
//
// The key count, names and file name are pinned by tests.py against gen_cfg.py.
// No PrintLine/println/iprintln (research/t6requiem-port.md): logprint only.

main()
{
}

init()
{
    level thread sq_dp_run();
}

sq_dp_count()
{
    return 320;
}

sq_dp_nonce()
{
    return "dp7x-seamless-v1";
}

sq_dp_key( i )
{
    s = "" + i;
    while ( s.size < 3 )
        s = "0" + s;
    return "sq_dp_k" + s;
}

sq_dp_big()
{
    s = sq_dp_nonce();
    pad = "abcdefghij";
    while ( s.size + pad.size <= 1020 )
        s = s + pad;
    while ( s.size < 1020 )
        s = s + "z";
    return s;
}

sq_dp_value( i )
{
    if ( i == 1 )
        return sq_dp_big();
    return sq_dp_nonce() + "-" + i;
}

sq_dp_run()
{
    wait 1;
    state = getdvar( "sq_dp_ready" );
    logprint( "SQDP start state=" + state + " mem=" + getdvar( "sq_dp_mem" ) + " time=" + gettime() + "\n" );

    if ( state == "1" )
    {
        sq_dp_read();
        return;
    }

    if ( state != "d" )
    {
        start = gettime();
        cmdexec( "exec t6sq_dp" );
        for ( i = 0; i < 600; i++ )
        {
            if ( getdvar( "sq_dp_ready" ) == "d" )
                break;
            wait 0.05;
        }
        waited = gettime() - start;
        if ( getdvar( "sq_dp_ready" ) != "d" )
        {
            // Nothing can persist: every key is still unknown, so a setdvar
            // here would create a non-archived dvar. The log is the evidence.
            logprint( "SQDP exec timeout ms=" + waited + "\n" );
            return;
        }
        setdvar( "sq_dp_exec_ms", "" + waited );
        logprint( "SQDP exec applied ms=" + waited + "\n" );
    }
    else
    {
        setdvar( "sq_dp_exec_ms", "late" );
        logprint( "SQDP declared by an earlier launch\n" );
    }

    setdvar( "sq_dp_mem", "1" );
    for ( i = 0; i < sq_dp_count(); i++ )
    {
        setdvar( sq_dp_key( i ), sq_dp_value( i ) );
        if ( i % 32 == 31 )
            wait 0.05;
    }
    setdvar( "sq_dp_phase", "w" );
    setdvar( "sq_dp_ready", "1" );
    logprint( "SQDP written n=" + sq_dp_count() + " time=" + gettime() + "\n" );
}

sq_dp_read()
{
    if ( getdvar( "sq_dp_mem" ) == "1" )
    {
        logprint( "SQDP same process: not a relaunch, nothing read\n" );
        return;
    }
    if ( getdvar( "sq_dp_phase" ) == "r" )
    {
        logprint( "SQDP already read\n" );
        return;
    }

    bad = -1;
    for ( i = 0; i < sq_dp_count(); i++ )
    {
        if ( getdvar( sq_dp_key( i ) ) != sq_dp_value( i ) )
        {
            bad = i;
            break;
        }
    }
    big = getdvar( sq_dp_key( 1 ) );
    setdvar( "sq_dp_biglen", "" + big.size );
    if ( bad < 0 )
        verdict = "PASS";
    else
        verdict = "FAIL:" + sq_dp_key( bad );
    setdvar( "sq_dp_verdict", verdict );
    setdvar( "sq_dp_phase", "r" );
    logprint( "SQDP read verdict=" + verdict + " biglen=" + big.size + "\n" );
}
