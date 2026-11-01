// T6 Save & Quit — in-world save entry (arbitration 2026-10-29, SPEC §3.3).
//
// A use volume is placed at the inter-round boundary and a debounced
// `usebuttonpressed()` read opens the Save & Quit confirmation through the panel
// seam. The entry never exits the match: confirming calls keep_save() and gives
// control back. The panel decides whether to call voluntary_quit().
//
// Why these primitives (research/gsc-input-and-pause.md §1.1, §1.4):
//   - `trigger_radius_use` is a runtime-spawnable trigger classname: nine stock
//     spawn sites exist in the regenerated PC tree, six of them using
//     ( origin, spawnflags, radius, height ) (_zm_unitrigger.gsc:557,
//     _zm_sidequests.gsc:548, _zm_utility.gsc:4601, _zm_perks.gsc:2887,
//     _zm_equip_hacker.gsc:220/:620), one four-argument and two classname+origin
//     only; _load.gsc:146-147 lists the map-placed `trigger_use` classname. The
//     stock sites configure and consume it (cursor hint, hint string, targetname,
//     triggerignoreteam, waittill "trigger"); we do none of that: the volume is
//     only the visible anchor, the press is read globally and the distance is
//     measured in script.
//   - `usebuttonpressed()` is one of the 16 real gameplay-button reads. Its body
//     OR-s the current and previous button word, so a press stays true for at
//     least two frames: `poll()` consumes a press only on the release edge.
//
// Degradation: no installer, no map key, no player or no panel provider means the
// entry does nothing and the level plays exactly as stock.

#include scripts\zm\_savequit_diag;

entry_radius() { return 96; }
entry_height() { return 48; }
entry_tag() { return "savequit_entry"; }

// The players of this level, or undefined before the client exists.
//
// `get_players()` is a stock *script* helper (maps/mp/_utility.gsc:
// `players = getplayers(); return players;`), not a builtin: the Android guest
// has no `get_players` row and would not resolve it from a mod script. Call the
// builtin it wraps instead; it is registered on both targets (guest table entry
// 0x1ed8210, PC 0xd42d90, builtin 0x2ae). It yields one element per connected
// client, so solo has exactly one and there is no duplicate to filter; the
// isdefined/size guard covers a build that returns undefined instead of an
// empty array when no client exists. `_savequit_resume::sq_first_player()` uses
// the same primitive.
first_player()
{
    players = getplayers();
    if (!isdefined( players ) || !players.size) return undefined;
    return players[0];
}

// Place (or refresh) the volume where the player stands when the boundary save
// was written. Idempotent: the previous volume is removed first.
arm( map )
{
    rt = scripts\zm\_savequit_integration::install();
    if (!scripts\zm\_savequit_integration::available() || rt.restore_failed) return 0;
    if (!isdefined( map ) || !map.size) return 0;
    player = first_player();
    if (!isdefined( player ))
    {
        note( "entry: no player" );
        return 0;
    }
    disarm();
    origin = player.origin;
    volume = spawn( "trigger_radius_use", origin, 0, entry_radius(), entry_height() );
    if (!isdefined( volume )) return fail( "entry: volume not spawned" );
    volume.script_noteworthy = entry_tag();
    level.sq_entry_volume = volume;
    rt.entry_origin = origin;
    rt.entry_map = map;
    rt.entry_armed = 1;
    rt.entry_open = 0;
    rt.entry_press = 0;
    note( "entry: armed at round " + scripts\zm\_savequit_integration::round_number() );
    return 1;
}

// Remove the volume. Called before a refresh, on map teardown and on a refused
// confirmation. Safe when nothing was placed.
disarm()
{
    rt = scripts\zm\_savequit_integration::install();
    rt.entry_armed = 0;
    if (rt.entry_open) scripts\zm\_savequit_integration::panel( 0 );
    rt.entry_open = 0;
    rt.entry_press = 0;
    if (isdefined( level.sq_entry_volume ))
    {
        level.sq_entry_volume delete();
        level.sq_entry_volume = undefined;
    }
    return 1;
}

// One poll step. Returns 1 only when it opened the confirmation, so a caller can
// count openings. Never waits, never blocks: the panel provider owns the HUD.
poll()
{
    rt = scripts\zm\_savequit_integration::install();
    if (!rt.available || !rt.entry_armed) return 0;
    if (!rt.entry_map.size) return 0;
    if (scripts\zm\_savequit_integration::map_key() != rt.entry_map) return 0;
    player = first_player();
    if (!isdefined( player )) return 0;
    if (rt.entry_open) return 0;
    if (distance( player.origin, rt.entry_origin ) > entry_radius())
    {
        rt.entry_press = 0;
        return 0;
    }
    if (!( player usebuttonpressed() ))
    {
        rt.entry_press = 0;
        return 0;
    }
    if (rt.entry_press) return 0;   // held: the builtin OR-s two button words
    rt.entry_press = 1;
    if (scripts\zm\_savequit_integration::panel( 1 ) != 1) return 0;
    rt.entry_open = 1;
    return 1;
}

// Confirmation accepted: make the boundary save durable and close the panel.
// Does not leave the match and does not set the quitting flag, so a later real
// death still destroys the save.
confirm()
{
    rt = scripts\zm\_savequit_integration::install();
    if (!rt.available || !rt.entry_armed) return 0;
    note( "entry: confirmed" );
    ok = scripts\zm\_savequit_integration::keep_save();
    if (!ok) return 0; // Keep the panel open so its provider can show sq_error.
    close();
    return ok;
}

// Panel cancelled, or the seam wants the HUD back: keep the volume usable.
close()
{
    rt = scripts\zm\_savequit_integration::install();
    rt.entry_open = 0;
    // Keep the consumed press until poll observes a release.
    scripts\zm\_savequit_integration::panel( 0 );
    return 1;
}
