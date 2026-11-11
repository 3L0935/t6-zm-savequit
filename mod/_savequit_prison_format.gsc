// Mob of the Dead (zm_prison): the ONE declaration of the afterlife row, the
// `prison.perk_shockbox` power model, and the names and player sentences of
// every Mob refusal.
//
// Design (read in place, not restated): research/prison-afterlife.md (revision
// a4682f7, task t_7837a3b6), §5.2 (power data), §6 (names and sentences), §8
// (row and model). Capture, validation, replay and the offline tests all go
// through the builders and parsers below.
//
//   afterlife row (schema v9, type optional_afterlife):
//     null | { "forever_solo": 0|1, "round_offset": n, "deaths": n }
//
//   power envelope:
//     { "model": "prison.perk_shockbox", "version": 1,
//       "data": { "iteration": n >= 1,
//                 "boxes": { <the five perk ids, perk_ids() order>: 0|1 },
//                 "others": [ <lit non-perk ids, other_ids() order> ] } }
//
// No ghost field exists anywhere: a ghost is never saved (design §3).

// --- names (design §6) -------------------------------------------------------

ghost_label() { return "refuse:prison-afterlife-ghost"; }
unobservable_label() { return "refuse:prison-afterlife-unobservable"; }
final_flight_label() { return "refuse:prison-final-flight"; }
trip_label() { return "refuse:prison-trip-in-progress"; }
reward_label() { return "refuse:prison-trip-reward-pending"; }
power_unobservable_label() { return "refuse:prison-power-unobservable"; }
cap_mismatch_label() { return "refuse:prison-afterlife-cap-mismatch"; }
legacy_ghost_label() { return "refuse:prison-afterlife-legacy-ghost"; }
bad_shape_label() { return "refuse:prison-afterlife-bad-shape"; }
live_not_settled_label() { return "refuse:prison-afterlife-live-not-settled"; }
machines_label() { return "refuse:prison-machines-inconsistent"; }
lives_readback_label() { return "restore: prison lives readback"; }
power_readback_label() { return "restore: prison perk power readback"; }

// The HUD sentence of a Mob refusal, "" for any other label. Capture refusals
// return the reason appended to "ROUND N NOT SAVED" (_savequit_panel::
// confirmation); restore refusals and terminal failures return the whole line
// the refused-resume panel shows next to the name.
sentence(label)
{
    if (!isdefined(label)) return "";
    if (label == unobservable_label()) return "AFTERLIFE STATE UNREADABLE";
    if (label == ghost_label()) return "IN AFTERLIFE";
    if (label == final_flight_label()) return "FINAL BATTLE, GAME ENDING";
    if (label == trip_label()) return "PLANE TRIP IN PROGRESS";
    if (label == reward_label()) return "TRIP REWARD PENDING";
    if (label == power_unobservable_label()) return "PERK POWER UNREADABLE";
    if (label == cap_mismatch_label()) return "RESUME REFUSED: SAVE MADE IN ANOTHER PLAYER MODE";
    if (label == legacy_ghost_label()) return "RESUME REFUSED: SAVE TAKEN IN AFTERLIFE";
    if (label == bad_shape_label()) return "RESUME REFUSED: AFTERLIFE DATA INVALID";
    if (label == live_not_settled_label()) return "RESUME REFUSED: AFTERLIFE STILL ACTIVE";
    if (label == machines_label()) return "RESUME REFUSED: PERK POWER DATA INVALID";
    if (label == lives_readback_label()) return "RESUME FAILED: AFTERLIFE COUNT NOT RESTORED";
    if (label == power_readback_label()) return "RESUME FAILED: PERK POWER NOT RESTORED";
    return "";
}

// "<name>: <sentence>": what level.sq_error carries for a restore refusal or a
// terminal failure, so the log keeps the name and the panel shows the line.
named(label)
{
    return label + ": " + sentence(label);
}

// --- perk shockboxes (design §5.1) -------------------------------------------

model() { return "prison.perk_shockbox"; }

