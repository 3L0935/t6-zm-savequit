// T6 Save & Quit — diagnostics that never reach a developer print.
//
// PrintLine / println / iprintln are reported to crash the Android port
// (docs/SPEC-v1.md §1.1), so every observation goes to `level.sq_error` and to a
// small in-memory ring (8 entries) that a HUD panel reads through the listing
// contract. Nothing here waits, allocates an entity or calls the engine.

trace_limit() { return 8; }

// Append one tag. Silent before install() created level.sq_runtime, so a failure
// during early initialisation still leaves level.sq_error set.
note( tag )
{
    rt = level.sq_runtime;
    if (!isdefined( rt )) return 0;
    if (!isdefined( rt.trace )) rt.trace = [];
    if (isdefined( tag ) && tag.size) rt.trace[rt.trace.size] = tag;
    first = rt.trace.size - trace_limit();
    if (first <= 0) return 1;
    keep = [];
    for (i = first; i < rt.trace.size; i++) keep[keep.size] = rt.trace[i];
    rt.trace = keep;
    return 1;
}

// Record a failure and return 0 so seams can `return fail( ... )`.
fail( message )
{
    level.sq_error = message;
    note( message );
    return 0;
}

// Copy of the ring: a panel must not be able to mutate the runtime struct.
trace()
{
    out = [];
    rt = level.sq_runtime;
    if (!isdefined( rt ) || !isdefined( rt.trace )) return out;
    for (i = 0; i < rt.trace.size; i++) out[out.size] = rt.trace[i];
    return out;
}
