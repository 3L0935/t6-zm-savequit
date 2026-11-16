// Mob of the Dead (zm_prison): perk shockboxes and the bridge return.
//
// Design (read in place, not restated): research/prison-afterlife.md (revision
// a4682f7), §5. This module owns C7, C8 and C10 (capture), V6 and the named
// omissions of the power row (planning), and the replay §5.3 with its
// readback T-M. The `perk` payload is _savequit_prison_format's, the
// `prison.world` envelope that carries it _savequit_prison_world's.
//
// Stock sources: P/ = artifacts/map-compatibility/source/zm_prison_patch/
// maps/mp/, C/ = artifacts/pc-round-source-recovered/source/patch_zm/maps/mp/.
// The replay damages a box exactly as the stock reward does
// (power_on_perk_machines, P/zm_alcatraz_classic.gsc:275-285: attacker
// `level`, 1 s apart) and never notifies the reward itself
// (`unlock_all_perk_machines`, `intro_powerup_restored`, sent only by
// bestow_quest_rewards, P/zm_alcatraz_sq.gsc:1345-1357).

flag_on(name)
{
    return isdefined(level.flag) && isdefined(level.flag[name]) && level.flag[name];
}

// --- live reading (design §5.2) ----------------------------------------------

// The live perk box of an id, or undefined.
perk_box(id)
{
    boxes = getentarray("perk_afterlife_trigger", "script_noteworthy");
    for (i = 0; i < boxes.size; i++)
        if (isdefined(boxes[i].script_string) && boxes[i].script_string == id) return boxes[i];
    return undefined;
}

// Model state of a box: 1 on, 0 off, -1 anything else.
lit(box)
{
    if (!isdefined(box) || !isdefined(box.model)) return -1;
    if (box.model == scripts\zm\_savequit_prison_format::box_on_model()) return 1;
    if (box.model == scripts\zm\_savequit_prison_format::box_off_model()) return 0;
    return -1;
}

// power_on of the vending triggers of one target (set_power_on,
// C/zombies/_zm_perks.gsc:1491, same frame as the box notify): 1, 0, or -1
// when no trigger exists, a field is undefined or two triggers disagree.
powered(target)
{
    triggers = getentarray(target, "target");
    if (!isdefined(triggers) || !triggers.size) return -1;
    value = -1;
    for (i = 0; i < triggers.size; i++)
    {
        if (!isdefined(triggers[i].power_on)) return -1;
        state = 0;
        if (triggers[i].power_on) state = 1;
        if (value >= 0 && state != value) return -1;
        value = state;
    }
    return value;
}

// The live perk power, box by box (design §5.2 table). Returns a struct
// { error ("" or the C10 detail), iteration, boxes (five 0/1), others }.
read()
{
    out = spawnstruct();
    out.error = "";
    out.boxes = [];
    out.others = [];
    // The counter's single writer is bestow_quest_rewards (sq:1347), from 1
    // at start_zombie_round_logic (sq:93).
    n = level.n_quest_iteration_count;
    if (!isdefined(n) || n != int(n) || n < 1)
    {
        out.error = "iteration";
        return out;
    }
    out.iteration = int(n);
    ids = scripts\zm\_savequit_prison_format::perk_ids();
    targets = scripts\zm\_savequit_prison_format::vending_targets();
    // Exactly the five ids, each once: a missing, duplicate or unknown id is
    // an undeterminable set.
    boxes = getentarray("perk_afterlife_trigger", "script_noteworthy");
    if (!isdefined(boxes) || boxes.size != ids.size)
    {
        out.error = "box set";
        return out;
    }
    seen = [];
    for (i = 0; i < boxes.size; i++)
    {
        pos = scripts\zm\_savequit_prison_format::index_in(ids, boxes[i].script_string);
        if (pos < 0 || isdefined(seen[pos]))
        {
            out.error = "box set";
            return out;
        }
        seen[pos] = 1;
    }
    for (i = 0; i < ids.size; i++)
    {
        state = lit(perk_box(ids[i]));
        if (state < 0)
        {
            out.error = "model " + ids[i];
            return out;
        }
        power = powered(targets[i]);
        if (power < 0)
        {
            out.error = "vending " + targets[i];
            return out;
        }
        // n >= 2: the reward has run (or is lighting the boxes, <= 5 s after
        // the bestow, no endon): every box ends lit, the saved value is 1
        // (design §5.2 normalisation, exact). n == 1: model and machine must
        // agree, or the box is mid-change and undeterminable.
        if (out.iteration >= 2) out.boxes[i] = 1;
        else if (state != power)
        {
            out.error = "box " + ids[i] + " model " + state + " power " + power;
            return out;
        }
        else out.boxes[i] = state;
    }
    out.others = lit_others();
    return out;
}

// Lit non-perk, non-door boxes, in other_ids() order: named at the restore,
// never replayed.
lit_others()
{
    known = scripts\zm\_savequit_prison_format::other_ids();
    on = [];
    ents = getentarray("afterlife_interact", "targetname");
    panels = getentarray("docks_panel", "targetname");
    for (i = 0; i < panels.size; i++) ents[ents.size] = panels[i];
    for (i = 0; i < ents.size; i++)
    {
        e = ents[i];
        if (isdefined(e.script_noteworthy) && e.script_noteworthy == "perk_afterlife_trigger") continue;
        pos = scripts\zm\_savequit_prison_format::index_in(known, e.script_string);
        if (pos < 0) continue;
        if (lit(e) == 1) on[pos] = 1;
    }
    out = [];
    for (i = 0; i < known.size; i++)
        if (isdefined(on[i])) out[out.size] = known[i];
    return out;
}

