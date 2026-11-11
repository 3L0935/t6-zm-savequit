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
//
// SPEC §1.0 comes first: a session that is not local solo zombies arms nothing,
// starts no thread, reads no store key and writes no dvar (not even the latency
// stamp); _savequit_session logs the one reason. The check only reads, so a
// valid solo session runs the same calls in the same order as before.
arm()
{
    if (isdefined( level.sq_armed )) return level.sq_armed;
    refused = scripts\zm\_savequit_session::refusal( "init" );
    if (refused.size)
    {
        level.sq_armed = 0;
        scripts\zm\_savequit_session::report( "init", refused );
        return 0;
    }
    // Opt-in latency timeline (tools/probe/android-latency): inert unless
    // sq_latency_gate was armed before the level loaded.
    scripts\zm\_savequit_latency::arm();
    level.sq_armed = 0;
    scripts\zm\_savequit_integration::install();
    scripts\zm\_savequit_adapters::register_flusher( scripts\zm\_savequit_main::sq_flush );
    if (!scripts\zm\_savequit_integration::available())
    {
        note( "main: inert (no installer)" );
        return 0;
    }

    // Static registry v1: one exact launch tuple selects at most one extension;
    // the mandatory core fallback is always registered, so an unknown map or a
    // missing registry row is a supported installation mode. `select()` is
    // retried by `adapter()`/`map_start()` when the launch dvars are not readable
    // yet at init (research/zone-discriminant.md E1).
    scripts\zm\_savequit_registry::select();
    scripts\zm\_savequit_generic::register();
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
    // The body runs once per level. A third-party waiter that chained us and
    // that sq_gate_rechain() then wrapped calls back in here from inside our own
    // call; that nested call runs what we displaced and returns.
    if (isdefined( level.sq_gate_entered )) return sq_map_start_nested();
    level.sq_gate_entered = 1;
    // SPEC §1.0, second phase: the first point where stock has every client
    // connected, before the protection, the panel and the restore.
    refused = scripts\zm\_savequit_session::refusal( "gate" );
    if (refused.size) return sq_map_start_refused( refused );
    scripts\zm\_savequit_latency::gate_enter();
    sq_claim_rule_init();
    // The map whose stock sequences the windows yield to (_savequit_stock_yield).
    level.sq_yield_map = scripts\zm\_savequit_stock_yield::map_key(getdvar( "mapname" ));
    player = scripts\zm\_savequit_players::sq_first_player();
    if (isdefined(player))
    {
        level.sq_gate_origin = player.origin;
        level.sq_gate_angles = player.angles;
        level.sq_gate_started = gettime();
        // The gate holds the player's controls but not the stock sleepers that
        // stand in a spawn area: without this, a restore into that spot dies
        // while the panel is open. Stock builtins, used the same way by
        // _zm_chugabud.gsc. Cleared below, before the gate returns.
        player enableinvulnerability();
        level.sq_gate_protected = 1;
        // A new window starts unvoided (_savequit_status::guard_claim).
        level.sq_guard_void = undefined;
    }
    // Ask before the map's own wait callback runs. That callback can be a
    // single flag wait, so asking first stops the intro blackscreen from being
    // dead time in front of the panel. The callback still runs before
    // map_start() and the replay still happens after it, so the restore order
    // is unchanged. The player already exists here: this callback is called
    // from round_think after the level spawned him.
    scripts\zm\_savequit_integration::refresh_launch();
    if (!scripts\zm\_savequit_provider::hold_choice())
        scripts\zm\_savequit_provider::loading_decided();
    previous = level.sq_previous_round_wait;
    if (isdefined( previous )) [[previous]]();
    result = scripts\zm\_savequit_integration::map_start();
    scripts\zm\_savequit_latency::restore_end();
    // The gate returns: S1 gets its bounded end (_savequit_status::
    // load_window_end). A resume keeps 20 s, round starts are not a place to
    // die; a new game keeps the LOADED line plus the margin (elo, 2026-11-11:
    // loading/loaded is protected, a NEW GAME included). sq_gate_release_tick()
    // ends the window.
    if (isdefined(level.sq_gate_protected))
    {
        rt = scripts\zm\_savequit_integration::install();
        level.sq_gate_protected_until = scripts\zm\_savequit_status::load_window_end(gettime(),
            rt.intent == "resume");
    }
    rt = level.sq_runtime;
    // Observers must not mistake an entered gate for a completed replay: the
    // restore adapter may yield before map_start returns.
    level.sq_map_start_complete = 1;
    scripts\zm\_savequit_latency::gate_exit();
    return result;
}

