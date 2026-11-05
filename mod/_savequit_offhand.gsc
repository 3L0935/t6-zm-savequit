// Offhand loadout: lethal grenade, tactical grenade, placeable mine (schema v7).
//
// The identity of each class is SCRIPT state, not an engine getter: the stock
// fields player.current_lethal_grenade / current_tactical_grenade /
// current_placeable_mine (_zm_utility.gsc:3213-3345). takeallweapons() empties
// every held record, offhands included (PC PlayerCmd_takeAllWeapons 0x6263c0),
// so a resume that does not give them back leaves the map's initial lethal.
// Design and evidence: research/offhand-capture.md.
//
// capture() is read-only. plan() decides every slot before the first mutation:
// a slot the current map does not register, or whose give path is unknown, is
// a named omission `offhand:<class>:<id>`, never a bare giveweapon (a grenade
// without its watcher would be a silent dud). A v1-v6 save carries no offhand:
// it is named `offhand` and the offhand is not touched. verify() reruns the
// capture and requires strict equality on every planned slot.
#include scripts\zm\_savequit_json;

// --- identity fields ---------------------------------------------------------

field_value(player, group)
{
    if (group == "lethal") return player.current_lethal_grenade;
    if (group == "tactical") return player.current_tactical_grenade;
    return player.current_placeable_mine;
}

// The per-map registry of a class (_zm_utility.gsc:3213-3229,3260-3276,3308-3324).
registry(group)
{
    if (group == "lethal") return level.zombie_lethal_grenade_list;
    if (group == "tactical") return level.zombie_tactical_grenade_list;
    return level.zombie_placeable_mine_list;
}

registered(group, id)
{
    list = registry(group);
    return isdefined(list) && isdefined(list[id]);
}

// --- capture -----------------------------------------------------------------

// The `offhand` row. A skipped identity (not representable by the codec, or
// already claimed by an earlier class) is counted in level.sq_capture_skipped
// like an odd craftable key, and recorded as no identity.
capture(player)
{
    out = obj();
    names = scripts\zm\_savequit_offhand_format::classes();
    claimed = [];
    for (i = 0; i < names.size; i++)
    {
        id = field_value(player, names[i]);
        if (!isdefined(id) || id == "")
        {
            put(out, names[i], null_node());
            continue;
        }
        if (!scripts\zm\_savequit_codec::text(str(id)) || scripts\zm\_savequit_ids::string_in(claimed, id))
        {
            skip("offhand:" + names[i]);
            put(out, names[i], null_node());
            continue;
        }
        slot = slot_node(player, id);
        if (!isdefined(slot)) return undefined;
        claimed[claimed.size] = id;
        put(out, names[i], slot);
    }
    return out;
}

slot_node(player, id)
{
    held = player hasweapon(id);
    clip = num(0);
    reserve = num(0);
    if (held)
    {
        clip = scripts\zm\_savequit_capture::natural_node(player getweaponammoclip(id));
        if (!isdefined(clip)) return fail("capture: invalid offhand clip for " + id);
        reserve = scripts\zm\_savequit_capture::natural_node(player getweaponammostock(id));
        if (!isdefined(reserve)) return fail("capture: invalid offhand reserve for " + id);
    }
    out = obj();
    put(out, "id", str(id));
    put(out, "held", boolean(held));
    put(out, "clip", clip);
    put(out, "reserve", reserve);
    return out;
}

