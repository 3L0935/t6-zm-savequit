// Door planning and replay, separated from the general restore transaction.
#include scripts\zm\_savequit_ids;

// Replay the open side of the stock sequence without toggling an open door.
restore_doors(plan, player)
{
    for (i = 0; i < plan.doors.size; i++)
    {
        ent = plan.doors[i];
        id = scripts\zm\_savequit_ids::entity_id(ent);
        triggers = getentarray(ent.target, "target");
        if (!isdefined(triggers) || !triggers.size)
        {
            plan.report.skipped[plan.report.skipped.size] = "door-trigger-missing:" + id;
            continue;
        }
        for (j = 0; j < triggers.size; j++) triggers[j] common_scripts\utility::trigger_off();
        for (j = 0; j < triggers.size; j++)
        {
            trig = triggers[j];
            trig.has_been_opened = 1;
            trig._door_open = 1;
            trig notify("door_opened");
        }
        for (j = 0; j < triggers.size; j++)
        {
            trig = triggers[j];
            if (!isdefined(trig.script_flag)) continue;
            flags = strtok(trig.script_flag, ",");
            for (k = 0; k < flags.size; k++)
            {
                common_scripts\utility::flag_set(flags[k]);
            }
        }
        for (j = 0; j < ent.doors.size; j++) activate_door_model(ent.doors[j]);
        if (!isdefined(ent._door_open) || ent._door_open != 1 || !isdefined(ent.has_been_opened) || ent.has_been_opened != 1)
            plan.report.skipped[plan.report.skipped.size] = "door-readback:" + id;
        else plan.report.restored[plan.report.restored.size] = "door:" + id;
    }
}

door_model_supported(model)
{
    if (!isdefined(model) || !isdefined(model.classname)) return 0;
    if (model.classname != "script_model" && model.classname != "script_brushmodel") return 0;
    if (isdefined(model.script_noteworthy) && model.script_noteworthy == "clip") return 1;
    if (!isdefined(model.script_string)) return 0;
    if (model.script_string == "clip") return 1;
    if (model.script_string == "rotate") return isdefined(model.script_angles);
    if (model.script_string == "move" || model.script_string == "slide_apart")
        return isdefined(model.script_vector) && isdefined(model.origin);
    return 0;
}

activate_door_model(model)
{
    model.door_moving = 1;
    model notsolid();
    if (model.classname == "script_brushmodel") model connectpaths();
    if (isdefined(model.script_noteworthy) && model.script_noteworthy == "clip") return;
    if (model.script_string == "clip") return;
    time = 1;
    if (isdefined(model.script_transition_time)) time = model.script_transition_time;
    if (model.script_string == "rotate") model rotateto(model.script_angles, time, 0, 0);
    else if (time >= 0.5) model moveto(door_destination(model.origin, model.script_vector), time, time * 0.25, time * 0.25);
    else model moveto(door_destination(model.origin, model.script_vector), time);
}

door_destination(origin, vector)
{
    return (origin[0] + vector[0], origin[1] + vector[1], origin[2] + vector[2]);
}

// Doors are saved per trigger but replayed once per target group. The
// group is handled once; a saved id that no live entity matches is reported.
resolve_doors(saved, plan)
{
    out = [];
    matched = [];
    handled = [];
    ents = getentarray("zombie_door", "targetname");
    if (isdefined(ents))
    {
        for (i = 0; i < ents.size; i++)
        {
            ent = ents[i];
            id = scripts\zm\_savequit_ids::entity_id(ent);
            if (!isdefined(id) || !id.size) continue;
            found = 0;
            for (j = 0; j < saved.size; j++)
            {
                variants = scripts\zm\_savequit_ids::legacy_id_variants(saved[j]);
                if (!scripts\zm\_savequit_ids::string_in(variants, id)) continue;
                // An exact live identity wins over a shifted candidate.
                if (id != saved[j])
                {
                    exact = 0;
                    for (n = 0; n < ents.size; n++)
                        if (scripts\zm\_savequit_ids::entity_id(ents[n]) == saved[j]) exact = 1;
                    if (exact) continue;
                }
                matched[matched.size] = saved[j];
                found = 1;
            }
            if (!found) continue;
            target = "";
            if (isdefined(ent.target) && ent.target.size) target = ent.target;
            if (scripts\zm\_savequit_ids::string_in(handled, target)) continue;
            handled[handled.size] = target;
            if (isdefined(ent._door_open) && ent._door_open == 1)
            {
                plan.report.restored[plan.report.restored.size] = "door-already-open:" + id;
                continue;
            }
            if (!isdefined(ent.target) || !isdefined(ent.doors) || !ent.doors.size)
            {
                plan.report.skipped[plan.report.skipped.size] = "door-model-missing:" + id;
                continue;
            }
            supported = 1;
            for (j = 0; j < ent.doors.size; j++)
            {
                model = ent.doors[j];
                if (!door_model_supported(model))
                {
                    kind = "missing";
                    if (isdefined(model) && isdefined(model.script_string)) kind = model.script_string;
                    plan.report.skipped[plan.report.skipped.size] = "door-model-unsupported:" + id + ":" + kind;
                    supported = 0;
                }
            }
            if (!supported) continue;
            out[out.size] = ent;
        }
    }
    for (i = 0; i < saved.size; i++)
        if (!scripts\zm\_savequit_ids::string_in(matched, saved[i]))
            plan.report.skipped[plan.report.skipped.size] = "door:" + saved[i];
    return out;
}
