// Origins map-owned payload `tomb.world` v2: the ONE declaration.
//
// Design: research/tomb-staffs-s2.md §11 (task t_1426f1e7) for the staff object,
// research/tomb-generators-staffs.md §3.1 for the generators (v1). The builder
// and the parser below are the only code that knows this format; the capture,
// the validation, the replay and the offline tests all go through them. It
// rides in the existing `power` map_state envelope, like highrise.world: no
// schema row, no fingerprint change.
//
//   { "model": "tomb.world", "version": 2,
//     "data": { "gen": 0..63,            // 6-bit mask, registration order
//               "lost": false | true,
//               "mechz": [ next_round, round_count ],   // 0 = no schedule seen
//               "staffs": { "g": [ door, gramo, records, chamber, d1..d4 ],
//                           "e": [ [stage, q, parts, gem, tp, charges,
//                                   bc, bs, uc, us, (rc, rs)] x4 ],
//                           "r": [ [elem, part, x, y, z], ... ],
//                           "i": [ miss_lower, miss_middle, miss_upper ] } } }
//
// `gen` replaces v1's name array (design §11: -160 B); `generators` is derived
// from it in registration order, so the name list has exactly one source.
// `mechz` is the Panzer cadence the stock restarts on a fresh load
// (_zm_ai_mechz.gsc:336,383): `next_round` is the ABSOLUTE round the next
// Panzer is due (level.next_mechz_round), `round_count` its health/quantity
// counter (level.mechz_round_count); 0/0 = not seen (round < 8 or a v1 save).
//
// `g` (8 slots):
//   0 door      level flag chamber_entrance_opened (main_quest:371)
//   1 gramo     0 world, 1 held, 2 at the chamber door, 3..6 portal 1..4
//   2 records   6-bit mask of taken records, bit order of records()
//   3 chamber   level flag activate_zone_chamber (main_quest:298-299)
//   4..7 discs  disc positions 0..3 by disc script_int 1..4 (quest_crypt:205)
//
// `e` (four arrays, element order fire=1, air=2, lightning=3, water=4, which is
// `staff.enum`, NOT the level.a_elemental_staffs array order):
//   0 stage     0 pieces, 1 on pedestal, 2 base held, 3 base charging,
//               4 upgraded waiting, 5 upgraded held, 6 upgraded refilling,
//               7 upgraded on its pedestal (design §2)
//   1 q         quest milestone 0..3 (0 none, 1 puzzle 1, 2 puzzle 2, 3 unlock)
//   2 parts     base-3, digit per part (upper=9, middle=3, lower=1):
//               0 world/hidden, 1 revealed, 2 taken
//   3 gem       0 world, 1 held, 2 crafted
//   4 tp        gem plinth teleported (0/1)
//   5 charges   charger.charges_received (0..19 below stage 4, >= 20 above)
//   6 bc/bs     base  prev_ammo_clip / prev_ammo_stock, or the live ammo of a
//               held base staff
//   8 uc/us     upgraded prev_ammo_clip / prev_ammo_stock, or the live ammo of
//               a held upgraded staff
//   10 rc/rs    revive bookkeeping, present only when the map defined it
//               (design §11: length 10 = never defined, length 12 = defined)
//
// `r` carries one row per revealed part (the only parts whose position the
// stock reveal needs): element index 0..3 in `e` order, part 0..2 (upper,
// middle, lower), rounded origin. Rows exist only for parts whose digit is 1.
// `i` is level.ice_staff_pieces[*].num_misses in the stock array order
// (lower, middle, upper, main_quest:881-886), 0 for a taken part.
//
// No `null` anywhere (v1 rule kept); [] is "observed, none".

model() { return "tomb.world"; }

// Registration order (zm_tomb_capture_zones.gsc:330-345, `script_noteworthy`
// of each s_generator struct).
names()
{
    out = [];
    out[0] = "generator_start_bunker";
    out[1] = "generator_tank_trench";
    out[2] = "generator_mid_trench";
    out[3] = "generator_nml_right";
    out[4] = "generator_nml_left";
    out[5] = "generator_church";
    return out;
}

