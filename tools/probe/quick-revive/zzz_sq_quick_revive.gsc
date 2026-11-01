// Read-only, bounded observer. Never grants perks, writes flags or saves.
#include common_scripts\utility;
#include scripts\zm\_savequit_diag;

main() {}
init()
{
    level thread observe();
}

value_text(value)
{
    if (!isdefined(value)) return "undefined";
    return "" + value;
}

observe()
{
    level endon("end_game");
    previous = "";
    logprint("SQQR begin read-only 900s observer\n");
    // 15 minutes maximum, including time waiting for a player.
    for (sample = 0; sample < 3600; sample++)
    {
        players = get_players();
        if (players.size == 1)
        {
            player = players[0];
            exhausted = "undefined";
            if (flag_exists("solo_revive")) exhausted = "" + flag("solo_revive");
            snapshot = "round=" + value_text(level.round_number) +
                " lives=" + value_text(player.lives) +
                " given=" + value_text(level.solo_lives_given) +
                " qr=" + (player hasperk("specialty_quickrevive")) +
                " exhausted=" + exhausted +
                " free=" + value_text(level.solo_game_free_player_quickrevive) +
                " revives=" + value_text(player.revives) +
                " downs=" + value_text(player.downs);
            if (snapshot != previous)
            {
                logprint("SQQR t=" + gettime() + " " + snapshot + "\n");
                scripts\zm\_savequit_diag::note("SQQR " + snapshot);
                previous = snapshot;
            }
        }
        wait 0.25;
    }
    logprint("SQQR observer finished\n");
}
