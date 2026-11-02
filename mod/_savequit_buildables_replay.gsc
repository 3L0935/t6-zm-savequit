// Stock replay, independent live tables only; TranZit turbine is map-scoped.
#include scripts\zm\_savequit_json;

callbacks(stub)
{
    if (!isdefined(stub.onuse) || stub.onuse != maps\mp\zombies\_zm_buildables::onuseplantobjectuts) return 0;
    if (getdvar("mapname") == "zm_transit" && stub.equipname == "turbine") return transit(stub);
    if (!isdefined(stub.buildablestruct) || isdefined(stub.buildablestruct.onuseplantobject)) return 0;
    if (isdefined(stub.custom_buildablestub_update_prompt) || isdefined(level.buildable_built_custom_func) || isdefined(level.buildable_build_custom_func)) return 0;
    pieces = stub.buildablezone.pieces;
    for (i = 0; i < pieces.size; i++)
        if (!safe_piece(pieces[i])) return 0;
    return 1;
}

// Only resolve loaded TranZit exports after the map check. Equality accepts
// same-path replacements by contract; it does not authenticate provenance.
transit(stub)
{
    if (getdvar("mapname") != "zm_transit" || stub.equipname != "turbine") return 0;
    if (!isdefined(stub.onbeginuse) || stub.onbeginuse != maps\mp\zombies\_zm_buildables::onbeginuseuts) return 0;
    if (!isdefined(stub.onenduse) || stub.onenduse != maps\mp\zombies\_zm_buildables::onenduseuts) return 0;
    if (!isdefined(stub.buildablestruct) || !isdefined(stub.buildablestruct.onuseplantobject)) return 0;
    if (isdefined(stub.buildablestruct.onbeginuse) || isdefined(stub.buildablestruct.onenduse) || isdefined(stub.custom_buildablestub_update_prompt)) return 0;
    if (!isdefined(level.buildable_build_custom_func) || !isdefined(level.buildable_built_custom_func)) return 0;
    plant = getfunction("maps/mp/zm_transit_buildables", "onuseplantobject_turbine");
    timed = getfunction("maps/mp/zm_transit", "buildable_build_custom_func");
    done = getfunction("maps/mp/zm_transit_sq", "builable_built_custom_func");
    if (!isdefined(plant) || plant != stub.buildablestruct.onuseplantobject) return 0;
    if (!isdefined(timed) || timed != level.buildable_build_custom_func) return 0;
    if (!isdefined(done) || done != level.buildable_built_custom_func) return 0;
    for (i = 0; i < stub.buildablezone.pieces.size; i++)
        if (!transit_piece(stub.buildablezone.pieces[i])) return 0;
    return 1;
}

transit_piece(piece)
{
    if (!isdefined(piece.buildable_slot) || !isdefined(piece.onpickup)) return 0;
    pickup = getfunction("maps/mp/zm_transit_buildables", "onpickup_common");
    if (!isdefined(pickup) || piece.onpickup != pickup) return 0;
    return !isdefined(piece.onunspawn) && !isdefined(piece.ondestroy);
}

