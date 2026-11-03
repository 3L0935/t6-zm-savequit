// Probe-only reader: install the resume hook and observe the restored round.
// Not shipped. The shipped entry point reads the intent dvar in main.gsc.
#include scripts\zm\_savequit_store;
#include scripts\zm\_savequit_restore;
#include scripts\zm\_savequit_resume;

main() {}

init()
{
    if (!scripts\zm\_savequit_resume::install("resume"))
    {
        sq_say("SQ FAIL resume installation: " + level.sq_error);
        return;
    }
    level thread sq_watch();
}

sq_watch()
{
    for (i = 0; i < 600; i++)
    {
        status = sq_restore_status();
        if (status == "restored") break;
        if (status == "refused")
        {
            sq_say("SQ FAIL restore refused: " + level.sq_error);
            return;
        }
        wait 0.1;
    }
    if (!isdefined(level.sq_runtime) || !level.sq_runtime.restored)
    {
        sq_say("SQ TIMEOUT waiting for restore");
        return;
    }

    player = getplayers()[0];
    weapons = player getweaponslistprimaries();
    first = "none";
    if (isdefined(weapons) && weapons.size > 0) first = weapons[0];
    melee = "none";
    if (isdefined(player.current_melee_weapon)) melee = player.current_melee_weapon;
    report = level.sq_restore_report;
    sq_say("SQ RESTORED round=" + level.round_number + " points=" + player.score
        + " weapon=" + first + " melee=" + melee + " speed=" + level.zombie_move_speed
        + " delay=" + level.zombie_vars["zombie_spawn_delay"]
        + " restored=" + report.restored.size + " skipped=" + report.skipped.size
        + " unsupported=" + report.unsupported.size);
    sq_say("SQ SKIPPED " + sq_join(report.skipped) + " | UNSUPPORTED " + sq_join(report.unsupported));

    wait 8;
    actors = getaiarray("axis");
    health = 0;
    before = [];
    for (i = 0; i < actors.size; i++)
    {
        if (actors[i].health > health) health = actors[i].health;
        before[i] = actors[i].origin;
    }
    wait 1;
    after = getaiarray("axis");
    moved = 0;
    for (i = 0; i < after.size && i < before.size; i++)
    {
        d = distancesquared(before[i], after[i].origin);
        if (d > moved) moved = d;
    }
    sq_say("SQ SPAWNED round=" + level.round_number + " zombie_health=" + level.zombie_health
        + " actors=" + actors.size + " max_health=" + health
        + " speed=" + level.zombie_move_speed
        + " delay=" + level.zombie_vars["zombie_spawn_delay"]
        + " moved2=" + moved);
}

// entered is set before replay and is not a completion signal: replay yields.
sq_restore_status()
{
    status = "waiting";
    if (isdefined(level.sq_runtime) && level.sq_runtime.restored) status = "restored";
    else if (isdefined(level.sq_map_start_complete) && level.sq_map_start_complete) status = "refused";
    return status;
}

sq_join(list)
{
    out = "";
    for (i = 0; i < list.size; i++)
    {
        if (out.size) out = out + ",";
        out = out + list[i];
    }
    if (!out.size) out = "-";
    return out;
}

sq_say(message)
{
    iprintln("^2" + message);
    logprint("SQRESTORE " + message + "\n");
}