// Position of a name in names(), -1 when it is not one of the six.
index_of(name)
{
    all = names();
    for (i = 0; i < all.size; i++)
        if (all[i] == name) return i;
    return -1;
}

// The element names in `e` order: staff enum fire=1, air=2, lightning=3,
// water=4 (zm_tomb_main_quest.gsc:67-70).
elements()
{
    out = [];
    out[0] = "fire";
    out[1] = "air";
    out[2] = "lightning";
    out[3] = "water";
    return out;
}

// Puzzle flag prefixes of the same elements (quest_fire:15-16, quest_air:14-15,
// quest_elec:17-18, quest_ice:15-16).
puzzles()
{
    out = [];
    out[0] = "fire";
    out[1] = "air";
    out[2] = "electric";
    out[3] = "ice";
    return out;
}

// Record fields in mask order; bit i of staffs.g[2] is field i, weight 2^i
// (zm_tomb_craftables.gsc:358-363 registration order).
records()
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

// Record field of the gramophone piece name the door/portal threads wait for
// (main_quest:209-233): "" when the name is not a record piece.
record_field(piece)
{
    all = records();
    for (i = 0; i < all.size; i++)
        if (issubstr(all[i], piece)) return all[i];
    return "";
}

parts_slots()
{
    out = [];
    out[0] = "upper_staff";
    out[1] = "middle_staff";
    out[2] = "lower_staff";
    return out;
}

// Position of a part name in the base-3 `parts` integer: 0 upper, 1 middle,
// 2 lower, -1 when the name is not a part.
part_index(name)
{
    all = parts_slots();
    for (i = 0; i < all.size; i++)
        if (all[i] == name) return i;
    return -1;
}

part_digit(parts, slot)
{
    weight = 9;
    if (slot == 1) weight = 3;
    if (slot == 2) weight = 1;
    return int(parts / weight) % 3;
}

part_put(parts, slot, value)
{
    weight = 9;
    if (slot == 1) weight = 3;
    if (slot == 2) weight = 1;
    return parts + (value - part_digit(parts, slot)) * weight;
}

// All parts taken (3 x 2), the only value a crafted staff can carry.
parts_taken() { return 26; }

staffs_g() { return 8; }
staffs_e() { return 4; }
staffs_r() { return 5; }
staffs_i() { return 3; }

default_g()
{
    out = [];
    for (i = 0; i < staffs_g(); i++) out[i] = 0;
    return out;
}

default_e()
{
    out = [];
    for (i = 0; i < staffs_e(); i++)
    {
        out[i] = [];
        for (j = 0; j < 10; j++) out[i][j] = 0;
    }
    return out;
}

default_i()
{
    out = [];
    for (i = 0; i < staffs_i(); i++) out[i] = 0;
    return out;
}

// The staff object of a pristine run (design §11: v1 "pristine" maps here).
default_staffs()
{
    out = spawnstruct();
    out.g = default_g();
    out.e = default_e();
    out.r = [];
    out.i = default_i();
    return out;
}

// Builder. held: generator names already in registration order; lost: 0/1;
// mechz: [next_round, round_count]; staffs: the object above.
build(held, lost, mechz, staffs)
{
    mask = 0;
    for (i = 0; i < held.size; i++)
    {
        at = index_of(held[i]);
        if (at < 0) return bad("generator name " + held[i]);
        mask += 1 << at;
    }
    data = scripts\zm\_savequit_json::obj();
    scripts\zm\_savequit_json::put(data, "gen", scripts\zm\_savequit_json::num(mask));
    scripts\zm\_savequit_json::put(data, "lost", scripts\zm\_savequit_json::boolean(lost));
    scripts\zm\_savequit_json::put(data, "mechz", int_array(mechz));
    scripts\zm\_savequit_json::put(data, "staffs", staffs_node(staffs));
    out = scripts\zm\_savequit_json::obj();
    scripts\zm\_savequit_json::put(out, "model", scripts\zm\_savequit_json::str(model()));
    scripts\zm\_savequit_json::put(out, "version", scripts\zm\_savequit_json::num(2));
    scripts\zm\_savequit_json::put(out, "data", data);
    return out;
}

