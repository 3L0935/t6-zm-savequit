// Restart probe, phase W (writer).
//
// Protocol, two launches with the game fully closed in between:
//   1. this phase: one solo map, wait ~10 s, quit the game COMPLETELY;
//   2. phase R (reader): relaunch, one solo map, wait ~10 s, quit.
//
// Phase W writes a fresh nonce and flushes it with writeconfig. It never reads,
// so anything phase R finds can only come from the config on disk reloaded at
// the next process start. No PrintLine: it is reported to crash the port, and
// this file is also the template for the Android probe.

main()
{
}

init()
{
    level thread sq_writer();
}

sq_writer()
{
    wait 1.0;
    sq_cmd( "seta t6sq_nonce r7q2" );
    sq_cmd( "writeconfig" );

    wait 0.5;
    sq_cmd( "seta t6sq_w_ran yes" );
    sq_cmd( "writeconfig" );
}

sq_cmd( text )
{
    cmdexec( text );
    wait 0.3;
}
