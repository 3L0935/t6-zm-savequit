// Mandatory core fallback adapter.
//
// Every map gets this adapter. It replays only the capabilities the core owns
// and can verify: round, scoreboard, weapons/ammo, perks, equipment and
// recognized doors/debris. Map-owned payloads (power, craftables, buildables,
// deployed equipment, quest state, character identity) are named and retained,
// never mutated. The static registry in _savequit_registry may register a map
// extension in addition; adapters::adapter prefers the exact map entry.
//
// Position guard (research/generic-core-design.md §5): generic relocation needs
// a supported collision probe, which does not exist yet. The recorded launch
// position is therefore retained and `position-world-unproven` is reported.
// Readback alone is not proof of safety.
//
// This module never branches on an asset name. An unknown map and a map whose
// extension is missing use exactly the same path.
#include scripts\zm\_savequit_players;
#include scripts\zm\_savequit_json;

register()
{
    rt = scripts\zm\_savequit_integration::install();
    if (isdefined(rt.generic_registered)) return 1;
    a = spawnstruct();
    // Empty map = fallback for every identity without an exact extension.
    a.map = "";
    a.validate = scripts\zm\_savequit_generic::validate;
    a.capture = scripts\zm\_savequit_generic::capture;
    a.restore = scripts\zm\_savequit_generic::restore;
    a.plan_world = scripts\zm\_savequit_generic::plan_world;
    a.core_only = 1;
    scripts\zm\_savequit_adapters::register_adapter(a);
    // Opened debris is recovered from the init snapshot, as on the map
    // adapters; without it an opened trigger cannot be enumerated later.
    scripts\zm\_savequit_core::snapshot_debris();
    rt.generic_registered = 1;
    return 1;
}

// Read-only. Structural integrity and the core plan are checked; unsupported
// world payloads are not a refusal reason for an unknown map.
validate(state)
{
    if (!isdefined(scripts\zm\_savequit_codec::validate(state))) return 0;
    who = sq_solo_player();
    if (!isdefined(who)) return scripts\zm\_savequit_diag::fail("generic: no player");
    plan = scripts\zm\_savequit_core::plan(state, who);
    if (!isdefined(plan)) return scripts\zm\_savequit_diag::fail("generic: " + level.sq_error);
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
        rt.generic_snapshot = copy;
        rt.generic_first_round = level.first_round;
    }
    return copy;
}

restore(state)
{
    rt = scripts\zm\_savequit_integration::install();
    who = sq_solo_player();
    plan = scripts\zm\_savequit_core::plan(state, who);
    if (!isdefined(plan)) return scripts\zm\_savequit_diag::fail("generic: " + level.sq_error);
    // Map-owned payloads this path cannot apply are carried forward unchanged by
    // the next capture (research/generic-core-design.md §3). Kept as an
    // independent tree so a later save cannot alias the decoded replay payload.
    retained = scripts\zm\_savequit_core::independent_snapshot(state);
    rollback = isdefined(rt.generic_snapshot) && state == rt.generic_snapshot;
    if (!scripts\zm\_savequit_core::apply_player(plan, who, rollback, rt.generic_first_round, "generic")) return 0;
    if (rollback) return 1;

    // Only recognized doors/debris are world mutations. Unsupported payloads
    // were named during planning and are never reached here.
    rt.restore_irreversible = 1;
    planning_skips = plan.report.skipped.size;
    if (!isdefined(scripts\zm\_savequit_restore::apply_core_world(plan, who))) return 0;
    // Only new skips indicate a failed attempted mutation. Planning skips name
    // unsupported identities and are reported without blocking resume.
    if (plan.report.skipped.size != planning_skips)
        return scripts\zm\_savequit_diag::fail("generic: world readback failed");
    // Every resolved door must read back open and marked as opened; a plan that
    // skipped a door during planning is already named and is not retried here.
    for (i = 0; i < plan.doors.size; i++)
        if (!isdefined(plan.doors[i]._door_open) || !plan.doors[i]._door_open
            || !isdefined(plan.doors[i].has_been_opened) || !plan.doors[i].has_been_opened)
            return scripts\zm\_savequit_diag::fail("generic: door readback failed");
    if (!scripts\zm\_savequit_core::verify_player(plan, who, "generic")) return 0;
    if (isdefined(retained)) rt.retained_state = retained;
    level.sq_restore_report = plan.report;
    if (plan.report.unsupported.size || plan.report.skipped.size)
        scripts\zm\_savequit_buildables_report::warning(plan.report);
    scripts\zm\_savequit_diag::note("generic: restored");
    return 1;
}

