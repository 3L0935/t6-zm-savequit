// The shared `_zm_craftables` layer: replay and readback.
//
// Design: research/craftables-shared.md §3.3 (replay steps 1-9) and §4 (solo
// carry: rule R0, every craft first, one craftable at a time, then every
// hold). The plan (_savequit_craft::plan) has already refused everything it
// can before this runs; from here the replay is irreversible and a failed
// step or readback is named and terminal.
//
// Only stock channels mutate the craftables: `player_take_piece` (the pickup
// callback, clientfield, unspawn, shared inventory, stat), the open-table
// prompt through the stub pointer the stock holds, `player_craft` (crafted
// flags, oncrafted, transfer, ledger, `<name>_crafted`), then the completion
// tail of craftable_place_think (_zm_craftables.gsc:2033-2051) once, in the
// same execution slice, and the serve loop (:2173-2210) for a held item. No
// field of a piece, a stub or the ledger is written by hand.

// Step 1/8: stats and voice gated off for the replay, both restored exactly
// (undefined included). Gates: add_map_craftable_stat :2821 and
// _zm_stats.gsc:529-551 read level.zm_disable_recording_stats;
// create_and_play_dialog (_zm_audio.gsc:479-480) reads player.dontspeak.
guards_on(player)
{
    saved = spawnstruct();
    saved.stats = level.zm_disable_recording_stats;
    saved.speak = player.dontspeak;
    level.zm_disable_recording_stats = 1;
    player.dontspeak = 1;
    return saved;
}

guards_off(saved, player)
{
    level.zm_disable_recording_stats = saved.stats;
    player.dontspeak = saved.speak;
}

// Guarded pickup: the piece is on the floor (model and unitrigger), neither
// held nor crafted, so no piece is ever taken twice; afterwards it reads back
// in the shared inventory. Returns 1, or 0 with craft.error.
take(craft, piece, player)
{
    if (!isdefined(piece.model) || !isdefined(piece.unitrigger)
        || scripts\zm\_savequit_craft::on(piece.in_shared_inventory) || scripts\zm\_savequit_craft::on(piece.crafted))
        return failed(craft, "take " + piece.craftablename + "." + piece.piecename);
    player [[craft.take]](piece);
    if (!scripts\zm\_savequit_craft::on(piece.in_shared_inventory))
        return failed(craft, "held " + piece.craftablename + "." + piece.piecename);
    return 1;
}

failed(craft, detail)
{
    if (!isdefined(craft.error)) craft.error = detail;
    return 0;
}

// Take every piece of row i whose saved letter is `want`.
take_letters(craft, rows, i, want, player)
{
    mine = scripts\zm\_savequit_craft_format::letters(craft.data.pieces, rows, i);
    live = scripts\zm\_savequit_craft::piece_stubs(rows[i].name);
    for (j = 0; j < live.size; j++)
        if (getsubstr(mine, j, j + 1) == want && !take(craft, live[j].piecespawn, player)) return 0;
    return 1;
}

// Completion tail of craftable_place_think (:2033-2051), once, no wait:
// onfullycrafted through the stub pointer, then a persistent-0 stub leaves
// the registry. The acid kit machine reads m_upgrade_machine as soon as the
// `packasplat_crafted` waiters resume (prison-craftables.md T12).
complete(craft, stub)
{
    if (isdefined(stub.craftablestub.onfullycrafted))
    {
        result = stub [[stub.craftablestub.onfullycrafted]]();
        if (!result) return 1;
    }
    if (stub.persistent == 0)
    {
        stub [[craft.remove]]();
        maps\mp\zombies\_zm_unitrigger::unregister_unitrigger(stub);
    }
    return 1;
}

all_crafted(rows, i)
{
    live = scripts\zm\_savequit_craft::piece_stubs(rows[i].name);
    for (j = 0; j < live.size; j++)
        if (!isdefined(live[j].piecespawn) || !scripts\zm\_savequit_craft::on(live[j].piecespawn.crafted)) return 0;
    return 1;
}

