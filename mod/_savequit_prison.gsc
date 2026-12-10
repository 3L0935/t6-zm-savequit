// Mob of the Dead (zm_prison) extension: afterlife, perk power, the
// craftables and the quest part. The ONE Mob adapter.
//
// Designs (read in place, not restated): research/prison.md part A
// (revision a4682f7: afterlife, perk shockboxes, bridge), research/
// buildables.md part C (the shared layer, _savequit_craft*), research/
// prison.md part B (the Mob craft rows, hooks and refusals; §B.9.1 the
// shared power model) and part C (generator, soul catchers, gondola,
// Brutus schedule; §C.6 what Mob still does not save). "AL" below is
// research/prison.md part A. The
// adapter is the mandatory core with Mob hooks:
//   - capture_refusal: C5 (_savequit_prison_afterlife), then C7, C8, C10
//     (_savequit_prison_machines), then Q (_savequit_prison_quest), run by
//     the core capture right after its own C9 and G, before any row is read
//     (order: C9, G, C5, C7, C8, C10, Q, then the generic rows);
//   - capture_power writes `prison.world` v2 (_savequit_prison_world) into the
//     existing `power` envelope: `perk` (_savequit_prison_machines), `craft`
//     (_savequit_craft, after the craft capture refusals) and `quest`
//     (_savequit_prison_quest);
//   - validate waits for the craftables to be ready (bounded), then plans;
//   - plan_world decides V2, V3, V1, V5, #11, the envelope, V6, the craft
//     refusals, the quest refusals and every named omission before the first
//     mutation, and installs two core hooks: the Mob replay in the power slot
//     (plan.extension_power: the perk boxes, the craftables, then the quest
//     part) and
//     prison_lives_resync after the last core write of player.lives
//     (plan.extension_resync, AL §A.4.2 steps 5-6);
//   - restore_power is declared so the generic switch capability stays off
//     Mob (_savequit_power::plan); the replay itself runs from the slot.
// Validation, restore, rollback, doors, debris and position are the core's.
// What Mob still does not save (research/prison.md §C.6: the docks
// gates, the dryer cycle, the nixie and final quests, the Blundergat
// macguffins, the spoon/spork, the Retriever upgrade, the pulley reveal)
// stays named `map-private-state-unobserved:zm_prison`.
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
    a.capture_refusal = scripts\zm\_savequit_prison::capture_refusal;
    a.capture_power = scripts\zm\_savequit_prison::capture_power;
    a.restore_power = scripts\zm\_savequit_prison::restore_power;
    // Quests and the bridge stay unobserved here; wonder_quest is retained
    // like the core does (it also carries the afterlife capture notes).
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

// The extension refusals, after the core's C9 and G. "" or the name.
capture_refusal(player)
{
    if (scripts\zm\_savequit_prison_afterlife::final_flight())
        return scripts\zm\_savequit_prison_format::final_flight_label();
    refusal = scripts\zm\_savequit_prison_machines::capture_refusal(player);
    if (refusal.size) return refusal;
    return scripts\zm\_savequit_prison_quest::capture_refusal();
}

// The core capture's power slot (_savequit_capture::power_flags). It cannot
// return undefined into the state tree, so a refusal leaves an empty envelope
// and, for a craft refusal, its label in rt.prison_refusal; capture() turns
// that into the refusal. An unreadable perk part (C10 already passed in
// capture_refusal, so only a change in between) keeps the C10 name.
capture_power()
{
    rt = scripts\zm\_savequit_integration::install();
    rt.prison_refusal = undefined;
    perk = scripts\zm\_savequit_prison_machines::capture_perk();
    if (!isdefined(perk)) return scripts\zm\_savequit_json::obj();
    craft = scripts\zm\_savequit_craft::capture(header(), sq_solo_player(), scripts\zm\_savequit_prison_craft::hooks());
    if (!isdefined(craft))
    {
        rt.prison_refusal = level.sq_error;
        return scripts\zm\_savequit_json::obj();
    }
    quest = scripts\zm\_savequit_prison_quest::capture();
    if (isdefined(quest)) return scripts\zm\_savequit_prison_world::build(perk, craft, quest);
    rt.prison_refusal = level.sq_error;
    return scripts\zm\_savequit_json::obj();
}

