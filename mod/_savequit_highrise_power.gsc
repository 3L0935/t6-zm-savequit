// Die Rise power: wake the stock switch thread once, never impersonate it.
//
// Stock (PC x86 GSC, research/die-rise-step2-design.md Q1): zm_highrise.gsc:243
// threads electric_switch(), which waits on `use_elec_switch` for "trigger"
// (:1119), then hides the prompt, turns the lever, plays its sounds and FX,
// notifies electric_door, clientnotifies power_on, sets flag power_on and
// swaps the exploders (:1120-1139). The flag drives the _zm_power cascade that
// powers every machine one network frame apart (_zm_power.gsc:43-51,365-396).
// Die Rise never turns power off (no flag_clear in the map tree).
//
// So the replay is ONE argument-less notify on the stock trigger (no user: the
// handler skips its VO, :1125-1126), then a bounded readback. No flag write, no
// turn_power_on_and_open_doors, no clientfield, no lever/FX/sound by hand.
// The flag table is read directly (never `flag_exists`, absent on the guest).

live()
{
    if (!isdefined(level.flag) || !isdefined(level.flag["power_on"])) return undefined;
    if (level.flag["power_on"]) return "on";
    return "off";
}

// Read-only, before any mutation. desired is the saved "on"/"off".
preflight(desired)
{
    current = live();
    if (!isdefined(current)) return fail("power-unreadable");
    if (desired == current) return 1;
    if (desired == "off") return fail("power-on-unexpected");
    if (!isdefined(getent("use_elec_switch", "targetname"))) return fail("power-switch-missing");
    if (!isdefined(getent("elec_switch", "targetname"))) return fail("power-lever-missing");
    return 1;
}

// adapter.restore_power: (player, highrise.world payload). Declaring this hook
// is what keeps the generic switch capability off Die Rise
// (_savequit_power.gsc::plan). Returns 1 when the live power equals the saved
// one, 0 with level.sq_error otherwise. The notify is the irreversible
// boundary: the caller sets restore_irreversible before calling.
restore_power(who, power)
{
    world = scripts\zm\_savequit_highrise_format::parse(power);
    if (!isdefined(world)) return 0;
    if (!preflight(world.power)) return 0;
    if (live() == world.power) return 1;
    trig = getent("use_elec_switch", "targetname");
    trig notify("trigger");
    return readback();
}

// Flag first (0.3 s lever rotation, zm_highrise.gsc:1121,1129), then every
// vending trigger's powered item (_zm_power.gsc:54-74,377). Bounded; no fixed
// delay.
readback()
{
    for (attempt = 0; attempt < 200; attempt++)
    {
        wait 0.05;
        if (live() == "on" && machines_powered()) return 1;
    }
    if (live() != "on") return fail("power-readback (flag)");
    return fail("power-readback (machines)");
}

machines_powered()
{
    triggers = getentarray("zombie_vending", "targetname");
    if (!isdefined(triggers) || triggers.size != scripts\zm\_savequit_highrise_format::perks().size) return 0;
    if (!isdefined(level.powered_items)) return 0;
    for (i = 0; i < triggers.size; i++)
    {
        on = 0;
        for (j = 0; j < level.powered_items.size; j++)
        {
            item = level.powered_items[j];
            if (isdefined(item.target) && item.target == triggers[i] && isdefined(item.power) && item.power) on = 1;
        }
        if (!on) return 0;
    }
    return 1;
}

fail(reason)
{
    return scripts\zm\_savequit_diag::fail("die-rise: " + reason);
}
