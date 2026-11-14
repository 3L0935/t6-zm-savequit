// Origins (zm_tomb) world replay: records, gramophone, chamber, crypt discs and
// the Panzer cadence. The `restore_power` half of _savequit_tomb.
//
// Design: research/tomb-staffs-s2.md §4 (records, door, gramophone location,
// chamber zone, discs), §7 (Panzer cadence) and §9 step 5 (the pipeline). The
// generators are replayed first by _savequit_tomb_power; this module runs after
// them, inside the same core power slot, and before the core doors and debris.
//
// Every mutation goes through a stock channel:
//   - a record is a shared `_zm_craftables` piece: `player_take_piece` runs its
//     pickup callback, sets its clientfield and fires
//     `gramophone_<vinyl>_picked_up`, which is exactly what the door and portal
//     threads wait for (O/zm_tomb_main_quest.gsc:209-233, :265-269, :340-345);
//   - the chamber door is opened by notifying the trigger the door thread
//     stored on `chamber_entrance_position` (:337-345): the thread runs the
//     stock 6 s sequence, the blocker, the crypt zone flag and the disc
//     randomizer (:367-381, O/zm_tomb_quest_crypt.gsc:36-46);
//   - the gramophone is placed by notifying the same trigger (door) or the
//     portal's own unitrigger stub (:275-300), which plays the stock placement
//     and starts `teleporter_building_<n>`; a gramophone the player carries is
//     handed back by notifying the door trigger a second time (:392-399);
//   - a disc turns with its own `chamber_disc_move_to_position`
//     (O/zm_tomb_quest_crypt.gsc:206-216);
//   - the Panzer cadence is written into `level.next_mechz_round` /
//     `level.mechz_round_count`, the two fields the stock tracker reads
//     (OZ/_zm_ai_mechz.gsc:346-384).
// No field of a piece, the door or a disc is written by hand.
//
// Stock references are resolved with getfunction (see _savequit_tomb.gsc).

// The core power slot's second half. Returns 1, or 0 with level.sq_error named
// "origins: tomb-replay-readback:<what>" (terminal: from here the replay is
// irreversible).
apply_world_state(world, player)
{
    if (!records_replay(world, player)) return world_fail("records");
    if (!door_replay(world, player)) return world_fail("door");
    if (!gramophone_replay(world, player)) return world_fail("gramophone");
    chamber_zone(world);
    if (!discs_replay(world)) return world_fail("discs");
    mechz_restore(world);
    detail = world_readback(world);
    if (detail.size)
    {
        level.sq_error = "origins: tomb-replay-readback:" + detail;
        return 0;
    }
    return 1;
}

world_fail(what)
{
    label = level.sq_error;
    if (!label.size) label = "origins: tomb-replay-readback:" + what;
    level.sq_error = label;
    return 0;
}

stock_fn(path, name)
{
    return getfunction(path, name);
}

// --- records ---------------------------------------------------------------

// The shared piece stub whose clientfield is `name`
// (O/zm_tomb_craftables.gsc:293-300, :710-726), undefined when absent.
record_piece(name)
{
    if (!isdefined(level.zombie_include_craftables)) return undefined;
    c = level.zombie_include_craftables["gramophone"];
    if (!isdefined(c) || !isdefined(c.a_piecestubs)) return undefined;
    for (i = 0; i < c.a_piecestubs.size; i++)
    {
        stub = c.a_piecestubs[i];
        if (isdefined(stub.client_field_id) && stub.client_field_id == name) return stub;
    }
    return undefined;
}

// Step 1 of the design's §4: every record the save holds is taken through the
// stock pickup, in mask order, which is the order the threads listen in. The
// player record and the master record are what unblock the door (:232-233,
// :265, :269, :340-345); an element record unblocks its portal (:269).
records_replay(world, player)
{
    mask = world.g[2];
    if (!mask) return 1;
    take = stock_fn("maps/mp/zombies/_zm_craftables", "player_take_piece");
    if (!isdefined(take))
    {
        level.sq_error = "origins: tomb-replay-readback:player_take_piece";
        return 0;
    }
    all = scripts\zm\_savequit_tomb_format::records();
    for (i = 0; i < all.size; i++)
    {
        if (!scripts\zm\_savequit_tomb_format::bit_on(mask, i)) continue;
        // Already in a player's hands (a stock re-take would double the stat).
        if (codegetworldclientfield(all[i]) != 0) continue;
        piece = record_piece(all[i]);
        if (!isdefined(piece) || !isdefined(piece.piecespawn))
        {
            level.sq_error = "origins: tomb-replay-readback:record " + all[i];
            return 0;
        }
        player [[take]](piece.piecespawn);
        wait 0.05;
        if (codegetworldclientfield(all[i]) == 0)
        {
            level.sq_error = "origins: tomb-replay-readback:record " + all[i];
            return 0;
        }
    }
    return 1;
}

