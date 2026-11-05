// Die Rise perk machines: which perk rides which elevator.
//
// Stock facts (PC x86 GSC, research/die-rise-step2-design.md Q2/Q2bis):
//   - init_elevator_perks draws the layout into level.random_perk_structs
//     before the machines exist; index 0 is the forced Quick Revive struct, the
//     green and blue anchors are shuffled within their own building
//     (zm_highrise_elevators.gsc:740-837);
//   - _zm_perks::perk_machine_spawn_init spawns, per anchor, a use trigger at
//     origin + (0,0,30), the machine at the anchor origin/angles, a bump trigger
//     and a clip (_zm_perks.gsc:2842-2913);
//   - random_elevator_perks, after the blackscreen, resolves each machine's
//     elevator through get_perk_elevator, links trigger/bump/machine and sets
//     perks_ready (zm_highrise_elevators.gsc:840-912, 964-985).
// This file owns the Die Rise names; the relocation itself is the map-agnostic
// _savequit_anchor_layout module.

// Machine targetname per perk id (_zm_perks.gsc:2935-3038).
vending(perk)
{
    if (perk == "specialty_quickrevive") return "vending_revive";
    if (perk == "specialty_finalstand") return "vending_chugabud";
    if (perk == "specialty_fastreload") return "vending_sleight";
    if (perk == "specialty_additionalprimaryweapon") return "vending_additionalprimaryweapon";
    if (perk == "specialty_armorvest") return "vending_jugg";
    if (perk == "specialty_rof") return "vending_doubletap";
    if (perk == "specialty_weapupgrade") return "vending_packapunch";
    return undefined;
}

// body.perk_type written at linkage (zm_highrise_elevators.gsc:867,906).
perk_type(perk)
{
    if (perk == "specialty_weapupgrade") return perk;
    return vending(perk);
}

perks_ready()
{
    return isdefined(level.flag) && isdefined(level.flag["perks_ready"]) && level.flag["perks_ready"];
}

// Bounded wait for the stock linkage (perks_ready, zm_highrise_elevators.gsc
// :912). It does not depend on the round gate (design Q6), so holding the gate
// here cannot deadlock. 10 s, then the caller refuses before any mutation.
wait_ready()
{
    for (attempt = 0; attempt < 200; attempt++)
    {
        if (perks_ready()) return 1;
        wait 0.05;
    }
    return perks_ready();
}

// The stock layout after linkage (design Q2 procedure). Read-only; no
// coordinates. undefined with "die-rise: machine-layout-unreadable (...)" on
// any inconsistency: a capture that cannot prove the layout is refused.
read_linked()
{
    if (!perks_ready()) return unreadable("perks not ready");
    structs = level.random_perk_structs;
    ids = scripts\zm\_savequit_highrise_format::perks();
    if (!isdefined(structs) || structs.size != ids.size) return unreadable("anchor count");
    if (!isdefined(level.elevators)) return unreadable("no elevators");
    out = scripts\zm\_savequit_highrise_format::layout();
    for (i = 0; i < ids.size; i++)
    {
        perk = ids[i];
        found = undefined;
        count = 0;
        for (j = 0; j < structs.size; j++)
            if (isdefined(structs[j].script_noteworthy) && structs[j].script_noteworthy == perk)
            {
                found = structs[j];
                count++;
            }
        if (count != 1) return unreadable("anchor of " + perk);
        key = found.script_parameters;
        if (!isdefined(key) || !scripts\zm\_savequit_ids::string_in(scripts\zm\_savequit_highrise_format::keys(), key))
            return unreadable("key of " + perk);
        body = found.script_linkent;
        if (!isdefined(body) || !isdefined(level.elevators[key]) || level.elevators[key].body != body)
            return unreadable("elevator of " + perk);
        machine = getent(vending(perk), "targetname");
        if (!isdefined(machine)) return unreadable("link of " + perk);
        if (!(machine islinkedto(body)) && !exhausted_revive(perk, machine, body)) return unreadable("link of " + perk);
        if (!isdefined(body.perk_type) || body.perk_type != perk_type(perk)) return unreadable("perk_type of " + perk);
        scripts\zm\_savequit_highrise_format::layout_add(out, perk, key);
    }
    problem = scripts\zm\_savequit_highrise_format::layout_error(out);
    if (problem.size) return unreadable(problem);
    forced = forced_key();
    if (!isdefined(forced) || scripts\zm\_savequit_highrise_format::key_of(out, "specialty_quickrevive") != forced)
        return unreadable("forced Quick Revive");
    return out;
}

// The one proven way a linked machine leaves its elevator in a solo match: the
// exhausted Quick Revive. give_perk sets flag solo_revive once
// level.solo_lives_given reaches 3 (_zm_perks.gsc:2017-2030); revive_solo_fx
// then unlinks the machine (_zm_perks.gsc:1158-1168) and disable_quickrevive
// hides it (_zm_perks.gsc:3317-3384). unlink() does not clear _linked_ent, the
// elevator body random_elevator_perks stored at linkage
// (zm_highrise_elevators.gsc:874-875), so the anchor identity stays provable.
// Any other unlinked machine, or a QR unlinked without the exhausted counters,
// stays unreadable.
exhausted_revive(perk, machine, body)
{
    if (perk != "specialty_quickrevive") return 0;
    if (!isdefined(level.flag) || !isdefined(level.flag["solo_revive"]) || !level.flag["solo_revive"]) return 0;
    if (!isdefined(level.solo_lives_given) || level.solo_lives_given < 3) return 0;
    return isdefined(machine._linked_ent) && machine._linked_ent == body;
}

