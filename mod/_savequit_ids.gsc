#include scripts\zm\_savequit_json;

// Runtime identity for map entities the core opens on restore.
//
// Capture and restore must derive the exact same id or an opened door would be
// reported as unknown. The id is the map-authored label plus the static trigger
// position at centimetre precision; there is no per-map table.
//
// A GSC vector is an inline triple: `.size` on it raises a script error, so the
// components are indexed only (see research/state-capture.md).
entity_id(ent)
{
    label = "";
    if (isdefined(ent.script_flag) && ent.script_flag.size) label = ent.script_flag;
    else if (isdefined(ent.target) && ent.target.size) label = ent.target;
    else if (isdefined(ent.script_noteworthy) && ent.script_noteworthy.size) label = ent.script_noteworthy;
    origin = ent.origin;
    if (isdefined(ent.realorigin)) origin = ent.realorigin;
    if (!isdefined(origin) || !isdefined(origin[0]) || !isdefined(origin[1]) || !isdefined(origin[2])) return "";
    if (!label.size) label = "entity";
    name = label + "@" + cell(origin[0]) + "_" + cell(origin[1]) + "_" + cell(origin[2]);
    if (name.size > 128) return "";
    return name;
}

cell(value)
{
    if (!isdefined(value)) return "0";
    return "" + int(value * 100);
}

// Recover the original z cell from a trigger_off-era saved id. Keep the
// original spelling too; malformed or out-of-range suffixes have no variant.
legacy_id_variants(saved)
{
    out = [];
    out[0] = saved;
    split = -1;
    for (i = 0; i < saved.size; i++)
        if (getsubstr(saved, i, i + 1) == "_") split = i;
    if (split < 0 || split + 1 >= saved.size) return out;
    z = getsubstr(saved, split + 1, saved.size);
    start = 0;
    if (getsubstr(z, 0, 1) == "-") start = 1;
    digits = z.size - start;
    if (digits < 1 || digits > 10) return out;
    for (i = start; i < z.size; i++)
    {
        c = ord(getsubstr(z, i, i + 1));
        if (c < 48 || c > 57) return out;
    }
    // Bound conversion and addition to signed 32-bit integer range.
    if (digits == 10)
    {
        limit = "2146483647";
        if (start) limit = "2147483648";
        for (i = 0; i < 10; i++)
        {
            a = ord(getsubstr(z, start + i, start + i + 1));
            b = ord(getsubstr(limit, i, i + 1));
            if (a < b) break;
            if (a > b) return out;
        }
    }
    out[out.size] = getsubstr(saved, 0, split + 1) + (int(z) + 1000000);
    return out;
}

// Ids of the entities currently present for a targetname, in world order.
present_ids(targetname)
{
    out = [];
    ents = getentarray(targetname, "targetname");
    if (!isdefined(ents)) return out;
    for (i = 0; i < ents.size; i++)
    {
        name = entity_id(ents[i]);
        if (!isdefined(name) || !name.size) continue;
        if (!string_in(out, name)) out[out.size] = name;
    }
    return out;
}

string_in(list, value)
{
    for (i = 0; i < list.size; i++) if (list[i] == value) return 1;
    return 0;
}
