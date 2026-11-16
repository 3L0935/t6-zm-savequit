// Origins (zm_tomb) extension: the six generators, the records, the gramophone,
// the chamber and the Panzer cadence.
//
// Designs (read in place, not restated): research/tomb-generators-staffs.md
// (generators, task t_f1614089) and research/tomb-staffs-s2.md (the staff lane,
// task t_1426f1e7: §4 records/gramophone/chamber/discs, §7 Panzer cadence,
// §12 refusals). The adapter is the mandatory core with Origins hooks:
//   - capture_power writes `tomb.world` (_savequit_tomb_format, v2) into the
//     existing `power` envelope instead of the generic switch, after the named
//     capture refusals R1-R10 (design §3.2) and the world refusals below;
//   - plan_world refuses a save that predates the generators (R11) or carries a
//     staff in its loadout (R8, restore side; the staff lane replays them and
//     stays its own card), checks the live map is fresh (design §4.1) and
//     installs the replay in the core power slot;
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
// Sources cited as in the designs: O/ = artifacts/map-compatibility/source/
// zm_tomb_patch/maps/mp/, OZ/ = O/zombies/, C/ = the common zone copies.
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
    // Staff progress, the tank, the robots and the Easter egg past its
    // automatic steps stay refused (design §12); wonder_quest is retained
    // like the core does.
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

// "0" when undefined, so the payload never carries a null.
num_of(value)
{
    if (!isdefined(value)) return 0;
    return value;
}

// "0" or "1" for a live boolean field.
on_of(value)
{
    if (!isdefined(value) || !value) return 0;
    return 1;
}

// "1" when a player holds the weapon; hasweapon is the builtin the stock
// pickup bodies use (main_quest:494).
holds(player, weapon)
{
    if (!isdefined(player) || !isdefined(weapon) || !weapon.size) return 0;
    return on_of(player hasweapon(weapon));
}

// The element names of _savequit_tomb_format, re-exported for the replay and
// the probe so the enum lives in exactly one file.
elements() { return scripts\zm\_savequit_tomb_format::elements(); }
puzzles() { return scripts\zm\_savequit_tomb_format::puzzles(); }
records() { return scripts\zm\_savequit_tomb_format::records(); }

// The level.a_elemental_staffs entry of an element, undefined when absent.
// Order there is air, fire, lightning, water; `staff.enum` is fire=1..water=4
// (O/zm_tomb_main_quest.gsc:67-70, :71-74), so the enum is the identity.
staff_struct(element)
{
    if (!isdefined(level.a_elemental_staffs)) return undefined;
    for (i = 0; i < level.a_elemental_staffs.size; i++)
    {
        staff = level.a_elemental_staffs[i];
        if (isdefined(staff.element) && staff.element == element) return staff;
    }
    return undefined;
}

// "": when the registry is the six registered generators, each with its flag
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

// --- staff registry (read-only, R8 channel) ---------------------------------

// Staff elements in enum order fire=1, air=2, lightning=3, water=4
// (O/zm_tomb_main_quest.gsc:67-70); piece clientfields use these names
// (O/zm_tomb_craftables.gsc:342-357).
staff_elements() { return scripts\zm\_savequit_tomb_format::elements(); }

// The element of a staff weapon name, "revive" for staff_revive_zm, "" when
// the name is not a staff. Base, upgraded and melee variants all carry
// "staff_<element>" (W/ dump, design §5.1 of research/tomb-generators-staffs.md).
staff_element(name)
{
    if (!isdefined(name) || !issubstr(name, "staff")) return "";
    e = staff_elements();
    for (i = 0; i < e.size; i++)
        if (issubstr(name, "staff_" + e[i])) return e[i];
    return "revive";
}

// The record clientfields in mask order (_savequit_tomb_format::records): the
// probe predates the staff lane's format module owning them.
record_fields() { return scripts\zm\_savequit_tomb_format::records(); }

// The four piece stubs of a staff craftable in registration order
// (gem, upper_staff, middle_staff, lower_staff; O/zm_tomb_craftables.gsc:222-234),
// [] when the craftables registry is not readable yet.
staff_pieces(element)
{
    if (!isdefined(level.zombie_include_craftables)) return [];
    c = level.zombie_include_craftables["elemental_staff_" + element];
    if (!isdefined(c) || !isdefined(c.a_piecestubs)) return [];
    return c.a_piecestubs;
}

