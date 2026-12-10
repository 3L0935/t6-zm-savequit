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
//
// A second table, `families()`, names the map family of the known custom maps
// (research/release-packaging.md part B). It never registers an extension: a `b2w` row
// only records that the map is a waw2bo2 conversion (bundle sq_b2w), and a
// refusing row makes the generic core name the refusal in the restore report.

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
    // Origins generators (research/tomb.md part C). The mode is
    // exact; the location is open (`*`) until the device census E1 of that
    // design measures it: Origins has one start location and the extension
    // reads none.
    entry(rows, "tomb", "zm_tomb", "zclassic", "*",
          scripts\zm\_savequit_tomb::register);
    // Mob of the Dead: afterlife, perk power and the craftables
    // (research/prison.md part A, research/buildables.md part C,
    // research/prison.md part B). One row for the asset: mode and location
    // from the stock map registration, zm_alcatraz_gamemodes.gsc:17 (zclassic,
    // "prison") and zm_prison.gsc:78-79 (default start location "prison").
    // The ghost-phase refusal does not depend on this row: the core capture
    // runs it on any afterlife level.
    entry(rows, "prison", "zm_prison", "zclassic", "prison",
          scripts\zm\_savequit_prison::register);
    // Custom map (WaW conversion), tuple measured on the device save of
    // 2026-11-10: research/power.md part A.
    entry(rows, "ccube", "zm_ccube_u_waw", "zclassic", "default",
          scripts\zm\_savequit_ccube::register);
    // DLC5 (Zombies Declassified): one extension, nine rows of
    // _savequit_dlc5_rows (research/dlc5.md part A). Only zm_factory's tuple
    // is measured (research/dlc5.md part H, device run of
    // 2026-11-05: zm_factory / zclassic / factory). The other eight keep the
    // mode exact and leave the location open (`*`): each map has one start
    // location and the extension reads none. Another gametype (the package's
    // own Grief/Turned modes) matches no row and gets the generic core, named
    // by the dlc5 rows of families().
    entry(rows, "dlc5", "zm_factory", "zclassic", "factory", scripts\zm\_savequit_dlc5::register);
    entry(rows, "dlc5", "zm_prototype", "zclassic", "*", scripts\zm\_savequit_dlc5::register);
    entry(rows, "dlc5", "zm_asylum", "zclassic", "*", scripts\zm\_savequit_dlc5::register);
    entry(rows, "dlc5", "zm_sumpf", "zclassic", "*", scripts\zm\_savequit_dlc5::register);
    entry(rows, "dlc5", "zm_theater", "zclassic", "*", scripts\zm\_savequit_dlc5::register);
    entry(rows, "dlc5", "zm_pentagon", "zclassic", "*", scripts\zm\_savequit_dlc5::register);
    entry(rows, "dlc5", "zm_cosmodrome", "zclassic", "*", scripts\zm\_savequit_dlc5::register);
    entry(rows, "dlc5", "zm_temple", "zclassic", "*", scripts\zm\_savequit_dlc5::register);
    entry(rows, "dlc5", "zm_moon", "zclassic", "*", scripts\zm\_savequit_dlc5::register);
    // T6Requiem 2.4+ launches the DLC5 maps in zstandard
    // (research/t6requiem-port.md §B.3); the updated DLC5 package runs them
    // there (owner report, 2026-12-10). Same extension and rows; the location
    // is left open because no zstandard tuple is measured yet. A tail target
    // the mode lacks skips the tail and keeps power (dlc5_tests).
    entry(rows, "dlc5", "zm_factory", "zstandard", "*", scripts\zm\_savequit_dlc5::register);
    entry(rows, "dlc5", "zm_prototype", "zstandard", "*", scripts\zm\_savequit_dlc5::register);
    entry(rows, "dlc5", "zm_asylum", "zstandard", "*", scripts\zm\_savequit_dlc5::register);
    entry(rows, "dlc5", "zm_sumpf", "zstandard", "*", scripts\zm\_savequit_dlc5::register);
    entry(rows, "dlc5", "zm_theater", "zstandard", "*", scripts\zm\_savequit_dlc5::register);
    entry(rows, "dlc5", "zm_pentagon", "zstandard", "*", scripts\zm\_savequit_dlc5::register);
    entry(rows, "dlc5", "zm_cosmodrome", "zstandard", "*", scripts\zm\_savequit_dlc5::register);
    entry(rows, "dlc5", "zm_temple", "zstandard", "*", scripts\zm\_savequit_dlc5::register);
    entry(rows, "dlc5", "zm_moon", "zstandard", "*", scripts\zm\_savequit_dlc5::register);
    return rows.rows;
}

