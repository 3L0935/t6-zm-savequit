// The shared `_zm_craftables` layer: live readers, capture and plan.
//
// Design: research/craftables-shared.md §3 (one interpreter, the rows of
// _savequit_craft_rows), §4 (solo carry), §6 (refusals). The replay half is
// _savequit_craft_replay. A map adapter calls in with its header row and a
// `hooks` struct of function pointers (all optional):
//   ext_capture()            the header's extension integer;
//   ext_check(data, rows)    "" or a full refusal label (map capture checks);
//   ext_shape(data, rows, h) "" or a bad-shape rule (map implications;
//                            h is this hooks struct, for map facts the plan
//                            set on it, e.g. the Mob saved iteration);
//   fresh()                  "" or what of the map's own world is not fresh;
//   ready()                  1 when the map's own readiness holds;
//   resolve(plan)            "" or the name of a map stock function that does
//                            not resolve (stored on the plan when it does);
//   plan(plan, data)         names the map's omissions;
//   before_crafts(plan, player), after(plan, player), readback(plan, player).
//
// Everything here is read-only. Stock functions are resolved with getfunction
// only once the map key matches a header row: `_zm_craftables` is outside the
// common zone, and a qualified reference rejects the whole fused file on every
// other map (research/RECON.md 2026-11-06, as _savequit_buildables_replay).
//
// Labels (craftables-shared.md §6.1) go to level.sq_error as
// "<tag>: refuse:craft-<rule>[:<detail>]".

// --- live readers ------------------------------------------------------------

craftable(name)
{
    if (!isdefined(level.zombie_include_craftables)) return undefined;
    return level.zombie_include_craftables[name];
}

// Live piece stubs of a craftable, [] when the craftable is unknown.
piece_stubs(name)
{
    c = craftable(name);
    if (!isdefined(c) || !isdefined(c.a_piecestubs)) return [];
    return c.a_piecestubs;
}

stubs()
{
    if (!isdefined(level.a_uts_craftables)) return [];
    return level.a_uts_craftables;
}

// The registered stub of a craftable (its own trigger, or the open table it
// was transferred to), undefined when none is registered.
stub_for(name)
{
    all = stubs();
    for (i = 0; i < all.size; i++)
        if (isdefined(all[i].equipname) && all[i].equipname == name) return all[i];
    return undefined;
}

is_open_stub(stub)
{
    return isdefined(stub.targetname) && stub.targetname == "open_craftable_trigger";
}

// A table stub's point: `realorigin` while trigger_off moved it by -10000
// (common_scripts/utility.gsc:1033-1041), else its origin (guard G-origin).
point(ent)
{
    if (isdefined(ent.realorigin)) return ent.realorigin;
    return ent.origin;
}

round_axis(v)
{
    if (v < 0) return 0 - int(0 - v + 0.5);
    return int(v + 0.5);
}

// Rounded point as comparable text, x then y then z.
point_key(p)
{
    return round_axis(p[0]) + " " + round_axis(p[1]) + " " + round_axis(p[2]);
}

// a < b in ascending (x, y, z) order of rounded points.
point_less(a, b)
{
    for (i = 0; i < 3; i++)
    {
        if (round_axis(a[i]) < round_axis(b[i])) return 1;
        if (round_axis(a[i]) > round_axis(b[i])) return 0;
    }
    return 0;
}

on(value)
{
    return isdefined(value) && value;
}

// Every row of a map that has crafted all its pieces in the live ledger.
ledger(name)
{
    return isdefined(level.craftables_crafted) && on(level.craftables_crafted[name]);
}

