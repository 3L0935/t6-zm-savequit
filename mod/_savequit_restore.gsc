// Replay a saved run at the start of its round.
//
// SPEC v1 §4.2: a T6 match cannot be rebuilt from an engine snapshot, so the
// restore re-applies the consequences of the saved run in an order that is legal
// at this point of the session: scoreboard, loadout, position, then the
// round-derived spawn scalars, and only then the caller releases the driver.
//
// This module never branches on a map name. What it cannot replay generically
// (special power mechanisms, craftables, character identity, quest milestones) is routed to an
// optional adapter passed by the caller and, without one, reported as not
// restored. A map without an adapter therefore loads cleanly with a report; it
// never half-applies a field.
//
// Planning precedes mutation: every required field, saved door/debris id and
// adapter claim is checked before the first engine write. A refused plan leaves
// the world untouched and sets level.sq_error.
#include scripts\zm\_savequit_json;
#include scripts\zm\_savequit_codec;
#include scripts\zm\_savequit_ids;

// Returns the report on success; undefined with level.sq_error when the plan is
// refused (nothing was applied).
restore_state(state, player, adapter)
{
    plan = plan_restore(state, player, adapter);
    if (!isdefined(plan)) return undefined;
    apply_restore(plan, player, adapter);
    report = apply_irreversible(plan, player, adapter);
    if (!isdefined(report)) return scripts\zm\_savequit_adapters::terminal_failure(level.sq_error);
    return report;
}

plan_restore(state, player, adapter)
{
    level.sq_error = "";
    if (!isdefined(state) || state.kind != "object") return restore_fail("restore: no state");
    if (!isdefined(player)) return restore_fail("restore: no player");

    plan = spawnstruct();
    plan.round = restore_int(state, "round");
    plan.points = restore_int(state, "points");
    plan.kills = restore_int(state, "kills");
    plan.downs = restore_int(state, "downs");
    plan.headshots = restore_int(state, "headshots");
    if (!isdefined(plan.round) || plan.round < 1 || plan.round > 255) return restore_fail("restore: bad round");
    if (!isdefined(plan.points) || !isdefined(plan.kills) || !isdefined(plan.downs) || !isdefined(plan.headshots))
        return restore_fail("restore: incomplete scoreboard");
    if (plan.points < 0 || plan.kills < 0 || plan.downs < 0 || plan.headshots < 0)
        return restore_fail("restore: negative scoreboard");

    plan.origin = restore_vector(state, "origin");
    plan.angles = restore_vector(state, "angles");
    if (!isdefined(plan.origin)) return restore_fail("restore: bad origin");
    if (!isdefined(plan.angles)) return restore_fail("restore: bad angles");
    plan.spawn_speed = restore_decimal(state, "spawn_speed");
    plan.spawn_delay = restore_decimal(state, "spawn_delay");
    if (!isdefined(plan.spawn_speed) || plan.spawn_speed < 0) return restore_fail("restore: bad spawn speed");
    if (!isdefined(plan.spawn_delay) || plan.spawn_delay < 0) return restore_fail("restore: bad spawn delay");

    plan.perks = restore_strings(state, "perks");
    plan.solo_lives = restore_int(state, "solo_lives");
    plan.solo_lives_given = restore_int(state, "solo_lives_given");
    plan.solo_free = at(state, "solo_free_quickrevive");
    if (!isdefined(plan.solo_lives) || !isdefined(plan.solo_lives_given))
        return restore_fail("restore: Quick Revive history unavailable (v1/v2 or missing solo counters); start a fresh run");
    if (!scripts\zm\_savequit_codec::natural(at(state, "solo_lives")) || !scripts\zm\_savequit_codec::natural(at(state, "solo_lives_given")) || !scripts\zm\_savequit_codec::valid("optional_natural", plan.solo_free))
        return restore_fail("restore: invalid Quick Revive history");
    plan.equipment = restore_strings(state, "equipment");
    if (!isdefined(plan.perks)) return restore_fail("restore: bad perks");
    if (!isdefined(plan.equipment)) return restore_fail("restore: bad equipment");
    plan.weapons = weapons_from_state(state);
    if (!isdefined(plan.weapons)) return restore_fail("restore: bad weapons");
    plan.melee = restore_text(state, "melee");
    if (!isdefined(plan.melee)) return restore_fail("restore: bad melee");

    plan.report = new_report();
    // Offhand slots are decided here, before the first mutation; a v1-v6 save
    // is a named omission, never a refusal (_savequit_offhand::plan).
    if (!isdefined(scripts\zm\_savequit_offhand::plan(plan, state))) return undefined;
    // B2W emulated perks and DLC5 perk retention, decided before the first
    // mutation; every refusal is a named entry (research/emulated-perks.md).
    if (!isdefined(scripts\zm\_savequit_emulated_perks::plan(plan, state))) return undefined;
    scripts\zm\_savequit_hidden_perks::plan_retention(plan, state);
    // Box, power-up and dog pacing (v10): decided here, named when it cannot apply.
    if (!isdefined(scripts\zm\_savequit_pacing::plan(plan, state))) return undefined;
    character_node = at(state, "character");
    if (!isdefined(character_node) || character_node.kind != "string") return restore_fail("restore: bad character");
    plan.character = character_node.value;

    saved_doors = restore_strings(state, "doors");
    if (!isdefined(saved_doors)) return restore_fail("restore: bad doors");
    plan.doors = scripts\zm\_savequit_restore_doors::resolve_doors(saved_doors, plan);
    saved_debris = restore_strings(state, "debris");
    if (!isdefined(saved_debris)) return restore_fail("restore: bad debris");
    plan.debris = resolve_debris(saved_debris, plan);

    // Map-owned capability planning is delegated to the selected extension.
    // An extension without a world planner gets the compatibility default
    // below; the core itself never names or branches on a map.
    plan.survival = 0;
    plan.has_power = 0;
    plan.replay_power = 0;
    plan.has_craftables = 0;
    if (isdefined(adapter) && isdefined(adapter.plan_world))
    {
        if (!isdefined([[adapter.plan_world]](plan, state, player, adapter))) return undefined;
    }
    else if (!isdefined(plan_world_default(plan, state, player, adapter))) return undefined;
    if (!isdefined(scripts\zm\_savequit_power::plan(plan, state, adapter))) return undefined;
    return plan;
}

