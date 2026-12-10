// Live state capture for the inter-round save point.
//
// Read-only against the game: builds the schema state tree and publishes it
// through _savequit_store. Nothing here waits, threads or installs a hook; the
// round driver must call it synchronously at the boundary. Every required field
// fails loud (level.sq_error) instead of saving a half state. Door identities
// that cannot be derived or that collide are skipped individually and counted in
// level.sq_capture_skipped; restore owns the unknown-id skip.
// See research/capture.md for evidence and coverage limits.
#include scripts\zm\_savequit_json;
#include scripts\zm\_savequit_codec;
#include scripts\zm\_savequit_store;
#include scripts\zm\_savequit_ids;

capture_state(player)
{
    if (!isdefined(player)) return fail("capture: no player");
    // Refusals that must run before any row is read (research/prison.md
    // §6 order). First the Mob afterlife C9 and G, keyed on the level
    // discriminant, not on the selected adapter: a ghost-phase save is never
    // written, even by the core alone (design §2.3). Then the selected
    // extension's own refusals, if it declares any.
    refusal = scripts\zm\_savequit_prison_afterlife::capture_refusal(player);
    if (!refusal.size) refusal = extension_refusal(player);
    if (refusal.size) return fail(refusal);
    launch = scripts\zm\_savequit_integration::launch_identity();
    if (!isdefined(launch)) return fail("capture: launch identity unavailable");
    map_key = scripts\zm\_savequit_store::string(launch, "asset");
    if (!isdefined(level.round_number)) return fail("capture: no round number");
    if (!isdefined(player.characterindex)) return fail("capture: no character index");

    state = obj();
    put(state, "map", str(map_key));
    put(state, "launch", launch);
    put(state, "round", natural_node(level.round_number));
    // Legacy v1 informational uptime. Store publication order drives recency.
    put(state, "timestamp", natural_node(gettime()));
    put(state, "character", str("" + int(player.characterindex)));
    put(state, "points", natural_node(player.score));
    put(state, "kills", natural_node(player.kills));
    put(state, "downs", natural_node(player.downs));
    put(state, "headshots", natural_node(player.headshots));
    put(state, "perks", perk_ids(player));
    // B2W emulated perks getperks() cannot see (schema v8); null off B2W.
    emulated = scripts\zm\_savequit_emulated_perks::capture(player);
    if (!isdefined(emulated)) return undefined;
    put(state, "emulated_perks", emulated);
    // Mob afterlife drain counters (schema v9); null off an afterlife map.
    afterlife = scripts\zm\_savequit_prison_afterlife::capture_row(player);
    if (!isdefined(afterlife)) return undefined;
    put(state, "afterlife", afterlife);
    put(state, "solo_lives", optional_natural(player.lives));
    put(state, "solo_lives_given", optional_natural(level.solo_lives_given));
    put(state, "solo_free_quickrevive", optional_natural(level.solo_game_free_player_quickrevive));
    slots = weapon_slots(player);
    if (!isdefined(slots)) return undefined;
    put(state, "weapons", slots);
    put(state, "melee", melee_id(player));
    put(state, "equipment", equipment_ids(player, slots));
    position = vector_node(player.origin);
    if (!isdefined(position)) return undefined;
    put(state, "origin", position);
    facing = vector_node(player.angles);
    if (!isdefined(facing)) return undefined;
    put(state, "angles", facing);
    // Zone is derived from the origin at restore time; v1 records it empty.
    put(state, "zone", str(""));
    put(state, "doors", door_ids());
    debris = debris_ids();
    if (!isdefined(debris)) return undefined;
    put(state, "debris", debris);
    // Power is observed live, including an explicit unknown when undeclared.
    put(state, "power", power_flags());
    put(state, "craftables", craftable_flags());
    // Offhand after melee/equipment and after door_ids() reset the skip
    // counter: a skipped identity or an unclaimed held weapon is counted.
    offhand = scripts\zm\_savequit_offhand::capture(player);
    if (!isdefined(offhand)) return undefined;
    put(state, "offhand", offhand);
    scripts\zm\_savequit_offhand::cross_check(player, state);
    put(state, "buildables", scripts\zm\_savequit_buildables_capture::snapshot(player));
    deployed = scripts\zm\_savequit_deployed::snapshot(player);
    if (!isdefined(deployed)) return undefined;
    put(state, "deployed", deployed);
    // Quest milestones are map-owned and unobserved by the core; v1 records
    // only what a core-only resume retained rather than guessing.
    // The DLC5 Easter-egg perk retention rides in it as a flag, never replayed
    // (_savequit_hidden_perks).
    quest = retained_unobserved("wonder_quest", obj());
    // Mob capture notes (afterlife grace, Brutus locks) ride here too, as
    // omission names the restore reports (_savequit_prison_afterlife).
    quest = scripts\zm\_savequit_prison_afterlife::capture_notes(player, quest);
    put(state, "wonder_quest", scripts\zm\_savequit_hidden_perks::capture_retention(player, quest));
    // Path-dependent spawn scalars: the driver updates both before the round
    // increment, so at the post-increment boundary they already describe the
    // round being saved. Restore must reapply them before releasing the hold.
    put(state, "spawn_speed", decimal_node(level.zombie_move_speed));
    if (!isdefined(level.zombie_vars) || !isdefined(level.zombie_vars["zombie_spawn_delay"])) return fail("capture: no spawn delay");
    put(state, "spawn_delay", decimal_node(level.zombie_vars["zombie_spawn_delay"]));
    // Box, power-up and dog pacing (schema v10); each part null when unobserved.
    put(state, "pacing", scripts\zm\_savequit_pacing::capture_row());
    if (!isdefined(scripts\zm\_savequit_codec::validate(state))) return undefined;
    return state;
}

