// Save-boundary integration: capture the upcoming round, synchronously and
// before its spawner, then hand control back to the stock round driver.
//
// Why not a notification: between_round_over arrives after the increment but the
// driver is not held there (research/resume-sequence.md). A listener races the
// next round's setup and spawner, so a write could land after the spawner had
// already started with the wrong budget.
//
// Why level.zombie_round_change_custom: round_think calls it synchronously at
// the top of each round loop, after the previous round's increment and after the
// speed/delay update, and before the spawner (_zm.gsc:3435-3459). Capturing
// there stores the round that is about to spawn, with the scalars it will use.
//
// The pointer is installed only while a save request is armed, and it is removed
// inside the callback before anything else runs, so every other round keeps the
// stock behaviour. When the map owns the callback it is chained, never dropped;
// otherwise the stock branch (round music + round_one_up) is replayed exactly.
#include scripts\zm\_savequit_capture;

arm(player)
{
    if (!isdefined(player)) return 0;
    if (isdefined(level.sq_boundary_armed) && level.sq_boundary_armed) return 0;
    level.sq_boundary_armed = 1;
    level.sq_boundary_player = player;
    if (!isdefined(level.sq_boundary_installed))
    {
        level.sq_boundary_installed = 1;
        level.sq_boundary_previous = level.zombie_round_change_custom;
        level.zombie_round_change_custom = ::sq_round_change;
    }
    return 1;
}

disarm()
{
    level.sq_boundary_armed = undefined;
    level.sq_boundary_player = undefined;
    level.zombie_round_change_custom = undefined;
    level.sq_boundary_previous = undefined;
    level.sq_boundary_installed = undefined;
    return 1;
}

sq_round_change()
{
    previous = undefined;
    if (isdefined(level.sq_boundary_previous)) previous = level.sq_boundary_previous;
    player = undefined;
    if (isdefined(level.sq_boundary_player)) player = level.sq_boundary_player;

    // Restore the stock pointer before running anything else: later rounds must
    // not go through this wrapper, and the map's callback must come back.
    level.sq_boundary_armed = undefined;
    level.sq_boundary_player = undefined;
    level.zombie_round_change_custom = undefined;
    level.sq_boundary_previous = undefined;
    level.sq_boundary_installed = undefined;

    if (isdefined(player))
    {
        if (isdefined(scripts\zm\_savequit_capture::capture_and_write(player, 0)))
        {
            level.sq_saved = 1;
            level.sq_saved_round = level.round_number;
            level.sq_saved_speed = level.zombie_move_speed;
            level.sq_saved_delay = level.zombie_vars["zombie_spawn_delay"];
        }
        else level.sq_save_error = level.sq_error;
    }

    if (isdefined(previous))
    {
        [[previous]]();
        return;
    }
    level thread maps\mp\zombies\_zm_audio::change_zombie_music("round_start");
    maps\mp\zombies\_zm::round_one_up();
}
