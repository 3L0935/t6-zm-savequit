// T6 Save & Quit — opt-in latency timeline (tools/probe/android-latency).
//
// Instrumentation only. Every entry point starts with armed(): it reads the
// frame clock and writes a lab dvar, never waits, never reorders a seam, never
// touches the player, and writes no dvar unless `sq_latency_gate` was "arm"
// before the level loaded. The shipped mod therefore behaves exactly as before
// when the probe is not armed, apart from one inert level field holding the
// cached verdict.
//
// One function per measured point, each called from one line of the mod. The
// other half of the timeline (probe start, gate-ready copy and the sampled
// counters) is written by tools/probe/android-latency/zzz_sq_latency.gsc.
//
// Every point is stamped once per launch: `stamp()` writes only while the key is
// still empty, so a second panel opened later in the round cannot rewrite the
// startup timeline. The helper is also inert for a second level of the same
// process (see `armed()`), so the timeline a run produced is never half
// overwritten by the next level. Keys belong to
// `tools/install_save_keys.py --latency-probe`, never to the save pool.

armed()
{
    // The verdict is cached in a level field, so an unarmed build pays one
    // isdefined() per seam call and never reads a dvar on the tick loop. This
    // field is the only one an unarmed build creates.
    if (isdefined(level.sq_lat_armed)) return level.sq_lat_armed;
    gate = getdvar("sq_latency_gate");
    level.sq_lat_armed = 0;
    if (gate != "arm") return 0;
    // First level of the launch only. The first level always stamps
    // sq_lat_mod_init from arm(); a non-empty value here means another level of
    // this launch already wrote the timeline (or a previous run's stamps
    // survived a skipped reset). Staying inert keeps the mod half and the
    // probe half from mixing level 1 and level 2 values.
    if (getdvar("sq_lat_mod_init") != "") return 0;
    level.sq_lat_armed = 1;
    return 1;
}

// One stamp per point and per launch: the archived dvar is the record, so a
// point that already holds a value (a second gate entry, a second panel, a
// second level) is never rewritten.
stamp(key)
{
    if (!armed()) return 0;
    if (getdvar(key) != "") return 0;
    setdvar(key, "" + gettime());
    return 1;
}

// Point 1: mod script init, the earliest line this mod runs (main.gsc init
// calls _savequit_main::arm()).
arm()
{
    return stamp("sq_lat_mod_init");
}

// Point 2: entry in the round gate, before the map-provided wait callback runs.
// The callback itself can hold for a long time; the probe copies
// level.sq_gate_started (set after it returns) as sq_lat_gate_ready.
gate_enter()
{
    return stamp("sq_lat_gate_enter");
}

// Point 3: a panel open was requested, before the HUD is built.
panel_request()
{
    return stamp("sq_lat_panel_request");
}

// Point 4: first tick of the panel think loop.
panel_first_tick()
{
    return stamp("sq_lat_panel_first_tick");
}

// Point 5: first non-empty event the panel loop read.
panel_first_input()
{
    return stamp("sq_lat_panel_first_input");
}

// Point 6: the gate is about to return. Placed after level.sq_map_start_complete
// is set, so it is the last clock of the synchronous hold.
gate_exit()
{
    return stamp("sq_lat_gate_exit");
}

// Point 7: map_start() returned, before the post-restore protection bookkeeping.
restore_end()
{
    return stamp("sq_lat_restore_end");
}

// Point 8 and the entry-loop counter. One call per entry-loop tick: the counter
// tells "the script runs slowly" from "the script does not run" when the probe
// samples it over time. The first tick after the gate returned is the
// scheduling delay of that loop; the level field keeps the dvar read out of the
// steady state.
entry_tick()
{
    if (!armed()) return 0;
    level.sq_lat_entry_ticks++;
    if (isdefined(level.sq_map_start_complete) && !isdefined(level.sq_lat_entry_first_tick)
        && stamp("sq_lat_entry_first_tick"))
        level.sq_lat_entry_first_tick = 1;
    return 1;
}
