// Replay a saved run at the start of its round.
//
// SPEC v1 §4.2: a T6 match cannot be rebuilt from an engine snapshot, so the
// restore re-applies the consequences of the saved run in an order that is legal
// at this point of the session: scoreboard, loadout, position, then the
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
    apply_restore(plan, player, adapter);
    return apply_irreversible(plan, player, adapter);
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
    plan.solo_lives = restore_int(state, "solo_lives");
    plan.solo_lives_given = restore_int(state, "solo_lives_given");
    plan.solo_free = at(state, "solo_free_quickrevive");
    if (!isdefined(plan.solo_lives) || !isdefined(plan.solo_lives_given))
        return restore_fail("restore: Quick Revive history unavailable (v1/v2 or missing solo counters); start a fresh run");
    if (!scripts\zm\_savequit_codec::natural(at(state, "solo_lives")) || !scripts\zm\_savequit_codec::natural(at(state, "solo_lives_given")) || !scripts\zm\_savequit_codec::valid("optional_natural", plan.solo_free))
        return restore_fail("restore: invalid Quick Revive history");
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

    // The core only carries the envelope. Only the map provider interprets it.
    plan.power = at(state, "power");
    if (!scripts\zm\_savequit_codec::valid("map_state", plan.power)) return restore_fail("restore: bad power");
    plan.has_power = plan.power.keys.size > 0;
    plan.replay_power = plan.has_power && isdefined(adapter) && isdefined(adapter.restore_power);
    if (plan.has_power && !plan.replay_power)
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

    restore_position(plan, player, report);
    level.zombie_move_speed = plan.spawn_speed;
    if (!isdefined(level.zombie_vars)) level.zombie_vars = spawnstruct();
    level.zombie_vars["zombie_spawn_delay"] = plan.spawn_delay;
    return report;
}

apply_irreversible(plan, player, adapter)
{
    report = plan.report;
    // 4. Open what was open. Debris opening charges the player, hence the top-up.
    player.score = plan.points + debris_cost(plan);
    restore_doors(plan, player);
    report_entry(report, "doors");
    restore_debris(plan, player);
    report_entry(report, "debris");

    // 5. Map progression, only where an adapter replays the map's own sequence.
    if (isdefined(adapter))
    {
        if (plan.replay_power) [[adapter.restore_power]](player, plan.power);
        if (plan.has_craftables) [[adapter.restore_craftables]](player, plan.craftables);
        if (plan.replay_power) report_entry(report, "power");
        if (plan.has_craftables) report_entry(report, "craftables");
    }

    // Power replay may call stock reenable_quickrevive; saved counters win.
    restore_solo_counters(plan, player);
    restore_score(plan, player);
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
    // three saved primary slots. The saved melee wins (Bowie knife, taser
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
    for (i = 0; i < 3; i++)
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
    current = player getperks();
    granted_quickrevive = 0;
    // Seed the stock grant so its quota branch observes the saved threshold.
    // Do not seed a free grant: give_perk consumes it; reinstate it below.
    level.solo_game_free_player_quickrevive = undefined;
    level.solo_lives_given = plan.solo_lives_given;
    for (i = 0; i < plan.perks.size; i++)
    {
        if (scripts\zm\_savequit_ids::string_in(current, plan.perks[i])) continue;
        if (plan.perks[i] == "specialty_quickrevive")
        {
            granted_quickrevive = 1;
            if (plan.solo_lives_given > 0) level.solo_lives_given = plan.solo_lives_given - 1;
            else level.solo_game_free_player_quickrevive = 1;
        }
        player maps\mp\zombies\_zm_perks::give_perk(plan.perks[i], 0);
    }
    restore_solo_counters(plan, player);
    // give_perk already starts the stock trigger thread when it grants QR.
    // Without a grant (including no held QR), replay the same stock path.
    if (plan.solo_lives_given >= 3 && !granted_quickrevive)
    {
        common_scripts\utility::flag_set("solo_revive");
        player thread maps\mp\zombies\_zm_perks::solo_revive_buy_trigger_move("specialty_quickrevive");
    }
}

