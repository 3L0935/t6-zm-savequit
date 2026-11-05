// Isolated registration experiment, not production dispatch.
main() {}
init() { level thread core_entry(); }
core_entry()
{
    if (getdvar("sq_loader_order") == "extension-first") wait 1;
    install("core-init");
    wait 5;
    level.sq_loader_sealed = 1;
    logprint("SQLOADER barrier count=" + level.sq_loader_count + " invalid=" + level.sq_loader_invalid + "\n");
    wait 3;
    logprint("SQLOADER continued count=" + level.sq_loader_count + " invalid=" + level.sq_loader_invalid + "\n");
}
install(caller)
{
    if (!isdefined(level.sq_loader_installed))
    {
        level.sq_loader_installed = 1;
        level.sq_loader_sealed = 0;
        level.sq_loader_count = 0;
        level.sq_loader_invalid = 0;
        level.sq_loader_id = "";
        level.sq_loader_owner = "";
        logprint("SQLOADER installed by=" + caller + "\n");
    }
    logprint("SQLOADER init=" + caller + "\n");
}
register(id, owner, api)
{
    if (level.sq_loader_sealed)
    {
        logprint("SQLOADER reject=late id=" + id + "\n");
        return;
    }
    if (api != 1)
    {
        level.sq_loader_invalid = 1;
        logprint("SQLOADER reject=api id=" + id + "\n");
        return;
    }
    if (level.sq_loader_id == id || level.sq_loader_owner == owner)
    {
        level.sq_loader_invalid = 1;
        logprint("SQLOADER reject=conflict id=" + id + " owner=" + owner + "\n");
        return;
    }
    level.sq_loader_id = id;
    level.sq_loader_owner = owner;
    level.sq_loader_count++;
    logprint("SQLOADER registered id=" + id + " owner=" + owner + "\n");
}
