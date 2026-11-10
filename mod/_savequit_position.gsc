// Generic position replay: read-only collision probe, then a verified teleport.
//
// Design authority: research/position-restore-design.md (card t_99bba55e),
// sections 2 (builtins), 4 (checks K1-K6), 5 (teleport, settle, rollback) and
// 6 (report names). This module is part of the already-loaded Save & Quit mod:
// no second mod, no .iwd, no separate load step.
//
// Facts this module is built on (design §1-§2, guest 2.3 and PC bodies read):
// - `setorigin` never traces and never clamps; it writes the vector plus 1.0 on
//   z. A readback therefore proves the write, never the safety. The probe
//   evaluates the hull at Q = P + (0, 0, lift()).
// - `playerphysicstrace(a, b)` sweeps the standing hull (-15,-15,0)/(15,15,70)
//   with the movement mask and returns only the end position. No builtin
//   exposes start-solid/all-solid, hence the two opposite sweeps of K4.
// - `positionwouldtelefrag(v)` tests bodies only, never world geometry.
//
// Only builtins of the design's verified surface are called here:
// playerphysicstrace, groundtrace, positionwouldtelefrag, spawn, istouching,
// delete, getentarray, setorigin, setplayerangles, setvelocity, isonground,
// arecontrolsfrozen, freezecontrols, distance(squared). A true point-contents
// query, a start-solid flag, navmesh reachability or a simulated Pmove need an
// engine call that no target registers: out of scope, never approximated.
//
// The probe is read-only: the only entity it creates is a temporary
// script_origin for the zone test, deleted on every path. Nothing moves before
// every check passed, and only in live mode.
//
// Not done here, on purpose: capture still records `zone` as "" because the
// schema source text of that row is part of the v7 fingerprint
// (_savequit_codec::fingerprint); rewording it would orphan existing saves.
// K2 therefore treats "" as "no recorded zone" and requires an enabled volume.

// Design constants (§4). Only the hull is an engine constant.
sweep() { return 8; }          // U: length of the K4 pair sweep
endpoint_eps() { return 0.25; } // EPS: endpoint tolerance of a free sweep
step_height() { return 18; }    // STEP: max drop from Q to the ground
ground_scan() { return 64; }    // GROUND_SCAN
zone_settle() { return 20; }    // ZONE_SETTLE polls of 0.05 s
settle_frames() { return 3; }   // SETTLE frames after the teleport
settle_tol() { return 4; }      // SETTLE_TOL units
lift() { return 1; }            // setorigin adds exactly 1.0 to z
hull_half() { return 15; }      // playerMins/playerMaxs x and y
hull_height() { return 70; }    // playerMaxs z
zone_probe_height() { return 40; } // stock check_point_in_enabled_zone offset

// Names that say "position not replayed" in the restore report (§6.2).
not_run() { return "position-world-unproven"; }
refused_prefix() { return "position-unproven:"; }
dryrun_pass() { return "position-dryrun:pass"; }

// Rollout dvar (§0.6): 0 off, 1 dry-run (probe and log, never move), 2 live.
// Empty or unknown values read as 1: they observe, they never move.
mode()
{
    value = getdvar("sq_pos_probe");
    if (!isdefined(value)) return 1;
    if (value == "0") return 0;
    if (value == "2") return 2;
    return 1;
}

// Entry point, called by the generic adapter inside the gate, after the world
// replay and its readback. Returns 0 only when the rollback itself cannot be
// verified (terminal, gate held); every refusal returns 1 with a named entry.
replay(plan, player)
{
    m = mode();
    line = "mode=" + m + " P=" + plan.origin + " A=" + plan.angles;
    if (!m)
        return finish(plan, undefined, line + " probe=off");
    prereq = world_prerequisite(plan);
    if (isdefined(prereq))
        return finish(plan, undefined, line + " probe=skipped prereq=" + prereq);

    probe = check(plan, player);
    line = line + " S=" + probe.live_origin + probe.log;
    if (isdefined(probe.reason))
        return finish(plan, refused_prefix() + probe.reason, line + " verdict=" + probe.reason);
    if (m == 1)
        return finish(plan, dryrun_pass(), line + " verdict=dryrun-pass");
    return teleport(plan, player, line);
}

// A refusal or a not-run verdict is final: the player keeps the engine spawn.
finish(plan, verdict, line)
{
    if (isdefined(verdict))
    {
        plan.report.unsupported = without(plan.report.unsupported, not_run());
        add_unsupported(plan, verdict);
    }
    publish(line);
    if (isdefined(verdict)) scripts\zm\_savequit_diag::note("position: " + verdict);
    else scripts\zm\_savequit_diag::note("position: " + not_run());
    return 1;
}

