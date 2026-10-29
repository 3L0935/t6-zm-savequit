// Replay a saved run at the start of its round.
//
// SPEC v1 §4.2: a T6 match cannot be rebuilt from an engine snapshot, so the
// restore re-applies the consequences of the saved run in an order that is legal
// at this point of the session: scoreboard, loadout, world, position, then the
// round-derived spawn scalars, and only then the caller releases the driver.
//
// This module never branches on a map name. What it cannot replay generically
// (power, craftables, character identity, quest milestones) is routed to an
// optional adapter passed by the caller and, without one, reported as not
// restored. A map without an adapter therefore loads cleanly with a report; it
// never half-applies a field.
//
// Planning precedes mutation: every required field, saved door/debris id and
// adapter claim is checked before the first engine write. A refused plan leaves
// the world untouched and sets level.sq_error.
#include scripts\zm\_savequit_json;
#include scripts\zm\_savequit_codec;
#include scripts\zm\_savequit_ids;

// Returns the report on success; undefined with level.sq_error when the plan is
// refused (nothing was applied).
restore_state(state, player, adapter)
{
    plan = plan_restore(state, player, adapter);
    if (!isdefined(plan)) return undefined;
    return apply_restore(plan, player, adapter);
}

plan_restore(state, player, adapter)
{
    level.sq_error = "";
    if (!isdefined(state) || state.kind != "object") return restore_fail("restore: no state");
    if (!isdefined(player)) return restore_fail("restore: no player");

    plan = spawnstruct();
    plan.round = restore_int(state, "round");
    plan.points = restore_int(state, "points");
    plan.kills = restore_int(state, "kills");
    plan.downs = restore_int(state, "downs");
    plan.headshots = restore_int(state, "headshots");
    if (!isdefined(plan.round) || plan.round < 1 || plan.round > 255) return restore_fail("restore: bad round");
    if (!isdefined(plan.points) || !isdefined(plan.kills) || !isdefined(plan.downs) || !isdefined(plan.headshots))
        return restore_fail("restore: incomplete scoreboard");
    if (plan.points < 0 || plan.kills < 0 || plan.downs < 0 || plan.headshots < 0)
        return restore_fail("restore: negative scoreboard");

    plan.origin = restore_vector(state, "origin");
    plan.angles = restore_vector(state, "angles");
    if (!isdefined(plan.origin)) return restore_fail("restore: bad origin");
    if (!isdefined(plan.angles)) return restore_fail("restore: bad angles");
    plan.spawn_speed = restore_decimal(state, "spawn_speed");
    plan.spawn_delay = restore_decimal(state, "spawn_delay");
    if (!isdefined(plan.spawn_speed) || plan.spawn_speed < 0) return restore_fail("restore: bad spawn speed");
    if (!isdefined(plan.spawn_delay) || plan.spawn_delay < 0) return restore_fail("restore: bad spawn delay");

    plan.perks = restore_strings(state, "perks");
    plan.equipment = restore_strings(state, "equipment");
    if (!isdefined(plan.perks)) return restore_fail("restore: bad perks");
    if (!isdefined(plan.equipment)) return restore_fail("restore: bad equipment");
    plan.weapons = weapons_from_state(state);
    if (!isdefined(plan.weapons)) return restore_fail("restore: bad weapons");
    plan.melee = restore_text(state, "melee");
    if (!isdefined(plan.melee)) return restore_fail("restore: bad melee");

    plan.report = new_report();

    saved_doors = restore_strings(state, "doors");
    if (!isdefined(saved_doors)) return restore_fail("restore: bad doors");
    plan.doors = resolve_doors(saved_doors, plan);
    saved_debris = restore_strings(state, "debris");
    if (!isdefined(saved_debris)) return restore_fail("restore: bad debris");
    plan.debris = resolve_debris(saved_debris, plan);

    plan.power = 0;
    power = at(state, "power");
    if (!isdefined(power) || power.kind != "object") return restore_fail("restore: bad power");
    power_on = at(power, "power_on");
    if (isdefined(power_on) && power_on.kind == "bool" && power_on.value == "true") plan.power = 1;
    if (plan.power && !(isdefined(adapter) && isdefined(adapter.restore_power)))
        plan.report.unsupported[plan.report.unsupported.size] = "power";

    plan.craftables = [];
    craftables = at(state, "craftables");
    if (!isdefined(craftables) || craftables.kind != "object") return restore_fail("restore: bad craftables");
    has_craftables = 0;
    has_adapter = isdefined(adapter) && isdefined(adapter.restore_craftables) && isdefined(adapter.craftable_known);
    for (i = 0; i < craftables.keys.size; i++)
    {
        name = craftables.keys[i];
        if (!has_adapter)
        {
            plan.report.unsupported[plan.report.unsupported.size] = "craftable:" + name;
            continue;
        }
        // An adapter that cannot name a saved buildable must refuse the load
        // instead of resuming with half of the built items missing.
        if (![[adapter.craftable_known]](name)) return restore_fail("restore: unknown craftable " + name);
        plan.craftables[plan.craftables.size] = name;
        has_craftables = 1;
    }
    plan.has_craftables = has_craftables;

    // Character identity is map-owned; v1 records it but cannot re-apply it.
    plan.report.unsupported[plan.report.unsupported.size] = "character";
    return plan;
}

