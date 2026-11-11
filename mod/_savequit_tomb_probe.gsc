// Origins (zm_tomb) device probe for experiments E1-E7. Read-only.
//
// Protocol and expected values: research/tomb-device-probe.md (this file's
// owner document). Experiments: E1-E2 of research/tomb-generators-staffs.md §9,
// E3-E7 of research/tomb-staffs-s2.md §14 (in main since a47dbbf).
//
// Same form as the Nuketown arrival journal (_savequit_nuketown_schedule
// event()): one `logprint` line per observation, the project's only log
// channel, which lands in the active mod's games_mp.log on the port
// (_savequit_session.gsc:95-97). Every line is
//   sq_tomb_<topic>|<seq>|<gettime>|r=<round>|<payload>
// so `grep sq_tomb_` returns the whole journal and nothing else.
//
// Read-only by construction: this file calls no setter, sets no flag, sends no
// notify, writes no dvar and gives or takes nothing; the only write is its own
// level.sq_tomb journal struct. tools/lib/tomb_probe_tests.py fails on any
// write builtin, notify or level assignment, on a logprint without the prefix
// and on a qualified map reference.
// It is fused into sq_maps (mod/bundles.json): no script slot is added.
//
// Lifetime: main.gsc init() threads tp_start() on every map; tp_start() returns at
// once unless mapname is zm_tomb, and the dvar sq_tomb_probe "0" switches it
// off (an undeclared dvar reads "", so the default is on). It reads clientfields
// only after the map raised capture_zones_init_done, which the stock sets after
// registering them.
//
// Timing: a census at every between_round_over (E1, E2 locks), a 0.5 s tick
// that logs only what changed (flags, staffs, pieces, ammo, weapon lists,
// restore report), and one listener per stock notify the S2 neutralisers rely
// on (mechz_killed, zone_captured_by_player, player_teleported, biplane_down,
// staff_piece_capture_complete, all_zones_captured_none_lost).

tp_tick_seconds() { return 0.5; }

// Gramophone table use radius (units). The table is the `gramophone` craftable
// stub (O/zm_tomb_craftables.gsc:518); the radius only marks "the player
// stands at it", it is not a stock value.
tp_table_radius() { return 96; }

tp_active()
{
    if (getdvar("sq_tomb_probe") == "0") return 0;
    return tolower(getdvar("mapname")) == "zm_tomb";
}

tp_start()
{
    if (!tp_active()) return 0;
    level endon("end_game");
    tp_journal();
    for (attempt = 0; attempt < 1200 && !tp_flag("capture_zones_init_done"); attempt++)
        wait tp_tick_seconds();
    tp_emit_all(tp_census("start"), 0);
    level thread tp_watch_boundary();
    level thread tp_watch_event("mechz_killed");
    level thread tp_watch_event("zone_captured_by_player");
    level thread tp_watch_event("player_teleported");
    level thread tp_watch_event("biplane_down");
    level thread tp_watch_event("staff_piece_capture_complete");
    level thread tp_watch_event("all_zones_captured_none_lost");
    for (;;)
    {
        tp_emit_all(tp_observe(), 1);
        wait tp_tick_seconds();
    }
}

tp_watch_boundary()
{
    level endon("end_game");
    for (;;)
    {
        level waittill("between_round_over");
        tp_emit_all(tp_census("boundary"), 0);
    }
}

// a and b are the notify arguments: mechz_killed origin, zone_captured_by_player
// zone name, player_teleported player and element enum (design S2 §3).
tp_watch_event(name)
{
    level endon("end_game");
    for (;;)
    {
        level waittill(name, a, b);
        c = tp_collector();
        tp_add(c, "", "ev", name + "|a=" + tp_arg_text(a) + "|b=" + tp_arg_text(b));
        tp_emit_all(c, 0);
    }
}

