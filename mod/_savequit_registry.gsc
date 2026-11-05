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

// Select the extension at most once per level, as soon as the launch tuple is
// readable. `arm()` may run before `ui_gametype`/`ui_zm_mapstartlocation` are
// observable on the port (research/zone-discriminant.md E1), so every seam that
// needs an adapter retries through here until the tuple resolves. A readable
// tuple with no row is final: that map gets the core alone. Returns 1 when an
// extension is registered.
select()
{
    rt = scripts\zm\_savequit_integration::install();
    if (isdefined(rt.extension_selected)) return rt.extension_selected;
    launch = scripts\zm\_savequit_integration::launch_identity();
    // Not readable yet: retry at map_start/capture/adapter selection.
    if (!isdefined(launch)) return 0;
    id = id_for(launch);
    rt.extension_id = id;
    if (!id.size)
    {
        rt.extension_selected = 0;
        return 0;
    }
    // A row that matched but whose register() declined would mean the table and
    // the live mapname disagree; leave it unlatched so a later read can recover.
    if (!register_for(launch)) return 0;
    rt.extension_selected = 1;
    scripts\zm\_savequit_diag::note("registry: extension " + id);
    return 1;
}

// Stable extension id for diagnostics; "" when the tuple is unknown.
id_for(launch)
{
    if (!isdefined(launch)) return "";
    asset = scripts\zm\_savequit_store::string(launch, "asset");
    mode = scripts\zm\_savequit_store::string(launch, "mode");
    location = scripts\zm\_savequit_store::string(launch, "location");
    rows = entries();
    for (i = 0; i < rows.size; i++)
        if (rows[i].asset == asset && rows[i].mode == mode && rows[i].location == location)
            return rows[i].id;
    return "";
}
