// Nuketown perk machines: read, park the stock delivery, put the saved
// location back (level B), recall the machines that had landed.
//
// Stock facts (PC x86 GSC, research/nuketown-perk-arrival.md, NP = zm_nuked_perks.gsc,
// ZP = _zm_perks.gsc, CU = common_scripts/utility.gsc):
//   - init_nuked_perks draws one location per machine: the solo revive from the
//     `solo_revive` pool, the other four from the rest (NP:44-96); each machine
//     carries its location key in script_int (ZP:2921);
//   - perks_from_the_sky lifts every machine 8000 units (move_perk, a 5 s
//     moveto that records original_pos/original_angles, NP:387-393) and turns
//     each use trigger off (NP:339-356): trigger_off == 1 means "not arrived",
//     EXCEPT for an exhausted solo Quick Revive (see revive_exhausted());
//   - every delivery enters bring_perk, whose first effectful statement is
//     flag_waitopen("perk_vehicle_bringing_in_perk") (NP:166). Setting that flag
//     ourselves parks the stock queue on its own lock, without replacefunc.
// This module never calls bring_perk, never drives the vehicle and never plays
// the landing (no damage, no stun, no zombie_total change).

flag_name() { return "perk_vehicle_bringing_in_perk"; }
top_height() { return 8000; }

// Machine targetname per identity (ZP:2935-3038).
vending(perk)
{
    if (perk == "specialty_quickrevive") return "vending_revive";
    if (perk == "specialty_fastreload") return "vending_sleight";
    if (perk == "specialty_rof") return "vending_doubletap";
    if (perk == "specialty_armorvest") return "vending_jugg";
    if (perk == "specialty_weapupgrade") return "vending_packapunch";
    return undefined;
}

flag_declared()
{
    return isdefined(level.flag) && isdefined(level.flag[flag_name()]);
}

flag_up()
{
    return flag_declared() && level.flag[flag_name()];
}

// The solo Quick Revive quota is spent (ZP = _zm_perks.gsc, PC x86 GSC):
// give_perk raises flag solo_revive once level.solo_lives_given reaches 3
// (ZP:2017-2030); solo_revive_buy_trigger_move_trigger then turns the revive
// USE trigger off for good (ZP:1937-1949), disable_quickrevive does the same on
// a power cycle (ZP:3317-3329), and revive_solo_fx flies the machine 40 units
// up, turns its clip off, shows the blocker and hides it (ZP:1141-1206). So
// trigger_off on the revive is not exclusive to "not arrived". The counter only
// grows through a held Quick Revive (ZP:2027 purchase, ZP:3251 power path), and
// the solo machine can only be bought once it has landed: exhausted counters
// prove the arrival. The same two counters are saved by the core
// (_savequit_schema solo_lives_given) and restored before the machines, so the
// capture and the resume read the same predicate.
revive_exhausted()
{
    if (!isdefined(level.solo_lives_given) || level.solo_lives_given < 3) return 0;
    return isdefined(level.flag) && isdefined(level.flag["solo_revive"]) && level.flag["solo_revive"];
}

// A stock delivery is in flight: the flag is up and this mod did not raise it.
in_flight()
{
    rt = scripts\zm\_savequit_integration::install();
    return flag_up() && !(isdefined(rt.nk_parked) && rt.nk_parked);
}

// --- live read ---------------------------------------------------------------

