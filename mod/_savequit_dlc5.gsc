// DLC5 (Zombies Declassified) extension: one adapter, the nine rows of
// _savequit_dlc5_rows.
//
// The nine maps share the stock power primitive, stock doors and no buildables
// (research/adapter-families.md §2.2, D1-D4), so the adapter is the mandatory
// core adapter with one hook swapped in: plan_world names what the row lists
// and, when the save says ON, installs the power slot hook below instead of the
// generic switch. Validation, capture (generic.switch v1, unchanged), restore,
// rollback, doors and position are the core's own functions.
//
// The base is never doubled. The stock primitive runs at most once from here,
// through _savequit_power::primitive, and only on a "primitive" row; a "flags"
// row sets the flags its switch sets and lets the map's own listener run the
// primitive; an "auto" row replays nothing, the map runs it itself at
// start_zombie_round_logic. A row then adds only what its switch thread does
// after `trigger` (the tail), read back before `power` is claimed restored.
//
// What no row covers falls back to the generic core and is named there: a
// DLC5 asset launched with a tuple no registry row matches (another gametype)
// gets `refused:dlc5:<asset>` from the registry family table.
// Design and evidence: research/dlc5-adapter.md.

register()
{
    asset = scripts\zm\_savequit_integration::map_key();
    if (!isdefined(scripts\zm\_savequit_dlc5_rows::row_for(asset))) return 0;
    rt = scripts\zm\_savequit_integration::install();
    if (isdefined(rt.dlc5_registered)) return 1;
    a = spawnstruct();
    a.map = asset;
    a.validate = scripts\zm\_savequit_generic::validate;
    a.capture = scripts\zm\_savequit_generic::capture;
    a.restore = scripts\zm\_savequit_generic::restore;
    a.plan_world = scripts\zm\_savequit_dlc5::plan_world;
    // Quests, boxes and the entities each row names stay unobserved.
    a.core_only = 1;
    scripts\zm\_savequit_adapters::register_adapter(a);
    scripts\zm\_savequit_core::snapshot_debris();
    rt.dlc5_registered = 1;
    return 1;
}

// The core-only plan minus `map-extension-absent`, plus the row. Every
// omission is declared here, before the first mutation.
plan_world(plan, state, player, adapter)
{
    plan.survival = 0;
    plan.has_power = 0;
    plan.replay_power = 0;
    plan.has_craftables = 0;
    asset = scripts\zm\_savequit_store::string(state, "map");
    plan.map = asset;
    row = scripts\zm\_savequit_dlc5_rows::row_for(asset);
    if (!isdefined(row)) return scripts\zm\_savequit_restore::restore_fail("restore: dlc5 row absent for " + asset);
    unsupported(plan, "map-private-state-unobserved:" + asset);
    names = scripts\zm\_savequit_dlc5_rows::list(row.entities);
    for (i = 0; i < names.size; i++)
        unsupported(plan, "dlc5-private-state-unobserved:" + asset + ":" + names[i]);
    if (row.machines == "random") unsupported(plan, "dlc5-machine-layout-redrawn:" + asset);
    if (!isdefined(scripts\zm\_savequit_generic::plan_payloads(plan, state))) return undefined;

    // Anything but a well-formed saved ON goes to the core switch unchanged:
    // OFF is observation only, unknown and foreign models are named there.
    power = scripts\zm\_savequit_json::at(state, "power");
    plan.power = scripts\zm\_savequit_json::obj();
    if (!scripts\zm\_savequit_power::is_generic(power)) return plan;
    desired = scripts\zm\_savequit_json::at(scripts\zm\_savequit_json::at(power, "data"), "state").value;
    if (desired != "on") return plan;
    // From here the row owns power: a nonempty plan.power keeps the core
    // switch out (_savequit_power::plan).
    plan.power = power;
    plan.power_asset = asset;
    if (row.power == "auto")
    {
        unsupported(plan, "dlc5-power-automatic:" + asset);
        return plan;
    }
    plan.has_power = 1;
    plan.replay_power = 1;
    plan.dlc5_row = row;
    plan.extension_power = scripts\zm\_savequit_dlc5::apply;
    return plan;
}