// Compatibility planner for an extension that supplies no world planner: it
// routes the capability hooks the adapter does expose and treats the shared
// buildable/deployed payloads as opaque, named unsupported and retained; the
// extension that plans them prepares and replays them (_savequit_buildables_
// plan/_savequit_deployed, called from the extension's own plan_world). A map
// extension owns its own plan_world; the mandatory generic adapter owns a
// different one. Nothing here names a map.
plan_world_default(plan, state, player, adapter)
{
    plan.survival = 0;
    if (isdefined(adapter) && isdefined(adapter.survival))
        plan.survival = [[adapter.survival]]();
    if (plan.survival)
    {
        if (!isdefined(adapter) || !isdefined(adapter.survival_plan))
            return restore_fail("restore: survival policy unavailable");
        return [[adapter.survival_plan]](state, plan);
    }

    // The core only carries the envelope. Only the map provider interprets it.
    if (!isdefined(map_power(plan, state))) return undefined;
    plan.has_power = plan.power.keys.size > 0;
    plan.replay_power = plan.has_power && isdefined(adapter) && isdefined(adapter.restore_power);
    if (plan.has_power && !plan.replay_power && !scripts\zm\_savequit_power::is_generic(plan.power))
        plan.report.unsupported[plan.report.unsupported.size] = "power";

    plan.craftables = [];
    craftables = at(state, "craftables");
    if (!isdefined(craftables) || craftables.kind != "object") return restore_fail("restore: bad craftables");
    has_craftables = 0;
    has_adapter = isdefined(adapter) && isdefined(adapter.restore_craftables) && isdefined(adapter.craftable_known);
    for (i = 0; i < craftables.keys.size; i++)
    {
        name = craftables.keys[i];
        // v4 table data owns replay; the legacy boolean ledger never replays it.
        if (name == "powerswitch") continue;
        // The tables payload decides craftable ownership once, in the shared
        // helper; this fallback route replays only adapter-declared craftables.
        if (!craftable_owned_by_tables(plan, state, name))
        {
            if (!has_adapter)
            {
                plan.report.unsupported[plan.report.unsupported.size] = "craftable:" + name;
                continue;
            }
            if (![[adapter.craftable_known]](name))
            {
                plan.report.unsupported[plan.report.unsupported.size] = "craftable:" + name;
                continue;
            }
            plan.craftables[plan.craftables.size] = name;
            has_craftables = 1;
        }
    }
    plan.has_craftables = has_craftables;

    // Buildable tables, carried pieces and deployed items are map-owned
    // (design §2): an extension without a world planner never replays them, so
    // a recorded payload stays opaque and is named, never dropped silently.
    builds = at(state, "buildables");
    if (scripts\zm\_savequit_generic::has_payload(builds, "tables") || scripts\zm\_savequit_generic::has_payload(builds, "carried"))
    {
        scripts\zm\_savequit_generic::add_unsupported(plan, "buildables");
        scripts\zm\_savequit_generic::add_retained(plan, "buildables");
    }
    if (scripts\zm\_savequit_generic::has_payload(at(state, "deployed"), "items"))
    {
        scripts\zm\_savequit_generic::add_unsupported(plan, "deployed");
        scripts\zm\_savequit_generic::add_retained(plan, "deployed");
    }
    // Character identity is map-owned; v1 records it but cannot re-apply it.
    plan.report.unsupported[plan.report.unsupported.size] = "character";
    return plan;
}

