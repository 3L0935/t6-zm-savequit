// Keys and context stay separate; approximate is a warning, never a skip.
note(report, key, context)
{
    if (!isdefined(report.buildables)) report.buildables = [];
    for (i = 0; i < report.buildables.size; i++)
        if (report.buildables[i].key == key && report.buildables[i].context == context) return;
    row = spawnstruct(); row.key = key; row.context = context;
    report.buildables[report.buildables.size] = row;
    if (!scripts\zm\_savequit_ids::string_in(report.unsupported, key))
        report.unsupported[report.unsupported.size] = key;
}

label(key)
{
    if (key == "buildable-table:approximate") return "Parts restored by count; ground locations reset";
    if (key == "buildable-table:shared-instances") return "Shared parts: connected tables not restored";
    if (key == "buildable-table:missing") return "Saved table data or matching live table unavailable";
    if (key == "buildable-table:ambiguous") return "Table or part identity is ambiguous";
    if (key == "buildable-table:count-unreachable") return "Saved part count cannot be rebuilt safely";
    if (key == "buildable-table:callback-unsupported") return "Table needs an unsupported map action";
    if (key == "buildable-table:carried-unsupported") return "Carried part cannot be restored safely";
    if (key == "buildable-table:deployed-unsupported") return "Deployed equipment not restored";
    if (key == "buildable-table:deployed-watcher") return "Turbine placed; stock watcher handshake pending";
    if (key == "buildable-table:quest-unsupported") return "Buildable quest progress not restored";
    if (key == "buildable-table:power-model-mismatch") return "Saved power system differs from this map; resume refused";
    if (key == "buildable-table:power-conflict") return "Power and table state cannot be restored together; resume refused";
    return "Buildable restore failed; resume stopped";
}

warning(report)
{
    message = "Restore warnings:";
    for (i = 0; i < report.unsupported.size; i++)
    {
        key = report.unsupported[i];
        if (getsubstr(key, 0, 16) == "buildable-table:") continue;
        if (key == "nuketown-machines") message += " nuketown-machines: perk machines and Pack-a-Punch not restored (revive, sleight, doubletap, jugg, pack-a-punch)";
        else if (key == "nuketown-machine-location") message += " nuketown-machine-location: a perk machine is back at this match's drawn location, not its saved one";
        else if (key == "nuketown-machines-late") message += " nuketown-machines-late: the stock delivery ran before the save could hold it; machines it delivered keep their landing";
        else if (key == "nuketown-doors") message += " nuketown-doors: open doors not restored";
        else if (key == "nuketown-debris") message += " nuketown-debris: cleared debris not restored";
        else if (getsubstr(key, 0, 9) == "die-rise-") message += " " + key + ": " + die_rise_label(key);
        else if (getsubstr(key, 0, 25) == "doors-outside-stock-scan:")
            message += " " + key + ": " + doors_outside_label(key);
        else if (key == "offhand") message += " offhand: offhand not recorded in this save (grenades, tactical and mine left to the map)";
        else if (getsubstr(key, 0, 8) == "offhand:") message += " " + key + ": offhand item not restorable on this map";
        else if (key == "emulated-perks-unknown") message += " emulated-perks-unknown: this save predates the emulated perk record (perks this map keeps outside the engine table left to the map)";
        else if (getsubstr(key, 0, 14) == "emulated-perk-" || getsubstr(key, 0, 15) == "emulated-perks-") message += " " + key + ": emulated perks not restored";
        else if (getsubstr(key, 0, 28) == "perk-retention-not-replayed:") message += " " + key + ": Easter-egg perk retention not restored";
        else message += " " + key;
    }
    if (isdefined(report.buildables))
        for (i = 0; i < report.buildables.size; i++)
            message += " " + report.buildables[i].key + " " + label(report.buildables[i].key) + " [" + report.buildables[i].context + "]";
    for (i = 0; i < report.skipped.size; i++) message += " " + report.skipped[i];
    if (isdefined(report.retained))
        for (i = 0; i < report.retained.size; i++) message += " retained:" + report.retained[i];
    level.sq_restore_warning = message;
}

// One user-facing sentence per doors-outside-stock-scan omission (research/map-families.md §A.6). The
// count is measured on the shipped map, not estimated: 15 `add_debris_trigger`
// calls, debris_triggers.gsc:20-34 (artifacts/b2w-sample/zm_octagonal/
// gsc/source/mod/scripts/zm/).
doors_outside_label(key)
{
    if (key == "doors-outside-stock-scan:script-spawned-debris")
        return "15 script-spawned debris not replayed; they are outside every stock scan";
    return "map state not restored";
}

// One user-facing sentence per Die Rise omission (design section 4). The keys
// stay stable identifiers; this is the only place the player-facing wording
// lives.
die_rise_label(key)
{
    if (key == "die-rise-machines") return "perk machines and Pack-a-Punch assignments not restored (stock elevators redraw them)";
    if (key == "die-rise-power") return "power switch not restored";
    if (key == "die-rise-machine-layout") return "saved perk machine layout could not be replayed; machines keep this match's elevator draw";
    if (key == "die-rise-buildables") return "buildables and carried pieces not restored";
    if (key == "die-rise-pap") return "Pack-a-Punch weapon processing not restored";
    if (key == "die-rise-doors") return "open doors not restored";
    if (key == "die-rise-debris") return "cleared debris not restored";
    if (key == "die-rise-quest-state") return "quest milestones not restored";
    if (key == "die-rise-escape-pod") return "escape pod state not restored";
    if (key == "die-rise-elevator-phase") return "elevator floors and travel phase restart on stock routes";
    return "map state not restored";
}
