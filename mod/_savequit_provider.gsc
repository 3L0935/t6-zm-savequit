// T6 Save & Quit — HUD provider for the map-start intent question.
//
// The panel library (_savequit_panel/_savequit_hud/_savequit_input) draws and
// polls; this module is the piece that was missing between it and the
// integration seams: it registers a provider with the registry, decides which
// surface is shown, builds the rows from the committed save for the current
// map, and holds the round gate until the player decides or the timeout closes
// the question.
//
// Contract (research/integration-seams.md §2.6):
//   provider_panel( open ) -> 1 when the HUD really opened or closed, 0 otherwise
//   map_start_choice()     -> 1 when the question was shown (decided or timed out)
//
// The map-start hold is the only place this module waits. `_savequit_main.gsc`
// chains it from `level.initial_round_wait_func`, before `map_start()` marks the
// gate as passed, so `set_intent()` from the selection is still accepted and a
// restore can never half-apply into a running round.
//
// No PrintLine / println / iprintln: diagnostics stay in level.sq_error and in
// the trace ring. All displayed text is English, layers come from the HUD.

#include scripts\zm\_savequit_diag;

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
        rt.provider.surface = "";
        rt.provider.player = undefined;
        rt.provider.waiting = 0;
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

provider_first_player()
{
    players = get_players();
    if (!isdefined( players ) || !players.size) return undefined;
    return players[0];
}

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
        p.surface = "";
        p.player = undefined;
        if (isdefined( player )) scripts\zm\_savequit_hud::close( player );
        note( "provider: closed" );
        return 1;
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
    player = provider_first_player();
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

// Map start, after the map's own wait callback and before integration::map_start
// passes the gate. Opens the question only when a committed save exists for this
// map and no launch intent already answered it, then waits for the HUD thread to
// close the panel (selection, back, death or timeout). Returns 1 when the
// question was shown, 0 when there was nothing to ask.
map_start_choice()
{
    rt = scripts\zm\_savequit_integration::install();
    p = provider_state();
    if (!rt.available || rt.disabled || rt.restore_failed) return 0;
    if (rt.intent != "none") return 0;
    if (!scripts\zm\_savequit_integration::intent_decidable()) return 0;
    player = provider_first_player();
    if (!isdefined( player )) return 0;
    row = save_row( rt.map );
    if (!isdefined( row )) return 0;
    if (provider_panel( 1 ) != 1) return 0;

    p.waiting = 1;
    ticks = 0;
    limit = provider_timeout_ticks();
    while (p.open && ticks < limit)
    {
        wait 0.05;
        ticks = ticks + 1;
    }
    p.waiting = 0;
    if (p.open)
    {
        // No decision arrived: close cleanly, keep intent "none", write nothing.
        note( "provider: choice timed out" );
        provider_panel( 0 );
    }
    note( "provider: choice settled " + rt.intent );
    return 1;
}

// End of map. The HUD thread dies with the level, so release what can still be
// released and forget the session; the intent is untouched.
provider_shutdown()
{
    p = provider_state();
    if (p.open) provider_panel( 0 );
    p.open = 0;
    p.surface = "";
    p.player = undefined;
    p.waiting = 0;
    return 1;
}

// --- surfaces -------------------------------------------------------------

provider_open_choice( player, row )
{
    rt = scripts\zm\_savequit_integration::install();
    p = provider_state();
    state = save_state( rt.map );
    rows = choice_rows( row );
    inv = inventory( state );
    if (scripts\zm\_savequit_hud::open( player, "choice", rows,
            scripts\zm\_savequit_provider::choice_selected,
            scripts\zm\_savequit_provider::choice_dismissed ) != 1) return 0;
    scripts\zm\_savequit_hud::set_header( player, choice_header( row ) );
    scripts\zm\_savequit_hud::show_inventory( player, inv );
    p.open = 1;
    p.surface = "choice";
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
    p.surface = "list";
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
    p.surface = "";
    p.player = undefined;
    note( "provider: intent " + key );
    return scripts\zm\_savequit_integration::set_intent( key );
}

// Back, death or a replacing panel: the intent stays exactly as it was.
choice_dismissed( player )
{
    p = provider_state();
    p.open = 0;
    p.surface = "";
    p.player = undefined;
    note( "provider: dismissed" );
    return 1;
}

list_selected( player, map, generation )
{
    note( "provider: listed " + map );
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
    r.label = "NEW GAME\n   START AT ROUND 1, REPLACE THE SAVE AFTER ROUND 1";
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
inventory( state )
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
            inv.perks[inv.perks.size] = perk_row( node.value );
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

perk_row( id )
{
    row = spawnstruct();
    row.id = id;
    row.label = perk_label( id );
    row.material = perk_material( id );
    return row;
}

// Perk ids are the `specialty_*` names the save already stores. The stock HUD
// draws their images with the machine shaders precached in _zm_perks.gsc
// (`specialty_juggernaut_zombies` for `specialty_armorvest`, &c.). Only the
// materials listed there are used; anything else keeps a text label instead of
// risking the white placeholder of an unresolved shader.
perk_material( id )
{
    base = perk_base( id );
    if (base == "specialty_armorvest") return "specialty_juggernaut_zombies";
    if (base == "specialty_quickrevive") return "specialty_quickrevive_zombies";
    if (base == "specialty_fastreload") return "specialty_fastreload_zombies";
    if (base == "specialty_rof") return "specialty_doubletap_zombies";
    if (base == "specialty_longersprint") return "specialty_marathon_zombies";
    if (base == "specialty_deadshot") return "specialty_ads_zombies";
    if (base == "specialty_additionalprimaryweapon") return "specialty_additionalprimaryweapon_zombies";
    if (base == "specialty_scavenger") return "specialty_tombstone_zombies";
    if (base == "specialty_grenadepulldeath") return "specialty_electric_cherry_zombie";
    if (base == "specialty_zomblood") return "specialty_zomblood_zombies";
    return "";
}

perk_label( id )
{
    base = perk_base( id );
    if (base == "specialty_armorvest") return "JUGGERNOG";
    if (base == "specialty_quickrevive") return "QUICK REVIVE";
    if (base == "specialty_fastreload") return "SPEED COLA";
    if (base == "specialty_rof") return "DOUBLE TAP";
    if (base == "specialty_longersprint") return "STAMIN-UP";
    if (base == "specialty_deadshot") return "DEADSHOT";
    if (base == "specialty_additionalprimaryweapon") return "MULE KICK";
    if (base == "specialty_scavenger") return "TOMBSTONE";
    if (base == "specialty_finalstand") return "WHO'S WHO";
    if (base == "specialty_flakjacket") return "PHD FLOPPER";
    if (base == "specialty_grenadepulldeath") return "ELECTRIC CHERRY";
    if (base == "specialty_zomblood") return "VULTURE AID";
    fallback = display_id( base );
    if (fallback.size > 10 && getsubstr( fallback, 0, 10 ) == "SPECIALTY ")
        fallback = getsubstr( fallback, 10, fallback.size );
    return fallback;
}

perk_base( id )
{
    if (!isdefined( id )) return "";
    if (id.size > 8 && getsubstr( id, id.size - 8, id.size ) == "_upgrade")
        return getsubstr( id, 0, id.size - 8 );
    return id;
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

shorten( text, limit )
{
    if (text.size <= limit) return text;
    return getsubstr( text, 0, limit - 3 ) + "...";
}
