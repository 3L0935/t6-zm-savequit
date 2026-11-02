// Structural v4 validation. Live feasibility belongs to preflight.
#include scripts\zm\_savequit_json;

id(n)
{
    return scripts\zm\_savequit_codec::text(n) && n.value.size > 0;
}

valid(n)
{
    if (n.kind == "null") return 1;
    if (n.kind != "object" || n.keys.size != 2) return 0;
    tables = at(n, "tables"); carried = at(n, "carried");
    if (!isdefined(tables) || tables.kind != "array" || !isdefined(carried) || carried.kind != "array") return 0;
    for (i = 0; i < tables.items.size; i++)
    {
        row = tables.items[i];
        if (row.kind != "object" || row.keys.size != 3 || !id(at(row, "id"))) return 0;
        state = at(row, "state"); counts = at(row, "counts");
        if (!isdefined(state) || state.kind != "string" || !isdefined(counts) || counts.kind != "object") return 0;
        if (state.value != "none" && state.value != "partial" && state.value != "complete") return 0;
        if ((state.value == "none") != (counts.keys.size == 0)) return 0;
        for (j = 0; j < counts.keys.size; j++)
            if (!id(str(counts.keys[j])) || !scripts\zm\_savequit_codec::natural(counts.items[j]) || counts.items[j].value == "0") return 0;
        for (j = 0; j < i; j++)
            if (at(row, "id").value == at(tables.items[j], "id").value) return 0;
    }
    for (i = 0; i < carried.items.size; i++)
    {
        row = carried.items[i];
        if (row.kind != "object" || row.keys.size != 3 || !id(at(row, "slot")) || !id(at(row, "buildable")) || !id(at(row, "model"))) return 0;
        for (j = 0; j < i; j++)
            if (at(row, "slot").value == at(carried.items[j], "slot").value) return 0;
    }
    return 1;
}
