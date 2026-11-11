// Mob of the Dead (zm_prison): afterlife state of the solo player.
//
// Design (read in place, not restated): research/prison-afterlife.md (revision
// a4682f7, task t_7837a3b6). This module owns:
//   - C9 and G (design §3.1, §6), run by the CORE capture
//     (_savequit_capture::capture_state) before any row is read, keyed on the
//     level discriminant `level.zombiemode_using_afterlife`, never on an asset
//     name: a ghost is never saved, whichever adapter is selected. G is also
//     the prompt predicate (_savequit_main::sq_player_in_afterlife, §3.3);
//   - C5 (final flight), run by the prison adapter's capture_refusal;
//   - the `afterlife` row writer (schema v9, §8) and the capture notes that let
//     the restore name what a living save cannot replay;
//   - V1, V2, V3 (planning) and V5 (live), before any mutation (§4.2 step 1);
//   - prison_lives_resync and its readback T-L (§4.2 steps 5-6).
//
// Stock sources: P/ = artifacts/map-compatibility/source/zm_prison_patch/
// maps/mp/, line numbers without a prefix are P/zombies/_zm_afterlife.gsc.
// No stock function is called, by name or by lookup.

// The level discriminant (:28). Every predicate below is 0 on any other map.
using_afterlife()
{
    return isdefined(level.zombiemode_using_afterlife) && level.zombiemode_using_afterlife == 1;
}

// G (design §3.1): the ghost phase, ENTERING + GHOST + LEAVING + EXPIRING up
// to :479. `afterlife == 1` covers it by construction (set at every entry,
// back to 0 only at :479); the corpse (spawned :536, cleared :766 before
// :771) and the lightning hands (given only at :1415, taken by the
// takeallweapons of :1253) are each impossible in a living state.
// `player.loadout` is not a signal (_zm_weap_tomahawk.gsc:515 writes it alive).
ghost(player)
{
    if (!using_afterlife()) return 0;
    if (!isdefined(player)) return 0;
    if (isdefined(player.afterlife) && player.afterlife == 1) return 1;
    if (isdefined(player.e_afterlife_corpse)) return 1;
    if (player hasweapon("lightning_hands_zm")) return 1;
    return 0;
}

// C9: G and the afterlife row cannot be decided without these fields
// (init_player :186-199, check_solo_status zm_alcatraz_utility.gsc:443-449).
unobservable(player)
{
    if (!isdefined(player)) return 1;
    if (!isdefined(player.lives) || !isdefined(player.afterlife)) return 1;
    if (!isdefined(player.afterliferound) || !isdefined(player.afterlifedeaths)) return 1;
    return !isdefined(level.is_forever_solo_game);
}

// The core capture refusals of this design, in its order: C9, then G.
// "" when the save may go on, else the refusal name (level.sq_error).
capture_refusal(player)
{
    if (!using_afterlife()) return "";
    if (unobservable(player)) return scripts\zm\_savequit_prison_format::unobservable_label();
    if (ghost(player)) return scripts\zm\_savequit_prison_format::ghost_label();
    return "";
}

// C5 (design §3.4): the final battle runs alive (sq_final:508-525) and always
// ends in end_game (sq_final:672); the flag is never reset (sq_final:442).
final_flight()
{
    return isdefined(level.final_flight_activated) && level.final_flight_activated == 1;
}

forever_solo()
{
    if (isdefined(level.is_forever_solo_game) && level.is_forever_solo_game) return 1;
    return 0;
}

// Afterlives cap of the stock refill (:190-195, :217-235): 3 solo, else 1.
cap(solo)
{
    if (solo) return 3;
    return 1;
}