// A notify argument as text. An entity cannot be concatenated to a string, so
// a player (player_teleported) is named, never printed.
tp_arg_text(value)
{
    if (isdefined(value) && isplayer(value)) return "player";
    return tp_text(value);
}

// --- journal ---------------------------------------------------------------

tp_journal()
{
    if (!isdefined(level.sq_tomb))
    {
        level.sq_tomb = spawnstruct();
        level.sq_tomb.seq = 0;
        level.sq_tomb.last = [];
    }
    return level.sq_tomb;
}

tp_collector()
{
    c = spawnstruct();
    c.keys = [];
    c.topics = [];
    c.bodies = [];
    return c;
}

// key "" = always emitted; otherwise emitted only when the body changed since
// the last emission under that key (edge mode of emit_all).
tp_add(c, key, topic, body)
{
    c.keys[c.keys.size] = key;
    c.topics[c.topics.size] = topic;
    c.bodies[c.bodies.size] = body;
}

tp_emit_all(c, edge)
{
    p = tp_journal();
    for (i = 0; i < c.topics.size; i++)
    {
        key = c.keys[i];
        if (edge && key.size)
        {
            if (isdefined(p.last[key]) && p.last[key] == c.bodies[i]) continue;
            p.last[key] = c.bodies[i];
        }
        p.seq++;
        logprint("sq_tomb_" + c.topics[i] + "|" + p.seq + "|" + gettime() + "|r=" + tp_text(level.round_number) + "|" + c.bodies[i] + "\n");
    }
}

// --- readers ---------------------------------------------------------------

tp_text(value)
{
    if (!isdefined(value)) return "u";
    return "" + value;
}

tp_flag(name)
{
    return isdefined(level.flag) && isdefined(level.flag[name]) && level.flag[name];
}

// "1", "0", or "u" for a flag the map never initialised.
tp_flag_text(name)
{
    if (!isdefined(level.flag) || !isdefined(level.flag[name])) return "u";
    if (level.flag[name]) return "1";
    return "0";
}

tp_ent_text(zone, name)
{
    if (!isdefined(zone.ent_flag) || !isdefined(zone.ent_flag[name])) return "u";
    if (zone.ent_flag[name]) return "1";
    return "0";
}

tp_cf(name)
{
    return tp_text(codegetworldclientfield(name));
}

tp_player()
{
    players = getplayers();
    if (!isdefined(players) || !players.size) return undefined;
    return players[0];
}

tp_join(items)
{
    out = "";
    for (i = 0; i < items.size; i++)
    {
        if (i) out += ",";
        out += tp_text(items[i]);
    }
    return out;
}

// Six generators, registration order (O/zm_tomb_capture_zones.gsc:330-345).
tp_generators() { return scripts\zm\_savequit_tomb_format::names(); }

// Level flags of the generator model (design §1.2) then of the staff and
// chamber chains (S2 §4, §7); edges of the second group time the stock
// sequences E4 compares the replay against.
tp_flag_names()
{
    out = strtok("zone_capture_in_progress recapture_event_in_progress capture_zones_init_done recapture_zombies_cleared generator_under_attack all_zones_captured generator_lost_to_recapture_zombies power_on pack_machine_in_use", " ");
    more = strtok("gramophone_placed chamber_entrance_opened activate_zone_crypt activate_zone_chamber activate_zone_village_0 activate_zone_nml any_crystal_picked_up disc_rotation_active ee_all_staffs_crafted ee_all_staffs_upgraded ee_all_staffs_placed mechz_round", " ");
    for (i = 0; i < more.size; i++) out[out.size] = more[i];
    p = scripts\zm\_savequit_tomb::puzzles();
    e = scripts\zm\_savequit_tomb::elements();
    for (i = 0; i < 4; i++)
    {
        out[out.size] = p[i] + "_puzzle_1_complete";
        out[out.size] = p[i] + "_puzzle_2_complete";
        out[out.size] = "staff_" + e[i] + "_zm_upgrade_unlocked";
        out[out.size] = "staff_" + e[i] + "_zm_enabled";
        out[out.size] = "charger_ready_" + (i + 1);
        out[out.size] = "teleporter_building_" + (i + 1);
    }
    return out;
}

