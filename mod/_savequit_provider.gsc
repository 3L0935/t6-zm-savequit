// T6 Save & Quit — HUD provider and deferred map-start choice.
// Diagnostics go to the trace ring, never to a developer print.

#include scripts\zm\_savequit_diag;
#include scripts\zm\_savequit_players;
#include scripts\zm\_savequit_labels;

// --- provider state -------------------------------------------------------

// Attached lazily to the shared runtime so install() stays the single allocator
// of level.sq_runtime and a second provider pass cannot reset the first one.
provider_state()
{
    rt = scripts\zm\_savequit_integration::install();
    if (!isdefined( rt.provider ))
    {
        rt.provider = spawnstruct();
        rt.provider.open = 0;
        rt.provider.player = undefined;
    }
    return rt.provider;
}

// The question must not hold the gate forever: after the deadline the panel
// closes and the default RESUME is kept. The gate uses a fixed 90 s budget;
// a lab run may override it through level.sq_choice_timeout_ms.
startup_choice_timeout_ms()
{
    if (isdefined( level.sq_choice_timeout_ms )) return int( level.sq_choice_timeout_ms );
    return 90000;
}

// The player lookup lives in `_savequit_players.gsc`: one definition shared with
// the entry, the resume hook and the transit adapter, and it calls the builtin
// `getplayers()` because the stock helper wrapping it is not registered on the
// Android guest (research/android-call-surface.md).

// --- registry -------------------------------------------------------------

// Called once from _savequit_main::arm(). register_panel stores a reference, so
// this installs no HUD and can run before any player exists.
register()
{
    return scripts\zm\_savequit_adapters::register_panel( scripts\zm\_savequit_provider::provider_panel );
}

// --- panel contract -------------------------------------------------------

// Close: forward to the HUD and report whether something was really open.
// Open: the map-start question while the gate is still open, the round driver
// has not passed it and no intent is set; otherwise the consultation list,
// which is the only other surface the in-world entry may reach.
provider_panel( open )
{
    rt = scripts\zm\_savequit_integration::install();
    p = provider_state();
    if (open != 1)
    {
        if (!p.open) return 0;
        player = p.player;
        p.open = 0;
        p.player = undefined;
        p.next_launch_choice = 0;
        release_entry();
        note( "provider: closed" );
        if (!isdefined( player )) return 0;
        // Report what the HUD really did: a panel closed by death or by the
        // round boundary is already gone, and saying "closed" would be a lie.
        return scripts\zm\_savequit_hud::close( player );
    }
    if (p.open) return 1;
    if (!rt.available)
    {
        note( "provider: save keys not declared" );
        return 0;
    }
    if (rt.disabled || rt.restore_failed) return 0;
    map = scripts\zm\_savequit_integration::map_key();
    if (!map.size) return 0;
    player = sq_first_player();
    if (!isdefined( player ))
    {
        note( "provider: no player" );
        return 0;
    }
    // D2: once the round driver passed a gate that never ran, the choice would
    // open over a running spawner, so the list is served instead. The latch
    // lives on the level's runtime, so the note is written once per level and
    // not on every reopen.
    if (scripts\zm\_savequit_integration::gate_bypassed() && !isdefined( p.bypass_noted ))
    {
        p.bypass_noted = 1;
        note( "provider: gate bypassed" );
    }
    if (scripts\zm\_savequit_integration::choice_decidable() && rt.intent == "none")
    {
        row = save_row( scripts\zm\_savequit_integration::slot_key() );
        if (!isdefined( row )) return 0;
        return provider_open_choice( player, row );
    }
    return provider_open_list( player );
}