// One open row with every piece crafted (R0): its pieces, then the saved
// open table's prompt through the stub pointer (the stock refresh, which
// sets `equipname`, :1791-1794), then player_craft on that table.
craft_open(craft, rows, i, player)
{
    r = rows[i];
    if (!take_letters(craft, rows, i, "C", player)) return 0;
    k = scripts\zm\_savequit_craft_format::open_index(rows, i);
    slot = scripts\zm\_savequit_craft_format::table_value(getsubstr(craft.data.tables, k, k + 1), craft.header.open_tables);
    table = craft.tables[slot];
    if (!isdefined(table) || !isdefined(table.equipname) || table.equipname != "open_table")
        return failed(craft, "table " + r.name);
    table [[table.custom_craftablestub_update_prompt]](player);
    if (table.n_open_craftable_choice != 0 || table.a_uts_open_craftables_available.size != 1 || table.equipname != r.name)
        return failed(craft, "prompt " + r.name);
    player [[craft.craft]](table.craftablespawn);
    if (!all_crafted(rows, i)) return failed(craft, "craft " + r.name);
    return complete(craft, table);
}

// One fixed row with any piece crafted: exactly its crafted pieces, then
// player_craft on its own stub, then the completion tail when complete.
craft_fixed(craft, rows, i, player)
{
    r = rows[i];
    if (!take_letters(craft, rows, i, "C", player)) return 0;
    stub = scripts\zm\_savequit_craft::stub_for(r.name);
    if (!isdefined(stub)) return failed(craft, "stub " + r.name);
    player [[craft.craft]](stub.craftablespawn);
    if (!all_crafted(rows, i)) return 1;
    return complete(craft, stub);
}

// Step G: the serve loop of a persistent-1 table (:2173-2210) for an item
// the save holds, minus its sethintstring (no trigger entity remotely). The
// stock reads only `self.stub` fields, so a proxy struct stands in.
grant(craft, plan, name, player)
{
    table = scripts\zm\_savequit_craft::stub_for(name);
    if (!isdefined(table) || !scripts\zm\_savequit_craft::on(table.crafted)) return failed(craft, "grant table " + name);
    proxy = spawnstruct();
    proxy.stub = table;
    // The core readback counts held equipment against the plan.
    plan.equipment[plan.equipment.size] = name;
    // A map hook that answers true has served the item its own way and the
    // stock loop stops there; the readback then checks the item is held.
    if (isdefined(level.zombie_craftable_persistent_weapon))
    {
        served = proxy [[level.zombie_craftable_persistent_weapon]](player);
        if (served) return 1;
    }
    if (isdefined(level.zombie_custom_equipment_setup))
    {
        served = proxy [[level.zombie_custom_equipment_setup]](player);
        if (served) return 1;
    }
    player maps\mp\zombies\_zm_equipment::equipment_buy(table.weaponname);
    player giveweapon(table.weaponname);
    player setweaponammoclip(table.weaponname, 1);
    c = scripts\zm\_savequit_craft::craftable(table.equipname);
    if (isdefined(c.onbuyweapon)) proxy [[c.onbuyweapon]](player);
    else if (table.weaponname != "keys_zm") player setactionslot(1, "weapon", table.weaponname);
    if (isdefined(c.str_taken)) table.hint_string = c.str_taken;
    else table.hint_string = "";
    return 1;
}