// The five perk boxes: targetname afterlife_interact, script_noteworthy
// perk_afterlife_trigger, keyed by script_string (E/ mapents, design §5.1).
perk_ids()
{
    out = [];
    out[0] = "sleight_on";
    out[1] = "electric_cherry_on";
    out[2] = "deadshot_on";
    out[3] = "doubletap_on";
    out[4] = "juggernog_on";
    return out;
}

// The vending trigger target each perk box powers, same order as perk_ids()
// (C/zombies/_zm_perks.gsc:984,1215,1253,1329;
// _zm_perk_electric_cherry.gsc:78).
vending_targets()
{
    out = [];
    out[0] = "vending_sleight";
    out[1] = "vending_electriccherry";
    out[2] = "vending_deadshot";
    out[3] = "vending_doubletap";
    out[4] = "vending_jugg";
    return out;
}

// The eight non-perk, non-door shockboxes (gondola, laundry, tower, intro and
// cells, docks panel), sorted: `others` is written and parsed in this order.
// The three door boxes are not here: their state is the door's
// (refuse:prison-special-gate, design §7).
other_ids()
{
    out = [];
    out[0] = "cable_puzzle_gate_afterlife";
    out[1] = "cell_1_powerup_activate";
    out[2] = "cell_2_powerup_activate";
    out[3] = "gondola_powered_on_docks";
    out[4] = "gondola_powered_on_roof";
    out[5] = "intro_powerup_activate";
    out[6] = "laundry_power_switch_afterlife";
    out[7] = "tower_trap_upgraded";
    return out;
}

box_off_model() { return "p6_zm_al_shock_box_off"; }
box_on_model() { return "p6_zm_al_shock_box_on"; }

index_in(list, name)
{
    if (!isdefined(name)) return -1;
    for (i = 0; i < list.size; i++)
        if (list[i] == name) return i;
    return -1;
}

// Builder. boxes: five 0/1 in perk_ids() order; others: ids already in
// other_ids() order.
build_power(iteration, boxes, others)
{
    ids = perk_ids();
    box_node = scripts\zm\_savequit_json::obj();
    for (i = 0; i < ids.size; i++)
        scripts\zm\_savequit_json::put(box_node, ids[i], scripts\zm\_savequit_json::num(boxes[i]));
    other_node = scripts\zm\_savequit_json::arr();
    for (i = 0; i < others.size; i++)
        scripts\zm\_savequit_json::push(other_node, scripts\zm\_savequit_json::str(others[i]));
    data = scripts\zm\_savequit_json::obj();
    scripts\zm\_savequit_json::put(data, "iteration", scripts\zm\_savequit_json::num(iteration));
    scripts\zm\_savequit_json::put(data, "boxes", box_node);
    scripts\zm\_savequit_json::put(data, "others", other_node);
    out = scripts\zm\_savequit_json::obj();
    scripts\zm\_savequit_json::put(out, "model", scripts\zm\_savequit_json::str(model()));
    scripts\zm\_savequit_json::put(out, "version", scripts\zm\_savequit_json::num(1));
    scripts\zm\_savequit_json::put(out, "data", data);
    return out;
}

// A v6-v8 Mob envelope: `{}` or the generic switch (design §6, omission
// prison:machines-unobserved). Anything else is ours or invalid.
is_legacy_power(node)
{
    if (!isdefined(node) || node.kind != "object") return 0;
    if (!node.keys.size) return 1;
    return scripts\zm\_savequit_power::is_generic(node);
}