// Called from the round driver's synchronous start callback: answers without
// waiting. A committed save for this map resumes; with nothing to resume the
// intent stays "none" and the run writes its first boundary save.
resume_if_saved()
{
    rt = scripts\zm\_savequit_integration::install();
    if (!rt.available || rt.disabled || rt.restore_failed) return 0;
    if (rt.intent != "none") return 0;
    if (!scripts\zm\_savequit_integration::intent_decidable()) return 0;
    row = save_row( scripts\zm\_savequit_integration::slot_key() );
    if (!isdefined( row )) return 0;
    scripts\zm\_savequit_integration::set_intent( "resume" );
    p = provider_state();
    p.startup_pending = 1;
    note( "provider: auto resume for " + rt.map );
    return 1;
}

// Retry until a real choice panel is open. A failed attempt remains pending.
startup_tick()
{
    p = provider_state();
    if (!isdefined(p.startup_pending) || !p.startup_pending) return 0;
    rt = scripts\zm\_savequit_integration::install();
    if (!rt.entered || !rt.restored || rt.disabled || rt.restore_failed) return 0;
    if (p.open) return 0;
    player = sq_first_player();
    row = save_row(scripts\zm\_savequit_integration::slot_key());
    if (!isdefined(player) || !isdefined(row))
    {
        if (!isdefined(p.startup_error) || p.startup_error != "missing player or save")
            note("provider: startup retry missing player or save");
        p.startup_error = "missing player or save";
        return 0;
    }
    p.next_launch_choice = 1;
    if (!provider_open_choice(player, row))
    {
        p.next_launch_choice = 0;
        if (!isdefined(p.startup_error) || p.startup_error != "open failed")
            note("provider: startup retry open failed");
        p.startup_error = "open failed";
        return 0;
    }
    p.startup_pending = 0;
    p.startup_error = "";
    return 1;
}

// The round driver remains held until the player decides or the deadline expires.
hold_choice()
{
    rt = scripts\zm\_savequit_integration::install();
    p = provider_state();
    if (!rt.available || rt.disabled || rt.restore_failed || rt.intent != "none") return 0;
    if (!scripts\zm\_savequit_integration::intent_decidable()) return 0;
    row = save_row(scripts\zm\_savequit_integration::slot_key());
    if (!isdefined(row)) return 0;
    p.startup_pending = 0;
    p.startup_gate = 1;
    p.startup_started = gettime();
    while (rt.intent == "none" && gettime() - p.startup_started < startup_choice_timeout_ms())
    {
        if (!p.open)
        {
            player = sq_first_player();
            if (isdefined(player)) provider_open_choice(player, row);
        }
        wait 0.05;
    }
    if (p.open) provider_panel(0);
    p.startup_gate = 0;
    if (rt.intent == "none")
    {
        scripts\zm\_savequit_integration::set_intent("resume");
        note("provider: startup timeout resume");
    }
    note("provider: gate choice " + rt.intent);
    // The menu is gone but the gate has not restored anything yet. The line
    // stays until the gate returns (_savequit_status::phase_step); the
    // deadline is only the fail-open bound, which clears it without LOADED.
    loading();
    return 1;
}

// A resume decided before the gate (launch intent): the panel never opened,
// so hold_choice() raised nothing. Same line, same end rule.
loading_decided()
{
    rt = scripts\zm\_savequit_integration::install();
    if (rt.intent != "resume" || !scripts\zm\_savequit_integration::active()) return 0;
    return loading();
}

loading()
{
    return scripts\zm\_savequit_hud::status(sq_first_player(), "LOADING...", "loading",
        gettime() + scripts\zm\_savequit_status::loading_bound_ms());
}

// Called from the entry loop: closes a deferred choice nobody answered.
startup_timeout_tick()
{
    p = provider_state();
    if (!isdefined( p.next_launch_choice ) || !p.next_launch_choice || !p.open) return 0;
    player = p.player;
    if (!isdefined( player ) || !scripts\zm\_savequit_hud::is_open( player ) ||
        scripts\zm\_savequit_hud::session( player ) != p.startup_session)
    {
        p.next_launch_choice = 0;
        return 0;
    }
    if (gettime() - p.startup_started < startup_choice_timeout_ms()) return 0;
    p.next_launch_choice = 0;
    provider_panel( 0 );
    note( "provider: startup timeout resume" );
    return 1;
}

