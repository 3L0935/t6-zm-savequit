// T6 Save & Quit — integration seams.
//
// main.gsc installs the engine hooks; this module owns everything a hook has to
// decide, so each seam has one entry point and no map-specific branch. Per-map
// behaviour is supplied by an adapter registered with register_adapter().
//
// Constraints (docs/SPEC-v1.md, AGENTS.md):
//   - no PrintLine / println / iprintln: diagnostics go to level.sq_error and a
//     small in-memory trace (_savequit_diag.gsc);
//   - storage is written with setdvar only (the installer declares the keys);
//   - nothing here waits, threads or notifies, so a seam can never hold the
//     game; the caller decides when to call it.
//
// Seams, one entry point each:
//   round_boundary()  after the round increment, before the next spawner
//   map_start()       synchronous hold at map start, the restore point
//   final_death()     the match-end notification; destroys a save only on a real
//                     game over (a stock menu quit never does)
//   keep_save()       make the last boundary save durable, keep playing
//   voluntary_quit()  keep_save() then leave for the menu
//   panel(open)       open/close a HUD panel without blocking
//
// Intent (SPEC §3.2, asked in game at map start): install() seeds it from the
// `sq_intent` dvar for a launch that already knows the answer; the panel calls
// set_intent() for a decision taken during the level. A decision that arrives
// after map_start() refused itself, so a mid-round restore can never half-apply.
//
// Every seam degrades to a no-op: no installer (sq_ready absent), no launch
// intent, no capture adapter, or an unreadable save all leave the game exactly
// as it is today. research/integration-seams.md is the reference document.

#include scripts\zm\_savequit_diag;

// Entry: idempotent per level. Reads the schema, the target, the store state and
// the launch intent once, then every seam reads the cached runtime.
install()
{
    if (isdefined(level.sq_runtime))
    {
        rt = level.sq_runtime;
        if (!rt.map.size) rt.map = map_key();
        return rt;
    }

    rt = spawnstruct();
    rt.ready = 1; // Runtime allocated only; available is the availability verdict.
    rt.target = detect_target();
    rt.schema = "";
    rt.available = 0;
    rt.intent = "none";
    rt.map = "";
    rt.disabled = 0;
    rt.late = 0; // Compatibility status: a refused intent never changes this.
    rt.restore_failed = 0;
    rt.entered = 0;
    rt.quitting = 0;
    rt.pending = 0;
    rt.restored = 0;
    rt.writes = 0;
    rt.saved_round = 0;
    rt.entry_armed = 0;
    rt.entry_open = 0;
    rt.entry_press = 0;
    rt.entry_map = "";
    rt.adapters = [];
    rt.panels = [];
    rt.flusher = undefined;
    rt.trace = [];
    level.sq_runtime = rt;
    level.sq_error = "";
    return evaluate( rt );
}

// The availability verdict and what depends on it (schema, store, map, intent).
// install() runs it once per level; refresh() runs it again for the drop-in
// declaration (_savequit_declare.gsc), which flips sq_ready to "1" after
// install() may already have cached "not declared".
evaluate( rt )
{
    // The installer marker is checked first: without it nothing else runs, so
    // an uninstalled copy costs no schema hash and touches no store key.
    rt.available = ready_key();
    if (!rt.available)
    {
        note( "install: save keys not declared" );
        return rt;
    }

    rt.schema = scripts\zm\_savequit_codec::fingerprint();
    if (!isdefined(rt.schema) || !rt.schema.size)
    {
        rt.available = 0;
        note( "install: schema unavailable" );
        return rt;
    }

    // Open the store: one identity read proves the transport decode answer. On
    // the guest an undeclared dvar resolves to "" (integration-seams §6.1), so
    // this branch observes a PC-style undefined; it is a guard, not the gate.
    if (!isdefined( scripts\zm\_savequit_store::raw( 0, "id" ) ))
    {
        rt.available = 0;
        note( "install: store unreadable" );
        return rt;
    }

    rt.map = map_key();
    rt.intent = read_intent();
    if (!rt.map.size)
    {
        note( "install: map unresolved" );
        return rt;
    }
    if (rt.intent == "new_nosave") rt.disabled = 1;

    note( "install: " + rt.target + " " + rt.map + " " + rt.intent );
    return rt;
}

