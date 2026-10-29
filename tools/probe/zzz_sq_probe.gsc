// Persistence probe v3 — three staggered attempts, no inner quotes.
//
// v1 (write side) worked: two markers landed in
// players/mods/probe/plutonium_zm.cfg. v2 (read back) left no trace at all,
// which means its writeconfig never ran, not that the read failed.
//
// v3 removes the two suspects: it writes a constant marker 0.5 s after the map
// loads (proves cmdexec + writeconfig ran in this run), then the value it read
// from the v1 marker, then a late marker 4 s later for a slow start.
//
// Expected after a run, in players/mods/<mod>/plutonium_zm.cfg:
//   seta t6sq_v3_alive "yes"
//   seta t6sq_v3_read  "early"    <- the archived dvar survived and is readable
//   seta t6sq_v3_late  "yes"
// If v3_read says MISSING while v3_alive is there, the config is written but
// the value is not restored as a dvar at startup.
//
// Leave the map running ~10 s before quitting, so all three attempts fire.
// No PrintLine anywhere: it is reported to crash the port.

main()
{
}

init()
{
    level thread sq_probe();
}

sq_probe()
{
    wait 0.5;
    sq_write( "t6sq_v3_alive", "yes" );

    prev = getdvar( "t6sq_probe_a" );
    if ( !isdefined( prev ) || prev == "" )
        prev = "MISSING";

    sq_write( "t6sq_v3_read", prev );

    wait 4.0;
    sq_write( "t6sq_v3_late", "yes" );
}

sq_write( key, value )
{
    cmdexec( "seta " + key + " " + value );
    wait 0.3;
    cmdexec( "writeconfig" );
}
