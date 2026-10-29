// Persistence probe v2 — closes the loop.
//
// v1 proved the write side on PC: cmdexec -> seta -> writeconfig put
//   seta t6sq_probe_a "early"
//   seta t6sq_probe_b "late"
// into players/mods/probe/plutonium_zm.cfg.
//
// v2 proves the READ side across a relaunch: it reads t6sq_probe_a back with
// getdvar and writes whatever it found into t6sq_read. After a fresh launch of
// the game and a map, the value of t6sq_read in the same cfg file is the answer:
//   t6sq_read "early"   -> the archived dvar survived the restart and is
//                          readable from script. Persistence works.
//   t6sq_read "MISSING"  -> the line is on disk but not restored as a dvar.
//   no t6sq_read at all  -> the script never ran, or cmdexec failed this time.
//
// No PrintLine anywhere: it is reported to crash the port.

main()
{
}

init()
{
    level thread sq_probe_read();
}

sq_probe_read()
{
    wait 2.0;

    prev = getdvar( "t6sq_probe_a" );
    if ( !isdefined( prev ) || prev == "" )
        prev = "MISSING";

    cmdexec( "seta t6sq_read \"" + prev + "\"" );
    wait 1.0;
    cmdexec( "writeconfig" );
}