// Caller contract: only quit after this returns 1. undefined means the save
// was refused and level.sq_error holds the reason.
// Capture and the load gate accept any well-formed matching launch identity.
// The static registry selects an extension; an absent tuple uses the core alone.
capture_and_write(player, pending)
{
    state = capture_state(player);
    if (!isdefined(state)) return undefined;
    // Perma perks: diagnostic only, no save field (_savequit_hidden_perks).
    scripts\zm\_savequit_hidden_perks::note_perma(player, "save");
    return scripts\zm\_savequit_store::write(state, pending);
}

natural_node(value)
{
    if (!isdefined(value)) return fail("capture: missing number");
    value_int = int(value);
    if (value_int < 0) return fail("capture: negative number");
    return num(value_int);
}

decimal_node(value)
{
    if (!isdefined(value)) return fail("capture: missing decimal");
    text = decimal_text(value);
    if (!isdefined(text)) return undefined;
    return num(text);
}

// A GSC vector is an inline triple, not an array: `.size` raises a script
// error on it (Scr_EvalSizeValue only accepts strings and object refs), so the
// components are indexed directly, as stock scripts do (_compass.gsc:17-18).
vector_node(value)
{
    if (!isdefined(value)) return fail("capture: missing vector");
    out = arr();
    for (i = 0; i < 3; i++)
    {
        if (!isdefined(value[i])) return fail("capture: incomplete vector");
        text = decimal_text(value[i]);
        if (!isdefined(text)) return undefined;
        push(out, num(text));
    }
    return out;
}

// Explicit millimetre/degree conversion: engine float formatting is not part of
// the contract, so the capture adapter chooses the decimal representation.
decimal_text(value)
{
    if (!isdefined(value)) return undefined;
    negative = 0;
    if (value < 0)
    {
        negative = 1;
        value = -value;
    }
    // int() wraps instead of failing, so an out-of-range input would be
    // silently deformed. 2147483 s bounds whole*1000 below INT32_MAX.
    if (value > 2147483) return fail("capture: decimal out of range");
    whole = int(value);
    fraction = int((value - whole) * 1000 + 0.5);
    if (fraction > 999)
    {
        whole = whole + 1;
        fraction = 0;
    }
    text = "" + whole;
    if (fraction > 0)
    {
        digits = "" + fraction;
        while (digits.size < 3) digits = "0" + digits;
        while (getsubstr(digits, digits.size - 1, digits.size) == "0") digits = getsubstr(digits, 0, digits.size - 1);
        text = text + "." + digits;
    }
    if (negative && (whole > 0 || fraction > 0)) text = "-" + text;
    return text;
}