// End of map. The HUD thread dies with the level, so release what can still be
// released and forget the session; the intent is untouched.
provider_shutdown()
{
    p = provider_state();
    if (p.open) provider_panel( 0 );
    p.open = 0;
    p.player = undefined;
    return 1;
}

// --- surfaces -------------------------------------------------------------

provider_open_choice( player, row )
{
    rt = scripts\zm\_savequit_integration::install();
    p = provider_state();
    state = save_state( scripts\zm\_savequit_integration::slot_key() );
    rows = choice_rows( row );
    if (isdefined( p.next_launch_choice ) && p.next_launch_choice)
    {
        rows[1].label = "NEW GAME\nREPLACE SAVE\nNEXT LAUNCH";
        rows[2].label = "NEW GAME\nNO SAVING\nNEXT LAUNCH";
    }
    inv = inventory( state, rt.map );
    if (scripts\zm\_savequit_hud::open( player, "choice", rows,
            scripts\zm\_savequit_provider::choice_selected,
            scripts\zm\_savequit_provider::choice_dismissed ) != 1) return 0;
    scripts\zm\_savequit_hud::set_header( player, choice_header( row ) );
    scripts\zm\_savequit_hud::show_inventory( player, inv );
    p.open = 1;
    p.player = player;
    p.startup_started = gettime();
    p.startup_session = scripts\zm\_savequit_hud::session( player );
    note( "provider: choice open" );
    return 1;
}

// The consultation list is read-only in this task: selecting a row closes it and
// reports the identity, nothing is restored mid-round (that decision belongs to
// the map-start gate above).
provider_open_list( player )
{
    p = provider_state();
    rows = scripts\zm\_savequit_index::scan();
    if (!rows.size)
    {
        note( "provider: no saved games" );
        return 0;
    }
    if (scripts\zm\_savequit_hud::open( player, "list", rows,
            scripts\zm\_savequit_provider::list_selected,
            scripts\zm\_savequit_provider::choice_dismissed ) != 1) return 0;
    p.open = 1;
    p.player = player;
    note( "provider: list open" );
    return 1;
}

// --- HUD callbacks --------------------------------------------------------

// The HUD destroyed its elements before this runs. Setting the intent is the
// decision the round gate was waiting for; a refusal after the gate is recorded
// instead of pretending the choice applied.
choice_selected( player, key )
{
    p = provider_state();
    p.open = 0;
    p.player = undefined;
    release_entry();
    note( "provider: intent " + key );
    if (isdefined( p.next_launch_choice ) && p.next_launch_choice)
    {
        p.next_launch_choice = 0;
        if (key == "resume") return 1;
        if (key != "new_replace" && key != "new_nosave") return fail( "provider: unknown intent" );
        setdvar( "sq_intent", key );
        scripts\zm\_savequit_adapters::flush();
        note( "provider: next launch " + key );
        return 1;
    }
    return scripts\zm\_savequit_integration::set_intent( key );
}

// Back, death or a replacing panel: the intent stays exactly as it was.
choice_dismissed( player )
{
    p = provider_state();
    p.open = 0;
    p.player = undefined;
    release_entry();
    p.next_launch_choice = 0;
    note( "provider: dismissed" );
    return 1;
}

list_selected( player, map, generation )
{
    note( "provider: listed " + map );
    return 1;
}

// The in-world entry owns `rt.entry_open`: `entry::poll()` sets it after the
// panel seam returned 1, and `entry::close()` clears it. But the provider closes
// its own list on a selection, a back, a death and the round boundary, and the
// entry never sees those: without this release, `entry::poll()` returns 0 for
// the rest of the round because it believes its panel is still on screen. The
// provider is the only component that knows the panel is gone, so it clears the
// latch. Harmless for the map-start choice, where the entry never set it.
release_entry()
{
    rt = scripts\zm\_savequit_integration::install();
    rt.entry_open = 0;
    return 1;
}

