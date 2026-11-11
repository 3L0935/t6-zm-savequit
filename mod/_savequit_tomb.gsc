// Origins (zm_tomb) extension: the six generators, phase S1.
//
// Design (read in place, not restated): research/tomb-generators-staffs.md
// (task t_f1614089). The adapter is the mandatory core with Origins hooks:
//   - capture_power writes `tomb.world` v1 (_savequit_tomb_format) into the
//     existing `power` envelope instead of the generic switch, after the named
//     capture refusals R1-R10 (design §3.2);
//   - plan_world refuses a save that predates the generators (R11) or carries
//     a staff in its loadout (R8, restore side), checks the live map is fresh
//     (design §4.1) and installs the replay in the core power slot;
//   - restore_power (_savequit_tomb_power) is the replay itself. Declaring it
//     is also what keeps the generic switch capability off Origins
//     (_savequit_power::plan): a saved generic.switch "on" can never reach the
//     stock power primitive here (design §7 defect 1).
// Validation, restore, rollback, doors, debris and position are the core's.
//
// Stock references go through getfunction (string paths), never a qualified
// `maps\mp\zm_tomb_*` call: such a reference rejects the whole script file on
// a map that does not load it (research/RECON.md, "An unresolved qualified
// reference rejects the whole script at load, per map"), and this module is
// fused into sq_maps, which every map loads.
//
// Sources cited as in the design: O/ = artifacts/map-compatibility/source/
// zm_tomb_patch/maps/mp/, OZ/ = O/zombies/.
#include scripts\zm\_savequit_players;

register()
{
    if (scripts\zm\_savequit_integration::map_key() != "zm_tomb") return 0;
    rt = scripts\zm\_savequit_integration::install();
    if (isdefined(rt.tomb_registered)) return 1;
    a = spawnstruct();
    a.map = "zm_tomb";
    a.validate = scripts\zm\_savequit_tomb::validate;
    a.capture = scripts\zm\_savequit_tomb::capture;
    a.restore = scripts\zm\_savequit_generic::restore;
    a.plan_world = scripts\zm\_savequit_tomb::plan_world;
    a.capture_power = scripts\zm\_savequit_tomb::capture_power;
    a.restore_power = scripts\zm\_savequit_tomb_power::restore_power;
    // Quests, staffs beyond pristine, the tank, the robots and the Panzer
    // schedule stay unobserved; wonder_quest is retained like the core does.
    a.core_only = 1;
    scripts\zm\_savequit_adapters::register_adapter(a);
    scripts\zm\_savequit_core::snapshot_debris();
    rt.tomb_registered = 1;
    return 1;
}

// --- live readers (read-only) ----------------------------------------------

flag_on(name)
{
    return isdefined(level.flag) && isdefined(level.flag[name]) && level.flag[name];
}

// Entity flag of a zone struct (O/zm_tomb_capture_zones.gsc:527-531; stock
// ent_flag reads self.ent_flag[name]).
ent_on(zone, name)
{
    return isdefined(zone.ent_flag) && isdefined(zone.ent_flag[name]) && zone.ent_flag[name];
}

zone(name)
{
    return level.zone_capture.zones[name];
}

// World clientfield, the builtin behind `level getclientfield`
// (_utility.gsc:2592-2598).
field(name)
{
    return codegetworldclientfield(name);
}

// "" when the registry is the six registered generators, each with its flag
// table; else what is wrong (R4 detail). Registry: level.zone_capture.zones,
// keyed by script_noteworthy (O/zm_tomb_capture_zones.gsc:532).
zones_error()
{
    if (!isdefined(level.zone_capture) || !isdefined(level.zone_capture.zones)) return "registry";
    keys = getarraykeys(level.zone_capture.zones);
    if (keys.size != 6) return "size";
    for (i = 0; i < keys.size; i++)
        if (scripts\zm\_savequit_tomb_format::index_of(keys[i]) < 0) return "name";
    names = scripts\zm\_savequit_tomb_format::names();
    for (i = 0; i < names.size; i++)
        if (!isdefined(zone(names[i]).ent_flag)) return "flags";
    return "";
}

// --- capture (design §3.2) -------------------------------------------------

