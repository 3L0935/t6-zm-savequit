// T6 Save & Quit — hook installation.
//
// `main.gsc` calls arm() from its init() and starts the three engine loops there.
// Everything here is plain function chaining so it can be executed offline
// (tools/lib/gsc_offline.js); no `thread`, `waittill` or `wait` appears in this
// file, which keeps the wired contract testable without a VM.
//
// Hook bindings, with their evidence (research/integration-seams.md):
//   - `level.initial_round_wait_func`  `_zm.gsc:3397-3401`, synchronous, proven to
//     hold the round driver on the Android port (research/round-gate-android.md).
//   - `between_round_over`             `_zm.gsc:3527-3528`, after `round_number++`
//     (3508) and before the next round's spawner (3459).
//   - `end_game`                       `_zm.gsc:4295/4308` and the checkforalldead
//     site; a reviveable down never emits it. The stock menu quit emits it too,
//     which final_death() discriminates with level.host_ended_game.

#include scripts\zm\_savequit_diag;

// Arm the hooks when the installer is present, whatever the launch intent: the
// in-game panel (SPEC §3.2) may decide the intent after init, and every seam
// re-checks active() at call time. Without the installer marker, nothing is
// chained and no thread is started, so an uninstalled copy is the stock level.
// Returns 1 when the hooks are in place.
arm()
{
    // Opt-in latency timeline (tools/probe/android-latency): inert unless
    // sq_latency_gate was armed before the level loaded.
    scripts\zm\_savequit_latency::arm();
    if (isdefined( level.sq_armed )) return level.sq_armed;
    level.sq_armed = 0;
    scripts\zm\_savequit_integration::install();
    scripts\zm\_savequit_adapters::register_flusher( scripts\zm\_savequit_main::sq_flush );
    if (!scripts\zm\_savequit_integration::available())
    {
        note( "main: inert (no installer)" );
        return 0;
    }

    scripts\zm\_savequit_transit::register();
    scripts\zm\_savequit_provider::register();

    // Chain, never replace: the map's own wait callback still runs, then the
    // restore seam, before the round driver resumes. The question is asked
    // before that callback so the intro blackscreen is not dead time in front of
    // it (see sq_map_start_hold).
    level.sq_previous_round_wait = level.initial_round_wait_func;
    level.initial_round_wait_func = scripts\zm\_savequit_main::sq_map_start_hold;

    // The launch dvar is consumed now that install() has cached it. A later
    // manual launch from the stock menu cannot inherit it; an in-game decision
    // goes through integration::set_intent() instead.
    setdvar( "sq_intent", "" );

    level.sq_armed = 1;
    note( "main: armed " + scripts\zm\_savequit_integration::target() );
    return 1;
}

sq_map_start_hold()
{
    scripts\zm\_savequit_latency::gate_enter();
    player = scripts\zm\_savequit_players::sq_first_player();
    if (isdefined(player))
    {
        level.sq_gate_origin = player.origin;
        level.sq_gate_angles = player.angles;
        level.sq_gate_started = gettime();
        // The gate holds the player's controls but not the TranZit sleepers that
        // stand in the bus-depot spawn: without this, a restore into that spot
        // dies while the panel is open. Stock builtins, used the same way by
        // _zm_chugabud.gsc. Cleared below, before the gate returns.
        player enableinvulnerability();
        level.sq_gate_protected = 1;
    }
    // Ask before the map's own wait callback runs. On TranZit that callback is
    // only `flag_wait("initial_blackscreen_passed")` (zm_transit.gsc:2035), so
    // asking first stops the intro blackscreen from being dead time in front of
    // the panel. The callback still runs before map_start() and the replay still
    // happens after it, so the restore order is unchanged. The player already
    // exists here: this callback is called from round_think after the level
    // spawned him.
    scripts\zm\_savequit_provider::hold_choice();
    previous = level.sq_previous_round_wait;
    if (isdefined( previous )) [[previous]]();
    result = scripts\zm\_savequit_integration::map_start();
    scripts\zm\_savequit_latency::restore_end();
    // A resume replays into the world: keep the protection 20 s past the gate so
    // a restore onto the TranZit sleepers cannot kill the player before he can
    // move (round starts are not a place to die). A new game restores nothing:
    // release at once. sq_gate_release_tick() ends the window.
    if (isdefined(level.sq_gate_protected))
    {
        rt = scripts\zm\_savequit_integration::install();
        if (rt.intent == "resume") level.sq_gate_protected_until = gettime() + 20000;
        else
        {
            guard = scripts\zm\_savequit_players::sq_first_player();
            if (isdefined(guard)) guard disableinvulnerability();
            level.sq_gate_protected = undefined;
        }
    }
    rt = level.sq_runtime;
    if (isdefined(rt.transit_gate_diagnostic)) note(rt.transit_gate_diagnostic);
    // Observers must not mistake an entered gate for a completed replay: the
    // restore adapter may yield before map_start returns.
    level.sq_map_start_complete = 1;
    scripts\zm\_savequit_latency::gate_exit();
    return result;
}

