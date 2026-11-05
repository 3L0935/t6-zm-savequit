// Nuketown map-owned payload `nuketown.world` v1: the ONE declaration.
//
// Design: research/nuketown-perk-arrival.md section 7. The builder and the
// parser below are the only code that knows this format; capture, validate,
// the init-time parking decision, the resume and the offline tests all go
// through them. The payload rides in the map-owned `power` envelope, exactly
// like Die Rise's highrise.world: Nuketown has no power to save (it is forced
// on, zm_nuked_standard.gsc:19-20), so the envelope is free.
//
//   { "model": "nuketown.world", "version": 1,
//     "data": { "machines": [ { "perk": <id>, "landed": 0 | 1, "loc": <1..10> } x 5 ] } }
//
// One entry per machine identity, in perks() order. `landed` is the stock
// arrival bit (use trigger switched back on, NP:227); `loc` is the location key
// the map drew for that machine (machine.script_int, _zm_perks.gsc:2921). The
// older player-only save carries an empty power object and stays readable: it
// resumes with the named `nuketown-machines` omission, never an invented state.

model() { return "nuketown.world"; }

// The five identities of level.nuked_perks (zm_nuked_perks.gsc:21-41), in
// payload order. Index 4 is the Pack-a-Punch.
perks()
{
    out = [];
    out[0] = "specialty_quickrevive";
    out[1] = "specialty_fastreload";
    out[2] = "specialty_rof";
    out[3] = "specialty_armorvest";
    out[4] = "specialty_weapupgrade";
    return out;
}

// Location keys measured in the PC map entities (maps/mp/zm_nuked.d3dbsp.ents,
// sha256 101b1786...0146, extracted from zone/all/zm_nuked.ff): ten
// `zm_random_machine` structs carry script_int 1..10; the four `solo_revive`
// ones are 1..4. Which pool a key belongs to on a given load is read live
// (level.random_revive_structs / level.random_perk_structs), never from here.
loc_min() { return 1; }
loc_max() { return 10; }

// A machine row of a parsed or built payload.
row(perk, landed, loc)
{
    r = spawnstruct();
    r.perk = perk;
    r.landed = landed;
    r.loc = loc;
    return r;
}

// Builder. rows[] are row() structs in any order; the payload is written in
// perks() order. The caller passes rows that parse() would accept.
build(rows)
{
    machines = scripts\zm\_savequit_json::arr();
    ids = perks();
    for (i = 0; i < ids.size; i++)
    {
        r = find(rows, ids[i]);
        m = scripts\zm\_savequit_json::obj();
        scripts\zm\_savequit_json::put(m, "perk", scripts\zm\_savequit_json::str(r.perk));
        scripts\zm\_savequit_json::put(m, "landed", scripts\zm\_savequit_json::num(r.landed));
        scripts\zm\_savequit_json::put(m, "loc", scripts\zm\_savequit_json::num(r.loc));
        scripts\zm\_savequit_json::push(machines, m);
    }
    data = scripts\zm\_savequit_json::obj();
    scripts\zm\_savequit_json::put(data, "machines", machines);
    out = scripts\zm\_savequit_json::obj();
    scripts\zm\_savequit_json::put(out, "model", scripts\zm\_savequit_json::str(model()));
    scripts\zm\_savequit_json::put(out, "version", scripts\zm\_savequit_json::num(1));
    scripts\zm\_savequit_json::put(out, "data", data);
    return out;
}

find(rows, perk)
{
    for (i = 0; i < rows.size; i++)
        if (rows[i].perk == perk) return rows[i];
    return undefined;
}

is_world(node)
{
    if (!isdefined(node) || node.kind != "object") return 0;
    m = scripts\zm\_savequit_json::at(node, "model");
    return isdefined(m) && m.kind == "string" && m.value == model();
}

// The player-only save written before this payload existed: an empty power
// object (_savequit_nuketown::capture_power).
is_legacy(node)
{
    return isdefined(node) && node.kind == "object" && !node.keys.size;
}

// Strict parser. Returns a struct { rows[] } (perks() order) or undefined with
// level.sq_error naming the first broken rule. Read-only.
parse(node)
{
    if (!is_world(node)) return bad("model");
    if (node.keys.size != 3) return bad("envelope keys");
    revision = scripts\zm\_savequit_json::at(node, "version");
    if (!isdefined(revision) || revision.kind != "number" || revision.value != "1") return bad("version");
    data = scripts\zm\_savequit_json::at(node, "data");
    if (!isdefined(data) || data.kind != "object" || data.keys.size != 1) return bad("data keys");
    machines = scripts\zm\_savequit_json::at(data, "machines");
    if (!isdefined(machines) || machines.kind != "array") return bad("machines");
    ids = perks();
    if (machines.items.size != ids.size) return bad("machine count");
    rows = [];
    for (i = 0; i < machines.items.size; i++)
    {
        m = machines.items[i];
        if (!isdefined(m) || m.kind != "object" || m.keys.size != 3) return bad("machine " + i);
        perk = scripts\zm\_savequit_json::at(m, "perk");
        if (!isdefined(perk) || perk.kind != "string") return bad("perk " + i);
        if (!scripts\zm\_savequit_ids::string_in(ids, perk.value)) return bad("unknown perk " + perk.value);
        if (isdefined(find(rows, perk.value))) return bad("duplicate perk " + perk.value);
        landed = scripts\zm\_savequit_json::at(m, "landed");
        if (!isdefined(landed) || landed.kind != "number" || (landed.value != "0" && landed.value != "1"))
            return bad("landed " + perk.value);
        loc = scripts\zm\_savequit_json::at(m, "loc");
        if (!scripts\zm\_savequit_codec::natural(loc)) return bad("loc " + perk.value);
        value = int(loc.value);
        if (value < loc_min() || value > loc_max()) return bad("loc " + perk.value);
        for (j = 0; j < rows.size; j++)
            if (rows[j].loc == value) return bad("duplicate loc " + value);
        rows[rows.size] = row(perk.value, int(landed.value), value);
    }
    ordered = [];
    for (i = 0; i < ids.size; i++) ordered[i] = find(rows, ids[i]);
    out = spawnstruct();
    out.rows = ordered;
    return out;
}

bad(rule)
{
    level.sq_error = "nuketown: invalid nuketown.world " + rule;
    return undefined;
}