// The distinct points of the open tables: live stubs that came from an open
// table, plus the `locate` entity of a crafted persistent-0 open row (its stub
// left the registry, :2046-2051). Sorted ascending; the index of a point is
// its `tables` char.
open_points(rows)
{
    found = [];
    keys = "";
    all = stubs();
    for (i = 0; i < all.size; i++)
    {
        if (!is_open_stub(all[i])) continue;
        p = point(all[i]);
        if (issubstr(keys, "|" + point_key(p) + "|")) continue;
        keys += "|" + point_key(p) + "|";
        found[found.size] = p;
    }
    for (i = 0; i < rows.size; i++)
    {
        if (!rows[i].locate.size || !ledger(rows[i].name)) continue;
        ent = getent(rows[i].locate, "targetname");
        if (!isdefined(ent)) continue;
        if (issubstr(keys, "|" + point_key(ent.origin) + "|")) continue;
        keys += "|" + point_key(ent.origin) + "|";
        found[found.size] = ent.origin;
    }
    // Insertion sort: three points.
    for (i = 1; i < found.size; i++)
    {
        p = found[i];
        j = i - 1;
        while (j >= 0 && point_less(p, found[j]))
        {
            found[j + 1] = found[j];
            j--;
        }
        found[j + 1] = p;
    }
    return found;
}

// The fresh open-table stubs (equipname "open_table") in the same order.
open_tables_fresh()
{
    found = [];
    all = stubs();
    for (i = 0; i < all.size; i++)
        if (is_open_stub(all[i]) && isdefined(all[i].equipname) && all[i].equipname == "open_table")
            found[found.size] = all[i];
    for (i = 1; i < found.size; i++)
    {
        s = found[i];
        j = i - 1;
        while (j >= 0 && point_less(point(s), point(found[j])))
        {
            found[j + 1] = found[j];
            j--;
        }
        found[j + 1] = s;
    }
    return found;
}

index_of_point(points, p)
{
    for (i = 0; i < points.size; i++)
        if (point_key(points[i]) == point_key(p)) return i;
    return -1;
}

// Capture rule 1 (and restore #7): "" when the live registry is the rows.
registry_error(header, rows)
{
    if (!isdefined(level.zombie_include_craftables)) return "registry";
    if (!isdefined(level.a_uts_craftables)) return "stubs";
    for (i = 0; i < rows.size; i++)
    {
        r = rows[i];
        c = craftable(r.name);
        if (!isdefined(c)) return r.name;
        names = scripts\zm\_savequit_craft_rows::list(r.pieces);
        live = piece_stubs(r.name);
        if (live.size != names.size) return r.name + ".count";
        for (j = 0; j < names.size; j++)
        {
            if (!isdefined(live[j].piecename) || live[j].piecename != names[j]) return r.name + ".order";
            if (isdefined(live[j].generated_instances) && live[j].generated_instances > 1) return r.name + ".instances";
        }
        if (r.need_all >= 0 && on(c.need_all_pieces) != r.need_all) return r.name + ".need_all";
        all = stubs();
        for (j = 0; j < all.size; j++)
            if (isdefined(all[j].equipname) && all[j].equipname == r.name
                && r.persistent >= 0 && (!isdefined(all[j].persistent) || all[j].persistent != r.persistent))
                return r.name + ".persistent";
    }
    if (open_points(rows).size != header.open_tables) return "open_tables";
    return "";
}

// Capture rule 2: "" or "<craftable>.<piece>" of the first row piece the
// stock does not share. A held non-row piece (another lane's) is not ours.
share_error(rows, player)
{
    for (i = 0; i < rows.size; i++)
    {
        live = piece_stubs(rows[i].name);
        for (j = 0; j < live.size; j++)
            if (!isdefined(live[j].is_shared) || live[j].is_shared != 1)
                return rows[i].name + "." + live[j].piecename;
    }
    if (isdefined(player) && isdefined(player.current_craftable_piece))
    {
        held = player.current_craftable_piece;
        for (i = 0; i < rows.size; i++)
            if (isdefined(held.craftablename) && held.craftablename == rows[i].name)
                return rows[i].name + "." + held.piecename;
    }
    return "";
}

// Capture rule 3: the first craftable, any lane, with a piece mid-hold.
crafting_error()
{
    if (!isdefined(level.zombie_include_craftables)) return "";
    keys = getarraykeys(level.zombie_include_craftables);
    for (i = 0; i < keys.size; i++)
    {
        live = piece_stubs(keys[i]);
        for (j = 0; j < live.size; j++)
            if (isdefined(live[j].piecespawn) && on(live[j].piecespawn.crafting)) return keys[i];
    }
    return "";
}

