// T6 Save & Quit — registered extension points.
//
// Adapters are the only map-specific extension point, so the lifecycle module can
// stay map-agnostic. This module owns the registry and the calls into it; it keeps
// no state of its own, everything lives on level.sq_runtime.
//
// adapter = spawnstruct(); adapter.map = "" (generic) or an asset name;
// adapter.validate(state) -> required, 1 to accept, 0 to refuse; no mutation;
// adapter.capture(phase) -> state tree or undefined;
// adapter.restore(state) -> 1 only after the whole state was applied;
// adapter.exit() -> 1 if it handled the menu return, otherwise exitlevel(0).
//
// Phase strings: "round_boundary", "map_start", "pre_restore". The last must
// return an independent snapshot covering every world field restore can change.
// Missing validation/snapshot refuses before restore. Failed restore rolls back
// once; failed rollback exits the level and never releases the round gate.
// Adapters own field getters and setters, number conversion, craftable
// identity validation and the decision that a map's callback can produce a
// coherent snapshot.
//
// A panel provider is registered with register_panel( fn ); a platform flush with
// register_flusher( fn ) (used by _savequit_main.gsc for the PC route).

register_adapter( spec )
{
    rt = scripts\zm\_savequit_integration::install();
    if (!isdefined( spec )) return 0;
    rt.adapters[rt.adapters.size] = spec;
    return 1;
}

register_panel( fn )
{
    rt = scripts\zm\_savequit_integration::install();
    if (!isdefined( fn )) return 0;
    rt.panels[rt.panels.size] = fn;
    return 1;
}

// Platform flush. _savequit_main.gsc registers the PC `writeconfig` path; the
// port has none because the engine flushes archived dvars itself.
register_flusher( fn )
{
    rt = scripts\zm\_savequit_integration::install();
    rt.flusher = fn;
    return 1;
}

// Selection is retried here as well as in `arm()`: the launch tuple may only
// become readable after loose-script init on the port, and the first capture or
// restore must still get its extension. v1 registers at most one extension per
// asset, so matching by asset is unambiguous (see _savequit_registry).
adapter()
{
    rt = scripts\zm\_savequit_integration::install();
    scripts\zm\_savequit_registry::select();
    map = scripts\zm\_savequit_integration::map_key();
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
        scripts\zm\_savequit_diag::note( "capture: no adapter" );
        return undefined;
    }
    return [[a.capture]]( phase );
}

// Validate without mutation, capture an independent pre_restore snapshot, then
// apply. Before irreversible replay, failure restores the snapshot once.
// After irreversible replay or failed rollback, failure is terminal:
// exit directly (no adapter override) and hold the caller until level teardown.
apply_restore( state )
{
    rt = scripts\zm\_savequit_integration::install();
    if (rt.restore_failed) return scripts\zm\_savequit_diag::fail( "restore: unrecoverable; no retry" );
    a = adapter();
    if (!isdefined( a ) || !isdefined( a.restore )) return scripts\zm\_savequit_diag::fail( "restore: no adapter" );
    if (!isdefined( a.validate )) return scripts\zm\_savequit_diag::fail( "restore: validation required" );
    level.sq_error = "";
    if ([[a.validate]]( state ) != 1)
    {
        reason = level.sq_error;
        if (!reason.size) reason = "refused by validation";
        return scripts\zm\_savequit_diag::fail( "restore: " + reason );
    }
    if (!isdefined( a.capture )) return scripts\zm\_savequit_diag::fail( "restore: pre_restore capture required" );
    snapshot = [[a.capture]]( "pre_restore" );
    if (!isdefined( snapshot ))
    {
        // capture() names its own refusal in level.sq_error (a map-specific
        // predicate such as a real buildable); do not replace it with a
        // generic sentence the user cannot act on.
        reason = level.sq_error;
        if (!reason.size) reason = "pre_restore snapshot absent";
        return scripts\zm\_savequit_diag::fail( "restore: " + reason );
    }
    rt.restore_irreversible = 0;
    level.sq_error = "";
    if ([[a.restore]]( state ) == 1) return 1;
    message = level.sq_error;
    if (!message.size) message = "adapter did not complete";
    level.sq_error = "";
    if (!rt.restore_irreversible && [[a.restore]]( snapshot ) == 1)
        return scripts\zm\_savequit_diag::fail( "restore: " + message + "; rollback succeeded" );
    rollback_message = level.sq_error;
    if (rt.restore_irreversible) rollback_message = "irreversible phase entered; rollback forbidden";
    if (!rollback_message.size) rollback_message = "adapter did not complete";
    return terminal_failure("restore: " + message + "; rollback failed: " + rollback_message);
}

terminal_failure(message)
{
    rt = scripts\zm\_savequit_integration::install();
    rt.restore_failed = 1;
    scripts\zm\_savequit_entry::disarm();
    scripts\zm\_savequit_diag::fail(message + "; unrecoverable; exiting level; round gate held");
    exitlevel(0);
    for (;;) wait 0.05;
}

flush()
{
    rt = scripts\zm\_savequit_integration::install();
    if (!isdefined( rt.flusher )) return 0;
    return [[rt.flusher]]();
}

// Optional field-level replay extension; separate from the lifecycle registry.
// Map-owned power capture/validation; replay stays unavailable until proven.
replay_adapter(map)
{
    return scripts\zm\_savequit_transit::power_adapter(map);
}
