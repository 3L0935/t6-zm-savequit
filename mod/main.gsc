// T6 Save & Quit — entry point and engine-hook installation.
//
// This file is deliberately small: it wires the engine's lifecycle to the
// integration module, which owns every decision. Nothing here runs when the
// installer marker is absent, so an incomplete install changes no behaviour.
//
// Hook bindings, with their evidence (see research/integration-seams.md):
//   - `level.initial_round_wait_func`  `_zm.gsc:3400-3401`, synchronous, proven
//     to hold the round driver on the Android port (research/round-gate-android.md).
//   - `between_round_over`             `_zm.gsc:3528`, after `round_number++`
//     (3508) and before the next round's spawner (3459).
//   - `end_game`                       `_zm.gsc:4295/4308/1284/1518`, the
//     match-ending notification; a reviveable down never emits it.
//
// No PrintLine, no println, no iprintln: they are reported to crash the port.

main()
{
}

init()
{
    scripts\zm\_savequit_integration::install();
    scripts\zm\_savequit_integration::register_flusher( ::sq_flush );
    if (!scripts\zm\_savequit_integration::available())
    {
        scripts\zm\_savequit_integration::note( "main: inert (no installer)" );
        return;
    }
    intent = scripts\zm\_savequit_integration::intent();
    if (intent == "none" || intent == "new_nosave")
    {
        // No saving decision for this launch: install nothing at all, so the
        // level behaves exactly like the stock one.
        scripts\zm\_savequit_integration::note( "main: inert (" + intent + ")" );
        return;
    }

    // Chain, never replace: a map-provided wait callback keeps running first,
    // then the restore seam runs just before the round driver resumes.
    level.sq_previous_round_wait = level.initial_round_wait_func;
    level.initial_round_wait_func = ::sq_map_start_hold;

    level thread sq_watch_round_boundary();
    level thread sq_watch_end_game();

    // The intent is read once by install(); clear it so a later manual launch
    // from the stock menu does not inherit it.
    setdvar( "sq_intent", "" );
}

sq_map_start_hold()
{
    previous = level.sq_previous_round_wait;
    if (isdefined( previous )) [[previous]]();
    scripts\zm\_savequit_integration::map_start();
}

sq_watch_round_boundary()
{
    level endon( "end_game" );
    for (;;)
    {
        level waittill( "between_round_over" );
        scripts\zm\_savequit_integration::round_boundary();
    }
}

sq_watch_end_game()
{
    level waittill( "end_game" );
    scripts\zm\_savequit_integration::final_death();
}

// PC only: the proven PC route flushes archived dvars with `writeconfig`
// (research/plutonium-gsc-api.md). The port has no flush call; its engine
// writes dirty archived dvars itself (research/android-port.md).
sq_flush()
{
    if (scripts\zm\_savequit_integration::target() == "port") return 0;
    cmdexec( "writeconfig" );
    return 1;
}