// The live letter of one piece stub: C, H, F, N, or "?" (none of them).
letter(row, piecestub)
{
    p = piecestub.piecespawn;
    if (!isdefined(p))
    {
        if (row.late) return "N";
        return "?";
    }
    if (on(p.crafted)) return "C";
    if (on(p.in_shared_inventory)) return "H";
    if (isdefined(p.model) && isdefined(p.unitrigger)) return "F";
    return "?";
}

// The live letters of the whole table, in table order.
live_letters(rows)
{
    out = "";
    for (i = 0; i < rows.size; i++)
    {
        live = piece_stubs(rows[i].name);
        for (j = 0; j < live.size; j++) out += letter(rows[i], live[j]);
    }
    return out;
}

// The live `tables` string, or undefined with level.craft_detail naming the
// open row whose crafted table cannot be found.
live_tables(rows)
{
    points = open_points(rows);
    out = "";
    for (i = 0; i < rows.size; i++)
    {
        r = rows[i];
        if (r.table != "open") continue;
        mine = scripts\zm\_savequit_craft_format::letters(live_letters(rows), rows, i);
        if (scripts\zm\_savequit_craft_format::count(mine, "C") != mine.size)
        {
            out += "-";
            continue;
        }
        p = undefined;
        stub = stub_for(r.name);
        if (isdefined(stub) && is_open_stub(stub)) p = point(stub);
        else if (r.locate.size)
        {
            ent = getent(r.locate, "targetname");
            if (isdefined(ent)) p = ent.origin;
        }
        k = -1;
        if (isdefined(p)) k = index_of_point(points, p);
        if (k < 0)
        {
            level.craft_detail = r.name;
            return undefined;
        }
        out += "" + k;
    }
    return out;
}

// Capture rule 4, the common part: "" or the incoherent craftable.
coherence_error(rows, pieces)
{
    for (i = 0; i < rows.size; i++)
    {
        r = rows[i];
        mine = scripts\zm\_savequit_craft_format::letters(pieces, rows, i);
        crafted = scripts\zm\_savequit_craft_format::count(mine, "C");
        missing = scripts\zm\_savequit_craft_format::count(mine, "N");
        if (issubstr(mine, "?")) return r.name;
        if (missing && missing != mine.size) return r.name;
        if (r.table == "none" && crafted) return r.name;
        if (r.need_all == 1 && crafted && crafted != mine.size) return r.name;
        if (r.table != "none" && ledger(r.name) != (mine.size > 0 && crafted == mine.size)) return r.name;
    }
    return "";
}

fail(header, label)
{
    level.sq_error = header.tag + ": refuse:" + label;
    return undefined;
}

// --- capture (craftables-shared.md §3.3 capture) -------------------------------

// The `craft` node of the live map, or undefined with level.sq_error naming
// the first refusal. Synchronous, at the round boundary.
capture(header, player, hooks)
{
    rows = scripts\zm\_savequit_craft_rows::rows_for(header.map);
    if (registry_error(header, rows).size) return fail(header, "craft-unobservable:" + header.map);
    detail = share_error(rows, player);
    if (detail.size) return fail(header, "craft-not-shared:" + detail);
    detail = crafting_error();
    if (detail.size) return fail(header, "craft-crafting:" + detail);
    pieces = live_letters(rows);
    detail = coherence_error(rows, pieces);
    if (detail.size) return fail(header, "craft-incoherent:" + detail);
    level.craft_detail = "";
    tables = live_tables(rows);
    if (!isdefined(tables)) return fail(header, "craft-incoherent:" + level.craft_detail);
    data = spawnstruct();
    data.pieces = pieces;
    data.tables = tables;
    data.ext = 0;
    if (isdefined(hooks.ext_check))
    {
        label = [[hooks.ext_check]](data, rows);
        if (label.size)
        {
            level.sq_error = header.tag + ": " + label;
            return undefined;
        }
    }
    if (isdefined(hooks.ext_capture)) data.ext = [[hooks.ext_capture]]();
    node = scripts\zm\_savequit_craft_format::build(header, rows, data.pieces, data.tables, data.ext);
    // Round trip through the one parser: a state the format refuses is never
    // written (the restore would refuse it as bad-shape).
    if (!isdefined(scripts\zm\_savequit_craft_format::parse(node, header, rows))) return undefined;
    return node;
}

