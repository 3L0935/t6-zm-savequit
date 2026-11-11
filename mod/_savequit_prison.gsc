// Mob of the Dead (zm_prison) extension: afterlife and perk power.
//
// Design (read in place, not restated): research/prison-afterlife.md (revision
// a4682f7, task t_7837a3b6). The adapter is the mandatory core with Mob hooks:
//   - capture_refusal: C5 (_savequit_prison_afterlife), then C7, C8, C10
//     (_savequit_prison_machines), run by the core capture right after its own
//     C9 and G, before any row is read (design §6 order: C9, G, C5, C7, C8,
//     C10, then the generic rows);
//   - capture_power writes `prison.perk_shockbox` v1 (_savequit_prison_format)
//     into the existing `power` envelope instead of the generic switch;
//   - plan_world decides V2, V3, V1, V5, V6 and every named omission before
//     the first mutation, and installs two core hooks: the box replay in the
//     power slot (plan.extension_power, §4.2 step 3) and prison_lives_resync
//     after the last core write of player.lives (plan.extension_resync,
//     §4.2 steps 5-6);
//   - restore_power is declared, which keeps the generic switch capability off
//     Mob (_savequit_power::plan): a saved generic.switch never reaches the
//     stock power primitive here.
// Validation, restore, rollback, doors, debris and position are the core's.
// Every other Mob refusal of research/map-compatibility.md (craftables, quest,
// special gate, flight, transport) is outside this design: the map private
// state stays named `map-private-state-unobserved:zm_prison`.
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
    a.capture_power = scripts\zm\_savequit_prison_machines::capture_power;
    a.restore_power = scripts\zm\_savequit_prison_machines::restore_power;
    a.core_only = 1;
    scripts\zm\_savequit_adapters::register_adapter(a);
    scripts\zm\_savequit_core::snapshot_debris();
    rt.prison_registered = 1;
    return 1;
}

// The extension refusals, after the core's C9 and G. "" or the name.
capture_refusal(player)
{
    if (scripts\zm\_savequit_prison_afterlife::final_flight())
        return scripts\zm\_savequit_prison_format::final_flight_label();
    return scripts\zm\_savequit_prison_machines::capture_refusal(player);
}

capture(phase)
{
    state = scripts\zm\_savequit_generic::capture(phase);
    if (!isdefined(state)) return undefined;
    power = scripts\zm\_savequit_json::at(state, "power");
    m = scripts\zm\_savequit_json::at(power, "model");
    if (isdefined(m) && m.kind == "string" && m.value == scripts\zm\_savequit_prison_format::model()) return state;
    level.sq_error = scripts\zm\_savequit_prison_format::power_unobservable_label();
    return undefined;
}

validate(state)
{
    if (!isdefined(scripts\zm\_savequit_codec::validate(state))) return 0;
    who = sq_solo_player();
    if (!isdefined(who)) return scripts\zm\_savequit_diag::fail("prison: no player");
    plan = scripts\zm\_savequit_core::plan(state, who);
    if (!isdefined(plan)) return scripts\zm\_savequit_diag::fail(level.sq_error);
    return 1;
}

// The core-only plan minus `map-extension-absent`, plus the afterlife and the
// perk power. Every refusal and omission is decided here, read-only.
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
    // V6 and the power omissions.
    power = scripts\zm\_savequit_json::at(state, "power");
    if (!isdefined(scripts\zm\_savequit_prison_machines::plan(plan, power))) return undefined;
    scripts\zm\_savequit_generic::add_unsupported(plan, "map-private-state-unobserved:" + asset);
    if (!isdefined(scripts\zm\_savequit_generic::plan_payloads(plan, state))) return undefined;
    if (isdefined(plan.prison_power))
    {
        // The replay rides the core power slot (_savequit_power::apply),
        // before doors and debris; replay_power stays 0 so no other route
        // reaches it a second time.
        plan.power = power;
        plan.power_asset = asset;
        plan.has_power = 1;
        plan.extension_power = scripts\zm\_savequit_prison_machines::apply;
    }
    plan.extension_resync = scripts\zm\_savequit_prison_afterlife::resync;
    return plan;
}
