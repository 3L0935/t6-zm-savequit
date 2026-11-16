// Origins (zm_tomb) elemental staffs: the live read of `tomb.world` staffs.e
// and its refusals. One classifier serves the capture AND the replay readback
// (_savequit_tomb_staffs_replay::readback), so what a save claims and what a
// resume checks cannot drift apart.
//
// Map of the state and of every refusal below: research/tomb-save-points.md
// (task t_e05f45cf). Design of the stages: research/tomb-staffs-s2.md §2.
// O/ = artifacts/map-compatibility/source/zm_tomb_patch/maps/mp/, OZ/ = O/zombies/.
//
// Read-only. Stock references go through getfunction elsewhere; this file
// reads fields, flags, clientfields and the player's weapons only.

// --- registry ---------------------------------------------------------------

elements() { return scripts\zm\_savequit_tomb_format::elements(); }

// Element name of a payload index (fire=0 .. water=3).
element_at(index)
{
    all = elements();
    return all[index];
}

// Puzzle flag prefix of a payload index (fire, air, electric, ice).
puzzle_at(index)
{
    all = scripts\zm\_savequit_tomb_format::puzzles();
    return all[index];
}

// Part name of a `parts` digit (0 upper, 1 middle, 2 lower).
part_name(slot)
{
    all = scripts\zm\_savequit_tomb_format::parts_slots();
    return all[slot];
}

// The piece stub of `piecename` in elemental_staff_<element> (stub fields
// craftablename/piecename/piecespawn, OZ/_zm_craftables.gsc:214-236, the
// spawn is published by piece_spawn_in and awaited by craftable_waittill_spawned,
// O/zm_tomb_craftables.gsc:743-747). Undefined when absent.
piece_stub(element, piecename)
{
    pieces = scripts\zm\_savequit_tomb::staff_pieces(element);
    for (i = 0; i < pieces.size; i++)
        if (isdefined(pieces[i].piecename) && pieces[i].piecename == piecename) return pieces[i];
    return undefined;
}

// The gem plinth entity of an element (crystal_plinth<enum>,
// O/zm_tomb_main_quest.gsc:557-565): v_start is its resting height.
plinth(index)
{
    return getent("crystal_plinth" + (index + 1), "targetname");
}

// The challenge box the church zone-capture thread rewards the fire upper
// part through (`str_location == "church_capture"`, main_quest:805-813).
church_box()
{
    if (!isdefined(level.a_uts_challenge_boxes)) return undefined;
    for (i = 0; i < level.a_uts_challenge_boxes.size; i++)
    {
        box = level.a_uts_challenge_boxes[i];
        if (isdefined(box.str_location) && box.str_location == "church_capture") return box;
    }
    return undefined;
}

// The persistent pedestal stub of a staff craftable (OZ/_zm_craftables.gsc
// :1123-1216 appends it to level.a_uts_craftables), undefined when absent.
pedestal_stub(element)
{
    if (!isdefined(level.a_uts_craftables)) return undefined;
    name = "elemental_staff_" + element;
    for (i = 0; i < level.a_uts_craftables.size; i++)
    {
        stub = level.a_uts_craftables[i];
        if (isdefined(stub.equipname) && stub.equipname == name) return stub;
    }
    return undefined;
}

// "" when everything the classifier reads exists, else the missing piece
// (`tomb-staffs-unreadable:<detail>`). Extends _savequit_tomb::staffs_error.
registry_error()
{
    detail = scripts\zm\_savequit_tomb::staffs_error();
    if (detail.size) return detail;
    all = elements();
    for (i = 0; i < all.size; i++)
    {
        s = scripts\zm\_savequit_tomb::staff_struct(all[i]);
        if (!isdefined(s.charger) || !isdefined(s.upgrade) || !isdefined(s.upgrade.charger)) return "charger:" + all[i];
        if (!isdefined(s.weapname) || !isdefined(s.upgrade.weapname)) return "weapname:" + all[i];
        e = plinth(i);
        if (!isdefined(e) || !isdefined(e.v_start)) return "plinth:" + all[i];
        names = part_names();
        for (j = 0; j < names.size; j++)
            if (!isdefined(piece_stub(all[i], names[j]))) return "piece:" + all[i] + "." + names[j];
        if (!isdefined(piece_stub(all[i], "gem"))) return "piece:" + all[i] + ".gem";
    }
    // The biplane thread stores the part's home on the stub at load
    // (main_quest:696-704); the reveal is read against it.
    if (!isdefined(piece_stub("fire", "middle_staff").origin)) return "biplane";
    return "";
}