// --- content --------------------------------------------------------------

// One committed row for this map, or undefined. index::scan is metadata-only and
// never reads a payload chunk.
save_row( map )
{
    if (!isdefined( map ) || !map.size) return undefined;
    rows = scripts\zm\_savequit_index::scan();
    return scripts\zm\_savequit_index::find( rows, map );
}

// Full state for the inventory summary. A committed marker whose payload does
// not decode is reported and simply leaves the summary empty; RESUME then fails
// loudly in map_start(), which is the load gate.
save_state( map )
{
    level.sq_error = "";
    state = scripts\zm\_savequit_store::read( map );
    if (!isdefined( state ))
    {
        note( "provider: save unreadable: " + level.sq_error );
        return undefined;
    }
    return state;
}

// "TRANZIT - ROUND 7". ASCII only: the default font is not proven to carry the
// middle dot or other typographic glyphs (research/saved-games-panel.md).
choice_header( row )
{
    suffix = " - ROUND " + row.round;
    return shorten( display_map( row ), 40 - suffix.size ) + suffix;
}

choice_rows( row )
{
    rows = [];
    r = spawnstruct();
    r.key = "resume";
    r.label = "RESUME\nROUND " + row.round;
    rows[rows.size] = r;
    r = spawnstruct();
    r.key = "new_replace";
    r.label = "NEW GAME\nREPLACE THE SAVE";
    rows[rows.size] = r;
    r = spawnstruct();
    r.key = "new_nosave";
    r.label = "NEW GAME\nNO SAVING";
    rows[rows.size] = r;
    return rows;
}

// The inventory column is budgeted in lines, and the perk text block below it
// is what makes the budget tight: a perk with no proven material on this map is
// a label, not a 20-unit icon. So the third weapon line belongs to the text —
// research/hud-provider.md, "Text fallback block". The two limits are declared
// once here, because the HUD and the offline tests both read this file.
weapon_max() { return 3; }
fallback_weapon_max() { return 2; }

// Weapons and their counters occupy at most two lines each. Equipment shares
// the heading element so three large weapon records still fit above the perks.
//
// Line budget. With every perk drawn as an icon the panel keeps three weapon
// lines and the equipment line. As soon as one saved perk falls back to text,
// the panel keeps two weapon lines and drops the equipment line: the third
// line is the text's. On TranZit that is exactly Mule Kick, which grants a
// third weapon and whose icon material the map does not precache. The saved
// third weapon is then not shown — a documented cost, not a bug
// (notes/BACKLOG.md, "Panel: third weapon under a text fallback"). The two
// shown are the first two slots, i.e. the conventional primaries; Mule Kick's
// weapon is the third slot.
//
// A compact variant that keeps all three weapons needs a measured line height
// and glyph advance first: the numbers the offline budget uses are a declared
// hypothesis, and the only measurement available (a re-read of two rejected
// device frames, research/panel-text-scale.md §1.2/§2.3) proves the size
// discontinuity, not a per-scale layout. That variant stays closed until the
// P5 width page runs.
inventory( state, map )
{
    inv = spawnstruct();
    inv.rows = [];
    inv.perks = [];
    inv.equipment = "";
    inv.text_perks = 0;
    if (!isdefined( state )) return inv;
    // Perks first: their material is what decides the weapon budget.
    perks = scripts\zm\_savequit_json::at( state, "perks" );
    if (isdefined( perks ) && perks.kind == "array")
    {
        for (i = 0; i < perks.items.size; i++)
        {
            node = perks.items[i];
            if (!isdefined( node ) || node.kind != "string" || !node.value.size) continue;
            row = perk_row( node.value, map );
            if (!row.material.size) inv.text_perks = inv.text_perks + 1;
            inv.perks[inv.perks.size] = row;
        }
    }
    limit = weapon_max();
    if (inv.text_perks > 0) limit = fallback_weapon_max();
    weapons = scripts\zm\_savequit_json::at( state, "weapons" );
    if (isdefined( weapons ) && weapons.kind == "array")
    {
        for (i = 0; i < weapons.items.size && inv.rows.size < limit; i++)
        {
            w = weapons.items[i];
            if (!isdefined( w ) || w.kind == "null") continue;
            line = weapon_line( w );
            if (line.size) inv.rows[inv.rows.size] = line;
        }
    }
    if (inv.text_perks == 0)
    {
        equipment = scripts\zm\_savequit_json::at( state, "equipment" );
        if (isdefined( equipment ) && equipment.kind == "array")
        {
            line = equipment_line( equipment );
            inv.equipment = line;
        }
    }
    return inv;
}