// "" when the live map is at a stable checkpoint, else the first failing label
// of R1-R10. R4 runs first: every other rule reads the registry it checks.
refusal(player)
{
    if (zones_error().size) return "tomb-zones-unreadable";
    names = scripts\zm\_savequit_tomb_format::names();
    // R1: a capture ramps the progress and holds a refund (:646-653).
    if (flag_on("zone_capture_in_progress")) return "tomb-capture-in-progress";
    for (i = 0; i < names.size; i++)
        if (ent_on(zone(names[i]), "zone_contested")) return "tomb-capture-in-progress";
    // R2: a recapture starts on the same between_round_over the boundary uses
    // (:2148-2157); its zombies and target are live entities.
    if (flag_on("recapture_event_in_progress") || flag_on("generator_under_attack")) return "tomb-recapture-in-progress";
    if (isdefined(level.zone_capture.recapture_target)) return "tomb-recapture-in-progress";
    for (i = 0; i < names.size; i++)
    {
        z = zone(names[i]);
        if (ent_on(z, "attacked_by_recapture_zombies") || ent_on(z, "current_recapture_target_zone"))
            return "tomb-recapture-in-progress";
    }
    // R3: only the two stable states are checkpoints (design §1.3): held at
    // progress 100 and state 2, or zombie-held at progress 0 and state 0 or 4.
    for (i = 0; i < names.size; i++)
    {
        z = zone(names[i]);
        state = field("state_" + names[i]);
        progress = z.n_current_progress;
        if (ent_on(z, "player_controlled"))
        {
            if (!isdefined(progress) || progress != 100 || state != 2) return "tomb-generator-midstate:" + names[i];
        }
        else if (!isdefined(progress) || progress != 0 || (state != 0 && state != 4))
            return "tomb-generator-midstate:" + names[i];
    }
    // R5: a weapon is inside the Pack-a-Punch (:324).
    if (flag_on("pack_machine_in_use")) return "tomb-pap-in-use";
    // R6/R7: the Panzer entity and an armed spawn cannot be replayed
    // (OZ/_zm_ai_mechz.gsc:350-357, :373, :411-418).
    if (isdefined(level.zombie_team))
    {
        ai = getaispeciesarray(level.zombie_team, "all");
        for (i = 0; i < ai.size; i++)
            if (isdefined(ai[i].is_mechz) && ai[i].is_mechz && isalive(ai[i])) return "tomb-mechz-alive";
    }
    if (isdefined(level.mechz_left_to_spawn) && level.mechz_left_to_spawn > 0) return "tomb-mechz-pending";
    // R8: any staff progress (design §5.2).
    element = staff_progress(player);
    if (element.size) return "tomb-staff-progress:" + element;
    // R9: gramophone, vinyls and the chamber are staff prerequisites.
    records = record_fields();
    for (i = 0; i < records.size; i++)
        if (field(records[i]) != 0) return "tomb-gramophone-progress";
    if (flag_on("gramophone_placed") || flag_on("chamber_entrance_opened")) return "tomb-gramophone-progress";
    // R10: the eight-stage Easter egg (O/zm_tomb_ee_main.gsc:72-81).
    if (isdefined(level.n_ee_step) && level.n_ee_step > 0) return "tomb-ee-progress";
    if (flag_on("ee_all_staffs_crafted")) return "tomb-ee-progress";
    return "";
}

// Staff elements in enum order fire=1, air=2, lightning=3, water=4
// (O/zm_tomb_main_quest.gsc:67-70); piece clientfields use these names
// (O/zm_tomb_craftables.gsc:342-357).
elements()
{
    out = [];
    out[0] = "fire";
    out[1] = "air";
    out[2] = "lightning";
    out[3] = "water";
    return out;
}

// Puzzle flag prefixes of the same elements (O/zm_tomb_quest_fire.gsc:15-16,
// quest_air.gsc:14-15, quest_elec.gsc:17-18, quest_ice.gsc:15-16).
puzzles()
{
    out = [];
    out[0] = "fire";
    out[1] = "air";
    out[2] = "electric";
    out[3] = "ice";
    return out;
}

// O/zm_tomb_craftables.gsc:358-363.
record_fields()
{
    out = [];
    out[0] = "piece_record_zm_player";
    out[1] = "piece_record_zm_vinyl_master";
    out[2] = "piece_record_zm_vinyl_air";
    out[3] = "piece_record_zm_vinyl_water";
    out[4] = "piece_record_zm_vinyl_fire";
    out[5] = "piece_record_zm_vinyl_lightning";
    return out;
}

