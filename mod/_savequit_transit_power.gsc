// TranZit only. Stock source references and offline limits:
// research/transit-power-replay.md. Never assign stock power/build flags.
state_name()
{
    power = scripts\zm\_savequit_transit::live_power();
    if (!isdefined(power)) return undefined;
    data = scripts\zm\_savequit_json::at(power, "data");
    return scripts\zm\_savequit_json::at(data, "state").value;
}

stub()
{
    if (!isdefined(level.buildable_stubs)) return undefined;
    for (i = 0; i < level.buildable_stubs.size; i++)
        if (level.buildable_stubs[i].equipname == "powerswitch")
            return level.buildable_stubs[i];
    return undefined;
}

preflight(desired, current, who)
{
    if (desired == current) return 1;
    if (desired == "unbuilt") return fail("cannot unbuild live power");
    // Initial round logic and buildable setup run on other threads. Bounded
    // wait for their stock registrations, without releasing the round driver.
    for (attempt = 0; attempt < 100; attempt++)
    {
        target = stub();
        if (isdefined(target) && isdefined(target.buildablezone)) break;
        wait 0.05;
    }
    if (!isdefined(target) || !isdefined(target.buildablezone))
        return fail("missing powerswitch buildablezone");
    zone = target.buildablezone;
    if (!isdefined(zone.pieces) || zone.pieces.size != 3)
        return fail("missing powerswitch pieces");
    if (isdefined(who maps\mp\zombies\_zm_buildables::player_get_buildable_piece(zone.buildable_slot)))
        return fail("occupied buildable slot");
    for (i = 0; i < zone.pieces.size; i++)
    {
        piece = zone.pieces[i];
        if (!isdefined(piece) || piece.buildablename != "powerswitch" || !isdefined(piece.modelname))
            return fail("invalid powerswitch piece");
        if (!isdefined(getent("powerswitch_" + piece.modelname, "targetname")))
            return fail("missing powerswitch model");
    }
    if (!isdefined(getent("powerswitch_buildable_trigger_power", "targetname")))
        return fail("missing power trigger");
    if (current == "unbuilt")
    {
        // Stock elecswitchbuildable links hand to lever, then executes only
        // hide calls before wait_for_buildable. No intervening script wait.
        // Observe that stock milestone BEFORE emitting powerswitch_built.
        hand = getent("powerswitch_p6_zm_buildable_pswitch_hand", "targetname");
        lever = getent("powerswitch_p6_zm_buildable_pswitch_lever", "targetname");
        for (attempt = 0; attempt < 100; attempt++)
        {
            if (hand islinkedto(lever)) return 1;
            wait 0.05;
        }
        return fail("power build listener not ready");
    }
    return 1;
}

replay(power, who)
{
    if (!power.keys.size) return 1;
    model = scripts\zm\_savequit_json::at(power, "model");
    revision = scripts\zm\_savequit_json::at(power, "version");
    if (model.value == "transit.always_on" && revision.value == "1")
        return scripts\zm\_savequit_transit::validate_power(power);
    if (model.value != "transit.switch" || revision.value != "1") return fail("power model changed");
    data = scripts\zm\_savequit_json::at(power, "data");
    desired = scripts\zm\_savequit_json::at(data, "state").value;
    current = state_name();
    if (desired == current) return 1;
    if (!preflight(desired, current, who)) return 0;
    target = stub();
    zone = target.buildablezone;
    if (current == "unbuilt")
    {
        for (i = 0; i < zone.pieces.size; i++)
        {
            piece = zone.pieces[i];
            if (isdefined(piece.built) && piece.built) continue;
            who maps\mp\zombies\_zm_buildables::player_take_piece(piece);
            target maps\mp\zombies\_zm_buildables::onuseplantobjectuts(who);
            who maps\mp\zombies\_zm_buildables::player_build(zone);
        }
        if (state_name() != "built_off") return fail("craft readback failed");
        scripts\zm\_savequit_diag::note("transit: power crafted, off");
        // Let electricswitch consume powerswitch_built and enter its input wait.
        wait 0.1;
    }
    if (state_name() == desired) return 1; // built_off never defaults to on.
    trigger = getent("powerswitch_buildable_trigger_power", "targetname");
    trigger notify("trigger", who);
    // Stock powerevent runs for 30 seconds, plus switch rotation (0.3s).
    for (attempt = 0; attempt < 800; attempt++)
    {
        wait 0.05;
        if (isdefined(level.power_event_in_progress) && level.power_event_in_progress) continue;
        if (state_name() == desired)
        {
            scripts\zm\_savequit_diag::note("transit: power replayed " + desired);
            return 1;
        }
    }
    return fail("switch readback timeout");
}

fail(reason)
{
    return scripts\zm\_savequit_diag::fail("transit: power replay: " + reason);
}