// --- plan (read-only, from the map's plan_world) -------------------------------

// The stock entry points of the layer, resolved now that the map key matched
// a header row. Returns "" or the first name that does not resolve.
resolve(craft)
{
    path = "maps/mp/zombies/_zm_craftables";
    craft.take = getfunction(path, "player_take_piece");
    if (!isdefined(craft.take)) return "player_take_piece";
    craft.craft = getfunction(path, "player_craft");
    if (!isdefined(craft.craft)) return "player_craft";
    craft.remove = getfunction(path, "craftablestub_remove");
    if (!isdefined(craft.remove)) return "craftablestub_remove";
    return "";
}

// Refusal #9: "" or "<craftable>.<piece|callback>" of the first pointer the
// layer would call (or that a stock body it calls would call) that is not the
// map function the row names.
callback_error(header, rows)
{
    for (i = 0; i < rows.size; i++)
    {
        r = rows[i];
        live = piece_stubs(r.name);
        for (j = 0; j < live.size; j++)
        {
            if (!same(live[j].onpickup, header.script, r.pickup)) return r.name + "." + live[j].piecename;
            if (!same(live[j].oncrafted, header.script, r.crafted)) return r.name + "." + live[j].piecename;
        }
        c = craftable(r.name);
        if (!same(c.onfullycrafted, header.script, r.full)) return r.name + ".onfullycrafted";
        if (!same(c.onbuyweapon, header.script, r.buy)) return r.name + ".onbuyweapon";
    }
    all = stubs();
    for (i = 0; i < all.size; i++)
        if (is_open_stub(all[i]) && !same(all[i].custom_craftablestub_update_prompt, header.script, header.open_prompt))
            return "open_table.prompt";
    return "";
}

// A live pointer equals the named map function; an empty name expects none.
same(live, script, name)
{
    if (!name.size) return !isdefined(live);
    if (!isdefined(live)) return 0;
    want = getfunction(script, name);
    return isdefined(want) && live == want;
}

// Refusal #6: "" or what of the live craftables is not the fresh load.
fresh_error(rows, hooks)
{
    for (i = 0; i < rows.size; i++)
    {
        live = piece_stubs(rows[i].name);
        for (j = 0; j < live.size; j++)
        {
            p = live[j].piecespawn;
            if (isdefined(p) && (on(p.in_shared_inventory) || on(p.crafted))) return rows[i].name + "." + live[j].piecename;
        }
        if (ledger(rows[i].name)) return rows[i].name + ".ledger";
    }
    all = stubs();
    for (i = 0; i < all.size; i++)
    {
        if (on(all[i].crafted)) return "stub " + all[i].equipname;
        if (is_open_stub(all[i]) && (!isdefined(all[i].equipname) || all[i].equipname != "open_table")) return "open_table";
    }
    if (isdefined(hooks.fresh)) return [[hooks.fresh]]();
    return "";
}

// Readiness (§3.3 step 0): every non-late row stub registered (an open row's
// own source stub included: the open prompt lists it), the fresh
// open tables, every non-late piece spawned, then the map's own condition.
ready(header, hooks)
{
    rows = scripts\zm\_savequit_craft_rows::rows_for(header.map);
    if (!isdefined(level.zombie_include_craftables) || !isdefined(level.a_uts_craftables)) return 0;
    if (open_tables_fresh().size != header.open_tables) return 0;
    for (i = 0; i < rows.size; i++)
    {
        r = rows[i];
        if (r.late) continue;
        if (!isdefined(stub_for(r.name))) return 0;
        live = piece_stubs(r.name);
        if (!live.size) return 0;
        // Spawned: on the floor, or already used (then #6 names it, not a
        // readiness timeout).
        for (j = 0; j < live.size; j++)
        {
            p = live[j].piecespawn;
            if (!isdefined(p)) return 0;
            if (!isdefined(p.model) && !on(p.in_shared_inventory) && !on(p.crafted)) return 0;
        }
    }
    if (isdefined(hooks.ready) && ![[hooks.ready]]()) return 0;
    return 1;
}