// The core power slot, irreversible phase. Returns 1 only after the readback.
apply(plan)
{
    row = plan.dlc5_row;
    asset = plan.power_asset;
    if (!isdefined(level.flag) || !isdefined(level.flag["power_on"]))
    {
        scripts\zm\_savequit_power::switch_on(plan);
        return 0;
    }
    // Something already ran the base this session: completing a tail on top
    // of it could replay what its own thread did. Named, nothing mutated.
    if (level.flag["power_on"])
    {
        scripts\zm\_savequit_diag::note("dlc5: power already on, row not replayed (" + asset + ")");
        unsupported(plan, "dlc5-power-live-on:" + asset);
        return 0;
    }
    // The row's own mechanism is unavailable (another revision of the map):
    // keep the functional flag every map gets, named by the core switch.
    miss = power_ready(row);
    if (miss.size)
    {
        scripts\zm\_savequit_diag::note("dlc5: power not ready: " + miss + " (" + asset + ")");
        unsupported(plan, "dlc5-power-not-ready:" + asset + ":" + miss);
        scripts\zm\_savequit_power::switch_on(plan);
        return 0;
    }
    // The tail is checked whole before anything runs; a missing target skips
    // the whole tail, never half of it, and power still comes on.
    miss = preflight(row);
    run_power(row);
    if (miss.size)
    {
        scripts\zm\_savequit_diag::note("dlc5: tail not ready: " + miss + " (" + asset + ")");
        unsupported(plan, "dlc5-tail-not-ready:" + asset + ":" + miss);
        return 0;
    }
    run(row);
    miss = readback(row);
    if (miss.size)
    {
        scripts\zm\_savequit_diag::note("dlc5: readback failed: " + miss + " (" + asset + ")");
        unsupported(plan, "dlc5-tail-readback-failed:" + asset + ":" + miss);
        return 0;
    }
    scripts\zm\_savequit_restore::report_entry(plan.report, "power");
    if (row.cosmetic.size) unsupported(plan, "dlc5-cosmetic-not-replayed:" + asset);
    scripts\zm\_savequit_diag::note("dlc5: power replayed (" + asset + ")");
    return 1;
}

// "" when the row's power mechanism can run, else what is missing.
power_ready(row)
{
    if (row.power == "primitive") return "";
    if (row.power != "flags") return "power " + row.power;
    flags = scripts\zm\_savequit_dlc5_rows::list(row.flags);
    if (!flags.size) return "flags";
    for (i = 0; i < flags.size; i++)
        if (!flag_known(flags[i])) return "flag " + flags[i];
    return "";
}

// The base, once: the stock primitive, or the switch's own flags.
run_power(row)
{
    if (row.power == "primitive")
    {
        scripts\zm\_savequit_power::primitive();
        return;
    }
    flags = scripts\zm\_savequit_dlc5_rows::list(row.flags);
    for (i = 0; i < flags.size; i++)
    {
        common_scripts\utility::flag_set(flags[i]);
    }
}

// Read-only: "" when every target of the tail exists, else the first op
// whose target is missing.
preflight(row)
{
    ops = scripts\zm\_savequit_dlc5_rows::list(row.tail);
    for (i = 0; i < ops.size; i++)
    {
        w = strtok(ops[i], " ");
        if (w[0] == "delete" && !isdefined(getent(w[1], "targetname"))) return ops[i];
        if (w[0] == "flag" && !flag_known(w[1])) return ops[i];
        if (w[0] == "available" && !entities(w[1]).size) return ops[i];
        if (w[0] == "connect" && !(zone(w[1]) && zone(w[2]))) return ops[i];
    }
    return "";
}

