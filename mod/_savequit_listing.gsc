// T6 Save & Quit — read side for the panel and for diagnostics.
//
// Listing is identities, markers and metadata only, never payload chunks (the
// store's documented listing contract). Nothing here writes, waits or touches the
// lifecycle: the panel can call it every frame without side effects.

#include scripts\zm\_savequit_diag;

saves()
{
    out = [];
    rt = scripts\zm\_savequit_integration::install();
    if (!rt.available) return out;
    count = scripts\zm\_savequit_store::slots();
    for (i = 0; i < count; i++)
    {
        map = scripts\zm\_savequit_store::raw( i, "id" );
        if (!isdefined( map ) || !map.size) continue;
        head = scripts\zm\_savequit_store::marker( i );
        if (!isdefined( head )) continue;
        revision = scripts\zm\_savequit_store::number( head, "version" );
        schema = scripts\zm\_savequit_store::string( head, "schema" );
        if (!scripts\zm\_savequit_codec::compatible( revision, schema )) continue;
        if (scripts\zm\_savequit_store::string( head, "state" ) != "committed") continue;
        bank = scripts\zm\_savequit_store::number( head, "bank" );
        index = scripts\zm\_savequit_store::json( i, "meta" );
        entry = scripts\zm\_savequit_json::at( index, "" + bank );
        key = scripts\zm\_savequit_store::string( entry, "key" );
        // Legacy metadata has only its map-only identity.
        if (revision < scripts\zm\_savequit_schema::version() && !key.size) key = scripts\zm\_savequit_store::string( entry, "map" );
        if (key != map) continue;
        if (scripts\zm\_savequit_store::number( entry, "generation" ) != scripts\zm\_savequit_store::number( head, "generation" )) continue;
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
// `trace` and `intent_decidable` are part of the contract so the panel never has
// to read level.sq_runtime directly.
status()
{
    rt = scripts\zm\_savequit_integration::install();
    out = spawnstruct();
    out.ready = rt.ready;
    out.target = rt.target;
    out.available = rt.available;
    out.intent = rt.intent;
    out.intent_decidable = scripts\zm\_savequit_integration::intent_decidable();
    out.map = scripts\zm\_savequit_integration::map_key();
    out.disabled = rt.disabled;
    out.late = rt.late;
    out.pending = rt.pending;
    out.restored = rt.restored;
    out.restore_failed = rt.restore_failed;
    out.writes = rt.writes;
    out.saved_round = rt.saved_round;
    out.entry_armed = rt.entry_armed;
    out.entry_open = rt.entry_open;
    out.error = level.sq_error;
    out.trace = scripts\zm\_savequit_diag::trace();
    return out;
}
