// Nuketown: the mod-owned delivery schedule after a resume, the release of an
// unused parking, and the arrival probe journal. Driven by tick(), which the
// engine entry loop calls every 50 ms (main.gsc sq_watch_entry ->
// _savequit_main::sq_map_tick); nothing here waits or threads.
//
// Schedule (research/nuketown-perk-arrival.md section 5): the stock queue stays
// parked for the whole resumed session, so the machines still due arrive
// through this schedule, which reproduces the stock one as a pure function of
// the landed set: the solo revive first, 5-15 s + 4 s after the resume
// (NP:357-368), then one random machine per window, a window firing once
// round_number reaches a round drawn in [a, b) and its wall-clock wait has run
// (NP:370-384). The arrival itself is the recall (no fall, no landing damage).
//
// Probe: every change of a machine trigger, the gate entry
// (level.sq_gate_started), initial_blackscreen_passed and every park, release,
// swap, recall and postponement is journaled once with gettime() and the
// trigger_off mask of the five machines, as one logprint line:
//   sq_nk|<seq>|<gettime>|<event>|round=<n>|off=<revive sleight doubletap jugg pap>|<detail>
// It answers the "To measure in game" protocol of the design.

// [round_from, round_to_excluded, wait_min_s, wait_max_s_excluded] per window.
windows()
{
    out = [];
    out[0] = window(3, 5, 30, 60);
    out[1] = window(6, 9, 30, 60);
    out[2] = window(10, 14, 60, 120);
    out[3] = window(15, 19, 60, 120);
    out[4] = window(20, 25, 60, 120);
    return out;
}

window(a, b, w0, w1)
{
    w = spawnstruct();
    w.from = a;
    w.to = b;
    w.wait_min = w0;
    w.wait_max = w1;
    return w;
}

// Arms the schedule from the machines as they stand after the recall.
start(entries)
{
    rt = scripts\zm\_savequit_integration::install();
    s = spawnstruct();
    s.revive_due = undefined;
    done = 0;
    for (i = 0; i < entries.size; i++)
    {
        e = entries[i];
        if (e.perk == "specialty_quickrevive")
        {
            // landed covers the exhausted revive (live() reads it disabled):
            // it is never queued as an arrival still due.
            if (!e.landed) s.revive_due = gettime() + int((randomfloatrange(5, 15) + 4) * 1000);
            continue;
        }
        if (e.landed) done++;
    }
    s.window = done;
    s.due_round = undefined;
    s.due_time = undefined;
    rt.nk_schedule = s;
    draw(s);
    return s;
}

draw(s)
{
    all = windows();
    s.due_time = undefined;
    s.due_round = undefined;
    if (s.window < all.size) s.due_round = randomintrange(all[s.window].from, all[s.window].to);
}

// One step of the schedule at time now. Returns the perk delivered, or "".
step(now)
{
    rt = scripts\zm\_savequit_integration::install();
    s = rt.nk_schedule;
    if (!isdefined(s)) return "";
    entries = scripts\zm\_savequit_nuketown_machines::live();
    if (!isdefined(entries)) return "";
    if (isdefined(s.revive_due))
    {
        // Stock order: no window before the solo revive (NP:357-368), a wait
        // bounded at 19 s.
        if (now < s.revive_due) return "";
        e = scripts\zm\_savequit_nuketown_machines::entry(entries, "specialty_quickrevive");
        if (e.landed)
        {
            // Already there or disabled by the quota: nothing left to deliver.
            s.revive_due = undefined;
            event("skip", e.perk);
        }
        else if (scripts\zm\_savequit_nuketown_machines::recall(e))
        {
            s.revive_due = undefined;
            event("deliver", e.perk);
            return e.perk;
        }
        // A revive that cannot be recalled yet is retried on the next tick but
        // never holds the windows of the other machines.
    }
    // Only machines the recall can satisfy now are candidates: one still mid
    // lift never blocks a window the others could use.
    pending = [];
    for (i = 0; i < entries.size; i++)
    {
        e = entries[i];
        if (e.landed || e.perk == "specialty_quickrevive") continue;
        if (!scripts\zm\_savequit_nuketown_machines::settled(e)) continue;
        pending[pending.size] = e;
    }
    if (!pending.size || !isdefined(s.due_round)) return "";
    if (!isdefined(s.due_time))
    {
        if (!isdefined(level.round_number) || level.round_number < s.due_round) return "";
        all = windows();
        w = all[s.window];
        s.due_time = now + randomintrange(w.wait_min, w.wait_max) * 1000;
        return "";
    }
    if (now < s.due_time) return "";
    e = pending[randomintrange(0, pending.size)];
    if (!scripts\zm\_savequit_nuketown_machines::recall(e)) return "";
    s.window++;
    draw(s);
    event("deliver", e.perk);
    return e.perk;
}