capture(phase)
{
    rt = scripts\zm\_savequit_integration::install();
    state = scripts\zm\_savequit_generic::capture(phase);
    if (!isdefined(state)) return undefined;
    if (scripts\zm\_savequit_prison_world::is_world(scripts\zm\_savequit_json::at(state, "power"))) return state;
    level.sq_error = scripts\zm\_savequit_prison_format::power_unobservable_label();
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

// The core-only plan minus `map-extension-absent`, plus the afterlife, the
// perk power and the craftables. Every refusal and omission is decided here,
// read-only, before the first mutation.
plan_world(plan, state, player, adapter)
{
    plan.survival = 0;
    plan.has_power = 0;
    plan.replay_power = 0;
    plan.has_craftables = 0;
    asset = scripts\zm\_savequit_store::string(state, "map");
    plan.map = asset;
    // V2, V3, V1 and the afterlife omissions.
    if (!isdefined(scripts\zm\_savequit_prison_afterlife::plan(plan, state))) return undefined;
    // V5: the live player.
    if (!isdefined(scripts\zm\_savequit_prison_afterlife::live_refusal(player))) return undefined;
    power = scripts\zm\_savequit_json::at(state, "power");
    // #11: a save without prison.world.craft holds no craft object; a run
    // with every piece and an empty run are indistinguishable. That is every
    // v6-v8 Mob save (generic.switch or {}), and every Mob save written before
    // prison.world {perk, craft}, the afterlife lane's own perk model included.
    if (!scripts\zm\_savequit_prison_world::has_craft(power))
        return scripts\zm\_savequit_restore::restore_fail("prison: refuse:craft-save-predates-craftables");
    // The envelope: v2 {perk, craft, quest}, v1 {perk, craft}, or the
    // pre-merge {craft}.
    node = scripts\zm\_savequit_prison_world::craft_of(power);
    if (!isdefined(node)) return undefined;
    // V6 and the perk power omissions.
    if (!isdefined(scripts\zm\_savequit_prison_machines::plan(plan, power))) return undefined;
    // The craft refusals #5-#10 and omissions. V1 reads the perk part's
    // iteration (prison.md §B.5.2 V1, §7), parsed just above.
    hooks = scripts\zm\_savequit_prison_craft::hooks();
    if (isdefined(plan.prison_power)) hooks.saved_iteration = plan.prison_power.iteration;
    craft = scripts\zm\_savequit_craft::plan(plan, node, header(), player, hooks);
    if (!isdefined(craft)) return undefined;
    // The quest part: generator, soul catchers, gondola, Brutus schedule.
    if (!isdefined(scripts\zm\_savequit_prison_quest::plan(plan, power))) return undefined;
    scripts\zm\_savequit_generic::add_unsupported(plan, "map-private-state-unobserved:" + asset);
    if (!isdefined(scripts\zm\_savequit_generic::plan_payloads(plan, state))) return undefined;
    // The replay rides the core power slot (_savequit_power::apply), before
    // doors and debris; replay_power stays 0 so no other route reaches it.
    plan.power = power;
    plan.power_asset = asset;
    plan.has_power = 1;
    plan.extension_power = scripts\zm\_savequit_prison::apply;
    plan.extension_resync = scripts\zm\_savequit_prison_afterlife::resync;
    return plan;
}

// --- restore -----------------------------------------------------------------

// Core power slot hook (plan.extension_power), the one Mob slot. Power comes
// before the world and the key doors: 1. the perk boxes and the quest
// iteration (AL §A.4.2 step 3, readback T-M, named through
// plan.extension_failure), 2. the craftables (craft §6.3: key doors, crafts,
// holds, grant, readback), 3. the quest part (prison.md §C.5.3:
// generator, soul catchers, gondola, Brutus; readback named through
// plan.extension_failure). Returns 1 after every readback; otherwise names the
// failure in the skipped list, which the core restore turns into a terminal
// failure (_savequit_generic::restore). The first failure stops the slot.
apply(plan)
{
    if (!replay_boxes(plan)) return 0;
    if (!replay_craft(plan)) return 0;
    if (!isdefined(plan.prison_quest)) return 1;
    return scripts\zm\_savequit_prison_quest::apply(plan);
}

replay_boxes(plan)
{
    if (!isdefined(plan.prison_power)) return 1;
    return scripts\zm\_savequit_prison_machines::apply(plan);
}

replay_craft(plan)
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
// (_savequit_power::plan): a saved generic.switch never reaches the stock power
// primitive here. Never routed: plan_world keeps replay_power at 0 and the
// replay runs from the power slot with its plan.
restore_power(player, power)
{
    level.sq_error = "prison: the Mob replay runs from the power slot only";
    return 0;
}