// The map-owned power envelope lives under the shared "power" key; the core
// validates its declared shape once here and hands it to a provider
// uninterpreted (research/generic-core-design.md §4: exactly one provider owns
// power in a plan). Returns 1 with plan.power set; undefined with
// level.sq_error when the envelope is malformed.
map_power(plan, state)
{
    plan.power = at(state, "power");
    if (!scripts\zm\_savequit_codec::valid("map_state", plan.power))
        return restore_fail("restore: bad power");
    return 1;
}

// Shared craftable ownership rule (research/buildables.md:282): a v4 table id
// is "equipname@rounded_x_rounded_y_rounded_z", so the buildables.tables
// payload owns a craftable's replay exactly when some id starts with
// "<name>@"; otherwise the craftable is named unsupported and never applied.
// Returns 1 once the payload has decided the craftable (owned: silent; not
// owned: reported). Returns 0 when the save holds no buildables object and the
// caller routes its own replay decision.
craftable_owned_by_tables(plan, state, name)
{
    payload = at(state, "buildables");
    if (!isdefined(payload) || payload.kind != "object") return 0;
    tables = at(payload, "tables");
    if (isdefined(tables) && tables.kind == "array")
        for (j = 0; j < tables.items.size; j++)
        {
            id = at(tables.items[j], "id");
            if (isdefined(id) && id.kind == "string" && getsubstr(id.value, 0, name.size + 1) == name + "@") return 1;
        }
    plan.report.unsupported[plan.report.unsupported.size] = "craftable:" + name;
    return 1;
}

// Survival has no replayable world machinery. The policy lives with the
// extension that registers the survival hooks; the core only routes them.

apply_restore(plan, player, adapter)
{
    report = plan.report;

    // 1. Scoreboard. Points are restored here so world replay is affordable and
    //    re-asserted at the end, after door/debris consequences have charged.
    level.round_number = plan.round;
    if (plan.round > 1) level.first_round = 0;
    restore_score(plan, player);
    report_entry(report, "round");
    report_entry(report, "scoreboard");

    // 2. Weapons and ammo, then perks and equipment.
    restore_weapons(plan, player);
    report_entry(report, "weapons");
    restore_perks(plan, player);
    report_entry(report, "perks");
    restore_equipment(plan, player);
    report_entry(report, "equipment");
    // After takeallweapons() and the equipment: the saved lethal, tactical and
    // mine, with their identity fields (research/capture.md Q7).
    if (scripts\zm\_savequit_offhand::apply(plan, player)) report_entry(report, "offhand");

    // A core-only plan never relocates in the player phase (retain_position);
    // its saved spot is replayed later by _savequit_position, after the world.
    if (!isdefined(plan.retain_position) || !plan.retain_position)
        restore_position(plan, player, report);
    level.zombie_move_speed = plan.spawn_speed;
    if (!isdefined(level.zombie_vars)) level.zombie_vars = spawnstruct();
    level.zombie_vars["zombie_spawn_delay"] = plan.spawn_delay;
    scripts\zm\_savequit_pacing::apply(plan);
    return report;
}