weapon_line( w )
{
    id = scripts\zm\_savequit_store::string( w, "id" );
    if (!id.size) return "";
    clip = scripts\zm\_savequit_store::number( w, "clip" );
    reserve = scripts\zm\_savequit_store::number( w, "reserve" );
    upgrade = scripts\zm\_savequit_store::number( w, "upgrade" );
    suffix = "  " + clip + "/" + reserve;
    if (upgrade > 0) suffix = suffix + "  UP";
    name = display_id( id );
    if (name.size + suffix.size <= 25) return name + suffix;
    // The two maximum 32-bit counters and UP fit together in 25 characters.
    counters = "" + clip + "/" + reserve;
    if (upgrade > 0) counters = counters + " UP";
    return name + "\n" + counters;
}

equipment_line( equipment )
{
    line = "";
    count = 0;
    for (i = 0; i < equipment.items.size; i++)
    {
        node = equipment.items[i];
        if (!isdefined( node ) || node.kind != "string" || !node.value.size) continue;
        if (count >= 3) break;
        if (count) line = line + " + ";
        line = line + display_id( node.value );
        count = count + 1;
    }
    return shorten( line, 25 );
}

// --- perk table -----------------------------------------------------------

// ONE table for everything the panel needs to know about a perk: the id the
// capture writes, the on-screen name, the stock icon material and the maps whose
// fastfile really holds that material. `perk_row()` is the only reader; there is
// no second label or material lookup anywhere else.
//
// Labels. A label is the English hint string the stock perk machine prints
// (`_zm_perks.gsc::reset_vending_hint_string`, perk id -> string key) read from
// the extracted localization table, not a name invented here:
//   specialty_armorvest                _zm_perks.gsc:1602 -> ZOMBIE_PERK_JUGGERNAUT
//                                      en_patch_zm.str:3184 "Jugger-Nog"
//   specialty_quickrevive              _zm_perks.gsc:1606 -> ZOMBIE_PERK_QUICKREVIVE
//                                      en_patch_zm.str:4018 "Revive"
//   specialty_fastreload               _zm_perks.gsc:1614 -> ZOMBIE_PERK_FASTRELOAD
//                                      en_patch_zm.str:6850 "Speed Cola"
//   specialty_rof                      _zm_perks.gsc:1618 -> ZOMBIE_PERK_DOUBLETAP
//                                      en_patch_zm.str:3361 "Double Tap Root Beer"
//   specialty_longersprint             _zm_perks.gsc:1622 -> ZOMBIE_PERK_MARATHON
//                                      en_patch_zm.str:5059 "Stamin-Up"
//   specialty_deadshot                 _zm_perks.gsc:1626 -> ZOMBIE_PERK_DEADSHOT
//                                      en_patch_zm.str:5056 "Deadshot Daiquiri"
//   specialty_additionalprimaryweapon  _zm_perks.gsc:1630 -> ZOMBIE_PERK_ADDITIONALPRIMARYWEAPON
//                                      en_patch_zm.str:5791 "Mule Kick"
//   specialty_scavenger                _zm_perks.gsc:1634 -> ZOMBIE_PERK_TOMBSTONE
//                                      en_patch_zm.str:3154 "Tombstone"
//   specialty_finalstand               _zm_perks.gsc:1638 -> ZOMBIE_PERK_CHUGABUD
//                                      en_patch_zm.str:211 "Who's Who"
//   specialty_grenadepulldeath         _zm_perk_electric_cherry.gsc:14 -> ZM_PRISON_PERK_CHERRY
//                                      en_zm_prison.str:88 "Electric Cherry"
//
// Materials. Each one is a material the map zones actually list
// (research/evidence/hud-provider/perk-materials.txt). The `zones` column is the
// per-map availability answer: a material is drawn only on a map whose fastfile
// holds it, because `setshader` on an unresolved name is a white square. Mule
// Kick, for instance, has no icon on TranZit (only zm_tomb, zm_buried and
// zm_highrise precache it) and Deadshot has none on TranZit; there the perk keeps
// its text label. Modded maps are absent from every row on purpose: their zone
// content is unknown, so every perk falls back to text instead of guessing.
//
// Ids not listed here keep the name derived from the id as text. That covers
// `specialty_zomblood` (the Vulture-Aid hint string exists at en_patch_zm.str:5551
// but no extracted script binds it to that perk id) and `specialty_flakjacket`
// (absent from reset_vending_hint_string). Both decisions are in
// research/hud-provider.md.
// Perk fallback cells are 90 units apart. Eleven characters at the offline
// eight-unit advance estimate fit that budget; actual glyph widths need a probe.
perk_text_max() { return 11; }

