// Origins (zm_tomb) elemental staffs, replay part 1: the plan-time checks and
// the build phase (parts, gems, craft), run before the generators.
//
// Map and refusals: research/tomb-save-points.md (task t_e05f45cf). Design:
// research/tomb-staffs-s2.md §3 (the one-shot threads), §5 (craft), §9 (order).
// Part 2 (milestones, charger, upgraded staff, ammo) is
// _savequit_tomb_staffs_charger. Both read back through the one classifier of
// _savequit_tomb_staffs (a replayed element is captured identically).
//
// Every mutation is a stock channel, resolved by getfunction (never a qualified
// `maps\mp\zm_tomb_*` or `_zm_craftables` reference, see _savequit_tomb.gsc):
//   - a part or gem is taken with `player_take_piece` (OZ/_zm_craftables.gsc
//     :667-703), after the one-shot thread that owns it was woken or defused:
//       fire lower  `level notify("mechz_killed", origin)` (main_quest:624-644),
//       fire upper  the church box is renamed while `zone_captured_by_player`
//                   reaches its thread, so it finds no box (:782-816),
//       fire middle a ghosted tag_origin sentinel stands in for the deleted
//                   model the biplane thread shows later (:747-749),
//       water       `arrayremovevalue(level.ice_staff_pieces, stub)`, the stock
//                   statement of show_ice_staff_piece (:874), once the dig
//                   index is assigned (:899-902);
//   - a gem is taken after `level notify("player_teleported", player, n)`, the
//     event its plinth thread waits for (main_quest:567-573, dev path
//     craftables:150);
//   - the craft is `player_craft` then one `onfullycrafted` on the pedestal
//     stub (OZ:1461-1541, the statement complete_craftable uses :1596-1597,
//     without its unregister).
#include scripts\zm\_savequit_players;

craftables_fn(name) { return getfunction("maps/mp/zombies/_zm_craftables", name); }
zonemgr_fn(name) { return getfunction("maps/mp/zombies/_zm_zonemgr", name); }

staffs() { return scripts\zm\_savequit_tomb_staffs::elements(); }

who(player)
{
    if (isdefined(player)) return player;
    return sq_solo_player();
}

on(name)
{
    return isdefined(level.flag) && isdefined(level.flag[name]) && level.flag[name];
}

digit(row, slot) { return scripts\zm\_savequit_tomb_format::part_digit(row[2], slot); }

// --- plan time (read-only) ---------------------------------------------------

// The staff weapon ids a row puts in the player's hands: [] when none.
held_ids(element, row)
{
    out = [];
    if (row[0] == 2) out[0] = "staff_" + element + "_zm";
    if (row[0] == 5)
    {
        out[0] = "staff_" + element + "_upgraded_zm";
        out[1] = "staff_revive_zm";
    }
    return out;
}

// "" when the saved staffs can be replayed on this map by this lane, else the
// refusal label. Read-only: it runs inside plan_world, before any mutation.
plan_error(world, plan)
{
    all = staffs();
    for (i = 0; i < all.size; i++)
        for (slot = 0; slot < 3; slot++)
            if (digit(world.e[i], slot) == 1) return "tomb-staff-part-revealed:" + all[i];
    if (world.r.size) return "tomb-staff-part-revealed:" + all[world.r[0][0]];
    miss = loadout_error(world, plan);
    if (miss.size) return miss;
    if (!progress(world)) return "";
    detail = scripts\zm\_savequit_tomb_staffs::registry_error();
    if (detail.size) return "tomb-staffs-not-ready:" + detail;
    names = needed_functions(world);
    for (i = 0; i < names.size; i++)
        if (!isdefined(getfunction(names[i][0], names[i][1]))) return "tomb-staffs-not-ready:" + names[i][1];
    for (i = 0; i < all.size; i++)
    {
        if (world.e[i][0] >= 1 && !isdefined(scripts\zm\_savequit_tomb_staffs::pedestal_stub(all[i])))
            return "tomb-staffs-not-ready:pedestal:" + all[i];
    }
    if (digit(world.e[0], 0) == 2 && !isdefined(scripts\zm\_savequit_tomb_staffs::church_box()))
        return "tomb-staffs-not-ready:church_capture";
    if (water_taken(world) && !ice_ready()) return "tomb-staffs-not-ready:ice_staff_pieces";
    return "";
}

