// Map-key probe: is getdvar("mapname") readable when a custom script's init()
// runs, and is level.script already populated?
//
// Why it exists: mod/_savequit_integration.gsc::map_key() needs the map asset name
// at custom-init time. Stock scripts do read it there (_zm_ffotd.gsc:9 in
// main_start, _zm_playerhealth.gsc:12 in init), but no probe has shown that the
// read happens before custom init on either target, nor that level.script is set.
//
// Written for PC (Plutonium): cmdexec + seta + writeconfig, the proven route.
// On the port, cmdexec is unreliable and a dvar only persists when the installer
// already declared it with the archive bit; declare these three names in
// players/config_zm.cfg first and remove the sq_write pair, keeping only
// setdvar() calls (see tools/INSTALL_SAVEQUIT.md). No PrintLine.

main()
{
}

init()
{
    level thread sq_mapkey_probe();
}

sq_mapkey_probe()
{
    wait 0.5;

    name = getdvar( "mapname" );
    if ( !isdefined( name ) || name == "" )
        name = "MISSING";
    sq_write( "t6sq_mk_name", name );

    script = "UNDEFINED";
    if ( isdefined( level.script ) )
    {
        script = level.script;
        if ( script == "" )
            script = "EMPTY";
    }
    sq_write( "t6sq_mk_script", script );

    sq_write( "t6sq_mk_ready", "yes" );
}

sq_write( key, value )
{
    cmdexec( "seta " + key + " " + value );
    wait 0.3;
    cmdexec( "writeconfig" );
}