// Platform selection. The port's host passes `+set t6r_modspath <path>`
// (research/android-port.md:33); absent means the PC Plutonium client.
detect_target()
{
    value = getdvar( "t6r_modspath" );
    if (isdefined( value ) && value.size) return "port";
    return "pc";
}

target()
{
    rt = install();
    return rt.target;
}

// Installer marker. getdvar cannot distinguish an undeclared key from a
// declared empty one (guest Scr_GetDvar resolves a missing dvar to ""), so the
// installer writes `seta sq_ready "1"` in its managed block.
ready_key()
{
    value = getdvar( "sq_ready" );
    if (!isdefined( value )) return 0;
    if (value != "1") return 0;
    return 1;
}

available()
{
    rt = install();
    return rt.available;
}

// Re-evaluate availability once sq_ready changed during the level (the R3
// first-launch declaration, research/install-seamless.md §5). A runtime that is
// already available is kept as it is: refresh never downgrades a live session.
// Called by the declare thread right after the flip, before the round gate.
refresh()
{
    if (!isdefined( level.sq_runtime )) return available();
    rt = level.sq_runtime;
    if (rt.available) return 1;
    evaluate( rt );
    note( "refresh: available=" + rt.available );
    return rt.available;
}

intent()
{
    rt = install();
    return rt.intent;
}

// Launch intent read from the dvar the panel writes before a launch:
//   "resume"       restore the committed save
//   "new_replace"  new run, replace the save at the end of round 1
//   "new_nosave"   untouched: no write, no destroy
// Anything else (including absent) leaves the mod inert for that level.
read_intent()
{
    value = getdvar( "sq_intent" );
    if (!isdefined( value ) || !value.size) return "none";
    if (value == "resume" || value == "new_replace" || value == "new_nosave") return value;
    return "none";
}

// The in-game panel's decision (SPEC §3.2: the three intents are asked at map
// start, in game). Accepted until map_start() has passed the gate: a restore
// decided after the round was released is refused instead of half-applied.
// Returns 1 when the decision is now in force, 0 when it arrived too late.
set_intent( value )
{
    rt = install();
    if (rt.entered)
    {
        note( "intent: " + value + " refused after the gate" );
        return 0;
    }
    if (!rt.available) return fail( "intent: save keys not declared" );
    if (!rt.map.size) return fail( "intent: map unresolved" );
    if (value != "resume" && value != "new_replace" && value != "new_nosave")
        return fail( "intent: unknown value" );
    rt.intent = value;
    rt.disabled = 0;
    if (value == "new_nosave") rt.disabled = 1;
    note( "intent: " + value );
    return 1;
}

// The panel may still decide before the round gate releases.
intent_decidable()
{
    rt = install();
    if (!rt.available) return 0;
    if (!rt.map.size) return 0;
    return !rt.entered;
}

// D2, gate-bypass guard (research/zombie-spawn-hold.md §4). The stock round
// driver zeroes level.round_start_time at init (`_zm.gsc:840`) and stamps it
// with gettime() at `_zm.gsc:3454`, right before it threads the spawner. A
// positive value means the driver is past the gate: a choice opened now would
// sit in front of live zombies, because nothing holds the spawner any more.
// Undefined (lobby, offline harness) and 0 both mean "not passed".
round_driver_started()
{
    if (!isdefined( level.round_start_time )) return 0;
    return level.round_start_time > 0;
}

// The map-start choice may open: the intent is still decidable and the round
// driver has not passed the gate. The gate's own hold_choice() never reads
// this, it runs before `_zm.gsc:3454`.
choice_decidable()
{
    if (!intent_decidable()) return 0;
    return !round_driver_started();
}