// 1 when the save carries any staff progress at all.
progress(world)
{
    for (i = 0; i < world.e.size; i++)
    {
        row = world.e[i];
        if (row[0] || row[1] || row[2] || row[3] || row[4]) return 1;
    }
    return 0;
}

water_taken(world)
{
    for (slot = 0; slot < 3; slot++)
        if (digit(world.e[3], slot) == 2) return 1;
    return 0;
}

// The dig index is assigned once start_zombie_round_logic ran
// (main_quest:888-903); removing a part before would shift it.
ice_ready()
{
    return isdefined(level.ice_staff_pieces) && level.ice_staff_pieces.size == 3
        && isdefined(level.ice_staff_pieces[2].zone_substr);
}

// [path, name] of every stock function the replay of this save calls.
needed_functions(world)
{
    out = [];
    out[out.size] = fn_row("maps/mp/zombies/_zm_craftables", "player_take_piece");
    crafted = 0;
    held = 0;
    for (i = 0; i < world.e.size; i++)
    {
        if (world.e[i][0] >= 1) crafted = 1;
        if (world.e[i][0] >= 2) held = 1;
    }
    if (crafted) out[out.size] = fn_row("maps/mp/zombies/_zm_craftables", "player_craft");
    if (held)
    {
        out[out.size] = fn_row("maps/mp/zm_tomb_craftables", "set_player_staff");
        out[out.size] = fn_row("maps/mp/zm_tomb_craftables", "track_crafted_staff_trigger");
        out[out.size] = fn_row("maps/mp/zm_tomb_craftables", "track_staff_weapon_respawn");
    }
    if (digit(world.e[0], 0) == 2) out[out.size] = fn_row("maps/mp/zombies/_zm_zonemgr", "get_zone_from_position");
    return out;
}

fn_row(path, name)
{
    out = [];
    out[0] = path;
    out[1] = name;
    return out;
}

// The saved weapon slots against the saved staffs: a held staff (stage 2 or
// 5) must be the one staff of the loadout, with the same ammo; no other
// staff id may appear (the core would hand it back raw, design §6 of
// tomb-staffs-s2.md). Mismatch = a save this lane did not write.
loadout_error(world, plan)
{
    want = [];
    all = staffs();
    held = undefined;
    for (i = 0; i < all.size; i++)
    {
        ids = held_ids(all[i], world.e[i]);
        if (ids.size) held = i;
        for (j = 0; j < ids.size; j++) want[want.size] = ids[j];
    }
    for (i = 0; i < plan.weapons.size; i++)
    {
        weapon = plan.weapons[i];
        if (!isdefined(weapon)) continue;
        if (!scripts\zm\_savequit_tomb::staff_element(weapon.id).size) continue;
        if (!scripts\zm\_savequit_ids::string_in(want, weapon.id))
            return "tomb-staff-loadout-mismatch:" + weapon.id;
        if (weapon.id == "staff_revive_zm") continue;
        row = world.e[held];
        clip = row[6];
        stock = row[7];
        if (row[0] == 5)
        {
            clip = row[8];
            stock = row[9];
        }
        if (weapon.clip != clip || weapon.reserve != stock) return "tomb-staff-loadout-mismatch:" + weapon.id;
    }
    if (isdefined(held) && !in_plan(plan, want[0])) return "tomb-staff-loadout-mismatch:" + want[0];
    // A staff melee rides with the upgraded staff in hand
    // (update_staff_accessories, zm_tomb_utility.gsc:1655-1680).
    element = scripts\zm\_savequit_tomb::staff_element(plan.melee);
    if (element.size && (!isdefined(held) || all[held] != element || world.e[held][0] != 5))
        return "tomb-staff-loadout-mismatch:" + plan.melee;
    return "";
}

in_plan(plan, id)
{
    for (i = 0; i < plan.weapons.size; i++)
        if (isdefined(plan.weapons[i]) && plan.weapons[i].id == id) return 1;
    return 0;
}

