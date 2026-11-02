// Deployed equipment: capture through the live stock registry, replay through
// the stock placement composition.
//
// Capture never serializes an entity reference. A record keeps the stock
// equipment name, the saved owner identity and the observed world transform;
// live entities are only used to read those fields.
//
// Replay is the stock composition `_zm_equipment::equipment_drop_to_planted`
// (PC stock `_zm_equipment.gsc:628-658`): it invokes the registered place
// function, sets owner/original_owner/name, calls the map's equipment_planted
// callback, notifies equipment_placed and tracks the buildable. The player's
// turbine watcher reacts to that notification by assigning buildableturbine and
// starting deployment. Nothing here writes those fields itself.
//
// The stock composition only moves `current_equipment` to `deployed_equipment`
// when the player already holds that exact equipment (`:638-639`); otherwise it
// skips `equipment_to_deployed` (`:769-786`) and the model exists without
// `has_player_equipment` being true (`C/_zm_utility.gsc:3429-3445`). A fresh
// world therefore enters through the stock give path `equipment_give`
// (`:247-277`) first, which establishes `current_equipment`; the drop then
// transitions it. Another carried equipment is never taken to make room.
//
// The entry has no transform argument and no return value, so the caller stages
// the player's transform and resolves the new entity through the stock slot.
// That staging and completion handshake is unverified in game; see
// research/buildables-deployed-replay.md and research/buildables.md.
#include scripts\zm\_savequit_json;

// null is reserved for a legacy save; capture always emits {"items":[...]}.
snapshot(player)
{
    if (!isdefined(player) || !isdefined(player.characterindex)) return fail("deployed: missing player identity");
    owner = "" + int(player.characterindex);
    if (!scripts\zm\_savequit_codec::text(str(owner))) return fail("deployed: invalid owner");
    names = names_of(player);
    if (!isdefined(names)) return undefined;
    items = arr();
    for (i = 0; i < names.size; i++)
    {
        model = locate(player, names[i]);
        if (!isdefined(model)) return undefined;
        row = record(names[i], model, owner);
        if (!isdefined(row)) return undefined;
        push(items, row);
    }
    out = obj();
    put(out, "items", items);
    if (!scripts\zm\_savequit_deployed_format::valid(out)) return fail("deployed: invalid snapshot");
    return out;
}

// Only equipment with a stock placement function is "placed in the world";
// a deployed entry without one belongs to the drop path and is out of scope.
names_of(player)
{
    out = [];
    if (isdefined(player.deployed_equipment))
    {
        for (i = 0; i < player.deployed_equipment.size; i++)
        {
            name = player.deployed_equipment[i];
            if (!isdefined(name) || !name.size) return fail("deployed: invalid equipment name");
            if (!registered(name)) continue;
            if (!listed(out, name)) out[out.size] = name;
        }
    }
    // The watcher owns this slot even if the deployed list was never appended.
    if (isdefined(player.buildableturbine))
    {
        if (!isdefined(level.turbine_name) || !level.turbine_name.size) return fail("deployed: turbine identity unavailable");
        if (!registered(level.turbine_name)) return fail("deployed: turbine placement unavailable");
        if (!listed(out, level.turbine_name)) out[out.size] = level.turbine_name;
    }
    return out;
}

registered(name)
{
    return isdefined(level.zombie_equipment) && isdefined(level.zombie_equipment[name])
        && isdefined(level.zombie_equipment[name].place_fn);
}

listed(list, value)
{
    for (i = 0; i < list.size; i++) if (list[i] == value) return 1;
    return 0;
}

// Exactly one owned live model. Two candidates would make the stock watcher
// delete one and keep the other, so capture refuses instead of choosing.
locate(player, name)
{
    candidates = [];
    if (isdefined(level.turbine_name) && name == level.turbine_name && isdefined(player.buildableturbine))
        candidates[candidates.size] = player.buildableturbine;
    if (isdefined(level.destructible_equipment))
    {
        for (i = 0; i < level.destructible_equipment.size; i++)
        {
            item = level.destructible_equipment[i];
            if (!isdefined(item) || !isdefined(item.equipname) || item.equipname != name) continue;
            owned = (isdefined(item.owner) && item.owner == player) || (isdefined(item.original_owner) && item.original_owner == player);
            if (!owned) continue;
            if (!listed(candidates, item)) candidates[candidates.size] = item;
        }
    }
    if (!candidates.size) return fail("deployed: model not found for " + name);
    if (candidates.size > 1) return fail("deployed: ambiguous model for " + name);
    return candidates[0];
}

