// T6 Save & Quit — HUD provider and deferred map-start choice.
// The round callback auto-resumes without waiting. After a successful restore,
// the entry loop offers a choice for the next launch; no seam is moved.
// Diagnostics go to the trace ring, never to a developer print.

#include scripts\zm\_savequit_diag;
#include scripts\zm\_savequit_players;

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

// The question must not hold the gate forever: after the timeout the panel
// closes, the intent stays "none" and the round starts untouched. 1 800 ticks
// at the HUD's 20 Hz is 90 s, long enough to cover the intro cutscene (whose
// gameplay input is ignored, research/input-probes.md) plus the reading time.
// A lab run may override it through level.sq_provider_timeout before arming.
provider_timeout_ticks()
{
    if (isdefined( level.sq_provider_timeout )) return int( level.sq_provider_timeout );
    return 1800;
}

// The in-world question follows an already completed restore. Its deadline is
// elapsed game time, independent of the legacy synchronous gate timeout.
startup_choice_timeout_ms() { return 10000; }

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
// Open: the map-start question while the gate is still open and no intent is
// set; otherwise the consultation list, which is the only other surface the
// in-world entry may reach.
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
    if (scripts\zm\_savequit_integration::intent_decidable() && rt.intent == "none")
    {
        row = save_row( map );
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
    row = save_row( rt.map );
    if (!isdefined( row )) return 0;
    scripts\zm\_savequit_integration::set_intent( "resume" );
    p = provider_state();
    p.startup_pending = 1;
    note( "provider: auto resume for " + rt.map );
    return 1;
}

// Legacy offline entry, never called from the synchronous round callback.
map_start_choice()
{
    rt = scripts\zm\_savequit_integration::install();
    p = provider_state();
    if (!rt.available || rt.disabled || rt.restore_failed) return 0;
    if (rt.intent != "none") return 0;
    if (!scripts\zm\_savequit_integration::intent_decidable()) return 0;
    player = sq_first_player();
    if (!isdefined( player )) return 0;
    row = save_row( rt.map );
    if (!isdefined( row )) return 0;
    if (provider_panel( 1 ) != 1) return 0;

    ticks = 0;
    limit = provider_timeout_ticks();
    while (p.open && ticks < limit)
    {
        wait 0.05;
        ticks = ticks + 1;
    }
    if (p.open)
    {
        // No decision arrived. This call holds the map start, so returning
        // without an intent used to leave the round driver waiting until the
        // engine gave up and dumped the player back to the lobby. Default to the
        // safe answer instead: resume the save that is on screen. A player who
        // wants something else presses it before the timeout; a port whose
        // button reads do not reach GSC still ends up in the game.
        provider_panel( 0 );
        scripts\zm\_savequit_integration::set_intent( "resume" );
        note( "provider: choice timed out, defaulted to resume" );
    }
    note( "provider: choice settled " + rt.intent );
    return 1;
}