// The forced Quick Revive anchor is level.random_perk_structs[0]
// (zm_highrise_elevators.gsc:787-789,819). Readable from map main on.
forced_key()
{
    structs = level.random_perk_structs;
    if (!isdefined(structs) || !structs.size || !isdefined(structs[0].script_parameters)) return undefined;
    if (!isdefined(structs[0].script_noteworthy) || structs[0].script_noteworthy != "specialty_quickrevive") return undefined;
    return structs[0].script_parameters;
}

unreadable(detail)
{
    level.sq_error = "die-rise: machine-layout-unreadable (" + detail + ")";
    return undefined;
}

// The anchor-module spec for the pre-linkage window. undefined with
// level.sq_error when the spawned machines are not where the stock left them.
spec()
{
    structs = level.random_perk_structs;
    ids = scripts\zm\_savequit_highrise_format::perks();
    if (!isdefined(structs) || structs.size != ids.size) return unreadable("anchor count");
    s = spawnstruct();
    s.tag = "die-rise: machine-layout";
    s.slots = [];
    s.occupants = [];
    s.fixed = [];
    s.fixed[0] = "specialty_quickrevive";
    s.identity_of = scripts\zm\_savequit_highrise_machines::identity_of;
    s.read_identity = scripts\zm\_savequit_highrise_machines::read_identity;
    s.write_identity = scripts\zm\_savequit_highrise_machines::write_identity;
    for (i = 0; i < structs.size; i++)
    {
        slot = spawnstruct();
        slot.key = structs[i].script_parameters;
        slot.anchor = structs[i];
        slot.parent = structs[i].script_linkent;
        if (!isdefined(slot.key) || !isdefined(slot.parent)) return unreadable("anchor " + i);
        s.slots[s.slots.size] = slot;
    }
    for (i = 0; i < ids.size; i++)
    {
        name = vending(ids[i]);
        machine = getent(name, "targetname");
        // The stock linkage finds the use trigger the same way (getent(perk,
        // "target"), zm_highrise_elevators.gsc:847).
        trigger = getent(name, "target");
        if (!isdefined(machine) || !isdefined(trigger)) return unreadable("entities of " + ids[i]);
        o = spawnstruct();
        o.id = ids[i];
        o.parts = [];
        o.parts[0] = part(machine, 1);
        o.parts[1] = part(trigger, 0);
        if (isdefined(trigger.bump)) o.parts[2] = part(trigger.bump, 0);
        s.occupants[s.occupants.size] = o;
    }
    return s;
}

part(ent, oriented)
{
    p = spawnstruct();
    p.ent = ent;
    p.oriented = oriented;
    return p;
}

identity_of(anchor)
{
    return anchor.script_noteworthy;
}

// The three fields init_elevator_perks writes per anchor
// (zm_highrise_elevators.gsc:828-830); get_perk_elevator reads
// script_noteworthy.
read_identity(anchor)
{
    r = spawnstruct();
    r.model = anchor.model;
    r.script_noteworthy = anchor.script_noteworthy;
    r.turn_on_notify = anchor.turn_on_notify;
    return r;
}

write_identity(anchor, r)
{
    anchor.model = r.model;
    anchor.script_noteworthy = r.script_noteworthy;
    anchor.turn_on_notify = r.turn_on_notify;
}

// Init-time replay of a saved layout (orchestrator decision 2026-11-05: option
// (b) of design Q2bis). Runs once, when the Die Rise extension registers. Only
// a committed, replayable save of THIS launch identity carrying a valid
// highrise.world payload drives it; without one the stock draw is untouched.
// Never fails the level: every outcome is a named status on the runtime and in
// the diagnostic trace, and the resume compares layouts again (restore()).
// Cost accepted by the owner: while the save exists, a NEW GAME on this
// identity inherits the saved layout too (mod/README.md).
apply_saved()
{
    rt = scripts\zm\_savequit_integration::install();
    if (isdefined(rt.highrise_layout)) return rt.highrise_layout;
    rt.highrise_layout = "pending";
    error = level.sq_error;
    status = replay_saved();
    level.sq_error = error;
    rt.highrise_layout = status;
    scripts\zm\_savequit_diag::note("die-rise: layout " + status);
    return status;
}

replay_saved()
{
    key = scripts\zm\_savequit_integration::slot_key();
    if (!key.size) return "no-identity";
    saved = scripts\zm\_savequit_store::read_restore(key);
    if (!isdefined(saved)) return "no-save";
    power = scripts\zm\_savequit_json::at(saved, "power");
    if (!scripts\zm\_savequit_highrise_format::is_world(power)) return "no-world-payload";
    world = scripts\zm\_savequit_highrise_format::parse(power);
    if (!isdefined(world)) return "refused: " + level.sq_error;
    if (perks_ready()) return "window-closed: perks ready";
    s = spec();
    if (!isdefined(s)) return "refused: " + level.sq_error;
    p = scripts\zm\_savequit_anchor_layout::plan(s, world.layout);
    if (!isdefined(p)) return "refused: " + level.sq_error;
    if (!p.moves.size) return "already";
    // Pack-a-Punch may carry a flag model spawned at its anchor's target
    // (_zm_perks.gsc:3040-3049); Die Rise anchor data is not established, so a
    // moving PaP with a flag is refused instead of leaving the flag behind.
    for (i = 0; i < p.moves.size; i++)
        if (p.moves[i].occupant.id == "specialty_weapupgrade" && isdefined(p.moves[i].occupant.parts[0].ent.target))
            return "refused: die-rise: machine-layout pap flag";
    if (!scripts\zm\_savequit_anchor_layout::apply(s, p)) return "failed: " + level.sq_error;
    return "applied";
}
