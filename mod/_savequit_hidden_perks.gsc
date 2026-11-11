// Perks the engine table does not show on the DLC5 maps, and why the save does
// not carry them (research/emulated-perks.md §3.2, §3.3).
//
// Perma perks (`player.pers_upgrades_awarded`): verify only. The map rebuilds
// them from engine stats at connect (stats init empties the table and forces a
// test, S/_zm_stats.gsc:192-196; the monitor awards every upgrade whose stat
// still meets its threshold, S/_zm_pers_upgrades_system.gsc:63-122), and the
// stats are uploaded at every end_of_round (S/_zm.gsc:3477-3479), our save
// boundary. So: no save field, no replay, no refusal. Writing the table would
// race the monitor and skip its award side effects. The awarded keys are only
// noted in the diagnostic ring at save and at resume, so a device run can
// compare them (research §5, experiment 2).
//
// Easter-egg retention (`player._retain_perks`, Moon and Shangri-La rewards,
// O/scripts/zm/zm_moon/moon_anyplayer_ee.gsc:136-161, O/maps/mp/zm_temple_sq.gsc:123-174):
// captured as the `wonder_quest` flag `retain_perks` (existing field, no schema
// bump), never replayed: its watcher is a map-private thread, and setting the
// field alone would replay half the reward. The resume names
// `perk-retention-not-replayed:<asset>`; not a refusal, nothing is doubled.
#include scripts\zm\_savequit_json;

retention_flag() { return "retain_perks"; }

// Truthy keys of the perma-perk table, or undefined where the map has none.
awarded(player)
{
    if (!isdefined(player) || !isdefined(player.pers_upgrades_awarded)) return undefined;
    out = [];
    keys = getarraykeys(player.pers_upgrades_awarded);
    for (i = 0; i < keys.size; i++)
    {
        // One subscript per expression: `]]` is the function-pointer token.
        key = keys[i];
        value = player.pers_upgrades_awarded[key];
        if (isdefined(value) && value) out[out.size] = key;
    }
    return out;
}

// Diagnostic only: never a save field, never a refusal.
note_perma(player, phase)
{
    keys = awarded(player);
    if (!isdefined(keys)) return 0;
    text = "perma-perks " + phase + ": " + keys.size;
    for (i = 0; i < keys.size; i++) text += " " + keys[i];
    scripts\zm\_savequit_diag::note(text);
    return 1;
}

// The `wonder_quest` row with the retention flag added when the live player
// holds it. A retained tree (core-only resume) is copied, never mutated.
capture_retention(player, quest)
{
    if (!isdefined(player) || !isdefined(player._retain_perks) || !player._retain_perks) return quest;
    copy = parse(encode(quest));
    put(copy, retention_flag(), boolean(1));
    return copy;
}

// Names the reward the resume cannot replay. Read-only.
plan_retention(plan, state)
{
    quest = at(state, "wonder_quest");
    flag = at(quest, retention_flag());
    if (!isdefined(flag) || flag.kind != "bool" || flag.value != "true") return plan;
    asset = scripts\zm\_savequit_store::string(state, "map");
    if (!isdefined(asset)) asset = "";
    scripts\zm\_savequit_generic::add_unsupported(plan, "perk-retention-not-replayed:" + asset);
    return plan;
}