// Part names in the `parts` digit order of the format (upper, middle, lower).
part_names() { return scripts\zm\_savequit_tomb_format::parts_slots(); }

// --- one element ------------------------------------------------------------

on(name)
{
    return isdefined(level.flag) && isdefined(level.flag[name]) && level.flag[name];
}

flag_of(value)
{
    if (!isdefined(value) || !value) return 0;
    return 1;
}

// 0 world, 1 revealed, 2 taken. Taken = in the shared inventory or consumed
// by the craft (craftable_set_piece_crafted clears in_shared_inventory and sets
// crafted, OZ:1286-1315).
part_state(element, slot)
{
    stub = piece_stub(element, part_name(slot));
    piece = stub.piecespawn;
    if (!isdefined(piece)) return 0;
    if (flag_of(piece.in_shared_inventory) || flag_of(piece.crafted)) return 2;
    if (part_revealed(element, slot, stub)) return 1;
    return 0;
}

// A part the world now shows where its spawn did not: the Panzer drop
// (main_quest:624-644, `canmove`), a dug water part (show_ice_staff_piece
// :872-886, `canmove`, removed from level.ice_staff_pieces first), the
// biplane drop back at its home (:747-749) and the church reward waiting in
// its box (:805-813). Only these four mechanisms move a staff part.
part_revealed(element, slot, stub)
{
    piece = stub.piecespawn;
    if (flag_of(piece.canmove)) return 1;
    if (element == "water" && isdefined(level.ice_staff_pieces) && isdefined(stub.zone_substr)
        && !isinarray(level.ice_staff_pieces, stub)) return 1;
    if (element == "fire" && slot == 1 && isdefined(piece.model) && isdefined(stub.origin)
        && piece.model.origin[2] > stub.origin[2] - 250) return 1;
    if (element == "fire" && slot == 0)
    {
        // The church reward is world state while the church generator is
        // held: the generator replay's set_player_controlled_zone notifies
        // zone_captured_by_player (O/zm_tomb_capture_zones.gsc:1362-1365,
        // :1425) and the one-shot thread fills the same box again
        // (main_quest:799-813). A reward left in the box of a church lost
        // since is not, the replay would not reopen it.
        box = church_box();
        if (isdefined(box) && isdefined(box.s_staff_piece) && !church_held()) return 1;
    }
    return 0;
}

church_held()
{
    zone = scripts\zm\_savequit_tomb::zone("generator_church");
    return isdefined(zone) && scripts\zm\_savequit_tomb::ent_on(zone, "player_controlled");
}

// The `parts` integer (base 3, upper=9, middle=3, lower=1).
parts_of(element)
{
    out = 0;
    for (slot = 0; slot < 3; slot++)
        out = scripts\zm\_savequit_tomb_format::part_put(out, slot, part_state(element, slot));
    return out;
}

// 0 world, 1 held (the player's current non-shared piece, OZ:696-700),
// 2 crafted.
gem_state(element, player)
{
    piece = piece_stub(element, "gem").piecespawn;
    if (!isdefined(piece)) return 0;
    if (flag_of(piece.crafted)) return 2;
    if (isdefined(player) && isdefined(player.current_craftable_piece) && player.current_craftable_piece == piece) return 1;
    return 0;
}

// A gem lying elsewhere than its plinth: dropped on a down (player_drop_piece,
// OZ:648-665). Its home is the stub origin the plinth thread stored
// (main_quest:554).
gem_dropped(element, player)
{
    stub = piece_stub(element, "gem");
    piece = stub.piecespawn;
    if (!isdefined(piece) || flag_of(piece.crafted) || gem_state(element, player) == 1) return 0;
    if (!isdefined(piece.model) || !isdefined(stub.origin)) return 0;
    dx = piece.model.origin[0] - stub.origin[0];
    dy = piece.model.origin[1] - stub.origin[1];
    return dx * dx + dy * dy > 4096;
}