// The core replays the plan's weapons raw (giveweapon + switch,
// _savequit_restore::restore_weapons): a staff given that way has no owner,
// no accessories and, upgraded, is taken back by watch_staff_usage on the
// first weapon_change (zm_tomb_utility.gsc:611-664). The staff slots leave the
// core plan here and come back after the stock pickup, so the core's final
// readback checks them too (unstrip).
strip(plan)
{
    kept = [];
    first = undefined;
    for (i = 0; i < plan.weapons.size; i++)
    {
        weapon = plan.weapons[i];
        if (!isdefined(weapon)) continue;
        if (!isdefined(first)) first = weapon.id;
        if (!scripts\zm\_savequit_tomb::staff_element(weapon.id).size) continue;
        kept[kept.size] = i;
    }
    plan.tomb_first_weapon = first;
    plan.tomb_staff_slots = kept;
    plan.tomb_staff_weapons = [];
    for (i = 0; i < kept.size; i++)
    {
        plan.tomb_staff_weapons[i] = plan.weapons[kept[i]];
        plan.weapons[kept[i]] = undefined;
    }
    rt = scripts\zm\_savequit_integration::install();
    rt.tomb_first_weapon = first;
    // The staff melee is derived, not owned: update_staff_accessories hands
    // it out and takes it back with the upgraded staff in the player's hands
    // (zm_tomb_utility.gsc:1655-1680, track_staff_weapon_respawn
    // craftables:1290-1300). The core grants the map's initial melee and
    // checks no melee; the stock pickup sets it again.
    if (scripts\zm\_savequit_tomb::staff_element(plan.melee).size) plan.melee = "";
}

unstrip(plan)
{
    if (!isdefined(plan.tomb_staff_slots)) return;
    for (i = 0; i < plan.tomb_staff_slots.size; i++)
        plan.weapons[plan.tomb_staff_slots[i]] = plan.tomb_staff_weapons[i];
}

// Named residuals of a staff save (report.unsupported; never a refusal).
residuals(world)
{
    out = [];
    taken = 0;
    for (i = 0; i < world.e.size; i++)
    {
        row = world.e[i];
        for (slot = 0; slot < 3; slot++)
            if (digit(row, slot) == 2) taken = 1;
        if (row[3] >= 1) taken = 1;
        // The look-at loop of the plinth cannot be forced (main_quest:581-592).
        if (row[4] == 1 && row[3] == 0) out = add(out, "tomb-gem-lookat");
        // q=2: the orb waits for a base-staff hit again (quest_crypt:152-158);
        // q=3: the orb chain restarts, its last gem is not shown (:186-198).
        if (row[1] == 2) out = add(out, "tomb-crypt-orb-reshoot");
        if (row[1] == 3) out = add(out, "tomb-crypt-orb-visual");
        // A soul in flight to a refilling staff is a 1.5 s local (:1104-1109).
        if (row[0] == 6) out = add(out, "tomb-refill-soul-lost");
    }
    // The biplane flies again at the next round change (main_quest:707-728).
    if (digit(world.e[0], 1) == 2) out = add(out, "tomb-biplane-reflight");
    // Progress inside a chamber or world puzzle is thread-local
    // (quest_fire.gsc:57-70, quest_ice, quest_air, quest_elec).
    if (world.g[0] == 1)
        for (i = 0; i < world.e.size; i++)
            if (world.e[i][1] < 2) out = add(out, "tomb-puzzle-partial-reset");
    // player_take_piece / player_craft add to the persistent stats
    // (OZ:2627-2700).
    if (taken) out = add(out, "tomb-stat-reincrement");
    return out;
}

add(list, key)
{
    if (!scripts\zm\_savequit_ids::string_in(list, key)) list[list.size] = key;
    return list;
}

// "" when the live map carries no staff progress (the replay's freshness,
// design §4.1 of tomb-generators-staffs.md), else what is not fresh.
fresh_error()
{
    all = staffs();
    for (i = 0; i < all.size; i++)
    {
        element = all[i];
        if (scripts\zm\_savequit_tomb_staffs::crafted(element)) return "staff:" + element;
        pieces = scripts\zm\_savequit_tomb::staff_pieces(element);
        for (j = 0; j < pieces.size; j++)
        {
            piece = pieces[j].piecespawn;
            if (!isdefined(piece)) return "staff-spawn:" + element;
            if (isdefined(piece.in_shared_inventory) && piece.in_shared_inventory) return "staff:" + element;
        }
    }
    return "";
}