// C7, C8, C10 (design §6), in that order. "" or the refusal name.
capture_refusal(player)
{
    // C7: the plane trip and the bridge are lived alive (sq:1183-1280).
    if (isdefined(level.characters_in_nml) && level.characters_in_nml.size > 0)
        return scripts\zm\_savequit_prison_format::trip_label();
    if (isdefined(player) && isdefined(player.on_a_plane) && player.on_a_plane == 1)
        return scripts\zm\_savequit_prison_format::trip_label();
    // C8: the iteration counter changes only while this flag is set
    // (bestow_quest_rewards and flag_clear in one frame, sq:1325-1328).
    if (flag_on("plane_trip_to_nml_successful")) return scripts\zm\_savequit_prison_format::reward_label();
    // C10: an iteration or a box set that cannot be determined.
    if (read().error.size) return scripts\zm\_savequit_prison_format::power_unobservable_label();
    return "";
}

// The `perk` part of the power slot (_savequit_prison::capture_power). After
// capture_refusal passed, so read() has no error; otherwise undefined, which
// the prison capture refuses by the C10 name.
capture_perk()
{
    r = read();
    if (r.error.size) return undefined;
    return scripts\zm\_savequit_prison_format::build_perk(r.iteration, r.boxes, r.others);
}

// --- restore: planning (design §5.3, §6) -------------------------------------

// V6 and the named omissions of the power row, read-only. `power` is a
// prison.world the craft parser already accepted (_savequit_prison::
// plan_world). Sets plan.prison_power (parsed) when the boxes will be
// replayed.
plan(plan, power)
{
    plan.prison_power = undefined;
    // A pre-merge `{craft}` world (design §6 omission, the save holds no perk
    // part): no box replay.
    if (!scripts\zm\_savequit_prison_world::has_perk(power))
    {
        scripts\zm\_savequit_generic::add_unsupported(plan, "prison:machines-unobserved");
        return plan;
    }
    parsed = scripts\zm\_savequit_prison_format::parse_power(power);
    if (!isdefined(parsed)) return undefined;
    // The live boxes the replay will damage and read back.
    live = live_error();
    if (live.size)
        return scripts\zm\_savequit_restore::restore_fail(scripts\zm\_savequit_prison_format::named(
            scripts\zm\_savequit_prison_format::power_unobservable_label()) + " (live " + live + ")");
    if (parsed.iteration >= 2) scripts\zm\_savequit_generic::add_unsupported(plan, "prison:intro-powerup-restore-not-replayed");
    if (parsed.iteration >= 4) scripts\zm\_savequit_generic::add_unsupported(plan, "refuse:prison-quest:quest_completed_thrice");
    // On a v2 world the gondola's two boxes are the quest part's
    // (_savequit_prison_transport), replayed or named there.
    quest = scripts\zm\_savequit_prison_world::has_quest(power);
    for (i = 0; i < parsed.others.size; i++)
    {
        if (quest && scripts\zm\_savequit_prison_transport::is_gondola_box(parsed.others[i])) continue;
        scripts\zm\_savequit_generic::add_unsupported(plan, "prison:shockbox-unreplayed:" + parsed.others[i]);
    }
    plan.prison_power = parsed;
    return plan;
}

// "" when the five live perk boxes and their vending triggers are readable.
live_error()
{
    ids = scripts\zm\_savequit_prison_format::perk_ids();
    targets = scripts\zm\_savequit_prison_format::vending_targets();
    for (i = 0; i < ids.size; i++)
    {
        if (lit(perk_box(ids[i])) < 0) return ids[i];
        if (powered(targets[i]) < 0) return targets[i];
    }
    return "";
}

// --- restore: replay (design §5.3, irreversible) -----------------------------

// Core power slot hook (plan.extension_power). Returns 1 after the readback;
// otherwise adds T-M to the skipped list, which the core restore turns into a
// terminal failure under the T-M name it reads from plan.extension_failure
// (_savequit_generic::restore).
apply(plan)
{
    if (replay(plan.prison_power))
    {
        scripts\zm\_savequit_restore::report_entry(plan.report, "power");
        scripts\zm\_savequit_diag::note("prison: perk power replayed (iteration " + plan.prison_power.iteration + ")");
        return 1;
    }
    scripts\zm\_savequit_diag::note(level.sq_error);
    plan.extension_failure = level.sq_error;
    plan.report.skipped[plan.report.skipped.size] = "prison-perk-power-readback";
    return 0;
}

// 1. the counter, so the next bestow yields n+1 and the unlock at 2 is never
//    replayed; 2. each box saved 1 and still off, through the stock
//    level-damage path, 1 s apart; 3. readback of every box and machine.
replay(power)
{
    rt = scripts\zm\_savequit_integration::install();
    rt.restore_irreversible = 1;
    level.n_quest_iteration_count = power.iteration;
    ids = scripts\zm\_savequit_prison_format::perk_ids();
    targets = scripts\zm\_savequit_prison_format::vending_targets();
    for (i = 0; i < ids.size; i++)
    {
        if (power.boxes[i] != 1) continue;
        box = perk_box(ids[i]);
        if (lit(box) != 0) continue;
        box notify("damage", 1, level);
        wait 1;
    }
    if (level.n_quest_iteration_count != power.iteration) return power_fail("iteration");
    for (i = 0; i < ids.size; i++)
    {
        if (lit(perk_box(ids[i])) != power.boxes[i]) return power_fail("box " + ids[i]);
        if (powered(targets[i]) != power.boxes[i]) return power_fail("vending " + targets[i]);
    }
    return 1;
}

power_fail(detail)
{
    level.sq_error = scripts\zm\_savequit_prison_format::named(
        scripts\zm\_savequit_prison_format::power_readback_label()) + " (" + detail + ")";
    return 0;
}
