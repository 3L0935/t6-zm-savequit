// zm_ccube_u_waw extension: power only, everything else is the core.
//
// Selected by the measured launch tuple zm_ccube_u_waw / zclassic / default
// (device save of 2026-11-10, research/power-replay-generic.md). The map's
// power is a private three-part build plus a lever (_savequit_ccube_power);
// the generic switch only replayed the BO2 flag and left the build fresh.
//
// The adapter is the mandatory core adapter with two hooks swapped in:
// capture_power writes `ccube.power` v1 (_savequit_ccube_format), and
// plan_world parses it strictly and plans it next to the core-only payload
// policy (_savequit_generic::plan_payloads), unchanged. Validation, capture,
// restore, rollback, readback and position retention are the core's own
// functions, so this map keeps every other behaviour it had without the
// extension.
//
// A save written before this extension carries `generic.switch` v1: it still
// resumes through the generic switch, with its own named omissions.

register()
{
    if (getdvar("mapname") != "zm_ccube_u_waw") return 0;
    rt = scripts\zm\_savequit_integration::install();
    if (isdefined(rt.ccube_registered)) return 1;
    a = spawnstruct();
    a.map = "zm_ccube_u_waw";
    a.validate = scripts\zm\_savequit_generic::validate;
    a.capture = scripts\zm\_savequit_generic::capture;
    a.restore = scripts\zm\_savequit_generic::restore;
    a.plan_world = scripts\zm\_savequit_ccube::plan_world;
    a.capture_power = scripts\zm\_savequit_ccube_power::capture;
    // Quest state stays unobserved here: keep the core-only retention of it.
    a.core_only = 1;
    scripts\zm\_savequit_adapters::register_adapter(a);
    scripts\zm\_savequit_core::snapshot_debris();
    rt.ccube_registered = 1;
    return 1;
}

// The core validation runs plan_world below, read-only: a malformed
// ccube.power payload is refused there, by the format's own rule, before the
// first mutation.

// The core-only plan minus `map-extension-absent`, plus the power decision.
// Every omission is declared here, before the first mutation.
plan_world(plan, state, player, adapter)
{
    plan.survival = 0;
    plan.has_power = 0;
    plan.replay_power = 0;
    plan.has_craftables = 0;
    asset = scripts\zm\_savequit_store::string(state, "map");
    plan.map = asset;
    // Quests, the Iron Man parts and the rest of the map's own state.
    scripts\zm\_savequit_generic::add_unsupported(plan, "map-private-state-unobserved:" + asset);
    if (!isdefined(scripts\zm\_savequit_generic::plan_payloads(plan, state))) return undefined;
    power = scripts\zm\_savequit_json::at(state, "power");
    // generic.switch (an older save, or an unobservable build at capture):
    // an empty extension plan hands power to the core switch, as before.
    if (!scripts\zm\_savequit_ccube_format::is_power(power))
    {
        plan.power = scripts\zm\_savequit_json::obj();
        return plan;
    }
    o = scripts\zm\_savequit_ccube_format::parse(power);
    if (!isdefined(o)) return scripts\zm\_savequit_restore::restore_fail(level.sq_error);
    plan.power = power;
    plan.has_power = 1;
    return scripts\zm\_savequit_ccube_power::plan(plan, o, asset);
}
