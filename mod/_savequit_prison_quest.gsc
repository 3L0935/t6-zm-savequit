// Mob of the Dead (zm_prison): the `quest` part of prison.world v2 and the
// two quest steps it replays itself, the generator overload and the soul
// catchers. The gondola (_savequit_prison_transport) and the Brutus schedule
// (_savequit_prison_brutus) are read, planned and replayed by their own
// files; this module assembles the part and orders the three.
//
// Design (read in place, not restated): research/prison-quest.md §4-§6. The
// part's one declaration (builder, strict parser, names, sentences) is
// _savequit_prison_format's. Stock sources: P/ = artifacts/map-compatibility/
// source/zm_prison_patch/maps/mp/.
//
//   - generator: level.n_generator_panels_active and flag
//     generator_challenge_completed (P/zm_alcatraz_sq.gsc:954-1013). Replayed
//     by damaging the first n panels with attacker `level`, the shockbox path
//     afterlife_interact_object_think already accepts
//     (P/zombies/_zm_afterlife.gsc:1773-1781), so the stock panel thread
//     (sq:1002-1012) and the main thread (sq:965-994) do the rest.
//   - soul catchers: souls_received of each level.soul_catchers struct
//     (P/zm_alcatraz_weap_quest.gsc:40-56,268-317,366-411). Replayed by
//     writing the count and sending the wolf its stock first-feed notify; the
//     stock poll threads charge it, flag it and open the tomahawk room.
// Every refusal and omission is decided in plan(), read-only, before the
// first mutation; apply() runs from the Mob power slot after the craftables.

// --- live reading -------------------------------------------------------------

// The live generator: { error, n, done } (error "" when readable).
generator_read()
{
    out = spawnstruct();
    out.error = "";
    n = level.n_generator_panels_active;
    if (!isdefined(n) || n != int(n) || n < 0 || n > scripts\zm\_savequit_prison_format::generator_panels())
    {
        out.error = "generator count";
        return out;
    }
    if (!isdefined(level.flag) || !isdefined(level.flag["generator_challenge_completed"]))
    {
        out.error = "generator flag";
        return out;
    }
    for (i = 1; i <= scripts\zm\_savequit_prison_format::generator_panels(); i++)
        if (!isdefined(generator_panel(i)))
        {
            out.error = "generator panel " + i;
            return out;
        }
    out.n = int(n);
    out.done = scripts\zm\_savequit_prison_machines::flag_on("generator_challenge_completed");
    return out;
}

generator_panel(i)
{
    return getent("generator_panel_" + i, "targetname");
}

// The live soul catchers: { error, souls (three ints), charged (count),
// eating (0/1), stale (0/1: a count or a flag one poll behind) }.
wolves_read()
{
    out = spawnstruct();
    out.error = "";
    out.souls = [];
    out.charged = 0;
    out.eating = 0;
    out.stale = 0;
    all = level.soul_catchers;
    if (!isdefined(all) || all.size != scripts\zm\_savequit_prison_format::wolf_count())
    {
        out.error = "wolf set";
        return out;
    }
    if (!isdefined(level.soul_catchers_charged) || !isdefined(level.flag) || !isdefined(level.flag["soul_catchers_charged"]))
    {
        out.error = "wolf counter";
        return out;
    }
    for (i = 0; i < all.size; i++)
    {
        c = all[i];
        if (!isdefined(c) || !isdefined(c.souls_received) || !isdefined(c.is_charged) || !isdefined(c.is_eating))
        {
            out.error = "wolf " + i;
            return out;
        }
        s = c.souls_received;
        if (s != int(s) || s < 0 || s > scripts\zm\_savequit_prison_format::wolf_charged())
        {
            out.error = "wolf " + i + " souls";
            return out;
        }
        out.souls[i] = int(s);
        if (c.is_eating) out.eating = 1;
        full = out.souls[i] >= scripts\zm\_savequit_prison_format::wolf_charged();
        // soul_catcher_check polls every 0.05 s (weap_quest:370-381).
        if (full != (c.is_charged == 1)) out.stale = 1;
        if (c.is_charged == 1) out.charged++;
    }
    // soul_catchers_charged polls every 1 s (weap_quest:398-411).
    if (level.soul_catchers_charged != out.charged) out.stale = 1;
    all_charged = out.charged == all.size;
    if (scripts\zm\_savequit_prison_machines::flag_on("soul_catchers_charged") != all_charged) out.stale = 1;
    return out;
}

// --- capture --------------------------------------------------------------------

// The quest refusals, after the machines' C7, C8 and C10. "" or the name.
capture_refusal()
{
    g = generator_read();
    w = wolves_read();
    t = scripts\zm\_savequit_prison_transport::read();
    b = scripts\zm\_savequit_prison_brutus::read();
    if (g.error.size || w.error.size || t.error.size || b.error.size)
        return scripts\zm\_savequit_prison_format::quest_unobservable_label();
    if (b.alive) return scripts\zm\_savequit_prison_format::brutus_alive_label();
    // generator_challenge_main_thread polls every 0.1 s (sq:969-980).
    if (g.done != (g.n == scripts\zm\_savequit_prison_format::generator_panels()))
        return scripts\zm\_savequit_prison_format::quest_in_motion_label();
    if (w.eating || w.stale || t.moving) return scripts\zm\_savequit_prison_format::quest_in_motion_label();
    return "";
}

