// Saved Games panel rendering probe (not shipped).
//
// Proof plan, per docs/SPEC-v1.md §3.5 and the 2026-10-29 arbitration:
//  1. at map start, the consultation list with eight seeded saves (map, round,
//     date) — scroll it, select a row, go back;
//  2. at the next round boundary, the three-intent choice.
// No pause menu is involved: research/gsc-input-and-pause.md proves the pause
// is LUI and that no script runs while the server frame is paused.
//
// The eight saves are built from _savequit_schema::fields() fallbacks, so the
// probe never restates a field list; only map/round/timestamp are supplied.
//
// The probe writes into the real store, so it runs on a DISPOSABLE PROFILE:
//  - it refuses to seed when any of the 16 slots is engaged (a named identity,
//    a committed marker or a pending wrapper). Otherwise store::write would
//    reuse the slot of a real save of the same map or, with a full pool, evict
//    the oldest save (mod/_savequit_store.gsc:181-198).
//  - when no slot is engaged it snapshots the 19 keys of all 16 slots and
//    restores them at the end.
// A run interrupted before the restore (quit, crash, disconnect) still leaves
// eight fabricated "committed" rows behind, which is why the profile must be
// disposable; the snapshot only covers the complete path.
//
// No PrintLine (reported to crash the port). Progress accumulates in
// level.sq_panel_trace and is written with logprint (registered on both builds,
// proven on the port by tools/probe/android-gate), so a run leaves an audit
// trail next to the screenshots. cmdexec is not in either builtin table.

#include scripts\zm\_savequit_json;
#include scripts\zm\_savequit_schema;
#include scripts\zm\_savequit_store;
#include scripts\zm\_savequit_hud;

sq_panel_probe()
{
    level endon("disconnect");
    level.sq_panel_trace = "";

    p = undefined;
    while (!isdefined(p))
    {
        level waittill("connected", p);
    }
    p waittill("spawned_player");
    wait 2.0;

    // Never trade a real save for a fabricated row.
    engaged = sq_engaged();
    if (engaged.size)
    {
        logprint("t6sq_panel_seed_refused " + engaged);
        sq_note("seed_refused " + engaged);
        sq_flush("refused");
        return;
    }
    snapshot = sq_snapshot();

    // A metadata-valid committed save, without a capture adapter.
    maps = sq_maps();
    seeded = 0;
    for (i = 0; i < maps.size; i++)
    {
        if (isdefined(sq_seed(maps[i], 12 + i, 1793300000 - i * 3600))) seeded++;
        else sq_note("seed_failed " + level.sq_error);
    }
    sq_note("seeded " + seeded);
    if (seeded != maps.size)
    {
        sq_restore(snapshot);
        sq_flush("failed_restored");
        return;
    }

    scripts\zm\_savequit_hud::open_list(p, ::sq_on_select, ::sq_on_close);
    sq_note("list_open");
    while (scripts\zm\_savequit_hud::is_open(p)) wait 0.2;
    sq_flush("list");

    // The boundary of the next round (round 2 if round 1 already started).
    level waittill("start_of_round");
    wait 4.0;
    scripts\zm\_savequit_hud::open_choice(p, sq_intents(), ::sq_on_intent, ::sq_on_close);
    sq_note("choice_open");
    while (scripts\zm\_savequit_hud::is_open(p)) wait 0.2;
    sq_flush("choice");

    for (i = 0; i < maps.size; i++) sq_destroy(maps[i]);
    if (isdefined(snapshot))
    {
        sq_restore(snapshot);
        sq_note("restored");
    }
    else sq_note("restore_missing");
    wait 0.5;
    sq_flush("done");
}

// "" when no slot is engaged, else a short description for the log. A named
// identity is enough to refuse: writing to it would replace someone's save.
sq_engaged()
{
    for (slot = 0; slot < scripts\zm\_savequit_store::slots(); slot++)
    {
        id = scripts\zm\_savequit_store::raw(slot, "id");
        if (isdefined(id) && id.size) return "slot " + slot + " id " + id;
        if (scripts\zm\_savequit_store::reserved(slot)) return "slot " + slot + " reserved";
    }
    return "";
}