// Bit i set in a 6-bit generator mask.
bit_on(mask, index)
{
    return (mask >> index) & 1;
}

int_array(values)
{
    out = scripts\zm\_savequit_json::arr();
    for (i = 0; i < values.size; i++)
        scripts\zm\_savequit_json::push(out, scripts\zm\_savequit_json::num(values[i]));
    return out;
}

staffs_node(staffs)
{
    out = scripts\zm\_savequit_json::obj();
    scripts\zm\_savequit_json::put(out, "g", int_array(staffs.g));
    rows = scripts\zm\_savequit_json::arr();
    for (i = 0; i < staffs.e.size; i++)
        scripts\zm\_savequit_json::push(rows, int_array(staffs.e[i]));
    scripts\zm\_savequit_json::put(out, "e", rows);
    revealed = scripts\zm\_savequit_json::arr();
    for (i = 0; i < staffs.r.size; i++)
        scripts\zm\_savequit_json::push(revealed, int_array(staffs.r[i]));
    scripts\zm\_savequit_json::put(out, "r", revealed);
    scripts\zm\_savequit_json::put(out, "i", int_array(staffs.i));
    return out;
}

is_world(node)
{
    if (!isdefined(node) || node.kind != "object") return 0;
    m = scripts\zm\_savequit_json::at(node, "model");
    return isdefined(m) && m.kind == "string" && m.value == model();
}

// Version of a tomb.world node, 0 when it carries none this lane can read.
version_of(node)
{
    if (!is_world(node)) return 0;
    revision = scripts\zm\_savequit_json::at(node, "version");
    if (!isdefined(revision) || revision.kind != "number") return 0;
    if (revision.value == "1") return 1;
    if (revision.value == "2") return 2;
    return 0;
}

// Strict parser. Returns a struct
//   { version, generators (names), gen, lost, mechz, g, e, r, i }
// or undefined with level.sq_error naming the first broken rule. Read-only.
// v1 (written by the generator lane, task t_6c62d048) stays readable and maps
// to the pristine staff object: its capture refused any staff progress, so
// `"pristine"` is not a claim, it is the predicate that wrote it.
parse(node)
{
    if (!is_world(node)) return bad("model");
    revision = version_of(node);
    if (revision == 1) return parse_v1(node);
    if (revision != 2) return bad("version");
    if (node.keys.size != 3) return bad("envelope keys");
    data = scripts\zm\_savequit_json::at(node, "data");
    if (!isdefined(data) || data.kind != "object" || data.keys.size != 4) return bad("data keys");
    out = spawnstruct();
    out.version = 2;
    mask = integer(data, "gen", 0, 63);
    if (mask < 0) return bad("gen");
    out.gen = mask;
    out.generators = names_of(mask);
    lost = scripts\zm\_savequit_json::at(data, "lost");
    if (!isdefined(lost) || lost.kind != "bool") return bad("lost");
    out.lost = lost.value == "true";
    out.mechz = integers(data, "mechz", 2, 0, 99999);
    if (!isdefined(out.mechz)) return bad("mechz");
    staffs = scripts\zm\_savequit_json::at(data, "staffs");
    if (!isdefined(staffs) || staffs.kind != "object" || staffs.keys.size != 4) return bad("staffs keys");
    out.g = integers(staffs, "g", staffs_g(), 0, 63);
    if (!isdefined(out.g)) return bad("staffs.g");
    if (!ranges(out.g, "staffs.g", 0, 1, 0) || !ranges(out.g, "staffs.g", 1, 6, 1)
        || !ranges(out.g, "staffs.g", 2, 63, 2) || !ranges(out.g, "staffs.g", 3, 1, 3)
        || !ranges(out.g, "staffs.g", 4, 3, 4)) return undefined;
    out.e = element_rows(staffs);
    if (!isdefined(out.e)) return undefined;
    out.r = revealed_rows(staffs, out.e);
    if (!isdefined(out.r)) return undefined;
    out.i = integers(staffs, "i", staffs_i(), 0, 999);
    if (!isdefined(out.i)) return bad("staffs.i");
    if (!consistent(out)) return undefined;
    return out;
}