record(name, model, owner)
{
    origin = model.origin;
    angles = model.angles;
    position = scripts\zm\_savequit_capture::vector_node(origin);
    if (!isdefined(position)) return undefined;
    facing = scripts\zm\_savequit_capture::vector_node(angles);
    if (!isdefined(facing)) return undefined;
    // Bus attachment needs transform reconstruction that this restore does not
    // have; it is recorded so replay can refuse it explicitly.
    parent = "world";
    if (isdefined(model.move_parent) || (isdefined(model.isonbus) && model.isonbus)
        || (isdefined(model.equipment_can_move) && model.equipment_can_move)) parent = "bus";
    zone = "";
    if (isdefined(level.zones) && getarraykeys(level.zones).size)
    {
        zone_name = maps\mp\zombies\_zm_zonemgr::get_zone_from_position(origin, 1);
        if (isdefined(zone_name) && zone_name.size) zone = zone_name;
    }
    row = obj();
    put(row, "equipment", str(name));
    put(row, "owner", str(owner));
    put(row, "zone", str(zone));
    put(row, "origin", position);
    put(row, "angles", facing);
    put(row, "parent", str(parent));
    return row;
}

// Everything is resolved before the first player mutation. An unknown
// equipment is named and skipped; only a changed prerequisite at execution is
// terminal.
prepare(plan, payload, player)
{
    plan.deployed = [];
    if (!scripts\zm\_savequit_codec::valid("optional_deployed", payload)) return fail("restore: invalid deployed equipment");
    // Null only comes from a pre-v5 registry: its deployed row is unknown, never
    // an observed empty world. The store refuses those saves before this point;
    // a direct caller gets the same refusal instead of a partial restore.
    if (payload.kind == "null") return fail("restore: pre-v5 save has no deployed-equipment record; start a fresh run");
    // Quest branches are not re-entered. A map that exposes quest progress gets
    // one explicit warning; the deployed object itself is still replayed.
    if (isdefined(level.sq_progress)) note(plan, "buildable-table:quest-unsupported", "deployed");
    if (isdefined(player.buildableturbine)) note(plan, "buildable-table:deployed-unsupported", "turbine");
    items = at(payload, "items");
    for (i = 0; i < items.items.size; i++)
    {
        row = items.items[i];
        equipment = at(row, "equipment").value;
        if (!isdefined(plan.character) || at(row, "owner").value != plan.character)
        { note(plan, "buildable-table:deployed-unsupported", equipment); continue; }
        if (!registered(equipment) || at(row, "parent").value != "world")
        { note(plan, "buildable-table:deployed-unsupported", equipment); continue; }
        if (isdefined(player.buildableturbine) && isdefined(level.turbine_name) && equipment == level.turbine_name)
            continue;
        // A carried equipment other than this one would be taken by the stock
        // give path. Refusing keeps it: the stock route cannot preserve both.
        if (isdefined(player.current_equipment) && player.current_equipment != equipment)
        { note(plan, "buildable-table:deployed-unsupported", equipment); continue; }
        // The stock give path returns early when has_player_equipment is already
        // true, so a deployed-list entry without a model cannot be re-staged.
        if (deployed_listed(player, equipment) || existing(player, equipment))
        { note(plan, "buildable-table:deployed-unsupported", equipment); continue; }
        origin = vector_from_tree(at(row, "origin"));
        angles = vector_from_tree(at(row, "angles"));
        if (!isdefined(origin) || !isdefined(angles)) return fail("restore: invalid deployed transform");
        zone = at(row, "zone").value;
        if (zone.size && !zone_matches(origin, zone))
        { note(plan, "buildable-table:deployed-unsupported", equipment); continue; }
        entry = spawnstruct();
        entry.equipment = equipment;
        entry.origin = origin;
        entry.angles = angles;
        entry.zone = zone;
        plan.deployed[plan.deployed.size] = entry;
    }
    return 1;
}