// The probe is meaningful only on the replayed world: a door or debris the
// restore did not replay leaves the zone layout unknown (§5, "a prerequisite
// world step was skipped").
world_prerequisite(plan)
{
    if (plan.report.skipped.size) return "skipped:" + plan.report.skipped[0];
    for (i = 0; i < plan.report.unsupported.size; i++)
        if (issubstr(plan.report.unsupported[i], "debris-protocol-unsupported:"))
            return "debris-protocol";
    return undefined;
}

// K1-K6 in order; the first failure decides. Read-only.
check(plan, player)
{
    probe = spawnstruct();
    probe.live_origin = player.origin;
    probe.log = "";
    q = raise(plan.origin, lift());

    // K1: the live player's box must not cut the probe column, because the
    // hull trace excludes no entity (pass entity 0x3ff on both builds).
    if (self_overlap(probe.live_origin, q))
        return refuse(probe, "self-overlap");

    // K2: the point must be in an enabled playable zone, as the stock
    // out-of-playable-area monitor judges it.
    zone = zone_probe(q, saved_zone(plan));
    probe.log = probe.log + " zone_touched=" + zone.touched + " zone_enabled=" + zone.enabled + " polls=" + zone.polls;
    if (isdefined(zone.reason))
        return refuse(probe, zone.reason);

    // K3: nobody stands there.
    occupied = positionwouldtelefrag(q);
    probe.log = probe.log + " telefrag=" + occupied;
    if (occupied) return refuse(probe, "occupied");

    // K4: hull free, proven by two opposite sweeps (§4).
    above = raise(q, sweep());
    d = playerphysicstrace(above, q);
    u = playerphysicstrace(q, above);
    probe.log = probe.log + " d=" + d + " u=" + u;
    if (!isdefined(d) || !isdefined(u)
        || distance(d, q) > endpoint_eps() || distance(u, above) > endpoint_eps())
        return refuse(probe, "hull");

    // K5: ground within one step, hull trace with the movement mask.
    g = playerphysicstrace(q, raise(q, 0 - ground_scan()));
    probe.log = probe.log + " g=" + g;
    if (!isdefined(g) || q[2] - g[2] > step_height() + 1)
        return refuse(probe, "ground");

    // K6: the ground is static world, not a brush-model entity.
    r = groundtrace(raise(q, 4), raise(q, 0 - ground_scan()), 0, player);
    on_entity = isdefined(r) && isdefined(r["entity"]) && isdefined(r["position"])
        && r["position"][2] >= g[2] - 4;
    probe.log = probe.log + " ground_entity=" + on_entity;
    if (on_entity) return refuse(probe, "ground-entity");
    return probe;
}

refuse(probe, reason)
{
    probe.reason = reason;
    return probe;
}

// Boxes overlap when |dx| < 30, |dy| < 30 and the vertical ranges intersect:
// player [S.z, S.z + 70], probe column [Q.z - GROUND_SCAN, Q.z + U + 70].
self_overlap(s, q)
{
    reach = 2 * hull_half();
    if (absolute(s[0] - q[0]) >= reach || absolute(s[1] - q[1]) >= reach) return 0;
    low = q[2] - ground_scan();
    high = q[2] + sweep() + hull_height();
    return s[2] < high && s[2] + hull_height() > low;
}

// The temporary origin is the only entity the probe creates; it is deleted on
// every path before the verdict is returned.
zone_probe(q, saved)
{
    ent = spawn("script_origin", raise(q, zone_probe_height()));
    if (!isdefined(ent))
    {
        v = spawnstruct();
        v.reason = "zone-none"; v.touched = ""; v.enabled = ""; v.polls = 0;
        return v;
    }
    polls = 0;
    v = zone_verdict(ent, saved);
    // Zones enabled by the door replay may lag a few frames; only that case
    // is polled, never a missing or mismatching zone.
    while (isdefined(v.reason) && v.retry && polls < zone_settle())
    {
        wait 0.05;
        polls++;
        v = zone_verdict(ent, saved);
    }
    ent delete();
    v.polls = polls;
    return v;
}

// Stock monitor predicate (_zm.gsc:1442-1531): killed when
// !life && (kill || !enabled playable). Stricter here: an enabled
// player_volume is required even inside a life brush.
zone_verdict(ent, saved)
{
    v = spawnstruct();
    v.touched = "";
    v.enabled = "";
    v.retry = 0;
    touched = 0;
    enabled = 0;
    saved_touched = 0;
    saved_enabled = 0;
    volumes = getentarray("player_volume", "script_noteworthy");
    if (isdefined(volumes))
    {
        for (i = 0; i < volumes.size; i++)
        {
            if (!(ent istouching(volumes[i]))) continue;
            name = volumes[i].targetname;
            if (!isdefined(name)) name = "";
            touched++;
            v.touched = v.touched + name + "/";
            on = zone_enabled(name);
            if (on)
            {
                enabled++;
                v.enabled = v.enabled + name + "/";
            }
            if (saved.size && name == saved)
            {
                saved_touched = 1;
                if (on) saved_enabled = 1;
            }
        }
    }
    if (touches(ent, "kill_brush") && !touches(ent, "life_brush")) v.reason = "kill-brush";
    else if (!touched) v.reason = "zone-none";
    else if (saved.size && !saved_touched) v.reason = "zone-mismatch";
    else if ((saved.size && !saved_enabled) || !enabled)
    {
        v.reason = "zone-disabled";
        v.retry = 1;
    }
    return v;
}

