// B2W (waw2bo2) emulated perks: the schema v8 row `emulated_perks`.
//
// Design and evidence: research/emulated-perks.md (§1, §3.1, §4). getperks()
// only returns names of the engine perk table (guest PlayerCmd_GetPerks
// 0x8743a4). A waw2bo2 conversion keeps the perks T6 lacks (Who's Who
// `specialty_shades`, Dr Dagger `specialty_leadfoot`, Double-Dew
// `specialty_boost`, ...) in a script table, `player.waw2bo2_perks[perk] = 1`,
// written by the map's own `waw_setperk` and cleared by `waw_unsetperk`
// (U/waw/_waw2bo2_compat.gsc:1383-1419, C/waw/_waw2bo2_compat.gsc:1990-2026).
//
// Row: null = not observed (no B1 marker at capture, or a v1-v7 save),
// [] = observed none, else the held emulated ids. Never mixed into `perks`:
// those reach setperk, which raises `Unknown perk` for these names.
//
// capture() is read-only. plan() decides the whole emulated replay before the
// first mutation and names every refusal; it never guesses:
//   R1 emulated-perk-drift:<id>          the live map does not treat the saved
//                                        id as emulated (waw_perk_emulated)
//   R2 emulated-perks-no-b2w-marker      saved ids, but no B1 marker live
//   R3 emulated-perk-vending-unresolved:<fn>:<id>
//                                        a step of the map's purchase tail (or
//                                        its routing predicate) does not resolve
//   R4 emulated-perk-not-carried:<id>    capture refusal: the live table holds
//                                        a perk the row cannot carry (the v7
//                                        failure mode, research §3.1 R4)
// A refusal replays no emulated perk at all (all or nothing, no mixed HUD).
// A v1-v7 save on a B2W map is the named omission `emulated-perks-unknown`.
//
// apply() replays through the map's own purchase tail, in its order:
// waw_setperk -> perk_hud_create -> thread perk_think
// (U/waw/_zombiemode_perks.gsc:646,661,666;
// C/waw/_zombiemode_perks_black_ops.gsc:244,256,258), resolved with
// getfunction. Never BO2 give_perk: it builds no WaW HUD entry, and the Iron
// Man suits destroy self.perk_hud[perk] for every held perk
// (U/waw/_iron_man_mk16.gsc:899-917). A perk the live table already holds is
// skipped (the machines' own guard, U/waw/_zombiemode_perks.gsc:576).
//
// The replay cannot be undone (the WaW perk_think only ends on a down, it has
// no `<perk>_stop`), so it runs in the irreversible phase of the restore, after
// the reversible readback (_savequit_generic::restore). Every B2W map resumes
// through that function (the ccube extension reuses it).
#include scripts\zm\_savequit_json;

compat_module() { return "maps/mp/waw/_waw2bo2_compat"; }

// B1 marker of the waw2bo2 layer (research/adapter-families-b2w-sample.md §5):
// set once by the compat init (U/waw/_waw2bo2_compat.gsc:16-19).
b2w_live()
{
    return isdefined(level.waw2bo2_compat_ready);
}

// Keys of the live table. waw_unsetperk writes undefined, which removes the
// key, so the keys are exactly the held emulated perks (research §3.1).
held(player)
{
    out = [];
    if (!isdefined(player) || !isdefined(player.waw2bo2_perks)) return out;
    keys = getarraykeys(player.waw2bo2_perks);
    for (i = 0; i < keys.size; i++) out[out.size] = keys[i];
    return out;
}

// --- capture -----------------------------------------------------------------

// The `emulated_perks` row. undefined + level.sq_error is R4: the save is
// refused rather than written without a paid perk.
capture(player)
{
    live = held(player);
    if (!b2w_live())
    {
        // Guard false: nothing is observed and the row stays null. A table that
        // is nevertheless non-empty would be lost by this save.
        if (live.size) return fail("capture: emulated-perk-not-carried:" + live[0]);
        return null_node();
    }
    out = arr();
    for (i = 0; i < live.size; i++)
    {
        if (!scripts\zm\_savequit_codec::text(str(live[i])) || !live[i].size)
            return fail("capture: emulated-perk-not-carried:" + live[i]);
        push(out, str(live[i]));
    }
    return out;
}

// --- plan --------------------------------------------------------------------

