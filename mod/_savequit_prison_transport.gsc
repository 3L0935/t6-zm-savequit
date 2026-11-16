// Mob of the Dead (zm_prison): the gondola, the one transport of the
// `quest` part that the inter-round boundary can observe and a stock
// primitive can replay.
//
// Design (read in place, not restated): research/prison-quest.md §3.6 and
// §5. Stock source P/zm_alcatraz_travel.gsc (P/ = artifacts/map-
// compatibility/source/zm_prison_patch/maps/mp/): the gondola starts unpowered
// at the roof (:22-28) and init_alcatraz_zipline waits for one of its two
// shockboxes (:81). The roof box powers it in place (:83-87, doors only); the
// docks box powers it AND moves it, ~11 s before `location` flips (:88-91,
// :336-445). Either way the opposite box is damaged by the map (:100-112)
// and flag gondola_initialized is set (:94).
//
// Saved value (_savequit_prison_format::gondola_*): 0 unpowered, 1 powered at
// the roof, 2 powered at the docks. Replay: a powered gondola is powered by
// the ROOF box only (`notify("damage", 1, level)`, the path the map itself
// uses at :109), so the restore never waits for a 10 s cable ride; a gondola
// saved at the docks resumes at the roof, named
// `prison:gondola-docks-resumed-at-roof` (its call trigger costs 0, :273).

flag_on(name) { return scripts\zm\_savequit_prison_machines::flag_on(name); }

roof_box_id() { return "gondola_powered_on_roof"; }
docks_box_id() { return "gondola_powered_on_docks"; }

box(id)
{
    ents = getentarray("afterlife_interact", "targetname");
    for (i = 0; i < ents.size; i++)
        if (isdefined(ents[i].script_string) && ents[i].script_string == id) return ents[i];
    return undefined;
}

// True for the two gondola box ids of the `others` list: the quest part owns
// their meaning on a v2 world (_savequit_prison_machines::plan).
is_gondola_box(id)
{
    return id == roof_box_id() || id == docks_box_id();
}

// The live gondola: { error, value, moving (0/1) }.
read()
{
    out = spawnstruct();
    out.error = "";
    out.moving = 0;
    out.value = 0;
    g = level.e_gondola;
    if (!isdefined(g) || !isdefined(g.location) || (g.location != "roof" && g.location != "docks"))
    {
        out.error = "gondola location";
        return out;
    }
    if (!isdefined(level.flag) || !isdefined(level.flag["gondola_initialized"]) || !isdefined(level.flag["gondola_in_motion"]))
    {
        out.error = "gondola flags";
        return out;
    }
    roof = scripts\zm\_savequit_prison_machines::lit(box(roof_box_id()));
    docks = scripts\zm\_savequit_prison_machines::lit(box(docks_box_id()));
    if (roof < 0 || docks < 0)
    {
        out.error = "gondola boxes";
        return out;
    }
    powered = flag_on("gondola_initialized");
    // A ride, or a power-up whose doors (roof, ~1 s) or first ride (docks)
    // has not finished: a box is lit but the flag is not set yet.
    if (flag_on("gondola_in_motion") || (isdefined(g.is_moving) && g.is_moving)) out.moving = 1;
    if (!powered && (roof == 1 || docks == 1)) out.moving = 1;
    if (!powered) return out;
    out.value = scripts\zm\_savequit_prison_format::gondola_roof();
    if (g.location == "docks") out.value = scripts\zm\_savequit_prison_format::gondola_docks();
    return out;
}

// "" when the live gondola is readable, unpowered and at the roof.
live_error()
{
    r = read();
    if (r.error.size) return r.error;
    if (r.value != 0 || r.moving || level.e_gondola.location != "roof") return "gondola";
    if (scripts\zm\_savequit_prison_machines::lit(box(roof_box_id())) != 0) return "gondola box";
    return "";
}

// Named omission of the plan (read-only).
plan(plan, parsed)
{
    if (parsed.gondola == scripts\zm\_savequit_prison_format::gondola_docks())
        scripts\zm\_savequit_generic::add_unsupported(plan, "prison:gondola-docks-resumed-at-roof");
}

// Irreversible. Powers a saved powered gondola through the roof box, then
// waits (bounded) for the map's own initialisation flag.
replay(value)
{
    if (value == 0) return 1;
    b = box(roof_box_id());
    b notify("damage", 1, level);
    for (i = 0; i < 30 && !flag_on("gondola_initialized"); i++) { wait 0.1; }
    r = read();
    if (r.error.size) return fail(r.error);
    if (!flag_on("gondola_initialized")) return fail("gondola not powered");
    if (level.e_gondola.location != "roof") return fail("gondola location");
    return 1;
}

fail(detail)
{
    return scripts\zm\_savequit_prison_quest::fail(detail);
}