// The `afterlife` row (design §8): null off an afterlife map, else the living
// drain counters. Runs after capture_refusal, so the fields are defined and G
// does not hold. Undefined with level.sq_error when they are incoherent.
capture_row(player)
{
    if (!using_afterlife()) return scripts\zm\_savequit_json::null_node();
    if (unobservable(player) || !isdefined(level.round_number))
        return scripts\zm\_savequit_json::fail(scripts\zm\_savequit_prison_format::unobservable_label());
    offset = int(level.round_number) - int(player.afterliferound);
    deaths = int(player.afterlifedeaths);
    if (offset < 0 || offset >= int(level.round_number) || deaths < 0)
        return scripts\zm\_savequit_json::fail(scripts\zm\_savequit_prison_format::unobservable_label());
    return scripts\zm\_savequit_prison_format::build_afterlife(forever_solo(), offset, deaths);
}

// Capture notes (design §6, named omissions the restore cannot observe on its
// own): REVIVED (the 2 s grace, :549-587) and a Brutus-locked perk machine
// (_zm_ai_brutus.gsc:1777). They ride in the `wonder_quest` flags row, the
// channel _savequit_hidden_perks already uses (no schema row): each key is
// the omission name itself, and the restore names it verbatim. A retained
// tree is copied and its old notes dropped, so a note never outlives the
// state it describes.
note_key(key)
{
    return getsubstr(key, 0, 10) == "afterlife:" || getsubstr(key, 0, 7) == "prison:";
}

grace_note() { return "afterlife:grace-not-replayed"; }
brutus_note(target) { return "prison:brutus-lock:" + target; }

capture_notes(player, quest)
{
    if (!using_afterlife()) return quest;
    copy = scripts\zm\_savequit_json::obj();
    if (isdefined(quest) && quest.kind == "object")
        for (i = 0; i < quest.keys.size; i++)
            if (!note_key(quest.keys[i])) scripts\zm\_savequit_json::put(copy, quest.keys[i], quest.items[i]);
    if (isdefined(player) && isdefined(player.afterlife_revived) && player.afterlife_revived)
        scripts\zm\_savequit_json::put(copy, grace_note(), scripts\zm\_savequit_json::boolean(1));
    targets = scripts\zm\_savequit_prison_format::vending_targets();
    for (i = 0; i < targets.size; i++)
    {
        triggers = getentarray(targets[i], "target");
        for (j = 0; j < triggers.size; j++)
            if (isdefined(triggers[j].is_locked) && triggers[j].is_locked)
                scripts\zm\_savequit_json::put(copy, brutus_note(targets[i]), scripts\zm\_savequit_json::boolean(1));
    }
    return copy;
}

// --- restore: planning (design §4.2 step 1, §6) ------------------------------

saved_lightning(plan)
{
    for (i = 0; i < plan.weapons.size; i++)
        if (isdefined(plan.weapons[i]) && plan.weapons[i].id == "lightning_hands_zm") return 1;
    return 0;
}

saved_no_primary(plan)
{
    for (i = 0; i < plan.weapons.size; i++)
        if (isdefined(plan.weapons[i])) return 0;
    return 1;
}

refuse(label)
{
    return scripts\zm\_savequit_restore::restore_fail(scripts\zm\_savequit_prison_format::named(label));
}