apply_restore(plan, player, adapter)
{
    report = plan.report;

    // 1. Scoreboard. Points are restored here so world replay is affordable and
    //    re-asserted at the end, after door/debris consequences have charged.
    level.round_number = plan.round;
    if (plan.round > 1) level.first_round = 0;
    restore_score(plan, player);
    report_entry(report, "round");
    report_entry(report, "scoreboard");

    // 2. Weapons and ammo, then perks and equipment.
    restore_weapons(plan, player);
    report_entry(report, "weapons");
    restore_perks(plan, player);
    report_entry(report, "perks");
    restore_equipment(plan, player);
    report_entry(report, "equipment");

    // 4. Open what was open. Debris opening charges the player, hence the top-up.
    player.score = plan.points + debris_cost(plan);
    restore_doors(plan, player);
    report_entry(report, "doors");
    restore_debris(plan, player);
    report_entry(report, "debris");

    // 5. Map progression, only where an adapter replays the map's own sequence.
    if (isdefined(adapter))
    {
        if (plan.power) [[adapter.restore_power]](player);
        if (plan.has_craftables) [[adapter.restore_craftables]](player, plan.craftables);
        if (plan.power) report_entry(report, "power");
        if (plan.has_craftables) report_entry(report, "craftables");
    }

    // 6. Position: exact origin and angles; the player stays at the stock spawn
    //    if the engine refuses the spot, which is reported rather than hidden.
    restore_position(plan, player, report);

    // 7. Re-assert the scoreboard: opening debris spends points on the way.
    restore_score(plan, player);

    // 8. Path-dependent spawn scalars, last, so nothing recomputes them before
    //    the caller releases the driver.
    level.zombie_move_speed = plan.spawn_speed;
    if (!isdefined(level.zombie_vars)) level.zombie_vars = spawnstruct();
    level.zombie_vars["zombie_spawn_delay"] = plan.spawn_delay;
    return report;
}

restore_score(plan, player)
{
    player.score = plan.points;
    player.kills = plan.kills;
    player.downs = plan.downs;
    player.headshots = plan.headshots;
}

