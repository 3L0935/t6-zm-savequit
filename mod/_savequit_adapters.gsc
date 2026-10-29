// T6 Save & Quit — registered extension points.
//
// Adapters are the only map-specific extension point, so the lifecycle module can
// stay map-agnostic. This module owns the registry and the calls into it; it keeps
// no state of its own, everything lives on level.sq_runtime.
//
// adapter = spawnstruct(); adapter.map = "" (generic) or an asset name;
// adapter.validate(state) -> 1 to accept the save, 0 to refuse before any write;
// adapter.capture(phase) -> state tree or undefined;
// adapter.restore(state) -> 1 only after the whole state was applied;
// adapter.exit() -> 1 if it handled the menu return, otherwise exitlevel(0).
//
// Phase strings: "round_boundary", "map_start". Returning undefined from capture
// (or 0 from restore) declines cleanly: the seam logs to the trace and the game
// continues. Adapters own field getters and setters, number conversion, craftable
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

adapter()
{
    rt = scripts\zm\_savequit_integration::install();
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

// All-or-nothing apply (SPEC §4.2: never a half-applied load). An adapter that
// declares validate() is asked first; the seam writes nothing itself, so a
// refusal leaves the level exactly as stock. A restore that returns anything but
// 1 is a failure, never a partial success.
apply_restore( state )
{
    a = adapter();
    if (!isdefined( a ) || !isdefined( a.restore )) return scripts\zm\_savequit_diag::fail( "restore: no adapter" );
    if (isdefined( a.validate ))
        if (![[a.validate]]( state )) return scripts\zm\_savequit_diag::fail( "restore: refused by validation" );
    if ([[a.restore]]( state ) != 1) return scripts\zm\_savequit_diag::fail( "restore: adapter did not complete" );
    return 1;
}

flush()
{
    rt = scripts\zm\_savequit_integration::install();
    if (!isdefined( rt.flusher )) return 0;
    return [[rt.flusher]]();
}
