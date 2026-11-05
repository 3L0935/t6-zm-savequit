// Die Rise extension, selected by the exact launch tuple in the static registry.
//
// Step 2 lot 1 (research/die-rise-step2-design.md): the player profile, plus
// the map-owned payload highrise.world v1 (_savequit_highrise_format) with
// power, the perk machine layout and sliquifier.bought. Power is replayed by
// _savequit_highrise_power through the stock switch; the saved layout is put
// back before the stock linkage by _savequit_highrise_machines on top of the
// map-agnostic _savequit_anchor_layout module. Benches, carried pieces,
// deployed items and quest state stay refused (lot 2). A legacy
// highrise.player save still resumes as player-only.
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
    // The core capture keeps the player profile; capture() below replaces it
    // with the live highrise.world payload, which has a named refusal.
    a.capture_power = scripts\zm\_savequit_highrise::profile;
    // Owning restore_power keeps the generic switch capability off this map
    // (_savequit_power.gsc::plan). restore() calls it itself, in order.
    a.restore_power = scripts\zm\_savequit_highrise_power::restore_power;
    scripts\zm\_savequit_adapters::register_adapter(a);
    scripts\zm\_savequit_core::snapshot_debris();
    rt.highrise_registered = 1;
    // Pre-linkage window: put a saved machine layout back now, before
    // random_elevator_perks links the machines (design Q2bis, option (b)).
    scripts\zm\_savequit_highrise_machines::apply_saved();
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
    world = undefined;
    power = scripts\zm\_savequit_json::at(state, "power");
    if (scripts\zm\_savequit_highrise_format::is_world(power))
    {
        world = scripts\zm\_savequit_highrise_format::parse(power);
        if (!isdefined(world)) return 0;
        if (world.bought && !slipgun_complete(state))
            return scripts\zm\_savequit_diag::fail("die-rise: sliquifier bought without a complete table");
    }
    if (progression(state))
        return scripts\zm\_savequit_diag::fail("die-rise: map progression is not restorable in this version");
    if (isdefined(world))
    {
        // The forced Quick Revive anchor is map data: a save that puts QR
        // elsewhere was not written on this map's draw.
        forced = scripts\zm\_savequit_highrise_machines::forced_key();
        if (!isdefined(forced))
            return scripts\zm\_savequit_diag::fail("die-rise: machine-layout-unreadable (forced Quick Revive)");
        if (scripts\zm\_savequit_highrise_format::key_of(world.layout, "specialty_quickrevive") != forced)
            return scripts\zm\_savequit_diag::fail("die-rise: forced-revive-moved");
        if (!scripts\zm\_savequit_highrise_power::preflight(world.power)) return 0;
    }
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

// Refuse map-owned progression that this extension cannot replay. The power
// envelope must be exactly the declared player profile or a highrise.world
// payload (validated by its parser in validate()): any other model, version or
// data would be applied by nobody and must not silently pass.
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
    power = scripts\zm\_savequit_json::at(state, "power");
    if (!matches_profile(power) && !scripts\zm\_savequit_highrise_format::is_world(power)) return 1;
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

// A complete slipgun_zm table in the v6 buildables payload: the only state in
// which the stock stub can carry bought = 1 (_zm_buildables.gsc:2089).
slipgun_complete(state)
{
    tables = scripts\zm\_savequit_json::at(scripts\zm\_savequit_json::at(state, "buildables"), "tables");
    if (!isdefined(tables) || tables.kind != "array") return 0;
    for (i = 0; i < tables.items.size; i++)
    {
        id = scripts\zm\_savequit_json::at(tables.items[i], "id");
        current = scripts\zm\_savequit_json::at(tables.items[i], "state");
        if (!isdefined(id) || id.kind != "string" || getsubstr(id.value, 0, 11) != "slipgun_zm@") continue;
        if (isdefined(current) && current.kind == "string" && current.value == "complete") return 1;
    }
    return 0;
}

// The live highrise.world payload, or undefined with a named refusal.
capture_world()
{
    power = scripts\zm\_savequit_highrise_power::live();
    if (!isdefined(power)) return refuse("die-rise: power-unreadable");
    layout = scripts\zm\_savequit_highrise_machines::read_linked();
    if (!isdefined(layout)) return undefined;
    bought = sliquifier_bought();
    if (!isdefined(bought)) return undefined;
    return scripts\zm\_savequit_highrise_format::build(power, layout, bought);
}

// stub.bought is the stock "taken at least once" bit of the Sliquifier bench
// (_zm_buildables.gsc:2089). The stub is registered for every Die Rise match
// (zm_highrise_buildables.gsc:91-101): a missing one is refused, not guessed.
sliquifier_bought()
{
    if (isdefined(level.buildable_stubs))
        for (i = 0; i < level.buildable_stubs.size; i++)
        {
            stub = level.buildable_stubs[i];
            if (!isdefined(stub.equipname) || stub.equipname != "slipgun_zm") continue;
            return isdefined(stub.bought) && stub.bought;
        }
    level.sq_error = "die-rise: sliquifier-unreadable";
    return undefined;
}

// Capture refusals return undefined (the adapter contract); diag::fail
// returns 0, which a caller would take for a snapshot.
refuse(message)
{
    level.sq_error = message;
    return undefined;
}

capture(phase)
{
    // At the map-start gate the linkage races the panel (design Q6): wait for
    // perks_ready, bounded, before reading the layout. Nothing is mutated yet.
    if (phase == "pre_restore" && !scripts\zm\_savequit_highrise_machines::wait_ready())
        return refuse("die-rise: perks-not-ready");
    state = scripts\zm\_savequit_core::capture(sq_solo_player());
    if (!isdefined(state)) return undefined;
    world = capture_world();
    if (!isdefined(world)) return undefined;
    scripts\zm\_savequit_json::put(state, "power", world);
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
    // validate() already parsed it; a rollback replays the player only.
    world = undefined;
    power = scripts\zm\_savequit_json::at(state, "power");
    if (!rollback && scripts\zm\_savequit_highrise_format::is_world(power))
    {
        world = scripts\zm\_savequit_highrise_format::parse(power);
        if (!isdefined(world)) return 0;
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
    if (isdefined(world))
    {
        // Player before power (design Q6.3). The switch notify is the
        // irreversible boundary: no rollback after it, the gate stays held.
        if (scripts\zm\_savequit_highrise_power::live() != world.power) rt.restore_irreversible = 1;
        if (!scripts\zm\_savequit_highrise_power::restore_power(who, power)) return 0;
        plan.report.restored[plan.report.restored.size] = "power";
        // The layout was replayed at init when the window was open. Compare
        // the fresh linked layout with the saved one; a closed window keeps
        // the fresh draw with a named warning, never a failed resume.
        fresh = scripts\zm\_savequit_highrise_machines::read_linked();
        if (isdefined(fresh) && scripts\zm\_savequit_highrise_format::same_layout(fresh, world.layout))
            plan.report.restored[plan.report.restored.size] = "machines";
        else add(plan.report, "die-rise-machine-layout");
    }
    report_world(plan.report, state, world);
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
// A highrise.world save restores power and the machine layout (restore()), so
// only a legacy player-only save names those two.
report_world(report, state, world)
{
    if (!isdefined(world))
    {
        add(report, "die-rise-machines");
        add(report, "die-rise-power");
    }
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
