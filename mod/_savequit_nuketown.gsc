// Nuketown (zm_nuked) adapter — player state only.
//
// This version replays the player and his round: scoreboard, weapons and ammo,
// perks, equipment, position, spawn scalars. The map's own world is left to the
// stock map. In particular the five perk machines (revive, sleight, doubletap,
// jugg) and the Pack-a-Punch are delivered by the stock
// `perks_from_the_sky` queue and are NOT restored here: interception is not
// proven on Android (research/nuketown-queue-design.md). A resume therefore
// reports `nuketown-machines` in the restore warnings instead of pretending.
//
// Doors and debris are captured faithfully but not replayed by this version
// either; they are named in the warnings too (`nuketown-doors`,
// `nuketown-debris`) rather than dropped silently. Buildable progression, the
// power envelope, deployed equipment, craftables and quest state are refused
// before mutation when a save carries them: the generic planner would otherwise
// report a replay this adapter never performs.
//
// Everything else is the shared core: _savequit_capture builds the state,
// _savequit_restore plans, replays and reads it back, _savequit_adapters owns
// the transaction and the rollback. Nothing here may mutate before validate().
#include scripts\zm\_savequit_players;

register()
{
    if (getdvar("mapname") != "zm_nuked") return 0;
    rt = scripts\zm\_savequit_integration::install();
    if (isdefined(rt.nuketown_registered)) return 1;
    a = spawnstruct();
    a.map = "zm_nuked";
    a.validate = scripts\zm\_savequit_nuketown::validate;
    a.capture = scripts\zm\_savequit_nuketown::capture;
    a.restore = scripts\zm\_savequit_nuketown::restore;
    scripts\zm\_savequit_adapters::register_adapter(a);
    rt.nuketown_registered = 1;
    return 1;
}

player()
{
    players = sq_players();
    if (!isdefined(players) || players.size != 1) return undefined;
    return players[0];
}

// Read-only. A refusal sets level.sq_error with a Nuketown-named reason and
// leaves the player, the level and every entity untouched.
validate(state)
{
    if (!isdefined(scripts\zm\_savequit_codec::validate(state))) return 0;
    map = scripts\zm\_savequit_json::at(state, "map");
    if (!isdefined(map) || map.kind != "string" || map.value != "zm_nuked")
        return scripts\zm\_savequit_diag::fail("nuketown: wrong map");
    if (progression(state))
        return scripts\zm\_savequit_diag::fail("nuketown: map progression is not restorable in this version");
    plan = scripts\zm\_savequit_restore::plan_restore(state, player(), undefined);
    if (!isdefined(plan)) return scripts\zm\_savequit_diag::fail("nuketown: " + level.sq_error);
    for (i = 0; i < plan.perks.size; i++)
    {
        entry = scripts\zm\_savequit_provider::perk_entry(plan.perks[i]);
        if (!isdefined(entry) || !scripts\zm\_savequit_provider::in_zones(entry.zones, "zm_nuked"))
            return scripts\zm\_savequit_diag::fail("nuketown: unsupported player perk " + plan.perks[i]);
    }
    for (i = 0; i < plan.weapons.size; i++)
    {
        weapon = plan.weapons[i];
        if (!isdefined(weapon)) continue;
        if (!known_weapon(weapon.id))
            return scripts\zm\_savequit_diag::fail("nuketown: unsupported player weapon " + weapon.id);
    }
    for (i = 0; i < plan.equipment.size; i++)
    {
        id = plan.equipment[i];
        if (!isdefined(level.zombie_equipment_list) || !isdefined(level.zombie_equipment_list[id]))
            return scripts\zm\_savequit_diag::fail("nuketown: unsupported player equipment " + id);
    }
    return 1;
}

