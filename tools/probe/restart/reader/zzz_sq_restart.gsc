// Restart probe, phase R (reader).
//
// Deploy ONLY after the game has been fully closed since phase W. It reads at
// map start what the previous process left on disk, writes the value it found,
// then a second marker proving its own writeconfig ran.
//
// Expected after a real restart:
//   t6sq_r_nonce "r7q2"      <- the archived dvar survived the process boundary
//   t6sq_r_ran   "yes"
// If t6sq_r_nonce is MISSING while t6sq_r_ran is yes, the config is written but
// the value is not restored as a dvar at startup: the storage route is
// match-scoped and the design has to change.
// No PrintLine anywhere.

main()
{
}

init()
{
    level thread sq_reader();
}

sq_reader()
{
    wait 1.0;
    value = getdvar( "t6sq_nonce" );
    if ( !isdefined( value ) || value == "" )
        value = "MISSING";

    sq_cmd( "seta t6sq_r_nonce " + value );
    sq_cmd( "writeconfig" );

    wait 0.5;
    sq_cmd( "seta t6sq_r_ran yes" );
    sq_cmd( "writeconfig" );
}

sq_cmd( text )
{
    cmdexec( text );
    wait 0.3;
}