// The tail, in the order of the map's switch thread. Each op mirrors one
// statement of that thread with a builtin or the stock helper it calls.
run(row)
{
    ops = scripts\zm\_savequit_dlc5_rows::list(row.tail);
    for (i = 0; i < ops.size; i++)
    {
        w = strtok(ops[i], " ");
        if (w[0] == "delete")
        {
            e = getent(w[1], "targetname");
            e delete();
        }
        else if (w[0] == "notify")
        {
            level notify(w[1]);
        }
        else if (w[0] == "flag")
        {
            common_scripts\utility::flag_set(w[1]);
        }
        else if (w[0] == "frame")
        {
            wait 0.05;
        }
        else if (w[0] == "exploder")
        {
            maps\mp\_utility::exploder(int(w[1]));
        }
        else if (w[0] == "connect")
        {
            maps\mp\zombies\_zm_zonemgr::connect_zones(w[1], w[2], int(w[3]));
        }
        else if (w[0] == "available")
        {
            traps = entities(w[1]);
            for (j = 0; j < traps.size; j++) traps[j].is_available = 1;
        }
        else if (w[0] == "unbump")
        {
            bumps = entities("audio_bump_trigger");
            for (j = 0; j < bumps.size; j++)
                if (isdefined(bumps[j].script_label) && bumps[j].script_label == w[1])
                    bumps[j].script_activated = 0;
        }
    }
}

// Bounded: a "flags" row's listener raises power_on after its own waits
// (Shangri-La rotates both levers, then waits one second). "" when every
// readable effect is in place, else the first miss. notify, frame and
// exploder have no readable effect and are not claimed.
readback(row)
{
    for (attempt = 0; attempt < 80; attempt++)
    {
        miss = missing(row);
        if (!miss.size) return "";
        wait 0.05;
    }
    return missing(row);
}

missing(row)
{
    if (!level.flag["power_on"]) return "power_on";
    if (row.power == "flags")
    {
        flags = scripts\zm\_savequit_dlc5_rows::list(row.flags);
        for (i = 0; i < flags.size; i++)
            if (!flag_on(flags[i])) return "flag " + flags[i];
        // The row set those flags itself (Five's is power_on): only the stock
        // primitive writes this field (_zm_game_module.gsc:122), so it proves
        // the map's own listener ran it.
        if (!isdefined(level.power_local_doors_globally) || !level.power_local_doors_globally)
            return "power_local_doors_globally";
    }
    ops = scripts\zm\_savequit_dlc5_rows::list(row.tail);
    for (i = 0; i < ops.size; i++)
    {
        w = strtok(ops[i], " ");
        if (w[0] == "delete" && isdefined(getent(w[1], "targetname"))) return ops[i];
        if (w[0] == "flag" && !flag_on(w[1])) return ops[i];
        if (w[0] == "connect" && !linked(w[1], w[2], int(w[3]))) return ops[i];
        if (w[0] == "available")
        {
            traps = entities(w[1]);
            for (j = 0; j < traps.size; j++)
                if (!isdefined(traps[j].is_available) || traps[j].is_available != 1) return ops[i];
        }
        if (w[0] == "unbump")
        {
            bumps = entities("audio_bump_trigger");
            for (j = 0; j < bumps.size; j++)
                if (isdefined(bumps[j].script_label) && bumps[j].script_label == w[1]
                    && (!isdefined(bumps[j].script_activated) || bumps[j].script_activated != 0))
                    return ops[i];
        }
    }
    return "";
}

// connect_zones (_zm_zonemgr.gsc:626-650) enables both zones and creates the
// missing adjacency entries with is_connected = 1.
linked(a, b, one_way)
{
    if (!zone(a) || !zone(b)) return 0;
    if (!level.zones[a].is_enabled || !level.zones[b].is_enabled) return 0;
    if (!edge(a, b)) return 0;
    if (!one_way && !edge(b, a)) return 0;
    return 1;
}

edge(a, b)
{
    adjacent = level.zones[a].adjacent_zones;
    if (!isdefined(adjacent) || !isdefined(adjacent[b])) return 0;
    return isdefined(adjacent[b].is_connected) && adjacent[b].is_connected;
}

flag_known(name)
{
    return isdefined(level.flag) && isdefined(level.flag[name]);
}

flag_on(name)
{
    if (!flag_known(name)) return 0;
    return level.flag[name];
}

zone(name)
{
    return isdefined(level.zones) && isdefined(level.zones[name]);
}

entities(name)
{
    out = getentarray(name, "targetname");
    if (!isdefined(out)) out = [];
    return out;
}

unsupported(plan, key)
{
    scripts\zm\_savequit_generic::add_unsupported(plan, key);
}