// Fills plan.emulated (records to replay) and plan.emulated_verify. Returns
// undefined only for a malformed row; refusals are named, never fatal.
plan(plan, state)
{
    plan.emulated = [];
    plan.emulated_saved = [];
    plan.emulated_verify = 0;
    node = at(state, "emulated_perks");
    if (!isdefined(node) || node.kind == "null")
    {
        // A v1-v7 save, or a v8 capture without the marker: unknown, named on
        // a B2W map, never inferred as empty.
        if (b2w_live()) scripts\zm\_savequit_generic::add_unsupported(plan, "emulated-perks-unknown");
        return plan;
    }
    if (!scripts\zm\_savequit_codec::valid("optional_ids", node))
        return scripts\zm\_savequit_restore::restore_fail("restore: bad emulated perks");
    saved = [];
    for (i = 0; i < node.items.size; i++) saved[saved.size] = node.items[i].value;
    if (!saved.size)
    {
        // Observed none: on a B2W map the live table must read back empty too.
        if (b2w_live()) plan.emulated_verify = 1;
        return plan;
    }
    // R2: the saved ids belong to a waw2bo2 layer the resumed map lacks.
    if (!b2w_live())
    {
        scripts\zm\_savequit_generic::add_unsupported(plan, "emulated-perks-no-b2w-marker");
        return plan;
    }
    compat = compat_module();
    emulated = getfunction(compat, "waw_perk_emulated");
    setperk = getfunction(compat, "waw_setperk");
    if (!isdefined(emulated))
        return refuse(plan, "emulated-perk-vending-unresolved:waw_perk_emulated:" + saved[0]);
    if (!isdefined(setperk))
        return refuse(plan, "emulated-perk-vending-unresolved:waw_setperk:" + saved[0]);
    records = [];
    refused = 0;
    for (i = 0; i < saved.size; i++)
    {
        id = saved[i];
        // R1: the map's own routing predicate (switch build U:1358-1381,
        // C:1965-1985; table build conv compat:2320-2323). False means
        // waw_setperk would hand the id to setperk -> `Unknown perk`.
        if (!level [[emulated]](id))
        {
            scripts\zm\_savequit_generic::add_unsupported(plan, "emulated-perk-drift:" + id);
            refused = 1;
            continue;
        }
        // R3: only a module proven present by a live trigger that sells the id
        // is looked up (a missing-module lookup is unmeasured on the guest).
        module = vending_module(id);
        if (!isdefined(module))
        {
            scripts\zm\_savequit_generic::add_unsupported(plan, "emulated-perk-vending-unresolved:vending:" + id);
            refused = 1;
            continue;
        }
        hud = getfunction(module, "perk_hud_create");
        if (!isdefined(hud))
        {
            scripts\zm\_savequit_generic::add_unsupported(plan, "emulated-perk-vending-unresolved:perk_hud_create:" + id);
            refused = 1;
            continue;
        }
        think = getfunction(module, "perk_think");
        if (!isdefined(think))
        {
            scripts\zm\_savequit_generic::add_unsupported(plan, "emulated-perk-vending-unresolved:perk_think:" + id);
            refused = 1;
            continue;
        }
        r = spawnstruct();
        r.id = id;
        r.setperk = setperk;
        r.hud = hud;
        r.think = think;
        records[records.size] = r;
    }
    if (refused) return plan;
    plan.emulated = records;
    plan.emulated_saved = saved;
    plan.emulated_verify = 1;
    return plan;
}

refuse(plan, key)
{
    scripts\zm\_savequit_generic::add_unsupported(plan, key);
    return plan;
}

// Module of the machine that sells `id` on the live map, by the targetname its
// own init scans (U/waw/_zombiemode_perks.gsc:16, C/waw/_zombiemode_perks_black_ops.gsc:14)
// and the perk its vending_trigger_think reads (`self.script_noteworthy`).
vending_module(id)
{
    if (sells("zombie_vending", id)) return "maps/mp/waw/_zombiemode_perks";
    if (sells("zombie_vending_black_ops", id)) return "maps/mp/waw/_zombiemode_perks_black_ops";
    return undefined;
}

sells(targetname, id)
{
    triggers = getentarray(targetname, "targetname");
    if (!isdefined(triggers)) return 0;
    for (i = 0; i < triggers.size; i++)
        if (isdefined(triggers[i].script_noteworthy) && triggers[i].script_noteworthy == id) return 1;
    return 0;
}

// --- apply and readback ------------------------------------------------------

// The map's purchase tail for each planned id it does not already hold.
// Returns the number of ids replayed.
apply(plan, player)
{
    if (!isdefined(plan.emulated) || !plan.emulated.size) return 0;
    live = held(player);
    count = 0;
    for (i = 0; i < plan.emulated.size; i++)
    {
        r = plan.emulated[i];
        id = r.id;
        // Never double a perk the map already granted after its load.
        if (scripts\zm\_savequit_ids::string_in(live, id)) continue;
        setperk = r.setperk;
        hud = r.hud;
        think = r.think;
        player [[setperk]](id);
        player [[hud]](id);
        player thread [[think]](id);
        count++;
    }
    scripts\zm\_savequit_restore::report_entry(plan.report, "emulated-perks");
    return count;
}

// "" when the live table reads back as planned, else the failed field. The
// engine readback must keep excluding every emulated name (research §3.1).
verify(plan, player)
{
    if (!isdefined(plan.emulated_verify) || !plan.emulated_verify) return "";
    live = held(player);
    if (live.size != plan.emulated_saved.size) return "emulated perk count";
    for (i = 0; i < plan.emulated_saved.size; i++)
        if (!scripts\zm\_savequit_ids::string_in(live, plan.emulated_saved[i])) return "emulated perk";
    engine = player getperks();
    for (i = 0; i < plan.emulated_saved.size; i++)
        if (scripts\zm\_savequit_ids::string_in(engine, plan.emulated_saved[i])) return "emulated perk in engine table";
    return "";
}
