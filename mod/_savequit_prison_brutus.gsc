// Mob of the Dead (zm_prison): the Brutus schedule and health scaling, the
// Brutus state that crosses an inter-round boundary.
//
// Design (read in place, not restated): research/prison-quest.md §3.7 and
// §5. Stock source P/zombies/_zm_ai_brutus.gsc (P/ = artifacts/map-
// compatibility/source/zm_prison_patch/maps/mp/):
//   - level.brutus_round_count: +1 on the first Brutus spawn of a round
//     (:470-488); a Brutus spawns with 1000 x count health, capped 5000 in
//     solo (:479-483). A fresh world has 0 (:76): without this field the
//     first resumed Brutus would have 1000 health whatever the round.
//   - level.brutus_last_spawn_round: the round of that increment (:77,488).
//   - level.next_brutus_round: the tracker's next Brutus round (:759, 770-786,
//     :653, :820-821), drawn at map start in a fresh world.
// The three are plain level ints with stock writers only; there is no stock
// function that sets them, so the replay writes them and reads them back.
// A Brutus alive at the boundary is a capture refusal: no row carries an AI.

// The live schedule: { error, alive (0/1), round_count, last_round,
// next_round }.
read()
{
    out = spawnstruct();
    out.error = "";
    out.alive = 0;
    if (!isdefined(level.brutus_rounds_enabled) || !level.brutus_rounds_enabled)
    {
        out.error = "brutus tracker";
        return out;
    }
    c = level.brutus_round_count;
    l = level.brutus_last_spawn_round;
    n = level.next_brutus_round;
    a = level.brutus_count;
    if (!natural(c) || !natural(l) || !natural(n) || !natural(a))
    {
        out.error = "brutus fields";
        return out;
    }
    out.round_count = int(c);
    out.last_round = int(l);
    out.next_round = int(n);
    if (a > 0) out.alive = 1;
    return out;
}

natural(v)
{
    return isdefined(v) && v == int(v) && v >= 0;
}

// "" when the live tracker runs and no Brutus has spawned yet.
live_error()
{
    r = read();
    if (r.error.size) return r.error;
    if (r.alive || r.round_count != 0 || r.last_round != 0) return "brutus";
    return "";
}

// Named omission of the plan (read-only): a Brutus round drawn for the saved
// round itself (the tracker woke at between_round_over, before the capture,
// _zm.gsc:3528 then :3460) cannot be replayed in that round; the resumed
// tracker spawns it at the next between_round_over.
plan(plan, parsed)
{
    if (parsed.brutus.next_round <= plan.round)
        scripts\zm\_savequit_generic::add_unsupported(plan, "prison:brutus-round-deferred");
}

// Irreversible. Writes the three ints and reads them back.
replay(b)
{
    level.brutus_round_count = b.round_count;
    level.brutus_last_spawn_round = b.last_round;
    level.next_brutus_round = b.next_round;
    r = read();
    if (r.error.size) return scripts\zm\_savequit_prison_quest::fail(r.error);
    if (r.round_count != b.round_count || r.last_round != b.last_round || r.next_round != b.next_round)
        return scripts\zm\_savequit_prison_quest::fail("brutus");
    return 1;
}