weapon_slots(player)
{
    slots = arr();
    count = 0;
    primaries = player getweaponslistprimaries();
    if (isdefined(primaries) && !isarray(primaries)) return fail("capture: unexpected primary list");
    if (isdefined(primaries))
    {
        for (i = 0; i < primaries.size; i++)
        {
            name = primaries[i];
            if (!isdefined(name) || !name.size) continue;
            if (count >= 3) return fail("capture: more than three primaries");
            record = weapon_record(player, name);
            if (!isdefined(record)) return undefined;
            push(slots, record);
            count = count + 1;
        }
    }
    while (count < 3)
    {
        push(slots, null_node());
        count = count + 1;
    }
    return slots;
}

weapon_record(player, name)
{
    clip = natural_node(player getweaponammoclip(name));
    if (!isdefined(clip)) return fail("capture: invalid clip for " + name);
    stock = natural_node(player getweaponammostock(name));
    if (!isdefined(stock)) return fail("capture: invalid reserve for " + name);
    upgrade = 0;
    if (isdefined(level.zombie_weapons_upgraded) && isdefined(level.zombie_weapons_upgraded[name])) upgrade = 1;
    record = obj();
    put(record, "id", str(name));
    put(record, "clip", clip);
    put(record, "reserve", stock);
    put(record, "upgrade", num(upgrade));
    return record;
}

in_slots(slots, name)
{
    for (i = 0; i < slots.items.size; i++)
    {
        record = slots.items[i];
        if (record.kind == "null") continue;
        if (at(record, "id").value == name) return 1;
    }
    return 0;
}

// The melee weapon is not one of the three primary slots and takeallweapons()
// removes it on restore, so it is saved separately. The map registers its melee
// weapons in level.zombie_melee_weapon_list; the one the player actually holds
// wins (Bowie knife, taser knuckles, a map's sickle), and current_melee_weapon
// is the fallback stock keeps for scripted melee swaps.
melee_id(player)
{
    if (isdefined(level.zombie_melee_weapon_list))
    {
        keys = getarraykeys(level.zombie_melee_weapon_list);
        for (i = 0; i < keys.size; i++)
        {
            name = keys[i];
            if (!isdefined(name) || !name.size) continue;
            if (player hasweapon(name)) return str(name);
        }
    }
    if (isdefined(player.current_melee_weapon) && player.current_melee_weapon.size)
        return str(player.current_melee_weapon);
    return str("");
}

// Equipment registry keys are the weapon names the map registered. A held item
// already occupying a weapon slot stays there (ammo is authoritative).
equipment_ids(player, slots)
{
    out = arr();
    if (!isdefined(level.zombie_equipment_list)) return out;
    keys = getarraykeys(level.zombie_equipment_list);
    for (i = 0; i < keys.size; i++)
    {
        name = keys[i];
        if (!isdefined(name) || !name.size) continue;
        if (in_slots(slots, name)) continue;
        if (!player hasweapon(name)) continue;
        push(out, str(name));
    }
    return out;
}

perk_ids(player)
{
    out = arr();
    list = player getperks();
    character = scripts\zm\_savequit_schema::character_perks();
    if (!isdefined(list) || !isarray(list)) return fail("capture: unexpected perk list");
    for (i = 0; i < list.size; i++)
    {
        name = list[i];
        if (!isdefined(name) || !name.size) continue;
        // The character draw grants specialty_gpsjammer on a female model; it is
        // live state, never progression, so a save must not carry it
        // (_savequit_schema::character_perks).
        if (scripts\zm\_savequit_ids::string_in(character, name)) continue;
        // The schema requires unique ids; a duplicate from the engine's perk
        // getter would otherwise reject every save.
        if (in_list(out, name)) continue;
        push(out, str(name));
    }
    return out;
}