// The round driver is running but the gate never ran: something replaced or
// skipped `level.initial_round_wait_func` before map_start() could mark it.
gate_bypassed()
{
    rt = install();
    if (!round_driver_started()) return 0;
    if (isdefined( level.sq_map_start_complete )) return 0;
    return !rt.entered;
}

// Stable map key. `mapname` is the asset name stock scripts read at map start
// (`_zm_ffotd.gsc:9`), and `level.script` is what `_zm_playerhealth.gsc:12` stores
// from it. Adapters that must remap it do so in their capture/restore pair.
map_key()
{
    if (isdefined( level.sq_runtime ) && level.sq_runtime.map.size) return level.sq_runtime.map;
    name = getdvar( "mapname" );
    if ((!isdefined( name ) || !name.size) && isdefined( level.script )) name = level.script;
    if (!isdefined( name ) || !name.size) return "";
    name = tolower( name );
    if (!scripts\zm\_savequit_store::map_valid( name )) return "";
    return name;
}

// Cache only a tuple for this asset; the initialized round gate refreshes it.
launch_identity()
{
    rt = install();
    if (isdefined(rt.launch) && scripts\zm\_savequit_store::string(rt.launch, "asset") == map_key()) return rt.launch;
    launch = live_launch();
    rt.launch = undefined;
    if (!isdefined(launch) || scripts\zm\_savequit_store::string(launch, "asset") != map_key()) return undefined;
    rt.launch = launch;
    return launch;
}

// Fresh read of the launch tuple, never cached and never stored: the registry
// uses it to notice a UI tuple that changed after a positive match. The asset
// stays the level's resolved map (map_key is cached); only mode and location are
// re-read, because those are the values a previous game can leave behind
// (research/zone-discriminant.md C2/C4).
live_launch()
{
    asset = map_key();
    mode = getdvar("ui_gametype"); location = getdvar("ui_zm_mapstartlocation");
    if (!isdefined(mode) || !isdefined(location)) return undefined;
    launch = scripts\zm\_savequit_json::obj();
    scripts\zm\_savequit_json::put(launch, "asset", scripts\zm\_savequit_json::str(asset));
    scripts\zm\_savequit_json::put(launch, "mode", scripts\zm\_savequit_json::str(mode));
    scripts\zm\_savequit_json::put(launch, "location", scripts\zm\_savequit_json::str(location));
    if (!isdefined(scripts\zm\_savequit_store::launch_key(launch))) return undefined;
    return launch;
}

// Called at the initialized round gate before the choice, and again at map_start
// after the stock wait callback. Never retain an earlier tuple on a failed read.
refresh_launch()
{
    rt = install();
    previous = rt.launch;
    rt.launch = live_launch();
    if (!launch_equal(previous, rt.launch)) rt.save_known = undefined;
    if (!rt.available || !isdefined(rt.launch)) return undefined;
    if (!isdefined(rt.save_known)) rt.save_known = has_readable_save(slot_key());
    return rt.launch;
}

slot_key()
{
    launch = launch_identity();
    if (!isdefined(launch)) return "";
    key = scripts\zm\_savequit_store::launch_key(launch);
    if (!isdefined(key)) return "";
    return key;
}

// level.round_number is set by init_levelvars before any seam can run, but a
// panel call from the lobby must not fault on a field that does not exist yet.
round_number()
{
    if (isdefined( level.round_number )) return level.round_number;
    return 0;
}

// Store scan used only while preparing the initialized launch gate.
// True when a loadable save already exists for this map. Only then does an
// unanswered intent block writing, because replacing a save is the player's
// call. A map with no save has nothing to protect, so the run must be able to
// write its first boundary save without asking anything.
has_readable_save( map )
{
    rows = scripts\zm\_savequit_listing::saves();
    for ( i = 0; i < rows.size; i++ )
    {
        if ( rows[i].map == map ) return 1;
    }
    return 0;
}

