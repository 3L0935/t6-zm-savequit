// Opt-in map_restart experiment. No save slot is touched.
//
// Two questions, one run:
//   1. do archived dvars (the launch intent) survive map_restart inside the
//      same process, or does the restarted map read a stale/empty value?
//   2. does a refused map_restart return to the caller, so the script can
//      record that it was refused?
//
// Protocol: declare the lab keys, set sq_restart_gate "arm", launch the map,
// let round 1 actually start, then quit and read the keys. The probe waits for
// round 1 so the startup panel and the held round gate are settled first.

main() {}

init()
{
    level thread sq_restart_probe();
}

sq_restart_probe()
{
    for (i = 0; i < 1200; i++)
    {
        if (isdefined(level.round_number) && level.round_number >= 1) break;
        wait 0.05;
    }
    wait 3;
    setdvar("sq_restart_probe", "ran");
    if (getdvar("sq_restart_gate") != "arm") return;

    marker = getdvar("sq_restart_marker");
    if (marker == "written")
    {
        // This instance runs after the restart: record what survived it.
        setdvar("sq_restart_after", "1");
        setdvar("sq_restart_intent", getdvar("sq_intent"));
        setdvar("sq_restart_marker", "done");
        return;
    }
    if (marker != "") return;

    setdvar("sq_restart_round_before", "" + level.round_number);
    setdvar("sq_intent", "resume");
    setdvar("sq_restart_marker", "written");
    wait 0.5;
    map_restart();
    // Reached only when the engine refused to restart.
    setdvar("sq_restart_after", "refused");
}
