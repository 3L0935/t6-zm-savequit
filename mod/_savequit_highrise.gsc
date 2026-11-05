// Player-only adapter selected by the exact launch tuple in the static registry.
// Map mechanics are outside this profile.
#include scripts\zm\_savequit_players;

register()
{
    if (getdvar("mapname") != "zm_highrise") return 0;
    rt = scripts\zm\_savequit_integration::install();
    if (isdefined(rt.highrise_registered)) return 1;
    a = spawnstruct();
    a.map = "zm_highrise";
    a.validate = scripts\zm\_savequit_highrise::validate;
    a.capture = scripts\zm\_savequit_highrise::capture;
    a.restore = scripts\zm\_savequit_highrise::restore;
    a.capture_power = scripts\zm\_savequit_highrise::profile;
    scripts\zm\_savequit_adapters::register_adapter(a);
    scripts\zm\_savequit_core::snapshot_debris();
    rt.highrise_registered = 1;
    return 1;
}

// Read-only. A refusal sets level.sq_error with a Die Rise-named reason and
// leaves the player, the level and every entity untouched.
validate(state)
{
    if (!isdefined(scripts\zm\_savequit_codec::validate(state))) return 0;
    map = scripts\zm\_savequit_json::at(state, "map");
    if (!isdefined(map) || map.kind != "string" || map.value != "zm_highrise")
        return scripts\zm\_savequit_diag::fail("die-rise: wrong map");
    if (progression(state))
        return scripts\zm\_savequit_diag::fail("die-rise: map progression is not restorable in this version");
    plan = player_plan(state, sq_solo_player());
    if (!isdefined(plan)) return scripts\zm\_savequit_diag::fail("die-rise: " + level.sq_error);
    for (i = 0; i < plan.perks.size; i++)
    {
        perk = plan.perks[i];
        // The female character's gpsjammer is live character state, not a
        // purchase: the shared socle drops it from every save and readback, so
        // accepting it here is not widening the machine allowlist.
        if (scripts\zm\_savequit_ids::string_in(scripts\zm\_savequit_schema::character_perks(), perk)) continue;
        // Stock perks are the map's socle, not a vending-machine purchase: they
        // have no provider row and no machine. Check them before the machine
        // allowlist, never in it.
        if (stock_perk(perk)) continue;
        if (!isdefined(scripts\zm\_savequit_provider::perk_entry(perk)) || !scripts\zm\_savequit_ids::string_in(highrise_perks(), perk))
            return scripts\zm\_savequit_diag::fail("die-rise: unsupported player perk " + perk);
    }
    for (i = 0; i < plan.weapons.size; i++)
    {
        weapon = plan.weapons[i];
        if (!isdefined(weapon)) continue;
        if (!known_weapon(weapon.id))
            return scripts\zm\_savequit_diag::fail("die-rise: unsupported player weapon " + weapon.id);
    }
    // Resolve and validate the effective melee against the live map registry.
    melee = scripts\zm\_savequit_restore::melee_for(plan);
    if (!isdefined(level.zombie_melee_weapon_list) || !isdefined(level.zombie_melee_weapon_list[melee]))
        return scripts\zm\_savequit_diag::fail("die-rise: unsupported player melee " + melee);
    for (i = 0; i < plan.equipment.size; i++)
    {
        id = plan.equipment[i];
        if (!isdefined(level.zombie_equipment_list) || !isdefined(level.zombie_equipment_list[id]))
            return scripts\zm\_savequit_diag::fail("die-rise: unsupported player equipment " + id);
    }
    return 1;
}

// The generic world planner must not interpret this player-only envelope as
// a power replay request. Work on an independent tree, never the saved state.
player_plan(state, player)
{
    copy = scripts\zm\_savequit_core::independent_snapshot(state);
    if (!isdefined(copy)) return undefined;
    scripts\zm\_savequit_json::put(copy, "power", scripts\zm\_savequit_json::obj());
    return scripts\zm\_savequit_core::plan(copy, player);
}

// Stock elevator assignments: research/die-rise-adapter-design.md, section 1.
highrise_perks()
{
    out = [];
    out[0] = "specialty_quickrevive";
    out[1] = "specialty_finalstand";
    out[2] = "specialty_fastreload";
    out[3] = "specialty_armorvest";
    out[4] = "specialty_rof";
    out[5] = "specialty_additionalprimaryweapon";
    return out;
}

// Perks the map itself grants at spawn. The classic callbacks setperk
// specialty_fastmantle on connect (zm_highrise_classic.gsc:113) and after every
// respawn (:126, wired at :32-33). player getperks() therefore always reports it
// (t6zm.exe PlayerCmd_SetPerk 0x828740 / PlayerCmd_GetPerks 0x828900, image
// base 0x400000, sha256 2aff340f...afc3). It has no provider/HUD row and no
// elevator machine: it is map socle, like level.buildables_built["pap"].
stock_perks()
{
    out = [];
    out[0] = "specialty_fastmantle";
    return out;
}

stock_perk(perk)
{
    return scripts\zm\_savequit_ids::string_in(stock_perks(), perk);
}

