// Nuketown (zm_nuked) adapter — player state plus the perk machines.
//
// This version replays the player and his round: scoreboard, weapons and ammo,
// perks, equipment, position, spawn scalars. Step 2 adds the map-owned payload
// nuketown.world v1 (_savequit_nuketown_format): which of the five machines
// (revive, sleight, doubletap, juggernaut, Pack-a-Punch) had landed and at which
// drawn location. A resume parks the stock `perks_from_the_sky` delivery on its
// own lock, puts the saved locations back when this load's draw allows it, and
// recalls the landed machines to their final pose without replaying the fall
// (_savequit_nuketown_machines); the machines still due then arrive through a
// mod-owned copy of the stock schedule (_savequit_nuketown_schedule). Design and
// evidence: research/nuketown-perk-arrival.md. A player-only save written before
// this payload still resumes, with the named `nuketown-machines` omission.
//
// Doors and debris are captured faithfully but not replayed by this version
// either; they are named in the warnings too (`nuketown-doors`,
// `nuketown-debris`) rather than dropped silently. Debris capture relies on the
// flags the stock custom_debris_function sets at purchase: it keeps the trigger
// in place, so the generic deletion diff alone would miss it
// (_savequit_capture::snapshot_debris records the flags). Buildable progression,
// a foreign power envelope, deployed equipment, craftables and quest state are
// refused before mutation when a save carries them: the generic planner would
// otherwise report a replay this adapter never performs.
//
// Everything else is the shared core: _savequit_capture builds the state,
// _savequit_restore plans, replays and reads it back, _savequit_adapters owns
// the transaction and the rollback. This file owns the map policy. Nothing here
// may mutate before validate().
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
    // The entry loop ticks the machine schedule, the parking release and the
    // arrival probe (_savequit_main::sq_map_tick).
    rt.map_tick = scripts\zm\_savequit_nuketown_schedule::tick;
    // Park the stock delivery now, before the gate and the stock solo revive
    // (blackscreen + 9..19 s, NP:357-365), when a nuketown.world save exists.
    scripts\zm\_savequit_nuketown_machines::park_for_saved();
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
    // nuketown.world rides in the power envelope but is not power: Nuketown's
    // power is forced on by the map (zm_nuked_standard.gsc:19-20).
    plan.has_power = 0;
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
    power = scripts\zm\_savequit_json::at(state, "power");
    if (scripts\zm\_savequit_nuketown_format::is_world(power)
        && !isdefined(scripts\zm\_savequit_nuketown_format::parse(power)))
        return 0;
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
// carries none of it; a save that does is refused instead of half-applied. The
// power envelope is either empty (player-only save) or nuketown.world, which
// validate() parses strictly; any other model is refused here.
progression(state)
{
    if (nonempty(state, "craftables")) return 1;
    power = scripts\zm\_savequit_json::at(state, "power");
    if (!scripts\zm\_savequit_nuketown_format::is_legacy(power) && !scripts\zm\_savequit_nuketown_format::is_world(power)) return 1;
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
    // Checked before the first snapshot read, and nothing below yields: the
    // player, round and machine reads all come from the same frame.
    if (phase != "pre_restore" && scripts\zm\_savequit_nuketown_machines::postpone_if_in_flight()) return undefined;
    state = scripts\zm\_savequit_core::capture(sq_solo_player());
    if (!isdefined(state)) return undefined;
    // The pre_restore snapshot only serves the player rollback (restore()
    // returns after apply_player on it): it keeps the empty envelope and never
    // reads the machines the stock delivery is racing.
    if (phase != "pre_restore")
    {
        world = scripts\zm\_savequit_nuketown_machines::capture_world();
        if (!isdefined(world)) return undefined;
        scripts\zm\_savequit_json::put(state, "power", world);
    }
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
    world = undefined;
    power = scripts\zm\_savequit_json::at(state, "power");
    if (!rollback && scripts\zm\_savequit_nuketown_format::is_world(power))
    {
        world = scripts\zm\_savequit_nuketown_format::parse(power);
        if (!isdefined(world)) return 0;
    }
    if (!scripts\zm\_savequit_core::apply_player(plan, who, rollback, rt.nuketown_first_round, "nuketown")) return 0;
    if (rollback) return 1;
    // Player before machines: the recall deletes blockers and turns triggers
    // on, so it is the irreversible boundary (resume() marks it). Its outcome
    // keys are added here; the legacy omission was declared by plan_world.
    if (isdefined(world) && !scripts\zm\_savequit_nuketown_machines::resume(world, plan.report)) return 0;
    level.sq_restore_report = plan.report;
    scripts\zm\_savequit_buildables_report::warning(plan.report);
    return 1;
}

// Name every map-owned element this version leaves to the stock map. The keys
// are outside the closed `buildable-table:*` vocabulary; the panel renderer
// gives each one its own sentence.
report_world(report, state)
{
    // A nuketown.world save names its machine outcome after the recall
    // (_savequit_nuketown_machines::resume); a player-only save never restores
    // the machines and says so before any mutation.
    if (!scripts\zm\_savequit_nuketown_format::is_world(scripts\zm\_savequit_json::at(state, "power")))
        add(report, "nuketown-machines");
    if (nonempty(state, "doors")) add(report, "nuketown-doors");
    if (nonempty(state, "debris")) add(report, "nuketown-debris");
}

add(report, key)
{
    if (!scripts\zm\_savequit_ids::string_in(report.unsupported, key))
        report.unsupported[report.unsupported.size] = key;
}

// The core capture's envelope stays empty; capture() replaces it with the live
// nuketown.world payload at a round boundary.
capture_power()
{
    return scripts\zm\_savequit_json::obj();
}
