// Mob of the Dead: the map hooks of the shared craftables layer.
//
// Design: research/prison-craftables.md (PC) §5-§8, as re-cut by
// research/craftables-shared.md §5.1 (Mob owns: key doors, plane away, fuel
// cycle, final quest, readiness, reveal gates). The rows are
// _savequit_craft_rows; the interpreter is _savequit_craft*. Stock Mob
// functions are resolved with getfunction after the map key matched, never by
// a qualified `maps\mp\zm_alcatraz_*` reference (it would reject the whole
// fused sq_maps file on every other map, research/RECON.md 2026-11-06).
//
// P/ = artifacts/map-compatibility/source/zm_prison_patch/maps/mp/ ([pc-bc]).

hooks()
{
    h = spawnstruct();
    h.ext_capture = scripts\zm\_savequit_prison_craft::keydoors;
    h.ext_check = scripts\zm\_savequit_prison_craft::ext_check;
    h.ext_shape = scripts\zm\_savequit_prison_craft::ext_shape;
    h.fresh = scripts\zm\_savequit_prison_craft::fresh;
    h.ready = scripts\zm\_savequit_prison_craft::ready;
    h.resolve = scripts\zm\_savequit_prison_craft::resolve;
    h.plan = scripts\zm\_savequit_prison_craft::plan;
    h.before_crafts = scripts\zm\_savequit_prison_craft::open_key_doors;
    h.readback = scripts\zm\_savequit_prison_craft::readback;
    return h;
}

flag_on(name)
{
    return isdefined(level.flag) && isdefined(level.flag[name]) && level.flag[name];
}

// The unitrigger stub of key door n (1..5), built by create_key_door_unitrigger
// (P/zm_alcatraz_sq.gsc:472-488); undefined when the struct is missing.
key_stub(n)
{
    s = common_scripts\utility::getstruct("key_door_" + n + "_trigger", "targetname");
    if (!isdefined(s)) return undefined;
    return s.unitrigger_stub;
}

key_open(n)
{
    stub = key_stub(n);
    return isdefined(stub) && isdefined(stub.master_key_door_opened) && stub.master_key_door_opened;
}

// The `keydoors` extension: bit n-1 set when key door n is open (PC §5.1).
keydoors()
{
    bits = 0;
    for (n = 1; n <= 5; n++)
        if (key_open(n)) bits += bit(n);
    return bits;
}

bit(n)
{
    value = 1;
    for (i = 1; i < n; i++) value = value * 2;
    return value;
}

has_bit(bits, n)
{
    return int(bits / bit(n)) % 2 == 1;
}

// The saved letters of a row.
row_letters(data, rows, name)
{
    return scripts\zm\_savequit_craft_format::letters(data.pieces, rows, scripts\zm\_savequit_craft::row_index(rows, name));
}

// The final quest flags (P/zm_alcatraz_sq.gsc:73-80).
final_flags()
{
    out = [];
    out[0] = "final_quest_plane_built";
    out[1] = "final_quest_plane_boarded";
    out[2] = "final_quest_plane_departed";
    out[3] = "final_quest_plane_zapped";
    out[4] = "final_quest_plane_crashed";
    out[5] = "final_quest_final_battle_started";
    out[6] = "final_quest_good_wins";
    out[7] = "final_quest_evil_wins";
    return out;
}

// Capture: "" or the first Mob refusal label (PC C5 implications, C6-C8).
ext_check(data, rows)
{
    for (n = 1; n <= 5; n++)
        if (!isdefined(key_stub(n))) return "refuse:craft-unobservable:zm_prison";
    if (!isdefined(level.n_quest_iteration_count) || level.n_quest_iteration_count < 1)
        return "refuse:craft-unobservable:zm_prison";
    // C6: boarded, in flight, on the bridge or the reset pending
    // (P/zm_alcatraz_sq.gsc:1186, :1404).
    if (flag_on("plane_is_away")) return "refuse:prison-plane-away";
    // C7: the fuel stub spawns at the first post-flight reset only (:1368).
    fuel = isdefined(scripts\zm\_savequit_craft::stub_for("refuelable_plane"));
    if (fuel != (level.n_quest_iteration_count >= 2)) return "refuse:prison-fuel-before-reset";
    // C8: the final quest.
    flags = final_flags();
    for (i = 0; i < flags.size; i++)
        if (flag_on(flags[i])) return "refuse:prison-final-quest";
    rule = implications(data, rows, keydoors(), level.n_quest_iteration_count);
    if (rule.size) return "refuse:craft-incoherent:" + rule;
    return "";
}