// The five machines as the stock spawned them, or undefined with level.sq_error.
// Each entry: perk, trigger, machine, landed (0/1: arrived), off (use trigger
// off), disabled (the arrived, quota-exhausted solo revive), loc. Read-only.
live()
{
    ids = scripts\zm\_savequit_nuketown_format::perks();
    triggers = getentarray("zombie_vending", "targetname");
    out = [];
    for (i = 0; i < triggers.size; i++)
    {
        t = triggers[i];
        perk = t.script_noteworthy;
        if (!isdefined(perk) || !scripts\zm\_savequit_ids::string_in(ids, perk))
            return unreadable("unknown machine " + perk);
        for (j = 0; j < out.size; j++)
            if (out[j].perk == perk) return unreadable("duplicate machine " + perk);
        e = spawnstruct();
        e.perk = perk;
        e.trigger = t;
        e.off = isdefined(t.trigger_off) && t.trigger_off;
        // An exhausted revive arrived and stays disabled: never a delivery due.
        e.disabled = e.off && perk == "specialty_quickrevive" && revive_exhausted();
        // An explicit 0/1, not a boolean expression: it is written as a JSON
        // number by the payload builder.
        e.landed = 1;
        if (e.off && !e.disabled) e.landed = 0;
        e.replaced = 0;
        m = t.machine;
        loc = undefined;
        if (isdefined(m)) loc = m.script_int;
        // revive_hide makes turn_revive_on call turn_perk_off(1), which deletes
        // the machine the trigger points at and spawns a hidden copy with the
        // same targetname but none of its fields (ZP:1124-1136, 1496-1509). The
        // location of the solo revive is then the key level B relocated it to
        // on this load, else the struct the stock drew for it
        // (level.random_revive_structs[0], NP:55-60).
        if (!isdefined(m) && e.disabled)
        {
            m = getent(vending(perk), "targetname");
            e.replaced = 1;
            loc = solo_revive_loc();
        }
        if (!isdefined(m)) return unreadable("machine of " + perk);
        if (!isdefined(loc)) return unreadable("location of " + perk);
        e.machine = m;
        e.loc = loc;
        out[out.size] = e;
    }
    for (i = 0; i < ids.size; i++)
        if (!isdefined(entry(out, ids[i]))) return unreadable("missing machine " + ids[i]);
    return out;
}

// The location key of the solo revive, or undefined: the saved key relocate()
// put it back on during this load (the draw no longer says where it stands),
// else the one the stock drew for it (NP:47-60).
solo_revive_loc()
{
    rt = scripts\zm\_savequit_integration::install();
    if (isdefined(rt.nk_revive_loc)) return rt.nk_revive_loc;
    structs = level.random_revive_structs;
    if (!isdefined(structs) || !structs.size || !isdefined(structs[0])) return undefined;
    first = structs[0];
    if (!isdefined(first.script_noteworthy) || first.script_noteworthy != "specialty_quickrevive") return undefined;
    return first.script_int;
}

entry(entries, perk)
{
    for (i = 0; i < entries.size; i++)
        if (entries[i].perk == perk) return entries[i];
    return undefined;
}

holder(entries, loc)
{
    for (i = 0; i < entries.size; i++)
        if (entries[i].loc == loc) return entries[i];
    return undefined;
}

unreadable(detail)
{
    level.sq_error = "nuketown: machines-unreadable (" + detail + ")";
    return undefined;
}

// Named refusal for a stock delivery in flight. Never waits: the caller runs it
// BEFORE any snapshot read, so a delivery cannot land between the player/round
// snapshot and the machine read (no mixed save). The save is postponed to a
// later boundary instead of writing a transitional state.
postpone_if_in_flight()
{
    if (!in_flight()) return 0;
    scripts\zm\_savequit_nuketown_schedule::event("postpone", "delivery in flight");
    level.sq_error = "nuketown: perk-delivery-in-flight (save postponed)";
    return 1;
}

// The live nuketown.world payload. Never yields: a delivery in flight is
// refused immediately (see postpone_if_in_flight).
capture_world()
{
    if (postpone_if_in_flight()) return undefined;
    entries = live();
    if (!isdefined(entries)) return undefined;
    rows = [];
    for (i = 0; i < entries.size; i++)
        rows[rows.size] = scripts\zm\_savequit_nuketown_format::row(entries[i].perk, entries[i].landed, entries[i].loc);
    return scripts\zm\_savequit_nuketown_format::build(rows);
}

// --- parking -----------------------------------------------------------------

