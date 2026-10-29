// T6 Save & Quit — integration seams.
//
// main.gsc installs the engine hooks; this module owns everything a hook has to
// decide, so each seam has one entry point and no map-specific branch. Per-map
// behaviour is supplied by an adapter registered with register_adapter().
//
// Constraints (docs/SPEC-v1.md, AGENTS.md):
//   - no PrintLine / println / iprintln: diagnostics go to level.sq_error and a
//     small in-memory trace a HUD panel can read;
//   - storage is written with setdvar only (the installer declares the keys);
//   - nothing here waits, threads or notifies, so a seam can never hold the
//     game; the caller decides when to call it.
//
// Seams, one entry point each:
//   round_boundary()  after the round increment, before the next spawner
//   map_start()       synchronous hold at map start, restore point
//   final_death()     the only event that destroys a save
//   voluntary_quit()  flush the last boundary save, then leave for the menu
//   panel(open)       open/close a HUD panel without blocking
//
// Every seam degrades to a no-op: no installer (sq_ready absent), no launch
// intent, no capture adapter, or an unreadable save all leave the game exactly
// as it is today. research/integration-seams.md is the reference document.

// Entry: idempotent per level. Reads the schema, the target, the store state and
// the launch intent once, then every seam reads the cached runtime.
install()
{
    if (isdefined(level.sq_runtime)) return level.sq_runtime;

    rt = spawnstruct();
    rt.ready = 1;
    rt.target = detect_target();
    rt.schema = "";
    rt.available = 0;
    rt.intent = "none";
    rt.map = "";
    rt.disabled = 0;
    rt.entered = 0;
    rt.quitting = 0;
    rt.pending = 0;
    rt.restored = 0;
    rt.writes = 0;
    rt.saved_round = 0;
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

    // Open the store: one identity read proves the IO path and the transport
    // decode answer. A platform that returns undefined for an undeclared dvar
    // lands here instead of writing into a pool that cannot persist.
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

// Launch intent, written by the panel before the map starts:
//   "resume"      restore the committed save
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

// Stable map key: the asset name stock scripts already read (`_zm_ffotd.gsc:10`,
// `_zm_playerhealth.gsc:11`). Adapters that must remap it do so in their own
// capture/restore pair.
map_key()
{
    if (isdefined( level.sq_runtime ) && level.sq_runtime.map.size) return level.sq_runtime.map;
    name = getdvar( "mapname" );
    if (!isdefined( name ) || !name.size) return "";
    name = tolower( name );
    if (!scripts\zm\_savequit_store::map_valid( name )) return "";
    return name;
}

// level.round_number is set by init_levelvars before any seam can run, but a
// panel call from the lobby must not fault on a field that does not exist yet.
round_number()
{
    if (isdefined( level.round_number )) return level.round_number;
    return 0;
}

// A seam may run before the hooks are armed, so every one of them re-checks.
active()
{
    rt = install();
    if (!rt.available) return 0;
    if (rt.disabled) return 0;
    if (rt.intent == "none") return 0;
    if (!rt.map.size) return 0;
    return 1;
}

// --- adapters -------------------------------------------------------------

// adapter = spawnstruct(); adapter.map = "" (generic) or an asset name;
// adapter.capture(phase) -> state tree or undefined;
// adapter.restore(state) -> 1 on success, 0 to decline;
// adapter.exit() -> 1 if it handled the menu return, otherwise exitlevel(0).
register_adapter( spec )
{
    rt = install();
    if (!isdefined( spec )) return 0;
    rt.adapters[rt.adapters.size] = spec;
    return 1;
}

register_panel( fn )
{
    rt = install();
    if (!isdefined( fn )) return 0;
    rt.panels[rt.panels.size] = fn;
    return 1;
}

// Platform flush. main.gsc registers the PC `writeconfig` path; the port has
// none because the engine flushes archived dvars itself.
register_flusher( fn )
{
    rt = install();
    rt.flusher = fn;
    return 1;
}

adapter()
{
    rt = install();
    map = map_key();
    generic = undefined;
    for (i = 0; i < rt.adapters.size; i++)
    {
        candidate = rt.adapters[i];
        if (!isdefined( candidate.map ) || !candidate.map.size)
        {
            if (!isdefined( generic )) generic = candidate;
            continue;
        }
        if (candidate.map == map) return candidate;
    }
    return generic;
}

capture( phase )
{
    a = adapter();
    if (!isdefined( a ) || !isdefined( a.capture ))
    {
        note( "capture: no adapter" );
        return undefined;
    }
    return [[a.capture]]( phase );
}

apply_restore( state )
{
    a = adapter();
    if (!isdefined( a ) || !isdefined( a.restore )) return 0;
    return [[a.restore]]( state );
}

flush()
{
    rt = install();
    if (!isdefined( rt.flusher )) return 0;
    return [[rt.flusher]]();
}

// --- seam 1: round boundary ----------------------------------------------

// Called after level.round_number++ and before the next round's setup and
// spawner: `_zm.gsc:3527-3528` (`round_over()` then `between_round_over`).
// A `_zm.gsc` replacement adapter may call the same entry point synchronously
// before 3527 to get the coherent hold described in resume-sequence.md.
// The first boundary of a replacing run is the end of round 1, which is exactly
// where the reference lifecycle promotes the pending save (promote == write).
round_boundary()
{
    rt = install();
    if (!active())
    {
        note( "boundary: inert" );
        return 0;
    }
    state = capture( "round_boundary" );
    if (!isdefined( state ))
    {
        note( "boundary: no capture" );
        return 0;
    }
    ok = scripts\zm\_savequit_store::write( state, 0 );
    if (!isdefined( ok ))
    {
        fail( "round_boundary: " + level.sq_error );
        return 0;
    }
    rt.pending = 0;
    rt.writes++;
    rt.saved_round = round_number();
    flush();
    note( "boundary: saved round " + rt.saved_round );
    return 1;
}

// --- seam 2: map start with a save ---------------------------------------

// Called from the chained `level.initial_round_wait_func` (`_zm.gsc:3400-3401`),
// the synchronous hold proven on the Android port (research/round-gate-android.md).
// Runs before round_spawning recomputes health/budget at `_zm.gsc:2919`.
map_start()
{
    rt = install();
    if (!active())
    {
        note( "map_start: inert" );
        return 0;
    }
    if (rt.entered)
    {
        note( "map_start: already entered" );
        return 0;
    }
    rt.entered = 1;
    existing = scripts\zm\_savequit_store::read( rt.map );
    if (rt.intent == "new_replace")
    {
        rt.pending = 1;
        if (!isdefined( existing ))
        {
            level.sq_error = "";
            note( "map_start: replace with no prior save" );
            return 0;
        }
        fresh = capture( "map_start" );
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
        flush();
        note( "map_start: pending written" );
        return 0;
    }
    if (!isdefined( existing ))
    {
        note( "map_start: no readable save" );
        return 0;
    }
    if (!apply_restore( existing ))
    {
        note( "map_start: restore declined" );
        return 0;
    }
    rt.restored = 1;
    rt.pending = 0;
    note( "map_start: restored" );
    return 1;
}

// --- seam 3: final death --------------------------------------------------

// `end_game` is the match-ending notification: `_zm.gsc:4295/4308` (solo death
// without a Quick Revive charge), `_zm.gsc:1284` (nobody left standing),
// `_zm.gsc:1518` (solo out of playable area). A down with a revive available
// returns at `_zm.gsc:4296-4298` without notifying, so a bleed-out that is
// revived never reaches this seam.
final_death()
{
    rt = install();
    if (!active())
    {
        note( "death: inert" );
        return 0;
    }
    if (rt.quitting)
    {
        note( "death: suppressed during quit" );
        return 0;
    }
    map = map_key();
    if (!map.size) return 0;
    // A replacing run that dies in round 1 discards its pending marker and lets
    // the previous committed save survive: that run never existed
    // (tools/lib/savequit_contract.py::Store.event, 'new' + round 1).
    if (rt.intent == "new_replace" && round_number() <= 1)
    {
        scripts\zm\_savequit_store::discard_pending( map );
        rt.pending = 0;
        flush();
        note( "death: pending discarded in round 1" );
        return 1;
    }
    if (!isdefined( scripts\zm\_savequit_store::destroy( map ) ))
    {
        fail( "final_death: " + level.sq_error );
        return 0;
    }
    rt.pending = 0;
    rt.saved_round = 0;
    flush();
    note( "death: save destroyed" );
    return 1;
}

// --- seam 4: voluntary quit ----------------------------------------------

// v1 stores at the inter-round boundary only (docs/SPEC-v1.md §3.3), so a quit
// never invents a mid-round snapshot: it makes the last boundary write durable,
// ends a replacing run that never completed round 1, then leaves for the menu.
// `exitlevel(0)` is the engine's own leave-match call (`_zm.gsc:4709`,
// `maps/mp/gametypes_zm/_callbacksetup.gsc:204`); an adapter may replace it.
voluntary_quit()
{
    rt = install();
    if (!active())
    {
        note( "quit: inert" );
        exit_to_menu();
        return 0;
    }
    map = map_key();
    if (!map.size)
    {
        exit_to_menu();
        return 0;
    }
    if (rt.intent == "new_replace" && round_number() <= 1)
    {
        scripts\zm\_savequit_store::discard_pending( map );
        rt.pending = 0;
    }
    flush();
    rt.quitting = 1;
    note( "quit: flush and exit at round " + round_number() );
    exit_to_menu();
    return 1;
}

exit_to_menu()
{
    a = adapter();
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

// Listing for the panel: identities, markers and metadata only, never chunks
// (the documented listing contract of the store).
saves()
{
    out = [];
    rt = install();
    if (!rt.available) return out;
    count = scripts\zm\_savequit_store::slots();
    for (i = 0; i < count; i++)
    {
        map = scripts\zm\_savequit_store::raw( i, "id" );
        if (!isdefined( map ) || !map.size) continue;
        head = scripts\zm\_savequit_store::marker( i );
        if (!isdefined( head )) continue;
        if (scripts\zm\_savequit_store::string( head, "state" ) != "committed") continue;
        bank = scripts\zm\_savequit_store::number( head, "bank" );
        index = scripts\zm\_savequit_store::json( i, "meta" );
        entry = scripts\zm\_savequit_json::at( index, "" + bank );
        row = spawnstruct();
        row.slot = i;
        row.map = map;
        row.round = scripts\zm\_savequit_store::number( entry, "round" );
        row.timestamp = scripts\zm\_savequit_store::number( entry, "timestamp" );
        row.character = scripts\zm\_savequit_store::string( entry, "character" );
        // A stale index is isolated, never listed (the store rebuilds it).
        if (row.round < 1)
        {
            note( "saves: index needs repair for " + map );
            continue;
        }
        out[out.size] = row;
    }
    return out;
}

// Snapshot for the panel and for diagnostics: no engine call, no side effect.
status()
{
    rt = install();
    out = spawnstruct();
    out.ready = rt.ready;
    out.target = rt.target;
    out.available = rt.available;
    out.intent = rt.intent;
    out.map = map_key();
    out.disabled = rt.disabled;
    out.pending = rt.pending;
    out.restored = rt.restored;
    out.writes = rt.writes;
    out.saved_round = rt.saved_round;
    out.error = level.sq_error;
    return out;
}

// --- diagnostics (never printed) -----------------------------------------

note( tag )
{
    rt = level.sq_runtime;
    if (!isdefined( rt )) return 0;
    if (!isdefined( rt.trace )) rt.trace = [];
    rt.trace[rt.trace.size] = tag;
    if (rt.trace.size > 8)
    {
        keep = [];
        for (i = rt.trace.size - 8; i < rt.trace.size; i++) keep[keep.size] = rt.trace[i];
        rt.trace = keep;
    }
    return 1;
}

fail( message )
{
    level.sq_error = message;
    note( message );
    return 0;
}