// The `quest` part, or undefined with level.sq_error = the refusal name
// (capture_refusal already passed, so only a change in between).
capture()
{
    refusal = capture_refusal();
    if (refusal.size)
    {
        level.sq_error = refusal;
        return undefined;
    }
    g = generator_read();
    w = wolves_read();
    t = scripts\zm\_savequit_prison_transport::read();
    b = scripts\zm\_savequit_prison_brutus::read();
    return scripts\zm\_savequit_prison_format::build_quest(g.n, w.souls, t.value, b);
}

// --- restore: planning ----------------------------------------------------------

// Read-only. Sets plan.prison_quest (parsed) when the part will be replayed;
// names a v1 world's absence. Returns undefined with level.sq_error on a
// refusal.
plan(plan, power)
{
    plan.prison_quest = undefined;
    node = scripts\zm\_savequit_prison_world::quest_of(power);
    if (!isdefined(node))
    {
        scripts\zm\_savequit_generic::add_unsupported(plan, "prison-quest:save-predates-quest");
        return plan;
    }
    parsed = scripts\zm\_savequit_prison_format::parse_quest(node, plan.round);
    if (!isdefined(parsed)) return scripts\zm\_savequit_restore::restore_fail(level.sq_error);
    live = live_error();
    if (live.size) return not_fresh(live);
    live = scripts\zm\_savequit_prison_transport::live_error();
    if (live.size) return not_fresh(live);
    live = scripts\zm\_savequit_prison_brutus::live_error();
    if (live.size) return not_fresh(live);
    if (parsed.generator > 0 && parsed.generator < scripts\zm\_savequit_prison_format::generator_panels())
        scripts\zm\_savequit_generic::add_unsupported(plan, "prison-quest:generator-panel-order");
    if (charged_count(parsed.wolves) == scripts\zm\_savequit_prison_format::wolf_count())
        scripts\zm\_savequit_generic::add_unsupported(plan, "prison-quest:tomahawk-pickup-again");
    scripts\zm\_savequit_prison_transport::plan(plan, parsed);
    scripts\zm\_savequit_prison_brutus::plan(plan, parsed);
    plan.prison_quest = parsed;
    return plan;
}

not_fresh(detail)
{
    return scripts\zm\_savequit_restore::restore_fail(scripts\zm\_savequit_prison_format::named(
        scripts\zm\_savequit_prison_format::quest_not_fresh_label()) + " (" + detail + ")");
}

// "" when the live generator and soul catchers are readable and untouched.
live_error()
{
    g = generator_read();
    if (g.error.size) return g.error;
    if (g.n != 0 || g.done) return "generator";
    w = wolves_read();
    if (w.error.size) return w.error;
    for (i = 0; i < w.souls.size; i++)
        if (w.souls[i] != 0) return "wolf " + i;
    if (w.charged != 0 || w.eating || level.soul_catchers_charged != 0) return "wolves";
    return "";
}

charged_count(wolves)
{
    n = 0;
    for (i = 0; i < wolves.size; i++)
        if (wolves[i] >= scripts\zm\_savequit_prison_format::wolf_charged()) n++;
    return n;
}

// --- restore: replay (irreversible) ---------------------------------------------

// Mob power slot, after the craftables. Returns 1 after every readback;
// otherwise names the failure in plan.extension_failure and the skipped list.
apply(plan)
{
    q = plan.prison_quest;
    rt = scripts\zm\_savequit_integration::install();
    rt.restore_irreversible = 1;
    ok = replay_generator(q.generator);
    if (ok) ok = replay_wolves(q.wolves);
    if (ok) ok = scripts\zm\_savequit_prison_transport::replay(q.gondola);
    if (ok) ok = scripts\zm\_savequit_prison_brutus::replay(q.brutus);
    if (ok)
    {
        scripts\zm\_savequit_restore::report_entry(plan.report, "quest");
        scripts\zm\_savequit_diag::note("prison: quest replayed");
        return 1;
    }
    scripts\zm\_savequit_diag::note(level.sq_error);
    plan.extension_failure = level.sq_error;
    plan.report.skipped[plan.report.skipped.size] = "prison-quest-readback";
    return 0;
}

// The first n panels, through the stock shockbox damage path, then the main
// thread's 0.1 s poll for the completion flag.
replay_generator(n)
{
    for (i = 1; i <= n; i++)
    {
        panel = generator_panel(i);
        panel notify("damage", 1, level);
        wait 0.1;
    }
    if (n == scripts\zm\_savequit_prison_format::generator_panels()) { wait 0.2; }
    g = generator_read();
    if (g.error.size) return fail(g.error);
    if (g.n != n) return fail("generator count");
    if (g.done != (n == scripts\zm\_savequit_prison_format::generator_panels())) return fail("generator flag");
    return 1;
}

// Each fed wolf gets its count and its stock first-feed notify (weap_quest:
// 285-288); the stock checks charge it (0.05 s poll) and set the level flag
// (1 s poll) when all three are charged.
replay_wolves(souls)
{
    all = level.soul_catchers;
    for (i = 0; i < souls.size; i++)
    {
        if (souls[i] == 0) continue;
        all[i].souls_received = souls[i];
        all[i] notify("first_zombie_killed_in_zone");
    }
    charged = charged_count(souls);
    if (charged) { wait 0.1; }
    if (charged == souls.size) { wait 1.1; }
    w = wolves_read();
    if (w.error.size) return fail(w.error);
    for (i = 0; i < souls.size; i++)
        if (w.souls[i] != souls[i]) return fail("wolf " + i);
    if (w.charged != charged || w.stale) return fail("wolves charged");
    return 1;
}

fail(detail)
{
    level.sq_error = scripts\zm\_savequit_prison_format::named(
        scripts\zm\_savequit_prison_format::quest_readback_label()) + " (" + detail + ")";
    return 0;
}
