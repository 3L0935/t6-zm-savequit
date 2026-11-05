// Laboratory only: replacefunc semantics on the Android guest (T6Requiem).
//
// One cold Nuketown solo launch per case. The probe writes only declared
// sq_rf_* laboratory dvars, never a save-pool key and never game state. It is
// inert unless sq_rf_gate is "arm" and the reset token is fresh; without the
// arm key nothing below runs, including main().
//
// No PrintLine / println / iprintln: they are reported to crash the port, and
// every observation here is an archived dvar read from players/config_zm.cfg.
// No Plutonium-only builtin other than replacefunc/getfunction is referenced:
// the guest rejects the whole script at load on an unresolved name.
//
// Target (PC x86 stock source, SHA-256 2228824b...):
//   artifacts/map-compatibility/source/zm_nuked_patch/maps/mp/zm_nuked_perks.gsc
//   zm_nuked.gsc:126 launches init_nuked_perks, then :169 launches
//   perks_from_the_sky, whose first statement is `level thread turn_perks_on()`.
//   turn_perks_on() waits 3 s, then calls turn_power_on_and_open_doors(), whose
//   first two statements set level.local_doors_stay_open and
//   level.power_local_doors_globally
//   (zm_transit_dr_patch/maps/mp/zombies/_zm_game_module.gsc:121-122).
// Those two fields are assigned nowhere else in the extracted trees, and
// turn_perks_on is their only Nuketown path: together they identify this body.
// level.flag["power_on"] is NOT a valid observable here: zm_nuked_standard.gsc:21
// also sets it from the map gamemode, independently of turn_perks_on, so it
// reads 1 even when the body never ran. It stays a secondary, non-discriminating
// key.

#include common_scripts\utility;

main()
{
    if (getdvar("sq_rf_gate") != "arm") return;
    if (getdvar("sq_rf_when") != "main") return;
    if (getdvar("sq_rf_main") != "") return;
    setdvar("sq_rf_main", "1");
    if (!sq_rf_fresh())
    {
        setdvar("sq_rf_repeat", "1");
        return;
    }
    setdvar("sq_rf_probe_run", getdvar("sq_rf_run"));
    sq_rf_install();
}

init()
{
    if (getdvar("sq_rf_gate") != "arm") return;
    if (getdvar("sq_rf_init") != "") return;
    setdvar("sq_rf_init", "1");
    when = getdvar("sq_rf_when");
    if (when == "main")
    {
        // main() either installed (probe_run set) or refused a stale run
        // (repeat set). Only the second case must not touch result keys.
        if (getdvar("sq_rf_repeat") != "") return;
        if (getdvar("sq_rf_probe_run") == "")
        {
            // The port never called main() for this loose script. The monitor
            // still records the stock baseline, which stays interpretable.
            setdvar("sq_rf_stage", "main_not_called");
        }
        level thread sq_rf_monitor();
        return;
    }
    if (when != "init" && when != "late")
    {
        setdvar("sq_rf_stage", "invalid_when");
        return;
    }
    if (!sq_rf_fresh())
    {
        setdvar("sq_rf_repeat", "1");
        return;
    }
    setdvar("sq_rf_probe_run", getdvar("sq_rf_run"));
    if (when == "late")
        level thread sq_rf_late();
    else
        sq_rf_install();
    level thread sq_rf_monitor();
}

// The fresh-run guard: the token must be present and no result key may hold a
// value. A forgotten reset therefore refuses instead of mixing two launches.
sq_rf_fresh()
{
    if (getdvar("sq_rf_run") == "") return 0;
    if (getdvar("sq_rf_probe_run") != "") return 0;
    keys = [];
    keys[keys.size] = "stage"; keys[keys.size] = "found";
    keys[keys.size] = "hit"; keys[keys.size] = "calls";
    keys[keys.size] = "recursion"; keys[keys.size] = "delegate";
    keys[keys.size] = "utility"; keys[keys.size] = "power";
    keys[keys.size] = "doors";
    keys[keys.size] = "calls_final"; keys[keys.size] = "ms";
    keys[keys.size] = "done";
    for (i = 0; i < keys.size; i++)
        if (getdvar("sq_rf_" + keys[i]) != "") return 0;
    return 1;
}

