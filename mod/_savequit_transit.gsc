// TranZit lifecycle bridge. The map's world policy lives in plan_world/restore
// below; the core only routes the hooks. Map-owned power payload; snapshots own
// their trees. World effects are never rolled back: the seam exits with its gate
// held.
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
    a.capture_power = scripts\zm\_savequit_transit::capture_power;
    // Map-owned planning policy: the core routes these hooks, it never names
    // TranZit itself (research/generic-core-design.md §3.1/§6).
    a.survival = scripts\zm\_savequit_transit::is_survival;
    a.survival_plan = scripts\zm\_savequit_transit::survival_plan;
    a.plan_world = scripts\zm\_savequit_transit::plan_world;
    scripts\zm\_savequit_adapters::register_adapter(a);
    scripts\zm\_savequit_core::snapshot_debris();
    rt.transit_registered = 1;
    return 1;
}

// TranZit-owned capability planning. The core delegates every map-owned world
// decision here (research/generic-core-design.md §2/§6): survival policy,
// power envelope identity, craftable ownership, buildable tables, carried
// pieces, deployed equipment and the character omission. The core only applies
// what this plan prepared, in its dependency order.
//
// Power is replayed by restore() through the stock switch, not by the generic
// switch capability, so plan.replay_power stays 0 and the envelope stays owned
// here. A nonempty plan.power also stops the core from planning a generic
// switch (design §4: exactly one provider owns power in a plan).
plan_world(plan, state, player, adapter)
{
    plan.survival = is_survival();
    plan.power = scripts\zm\_savequit_json::at(state, "power");
    if (!scripts\zm\_savequit_codec::valid("map_state", plan.power))
        return scripts\zm\_savequit_restore::restore_fail("restore: bad power");
    plan.has_power = plan.power.keys.size > 0;
    plan.replay_power = 0;
    plan.has_craftables = 0;
    if (plan.survival) return survival_plan(state, plan);

    plan.craftables = [];
    craftables = scripts\zm\_savequit_json::at(state, "craftables");
    if (!isdefined(craftables) || craftables.kind != "object")
        return scripts\zm\_savequit_restore::restore_fail("restore: bad craftables");
    for (i = 0; i < craftables.keys.size; i++)
    {
        name = craftables.keys[i];
        // v4 table data owns replay; the legacy boolean ledger never replays it.
        if (name == "powerswitch") continue;
        payload = scripts\zm\_savequit_json::at(state, "buildables");
        if (isdefined(payload) && payload.kind == "object")
        {
            tables = scripts\zm\_savequit_json::at(payload, "tables"); owned = 0;
            if (isdefined(tables) && tables.kind == "array")
                for (j = 0; j < tables.items.size; j++)
                {
                    id = scripts\zm\_savequit_json::at(tables.items[j], "id");
                    if (isdefined(id) && id.kind == "string" && getsubstr(id.value, 0, name.size + 1) == name + "@") owned = 1;
                }
            if (!owned) plan.report.unsupported[plan.report.unsupported.size] = "craftable:" + name;
            continue;
        }
        // No table route: this map never replays a boolean ledger.
        plan.report.unsupported[plan.report.unsupported.size] = "craftable:" + name;
    }

    if (!isdefined(scripts\zm\_savequit_buildables_plan::prepare(plan, scripts\zm\_savequit_json::at(state, "buildables"), player)))
        return undefined;
    if (!isdefined(scripts\zm\_savequit_deployed::prepare(plan, scripts\zm\_savequit_json::at(state, "deployed"), player)))
        return undefined;
    plan.apply_extension_world = scripts\zm\_savequit_transit::apply_world;
    // Character identity is map-owned; v1 records it but cannot re-apply it.
    plan.report.unsupported[plan.report.unsupported.size] = "character";
    return plan;
}

// Applied by the core at the map-world slot of apply_irreversible: after the
// power switch (restore below) and after doors/debris, before the final
// counter/score re-assertion. Returns undefined on a failed replay.
apply_world(plan, player)
{
    if (!scripts\zm\_savequit_buildables_plan::apply(plan, player)) return undefined;
    if (!scripts\zm\_savequit_deployed::apply(plan, player)) return undefined;
    return plan;
}