// Read-only: refuse bus detach, owners and active builders before pickup.
transit_world(stub, player)
{
    solo = getplayers();
    if (solo.size != 1 || solo[0] != player) return 0;
    if (!isdefined(stub.target) || !isdefined(stub.model) || getent(stub.target, "targetname") != stub.model) return 0;
    if (!isdefined(level.zombie_include_buildables) || !isdefined(level.zombie_include_buildables["turbine"]) || level.zombie_include_buildables["turbine"] != stub.buildablestruct) return 0;
    if (!isdefined(level.turbine_buildable) || level.turbine_buildable != stub || !isdefined(stub.model)) return 0;
    if (isdefined(stub.build_start_time) || isdefined(stub.build_time) || isdefined(player.buildableaudio)) return 0;
    pieces = stub.buildablezone.pieces;
    if (pieces.size != 3) return 0;
    for (i = 0; i < pieces.size; i++)
    {
        piece = pieces[i];
        tag = "";
        if (piece.modelname == "p6_zm_buildable_turbine_fan") tag = "tag_part_03";
        if (piece.modelname == "p6_zm_buildable_turbine_rudder") tag = "tag_part_04";
        if (piece.modelname == "p6_zm_buildable_turbine_mannequin") tag = "tag_part_01";
        if (!tag.size || !isdefined(piece.part_name) || piece.part_name != tag || piece.buildablename != "turbine") return 0;
        for (j = 0; j < i; j++) if (pieces[j].modelname == piece.modelname) return 0;
        if (isdefined(piece.building) && piece.building) return 0;
        if (isdefined(piece.linked_to_bus) && piece.linked_to_bus) return 0;
        if (isdefined(piece.unitrigger) && isdefined(piece.unitrigger.link_parent)) return 0;
        if ((!isdefined(piece.built) || !piece.built) && isdefined(piece.piece_owner)) return 0;
    }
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
    if (getdvar("mapname") == "zm_transit" && stub.equipname == "turbine" && !transit_world(stub, player)) return "buildable-table:callback-unsupported";
    if (!isdefined(zone.buildable_slot) || !isdefined(zone.stub) || zone.stub != stub || !isdefined(zone.buildable_name) || zone.buildable_name != stub.equipname)
        return "buildable-table:ambiguous";
    if (!isdefined(level.zombie_buildables) || !isdefined(level.zombie_buildables[stub.equipname]) || !isdefined(level.zombie_buildables[stub.equipname].building))
        return "buildable-table:callback-unsupported";
    actual = scripts\zm\_savequit_buildables_capture::table(stub, scripts\zm\_savequit_buildables_capture::table_id(stub));
    if (at(actual, "state").value == "complete")
        if (!isdefined(stub.built) || !stub.built || !isdefined(zone.built) || !zone.built || !isdefined(level.buildables_built) || !isdefined(level.buildables_built[stub.equipname]) || !level.buildables_built[stub.equipname]) return "buildable-table:count-unreachable";
    if (at(actual, "state").value != "complete" && ((isdefined(stub.built) && stub.built) || (isdefined(zone.built) && zone.built) || (isdefined(level.buildables_built) && isdefined(level.buildables_built[stub.equipname]) && level.buildables_built[stub.equipname]))) return "buildable-table:count-unreachable";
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
    guard = protected_world(stub);
    counts = at(row, "counts"); zone = stub.buildablezone;
    for (i = 0; i < zone.pieces.size; i++)
    {
        piece = zone.pieces[i];
        wanted = at(counts, piece.modelname);
        if (!isdefined(wanted) || (isdefined(piece.built) && piece.built)) continue;
        if (!step(stub, piece, player)) return undefined;
    }
    actual = scripts\zm\_savequit_buildables_capture::table(stub, entry.node.id);
    if (!isdefined(actual) || !same_counts(at(actual, "counts"), counts) || at(actual, "state").value != at(row, "state").value) return failed();
    if (at(row, "state").value == "complete")
        if (!isdefined(stub.built) || !stub.built || !isdefined(zone.built) || !zone.built || !isdefined(level.buildables_built) || !isdefined(level.buildables_built[stub.equipname]) || !level.buildables_built[stub.equipname]) return failed();
    if (at(row, "state").value != "complete" && ((isdefined(stub.built) && stub.built) || (isdefined(zone.built) && zone.built) || (isdefined(level.buildables_built[stub.equipname]) && level.buildables_built[stub.equipname]))) return failed();
    if (!protected_equal(guard)) return failed();
    return 1;
}
// One stock dispatch unit. The public apply path still requires ready().
// The offline oracle instruments the extracted stock bodies, not this code.
// Runtime verifies observable state; tag appearance still needs device review.
step(stub, piece, player)
{
    zone = stub.buildablezone;
    if (!callbacks(stub)) return failed();
    guard = protected_world(stub);
    model = stub.model;
    own = frozen(stub);
    // Stock unspawns the ground model and trigger before adding the piece.
    if (!empty_slot(player, piece.buildable_slot)) return failed();
    player maps\mp\zombies\_zm_buildables::player_take_piece(piece);
    if (isdefined(piece.model) || isdefined(piece.unitrigger)) return failed();
    if (player maps\mp\zombies\_zm_buildables::player_get_buildable_piece(piece.buildable_slot) != piece) return failed();
    // C:1876-1877: player receiver, stock threaded timed hook.
    if (getdvar("mapname") == "zm_transit" && stub.equipname == "turbine")
        player thread [[level.buildable_build_custom_func]](stub);
    if (!callbacks(stub) || player maps\mp\zombies\_zm_buildables::player_get_buildable_piece(piece.buildable_slot) != piece) return failed();
    // C:2555-2566 also emits bomb_planted after the map plant hook.
    stub maps\mp\zombies\_zm_buildables::onuseplantobjectuts(player);
    if (!callbacks(stub) || player maps\mp\zombies\_zm_buildables::player_get_buildable_piece(piece.buildable_slot) != piece) return failed();
    complete = 1;
    for (i = 0; i < zone.pieces.size; i++)
        if (zone.pieces[i] != piece && (!isdefined(zone.pieces[i].built) || !zone.pieces[i].built)) complete = 0;
    // Stock dispatches completion on a thread. A wrapper observes its return,
    // delegates with the original player receiver, and never calls it twice.
    observing = complete && getdvar("mapname") == "zm_transit" && stub.equipname == "turbine";
    if (observing)
    {
        if (isdefined(player.sq_bench_completion)) return failed();
        ticket = spawnstruct(); ticket.fn = level.buildable_built_custom_func;
        ticket.zone = zone; ticket.done = 0;
        player.sq_bench_completion = ticket;
        level.buildable_built_custom_func = scripts\zm\_savequit_buildables_replay::completion;
    }
    player maps\mp\zombies\_zm_buildables::player_build(zone);
    if (observing)
    {
        for (tick = 0; tick < 20 && !ticket.done; tick++) wait 0.05;
        hook_ok = level.buildable_built_custom_func == scripts\zm\_savequit_buildables_replay::completion;
        if (hook_ok) level.buildable_built_custom_func = ticket.fn;
        player.sq_bench_completion = undefined;
        if (!hook_ok || !ticket.done) return failed();
    }
    if (!isdefined(piece.built) || !piece.built || isdefined(piece.model) || isdefined(piece.unitrigger)) return failed();
    if ((isdefined(piece.building) && piece.building) || !same(model, stub.model)) return failed();
    if (getdvar("mapname") == "zm_transit" && stub.equipname == "turbine" && (!isdefined(piece.piece_owner) || piece.piece_owner != player)) return failed();
    if (isdefined(level.sq_error) && level.sq_error.size) return failed();
    if (!step_unchanged(own, piece)) return failed();
    if (!completion_state(stub, complete) || !callbacks(stub) || !protected_equal(guard)) return failed();
    if (!empty_slot(player, piece.buildable_slot)) return failed();
    return 1;
}

