// Restart probe, phase R (reader), one-pass matrix.
//
// One launch answers every open question, each on its own dvar name:
//   t6sq_r_nonce  the value read back for t6sq_nonce. "r7q2" means the archived
//                 dvar survived the process boundary; "MISSING" means the config
//                 is written but not restored at startup.
//   t6sq_r_abs    control: getdvar of a name never written. Must be MISSING; if
//                 it returns a value, the read path is not trustworthy.
//   t6sq_r_var    a local variable round-trip, no engine read involved.
//   t6sq_r_ran    proof the first sq_write pair completed.
//   t6sq_r_late   proof the thread was still alive two seconds later.
//
// The answer is written FIRST so it lands even if the thread stops early.
// This process never writes t6sq_nonce itself, so anything read for it can only
// come from the config reloaded at startup.
// No PrintLine: it is reported to crash the port.

main()
{
}

init()
{
    level thread sq_probe_r();
}

sq_probe_r()
{
    wait 0.5;

    found = getdvar( "t6sq_nonce" );
    if ( !isdefined( found ) || found == "" )
        found = "MISSING";
    sq_write( "t6sq_r_nonce", found );

    missing = getdvar( "t6sq_absent_xyz" );
    if ( !isdefined( missing ) || missing == "" )
        missing = "MISSING";
    sq_write( "t6sq_r_abs", missing );

    tag = "probe";
    sq_write( "t6sq_r_var", tag );
    sq_write( "t6sq_r_ran", "yes" );

    wait 2.0;
    sq_write( "t6sq_r_late", "yes" );
}

sq_write( key, value )
{
    cmdexec( "seta " + key + " " + value );
    wait 0.3;
    cmdexec( "writeconfig" );
}