// Raise the stock lock. 1 when parked (now or already), 0 otherwise with the
// reason in rt.nk_park. Never waits.
park()
{
    rt = scripts\zm\_savequit_integration::install();
    if (isdefined(rt.nk_parked) && rt.nk_parked) return 1;
    if (!flag_declared())
    {
        rt.nk_park = "unparkable: flag undeclared";
        return 0;
    }
    if (flag_up())
    {
        rt.nk_park = "in-flight";
        return 0;
    }
    common_scripts\utility::flag_set(flag_name());
    rt.nk_parked = 1;
    rt.nk_park = "parked";
    rt.nk_park_time = gettime();
    // A use trigger already on means the stock delivery ran first. Not
    // `landed`: an exhausted revive reads arrived with its trigger off.
    entries = live();
    rt.nk_park_late = 0;
    if (isdefined(entries))
        for (i = 0; i < entries.size; i++)
            if (!entries[i].off) rt.nk_park_late = 1;
    scripts\zm\_savequit_nuketown_schedule::event("park", "late=" + rt.nk_park_late);
    return 1;
}

// Give the lock back to the stock queue (NEW GAME, refused or failed resume).
// The parked thread then resumes exactly as stock, only later (CU:760-772).
// quiet: no journal line, for a session refused at the gate (SPEC §1.0).
release(quiet)
{
    rt = scripts\zm\_savequit_integration::install();
    if (!(isdefined(rt.nk_parked) && rt.nk_parked)) return 0;
    if (isdefined(rt.nk_owned) && rt.nk_owned) return 0;
    rt.nk_parked = 0;
    rt.nk_park = "released";
    if (flag_up())
    {
        common_scripts\utility::flag_clear(flag_name());
    }
    if (!(isdefined(quiet) && quiet)) scripts\zm\_savequit_nuketown_schedule::event("release", "");
    return 1;
}

// Init-time decision: park only for a committed save of THIS launch identity
// that carries a valid nuketown.world payload. A legacy player-only save keeps
// the stock delivery (it would otherwise never deliver anything). Never fails
// the level; level.sq_error is left as found.
park_for_saved()
{
    rt = scripts\zm\_savequit_integration::install();
    if (isdefined(rt.nk_park_decision)) return rt.nk_park_decision;
    error = level.sq_error;
    status = park_decision();
    level.sq_error = error;
    rt.nk_park_decision = status;
    scripts\zm\_savequit_diag::note("nuketown: park " + status);
    return status;
}

park_decision()
{
    key = scripts\zm\_savequit_integration::slot_key();
    if (!key.size) return "no-identity";
    saved = scripts\zm\_savequit_store::read_restore(key);
    if (!isdefined(saved)) return "no-save";
    power = scripts\zm\_savequit_json::at(saved, "power");
    if (!scripts\zm\_savequit_nuketown_format::is_world(power)) return "no-world-payload";
    if (!isdefined(scripts\zm\_savequit_nuketown_format::parse(power))) return "refused: " + level.sq_error;
    if (!park()) return rt_park();
    return "parked";
}

rt_park()
{
    rt = scripts\zm\_savequit_integration::install();
    return rt.nk_park;
}

// --- level B: location bundles ------------------------------------------------

// The lift has finished: the machine stands exactly top_height above its
// original_pos. Assigning origin before that would race the stock moveto.
settled(e)
{
    m = e.machine;
    if (!isdefined(m.original_pos) || !isdefined(m.original_angles)) return 0;
    p = m.original_pos;
    return distancesquared(m.origin, point(p[0], p[1], p[2] + top_height())) <= 1;
}

// On the ground: landed, or landed then flown 40 units by revive_solo_fx
// (ZP:1170). A machine mid-lift or in the sky is not.
grounded(e)
{
    m = e.machine;
    if (!isdefined(m.original_pos)) return 0;
    return m.origin[2] <= m.original_pos[2] + 100;
}

// Still in (or on its way to) the sky with its use trigger off: the stock lift
// must finish before anything assigns its origin.
lifting(e)
{
    if (e.replaced) return 0;
    return e.off && !(e.disabled && grounded(e)) && !settled(e);
}