known_weapon(id)
{
    if (isdefined(level.zombie_weapons) && isdefined(level.zombie_weapons[id])) return 1;
    return isdefined(level.zombie_weapons_upgraded) && isdefined(level.zombie_weapons_upgraded[id]);
}

// The ONE declaration of the player-only profile envelope: model, version 1
// and an empty data object. capture(), progression() and the offline fixture
// all read this builder, so a format change cannot diverge between writer and
// reader.
profile()
{
    p = scripts\zm\_savequit_json::obj();
    scripts\zm\_savequit_json::put(p, "model", scripts\zm\_savequit_json::str("highrise.player"));
    scripts\zm\_savequit_json::put(p, "version", scripts\zm\_savequit_json::num(1));
    scripts\zm\_savequit_json::put(p, "data", scripts\zm\_savequit_json::obj());
    return p;
}

// Refuse map-owned progression that this profile cannot replay. The power
// envelope must be exactly the declared profile: a different model, version or
// nonempty data would be applied by nobody and must not silently pass.
//
// Die Rise stock is not player progression. The zclassic/rooftop main writes
// level.buildables_built["pap"] = 1 unconditionally
// (zm_highrise_classic.gsc:38), and _zm_buildables.gsc:1259,1342-1424 registers
// one level.buildable_stubs row per trigger — springpad, slipgun, keys, ekeys
// and sq_common (zm_highrise_buildables.gsc:88-141) — with state "none" until a
// piece is built. A payload carrying only those two is a fresh map, not a
// played one; refusing it would reject every honest Die Rise boundary.
// Everything else stays a named refusal.
progression(state)
{
    if (real_craftable(state)) return 1;
    if (!matches_profile(scripts\zm\_savequit_json::at(state, "power"))) return 1;
    if (nonempty(state, "wonder_quest")) return 1;
    buildables = scripts\zm\_savequit_json::at(state, "buildables");
    if (real_table(buildables) || nonempty(buildables, "carried")) return 1;
    deployed = scripts\zm\_savequit_json::at(state, "deployed");
    return nonempty(deployed, "items");
}

// The "pap" ledger key is the map's unconditional stock marker
// (zm_highrise_classic.gsc:38), never something the player constructed here.
stock_craftable(name)
{
    return name == "pap";
}

// Any truthy non-stock craftable is real progression. A malformed ledger
// (missing or non-object) counts as progression so it is refused, not guessed.
real_craftable(state)
{
    craftables = scripts\zm\_savequit_json::at(state, "craftables");
    if (!isdefined(craftables) || craftables.kind != "object") return 1;
    for (i = 0; i < craftables.keys.size; i++)
    {
        if (stock_craftable(craftables.keys[i])) continue;
        if (craftables.items[i].value == "true") return 1;
    }
    return 0;
}

// A table with a built piece has state partial/complete
// (_savequit_buildables_capture.gsc:66-70). Only state "none" is the stock
// stub row created for every registered trigger; a malformed row counts as
// progression so it is refused instead of half-applied.
real_table(buildables)
{
    if (!isdefined(buildables) || buildables.kind != "object") return 1;
    tables = scripts\zm\_savequit_json::at(buildables, "tables");
    if (!isdefined(tables) || tables.kind != "array") return 1;
    for (i = 0; i < tables.items.size; i++)
    {
        row = tables.items[i];
        state = scripts\zm\_savequit_json::at(row, "state");
        if (!isdefined(state) || state.kind != "string" || state.value != "none") return 1;
    }
    return 0;
}

// Strip the two stock sources before validate(): the writer publishes what the
// loader will read, so a saved Die Rise state never carries the map socle as if
// the player had built it. Buildable tables with a built piece, carried pieces,
// deployed items and quest state are left untouched, and progression() still
// refuses them.
strip_stock(state)
{
    craftables = scripts\zm\_savequit_json::at(state, "craftables");
    kept = scripts\zm\_savequit_json::obj();
    if (isdefined(craftables) && craftables.kind == "object")
        for (i = 0; i < craftables.keys.size; i++)
            if (!stock_craftable(craftables.keys[i]))
                scripts\zm\_savequit_json::put(kept, craftables.keys[i], craftables.items[i]);
    scripts\zm\_savequit_json::put(state, "craftables", kept);

    buildables = scripts\zm\_savequit_json::at(state, "buildables");
    if (isdefined(buildables) && buildables.kind == "object")
    {
        tables = scripts\zm\_savequit_json::at(buildables, "tables");
        kept_tables = scripts\zm\_savequit_json::arr();
        if (isdefined(tables) && tables.kind == "array")
            for (i = 0; i < tables.items.size; i++)
            {
                row = tables.items[i];
                current = scripts\zm\_savequit_json::at(row, "state");
                if (isdefined(current) && current.kind == "string" && current.value == "none") continue;
                scripts\zm\_savequit_json::push(kept_tables, row);
            }
        scripts\zm\_savequit_json::put(buildables, "tables", kept_tables);
    }
}