// The indicator's display rule for this level (_savequit_status::claim_rule,
// research/invulnerability-paths.md §3), read once at the gate: the map and the
// gametype do not change inside a level, and every mod window opens at or after
// the gate. Until then the rule is undefined, which claims nothing.
sq_claim_rule_init()
{
    level.sq_claim_rule = scripts\zm\_savequit_status::claim_rule(tolower(getdvar( "mapname" )),
        tolower(getdvar( "g_gametype" )));
    return level.sq_claim_rule;
}

// The round gate of a session refused at its second phase (SPEC §1.0): the
// map's own callback and nothing else, so the round driver resumes as stock.
// The completion flag lets the Nuketown tick hand an init-time parking back to
// the stock queue, exactly as after a NEW GAME.
sq_map_start_refused( reason )
{
    scripts\zm\_savequit_session::disarm( reason );
    previous = level.sq_previous_round_wait;
    if (isdefined( previous )) [[previous]]();
    level.sq_map_start_complete = 1;
    return 0;
}

// Called every tick from the entry loop: a map extension may own a periodic
// step (Nuketown: machine schedule, parking release, arrival probe). One
// isdefined() per tick on every other map.
sq_map_tick()
{
    rt = level.sq_runtime;
    if (!isdefined( rt ) || !isdefined( rt.map_tick )) return 0;
    [[rt.map_tick]]();
    return 1;
}

// --- gate re-chain (research/script-cap-fusion.md §2.4) -------------------
//
// arm() chains `level.initial_round_wait_func` inside our init(). A custom
// script whose init() runs after ours can assign it without chaining: DLC5's
// zzz_protoround does exactly that on its nine maps (`init()` sets
// `::proto_initial_round_wait`), and the loader runs every init() of the set in
// collection order, ours first (game root before mods\<fs_game>\, scripts\zm\
// before scripts\zm\<map>\). Without this the round driver calls protoround's
// waiter and never our gate: no question, no resume.
//
// So, until the gate is entered, whatever callback replaced ours becomes the
// one we chain and ours goes back on top: the third-party waiter still runs,
// inside the gate, at the place the map's own callback ran. Called once at the
// end of the init frame (main.gsc) and on every entry tick (below), long before
// round_think reaches the callback (`_zm.gsc:3397-3401`, after the players
// spawned). Returns 1 when it re-chained.
sq_gate_rechain()
{
    if (!isdefined( level.sq_armed ) || level.sq_armed != 1) return 0;
    if (isdefined( level.sq_gate_entered )) return 0;
    current = level.initial_round_wait_func;
    if (isdefined( current ))
    {
        if (current == scripts\zm\_savequit_main::sq_map_start_hold) return 0;
    }
    // The first displaced callback is what we chained in arm(). A waiter that
    // wrapped us calls it through the nested gate call (sq_map_start_nested).
    if (!isdefined( level.sq_gate_displaced )) level.sq_gate_displaced = level.sq_previous_round_wait;
    level.sq_previous_round_wait = current;
    level.initial_round_wait_func = scripts\zm\_savequit_main::sq_map_start_hold;
    if (!isdefined( level.sq_gate_rechained )) level.sq_gate_rechained = 0;
    level.sq_gate_rechained++;
    note( "main: gate re-chained " + level.sq_gate_rechained );
    logprint( "sq_gate|rechained|" + level.sq_gate_rechained + "\n" );
    return 1;
}

// The gate called again from inside itself, through a third-party waiter that
// chained us before we wrapped it: run the callback that waiter displaced (at
// most once), never the gate body a second time.
sq_map_start_nested()
{
    displaced = level.sq_gate_displaced;
    level.sq_gate_displaced = undefined;
    if (isdefined( displaced )) [[displaced]]();
    return 0;
}

