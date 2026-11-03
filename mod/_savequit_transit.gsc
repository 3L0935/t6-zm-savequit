// TranZit lifecycle bridge. Map-owned power payload; snapshots own their trees.
// World effects are never rolled back: the seam exits with its gate held.
#include scripts\zm\_savequit_players;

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
    players = sq_players();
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
    if (!is_survival())
    {
        power = scripts\zm\_savequit_json::at(state, "power");
        if (!validate_power(power)) return 0;
    }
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
    if (isdefined(who) && isdefined(level.sq_gate_origin) && !isdefined(rt.transit_gate_diagnostic))
    {
        rt.transit_gate_diagnostic = "transit: gate elapsed=" + (gettime() - level.sq_gate_started) + " origin=" + level.sq_gate_origin + " -> " + who.origin + " angles=" + level.sq_gate_angles + " -> " + who.angles;
        scripts\zm\_savequit_diag::note(rt.transit_gate_diagnostic);
    }
    plan = scripts\zm\_savequit_restore::plan_restore(state, who, undefined);
    if (!isdefined(plan)) return 0;
    keep = [];
    for (i = 0; i < plan.report.unsupported.size; i++)
        if (plan.report.unsupported[i] != "craftable:powerswitch")
            keep[keep.size] = plan.report.unsupported[i];
    plan.report.unsupported = keep;
    rollback = state == rt.transit_snapshot;
    if (rollback)
    {
        plan.origin = rt.transit_origin;
        plan.angles = rt.transit_angles;
        plan.spawn_speed = rt.transit_speed;
        plan.spawn_delay = rt.transit_delay;
    }
    scripts\zm\_savequit_diag::note("transit: reversible apply");
    // Exhaustion wakes stock machine FX and trigger callbacks: no rollback
    // can undo those effects. Cross the transaction boundary before granting.
    if (plan.solo_lives_given >= 3) rt.restore_irreversible = 1;
    sync_perks(plan, who);
    scripts\zm\_savequit_restore::apply_restore(plan, who, undefined);
    if (rollback) level.first_round = rt.transit_first_round;
    if (!verify(plan, who)) return 0;
    scripts\zm\_savequit_diag::note("transit: reversible verified");
    if (rollback) return 1;

    // Set BEFORE the first power/door/debris mutation, including timeouts.
    rt.restore_irreversible = 1;
    scripts\zm\_savequit_diag::note("transit: irreversible entered");
    // Power owns the powerswitch dependency. Finish it before world replay.
    if (!plan.survival)
    {
        if (!scripts\zm\_savequit_transit_power::replay(plan.power, who)) return 0;
        if (!scripts\zm\_savequit_buildables_power::verify(plan)) return 0;
        report_power(plan);
    }
    planning_skips = plan.report.skipped.size;
    if (!isdefined(scripts\zm\_savequit_restore::apply_irreversible(plan, who, undefined))) return 0;
    // Only new skips indicate a failed attempted mutation. Planning skips
    // name unsupported identities and are reported without blocking resume.
    if (plan.report.skipped.size != planning_skips)
        return scripts\zm\_savequit_diag::fail("transit: debris readback failed");
    for (i = 0; i < plan.doors.size; i++)
        if (!isdefined(plan.doors[i]._door_open) || !plan.doors[i]._door_open)
            return scripts\zm\_savequit_diag::fail("transit: door readback failed");
    if (!verify(plan, who)) return 0;
    level.sq_restore_report = plan.report;
    if (!plan.survival && scripts\zm\_savequit_ids::string_in(plan.report.unsupported, "power"))
        rt.transit_skipped_power = plan.power;
    if (plan.report.unsupported.size || plan.report.skipped.size)
    {
        scripts\zm\_savequit_buildables_report::warning(plan.report);
    }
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
    // The engine settles the player on the ground and clips them into the map,
    // so a perfect match is impossible: restore_position() already accepts up to
    // 2 units, and this readback must use the same allowance or every resume
    // rolls back on a healthy restore.
    position_error = distancesquared(who.origin, plan.origin);
    angle_error = distancesquared(who.angles, plan.angles);
    if (position_error > 4 || angle_error > 0.01)
        return refused("position actual=" + who.origin + " expected=" + plan.origin + " delta2=" + position_error + " angles actual=" + who.angles + " expected=" + plan.angles + " delta2=" + angle_error);
    if (scripts\zm\_savequit_ids::string_in(plan.report.skipped, "position")) return refused("clamped position");
    if (who.lives != plan.solo_lives || level.solo_lives_given != plan.solo_lives_given)
        return refused("Quick Revive counters");
    if (plan.solo_free.kind == "null")
    {
        if (isdefined(level.solo_game_free_player_quickrevive)) return refused("Quick Revive free grant");
    }
    else if (!isdefined(level.solo_game_free_player_quickrevive) || level.solo_game_free_player_quickrevive != int(plan.solo_free.value))
        return refused("Quick Revive free grant");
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
    if (isdefined(level.sq_gate_started))
        field = field + " gate_ms=" + (gettime() - level.sq_gate_started) + " gate_origin=" + level.sq_gate_origin + " gate_angles=" + level.sq_gate_angles;
    return scripts\zm\_savequit_diag::fail("transit: readback failed: " + field);
}


// Adapter-owned versioned payload. The core never interprets these states.
power_adapter(map)
{
    if (map != "zm_transit") return undefined;
    a = spawnstruct();
    a.capture_power = scripts\zm\_savequit_transit::capture_power;
    return a;
}

