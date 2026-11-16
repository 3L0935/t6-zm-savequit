// Origins (zm_tomb) elemental staffs, replay part 2: quest milestones, the
// charger, the upgraded staff, the held staff and the ammo bookkeeping. Runs
// after the generators and the chamber world (records, door, discs), because a
// milestone wakes the crypt orb chain (quest_crypt.gsc:108-200), whose
// descent raises disc_rotation_active.
//
// Map and refusals: research/tomb-save-points.md (task t_e05f45cf). Design:
// research/tomb-staffs-s2.md §6 (owner and accessories), §7 (charger), §8 (ammo).
// Every stage goes through the stock bodies, resolved by getfunction:
//   stage 2  the pedestal claim of tomb_check_crafted_weapon_persistence
//            (O/zm_tomb_craftables.gsc:1147-1166) minus weapon_give's switch,
//            sethintstring and the pickup stat;
//   stage 3  + the charger's own unitrigger stub, notified like a use
//            (place_staff_in_charger / waittill_staff_inserted,
//            main_quest:965-1041; tomb stubs receive `trigger` from
//            tomb_unitrigger_think, zm_tomb_utility.gsc:854-866), then
//            charger.charges_received = saved;
//   stage 4  saved charges >= 20: the stock staff_charger_check tick (:1111-1137)
//            charges it and spawns the upgraded pickup (:1162-1188);
//   stage 5  + the upgraded pickup stub notified (watch_for_player_pickup_staff
//            :479-518: weapon, owner, set_player_staff -> staff_revive_zm in the
//            same block), then the saved ammo, revive first and staff last;
//   stage 6  + the upgraded staff's own charger stub (staff_upgraded_reload_
//            monitor -> place_staff_in_charger, :1191-1215);
//   stage 7  + the upgraded staff taken back: both track_staff_weapon_respawn
//            loops end and re-enable the pedestal (craftables:1303-1330).
#include scripts\zm\_savequit_players;

tomb_fn(name) { return getfunction("maps/mp/zm_tomb_craftables", name); }

staff(index) { return scripts\zm\_savequit_tomb::staff_struct(scripts\zm\_savequit_tomb_staffs::element_at(index)); }

holds(player, weapon) { return scripts\zm\_savequit_tomb_staffs::holds(player, weapon); }

on(name)
{
    return isdefined(level.flag) && isdefined(level.flag[name]) && level.flag[name];
}

fail(index, what)
{
    level.sq_error = "origins: tomb-staff-readback:" + scripts\zm\_savequit_tomb_staffs::element_at(index) + ":" + what;
    return 0;
}

// Returns 1, or 0 with level.sq_error naming the element and the step.
upgrade(world, player)
{
    if (!isdefined(player)) player = sq_solo_player();
    if (!scripts\zm\_savequit_tomb_staffs_replay::progress(world)) return 1;
    quest(world);
    held = -1;
    for (i = 0; i < world.e.size; i++)
    {
        stage = world.e[i][0];
        if (stage == 2 || stage == 5)
        {
            held = i;
            continue;
        }
        if (stage >= 3 && !stage_replay(i, world.e[i], player)) return 0;
    }
    if (held >= 0 && !stage_replay(held, world.e[held], player)) return 0;
    for (i = 0; i < world.e.size; i++)
        if (world.e[i][0] >= 1) bookkeeping(i, world.e[i]);
    rt = scripts\zm\_savequit_integration::install();
    if (held >= 0 && isdefined(rt.tomb_first_weapon) && player hasweapon(rt.tomb_first_weapon))
        player switchtoweaponimmediate(rt.tomb_first_weapon);
    return 1;
}

// Puzzle 1, puzzle 2, unlock, in that order: the quest main() threads advance
// on each flag (quest_fire.gsc:26-34, quest_air :25-28, quest_ice :27-33,
// quest_elec :28-32) and the unlock places the staff's charger trigger
// (staff_upgrade_watch, main_quest:425-429).
quest(world)
{
    for (i = 0; i < world.e.size; i++)
    {
        q = world.e[i][1];
        element = scripts\zm\_savequit_tomb_staffs::element_at(i);
        prefix = scripts\zm\_savequit_tomb_staffs::puzzle_at(i);
        if (q >= 1) set(prefix + "_puzzle_1_complete");
        if (q >= 2) set(prefix + "_puzzle_2_complete");
        if (q >= 3) set("staff_" + element + "_zm_upgrade_unlocked");
    }
}

set(name)
{
    if (on(name)) return;
    common_scripts\utility::flag_set(name);
}

stage_replay(index, row, player)
{
    stage = row[0];
    if (!claim(index, row, player)) return 0;
    if (stage == 2) return 1;
    s = staff(index);
    if (!insert(s, player)) return fail(index, "insert");
    s.charger.charges_received = row[5];
    if (stage == 3) return 1;
    if (!wait_charged(s)) return fail(index, "charge");
    // Stage 4 ends here: the upgraded staff waits on its pickup stub.
    if (stage == 4) return 1;
    // The stock pickup takes the current weapon when the player's other
    // primaries already fill the limit (main_quest:490-499). A staff the save
    // does not hold (stages 6, 7) only passes through the player's hands, so
    // the other primaries step aside for it and come back with their ammo.
    parked = [];
    if (stage != 5) parked = park(player);
    if (!pickup(s, player))
    {
        unpark(player, parked);
        return fail(index, "pickup");
    }
    ammo_held(s, row, player);
    if (stage == 5) return 1;
    if (stage == 6)
    {
        ok = insert(s.upgrade, player);
        unpark(player, parked);
        if (!ok) return fail(index, "refill");
        return 1;
    }
    // Stage 7: the upgraded staff (and the revive staff it brought) leaves the
    // player, as when another staff is picked up (craftables:1117-1127,
    // watch_staff_usage :656-660).
    player takeweapon(s.upgrade.weapname);
    if (player hasweapon("staff_revive_zm")) player takeweapon("staff_revive_zm");
    unpark(player, parked);
    for (attempt = 0; attempt < 60; attempt++)
    {
        if (on(s.weapname + "_enabled") && !isdefined(s.e_owner)) return 1;
        wait 0.05;
    }
    return fail(index, "pedestal");
}