// Called every tick from the entry loop: ends the post-resume protection.
sq_gate_release_tick()
{
    now = gettime();
    // Since the window bounds (elo, 2026-11-11) the tick also enforces the
    // protection over the windows still open, then closes the ones that
    // reached their bound.
    // The indicator's void latch (research/hud-status-accuracy.md §5.3): a
    // death or a last stand inside a mod window means a stock path the mod
    // does not see may have removed the invulnerability (out of the playable
    // area, Who's Who). The window keeps its own release below; only the
    // "(invincible)" claim is withdrawn, until the next window opens.
    if (isdefined(level.sq_gate_protected) || isdefined(level.sq_boundary_protected))
    {
        who = scripts\zm\_savequit_players::sq_first_player();
        if (!isdefined(who) || !isalive(who) || sq_player_downed(who)) level.sq_guard_void = 1;
        // A window at its bound while a stock sequence of this map holds the
        // player slides instead of closing, capped (_savequit_stock_yield,
        // research/gate-release-stock-yield.md §3.3): before the enforcer reads
        // windows_open and before any disable below.
        scripts\zm\_savequit_stock_yield::tick(level.sq_yield_map, who, now);
    }
    // The enforcer (research/invulnerability-paths.md §2): stock paths drop the
    // protection with the player standing (Buried time bomb, Mob afterlife and
    // plane, Moon pad, Ascension lander, ...) and nothing can read it back. Elo's
    // decision (2026-11-11): re-assert it on every tick while a window is open,
    // player moving or not, and stop only at the window's bounded end. A downed
    // player is left as stock left him. The claim reads the same
    // _savequit_status::windows_open, so the mention is true by construction.
    if (scripts\zm\_savequit_status::windows_open(now))
    {
        who = scripts\zm\_savequit_players::sq_first_player();
        if (isdefined(who) && isalive(who) && !sq_player_downed(who)) who enableinvulnerability();
    }
    // A window at its bound closes below. The protection goes with the last
    // open one; a window that ends inside the other (S1's tail under a save)
    // leaves it to the other: windows_open(now) is already 0 for the closing
    // one and still 1 for the other.
    released = 0;
    if (isdefined(level.sq_gate_protected) && isdefined(level.sq_gate_protected_until)
        && gettime() >= level.sq_gate_protected_until)
    {
        guard = scripts\zm\_savequit_players::sq_first_player();
        if (isdefined(guard) && !scripts\zm\_savequit_status::windows_open(now)) guard disableinvulnerability();
        level.sq_gate_protected = undefined;
        level.sq_gate_protected_until = undefined;
        level.sq_gate_yield_from = undefined;
        released = 1;
    }
    // The boundary window outlives the write: the game freezes for a while after
    // the save is published, and a death on lava inside that freeze is exactly
    // what the protection has to cover.
    if (isdefined(level.sq_boundary_protected) && isdefined(level.sq_boundary_protected_until)
        && gettime() >= level.sq_boundary_protected_until)
    {
        who = scripts\zm\_savequit_players::sq_first_player();
        if (isdefined(who) && !scripts\zm\_savequit_status::windows_open(now)) who disableinvulnerability();
        level.sq_boundary_protected = undefined;
        level.sq_boundary_protected_until = undefined;
        level.sq_boundary_yield_from = undefined;
        released = 1;
    }
    // Every tick also keeps the gate on top of the round wait chain until it
    // is entered (sq_gate_rechain).
    sq_gate_rechain();
    return released;
}

// --- inter-round save prompt (SPEC §3.3) ---------------------------------
//
// The boundary no longer writes by itself: it arms a fifteen second window that
// shows "AIM + MELEE TO SAVE". A held aim plus a melee rising edge runs the
// existing write; letting the window expire writes nothing and arms nothing.
// Both reads are the HUD's one-bit bindings (adsbuttonpressed,
// meleebuttonpressed), present on the guest table (research/gsc-input-and-pause.md),
// so the gesture is available on the port as well.
//
// The window is ticked by the 50 ms entry loop, never by the round driver:
// `end_of_round` is a notification and the round driver continues,
// so nothing here can delay it. Capture happens at confirmation; the stock
// round increment can occur during this window (PC _zm.gsc:3477,3508).
sq_prompt_ms() { return 15000; }

// Diagnostic builds keep the eager boundary. Their probes measure the boundary
// write itself (sq_skip_write captures then skips it, sq_diag_keys logs the
// phases), so an opt-in window would make them depend on a gesture. The
// exception is deliberate and documented in mod/README.md.
sq_boundary_auto()
{
    return getdvar( "sq_skip_write" ) == "1" || getdvar( "sq_diag_keys" ) == "-1";
}

// Arm (or replace) the window. Returns 1 when one is live. A new boundary
// replaces a live window; an ineligible one (no player, down, panel open, inert
// level) arms nothing, so the round simply keeps no save.
sq_boundary_prompt_arm()
{
    sq_boundary_prompt_disarm();
    if (!scripts\zm\_savequit_integration::active()) return 0;
    player = scripts\zm\_savequit_players::sq_first_player();
    if (!isdefined(player) || !isalive(player)) return 0;
    if (sq_player_downed(player)) return 0;
    // The panel owns the screen and the buttons: no banner over its rows.
    if (scripts\zm\_savequit_hud::is_open(player)) return 0;
    // A ghost is never saved (research/prison-afterlife.md §3.3): no window,
    // the refusal sentence instead of the prompt, for the window's duration.
    if (sq_player_in_afterlife(player))
    {
        sq_afterlife_notice(player, gettime() + sq_prompt_ms());
        return 0;
    }
    level.sq_boundary_until = gettime() + sq_prompt_ms();
    // A melee already held when the window opens is not an edge: the player must
    // release it and press again, otherwise entering the inter-round with the
    // button down would save by itself.
    level.sq_boundary_melee = scripts\zm\_savequit_hud::pressed(player, "melee");
    scripts\zm\_savequit_hud::status(player, "AIM + MELEE TO SAVE", "prompt", level.sq_boundary_until);
    return 1;
}