active()
{
    rt = install();
    if (!rt.available) return 0;
    if (rt.restore_failed) return 0;
    if (rt.disabled) return 0;
    if (!rt.map.size) return 0;
    // The initialized gate caches store availability; hot seams never scan it.
    // Before that gate resolves it, an unanswered intent stays inert.
    // An unanswered intent protects a save that existed before this level; it
    // does not gag the save this run already wrote. A fresh map never asks, so
    // its intent stays "none": without the writes test, the first run would stop
    // refreshing at its second boundary (and the inter-round window would never
    // arm again).
    if (rt.intent == "none" && !rt.writes && (!isdefined(rt.save_known) || rt.save_known)) return 0;
    return 1;
}

// --- seam 1: round boundary ----------------------------------------------

// Called after level.round_number++ and before the next round's setup and
// spawner: `_zm.gsc:3527-3528` (`round_over()` then `between_round_over`).
// A `_zm.gsc` replacement adapter may call the same entry point synchronously
// before 3527 to get the coherent hold described in resume-sequence.md.
// The first boundary write publishes a replacing run's new save.
round_boundary()
{
    rt = install();
    if (!active())
    {
        note( "boundary: inert" );
        return 0;
    }
    diagnostic = getdvar("sq_skip_write") == "1" || getdvar("sq_diag_keys") == "-1";
    if (diagnostic) logprint("sq_diag_boundary round=" + round_number() + "\n");
    // capture() returns undefined without touching level.sq_error when no
    // adapter is registered (or when an adapter declines silently), and a message
    // left by an earlier seam would then be reported as this seam's cause.
    level.sq_error = "";
    level.sq_profile = spawnstruct();
    level.sq_profile.encode_ms = 0;
    level.sq_profile.logging = getdvar("sq_diag_keys") == "-1";
    scripts\zm\_savequit_store::profile("capture_before");
    start = gettime();
    state = scripts\zm\_savequit_adapters::capture( "round_boundary" );
    level.sq_profile.capture_ms = gettime() - start;
    scripts\zm\_savequit_store::profile("capture_after");
    if (!isdefined( state ))
    {
        reason = "unspecified";
        if (isdefined( level.sq_error ) && level.sq_error.size) reason = level.sq_error;
        level.sq_profile = undefined;
        fail( "round_boundary: capture failed: " + reason );
        // A named Mob refusal says why on the notice line; any other reason
        // keeps the bare "ROUND N NOT SAVED".
        boundary_notice(0, undefined, undefined, scripts\zm\_savequit_prison_format::sentence(reason));
        return 0;
    }
    if (diagnostic) logprint("sq_diag_capture_done round=" + round_number() + "\n");
    if (getdvar("sq_skip_write") == "1")
    {
        scripts\zm\_savequit_store::profile("arm_before");
        scripts\zm\_savequit_entry::arm( rt.map );
        scripts\zm\_savequit_store::profile("arm_after");
        logprint("sq_diag_write_skipped round=" + round_number() + "\n");
        level.sq_diag_next_round = round_number();
        boundary_notice(1, scripts\zm\_savequit_store::number( state, "round" ));
        level.sq_profile = undefined;
        note( "boundary: diagnostic write skipped" );
        return 1;
    }
    ok = scripts\zm\_savequit_store::write( state, 0 );
    if (!isdefined( ok ))
    {
        level.sq_profile = undefined;
        fail( "round_boundary: " + level.sq_error );
        boundary_notice(0);
        return 0;
    }
    scripts\zm\_savequit_store::profile("arm_before");
    scripts\zm\_savequit_entry::arm( rt.map );
    scripts\zm\_savequit_store::profile("arm_after");
    if (diagnostic)
    {
        logprint("sq_diag_write_done round=" + round_number() + "\n");
        level.sq_diag_next_round = round_number();
    }
    level.sq_replace_pending = 0;
    rt.pending = 0;
    rt.writes++;
    rt.save_known = 1;
    rt.saved_round = scripts\zm\_savequit_store::number( state, "round" );
    // A request is not a disk acknowledgement; Android flushes dirty config
    // itself. The view model delays visibility without holding the round.
    start = gettime();
    scripts\zm\_savequit_store::profile("flush_before");
    scripts\zm\_savequit_adapters::flush();
    scripts\zm\_savequit_store::profile("flush_after");
    level.sq_profile.flush_ms = gettime() - start;
    scripts\zm\_savequit_store::profile("diag_before");
    scripts\zm\_savequit_store::publish_profile();
    scripts\zm\_savequit_store::profile("diag_after");
    scripts\zm\_savequit_store::profile("notice_before");
    boundary_notice(1, rt.saved_round, save_hold_ms());
    scripts\zm\_savequit_store::profile("notice_after");
    level.sq_profile = undefined;
    note( "boundary: saved round " + rt.saved_round );
    return 1;
}