// Diagnostic cross-check, no save field: a held weapon that no slot of the save
// claims (not a primary, the melee, an equipment or one of the three offhand
// identities) is counted as a named skip, so it can never go unnoticed.
// level.sq_capture_unclaimed keeps the names of the last capture.
cross_check(player, state)
{
    level.sq_capture_unclaimed = [];
    held = player getweaponslist(1);
    if (!isdefined(held) || !isarray(held)) return;
    claimed = [];
    weapons = at(state, "weapons");
    for (i = 0; i < weapons.items.size; i++)
        if (weapons.items[i].kind == "object") claimed[claimed.size] = at(weapons.items[i], "id").value;
    melee = at(state, "melee");
    if (melee.value.size) claimed[claimed.size] = melee.value;
    equipment = at(state, "equipment");
    for (i = 0; i < equipment.items.size; i++) claimed[claimed.size] = equipment.items[i].value;
    offhand = at(state, "offhand");
    names = scripts\zm\_savequit_offhand_format::classes();
    for (i = 0; i < names.size; i++)
    {
        slot = at(offhand, names[i]);
        if (slot.kind == "object") claimed[claimed.size] = at(slot, "id").value;
    }
    for (i = 0; i < held.size; i++)
    {
        name = held[i];
        if (!isdefined(name) || name == "") continue;
        if (scripts\zm\_savequit_ids::string_in(claimed, name)) continue;
        // The held melee is claimed through its registry even when the saved
        // identity is the map default (empty melee row).
        if (isdefined(level.zombie_melee_weapon_list) && isdefined(level.zombie_melee_weapon_list[name])) continue;
        skip("unclaimed:" + name);
    }
}

skip(name)
{
    if (!isdefined(level.sq_capture_skipped)) level.sq_capture_skipped = 0;
    level.sq_capture_skipped = level.sq_capture_skipped + 1;
    if (!isdefined(level.sq_capture_unclaimed)) level.sq_capture_unclaimed = [];
    level.sq_capture_unclaimed[level.sq_capture_unclaimed.size] = name;
}

// --- plan (no mutation) --------------------------------------------------------

// The give path of an identity, or undefined when the core does not know one
// (research/offhand-capture.md Q5). Lethal frag/semtex and the EMP have no
// script watcher: a raw grant is the stock restore (_zm_chugabud.gsc:349-362).
// The cymbal monkey and the claymore need their watcher thread, so they go
// through their stock give function. Moon's two bombs go through the map's own
// offhand give hook when it is defined. Every other identity (time bomb,
// beacon, tomahawk, bouncing betty, a custom map's grenade) is map-owned.
route(group, id)
{
    if (group == "lethal")
    {
        if (id == "frag_grenade_zm" || id == "sticky_grenade_zm") return "raw";
        return undefined;
    }
    if (group == "tactical")
    {
        if (id == "emp_grenade_zm") return "raw";
        if (id == "cymbal_monkey_zm") return "monkey";
        if (id == "zombie_black_hole_bomb" || id == "zombie_quantum_bomb")
            if (isdefined(level.zombiemode_offhand_weapon_give_override)) return "override";
        return undefined;
    }
    if (id == "claymore_zm") return "claymore";
    return undefined;
}

// Sets plan.offhand (undefined when nothing is replayed) and names every
// omission in plan.report.unsupported. Returns undefined only on an invalid
// shape, which the codec already refuses for a decoded save.
plan(plan, state)
{
    plan.offhand = undefined;
    n = at(state, "offhand");
    if (!scripts\zm\_savequit_offhand_format::valid(n))
        return scripts\zm\_savequit_restore::restore_fail("restore: bad offhand");
    if (n.kind == "null")
    {
        add(plan.report, "offhand");
        return 1;
    }
    slots = [];
    names = scripts\zm\_savequit_offhand_format::classes();
    for (i = 0; i < names.size; i++)
    {
        node = at(n, names[i]);
        entry = spawnstruct();
        entry.group = names[i];
        entry.omitted = 0;
        entry.id = undefined;
        entry.held = 0;
        entry.clip = 0;
        entry.reserve = 0;
        entry.route = undefined;
        if (node.kind == "object")
        {
            entry.id = at(node, "id").value;
            entry.held = at(node, "held").value == "true";
            entry.clip = int(at(node, "clip").value);
            entry.reserve = int(at(node, "reserve").value);
            if (registered(entry.group, entry.id)) entry.route = route(entry.group, entry.id);
            if (!isdefined(entry.route))
            {
                entry.omitted = 1;
                add(plan.report, "offhand:" + entry.group + ":" + entry.id);
            }
        }
        slots[slots.size] = entry;
    }
    plan.offhand = slots;
    return 1;
}

add(report, key)
{
    if (!scripts\zm\_savequit_ids::string_in(report.unsupported, key))
        report.unsupported[report.unsupported.size] = key;
}