apply(plan, player)
{
    for (i = 0; i < plan.deployed.size; i++)
    {
        entry = plan.deployed[i];
        if (!registered(entry.equipment) || existing(player, entry.equipment)) return failed();
        if (entry.zone.size && !zone_matches(entry.origin, entry.zone)) return failed();
        // Re-check the stock state at execution: a prerequisite that changed
        // since prepare is terminal, never a half-applied record.
        held = isdefined(player.current_equipment);
        if (held && player.current_equipment != entry.equipment) return failed();
        if (!held && deployed_listed(player, entry.equipment)) return failed();
        saved_origin = player.origin;
        saved_angles = player.angles;
        // The stock entry places at the player transform; stage the observed
        // one, then restore the player's saved position in all paths.
        player setorigin(entry.origin);
        player setplayerangles(entry.angles);
        here = player.origin;
        if (!isdefined(here) || distancesquared(here, entry.origin) > 4)
        {
            player setorigin(saved_origin);
            player setplayerangles(saved_angles);
            return failed();
        }
        // Fresh world: stock give sets current_equipment, then the stock drop
        // transitions it to deployed. Skipping the give would leave the model
        // in the world while has_player_equipment stays false.
        if (!held)
        {
            player maps\mp\zombies\_zm_equipment::equipment_give(entry.equipment);
            if (!isdefined(player.current_equipment) || player.current_equipment != entry.equipment)
            {
                player setorigin(saved_origin);
                player setplayerangles(saved_angles);
                return failed();
            }
        }
        player maps\mp\zombies\_zm_equipment::equipment_drop_to_planted(entry.equipment, player);
        player setorigin(saved_origin);
        player setplayerangles(saved_angles);
        // The stock watcher is woken by the notification and resumes on a later
        // frame; give it a bounded window before reading its slot. The player is
        // already back at the saved position. A watcher that never appears is
        // reported below instead of being silently accepted.
        if (isdefined(level.turbine_name) && entry.equipment == level.turbine_name
            && !isdefined(player.buildableturbine))
        {
            tries = 0;
            while (!isdefined(player.buildableturbine) && tries < 10)
            {
                wait 0.05;
                tries++;
            }
        }
        if (!deployed_ok(player, entry)) return failed();
        if (isdefined(level.turbine_name) && entry.equipment == level.turbine_name
            && !isdefined(player.buildableturbine))
            note(plan, "buildable-table:deployed-watcher", entry.equipment);
        plan.report.restored[plan.report.restored.size] = "deployed:" + entry.equipment;
    }
    return 1;
}

// The stock entry returns nothing: resolve the new entity through the live
// destructible-equipment registry, and through the watcher slot when it has
// resumed. The state assertion is the stock `has_player_equipment`, not a raw
// field read.
deployed_ok(player, entry)
{
    if (player maps\mp\zombies\_zm_utility::has_player_equipment(entry.equipment) != 1) return 0;
    count = 0;
    if (isdefined(level.destructible_equipment))
        for (i = 0; i < level.destructible_equipment.size; i++)
        {
            item = level.destructible_equipment[i];
            if (!isdefined(item) || !isdefined(item.equipname) || item.equipname != entry.equipment) continue;
            if (!owned(item, player)) continue;
            if (!isdefined(item.origin) || distancesquared(item.origin, entry.origin) > 4) continue;
            count++;
        }
    if (count != 1) return 0;
    // The turbine watcher is the only proof the game powers the object; when it
    // has already resumed, its slot must point at the model we just placed.
    if (isdefined(level.turbine_name) && entry.equipment == level.turbine_name
        && isdefined(player.buildableturbine))
    {
        weapon = player.buildableturbine;
        if (!isdefined(weapon.equipname) || weapon.equipname != entry.equipment) return 0;
        if (!isdefined(weapon.origin) || distancesquared(weapon.origin, entry.origin) > 4) return 0;
    }
    return 1;
}

deployed_listed(player, equipment)
{
    if (!isdefined(player.deployed_equipment)) return 0;
    for (i = 0; i < player.deployed_equipment.size; i++)
        if (player.deployed_equipment[i] == equipment) return 1;
    return 0;
}

existing(player, equipment)
{
    if (isdefined(player.buildableturbine) && isdefined(level.turbine_name) && equipment == level.turbine_name) return 1;
    if (!isdefined(level.destructible_equipment)) return 0;
    for (i = 0; i < level.destructible_equipment.size; i++)
    {
        item = level.destructible_equipment[i];
        if (!isdefined(item) || !isdefined(item.equipname) || item.equipname != equipment) continue;
        if (owned(item, player)) return 1;
    }
    return 0;
}

owned(item, player)
{
    return (isdefined(item.owner) && item.owner == player) || (isdefined(item.original_owner) && item.original_owner == player);
}

zone_matches(origin, zone)
{
    // get_zone_from_position reads level.zones without a guard; a gate reached
    // before zone initialization must not crash the server.
    if (!isdefined(level.zones) || !getarraykeys(level.zones).size) return 0;
    live = maps\mp\zombies\_zm_zonemgr::get_zone_from_position(origin, 1);
    return isdefined(live) && live == zone;
}

vector_from_tree(n)
{
    if (!isdefined(n) || n.kind != "array" || n.items.size != 3) return undefined;
    return (float(n.items[0].value), float(n.items[1].value), float(n.items[2].value));
}

note(plan, key, context)
{
    scripts\zm\_savequit_buildables_report::note(plan.report, key, context);
}

failed()
{
    return scripts\zm\_savequit_buildables_replay::failed();
}
