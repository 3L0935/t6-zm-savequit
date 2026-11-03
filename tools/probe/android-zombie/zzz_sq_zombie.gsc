// Disposable TranZit lab probe; no production save keys or hooks.
main() {}

init()
{
    level thread sq_zombie_probe();
}

sq_zombie_probe()
{
    if (getdvar("sq_zombie_gate") != "arm") return;
    setdvar("sq_zombie_stage", "waiting");
    while (!isdefined(level.round_number) || level.round_number < 1)
        wait 0.05;
    wait 2;
    actors = getaiarray("axis");
    sq_zombie_list("class", getentarray("zombie", "classname"));
    sq_zombie_list("target", getentarray("zombie", "targetname"));
    sq_zombie_list("axis", actors);
    // An operator must identify the classname before explicitly enabling deletion.
    setdvar("sq_zombie_stage", "select");
    while (getdvar("sq_zombie_gate") == "arm") wait 0.1;
    if (getdvar("sq_zombie_gate") != "delete")
    {
        setdvar("sq_zombie_stage", "cancelled");
        return;
    }
    selected = getdvar("sq_zombie_filter");
    if (selected == "")
    {
        setdvar("sq_zombie_stage", "missingfilter");
        return;
    }
    // "none" explicitly selects only the exact zombie filters.
    setdvar("sq_zombie_stage", "deleting");
    byclass = getentarray("zombie", "classname");
    bytarget = getentarray("zombie", "targetname");
    actors = getaiarray("axis");
    alternate = sq_zombie_alternate(actors, selected);
    sq_zombie_list("selected", alternate);
    sq_zombie_sample(0, byclass.size, bytarget.size, actors.size, alternate.size);
    // delete() invalidates overlapping references, so each entity is deleted once.
    deleted = sq_zombie_delete(byclass);
    deleted += sq_zombie_delete(bytarget);
    deleted += sq_zombie_delete(alternate);
    setdvar("sq_zombie_deleted", "" + deleted);
    logprint("SQZOMBIE filter=" + selected + " deleted=" + deleted + "\n");
    setdvar("sq_zombie_stage", "sampling");
    for (seconds = 1; seconds <= 60; seconds++)
    {
        wait 1;
        byclass = getentarray("zombie", "classname");
        bytarget = getentarray("zombie", "targetname");
        actors = getaiarray("axis");
        alternate = sq_zombie_alternate(actors, selected);
        sq_zombie_sample(seconds, byclass.size, bytarget.size, actors.size, alternate.size);
    }
    setdvar("sq_zombie_stage", "finished");
}

sq_zombie_alternate(actors, selected)
{
    result = [];
    if (selected == "none") return result;
    for (i = 0; i < actors.size; i++)
    {
        ent = actors[i];
        if (isdefined(ent) && isdefined(ent.classname) && ent.classname == selected)
            result[result.size] = ent;
    }
    return result;
}

sq_zombie_delete(ents)
{
    deleted = 0;
    for (i = 0; i < ents.size; i++)
    {
        if (!isdefined(ents[i])) continue;
        ents[i] delete();
        deleted++;
    }
    return deleted;
}

sq_zombie_sample(seconds, class_count, target_count, actor_count, alternate_count)
{
    setdvar("sq_zombie_class", "" + class_count);
    setdvar("sq_zombie_target", "" + target_count);
    setdvar("sq_zombie_actors", "" + actor_count);
    setdvar("sq_zombie_selected", "" + alternate_count);
    setdvar("sq_zombie_round", "" + level.round_number);
    setdvar("sq_zombie_seconds", "" + seconds);
    logprint("SQZOMBIE sec=" + seconds + " round=" + level.round_number
        + " class=" + class_count + " target=" + target_count + " axis=" + actor_count
        + " selected=" + alternate_count + "\n");
}

sq_zombie_list(filter, ents)
{
    for (i = 0; i < ents.size; i++)
    {
        ent = ents[i];
        if (!isdefined(ent)) continue;
        classname = "<undefined>";
        targetname = "<undefined>";
        if (isdefined(ent.classname)) classname = ent.classname;
        if (isdefined(ent.targetname)) targetname = ent.targetname;
        logprint("SQZOMBIE candidate filter=" + filter + " index=" + i
            + " classname=" + classname + " targetname=" + targetname + "\n");
    }
}
