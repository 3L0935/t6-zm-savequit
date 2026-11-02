// Count-only stock replay, independent live tables only.
#include scripts\zm\_savequit_json;

callbacks(stub)
{
    if (!isdefined(stub.onuse) || stub.onuse != maps\mp\zombies\_zm_buildables::onuseplantobjectuts) return 0;
    if (!isdefined(stub.buildablestruct) || isdefined(stub.buildablestruct.onuseplantobject)) return 0;
    if (isdefined(stub.custom_buildablestub_update_prompt) || isdefined(level.buildable_built_custom_func) || isdefined(level.buildable_build_custom_func)) return 0;
    pieces = stub.buildablezone.pieces;
    for (i = 0; i < pieces.size; i++)
        if (!safe_piece(pieces[i])) return 0;
    return 1;
}

safe_piece(piece)
{
    if (!isdefined(piece.buildable_slot)) return 0;
    if (isdefined(piece.onpickup) && piece.onpickup != maps\mp\zombies\_zm_buildables::onpickuputs) return 0;
    return !isdefined(piece.onunspawn) && !isdefined(piece.ondestroy);
}

empty_slot(player, slot)
{
    return !isdefined(player maps\mp\zombies\_zm_buildables::player_get_buildable_piece(slot));
}

ready(stub, row, player)
{
    if (!isdefined(scripts\zm\_savequit_buildables_preflight::check(stub, row))) return "buildable-table:count-unreachable";
    if (!callbacks(stub)) return "buildable-table:callback-unsupported";
    zone = stub.buildablezone;
    if (!isdefined(zone.buildable_slot) || !isdefined(zone.stub) || zone.stub != stub || !isdefined(zone.buildable_name) || zone.buildable_name != stub.equipname)
        return "buildable-table:ambiguous";
    if (!isdefined(level.zombie_buildables) || !isdefined(level.zombie_buildables[stub.equipname]) || !isdefined(level.zombie_buildables[stub.equipname].building))
        return "buildable-table:callback-unsupported";
    actual = scripts\zm\_savequit_buildables_capture::table(stub, scripts\zm\_savequit_buildables_capture::table_id(stub));
    if (at(actual, "state").value == "complete")
        if (!isdefined(stub.built) || !stub.built || !isdefined(zone.built) || !zone.built || !isdefined(level.buildables_built) || !isdefined(level.buildables_built[stub.equipname]) || !level.buildables_built[stub.equipname]) return "buildable-table:count-unreachable";
    if (at(actual, "state").value != "complete" && ((isdefined(stub.built) && stub.built) || (isdefined(zone.built) && zone.built))) return "buildable-table:count-unreachable";
    for (i = 0; i < zone.pieces.size; i++)
    {
        piece = zone.pieces[i];
        wanted = at(at(row, "counts"), piece.modelname);
        if (isdefined(wanted) && (!isdefined(piece.built) || !piece.built))
        {
            // A single stock add marks an entire model group but unspawns only
            // its held object. Do not leave additional ground instances behind.
            matches = 0;
            for (j = 0; j < zone.pieces.size; j++)
                if (zone.pieces[j].modelname == piece.modelname) matches++;
            if (matches > 1 || !isdefined(piece.model) || !isdefined(piece.unitrigger)) return "buildable-table:count-unreachable";
        }
        if (piece.buildable_slot != zone.buildable_slot || !empty_slot(player, piece.buildable_slot)) return "buildable-table:carried-unsupported";
    }
    return "";
}

apply(entry, player)
{
    stub = entry.node.stub; row = entry.row;
    if (ready(stub, row, player).size) return failed();
    counts = at(row, "counts"); zone = stub.buildablezone;
    for (i = 0; i < zone.pieces.size; i++)
    {
        piece = zone.pieces[i];
        wanted = at(counts, piece.modelname);
        if (!isdefined(wanted) || (isdefined(piece.built) && piece.built)) continue;
        // Stock unspawns the ground model and trigger before adding the piece.
        if (!empty_slot(player, piece.buildable_slot)) return failed();
        player maps\mp\zombies\_zm_buildables::player_take_piece(piece);
        if (isdefined(piece.model) || isdefined(piece.unitrigger)) return failed();
        if (player maps\mp\zombies\_zm_buildables::player_get_buildable_piece(piece.buildable_slot) != piece) return failed();
        stub maps\mp\zombies\_zm_buildables::onuseplantobjectuts(player);
        player maps\mp\zombies\_zm_buildables::player_build(zone);
        if (!empty_slot(player, piece.buildable_slot)) return failed();
    }
    actual = scripts\zm\_savequit_buildables_capture::table(stub, entry.node.id);
    if (!isdefined(actual) || !same_counts(at(actual, "counts"), counts) || at(actual, "state").value != at(row, "state").value) return failed();
    if (at(row, "state").value == "complete")
        if (!isdefined(stub.built) || !stub.built || !isdefined(zone.built) || !zone.built || !isdefined(level.buildables_built) || !isdefined(level.buildables_built[stub.equipname]) || !level.buildables_built[stub.equipname]) return failed();
    return 1;
}

failed()
{
    return fail("buildable-table:replay-failed");
}

same_counts(a, b)
{
    if (a.keys.size != b.keys.size) return 0;
    for (i = 0; i < a.keys.size; i++)
    {
        other = at(b, a.keys[i]);
        if (!isdefined(other) || other.value != a.items[i].value) return 0;
    }
    return 1;
}