// A machine whose location may still be exchanged: in the sky, trigger off,
// its location's blocker and collision still in place.
pristine(e)
{
    if (e.landed || !settled(e)) return 0;
    t = e.trigger;
    if (!isdefined(t.realorigin) || !isdefined(t.clip) || !isdefined(t.blocker_model)) return 0;
    // A Pack-a-Punch flag model would stay behind (ZP:3039-3046). None exists
    // on Nuketown's override structs, but a machine carrying one never moves.
    if (e.perk == "specialty_weapupgrade" && isdefined(e.machine.target)) return 0;
    return 1;
}

// Which stock draw pool a location key belongs to on this load: the solo
// revive structs or the others (NP:47-96). undefined when not established.
pool_of(loc)
{
    if (in_structs(level.random_revive_structs, loc)) return "revive";
    if (in_structs(level.random_perk_structs, loc)) return "perk";
    return undefined;
}

in_structs(structs, loc)
{
    return isdefined(pool_struct(structs, loc));
}

// The live struct of a location key in a stock pool array, or undefined.
pool_struct(structs, loc)
{
    if (!isdefined(structs)) return undefined;
    for (i = 0; i < structs.size; i++)
        if (isdefined(structs[i]) && isdefined(structs[i].script_int) && structs[i].script_int == loc) return structs[i];
    return undefined;
}

// The stock pool array named by pool_of().
pool_structs(pool)
{
    if (pool == "revive") return level.random_revive_structs;
    return level.random_perk_structs;
}

// Everything that belongs to the LOCATION, not to the machine identity.
bundle(e)
{
    m = e.machine;
    t = e.trigger;
    b = spawnstruct();
    b.pos = m.original_pos;
    b.angles = m.original_angles;
    b.loc = m.script_int;
    b.real = t.realorigin;
    b.clip_origin = t.clip.origin;
    b.clip_angles = t.clip.angles;
    if (isdefined(t.bump)) b.bump = t.bump.origin;
    b.blocker = t.blocker_model;
    return b;
}

// The same bundle for a key no machine was spawned on during this load, read
// from its live pool struct with the stock spawn geometry of
// spawn_vending_machines: machine and collision on the struct origin and
// angles (ZP:2891-2892, 2908-2909), use trigger 30 units up (ZP:2887), bump
// trigger on the origin (ZP:2899), blocker the entity the struct targets
// (NP:58, 85; only the drawn structs get it as blocker_model). undefined when
// the struct lacks one of them.
struct_bundle(s)
{
    if (!isdefined(s.origin) || !isdefined(s.angles) || !isdefined(s.script_int) || !isdefined(s.target)) return undefined;
    blocker = getent(s.target, "targetname");
    if (!isdefined(blocker)) return undefined;
    b = spawnstruct();
    b.pos = s.origin;
    b.angles = s.angles;
    b.loc = s.script_int;
    b.real = point(s.origin[0], s.origin[1], s.origin[2] + 30);
    b.clip_origin = s.origin;
    b.clip_angles = s.angles;
    b.bump = s.origin;
    b.blocker = blocker;
    return b;
}

write_bundle(e, b)
{
    m = e.machine;
    t = e.trigger;
    m.original_pos = b.pos;
    m.original_angles = b.angles;
    m.script_int = b.loc;
    m.origin = point(b.pos[0], b.pos[1], b.pos[2] + top_height());
    m.angles = b.angles;
    // The trigger is off: trigger_on restores realorigin (CU:1011-1017), so the
    // location lives there; origin keeps the stock -10000 hiding offset.
    t.realorigin = b.real;
    t.origin = point(b.real[0], b.real[1], b.real[2] - 10000);
    t.clip.origin = b.clip_origin;
    t.clip.angles = b.clip_angles;
    if (isdefined(t.bump) && isdefined(b.bump)) t.bump.origin = b.bump;
    t.blocker_model = b.blocker;
    e.loc = b.loc;
}