// --- E1: census of the capture fields (boundary and start) ------------------

tp_census(when)
{
    c = tp_collector();
    tp_add(c, "", "e1_launch", "when=" + when + "|" + tp_launch_text());
    names = tp_generators();
    if (!isdefined(level.zone_capture) || !isdefined(level.zone_capture.zones))
        tp_add(c, "", "e1_zone", "registry=missing");
    else
        for (i = 0; i < names.size; i++) tp_add(c, "", "e1_zone", tp_zone_text(names[i]));
    tp_add(c, "", "e1_level", tp_level_text());
    tp_e2_locks(c, "");
    return c;
}

tp_launch_text()
{
    out = "mapname=" + getdvar("mapname") + "|gametype=" + getdvar("ui_gametype")
        + "|location=" + getdvar("ui_zm_mapstartlocation") + "|g_gametype=" + getdvar("g_gametype");
    rt = level.sq_runtime;
    if (!isdefined(rt)) return out + "|registry=u|ext=u";
    return out + "|registry=" + tp_text(rt.extension_key) + "|ext=" + tp_text(rt.extension_id);
}

tp_zone_text(name)
{
    z = level.zone_capture.zones[name];
    if (!isdefined(z)) return name + "|absent";
    n = tp_text(z.script_int);
    return name + "|pc=" + tp_ent_text(z, "player_controlled") + "|cont=" + tp_ent_text(z, "zone_contested")
        + "|att=" + tp_ent_text(z, "attacked_by_recapture_zombies") + "|tgt=" + tp_ent_text(z, "current_recapture_target_zone")
        + "|init=" + tp_ent_text(z, "zone_initialized") + "|prog=" + tp_text(z.n_current_progress)
        + "|last=" + tp_text(z.n_last_progress) + "|state=" + tp_cf("state_" + name) + "|bar=" + tp_cf(name)
        + "|hud=" + tp_cf("zone_capture_hud_generator_" + n) + "|crystal=" + tp_cf("zone_capture_monolith_crystal_" + n)
        + "|smoke=" + tp_cf("zone_capture_perk_machine_smoke_fx_" + n);
}

tp_level_text()
{
    names = tp_flag_names();
    out = "";
    for (i = 0; i < 9; i++) out += names[i] + "=" + tp_flag_text(names[i]) + "|";
    target = 0;
    if (isdefined(level.zone_capture) && isdefined(level.zone_capture.recapture_target)) target = 1;
    return out + "packapunch_anim=" + tp_cf("packapunch_anim") + "|hud_all=" + tp_cf("zone_capture_hud_all_generators_captured")
        + "|total=" + tp_text(level.total_capture_zones) + "|rtarget=" + target
        + "|mechz_left=" + tp_text(level.mechz_left_to_spawn) + "|next_mechz=" + tp_text(level.next_mechz_round)
        + "|ee_step=" + tp_text(level.n_ee_step);
}

// --- E2: replay readback ------------------------------------------------------

