// zm_ccube_u_waw power: observe the map's private build chain, replay only its
// finished end state.
//
// Design (read in place, not restated): research/power-replay-generic.md,
// Q2, Q3 and Q4, card t_d4da7f85. Map script references below are to the
// gsc-tool decompilation of the phone's map zone (T6 PC-format bytecode, not
// developer source), digests in that report:
//   _power_build.gsc   main 9-18, lets_build 20-40, power_ready 42-61,
//                      build_part 63-115;
//   _waw2bo2_compat.gsc waw_enable_trigger 162-168, power_bridge 176-205,
//                      power_bridge_bo2_to_waw 217-223.
//
// The map's power is a three-part build (panel, handle, wire) plus a lever
// (`turn_power_on`), which sets the WaW flag `electricity_on`; the map's bridge
// then sets the BO2 `power_on`. The generic switch only ever set `power_on`.
//
// Policy (design Q4): a fresh build is left alone; a finished and pulled build
// is replayed as its end state, without a trigger event or a player; anything
// else is named and never half-applied. The mod never calls a map script: it is
// loaded on every map, so each step mirrors the effect with builtins and the
// stock `enable_trigger` that the map's own wrapper calls.

// adapter.capture_power. Falls back to the generic switch when the map does
// not expose the measured build (another revision of the map, a script that
// has not run): the core path then behaves exactly as on any map.
capture()
{
    o = observe();
    if (!isdefined(o)) return scripts\zm\_savequit_power::capture();
    node = scripts\zm\_savequit_ccube_format::build(o);
    if (!isdefined(node)) return scripts\zm\_savequit_power::capture();
    return node;
}

// State reads only, no wait. Undefined when a required piece of the chain is
// unobservable; the reason goes to the diagnostic journal.
observe()
{
    if (!isdefined(level.power_build)) return unobservable("power_build");
    if (level.power_build < 0 || level.power_build > 3) return unobservable("power_build range");
    lever = named("handle_build");
    if (!isdefined(lever)) return unobservable("handle_build");
    if (!isdefined(level.flag) || !isdefined(level.flag["electricity_on"]) || !isdefined(level.flag["power_on"]))
        return unobservable("flags");
    o = spawnstruct();
    o.counter = level.power_build;
    names = scripts\zm\_savequit_ccube_format::parts();
    for (i = 0; i < names.size; i++)
        scripts\zm\_savequit_ccube_format::set_part(o, names[i], part_state(names[i]));
    o.switch_state = trigger_state(named("turn_power_on"), "pulled", "locked", "ready");
    o.lever = lever.origin;
    o.cage = cages().size;
    o.arm = trigger_state(named("pick_arm_r_trig"), "taken", "locked", "open");
    o.electricity_on = flag_bit("electricity_on");
    o.power_on = flag_bit("power_on");
    return o;
}

// build_part deletes the pick trigger at pickup (70) and the place trigger at
// placement (98).
part_state(name)
{
    if (isdefined(named(name + "_pick_trig"))) return "floor";
    if (isdefined(named(name + "_build_trig"))) return "carried";
    return "placed";
}

// Deleted, disabled by the stock helper (`.disabled == 1`), or usable.
trigger_state(t, gone, disabled, usable)
{
    if (!isdefined(t)) return gone;
    if (isdefined(t.disabled) && t.disabled) return disabled;
    return usable;
}