// Polled readiness (validate, before any snapshot): up to 10 s.
wait_ready(header, hooks)
{
    for (attempt = 0; attempt < 200; attempt++)
    {
        if (ready(header, hooks)) return 1;
        wait 0.05;
    }
    return 0;
}

// The plan of a saved `craft` node. Every refusal fires here, before the
// first mutation. Returns plan.craft or undefined with level.sq_error.
plan(plan, node, header, player, hooks)
{
    rows = scripts\zm\_savequit_craft_rows::rows_for(header.map);
    data = scripts\zm\_savequit_craft_format::parse(node, header, rows);
    if (!isdefined(data)) return undefined;
    if (isdefined(hooks.ext_shape))
    {
        rule = [[hooks.ext_shape]](data, rows, hooks);
        if (rule.size) return fail(header, "craft-bad-shape:" + rule);
    }
    craft = spawnstruct();
    craft.header = header;
    craft.data = data;
    craft.hooks = hooks;
    craft.grants = [];
    // A held crafted item never reaches the core giveweapon: it is granted by
    // the stock serve loop after its craft (§3.3 G). An item the save holds
    // without its craft is a shape error.
    kept = [];
    for (i = 0; i < plan.equipment.size; i++)
    {
        r = grant_row(rows, plan.equipment[i]);
        if (!isdefined(r))
        {
            kept[kept.size] = plan.equipment[i];
            continue;
        }
        mine = scripts\zm\_savequit_craft_format::letters(data.pieces, rows, row_index(rows, r.name));
        if (scripts\zm\_savequit_craft_format::count(mine, "C") != mine.size)
            return fail(header, "craft-bad-shape:equipment " + r.name);
        craft.grants[craft.grants.size] = r.name;
    }
    if (!ready(header, hooks)) return fail(header, "craft-world-not-ready");
    detail = registry_error(header, rows);
    if (!detail.size) detail = share_error(rows, player);
    if (detail.size) return fail(header, "craft-live-mismatch:" + detail);
    detail = fresh_error(rows, hooks);
    if (detail.size) return fail(header, "craft-live-not-fresh:" + detail);
    detail = resolve(craft);
    if (!detail.size && isdefined(hooks.resolve)) detail = [[hooks.resolve]](craft);
    if (detail.size) return fail(header, "craft-entry-unresolved:" + detail);
    detail = callback_error(header, rows);
    if (detail.size) return fail(header, "craft-callback-unknown:" + detail);
    // Named omissions (§6.3), decided before the first mutation.
    for (i = 0; i < rows.size; i++)
    {
        r = rows[i];
        mine = scripts\zm\_savequit_craft_format::letters(data.pieces, rows, i);
        names = scripts\zm\_savequit_craft_rows::list(r.pieces);
        live = piece_stubs(r.name);
        for (j = 0; j < names.size; j++)
        {
            if (getsubstr(mine, j, j + 1) != "F") continue;
            if (isdefined(live[j].spawns) && live[j].spawns.size > 1)
                scripts\zm\_savequit_generic::add_unsupported(plan, "craft:floor-spawn-rerolled:" + r.name);
            if (scripts\zm\_savequit_ids::string_in(scripts\zm\_savequit_craft_rows::list(r.reveal), names[j]))
                scripts\zm\_savequit_generic::add_unsupported(plan, "craft:reveal-not-replayed:" + r.name + "." + names[j]);
        }
    }
    for (i = 0; i < craft.grants.size; i++)
        scripts\zm\_savequit_generic::add_unsupported(plan, "craft:shield-damage-reset");
    if (isdefined(hooks.plan) && !isdefined([[hooks.plan]](plan, data))) return undefined;
    plan.equipment = kept;
    plan.craft = craft;
    return craft;
}

grant_row(rows, id)
{
    for (i = 0; i < rows.size; i++)
        if (rows[i].grant == "equipment" && rows[i].name == id) return rows[i];
    return undefined;
}

row_index(rows, name)
{
    for (i = 0; i < rows.size; i++)
        if (rows[i].name == name) return i;
    return -1;
}