// Called every entry-loop tick once the Nuketown extension registered.
tick()
{
    rt = level.sq_runtime;
    if (!isdefined(rt)) return 0;
    // A session refused at the round gate (SPEC §1.0, co-op seen only there)
    // is inert: hand an init-time parking back once the map's own callback has
    // returned, without a journal line, and never probe or schedule again.
    // `sq_session|inert|gate` stays the last line the mod writes.
    if (scripts\zm\_savequit_session::refused())
    {
        if (parked_unowned(rt) && isdefined(level.sq_map_start_complete))
            scripts\zm\_savequit_nuketown_machines::release(1);
        return 0;
    }
    observe();
    // The gate has finished and no resume took ownership: give the stock
    // queue its lock back so it delivers as stock (NEW GAME, refused resume).
    if (parked_unowned(rt) && isdefined(level.sq_map_start_complete))
        scripts\zm\_savequit_nuketown_machines::release();
    if (isdefined(rt.nk_owned) && rt.nk_owned) step(gettime());
    return 1;
}

parked_unowned(rt)
{
    return isdefined(rt.nk_parked) && rt.nk_parked && !(isdefined(rt.nk_owned) && rt.nk_owned);
}

// --- probe journal -----------------------------------------------------------

// Trigger_off mask in format perks() order: 1 = still in the sky.
mask(entries)
{
    if (!isdefined(entries)) return "?????";
    ids = scripts\zm\_savequit_nuketown_format::perks();
    out = "";
    for (i = 0; i < ids.size; i++)
    {
        e = scripts\zm\_savequit_nuketown_machines::entry(entries, ids[i]);
        if (e.landed) out += "0";
        else out += "1";
    }
    return out;
}

event(kind, detail)
{
    rt = level.sq_runtime;
    if (!isdefined(rt)) return 0;
    if (!isdefined(rt.nk_seq)) rt.nk_seq = 0;
    rt.nk_seq++;
    error = level.sq_error;
    entries = scripts\zm\_savequit_nuketown_machines::live();
    level.sq_error = error;
    wave = "?";
    if (isdefined(level.round_number)) wave = "" + level.round_number;
    logprint("sq_nk|" + rt.nk_seq + "|" + gettime() + "|" + kind + "|round=" + wave + "|off=" + mask(entries) + "|" + detail + "\n");
    return 1;
}

// The same mask read straight from the triggers, without building entries:
// this runs every tick. undefined when a machine trigger is missing.
quick_mask()
{
    ids = scripts\zm\_savequit_nuketown_format::perks();
    triggers = getentarray("zombie_vending", "targetname");
    out = "";
    for (i = 0; i < ids.size; i++)
    {
        found = undefined;
        for (j = 0; j < triggers.size; j++)
            if (isdefined(triggers[j].script_noteworthy) && triggers[j].script_noteworthy == ids[i]) found = triggers[j];
        if (!isdefined(found)) return undefined;
        if (isdefined(found.trigger_off) && found.trigger_off) out += "1";
        else out += "0";
    }
    return out;
}

// Event-based observation: a line only when something changed.
observe()
{
    rt = level.sq_runtime;
    if (!isdefined(rt.nk_seen_gate) && isdefined(level.sq_gate_started))
    {
        rt.nk_seen_gate = 1;
        event("gate", "entered=" + level.sq_gate_started);
    }
    if (!isdefined(rt.nk_seen_blackscreen) && isdefined(level.flag) && isdefined(level.flag["initial_blackscreen_passed"])
        && level.flag["initial_blackscreen_passed"])
    {
        rt.nk_seen_blackscreen = 1;
        event("blackscreen", "");
    }
    now = quick_mask();
    if (!isdefined(now)) return;
    if (!isdefined(rt.nk_mask))
    {
        rt.nk_mask = now;
        event("observe", "");
        return;
    }
    if (rt.nk_mask == now) return;
    error = level.sq_error;
    entries = scripts\zm\_savequit_nuketown_machines::live();
    level.sq_error = error;
    if (!isdefined(entries)) return;
    ids = scripts\zm\_savequit_nuketown_format::perks();
    for (i = 0; i < ids.size; i++)
    {
        if (getsubstr(rt.nk_mask, i, i + 1) == getsubstr(now, i, i + 1)) continue;
        e = scripts\zm\_savequit_nuketown_machines::entry(entries, ids[i]);
        kind = "arrive";
        if (!e.landed) kind = "lift";
        event(kind, e.perk + " loc=" + e.loc + " at=" + e.machine.origin);
    }
    rt.nk_mask = now;
}