// "": when every staff piece stub and the level staff structs are readable, else
// the first missing dependency (the staff lane's restore readiness, design §9
// step 1, read at capture only to keep the R8 answer honest).
staffs_error()
{
    e = staff_elements();
    for (i = 0; i < e.size; i++)
    {
        if (!isdefined(staff_struct(e[i]))) return "struct:" + e[i];
        pieces = staff_pieces(e[i]);
        if (pieces.size != 4) return "pieces:" + e[i];
        for (j = 0; j < pieces.size; j++)
            if (!isdefined(pieces[j].piecespawn)) return "spawn:" + e[i] + "." + j;
    }
    if (!isdefined(level.craftables_crafted)) return "ledger";
    return "";
}

// "" when every staff is pristine (design §5.2 of tomb-generators-staffs.md),
// else the first element that is not. Live channels only: craft ledger, piece
// clientfields, piece count, quest_state, puzzle and unlock flags, held
// weapons, owner clientfield.
staff_progress(player)
{
    e = staff_elements();
    p = puzzles();
    parts = [];
    parts[0] = "gem";
    parts[1] = "ustaff";
    parts[2] = "mstaff";
    parts[3] = "lstaff";
    for (i = 0; i < e.size; i++)
    {
        craftable = "elemental_staff_" + e[i];
        if (isdefined(level.craftables_crafted[craftable]) && level.craftables_crafted[craftable]) return e[i];
        for (j = 0; j < parts.size; j++)
            if (field("piece_staff_zm_" + parts[j] + "_" + e[i]) != 0) return e[i];
        if (isdefined(level.num_staffpieces_picked_up[craftable]) && level.num_staffpieces_picked_up[craftable] > 0) return e[i];
        // quest_state<n> is 1 once the element's record is picked up
        // (watch_part_pickup, O/zm_tomb_craftables.gsc:295-298 and its body),
        // 2 once its gem is (:319-322), higher with the staff itself: a taken
        // record alone is world state, not staff progress.
        quest = field("quest_state" + (i + 1));
        if (quest > 1 || (quest == 1 && field("piece_record_zm_vinyl_" + e[i]) == 0)) return e[i];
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

// --- gramophone, chamber, records, discs (read-only) ------------------------

// The chamber door position: a script STRUCT (getstruct, main_quest:333), not
// an entity. It owns the gramophone model and, once the player record has been
// picked up, the door's unitrigger stub (`trig_position.trigger = t_door`,
// :339-343; cleared again when the thread ends, :403-404).
door_position() { return common_scripts\utility::getstruct("chamber_entrance_position", "targetname"); }

// The door entity itself (getentarray "chamber_entrance", main_quest:191): its
// thread drives the opening sequence and deletes it once open (:371-382).
chamber_door() { return getent("chamber_entrance", "targetname"); }

// The door's unitrigger stub, undefined before the player record is taken and
// after the gramophone was picked back up from the door (:343, :392-404).
door_trigger()
{
    position = door_position();
    if (!isdefined(position)) return undefined;
    return position.trigger;
}

// The four stargate STRUCTS (getstructarray, chambers_init :189-190).
stargates() { return common_scripts\utility::getstructarray("stargate_gramophone_pos", "targetname"); }

// 1 when the record of bit `i` (records() order) has been taken. The player
// record's clientfield drops to 0 while the gramophone stands on the door or
// a portal (main_quest:285, :364) although the piece stays taken, so its bit
// is "the gramophone left the world", not the clientfield.
record_taken(i)
{
    all = records();
    if (i == 0 && gramophone_code() != 0) return 1;
    return on_of(field(all[i]));
}

// 0 world, 1 held, 2 at the chamber door, 3..6 portal 1..4, -1 transient.
// A placed gramophone is a live model on the struct that owns the thread; the
// shared piece's clientfield is 1 exactly while a player carries it
// (OZ/_zm_craftables.gsc:694-699, main_quest:289-291 and :392-399).
gramophone_code()
{
    if (!flag_on("gramophone_placed"))
    {
        if (field("piece_record_zm_player") != 0) return 1;
        return 0;
    }
    position = door_position();
    if (isdefined(position) && isdefined(position.gramophone_model)) return 2;
    gates = stargates();
    for (i = 0; i < gates.size; i++)
        if (isdefined(gates[i].gramophone_model))
        {
            if (!isdefined(gates[i].script_int) || gates[i].script_int < 1 || gates[i].script_int > 4) return -1;
            return 3 + gates[i].script_int - 1;
        }
    // Placed, no model and no portal: the model is mid-transit.
    return -1;
}

// The door opening sequence is running while its trigger is off (trigger_off
// moves a stub by -10000 and keeps its realorigin, common_scripts/utility.gsc
// :1033-1041) and the gramophone stands at the door (:367-373).
door_opening()
{
    if (flag_on("chamber_entrance_opened")) return 0;
    position = door_position();
    if (!isdefined(position) || !isdefined(position.gramophone_model)) return 0;
    t = door_trigger();
    if (!isdefined(t)) return 0;
    return isdefined(t.realorigin);
}

// The portal index of a teleporter that is mid-build, 0 when none is
// (main_quest:293-295: flag set while building, cleared when ready).
portal_building()
{
    for (n = 1; n <= 4; n++)
        if (flag_on("teleporter_building_" + n)) return n;
    return 0;
}

// A player inside a teleport (main_quest:551-612 waits on the event; the
// engine sets player.teleporting during the transit).
player_teleporting(player)
{
    if (!isdefined(player)) return 0;
    return on_of(player.teleporting);
}

// The four crypt discs in entity order (quest_crypt:36, :52-58).
discs()
{
    return getentarray("crypt_puzzle_disc", "script_noteworthy");
}

// --- capture refusals -------------------------------------------------------

// "" when the live map is at a stable checkpoint, else the first failing label.
// R4 runs first: every other rule reads the registry it checks. Order and
// labels: design §3.2 (R1-R7, R8) then §12 (the world rules).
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
    // (OZ/_zm_ai_mechz.gsc:350-357, :373, :411-418). Its cadence is captured
    // and restored; the entity itself is not.
    if (isdefined(level.zombie_team))
    {
        ai = getaispeciesarray(level.zombie_team, "all");
        for (i = 0; i < ai.size; i++)
            if (isdefined(ai[i].is_mechz) && ai[i].is_mechz && isalive(ai[i])) return "tomb-mechz-alive";
    }
    if (isdefined(level.mechz_left_to_spawn) && level.mechz_left_to_spawn > 0) return "tomb-mechz-pending";
    // R8: staff progress belongs to the staff lane (design §12 of
    // tomb-staffs-s2.md), which replays it; until then it is refused, not
    // captured. The registry gate first: the predicate reads it.
    detail = staffs_error();
    if (detail.size) return "tomb-staffs-unreadable:" + detail;
    element = staff_progress(player);
    if (element.size) return "tomb-staff-progress:" + element;
    // The gramophone, the chamber and the crypt discs are world state now:
    // only their transients are refused (design §4, §12).
    if (door_opening()) return "tomb-chamber-door-opening";
    n = portal_building();
    if (n) return "tomb-portal-building:" + n;
    if (player_teleporting(player)) return "tomb-player-teleporting";
    if (gramophone_code() < 0) return "tomb-gramophone-placement";
    if (flag_on("disc_rotation_active")) return "tomb-disc-rotating";
    // R10: the Easter egg is replayed only up to its automatic steps
    // (design §7): planted staffs and any step past the two automatic ones are
    // live entities and staged quest state.
    if (ee_progress()) return "tomb-ee-progress";
    return "";
}

// 1 when the Easter egg left its automatic prefix (O/zm_tomb_ee_main.gsc
// :72-109): a staff is planted in a robot, or the stage moved past step_2.
// step_0..step_2 re-derive themselves from the replayed flags (all four
// staffs crafted and upgraded, every zone captured).
ee_progress()
{
    if (isdefined(level.n_ee_robot_staffs_planted) && level.n_ee_robot_staffs_planted > 0) return 1;
    if (!isdefined(level._cur_stage_name)) return 0;
    stage = level._cur_stage_name;
    if (stage == "step_0" || stage == "step_1" || stage == "step_2") return 0;
    return 1;
}

// --- capture ---------------------------------------------------------------

// The world object of the live map: g (door, gramophone, records, chamber
// zone, discs) and the Panzer cadence. staffs stays at its pristine default:
// R8 refuses any staff progress before this runs.
world_state()
{
    g = scripts\zm\_savequit_tomb_format::default_g();
    g[0] = on_of(flag_on("chamber_entrance_opened"));
    g[1] = gramophone_code();
    mask = 0;
    all = records();
    for (i = 0; i < all.size; i++)
        if (record_taken(i)) mask += 1 << i;
    g[2] = mask;
    g[3] = on_of(flag_on("activate_zone_chamber"));
    crypt = discs();
    if (crypt.size != 4)
    {
        level.sq_error = "origins: tomb-discs-unreadable";
        return undefined;
    }
    for (i = 0; i < 4; i++)
    {
        if (!isdefined(crypt[i].position) || crypt[i].position < 0 || crypt[i].position > 3)
        {
            level.sq_error = "origins: tomb-discs-unreadable";
            return undefined;
        }
        g[4 + i] = crypt[i].position;
    }
    out = spawnstruct();
    out.g = g;
    out.e = scripts\zm\_savequit_tomb_format::default_e();
    out.r = [];
    out.i = scripts\zm\_savequit_tomb_format::default_i();
    return out;
}

// [next_mechz_round, mechz_round_count]; 0/0 when the stock tracker has not
// published a schedule yet (round < 8, _zm_ai_mechz.gsc:326-336).
mechz_state()
{
    out = [];
    out[0] = 0;
    out[1] = 0;
    if (isdefined(level.next_mechz_round) && level.next_mechz_round > 0) out[0] = level.next_mechz_round;
    if (isdefined(level.mechz_round_count) && level.mechz_round_count > 0) out[1] = level.mechz_round_count;
    return out;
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
    world = world_state();
    if (!isdefined(world)) return undefined;
    // Only consumer of `lost`: the all_zones_captured_none_lost achievement
    // notify (O/zm_tomb_capture_zones.gsc:316-317).
    return scripts\zm\_savequit_tomb_format::build(held, flag_on("generator_lost_to_recapture_zombies"),
                                                    mechz_state(), world);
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
// capture or recapture running, the stock capture transition resolvable and
// the chamber structs and discs in place, nothing placed or opened yet.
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
    // The door position struct exists from load (main_quest:333); its trigger
    // does not: the door thread stores it only after the player record is
    // picked up (:338-343), so the replay waits for it after the records.
    position = door_position();
    if (!isdefined(position)) return "chamber_entrance_position";
    if (flag_on("gramophone_placed") || flag_on("chamber_entrance_opened")) return "chamber";
    if (stargates().size != 4) return "stargate";
    if (discs().size != 4) return "discs";
    return "";
}

// A staff in the saved loadout (design §7 defect 2 of tomb-generators-staffs.md):
// the core would give it back as a raw weapon. Refused under R8 until the
// staff lane (research/tomb-staffs-s2.md) replays owner, accessories and the
// craft through the stock pickup bodies.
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

// The core-only plan minus `map-extension-absent`, plus the world state. Every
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
    // Named residuals.
    // The recapture round is a thread local (O/zm_tomb_capture_zones.gsc:2141)
    // and its successor is a random 3-6 rounds (:2156): unreadable and not
    // recomputable, so the stock restarts at round 10.
    if (world.generators.size >= 4 && plan.round >= 10) unsupported(plan, "tomb-recapture-schedule-reset");
    // The stock tracker starts the first Panzer at round 8 whatever the save
    // holds; the cadence is restored afterwards, and only when one was
    // observed (round >= 8 at capture time).
    if (plan.round >= 8 && (!world.mechz.size || world.mechz[0] <= 0)) unsupported(plan, "tomb-mechz-schedule-unread");
    // An untaken record may stand at another of its alternate positions: the
    // stock re-rolls all six at load (O/zm_tomb_craftables.gsc:17-35).
    if (world.g.size == 8 && world.g[2] != 63) unsupported(plan, "tomb-record-respawn");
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