perk_table()
{
    table = [];
    table = push_perk( table, "specialty_armorvest", "JUGGER-NOG", "specialty_juggernaut_zombies",
               perk_zones( "zm_transit", "zm_prison", "zm_tomb", "zm_buried", "zm_highrise", "zm_nuked" ) );
    table = push_perk( table, "specialty_quickrevive", "REVIVE", "specialty_quickrevive_zombies",
               perk_zones( "zm_transit", "zm_prison", "zm_tomb", "zm_buried", "zm_highrise", "zm_nuked" ) );
    table = push_perk( table, "specialty_fastreload", "SPEED COLA", "specialty_fastreload_zombies",
               perk_zones( "zm_transit", "zm_prison", "zm_tomb", "zm_buried", "zm_highrise", "zm_nuked" ) );
    table = push_perk( table, "specialty_rof", "DOUBLE TAP ROOT BEER", "specialty_doubletap_zombies",
               perk_zones( "zm_transit", "zm_prison", "zm_tomb", "zm_buried", "zm_highrise", "zm_nuked" ) );
    table = push_perk( table, "specialty_longersprint", "STAMIN-UP", "specialty_marathon_zombies",
               perk_zones( "zm_transit", "zm_tomb", "zm_buried" ) );
    table = push_perk( table, "specialty_deadshot", "DEADSHOT DAIQUIRI", "specialty_ads_zombies",
               perk_zones( "zm_prison", "zm_tomb" ) );
    table = push_perk( table, "specialty_additionalprimaryweapon", "MULE KICK", "specialty_additionalprimaryweapon_zombies",
               perk_zones( "zm_tomb", "zm_buried", "zm_highrise" ) );
    table = push_perk( table, "specialty_scavenger", "TOMBSTONE", "specialty_tombstone_zombies",
               perk_zones( "zm_transit" ) );
    table = push_perk( table, "specialty_finalstand", "WHO'S WHO", "",
               perk_zones( "zm_transit", "zm_prison", "zm_tomb", "zm_buried", "zm_highrise", "zm_nuked" ) );
    table = push_perk( table, "specialty_grenadepulldeath", "ELECTRIC CHERRY", "specialty_electric_cherry_zombie",
               perk_zones( "zm_prison", "zm_tomb" ) );
    return table;
}

// GSC arrays are values: a function that appends must return the new array and
// the caller must assign it, or the row is lost to the copy.
push_perk( table, id, label, material, zones )
{
    row = spawnstruct();
    row.id = id;
    row.label = label;
    row.material = material;
    row.zones = zones;
    table[table.size] = row;
    return table;
}

