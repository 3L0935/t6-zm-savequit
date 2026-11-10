// Phase banner and invulnerability indicator: the decisions, with no engine
// call. The HUD adapter (_savequit_hud.gsc) reads the engine facts (clock,
// alive, last stand, panel) and passes them in; everything else is a field
// the mod itself owns. Executed unchanged offline (tools/lib/gsc_offline.js,
// op "status"). Design: research/hud-status-accuracy.md (task t_29322312).

// LOADING without a gate exit is cleared after this bound, never turned into
// LOADED: a line that cannot prove the restore ended must not claim it did.
loading_bound_ms() { return 60000; }
// The green LOADED confirmation, then the line goes (or becomes INVINCIBLE).
loaded_hold_ms() { return 2000; }

// One step of the phase line: "keep", "loaded" or "clear".
// LOADING ends when the round gate returned: `complete` is
// isdefined(level.sq_map_start_complete), set by
// _savequit_main::sq_map_start_hold right after map_start(), in the frame where
// stock gives the controls back (_zm.gsc:3400-3411). A button press (readable
// while frozen, and the confirming press itself) and a deadline counted from
// the choice both said nothing about the restore, so neither ends it.
// `kept` is 0 only for a resume the gate did not restore: LOADED would then
// claim a restore that did not happen, so the line goes without it.
// The LOADING deadline is the fail-open bound and clears silently.
phase_step(kind, until, complete, kept, now)
{
    if (!isdefined(kind)) return "keep";
    if (kind == "loading" && complete)
    {
        if (kept) return "loaded";
        return "clear";
    }
    if (isdefined(until) && now >= until) return "clear";
    return "keep";
}

// 1 unless the gate was asked to resume and restored nothing.
resume_kept(rt)
{
    if (!isdefined(rt) || !isdefined(rt.intent) || rt.intent != "resume") return 1;
    return isdefined(rt.restored) && rt.restored;
}

window_open(flag, until, now)
{
    if (!isdefined(flag)) return 0;
    if (!isdefined(until)) return 1;
    return now < until;
}

// How far the claim may go on this map: the display rule of
// research/invulnerability-paths.md §3 (audit t_f917cc28, 7a5369c).
//   "window"   every stock disableinvulnerability() of the map ends in a death,
//              a down or end_game (verdict MENTION VRAIE): the void latch sees
//              each of them, so the whole mod window may be claimed.
//   "enforced" a stock path removes the protection with the player standing
//              (verdict MENTION FAUSSE: Buried time bomb, Mob afterlife and
//              plane, Origins robot head, Moon pad, Shangri-La minecart and
//              flush, Ascension lander): only claimed while the gate enforcer
//              re-asserts it every tick (_savequit_main::sq_gate_release_tick).
//   "silent"   anything the audit could not settle (INCERTAIN: Die Rise, where
//              Who's Who disables without a last stand; Call of the Dead;
//              custom and unknown maps) and every gametype but zclassic and
//              zstandard (Grief, Turned): never claimed, enforcer or not.
// Silence is the default: a map absent from both lists says nothing.
// Both names arrive lower-cased (_savequit_main::sq_claim_rule_init).
claim_rule(mapname, gametype)
{
    if (!isdefined(gametype) || !isdefined(mapname)) return "silent";
    if (gametype != "zclassic" && gametype != "zstandard") return "silent";
    m = mapname;
    if (m == "zm_transit" || m == "zm_nuked" || m == "zm_pentagon" || m == "zm_prototype"
        || m == "zm_asylum" || m == "zm_sumpf" || m == "zm_factory" || m == "zm_theater")
        return "window";
    if (m == "zm_buried" || m == "zm_prison" || m == "zm_tomb" || m == "zm_moon"
        || m == "zm_temple" || m == "zm_cosmodrome")
        return "enforced";
    return "silent";
}

// Whether the line may say "(invincible)". The engine state is not readable on
// either build: no getter, no entity or client field, and isgodmode is a
// release stub sharing its handler with is_xenon (design §4), so nothing can
// observe it. The claim is therefore either made true or proved by the audit,
// and it may under-report but never over-report:
//   - the player is alive and not in last stand now;
//   - no tick inside the current window saw a death or a last stand
//     (level.sq_guard_void, latched by _savequit_main::sq_gate_release_tick);
//   - the map's rule is not "silent";
//   - the gate enforcer re-asserted the protection on the last entry tick
//     (level.sq_guard_enforced): true by construction, up to one 50 ms tick
//     after a stock disable, on any map the audit settled;
//   - or, on a "window" map only, a mod window is open (the gate's or the
//     boundary's, before its `until`): no stock path there removes the
//     protection without a down the void latch sees.
// The caller adds the panel and end_game conditions (it owns the screen).
guard_claim(now, alive, downed, rule)
{
    if (!alive || downed) return 0;
    if (isdefined(level.sq_guard_void)) return 0;
    if (!isdefined(rule) || (rule != "window" && rule != "enforced")) return 0;
    if (isdefined(level.sq_guard_enforced)) return 1;
    if (rule != "window") return 0;
    if (window_open(level.sq_gate_protected, level.sq_gate_protected_until, now)) return 1;
    return window_open(level.sq_boundary_protected, level.sq_boundary_protected_until, now);
}

// The one string the phase element shows. A closed set: the four phase texts,
// each with or without the second line, plus INVINCIBLE alone.
compose(text, claim)
{
    if (!isdefined(text)) text = "";
    if (!claim) return text;
    if (text == "") return "INVINCIBLE";
    return text + "\n(invincible)";
}

// Colour family of the line: "loaded" (green), "invincible" (light blue, the
// indicator alone) or "phase" (amber, a running phase).
tone(kind, claim)
{
    if (isdefined(kind) && kind == "loaded") return "loaded";
    if (!isdefined(kind) && claim) return "invincible";
    return "phase";
}
