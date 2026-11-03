// T6 Save & Quit — opt-in latency timeline (tools/probe/android-latency).
//
// Instrumentation only. Every entry point starts with armed(): it reads the
// frame clock and writes a lab dvar, never waits, never reorders a seam, never
// touches the player, and writes nothing unless `sq_latency_gate` was "arm"
// before the level loaded. The shipped mod therefore behaves exactly as before
// when the probe is not armed.
//
// One function per measured point, each called from one line of the mod. The
// other half of the timeline (probe start, gate-ready copy and the sampled
// counters) is written by tools/probe/android-latency/zzz_sq_latency.gsc.
//
// The first occurrence of a point wins: a second panel opened later in the
// round must not overwrite the startup timeline. Keys belong to
// `tools/install_save_keys.py --latency-probe`, never to the save pool.

armed()
{
    // No level field is written while unarmed: an idle build must leave the
    // level untouched, and the offline harness asserts that. Once armed, the
    // counter field doubles as the cached verdict.
    if (isdefined(level.sq_lat_entry_ticks)) return 1;
    if (getdvar("sq_latency_gate") != "arm") return 0;
    level.sq_lat_entry_ticks = 0;
    return 1;
}

// Point 1: mod script init, the earliest line this mod runs (main.gsc init
// calls _savequit_main::arm()). Idempotent: later arm() calls keep the first
// clock.
arm()
{
    if (!armed()) return 0;
    if (isdefined(level.sq_lat_mod_init)) return 0;
    level.sq_lat_mod_init = gettime();
    setdvar("sq_lat_mod_init", "" + level.sq_lat_mod_init);
    return 1;
}

// Point 2: entry in the round gate, before the map-provided wait callback runs.
// The callback itself can hold for a long time; the probe copies
// level.sq_gate_started (set after it returns) as sq_lat_gate_ready.
gate_enter()
{
    if (!armed()) return 0;
    setdvar("sq_lat_gate_enter", "" + gettime());
    return 1;
}

// Point 3: a panel open was requested, before the HUD is built.
panel_request()
{
    if (!armed()) return 0;
    if (isdefined(level.sq_lat_panel_request)) return 0;
    level.sq_lat_panel_request = gettime();
    setdvar("sq_lat_panel_request", "" + level.sq_lat_panel_request);
    return 1;
}

// Point 4: first tick of the panel think loop.
panel_first_tick()
{
    if (!armed()) return 0;
    if (isdefined(level.sq_lat_panel_first_tick)) return 0;
    level.sq_lat_panel_first_tick = gettime();
    setdvar("sq_lat_panel_first_tick", "" + level.sq_lat_panel_first_tick);
    return 1;
}

// Point 5: first non-empty event the panel loop read.
panel_first_input()
{
    if (!armed()) return 0;
    if (isdefined(level.sq_lat_panel_first_input)) return 0;
    level.sq_lat_panel_first_input = gettime();
    setdvar("sq_lat_panel_first_input", "" + level.sq_lat_panel_first_input);
    return 1;
}

// Point 6: the gate is about to return. Placed after level.sq_map_start_complete
// is set, so it is the last clock of the synchronous hold.
gate_exit()
{
    if (!armed()) return 0;
    setdvar("sq_lat_gate_exit", "" + gettime());
    return 1;
}

// Point 7: map_start() returned, before the post-restore protection bookkeeping.
restore_end()
{
    if (!armed()) return 0;
    setdvar("sq_lat_restore_end", "" + gettime());
    return 1;
}

// Point 8 and the entry-loop counter. One call per entry-loop tick: the counter
// tells "the script runs slowly" from "the script does not run" when the probe
// samples it over time. The first tick after the gate returned is the
// scheduling delay of that loop.
entry_tick()
{
    if (!armed()) return 0;
    level.sq_lat_entry_ticks++;
    if (isdefined(level.sq_map_start_complete) && !isdefined(level.sq_lat_entry_first_tick))
    {
        level.sq_lat_entry_first_tick = gettime();
        setdvar("sq_lat_entry_first_tick", "" + level.sq_lat_entry_first_tick);
    }
    return 1;
}