// Install may run from main(), before the gametype has started. Only the two
// saved-original cases touch a level field, and each one stamps a stage first
// so a level-context failure is distinguishable from a refused replacement.
sq_rf_install()
{
    mode = getdvar("sq_rf_mode");
    if (mode == "control")
    {
        setdvar("sq_rf_stage", "control");
        return;
    }
    if (mode == "utility")
    {
        setdvar("sq_rf_stage", "installing_utility");
        replacefunc( common_scripts\utility::flag_set, ::sq_rf_flag_set );
        setdvar("sq_rf_stage", "installed_utility");
        return;
    }
    if (mode == "missing")
    {
        // Failure mode of a target that does not resolve: the lookup is proven
        // non-fatal on this build; the replacement call is the experiment.
        setdvar("sq_rf_stage", "lookup_missing");
        original = getfunction( "maps/mp/zm_nuked_perks", "sq_rf_no_such_export" );
        setdvar("sq_rf_found", "" + isdefined(original));
        setdvar("sq_rf_stage", "replacing_missing");
        replacefunc( original, ::sq_rf_replacement );
        setdvar("sq_rf_stage", "installed_missing");
        return;
    }
    if (mode == "qual_nodelegate" || mode == "qual_saved")
    {
        if (mode == "qual_saved")
        {
            original = getfunction( "maps/mp/zm_nuked_perks", "turn_perks_on" );
            setdvar("sq_rf_found", "" + isdefined(original));
            setdvar("sq_rf_stage", "capture_original");
            level.sq_rf_original = original;
        }
        setdvar("sq_rf_stage", "installing_qual");
        replacefunc( maps\mp\zm_nuked_perks::turn_perks_on, ::sq_rf_replacement );
        setdvar("sq_rf_stage", "installed_qual");
        return;
    }
    if (mode == "getfn_saved")
    {
        setdvar("sq_rf_stage", "lookup");
        original = getfunction( "maps/mp/zm_nuked_perks", "turn_perks_on" );
        setdvar("sq_rf_found", "" + isdefined(original));
        if (!isdefined(original))
        {
            setdvar("sq_rf_stage", "not_found");
            return;
        }
        setdvar("sq_rf_stage", "capture_original");
        level.sq_rf_original = original;
        setdvar("sq_rf_stage", "installing_getfn");
        replacefunc( original, ::sq_rf_replacement );
        setdvar("sq_rf_stage", "installed_getfn");
        return;
    }
    setdvar("sq_rf_stage", "invalid_mode");
}

// Replacement for turn_perks_on (no arguments, one level thread). The counter
// plus the depth guard make a detoured saved original observable instead of an
// infinite recursion: at depth 3 it returns without delegating again.
sq_rf_replacement()
{
    if (!isdefined(level.sq_rf_calls)) level.sq_rf_calls = 0;
    level.sq_rf_calls++;
    setdvar("sq_rf_calls", "" + level.sq_rf_calls);
    setdvar("sq_rf_hit", getdvar("sq_rf_run"));
    if (level.sq_rf_calls > 2)
    {
        setdvar("sq_rf_recursion", "1");
        return;
    }
    mode = getdvar("sq_rf_mode");
    if (mode != "qual_saved" && mode != "getfn_saved") return;
    if (!isdefined(level.sq_rf_original))
    {
        setdvar("sq_rf_delegate", "no_original");
        return;
    }
    setdvar("sq_rf_delegate", "entered");
    [[ level.sq_rf_original ]]();
    setdvar("sq_rf_delegate", "returned");
}

// Replacement for common_scripts/utility::flag_set (one string argument).
// It reimplements the three statements instead of calling the replaced name,
// so the count proves redirection without depending on delegation semantics.
sq_rf_flag_set( flagname )
{
    if (!isdefined(level.sq_rf_flags)) level.sq_rf_flags = 0;
    level.sq_rf_flags++;
    setdvar("sq_rf_utility", "" + level.sq_rf_flags);
    level.flag[flagname] = 1;
    level notify( flagname );
    set_trigger_flag_permissions( flagname );
}

// Late install: the stock call already started at map main, so an accepted
// replacement that never hits measures the ordering constraint directly.
sq_rf_late()
{
    wait 5;
    setdvar("sq_rf_stage", "late_installing");
    replacefunc( maps\mp\zm_nuked_perks::turn_perks_on, ::sq_rf_replacement );
    setdvar("sq_rf_stage", "late_installed");
}

sq_rf_monitor()
{
    setdvar("sq_rf_done", "running");
    // turn_perks_on waits 3 s, then the original body sets the two door fields.
    // 12 s leaves room for a slow map start while staying inside one
    // inter-round window.
    wait 12;
    stay_open = 0;
    global_doors = 0;
    if (isdefined(level.local_doors_stay_open) && level.local_doors_stay_open) stay_open = 1;
    if (isdefined(level.power_local_doors_globally) && level.power_local_doors_globally) global_doors = 1;
    // 1 only when both fields of turn_power_on_and_open_doors are set: this, not
    // power_on, is the effect that only the original body can produce.
    setdvar("sq_rf_doors", "" + (stay_open * global_doors));
    power = 0;
    if (isdefined(level.flag))
    {
        if (isdefined(level.flag["power_on"])) power = level.flag["power_on"];
    }
    // Secondary and non-discriminating: zm_nuked_standard.gsc:21 sets power_on
    // from the map gamemode, so it reads 1 in every Nuketown run.
    setdvar("sq_rf_power", "" + power);
    calls = 0;
    if (isdefined(level.sq_rf_calls)) calls = level.sq_rf_calls;
    setdvar("sq_rf_calls_final", "" + calls);
    setdvar("sq_rf_ms", "" + gettime());
    setdvar("sq_rf_done", "done");
}