// Exact structural equality against profile(). Three declared keys and nothing
// else, each value deep-equal; an extra key or a filled data object is refused.
matches_profile(power)
{
    expected = profile();
    if (!isdefined(power) || power.kind != "object" || power.keys.size != expected.keys.size) return 0;
    for (i = 0; i < expected.keys.size; i++)
    {
        key = expected.keys[i];
        if (!same_node(scripts\zm\_savequit_json::at(power, key), scripts\zm\_savequit_json::at(expected, key))) return 0;
    }
    return 1;
}

same_node(a, b)
{
    if (!isdefined(a) || !isdefined(b) || a.kind != b.kind) return 0;
    if (a.kind == "object")
    {
        if (a.keys.size != b.keys.size) return 0;
        for (i = 0; i < a.keys.size; i++)
            if (!same_node(scripts\zm\_savequit_json::at(a, a.keys[i]), scripts\zm\_savequit_json::at(b, a.keys[i]))) return 0;
        return 1;
    }
    if (a.kind == "array")
    {
        if (a.items.size != b.items.size) return 0;
        for (i = 0; i < a.items.size; i++)
            if (!same_node(a.items[i], b.items[i])) return 0;
        return 1;
    }
    return a.value == b.value;
}

nonempty(node, field)
{
    if (!isdefined(node) || node.kind != "object") return 0;
    value = scripts\zm\_savequit_json::at(node, field);
    if (!isdefined(value)) return 0;
    if (value.kind == "array") return value.items.size > 0;
    if (value.kind == "object") return value.keys.size > 0;
    return 0;
}

capture(phase)
{
    state = scripts\zm\_savequit_core::capture(sq_solo_player());
    if (!isdefined(state)) return undefined;
    scripts\zm\_savequit_json::put(state, "power", profile());
    // Stock map socle is dropped before validation and publication: without
    // this every honest Die Rise boundary is refused (see progression()).
    strip_stock(state);
    if (!validate(state)) return undefined;
    // Encode/decode prevents a saved struct from aliasing mutable engine state.
    copy = scripts\zm\_savequit_core::independent_snapshot(state);
    if (phase == "pre_restore")
    {
        rt = scripts\zm\_savequit_integration::install();
        who = sq_solo_player();
        rt.highrise_snapshot = copy;
        rt.highrise_first_round = level.first_round;
        rt.highrise_origin = who.origin;
        rt.highrise_angles = who.angles;
        rt.highrise_speed = level.zombie_move_speed;
        rt.highrise_delay = level.zombie_vars["zombie_spawn_delay"];
    }
    return copy;
}

restore(state)
{
    rt = scripts\zm\_savequit_integration::install();
    who = sq_solo_player();
    plan = player_plan(state, who);
    if (!isdefined(plan)) return scripts\zm\_savequit_diag::fail("die-rise: " + level.sq_error);
    // The adapter registry replays this same function with the pre_restore
    // snapshot on a failed apply: put the player back where the gate held him.
    rollback = state == rt.highrise_snapshot;
    if (rollback)
    {
        plan.origin = rt.highrise_origin;
        plan.angles = rt.highrise_angles;
        plan.spawn_speed = rt.highrise_speed;
        plan.spawn_delay = rt.highrise_delay;
    }
    // Stock perks belong to the map, not to the save: re-give each one the plan
    // carries that the player does not hold. setperk, never give_perk —
    // give_perk starts perk_think (_zm_perks.gsc:2062,2152-2176) and a later
    // <perk>_stop notify would then remove a perk the player never bought.
    stock = stock_perks();
    held = who getperks();
    for (i = 0; i < stock.size; i++)
    {
        perk = stock[i];
        if (!scripts\zm\_savequit_ids::string_in(plan.perks, perk)) continue;
        if (!scripts\zm\_savequit_ids::string_in(held, perk)) who setperk(perk);
    }
    if (!scripts\zm\_savequit_core::apply_player(plan, who, rollback, rt.highrise_first_round, "highrise")) return 0;
    if (rollback) return 1;
    report_world(plan.report, state);
    level.sq_restore_report = plan.report;
    scripts\zm\_savequit_buildables_report::warning(plan.report);
    return 1;
}

// Name every map-owned element this version leaves to the stock map. Each
// die-rise-* key has a user-facing sentence in _savequit_buildables_report::
// warning(); the panel renders that sentence, never the raw token.
// Doors and debris are reported only when the save holds some, mirroring
// _savequit_nuketown.gsc:191-196: an empty list is a measured "none open", not
// an omission. The other keys are capability notices and are always emitted.
report_world(report, state)
{
    add(report, "die-rise-machines");
    add(report, "die-rise-power");
    add(report, "die-rise-buildables");
    add(report, "die-rise-pap");
    if (nonempty(state, "doors")) add(report, "die-rise-doors");
    if (nonempty(state, "debris")) add(report, "die-rise-debris");
    add(report, "die-rise-quest-state");
    add(report, "die-rise-escape-pod");
    add(report, "die-rise-elevator-phase");
}

add(report, key)
{
    if (!scripts\zm\_savequit_ids::string_in(report.unsupported, key))
        report.unsupported[report.unsupported.size] = key;
}
