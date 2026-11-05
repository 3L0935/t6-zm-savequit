// Offline player-only foundation. TODO: connect to the static registry once it
// exists, after the safety predicates in research/die-rise-adapter-design.md
// are proven. The production map_start gate intentionally refuses Die Rise.
#include scripts\zm\_savequit_players;

register()
{
    if (getdvar("mapname") != "zm_highrise") return 0;
    rt = scripts\zm\_savequit_integration::install();
    if (isdefined(rt.highrise_registered)) return 1;
    a = spawnstruct();
    a.map = "zm_highrise";
    a.validate = scripts\zm\_savequit_highrise::validate;
    a.capture = scripts\zm\_savequit_highrise::capture;
    a.restore = scripts\zm\_savequit_highrise::restore;
    scripts\zm\_savequit_adapters::register_adapter(a);
    scripts\zm\_savequit_core::snapshot_debris();
    rt.highrise_registered = 1;
    return 1;
}

// Read-only. A refusal sets level.sq_error with a Die Rise-named reason and
// leaves the player, the level and every entity untouched.
validate(state)
{
    if (!isdefined(scripts\zm\_savequit_codec::validate(state))) return 0;
    map = scripts\zm\_savequit_json::at(state, "map");
    if (!isdefined(map) || map.kind != "string" || map.value != "zm_highrise")
        return scripts\zm\_savequit_diag::fail("die-rise: wrong map");
    if (progression(state))
        return scripts\zm\_savequit_diag::fail("die-rise: map progression is not restorable in this version");
    plan = player_plan(state, sq_solo_player());
    if (!isdefined(plan)) return scripts\zm\_savequit_diag::fail("die-rise: " + level.sq_error);
    for (i = 0; i < plan.perks.size; i++)
    {
        perk = plan.perks[i];
        if (!isdefined(scripts\zm\_savequit_provider::perk_entry(perk)) || !scripts\zm\_savequit_ids::string_in(highrise_perks(), perk))
            return scripts\zm\_savequit_diag::fail("die-rise: unsupported player perk " + perk);
    }
    for (i = 0; i < plan.weapons.size; i++)
    {
        weapon = plan.weapons[i];
        if (!isdefined(weapon)) continue;
        if (!known_weapon(weapon.id))
            return scripts\zm\_savequit_diag::fail("die-rise: unsupported player weapon " + weapon.id);
    }
    // Resolve and validate the effective melee against the live map registry.
    melee = scripts\zm\_savequit_restore::melee_for(plan);
    if (!isdefined(level.zombie_melee_weapon_list) || !isdefined(level.zombie_melee_weapon_list[melee]))
        return scripts\zm\_savequit_diag::fail("die-rise: unsupported player melee " + melee);
    for (i = 0; i < plan.equipment.size; i++)
    {
        id = plan.equipment[i];
        if (!isdefined(level.zombie_equipment_list) || !isdefined(level.zombie_equipment_list[id]))
            return scripts\zm\_savequit_diag::fail("die-rise: unsupported player equipment " + id);
    }
    return 1;
}

// The generic world planner must not interpret this player-only envelope as
// a power replay request. Work on an independent tree, never the saved state.
player_plan(state, player)
{
    copy = scripts\zm\_savequit_core::independent_snapshot(state);
    if (!isdefined(copy)) return undefined;
    scripts\zm\_savequit_json::put(copy, "power", scripts\zm\_savequit_json::obj());
    return scripts\zm\_savequit_core::plan(copy, player);
}

// Stock elevator assignments: research/die-rise-adapter-design.md, section 1.
highrise_perks()
{
    out = [];
    out[0] = "specialty_quickrevive";
    out[1] = "specialty_finalstand";
    out[2] = "specialty_fastreload";
    out[3] = "specialty_armorvest";
    out[4] = "specialty_rof";
    out[5] = "specialty_additionalprimaryweapon";
    return out;
}

known_weapon(id)
{
    if (isdefined(level.zombie_weapons) && isdefined(level.zombie_weapons[id])) return 1;
    return isdefined(level.zombie_weapons_upgraded) && isdefined(level.zombie_weapons_upgraded[id]);
}

// Refuse map-owned progression that this profile cannot replay.
progression(state)
{
    if (nonempty(state, "craftables")) return 1;
    power = scripts\zm\_savequit_json::at(state, "power");
    if (!isdefined(power) || power.kind != "object" || power.keys.size != 3) return 1;
    model = scripts\zm\_savequit_json::at(power, "model");
    version = scripts\zm\_savequit_json::at(power, "version");
    data = scripts\zm\_savequit_json::at(power, "data");
    if (!isdefined(model) || model.kind != "string" || model.value != "highrise.player") return 1;
    if (!isdefined(version) || version.kind != "number" || version.value != "1") return 1;
    if (!isdefined(data) || data.kind != "object" || data.keys.size) return 1;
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
    state = scripts\zm\_savequit_core::capture(sq_solo_player());
    if (!isdefined(state)) return undefined;
    power = scripts\zm\_savequit_json::obj();
    scripts\zm\_savequit_json::put(power, "model", scripts\zm\_savequit_json::str("highrise.player"));
    scripts\zm\_savequit_json::put(power, "version", scripts\zm\_savequit_json::num(1));
    scripts\zm\_savequit_json::put(power, "data", scripts\zm\_savequit_json::obj());
    scripts\zm\_savequit_json::put(state, "power", power);
    if (!validate(state)) return undefined;
    // Encode/decode prevents a saved struct from aliasing mutable engine state.
    copy = scripts\zm\_savequit_core::independent_snapshot(state);
    if (phase == "pre_restore")
    {
        rt = scripts\zm\_savequit_integration::install();
        who = sq_solo_player();
        rt.highrise_snapshot = copy;
        rt.highrise_first_round = level.first_round;
        rt.highrise_origin = who.origin;
        rt.highrise_angles = who.angles;
        rt.highrise_speed = level.zombie_move_speed;
        rt.highrise_delay = level.zombie_vars["zombie_spawn_delay"];
    }
    return copy;
}

restore(state)
{
    rt = scripts\zm\_savequit_integration::install();
    who = sq_solo_player();
    plan = player_plan(state, who);
    if (!isdefined(plan)) return scripts\zm\_savequit_diag::fail("die-rise: " + level.sq_error);
    // The adapter registry replays this same function with the pre_restore
    // snapshot on a failed apply: put the player back where the gate held him.
    rollback = state == rt.highrise_snapshot;
    if (rollback)
    {
        plan.origin = rt.highrise_origin;
        plan.angles = rt.highrise_angles;
        plan.spawn_speed = rt.highrise_speed;
        plan.spawn_delay = rt.highrise_delay;
    }
    if (!scripts\zm\_savequit_core::apply_player(plan, who, rollback, rt.highrise_first_round, "highrise")) return 0;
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
    add(report, "die-rise-machines");
    add(report, "die-rise-power");
    add(report, "die-rise-buildables");
    add(report, "die-rise-pap");
    add(report, "die-rise-doors");
    add(report, "die-rise-debris");
    add(report, "die-rise-quest-state");
    add(report, "die-rise-escape-pod");
    add(report, "die-rise-elevator-phase");
}

add(report, key)
{
    if (!scripts\zm\_savequit_ids::string_in(report.unsupported, key))
        report.unsupported[report.unsupported.size] = key;
}