// PC C5/V1 implications: "" or the craftable that breaks one. The key is
// never consumed (P/zm_alcatraz_sq.gsc:516 only reads it), so an open key door
// implies the key held; the steering piece is only reachable once key door 5
// raised it (:589-604); a flight (iteration >= 2) needs the plane crafted, and
// the fuel stub exists from the first post-flight reset only (:1368), so its
// letters are all N exactly when the iteration is 1. `iteration` undefined:
// unknown (a pre-merge {craft} save holds no perk part), rules on it skipped.
implications(data, rows, doors, iteration)
{
    key = row_letters(data, rows, "quest_key1");
    if (doors && key != "H") return "quest_key1";
    plane = row_letters(data, rows, "plane");
    steering = getsubstr(plane, 3, 4);
    if ((steering == "H" || steering == "C") && !has_bit(doors, 5)) return "plane";
    if (isdefined(iteration) && iteration >= 2 && plane != "CCCCC") return "plane";
    // The fuel row spawns at the first post-flight reset only (:1368), and a
    // flight needs the plane crafted: fuel letters without CCCCC are a lie.
    fuel = row_letters(data, rows, "refuelable_plane");
    unspawned = scripts\zm\_savequit_craft_format::count(fuel, "N") == fuel.size;
    if (!unspawned && plane != "CCCCC") return "plane";
    if (isdefined(iteration) && unspawned != (iteration == 1)) return "refuelable_plane";
    return "";
}

// Plan: the same implications on the saved payload. The craft object never
// stores the iteration (PC §7): it is the perk part's, which the prison plan
// parsed first and set on the hooks (_savequit_prison::plan_world);
// undefined on a pre-merge {craft} save.
ext_shape(data, rows, hooks)
{
    iteration = undefined;
    if (isdefined(hooks) && isdefined(hooks.saved_iteration)) iteration = hooks.saved_iteration;
    return implications(data, rows, data.ext, iteration);
}

// Restore #6, Mob part: "" or what of the fresh world is already used.
fresh()
{
    for (n = 1; n <= 5; n++)
        if (key_open(n)) return "key door " + n;
    if (isdefined(scripts\zm\_savequit_craft::stub_for("refuelable_plane"))) return "refuelable_plane";
    if (flag_on("key_found")) return "key_found";
    if (flag_on("plane_is_away")) return "plane_is_away";
    return "";
}

// Readiness, Mob part (PC §6.1): the nixie link ran (the rigging spawn moved,
// P/zm_alcatraz_sq_nixie.gsc:19-24), the master key side is drawn (sq:639),
// and the five key door stubs exist.
ready()
{
    if (!isdefined(level.a_nixie_tube_solution) || level.a_nixie_tube_solution.size < 1) return 0;
    if (!isdefined(level.is_master_key_west)) return 0;
    for (n = 1; n <= 5; n++)
        if (!isdefined(key_stub(n))) return 0;
    return 1;
}

// The one Mob stock function of the replay.
resolve(craft)
{
    craft.open_door = getfunction("maps/mp/zm_alcatraz_sq", "open_custom_door_master_key");
    if (!isdefined(craft.open_door)) return "open_custom_door_master_key";
    return "";
}