apply_irreversible(plan, player, adapter)
{
    report = plan.report;
    // Adapter power completes before world/table replay.
    if (isdefined(adapter) && plan.replay_power)
    {
        [[adapter.restore_power]](player, plan.power);
        report_entry(report, "power");
    }
    scripts\zm\_savequit_power::apply(plan);
    apply_world(plan, player, report);

    // 5. Map progression, only where an adapter replays the map's own sequence.
    if (isdefined(adapter))
    {
        if (plan.has_craftables) [[adapter.restore_craftables]](player, plan.craftables);
        if (plan.has_craftables) report_entry(report, "craftables");
    }

    // Map-owned world operations (benches, carried pieces, deployed items) are
    // prepared and applied by the extension that planned them; the core only
    // keeps their slot in the dependency order, after doors and debris.
    if (isdefined(plan.apply_extension_world))
        if (!isdefined([[plan.apply_extension_world]](plan, player))) return undefined;
    if (report.unsupported.size || report.skipped.size) scripts\zm\_savequit_buildables_report::warning(report);
    // Power replay may call stock reenable_quickrevive; saved counters win.
    restore_solo_counters(plan, player);
    restore_score(plan, player);
    return report;
}

// Core world replay for a map without a world extension: recognized doors and
// debris plus best-effort generic switch power. Unsupported payloads are named by the planner and never applied.
apply_core_world(plan, player)
{
    report = plan.report;
    scripts\zm\_savequit_power::apply(plan);
    apply_world(plan, player, report);
    restore_solo_counters(plan, player);
    restore_score(plan, player);
    return report;
}

// 4. Open what was open. Debris opening charges the player, hence the top-up.
apply_world(plan, player, report)
{
    player.score = plan.points + debris_cost(plan);
    before = report.restored.size;
    scripts\zm\_savequit_restore_doors::restore_doors(plan, player);
    // Only claim the category when at least one operation actually reached the
    // world; per-id entries carry the real outcome and an apply failure is never
    // presented as a successful restore.
    if (report.restored.size > before) report_entry(report, "doors");
    before = report.restored.size;
    restore_debris(plan, player);
    if (report.restored.size > before) report_entry(report, "debris");
}

// --- shared player-state tail ------------------------------------------------
//
// A map adapter that owns (or deliberately skips) world replay still applies the
// same player state and reads back the same fields. Every extension calls these,
// so the replay order and the readback cannot drift apart.
sync_perks(plan, who)
{
    current = who getperks();
    character = scripts\zm\_savequit_schema::character_perks();
    for (i = 0; i < current.size; i++)
    {
        // A character perk is live state, not a purchase: a save written on
        // another draw must neither stop it nor notify about it
        // (_savequit_schema::character_perks).
        if (scripts\zm\_savequit_ids::string_in(character, current[i])) continue;
        if (!scripts\zm\_savequit_ids::string_in(plan.perks, current[i]))
            who notify(current[i] + "_stop");
    }
    wait 0.05;
}