validate(state)
{
    if (!isdefined(scripts\zm\_savequit_codec::validate(state))) return 0;
    map = scripts\zm\_savequit_json::at(state, "map");
    if (map.value != "zm_transit") return 0;
    plan = scripts\zm\_savequit_core::plan(state, sq_solo_player());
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
    state = scripts\zm\_savequit_core::capture(sq_solo_player());
    if (!isdefined(state)) return undefined;
    // Encode/decode prevents a saved struct from aliasing mutable engine state.
    copy = scripts\zm\_savequit_core::independent_snapshot(state);
    if (phase == "pre_restore")
    {
        rt = scripts\zm\_savequit_integration::install();
        rt.transit_snapshot = copy;
        rt.transit_first_round = level.first_round;
        rt.transit_origin = sq_solo_player().origin;
        rt.transit_angles = sq_solo_player().angles;
        rt.transit_speed = level.zombie_move_speed;
        rt.transit_delay = level.zombie_vars["zombie_spawn_delay"];
        scripts\zm\_savequit_diag::note("transit: pre_restore captured");
    }
    return copy;
}

restore(state)
{
    rt = scripts\zm\_savequit_integration::install();
    who = sq_solo_player();
    if (isdefined(who) && isdefined(level.sq_gate_origin) && !isdefined(rt.transit_gate_diagnostic))
    {
        rt.transit_gate_diagnostic = "transit: gate elapsed=" + (gettime() - level.sq_gate_started) + " origin=" + level.sq_gate_origin + " -> " + who.origin + " angles=" + level.sq_gate_angles + " -> " + who.angles;
        scripts\zm\_savequit_diag::note(rt.transit_gate_diagnostic);
    }
    plan = scripts\zm\_savequit_core::plan(state, who);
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
    if (!scripts\zm\_savequit_core::apply_player(plan, who, rollback, rt.transit_first_round, "transit")) return 0;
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
    if (!scripts\zm\_savequit_core::verify_player(plan, who, "transit")) return 0;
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
// The replay and readback themselves live in _savequit_restore::sync_perks /
// verify_player, shared with the Nuketown adapter, so they cannot drift.

// Adapter-owned versioned payload. The core never interprets these states.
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
    return scripts\zm\_savequit_transit_power::preflight(state.value, current_state.value, sq_solo_player());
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

// Survival has no replayable TranZit machinery. This policy belongs to the map
// extension; the core only invokes the hook. Refuse unsupported saved
// progression before touching the player or entering the irreversible phase.
survival_plan(state, plan)
{
    craftables = scripts\zm\_savequit_json::at(state, "craftables");
    quest = scripts\zm\_savequit_json::at(state, "wonder_quest");
    builds = scripts\zm\_savequit_json::at(state, "buildables");
    deployed = scripts\zm\_savequit_json::at(state, "deployed");
    if (!isdefined(craftables) || craftables.kind != "object" || !isdefined(quest) || quest.kind != "object" || quest.keys.size)
        return scripts\zm\_savequit_restore::restore_fail("survival: unsupported progression");
    for (i = 0; i < craftables.keys.size; i++)
        if (craftables.items[i].value == "true") return scripts\zm\_savequit_restore::restore_fail("survival: unsupported craftable");
    if (!scripts\zm\_savequit_codec::valid("optional_buildables", builds) || builds.kind == "null")
        return scripts\zm\_savequit_restore::restore_fail("survival: unavailable buildables");
    tables = scripts\zm\_savequit_json::at(builds, "tables"); carried = scripts\zm\_savequit_json::at(builds, "carried");
    if (carried.items.size) return scripts\zm\_savequit_restore::restore_fail("survival: unsupported carried piece");
    for (i = 0; i < tables.items.size; i++)
        if (scripts\zm\_savequit_json::at(tables.items[i], "state").value != "none")
            return scripts\zm\_savequit_restore::restore_fail("survival: unsupported buildable");
    if (!scripts\zm\_savequit_codec::valid("optional_deployed", deployed) || deployed.kind == "null" || scripts\zm\_savequit_json::at(deployed, "items").items.size)
        return scripts\zm\_savequit_restore::restore_fail("survival: unsupported deployed equipment");
    if (plan.report.skipped.size) return scripts\zm\_savequit_restore::restore_fail("survival: unresolved door or debris");
    plan.report.unsupported[plan.report.unsupported.size] = "character";
    return plan;
}
