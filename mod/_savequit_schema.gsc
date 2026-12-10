// Declarative v10 contract. Capture and replay use this shared field registry.
// source records the verified getter or the
// remaining TODO; it is never an instruction to raw-write memory.
version() { return 10; }

// Revisions the load gate can replay. v6 carries the launch identity the gate
// needs; its missing offhand row decodes as unknown and the restore names it
// instead of refusing (research/capture.md Q6). A v6/v7 save has no
// emulated_perks row: unknown, named `emulated-perks-unknown` on a B2W map
// (research/emulated-perks.md §4). A v6-v8 save has no afterlife row: unknown,
// named `afterlife:round-deaths-unknown` on Mob of the Dead
// (research/prison.md §A.8). A v6-v9 save has no pacing row: unknown, named
// `pacing` (_savequit_pacing). v1-v5 stay readable for inspection only.
replayable(revision)
{
    return isdefined(revision) && (revision == 6 || revision == 7 || revision == 8 || revision == 9 || revision == version());
}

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
    if (!isdefined(revision) || revision >= 7)
        field(rows, "offhand", "player.current_lethal_grenade/current_tactical_grenade/current_placeable_mine;hasweapon;getweaponammoclip/getweaponammostock", "optional_offhand", "null");
    // B2W emulated perks, kept out of `perks` (setperk raises `Unknown perk`).
    if (!isdefined(revision) || revision >= 8)
        field(rows, "emulated_perks", "getarraykeys(player.waw2bo2_perks) when level.waw2bo2_compat_ready, else null", "optional_ids", "null");
    // Mob of the Dead afterlife drain counters (research/prison.md §A.8):
    // null off an afterlife map; never a ghost field (a ghost is never saved).
    if (!isdefined(revision) || revision >= 9)
        field(rows, "afterlife", "player.lives cap (level.is_forever_solo_game), afterliferound/afterlifedeaths when level.zombiemode_using_afterlife", "optional_afterlife", "null");
    // Round pacing kept in stock level scalars: box location and counters,
    // power-up drop pacing and bag, dog and leaper schedules (_savequit_pacing).
    if (!isdefined(revision) || revision >= 10)
        field(rows, "pacing", "level.chests[level.chest_index] id, chest_moves, chest_accessed, pulls_since_last_ray_gun/tesla_gun; zombie_vars[zombie_powerup_drop_increment], zombie_powerup_array/index; next_dog_round, dog_round_count; next_leaper_round, leaper_round_count", "optional_pacing", "null");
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

// Perks the engine grants from the CHARACTER DRAW, never from a purchase:
// set_player_is_female() setperks specialty_gpsjammer
// (_zm_utility.gsc:4679-4686) once a map sets level.use_female_animations
// (zm_highrise.gsc:58; the solo character index is drawn per match,
// zm_highrise.gsc:1231-1245). It is a real carried perk
// (perk_gpsjammer_immune_kills, _challenges.gsc:852-853), so getperks()
// reports it on a female draw.
//
// It belongs to the live character, so it is declared once here, outside the
// save: capture drops it (a save never carries it), sync never stops it, and
// the perk readback ignores it on both sides, otherwise a different solo draw
// would refuse an honest resume on any map with a female model. This is not a
// map grant: a map's own socle is each adapter's stock_perks().
character_perks()
{
    out = [];
    out[0] = "specialty_gpsjammer";
    return out;
}
