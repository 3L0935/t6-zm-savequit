// Opt-in panel-input observation. Read-only: it samples the live panel state
// into lab dvars so one device run says whether the panel loop polls, whether
// the player is alive, and whether the button reads see a press at all.
//
// Nothing here touches the panel, the save or the world.

main() {}

init()
{
    level thread sq_panel_probe();
}

sq_panel_probe()
{
    for (i = 0; i < 240; i++)
    {
        wait 0.5;
        if (getdvar("sq_panelprobe_gate") != "arm") return;
        players = getplayers();
        if (!isdefined(players) || !players.size) continue;
        player = players[0];
        if (!isdefined(player)) continue;
        open = 0; tick = -1; session = -1;
        if (isdefined(player.sq_panel_open)) open = player.sq_panel_open;
        if (isdefined(player.sq_panel_tick)) tick = player.sq_panel_tick;
        if (isdefined(player.sq_panel_session)) session = player.sq_panel_session;
        setdvar("sq_panelprobe_open", "" + open);
        setdvar("sq_panelprobe_tick", "" + tick);
        setdvar("sq_panelprobe_session", "" + session);
        setdvar("sq_panelprobe_alive", "" + isalive(player));
        setdvar("sq_panelprobe_use", "" + player usebuttonpressed());
        setdvar("sq_panelprobe_melee", "" + player meleebuttonpressed());
        setdvar("sq_panelprobe_aim", "" + player adsbuttonpressed());
        setdvar("sq_panelprobe_attack", "" + player attackbuttonpressed());
        setdvar("sq_panelprobe_frag", "" + player fragbuttonpressed());
        setdvar("sq_panelprobe_samples", "" + (i + 1));
    }
}