// --- build phase (irreversible, before the generators) -------------------------

// Parts, gems and crafts in the order of design §9 step 3 and step 6: every
// taken part, then per crafted element teleport + gem + craft, then the gem a
// stage-0 element holds (taking a non-shared piece drops the current one,
// OZ:672-678), then the plinths a teleport raised without a gem taken.
// Returns 1, or 0 with level.sq_error "origins: tomb-staff-readback:...".
build(world, player)
{
    player = who(player);
    misses(world);
    if (!progress(world)) return 1;
    take = craftables_fn("player_take_piece");
    all = staffs();
    for (i = 0; i < all.size; i++)
        for (slot = 0; slot < 3; slot++)
            if (digit(world.e[i], slot) == 2 && !take_part(all[i], slot, player, take)) return 0;
    for (i = 0; i < all.size; i++)
        if (world.e[i][0] >= 1 && !craft(i, player, take)) return 0;
    for (i = 0; i < all.size; i++)
        if (world.e[i][4] == 1 && !teleport(i, player)) return 0;
    for (i = 0; i < all.size; i++)
        if (world.e[i][0] == 0 && world.e[i][3] == 1 && !take_gem(i, player, take)) return 0;
    return 1;
}

fail(element, what)
{
    level.sq_error = "origins: tomb-staff-readback:" + element + ":" + what;
    return 0;
}

piece_taken(piece)
{
    return isdefined(piece) && ((isdefined(piece.in_shared_inventory) && piece.in_shared_inventory)
        || (isdefined(piece.crafted) && piece.crafted));
}

take_part(element, slot, player, take)
{
    stub = scripts\zm\_savequit_tomb_staffs::piece_stub(element, scripts\zm\_savequit_tomb_staffs::part_name(slot));
    piece = stub.piecespawn;
    if (piece_taken(piece)) return 1;
    if (element == "fire" && slot == 2 && !wake_mechz(piece)) return fail(element, "mechz");
    if (element == "fire" && slot == 0 && !defuse_church(piece)) return fail(element, "church");
    if (element == "water") arrayremovevalue(level.ice_staff_pieces, stub);
    player [[take]](piece);
    if (element == "fire" && slot == 1) sentinel(stub, piece);
    if (!piece_taken(piece)) return fail(element, "part " + slot);
    return 1;
}

// The Panzer thread waits for one kill, then makes the piece dynamic and moves
// its model (main_quest:629-636); taking the piece first would leave it to
// dereference a deleted model on the next real kill.
wake_mechz(piece)
{
    if (!isdefined(piece.model)) return 0;
    level notify("mechz_killed", piece.model.origin);
    for (attempt = 0; attempt < 20; attempt++)
    {
        if (isdefined(piece.canmove) && piece.canmove) break;
        wait 0.05;
    }
    if (!isdefined(piece.canmove) || !piece.canmove) return 0;
    // moveto 0.05 then the show (:635-637); a take during the move is safe.
    wait 0.2;
    return 1;
}

// The church thread opens the box named `church_capture` once its zone is
// captured and rewards the part through player_take_piece again (:799-814,
// :836). Renamed while the event reaches it, it finds no box and returns.
// The rename is held for a bounded 0.25 s (several frames).
defuse_church(piece)
{
    box = scripts\zm\_savequit_tomb_staffs::church_box();
    if (!isdefined(box) || !isdefined(piece.model)) return 0;
    zone_of = zonemgr_fn("get_zone_from_position");
    zone = [[zone_of]](piece.model.origin, 1);
    if (!isdefined(zone)) return 0;
    box.str_location = "church_capture_sq";
    level notify("zone_captured_by_player", zone);
    wait 0.25;
    box.str_location = "church_capture";
    return 1;
}

// A ghosted tag_origin model where the biplane thread will `show` and `movez`
// the piece model it stored at load (:747-749); player_take_piece deleted the
// real one (piece_unspawn, OZ:981-995).
sentinel(stub, piece)
{
    if (isdefined(piece.model)) return;
    model = spawn("script_model", stub.origin);
    model setmodel("tag_origin");
    model ghost();
    piece.model = model;
}