// Lock state of every machine and box of each zone (design §4.2 step 5), and
// the Pack-a-Punch trigger (pack_a_punch_enable :309-318, trigger_on clears
// trigger_off). key "" at a boundary; keyed edges after a restore.
tp_e2_locks(c, prefix)
{
    names = tp_generators();
    if (!isdefined(level.zone_capture) || !isdefined(level.zone_capture.zones)) return;
    for (i = 0; i < names.size; i++)
    {
        z = level.zone_capture.zones[names[i]];
        if (!isdefined(z)) continue;
        perks = "";
        if (isdefined(z.perk_machines))
        {
            keys = getarraykeys(z.perk_machines);
            for (k = 0; k < keys.size; k++) perks += keys[k] + ":" + tp_text(z.perk_machines[keys[k]].is_locked) + ",";
        }
        random = [];
        if (isdefined(z.perk_machines_random))
            for (k = 0; k < z.perk_machines_random.size; k++) random[k] = z.perk_machines_random[k].is_locked;
        boxes = [];
        if (isdefined(z.mystery_boxes))
            for (k = 0; k < z.mystery_boxes.size; k++) boxes[k] = z.mystery_boxes[k].is_locked;
        key = "";
        if (prefix.size) key = prefix + names[i];
        tp_add(c, key, "e2_locks", names[i] + "|pc=" + tp_ent_text(z, "player_controlled") + "|perks=" + perks
            + "|random=" + tp_join(random) + "|boxes=" + tp_join(boxes));
    }
    key = "";
    if (prefix.size) key = prefix + "pap";
    tp_add(c, key, "e2_pap", tp_pap_text());
}

tp_pap_text()
{
    t = getent("specialty_weapupgrade", "script_noteworthy");
    off = "u";
    if (isdefined(t))
    {
        off = "0";
        if (isdefined(t.trigger_off) && t.trigger_off) off = "1";
    }
    return "trigger_off=" + off + "|power_on=" + tp_flag_text("power_on") + "|all=" + tp_flag_text("all_zones_captured")
        + "|lost=" + tp_flag_text("generator_lost_to_recapture_zombies") + "|anim=" + tp_cf("packapunch_anim")
        + "|hud_all=" + tp_cf("zone_capture_hud_all_generators_captured");
}

tp_report_text()
{
    r = level.sq_restore_report;
    return "restored=" + tp_join(r.restored) + "|skipped=" + tp_join(r.skipped) + "|unsupported=" + tp_join(r.unsupported);
}

// --- tick: everything that changed --------------------------------------------

tp_observe()
{
    c = tp_collector();
    names = tp_flag_names();
    for (i = 0; i < names.size; i++) tp_add(c, "f:" + names[i], "flag", names[i] + "=" + tp_flag_text(names[i]));
    if (isdefined(level.sq_error) && level.sq_error.size) tp_add(c, "err", "e2_err", level.sq_error);
    rt = level.sq_runtime;
    if (isdefined(rt) && isdefined(rt.trace) && rt.trace.size) tp_add(c, "trace", "e2_trace", rt.trace[rt.trace.size - 1]);
    if (isdefined(level.sq_restore_report))
    {
        tp_add(c, "report", "e2_report", tp_report_text());
        tp_e2_locks(c, "l:");
    }
    who = tp_player();
    if (isdefined(who))
    {
        tp_add(c, "ammo", "e3_ammo", tp_ammo_text(who));
        tp_add(c, "lists", "e7_list", tp_lists_text(who));
        tp_add(c, "held", "e6_held", tp_held_text(who));
        tp_add(c, "table", "e6_table", tp_table_text(who));
    }
    tp_staffs(c);
    tp_craftables(c, who);
    tp_add(c, "ice", "e5_ice", tp_ice_text());
    tp_add(c, "plane", "e5_plane", tp_plane_text());
    tp_add(c, "ready", "e5_ready", tp_ready_text());
    tp_add(c, "cf", "e6_cf", tp_piece_fields_text());
    return c;
}

// E3: every held staff (base, upgraded, alt mode, revive) with clip/stock.
// Shared pools show as a revive stock above its own max 3 (S2 §8 table) or as
// one value moving in step with the staff's.
tp_ammo_text(who)
{
    out = "cur=" + tp_text(who getcurrentweapon());
    held = who getweaponslist();
    for (i = 0; i < held.size; i++)
        if (issubstr(held[i], "staff"))
            out += "|" + held[i] + "=" + tp_text(who getweaponammoclip(held[i])) + "/" + tp_text(who getweaponammostock(held[i]));
    return out;
}