// Every key of every slot, as the exact dvar string the engine holds. Writing
// through store::raw would decode and re-encode; the dvar itself is the state.
sq_snapshot()
{
    rows = [];
    for (slot = 0; slot < scripts\zm\_savequit_store::slots(); slot++)
    {
        suffixes = sq_suffixes();
        for (i = 0; i < suffixes.size; i++)
        {
            row = spawnstruct();
            row.key = scripts\zm\_savequit_store::key(slot, suffixes[i]);
            row.value = getdvar(row.key);
            if (!isdefined(row.value)) row.value = "";
            rows[rows.size] = row;
        }
    }
    return rows;
}

sq_restore(rows)
{
    for (i = 0; i < rows.size; i++) setdvar(rows[i].key, rows[i].value);
    return 1;
}

// Mirrors store::key() suffixes without copying the name pattern.
sq_suffixes()
{
    out = [];
    out[out.size] = "id";
    out[out.size] = "gen";
    out[out.size] = "meta";
    for (i = 0; i < 2 * scripts\zm\_savequit_store::chunks(); i++) out[out.size] = "c" + i;
    return out;
}

// One committed save from the schema fallbacks; only the identity, the round
// and the clock are the probe's.
sq_seed(map, round, stamp)
{
    state = scripts\zm\_savequit_json::obj();
    rows = scripts\zm\_savequit_schema::fields();
    for (i = 0; i < rows.size; i++)
    {
        key = rows[i].key;
        value = scripts\zm\_savequit_json::parse(rows[i].fallback);
        if (key == "map") value = scripts\zm\_savequit_json::str(map);
        if (key == "launch")
        {
            value = scripts\zm\_savequit_json::obj();
            scripts\zm\_savequit_json::put(value, "asset", scripts\zm\_savequit_json::str(map));
            scripts\zm\_savequit_json::put(value, "mode", scripts\zm\_savequit_json::str("zclassic"));
            scripts\zm\_savequit_json::put(value, "location", scripts\zm\_savequit_json::str("transit"));
        }
        if (key == "round") value = scripts\zm\_savequit_json::num(round);
        if (key == "timestamp") value = scripts\zm\_savequit_json::num(stamp);
        scripts\zm\_savequit_json::put(state, key, value);
    }
    return scripts\zm\_savequit_store::write(state, 0);
}

sq_destroy(map)
{
    scripts\zm\_savequit_store::destroy(map);
}

sq_intents()
{
    out = [];
    e = spawnstruct(); e.key = "resume";      e.label = "RESUME SAVED GAME";        out[out.size] = e;
    e = spawnstruct(); e.key = "new_replace"; e.label = "NEW GAME, REPLACE SAVE";   out[out.size] = e;
    e = spawnstruct(); e.key = "new_nosave";  e.label = "NEW GAME, WITHOUT SAVING"; out[out.size] = e;
    return out;
}

sq_on_select(player, map, generation) { sq_note("select " + map + " " + generation); }
sq_on_intent(player, key) { sq_note("intent " + key); }
sq_on_close(player) { sq_note("close"); }

sq_note(text)
{
    if (level.sq_panel_trace == "") level.sq_panel_trace = text;
    else level.sq_panel_trace = level.sq_panel_trace + "|" + text;
}

// One log line per surface. logprint is registered on PC and in the Android
// guest, unlike cmdexec, and the round-gate probe proved it lands in
// games_mp.log on the port.
sq_flush(label)
{
    logprint("t6sq_panel_" + label + " " + level.sq_panel_trace);
}

// Distinct map identities guarantee distinct committed slots on the empty store.
sq_maps()
{
    out = [];
    out[0] = "zm_transit";
    out[1] = "zm_prison";
    out[2] = "zm_tomb";
    out[3] = "zm_buried";
    out[4] = "zm_highrise";
    out[5] = "zm_nuked";
    out[6] = "zm_probe_06";
    out[7] = "zm_probe_07";
    return out;
}