verify_player(plan, who, tag)
{
    if (who.score != plan.points || who.kills != plan.kills || who.downs != plan.downs || who.headshots != plan.headshots)
        return readback_fail(tag, "scoreboard");
    if (level.round_number != plan.round || level.zombie_move_speed != plan.spawn_speed || level.zombie_vars["zombie_spawn_delay"] != plan.spawn_delay)
        return readback_fail(tag, "round scalars");
    // The engine settles the player on the ground and clips them into the map,
    // so a perfect match is impossible: restore_position() already accepts up to
    // 2 units, and this readback must use the same allowance or every resume
    // rolls back on a healthy restore.
    if (!isdefined(plan.retain_position) || !plan.retain_position)
    {
        position_error = distancesquared(who.origin, plan.origin);
        angle_error = distancesquared(who.angles, plan.angles);
        if (position_error > 4 || angle_error > 0.01)
            return readback_fail(tag, "position actual=" + who.origin + " expected=" + plan.origin + " delta2=" + position_error + " angles actual=" + who.angles + " expected=" + plan.angles + " delta2=" + angle_error);
        if (scripts\zm\_savequit_ids::string_in(plan.report.skipped, "position")) return readback_fail(tag, "clamped position");
    }
    if (who.lives != plan.solo_lives || level.solo_lives_given != plan.solo_lives_given)
        return readback_fail(tag, "Quick Revive counters");
    if (plan.solo_free.kind == "null")
    {
        if (isdefined(level.solo_game_free_player_quickrevive)) return readback_fail(tag, "Quick Revive free grant");
    }
    else if (!isdefined(level.solo_game_free_player_quickrevive) || level.solo_game_free_player_quickrevive != int(plan.solo_free.value))
        return readback_fail(tag, "Quick Revive free grant");
    current = who getperks();
    // A character perk belongs to the live draw, not to the save: exclude it on
    // BOTH sides, otherwise a male save resumed on a female draw (an extra live
    // perk) or the reverse fails the count and rolls back an honest resume
    // (_savequit_schema::character_perks).
    character = scripts\zm\_savequit_schema::character_perks();
    live = [];
    for (i = 0; i < current.size; i++)
        if (!scripts\zm\_savequit_ids::string_in(character, current[i])) live[live.size] = current[i];
    saved = [];
    for (i = 0; i < plan.perks.size; i++)
        if (!scripts\zm\_savequit_ids::string_in(character, plan.perks[i])) saved[saved.size] = plan.perks[i];
    if (live.size != saved.size) return readback_fail(tag, "perk count");
    for (i = 0; i < saved.size; i++)
        if (!scripts\zm\_savequit_ids::string_in(live, saved[i])) return readback_fail(tag, "perk");
    primaries = who getweaponslistprimaries();
    count = 0;
    for (i = 0; i < plan.weapons.size; i++)
    {
        weapon = plan.weapons[i];
        if (!isdefined(weapon)) continue;
        count++;
        if (!who hasweapon(weapon.id)) return readback_fail(tag, "weapon");
        if (who getweaponammoclip(weapon.id) != weapon.clip || who getweaponammostock(weapon.id) != weapon.reserve)
            return readback_fail(tag, "ammo");
    }
    if (primaries.size != count) return readback_fail(tag, "primary count");
    if (plan.melee.size && !who hasweapon(plan.melee)) return readback_fail(tag, "melee");
    slots = scripts\zm\_savequit_capture::weapon_slots(who);
    if (!isdefined(slots)) return readback_fail(tag, "slots");
    equipment = scripts\zm\_savequit_capture::equipment_ids(who, slots);
    if (equipment.items.size != plan.equipment.size) return readback_fail(tag, "equipment count");
    for (i = 0; i < plan.equipment.size; i++)
        if (!who hasweapon(plan.equipment[i])) return readback_fail(tag, "equipment");
    offhand = scripts\zm\_savequit_offhand::verify(plan, who);
    if (offhand.size) return readback_fail(tag, offhand);
    return 1;
}

// The gate diagnostics are map-independent; keeping them here means a failed
// Nuketown readback also records where the gate held the player.
readback_fail(tag, field)
{
    if (isdefined(level.sq_gate_started))
        field = field + " gate_ms=" + (gettime() - level.sq_gate_started) + " gate_origin=" + level.sq_gate_origin + " gate_angles=" + level.sq_gate_angles;
    return scripts\zm\_savequit_diag::fail(tag + ": readback failed: " + field);
}

restore_score(plan, player)
{
    player.score = plan.points;
    player.kills = plan.kills;
    player.downs = plan.downs;
    player.headshots = plan.headshots;
}

// The melee weapon replay actually grants: the saved identity, else the map's
// declared initial melee, else the stock knife. Map adapters validate this
// same value before any mutation, so the fallback has a single definition.
melee_for(plan)
{
    if (isdefined(plan.melee) && plan.melee.size) return plan.melee;
    if (isdefined(level.zombie_melee_weapon_player_init) && level.zombie_melee_weapon_player_init.size)
        return level.zombie_melee_weapon_player_init;
    return "knife_zm";
}