// Exchange the locations of two pristine machines of one pool. The turn_*_on
// threads and the PaP rollers hold entity references (ZP:1214-1215, 488-491),
// so moving the entities keeps them valid.
swap(a, b)
{
    first = bundle(a);
    second = bundle(b);
    a.trigger.clip connectpaths();
    b.trigger.clip connectpaths();
    write_bundle(a, second);
    write_bundle(b, first);
    a.trigger.clip disconnectpaths();
    b.trigger.clip disconnectpaths();
    scripts\zm\_savequit_nuketown_schedule::event("swap", a.perk + "=" + a.loc + " " + b.perk + "=" + b.loc);
}

// Move a pristine machine onto a free key of its pool (the saved key, not
// drawn on this load). The same entities move, as in swap(); the drawn key's
// blocker stays shown, the stock state of a key without a machine.
relocate(e, b)
{
    from = e.loc;
    e.trigger.clip connectpaths();
    write_bundle(e, b);
    e.trigger.clip disconnectpaths();
    // live() reads an exhausted, replaced revive's key from the draw: keep
    // the relocated one for it (solo_revive_loc).
    if (e.perk == "specialty_quickrevive")
    {
        rt = scripts\zm\_savequit_integration::install();
        rt.nk_revive_loc = e.loc;
    }
    scripts\zm\_savequit_nuketown_schedule::event("relocate", e.perk + " from=" + from + " loc=" + e.loc);
    if (e.perk == "specialty_quickrevive") restart_solo_fx(e);
}

// In solo, turn_revive_on starts revive_solo_fx with the clip and the blocker
// of the DRAWN key as arguments (ZP:1104-1105, 1111-1112); at exhaustion that
// thread shows the blocker it was given (ZP:1204-1205) and never reads
// trigger.blocker_model again. It is already waiting when resume() relocates
// the machine (it starts after flag start_zombie_round_logic, ZP:1042, and the
// hold that runs resume() comes later in round_think), so write_bundle alone
// leaves it holding the drawn key's blocker: once the machine flies away the
// saved key would keep neither machine nor crate pile. Start it again with the
// relocated clip and blocker; the new call notifies revive_solo_fx, which ends
// the old thread (level endon, ZP:1155-1156). Same condition as ZP:1111.
restart_solo_fx(e)
{
    m = e.machine;
    if (!maps\mp\zombies\_zm_perks::use_solo_revive()) return;
    if (isdefined(m.ishidden) && m.ishidden) return;
    e.machine thread maps\mp\zombies\_zm_perks::revive_solo_fx(e.trigger.clip, e.trigger.blocker_model);
    scripts\zm\_savequit_nuketown_schedule::event("solo-fx", e.perk + " loc=" + e.loc);
}

// Put every saved location back when this draw allows it: exchanged with the
// machine that holds it, or moved onto it when no machine does. Returns the
// rows (perk) that could not get their saved location, with the reason in
// out.reasons (parallel array). Saved locations are distinct (parser), so each
// move settles one machine for good.
place(entries, world)
{
    out = spawnstruct();
    out.perks = [];
    out.reasons = [];
    for (i = 0; i < world.rows.size; i++)
    {
        r = world.rows[i];
        e = entry(entries, r.perk);
        if (e.loc == r.loc) continue;
        reason = "";
        h = holder(entries, r.loc);
        from = pool_of(e.loc);
        to = pool_of(r.loc);
        b = undefined;
        if (!isdefined(from) || !isdefined(to)) reason = "pools unreadable";
        else if (from != to) reason = "cross-pool " + r.loc;
        else if (isdefined(h))
        {
            if (!pristine(e) || !pristine(h)) reason = "not exchangeable";
        }
        else if (!pristine(e)) reason = "location " + r.loc + " not drawn, machine not movable";
        else
        {
            b = struct_bundle(pool_struct(pool_structs(to), r.loc));
            if (!isdefined(b)) reason = "location " + r.loc + " not drawn, struct unreadable";
        }
        if (reason.size)
        {
            out.perks[out.perks.size] = r.perk;
            out.reasons[out.reasons.size] = reason;
            continue;
        }
        if (isdefined(h)) swap(e, h);
        else relocate(e, b);
    }
    return out;
}