// Stock `add_zombie_weapon` registers every base id in `level.zombie_weapons`
// and every Pack-a-Punched id in `level.zombie_weapons_upgraded`
// (_zm_weapons.gsc:521-556); Nuketown registers 40 of them, including the
// starting m1911_zm (zm_nuked.gsc:862-903). A saved id the map never registered
// would be granted as a no-op, so it is refused before mutation instead.
known_weapon(id)
{
    if (isdefined(level.zombie_weapons) && isdefined(level.zombie_weapons[id])) return 1;
    return isdefined(level.zombie_weapons_upgraded) && isdefined(level.zombie_weapons_upgraded[id]);
}

// Map-owned progression this version does not replay. A stock Nuketown save
// carries none of it; a save that does is refused instead of half-applied.
progression(state)
{
    if (nonempty(state, "craftables")) return 1;
    if (nonempty(state, "power")) return 1;
    if (nonempty(state, "wonder_quest")) return 1;
    buildables = scripts\zm\_savequit_json::at(state, "buildables");
    if (nonempty(buildables, "tables") || nonempty(buildables, "carried")) return 1;
    deployed = scripts\zm\_savequit_json::at(state, "deployed");
    return nonempty(deployed, "items");
}

nonempty(node, field)
{
    if (!isdefined(node) || node.kind != "object") return 0;
    value = scripts\zm\_savequit_json::at(node, field);
    if (!isdefined(value)) return 0;
    if (value.kind == "array") return value.items.size > 0;
    if (value.kind == "object") return value.keys.size > 0;
    return 0;
}

capture(phase)
{
    state = scripts\zm\_savequit_capture::capture_state(player());
    if (!isdefined(state)) return undefined;
    if (!validate(state)) return undefined;
    // Encode/decode prevents a saved struct from aliasing mutable engine state.
    copy = scripts\zm\_savequit_json::parse(scripts\zm\_savequit_json::encode(state));
    if (phase == "pre_restore")
    {
        rt = scripts\zm\_savequit_integration::install();
        who = player();
        rt.nuketown_snapshot = copy;
        rt.nuketown_first_round = level.first_round;
        rt.nuketown_origin = who.origin;
        rt.nuketown_angles = who.angles;
        rt.nuketown_speed = level.zombie_move_speed;
        rt.nuketown_delay = level.zombie_vars["zombie_spawn_delay"];
    }
    return copy;
}

restore(state)
{
    rt = scripts\zm\_savequit_integration::install();
    who = player();
    plan = scripts\zm\_savequit_restore::plan_restore(state, who, undefined);
    if (!isdefined(plan)) return scripts\zm\_savequit_diag::fail("nuketown: " + level.sq_error);
    // The adapter registry replays this same function with the pre_restore
    // snapshot on a failed apply: put the player back where the gate held him.
    rollback = state == rt.nuketown_snapshot;
    if (rollback)
    {
        plan.origin = rt.nuketown_origin;
        plan.angles = rt.nuketown_angles;
        plan.spawn_speed = rt.nuketown_speed;
        plan.spawn_delay = rt.nuketown_delay;
    }
    // A third Quick Revive grant wakes stock effects the engine cannot undo.
    if (plan.solo_lives_given >= 3) rt.restore_irreversible = 1;
    scripts\zm\_savequit_restore::sync_perks(plan, who);
    scripts\zm\_savequit_restore::apply_restore(plan, who, undefined);
    if (rollback) level.first_round = rt.nuketown_first_round;
    if (!scripts\zm\_savequit_restore::verify_player(plan, who, "nuketown")) return 0;
    if (rollback) return 1;
    report_world(plan.report, state);
    level.sq_restore_report = plan.report;
    scripts\zm\_savequit_buildables_report::warning(plan.report);
    return 1;
}

// Name every map-owned element this version leaves to the stock map. The keys
// are outside the closed `buildable-table:*` vocabulary; the panel renderer
// gives each one its own sentence.
report_world(report, state)
{
    add(report, "nuketown-machines");
    if (nonempty(state, "doors")) add(report, "nuketown-doors");
    if (nonempty(state, "debris")) add(report, "nuketown-debris");
}

add(report, key)
{
    if (!scripts\zm\_savequit_ids::string_in(report.unsupported, key))
        report.unsupported[report.unsupported.size] = key;
}
