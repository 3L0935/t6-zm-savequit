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