// Capability plan for a map without a world extension. No buildables/deployed
// preparation is run here: those payloads stay opaque and retained.
plan_world(plan, state, player, adapter)
{
    plan.survival = 0;
    plan.has_power = 0;
    plan.replay_power = 0;
    plan.has_craftables = 0;
    asset = scripts\zm\_savequit_store::string(state, "map");
    plan.map = asset;
    add_unsupported(plan, "map-extension-absent:" + asset);
    add_unsupported(plan, "map-private-state-unobserved:" + asset);

    power = scripts\zm\_savequit_json::at(state, "power");
    if (!scripts\zm\_savequit_codec::valid("map_state", power))
        return scripts\zm\_savequit_restore::restore_fail("restore: bad power");
    if (power.keys.size)
    {
        model = scripts\zm\_savequit_json::at(power, "model");
        name = "unknown";
        if (isdefined(model) && model.kind == "string" && model.value.size) name = model.value;
        add_unsupported(plan, "power-unrecognized:" + name);
        add_retained(plan, "power:" + name);
    }
    // Unknown is not off/empty (design §4): a save produced on a map with no
    // power provider carries an empty node, and that observation gap is named
    // instead of disappearing from the report.
    else add_unsupported(plan, "power-unobserved:" + asset);

    craftables = scripts\zm\_savequit_json::at(state, "craftables");
    if (!isdefined(craftables) || craftables.kind != "object")
        return scripts\zm\_savequit_restore::restore_fail("restore: bad craftables");
    for (i = 0; i < craftables.keys.size; i++)
    {
        name = craftables.keys[i];
        add_unsupported(plan, "craftable:" + name);
        add_retained(plan, "craftable:" + name);
    }

    if (has_payload(scripts\zm\_savequit_json::at(state, "buildables"), "tables")
        || has_payload(scripts\zm\_savequit_json::at(state, "buildables"), "carried"))
        add_retained(plan, "buildables");
    if (has_payload(scripts\zm\_savequit_json::at(state, "deployed"), "items"))
        add_retained(plan, "deployed");
    quest = scripts\zm\_savequit_json::at(state, "wonder_quest");
    if (isdefined(quest) && quest.kind == "object" && quest.keys.size)
        add_retained(plan, "wonder-quest");

    // A map-level custom debris callback (level.custom_debris_function, the
    // Nuketown path) changes the stock `trigger` protocol. It is not proven for
    // an unknown map, so the recorded debris is retained instead of invoked.
    if (isdefined(level.custom_debris_function))
    {
        for (i = 0; i < plan.debris.size; i++)
        {
            id = scripts\zm\_savequit_ids::entity_id(plan.debris[i]);
            add_unsupported(plan, "debris-protocol-unsupported:" + id);
            add_retained(plan, "debris:" + id);
        }
        plan.debris = [];
    }

    // No collision probe is available for an unknown map: retain the launch
    // position rather than claiming an unproven relocation.
    plan.retain_position = 1;
    add_retained(plan, "position");
    add_unsupported(plan, "position-world-unproven");

    // Character identity is map-owned; the core records but does not re-apply it.
    add_unsupported(plan, "character");
    return plan;
}

has_payload(node, field)
{
    if (!isdefined(node) || node.kind != "object") return 0;
    value = scripts\zm\_savequit_json::at(node, field);
    if (!isdefined(value)) return 0;
    if (value.kind == "array") return value.items.size > 0;
    if (value.kind == "object") return value.keys.size > 0;
    return 0;
}

add_unsupported(plan, key)
{
    if (!scripts\zm\_savequit_ids::string_in(plan.report.unsupported, key))
        plan.report.unsupported[plan.report.unsupported.size] = key;
}

add_retained(plan, key)
{
    if (!scripts\zm\_savequit_ids::string_in(plan.report.retained, key))
        plan.report.retained[plan.report.retained.size] = key;
}
