// One disk-flush observation per map initialization; never restarts the map.
main()
{
}

init()
{
    level thread sq_flush_probe();
}

sq_flush_probe()
{
    wait 3.0;
    nonce = getdvar( "sq_diag_probe_nonce" );
    if ( nonce == "" )
    {
        logprint( "SQFLUSH abort: missing nonce\n" );
        return;
    }
    logprint( "SQFLUSH before nonce=" + nonce + " previous=" + getdvar( "sq_diag_probe_write" ) + " time=" + gettime() + "\n" );
    setdvar( "sq_diag_probe_write", nonce );
    logprint( "SQFLUSH after nonce=" + nonce + " readback=" + getdvar( "sq_diag_probe_write" ) + " time=" + gettime() + "\n" );
}