// GSC has no array literal, so a row's zone list is built here. A missing
// argument is simply not added, which lets a one-zone row pass one name.
perk_zones( a, b, c, d, e, f )
{
    out = [];
    out = add_zone( out, a );
    out = add_zone( out, b );
    out = add_zone( out, c );
    out = add_zone( out, d );
    out = add_zone( out, e );
    out = add_zone( out, f );
    return out;
}

add_zone( out, name )
{
    if (isdefined( name ) && name.size) out[out.size] = name;
    return out;
}

// One drawn perk: its label always, its material only on a map that holds it.
// The HUD shows the label when the material is empty; an unknown id never
// reaches `setshader`.
perk_row( id, map )
{
    row = spawnstruct();
    row.id = id;
    entry = perk_entry( id );
    if (!isdefined( entry ))
    {
        row.label = perk_fallback( id );
        row.material = "";
        return row;
    }
    row.label = shorten( entry.label, perk_text_max() );
    row.material = "";
    if (entry.material.size && in_zones( entry.zones, map )) row.material = entry.material;
    return row;
}

perk_entry( id )
{
    base = perk_id( id );
    table = perk_table();
    for (i = 0; i < table.size; i++)
    {
        if (table[i].id == base) return table[i];
    }
    return undefined;
}

in_zones( zones, map )
{
    if (!isdefined( zones ) || !zones.size) return 0;
    if (!isdefined( map ) || !map.size) return 0;
    for (i = 0; i < zones.size; i++)
    {
        if (zones[i] == map) return 1;
    }
    return 0;
}

// The engine reports upgraded perks with a `_upgrade` suffix; the save keeps the
// id verbatim, so the table is keyed by the base id.
perk_id( id )
{
    if (!isdefined( id )) return "";
    if (id.size > 8 && getsubstr( id, id.size - 8, id.size ) == "_upgrade")
        return getsubstr( id, 0, id.size - 8 );
    return id;
}

// An id with no table row: its own name, without the `specialty_` prefix.
perk_fallback( id )
{
    text = spaces( toupper( perk_id( id ) ) );
    if (text.size > 10 && getsubstr( text, 0, 10 ) == "SPECIALTY ")
        text = getsubstr( text, 10, text.size );
    return shorten( text, perk_text_max() );
}

// The save's name: its zone from the stored identity ("TRANZIT", "TOWN"...),
// or the old asset display when the combination is unknown. The 24-character
// budget keeps the header readable before the round suffix is appended.
display_map( row )
{
    return shorten( scripts\zm\_savequit_labels::map_label( row.key, row.map ), 24 );
}

// Weapon ids are asset names such as `ak74u_zm`; the suffix is noise on a TV.
display_id( id )
{
    text = toupper( id );
    if (text.size > 3 && getsubstr( text, text.size - 3, text.size ) == "_ZM")
        text = getsubstr( text, 0, text.size - 3 );
    return shorten( spaces( text ), 16 );
}

spaces( text )
{
    out = "";
    for (i = 0; i < text.size; i++)
    {
        c = getsubstr( text, i, i + 1 );
        if (c == "_") out = out + " ";
        else out = out + c;
    }
    return out;
}

// Shorten to at most `limit` characters. The visible part ends on a word
// boundary whenever one exists, so a TV reader never sees "JUGGER-NOG ROUN...":
// the last space before the ellipsis wins. A single token longer than the limit
// has no boundary and is cut at the limit, which is the only truncation left.
shorten( text, limit )
{
    if (text.size <= limit) return text;
    keep = limit - 3;
    if (keep < 1) return getsubstr( text, 0, limit );
    cut = keep;
    while (cut > 0)
    {
        if (getsubstr( text, cut, cut + 1 ) == " ") break;
        cut = cut - 1;
    }
    if (cut > 0) return getsubstr( text, 0, cut ) + "...";
    return getsubstr( text, 0, keep ) + "...";
}