// 1 once the plinth left its resting height: player_teleported raised it
// (main_quest:567-576), and it only ever goes up from there (:604-609).
teleported(index)
{
    e = plinth(index);
    return e.origin[2] > e.v_start[2] + 1;
}

// Quest milestone 0..3: puzzle 1, puzzle 2, upgrade unlocked
// (quest_<x>.gsc:14-17, quest_crypt.gsc:17-20).
milestone(index)
{
    element = element_at(index);
    prefix = puzzle_at(index);
    if (on("staff_" + element + "_zm_upgrade_unlocked")) return 3;
    if (on(prefix + "_puzzle_2_complete")) return 2;
    if (on(prefix + "_puzzle_1_complete")) return 1;
    return 0;
}

crafted(element)
{
    name = "elemental_staff_" + element;
    return isdefined(level.craftables_crafted) && isdefined(level.craftables_crafted[name]) && level.craftables_crafted[name];
}

holds(player, weapon)
{
    if (!isdefined(player)) return 0;
    return flag_of(player hasweapon(weapon));
}

// Stage 0..7 of design §2, or -1 when the element sits in a transition the
// replay cannot rebuild (the caller names it through `transition()`).
stage_of(index, player)
{
    element = element_at(index);
    if (!crafted(element)) return 0;
    s = scripts\zm\_savequit_tomb::staff_struct(element);
    if (holds(player, s.upgrade.weapname)) return 5;
    if (holds(player, s.weapname)) return 2;
    if (flag_of(s.charger.is_charged))
    {
        if (flag_of(s.charger.is_inserted))
        {
            if (isdefined(s.upgrade.owner)) return 6;
            return 4;
        }
        if (isdefined(s.e_owner)) return -1;
        return 7;
    }
    if (flag_of(s.charger.is_inserted))
    {
        if (num(s.charger.charges_received) >= 20) return -1;
        return 3;
    }
    if (isdefined(s.e_owner)) return -1;
    return 1;
}

// The label of a transitional element (stage_of == -1).
transition(index, player)
{
    element = element_at(index);
    s = scripts\zm\_savequit_tomb::staff_struct(element);
    // Souls counted, the 0.5-1.5 s tick of staff_charger_check not yet run
    // (main_quest:1118-1124).
    if (!flag_of(s.charger.is_charged) && flag_of(s.charger.is_inserted)) return "tomb-staff-charge-tick:" + element;
    // Dropped staff whose track_staff_weapon_respawn loop has not ended yet
    // (O/zm_tomb_craftables.gsc:1243-1330, 0.5 s period).
    return "tomb-staff-in-transit:" + element;
}

num(value)
{
    if (!isdefined(value)) return 0;
    return int(value);
}

// The e row of one element: [stage, q, parts, gem, tp, charges, bc, bs, uc,
// us(, rc, rs)]. Live ammo for a held staff, the stock bookkeeping otherwise
// (track_staff_weapon_respawn, craftables:1261-1285).
row_of(index, player)
{
    element = element_at(index);
    s = scripts\zm\_savequit_tomb::staff_struct(element);
    row = [];
    row[0] = stage_of(index, player);
    row[1] = milestone(index);
    row[2] = parts_of(element);
    row[3] = gem_state(element, player);
    row[4] = flag_of(teleported(index));
    row[5] = num(s.charger.charges_received);
    if (holds(player, s.weapname))
    {
        row[6] = player getweaponammoclip(s.weapname);
        row[7] = player getweaponammostock(s.weapname);
    }
    else
    {
        row[6] = num(s.prev_ammo_clip);
        row[7] = num(s.prev_ammo_stock);
    }
    if (holds(player, s.upgrade.weapname))
    {
        row[8] = player getweaponammoclip(s.upgrade.weapname);
        row[9] = player getweaponammostock(s.upgrade.weapname);
        // The revive staff rides with the held upgraded staff
        // (update_staff_accessories, zm_tomb_utility.gsc:1690-1719).
        if (holds(player, "staff_revive_zm"))
        {
            row[10] = player getweaponammoclip("staff_revive_zm");
            row[11] = player getweaponammostock("staff_revive_zm");
        }
    }
    else
    {
        row[8] = num(s.upgrade.prev_ammo_clip);
        row[9] = num(s.upgrade.prev_ammo_stock);
    }
    if (row.size == 10 && isdefined(s.upgrade.revive_ammo_clip) && isdefined(s.upgrade.revive_ammo_stock))
    {
        row[10] = int(s.upgrade.revive_ammo_clip);
        row[11] = int(s.upgrade.revive_ammo_stock);
    }
    return row;
}

