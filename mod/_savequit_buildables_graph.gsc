// Ephemeral live graph. No references from this graph enter the save payload.
discover()
{
    graph = spawnstruct(); graph.nodes = []; graph.complete = 1;
    if (!isdefined(level.buildable_stubs)) return graph;
    for (i = 0; i < level.buildable_stubs.size; i++)
    {
        stub = level.buildable_stubs[i];
        if (!isdefined(stub) || !isdefined(stub.equipname) || !isdefined(stub.origin) || !isdefined(stub.buildablezone) || !isdefined(stub.buildablezone.pieces))
        { graph.complete = 0; continue; }
        node = spawnstruct(); node.stub = stub; node.shared = 0; node.ambiguous = 0;
        node.id = scripts\zm\_savequit_buildables_capture::table_id(stub);
        graph.nodes[graph.nodes.size] = node;
        if (!scripts\zm\_savequit_codec::text(scripts\zm\_savequit_json::str(node.id)) || !stub.equipname.size || !isarray(stub.buildablezone.pieces)) graph.complete = 0;
        pieces = stub.buildablezone.pieces;
        for (j = 0; j < pieces.size; j++)
        {
            if (!isdefined(pieces[j]) || !isdefined(pieces[j].modelname) || !isdefined(pieces[j].buildablename) || !pieces[j].modelname.size || !pieces[j].buildablename.size) graph.complete = 0;
            for (k = 0; k < j; k++) if (pieces[j] == pieces[k]) node.ambiguous = 1;
        }
    }
    for (i = 0; i < graph.nodes.size; i++)
        for (j = 0; j < i; j++)
        {
            a = graph.nodes[i]; b = graph.nodes[j];
            if (a.id == b.id || a.stub.buildablezone == b.stub.buildablezone)
            { a.ambiguous = 1; b.ambiguous = 1; }
            for (x = 0; x < a.stub.buildablezone.pieces.size; x++)
                for (y = 0; y < b.stub.buildablezone.pieces.size; y++)
                    if (a.stub.buildablezone.pieces[x] == b.stub.buildablezone.pieces[y])
                    { a.shared = 1; b.shared = 1; }
        }
    // Every vertex of any non-singleton component has an incident edge.
    return graph;
}

find(graph, id)
{
    for (i = 0; i < graph.nodes.size; i++) if (graph.nodes[i].id == id) return graph.nodes[i];
    return undefined;
}

reason(graph, node)
{
    if (!isdefined(node)) return "buildable-table:missing";
    if (!graph.complete || node.ambiguous) return "buildable-table:ambiguous";
    if (node.shared) return "buildable-table:shared-instances";
    return "";
}
