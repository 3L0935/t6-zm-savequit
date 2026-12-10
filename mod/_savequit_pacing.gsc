// Round pacing the stock game keeps in level scalars (schema v10, row `pacing`):
// the Mystery Box location and counters, the power-up drop pacing and bag, and
// the special-round schedules (dogs, Die Rise leapers). Every map that runs the stock scripts carries them;
// nothing here names a map. Contract and stock evidence: docs/SPEC-v1.md
// §5.6; origin of the idea: research/openblops-zmsaver-review.md §5.
//
// Row: null (a v6-v9 save) or
//   {"box":   null | {"chest": id, "moves": n, "accessed": n, "ray": n|null, "tesla": n|null},
//    "drops": null | {"increment": n, "index": n, "order": [ids]},
//    "dogs":  null | {"next": n, "count": n},
//    "leapers": null | {"next": n, "count": n}}
// A part is null when the map does not run that stock system, or when its
// state is not settled at the boundary (box moving): nothing is guessed.
#include scripts\zm\_savequit_json;

// --- capture -----------------------------------------------------------------

capture_row()
{
    out = obj();
    put(out, "box", capture_box());
    put(out, "drops", capture_drops());
    put(out, "dogs", capture_schedule(level.next_dog_round, level.dog_round_count));
    put(out, "leapers", capture_schedule(level.next_leaper_round, level.leaper_round_count));
    return out;
}

// _zm_magicbox.gsc: level.chests is shuffled at load (treasure_chest_init,
// array_randomize), so the active chest is saved by its authored identity,
// never by level.chest_index.
capture_box()
{
    if (!isdefined(level.chests) || level.chests.size < 2) return null_node();
    if (!isdefined(level.chest_index) || level.chest_index < 0 || level.chest_index >= level.chests.size) return null_node();
    if (box_moving()) return null_node();
    if (!isdefined(level.chest_moves) || !isdefined(level.chest_accessed)) return null_node();
    if (level.chest_moves < 0 || level.chest_accessed < 0) return null_node();
    id = scripts\zm\_savequit_ids::entity_id(level.chests[level.chest_index]);
    if (!id.size || !chest_unique(id)) return null_node();
    box = obj();
    put(box, "chest", str(id));
    put(box, "moves", num(int(level.chest_moves)));
    put(box, "accessed", num(int(level.chest_accessed)));
    put(box, "ray", optional_count(level.pulls_since_last_ray_gun));
    put(box, "tesla", optional_count(level.pulls_since_last_tesla_gun));
    return box;
}

// _zm_powerups.gsc: get_next_powerup walks level.zombie_powerup_array with
// level.zombie_powerup_index; watch_for_drop grows
// zombie_vars["zombie_powerup_drop_increment"] by 1.14 per drop.
capture_drops()
{
    if (!isdefined(level.zombie_vars) || !isdefined(level.zombie_vars["zombie_powerup_drop_increment"])) return null_node();
    if (!isdefined(level.zombie_powerup_array) || !level.zombie_powerup_array.size) return null_node();
    if (!isdefined(level.zombie_powerup_index)) return null_node();
    increment = level.zombie_vars["zombie_powerup_drop_increment"];
    // Stored as a whole number; past the int range the stock value is kept.
    if (increment < 0 || increment > 2000000000) return null_node();
    index = level.zombie_powerup_index;
    if (index < 0 || index >= level.zombie_powerup_array.size) return null_node();
    order = arr();
    for (i = 0; i < level.zombie_powerup_array.size; i++)
    {
        name = level.zombie_powerup_array[i];
        if (!isdefined(name) || !scripts\zm\_savequit_codec::text(str(name)) || !name.size) return null_node();
        for (j = 0; j < i; j++)
            if (level.zombie_powerup_array[j] == name) return null_node();
        push(order, str(name));
    }
    drops = obj();
    put(drops, "increment", num(int(increment)));
    put(drops, "index", num(int(index)));
    put(drops, "order", order);
    return drops;
}

// A special-round tracker: _zm_ai_dogs.gsc dog_round_tracker (level.next_dog_round,
// level.dog_round_count) and zm_highrise's _zm_ai_leaper.gsc:540-565
// (level.next_leaper_round, level.leaper_round_count), same shape, only on a
// map that runs it.
capture_schedule(next, count)
{
    if (!isdefined(next) || !isdefined(count)) return null_node();
    if (next < 1 || count < 0) return null_node();
    out = obj();
    put(out, "next", num(int(next)));
    put(out, "count", num(int(count)));
    return out;
}