teleport(index, player)
{
    if (scripts\zm\_savequit_tomb_staffs::teleported(index)) return 1;
    level notify("player_teleported", player, index + 1);
    for (attempt = 0; attempt < 20; attempt++)
    {
        if (scripts\zm\_savequit_tomb_staffs::teleported(index)) return 1;
        wait 0.05;
    }
    return fail(scripts\zm\_savequit_tomb_staffs::element_at(index), "teleport");
}

take_gem(index, player, take)
{
    element = scripts\zm\_savequit_tomb_staffs::element_at(index);
    if (!teleport(index, player)) return 0;
    piece = scripts\zm\_savequit_tomb_staffs::piece_stub(element, "gem").piecespawn;
    if (isdefined(player.current_craftable_piece) && player.current_craftable_piece == piece) return 1;
    player [[take]](piece);
    wait 0.05;
    if (!isdefined(player.current_craftable_piece) || player.current_craftable_piece != piece) return fail(element, "gem");
    return 1;
}

// Gem in hand, the three parts in the shared inventory: the stock craft body,
// then the completion callback once (its `inused` guard keeps the craft count,
// craftables:785-793).
craft(index, player, take)
{
    element = scripts\zm\_savequit_tomb_staffs::element_at(index);
    if (scripts\zm\_savequit_tomb_staffs::crafted(element)) return 1;
    if (!take_gem(index, player, take)) return 0;
    stub = scripts\zm\_savequit_tomb_staffs::pedestal_stub(element);
    player_craft = craftables_fn("player_craft");
    player [[player_craft]](stub.craftablespawn);
    if (!scripts\zm\_savequit_tomb_staffs::crafted(element)) return fail(element, "craft");
    if (isdefined(stub.craftablestub) && isdefined(stub.craftablestub.onfullycrafted))
        stub [[stub.craftablestub.onfullycrafted]]();
    wait 0.05;
    return 1;
}

// The dig odds of every untaken water part (main_quest:849-864). A miss count
// only grows from its stock start (0, and 2 for the village part, :902), so
// `0` in a payload is that start: written by this lane for lower/middle, and
// the default an older v2 capture wrote without reading. Only a positive count
// is written and read back; the stock start stands otherwise.
misses(world)
{
    order = [];
    order[0] = "lower_staff";
    order[1] = "middle_staff";
    order[2] = "upper_staff";
    for (i = 0; i < 3; i++)
    {
        stub = scripts\zm\_savequit_tomb_staffs::piece_stub("water", order[i]);
        if (piece_taken(stub.piecespawn)) continue;
        if (world.i[i] > 0) stub.num_misses = world.i[i];
    }
}

// --- readback ----------------------------------------------------------------

// "" when every element reads back its saved row (slots 0..9, and the revive
// pair when the save carried it) and the water misses, else the first
// "<element>:<slot>" that does not.
readback(world, player)
{
    player = who(player);
    names = slot_names();
    all = staffs();
    for (i = 0; i < all.size; i++)
    {
        want = world.e[i];
        live = scripts\zm\_savequit_tomb_staffs::row_of(i, player);
        // An uncrafted staff was never held: its ammo slots are the stock
        // initialisation (main_quest:126-138), not a reading; v1 and the
        // first v2 captures wrote them as 0 (default_e).
        count = want.size;
        if (want[0] == 0) count = 6;
        for (j = 0; j < count; j++)
        {
            if (j >= live.size) return all[i] + ":" + names[j];
            if (live[j] != want[j]) return all[i] + ":" + names[j];
        }
    }
    live = scripts\zm\_savequit_tomb_staffs::misses();
    for (i = 0; i < 3; i++)
        if (world.i[i] > 0 && live[i] != world.i[i]) return "water:misses";
    return "";
}

slot_names()
{
    out = [];
    out[0] = "stage";
    out[1] = "q";
    out[2] = "parts";
    out[3] = "gem";
    out[4] = "tp";
    out[5] = "charges";
    out[6] = "base_clip";
    out[7] = "base_stock";
    out[8] = "upgraded_clip";
    out[9] = "upgraded_stock";
    out[10] = "revive_clip";
    out[11] = "revive_stock";
    return out;
}
