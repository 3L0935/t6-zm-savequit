// Android runtime diagnostic v6 — integration state plus door inventory.
//
// Writes the state every 3 seconds during the first two minutes, so whatever
// happens when the panel answers or the restore runs is the last value on disk.
// Declared dvars only: no PrintLine, no println, no iprintln.
//
// v5 adds the door inventory: the restore report names a skip
// ("door-model-missing:", "door-model-unsupported:<id>:<kind>") but the panel
// that would show it never opens on the port, so the entity facts have to leave
// through dvars. Everything written here must be declared with the archive bit
// in players/config_zm.cfg, otherwise the port drops the write silently.

main()
{
}

init()
{
    level thread sq_diag();
}

sq_diag()
{
    wait 3.0;
    setdvar( "sq_diag_script", "1" );

    i = 0;
    while ( i < 80 )
    {
        if ( isdefined( level.sq_runtime ) )
        {
            rt = level.sq_runtime;
            setdvar( "sq_diag_rt", "1" );
            if ( isdefined( rt.available ) ) setdvar( "sq_diag_avail", "" + rt.available );
            if ( isdefined( rt.map ) )       setdvar( "sq_diag_map", "" + rt.map );
            if ( isdefined( rt.intent ) )    setdvar( "sq_diag_intent", "" + rt.intent );

            joined = "";
            if ( isdefined( rt.trace ) )
            {
                j = 0;
                while ( j < rt.trace.size )
                {
                    joined = joined + rt.trace[j] + " | ";
                    j++;
                }
            }
            setdvar( "sq_diag_trace", joined );

            if ( isdefined( level.sq_restore_report ) )
            {
                rep = level.sq_restore_report;
                setdvar( "sq_diag_restored", sq_join( rep.restored ) );
                setdvar( "sq_diag_skipped", sq_join( rep.skipped ) );
                setdvar( "sq_diag_unsupported", sq_join( rep.unsupported ) );
            }
            if ( isdefined( level.sq_restored ) ) setdvar( "sq_diag_restored_ok", "" + level.sq_restored );
            if ( isdefined( level.sq_restore_error ) ) setdvar( "sq_diag_restore_err", "" + level.sq_restore_error );
            if ( isdefined( level.sq_restore_warning ) ) setdvar( "sq_diag_warn", level.sq_restore_warning );
            if ( isdefined( rt.restore_failed ) )
                setdvar( "sq_diag_fail", "" + rt.restore_failed );
        }
        setdvar( "sq_diag_doors", sq_doors() );
        wait 0.5;
        i++;
    }
}

// One entry per door trigger: "id|target|open|members:class/string,class/string".
// All doors are logged individually; the dvar retains the original short preview.
sq_doors()
{
    ents = getentarray( "zombie_door", "targetname" );
    if ( !isdefined( ents ) || !ents.size ) return "none";
    out = "";
    i = 0;
    while ( i < ents.size )
    {
        ent = ents[i];
        id = scripts\zm\_savequit_ids::entity_id( ent );
        target = "";
        if ( isdefined( ent.target ) ) target = ent.target;
        open = -1;
        if ( isdefined( ent._door_open ) ) open = ent._door_open;
        members = "missing";
        if ( isdefined( ent.doors ) )
        {
            members = "" + ent.doors.size;
            j = 0;
            while ( j < ent.doors.size && j < 3 )
            {
                model = ent.doors[j];
                kind = "?";
                cls = "?";
                if ( isdefined( model ) )
                {
                    if ( isdefined( model.classname ) ) cls = model.classname;
                    if ( isdefined( model.script_string ) ) kind = model.script_string;
                    else kind = "-";
                }
                members = members + ":" + cls + "/" + kind;
                j++;
            }
        }
        row = id + "|" + target + "|" + open + "|" + members;
        logprint( "SQDIAG door[" + i + "]=" + row + "\n" );
        if ( i < 3 ) out = out + row + " ; ";
        i++;
    }
    return out;
}

sq_join( list )
{
    if ( !isdefined( list ) || !list.size ) return "";
    out = "";
    i = 0;
    while ( i < list.size )
    {
        out = out + list[i] + " ; ";
        i++;
    }
    return out;
}