// E7: the two lists the capture reads, verbatim.
tp_lists_text(who)
{
    return "cur=" + tp_text(who getcurrentweapon()) + "|prim=" + tp_join(who getweaponslistprimaries())
        + "|all=" + tp_join(who getweaponslist());
}

// E4: per staff the charger and owner fields of the stage model (S2 §2, §7).
// prev_ammo bookkeeping is left out on purpose: track_staff_weapon_respawn
// rewrites it every 0.5 s while a staff fires, E3 owns ammo.
tp_staffs(c)
{
    if (!isdefined(level.a_elemental_staffs)) return;
    for (i = 0; i < level.a_elemental_staffs.size; i++)
    {
        s = level.a_elemental_staffs[i];
        if (!isdefined(s)) continue;
        body = tp_text(s.element);
        if (isdefined(s.charger))
            body += "|ins=" + tp_text(s.charger.is_inserted) + "|charges=" + tp_text(s.charger.charges_received)
                + "|charged=" + tp_text(s.charger.is_charged) + "|full=" + tp_text(s.charger.full);
        owner = 0;
        if (isdefined(s.upgrade) && isdefined(s.upgrade.owner)) owner = 1;
        body += "|up_owner=" + owner + "|staffs_charged=" + tp_text(level.staffs_charged);
        tp_add(c, "s:" + tp_text(s.element), "e4_staff", body);
    }
}

// E5/E6: every piece of the four staffs and the gramophone, one line per
// craftable. w world, r revealed (canmove, origin given), t taken (shared
// inventory), h held as the player's carried piece, c crafted.
tp_craftables(c, who)
{
    if (!isdefined(level.a_uts_craftables)) return;
    for (i = 0; i < level.a_uts_craftables.size; i++)
    {
        stub = level.a_uts_craftables[i];
        if (!isdefined(stub) || !isdefined(stub.equipname)) continue;
        name = stub.equipname;
        if (name != "gramophone" && !issubstr(name, "elemental_staff_")) continue;
        body = name + "|crafted=" + tp_text(stub.crafted);
        if (isdefined(stub.craftablespawn) && isdefined(stub.craftablespawn.a_piecespawns))
        {
            pieces = stub.craftablespawn.a_piecespawns;
            for (k = 0; k < pieces.size; k++) body += "|" + tp_piece_text(pieces[k], who);
        }
        tp_add(c, "p:" + name, "e5_piece", body);
    }
}

tp_piece_text(piece, who)
{
    if (!isdefined(piece)) return "u";
    state = "w";
    if (isdefined(piece.canmove) && piece.canmove) state = "r";
    if (isdefined(piece.in_shared_inventory) && piece.in_shared_inventory) state = "t";
    if (isdefined(who) && isdefined(who.current_craftable_piece) && who.current_craftable_piece == piece) state = "h";
    if (isdefined(piece.crafted) && piece.crafted) state = "c";
    out = tp_text(piece.piecename) + "=" + state;
    if (state == "r" && isdefined(piece.model)) out += "@" + piece.model.origin;
    return out;
}

tp_held_text(who)
{
    piece = who.current_craftable_piece;
    if (!isdefined(piece)) return "none";
    return tp_text(piece.craftablename) + ":" + tp_text(piece.piecename);
}

// E6: whether the player stands at the gramophone table and presses use.
tp_table_text(who)
{
    if (!isdefined(level.a_uts_craftables)) return "table=u";
    for (i = 0; i < level.a_uts_craftables.size; i++)
    {
        stub = level.a_uts_craftables[i];
        if (!isdefined(stub) || !isdefined(stub.equipname) || stub.equipname != "gramophone") continue;
        if (!isdefined(stub.origin)) return "table=no_origin";
        near = distance(who.origin, stub.origin) < tp_table_radius();
        use = 0;
        if (near && who usebuttonpressed()) use = 1;
        return "near=" + near + "|use=" + use + "|crafted=" + tp_text(stub.crafted);
    }
    return "table=absent";
}

