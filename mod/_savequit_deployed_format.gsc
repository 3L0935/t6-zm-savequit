// Structural v5 validation of the deployed-equipment snapshot.
// Live feasibility (registration, zone, free owner slot) belongs to prepare.
#include scripts\zm\_savequit_json;

text_value(n, allow_empty)
{
    if (!scripts\zm\_savequit_codec::text(n)) return 0;
    if (!allow_empty && !n.value.size) return 0;
    return 1;
}

// null means unknown (v1-v4 save); {"items":[]} means observed empty.
valid(n)
{
    if (n.kind == "null") return 1;
    if (n.kind != "object" || n.keys.size != 1) return 0;
    items = at(n, "items");
    if (!isdefined(items) || items.kind != "array") return 0;
    for (i = 0; i < items.items.size; i++)
    {
        row = items.items[i];
        if (row.kind != "object" || row.keys.size != 6) return 0;
        if (!text_value(at(row, "equipment"), 0) || !text_value(at(row, "owner"), 0)) return 0;
        // A map without authored zones records an empty identity, not a guess.
        if (!text_value(at(row, "zone"), 1)) return 0;
        if (!scripts\zm\_savequit_codec::valid("vector3", at(row, "origin"))) return 0;
        if (!scripts\zm\_savequit_codec::valid("vector3", at(row, "angles"))) return 0;
        parent = at(row, "parent");
        if (!isdefined(parent) || parent.kind != "string") return 0;
        if (parent.value != "world" && parent.value != "bus") return 0;
        // One stock owner slot per equipment: a duplicate would make the
        // watcher delete the first model (research/buildables-deployed-replay.md).
        for (j = 0; j < i; j++)
            if (at(items.items[j], "equipment").value == at(row, "equipment").value
                && at(items.items[j], "owner").value == at(row, "owner").value) return 0;
    }
    return 1;
}
