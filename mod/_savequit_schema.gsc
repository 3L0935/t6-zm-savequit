// Declarative v1 contract. Capture lives in _savequit_capture.gsc; restore and
// map replay are not installed. source records the verified getter or the
// remaining TODO; it is never an instruction to raw-write memory.
version() { return 1; }

// A plain array passed to a function is not reliably shared on the T6Requiem
// VM (measured 2026-10-29: appending inside the callee left the caller's array
// empty). The builder therefore carries the array in a struct, which is passed
// by reference, and returns the array itself.
fields()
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
    field(rows, "weapons", "player:getweaponslistprimaries/getweaponammoclip/getweaponammostock;level.zombie_weapons_upgraded", "weapons2", "[null,null]");
    field(rows, "melee", "held key of level.zombie_melee_weapon_list, else player.current_melee_weapon", "text", "\"\"");
    field(rows, "origin", "player.origin;decimal_text 3 decimals", "vector3", "[0,0,0]");
    field(rows, "angles", "player.angles;decimal_text 3 decimals;TODO:owl:exact yaw setter", "vector3", "[0,0,0]");
    field(rows, "zone", "TODO:owl:runtime fallback zone identity;v1 captures empty", "text", "\"\"");
    field(rows, "doors", "getentarray(\"zombie_door\",\"targetname\")._door_open;id=label@origin_cm", "ids", "[]");
    field(rows, "debris", "init snapshot minus present getentarray(\"zombie_debris\",\"targetname\");id=label@origin_cm", "ids", "[]");
    field(rows, "power", "level.flag[\"power_on\"];TODO:owl:map adapter replay for distributed power", "flags", "{}");
    field(rows, "craftables", "level.buildables_built truthy keys;TODO:owl:runtime identity and pieces", "flags", "{}");
    field(rows, "wonder_quest", "TODO:owl:map adapter known quest milestones;v1 captures empty", "flags", "{}");
    field(rows, "spawn_speed", "level.zombie_move_speed;reapply before releasing the initial-round hold", "decimal", "1");
    field(rows, "spawn_delay", "level.zombie_vars[\"zombie_spawn_delay\"];reapply before releasing the initial-round hold", "decimal", "2");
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