// The ONE replay decision. "fresh" and "complete" are the two supported
// end states; "ironman" names a pulled build whose Iron Man arm was taken
// (quest state this extension does not observe). Anything else is partial
// and the result is the field of the first guard that failed (`counter`,
// `parts`, `switch`, `cage`, `arm`, `flags`), which plan() names as
// `ccube-power-partial:<field>`: the template switch (`electricity_on`
// without a pulled lever) and every combination the map cannot produce
// (a pulled lever needs counter 3 and three placed parts, power_ready 42-61)
// are refused by name, one guard per line so each one is mutable alone.
classify(o)
{
    if (o.switch_state == "pulled")
    {
        if (o.counter != 3) return "counter";
        if (!all_parts(o, "placed")) return "parts";
        if (o.cage != 0) return "cage";
        if (!o.electricity_on || !o.power_on) return "flags";
        if (o.arm == "open") return "complete";
        if (o.arm == "taken") return "ironman";
        return "arm";
    }
    if (o.counter != 0) return "counter";
    if (!all_parts(o, "floor")) return "parts";
    if (o.switch_state != "locked") return "switch";
    if (o.cage == 0) return "cage";
    if (o.arm != "locked") return "arm";
    if (o.electricity_on || o.power_on) return "flags";
    return "fresh";
}

all_parts(o, value)
{
    names = scripts\zm\_savequit_ccube_format::parts();
    for (i = 0; i < names.size; i++)
        if (scripts\zm\_savequit_ccube_format::part_of(o, names[i]) != value) return 0;
    return 1;
}

// Planning, before the first mutation: the named omissions land in the
// pre-apply warning. Only "complete" installs the replay hook that the core
// power slot runs (_savequit_power::apply).
plan(plan, o, asset)
{
    plan.power_asset = asset;
    kind = classify(o);
    if (kind == "fresh") return plan;
    if (kind == "complete")
    {
        plan.replay_power = 1;
        plan.ccube_power = o;
        plan.extension_power = scripts\zm\_savequit_ccube_power::apply;
        return plan;
    }
    if (kind == "ironman")
    {
        scripts\zm\_savequit_diag::note("ccube: power ironman: " + describe(o));
        scripts\zm\_savequit_generic::add_unsupported(plan, "ccube-ironman-unobserved");
        return plan;
    }
    scripts\zm\_savequit_diag::note("ccube: power partial (" + kind + "): " + describe(o));
    scripts\zm\_savequit_generic::add_unsupported(plan, "ccube-power-partial:" + kind);
    return plan;
}

describe(o)
{
    return "counter " + o.counter + ", parts " + o.panel + "/" + o.handle + "/" + o.wire
        + ", switch " + o.switch_state + ", cage " + o.cage + ", arm " + o.arm
        + ", electricity_on " + o.electricity_on + ", power_on " + o.power_on;
}

// The core power slot, irreversible phase. A failed preflight mutates nothing
// of the build and keeps the functional flag every map gets
// (_savequit_power::switch_on); a failed readback is named, never a silent
// success. Returns 1 only after the readback.
apply(plan)
{
    o = plan.ccube_power;
    reason = preflight(o);
    if (reason.size)
    {
        scripts\zm\_savequit_diag::note("ccube: power not ready: " + reason);
        scripts\zm\_savequit_generic::add_unsupported(plan, "ccube-power-not-ready:" + reason);
        scripts\zm\_savequit_power::switch_on(plan);
        return 0;
    }
    replay(o);
    miss = readback(o);
    if (miss.size)
    {
        scripts\zm\_savequit_diag::note("ccube: power readback failed: " + miss);
        scripts\zm\_savequit_generic::add_unsupported(plan, "ccube-power-readback-failed:" + miss);
        return 0;
    }
    scripts\zm\_savequit_restore::report_entry(plan.report, "power");
    scripts\zm\_savequit_diag::note("ccube: power replayed");
    return 1;
}

