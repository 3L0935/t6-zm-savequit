// Mob of the Dead (zm_prison) extension: the craftables.
//
// Design (read in place, not restated): research/craftables-shared.md (the
// shared layer, _savequit_craft*) and research/prison-craftables.md (the Mob
// rows, hooks and refusals). The adapter is the mandatory core with Mob hooks:
//   - capture_power writes `prison.world` v1 (_savequit_prison_world) into the
//     existing `power` envelope, after the craft capture refusals;
//   - validate waits for the craftables to be ready (bounded), then plans;
//   - plan_world refuses a save that predates the craftables, plans the craft
//     replay (every refusal before the first mutation) and installs it in the
//     core power slot;
//   - restore_power is declared so the generic switch capability stays off
//     Mob (_savequit_power::plan); the replay itself runs from the slot.
// Validation, restore, rollback, doors, debris and position are the core's.
// Afterlife, perk shockboxes and the bridge are the afterlife lane's
// (research/prison-afterlife.md), not this file's.
#include scripts\zm\_savequit_players;

register()
{
    if (scripts\zm\_savequit_integration::map_key() != "zm_prison") return 0;
    rt = scripts\zm\_savequit_integration::install();
    if (isdefined(rt.prison_registered)) return 1;
    a = spawnstruct();
    a.map = "zm_prison";
    a.validate = scripts\zm\_savequit_prison::validate;
    a.capture = scripts\zm\_savequit_prison::capture;
    a.restore = scripts\zm\_savequit_generic::restore;
    a.plan_world = scripts\zm\_savequit_prison::plan_world;
    a.capture_power = scripts\zm\_savequit_prison::capture_power;
    a.restore_power = scripts\zm\_savequit_prison::restore_power;
    // Quests, afterlife, perk power and the bridge stay unobserved here;
    // wonder_quest is retained like the core does.
    a.core_only = 1;
    scripts\zm\_savequit_adapters::register_adapter(a);
    scripts\zm\_savequit_core::snapshot_debris();
    rt.prison_registered = 1;
    return 1;
}

header()
{
    return scripts\zm\_savequit_craft_rows::header_for("zm_prison");
}

// --- capture ---------------------------------------------------------------

// The core capture's power slot (_savequit_capture::power_flags). It cannot
// return undefined into the state tree, so a refusal leaves an empty envelope
// and its label in rt.prison_refusal; capture() turns that into the refusal.
capture_power()
{
    rt = scripts\zm\_savequit_integration::install();
    rt.prison_refusal = undefined;
    craft = scripts\zm\_savequit_craft::capture(header(), sq_solo_player(), scripts\zm\_savequit_prison_craft::hooks());
    if (isdefined(craft)) return scripts\zm\_savequit_prison_world::build(craft);
    rt.prison_refusal = level.sq_error;
    return scripts\zm\_savequit_json::obj();
}

capture(phase)
{
    rt = scripts\zm\_savequit_integration::install();
    state = scripts\zm\_savequit_generic::capture(phase);
    if (!isdefined(state)) return undefined;
    if (scripts\zm\_savequit_prison_world::is_world(scripts\zm\_savequit_json::at(state, "power"))) return state;
    level.sq_error = "prison: prison.world absent from capture";
    if (isdefined(rt.prison_refusal) && rt.prison_refusal.size) level.sq_error = rt.prison_refusal;
    return undefined;
}

// --- validation and plan ------------------------------------------------------

// Read-only. The craftable stubs and pieces spawn after start_zombie_round_logic
// (_zm_craftables.gsc:1052), which the round gate can precede, so readiness
// is awaited, bounded, before the plan and the pre_restore snapshot.
validate(state)
{
    if (!isdefined(scripts\zm\_savequit_codec::validate(state))) return 0;
    who = sq_solo_player();
    if (!isdefined(who)) return scripts\zm\_savequit_diag::fail("prison: no player");
    scripts\zm\_savequit_craft::wait_ready(header(), scripts\zm\_savequit_prison_craft::hooks());
    plan = scripts\zm\_savequit_core::plan(state, who);
    if (!isdefined(plan)) return scripts\zm\_savequit_diag::fail(level.sq_error);
    return 1;
}

// The core-only plan minus `map-extension-absent`, plus the craftables. Every
// refusal and omission is decided here, before the first mutation.
plan_world(plan, state, player, adapter)
{
    plan.survival = 0;
    plan.has_power = 0;
    plan.replay_power = 0;
    plan.has_craftables = 0;
    asset = scripts\zm\_savequit_store::string(state, "map");
    plan.map = asset;
    power = scripts\zm\_savequit_json::at(state, "power");
    // #11: a save without prison.world (every save before this extension,
    // generic.switch or {}), or a prison.world without `craft`, holds no craft
    // object; a run with every piece and an empty run are indistinguishable.
    if (!scripts\zm\_savequit_prison_world::has_craft(power))
        return scripts\zm\_savequit_restore::restore_fail("prison: refuse:craft-save-predates-craftables");
    node = scripts\zm\_savequit_prison_world::craft_of(power);
    if (!isdefined(node)) return undefined;
    craft = scripts\zm\_savequit_craft::plan(plan, node, header(), player, scripts\zm\_savequit_prison_craft::hooks());
    if (!isdefined(craft)) return undefined;
    unsupported(plan, "map-private-state-unobserved:" + asset);
    if (!isdefined(scripts\zm\_savequit_generic::plan_payloads(plan, state))) return undefined;
    // The replay rides the core power slot (_savequit_power::apply), before
    // doors and debris; replay_power stays 0 so no other route reaches it.
    plan.power = power;
    plan.power_asset = asset;
    plan.has_power = 1;
    plan.extension_power = scripts\zm\_savequit_prison::apply;
    return plan;
}

// Core power slot hook (plan.extension_power). Returns 1 after the readback;
// otherwise names the failure in the skipped list, which the core restore
// turns into a terminal failure (_savequit_generic::restore).
apply(plan)
{
    who = sq_solo_player();
    if (scripts\zm\_savequit_craft_replay::replay(plan, who))
    {
        scripts\zm\_savequit_restore::report_entry(plan.report, "craftables");
        scripts\zm\_savequit_diag::note("prison: craftables replayed");
        return 1;
    }
    label = level.sq_error;
    if (getsubstr(label, 0, 8) == "prison: ") label = getsubstr(label, 8, label.size);
    scripts\zm\_savequit_diag::note("prison: " + label);
    plan.report.skipped[plan.report.skipped.size] = label;
    return 0;
}

// Declared so the core never plans the generic switch on Mob
// (_savequit_power::plan). Never routed: plan_world keeps replay_power at 0
// and the replay runs from the power slot with its plan.
restore_power(player, power)
{
    level.sq_error = "prison: craft replay runs from the power slot only";
    return 0;
}

unsupported(plan, key)
{
    scripts\zm\_savequit_generic::add_unsupported(plan, key);
}