completion_state(stub, complete)
{
    zone = stub.buildablezone;
    ledger = 0;
    if (isdefined(level.buildables_built) && isdefined(level.buildables_built[stub.equipname])) ledger = level.buildables_built[stub.equipname];
    stub_built = isdefined(stub.built) && stub.built;
    zone_built = isdefined(zone.built) && zone.built;
    return !!stub_built == !!complete && !!zone_built == !!complete && !!ledger == !!complete;
}

completion(zone)
{
    if (!isdefined(self.sq_bench_completion)) return;
    ticket = self.sq_bench_completion;
    if (ticket.zone != zone) return;
    self [[ticket.fn]](zone);
    ticket.done = 1;
}

same(a, b)
{
    if (!isdefined(a)) return !isdefined(b);
    return isdefined(b) && a == b;
}

// Freeze identities and all observable piece state before the irreversible
// phase. No entity is reconstructed or rolled back from this snapshot.
frozen(stub)
{
    snap = spawnstruct(); snap.stub = stub; snap.zone = stub.buildablezone;
    snap.definition = stub.buildablestruct; snap.model = stub.model;
    snap.built = stub.built; snap.zone_built = snap.zone.built;
    if (isdefined(level.buildables_built)) snap.ledger = level.buildables_built[stub.equipname];
    snap.pieces = [];
    for (i = 0; i < snap.zone.pieces.size; i++)
    {
        p = snap.zone.pieces[i]; item = spawnstruct();
        item.ref = p; item.model = p.model; item.trigger = p.unitrigger;
        item.built = p.built; item.building = p.building; item.owner = p.piece_owner;
        item.bus = p.linked_to_bus;
        if (isdefined(p.unitrigger)) item.parent = p.unitrigger.link_parent;
        item.buildable = p.buildablename;
        item.name = p.modelname; item.tag = p.part_name; item.slot = p.buildable_slot;
        snap.pieces[snap.pieces.size] = item;
    }
    return snap;
}