optional_count(value)
{
    if (!isdefined(value) || value < 0) return null_node();
    return num(int(value));
}

box_moving()
{
    return isdefined(level.flag) && isdefined(level.flag["moving_chest_now"]) && level.flag["moving_chest_now"];
}

chest_unique(id)
{
    seen = 0;
    for (i = 0; i < level.chests.size; i++)
        if (scripts\zm\_savequit_ids::entity_id(level.chests[i]) == id) seen++;
    return seen == 1;
}

// --- format ------------------------------------------------------------------

valid(n)
{
    if (!isdefined(n)) return 0;
    if (n.kind == "null") return 1;
    if (n.kind != "object" || n.keys.size != 4) return 0;
    return valid_box(at(n, "box")) && valid_drops(at(n, "drops"))
        && valid_schedule(at(n, "dogs")) && valid_schedule(at(n, "leapers"));
}

valid_box(n)
{
    if (!isdefined(n)) return 0;
    if (n.kind == "null") return 1;
    if (n.kind != "object" || n.keys.size != 5) return 0;
    chest = at(n, "chest");
    if (!scripts\zm\_savequit_codec::text(chest) || !chest.value.size) return 0;
    if (!scripts\zm\_savequit_codec::natural(at(n, "moves")) || !scripts\zm\_savequit_codec::natural(at(n, "accessed"))) return 0;
    return scripts\zm\_savequit_codec::valid("optional_natural", at(n, "ray"))
        && scripts\zm\_savequit_codec::valid("optional_natural", at(n, "tesla"));
}

valid_drops(n)
{
    if (!isdefined(n)) return 0;
    if (n.kind == "null") return 1;
    if (n.kind != "object" || n.keys.size != 3) return 0;
    order = at(n, "order");
    index = at(n, "index");
    if (!scripts\zm\_savequit_codec::natural(at(n, "increment")) || !scripts\zm\_savequit_codec::natural(index)) return 0;
    if (!scripts\zm\_savequit_codec::valid("ids", order) || !order.items.size) return 0;
    return int(index.value) < order.items.size;
}

valid_schedule(n)
{
    if (!isdefined(n)) return 0;
    if (n.kind == "null") return 1;
    if (n.kind != "object" || n.keys.size != 2) return 0;
    next = at(n, "next");
    return scripts\zm\_savequit_codec::natural(next) && next.value != "0"
        && scripts\zm\_savequit_codec::natural(at(n, "count"));
}

// --- plan (before the first mutation) ----------------------------------------

// Decides every part; a part that cannot apply is named, never a refusal: the
// game keeps its own fresh value, as before v10.
plan(plan, state)
{
    plan.pacing = undefined;
    n = at(state, "pacing");
    if (!valid(n)) return scripts\zm\_savequit_restore::restore_fail("restore: bad pacing");
    if (n.kind == "null")
    {
        name(plan, "pacing");
        return 1;
    }
    p = spawnstruct();
    p.box = plan_box(plan, at(n, "box"));
    p.drops = plan_drops(plan, at(n, "drops"));
    p.dogs = plan_schedule(plan, at(n, "dogs"), level.next_dog_round, "dogs");
    p.leapers = plan_schedule(plan, at(n, "leapers"), level.next_leaper_round, "leapers");
    plan.pacing = p;
    return 1;
}

plan_box(plan, n)
{
    if (n.kind == "null") return undefined;
    if (!isdefined(level.chests) || level.chests.size < 2)
        return name(plan, "pacing:box-absent");
    target = -1;
    id = at(n, "chest").value;
    for (i = 0; i < level.chests.size; i++)
        if (scripts\zm\_savequit_ids::entity_id(level.chests[i]) == id)
        {
            if (target >= 0) return name(plan, "pacing:box-ambiguous");
            target = i;
        }
    if (target < 0) return name(plan, "pacing:box-unresolved");
    // Only the stock zbarrier box is moved (_zm_magicbox show_chest/hide_chest).
    if (!isdefined(level.chests[target].zbarrier) || !isdefined(level.chests[target].unitrigger_stub))
        return name(plan, "pacing:box-not-stock");
    box = spawnstruct();
    box.target = target;
    box.moves = int(at(n, "moves").value);
    box.accessed = int(at(n, "accessed").value);
    box.ray = optional_int(at(n, "ray"));
    box.tesla = optional_int(at(n, "tesla"));
    return box;
}

