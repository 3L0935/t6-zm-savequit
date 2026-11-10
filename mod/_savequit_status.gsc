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

// Whether the line may say "(invincible)". The engine state is not readable on
// either build: no getter, no entity or client field, and isgodmode is a
// release stub sharing its handler with is_xenon (design §4). So this is the
// mod's own bookkeeping, and it may under-report but never over-report:
//   - a mod window is open (the gate's or the boundary's, before its `until`);
//   - no tick inside that window saw a death or a last stand (level.sq_guard_void,
//     latched by _savequit_main::sq_gate_release_tick): stock paths the mod
//     does not see (out of the playable area, Who's Who) disable the
//     invulnerability and then down or kill the player;
//   - the player is alive and not in last stand now.
// The caller adds the panel and end_game conditions (it owns the screen).
guard_claim(now, alive, downed)
{
    if (!alive || downed) return 0;
    if (isdefined(level.sq_guard_void)) return 0;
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