is_survival()
{
    launch = scripts\zm\_savequit_integration::launch_identity();
    if (!isdefined(launch)) return 0;
    asset = scripts\zm\_savequit_store::string(launch, "asset");
    mode = scripts\zm\_savequit_store::string(launch, "mode");
    location = scripts\zm\_savequit_store::string(launch, "location");
    return asset == "zm_transit" && mode == "zstandard" && (location == "town" || location == "farm" || location == "transit");
}

capture_power()
{
    if (is_survival()) return scripts\zm\_savequit_json::obj();
    if (isdefined(level.sq_runtime) && isdefined(level.sq_runtime.transit_skipped_power))
        return level.sq_runtime.transit_skipped_power;
    return live_power();
}

live_power()
{
    if (tolower(getdvar("g_gametype")) == "zstandard") return survival_power();
    state = "unbuilt";
    built = isdefined(level.buildables_built) && isdefined(level.buildables_built["powerswitch"]) && level.buildables_built["powerswitch"];
    on = isdefined(level.flag) && isdefined(level.flag["power_on"]) && level.flag["power_on"];
    if (built) state = "built_off";
    if (on) state = "built_on";
    if (isdefined(level.power_event_in_progress) && level.power_event_in_progress)
        return scripts\zm\_savequit_json::fail("capture: power transition in progress");
    data = scripts\zm\_savequit_json::obj();
    scripts\zm\_savequit_json::put(data, "state", scripts\zm\_savequit_json::str(state));
    out = scripts\zm\_savequit_json::obj();
    scripts\zm\_savequit_json::put(out, "model", scripts\zm\_savequit_json::str("transit.switch"));
    scripts\zm\_savequit_json::put(out, "version", scripts\zm\_savequit_json::num(1));
    scripts\zm\_savequit_json::put(out, "data", data);
    return out;
}

validate_power(power)
{
    if (!power.keys.size) return 1; // Unrecorded, never inferred.
    model = scripts\zm\_savequit_json::at(power, "model");
    revision = scripts\zm\_savequit_json::at(power, "version");
    if (model.value == "transit.always_on" && revision.value == "1")
    {
        current = live_power();
        data = scripts\zm\_savequit_json::at(power, "data");
        state = scripts\zm\_savequit_json::at(data, "state");
        if (!isdefined(current) || scripts\zm\_savequit_json::at(current, "model").value != model.value || data.keys.size != 1 || !isdefined(state) || state.kind != "string" || state.value != "on")
            return scripts\zm\_savequit_diag::fail("transit: nonconformant survival power");
        return 1;
    }
    if (model.value != "transit.switch" || revision.value != "1") return 1;
    data = scripts\zm\_savequit_json::at(power, "data");
    state = scripts\zm\_savequit_json::at(data, "state");
    if (data.keys.size != 1 || !isdefined(state) || state.kind != "string")
        return scripts\zm\_savequit_diag::fail("transit: invalid power state");
    if (state.value != "unbuilt" && state.value != "built_off" && state.value != "built_on")
        return scripts\zm\_savequit_diag::fail("transit: unknown power state");
    current = live_power();
    if (!isdefined(current)) return 0;
    current_data = scripts\zm\_savequit_json::at(current, "data");
    current_state = scripts\zm\_savequit_json::at(current_data, "state");
    return scripts\zm\_savequit_transit_power::preflight(state.value, current_state.value, player());
}

// Called after successful stock power replay and readback.
report_power(plan)
{
    if (!plan.has_power) return;
    model = scripts\zm\_savequit_json::at(plan.power, "model");
    revision = scripts\zm\_savequit_json::at(plan.power, "version");
    if ((model.value != "transit.switch" && model.value != "transit.always_on") || revision.value != "1") return;
    data = scripts\zm\_savequit_json::at(plan.power, "data");
    state = scripts\zm\_savequit_json::at(data, "state");
    current = live_power();
    current_data = scripts\zm\_savequit_json::at(current, "data");
    current_state = scripts\zm\_savequit_json::at(current_data, "state");
    if (state.value != current_state.value) return;
    keep = [];
    for (i = 0; i < plan.report.unsupported.size; i++)
        if (plan.report.unsupported[i] != "power") keep[keep.size] = plan.report.unsupported[i];
    plan.report.unsupported = keep;
    plan.report.restored[plan.report.restored.size] = "power-conformant";
}

// PC stock zstandard/Town has no constructible switch. Never reinterpret a
// switch envelope as this provider. Evidence: research/buildables.md.
survival_power()
{
    if (!isdefined(level.flag) || !isdefined(level.flag["power_on"]) || !level.flag["power_on"])
        return scripts\zm\_savequit_json::fail("capture: survival power not ready");
    if (isdefined(level.power_event_in_progress) && level.power_event_in_progress)
        return scripts\zm\_savequit_json::fail("capture: power transition in progress");
    data = scripts\zm\_savequit_json::obj();
    scripts\zm\_savequit_json::put(data, "state", scripts\zm\_savequit_json::str("on"));
    out = scripts\zm\_savequit_json::obj();
    scripts\zm\_savequit_json::put(out, "model", scripts\zm\_savequit_json::str("transit.always_on"));
    scripts\zm\_savequit_json::put(out, "version", scripts\zm\_savequit_json::num(1));
    scripts\zm\_savequit_json::put(out, "data", data);
    return out;
}