// A row's location `*` accepts any location of an exact asset and mode; every
// other field is an exact match.
matches(row, asset, mode, location)
{
    if (row.asset != asset || row.mode != mode) return 0;
    return row.location == "*" || row.location == location;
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
        if (!matches(rows[i], asset, mode, location)) continue;
        return [[rows[i].register]]();
    }
    return 0;
}

// Select the extension for this level, retrying until the launch tuple resolves
// positively. `arm()` may run before `ui_gametype`/`ui_zm_mapstartlocation` are
// observable on the port (research/restore.md part C E1), or while they still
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

// Map family of the known custom maps, one row per asset. Keyed by asset only:
// these rows select nothing, so they need no measured launch tuple.
//
// - b2w: waw2bo2 conversions, one uniform converter layer
//   (research/map-families.md §B.5). zm_ccube_u_waw also owns the
//   `ccube` extension row of `entries()`; the other two run the generic core.
// - native-bo2-usermap: BO2 custom maps built on the community `_zm_usermap`
//   template (§6): stock `_zm` stack, world objects spawned by script outside
//   every stock scan. Refused: no extension, the refusal is named.
// - dlc5: the nine Zombies Declassified maps. Their extension is the `dlc5`
//   rows of `entries()`; this row only answers when the generic core runs on
//   one of them instead (a tuple no entry matches): the row's post-switch work
//   is then not replayed, so the generic path names `refused:dlc5:<asset>`.
families()
{
    rows = spawnstruct();
    rows.rows = [];
    family(rows, "b2w", "zm_ccube_u_waw", 0);
    family(rows, "b2w", "zm_ccube_waw", 0);
    family(rows, "b2w", "zm_rancid_waw", 0);
    family(rows, native_usermap_family(), "zm_octagonal", 1);
    family(rows, "dlc5", "zm_prototype", 1);
    family(rows, "dlc5", "zm_asylum", 1);
    family(rows, "dlc5", "zm_sumpf", 1);
    family(rows, "dlc5", "zm_factory", 1);
    family(rows, "dlc5", "zm_theater", 1);
    family(rows, "dlc5", "zm_pentagon", 1);
    family(rows, "dlc5", "zm_cosmodrome", 1);
    family(rows, "dlc5", "zm_temple", 1);
    family(rows, "dlc5", "zm_moon", 1);
    return rows.rows;
}

family(rows, id, asset, refused)
{
    row = spawnstruct();
    row.id = id;
    row.asset = asset;
    row.refused = refused;
    rows.rows[rows.rows.size] = row;
}

native_usermap_family()
{
    return "native-bo2-usermap";
}

// Family row of an asset; undefined for a stock or unknown map.
family_for(asset)
{
    if (!isdefined(asset)) return undefined;
    rows = families();
    for (i = 0; i < rows.size; i++)
        if (rows[i].asset == asset) return rows[i];
    return undefined;
}

// Restore-report label of a refused family, or undefined. A map absent from
// `families()` is still refused as a native usermap when the `_zm_usermap`
// template marked the level (`level._usermap = 1`, set by
// `_zm_usermap::setup_zombie_defaults`, research/release-packaging.md §B.3): that
// covers every map of this type, not only the listed ones.
family_refusal(asset)
{
    if (!isdefined(asset)) return undefined;
    row = family_for(asset);
    if (isdefined(row))
    {
        if (!row.refused) return undefined;
        return "refused:" + row.id + ":" + asset;
    }
    if (isdefined(level._usermap) && level._usermap == 1)
        return "refused:" + native_usermap_family() + ":" + asset;
    return undefined;
}

// Additional refuse-only label of an asset, or undefined: what the map spawns
// outside every stock scan, named next to the family refusal — it describes
// what is not replayed, it never replaces the refusal. Octagonal builds its
// debris obstacles by script (`script_model p_rus_door_roller` +
// `trigger_radius`, no `targetname`, no `zombie_debris` registration), so no
// stock scan can ever see them. Measured: 15 `add_debris_trigger` calls
// (debris_triggers.gsc:20-34 in artifacts/b2w-sample/zm_octagonal/gsc/source/
// mod/scripts/zm/, research/map-families.md §B.6). A label only:
// no replay logic, no save field, no script slot.
family_refusal_additional(asset)
{
    if (isdefined(asset) && asset == "zm_octagonal")
        return "doors-outside-stock-scan:script-spawned-debris";
    return undefined;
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
        if (matches(rows[i], asset, mode, location))
            return rows[i];
    return undefined;
}