restore_weapons(plan, player)
{
    player takeallweapons();
    // takeallweapons() also removes the melee weapon, which is not one of the
    // two saved primary slots. The saved melee wins (Bowie knife, taser
    // knuckles), so a purchased upgrade is not silently downgraded to the stock
    // knife; without one, the map's own initial melee is granted.
    melee = plan.melee;
    if (!melee.size)
    {
        melee = "knife_zm";
        if (isdefined(level.zombie_melee_weapon_player_init) && level.zombie_melee_weapon_player_init.size)
            melee = level.zombie_melee_weapon_player_init;
    }
    player giveweapon(melee, 0);
    // Keep the script-side melee identity in step with the granted weapon.
    player.current_melee_weapon = melee;
    first = undefined;
    for (i = 0; i < 2; i++)
    {
        weapon = plan.weapons[i];
        if (!isdefined(weapon)) continue;
        if (!isdefined(first)) first = weapon.id;
        player giveweapon(weapon.id, 0);
        player setweaponammoclip(weapon.id, weapon.clip);
        player setweaponammostock(weapon.id, weapon.reserve);
    }
    if (isdefined(first)) player switchtoweaponimmediate(first);
}

restore_perks(plan, player)
{
    for (i = 0; i < plan.perks.size; i++)
        player maps\mp\zombies\_zm_perks::give_perk(plan.perks[i], 0);
}

restore_equipment(plan, player)
{
    for (i = 0; i < plan.equipment.size; i++)
    {
        name = plan.equipment[i];
        if (player hasweapon(name)) continue;
        player giveweapon(name, 0);
        // Equipment is a weapon asset without a meaningful magazine; the stock
        // grant path gives it one round so it is usable.
        player setweaponammoclip(name, 1);
    }
}

// The stock entry point for opening a door. It is called on the trigger entity,
// toggles every trigger that shares its target, sets its script flags, moves the
// leaves and connects the paths; writing _door_open alone would skip all of it.
restore_doors(plan, player)
{
    for (i = 0; i < plan.doors.size; i++)
        plan.doors[i] maps\mp\zombies\_zm_blockers::door_opened(0, 1);
}

// Opened debris deletes its trigger, so replay wakes the stock debris thread the
// same way a forced purchase would; the trigger disappearing is the completion
// signal. The score was topped up by the caller and is re-asserted afterwards.
restore_debris(plan, player)
{
    for (i = 0; i < plan.debris.size; i++)
    {
        ent = plan.debris[i];
        id = scripts\zm\_savequit_ids::entity_id(ent);
        ent notify("trigger", player, 1);
        tries = 0;
        while (debris_present(id) && tries < 40)
        {
            wait 0.05;
            tries++;
        }
        if (debris_present(id)) plan.report.skipped[plan.report.skipped.size] = "debris:" + id;
        else plan.report.restored[plan.report.restored.size] = "debris:" + id;
    }
}

debris_present(id)
{
    ents = getentarray("zombie_debris", "targetname");
    if (!isdefined(ents)) return 0;
    for (i = 0; i < ents.size; i++)
        if (scripts\zm\_savequit_ids::entity_id(ents[i]) == id) return 1;
    return 0;
}

debris_cost(plan)
{
    total = 0;
    for (i = 0; i < plan.debris.size; i++)
    {
        cost = 1000;
        if (isdefined(plan.debris[i].zombie_cost)) cost = int(plan.debris[i].zombie_cost);
        total = total + cost;
    }
    return total;
}

restore_position(plan, player, report)
{
    player setorigin(plan.origin);
    player setplayerangles(plan.angles);
    wait 0.05;
    here = player.origin;
    if (!isdefined(here) || distancesquared(here, plan.origin) > 4)
    {
        // The engine clamped the spot: the player stays at a legal spawn point.
        plan.report.skipped[plan.report.skipped.size] = "position";
        return;
    }
    plan.report.restored[plan.report.restored.size] = "position";
}