restore_weapons(plan, player)
{
    player takeallweapons();
    // takeallweapons() also removes the melee weapon, which is not one of the
    // three saved primary slots. The saved melee wins (Bowie knife, taser
    // knuckles), so a purchased upgrade is not silently downgraded to the stock
    // knife; without one, the map's own initial melee is granted.
    melee = scripts\zm\_savequit_restore::melee_for(plan);
    player giveweapon(melee, 0);
    // Keep the script-side melee identity in step with the granted weapon.
    player.current_melee_weapon = melee;
    first = undefined;
    for (i = 0; i < 3; i++)
    {
        weapon = plan.weapons[i];
        if (!isdefined(weapon)) continue;
        if (!isdefined(first)) first = weapon.id;
        player giveweapon(weapon.id, 0);
        player setweaponammoclip(weapon.id, weapon.clip);
        player setweaponammostock(weapon.id, weapon.reserve);
    }
    if (isdefined(first)) player switchtoweaponimmediate(first);
}

restore_perks(plan, player)
{
    current = player getperks();
    granted_quickrevive = 0;
    // Seed the stock grant so its quota branch observes the saved threshold.
    // Do not seed a free grant: give_perk consumes it; reinstate it below.
    level.solo_game_free_player_quickrevive = undefined;
    level.solo_lives_given = plan.solo_lives_given;
    character = scripts\zm\_savequit_schema::character_perks();
    for (i = 0; i < plan.perks.size; i++)
    {
        // Capture never writes a character perk; a legacy payload that holds one
        // must not hand it to a draw that did not grant it
        // (_savequit_schema::character_perks).
        if (scripts\zm\_savequit_ids::string_in(character, plan.perks[i])) continue;
        if (scripts\zm\_savequit_ids::string_in(current, plan.perks[i])) continue;
        if (plan.perks[i] == "specialty_quickrevive")
        {
            granted_quickrevive = 1;
            if (plan.solo_lives_given > 0) level.solo_lives_given = plan.solo_lives_given - 1;
            else level.solo_game_free_player_quickrevive = 1;
        }
        player maps\mp\zombies\_zm_perks::give_perk(plan.perks[i], 0);
    }
    restore_solo_counters(plan, player);
    // give_perk already starts the stock trigger thread when it grants QR.
    // Without a grant (including no held QR), replay the same stock path.
    if (plan.solo_lives_given >= 3 && !granted_quickrevive)
    {
        common_scripts\utility::flag_set("solo_revive");
        player thread maps\mp\zombies\_zm_perks::solo_revive_buy_trigger_move("specialty_quickrevive");
    }
}

restore_solo_counters(plan, player)
{
    player.lives = plan.solo_lives;
    level.solo_lives_given = plan.solo_lives_given;
    level.solo_game_free_player_quickrevive = undefined;
    if (plan.solo_free.kind != "null") level.solo_game_free_player_quickrevive = int(plan.solo_free.value);
}

restore_equipment(plan, player)
{
    for (i = 0; i < plan.equipment.size; i++)
    {
        name = plan.equipment[i];
        if (player hasweapon(name)) continue;
        player giveweapon(name, 0);
        // Equipment is a weapon asset without a meaningful magazine; the stock
        // grant path gives it one round so it is usable.
        player setweaponammoclip(name, 1);
    }
}

// Opened debris deletes its trigger, so replay wakes the stock debris thread the
// same way a forced purchase would; the trigger disappearing is the completion
// signal. The score was topped up by the caller and is re-asserted afterwards.
restore_debris(plan, player)
{
    for (i = 0; i < plan.debris.size; i++)
    {
        ent = plan.debris[i];
        id = scripts\zm\_savequit_ids::entity_id(ent);
        ent notify("trigger", player, 1);
        tries = 0;
        while (debris_present(id) && tries < 40)
        {
            wait 0.05;
            tries++;
        }
        if (debris_present(id)) plan.report.skipped[plan.report.skipped.size] = "debris:" + id;
        else plan.report.restored[plan.report.restored.size] = "debris:" + id;
    }
}