// --- apply -------------------------------------------------------------------

// Runs after restore_weapons (takeallweapons) and restore_equipment. Fields
// first, so the stock round-start award (award_grenades_for_survivors,
// _zm.gsc:3533-3563) and the claymore refill read the saved identity instead
// of handing out a second lethal; then each held slot through its route; then
// the saved ammunition, clip and reserve, last (the last write wins over the
// two claymores claymore_setup grants).
apply(plan, player)
{
    if (!isdefined(plan.offhand)) return 0;
    for (i = 0; i < plan.offhand.size; i++)
    {
        entry = plan.offhand[i];
        if (entry.omitted) continue;
        // The monkey give writes the tactical field itself, with its notify,
        // but only when it runs: a monkey the map already handed back is not
        // given again, so its identity is still written here.
        if (deferred_identity(player, entry)) continue;
        write_field(player, entry.group, entry.id);
    }
    for (i = 0; i < plan.offhand.size; i++)
    {
        entry = plan.offhand[i];
        if (entry.omitted || !isdefined(entry.id) || !entry.held) continue;
        // Never a second grant of a weapon already held.
        if (!player hasweapon(entry.id)) give(player, entry);
        player setweaponammoclip(entry.id, entry.clip);
        player setweaponammostock(entry.id, entry.reserve);
    }
    return 1;
}

// True when the second pass will call the monkey give, which sets the
// tactical identity itself (_zm_weap_cymbal_monkey.gsc:31-36). Same guard as
// that pass: nothing between the two passes grants a weapon.
deferred_identity(player, entry)
{
    return entry.held && entry.route == "monkey" && !player hasweapon(entry.id);
}

write_field(player, group, id)
{
    if (group == "lethal") player.current_lethal_grenade = id;
    else if (group == "mine") player.current_placeable_mine = id;
    else if (isdefined(id)) player maps\mp\zombies\_zm_utility::set_player_tactical_grenade(id);
    else player.current_tactical_grenade = undefined;
}

give(player, entry)
{
    if (entry.route == "monkey") player maps\mp\zombies\_zm_weap_cymbal_monkey::player_give_cymbal_monkey();
    else if (entry.route == "claymore") player maps\mp\zombies\_zm_weap_claymore::claymore_setup();
    else if (entry.route == "override") player [[level.zombiemode_offhand_weapon_give_override]](entry.id);
    else player giveweapon(entry.id, 0);
}

// --- readback ------------------------------------------------------------------

// Strict equality with the plan on every planned slot; an omitted slot is
// excluded on both sides. Any held weapon registered as an offhand of a class
// must be that class's current identity: an extra lethal left next to the
// restored one fails here (fail-closed). Returns the failing detail, or "".
verify(plan, player)
{
    if (!isdefined(plan.offhand)) return "";
    live = capture(player);
    if (!isdefined(live)) return "offhand capture";
    for (i = 0; i < plan.offhand.size; i++)
    {
        entry = plan.offhand[i];
        if (entry.omitted) continue;
        slot = at(live, entry.group);
        if (!isdefined(entry.id))
        {
            if (slot.kind != "null") return "offhand " + entry.group + " identity";
            continue;
        }
        if (slot.kind != "object" || at(slot, "id").value != entry.id) return "offhand " + entry.group + " identity";
        if ((at(slot, "held").value == "true") != entry.held) return "offhand " + entry.group + " held";
        if (int(at(slot, "clip").value) != entry.clip || int(at(slot, "reserve").value) != entry.reserve)
            return "offhand " + entry.group + " ammo";
    }
    held = player getweaponslist(1);
    if (!isdefined(held) || !isarray(held)) return "offhand weapon list";
    names = scripts\zm\_savequit_offhand_format::classes();
    for (i = 0; i < held.size; i++)
        for (j = 0; j < names.size; j++)
        {
            if (!registered(names[j], held[i])) continue;
            current = field_value(player, names[j]);
            if (!isdefined(current) || current != held[i]) return "offhand extra " + names[j] + " " + held[i];
        }
    return "";
}
