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
    setdvar("sq_zombie_stage", "deleting");
    byclass = getentarray("zombie", "classname");
    bytarget = getentarray("zombie", "targetname");
    actors = getaiarray("axis");
    sq_zombie_sample(0, byclass.size, bytarget.size, actors.size);
    sq_zombie_list("class", byclass);
    sq_zombie_list("target", bytarget);
    sq_zombie_list("axis", actors);

    // Arrays may overlap. Delete each entity at most once.
    deleted = 0;
    for (i = 0; i < byclass.size; i++)
    {
        if (isdefined(byclass[i]))
        {
            byclass[i] delete();
            deleted++;
        }
    }
    for (i = 0; i < bytarget.size; i++)
    {
        if (isdefined(bytarget[i]))
        {
            bytarget[i] delete();
            deleted++;
        }
    }
    setdvar("sq_zombie_deleted", "" + deleted);
    logprint("SQZOMBIE deleted=" + deleted + "\n");
    setdvar("sq_zombie_stage", "sampling");
    for (seconds = 1; seconds <= 60; seconds++)
    {
        wait 1;
        byclass = getentarray("zombie", "classname");
        bytarget = getentarray("zombie", "targetname");
        actors = getaiarray("axis");
        sq_zombie_sample(seconds, byclass.size, bytarget.size, actors.size);
    }
    setdvar("sq_zombie_stage", "finished");
}

sq_zombie_sample(seconds, class_count, target_count, actor_count)
{
    setdvar("sq_zombie_class", "" + class_count);
    setdvar("sq_zombie_target", "" + target_count);
    setdvar("sq_zombie_actors", "" + actor_count);
    setdvar("sq_zombie_round", "" + level.round_number);
    setdvar("sq_zombie_seconds", "" + seconds);
    logprint("SQZOMBIE sec=" + seconds + " round=" + level.round_number
        + " class=" + class_count + " target=" + target_count + " axis=" + actor_count + "\n");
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