// --- recall ------------------------------------------------------------------

// The landed end state of bring_perk (NP:182-247), without the transit, the
// sounds, the vibration, the exploders or the landing damage. Idempotent: a
// machine whose trigger is already on is left untouched. Returns 1 when the
// machine is on the ground afterwards.
recall(e)
{
    t = e.trigger;
    m = e.machine;
    if (!(isdefined(t.trigger_off) && t.trigger_off)) return 1;
    if (e.disabled) return recall_disabled(e);
    if (!settled(e)) return 0;
    is_revive = issubstr(m.targetname, "revive");
    if (is_revive)
    {
        if (isdefined(t.blocker_model)) t.blocker_model hide();
    }
    else if (isdefined(t.blocker_model)) t.blocker_model delete();
    land(e);
    t common_scripts\utility::trigger_on();
    if (isdefined(m.turn_on_notify))
    {
        m notify(m.turn_on_notify);
        level notify(m.turn_on_notify);
    }
    m maps\mp\zombies\_zm_perks::perk_fx(undefined, 1);
    if (is_revive)
    {
        level.revive_machine_spawned = 1;
        m thread maps\mp\zombies\_zm_perks::perk_fx("revive_light");
    }
    else if (issubstr(m.targetname, "doubletap")) m thread maps\mp\zombies\_zm_perks::perk_fx("doubletap_light");
    else if (issubstr(m.targetname, "sleight")) m thread maps\mp\zombies\_zm_perks::perk_fx("sleight_light");
    e.landed = 1;
    scripts\zm\_savequit_nuketown_schedule::event("recall", e.perk + " loc=" + e.loc + " at=" + m.origin);
    return 1;
}

// The landing pose of bring_perk (NP:183-221): offset along the machine's
// facing, final origin and angles, and the revive's final position fields.
land(e)
{
    m = e.machine;
    k = offset_length(m.targetname);
    // NP:185-209: offset = -anglestoforward(original_angles - (0,90,0)) * k.
    // anglestoforward is not in the inventoried guest tables; its x/y for
    // angles (p, y, r) are cos(p)cos(y), cos(p)sin(y).
    pitch = m.original_angles[0];
    yaw = m.original_angles[1] - 90;
    dx = 0 - k * cos(pitch) * cos(yaw);
    dy = 0 - k * cos(pitch) * sin(yaw);
    p = m.original_pos;
    m.original_pos = point(p[0] + dx, p[1] + dy, p[2]);
    m.origin = m.original_pos;
    m.angles = m.original_angles;
    if (issubstr(m.targetname, "revive"))
    {
        level.quick_revive_final_pos = m.original_pos;
        level.quick_revive_final_angles = m.original_angles;
    }
}

// The exhausted solo revive: it had arrived, then the quota disabled it. Put it
// back on its landing pose (level.quick_revive_final_pos is what the stock
// reads afterwards, ZP:1064-1065, 3399-3400) in its stock DISABLED end state: use
// trigger left off (ZP:1942-1944), clip off with paths open and blocker shown
// (ZP:1198-1205), machine hidden (turn_perk_off on revive_hide, ZP:1124-1136, 1505-1506;
// ishidden as disable_quickrevive sets it, ZP:3370-3371). It is never turned on,
// never notified, never lit and never flown again by this module. Idempotent:
// a machine already on the ground (the stock landed and disabled it in this
// session) is left as the stock left it.
recall_disabled(e)
{
    t = e.trigger;
    m = e.machine;
    if (e.replaced || grounded(e)) return 1;
    if (!settled(e)) return 0;
    land(e);
    level.revive_machine_spawned = 1;
    m hide();
    m.ishidden = 1;
    if (isdefined(t.clip))
    {
        t.clip common_scripts\utility::trigger_off();
        t.clip connectpaths();
    }
    if (isdefined(t.blocker_model)) t.blocker_model show();
    scripts\zm\_savequit_nuketown_schedule::event("recall-disabled", e.perk + " loc=" + e.loc + " at=" + m.origin);
    return 1;
}