// Doors are saved per trigger but opened per target group: calling door_opened
// once per trigger of the same target would toggle the group back closed. The
// group is handled once; a saved id that no live entity matches is reported.
resolve_doors(saved, plan)
{
    out = [];
    matched = [];
    handled = [];
    ents = getentarray("zombie_door", "targetname");
    if (isdefined(ents))
    {
        for (i = 0; i < ents.size; i++)
        {
            ent = ents[i];
            id = scripts\zm\_savequit_ids::entity_id(ent);
            if (!isdefined(id) || !id.size) continue;
            if (!scripts\zm\_savequit_ids::string_in(saved, id)) continue;
            matched[matched.size] = id;
            target = "";
            if (isdefined(ent.target) && ent.target.size) target = ent.target;
            if (scripts\zm\_savequit_ids::string_in(handled, target)) continue;
            handled[handled.size] = target;
            if (isdefined(ent._door_open) && ent._door_open == 1)
            {
                plan.report.skipped[plan.report.skipped.size] = "door-already-open:" + id;
                continue;
            }
            out[out.size] = ent;
        }
    }
    for (i = 0; i < saved.size; i++)
        if (!scripts\zm\_savequit_ids::string_in(matched, saved[i]))
            plan.report.skipped[plan.report.skipped.size] = "door:" + saved[i];
    return out;
}

resolve_debris(saved, plan)
{
    out = [];
    matched = [];
    ents = getentarray("zombie_debris", "targetname");
    if (isdefined(ents))
    {
        for (i = 0; i < ents.size; i++)
        {
            ent = ents[i];
            id = scripts\zm\_savequit_ids::entity_id(ent);
            if (!isdefined(id) || !id.size) continue;
            if (!scripts\zm\_savequit_ids::string_in(saved, id)) continue;
            matched[matched.size] = id;
            out[out.size] = ent;
        }
    }
    for (i = 0; i < saved.size; i++)
        if (!scripts\zm\_savequit_ids::string_in(matched, saved[i]))
            plan.report.skipped[plan.report.skipped.size] = "debris:" + saved[i];
    return out;
}

new_report()
{
    report = spawnstruct();
    report.restored = [];
    report.skipped = [];
    report.unsupported = [];
    return report;
}

report_entry(report, name)
{
    report.restored[report.restored.size] = name;
}

restore_int(state, key)
{
    n = at(state, key);
    if (!isdefined(n) || n.kind != "number") return undefined;
    return int(n.value);
}

restore_text(state, key)
{
    n = at(state, key);
    if (!isdefined(n) || n.kind != "string") return undefined;
    return n.value;
}

restore_decimal(state, key)
{
    n = at(state, key);
    if (!isdefined(n) || n.kind != "number") return undefined;
    return float(n.value);
}

restore_vector(state, key)
{
    n = at(state, key);
    if (!isdefined(n) || n.kind != "array" || n.items.size != 3) return undefined;
    for (i = 0; i < 3; i++)
        if (n.items[i].kind != "number") return undefined;
    return (float(n.items[0].value), float(n.items[1].value), float(n.items[2].value));
}

restore_strings(state, key)
{
    n = at(state, key);
    out = [];
    if (!isdefined(n) || n.kind != "array") return out;
    for (i = 0; i < n.items.size; i++)
    {
        if (n.items[i].kind != "string" || !n.items[i].value.size) return undefined;
        out[out.size] = n.items[i].value;
    }
    return out;
}

// Exactly two ordered slots; null means empty.
weapons_from_state(state)
{
    n = at(state, "weapons");
    if (!isdefined(n) || n.kind != "array" || n.items.size != 2) return undefined;
    out = [];
    out[0] = undefined;
    out[1] = undefined;
    for (i = 0; i < 2; i++)
    {
        w = n.items[i];
        if (w.kind == "null") continue;
        if (w.kind != "object") return undefined;
        id = at(w, "id");
        clip = at(w, "clip");
        reserve = at(w, "reserve");
        if (!isdefined(id) || id.kind != "string" || !id.value.size) return undefined;
        if (!isdefined(clip) || clip.kind != "number") return undefined;
        if (!isdefined(reserve) || reserve.kind != "number") return undefined;
        record = spawnstruct();
        record.id = id.value;
        record.clip = int(clip.value);
        record.reserve = int(reserve.value);
        out[i] = record;
    }
    return out;
}

restore_fail(message)
{
    level.sq_error = message;
    return undefined;
}