// Stock zone_is_enabled (_zm_zonemgr.gsc:23-29), without the stock include.
zone_enabled(name)
{
    if (!isdefined(level.zones) || !name.size || !isdefined(level.zones[name])) return 0;
    zone = level.zones[name];
    return isdefined(zone.is_enabled) && zone.is_enabled;
}

touches(ent, kind)
{
    brushes = getentarray(kind, "script_noteworthy");
    if (!isdefined(brushes)) return 0;
    for (i = 0; i < brushes.size; i++)
        if (ent istouching(brushes[i])) return 1;
    return 0;
}

saved_zone(plan)
{
    if (!isdefined(plan.position_zone)) return "";
    return plan.position_zone;
}

// Live mode only, after K1-K6 passed (§5). Controls are frozen for the move
// and the settle, then put back as they were on every path.
teleport(plan, player, line)
{
    frozen = player arecontrolsfrozen();
    player freezecontrols(1);
    spawn_origin = player.origin;
    spawn_angles = player.angles;
    player setorigin(plan.origin);
    player setplayerangles(plan.angles);
    player setvelocity(point(0, 0, 0));

    failure = undefined;
    // Write check: passes by construction (setorigin cannot refuse), kept so
    // an engine that diverges is caught before the settle.
    if (!position_landed(player, plan.origin) || !angles_landed(player, plan.angles))
        failure = "readback";
    else
    {
        for (i = 0; i < settle_frames(); i++)
        {
            wait 0.05;
        }
        if (!(player isonground())) failure = "ground";
        else if (distancesquared(player.origin, plan.origin) > settle_tol() * settle_tol()) failure = "drift";
        else
        {
            // K2 judged a point (Q + 40); the stock monitor judges the player
            // entity (_zm.gsc:1493 in_kill_brush). A kill brush the 30-unit
            // hull touches but the point does not passes K2, so the same
            // verdict runs again on the settled player and rolls back to the
            // spawn (position-unproven:settle, fail=zone:<reason>).
            zone = zone_verdict(player, saved_zone(plan));
            if (isdefined(zone.reason)) failure = "zone:" + zone.reason;
        }
    }
    line = line + " landed=" + player.origin + " facing=" + player.angles;
    if (!isdefined(failure))
    {
        player freezecontrols(frozen);
        plan.report.unsupported = without(plan.report.unsupported, not_run());
        add_restored(plan, "position");
        publish(line + " verdict=restored");
        scripts\zm\_savequit_diag::note("position: restored");
        return 1;
    }

    // Back to the pre-teleport spawn transform before the gate opens.
    player setorigin(spawn_origin);
    player setplayerangles(spawn_angles);
    player setvelocity(point(0, 0, 0));
    back = position_landed(player, spawn_origin);
    player freezecontrols(frozen);
    line = line + " fail=" + failure + " rollback=" + player.origin;
    if (!back)
    {
        publish(line + " verdict=rollback-failed");
        return scripts\zm\_savequit_diag::fail("position: rollback readback failed");
    }
    return finish(plan, refused_prefix() + "settle", line + " verdict=settle");
}

// Same allowance as restore_position()/verify_player(): 2 units, which covers
// the 1.0 lift of setorigin.
position_landed(player, expected)
{
    return isdefined(player.origin) && distancesquared(player.origin, expected) <= 4;
}

angles_landed(player, expected)
{
    return isdefined(player.angles) && distancesquared(player.angles, expected) <= 0.01;
}

// One line per resume, read by the experiments of design §9. The dvar is
// archived (installer-declared), so the line never carries a quote or a `;`
// that a config reader could split on.
publish(line)
{
    setdvar("sq_diag_position", line);
}

// Report arrays live on the plan struct: a plain array argument is a copy on
// the T6Requiem VM, so the helpers write through plan.report.
add_unsupported(plan, key)
{
    if (!scripts\zm\_savequit_ids::string_in(plan.report.unsupported, key))
        plan.report.unsupported[plan.report.unsupported.size] = key;
}

add_restored(plan, key)
{
    if (!scripts\zm\_savequit_ids::string_in(plan.report.restored, key))
        plan.report.restored[plan.report.restored.size] = key;
}

without(list, key)
{
    out = [];
    for (i = 0; i < list.size; i++)
        if (list[i] != key) out[out.size] = list[i];
    return out;
}

raise(v, dz)
{
    return (v[0], v[1], v[2] + dz);
}

point(x, y, z)
{
    return (x, y, z);
}

absolute(x)
{
    if (x < 0) return 0 - x;
    return x;
}