// Map-owned payload kept by a core-only resume, for fields the core cannot
// observe at all (quest milestones). Only the mandatory fallback sets
// `rt.retained_state`, and only while it is the selected adapter, so a map
// extension and a fresh run keep their own live capture.
//
// This is deliberately narrower than "keep everything the restore retained":
// buildables, deployed equipment and craftables are observed through stock
// level fields that also exist on a custom map. A live observation is
// authoritative there; substituting the retained tree would silently drop what
// the player built, deployed or crafted during the round that follows a generic
// resume.
retained_unobserved(key, live)
{
    if (key != "wonder_quest") return live;
    rt = scripts\zm\_savequit_integration::install();
    if (!isdefined(rt.retained_state)) return live;
    a = scripts\zm\_savequit_adapters::adapter();
    if (!isdefined(a) || !isdefined(a.core_only) || !a.core_only) return live;
    node = scripts\zm\_savequit_json::at(rt.retained_state, key);
    if (!isdefined(node)) return live;
    return node;
}

// The selected extension's capture refusal: "" or the refusal name.
extension_refusal(player)
{
    adapter = scripts\zm\_savequit_adapters::adapter();
    if (!isdefined(adapter) || !isdefined(adapter.capture_refusal)) return "";
    return [[adapter.capture_refusal]](player);
}

power_flags()
{
    adapter = scripts\zm\_savequit_adapters::adapter();
    if (!isdefined(adapter) || !isdefined(adapter.capture_power))
        return scripts\zm\_savequit_power::capture();
    return [[adapter.capture_power]]();
}

craftable_flags()
{
    out = obj();
    if (!isdefined(level.buildables_built)) return out;
    keys = getarraykeys(level.buildables_built);
    for (i = 0; i < keys.size; i++)
    {
        name = keys[i];
        if (!isdefined(name) || !name.size) continue;
        if (!level.buildables_built[name]) continue;
        // Same rule as an unresolvable door: a key the codec cannot carry is
        // skipped on its own and counted. One odd registry key must never cost
        // the whole save.
        if (!scripts\zm\_savequit_codec::text(str(name)))
        {
            level.sq_capture_skipped = level.sq_capture_skipped + 1;
            continue;
        }
        put(out, name, boolean(1));
    }
    return out;
}

door_ids()
{
    out = arr();
    level.sq_capture_skipped = 0;
    doors = getentarray("zombie_door", "targetname");
    if (!isdefined(doors)) return out;
    for (i = 0; i < doors.size; i++)
    {
        door = doors[i];
        if (!isdefined(door)) continue;
        if (!isdefined(door._door_open) || door._door_open != 1) continue;
        name = scripts\zm\_savequit_ids::entity_id(door);
        if (!isdefined(name) || !name.size)
        {
            level.sq_capture_skipped = level.sq_capture_skipped + 1;
            continue;
        }
        if (in_list(out, name))
        {
            level.sq_capture_skipped = level.sq_capture_skipped + 1;
            continue;
        }
        push(out, str(name));
    }
    return out;
}

