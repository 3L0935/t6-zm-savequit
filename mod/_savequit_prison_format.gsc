// Mob of the Dead (zm_prison): the ONE declaration of the afterlife row, the
// `perk` and `quest` parts of the `prison.world` power model, and the names
// and player sentences of every Mob afterlife and quest refusal (the quest
// part is at the end of this file, research/prison-quest.md §5).
//
// Design (read in place, not restated): research/prison-afterlife.md (revision
// a4682f7, task t_7837a3b6), §5.2 (power data), §6 (names and sentences), §8
// (row and model). Capture, validation, replay and the offline tests all go
// through the builders and parsers below.
//
//   afterlife row (schema v9, type optional_afterlife):
//     null | { "forever_solo": 0|1, "round_offset": n, "deaths": n }
//
//   `perk` part of the power envelope `prison.world` v1, whose envelope and
//   data keys {perk, craft} are _savequit_prison_world's (research/
//   prison-craftables.md §9.1: this is AL §5's data, unchanged, renamed into
//   the shared Mob model):
//     { "iteration": n >= 1,
//       "boxes": { <the five perk ids, perk_ids() order>: 0|1 },
//       "others": [ <lit non-perk ids, other_ids() order> ] }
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
    return quest_sentence(label);
}

// "<name>: <sentence>": what level.sq_error carries for a restore refusal or a
// terminal failure, so the log keeps the name and the panel shows the line.
named(label)
{
    return label + ": " + sentence(label);
}

// --- perk shockboxes (design §5.1) -------------------------------------------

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

// Builder of the `perk` node (_savequit_prison_world::build puts it in the
// envelope). boxes: five 0/1 in perk_ids() order; others: ids already in
// other_ids() order.
build_perk(iteration, boxes, others)
{
    ids = perk_ids();
    box_node = scripts\zm\_savequit_json::obj();
    for (i = 0; i < ids.size; i++)
        scripts\zm\_savequit_json::put(box_node, ids[i], scripts\zm\_savequit_json::num(boxes[i]));
    other_node = scripts\zm\_savequit_json::arr();
    for (i = 0; i < others.size; i++)
        scripts\zm\_savequit_json::push(other_node, scripts\zm\_savequit_json::str(others[i]));
    out = scripts\zm\_savequit_json::obj();
    scripts\zm\_savequit_json::put(out, "iteration", scripts\zm\_savequit_json::num(iteration));
    scripts\zm\_savequit_json::put(out, "boxes", box_node);
    scripts\zm\_savequit_json::put(out, "others", other_node);
    return out;
}