restore_solo_counters(plan, player)
{
    player.lives = plan.solo_lives;
    level.solo_lives_given = plan.solo_lives_given;
    level.solo_game_free_player_quickrevive = undefined;
    if (plan.solo_free.kind != "null") level.solo_game_free_player_quickrevive = int(plan.solo_free.value);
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

// Replay the open side of the stock sequence without toggling an open door.
restore_doors(plan, player)
{
    for (i = 0; i < plan.doors.size; i++)
    {
        ent = plan.doors[i];
        id = scripts\zm\_savequit_ids::entity_id(ent);
        triggers = getentarray(ent.target, "target");
        if (!isdefined(triggers) || !triggers.size)
        {
            plan.report.skipped[plan.report.skipped.size] = "door-trigger-missing:" + id;
            continue;
        }
        for (j = 0; j < triggers.size; j++) triggers[j] common_scripts\utility::trigger_off();
        for (j = 0; j < triggers.size; j++)
        {
            trig = triggers[j];
            trig.has_been_opened = 1;
            trig._door_open = 1;
            trig notify("door_opened");
        }
        for (j = 0; j < triggers.size; j++)
        {
            trig = triggers[j];
            if (!isdefined(trig.script_flag)) continue;
            flags = strtok(trig.script_flag, ",");
            for (k = 0; k < flags.size; k++)
            {
                common_scripts\utility::flag_set(flags[k]);
            }
        }
        for (j = 0; j < ent.doors.size; j++) activate_door_model(ent.doors[j]);
        if (!isdefined(ent._door_open) || ent._door_open != 1 || !isdefined(ent.has_been_opened) || ent.has_been_opened != 1)
            plan.report.skipped[plan.report.skipped.size] = "door-readback:" + id;
        else plan.report.restored[plan.report.restored.size] = "door:" + id;
    }
}

door_model_supported(model)
{
    if (!isdefined(model) || !isdefined(model.classname)) return 0;
    if (model.classname != "script_model" && model.classname != "script_brushmodel") return 0;
    if (isdefined(model.script_noteworthy) && model.script_noteworthy == "clip") return 1;
    if (!isdefined(model.script_string)) return 0;
    if (model.script_string == "clip") return 1;
    if (model.script_string == "rotate") return isdefined(model.script_angles);
    if (model.script_string == "move" || model.script_string == "slide_apart")
        return isdefined(model.script_vector) && isdefined(model.origin);
    return 0;
}

activate_door_model(model)
{
    model.door_moving = 1;
    model notsolid();
    if (model.classname == "script_brushmodel") model connectpaths();
    if (isdefined(model.script_noteworthy) && model.script_noteworthy == "clip") return;
    if (model.script_string == "clip") return;
    time = 1;
    if (isdefined(model.script_transition_time)) time = model.script_transition_time;
    if (model.script_string == "rotate") model rotateto(model.script_angles, time, 0, 0);
    else if (time >= 0.5) model moveto(door_destination(model.origin, model.script_vector), time, time * 0.25, time * 0.25);
    else model moveto(door_destination(model.origin, model.script_vector), time);
}

door_destination(origin, vector)
{
    return (origin[0] + vector[0], origin[1] + vector[1], origin[2] + vector[2]);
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

// Doors are saved per trigger but replayed once per target group. The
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
                plan.report.restored[plan.report.restored.size] = "door-already-open:" + id;
                continue;
            }
            if (!isdefined(ent.target) || !isdefined(ent.doors) || !ent.doors.size)
            {
                plan.report.skipped[plan.report.skipped.size] = "door-model-missing:" + id;
                continue;
            }
            supported = 1;
            for (j = 0; j < ent.doors.size; j++)
            {
                model = ent.doors[j];
                if (!door_model_supported(model))
                {
                    kind = "missing";
                    if (isdefined(model) && isdefined(model.script_string)) kind = model.script_string;
                    plan.report.skipped[plan.report.skipped.size] = "door-model-unsupported:" + id + ":" + kind;
                    supported = 0;
                }
            }
            if (!supported) continue;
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
    if (!isdefined(n) || n.kind != "array" || n.items.size != 3) return undefined;
    out = [];
    out[0] = undefined;
    out[1] = undefined;
    out[2] = undefined;
    for (i = 0; i < 3; i++)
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
