// Mob of the Dead map-owned payload `prison.world` v1: the ONE declaration
// of its envelope.
//
// Design: research/prison-craftables.md §9.1 and research/craftables-shared.md
// §7.1. It rides in the existing `power` map_state envelope, like
// highrise.world and tomb.world: no schema row, no version, no fingerprint
// change (the `power` row text is unchanged, _savequit_schema.gsc:41).
//
//   { "model": "prison.world", "version": 1,
//     "data": { "craft": <_savequit_craft_format object> } }
//
// The data keys are declared once, in keys(). The design reserves a second
// key, `perk`, for the afterlife lane's perk shockbox data (prison-afterlife.md
// §5, task t_5e60cba3); that lane is not part of this branch, so v1 here
// carries exactly the keys it can observe and the parser refuses any other.

model() { return "prison.world"; }

keys()
{
    out = [];
    out[0] = "craft";
    return out;
}

build(craft)
{
    data = scripts\zm\_savequit_json::obj();
    scripts\zm\_savequit_json::put(data, "craft", craft);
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

// Strict envelope parser. Returns the `craft` node (its own parser is
// _savequit_craft_format::parse) or undefined with level.sq_error.
// True when the data object of a prison.world node carries `craft`. A world
// model without it (a save that predates the craftables) is refusal #11, not
// a shape error (research/craftables-shared.md §6.1).
has_craft(node)
{
    if (!is_world(node)) return 0;
    data = scripts\zm\_savequit_json::at(node, "data");
    return isdefined(data) && data.kind == "object" && isdefined(scripts\zm\_savequit_json::at(data, "craft"));
}

craft_of(node)
{
    if (!is_world(node)) return bad("model");
    if (node.keys.size != 3) return bad("envelope keys");
    revision = scripts\zm\_savequit_json::at(node, "version");
    if (!isdefined(revision) || revision.kind != "number" || revision.value != "1") return bad("version");
    data = scripts\zm\_savequit_json::at(node, "data");
    want = keys();
    if (!isdefined(data) || data.kind != "object" || data.keys.size != want.size) return bad("data keys");
    for (i = 0; i < want.size; i++)
        if (!isdefined(scripts\zm\_savequit_json::at(data, want[i]))) return bad("data keys");
    return scripts\zm\_savequit_json::at(data, "craft");
}

bad(rule)
{
    level.sq_error = "prison: refuse:craft-bad-shape:prison.world " + rule;
    return undefined;
}