// Strict parser (V6) of the `perk` node of a prison.world envelope whose data
// is exactly {perk, craft} (_savequit_prison_world::broken_rule). Returns
// { iteration, boxes (five 0/1, perk_ids() order), others (ids) } or
// undefined with level.sq_error = the V6 name and the broken rule. Read-only.
parse_power(node)
{
    rule = scripts\zm\_savequit_prison_world::broken_rule(node, 0);
    if (rule.size) return bad_power("world " + rule);
    data = scripts\zm\_savequit_json::at(scripts\zm\_savequit_json::at(node, "data"), "perk");
    if (data.kind != "object" || data.keys.size != 3) return bad_power("perk keys");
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

// --- quest part (research/prison-quest.md §5) --------------------------------
//
//   `quest` part of prison.world v2 (_savequit_prison_world declares the
//   envelope and its data keys {perk, craft, quest}):
//     { "generator": 0..3,
//       "wolves": "<three digits 0-6, level.soul_catchers index order>",
//       "gondola": 0 | 1 | 2,
//       "brutus": [ round_count, last_spawn_round, next_round ] }
//
// generator: level.n_generator_panels_active (P/zm_alcatraz_sq.gsc:956,1007).
// wolves: souls_received of each soul catcher (P/zm_alcatraz_weap_quest.gsc:
// 42,311), 6 = charged. gondola: 0 not powered, 1 powered and at the roof,
// 2 powered and at the docks (P/zm_alcatraz_travel.gsc:24,81-94,431-440).
// brutus: level.brutus_round_count, level.brutus_last_spawn_round,
// level.next_brutus_round (P/zombies/_zm_ai_brutus.gsc:76-77,478-488,759-785).

quest_unobservable_label() { return "refuse:prison-quest-unobservable"; }
quest_in_motion_label() { return "refuse:prison-quest-in-motion"; }
brutus_alive_label() { return "refuse:prison-brutus-alive"; }
quest_bad_shape_label() { return "refuse:prison-quest-bad-shape"; }
quest_not_fresh_label() { return "refuse:prison-quest-live-not-fresh"; }
quest_readback_label() { return "restore: prison quest readback"; }

quest_sentence(label)
{
    if (label == quest_unobservable_label()) return "QUEST STATE UNREADABLE";
    if (label == quest_in_motion_label()) return "QUEST STEP IN PROGRESS";
    if (label == brutus_alive_label()) return "BRUTUS STILL ALIVE";
    if (label == quest_bad_shape_label()) return "RESUME REFUSED: QUEST DATA INVALID";
    if (label == quest_not_fresh_label()) return "RESUME REFUSED: MAP QUEST ALREADY STARTED";
    if (label == quest_readback_label()) return "RESUME FAILED: QUEST STATE NOT RESTORED";
    return "";
}

quest_keys()
{
    out = [];
    out[0] = "generator";
    out[1] = "wolves";
    out[2] = "gondola";
    out[3] = "brutus";
    return out;
}

generator_panels() { return 3; }
wolf_count() { return 3; }
wolf_charged() { return 6; }
gondola_off() { return 0; }
gondola_roof() { return 1; }
gondola_docks() { return 2; }

// "roof" or "docks" for a powered gondola value, undefined otherwise.
gondola_location(value)
{
    if (value == gondola_roof()) return "roof";
    if (value == gondola_docks()) return "docks";
    return undefined;
}

// Builder. wolves: three ints 0-6 in level.soul_catchers order; brutus: a
// struct { round_count, last_round, next_round }.
build_quest(generator, wolves, gondola, brutus)
{
    digits = "";
    for (i = 0; i < wolves.size; i++) digits = digits + wolves[i];
    b = scripts\zm\_savequit_json::arr();
    scripts\zm\_savequit_json::push(b, scripts\zm\_savequit_json::num(brutus.round_count));
    scripts\zm\_savequit_json::push(b, scripts\zm\_savequit_json::num(brutus.last_round));
    scripts\zm\_savequit_json::push(b, scripts\zm\_savequit_json::num(brutus.next_round));
    out = scripts\zm\_savequit_json::obj();
    scripts\zm\_savequit_json::put(out, "generator", scripts\zm\_savequit_json::num(generator));
    scripts\zm\_savequit_json::put(out, "wolves", scripts\zm\_savequit_json::str(digits));
    scripts\zm\_savequit_json::put(out, "gondola", scripts\zm\_savequit_json::num(gondola));
    scripts\zm\_savequit_json::put(out, "brutus", b);
    return out;
}

// Strict parser of the `quest` node of a v2 world. `round` is the saved
// round. Returns { generator, wolves (three ints), gondola, brutus
// { round_count, last_round, next_round } } or undefined with level.sq_error =
// the bad-shape name and the broken rule. Read-only.
parse_quest(node, round)
{
    if (!isdefined(node) || node.kind != "object") return bad_quest("not an object");
    want = quest_keys();
    if (node.keys.size != want.size) return bad_quest("keys");
    for (i = 0; i < want.size; i++)
        if (!isdefined(scripts\zm\_savequit_json::at(node, want[i]))) return bad_quest("keys");
    g = scripts\zm\_savequit_json::at(node, "generator");
    if (!scripts\zm\_savequit_codec::natural(g) || int(g.value) > generator_panels()) return bad_quest("generator");
    w = scripts\zm\_savequit_json::at(node, "wolves");
    if (w.kind != "string" || w.value.size != wolf_count()) return bad_quest("wolves");
    wolves = [];
    for (i = 0; i < wolf_count(); i++)
    {
        c = getsubstr(w.value, i, i + 1);
        v = index_in(wolf_digits(), c);
        if (v < 0) return bad_quest("wolves");
        wolves[i] = v;
    }
    gondola = scripts\zm\_savequit_json::at(node, "gondola");
    if (!scripts\zm\_savequit_codec::natural(gondola) || int(gondola.value) > gondola_docks()) return bad_quest("gondola");
    b = scripts\zm\_savequit_json::at(node, "brutus");
    if (b.kind != "array" || b.items.size != 3) return bad_quest("brutus");
    for (i = 0; i < 3; i++)
        if (!scripts\zm\_savequit_codec::natural(b.items[i])) return bad_quest("brutus");
    brutus = spawnstruct();
    brutus.round_count = int(b.items[0].value);
    brutus.last_round = int(b.items[1].value);
    brutus.next_round = int(b.items[2].value);
    // _zm_ai_brutus.gsc:478-488: the count and the last round move together.
    if ((brutus.round_count == 0) != (brutus.last_round == 0)) return bad_quest("brutus count");
    if (brutus.last_round > round) return bad_quest("brutus last round");
    if (brutus.next_round < 1) return bad_quest("brutus next round");
    out = spawnstruct();
    out.generator = int(g.value);
    out.wolves = wolves;
    out.gondola = int(gondola.value);
    out.brutus = brutus;
    return out;
}

wolf_digits()
{
    out = [];
    for (i = 0; i <= wolf_charged(); i++) out[i] = "" + i;
    return out;
}

bad_quest(rule)
{
    level.sq_error = named(quest_bad_shape_label()) + " (" + rule + ")";
    return undefined;
}