// --- seam 2: map start with a save ---------------------------------------

// Called from the chained `level.initial_round_wait_func` (`_zm.gsc:3397-3401`),
// the synchronous hold proven on the Android port (research/round-gate-android.md).
// Runs before round_spawning recomputes health/budget at `_zm.gsc:2919`.
// Marks the gate as passed whatever the intent, so a later set_intent() is
// refused rather than restoring into a running round.
map_start()
{
    rt = install();
    if (rt.entered)
    {
        note( "map_start: already entered" );
        return 0;
    }
    live = refresh_launch();
    rt.entered = 1;
    if (!active())
    {
        note( "map_start: inert" );
        return 0;
    }
    if (rt.intent == "new_replace")
    {
        level.sq_replace_pending = 1;
        note( "map_start: replacement deferred" );
        return 0;
    }
    // Replay only the current registry, after the map's wait callback.
    replay = scripts\zm\_savequit_store::read_restore( slot_key() );
    if (!isdefined( replay ))
    {
        level.sq_restore_warning = "no-save-for-launch: " + slot_key();
        note( "map_start: no replayable save: " + level.sq_error );
        return 0;
    }
    launch = scripts\zm\_savequit_json::at(replay, "launch");
    // Identity is data, not a support allowlist: the complete measured tuple in
    // the payload must equal the live one. An unknown tuple is accepted and is
    // planned by the core alone; a mismatch is an integrity error.
    if (!scripts\zm\_savequit_codec::valid("launch", launch) || !launch_equal(launch, live))
    {
        level.sq_restore_warning = "launch-identity-mismatch: resume refused";
        return fail("map_start: launch-identity-mismatch; resume refused");
    }
    if (!scripts\zm\_savequit_adapters::apply_restore( replay ))
    {
        note( "map_start: restore declined: " + level.sq_error );
        return 0;
    }
    rt.restored = 1;
    rt.pending = 0;
    note( "map_start: restored" );
    return 1;
}

// --- seam 3: match end ----------------------------------------------------

// `level.host_ended_game` is set by the stock menu quit only: the "endround"
// branch (`_zm_gametype.gsc:1659-1672`, flag at :1669, notify at :1671; the
// "endgame" branch at :1625-1640 does the same but only in splitscreen) notifies
// `end_game` right after. A real game over notifies `end_game` without it
// (`_zm.gsc:4295/4308`), so this flag is the discriminator between "voluntary
// quit" (keep the save) and "the match was lost" (destroy it). SPEC §3.3/§4.
host_ended()
{
    return isdefined( level.host_ended_game ) && level.host_ended_game;
}

final_death()
{
    rt = install();
    if (!active())
    {
        note( "death: inert" );
        return 0;
    }
    map = slot_key();
    if (!map.size) return 0;
    if (isdefined( level.sq_replace_pending ) && level.sq_replace_pending)
    {
        note( "death: previous save kept before replacement" );
        return 0;
    }
    if (host_ended() || rt.quitting)
    {
        // A stock pause-menu quit keeps the last boundary save.
        scripts\zm\_savequit_adapters::flush();
        note( "death: voluntary end, save kept" );
        return 0;
    }
    if (!isdefined( scripts\zm\_savequit_store::destroy( map ) ))
        return fail( "final_death: " + level.sq_error );
    rt.pending = 0;
    rt.saved_round = 0;
    rt.save_known = 0;
    scripts\zm\_savequit_adapters::flush();
    note( "death: save destroyed" );
    return 1;
}