// The element of a staff weapon name, "revive" for staff_revive_zm, "" when
// the name is not a staff. Base, upgraded and melee variants all carry
// "staff_<element>" (W/ dump, design §5.1).
staff_element(name)
{
    if (!isdefined(name) || !issubstr(name, "staff")) return "";
    e = elements();
    for (i = 0; i < e.size; i++)
        if (issubstr(name, "staff_" + e[i])) return e[i];
    return "revive";
}

// "" when every staff is pristine (design §5.2), else the first element that
// is not. Live channels only: craft ledger, piece clientfields, piece count,
// quest_state, puzzle and unlock flags, held weapons, owner clientfield.
staff_progress(player)
{
    e = elements();
    p = puzzles();
    parts = [];
    parts[0] = "gem";
    parts[1] = "ustaff";
    parts[2] = "mstaff";
    parts[3] = "lstaff";
    for (i = 0; i < e.size; i++)
    {
        craftable = "elemental_staff_" + e[i];
        if (isdefined(level.craftables_crafted) && isdefined(level.craftables_crafted[craftable])
            && level.craftables_crafted[craftable]) return e[i];
        for (j = 0; j < parts.size; j++)
            if (field("piece_staff_zm_" + parts[j] + "_" + e[i]) != 0) return e[i];
        if (isdefined(level.num_staffpieces_picked_up) && isdefined(level.num_staffpieces_picked_up[craftable])
            && level.num_staffpieces_picked_up[craftable] > 0) return e[i];
        if (field("quest_state" + (i + 1)) != 0) return e[i];
        if (flag_on(p[i] + "_puzzle_1_complete") || flag_on(p[i] + "_puzzle_2_complete")) return e[i];
        if (flag_on("staff_" + e[i] + "_zm_upgrade_unlocked")) return e[i];
    }
    if (isdefined(player))
    {
        held = player getweaponslist();
        for (i = 0; i < held.size; i++)
        {
            element = staff_element(held[i]);
            if (element.size) return element;
        }
    }
    // Owner clientfield of the solo player (entity 0): the element enum
    // (O/zm_tomb_craftables.gsc:674, :1339).
    owner = field("staff_player1");
    if (owner != 0)
    {
        if (owner >= 1 && owner <= 4) return e[owner - 1];
        return "player1";
    }
    return "";
}

// tomb.world of the live map, or undefined with level.sq_error naming the
// first refusal (adapter contract: a capture refusal returns undefined).
capture_world(player)
{
    label = refusal(player);
    if (label.size)
    {
        level.sq_error = "origins: " + label;
        return undefined;
    }
    names = scripts\zm\_savequit_tomb_format::names();
    held = [];
    for (i = 0; i < names.size; i++)
        if (ent_on(zone(names[i]), "player_controlled")) held[held.size] = names[i];
    // Only consumer: the all_zones_captured_none_lost achievement notify
    // (O/zm_tomb_capture_zones.gsc:316-317).
    return scripts\zm\_savequit_tomb_format::build(held, flag_on("generator_lost_to_recapture_zombies"));
}

// The core capture's power slot (_savequit_capture::power_flags). It cannot
// return undefined into the state tree, so a refusal leaves an empty envelope
// and its label in rt.tomb_refusal; capture() turns that into the refusal.
capture_power()
{
    rt = scripts\zm\_savequit_integration::install();
    rt.tomb_refusal = undefined;
    world = capture_world(sq_solo_player());
    if (isdefined(world)) return world;
    rt.tomb_refusal = level.sq_error;
    return scripts\zm\_savequit_json::obj();
}

capture(phase)
{
    rt = scripts\zm\_savequit_integration::install();
    state = scripts\zm\_savequit_generic::capture(phase);
    if (!isdefined(state)) return undefined;
    if (scripts\zm\_savequit_tomb_format::is_world(scripts\zm\_savequit_json::at(state, "power"))) return state;
    level.sq_error = "origins: tomb.world absent from capture";
    if (isdefined(rt.tomb_refusal) && rt.tomb_refusal.size) level.sq_error = rt.tomb_refusal;
    return undefined;
}

// --- validation and plan (design §4.1, §6) ----------------------------------

// Read-only. The six zone threads finish their init one network frame after
// capture_zones_init_done (O/zm_tomb_capture_zones.gsc:121 threads,
// set_zombie_controlled_area :1435-1440 waits, zone_initialized :537); the
// round gate can open in between, so freshness is awaited, bounded, first.
validate(state)
{
    if (!isdefined(scripts\zm\_savequit_codec::validate(state))) return 0;
    who = sq_solo_player();
    if (!isdefined(who)) return scripts\zm\_savequit_diag::fail("origins: no player");
    wait_fresh();
    plan = scripts\zm\_savequit_core::plan(state, who);
    if (!isdefined(plan)) return scripts\zm\_savequit_diag::fail(level.sq_error);
    return 1;
}