// Called every tick from the entry loop: ends the post-resume protection.
sq_gate_release_tick()
{
    released = 0;
    if (isdefined(level.sq_gate_protected) && isdefined(level.sq_gate_protected_until)
        && gettime() >= level.sq_gate_protected_until)
    {
        guard = scripts\zm\_savequit_players::sq_first_player();
        if (isdefined(guard)) guard disableinvulnerability();
        level.sq_gate_protected = undefined;
        level.sq_gate_protected_until = undefined;
        released = 1;
    }
    // The boundary window outlives the write: the game freezes for a while after
    // the save is published, and a death on lava inside that freeze is exactly
    // what the protection has to cover.
    if (isdefined(level.sq_boundary_protected) && isdefined(level.sq_boundary_protected_until)
        && gettime() >= level.sq_boundary_protected_until)
    {
        who = scripts\zm\_savequit_players::sq_first_player();
        if (isdefined(who)) who disableinvulnerability();
        level.sq_boundary_protected = undefined;
        level.sq_boundary_protected_until = undefined;
        released = 1;
    }
    return released;
}

sq_on_round_boundary()
{
    return sq_on_round_boundary_write( sq_on_round_boundary_begin() );
}

// First half: raise the phase banner and the protection. main.gsc draws the
// banner for one frame, then calls the second half, so the line is on screen
// before the write freezes the engine instead of appearing behind the stall.
sq_on_round_boundary_begin()
{
    // Writing a save must not be a death sentence: on a lava map the player can
    // die inside the write/flush window, and the pending save is what protects
    // him. Protection is only added when the gate does not already hold one.
    player = scripts\zm\_savequit_players::sq_first_player();
    protected_now = 0;
    if (isdefined(player) && !isdefined(level.sq_gate_protected) && !isdefined(level.sq_boundary_protected))
    {
        player enableinvulnerability();
        level.sq_boundary_protected = 1;
        protected_now = 1;
    }
    // A far deadline while the write runs: the banner must not vanish behind the
    // freeze, and game time does not advance there anyway. The real deadline is
    // set once the write returns.
    scripts\zm\_savequit_hud::status(player, "SAVING...", "saving", gettime() + 600000);
    return protected_now;
}

sq_on_round_boundary_write(protected_now)
{
    result = scripts\zm\_savequit_integration::round_boundary();
    // Hold the protection past the write: the freeze that follows is when a
    // lava death lands.
    if (protected_now) level.sq_boundary_protected_until = gettime() + 10000;
    if (isdefined(level.sq_status_until))
        level.sq_status_until = gettime() + scripts\zm\_savequit_integration::save_hold_ms();
    // A refused save publishes its red notice immediately; the banner must not
    // stay above it.
    if (!result) scripts\zm\_savequit_hud::status_clear(scripts\zm\_savequit_players::sq_first_player());
    return result;
}

sq_on_end_game()
{
    // Close anything still drawn before the lifecycle destroys the save, so an
    // open panel can never survive into the next level's HUD.
    scripts\zm\_savequit_provider::provider_shutdown();
    return scripts\zm\_savequit_integration::final_death();
}

// PC only: the proven PC route flushes archived dvars with `writeconfig`
// (research/plutonium-gsc-api.md). The port has no flush call; its engine writes
// dirty archived dvars itself (research/android-port.md).
sq_flush()
{
    if (scripts\zm\_savequit_integration::target() != "pc") return 0;
    cmdexec( "writeconfig" );
    return 1;
}
