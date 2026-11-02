#include scripts\zm\_savequit_json;

prepare(plan, carried, player)
{
    for (i = 0; i < carried.items.size; i++)
    {
        row = carried.items[i]; slot = at(row, "slot").value;
        candidate = undefined; candidates = []; safe_memberships = 1;
        graph = plan.buildable_graph;
        if (graph.complete)
            for (j = 0; j < graph.nodes.size; j++)
            {
                node = graph.nodes[j];
                pieces = node.stub.buildablezone.pieces;
                for (k = 0; k < pieces.size; k++)
                {
                    piece = pieces[k];
                    if (piece.modelname != at(row, "model").value || piece.buildablename != at(row, "buildable").value) continue;
                    if (!isdefined(piece.buildable_slot) || "" + piece.buildable_slot != slot) continue;
                    if (isdefined(piece.built) && piece.built) continue;
                    // Resolve identity across the full graph before excluding memberships.
                    seen = 0;
                    for (m = 0; m < candidates.size; m++)
                        if (candidates[m] == piece) seen = 1;
                    if (!seen) candidates[candidates.size] = piece;
                    if (scripts\zm\_savequit_buildables_graph::reason(graph, node).size) safe_memberships = 0;
                }
            }
        allowed = graph.complete && candidates.size == 1 && safe_memberships;
        if (allowed)
        {
            candidate = candidates[0];
            if (!isdefined(candidate.model) || !isdefined(candidate.unitrigger) || !scripts\zm\_savequit_buildables_replay::safe_piece(candidate) || !scripts\zm\_savequit_buildables_replay::empty_slot(player, candidate.buildable_slot)) allowed = 0;
            for (j = 0; j < plan.buildable_tables.size; j++)
            {
                entry = plan.buildable_tables[j];
                count = at(at(entry.row, "counts"), candidate.modelname);
                if (entry.node.stub.equipname == candidate.buildablename && isdefined(count)) allowed = 0;
            }
            if (candidate.buildablename == "powerswitch") allowed = 0;
        }
        if (!allowed)
        {
            scripts\zm\_savequit_buildables_plan::note(plan, "buildable-table:carried-unsupported", slot);
            continue;
        }
        entry = spawnstruct(); entry.piece = candidate; entry.slot = slot;
        plan.buildable_carried[plan.buildable_carried.size] = entry;
    }
}

apply(plan, player)
{
    for (i = 0; i < plan.buildable_carried.size; i++)
    {
        entry = plan.buildable_carried[i]; piece = entry.piece;
        if (!scripts\zm\_savequit_buildables_replay::safe_piece(piece) || (isdefined(piece.built) && piece.built) || !scripts\zm\_savequit_buildables_replay::empty_slot(player, piece.buildable_slot))
            return scripts\zm\_savequit_buildables_replay::failed();
        player maps\mp\zombies\_zm_buildables::player_take_piece(piece);
        if (isdefined(piece.model) || isdefined(piece.unitrigger) || player maps\mp\zombies\_zm_buildables::player_get_buildable_piece(piece.buildable_slot) != piece)
            return scripts\zm\_savequit_buildables_replay::failed();
    }
    return 1;
}