// Strict parser (V6). Returns { iteration, boxes (five 0/1, perk_ids()
// order), others (ids) } or undefined with level.sq_error = the V6 name and
// the broken rule. Read-only.
parse_power(node)
{
    if (!isdefined(node) || node.kind != "object" || node.keys.size != 3) return bad_power("envelope");
    m = scripts\zm\_savequit_json::at(node, "model");
    if (!isdefined(m) || m.kind != "string" || m.value != model()) return bad_power("model");
    revision = scripts\zm\_savequit_json::at(node, "version");
    if (!isdefined(revision) || revision.kind != "number" || revision.value != "1") return bad_power("version");
    data = scripts\zm\_savequit_json::at(node, "data");
    if (!isdefined(data) || data.kind != "object" || data.keys.size != 3) return bad_power("data keys");
    n = scripts\zm\_savequit_json::at(data, "iteration");
    if (!isdefined(n) || !scripts\zm\_savequit_codec::natural(n) || int(n.value) < 1) return bad_power("iteration");
    iteration = int(n.value);
    box_node = scripts\zm\_savequit_json::at(data, "boxes");
    ids = perk_ids();
    if (!isdefined(box_node) || box_node.kind != "object" || box_node.keys.size != ids.size) return bad_power("box set");
    boxes = [];
    for (i = 0; i < ids.size; i++)
    {
        v = scripts\zm\_savequit_json::at(box_node, ids[i]);
        if (!isdefined(v)) return bad_power("box set");
        if (v.kind != "number" || (v.value != "0" && v.value != "1")) return bad_power("box value " + ids[i]);
        boxes[i] = int(v.value);
        // After the bridge return every perk box is lit (design §5.4).
        if (iteration >= 2 && boxes[i] != 1) return bad_power("box " + ids[i] + " off at iteration " + iteration);
    }
    other_node = scripts\zm\_savequit_json::at(data, "others");
    if (!isdefined(other_node) || other_node.kind != "array") return bad_power("others");
    known = other_ids();
    others = [];
    last = -1;
    for (i = 0; i < other_node.items.size; i++)
    {
        item = other_node.items[i];
        if (item.kind != "string") return bad_power("other type");
        pos = index_in(known, item.value);
        if (pos < 0) return bad_power("other id " + item.value);
        if (pos <= last) return bad_power("other order " + item.value);
        last = pos;
        others[others.size] = item.value;
    }
    out = spawnstruct();
    out.iteration = iteration;
    out.boxes = boxes;
    out.others = others;
    return out;
}

bad_power(rule)
{
    level.sq_error = named(machines_label()) + " (" + rule + ")";
    return undefined;
}

// --- afterlife row (design §8) -----------------------------------------------

build_afterlife(forever_solo, round_offset, deaths)
{
    out = scripts\zm\_savequit_json::obj();
    scripts\zm\_savequit_json::put(out, "forever_solo", scripts\zm\_savequit_json::num(forever_solo));
    scripts\zm\_savequit_json::put(out, "round_offset", scripts\zm\_savequit_json::num(round_offset));
    scripts\zm\_savequit_json::put(out, "deaths", scripts\zm\_savequit_json::num(deaths));
    return out;
}

// Strict parser (V3). node: the decoded row, already known non-null. Returns
// { forever_solo, round_offset, deaths } or undefined with level.sq_error =
// the V3 name and the broken rule. `round` is the saved round.
parse_afterlife(node, round)
{
    if (!isdefined(node) || node.kind != "object") return bad_afterlife("not an object");
    // `{}` and every withdrawn ghost key (state, ghost, mana...) land here.
    if (node.keys.size != 3) return bad_afterlife("keys");
    solo = scripts\zm\_savequit_json::at(node, "forever_solo");
    offset = scripts\zm\_savequit_json::at(node, "round_offset");
    deaths = scripts\zm\_savequit_json::at(node, "deaths");
    if (!isdefined(solo) || !isdefined(offset) || !isdefined(deaths)) return bad_afterlife("keys");
    if (solo.kind != "number" || (solo.value != "0" && solo.value != "1")) return bad_afterlife("forever_solo");
    if (!scripts\zm\_savequit_codec::natural(offset)) return bad_afterlife("round_offset");
    if (int(offset.value) >= round) return bad_afterlife("round_offset");
    if (!scripts\zm\_savequit_codec::natural(deaths)) return bad_afterlife("deaths");
    out = spawnstruct();
    out.forever_solo = int(solo.value);
    out.round_offset = int(offset.value);
    out.deaths = int(deaths.value);
    return out;
}

bad_afterlife(rule)
{
    level.sq_error = named(bad_shape_label()) + " (" + rule + ")";
    return undefined;
}