// The whole replay of plan.craft. Returns 1, or 0 with level.sq_error
// "<tag>: craft-readback:<detail>" (terminal: the replay is irreversible).
replay(plan, player)
{
    craft = plan.craft;
    header = craft.header;
    hooks = craft.hooks;
    rows = scripts\zm\_savequit_craft_rows::rows_for(header.map);
    rt = scripts\zm\_savequit_integration::install();
    rt.restore_irreversible = 1;
    // The fresh open tables in index order, read once: a persistent-0 table
    // leaves the registry during its own craft.
    craft.tables = scripts\zm\_savequit_craft::open_tables_fresh();
    saved = guards_on(player);
    ok = 1;
    // Step 2: early holds (Mob key), before the map's own doors.
    for (i = 0; ok && i < rows.size; i++)
        if (rows[i].early && rows[i].replay != "none") ok = take_letters(craft, rows, i, "H", player);
    // Step 3: the map's doors and reveals.
    if (ok && isdefined(hooks.before_crafts)) ok = [[hooks.before_crafts]](plan, player);
    // Step 4 (R0): every craft, one craftable at a time.
    for (i = 0; ok && i < rows.size; i++)
    {
        r = rows[i];
        if (r.replay == "none" || r.table == "none") continue;
        mine = scripts\zm\_savequit_craft_format::letters(craft.data.pieces, rows, i);
        crafted = scripts\zm\_savequit_craft_format::count(mine, "C");
        if (!crafted) continue;
        if (r.table == "open") ok = craft_open(craft, rows, i, player);
        else ok = craft_fixed(craft, rows, i, player);
    }
    // Step 5: every remaining hold.
    for (i = 0; ok && i < rows.size; i++)
        if (!rows[i].early && rows[i].replay != "none") ok = take_letters(craft, rows, i, "H", player);
    // Step 6: held crafted items.
    for (i = 0; ok && i < craft.grants.size; i++) ok = grant(craft, plan, craft.grants[i], player);
    // Step 7: the map's projections.
    if (ok && isdefined(hooks.after)) [[hooks.after]](plan, player);
    guards_off(saved, player);
    if (!ok)
    {
        detail = "step";
        if (isdefined(craft.error)) detail = craft.error;
        level.sq_error = header.tag + ": craft-readback:" + detail;
        return 0;
    }
    // Step 9.
    detail = readback(plan, player);
    if (detail.size)
    {
        level.sq_error = header.tag + ": craft-readback:" + detail;
        return 0;
    }
    return 1;
}

// Step 9: "" when the live craftables equal the save, else the first
// mismatch. A replay=none row reads back as the fresh world leaves it (not
// spawned: N), its projection is the map's.
readback(plan, player)
{
    craft = plan.craft;
    header = craft.header;
    rows = scripts\zm\_savequit_craft_rows::rows_for(header.map);
    live = scripts\zm\_savequit_craft::live_letters(rows);
    for (i = 0; i < rows.size; i++)
    {
        r = rows[i];
        want = scripts\zm\_savequit_craft_format::letters(craft.data.pieces, rows, i);
        have = scripts\zm\_savequit_craft_format::letters(live, rows, i);
        if (r.replay == "none")
        {
            if (scripts\zm\_savequit_craft_format::count(have, "N") != have.size) return "pieces " + r.name;
            continue;
        }
        if (have != want) return "pieces " + r.name;
        if (r.table == "none") continue;
        done = scripts\zm\_savequit_craft_format::count(want, "C") == want.size;
        if (scripts\zm\_savequit_craft::ledger(r.name) != done) return "ledger " + r.name;
        k = scripts\zm\_savequit_craft_format::open_index(rows, i);
        if (k < 0 || !done) continue;
        slot = scripts\zm\_savequit_craft_format::table_value(getsubstr(craft.data.tables, k, k + 1), header.open_tables);
        table = craft.tables[slot];
        if (r.persistent == 0 && r.locate.size)
        {
            ent = getent(r.locate, "targetname");
            if (!isdefined(ent) || scripts\zm\_savequit_craft::point_key(ent.origin) != scripts\zm\_savequit_craft::point_key(scripts\zm\_savequit_craft::point(table)))
                return "table " + r.name;
            if (isdefined(scripts\zm\_savequit_craft::stub_for(r.name))) return "table " + r.name;
            continue;
        }
        if (!isdefined(table.equipname) || table.equipname != r.name || table.persistent != r.persistent)
            return "table " + r.name;
    }
    for (i = 0; i < craft.grants.size; i++)
        if (!player hasweapon(craft.grants[i])) return "grant " + craft.grants[i];
    if (isdefined(craft.hooks.readback)) return [[craft.hooks.readback]](plan, player);
    return "";
}
