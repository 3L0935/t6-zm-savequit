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
    keys = strsplit("probe_run,repeat,samples,done,mapname,ui_gametype,location,level_mode,script,gametype", ",");
    for (i = 0; i < keys.size; i++)
        if (getdvar("sq_nk_" + keys[i]) != "") return 0;
    fields = strsplit("count,a,b,c,d,e", ",");
    for (i = 0; i < 60; i++)
        for (j = 0; j < fields.size; j++)
            if (getdvar("sq_nk_" + i + "_" + fields[j]) != "") return 0;
    return 1;
}

sq_nk_sample()
{
    names = strsplit("vending_revive,vending_doubletap,vending_sleight,vending_jugg", ",");
    fields = strsplit("a,b,c,d,e", ",");
    for (i = 0; i < 60; i++)
    {
        count = 0;
        for (j = 0; j < names.size; j++)
        {
            ents = getentarray(names[j], "targetname");
            for (k = 0; k < ents.size; k++)
            {
                if (count < 5) setdvar("sq_nk_" + i + "_" + fields[count], sq_nk_record(ents[k]));
                count++;
            }
        }
        triggers = getentarray("specialty_weapupgrade", "script_noteworthy");
        for (j = 0; j < triggers.size; j++)
        {
            if (!isdefined(triggers[j].target)) continue;
            ents = getentarray(triggers[j].target, "targetname");
            for (k = 0; k < ents.size; k++)
            {
                if (count < 5) setdvar("sq_nk_" + i + "_" + fields[count], sq_nk_record(ents[k]));
                count++;
            }
        }
        setdvar("sq_nk_" + i + "_count", "" + gettime() + "|" + count);
        setdvar("sq_nk_samples", "" + (i + 1));
        wait 2;
    }
    setdvar("sq_nk_done", "1");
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
