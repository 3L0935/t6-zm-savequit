// Round-gate integration: hold the round driver, replay the save, release.
//
// The proven synchronous hold on both targets is level.initial_round_wait_func,
// called by round_think before the round setup and the spawner
// (_zm.gsc:3400-3401; Android Town probe, research/round-gate-android.md). It is
// chained to any callback the map installed, never replaced.
//
// The hook is installed from main.gsc at map init. "resume" is only requested by
// the map-start intent surface (or an explicit probe); a fresh run installs
// nothing and the stock driver runs untouched.
#include scripts\zm\_savequit_store;
#include scripts\zm\_savequit_restore;
#include scripts\zm\_savequit_adapters;
#include scripts\zm\_savequit_players;

// Idempotent. A later "resume" request upgrades a "fresh" install, so the order
// in which the mod entry and a probe run does not matter.
install(mode)
{
    if (!isdefined(level.sq_resume_mode) || mode == "resume") level.sq_resume_mode = mode;
    if (isdefined(level.sq_resume_installed)) return 1;
    level.sq_resume_installed = 1;
    level.sq_resume_previous = level.initial_round_wait_func;
    level.initial_round_wait_func = ::sq_initial_wait;
    return 1;
}

sq_initial_wait()
{
    // The map's own callback runs first: its initialization must precede replay.
    if (isdefined(level.sq_resume_previous)) [[level.sq_resume_previous]]();
    if (level.sq_resume_mode != "resume") return;

    player = sq_first_player();
    if (!isdefined(player))
    {
        level.sq_restore_error = "restore: no player";
        return;
    }

    scripts\zm\_savequit_provider::resume_if_saved();
    scripts\zm\_savequit_provider::hold_choice();
    rt = scripts\zm\_savequit_integration::install();
    if (rt.intent != "resume")
    {
        scripts\zm\_savequit_integration::map_start();
        return;
    }

    map = getdvar("mapname");
    // Replay requires the current registry: an older revision is refused here,
    // before the first write, instead of loading with fields it never saved.
    state = scripts\zm\_savequit_store::read_restore(map);
    if (!isdefined(state))
    {
        level.sq_restore_error = level.sq_error;
        return;
    }

    report = scripts\zm\_savequit_restore::restore_state(state, player,
        scripts\zm\_savequit_adapters::replay_adapter(map));
    if (!isdefined(report))
    {
        // The plan was refused: nothing was applied, so the session continues as
        // a fresh run from round 1. Never resume on a half-applied state.
        level.sq_restore_error = level.sq_error;
        return;
    }

    level.sq_restore_report = report;
    level.sq_restored = 1;
}
