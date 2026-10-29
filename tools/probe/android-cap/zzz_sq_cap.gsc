// Android capacity probe (loop-built values: the compiler rejects huge literals).
//
// Every key below is declared in players/config_zm.cfg by the installer block,
// so setdvar alone makes it persist. One run answers:
//   - how long a single value can be (compare the stored line to the source)
//   - whether the flush handles ~125 keys in one session
//   - whether a big block survives without truncation
// Values are powers of two built by doubling, so their exact length is known.
// g_banIPs = "T6SQ-CAP-DONE" proves the script reached the end.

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
    setdvar( "t6sq_cap1024", sq_rep( 1024 ) );
    setdvar( "t6sq_cap2048", sq_rep( 2048 ) );
    setdvar( "t6sq_cap4096", sq_rep( 4096 ) );
    setdvar( "t6sq_cap8192", sq_rep( 8192 ) );

    setdvar( "t6sq_n001", "k0010123456789" );
    setdvar( "t6sq_n002", "k0020123456789" );
    setdvar( "t6sq_n003", "k0030123456789" );
    setdvar( "t6sq_n004", "k0040123456789" );
    setdvar( "t6sq_n005", "k0050123456789" );
    setdvar( "t6sq_n006", "k0060123456789" );
    setdvar( "t6sq_n007", "k0070123456789" );
    setdvar( "t6sq_n008", "k0080123456789" );
    setdvar( "t6sq_n009", "k0090123456789" );
    setdvar( "t6sq_n010", "k0100123456789" );
    setdvar( "t6sq_n011", "k0110123456789" );
    setdvar( "t6sq_n012", "k0120123456789" );
    setdvar( "t6sq_n013", "k0130123456789" );
    setdvar( "t6sq_n014", "k0140123456789" );
    setdvar( "t6sq_n015", "k0150123456789" );
    setdvar( "t6sq_n016", "k0160123456789" );
    setdvar( "t6sq_n017", "k0170123456789" );
    setdvar( "t6sq_n018", "k0180123456789" );
    setdvar( "t6sq_n019", "k0190123456789" );
    setdvar( "t6sq_n020", "k0200123456789" );
    setdvar( "t6sq_n021", "k0210123456789" );
    setdvar( "t6sq_n022", "k0220123456789" );
    setdvar( "t6sq_n023", "k0230123456789" );
    setdvar( "t6sq_n024", "k0240123456789" );
    setdvar( "t6sq_n025", "k0250123456789" );
    setdvar( "t6sq_n026", "k0260123456789" );
    setdvar( "t6sq_n027", "k0270123456789" );
    setdvar( "t6sq_n028", "k0280123456789" );
    setdvar( "t6sq_n029", "k0290123456789" );
    setdvar( "t6sq_n030", "k0300123456789" );
    setdvar( "t6sq_n031", "k0310123456789" );
    setdvar( "t6sq_n032", "k0320123456789" );
    setdvar( "t6sq_n033", "k0330123456789" );
    setdvar( "t6sq_n034", "k0340123456789" );
    setdvar( "t6sq_n035", "k0350123456789" );
    setdvar( "t6sq_n036", "k0360123456789" );
    setdvar( "t6sq_n037", "k0370123456789" );
    setdvar( "t6sq_n038", "k0380123456789" );
    setdvar( "t6sq_n039", "k0390123456789" );
    setdvar( "t6sq_n040", "k0400123456789" );
    setdvar( "t6sq_n041", "k0410123456789" );
    setdvar( "t6sq_n042", "k0420123456789" );
    setdvar( "t6sq_n043", "k0430123456789" );
    setdvar( "t6sq_n044", "k0440123456789" );
    setdvar( "t6sq_n045", "k0450123456789" );
    setdvar( "t6sq_n046", "k0460123456789" );
    setdvar( "t6sq_n047", "k0470123456789" );
    setdvar( "t6sq_n048", "k0480123456789" );
    setdvar( "t6sq_n049", "k0490123456789" );
    setdvar( "t6sq_n050", "k0500123456789" );
    setdvar( "t6sq_n051", "k0510123456789" );
    setdvar( "t6sq_n052", "k0520123456789" );
    setdvar( "t6sq_n053", "k0530123456789" );
    setdvar( "t6sq_n054", "k0540123456789" );
    setdvar( "t6sq_n055", "k0550123456789" );
    setdvar( "t6sq_n056", "k0560123456789" );
    setdvar( "t6sq_n057", "k0570123456789" );
    setdvar( "t6sq_n058", "k0580123456789" );
    setdvar( "t6sq_n059", "k0590123456789" );
    setdvar( "t6sq_n060", "k0600123456789" );
    setdvar( "t6sq_n061", "k0610123456789" );
    setdvar( "t6sq_n062", "k0620123456789" );
    setdvar( "t6sq_n063", "k0630123456789" );
    setdvar( "t6sq_n064", "k0640123456789" );
    setdvar( "t6sq_n065", "k0650123456789" );
    setdvar( "t6sq_n066", "k0660123456789" );
    setdvar( "t6sq_n067", "k0670123456789" );
    setdvar( "t6sq_n068", "k0680123456789" );
    setdvar( "t6sq_n069", "k0690123456789" );
    setdvar( "t6sq_n070", "k0700123456789" );
    setdvar( "t6sq_n071", "k0710123456789" );
    setdvar( "t6sq_n072", "k0720123456789" );
    setdvar( "t6sq_n073", "k0730123456789" );
    setdvar( "t6sq_n074", "k0740123456789" );
    setdvar( "t6sq_n075", "k0750123456789" );
    setdvar( "t6sq_n076", "k0760123456789" );
    setdvar( "t6sq_n077", "k0770123456789" );
    setdvar( "t6sq_n078", "k0780123456789" );
    setdvar( "t6sq_n079", "k0790123456789" );
    setdvar( "t6sq_n080", "k0800123456789" );
    setdvar( "t6sq_n081", "k0810123456789" );
    setdvar( "t6sq_n082", "k0820123456789" );
    setdvar( "t6sq_n083", "k0830123456789" );
    setdvar( "t6sq_n084", "k0840123456789" );
    setdvar( "t6sq_n085", "k0850123456789" );
    setdvar( "t6sq_n086", "k0860123456789" );
    setdvar( "t6sq_n087", "k0870123456789" );
    setdvar( "t6sq_n088", "k0880123456789" );
    setdvar( "t6sq_n089", "k0890123456789" );
    setdvar( "t6sq_n090", "k0900123456789" );
    setdvar( "t6sq_n091", "k0910123456789" );
    setdvar( "t6sq_n092", "k0920123456789" );
    setdvar( "t6sq_n093", "k0930123456789" );
    setdvar( "t6sq_n094", "k0940123456789" );
    setdvar( "t6sq_n095", "k0950123456789" );
    setdvar( "t6sq_n096", "k0960123456789" );
    setdvar( "t6sq_n097", "k0970123456789" );
    setdvar( "t6sq_n098", "k0980123456789" );
    setdvar( "t6sq_n099", "k0990123456789" );
    setdvar( "t6sq_n100", "k1000123456789" );
    setdvar( "t6sq_n101", "k1010123456789" );
    setdvar( "t6sq_n102", "k1020123456789" );
    setdvar( "t6sq_n103", "k1030123456789" );
    setdvar( "t6sq_n104", "k1040123456789" );
    setdvar( "t6sq_n105", "k1050123456789" );
    setdvar( "t6sq_n106", "k1060123456789" );
    setdvar( "t6sq_n107", "k1070123456789" );
    setdvar( "t6sq_n108", "k1080123456789" );
    setdvar( "t6sq_n109", "k1090123456789" );
    setdvar( "t6sq_n110", "k1100123456789" );
    setdvar( "t6sq_n111", "k1110123456789" );
    setdvar( "t6sq_n112", "k1120123456789" );
    setdvar( "t6sq_n113", "k1130123456789" );
    setdvar( "t6sq_n114", "k1140123456789" );
    setdvar( "t6sq_n115", "k1150123456789" );
    setdvar( "t6sq_n116", "k1160123456789" );
    setdvar( "t6sq_n117", "k1170123456789" );
    setdvar( "t6sq_n118", "k1180123456789" );
    setdvar( "t6sq_n119", "k1190123456789" );
    setdvar( "t6sq_n120", "k1200123456789" );

    setdvar( "g_banIPs", "T6SQ-CAP-DONE" );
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