// Opened debris deletes its trigger and its target junk on the generic stock
// path, so an opened one cannot be enumerated after the fact: opened = snapshot
// - still present. The snapshot therefore belongs to level init (main.gsc,
// generic::register); it is taken once and never refreshed by a later adapter
// registration. A map-level custom_debris_function is different (measured on a
// stock map: artifacts/map-compatibility/source/zm_nuked_patch/maps/mp/zm_nuked.gsc:1048-1162):
// it sets the trigger's script_flag tokens and breaks out without deleting the
// trigger. The snapshot therefore also records each trigger's script_flag, and a
// set flag counts as opened. Restore re-derives the same ids.
//
// The per-id flag registry is two parallel arrays, never a spawnstruct
// subscripted by any key: the guest VM raises "struct is not an array" on a
// struct subscript (measured on zm_ccube_u_waw, 2026-11-10: eight debris
// entities, the registry read and the registry write each failed per entity,
// engine offsets +133 and +195 in _savequit_capture::snapshot_debris;
// t6requiem_log.txt in the evidence pack). gsc-tool compiles every subscript to
// OP_EvalArray whatever the key, literal ("lit"), runtime (name) or computed
// (name + ""); only s.field is a field op. Subscripts are safe on arrays only:
// capture_state's level.zombie_vars["zombie_spawn_delay"] worked on that same
// run because zombie_vars is an array (stock _zm.gsc:853), like the
// level.sq_lookup tables and _savequit_json::put. The offline oracle models the
// raise for every key shape; GSCDebrisStructSubscriptMutationTests reintroduces
// a struct subscript here and must go red.
snapshot_debris()
{
    // Init snapshot is unique per level: the first caller owns it. A map
    // extension can register late (registry::select retries at the first
    // adapter use, once the launch tuple becomes readable), and retaking the
    // snapshot there would see an already-opened debris trigger missing and
    // silently write it back closed on the next restore. `level` is per level
    // load, so its presence means this level's snapshot already ran.
    if (isdefined(level.sq_debris_all)) return level.sq_debris_all.size;
    level.sq_debris_all = scripts\zm\_savequit_ids::present_ids("zombie_debris");
    level.sq_debris_flag_ids = [];
    level.sq_debris_flag_flags = [];
    level.sq_debris_unresolved = 0;
    ents = getentarray("zombie_debris", "targetname");
    if (!isdefined(ents)) return 0;
    for (i = 0; i < ents.size; i++)
    {
        name = scripts\zm\_savequit_ids::entity_id(ents[i]);
        if (!isdefined(name) || !name.size)
        {
            level.sq_debris_unresolved = level.sq_debris_unresolved + 1;
            continue;
        }
        if (debris_flag_at(name) >= 0) continue;
        if (!isdefined(ents[i].script_flag) || !ents[i].script_flag.size) continue;
        level.sq_debris_flag_ids[level.sq_debris_flag_ids.size] = name;
        level.sq_debris_flag_flags[level.sq_debris_flag_flags.size] = ents[i].script_flag;
    }
    return level.sq_debris_all.size;
}

debris_ids()
{
    out = arr();
    if (!isdefined(level.sq_debris_all)) return out;
    // An identity init could not resolve means this map's debris set is not
    // trustworthy: opened debris would replay wrong and closed debris would
    // stay closed. Refuse like any other required field the capture cannot
    // observe: level.sq_error carries the reason and the write never runs, so
    // no report channel can clear it (store::write resets level.sq_error on
    // entry; the diag trace belongs to the other fail() graph, never this one).
    if (isdefined(level.sq_debris_unresolved) && level.sq_debris_unresolved)
        return fail("capture: " + level.sq_debris_unresolved + " debris identities unresolvable");
    present = scripts\zm\_savequit_ids::present_ids("zombie_debris");
    for (i = 0; i < level.sq_debris_all.size; i++)
    {
        name = level.sq_debris_all[i];
        if (scripts\zm\_savequit_ids::string_in(present, name) && !debris_flagged(name)) continue;
        push(out, str(name));
    }
    return out;
}

// Index of name in the init flag registry, or -1. Integer keys only: a struct
// subscript is not a safe access on the guest VM whatever the key (see
// snapshot_debris), so the registry is scanned linearly, like _savequit_json::at.
debris_flag_at(name)
{
    if (!isdefined(level.sq_debris_flag_ids)) return -1;
    for (i = 0; i < level.sq_debris_flag_ids.size; i++)
        if (level.sq_debris_flag_ids[i] == name) return i;
    return -1;
}

// A debris counts as opened when one of the flags its trigger declared at init
// is set. The generic path deletes the trigger; Nuketown's custom path keeps it
// and sets these flags, so presence alone is not the answer there.
debris_flagged(name)
{
    at = debris_flag_at(name);
    if (at < 0) return 0;
    declared = level.sq_debris_flag_flags[at];
    if (!isdefined(declared) || !declared.size) return 0;
    tokens = strtok(declared, ",");
    for (i = 0; i < tokens.size; i++)
    {
        flag = tokens[i];
        if (!isdefined(flag) || !flag.size) continue;
        if (isdefined(level.flag) && isdefined(level.flag[flag]) && level.flag[flag]) return 1;
    }
    return 0;
}

in_list(list, name)
{
    for (i = 0; i < list.items.size; i++) if (list.items[i].value == name) return 1;
    return 0;
}

optional_natural(value)
{
    if (!isdefined(value)) return null_node();
    return natural_node(value);
}
