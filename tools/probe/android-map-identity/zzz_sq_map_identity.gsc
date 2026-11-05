// Opt-in, read-only map identity observation. Only sq_mi_* lab dvars are written.
main() {}

init()
{
    if (getdvar("sq_mi_gate") != "arm") return;
    if (isdefined(level.sq_mi_started)) return;
    level.sq_mi_started = 1;
    if (getdvar("sq_mi_run") == "" || !sq_mi_fresh())
    {
        setdvar("sq_mi_repeat", "1");
        return;
    }
    setdvar("sq_mi_probe_run", getdvar("sq_mi_run"));
    sq_mi_snapshot("init");
    level thread sq_mi_round();
    level thread sq_mi_ticks();
}

sq_mi_fresh()
{
    keys = [];
    keys[keys.size] = "probe_run";
    keys[keys.size] = "repeat";
    keys[keys.size] = "ticks";
    keys[keys.size] = "round_done";
    keys[keys.size] = "init_mapname";
    keys[keys.size] = "init_ui_gametype";
    keys[keys.size] = "init_location";
    keys[keys.size] = "init_gametype";
    keys[keys.size] = "init_level_mode";
    keys[keys.size] = "init_script";
    keys[keys.size] = "init_group";
    keys[keys.size] = "round_mapname";
    keys[keys.size] = "round_ui_gametype";
    keys[keys.size] = "round_location";
    keys[keys.size] = "round_gametype";
    keys[keys.size] = "round_level_mode";
    keys[keys.size] = "round_script";
    keys[keys.size] = "round_group";
    for (i = 0; i < keys.size; i++)
        if (getdvar("sq_mi_" + keys[i]) != "") return 0;
    return 1;
}

sq_mi_snapshot(stage)
{
    setdvar("sq_mi_" + stage + "_mapname", getdvar("mapname"));
    setdvar("sq_mi_" + stage + "_ui_gametype", getdvar("ui_gametype"));
    setdvar("sq_mi_" + stage + "_location", getdvar("ui_zm_mapstartlocation"));
    setdvar("sq_mi_" + stage + "_gametype", getdvar("g_gametype"));
    if (isdefined(level.scr_zm_ui_gametype)) setdvar("sq_mi_" + stage + "_level_mode", "" + level.scr_zm_ui_gametype);
    if (isdefined(level.script)) setdvar("sq_mi_" + stage + "_script", "" + level.script);
    if (isdefined(level.scr_zm_gamemodegroup)) setdvar("sq_mi_" + stage + "_group", "" + level.scr_zm_gamemodegroup);
}

sq_mi_round()
{
    level waittill("start_of_round");
    if (!isdefined(level.round_number) || level.round_number != 1) return;
    sq_mi_snapshot("round");
    setdvar("sq_mi_round_done", "1");
}

sq_mi_ticks()
{
    ticks = 0;
    for (;;)
    {
        ticks++;
        setdvar("sq_mi_ticks", "" + ticks);
        wait 1;
    }
}