// One slot of `g` inside its own range; slot 4 covers the four disc slots.
ranges(g, name, slot, max, from)
{
    if (g[slot] > max)
    {
        level.sq_error = "origins: invalid tomb.world " + name + " slot " + slot;
        return 0;
    }
    if (from == 4)
    {
        for (i = 4; i < staffs_g(); i++)
            if (g[i] > max)
            {
                level.sq_error = "origins: invalid tomb.world " + name + " slot " + i;
                return 0;
            }
    }
    return 1;
}

element_rows(staffs)
{
    rows = scripts\zm\_savequit_json::at(staffs, "e");
    if (!isdefined(rows) || rows.kind != "array" || rows.items.size != staffs_e())
        return bad("staffs.e");
    out = [];
    for (i = 0; i < staffs_e(); i++)
    {
        row = rows.items[i];
        if (row.kind != "array") return bad("staffs.e type");
        if (row.items.size != 10 && row.items.size != 12) return bad("staffs.e length");
        values = [];
        for (j = 0; j < row.items.size; j++)
        {
            item = row.items[j];
            if (item.kind != "number" || item.value.size > 5) return bad("staffs.e value");
            if (!is_integer(item.value)) return bad("staffs.e value");
            values[j] = int(item.value);
            if (values[j] < 0) return bad("staffs.e value");
        }
        if (values[0] > 7) return bad("staffs.e stage");
        if (values[1] > 3) return bad("staffs.e q");
        if (values[2] > parts_taken()) return bad("staffs.e parts");
        if (values[3] > 2) return bad("staffs.e gem");
        if (values[4] > 1) return bad("staffs.e tp");
        if (values[5] > 9999) return bad("staffs.e charges");
        out[i] = values;
    }
    return out;
}

revealed_rows(staffs, e)
{
    rows = scripts\zm\_savequit_json::at(staffs, "r");
    if (!isdefined(rows) || rows.kind != "array") return bad("staffs.r");
    out = [];
    for (i = 0; i < rows.items.size; i++)
    {
        row = rows.items[i];
        if (row.kind != "array" || row.items.size != staffs_r()) return bad("staffs.r row");
        values = [];
        for (j = 0; j < row.items.size; j++)
        {
            item = row.items[j];
            if (item.kind != "number" || !is_integer(item.value)) return bad("staffs.r value");
            values[j] = int(item.value);
        }
        if (values[0] < 0 || values[0] >= staffs_e()) return bad("staffs.r element");
        if (values[1] < 0 || values[1] >= 3) return bad("staffs.r part");
        // A row exists only for a part the save recorded as revealed.
        if (part_digit(e[values[0]][2], values[1]) != 1) return bad("staffs.r unrevealed");
        // No duplicate row for the same part.
        for (k = 0; k < out.size; k++)
            if (out[k][0] == values[0] && out[k][1] == values[1]) return bad("staffs.r duplicate");
        out[i] = values;
    }
    return out;
}

