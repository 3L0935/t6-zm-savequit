// Opt-in isolated trials. No map callbacks or save slots are modified.
main() {}

init()
{
    level thread sq_gf_probe();
}

sq_gf_probe()
{
    wait 5;
    // The operator must establish capability before enabling this script.
    if (getdvar("sq_gf_enable") != "guest-table-verified")
        return;
    trial = getdvar("sq_gf_case");
    setdvar("sq_gf_stage", "started_" + trial);
    if (trial == "stock")
    {
        value = getfunction("maps/mp/zm_transit_sq", "builable_built_custom_func");
        setdvar("sq_gf_stock", "" + isdefined(value));
    }
    else if (trial == "module")
    {
        value = getfunction("maps/mp/zzz_sq_missing_module_02044552", "sq_missing_export_02044552");
        setdvar("sq_gf_missing_module", "" + isdefined(value));
    }
    else if (trial == "function")
    {
        value = getfunction("maps/mp/zm_transit_sq", "sq_missing_export_02044552");
        setdvar("sq_gf_missing_function", "" + isdefined(value));
    }
    // One launch for the three non-fatal trials: a missing-path lookup that
    // turns out fatal would otherwise lose the earlier answers with the crash.
    else if (trial == "safe")
    {
        value = getfunction("maps/mp/zm_transit_sq", "builable_built_custom_func");
        setdvar("sq_gf_stock", "" + isdefined(value));
        setdvar("sq_gf_stage", "safe_stock");
        first = getfunction("maps/mp/zm_transit_sq", "builable_built_custom_func");
        setdvar("sq_gf_first", "" + isdefined(first));
        second = getfunction("maps/mp/zm_transit_sq", "builable_built_custom_func");
        setdvar("sq_gf_second", "" + isdefined(second));
        if (isdefined(first) && isdefined(second))
        {
            setdvar("sq_gf_equal", "" + (first == second));
            setdvar("sq_gf_unequal", "" + (first != second));
        }
        setdvar("sq_gf_stage", "safe_equal");
        setdvar("sq_gf_hook", "" + isdefined(level.buildable_built_custom_func));
        if (isdefined(level.buildable_built_custom_func))
        {
            value = getfunction("maps/mp/zm_transit_sq", "builable_built_custom_func");
            setdvar("sq_gf_hook_resolved", "" + isdefined(value));
            if (isdefined(value))
            {
                setdvar("sq_gf_hook_equal", "" + (value == level.buildable_built_custom_func));
                setdvar("sq_gf_hook_unequal", "" + (value != level.buildable_built_custom_func));
            }
        }
        setdvar("sq_gf_stage", "safe_returned");
        return;
    }
    else if (trial == "equal")
    {
        first = getfunction("maps/mp/zm_transit_sq", "builable_built_custom_func");
        setdvar("sq_gf_first", "" + isdefined(first));
        second = getfunction("maps/mp/zm_transit_sq", "builable_built_custom_func");
        setdvar("sq_gf_second", "" + isdefined(second));
        if (isdefined(first) && isdefined(second))
        {
            setdvar("sq_gf_equal", "" + (first == second));
            setdvar("sq_gf_unequal", "" + (first != second));
        }
    }
    else if (trial == "hook")
    {
        setdvar("sq_gf_hook", "" + isdefined(level.buildable_built_custom_func));
        if (isdefined(level.buildable_built_custom_func))
        {
            value = getfunction("maps/mp/zm_transit_sq", "builable_built_custom_func");
            setdvar("sq_gf_hook_resolved", "" + isdefined(value));
            if (isdefined(value))
            {
                setdvar("sq_gf_hook_equal", "" + (value == level.buildable_built_custom_func));
                setdvar("sq_gf_hook_unequal", "" + (value != level.buildable_built_custom_func));
            }
        }
    }
    else
    {
        setdvar("sq_gf_stage", "invalid_case");
        return;
    }
    setdvar("sq_gf_stage", "returned_" + trial);
}
