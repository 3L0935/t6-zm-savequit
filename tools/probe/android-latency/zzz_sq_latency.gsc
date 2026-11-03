// Opt-in latency timeline for the Android startup investigation.
// Instrumentation only: it writes lab dvars, never waits on anything but its
// own sampling clock, never draws and never touches the save or the player.
//
// It is inert unless `sq_latency_gate` is "arm" before the level loads. The
// mod-side half of the timeline lives in mod/_savequit_latency.gsc (compiled
// into the mod); this file samples the counters that only a second script can
// observe from outside: the entry-loop tick count, the panel tick count and the
// mod's own gate-ready clock.
//
// Protocol, key table and interpretation: README.md next to this file.

main() {}

// True only when no timeline of an earlier run survived in the archived dvars.
// The installer preserves existing values on purpose, so a run that forgot the
// mandatory `--latency-reset` would otherwise inherit the previous run's
// probe_init / probe_ticks / probe_done. Only probe-owned keys are tested:
// mod stamps may legitimately precede this init (script load order), so
// clearing or rejecting on those would be wrong.
fresh()
{
    return getdvar("sq_lat_probe_run") == ""
        && getdvar("sq_lat_probe_init") == ""
        && getdvar("sq_lat_probe_mod") == ""
        && getdvar("sq_lat_probe_ticks") == ""
        && getdvar("sq_lat_probe_ms") == ""
        && getdvar("sq_lat_probe_done") == ""
        && getdvar("sq_lat_probe_repeat") == ""
        && getdvar("sq_lat_gate_ready") == ""
        && getdvar("sq_lat_entry_ticks") == ""
        && getdvar("sq_lat_panel_ticks") == "";
}

init()
{
    if (getdvar("sq_latency_gate") != "arm") return;

    // A repeated init in the same level must not read its own timeline as the
    // residue of an older run.
    if (isdefined(level.sq_lat_started)) return;
    level.sq_lat_started = 1;

    // A non-empty probe key, or a missing run token, means this level did not
    // start from a reset config: refuse to sample and never overwrite the older
    // timeline (it may be the first level of this very launch, e.g. a second
    // map load). The reader reports this flag instead of pretending the values
    // are fresh.
    if (!fresh() || getdvar("sq_lat_run") == "")
    {
        setdvar("sq_lat_probe_repeat", "1");
        return;
    }

    // Copy the token written by `--latency-reset`: the reader compares it with
    // sq_lat_run and prints its UTC date, which dates the measurement.
    setdvar("sq_lat_probe_run", getdvar("sq_lat_run"));
    setdvar("sq_lat_probe_init", "" + gettime());
    level thread sq_latency_sample();
}

// Sampling window: 12000 x 0.05 s = 10 min of game time, enough for the cold
// start, the loading screen, the panel, the restore and the first minute of
// play. The thread dies with the level whatever happens.
sq_latency_sample()
{
    start = gettime();
    entry_ticks = 0;
    panel_ticks = 0;
    for (i = 0; i < 12000; i++)
    {
        wait 0.05;

        // The mod records the gate's own entry. Copy the clock it keeps once the
        // gate has its player and its bookkeeping, before the intent question, so
        // the question's own setup is the gap between gate_ready and
        // panel_request.
        if (isdefined(level.sq_gate_started) && !isdefined(level.sq_lat_probe_gate))
        {
            level.sq_lat_probe_gate = 1;
            setdvar("sq_lat_gate_ready", "" + level.sq_gate_started);
        }

        // Proof that the mod-side helper actually ran in this level: an old mod
        // build without _savequit_latency.gsc never creates this field.
        if (isdefined(level.sq_lat_entry_ticks) && !isdefined(level.sq_lat_probe_mod))
        {
            level.sq_lat_probe_mod = 1;
            setdvar("sq_lat_probe_mod", "1");
        }

        // Entry-loop counter, owned by the mod helper.
        if (isdefined(level.sq_lat_entry_ticks) && level.sq_lat_entry_ticks > entry_ticks)
            entry_ticks = level.sq_lat_entry_ticks;

        // Panel-loop counter: player.sq_panel_tick is reset by every panel open,
        // so keep the maximum seen. This is also the only cross-check that the
        // panel thread keeps ticking after its first tick.
        players = getplayers();
        if (isdefined(players) && players.size)
        {
            p = players[0];
            if (isdefined(p) && isdefined(p.sq_panel_tick) && p.sq_panel_tick > panel_ticks)
                panel_ticks = p.sq_panel_tick;
        }

        // Flush once a second: the liveness counters must survive a crash, but
        // writing them every 50 ms would perturb what they measure.
        if (i % 20 == 0)
        {
            setdvar("sq_lat_probe_ticks", "" + (i + 1));
            setdvar("sq_lat_probe_ms", "" + (gettime() - start));
            setdvar("sq_lat_entry_ticks", "" + entry_ticks);
            setdvar("sq_lat_panel_ticks", "" + panel_ticks);
        }
    }
    setdvar("sq_lat_probe_ticks", "" + i);
    setdvar("sq_lat_probe_ms", "" + (gettime() - start));
    setdvar("sq_lat_probe_done", "1");
}
