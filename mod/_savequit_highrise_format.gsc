// Die Rise map-owned payload `highrise.world` v1: the ONE declaration.
//
// Design: research/die-rise-step2-design.md section 7. The builder and the
// parser below are the only code that knows this format; capture, validate,
// the init-time layout replay and the offline tests all go through them.
//
//   { "model": "highrise.world", "version": 1,
//     "data": { "power": "off" | "on",
//               "machines": { <7 perk ids>: <bldg key> },
//               "sliquifier": { "bought": false | true } } }
//
// No coordinates, floors, timers or per-machine states: a machine's
// availability is derived from power and the generic Quick Revive counters
// (design Q2). The older player-only profile `highrise.player` v1 stays
// readable by _savequit_highrise::profile(); it is never promoted to this one.

model() { return "highrise.world"; }

// Perk ids in their stable payload order. The first three are the green
// building's draw (QR forced, Who's Who and Speed Cola), the other four the blue
// building's (zm_highrise_elevators.gsc:746-784).
perks()
{
    out = [];
    out[0] = "specialty_quickrevive";
    out[1] = "specialty_finalstand";
    out[2] = "specialty_fastreload";
    out[3] = "specialty_additionalprimaryweapon";
    out[4] = "specialty_armorvest";
    out[5] = "specialty_rof";
    out[6] = "specialty_weapupgrade";
    return out;
}

// The seven perk elevators (zm_highrise_classic.gsc:56-72). The anchor struct
// of each one carries the same name in script_parameters
// (zm_highrise_elevators.gsc:796-799).
keys()
{
    out = [];
    out[0] = "bldg1b";
    out[1] = "bldg1c";
    out[2] = "bldg1d";
    out[3] = "bldg3";
    out[4] = "bldg3b";
    out[5] = "bldg3c";
    out[6] = "bldg3d";
    return out;
}

green_perk(perk)
{
    return perk == "specialty_quickrevive" || perk == "specialty_finalstand" || perk == "specialty_fastreload";
}

// Stock partition: an anchor is green when script_parameters contains "bldg1"
// (zm_highrise_elevators.gsc:800-812); every key here starts with its building.
green_key(key)
{
    return getsubstr(key, 0, 5) == "bldg1";
}

// Layouts are the anchor module's parallel-array structs.
layout() { return scripts\zm\_savequit_anchor_layout::layout(); }
layout_add(l, id, key) { scripts\zm\_savequit_anchor_layout::layout_add(l, id, key); }
key_of(l, id) { return scripts\zm\_savequit_anchor_layout::key_of(l, id); }
same_layout(a, b) { return scripts\zm\_savequit_anchor_layout::same_layout(a, b); }

// Stock constraints a Die Rise layout satisfies by construction: the seven
// ids, each on exactly one of the seven keys, green perks on bldg1*, blue on
// bldg3*. Returns "" when valid, otherwise the broken rule.
layout_error(l)
{
    if (!isdefined(l)) return "absent";
    ids = perks();
    all = keys();
    if (l.ids.size != ids.size || l.keys.size != ids.size) return "size";
    for (i = 0; i < ids.size; i++)
    {
        count = 0;
        for (j = 0; j < l.ids.size; j++)
            if (l.ids[j] == ids[i]) count++;
        if (count != 1) return "perk " + ids[i];
    }
    for (i = 0; i < l.keys.size; i++)
    {
        if (!scripts\zm\_savequit_ids::string_in(all, l.keys[i])) return "key " + l.keys[i];
        for (j = 0; j < i; j++)
            if (l.keys[j] == l.keys[i]) return "duplicate key " + l.keys[i];
        if (green_perk(l.ids[i]) != green_key(l.keys[i])) return "partition " + l.ids[i];
    }
    return "";
}

// Builder. power is "on" or "off"; l a valid layout; bought 0/1.
build(power, l, bought)
{
    machines = scripts\zm\_savequit_json::obj();
    ids = perks();
    for (i = 0; i < ids.size; i++)
        scripts\zm\_savequit_json::put(machines, ids[i], scripts\zm\_savequit_json::str(key_of(l, ids[i])));
    sliquifier = scripts\zm\_savequit_json::obj();
    scripts\zm\_savequit_json::put(sliquifier, "bought", scripts\zm\_savequit_json::boolean(bought));
    data = scripts\zm\_savequit_json::obj();
    scripts\zm\_savequit_json::put(data, "power", scripts\zm\_savequit_json::str(power));
    scripts\zm\_savequit_json::put(data, "machines", machines);
    scripts\zm\_savequit_json::put(data, "sliquifier", sliquifier);
    out = scripts\zm\_savequit_json::obj();
    scripts\zm\_savequit_json::put(out, "model", scripts\zm\_savequit_json::str(model()));
    scripts\zm\_savequit_json::put(out, "version", scripts\zm\_savequit_json::num(1));
    scripts\zm\_savequit_json::put(out, "data", data);
    return out;
}

is_world(node)
{
    if (!isdefined(node) || node.kind != "object") return 0;
    m = scripts\zm\_savequit_json::at(node, "model");
    return isdefined(m) && m.kind == "string" && m.value == model();
}

// Strict parser. Returns a struct { power, layout, bought } or undefined with
// level.sq_error naming the first broken rule. Read-only.
parse(node)
{
    if (!is_world(node)) return bad("model");
    if (node.keys.size != 3) return bad("envelope keys");
    revision = scripts\zm\_savequit_json::at(node, "version");
    if (!isdefined(revision) || revision.kind != "number" || revision.value != "1") return bad("version");
    data = scripts\zm\_savequit_json::at(node, "data");
    if (!isdefined(data) || data.kind != "object" || data.keys.size != 3) return bad("data keys");
    power = scripts\zm\_savequit_json::at(data, "power");
    if (!isdefined(power) || power.kind != "string" || (power.value != "on" && power.value != "off")) return bad("power");
    machines = scripts\zm\_savequit_json::at(data, "machines");
    if (!isdefined(machines) || machines.kind != "object") return bad("machines");
    l = layout();
    for (i = 0; i < machines.keys.size; i++)
    {
        value = machines.items[i];
        if (value.kind != "string") return bad("machine value " + machines.keys[i]);
        layout_add(l, machines.keys[i], value.value);
    }
    problem = layout_error(l);
    if (problem.size) return bad("machines " + problem);
    sliquifier = scripts\zm\_savequit_json::at(data, "sliquifier");
    if (!isdefined(sliquifier) || sliquifier.kind != "object" || sliquifier.keys.size != 1) return bad("sliquifier");
    bought = scripts\zm\_savequit_json::at(sliquifier, "bought");
    if (!isdefined(bought) || bought.kind != "bool") return bad("sliquifier bought");
    out = spawnstruct();
    out.power = power.value;
    out.layout = l;
    out.bought = bought.value == "true";
    return out;
}

bad(rule)
{
    level.sq_error = "die-rise: invalid highrise.world " + rule;
    return undefined;
}
