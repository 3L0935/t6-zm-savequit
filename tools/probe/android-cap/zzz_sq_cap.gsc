// Android capacity probe, conservative.
//
// The previous version crashed the engine with an 8192-character value (SIGSEGV
// on a write, x0 held "XXXX"): long dvar values are fatal on the port, so this
// one stays at sizes already known to work and measures the rest by accumulation.
//
//   t6sq_cap512 / t6sq_cap1024   one value each, length known exactly
//   t6sq_n001..n040             40 keys of ~63 chars, to size the key count
//   g_banIPs = "T6SQ-OK"        end marker
//
// Nothing here exceeds 1024 characters. No PrintLine.

main()
{
}

init()
{
    level thread sq_probe();
}

sq_probe()
{
    wait 2.0;
    setdvar( "t6sq_cap512", sq_rep( 512 ) );
    setdvar( "g_banIPs", "T6SQ-OK-512" );

    wait 0.5;
    setdvar( "t6sq_cap1024", sq_rep( 1024 ) );
    setdvar( "g_banIPs", "T6SQ-OK-1024" );

    wait 0.5;
    setdvar( "t6sq_n001", "k001" + sq_rep( 60 ) );
    setdvar( "t6sq_n002", "k002" + sq_rep( 60 ) );
    setdvar( "t6sq_n003", "k003" + sq_rep( 60 ) );
    setdvar( "t6sq_n004", "k004" + sq_rep( 60 ) );
    setdvar( "t6sq_n005", "k005" + sq_rep( 60 ) );
    setdvar( "t6sq_n006", "k006" + sq_rep( 60 ) );
    setdvar( "t6sq_n007", "k007" + sq_rep( 60 ) );
    setdvar( "t6sq_n008", "k008" + sq_rep( 60 ) );
    setdvar( "t6sq_n009", "k009" + sq_rep( 60 ) );
    setdvar( "t6sq_n010", "k010" + sq_rep( 60 ) );
    setdvar( "t6sq_n011", "k011" + sq_rep( 60 ) );
    setdvar( "t6sq_n012", "k012" + sq_rep( 60 ) );
    setdvar( "t6sq_n013", "k013" + sq_rep( 60 ) );
    setdvar( "t6sq_n014", "k014" + sq_rep( 60 ) );
    setdvar( "t6sq_n015", "k015" + sq_rep( 60 ) );
    setdvar( "t6sq_n016", "k016" + sq_rep( 60 ) );
    setdvar( "t6sq_n017", "k017" + sq_rep( 60 ) );
    setdvar( "t6sq_n018", "k018" + sq_rep( 60 ) );
    setdvar( "t6sq_n019", "k019" + sq_rep( 60 ) );
    setdvar( "t6sq_n020", "k020" + sq_rep( 60 ) );
    setdvar( "t6sq_n021", "k021" + sq_rep( 60 ) );
    setdvar( "t6sq_n022", "k022" + sq_rep( 60 ) );
    setdvar( "t6sq_n023", "k023" + sq_rep( 60 ) );
    setdvar( "t6sq_n024", "k024" + sq_rep( 60 ) );
    setdvar( "t6sq_n025", "k025" + sq_rep( 60 ) );
    setdvar( "t6sq_n026", "k026" + sq_rep( 60 ) );
    setdvar( "t6sq_n027", "k027" + sq_rep( 60 ) );
    setdvar( "t6sq_n028", "k028" + sq_rep( 60 ) );
    setdvar( "t6sq_n029", "k029" + sq_rep( 60 ) );
    setdvar( "t6sq_n030", "k030" + sq_rep( 60 ) );
    setdvar( "t6sq_n031", "k031" + sq_rep( 60 ) );
    setdvar( "t6sq_n032", "k032" + sq_rep( 60 ) );
    setdvar( "t6sq_n033", "k033" + sq_rep( 60 ) );
    setdvar( "t6sq_n034", "k034" + sq_rep( 60 ) );
    setdvar( "t6sq_n035", "k035" + sq_rep( 60 ) );
    setdvar( "t6sq_n036", "k036" + sq_rep( 60 ) );
    setdvar( "t6sq_n037", "k037" + sq_rep( 60 ) );
    setdvar( "t6sq_n038", "k038" + sq_rep( 60 ) );
    setdvar( "t6sq_n039", "k039" + sq_rep( 60 ) );
    setdvar( "t6sq_n040", "k040" + sq_rep( 60 ) );

    setdvar( "g_banIPs", "T6SQ-OK" );
}

sq_rep( n )
{
    s = "X";
    len = 1;
    while ( len < n )
    {
        s = s + s;
        len = len * 2;
    }
    return s;
}