// Named omissions of PC §6.4 and §8, decided at plan time.
plan(plan, data)
{
    rows = scripts\zm\_savequit_craft_rows::rows_for("zm_prison");
    if (row_letters(data, rows, "plane") == "CCCCC")
        scripts\zm\_savequit_generic::add_unsupported(plan, "craft:story-vo-may-play");
    // P2 (iteration >= 2, fuel spawned): the fuel cycle is not replayed; the
    // fresh plane is ready with a full tank (PC §8, Q1 default).
    fuel = row_letters(data, rows, "refuelable_plane");
    if (scripts\zm\_savequit_craft_format::count(fuel, "N") != fuel.size)
        scripts\zm\_savequit_generic::add_unsupported(plan, "prison-craft:fuel-cycle-projected");
    cloth = getsubstr(row_letters(data, rows, "plane"), 0, 1);
    if (cloth == "H" || cloth == "C")
        scripts\zm\_savequit_generic::add_unsupported(plan, "prison-craft:dryer-rerun-hazard");
    if (row_letters(data, rows, "quest_key1") == "H")
        scripts\zm\_savequit_generic::add_unsupported(plan, "prison-craft:key-pulley-not-replayed");
    return 1;
}

// Before the crafts (PC §6.3 step 2): each saved key door, 1 to 5, the way
// master_key_door_trigger_thread opens it (P/zm_alcatraz_sq.gsc:516-531),
// with no player (open_custom_door_master_key guards it, :549-600). Door 5
// raises the steering piece before its pickup. Returns 1, or 0 with
// craft.error once a lock is still there after 1 s.
open_key_doors(plan, player)
{
    craft = plan.craft;
    for (n = 1; n <= 5; n++)
    {
        if (!has_bit(craft.data.ext, n)) continue;
        stub = key_stub(n);
        stub.master_key_door_opened = 1;
        stub maps\mp\zombies\_zm_unitrigger::run_visibility_function_for_all_triggers();
        level thread [[craft.open_door]](n, undefined);
        maps\mp\zombies\_zm_unitrigger::unregister_unitrigger(stub);
        // open_custom_door_master_key deletes the lock after 0.5 s (:534-538).
        for (attempt = 0; attempt < 20 && isdefined(getent("masterkey_lock_" + n, "targetname")); attempt++)
        {
            wait 0.05;
        }
        if (isdefined(getent("masterkey_lock_" + n, "targetname")))
        {
            craft.error = "key door " + n;
            return 0;
        }
    }
    return 1;
}

// Readback, Mob part (PC §6.3 step 7): the plane piece clientfields
// (quest_state1..5 = 2 floor, 3 held, 4 crafted; P/zm_alcatraz_craftables.gsc
// :338-407, :564-602), the plane counters, the key flag, the key doors and the
// acid kit machine.
readback(plan, player)
{
    craft = plan.craft;
    rows = scripts\zm\_savequit_craft_rows::rows_for("zm_prison");
    plane = row_letters(craft.data, rows, "plane");
    // Piece -> field: cloth 1, engine 3, fueltanks 2, steering 4, rigging 5
    // (onpickup_plane switch, :376-399).
    fields = [];
    fields[0] = 1;
    fields[1] = 3;
    fields[2] = 2;
    fields[3] = 4;
    fields[4] = 5;
    taken = 0;
    for (i = 0; i < 5; i++)
    {
        c = getsubstr(plane, i, i + 1);
        want = 2;
        if (c == "H") want = 3;
        if (c == "C") want = 4;
        if (c != "F") taken++;
        if (codegetworldclientfield("quest_state" + fields[i]) != want) return "quest_state" + fields[i];
    }
    found = 0;
    if (isdefined(level.n_plane_pieces_found)) found = level.n_plane_pieces_found;
    picked = 0;
    if (isdefined(level.plane_pieces_picked_up)) picked = level.plane_pieces_picked_up;
    if (found != taken || picked != taken) return "plane counters";
    if (flag_on("key_found") != (row_letters(craft.data, rows, "quest_key1") == "H")) return "key_found";
    for (n = 1; n <= 5; n++)
        if (key_open(n) != has_bit(craft.data.ext, n)) return "key door " + n;
    if (row_letters(craft.data, rows, "packasplat") == "CCC")
    {
        machine = getent("blundergat_upgrade", "targetname");
        if (!isdefined(machine) || !isdefined(machine.m_upgrade_machine)) return "blundergat_upgrade";
    }
    return "";
}
