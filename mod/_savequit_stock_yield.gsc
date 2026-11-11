// The mod's protection windows yield to the stock invulnerable sequences.
//
// Design and evidence: research/gate-release-stock-yield.md (task t_96e2f263),
// §2 per map, §3.3 the sliding bound; elo's decisions of 2026-11-11: slide yes,
// cap +15 s, Die Rise guarded now, the Mob residual stays overridden.
//
// A window (S1 the gate, S3 the save) that reaches its bound while a stock
// sequence of this map holds the player does not close: its end moves by one
// step, re-checked on every entry tick, never past the original bound plus the
// cap. The enforcer, the claim and the release keep reading the same
// _savequit_status::windows_open(now), so the slide is enforced and claimed
// exactly like the window itself. The release that follows the slide is the
// existing one (_savequit_main::sq_gate_release_tick).
//
// Each predicate is the tight bracket the report measured on the PC decompile
// (same bytecode on the phone, report §1); every field read guards isdefined.
// A map without a proven bracket has no clause: no generic guard, no guessed
// field. In particular:
//   - zm_moon: none, on purpose. Its stock protection begins and ends in the
//     same frame (zm_moon_teleporter.gsc:76-88), a bound cannot fall inside it.
//   - zm_prison: the afterlife fake-death sub-phase (_zm_afterlife.gsc:1387 to
//     :548) and the electric chair (zm_alcatraz_sq.gsc:1834 to :1941) have no
//     field of their own; they stay overridden at the bound (notes/BACKLOG.md).
// Pure: no engine call, executed unchanged offline (tools/lib/gsc_offline.js).

// Hard cap past the window's original bound (elo, 2026-11-11: +15 s).
cap_ms() { return 15000; }
// One slide step: two entry ticks, so the enforcer of the next tick still sees
// the window even when that tick lands late.
step_ms() { return 100; }
// Buried: the stock disable lands 2 s after restore_done is set
// (_zm_weap_time_bomb.gsc:1333-1342), plus one tick.
buried_tail_ms() { return 2100; }
// Shangri-La: the crash disable lands 1.33 s after is_on_minecart drops
// (zm_temple_minecart.gsc:356, :741, :772).
minecart_tail_ms() { return 1500; }

// The map key, read once at the gate (_savequit_main::sq_map_start_hold).
map_key(mapname)
{
    if (!isdefined(mapname)) return "";
    return tolower(mapname);
}

// 1 while a stock sequence of `map` holds player `p` at time `now`.
// Called on every entry tick a window exists, so a tail counts from the last
// tick its bracket was seen.
busy(map, p, now)
{
    if (!isdefined(map) || !isdefined(p)) return 0;
    // Buried time bomb overlay (report §2.1): restore_active alone stays up for
    // the side-quest round (up to 60 s, stock protection off).
    if (map_is(map, "zm_buried") && buried_overlay(now)) return 1;
    // Mob afterlife revive, 2 s (report §2.2): not `afterlife`, which also
    // covers the stock-vulnerable ghost phase.
    if (map_is(map, "zm_prison") && isdefined(p.afterlife_revived)) return 1;
    // Mob plane ride; the final flight sets on_a_plane without a stock enable
    // and sends the player to afterlife in the same frame.
    if (map_is(map, "zm_prison") && is_one(p.on_a_plane) && !is_one(p.afterlife)) return 1;
    // Origins robot head eject (report §2.3), not in_giant_robot_head.
    if (map_is(map, "zm_tomb") && is_one(p.giant_robot_transition)) return 1;
    // Die Rise Who's Who (report §2.4). A stuck field is bounded by the cap.
    if (map_is(map, "zm_highrise") && isdefined(p.ignore_insta_kill)) return 1;
    // Shangri-La minecart ride and crash, then the Pack-a-Punch flush (§2.5).
    if (map_is(map, "zm_temple") && minecart(p, now)) return 1;
    if (map_is(map, "zm_temple") && is_one(p.flushed)) return 1;
    // Ascension lander ride and intro (report §2.6).
    if (map_is(map, "zm_cosmodrome") && is_one(p.lander)) return 1;
    return 0;
}

map_is(map, key)
{
    return map == key;
}

is_one(value)
{
    return isdefined(value) && value == 1;
}

// level.flag[name] as stock flag() stores it (common_scripts/utility.gsc), 0
// when the flag was never initialised on this map.
flag_on(name)
{
    if (!isdefined(level.flag) || !isdefined(level.flag[name])) return 0;
    return level.flag[name] == 1;
}

buried_overlay(now)
{
    if (flag_on("time_bomb_restore_active") && !flag_on("time_bomb_restore_done"))
    {
        level.sq_yield_buried_seen = now;
        return 1;
    }
    return in_tail(level.sq_yield_buried_seen, buried_tail_ms(), now);
}

minecart(p, now)
{
    if (is_one(p.is_on_minecart))
    {
        level.sq_yield_minecart_seen = now;
        return 1;
    }
    return in_tail(level.sq_yield_minecart_seen, minecart_tail_ms(), now);
}

// 1 for `tail` ms after `seen`, the last tick a bracket was up.
in_tail(seen, tail, now)
{
    return isdefined(seen) && now - seen < tail;
}

// A window with its field and a bounded end that `now` reached.
at_bound(flag, until, now)
{
    return isdefined(flag) && isdefined(until) && now >= until;
}

// The slid end of a window whose original bound is `from`: one step ahead,
// never past `from` + cap. Once `now` reaches the cap the end returned is not
// ahead of `now`, and the release runs.
slide(from, now)
{
    end = now + step_ms();
    cap = from + cap_ms();
    if (end > cap) end = cap;
    return end;
}

// One entry tick, called by _savequit_main::sq_gate_release_tick before the
// enforcer and before either release, so a window at its bound while `who` is
// held by a stock sequence is slid instead of disabled. The original bound is
// kept in sq_*_yield_from until the release clears it. Returns busy().
tick(map, who, now)
{
    held = busy(map, who, now);
    if (held && at_bound(level.sq_gate_protected, level.sq_gate_protected_until, now))
    {
        if (!isdefined(level.sq_gate_yield_from)) level.sq_gate_yield_from = level.sq_gate_protected_until;
        level.sq_gate_protected_until = slide(level.sq_gate_yield_from, now);
    }
    if (held && at_bound(level.sq_boundary_protected, level.sq_boundary_protected_until, now))
    {
        if (!isdefined(level.sq_boundary_yield_from)) level.sq_boundary_yield_from = level.sq_boundary_protected_until;
        level.sq_boundary_protected_until = slide(level.sq_boundary_yield_from, now);
    }
    return held;
}