// One tick of the window. 1 = confirmed, -1 = expired or cancelled, 0 = waiting.
// Cancelling is not an error: not saving is a legitimate choice for the round,
// so the banner is dropped and nothing is logged.
sq_boundary_prompt_tick(player, now)
{
    if (!isdefined(level.sq_boundary_until)) return 0;
    if (!isdefined(player) || !isalive(player) || sq_player_downed(player)
        || scripts\zm\_savequit_hud::is_open(player))
    {
        sq_boundary_prompt_disarm();
        return -1;
    }
    // Entered the afterlife after the window opened: the window is dropped
    // and the same sentence holds until its end. The capture refusal stays
    // the last line for a confirm and a capture in the same frame race.
    if (sq_player_in_afterlife(player))
    {
        until = level.sq_boundary_until;
        sq_boundary_prompt_disarm();
        sq_afterlife_notice(player, until);
        return -1;
    }
    if (now >= level.sq_boundary_until)
    {
        sq_boundary_prompt_disarm();
        return -1;
    }
    if (!scripts\zm\_savequit_hud::pressed(player, "melee"))
    {
        level.sq_boundary_melee = 0;
        return 0;
    }
    if (level.sq_boundary_melee) return 0;
    level.sq_boundary_melee = 1;
    // The edge only counts while aiming: the gesture is deliberate, not a stray
    // knife swing while the player was doing something else.
    if (!scripts\zm\_savequit_hud::pressed(player, "aim")) return 0;
    sq_boundary_prompt_disarm();
    return 1;
}

sq_boundary_prompt_disarm()
{
    level.sq_boundary_until = undefined;
    level.sq_boundary_melee = undefined;
    // Only this window's banner: a "SAVING..." line raised by the confirmed
    // path, or a notice from another seam, must survive.
    kind = level.sq_status_kind;
    if (isdefined(kind) && kind == "prompt")
        scripts\zm\_savequit_hud::status_clear(scripts\zm\_savequit_players::sq_first_player());
    return 0;
}

// A reviveable down is not a death (SPEC §4): the window is dropped and nothing
// is destroyed. `laststand` is the stock flag the player carries from the down
// (_zm_laststand.gsc:172) until the getup, revive or undo (:985).
sq_player_downed(player)
{
    if (!isdefined(player) || !isdefined(player.laststand)) return 0;
    return player.laststand;
}

// The ghost phase of Mob of the Dead (G, research/prison-afterlife.md §3.1),
// the one predicate the capture refusal also uses. 0 at once on any level
// without the afterlife. Kept apart from sq_player_downed on purpose: that one
// also drives the guard's void latch and invulnerability.
sq_player_in_afterlife(player)
{
    return scripts\zm\_savequit_prison_afterlife::ghost(player);
}

// The capture refusal's sentence, shown where the prompt would be.
sq_afterlife_notice(player, until)
{
    text = scripts\zm\_savequit_panel::not_saved_text(scripts\zm\_savequit_integration::round_number(),
        scripts\zm\_savequit_prison_format::sentence(scripts\zm\_savequit_prison_format::ghost_label()));
    scripts\zm\_savequit_hud::status(player, text, "refused", until);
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
    // him. S3 opens here even when S1 still holds (a save inside the resume
    // tail): it then outlasts S1 instead of being cut by S1's end mid-SAVING.
    // A session refused at the gate (SPEC §1.0) gets neither: the eager
    // diagnostic boundary calls this before round_boundary() checks active().
    if (scripts\zm\_savequit_session::refused()) return 0;
    player = scripts\zm\_savequit_players::sq_first_player();
    protected_now = 0;
    if (isdefined(player))
    {
        player enableinvulnerability();
        level.sq_boundary_protected = 1;
        // Open-ended while the write runs; the write's return bounds it.
        level.sq_boundary_protected_until = undefined;
        level.sq_guard_void = undefined;
        // A new S3 slides from its own bound, never from a previous one.
        level.sq_boundary_yield_from = undefined;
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
    // lava death lands, and elo's window covers the whole saving/saved phase:
    // the SAVING line, then the "ROUND N SAVED" notice, plus the margin.
    if (protected_now)
        level.sq_boundary_protected_until = scripts\zm\_savequit_status::save_window_end(gettime(),
            scripts\zm\_savequit_integration::save_hold_ms(), level.sq_confirmation);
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
