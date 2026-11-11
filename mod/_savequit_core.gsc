// Shared player coordination for the existing map adapters. Map-specific
// validation, snapshot metadata and world replay remain in those adapters.

snapshot_debris()
{
    scripts\zm\_savequit_capture::snapshot_debris();
}

capture(player)
{
    return scripts\zm\_savequit_capture::capture_state(player);
}

// Bounded by the bank capacity: a state too large to save is refused at
// capture, by name, instead of building a string past the engine's 8191 bound.
// Its encoding is shorter than the payload (no envelope, no field pairs), so
// nothing a bank could hold is refused here.
independent_snapshot(state)
{
    text = scripts\zm\_savequit_json::encode(state, scripts\zm\_savequit_store::capacity());
    if (!isdefined(text)) return undefined;
    return scripts\zm\_savequit_json::parse(text);
}

plan(state, player)
{
    return scripts\zm\_savequit_restore::plan_restore(state, player, scripts\zm\_savequit_adapters::adapter());
}

apply_player(plan, player, rollback, first_round, tag)
{
    rt = scripts\zm\_savequit_integration::install();
    // A third Quick Revive grant can wake irreversible stock callbacks.
    if (plan.solo_lives_given >= 3) rt.restore_irreversible = 1;
    scripts\zm\_savequit_restore::sync_perks(plan, player);
    scripts\zm\_savequit_restore::apply_restore(plan, player, undefined);
    if (rollback) level.first_round = first_round;
    return scripts\zm\_savequit_restore::verify_player(plan, player, tag);
}

verify_player(plan, player, tag)
{
    return scripts\zm\_savequit_restore::verify_player(plan, player, tag);
}