// Cross-field rules of design §11. Every violation is a parse error, never a
// repaired value: a save is either internally coherent or refused.
consistent(world)
{
    held_gems = 0;
    held_staffs = 0;
    charged = 0;
    for (i = 0; i < world.e.size; i++)
    {
        row = world.e[i];
        stage = row[0];
        if (stage >= 1 && row[2] != parts_taken())
        {
            level.sq_error = "origins: invalid tomb.world staffs.e " + i + " parts";
            return 0;
        }
        if (stage >= 1 && row[3] != 2)
        {
            level.sq_error = "origins: invalid tomb.world staffs.e " + i + " gem";
            return 0;
        }
        if (stage >= 3 && (row[1] != 3 || world.g[0] != 1))
        {
            level.sq_error = "origins: invalid tomb.world staffs.e " + i + " unlocked";
            return 0;
        }
        if (stage == 3 && row[5] >= 20)
        {
            level.sq_error = "origins: invalid tomb.world staffs.e " + i + " charges";
            return 0;
        }
        if (stage >= 4 && row[5] < 20)
        {
            level.sq_error = "origins: invalid tomb.world staffs.e " + i + " charges";
            return 0;
        }
        // An upgraded staff that left the player's hands carries the revive
        // bookkeeping its respawn loop wrote (craftables:1281-1285); the
        // capture refuses the window before it (tomb-staff-in-transit).
        if ((stage == 6 || stage == 7) && row.size != 12)
        {
            level.sq_error = "origins: invalid tomb.world staffs.e " + i + " revive";
            return 0;
        }
        // Before the upgrade nothing writes it (only the upgraded loop does).
        if (stage < 4 && row.size != 10)
        {
            level.sq_error = "origins: invalid tomb.world staffs.e " + i + " revive";
            return 0;
        }
        // A gem is pickable only once its plinth rose (main_quest:567-576),
        // and is consumed only by the craft (OZ/_zm_craftables.gsc:1286-1315).
        if (row[3] >= 1 && row[4] != 1)
        {
            level.sq_error = "origins: invalid tomb.world staffs.e " + i + " teleport";
            return 0;
        }
        if (stage == 0 && row[3] == 2)
        {
            level.sq_error = "origins: invalid tomb.world staffs.e " + i + " gem";
            return 0;
        }
        if (row[3] == 1) held_gems++;
        if (stage >= 4) charged++;
        if (stage == 2 || stage == 5) held_staffs++;
    }
    if (held_gems > 1)
    {
        level.sq_error = "origins: invalid tomb.world two gems held";
        return 0;
    }
    // One staff in hand at most: a pickup takes the staff the player holds
    // (can_pickup_staff and its callers, main_quest:463-499,
    // craftables:1117-1127).
    if (held_staffs > 1)
    {
        level.sq_error = "origins: invalid tomb.world two staffs held";
        return 0;
    }
    return g_consistent(world.g);
}

// The chamber slots against each other, only what the stock threads can reach
// (O/zm_tomb_main_quest.gsc): the gramophone leaves the world only with the
// player record (:262-271, :338-346); the door opens only with the player and
// master records (watch_gramophone_vinyl_pickup default case :227-233); the
// gramophone stands at the door only once the door sequence put it there
// (:357-365); portal n needs its own record (:213-226); the discs move only
// after the door opened (quest_crypt:45-46).
g_consistent(g)
{
    if (g[1] != 0 && !bit_on(g[2], 0)) return g_bad("gramophone record");
    if (g[0] == 1 && (!bit_on(g[2], 0) || !bit_on(g[2], 1))) return g_bad("door records");
    if (g[1] == 2 && g[0] != 1) return g_bad("gramophone door");
    if (g[1] >= 3 && !bit_on(g[2], portal_record_bit(g[1] - 2))) return g_bad("portal record");
    if (g[0] == 0 && (g[4] != 0 || g[5] != 0 || g[6] != 0 || g[7] != 0)) return g_bad("discs");
    return 1;
}

// Bit in records() of the record portal n waits for: 1 fire, 2 air, 3 elec,
// 4 ice (main_quest:213-226).
portal_record_bit(n)
{
    if (n == 1) return 4;
    if (n == 2) return 2;
    if (n == 3) return 5;
    return 3;
}

