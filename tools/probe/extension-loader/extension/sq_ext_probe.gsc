// Optional file: the core never references this module.
main() {}
init() { level thread extension_entry(); }
extension_entry()
{
    if (getdvar("sq_loader_order") == "core-first") wait 1;
    if (getdvar("sq_loader_case") == "late") wait 8;
    scripts\zm\zzz_sq_loader_core::install("extension-init");
    trial = getdvar("sq_loader_case");
    if (trial == "api")
        scripts\zm\zzz_sq_loader_core::register("probe", "power", 2);
    else
    {
        scripts\zm\zzz_sq_loader_core::register("probe", "power", 1);
        if (trial == "duplicate")
            scripts\zm\zzz_sq_loader_core::register("probe", "other", 1);
        if (trial == "conflict")
            scripts\zm\zzz_sq_loader_core::register("other", "power", 1);
    }
}