frozen_equal(snap)
{
    stub = snap.stub;
    if (stub.buildablezone != snap.zone || !same(stub.buildablestruct, snap.definition) || !same(stub.model, snap.model)) return 0;
    if (!same(stub.built, snap.built) || !same(snap.zone.built, snap.zone_built)) return 0;
    ledger = undefined;
    if (isdefined(level.buildables_built)) ledger = level.buildables_built[stub.equipname];
    if (!same(ledger, snap.ledger) || snap.zone.pieces.size != snap.pieces.size) return 0;
    for (i = 0; i < snap.pieces.size; i++)
    {
        item = snap.pieces[i]; p = snap.zone.pieces[i];
        if (!piece_equal(item, p)) return 0;
    }
    return 1;
}

piece_equal(item, p)
{
    if (p != item.ref || !same(p.model, item.model) || !same(p.unitrigger, item.trigger)) return 0;
    if (!same(p.built, item.built) || !same(p.building, item.building) || !same(p.piece_owner, item.owner)) return 0;
    if (!same(p.modelname, item.name) || !same(p.part_name, item.tag) || !same(p.buildable_slot, item.slot) || !same(p.buildablename, item.buildable)) return 0;
    if (!same(p.linked_to_bus, item.bus)) return 0;
    parent = undefined;
    if (isdefined(p.unitrigger)) parent = p.unitrigger.link_parent;
    return same(parent, item.parent);
}

step_unchanged(snap, piece)
{
    stub = snap.stub;
    if (stub.buildablezone != snap.zone || !same(stub.model, snap.model) || !same(stub.buildablestruct, snap.definition)) return 0;
    if (snap.zone.pieces.size != snap.pieces.size) return 0;
    for (i = 0; i < snap.pieces.size; i++)
    {
        item = snap.pieces[i]; p = snap.zone.pieces[i];
        if (p != item.ref) return 0;
        if (p != piece && !piece_equal(item, p)) return 0;
        if (p == piece && (!same(p.modelname, item.name) || !same(p.part_name, item.tag) || !same(p.buildable_slot, item.slot) || !same(p.buildablename, item.buildable))) return 0;
    }
    return 1;
}

protected_world(stub)
{
    guard = spawnstruct(); guard.neighbours = [];
    // Maxis turbine one-shot is deliberately excluded: stock owns that flag.
    guard.jetgun = level.sq_jetgun_built; guard.vox = level.rich_jetgun_vox_played;
    guard.bus = level.the_bus; guard.quest = level.sq_buildable;
    if (isdefined(level.buildable_stubs))
        for (i = 0; i < level.buildable_stubs.size; i++)
            if (level.buildable_stubs[i] != stub)
                guard.neighbours[guard.neighbours.size] = frozen(level.buildable_stubs[i]);
    return guard;
}

protected_equal(guard)
{
    if (!same(guard.jetgun, level.sq_jetgun_built) || !same(guard.vox, level.rich_jetgun_vox_played)) return 0;
    if (!same(guard.bus, level.the_bus) || !same(guard.quest, level.sq_buildable)) return 0;
    for (i = 0; i < guard.neighbours.size; i++)
        if (!frozen_equal(guard.neighbours[i])) return 0;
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
