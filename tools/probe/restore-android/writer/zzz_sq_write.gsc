// Probe-only writer: publish a round-10 TranZit state for the restore proof.
// Not shipped. The live capture fills every field; only the progression fields
// are replaced so the resume can be exercised without playing nine rounds.
#include scripts\zm\_savequit_json;
#include scripts\zm\_savequit_schema;
#include scripts\zm\_savequit_codec;
#include scripts\zm\_savequit_store;
#include scripts\zm\_savequit_capture;
#include scripts\zm\_savequit_ids;

main() {}

init()
{
    level thread sq_write();
}

sq_write()
{
    player = sq_wait_player();
    if (!isdefined(player))
    {
        sq_say("SQWRITE no player");
        return;
    }
    // Wait until the map has finished its own initialization.
    wait 2;
    map = getdvar("mapname");
    if (map != "zm_transit")
    {
        sq_say("SQWRITE skipped map=" + map);
        return;
    }

    rows = scripts\zm\_savequit_schema::fields();
    sq_say("SQWRITE diag fields=" + rows.size + " fp=" + scripts\zm\_savequit_codec::fingerprint());
    state = scripts\zm\_savequit_capture::capture_state(player);
    if (!isdefined(state))
    {
        sq_say("SQWRITE capture failed " + level.sq_error);
        return;
    }

    put(state, "round", num(10));
    put(state, "points", num(5400));
    put(state, "kills", num(120));
    put(state, "downs", num(1));
    put(state, "headshots", num(30));

    perks = arr();
    push(perks, str("specialty_armorvest"));
    put(state, "perks", perks);

    slots = arr();
    weapon = obj();
    put(weapon, "id", str("ak74u_zm"));
    put(weapon, "clip", num(20));
    put(weapon, "reserve", num(120));
    put(weapon, "upgrade", num(0));
    push(slots, weapon);
    push(slots, null_node());
    put(state, "weapons", slots);
    // A purchased melee upgrade, to prove the restore does not downgrade it to
    // the stock knife.
    put(state, "melee", str("bowie_knife_zm"));

    // A door and a debris near the spawn, so the restore's world replay is
    // observable. Both ids are derived at runtime, like capture does.
    door = sq_nearest("zombie_door", player);
    if (isdefined(door))
    {
        doors = arr(); push(doors, str(door));
        put(state, "doors", doors);
        sq_say("SQWRITE door=" + door);
    }
    debris = sq_nearest("zombie_debris", player);
    if (isdefined(debris))
    {
        junk = arr(); push(junk, str(debris));
        put(state, "debris", junk);
        sq_say("SQWRITE debris=" + debris);
    }

    // The start of round 10 in a naturally progressed game carries the speed of
    // the completed round 9 and nine delay reductions, not round 10 of each.
    speed_mult = level.zombie_vars["zombie_move_speed_multiplier"];
    if (level.gamedifficulty == 0) speed_mult = level.zombie_vars["zombie_move_speed_multiplier_easy"];
    delay = level.zombie_vars["zombie_spawn_delay"];
    for (i = 1; i <= 9; i++)
    {
        if (delay > 0.08) delay = delay * 0.95;
        else if (delay < 0.08) delay = 0.08;
    }
    put(state, "spawn_speed", num(9 * speed_mult));
    put(state, "spawn_delay", num(delay));

    if (!isdefined(scripts\zm\_savequit_codec::validate(state)))
    {
        sq_say("SQWRITE invalid " + level.sq_error);
        return;
    }
    if (!isdefined(scripts\zm\_savequit_store::write(state, 0)))
    {
        sq_say("SQWRITE write failed " + level.sq_error);
        return;
    }
    sq_say("SQWRITE saved round=10 points=5400 speed=" + (9 * speed_mult) + " delay=" + delay);
}

// Closest entity of a targetname as a restore id, or undefined.
sq_nearest(targetname, player)
{
    ents = getentarray(targetname, "targetname");
    if (!isdefined(ents)) return undefined;
    best = undefined;
    best_distance = 1000000000;
    for (i = 0; i < ents.size; i++)
    {
        id = scripts\zm\_savequit_ids::entity_id(ents[i]);
        if (!isdefined(id) || !id.size) continue;
        here = ents[i].origin;
        if (!isdefined(here) || !isdefined(here[0])) continue;
        d = distancesquared(here, player.origin);
        if (d < best_distance)
        {
            best_distance = d;
            best = id;
        }
    }
    return best;
}

sq_wait_player()
{
    for (i = 0; i < 120; i++)
    {
        players = getplayers();
        if (isdefined(players) && players.size > 0) return players[0];
        wait 0.5;
    }
    return undefined;
}

sq_say(message)
{
    iprintln("^2" + message);
    logprint("SQWRITE " + message + "\n");
}
