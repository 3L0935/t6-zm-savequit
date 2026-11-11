// `_zm_craftables` maps: the table of rows, read by the one interpreter
// _savequit_craft. Design: research/craftables-shared.md §3.2 (the layer) and
// research/prison-craftables.md §2.1 (the Mob rows).
//
// The framework is one compiled asset, byte-identical in zm_prison_patch and
// zm_tomb_patch (craftables-shared.md §1, SHA-256 1de03f0c...33a1), so a map
// supplies nothing but rows. This file holds Mob of the Dead only: the Origins
// header and its drone, shield and gramophone rows arrive with the staffs lane
// (tomb-staffs-s2.md), which also owns the row fields only they use (`precraft`,
// the `drone` grant). Until then Origins keeps its staff refusal R8.
//
// Header row (one per map):
//   map          asset name the rows belong to;
//   tag          prefix of every label the layer writes to level.sq_error;
//   script       stock path of the map's craftables script, the only place
//                the callback identities are looked up (refusal #9);
//   open_tables  number of open tables (`open_craftable_trigger`);
//   open_prompt  name, in `script`, of the open-table prompt the stock copies
//                onto each open-table stub;
//   ext, ext_max the map's one extension integer in `craft`, and its range.
// Craftable row (row order, then piece order, define the `pieces` letters):
//   name         craftable name (level.zombie_include_craftables key);
//   pieces       ";" list, registration order (add_craftable_piece);
//   table        "open" (built on an open table), "fixed" (its own stub, found
//                by equipname) or "none" (pieces only, never crafted);
//   need_all     expected need_all_pieces: 1, 0, or -1 for "not applicable";
//   persistent   expected stub persistent: 1, 0, or -1 for "not applicable";
//   early        1: held before the map's before_crafts hook (Mob key);
//   late         1: the stub spawns later; letter N allowed, all or none;
//   replay       "" or "none": captured and validated, never replayed (the
//                map hook names the projection);
//   locate       targetname of the entity that marks a persistent-0 open
//                table once its stub left the registry;
//   grant        "" or "equipment": a held crafted item restored through the
//                stock serve loop instead of the core equipment row;
//   pickup, crafted, full, buy
//                callback names in `script` for piece onpickup, piece
//                oncrafted, craftable onfullycrafted and craftable
//                onbuyweapon, "" when the stock leaves it undefined;
//   reveal       ";" list of pieces hidden at load until a map event reveals
//                them; a floor piece of this list is named, never revealed.
//
// Values are expectations from the extracted stock (sources cited per row):
// the interpreter reads the live registry and refuses a mismatch
// (`refuse:craft-unobservable` / `refuse:craft-live-mismatch`), never trusts
// the table over the map.
//
// P/ = artifacts/map-compatibility/source/zm_prison_patch/maps/mp/ ([pc-bc]).

rows()
{
    // A plain array argument is not shared on the T6Requiem VM, so the
    // builders carry it in a struct, like _savequit_dlc5_rows::rows.
    t = spawnstruct();
    t.headers = [];
    t.rows = [];

    // Mob of the Dead. Bootstrap P/zm_alcatraz_classic.gsc:31-33; three open
    // tables (zm_prison.d3dbsp.ents, prison-craftables.md §2.1); open prompt
    // P/zm_alcatraz_craftables.gsc:44,262-266.
    h = header(t, "zm_prison", "prison", "maps/mp/zm_alcatraz_craftables", 3, "prison_open_craftablestub_update_prompt");
    h.ext = "keydoors";
    h.ext_max = 31;

    // Shield: pieces :46-53, need_all :19, open :21, persistent 1 :165,
    // onbuyweapon_riotshield :54. Held shield: core equipment row, granted by
    // the serve loop (craftables-shared.md §3.3 G).
    r = row(t, "zm_prison", "alcatraz_shield_zm", "dolly;door;clamp", "open", 1, 1);
    r.grant = "equipment";
    r.pickup = "onpickup_common";
    r.buy = "onbuyweapon_riotshield";
    // Acid kit: pieces :58-65, need_all :22, open :24, persistent 0 :170,
    // onfullycrafted_packasplat :733-741 moves blundergat_upgrade to the table.
    r = row(t, "zm_prison", "packasplat", "case;fuse;blood", "open", 1, 0);
    r.locate = "blundergat_upgrade";
    r.pickup = "onpickup_common";
    r.full = "onfullycrafted_packasplat";
    // Key: one piece named by its model (:34, _zm_craftables.gsc:216-217),
    // pieces only (setup_craftable_pieces :38), revealed by the pulley shock
    // (P/zm_alcatraz_sq.gsc:656-712). Held before the key doors.
    r = row(t, "zm_prison", "quest_key1", "p6_zm_al_key", "none", -1, -1);
    r.early = 1;
    r.pickup = "onpickup_key";
    r.reveal = "p6_zm_al_key";
    // Plane: pieces in add_craftable_piece order :97-101, no need_all :27,
    // fixed plane_craftable_trigger :173-180 persistent 0. Cloth (dryer) and
    // rigging (nixie) are revealed by quests; steering by key door 5, which
    // the Mob hook replays before the crafts.
    r = row(t, "zm_prison", "plane", "cloth;engine;fueltanks;steering;rigging", "fixed", 0, 0);
    r.pickup = "onpickup_plane";
    r.crafted = "oncrafted_plane";
    r.full = "onfullycrafted_plane";
    r.reveal = "cloth;rigging";
    // Fuel: pieces :106-132, fixed plane_fuelable_trigger spawned on flag
    // spawn_fuel_tanks only (:182-197). Captured, never replayed: the Mob hook
    // projects the fuel cycle (prison-craftables.md §8, Q1 default).
    r = row(t, "zm_prison", "refuelable_plane", "fuel1;fuel2;fuel3;fuel4;fuel5", "fixed", 0, 0);
    r.late = 1;
    r.replay = "none";
    r.pickup = "onpickup_fuel";
    r.crafted = "oncrafted_fuel";
    r.full = "onfullycrafted_refueled";
    return t;
}

header(t, map, tag, script, open_tables, open_prompt)
{
    h = spawnstruct();
    h.map = map;
    // Prefix of every label this map's craft layer writes to level.sq_error.
    h.tag = tag;
    h.script = script;
    h.open_tables = open_tables;
    h.open_prompt = open_prompt;
    h.ext = "";
    h.ext_max = 0;
    t.headers[t.headers.size] = h;
    return h;
}

row(t, map, name, pieces, table, need_all, persistent)
{
    r = spawnstruct();
    r.map = map;
    r.name = name;
    r.pieces = pieces;
    r.table = table;
    r.need_all = need_all;
    r.persistent = persistent;
    r.early = 0;
    r.late = 0;
    r.replay = "";
    r.locate = "";
    r.grant = "";
    r.pickup = "";
    r.crafted = "";
    r.full = "";
    r.buy = "";
    r.reveal = "";
    t.rows[t.rows.size] = r;
    return r;
}

// The header of a map, undefined when the map has no row (every other map:
// the layer then does nothing and resolves no stock function).
header_for(map)
{
    t = rows();
    for (i = 0; i < t.headers.size; i++)
        if (t.headers[i].map == map) return t.headers[i];
    return undefined;
}

// The craftable rows of a map, in table order.
rows_for(map)
{
    t = rows();
    out = [];
    for (i = 0; i < t.rows.size; i++)
        if (t.rows[i].map == map) out[out.size] = t.rows[i];
    return out;
}

list(text)
{
    if (!isdefined(text) || !text.size) return [];
    return strtok(text, ";");
}
