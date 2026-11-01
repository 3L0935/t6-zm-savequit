// Standalone lab probe. One read and one test-only write per map entry.
main() {}

init()
{
    marker = getdvar( "t6sq_map_entry_marker" );
    logprint( "SQMAPENTRY before=[" + marker + "]\n" );
    setdvar( "t6sq_map_entry_marker", "sq_probe_written" );
    logprint( "SQMAPENTRY wrote=sq_probe_written\n" );
}
