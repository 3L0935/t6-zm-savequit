// Static extension registry (v1 delivery path).
//
// Authority: research/generic-core-design.md section 3.1 (orchestrator decision
// 2026-11-05). A launch identity is the complete measured tuple (asset, mode,
// location). One row maps that tuple to the extension entry point. An identity
// absent from this table is a supported installation mode: the mandatory core
// runs alone and names its omissions.
//
// This table replaces the previous hard-coded dispatch in `_savequit_main` and
// `_savequit_integration`. Adding a map extension is one row; there is no
// dynamic discovery, no file-presence probe and no loader dependency.
//
// The rows are the measured tuples already accepted by the shipped adapters.
// They are evidence, not a universal support promise.
//
// v1 allows exactly one extension per asset: `_savequit_adapters::adapter`
// matches the registered extension by asset name, and this table is the only
// place that registers one. A future second row for the same asset must make
// that selection tuple-aware before it can be added.

entries()
{
    // A plain array argument is not shared on the T6Requiem VM, so the builder
    // carries it in a struct, like _savequit_schema::fields.
    rows = spawnstruct();
    rows.rows = [];
    entry(rows, "transit", "zm_transit", "zclassic", "transit",
          scripts\zm\_savequit_transit::register);
    entry(rows, "transit", "zm_transit", "zstandard", "transit",
          scripts\zm\_savequit_transit::register);
    entry(rows, "transit", "zm_transit", "zstandard", "town",
          scripts\zm\_savequit_transit::register);
    entry(rows, "transit", "zm_transit", "zstandard", "farm",
          scripts\zm\_savequit_transit::register);
    entry(rows, "nuketown", "zm_nuked", "zstandard", "nuked",
          scripts\zm\_savequit_nuketown::register);
    entry(rows, "highrise", "zm_highrise", "zclassic", "rooftop",
          scripts\zm\_savequit_highrise::register);
    // Custom map (WaW conversion), tuple measured on the device save of
    // 2026-11-10: research/power-replay-generic.md.
    entry(rows, "ccube", "zm_ccube_u_waw", "zclassic", "default",
          scripts\zm\_savequit_ccube::register);
    return rows.rows;
}

entry(rows, id, asset, mode, location, register)
{
    row = spawnstruct();
    row.id = id;
    row.asset = asset;
    row.mode = mode;
    row.location = location;
    row.register = register;
    rows.rows[rows.rows.size] = row;
}

// Register the single extension whose exact tuple matches. Returns 1 when one
// was registered, 0 when the map gets the core alone. The caller still registers
// the generic core fallback, so this never decides support.
register_for(launch)
{
    if (!isdefined(launch)) return 0;
    asset = scripts\zm\_savequit_store::string(launch, "asset");
    mode = scripts\zm\_savequit_store::string(launch, "mode");
    location = scripts\zm\_savequit_store::string(launch, "location");
    rows = entries();
    for (i = 0; i < rows.size; i++)
    {
        if (rows[i].asset != asset || rows[i].mode != mode || rows[i].location != location) continue;
        return [[rows[i].register]]();
    }
    return 0;
}

// Select the extension for this level, retrying until the launch tuple resolves
// positively. `arm()` may run before `ui_gametype`/`ui_zm_mapstartlocation` are
// observable on the port (research/zone-discriminant.md E1), or while they still
// carry the previous game's values, so every seam that needs an adapter retries
// through here and `live_launch()` re-reads them instead of trusting a cached
// copy.
//
// Only a POSITIVE match is latched. A readable tuple with no row is not final:
// it can be stale or unreadable, and latching core-only there would silently
// downgrade a map that owns an extension. The selection stays unresolved and is
// retried by `adapter()`/`map_start()`. Returns 1 when an extension is
// registered.
select()
{
    rt = scripts\zm\_savequit_integration::install();
    launch = scripts\zm\_savequit_integration::live_launch();
    if (!isdefined(launch)) return latched(rt);
    row = row_for(launch);
    if (!isdefined(row)) return latched(rt);
    key = row.asset + "/" + row.mode + "/" + row.location;
    // Already resolved: the same row is idempotent, a different one is a
    // disagreement between two reads of the same level. Keep the first
    // extension and name the conflict instead of swapping silently.
    if (isdefined(rt.extension_selected) && rt.extension_selected)
    {
        if (rt.extension_key != key && !isdefined(rt.extension_disagreement))
        {
            rt.extension_disagreement = rt.extension_key + " vs " + key;
            scripts\zm\_savequit_diag::note("registry: disagreement "
                + rt.extension_disagreement + " (kept " + rt.extension_key + ")");
        }
        return 1;
    }
    // A row that matched but whose register() declined would mean the table and
    // the live mapname disagree; leave it unlatched so a later read can recover.
    if (!register_for(launch)) return 0;
    rt.extension_id = row.id;
    rt.extension_key = key;
    rt.extension_selected = 1;
    scripts\zm\_savequit_diag::note("registry: extension " + row.id);
    return 1;
}

// Positive selection only; an unresolved level has no answer yet.
latched(rt)
{
    if (!isdefined(rt.extension_selected)) return 0;
    return rt.extension_selected;
}

// Exact registry row; undefined when the tuple is unknown.
row_for(launch)
{
    if (!isdefined(launch)) return undefined;
    asset = scripts\zm\_savequit_store::string(launch, "asset");
    mode = scripts\zm\_savequit_store::string(launch, "mode");
    location = scripts\zm\_savequit_store::string(launch, "location");
    rows = entries();
    for (i = 0; i < rows.size; i++)
        if (rows[i].asset == asset && rows[i].mode == mode && rows[i].location == location)
            return rows[i];
    return undefined;
}
