// TranZit lifecycle bridge. No new serialized fields; snapshots own their trees.
// World effects are never rolled back: the seam exits with its gate held.
register()
{
    if (getdvar("mapname") != "zm_transit") return 0;
    rt = scripts\zm\_savequit_integration::install();
    if (isdefined(rt.transit_registered)) return 1;
    a = spawnstruct();
    a.map = "zm_transit";
    a.validate = scripts\zm\_savequit_transit::validate;
    a.capture = scripts\zm\_savequit_transit::capture;
    a.restore = scripts\zm\_savequit_transit::restore;
    scripts\zm\_savequit_adapters::register_adapter(a);
    scripts\zm\_savequit_capture::snapshot_debris();
    rt.transit_registered = 1;
    return 1;
}

player()
{
    players = getplayers();
    if (!isdefined(players) || players.size != 1) return undefined;
    return players[0];
}

validate(state)
{
    if (!isdefined(scripts\zm\_savequit_codec::validate(state))) return 0;
    map = scripts\zm\_savequit_json::at(state, "map");
    if (map.value != "zm_transit") return 0;
    plan = scripts\zm\_savequit_restore::plan_restore(state, player(), undefined);
    if (!isdefined(plan)) return 0;
    // Power/craftables have no proven stock replay yet. Refuse before mutation,
    // including unknown craftable ids; never publish a partially restored run.
    power = scripts\zm\_savequit_json::at(state, "power");
    craftables = scripts\zm\_savequit_json::at(state, "craftables");
    if (power.keys.size || craftables.keys.size)
        return scripts\zm\_savequit_diag::fail("transit: power/craftables unsupported");
    if (plan.report.skipped.size)
        return scripts\zm\_savequit_diag::fail("transit: unresolved world identity");
    scripts\zm\_savequit_diag::note("transit: validated");
    return 1;
}

capture(phase)
{
    state = scripts\zm\_savequit_capture::capture_state(player());
    if (!isdefined(state)) return undefined;
    // Encode/decode prevents a saved struct from aliasing mutable engine state.
    copy = scripts\zm\_savequit_json::parse(scripts\zm\_savequit_json::encode(state));
    if (phase == "pre_restore")
    {
        rt = scripts\zm\_savequit_integration::install();
        rt.transit_snapshot = copy;
        rt.transit_first_round = level.first_round;
        rt.transit_origin = player().origin;
        rt.transit_angles = player().angles;
        rt.transit_speed = level.zombie_move_speed;
        rt.transit_delay = level.zombie_vars["zombie_spawn_delay"];
        scripts\zm\_savequit_diag::note("transit: pre_restore captured");
    }
    return copy;
}

restore(state)
{
    rt = scripts\zm\_savequit_integration::install();
    who = player();
    plan = scripts\zm\_savequit_restore::plan_restore(state, who, undefined);
    if (!isdefined(plan)) return 0;
    rollback = state == rt.transit_snapshot;
    if (rollback)
    {
        plan.origin = rt.transit_origin;
        plan.angles = rt.transit_angles;
        plan.spawn_speed = rt.transit_speed;
        plan.spawn_delay = rt.transit_delay;
    }
    scripts\zm\_savequit_diag::note("transit: reversible apply");
    sync_perks(plan, who);
    scripts\zm\_savequit_restore::apply_restore(plan, who, undefined);
    if (rollback) level.first_round = rt.transit_first_round;
    if (!verify(plan, who)) return 0;
    scripts\zm\_savequit_diag::note("transit: reversible verified");
    if (rollback) return 1;

    // Set BEFORE the first door/debris mutation, including paths that time out.
    rt.restore_irreversible = 1;
    scripts\zm\_savequit_diag::note("transit: irreversible entered");
    scripts\zm\_savequit_restore::apply_irreversible(plan, who, undefined);
    if (plan.report.skipped.size)
        return scripts\zm\_savequit_diag::fail("transit: world replay incomplete");
    for (i = 0; i < plan.doors.size; i++)
        if (!isdefined(plan.doors[i]._door_open) || !plan.doors[i]._door_open)
            return scripts\zm\_savequit_diag::fail("transit: door readback failed");
    if (!verify(plan, who)) return 0;
    level.sq_restore_report = plan.report;
    scripts\zm\_savequit_diag::note("transit: world verified");
    return 1;
}

// Stock perk_think waits for <perk>_stop, then clears engine/script/HUD state.
// Yield before re-grant; do not unset only the engine bit and leave a live thread.
sync_perks(plan, who)
{
    current = who getperks();
    for (i = 0; i < current.size; i++)
        if (!scripts\zm\_savequit_ids::string_in(plan.perks, current[i]))
            who notify(current[i] + "_stop");
    wait 0.05;
}

verify(plan, who)
{
    if (who.score != plan.points || who.kills != plan.kills || who.downs != plan.downs || who.headshots != plan.headshots)
        return refused("scoreboard");
    if (level.round_number != plan.round || level.zombie_move_speed != plan.spawn_speed || level.zombie_vars["zombie_spawn_delay"] != plan.spawn_delay)
        return refused("round scalars");
    if (distancesquared(who.origin, plan.origin) > 0.01 || distancesquared(who.angles, plan.angles) > 0.01)
        return refused("position");
    if (scripts\zm\_savequit_ids::string_in(plan.report.skipped, "position")) return refused("clamped position");
    current = who getperks();
    if (current.size != plan.perks.size) return refused("perk count");
    for (i = 0; i < plan.perks.size; i++)
        if (!scripts\zm\_savequit_ids::string_in(current, plan.perks[i])) return refused("perk");
    primaries = who getweaponslistprimaries();
    count = 0;
    for (i = 0; i < plan.weapons.size; i++)
    {
        w = plan.weapons[i];
        if (!isdefined(w)) continue;
        count++;
        if (!who hasweapon(w.id)) return refused("weapon");
        if (who getweaponammoclip(w.id) != w.clip || who getweaponammostock(w.id) != w.reserve)
            return refused("ammo");
    }
    if (primaries.size != count) return refused("primary count");
    if (plan.melee.size && !who hasweapon(plan.melee)) return refused("melee");
    slots = scripts\zm\_savequit_capture::weapon_slots(who);
    if (!isdefined(slots)) return refused("slots");
    equipment = scripts\zm\_savequit_capture::equipment_ids(who, slots);
    if (equipment.items.size != plan.equipment.size) return refused("equipment count");
    for (i = 0; i < plan.equipment.size; i++)
        if (!who hasweapon(plan.equipment[i])) return refused("equipment");
    return 1;
}

refused(field)
{
    return scripts\zm\_savequit_diag::fail("transit: readback failed: " + field);
}