// E5: the dig array the ice neutraliser edits (main_quest:888-903).
tp_ice_text()
{
    a = level.ice_staff_pieces;
    if (!isdefined(a)) return "array=u";
    out = "n=" + a.size;
    for (i = 0; i < a.size; i++)
        if (isdefined(a[i])) out += "|" + i + "=" + tp_text(a[i].zone_substr) + ":" + tp_text(a[i].num_misses);
    return out;
}

// E5: the biplane vehicle the optional watcher would find (main_quest:713-715).
tp_plane_text()
{
    v = getvehiclearray();
    out = "";
    count = 0;
    for (i = 0; i < v.size; i++)
    {
        if (!isdefined(v[i]) || !isdefined(v[i].vehicletype) || v[i].vehicletype != "biplane_zm") continue;
        count++;
        down = "u";
        if (isdefined(v[i].ent_flag) && isdefined(v[i].ent_flag["biplane_down"])) down = "" + v[i].ent_flag["biplane_down"];
        out += "|down=" + down;
    }
    return "biplanes=" + count + out;
}

// E5: the readiness gate of the S2 pipeline (S2 §9 step 1).
tp_ready_text()
{
    stubs = 0;
    missing = 0;
    if (isdefined(level.a_uts_craftables))
        for (i = 0; i < level.a_uts_craftables.size; i++)
        {
            stub = level.a_uts_craftables[i];
            if (!isdefined(stub) || !isdefined(stub.equipname)) continue;
            if (stub.equipname != "gramophone" && !issubstr(stub.equipname, "elemental_staff_")) continue;
            if (issubstr(stub.equipname, "elemental_staff_")) stubs++;
            if (!isdefined(stub.craftablespawn) || !isdefined(stub.craftablespawn.a_piecespawns)) missing++;
        }
    ice = 0;
    if (isdefined(level.ice_staff_pieces) && level.ice_staff_pieces.size > 2 && isdefined(level.ice_staff_pieces[2].zone_substr)) ice = 1;
    box = 0;
    if (isdefined(level.a_uts_challenge_boxes))
        for (i = 0; i < level.a_uts_challenge_boxes.size; i++)
            if (isdefined(level.a_uts_challenge_boxes[i]) && isdefined(level.a_uts_challenge_boxes[i].str_location)
                && level.a_uts_challenge_boxes[i].str_location == "church_capture") box = 1;
    return "staff_stubs=" + stubs + "|unspawned=" + missing + "|ice2=" + ice + "|church_box=" + box;
}

// E6: the shared-piece HUD bits (craftables:342-363) and the stock pickup
// counters (:654-663,728-754).
tp_piece_fields_text()
{
    e = scripts\zm\_savequit_tomb::elements();
    parts = strtok("gem ustaff mstaff lstaff", " ");
    out = "";
    for (i = 0; i < e.size; i++)
    {
        craftable = "elemental_staff_" + e[i];
        out += e[i] + "=";
        for (k = 0; k < parts.size; k++) out += tp_cf("piece_staff_zm_" + parts[k] + "_" + e[i]);
        out += ":" + tp_keyed(level.num_staffpieces_picked_up, craftable) + ":" + tp_keyed(level.staff_part_count, craftable) + "|";
    }
    records = scripts\zm\_savequit_tomb::record_fields();
    out += "records=";
    for (i = 0; i < records.size; i++) out += tp_cf(records[i]);
    out += "|quest=";
    for (i = 1; i <= 4; i++) out += tp_cf("quest_state" + i);
    return out + "|owner=" + tp_cf("staff_player1");
}

// One entry of a level array keyed by craftable name, "u" when absent.
tp_keyed(table, key)
{
    if (!isdefined(table) || !isdefined(table[key])) return "u";
    return "" + table[key];
}