wait_fresh()
{
    for (attempt = 0; attempt < 40; attempt++)
    {
        if (!fresh_error().size) return 1;
        wait 0.05;
    }
    return 0;
}

// "" when the live map is the fresh load the replay expects (design §4.1):
// six zones, init done, every zone zombie-held at progress 0 and state 0, no
// capture or recapture running, and the stock capture transition resolvable.
fresh_error()
{
    if (zones_error().size) return "zones";
    if (!flag_on("capture_zones_init_done")) return "init";
    if (flag_on("zone_capture_in_progress") || flag_on("recapture_event_in_progress")
        || flag_on("generator_under_attack")) return "event";
    names = scripts\zm\_savequit_tomb_format::names();
    for (i = 0; i < names.size; i++)
    {
        z = zone(names[i]);
        if (!ent_on(z, "zone_initialized")) return names[i];
        if (ent_on(z, "player_controlled") || ent_on(z, "zone_contested")
            || ent_on(z, "attacked_by_recapture_zombies") || ent_on(z, "current_recapture_target_zone"))
            return names[i];
        if (!isdefined(z.n_current_progress) || z.n_current_progress != 0) return names[i];
        if (field("state_" + names[i]) != 0) return names[i];
    }
    if (!isdefined(scripts\zm\_savequit_tomb_power::stock_capture())) return "set_player_controlled_area";
    return "";
}

// A staff in the saved loadout (design §7 defect 2): the core would give it
// back as a raw weapon. Refused under R8 until the staff lane (S2) replays
// owner, accessories and the craft.
saved_staff(plan)
{
    for (i = 0; i < plan.weapons.size; i++)
    {
        weapon = plan.weapons[i];
        if (!isdefined(weapon)) continue;
        element = staff_element(weapon.id);
        if (element.size) return element;
    }
    element = staff_element(plan.melee);
    if (element.size) return element;
    for (i = 0; i < plan.equipment.size; i++)
    {
        element = staff_element(plan.equipment[i]);
        if (element.size) return element;
    }
    return "";
}

// The core-only plan minus `map-extension-absent`, plus the generators. Every
// refusal and omission is decided here, before the first mutation.
plan_world(plan, state, player, adapter)
{
    plan.survival = 0;
    plan.has_power = 0;
    plan.replay_power = 0;
    plan.has_craftables = 0;
    asset = scripts\zm\_savequit_store::string(state, "map");
    plan.map = asset;
    power = scripts\zm\_savequit_json::at(state, "power");
    // R11: a v6-v8 Origins save carries generic.switch or {} and no generator
    // set; a five-generator run and a zero-generator run are indistinguishable.
    if (!scripts\zm\_savequit_tomb_format::is_world(power))
        return scripts\zm\_savequit_restore::restore_fail("origins: tomb-save-predates-generators");
    world = scripts\zm\_savequit_tomb_format::parse(power);
    if (!isdefined(world)) return undefined;
    element = saved_staff(plan);
    if (element.size)
        return scripts\zm\_savequit_restore::restore_fail("origins: tomb-staff-progress:" + element);
    miss = fresh_error();
    if (miss.size)
        return scripts\zm\_savequit_restore::restore_fail("origins: tomb-replay-world-not-fresh:" + miss);
    unsupported(plan, "map-private-state-unobserved:" + asset);
    // Named residuals (design §4.4): thread-local schedules the stock
    // restarts on a fresh map.
    if (world.generators.size >= 4 && plan.round >= 10) unsupported(plan, "tomb-recapture-schedule-reset");
    if (plan.round >= 8) unsupported(plan, "tomb-mechz-schedule-reset");
    if (!isdefined(scripts\zm\_savequit_generic::plan_payloads(plan, state))) return undefined;
    // The replay rides the core power slot (_savequit_power::apply), before
    // doors and debris; replay_power stays 0 so no other route reaches
    // restore_power a second time.
    plan.power = power;
    plan.power_asset = asset;
    plan.has_power = 1;
    plan.tomb_world = world;
    plan.extension_power = scripts\zm\_savequit_tomb_power::apply;
    return plan;
}

unsupported(plan, key)
{
    scripts\zm\_savequit_generic::add_unsupported(plan, key);
}