// Called by the asynchronous entry loop after the synchronous restore returns.
// A pending question is consumed only once, including when another panel owns HUD.
startup_tick()
{
    rt = scripts\zm\_savequit_integration::install();
    p = provider_state();
    if (!isdefined( p.startup_pending ) || !p.startup_pending) return 0;
    if (!rt.entered) return 0;
    if (rt.restore_failed || rt.disabled)
    {
        p.startup_pending = 0;
        note( "provider: startup skipped restore" );
        return 0;
    }
    if (!rt.restored) return 0;
    player = sq_first_player();
    if (!isdefined( player ) || !isalive( player )) return 0;
    p.startup_pending = 0;
    if (p.open || scripts\zm\_savequit_hud::is_open( player ))
    {
        note( "provider: startup skipped open panel" );
        return 0;
    }
    row = save_row( rt.map );
    if (!isdefined( row )) return 0;
    p.next_launch_choice = 1;
    if (!provider_open_choice( player, row ))
    {
        p.next_launch_choice = 0;
        return 0;
    }
    p.startup_started = gettime();
    p.startup_session = scripts\zm\_savequit_hud::session( player );
    return 1;
}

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
    state = save_state( rt.map );
    rows = choice_rows( row );
    if (isdefined( p.next_launch_choice ) && p.next_launch_choice)
    {
        rows[1].label = "NEW GAME\n   REPLACE SAVE NEXT LAUNCH";
        rows[2].label = "NEW GAME WITHOUT SAVING\n   APPLY NEXT LAUNCH";
    }
    inv = inventory( state, rt.map );
    if (scripts\zm\_savequit_hud::open( player, "choice", rows,
            scripts\zm\_savequit_provider::choice_selected,
            scripts\zm\_savequit_provider::choice_dismissed ) != 1) return 0;
    scripts\zm\_savequit_hud::set_header( player, choice_header( row ) );
    scripts\zm\_savequit_hud::show_inventory( player, inv );
    p.open = 1;
    p.player = player;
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
    return display_map( row.map ) + " - ROUND " + row.round;
}

choice_rows( row )
{
    rows = [];
    r = spawnstruct();
    r.key = "resume";
    r.label = "RESUME\n   CONTINUE AT ROUND " + row.round;
    rows[rows.size] = r;
    r = spawnstruct();
    r.key = "new_replace";
    r.label = "NEW GAME\n   START AT ROUND 1 AND REPLACE THE SAVE";
    rows[rows.size] = r;
    r = spawnstruct();
    r.key = "new_nosave";
    r.label = "NEW GAME WITHOUT SAVING\n   PLAY WITHOUT WRITING ANY SAVE";
    rows[rows.size] = r;
    return rows;
}

// Short inventory: weapons with clip/reserve first, then equipment only while it
// fits, and the perk icons. The HUD caps the text block at three lines and the
// icon row at eight perks; nothing is truncated in the middle of a word.
inventory( state, map )
{
    inv = spawnstruct();
    inv.rows = [];
    inv.perks = [];
    if (!isdefined( state )) return inv;
    weapons = scripts\zm\_savequit_json::at( state, "weapons" );
    if (isdefined( weapons ) && weapons.kind == "array")
    {
        for (i = 0; i < weapons.items.size; i++)
        {
            w = weapons.items[i];
            if (!isdefined( w ) || w.kind == "null") continue;
            line = weapon_line( w );
            if (line.size) inv.rows[inv.rows.size] = line;
        }
    }
    equipment = scripts\zm\_savequit_json::at( state, "equipment" );
    if (isdefined( equipment ) && equipment.kind == "array" && inv.rows.size < 3)
    {
        line = equipment_line( equipment );
        if (line.size) inv.rows[inv.rows.size] = line;
    }
    perks = scripts\zm\_savequit_json::at( state, "perks" );
    if (isdefined( perks ) && perks.kind == "array")
    {
        for (i = 0; i < perks.items.size; i++)
        {
            node = perks.items[i];
            if (!isdefined( node ) || node.kind != "string" || !node.value.size) continue;
            inv.perks[inv.perks.size] = perk_row( node.value, map );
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
    line = display_id( id ) + "  " + clip + "/" + reserve;
    if (upgrade > 0) line = line + "  UP";
    return line;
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
    return line;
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
// A perk label is drawn either nowhere (material icon) or in the text fallback
// grid: four columns 150 units apart at fontscale 0.9. 14 characters is the
// widest label that column budget allows; `shorten()` cuts on a word boundary
// so the visible part is never half a word. Declared in research/hud-provider.md
// ("Text fallback block").
perk_text_max() { return 14; }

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

// Map keys are asset names; a leading "zm_" adds nothing on screen.
display_map( id )
{
    text = toupper( id );
    if (text.size > 3 && getsubstr( text, 0, 3 ) == "ZM_") text = getsubstr( text, 3, text.size );
    return shorten( spaces( text ), 24 );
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
