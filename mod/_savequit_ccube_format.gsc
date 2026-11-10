// zm_ccube_u_waw map-owned payload `ccube.power` v1: the ONE declaration.
//
// Design: research/power-replay-generic.md, Q3 "This map: extension payload"
// (card t_d4da7f85). The builder and the parser below are the only code that
// knows this format; capture, validate, the plan and the offline tests all go
// through them. The payload rides in the map-owned `power` envelope, like
// highrise.world and nuketown.world: no schema change.
//
//   { "model": "ccube.power", "version": 1,
//     "data": { "counter": 0..3,
//               "parts": { "panel" | "handle" | "wire": "floor" | "carried" | "placed" },
//               "switch": "locked" | "ready" | "pulled",
//               "lever": [x, y, z],
//               "cage": <natural>,
//               "arm": "locked" | "open" | "taken",
//               "electricity_on": 0 | 1,
//               "power_on": 0 | 1 } }
//
// It is an observation, not a decision: which observations are replayed is
// _savequit_ccube_power::classify. The parsed struct carries one field per
// part (no string-indexed struct: research/power-replay-generic.md, side
// finding, suspects the T6Requiem VM refuses it).

model() { return "ccube.power"; }

// The three build parts of maps/mp/waw/_power_build.gsc:23-37, in payload order.
parts()
{
    out = [];
    out[0] = "panel";
    out[1] = "handle";
    out[2] = "wire";
    return out;
}

part_of(o, name)
{
    if (name == "panel") return o.panel;
    if (name == "handle") return o.handle;
    return o.wire;
}

set_part(o, name, value)
{
    if (name == "panel") o.panel = value;
    else if (name == "handle") o.handle = value;
    else o.wire = value;
}

// Builder. `o` is an observation struct (_savequit_ccube_power::observe) whose
// fields parse() would accept; o.lever is a live GSC vector. Undefined when
// the lever cannot be encoded.
build(o)
{
    lever = scripts\zm\_savequit_capture::vector_node(o.lever);
    if (!isdefined(lever)) return undefined;
    pieces = scripts\zm\_savequit_json::obj();
    names = parts();
    for (i = 0; i < names.size; i++)
        scripts\zm\_savequit_json::put(pieces, names[i], scripts\zm\_savequit_json::str(part_of(o, names[i])));
    data = scripts\zm\_savequit_json::obj();
    scripts\zm\_savequit_json::put(data, "counter", scripts\zm\_savequit_json::num(o.counter));
    scripts\zm\_savequit_json::put(data, "parts", pieces);
    scripts\zm\_savequit_json::put(data, "switch", scripts\zm\_savequit_json::str(o.switch_state));
    scripts\zm\_savequit_json::put(data, "lever", lever);
    scripts\zm\_savequit_json::put(data, "cage", scripts\zm\_savequit_json::num(o.cage));
    scripts\zm\_savequit_json::put(data, "arm", scripts\zm\_savequit_json::str(o.arm));
    scripts\zm\_savequit_json::put(data, "electricity_on", scripts\zm\_savequit_json::num(o.electricity_on));
    scripts\zm\_savequit_json::put(data, "power_on", scripts\zm\_savequit_json::num(o.power_on));
    out = scripts\zm\_savequit_json::obj();
    scripts\zm\_savequit_json::put(out, "model", scripts\zm\_savequit_json::str(model()));
    scripts\zm\_savequit_json::put(out, "version", scripts\zm\_savequit_json::num(1));
    scripts\zm\_savequit_json::put(out, "data", data);
    return out;
}

is_power(node)
{
    if (!isdefined(node) || node.kind != "object") return 0;
    m = scripts\zm\_savequit_json::at(node, "model");
    return isdefined(m) && m.kind == "string" && m.value == model();
}

// Strict parser. Returns the observation struct or undefined with
// level.sq_error naming the first broken rule. Read-only.
parse(node)
{
    if (!is_power(node)) return bad("model");
    if (node.keys.size != 3) return bad("envelope keys");
    revision = scripts\zm\_savequit_json::at(node, "version");
    if (!isdefined(revision) || revision.kind != "number" || revision.value != "1") return bad("version");
    data = scripts\zm\_savequit_json::at(node, "data");
    if (!isdefined(data) || data.kind != "object" || data.keys.size != 8) return bad("data keys");
    o = spawnstruct();
    counter = scripts\zm\_savequit_json::at(data, "counter");
    if (!scripts\zm\_savequit_codec::natural(counter) || int(counter.value) > 3) return bad("counter");
    o.counter = int(counter.value);
    pieces = scripts\zm\_savequit_json::at(data, "parts");
    names = parts();
    if (!isdefined(pieces) || pieces.kind != "object" || pieces.keys.size != names.size) return bad("parts");
    for (i = 0; i < names.size; i++)
    {
        value = word(pieces, names[i], "floor", "carried", "placed");
        if (!isdefined(value)) return bad("part " + names[i]);
        set_part(o, names[i], value);
    }
    o.switch_state = word(data, "switch", "locked", "ready", "pulled");
    if (!isdefined(o.switch_state)) return bad("switch");
    o.lever = scripts\zm\_savequit_restore::restore_vector(data, "lever");
    if (!isdefined(o.lever)) return bad("lever");
    cage = scripts\zm\_savequit_json::at(data, "cage");
    if (!scripts\zm\_savequit_codec::natural(cage)) return bad("cage");
    o.cage = int(cage.value);
    o.arm = word(data, "arm", "locked", "open", "taken");
    if (!isdefined(o.arm)) return bad("arm");
    o.electricity_on = bit(data, "electricity_on");
    if (!isdefined(o.electricity_on)) return bad("electricity_on");
    o.power_on = bit(data, "power_on");
    if (!isdefined(o.power_on)) return bad("power_on");
    return o;
}

// One of three accepted strings, or undefined.
word(node, key, a, b, c)
{
    n = scripts\zm\_savequit_json::at(node, key);
    if (!isdefined(n) || n.kind != "string") return undefined;
    if (n.value == a || n.value == b || n.value == c) return n.value;
    return undefined;
}

bit(node, key)
{
    n = scripts\zm\_savequit_json::at(node, key);
    if (!isdefined(n) || n.kind != "number") return undefined;
    if (n.value == "0") return 0;
    if (n.value == "1") return 1;
    return undefined;
}

bad(rule)
{
    level.sq_error = "ccube: invalid ccube.power " + rule;
    return undefined;
}