// water num_misses in the stock array order lower, middle, upper
// (main_quest:842-864, :888-903); 0 for a taken part.
misses()
{
    out = [];
    order = [];
    order[0] = "lower_staff";
    order[1] = "middle_staff";
    order[2] = "upper_staff";
    for (i = 0; i < 3; i++)
    {
        stub = piece_stub("water", order[i]);
        out[i] = 0;
        if (isdefined(stub.piecespawn) && (flag_of(stub.piecespawn.in_shared_inventory) || flag_of(stub.piecespawn.crafted))) continue;
        out[i] = num(stub.num_misses);
    }
    return out;
}

// --- capture ----------------------------------------------------------------

// "" when the four staffs sit in states the replay rebuilds, else the first
// refusal label (research/tomb-save-points.md §3). Runs after
// _savequit_tomb::staffs_error, which guarantees the registry it walks.
refusal(player)
{
    detail = registry_error();
    if (detail.size) return "tomb-staffs-unreadable:" + detail;
    // The biplane drop flies for 5 s (`e_fx`, main_quest:733-746).
    if (isdefined(piece_stub("fire", "middle_staff").e_fx)) return "tomb-staff-piece-in-flight:fire";
    all = elements();
    held = 0;
    for (i = 0; i < all.size; i++)
    {
        element = all[i];
        if (crafting(element)) return "tomb-staff-crafting:" + element;
        stage = stage_of(i, player);
        if (stage < 0) return transition(i, player);
        // An upgraded staff that left the player before the 0.5 s tick of
        // its track_staff_weapon_respawn loop wrote the revive bookkeeping
        // (craftables:1270-1285): the replay's own pickup would write it.
        if ((stage == 6 || stage == 7) && !revive_book(element)) return "tomb-staff-in-transit:" + element;
        if (stage == 2 || stage == 5) held++;
        // Stable but not rebuilt: a part lying in the world away from its
        // spawn, a gem lying away from its plinth. The player picks it up.
        for (slot = 0; slot < 3; slot++)
            if (part_state(element, slot) == 1) return "tomb-staff-part-revealed:" + element;
        if (gem_dropped(element, player)) return "tomb-staff-gem-dropped:" + element;
        // An alternate fire mode reports its own weapon name (W/ dump,
        // staff_<e>_upgraded2_zm); hasweapon on it is unmeasured (E7).
        if (holds(player, "staff_" + element + "_upgraded2_zm")) return "tomb-staff-alt-mode:" + element;
    }
    if (held > 1) return "tomb-staff-held-twice";
    return "";
}

// A craft hold in progress on any piece of the element (craftable_set_piece_
// crafting, OZ:1317-1332).
crafting(element)
{
    pieces = scripts\zm\_savequit_tomb::staff_pieces(element);
    for (i = 0; i < pieces.size; i++)
        if (isdefined(pieces[i].piecespawn) && flag_of(pieces[i].piecespawn.crafting)) return 1;
    return 0;
}

// The revive staff ammo the upgraded staff's respawn loop stored
// (craftables:1281-1285).
revive_book(element)
{
    s = scripts\zm\_savequit_tomb::staff_struct(element);
    return isdefined(s.upgrade.revive_ammo_clip) && isdefined(s.upgrade.revive_ammo_stock);
}

// The staff half of the world object: e (4 rows), r ([]: a revealed part is
// refused) and i. Call only after refusal() returned "".
capture_staffs(player)
{
    out = [];
    for (i = 0; i < 4; i++) out[i] = row_of(i, player);
    return out;
}
