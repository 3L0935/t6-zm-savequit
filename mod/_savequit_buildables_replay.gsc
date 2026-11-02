// Count-only stock replay, independent live tables only.
#include scripts\zm\_savequit_json;

callbacks(stub)
{
    if (!isdefined(stub.onuse)) return 0;
    if (transit(stub)) return 1;
    if (stub.onuse != maps\mp\zombies\_zm_buildables::onuseplantobjectuts) return 0;
    if (!isdefined(stub.buildablestruct) || isdefined(stub.buildablestruct.onuseplantobject)) return 0;
    if (isdefined(stub.custom_buildablestub_update_prompt) || isdefined(level.buildable_built_custom_func) || isdefined(level.buildable_build_custom_func)) return 0;
    pieces = stub.buildablezone.pieces;
    for (i = 0; i < pieces.size; i++)
        if (!safe_piece(pieces[i])) return 0;
    return 1;
}

// TranZit turbine bench: the only map-scoped route in this module.
//
// Resolution happens only after the mapname check, so no TranZit script is
// touched on another map, and every identity is proven by exact equality with
// the live hook. Provenance is not observable through getfunction (a same-path
// replacement is indistinguishable, documented as an accepted limit in
// research/buildables.md, "Identity gate, amended 2026-11-02"); equality with
// the installed hook is the whole gate. A failed or differing resolution keeps
// the callback-unsupported refusal.
transit(stub)
{
    if (getdvar("mapname") != "zm_transit") return 0;
    if (!isdefined(stub.equipname) || stub.equipname != "turbine") return 0;
    if (!isdefined(stub.buildablestruct) || !isdefined(stub.buildablestruct.onuseplantobject)) return 0;
    plant = getfunction("maps/mp/zm_transit_buildables", "onuseplantobject_turbine");
    if (!isdefined(plant) || plant != stub.buildablestruct.onuseplantobject) return 0;
    if (!isdefined(level.buildable_build_custom_func)) return 0;
    timed = getfunction("maps/mp/zm_transit", "buildable_build_custom_func");
    if (!isdefined(timed) || timed != level.buildable_build_custom_func) return 0;
    if (isdefined(level.buildable_built_custom_func))
    {
        done = getfunction("maps/mp/zm_transit_sq", "builable_built_custom_func");
        if (!isdefined(done) || done != level.buildable_built_custom_func) return 0;
    }
    if (isdefined(stub.custom_buildablestub_update_prompt)) return 0;
    pieces = stub.buildablezone.pieces;
    for (i = 0; i < pieces.size; i++)
        if (!transit_piece(pieces[i])) return 0;
    return 1;
}

// The map installs onpickup_common on every TranZit piece; the stock pickup
// builtin invokes it, so this route only has to prove it is that export.
transit_piece(piece)
{
    if (!isdefined(piece.buildable_slot)) return 0;
    if (isdefined(piece.onpickup))
    {
        pickup = getfunction("maps/mp/zm_transit_buildables", "onpickup_common");
        if (!isdefined(pickup) || piece.onpickup != pickup) return 0;
    }
    return !isdefined(piece.onunspawn) && !isdefined(piece.ondestroy);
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
    // The turbine plant hook starts the one-shot Maxis dialogue once the last
    // piece lands with power off. The save does not represent quest state, so
    // the replay suppresses that one-shot instead of refusing the bench; the
    // quest itself does not advance.
    if (isdefined(stub.buildablestruct) && isdefined(stub.buildablestruct.onuseplantobject))
        level.maxis_turbine_vox_played = 1;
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
        // The map hook carries self: stock syntax `self [[ hook ]]( args )`.
        if (isdefined(stub.buildablestruct) && isdefined(stub.buildablestruct.onuseplantobject))
            stub [[stub.buildablestruct.onuseplantobject]](player);
        else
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
