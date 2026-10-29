// Declarative v1 contract. No live capture or restore is installed.
// source is a documented candidate, NEVER an instruction to raw-write memory.
// TODO sources reserve required product fields; owl must resolve before capture.
version() { return 1; }

fields()
{
    rows = [];
    field(rows, "map", "TODO:owl:stable map asset identifier", "text", "\"\"");
    field(rows, "round", "level.round_number", "positive", "1");
    field(rows, "timestamp", "TODO:owl:restart-stable wall clock", "natural", "0");
    field(rows, "character", "TODO:owl:character identity", "text", "\"\"");
    field(rows, "points", "player.score", "natural", "0");
    field(rows, "kills", "player.kills", "natural", "0");
    field(rows, "downs", "player.downs", "natural", "0");
    field(rows, "headshots", "player.headshots", "natural", "0");
    field(rows, "perks", "TODO:owl:script perk effects beyond HasPerk", "ids", "[]");
    field(rows, "equipment", "TODO:owl:complete equipment inventory", "ids", "[]");
    field(rows, "weapons", "player:getweaponslistprimaries/getweaponammoclip/getweaponammostock;TODO:owl:upgrade", "weapons2", "[null,null]");
    field(rows, "origin", "TODO:owl:portable origin getter and legal placement", "vector3", "[0,0,0]");
    field(rows, "angles", "TODO:owl:portable angles getter and exact yaw setter", "vector3", "[0,0,0]");
    field(rows, "zone", "TODO:owl:runtime fallback zone identity", "text", "\"\"");
    field(rows, "doors", "entity.door._door_open;TODO:owl:runtime stable identity", "ids", "[]");
    field(rows, "power", "TODO:owl:map adapter replay for distributed power", "flags", "{}");
    field(rows, "craftables", "level.buildables_built;TODO:owl:runtime identity and pieces", "flags", "{}");
    field(rows, "wonder_quest", "TODO:owl:map adapter known quest milestones", "flags", "{}");
    return rows;
}

field(rows, key, source, type, fallback)
{
    row = spawnstruct();
    row.key = key;
    row.source = source;
    row.type = type;
    row.fallback = fallback;
    rows[rows.size] = row;
}
