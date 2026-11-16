// Origins (zm_tomb) generator replay: the `restore_power` of _savequit_tomb.
//
// Design: research/tomb-generators-staffs.md §4.2-4.3. Order, inside the core
// power slot (before doors and debris, _savequit_restore::apply_core_world):
//   1. `lost` first: flag generator_lost_to_recapture_zombies before the
//      sixth generator completes, so pack_a_punch_enable never notifies
//      all_zones_captured_none_lost for a run that lost one (:316-317);
//   2. each saved generator, in payload order: the stock transition
//      set_player_controlled_area (:1362-1367: flags, HUD, crystal, smoke,
//      captured count, machine and box unlock, PaP anim count), then the
//      progress fields and the two clientfields dev-only
//      debug_set_generator_active sets (:1991-1999), then one network frame;
//   3. Pack-a-Punch readback when six are held: the stock pack_a_punch_think
//      thread raises power_on itself (:298-318). No direct trigger_on, no
//      direct power_on, never the stock power primitive;
//   4. machine readback: every perk machine, random perk machine and box of a
//      replayed zone unlocked, of every other zone still locked.
// From step 1 the replay is irreversible (rt.restore_irreversible): a failed
// readback is named `tomb-replay-readback:<what>` and ends terminal.
//
// The stock transition is resolved with getfunction, never a qualified
// reference (see _savequit_tomb.gsc header).

stock_capture()
{
    return getfunction("maps/mp/zm_tomb_capture_zones", "set_player_controlled_area");
}

// Core power slot hook (plan.extension_power). Returns 1 after the readback;
// otherwise names the failure in the skipped list, which the core restore
// turns into a terminal failure (_savequit_generic::restore).
apply(plan)
{
    if (restore_power(undefined, plan.power))
    {
        // The staff slots the plan lent to the stock pickups are back, so the
        // core's final readback checks them with their ammo.
        scripts\zm\_savequit_tomb_staffs_replay::unstrip(plan);
        scripts\zm\_savequit_restore::report_entry(plan.report, "power");
        scripts\zm\_savequit_diag::note("origins: generators replayed (" + plan.tomb_world.generators.size + ")");
        return 1;
    }
    label = level.sq_error;
    if (getsubstr(label, 0, 9) == "origins: ") label = getsubstr(label, 9, label.size);
    scripts\zm\_savequit_diag::note("origins: " + label);
    plan.report.skipped[plan.report.skipped.size] = label;
    return 0;
}

// The replay of one tomb.world payload. Returns 1, or 0 with level.sq_error.
restore_power(player, power)
{
    world = scripts\zm\_savequit_tomb_format::parse(power);
    if (!isdefined(world)) return 0;
    transition = stock_capture();
    if (!isdefined(transition))
    {
        level.sq_error = "origins: tomb-replay-world-not-fresh:set_player_controlled_area";
        return 0;
    }
    rt = scripts\zm\_savequit_integration::install();
    rt.restore_irreversible = 1;
    // Staff parts, gems and crafts first: the church part's one-shot thread
    // must be defused before a replayed church capture reaches it
    // (_savequit_tomb_staffs_replay, design §9 step 3 of tomb-staffs-s2.md).
    if (!scripts\zm\_savequit_tomb_staffs_replay::build(world, player)) return 0;
    if (world.lost)
    {
        common_scripts\utility::flag_set("generator_lost_to_recapture_zombies");
    }
    for (i = 0; i < world.generators.size; i++)
        replay_generator(world.generators[i], transition);
    if (world.generators.size == 6 && !wait_pap())
    {
        level.sq_error = "origins: tomb-replay-readback:pap";
        return 0;
    }
    miss = machines_error(world.generators);
    if (miss.size)
    {
        level.sq_error = "origins: tomb-replay-readback:" + miss;
        return 0;
    }
    // The world beyond the generators: records, chamber door, gramophone
    // placement, crypt zone, discs and the Panzer cadence (_savequit_tomb_world,
    // design §4 and §7). Same slot, before the core doors and debris.
    if (!scripts\zm\_savequit_tomb_world::apply_world_state(world, player)) return 0;
    // Milestones, charger, upgraded and held staff, after the discs settled
    // (_savequit_tomb_staffs_charger), then one readback of every staff row
    // through the capture's own classifier.
    if (!scripts\zm\_savequit_tomb_staffs_charger::upgrade(world, player)) return 0;
    detail = scripts\zm\_savequit_tomb_staffs_replay::readback(world, player);
    if (detail.size)
    {
        level.sq_error = "origins: tomb-staff-readback:" + detail;
        return 0;
    }
    return 1;
}

replay_generator(name, transition)
{
    zone = level.zone_capture.zones[name];
    zone [[transition]]();
    zone.n_current_progress = 100;
    zone.n_last_progress = 100;
    // generator_state_power_up (:1887-1890) and the progress bar (:1508).
    codesetworldclientfield("state_" + name, 2);
    codesetworldclientfield(name, 1.0);
    // wait_network_frame without remote clients (_zm_utility.gsc:3717-3728).
    wait 0.1;
}

// Bounded: pack_a_punch_think wakes on all_zones_captured and raises power_on
// in pack_a_punch_enable (:298-318).
wait_pap()
{
    for (attempt = 0; attempt < 80; attempt++)
    {
        if (on("power_on") && on("all_zones_captured")) return 1;
        wait 0.05;
    }
    return 0;
}

on(name)
{
    return isdefined(level.flag) && isdefined(level.flag[name]) && level.flag[name];
}

// "" when every zone reads back its saved ownership and the lock state of its
// machines and boxes (enable_*/disable_*_in_zone, :410-485), else the first
// zone that does not.
machines_error(held)
{
    names = scripts\zm\_savequit_tomb_format::names();
    for (i = 0; i < names.size; i++)
    {
        want = 0;
        for (j = 0; j < held.size; j++)
            if (held[j] == names[i]) want = 1;
        name = names[i];
        zone = level.zone_capture.zones[name];
        owned = isdefined(zone.ent_flag["player_controlled"]) && zone.ent_flag["player_controlled"];
        if (owned != want) return name;
        locked = 1 - want;
        if (isdefined(zone.perk_machines))
        {
            keys = getarraykeys(zone.perk_machines);
            for (k = 0; k < keys.size; k++)
            {
                key = keys[k];
                if (!same_lock(zone.perk_machines[key], locked)) return name;
            }
        }
        if (isdefined(zone.perk_machines_random))
            for (k = 0; k < zone.perk_machines_random.size; k++)
                if (!same_lock(zone.perk_machines_random[k], locked)) return name;
        if (isdefined(zone.mystery_boxes))
            for (k = 0; k < zone.mystery_boxes.size; k++)
                if (!same_lock(zone.mystery_boxes[k], locked)) return name;
    }
    return "";
}

same_lock(machine, locked)
{
    return isdefined(machine) && isdefined(machine.is_locked) && machine.is_locked == locked;
}