// NP:185-209, quirk included: vending_jugg does not contain "jugger", so the
// juggernaut keeps a zero offset, like the Pack-a-Punch.
offset_length(name)
{
    if (issubstr(name, "doubletap")) return 20;
    if (issubstr(name, "sleight")) return 5;
    if (issubstr(name, "revive")) return 10;
    if (issubstr(name, "jugger")) return 10;
    return 0;
}

point(x, y, z)
{
    return (x, y, z);
}

// Bounded wait for the stock lift (5 s moveto from map main, NP:339-356).
wait_settled()
{
    for (attempt = 0; attempt < 140; attempt++)
    {
        entries = live();
        if (!isdefined(entries)) return undefined;
        ready = 1;
        for (i = 0; i < entries.size; i++)
            if (lifting(entries[i])) ready = 0;
        if (ready) return entries;
        wait 0.05;
    }
    return live();
}

// --- resume ------------------------------------------------------------------

// Replays a parsed nuketown.world after the player. Every outcome is a named
// report entry: "machines" restored, or `nuketown-machines` kept for what did
// not come back, `nuketown-machine-location` for a machine back at this load's
// draw instead of its saved location (level A), `nuketown-machines-late` when
// the stock delivery ran before the lock was raised. Returns 1; a failure
// to read the machines returns 0 with level.sq_error.
resume(world, report)
{
    rt = scripts\zm\_savequit_integration::install();
    if (!park())
    {
        // A delivery in flight lands within seconds: let it finish, then park.
        for (attempt = 0; attempt < 400 && in_flight(); attempt++)
        {
            wait 0.05;
        }
        if (!park())
        {
            scripts\zm\_savequit_nuketown_schedule::event("resume", "not parked: " + rt.nk_park);
            add(report, "nuketown-machines");
            return 1;
        }
    }
    entries = wait_settled();
    if (!isdefined(entries)) return 0;
    rt.restore_irreversible = 1;
    // From here on the adapter owns the schedule: the stock queue stays parked.
    rt.nk_owned = 1;
    misplaced = place(entries, world);
    missing = 0;
    for (i = 0; i < world.rows.size; i++)
    {
        r = world.rows[i];
        e = entry(entries, r.perk);
        // An exhausted revive is recalled disabled whatever its saved arrival:
        // the restored counters prove it arrived, and it is never due again.
        if (!r.landed && !e.disabled) continue;
        if (!recall(e)) missing++;
    }
    late = isdefined(rt.nk_park_late) && rt.nk_park_late;
    location = 0;
    for (i = 0; i < world.rows.size; i++)
    {
        r = world.rows[i];
        e = entry(entries, r.perk);
        // A machine still due keeps a location too: stock draws it at init,
        // so a pending arrival away from its saved key is not restored either.
        if (e.loc != r.loc) location++;
        if (!r.landed && e.landed && !e.disabled) late = 1;
    }
    for (i = 0; i < misplaced.perks.size; i++)
        scripts\zm\_savequit_diag::note("nuketown: location " + misplaced.perks[i] + " " + misplaced.reasons[i]);
    if (missing) add(report, "nuketown-machines");
    if (location) add(report, "nuketown-machine-location");
    if (late) add(report, "nuketown-machines-late");
    if (!missing) report.restored[report.restored.size] = "machines";
    scripts\zm\_savequit_nuketown_schedule::start(entries);
    scripts\zm\_savequit_nuketown_schedule::event("resume", "missing=" + missing + " location=" + location + " late=" + late);
    return 1;
}

add(report, key)
{
    if (!scripts\zm\_savequit_ids::string_in(report.unsupported, key))
        report.unsupported[report.unsupported.size] = key;
}