debris_present(id)
{
    ents = getentarray("zombie_debris", "targetname");
    if (!isdefined(ents)) return 0;
    for (i = 0; i < ents.size; i++)
        if (scripts\zm\_savequit_ids::entity_id(ents[i]) == id) return 1;
    return 0;
}

debris_cost(plan)
{
    total = 0;
    for (i = 0; i < plan.debris.size; i++)
    {
        cost = 1000;
        if (isdefined(plan.debris[i].zombie_cost)) cost = int(plan.debris[i].zombie_cost);
        total = total + cost;
    }
    return total;
}

restore_position(plan, player, report)
{
    player setorigin(plan.origin);
    player setplayerangles(plan.angles);
    wait 0.05;
    here = player.origin;
    if (!isdefined(here) || distancesquared(here, plan.origin) > 4)
    {
        // The engine clamped the spot: the player stays at a legal spawn point.
        plan.report.skipped[plan.report.skipped.size] = "position";
        return;
    }
    plan.report.restored[plan.report.restored.size] = "position";
}

resolve_debris(saved, plan)
{
    out = [];
    matched = [];
    ents = getentarray("zombie_debris", "targetname");
    if (isdefined(ents))
    {
        for (i = 0; i < ents.size; i++)
        {
            ent = ents[i];
            id = scripts\zm\_savequit_ids::entity_id(ent);
            if (!isdefined(id) || !id.size) continue;
            if (!scripts\zm\_savequit_ids::string_in(saved, id)) continue;
            matched[matched.size] = id;
            out[out.size] = ent;
        }
    }
    for (i = 0; i < saved.size; i++)
        if (!scripts\zm\_savequit_ids::string_in(matched, saved[i]))
            plan.report.skipped[plan.report.skipped.size] = "debris:" + saved[i];
    return out;
}

new_report()
{
    report = spawnstruct();
    report.restored = [];
    report.skipped = [];
    report.unsupported = [];
    // Payload observed in the save but deliberately not applied (no extension,
    // unknown power model, private map state). Never silently re-interpreted.
    report.retained = [];
    return report;
}

report_entry(report, name)
{
    report.restored[report.restored.size] = name;
}

restore_int(state, key)
{
    n = at(state, key);
    if (!isdefined(n) || n.kind != "number") return undefined;
    return int(n.value);
}

restore_text(state, key)
{
    n = at(state, key);
    if (!isdefined(n) || n.kind != "string") return undefined;
    return n.value;
}

restore_decimal(state, key)
{
    n = at(state, key);
    if (!isdefined(n) || n.kind != "number") return undefined;
    return float(n.value);
}

restore_vector(state, key)
{
    n = at(state, key);
    if (!isdefined(n) || n.kind != "array" || n.items.size != 3) return undefined;
    for (i = 0; i < 3; i++)
        if (n.items[i].kind != "number") return undefined;
    return (float(n.items[0].value), float(n.items[1].value), float(n.items[2].value));
}

restore_strings(state, key)
{
    n = at(state, key);
    out = [];
    if (!isdefined(n) || n.kind != "array") return out;
    for (i = 0; i < n.items.size; i++)
    {
        if (n.items[i].kind != "string" || !n.items[i].value.size) return undefined;
        out[out.size] = n.items[i].value;
    }
    return out;
}

// Exactly two ordered slots; null means empty.
weapons_from_state(state)
{
    n = at(state, "weapons");
    if (!isdefined(n) || n.kind != "array" || n.items.size != 3) return undefined;
    out = [];
    out[0] = undefined;
    out[1] = undefined;
    out[2] = undefined;
    for (i = 0; i < 3; i++)
    {
        w = n.items[i];
        if (w.kind == "null") continue;
        if (w.kind != "object") return undefined;
        id = at(w, "id");
        clip = at(w, "clip");
        reserve = at(w, "reserve");
        if (!isdefined(id) || id.kind != "string" || !id.value.size) return undefined;
        if (!isdefined(clip) || clip.kind != "number") return undefined;
        if (!isdefined(reserve) || reserve.kind != "number") return undefined;
        record = spawnstruct();
        record.id = id.value;
        record.clip = int(clip.value);
        record.reserve = int(reserve.value);
        out[i] = record;
    }
    return out;
}

restore_fail(message)
{
    level.sq_error = message;
    return undefined;
}
