// Mob of the Dead map-owned payload `prison.world`: the ONE declaration of
// its envelope, version 2 written, versions 1 and 2 read.
//
// Designs: research/prison-craftables.md §9.1, research/craftables-shared.md
// §7.1 (v1) and research/prison-quest.md §5 (v2). It rides in the existing
// `power` map_state envelope, like highrise.world and tomb.world: no schema
// row, no fingerprint change (the `power` row text is unchanged,
// _savequit_schema.gsc).
//
//   { "model": "prison.world", "version": 2,
//     "data": { "perk": <_savequit_prison_format perk object>,
//               "craft": <_savequit_craft_format object>,
//               "quest": <_savequit_prison_format quest object> } }
//
// The data keys of each version are declared once, in keys(version): v2 is
// exactly {perk, craft, quest} and is what the capture writes. v1 is exactly
// {perk, craft} (every Mob save written before the quest part): it stays
// readable, and the quest planner names its absence
// (`prison-quest:save-predates-quest`). The craft parser also reads the one
// older v1 shape, `craft` alone, written by the craftables lane before the
// two lanes became one adapter (pre-merge): its perk part is absent and the
// machines planner names it (`prison:machines-unobserved`). Any other key
// set or version is a shape error.

model() { return "prison.world"; }

version() { return 2; }

keys(revision)
{
    out = [];
    out[0] = "perk";
    out[1] = "craft";
    if (revision >= 2) out[2] = "quest";
    return out;
}

build(perk, craft, quest)
{
    data = scripts\zm\_savequit_json::obj();
    scripts\zm\_savequit_json::put(data, "perk", perk);
    scripts\zm\_savequit_json::put(data, "craft", craft);
    scripts\zm\_savequit_json::put(data, "quest", quest);
    out = scripts\zm\_savequit_json::obj();
    scripts\zm\_savequit_json::put(out, "model", scripts\zm\_savequit_json::str(model()));
    scripts\zm\_savequit_json::put(out, "version", scripts\zm\_savequit_json::num(version()));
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

// False on every v1 world.
has_quest(node) { return carries(node, "quest"); }

// The version of a prison.world node, 0 when it is not 1 or 2.
revision_of(node)
{
    revision = scripts\zm\_savequit_json::at(node, "version");
    if (!isdefined(revision) || revision.kind != "number") return 0;
    if (revision.value == "1") return 1;
    if (revision.value == "2") return 2;
    return 0;
}

// "" or the broken rule of a prison.world node, read-only. pre_merge: 1 also
// accepts the v1 data object `{craft}` alone.
broken_rule(node, pre_merge)
{
    if (!is_world(node)) return "model";
    if (node.keys.size != 3) return "envelope keys";
    revision = revision_of(node);
    if (!revision) return "version";
    data = scripts\zm\_savequit_json::at(node, "data");
    if (!isdefined(data) || data.kind != "object") return "data keys";
    if (pre_merge && revision == 1 && data.keys.size == 1 && isdefined(scripts\zm\_savequit_json::at(data, "craft"))) return "";
    want = keys(revision);
    if (data.keys.size != want.size) return "data keys";
    for (i = 0; i < want.size; i++)
        if (!isdefined(scripts\zm\_savequit_json::at(data, want[i]))) return "data keys";
    return "";
}

// Strict envelope parser for the craft part: v2 `{perk, craft, quest}`, v1
// `{perk, craft}` or the pre-merge `{craft}`. Returns the `craft` node (its
// own parser is _savequit_craft_format::parse) or undefined with
// level.sq_error.
craft_of(node)
{
    broken = broken_rule(node, 1);
    if (broken.size) return bad(broken);
    return scripts\zm\_savequit_json::at(scripts\zm\_savequit_json::at(node, "data"), "craft");
}

// The `quest` node of a world craft_of already accepted, undefined on v1.
quest_of(node)
{
    if (!has_quest(node)) return undefined;
    return scripts\zm\_savequit_json::at(scripts\zm\_savequit_json::at(node, "data"), "quest");
}

bad(rule)
{
    level.sq_error = "prison: refuse:craft-bad-shape:prison.world " + rule;
    return undefined;
}
