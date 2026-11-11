// Mob of the Dead map-owned payload `prison.world` v1: the ONE declaration
// of its envelope.
//
// Design: research/prison-craftables.md §9.1 and research/craftables-shared.md
// §7.1. It rides in the existing `power` map_state envelope, like
// highrise.world and tomb.world: no schema row, no fingerprint change (the
// `power` row text is unchanged, _savequit_schema.gsc).
//
//   { "model": "prison.world", "version": 1,
//     "data": { "perk": <_savequit_prison_format perk object>,
//               "craft": <_savequit_craft_format object> } }
//
// The data keys are declared once, in keys(): exactly `perk` (the perk
// shockboxes and the quest iteration, prison-afterlife.md §5) and `craft` (the
// craftables). The capture always writes both. The craft parser also reads
// the one older shape of this model, `craft` alone, written by the craftables
// lane before the two lanes became one adapter (pre-merge): its perk part is
// absent and the machines planner names it (`prison:machines-unobserved`).
// Any other key set is a shape error.

model() { return "prison.world"; }

keys()
{
    out = [];
    out[0] = "perk";
    out[1] = "craft";
    return out;
}

build(perk, craft)
{
    data = scripts\zm\_savequit_json::obj();
    scripts\zm\_savequit_json::put(data, "perk", perk);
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

// True when the data object of a prison.world node carries `key`.
carries(node, key)
{
    if (!is_world(node)) return 0;
    data = scripts\zm\_savequit_json::at(node, "data");
    return isdefined(data) && data.kind == "object" && isdefined(scripts\zm\_savequit_json::at(data, key));
}

// True when the data object of a prison.world node carries `craft`. A save
// without it (every v6-v8 Mob save, a prison.world without `craft`, any other
// power model, the afterlife lane's model before this envelope) is refusal
// #11, not a shape error (research/craftables-shared.md §6.1).
has_craft(node) { return carries(node, "craft"); }

// False on a pre-merge `{craft}` world.
has_perk(node) { return carries(node, "perk"); }

// "" or the broken rule of a prison.world node, read-only. pre_merge: 1 also
// accepts the data object `{craft}` alone.
broken_rule(node, pre_merge)
{
    if (!is_world(node)) return "model";
    if (node.keys.size != 3) return "envelope keys";
    revision = scripts\zm\_savequit_json::at(node, "version");
    if (!isdefined(revision) || revision.kind != "number" || revision.value != "1") return "version";
    data = scripts\zm\_savequit_json::at(node, "data");
    if (!isdefined(data) || data.kind != "object") return "data keys";
    if (pre_merge && data.keys.size == 1 && isdefined(scripts\zm\_savequit_json::at(data, "craft"))) return "";
    want = keys();
    if (data.keys.size != want.size) return "data keys";
    for (i = 0; i < want.size; i++)
        if (!isdefined(scripts\zm\_savequit_json::at(data, want[i]))) return "data keys";
    return "";
}

// Strict envelope parser for the craft part: `{perk, craft}` or the pre-merge
// `{craft}`. Returns the `craft` node (its own parser is
// _savequit_craft_format::parse) or undefined with level.sq_error.
craft_of(node)
{
    broken = broken_rule(node, 1);
    if (broken.size) return bad(broken);
    return scripts\zm\_savequit_json::at(scripts\zm\_savequit_json::at(node, "data"), "craft");
}

bad(rule)
{
    level.sq_error = "prison: refuse:craft-bad-shape:prison.world " + rule;
    return undefined;
}
