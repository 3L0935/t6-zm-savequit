// Declarative v6 contract. Capture and replay use this shared field registry.
// source records the verified getter or the
// remaining TODO; it is never an instruction to raw-write memory.
version() { return 6; }

// A plain array passed to a function is not reliably shared on the T6Requiem
// VM (measured 2026-10-29: appending inside the callee left the caller's array
// empty). The builder therefore carries the array in a struct, which is passed
// by reference, and returns the array itself.
fields(revision)
{
    rows = spawnstruct();
    rows.rows = [];
    field(rows, "map", "getdvar(\"mapname\")", "text", "\"\"");
    field(rows, "round", "level.round_number", "positive", "1");
    field(rows, "timestamp", "gettime();TODO:owl:restart-stable wall clock", "natural", "0");
    field(rows, "character", "player.characterindex (map-owned identity index)", "text", "\"\"");
    field(rows, "points", "player.score", "natural", "0");
    field(rows, "kills", "player.kills", "natural", "0");
    field(rows, "downs", "player.downs", "natural", "0");
    field(rows, "headshots", "player.headshots", "natural", "0");
    field(rows, "perks", "player getperks();TODO:owl:confirm active-perk semantics", "ids", "[]");
    field(rows, "equipment", "level.zombie_equipment_list keys held via player hasweapon", "ids", "[]");
    field(rows, "weapons", "player:getweaponslistprimaries/getweaponammoclip/getweaponammostock;level.zombie_weapons_upgraded", "weapons3", "[null,null,null]");
    field(rows, "melee", "held key of level.zombie_melee_weapon_list, else player.current_melee_weapon", "text", "\"\"");
    field(rows, "origin", "player.origin;decimal_text 3 decimals", "vector3", "[0,0,0]");
    field(rows, "angles", "player.angles;decimal_text 3 decimals;TODO:owl:exact yaw setter", "vector3", "[0,0,0]");
    field(rows, "zone", "TODO:owl:runtime fallback zone identity;v1 captures empty", "text", "\"\"");
    field(rows, "doors", "getentarray(\"zombie_door\",\"targetname\")._door_open;id=label@origin_cm", "ids", "[]");
    field(rows, "debris", "init snapshot minus present getentarray(\"zombie_debris\",\"targetname\");id=label@origin_cm", "ids", "[]");
    field(rows, "power", "map adapter: opaque model/version/data envelope; no global power semantics", "map_state", "{}");
    field(rows, "craftables", "level.buildables_built truthy keys;TODO:owl:runtime identity and pieces", "flags", "{}");
    field(rows, "wonder_quest", "TODO:owl:map adapter known quest milestones;v1 captures empty", "flags", "{}");
    field(rows, "spawn_speed", "level.zombie_move_speed;reapply before releasing the initial-round hold", "decimal", "1");
    field(rows, "spawn_delay", "level.zombie_vars[\"zombie_spawn_delay\"];reapply before releasing the initial-round hold", "decimal", "2");
    // Null means unknown in legacy saves, never an inferred allowance.
    if (!isdefined(revision) || revision >= 3)
    {
        field(rows, "solo_lives", "player.lives", "optional_natural", "null");
        field(rows, "solo_lives_given", "level.solo_lives_given", "optional_natural", "null");
        field(rows, "solo_free_quickrevive", "level.solo_game_free_player_quickrevive;defined value or null", "optional_natural", "null");
    }
    if (!isdefined(revision) || revision >= 4)
        field(rows, "buildables", "observed buildable stubs and player.current_buildable_pieces; count-only route A", "optional_buildables", "null");
    if (!isdefined(revision) || revision >= 5)
        field(rows, "deployed", "player.deployed_equipment models with a stock place_fn; name, saved owner, zone, transform, world|bus parent", "optional_deployed", "null");
    if (!isdefined(revision) || revision >= 6)
        field(rows, "launch", "getdvar mapname/ui_gametype/ui_zm_mapstartlocation", "launch", "null");
    // Reconstruct the exact v1 registry for fingerprint validation only.
    if (isdefined(revision) && revision == 1)
        for (i = 0; i < rows.rows.size; i++)
            if (rows.rows[i].key == "weapons")
            {
                rows.rows[i].type = "weapons2";
                rows.rows[i].fallback = "[null,null]";
            }
    return rows.rows;
}

field(rows, key, source, type, fallback)
{
    row = spawnstruct();
    row.key = key;
    row.source = source;
    row.type = type;
    row.fallback = fallback;
    rows.rows[rows.rows.size] = row;
}