// --- chamber door ----------------------------------------------------------

// Step 2: the stock sequence, driven by the trigger the door thread stored.
// The thread needs both the player record and the master record in hand
// (`trig_position.has_vinyl`, :340-345), which records_replay took.
door_replay(world, player)
{
    if (world.g[0] != 1) return 1;
    if (on("chamber_entrance_opened")) return 1;
    door = scripts\zm\_savequit_tomb::chamber_door();
    if (!isdefined(door) || !isdefined(door.trigger))
    {
        level.sq_error = "origins: tomb-replay-readback:chamber_entrance";
        return 0;
    }
    // The door thread places the gramophone, plays 6 s, moves the blocker and
    // sets its flag (:367-381). Bounded: a door that does not open is terminal.
    door.trigger notify("trigger", player);
    for (attempt = 0; attempt < 400; attempt++)
    {
        if (on("chamber_entrance_opened")) return 1;
        wait 0.05;
    }
    level.sq_error = "origins: tomb-replay-readback:door";
    return 0;
}

// --- gramophone ------------------------------------------------------------

// A portal's unitrigger stub: the radius trigger the portal thread spawned at
// the stargate origin (zm_tomb_utility.gsc:830-856 registers it dynamic). Found
// by origin, never by index, because the registry holds every tomb trigger.
portal_stub(origin)
{
    if (!isdefined(level._unitriggers) || !isdefined(level._unitriggers.dynamic_stubs)) return undefined;
    all = level._unitriggers.dynamic_stubs;
    for (i = 0; i < all.size; i++)
    {
        stub = all[i];
        if (!isdefined(stub.origin) || !isdefined(stub.radius)) continue;
        if (distancesquared(stub.origin, origin) > 4) continue;
        return stub;
    }
    return undefined;
}

// The stargate struct of portal 1..4 (chambers_init :187-190).
portal_gate(n)
{
    gates = scripts\zm\_savequit_tomb::stargates();
    for (i = 0; i < gates.size; i++)
        if (isdefined(gates[i].script_int) && gates[i].script_int == n) return gates[i];
    return undefined;
}

// 1..4 for a payload gramophone code, 0 when it is not a portal.
portal_index(code)
{
    if (code < 3 || code > 6) return 0;
    return code - 2;
}

// Step 3. `world` and `held` need nothing: the door sequence places it and a
// held one is already in the player's hands (records_replay took the piece).
// A door placement with the door closed is the stock thread's own doing; a
// portal placement has to be driven, because its thread waits for a use.
gramophone_replay(world, player)
{
    n = portal_index(world.g[1]);
    if (n)
    {
        gate = portal_gate(n);
        if (!isdefined(gate))
        {
            level.sq_error = "origins: tomb-replay-readback:stargate " + n;
            return 0;
        }
        stub = portal_stub(gate.origin);
        if (!isdefined(stub))
        {
            level.sq_error = "origins: tomb-replay-readback:portal trigger " + n;
            return 0;
        }
        // The portal thread places the model, starts the song and enables the
        // teleporter (:275-300), then waits for the build to finish (:293-295).
        stub notify("trigger", player);
        for (attempt = 0; attempt < 400; attempt++)
        {
            if (on("teleporter_building_" + n)) break;
            wait 0.05;
        }
        for (attempt = 0; attempt < 400; attempt++)
        {
            if (on("teleporter_building_" + n) == 0) break;
            wait 0.05;
        }
        if (!isdefined(gate.gramophone_model))
        {
            level.sq_error = "origins: tomb-replay-readback:portal " + n;
            return 0;
        }
        return 1;
    }
    // Carried by the player while the chamber door is open: the door thread
    // picks its own model back up on a second trigger (:392-399).
    if (world.g[1] == 1 && world.g[0] == 1)
    {
        door = scripts\zm\_savequit_tomb::chamber_door();
        if (isdefined(door) && isdefined(door.trigger))
        {
            door.trigger notify("trigger", player);
            for (attempt = 0; attempt < 100; attempt++)
            {
                if (codegetworldclientfield("piece_record_zm_player") != 0) return 1;
                wait 0.05;
            }
        }
        level.sq_error = "origins: tomb-replay-readback:gramophone held";
        return 0;
    }
    return 1;
}

