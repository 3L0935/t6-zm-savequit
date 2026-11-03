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

// Capture the launch once; storage, capture and the restore gate share this node.
launch_identity()
{
    rt = install();
    if (isdefined(rt.launch)) return rt.launch;
    asset = map_key(); mode = getdvar("ui_gametype"); location = getdvar("ui_zm_mapstartlocation");
    if (!isdefined(mode) || !isdefined(location)) return undefined;
    launch = scripts\zm\_savequit_json::obj();
    scripts\zm\_savequit_json::put(launch, "asset", scripts\zm\_savequit_json::str(asset));
    scripts\zm\_savequit_json::put(launch, "mode", scripts\zm\_savequit_json::str(mode));
    scripts\zm\_savequit_json::put(launch, "location", scripts\zm\_savequit_json::str(location));
    if (!isdefined(scripts\zm\_savequit_store::launch_key(launch))) return undefined;
    rt.launch = launch;
    return launch;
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

// A seam may run before the hooks are armed, so every one of them re-checks.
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
    // An unanswered intent protects a save that existed before this level; it
    // does not gag the save this run already wrote. A fresh map never asks, so
    // its intent stays "none": without the writes test, the first run would stop
    // refreshing at its second boundary (and the inter-round window would never
    // arm again).
    if (rt.intent == "none" && !rt.writes && has_readable_save( slot_key() )) return 0;
    return 1;
}

// --- seam 1: round boundary ----------------------------------------------

// Called after level.round_number++ and before the next round's setup and
// spawner: `_zm.gsc:3527-3528` (`round_over()` then `between_round_over`).
// A `_zm.gsc` replacement adapter may call the same entry point synchronously
// before 3527 to get the coherent hold described in resume-sequence.md.
// The first confirmed boundary write promotes a replacing run's pending save.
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
        boundary_notice(0);
        return 0;
    }
    if (diagnostic) logprint("sq_diag_capture_done round=" + round_number() + "\n");
    if (getdvar("sq_skip_write") == "1")
    {
        logprint("sq_diag_write_skipped round=" + round_number() + "\n");
        level.sq_diag_next_round = round_number();
        boundary_notice(1, scripts\zm\_savequit_store::number( state, "round" ));
        scripts\zm\_savequit_entry::arm( rt.map );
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
    if (diagnostic)
    {
        logprint("sq_diag_write_done round=" + round_number() + "\n");
        level.sq_diag_next_round = round_number();
    }
    rt.pending = 0;
    rt.writes++;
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
    scripts\zm\_savequit_store::profile("arm_before");
    scripts\zm\_savequit_entry::arm( rt.map );
    scripts\zm\_savequit_store::profile("arm_after");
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
    rt.entered = 1;
    if (!active())
    {
        note( "map_start: inert" );
        return 0;
    }
    existing = scripts\zm\_savequit_store::read( slot_key() );
    if (rt.intent == "new_replace")
    {
        if (!isdefined( existing ))
        {
            level.sq_error = "";
            note( "map_start: replace with no prior save" );
            return 0;
        }
        fresh = scripts\zm\_savequit_adapters::capture( "map_start" );
        if (!isdefined( fresh ))
        {
            note( "map_start: pending capture declined" );
            return 0;
        }
        if (!isdefined( scripts\zm\_savequit_store::write( fresh, 1 ) ))
        {
            fail( "map_start: pending write failed: " + level.sq_error );
            return 0;
        }
        scripts\zm\_savequit_adapters::flush();
        rt.pending = 1;
        note( "map_start: pending written" );
        return 0;
    }
    // Replay only the current registry. `existing` above is a historical decode
    // for the replace branch; loading it would apply a save whose missing fields
    // are unknown, so the gate refuses before the pre_restore snapshot and every
    // mutation.
    replay = scripts\zm\_savequit_store::read_restore( slot_key() );
    if (!isdefined( replay ))
    {
        level.sq_restore_warning = "no-save-for-launch: " + slot_key();
        note( "map_start: no replayable save: " + level.sq_error );
        return 0;
    }
    launch = scripts\zm\_savequit_json::at(replay, "launch");
    live = launch_identity();
    asset = scripts\zm\_savequit_store::string(live, "asset"); mode = scripts\zm\_savequit_store::string(live, "mode"); location = scripts\zm\_savequit_store::string(live, "location");
    if (asset == "zm_highrise" || asset == "zm_buried" || asset == "zm_prison" || asset == "zm_tomb")
    {
        level.sq_restore_warning = "v6-map-unsupported: " + asset;
        return fail("map_start: v6-map-unsupported: " + asset);
    }
    if (!scripts\zm\_savequit_codec::valid("launch", launch) || !known_launch(asset, mode, location)
        || scripts\zm\_savequit_json::at(launch, "asset").value != asset
        || scripts\zm\_savequit_json::at(launch, "mode").value != mode
        || scripts\zm\_savequit_json::at(launch, "location").value != location)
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
    if (host_ended() || rt.quitting)
    {
        // A stock pause-menu quit writes a death stat and freezes the players,
        // then notifies end_game. It is an abandon, not a game over: the save
        // survives. During round 1 of a replacing run the pending marker is
        // dropped, exactly like the reference lifecycle's quit event.
        if (rt.intent == "new_replace" && round_number() <= 1)
        {
            if (!isdefined( scripts\zm\_savequit_store::discard_pending( map ) ))
                return fail( "death: pending discard failed: " + level.sq_error );
            rt.pending = 0;
        }
        scripts\zm\_savequit_adapters::flush();
        note( "death: voluntary end, save kept" );
        return 0;
    }
    // A replacing run that dies in round 1 discards its pending marker and lets
    // the previous committed save survive: that run never existed
    // (tools/lib/savequit_contract.py::Store.event, 'new' + round 1).
    if (rt.intent == "new_replace" && round_number() <= 1)
    {
        if (!isdefined( scripts\zm\_savequit_store::discard_pending( map ) ))
            return fail( "death: pending discard failed: " + level.sq_error );
        rt.pending = 0;
        scripts\zm\_savequit_adapters::flush();
        note( "death: pending discarded in round 1" );
        return 1;
    }
    if (!isdefined( scripts\zm\_savequit_store::destroy( map ) ))
        return fail( "final_death: " + level.sq_error );
    rt.pending = 0;
    rt.saved_round = 0;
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
    if (rt.intent == "new_replace" && round_number() <= 1)
    {
        if (!isdefined( scripts\zm\_savequit_store::discard_pending( map ) ))
            return fail( "keep: pending discard failed: " + level.sq_error );
        rt.pending = 0;
    }
    // A readable save may belong to the previous run under a pending marker.
    // Normal entry is armed after a write; sq_skip_write diagnostics also arm it
    // without writing, so their confirmation can refer to that previous save.
    // This acknowledges publication in the dvar store, not a durable disk flush.
    // Discarding pending data is not evidence that a committed save exists.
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
boundary_notice(ok, saved_round, delay)
{
    round = round_number();
    if (ok) round = saved_round;
    level.sq_confirmation = scripts\zm\_savequit_panel::confirmation(ok, round, gettime(), delay);
}

// How long the save phase banner owns the screen, in game time. The engine
// freezes around the write and the flush, so the visible wall-clock duration is
// longer than this; the notice is delayed by the same value.
save_hold_ms() { return 10000; }

// Only combinations established by the stock TranZit dispatch are accepted.
known_launch(asset, mode, location)
{
    if (asset != "zm_transit") return 0;
    if (mode == "zclassic" && location == "transit") return 1;
    return mode == "zstandard" && (location == "transit" || location == "town" || location == "farm");
}