g_bad(rule)
{
    level.sq_error = "origins: invalid tomb.world staffs.g " + rule;
    return 0;
}

// Integer slot of an array node, -1 when it is not one integer in range.
integer(data, key, low, high)
{
    node = scripts\zm\_savequit_json::at(data, key);
    if (!isdefined(node) || node.kind != "number" || !is_integer(node.value)) return -1;
    value = int(node.value);
    if (value < low || value > high) return -1;
    return value;
}

// Fixed-length integer array slot, undefined when a value is not an integer in
// [low, high] or the length is not `length`.
integers(data, key, want, low, high)
{
    node = scripts\zm\_savequit_json::at(data, key);
    if (!isdefined(node) || node.kind != "array" || node.items.size != want) return undefined;
    out = [];
    for (i = 0; i < node.items.size; i++)
    {
        item = node.items[i];
        if (item.kind != "number" || !is_integer(item.value)) return undefined;
        out[i] = int(item.value);
        if (out[i] < low || out[i] > high) return undefined;
    }
    return out;
}

// "123" yes, "1.5" / "-3" / "1e3" no (the JSON tree keeps lexemes).
is_integer(text)
{
    if (!text.size || text.size > 5) return 0;
    for (i = 0; i < text.size; i++)
    {
        c = getsubstr(text, i, i + 1);
        if (c == "-" && i == 0 && text.size > 1) continue;
        if (c == "0" || c == "1" || c == "2" || c == "3" || c == "4"
            || c == "5" || c == "6" || c == "7" || c == "8" || c == "9") continue;
        return 0;
    }
    return 1;
}

names_of(mask)
{
    out = [];
    all = names();
    for (i = 0; i < all.size; i++)
        if (bit_on(mask, i)) out[out.size] = all[i];
    return out;
}

// v1: { generators: [names], lost: bool, staffs: "pristine" }.
parse_v1(node)
{
    if (node.keys.size != 3) return bad("envelope keys");
    data = scripts\zm\_savequit_json::at(node, "data");
    if (!isdefined(data) || data.kind != "object" || data.keys.size != 3) return bad("data keys");
    generators = scripts\zm\_savequit_json::at(data, "generators");
    if (!isdefined(generators) || generators.kind != "array") return bad("generators");
    held = [];
    last = -1;
    for (i = 0; i < generators.items.size; i++)
    {
        item = generators.items[i];
        if (item.kind != "string") return bad("generator type");
        at = index_of(item.value);
        if (at < 0) return bad("generator name " + item.value);
        // Strictly increasing registration index: no duplicate, stable order.
        if (at <= last) return bad("generator order " + item.value);
        last = at;
        held[held.size] = item.value;
    }
    lost = scripts\zm\_savequit_json::at(data, "lost");
    if (!isdefined(lost) || lost.kind != "bool") return bad("lost");
    staffs = scripts\zm\_savequit_json::at(data, "staffs");
    if (!isdefined(staffs) || staffs.kind != "string" || staffs.value != "pristine") return bad("staffs");
    out = spawnstruct();
    out.version = 1;
    mask = 0;
    for (i = 0; i < held.size; i++) mask += 1 << index_of(held[i]);
    out.gen = mask;
    out.generators = held;
    out.lost = lost.value == "true";
    // No Panzer cadence was captured by v1: 0/0 leaves the stock schedule.
    out.mechz = [];
    out.mechz[0] = 0;
    out.mechz[1] = 0;
    fresh = default_staffs();
    out.g = fresh.g;
    out.e = fresh.e;
    out.r = fresh.r;
    out.i = fresh.i;
    return out;
}

// The `r` row of one revealed part, or undefined.
revealed_row(world, element, part)
{
    for (i = 0; i < world.r.size; i++)
        if (world.r[i][0] == element && world.r[i][1] == part) return world.r[i];
    return undefined;
}

bad(rule)
{
    level.sq_error = "origins: invalid tomb.world " + rule;
    return undefined;
}