plan_drops(plan, n)
{
    if (n.kind == "null") return undefined;
    if (!isdefined(level.zombie_vars) || !isdefined(level.zombie_vars["zombie_powerup_drop_increment"]))
        return name(plan, "pacing:drops-absent");
    drops = spawnstruct();
    drops.increment = int(at(n, "increment").value);
    drops.index = int(at(n, "index").value);
    drops.order = [];
    order = at(n, "order");
    for (i = 0; i < order.items.size; i++) drops.order[i] = order.items[i].value;
    // The bag is the map's own registered set; a different set keeps the
    // fresh shuffle, only the pacing is restored.
    drops.bag = same_set(drops.order, level.zombie_powerup_array);
    if (!drops.bag) name(plan, "pacing:drops-bag-differs");
    return drops;
}

// Each tracker decides at between_round_over; a saved next round that is not
// strictly ahead of the restored round is not replayed.
plan_schedule(plan, n, live_next, part)
{
    if (n.kind == "null") return undefined;
    if (!isdefined(live_next)) return name(plan, "pacing:" + part + "-absent");
    out = spawnstruct();
    out.next = int(at(n, "next").value);
    out.count = int(at(n, "count").value);
    if (out.next <= plan.round) return name(plan, "pacing:" + part + "-pending");
    return out;
}

// --- apply (player phase, after the scalars of apply_restore) ----------------

apply(plan)
{
    if (!isdefined(plan.pacing)) return;
    p = plan.pacing;
    if (isdefined(p.drops))
    {
        level.zombie_vars["zombie_powerup_drop_increment"] = p.drops.increment;
        if (p.drops.bag)
        {
            level.zombie_powerup_array = p.drops.order;
            level.zombie_powerup_index = p.drops.index;
        }
        scripts\zm\_savequit_restore::report_entry(plan.report, "pacing:drops");
    }
    if (isdefined(p.dogs))
    {
        level.next_dog_round = p.dogs.next;
        level.dog_round_count = p.dogs.count;
        scripts\zm\_savequit_restore::report_entry(plan.report, "pacing:dogs");
    }
    if (isdefined(p.leapers))
    {
        level.next_leaper_round = p.leapers.next;
        level.leaper_round_count = p.leapers.count;
        scripts\zm\_savequit_restore::report_entry(plan.report, "pacing:leapers");
    }
    if (isdefined(p.box)) apply_box(plan, p.box);
}

// The stock move without its fly-away: hide the drawn chest, show the saved
// one (arrival animation, light, trigger), then the counters the move logic
// reads (treasure_chest_should_move, default_box_move_logic).
apply_box(plan, box)
{
    if (box_moving()) return name(plan, "pacing:box-moving");
    if (box.target != level.chest_index)
    {
        current = level.chests[level.chest_index];
        if (isdefined(current) && isdefined(current.zbarrier))
            current maps\mp\zombies\_zm_magicbox::hide_chest();
        level.chest_index = box.target;
        level.chests[box.target] thread maps\mp\zombies\_zm_magicbox::show_chest();
    }
    level.chest_moves = box.moves;
    level.chest_accessed = box.accessed;
    if (isdefined(box.ray) && isdefined(level.pulls_since_last_ray_gun)) level.pulls_since_last_ray_gun = box.ray;
    if (isdefined(box.tesla) && isdefined(level.pulls_since_last_tesla_gun)) level.pulls_since_last_tesla_gun = box.tesla;
    scripts\zm\_savequit_restore::report_entry(plan.report, "pacing:box");
}

// --- helpers -----------------------------------------------------------------

name(plan, key)
{
    if (!scripts\zm\_savequit_ids::string_in(plan.report.unsupported, key))
        plan.report.unsupported[plan.report.unsupported.size] = key;
    return undefined;
}

optional_int(n)
{
    if (n.kind == "null") return undefined;
    return int(n.value);
}

same_set(a, b)
{
    if (!isdefined(a) || !isdefined(b) || a.size != b.size) return 0;
    for (i = 0; i < a.size; i++)
        if (!scripts\zm\_savequit_ids::string_in(b, a[i])) return 0;
    return 1;
}
