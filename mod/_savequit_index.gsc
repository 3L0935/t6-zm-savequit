#include scripts\zm\_savequit_json;
#include scripts\zm\_savequit_codec;
#include scripts\zm\_savequit_schema;
#include scripts\zm\_savequit_store;

// Read-only metadata index for the Saved Games panel.
//
// This module never reads a payload chunk, never repairs, never writes and
// never allocates. A slot whose marker or metadata is inconsistent is skipped
// and counted; a load must call recheck() on the selected row so a stale row
// cannot resume. level.sq_error belongs to writers, so it is saved/restored.

scan()
{
    saved = level.sq_error;
    level.sq_error = "";
    rows = [];
    corrupt = 0;
    for (slot = 0; slot < scripts\zm\_savequit_store::slots(); slot++)
    {
        id = scripts\zm\_savequit_store::raw(slot, "id");
        if (!isdefined(id) || !id.size) continue;
        row = entry(slot, id);
        if (!isdefined(row))
        {
            corrupt++;
            continue;
        }
        rows[rows.size] = row;
    }
    rows = sort(rows);
    level.sq_index_corrupt = corrupt;
    level.sq_index_diag = level.sq_error;
    level.sq_error = saved;
    return rows;
}

// One row, or undefined. Committed marker, compatible version/schema, live
// generation, bank-indexed metadata that matches the marker and identity.
entry(slot, id)
{
    if (!scripts\zm\_savequit_store::map_valid(id)) return undefined;
    h = scripts\zm\_savequit_store::json(slot, "gen");
    if (!isdefined(h) || h.kind != "object") return undefined;
    if (scripts\zm\_savequit_store::string(h, "state") != "committed") return undefined;
    generation = scripts\zm\_savequit_store::number(h, "generation");
    bank = scripts\zm\_savequit_store::number(h, "bank");
    version = scripts\zm\_savequit_store::number(h, "version");
    if (generation < 1 || bank < 0 || bank > 1) return undefined;
    if (!scripts\zm\_savequit_codec::compatible(version, scripts\zm\_savequit_store::string(h, "schema"))) return undefined;
    meta = scripts\zm\_savequit_store::json(slot, "meta");
    if (!isdefined(meta) || meta.kind != "object") return undefined;
    m = at(meta, "" + bank);
    if (!isdefined(m) || m.kind != "object") return undefined;
    if (scripts\zm\_savequit_store::number(m, "generation") != generation) return undefined;
    key = scripts\zm\_savequit_store::string(m, "key");
    // Historical indexes predate the key field and use the map as their id.
    if (version < scripts\zm\_savequit_schema::version() && !key.size) key = scripts\zm\_savequit_store::string(m, "map");
    if (key != id) return undefined;
    round = scripts\zm\_savequit_store::number(m, "round");
    stamp = scripts\zm\_savequit_store::number(m, "timestamp");
    if (round < 1 || stamp < 0) return undefined;
    row = spawnstruct();
    row.slot = slot;
    row.key = id;
    row.map = scripts\zm\_savequit_store::string(m, "map");
    row.round = round;
    row.timestamp = stamp;
    row.order = scripts\zm\_savequit_store::order(h);
    if (row.order < 0) return undefined;
    row.character = scripts\zm\_savequit_store::string(m, "character");
    row.generation = generation;
    return row;
}

// Publication order first; legacy timestamps next, unknown dates last.
// Slot number breaks every tie. No string
// comparison so the order is identical on both builds.
sort(rows)
{
    for (i = 1; i < rows.size; i++)
    {
        row = rows[i];
        j = i - 1;
        while (j >= 0 && after(rows[j], row))
        {
            rows[j + 1] = rows[j];
            j--;
        }
        rows[j + 1] = row;
    }
    return rows;
}

after(a, b)
{
    if (a.order != b.order) return a.order < b.order;
    if (a.timestamp != b.timestamp)
    {
        if (a.timestamp == 0) return 1;
        if (b.timestamp == 0) return 0;
        return a.timestamp < b.timestamp;
    }
    return a.slot > b.slot;
}

// Integration helper, not used by the panel: "is there a save for this map?"
// returns the row or undefined. It scans the rows the caller already has, so it
// never reads the store again; a caller that needs persistence must recheck the
// returned row before resuming.
find(rows, map)
{
    for (i = 0; i < rows.size; i++) if (rows[i].key == map) return rows[i];
    return undefined;
}

// The selected generation can disappear while the panel is open. Rebuild the
// row from the marker only; a mismatch means the payload is gone or replaced.
recheck(row)
{
    if (!isdefined(row)) return 0;
    saved = level.sq_error;
    level.sq_error = "";
    fresh = entry(row.slot, row.key);
    level.sq_error = saved;
    if (!isdefined(fresh)) return 0;
    if (fresh.generation != row.generation) return 0;
    return 1;
}
