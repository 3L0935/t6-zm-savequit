// Bounded in-game probe for the capture path. NOT a release hook.
//
// Installs the same kind of synchronous callback the proven initial-round gate
// used (level.initial_round_wait_func), one step later in the driver:
// level.round_wait_func is called synchronously by round_think before the round
// counter is incremented. The probe captures, persists, reads back, destroys
// the save, holds for a short observation window and releases the driver.
//
// It deliberately labels the completed round: the increment happens after this
// callback, so this probe does NOT prove the post-transition boundary that v1
// requires. See README.md and research/state-capture.md.
#include common_scripts\utility;
#include scripts\zm\_savequit_capture;
#include scripts\zm\_savequit_store;
#include scripts\zm\_savequit_json;

main() {}

init()
{
    sq_log("init installing round_wait capture t=" + gettime());
    level.sq_capture_previous = level.round_wait_func;
    level.round_wait_func = ::sq_capture_wait;
    level thread sq_watch_round();
}

sq_log(message)
{
    logprint("SQCAP " + message + "\n");
    iprintln("SQCAP " + message);
}

sq_capture_wait()
{
    sq_log("HOLD round=" + level.round_number + " t=" + gettime());
    if (isdefined(level.sq_capture_previous))
        [[level.sq_capture_previous]]();
    players = get_players();
    if (!isdefined(players) || !players.size)
    {
        sq_log("FAIL no player");
        wait 3;
        return;
    }
    ok = scripts\zm\_savequit_capture::capture_and_write(players[0], 0);
    if (!isdefined(ok))
    {
        sq_log("FAIL capture error=" + level.sq_error);
        wait 3;
        sq_log("RELEASE after failure t=" + gettime());
        return;
    }
    sq_log("SAVED round=" + level.round_number + " skipped=" + level.sq_capture_skipped);
    map_key = getdvar("mapname");
    state = scripts\zm\_savequit_store::read(map_key);
    if (!isdefined(state))
        sq_log("FAIL readback error=" + level.sq_error);
    else
        sq_log("READBACK round=" + scripts\zm\_savequit_json::at(state, "round").value +
               " points=" + scripts\zm\_savequit_json::at(state, "points").value +
               " doors=" + scripts\zm\_savequit_json::at(state, "doors").items.size);
    scripts\zm\_savequit_store::destroy(map_key);
    sq_log("DESTROYED probe save map=" + map_key);
    if (isdefined(level.sq_capture_previous))
        sq_log("CHAINED previous round_wait_func=yes");
    else
        sq_log("CHAINED previous round_wait_func=no");
    wait 3;
    sq_log("RELEASE round=" + level.round_number + " actors=" + getaiarray("axis").size + " t=" + gettime());
}

// Observation only: one line per round start and its first spawner snapshot.
sq_watch_round()
{
    for (;;)
    {
        level waittill("start_of_round");
        sq_log("START round=" + level.round_number + " t=" + gettime());
        wait 2;
        sq_log("ACTORS round=" + level.round_number + " axis=" + getaiarray("axis").size);
    }
}