// Read-only; "" when the fresh build is in place and every listener is parked.
// build_part's prologue (66-67) disables each place trigger, then lets_build
// disables the arm trigger (38-39), all after `all_players_connected` (22).
// Until then a late prologue would hide a part the replay just showed: bounded
// wait, the same listener-readiness idea as TranZit's islinkedto check.
preflight(o)
{
    for (attempt = 0; attempt < 100; attempt++)
    {
        if (listeners_ready()) break;
        wait 0.05;
    }
    if (!listeners_ready()) return "listeners";
    if (!isdefined(level.power_build) || level.power_build != 0) return "counter";
    names = scripts\zm\_savequit_ccube_format::parts();
    for (i = 0; i < names.size; i++)
    {
        if (!isdefined(named(names[i] + "_pick_trig")) || !isdefined(named(names[i] + "_pick"))
            || !isdefined(named(names[i] + "_build")))
            return "part " + names[i];
    }
    if (trigger_state(named("turn_power_on"), "pulled", "locked", "ready") != "locked") return "switch";
    // The saved lever is the live one after its 9-unit pull (power_ready 53).
    // Anything farther is not this map's lever: never teleport it.
    lever = named("handle_build");
    if (!isdefined(lever) || distancesquared(lever.origin, o.lever) > 256) return "lever";
    if (!isdefined(level.flag) || !isdefined(level.flag["electricity_on"]) || !isdefined(level.flag["power_on"]))
        return "flags";
    if (level.flag["electricity_on"] || level.flag["power_on"]) return "power-on";
    return "";
}

listeners_ready()
{
    names = scripts\zm\_savequit_ccube_format::parts();
    for (i = 0; i < names.size; i++)
        if (trigger_state(named(names[i] + "_build_trig"), "gone", "disabled", "usable") != "disabled") return 0;
    return trigger_state(named("pick_arm_r_trig"), "gone", "disabled", "usable") == "disabled";
}

// The end state of build_part (70-71, 98, 102-103) for each part, then of
// power_ready (52-60), then its flag (54) so the map's bridge runs its own
// full tail and sets `power_on`. power_ready() itself is never threaded: it
// would enable and wait on the switch this deletes.
replay(o)
{
    names = scripts\zm\_savequit_ccube_format::parts();
    for (i = 0; i < names.size; i++)
    {
        delete_named(names[i] + "_pick_trig");
        delete_named(names[i] + "_pick");
        delete_named(names[i] + "_build_trig");
        model = named(names[i] + "_build");
        model show();
    }
    level.power_build = 3;
    delete_named("turn_power_on");
    lever = named("handle_build");
    lever.origin = o.lever;
    cage = cages();
    for (i = 0; i < cage.size; i++) cage[i] delete();
    // waw_enable_trigger: stock enable_trigger, plus show() on a trigger_use.
    arm = named("pick_arm_r_trig");
    arm maps\mp\zombies\_zm_utility::enable_trigger();
    if (isdefined(arm.classname) && arm.classname == "trigger_use") arm show();
    common_scripts\utility::flag_set("electricity_on");
}

// Bounded: the bridge waits five network frames before `power_on`
// (power_bridge 183-201). "" when every field reads back, else the first miss.
readback(o)
{
    for (attempt = 0; attempt < 40; attempt++)
    {
        miss = missing(o);
        if (!miss.size) return "";
        wait 0.05;
    }
    return missing(o);
}

missing(o)
{
    if (!level.flag["electricity_on"]) return "electricity_on";
    if (!level.flag["power_on"]) return "power_on";
    if (!isdefined(level.power_build) || level.power_build != 3) return "counter";
    if (isdefined(named("turn_power_on"))) return "switch";
    if (cages().size) return "cage";
    names = scripts\zm\_savequit_ccube_format::parts();
    for (i = 0; i < names.size; i++)
        if (isdefined(named(names[i] + "_pick_trig"))) return "part " + names[i];
    lever = named("handle_build");
    if (!isdefined(lever) || distancesquared(lever.origin, o.lever) > 0.25) return "lever";
    if (trigger_state(named("pick_arm_r_trig"), "taken", "locked", "open") != "open") return "arm";
    return "";
}

named(name)
{
    return getent(name, "targetname");
}

delete_named(name)
{
    e = named(name);
    if (isdefined(e)) e delete();
}

cages()
{
    out = getentarray("spawn_part_cage", "targetname");
    if (!isdefined(out)) out = [];
    return out;
}

flag_bit(name)
{
    if (level.flag[name]) return 1;
    return 0;
}

unobservable(reason)
{
    scripts\zm\_savequit_diag::note("ccube: power unobservable: " + reason);
    return undefined;
}
