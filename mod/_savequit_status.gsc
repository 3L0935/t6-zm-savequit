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

// One mod window: S1 (the gate) or S3 (the save). `flag` is the window's
// field, `until` its bounded end (undefined while the seam that opened it still
// runs: the frozen gate, the write). Without the field there is no window, and
// nothing may be enforced or claimed: this first line is what keeps the
// protection from outliving its window.
window_open(flag, until, now)
{
    if (!isdefined(flag)) return 0;
    if (!isdefined(until)) return 1;
    return now < until;
}

// The protection window: S1 or S3 open now. The gate enforcer
// (_savequit_main::sq_gate_release_tick) and the claim (guard_claim) read this
// same function with the same clock, so the indicator can neither anticipate
// nor outlive the protection.
windows_open(now)
{
    if (window_open(level.sq_gate_protected, level.sq_gate_protected_until, now)) return 1;
    return window_open(level.sq_boundary_protected, level.sq_boundary_protected_until, now);
}

// The bounded margin past the last visible phase of a window (elo, 2026-11-11:
// loading/loaded and saving/saved are covered "with a small margin"). It
// absorbs the one 50 ms entry tick between a seam and the line it raises.
window_margin_ms() { return 2000; }

// Where S1 ends, counted from the gate return (`now`). A resume replays into
// the world: 20 s, so a restore onto the TranZit sleepers cannot kill the
// player before he can move. Anything else restores nothing, but the line still
// says LOADED for loaded_hold_ms(): the window covers it, plus the margin.
load_window_end(now, resume)
{
    if (resume) return now + 20000;
    return now + loaded_hold_ms() + window_margin_ms();
}

// Where S3 ends, counted from the write's return (`now`): the SAVING line is
// held `hold` ms, then the "ROUND N SAVED" notice runs until `notice.expires`
// (_savequit_panel::confirmation). The window covers the later of the two, plus
// the margin. A notice from an earlier save has expired long before `now` and
// changes nothing.
save_window_end(now, hold, notice)
{
    end = now + hold;
    if (isdefined(notice) && isdefined(notice.expires) && notice.expires > end) end = notice.expires;
    return end + window_margin_ms();
}

// How far the claim may go on this map: the display rule of
// research/invulnerability-paths.md §3 (audit t_f917cc28, 7a5369c).
//   "window"   every stock disableinvulnerability() of the map ends in a death,
//              a down or end_game (verdict MENTION VRAIE).
//   "enforced" a stock path removes the protection with the player standing
//              (verdict MENTION FAUSSE: Buried time bomb, Mob afterlife and
//              plane, Origins robot head, Moon pad, Shangri-La minecart and
//              flush, Ascension lander).
//   "silent"   anything the audit could not settle (INCERTAIN: Die Rise, where
//              Who's Who disables without a last stand; Call of the Dead;
//              custom and unknown maps) and every gametype but zclassic and
//              zstandard (Grief, Turned): never claimed, enforcer or not.
// Since elo's decision of 2026-11-11 the enforcer re-asserts the protection on
// every tick of the whole window, player moving or not, so "window" and
// "enforced" claim the same span: the window. They stay distinct because they
// are the audit's verdicts, and a per-map change must name which one it moves.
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
//   - a mod window is open (windows_open): the enforcer re-asserts the
//     protection on every entry tick of it, so the mention is true by
//     construction, at most one 50 ms tick late after a stock disable.
// The caller adds the panel and end_game conditions (it owns the screen).
guard_claim(now, alive, downed, rule)
{
    if (!alive || downed) return 0;
    if (isdefined(level.sq_guard_void)) return 0;
    if (!isdefined(rule) || (rule != "window" && rule != "enforced")) return 0;
    return windows_open(now);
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