// --- seam 4: keep the run / leave the match ------------------------------

// v1 stores at the inter-round boundary only (docs/SPEC-v1.md §3.3), so keeping a
// run never invents a mid-round snapshot: it makes the last boundary write
// durable and ends a replacing run that never completed round 1. It does not
// leave the match; the in-world entry confirms a save and play continues.
keep_save()
{
    rt = install();
    if (!active())
    {
        note( "keep: inert" );
        return 0;
    }
    map = slot_key();
    if (!map.size) return fail( "keep: launch identity unresolved" );
    // Confirmation requires a readable save; diagnostic paths can expose an older one.
    saved = scripts\zm\_savequit_store::read( map );
    if (!isdefined( saved )) return fail( "keep: boundary save unreadable: " + level.sq_error );
    scripts\zm\_savequit_adapters::flush();
    note( "keep: save kept at round " + round_number() );
    return 1;
}

// The explicit leave path (the panel calls it after a confirmed Save & Quit).
// `exitlevel(0)` is the engine's own leave-match call (`_zm.gsc:4709`,
// `_zm_gametype.gsc` game-over intermission); an adapter's exit hook may replace
// it. Never called by a seam on its own.
voluntary_quit()
{
    ok = keep_save();
    if (!ok) return 0; // Stay in game; never protect a later death on failure.
    rt = install();
    rt.quitting = 1;
    note( "quit: leave the match at round " + round_number() );
    exit_to_menu();
    return ok;
}

exit_to_menu()
{
    a = scripts\zm\_savequit_adapters::adapter();
    if (isdefined( a ) && isdefined( a.exit ))
    {
        if ([[a.exit]]()) return 1;
    }
    exitlevel( 0 );
    return 1;
}

// --- seam 5: HUD panel ----------------------------------------------------

// The provider draws and removes the HUD itself. This seam returns immediately:
// it never waits on input, so opening the panel cannot block the game.
panel( open )
{
    rt = install();
    if (!rt.panels.size)
    {
        note( "panel: no provider" );
        return 0;
    }
    fn = rt.panels[rt.panels.size - 1];
    return [[fn]]( open );
}

// Publication starts a bounded flush window. This notice deliberately does not
// promise durability or immediate quit safety. A successful save waits for the
// phase banner (`save_hold_ms`), so "ROUND N SAVED" arrives once the write and
// the stall that follows it are over.
boundary_notice(ok, saved_round, delay, reason)
{
    round = round_number();
    if (ok) round = saved_round;
    level.sq_confirmation = scripts\zm\_savequit_panel::confirmation(ok, round, gettime(), delay, reason);
}

// How long the save phase banner owns the screen, in game time. The engine
// freezes around the write and the flush, so the visible wall-clock duration is
// longer than this; the notice is delayed by the same value.
save_hold_ms() { return 10000; }

// Complete tuple equality. There is no map support allowlist: an
// unrecognised tuple is not a refusal, it simply has no extension.
launch_equal(saved, live)
{
    if (!isdefined(saved) || !isdefined(live)) return 0;
    return same_text(scripts\zm\_savequit_json::at(saved, "asset"), scripts\zm\_savequit_json::at(live, "asset"))
        && same_text(scripts\zm\_savequit_json::at(saved, "mode"), scripts\zm\_savequit_json::at(live, "mode"))
        && same_text(scripts\zm\_savequit_json::at(saved, "location"), scripts\zm\_savequit_json::at(live, "location"));
}

same_text(a, b)
{
    if (!isdefined(a) || !isdefined(b) || a.kind != "string" || b.kind != "string") return 0;
    return a.value == b.value;
}
