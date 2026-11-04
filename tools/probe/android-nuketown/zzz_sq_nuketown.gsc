// Read-only, opt-in Nuketown census; only sq_nk_* laboratory dvars are written.
main() {}

init()
{
    if (getdvar("sq_nk_gate") != "arm") return;
    if (isdefined(level.sq_nk_started)) return;
    level.sq_nk_started = 1;
    if (getdvar("sq_nk_run") == "" || !sq_nk_fresh())
    {
        setdvar("sq_nk_repeat", "1");
        return;
    }
    setdvar("sq_nk_probe_run", getdvar("sq_nk_run"));
    setdvar("sq_nk_mapname", getdvar("mapname"));
    setdvar("sq_nk_ui_gametype", getdvar("ui_gametype"));
    setdvar("sq_nk_location", getdvar("ui_zm_mapstartlocation"));
    setdvar("sq_nk_gametype", getdvar("g_gametype"));
    if (isdefined(level.scr_zm_ui_gametype)) setdvar("sq_nk_level_mode", "" + level.scr_zm_ui_gametype);
    if (isdefined(level.script)) setdvar("sq_nk_script", "" + level.script);
    level thread sq_nk_sample();
}

sq_nk_fresh()
{
    // strsplit is a Plutonium-only builtin: the port rejects the whole script at
    // load with "unresolved strsplit". Build the list explicitly.
    keys = [];
    keys[keys.size] = "probe_run"; keys[keys.size] = "repeat";
    keys[keys.size] = "ticks"; keys[keys.size] = "events";
    keys[keys.size] = "count"; keys[keys.size] = "mapname";
    keys[keys.size] = "ui_gametype"; keys[keys.size] = "location";
    keys[keys.size] = "level_mode"; keys[keys.size] = "script";
    keys[keys.size] = "gametype";
    for (i = 0; i < keys.size; i++)
        if (getdvar("sq_nk_" + keys[i]) != "") return 0;
    for (i = 0; i < 64; i++)
        if (getdvar("sq_nk_event_" + i) != "") return 0;
    return 1;
}

sq_nk_sample()
{
    names = [];
    names[names.size] = "vending_revive"; names[names.size] = "vending_doubletap";
    names[names.size] = "vending_sleight"; names[names.size] = "vending_jugg";
    previous = []; ticks = 0; events = 0;
    for (;;)
    {
        current = [];
        for (j = 0; j < names.size; j++)
        {
            ents = getentarray(names[j], "targetname");
            for (k = 0; k < ents.size; k++) current = sq_nk_add(current, ents[k]);
        }
        triggers = getentarray("specialty_weapupgrade", "script_noteworthy");
        for (j = 0; j < triggers.size; j++)
        {
            if (!isdefined(triggers[j].target)) continue;
            ents = getentarray(triggers[j].target, "targetname");
            for (k = 0; k < ents.size; k++) current = sq_nk_add(current, ents[k]);
        }
        for (j = 0; j < current.size; j++)
        {
            found = -1;
            for (k = 0; k < previous.size; k++)
                if (isdefined(previous[k].ent) && current[j].ent == previous[k].ent) { found = k; break; }
            if (found == -1) events = sq_nk_event(events, "appear", current[j].record);
            else if (current[j].record != previous[found].record)
                events = sq_nk_event(events, "change", previous[found].record + ">" + current[j].record);
        }
        for (j = 0; j < previous.size; j++)
        {
            found = 0;
            for (k = 0; k < current.size; k++)
                if (isdefined(previous[j].ent) && previous[j].ent == current[k].ent) { found = 1; break; }
            if (!found) events = sq_nk_event(events, "disappear", previous[j].record);
        }
        previous = current;
        ticks++;
        setdvar("sq_nk_count", "" + current.size);
        setdvar("sq_nk_ticks", "" + ticks);
        wait 0.05;
    }
}

sq_nk_add(list, ent)
{
    for (i = 0; i < list.size; i++) if (list[i].ent == ent) return list;
    item = spawnstruct();
    item.ent = ent;
    item.record = sq_nk_record(ent);
    list[list.size] = item;
    return list;
}

sq_nk_event(events, kind, record)
{
    events++;
    setdvar("sq_nk_event_" + ((events - 1) % 64), "" + events + "|" + gettime() + "|" + kind + "|" + record);
    setdvar("sq_nk_events", "" + events);
    return events;
}

sq_nk_record(ent)
{
    name = "?"; class = "?"; model = "?"; origin = "?"; original = "?";
    if (isdefined(ent.targetname)) name = ent.targetname;
    if (isdefined(ent.classname)) class = ent.classname;
    if (isdefined(ent.model)) model = ent.model;
    if (isdefined(ent.origin)) origin = "" + ent.origin;
    if (isdefined(ent.original_pos)) original = "" + ent.original_pos;
    return name + "|" + class + "|" + model + "|" + origin + "|" + original;
}
