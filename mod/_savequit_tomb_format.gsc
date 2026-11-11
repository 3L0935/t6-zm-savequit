// Origins map-owned payload `tomb.world` v1: the ONE declaration.
//
// Design: research/tomb-generators-staffs.md §3.1 and §6 (task t_f1614089).
// The builder and the parser below are the only code that knows this format;
// the capture, the validation, the replay and the offline tests all go through
// them. It rides in the existing `power` map_state envelope, like
// highrise.world: no schema row, no fingerprint change.
//
//   { "model": "tomb.world", "version": 1,
//     "data": { "generators": [ <held names, registration order> ],
//               "lost": false | true,
//               "staffs": "pristine" } }
//
// `generators` is a subset of the six registered names, no duplicate, in the
// registration order of names(); [] is "observed, none held", never null.
// `lost` copies level flag generator_lost_to_recapture_zombies. `staffs` is the
// literal "pristine", the only value phase S1 writes (the S2 lane owns any
// other value, as tomb.world v2). Exactly three data keys.

model() { return "tomb.world"; }

// Registration order (zm_tomb_capture_zones.gsc:330-345, `script_noteworthy`
// of each s_generator struct).
names()
{
    out = [];
    out[0] = "generator_start_bunker";
    out[1] = "generator_tank_trench";
    out[2] = "generator_mid_trench";
    out[3] = "generator_nml_right";
    out[4] = "generator_nml_left";
    out[5] = "generator_church";
    return out;
}

// Position of a name in names(), -1 when it is not one of the six.
index_of(name)
{
    all = names();
    for (i = 0; i < all.size; i++)
        if (all[i] == name) return i;
    return -1;
}

staffs_value() { return "pristine"; }

// Builder. held: array of generator names already in registration order;
// lost: 0/1.
build(held, lost)
{
    generators = scripts\zm\_savequit_json::arr();
    for (i = 0; i < held.size; i++)
        scripts\zm\_savequit_json::push(generators, scripts\zm\_savequit_json::str(held[i]));
    data = scripts\zm\_savequit_json::obj();
    scripts\zm\_savequit_json::put(data, "generators", generators);
    scripts\zm\_savequit_json::put(data, "lost", scripts\zm\_savequit_json::boolean(lost));
    scripts\zm\_savequit_json::put(data, "staffs", scripts\zm\_savequit_json::str(staffs_value()));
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

// Strict parser. Returns a struct { generators (array of names), lost (0/1) }
// or undefined with level.sq_error naming the first broken rule. Read-only.
parse(node)
{
    if (!is_world(node)) return bad("model");
    if (node.keys.size != 3) return bad("envelope keys");
    revision = scripts\zm\_savequit_json::at(node, "version");
    if (!isdefined(revision) || revision.kind != "number" || revision.value != "1") return bad("version");
    data = scripts\zm\_savequit_json::at(node, "data");
    if (!isdefined(data) || data.kind != "object" || data.keys.size != 3) return bad("data keys");
    generators = scripts\zm\_savequit_json::at(data, "generators");
    if (!isdefined(generators) || generators.kind != "array") return bad("generators");
    held = [];
    last = -1;
    for (i = 0; i < generators.items.size; i++)
    {
        item = generators.items[i];
        if (item.kind != "string") return bad("generator type");
        pos = index_of(item.value);
        if (pos < 0) return bad("generator name " + item.value);
        // Strictly increasing registration index: no duplicate, stable order.
        if (pos <= last) return bad("generator order " + item.value);
        last = pos;
        held[held.size] = item.value;
    }
    lost = scripts\zm\_savequit_json::at(data, "lost");
    if (!isdefined(lost) || lost.kind != "bool") return bad("lost");
    staffs = scripts\zm\_savequit_json::at(data, "staffs");
    if (!isdefined(staffs) || staffs.kind != "string" || staffs.value != staffs_value()) return bad("staffs");
    out = spawnstruct();
    out.generators = held;
    out.lost = lost.value == "true";
    return out;
}

bad(rule)
{
    level.sq_error = "origins: invalid tomb.world " + rule;
    return undefined;
}