// Step 4: the crypt zone is the portal's `script_flag` (:298-299). Written only
// when the gramophone is not on a portal, because that thread asserts it.
chamber_zone(world)
{
    if (world.g[3] != 1) return 1;
    if (portal_index(world.g[1])) return 1;
    common_scripts\utility::flag_set("activate_zone_chamber");
    return 1;
}

// --- crypt discs -----------------------------------------------------------

// Step 5: the discs randomized once the door opened
// (O/zm_tomb_quest_crypt.gsc:36-46, :284-300). Identity is the entity order of
// getentarray (four discs, fixed on the map) and slot i of the payload is that
// order; the rotation itself is stock (`disc.position`, then the disc's own
// move).
discs_replay(world)
{
    if (world.g[0] != 1) return 1;
    crypt = scripts\zm\_savequit_tomb::discs();
    if (crypt.size != 4)
    {
        level.sq_error = "origins: tomb-replay-readback:discs";
        return 0;
    }
    move = stock_fn("maps/mp/zm_tomb_quest_crypt", "chamber_disc_move_to_position");
    if (!isdefined(move))
    {
        level.sq_error = "origins: tomb-replay-readback:chamber_disc_move_to_position";
        return 0;
    }
    // The randomizer turns every disc when the door opens; wait it out.
    for (attempt = 0; attempt < 200; attempt++)
    {
        if (!on("disc_rotation_active")) break;
        wait 0.05;
    }
    for (i = 0; i < 4; i++)
    {
        want = world.g[4 + i];
        if (isdefined(crypt[i].position) && crypt[i].position == want) continue;
        crypt[i].position = want;
        crypt[i] [[move]]();
        wait 0.05;
    }
    return 1;
}

// --- Panzer cadence --------------------------------------------------------

// The stock tracker publishes `level.next_mechz_round` only once the run
// reaches round 8 with `activate_zone_nml` set (OZ/_zm_ai_mechz.gsc:326-336);
// a resumed round therefore restarts the cadence at the resumed round. The
// saved absolute round is written as soon as the tracker has published, and the
// wait is bounded so the gate is never held on an area the player has not
// opened: when nothing was published, the stock value stands and the plan's
// residual `tomb-mechz-schedule-unread` names it.
mechz_restore(world)
{
    if (!world.mechz.size || world.mechz[0] <= 0) return 1;
    return mechz_apply(world.mechz[0], world.mechz[1]);
}

mechz_apply(next_round, count)
{
    for (attempt = 0; attempt < 40; attempt++)
    {
        if (isdefined(level.next_mechz_round) && level.next_mechz_round == next_round
            && isdefined(level.mechz_round_count) && level.mechz_round_count == count) return 1;
        if (isdefined(level.next_mechz_round)) break;
        wait 0.05;
    }
    if (!isdefined(level.next_mechz_round)) return 1;
    level.next_mechz_round = next_round;
    level.mechz_round_count = count;
    scripts\zm\_savequit_diag::note("origins: mechz schedule restored at " + next_round);
    return 1;
}

// --- readback --------------------------------------------------------------

// "" when the live world holds the saved records, door, gramophone placement,
// crypt zone and disc positions, else the first field that does not. The Panzer
// cadence is written asynchronously and is not part of this readback.
world_readback(world)
{
    mask = world.g[2];
    all = scripts\zm\_savequit_tomb_format::records();
    for (i = 0; i < all.size; i++)
    {
        want = scripts\zm\_savequit_tomb_format::bit_on(mask, i);
        if (on_of(codegetworldclientfield(all[i])) != want) return "record " + all[i];
    }
    if (on_of(scripts\zm\_savequit_tomb::flag_on("chamber_entrance_opened")) != world.g[0]) return "door";
    code = scripts\zm\_savequit_tomb::gramophone_code();
    if (code != world.g[1]) return "gramophone " + code;
    if (on_of(scripts\zm\_savequit_tomb::flag_on("activate_zone_chamber")) != world.g[3]) return "chamber zone";
    crypt = scripts\zm\_savequit_tomb::discs();
    if (crypt.size != 4) return "discs";
    for (i = 0; i < 4; i++)
        if (!isdefined(crypt[i].position) || crypt[i].position != world.g[4 + i]) return "disc " + i;
    return "";
}

on(name)
{
    return isdefined(level.flag) && isdefined(level.flag[name]) && level.flag[name];
}

on_of(value)
{
    if (!isdefined(value) || !value) return 0;
    return 1;
}
