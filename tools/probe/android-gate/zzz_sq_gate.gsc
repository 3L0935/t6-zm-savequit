#include common_scripts\utility;

main() {}

init()
{
    // Install synchronously: waiting for the startup flag here would be too late.
    level.sq_gate_previous = level.initial_round_wait_func;
    level.initial_round_wait_func = ::sq_hold;
    level thread sq_watch_gate();
    level thread sq_watch_round();
    level thread sq_watch_budget();
    sq_log( "installed t=" + gettime() );
}

sq_log( message )
{
    logprint( "SQGATE " + message + "\n" );
    iprintln( "SQGATE " + message );
}

sq_watch_gate()
{
    flag_wait( "start_zombie_round_logic" );
    sq_log( "startup flag reached t=" + gettime() );
}

sq_hold()
{
    sq_log( "HOLD round=" + level.round_number + " setting=" + getgametypesetting( "startRound" ) + " t=" + gettime() );
    if ( isdefined( level.sq_gate_previous ) )
        [[level.sq_gate_previous]]();
    // A visible 20-second observation window, before original round setup.
    wait 20;
    sq_log( "held round=" + level.round_number + " actors=" + getaiarray( "axis" ).size );
    level.round_number = 10;
    sq_log( "RELEASE round=" + level.round_number + " speed=" + level.zombie_move_speed + " delay=" + level.zombie_vars["zombie_spawn_delay"] + " t=" + gettime() );
}

sq_watch_round()
{
    level waittill( "start_of_round" );
    sq_log( "START round=" + level.round_number + " health=" + level.zombie_health + " t=" + gettime() );
    wait 5;
    actors = getaiarray( "axis" );
    sq_log( "actors=" + actors.size + " health=" + level.zombie_health );
    if ( actors.size > 0 )
        sq_log( "actor health=" + actors[0].health );
}

sq_watch_budget()
{
    level waittill( "zombie_total_set" );
    sq_log( "BUDGET remaining=" + level.zombie_total + " speed=" + level.zombie_move_speed + " delay=" + level.zombie_vars["zombie_spawn_delay"] );
}
