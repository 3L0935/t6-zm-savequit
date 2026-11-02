// Count-only v4 snapshot. Stock evidence: research/buildables.md.
#include scripts\zm\_savequit_json;

snapshot(player)
{
    if (!isdefined(player)) return fail("buildables: missing player");
    result = obj();
    tables = arr();
    carried = arr();
    if (isdefined(level.buildable_stubs))
    {
        for (i = 0; i < level.buildable_stubs.size; i++)
        {
            stub = level.buildable_stubs[i];
            if (!isdefined(stub) || !isdefined(stub.equipname) || !stub.equipname.size || !isdefined(stub.origin) || !isdefined(stub.buildablezone) || !isdefined(stub.buildablezone.pieces))
                return fail("buildables: incomplete table");
            id = table_id(stub);
            if (!scripts\zm\_savequit_codec::text(str(id))) return fail("buildables: invalid table id");
            for (j = 0; j < tables.items.size; j++)
                if (at(tables.items[j], "id").value == id) return fail("buildables: duplicate table id " + id);
            row = table(stub, id);
            if (!isdefined(row)) return undefined;
            push(tables, row);
        }
    }
    if (isdefined(player.current_buildable_pieces))
    {
        slots = getarraykeys(player.current_buildable_pieces);
        for (i = 0; i < slots.size; i++)
        {
            slot = slots[i];
            piece = player.current_buildable_pieces[slot];
            if (!isdefined(piece)) continue;
            if (!isdefined(piece.modelname) || !piece.modelname.size || !scripts\zm\_savequit_codec::text(str(piece.modelname)))
                return fail("buildables: invalid carried piece");
            if (!isdefined(piece.buildablename) || !piece.buildablename.size) return fail("buildables: missing carried buildable");
            row = obj();
            put(row, "slot", str("" + slot));
            put(row, "buildable", str(piece.buildablename));
            put(row, "model", str(piece.modelname));
            push(carried, row);
        }
    }
    put(result, "tables", tables);
    put(result, "carried", carried);
    if (!scripts\zm\_savequit_buildables_format::valid(result)) return fail("buildables: invalid snapshot");
    return result;
}

table(stub, id)
{
    pieces = stub.buildablezone.pieces;
    counts = obj();
    built = 0;
    for (i = 0; i < pieces.size; i++)
    {
        piece = pieces[i];
        if (!isdefined(piece) || !isdefined(piece.modelname) || !piece.modelname.size || !scripts\zm\_savequit_codec::text(str(piece.modelname)))
            return fail("buildables: invalid table piece " + id);
        if (isdefined(piece.built) && piece.built)
        {
            increment(counts, piece.modelname);
            built++;
        }
    }
    state = "none";
    if (built > 0) state = "partial";
    if (pieces.size > 0 && built == pieces.size) state = "complete";
    row = obj();
    put(row, "id", str(id));
    put(row, "state", str(state));
    put(row, "counts", counts);
    return row;
}

increment(counts, name)
{
    value = at(counts, name);
    count = 0;
    if (isdefined(value)) count = int(value.value);
    put(counts, name, num(count + 1));
}

table_id(stub)
{
    origin = stub.origin;
    return stub.equipname + "@" + rounded(origin[0]) + "_" + rounded(origin[1]) + "_" + rounded(origin[2]);
}

rounded(value)
{
    if (value < 0) return "" + -int(-value + 0.5);
    return "" + int(value + 0.5);
}
