// Android probe v5: persistence without cmdexec.
//
// v4 showed g_banIPs changing while every cmdexec was rejected, which means the
// engine's own config flush wrote it. If that holds, a save needs no console
// command at all: declare the keys once in players/config_zm.cfg (archive bit),
// then only setdvar them and let the engine flush.
//
//   g_banIPs          existing archived dvar -> must become T6SQ-AUTOFLUSH
//   t6sq_probe_key    archived, empty, appended to the config by the installer
//                     -> must become T6SQ-PERSIST
//   t6sq_ghost        never declared anywhere -> must stay absent
//
// No cmdexec, no writeconfig, no PrintLine.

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
    setdvar( "g_banIPs", "T6SQ-AUTOFLUSH" );
    setdvar( "t6sq_probe_key", "T6SQ-PERSIST" );
    setdvar( "t6sq_ghost", "T6SQ-GHOST" );
}
