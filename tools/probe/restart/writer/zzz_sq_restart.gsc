// Restart probe, phase W (writer), with retries and a progress counter.
//
// Observed on 2026-10-29: the first write landed (t6sq_w_ran) but the following
// ones did not, so the thread stops early. This version writes the critical
// nonce first and keeps a counter of how far the thread got, which tells us
// exactly where it stops while still doing the job.
//
// Protocol: one solo map, wait ~12 s, quit the game COMPLETELY, then phase R.
// No PrintLine: it is reported to crash the port.

main()
{
}

init()
{
    level thread sq_probe_w();
}

sq_probe_w()
{
    wait 0.5;
    sq_write( "t6sq_nonce", "r7q2" );
    sq_write( "t6sq_try", "1" );

    wait 1.0;
    sq_write( "t6sq_try", "2" );

    wait 2.0;
    sq_write( "t6sq_try", "3" );

    wait 3.0;
    sq_write( "t6sq_try", "4" );
    sq_write( "t6sq_w_ran", "yes" );
}

sq_write( key, value )
{
    cmdexec( "seta " + key + " " + value );
    wait 0.3;
    cmdexec( "writeconfig" );
}