// V2, V3, V1 and the named omissions of the afterlife row, read-only. Sets
// plan.prison_afterlife (the parsed v9 row, undefined for a v6-v8 save).
plan(plan, state)
{
    plan.prison_afterlife = undefined;
    row = scripts\zm\_savequit_json::at(state, "afterlife");
    legacy = !isdefined(row) || row.kind == "null";
    // V2 (design §2.3): lightning_hands_zm has one give site (:1415), an exact
    // signature of the ghost save the generic capture wrote before this
    // design. Refused on every revision: a v9 capture can never hold it. The
    // ENTERING signature (three empty slots, after :1373) is legacy only.
    if (saved_lightning(plan)) return refuse(scripts\zm\_savequit_prison_format::legacy_ghost_label());
    if (legacy && saved_no_primary(plan)) return refuse(scripts\zm\_savequit_prison_format::legacy_ghost_label());
    solo = forever_solo();
    if (!legacy)
    {
        parsed = scripts\zm\_savequit_prison_format::parse_afterlife(row, plan.round);
        if (!isdefined(parsed)) return undefined;
        // V1: the cap of the save is the cap of the live game, or nothing.
        if (!isdefined(level.is_forever_solo_game) || parsed.forever_solo != solo)
            return refuse(scripts\zm\_savequit_prison_format::cap_mismatch_label());
        plan.prison_afterlife = parsed;
    }
    // V3: no stock path holds more afterlives than the cap (:217-235).
    if (plan.solo_lives > cap(solo))
    {
        level.sq_error = scripts\zm\_savequit_prison_format::named(scripts\zm\_savequit_prison_format::bad_shape_label()) + " (solo_lives)";
        return undefined;
    }
    if (legacy) scripts\zm\_savequit_generic::add_unsupported(plan, "afterlife:round-deaths-unknown");
    quest = scripts\zm\_savequit_json::at(state, "wonder_quest");
    if (isdefined(quest) && quest.kind == "object")
        for (i = 0; i < quest.keys.size; i++)
            if (note_key(quest.keys[i]) && quest.items[i].kind == "bool" && quest.items[i].value == "true")
                scripts\zm\_savequit_generic::add_unsupported(plan, quest.keys[i]);
    return plan;
}

// V5 (design §6): G on the LIVE player. The stock order makes it impossible
// (afterlife_start_zombie_logic waits for every player alive, :121-150); it
// checks the game, not the save.
live_refusal(player)
{
    if (ghost(player)) return refuse(scripts\zm\_savequit_prison_format::live_not_settled_label());
    return 1;
}

// --- restore: resync and readback (design §4.2 steps 5-6) --------------------

// prison_lives_resync. The core's extension_resync hook
// (_savequit_generic::restore), called right after apply_core_world, whose
// final restore_solo_counters (_savequit_restore.gsc) is the last writer of
// player.lives in the restore: the HUD must equal that last write. The stock
// wrapper setclientfieldtoplayer is one call to this builtin
// (C/_utility.gsc:2587-2590; guest builtin row 329 of
// research/evidence/guest-server-builtins.tsv). Returns 1, or 0 with
// level.sq_error (terminal: the irreversible phase is over).
resync(plan, player)
{
    codesetplayerstateclientfield(player, "player_lives", plan.solo_lives);
    afterlife = plan.prison_afterlife;
    if (isdefined(afterlife))
    {
        player.afterliferound = level.round_number - afterlife.round_offset;
        player.afterlifedeaths = afterlife.deaths;
    }
    return verify(plan, player);
}

// prison_afterlife_verify (T-L). A getter that returns nothing is the device
// risk of design §11 measurement 2: named `prison:lives-hud-unverified`
// instead of failing every Mob resume; a value that differs is terminal.
verify(plan, player)
{
    hud = codegetplayerstateclientfield(player, "player_lives");
    if (!isdefined(hud)) scripts\zm\_savequit_generic::add_unsupported(plan, "prison:lives-hud-unverified");
    else if (hud != plan.solo_lives) return lives_fail("hud " + hud + " lives " + plan.solo_lives);
    if (!isdefined(player.lives) || player.lives != plan.solo_lives) return lives_fail("lives");
    if (!isdefined(player.afterlife) || player.afterlife != 0) return lives_fail("afterlife");
    afterlife = plan.prison_afterlife;
    if (isdefined(afterlife))
    {
        if (!isdefined(player.afterliferound) || player.afterliferound != level.round_number - afterlife.round_offset)
            return lives_fail("afterliferound");
        if (!isdefined(player.afterlifedeaths) || player.afterlifedeaths != afterlife.deaths)
            return lives_fail("afterlifedeaths");
    }
    scripts\zm\_savequit_restore::report_entry(plan.report, "afterlife");
    return 1;
}

lives_fail(detail)
{
    return scripts\zm\_savequit_diag::fail(scripts\zm\_savequit_prison_format::named(
        scripts\zm\_savequit_prison_format::lives_readback_label()) + " (" + detail + ")");
}
