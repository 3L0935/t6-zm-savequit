// Generic switch capability. Evidence: research/power-generic-visual-feasibility.md.
// No flag synthesis, polling, trigger impersonation or cosmetic replay.
// No stock utility include: the flag table is read directly and the only stock
// call is the qualified power primitive.
#include scripts\zm\_savequit_json;

capture()
{
    state = "unknown";
    if (isdefined(level.flag) && isdefined(level.flag["power_on"]))
    {
        state = "off";
        if (level.flag["power_on"]) state = "on";
    }
    data = obj();
    put(data, "state", str(state));
    out = obj();
    put(out, "model", str("generic.switch"));
    put(out, "version", num(1));
    put(out, "data", data);
    return out;
}

is_generic(power)
{
    if (!scripts\zm\_savequit_codec::valid("map_state", power) || power.keys.size != 3) return 0;
    if (at(power, "model").value != "generic.switch" || at(power, "version").value != "1") return 0;
    data = at(power, "data");
    if (data.keys.size != 1) return 0;
    state = at(data, "state");
    return isdefined(state) && state.kind == "string"
        && (state.value == "on" || state.value == "off" || state.value == "unknown");
}

// Called after extension planning. An extension hook or nonempty custom power
// plan owns replay; no registry entry is needed for the default capability.
plan(plan, state, adapter)
{
    plan.generic_power = 0;
    if (isdefined(adapter) && isdefined(adapter.restore_power)) return plan;
    if (isdefined(adapter) && isdefined(adapter.plan_world)
        && isdefined(plan.power) && plan.power.keys.size) return plan;
    if (isdefined(plan.power) && plan.power.keys.size && !is_generic(plan.power)) return plan;
    power = at(state, "power");
    if (!scripts\zm\_savequit_codec::valid("map_state", power))
        return scripts\zm\_savequit_restore::restore_fail("restore: bad power");
    asset = scripts\zm\_savequit_store::string(state, "map");
    plan.power_asset = asset;
    if (!is_generic(power))
    {
        name = "unknown";
        model = at(power, "model");
        if (isdefined(model) && model.kind == "string" && model.value.size) name = model.value;
        if (power.keys.size) scripts\zm\_savequit_generic::add_unsupported(plan, "power-unrecognized:" + name);
        else scripts\zm\_savequit_generic::add_unsupported(plan, "power-unobserved:" + asset);
        return plan;
    }
    desired = at(at(power, "data"), "state").value;
    if (desired == "unknown" || !(isdefined(level.flag) && isdefined(level.flag["power_on"])))
    {
        scripts\zm\_savequit_generic::add_unsupported(plan, "power-unobserved:" + asset);
        return plan;
    }
    // OFF is observation only; never turn a default-on map off.
    if (desired == "on") plan.generic_power = 1;
    return plan;
}

apply(plan)
{
    if (!isdefined(plan.generic_power) || !plan.generic_power) return;
    // Consume once, and recheck live state immediately before mutation.
    plan.generic_power = 0;
    if (!(isdefined(level.flag) && isdefined(level.flag["power_on"])))
    {
        scripts\zm\_savequit_generic::add_unsupported(plan, "power-unobserved:" + plan.power_asset);
        return;
    }
    if (level.flag["power_on"]) return;
    maps\mp\zombies\_zm_game_module::turn_power_on_and_open_doors();
    scripts\zm\_savequit_generic::add_unsupported(plan, "power-generic-flag:" + plan.power_asset);
    scripts\zm\_savequit_generic::add_unsupported(plan, "power-visual-not-replayed:" + plan.power_asset);
}