// The player's non-staff primaries as [id, clip, stock] rows, taken away.
park(player)
{
    out = [];
    primaries = player getweaponslistprimaries();
    for (i = 0; i < primaries.size; i++)
    {
        id = primaries[i];
        if (scripts\zm\_savequit_tomb::staff_element(id).size) continue;
        row = [];
        row[0] = id;
        row[1] = player getweaponammoclip(id);
        row[2] = player getweaponammostock(id);
        out[out.size] = row;
        player takeweapon(id);
    }
    return out;
}

// The parked primaries back, as the core grants them (giveweapon(id, 0) then
// the saved ammo, _savequit_restore::restore_weapons).
unpark(player, parked)
{
    for (i = 0; i < parked.size; i++)
    {
        row = parked[i];
        player giveweapon(row[0], 0);
        player setweaponammoclip(row[0], row[1]);
        player setweaponammostock(row[0], row[2]);
    }
}

// Stage 2: the body the persistent pedestal runs for an unclaimed staff
// (craftables:1147-1166).
claim(index, row, player)
{
    s = staff(index);
    element = scripts\zm\_savequit_tomb_staffs::element_at(index);
    stub = scripts\zm\_savequit_tomb_staffs::pedestal_stub(element);
    player giveweapon(s.weapname);
    player setweaponammostock(s.weapname, row[7]);
    player setweaponammoclip(s.weapname, row[6]);
    stub.hint_string = "";
    if (isdefined(level.zombie_craftablestubs) && isdefined(level.zombie_craftablestubs[stub.equipname])
        && isdefined(level.zombie_craftablestubs[stub.equipname].str_taken))
        stub.hint_string = level.zombie_craftablestubs[stub.equipname].str_taken;
    model = getent("craftable_" + s.weapname, "targetname");
    if (isdefined(model)) model ghost();
    track_trigger = tomb_fn("track_crafted_staff_trigger");
    track_respawn = tomb_fn("track_staff_weapon_respawn");
    set_staff = tomb_fn("set_player_staff");
    stub thread [[track_trigger]]();
    stub thread [[track_respawn]](player);
    [[set_staff]](s.weapname, player);
    if (!holds(player, s.weapname) || !isdefined(s.e_owner)) return fail(index, "claim");
    return 1;
}

// A charger stub listens once its staff is unlocked (place_staff_in_charger)
// and takes the staff the player holds (waittill_staff_inserted). A use sent
// before it listens is lost, so it is resent until the staff left the player
// and sits in the charger, bounded.
insert(staff, player)
{
    for (attempt = 0; attempt < 40; attempt++)
    {
        if (isdefined(staff.charge_trigger)) break;
        wait 0.05;
    }
    if (!isdefined(staff.charge_trigger)) return 0;
    for (attempt = 0; attempt < 12; attempt++)
    {
        if (!holds(player, staff.weapname) && isdefined(staff.charger.is_inserted) && staff.charger.is_inserted) return 1;
        staff.charge_trigger notify("trigger", player);
        wait 0.25;
    }
    return 0;
}

// staff_charger_check polls every second and charges 0.5 s later
// (main_quest:1118-1124); spawn_upgraded_staff_triggers then publishes the
// upgraded pickup stub (:1162-1170).
wait_charged(s)
{
    for (attempt = 0; attempt < 80; attempt++)
    {
        if (isdefined(s.charger.is_charged) && s.charger.is_charged && isdefined(s.upgrade.trigger)) return 1;
        wait 0.05;
    }
    return 0;
}

// The upgraded pickup listens after its 0.6 s glow delay (:1171-1176); resent
// until the stock body made the player its owner.
pickup(s, player)
{
    for (attempt = 0; attempt < 24; attempt++)
    {
        if (isdefined(s.upgrade.owner) && s.upgrade.owner == player && holds(player, s.upgrade.weapname)) return 1;
        s.upgrade.trigger notify("trigger", player);
        wait 0.25;
    }
    return 0;
}

// Design §8: the revive staff first, the upgraded staff last, so a pool the
// two share (E3, unmeasured) ends at the staff's value.
ammo_held(s, row, player)
{
    if (row.size == 12 && player hasweapon("staff_revive_zm"))
    {
        player setweaponammostock("staff_revive_zm", row[11]);
        player setweaponammoclip("staff_revive_zm", row[10]);
    }
    player setweaponammostock(s.upgrade.weapname, row[9]);
    player setweaponammoclip(s.upgrade.weapname, row[8]);
}

// The ammo a staff not in the player's hands comes back with: the fields the
// pedestal and the charger hand out (craftables:1149-1153, main_quest:1220-
// 1226, zm_tomb_utility.gsc:1714-1718). For a held staff the row carries its
// live ammo, the value its track_staff_weapon_respawn loop writes into the
// same fields every 0.5 s (craftables:1261-1285): written now, not one tick
// later.
bookkeeping(index, row)
{
    s = staff(index);
    s.prev_ammo_clip = row[6];
    s.prev_ammo_stock = row[7];
    s.upgrade.prev_ammo_clip = row[8];
    s.upgrade.prev_ammo_stock = row[9];
    if (row.size == 12)
    {
        s.upgrade.revive_ammo_clip = row[10];
        s.upgrade.revive_ammo_stock = row[11];
    }
}
