// Conservative count feasibility check for one live table. This does not
// mutate the world or replay a table; see research/buildables.md.
#include scripts\zm\_savequit_json;

check(stub, row)
{
    if (!isdefined(stub) || !isdefined(stub.equipname) || !isdefined(stub.buildablezone) || !isdefined(stub.buildablezone.pieces))
        return fail("buildables: missing live table");
    if (!isdefined(row) || row.kind != "object") return fail("buildables: invalid table row");
    counts = at(row, "counts");
    state = at(row, "state");
    if (!isdefined(counts) || counts.kind != "object" || !isdefined(state) || state.kind != "string")
        return fail("buildables: invalid table counts");
    pieces = stub.buildablezone.pieces;
    total_desired = 0;
    for (i = 0; i < counts.keys.size; i++)
    {
        name = counts.keys[i];
        count = counts.items[i];
        if (!scripts\zm\_savequit_codec::text(str(name)) || !name.size || !scripts\zm\_savequit_codec::natural(count) || int(count.value) == 0)
            return fail("buildables: invalid count " + name);
        available = 0;
        current = 0;
        for (j = 0; j < pieces.size; j++)
        {
            piece = pieces[j];
            if (!isdefined(piece) || !isdefined(piece.modelname) || !isdefined(piece.buildablename) || piece.buildablename != stub.equipname)
                return fail("buildables: invalid live piece");
            if (piece.modelname != name) continue;
            available++;
            if (isdefined(piece.built) && piece.built) current++;
        }
        wanted = int(count.value);
        if (wanted > available || wanted < current) return fail("buildables: impossible count " + name);
        total_desired += wanted;
    }
    // The stock setter marks every piece matching both model and buildable
    // name. Only accept a target that can be reached without splitting a
    // matching group; the conservative check refuses ambiguous combinations.
    for (i = 0; i < pieces.size; i++)
    {
        piece = pieces[i];
        if (!isdefined(piece) || !isdefined(piece.modelname) || !isdefined(piece.buildablename) || piece.buildablename != stub.equipname)
            return fail("buildables: invalid live piece");
        count = at(counts, piece.modelname);
        wanted = 0;
        if (isdefined(count)) wanted = int(count.value);
        current = 0; available = 0;
        for (j = 0; j < pieces.size; j++)
        {
            other = pieces[j];
            if (other.modelname != piece.modelname) continue;
            available++;
            if (isdefined(other.built) && other.built) current++;
        }
        if (current > wanted) return fail("buildables: live count exceeds save " + piece.modelname);
        if (wanted > current && wanted != available)
            return fail("buildables: ambiguous count " + piece.modelname);
    }
    expected = "none";
    if (total_desired > 0) expected = "partial";
    if (pieces.size > 0 && total_desired == pieces.size) expected = "complete";
    if (state.value != expected) return fail("buildables: inconsistent table state");
    return 1;
}
