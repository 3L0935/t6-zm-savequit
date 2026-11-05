// Nuketown (zm_nuked) adapter — player state only.
//
// This version replays the player and his round: scoreboard, weapons and ammo,
// perks, equipment, position, spawn scalars. The map's own world is left to the
// stock map. In particular the four perk machines (revive, sleight, doubletap,
// juggernaut) and the Pack-a-Punch are delivered by the stock
// `perks_from_the_sky` queue and are NOT restored here: interception is not
// proven on Android (research/nuketown-queue-design.md). A resume therefore
// reports `nuketown-machines` in the restore warnings instead of pretending.
//
// Doors and debris are captured faithfully but not replayed by this version
// either; they are named in the warnings too (`nuketown-doors`,
// `nuketown-debris`) rather than dropped silently. Debris capture relies on the
// flags the stock custom_debris_function sets at purchase: it keeps the trigger
// in place, so the generic deletion diff alone would miss it
// (_savequit_capture::snapshot_debris records the flags). Buildable progression,
// the power envelope, deployed equipment, craftables and quest state are refused
// before mutation when a save carries them: the generic planner would otherwise
// report a replay this adapter never performs.
//
// Everything else is the shared core: _savequit_capture builds the state,
// _savequit_restore plans, replays and reads it back, _savequit_adapters owns
// the transaction and the rollback. This file owns the map policy: plan_world
// declares what stays with the stock map before any mutation, and restore only
// replays the player. Nothing here may mutate before validate().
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
    a.capture_power = scripts\zm\_savequit_nuketown::capture_power;
    a.plan_world = scripts\zm\_savequit_nuketown::plan_world;
    scripts\zm\_savequit_adapters::register_adapter(a);
    // Opened debris is recovered from this init snapshot, exactly as on
    // TranZit. Nuketown's custom debris function leaves its trigger in place,
    // so the snapshot also carries each trigger's script_flag.
    scripts\zm\_savequit_core::snapshot_debris();
    rt.nuketown_registered = 1;
    return 1;
}

// Nuketown-owned world planning. This profile replays the player and the round
// only; the map's own machinery stays with the stock map. Every named omission
// is declared HERE, before the first mutation, so the pre-apply warning and the
// final report cannot disagree (research/generic-core-design.md §4).
plan_world(plan, state, player, adapter)
{
    plan.survival = 0;
    plan.power = scripts\zm\_savequit_json::at(state, "power");
    if (!scripts\zm\_savequit_codec::valid("map_state", plan.power))
        return scripts\zm\_savequit_restore::restore_fail("restore: bad power");
    plan.has_power = plan.power.keys.size > 0;
    plan.replay_power = 0;
    plan.has_craftables = 0;
    // validate() refused any saved progression before this point: no buildable
    // table, carried piece, craftable or deployed item reaches this plan.
    report_world(plan.report, state);
    return plan;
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
    plan = scripts\zm\_savequit_core::plan(state, sq_solo_player());
    if (!isdefined(plan)) return scripts\zm\_savequit_diag::fail("nuketown: " + level.sq_error);
    machines = nuketown_perks();
    for (i = 0; i < plan.perks.size; i++)
    {
        perk = plan.perks[i];
        if (!isdefined(scripts\zm\_savequit_provider::perk_entry(perk))
            || !scripts\zm\_savequit_ids::string_in(machines, perk))
            return scripts\zm\_savequit_diag::fail("nuketown: unsupported player perk " + perk);
    }
    for (i = 0; i < plan.weapons.size; i++)
    {
        weapon = plan.weapons[i];
        if (!isdefined(weapon)) continue;
        if (!known_weapon(weapon.id))
            return scripts\zm\_savequit_diag::fail("nuketown: unsupported player weapon " + weapon.id);
    }
    // `zm_nuked.gsc:840-843` registers knife_zm, bowie_knife_zm and
    // tazer_knuckles_zm through register_melee_weapon_for_level and declares
    // knife_zm as the initial melee (_zm_utility.gsc:3350-3366 keeps the
    // registry keyed by weapon name). The effective melee — saved identity, else
    // the map's declared default — must be in that registry: giveweapon() would
    // otherwise silently accept an id the map never registered after
    // takeallweapons() has already mutated the player.
    melee = scripts\zm\_savequit_restore::melee_for(plan);
    if (!isdefined(level.zombie_melee_weapon_list) || !isdefined(level.zombie_melee_weapon_list[melee]))
        return scripts\zm\_savequit_diag::fail("nuketown: unsupported player melee " + melee);
    for (i = 0; i < plan.equipment.size; i++)
    {
        id = plan.equipment[i];
        if (!isdefined(level.zombie_equipment_list) || !isdefined(level.zombie_equipment_list[id]))
            return scripts\zm\_savequit_diag::fail("nuketown: unsupported player equipment " + id);
    }
    return 1;
}

// The four perk machines this map ships
// (artifacts/map-compatibility/source/zm_nuked_patch/maps/mp/zm_nuked_perks.gsc:21-41):
// vending_revive, vending_sleight, vending_doubletap2 and vending_jugg. The
// fifth `level.nuked_perks` entry is the Pack-a-Punch, not a player perk. There
// is no Who's Who, Stamin-Up, Mule Kick, Deadshot, Tombstone or Electric Cherry
// machine on Nuketown, so a save carrying one of those perks is refused instead
// of granted an effect this map cannot provide. The provider's `zones` column is
// HUD material availability, not this map's machine list, and is not a valid
// gate here.
nuketown_perks()
{
    out = [];
    out[0] = "specialty_quickrevive";
    out[1] = "specialty_fastreload";
    out[2] = "specialty_rof";
    out[3] = "specialty_armorvest";
    return out;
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
    state = scripts\zm\_savequit_core::capture(sq_solo_player());
    if (!isdefined(state)) return undefined;
    if (!validate(state)) return undefined;
    // Encode/decode prevents a saved struct from aliasing mutable engine state.
    copy = scripts\zm\_savequit_core::independent_snapshot(state);
    if (phase == "pre_restore")
    {
        rt = scripts\zm\_savequit_integration::install();
        who = sq_solo_player();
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
    who = sq_solo_player();
    plan = scripts\zm\_savequit_core::plan(state, who);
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
    if (!scripts\zm\_savequit_core::apply_player(plan, who, rollback, rt.nuketown_first_round, "nuketown")) return 0;
    if (rollback) return 1;
    // The map-owned omissions were declared by plan_world, before mutation; the
    // report is published here once the player replay verified.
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

// Player-only profile deliberately owns an empty power envelope.
capture_power()
{
    return scripts\zm\_savequit_json::obj();
}
