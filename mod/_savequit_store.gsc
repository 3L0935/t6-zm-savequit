#include scripts\zm\_savequit_json;

slots() { return 16; }
chunks() { return 8; }

// Bank layout 2 (research/save-bank-extension.md §4.2): a chunk is the base64url
// of "<generation>:" + up to slice() raw payload bytes, so a bank holds
// chunks() x slice() = 6016 bytes with the same 304 installer keys. Layout 1
// (no "layout" in the marker, every save written before it) is a JSON pair
// [generation, hex] of a 256-byte slice; it stays readable, never written.
layout() { return 2; }
slice() { return 752; }
legacy_slice() { return 256; }
capacity() { return 6016; }
// Engine setdvar keeps 1023 characters and drops the rest silently (guest 2.3
// CleanDvarValue 0x6428a4, PC 0x83cf3a). Our cap stays under it, on a
// multiple of 4: the worst layout-2 chunk token is 1018 characters.
value_cap() { return 1020; }
capacity_error() { return capacity_exceeded(capacity()); }

key(slot, suffix)
{
    if (slot < 0 || slot >= slots() || slot != int(slot)) return fail("invalid physical slot");
    prefix = "sq_slot";
    if (slot < 10) prefix += "0";
    return prefix + slot + "_" + suffix;
}

// The only engine IO sites. Every value is encoded, including slot identity.
// A platform that returns undefined for an undeclared dvar must not reach
// unb64() (it would fault on .size); report the missing installer instead.
raw(slot, suffix)
{
    text = getdvar(key(slot, suffix));
    if (!isdefined(text)) return fail("save keys not declared");
    return scripts\zm\_savequit_bytes::unb64(text);
}

json(slot, suffix)
{
    s = raw(slot, suffix);
    if (!isdefined(s)) return undefined;
    if (!s.size) return obj();
    return parse(s);
}

marker(slot)
{
    n = json(slot, "gen");
    if (!isdefined(n) || n.kind != "object") return fail("corrupt marker");
    return n;
}

number(n, name)
{
    v = at(n, name);
    if (!scripts\zm\_savequit_codec::natural(v)) return -1;
    return int(v.value);
}

string(n, name)
{
    v = at(n, name);
    if (!isdefined(v) || v.kind != "string") return "";
    return v.value;
}

map_valid(map)
{
    if (!map.size || map.size > 64) return 0;
    for (i = 0; i < map.size; i++)
    {
        c = ord(getsubstr(map, i, i + 1));
        if (c != 95 && !(c >= 48 && c <= 57) && !(c >= 65 && c <= 90) && !(c >= 97 && c <= 122)) return 0;
    }
    return 1;
}

// Length prefixes make the three components unambiguous even with underscores.
launch_key(launch)
{
    if (!scripts\zm\_savequit_codec::valid("launch", launch)) return fail("invalid launch identity");
    asset = string(launch, "asset"); mode = string(launch, "mode"); location = string(launch, "location");
    if (!map_valid(asset) || !map_valid(mode) || !map_valid(location)) return fail("invalid launch identity");
    id = "" + asset.size + "_" + asset + "_" + mode.size + "_" + mode + "_" + location.size + "_" + location;
    if (!map_valid(id)) return fail("launch identity exceeds slot key capacity");
    return id;
}

state_key(state)
{
    launch = at(state, "launch");
    id = launch_key(launch);
    if (!isdefined(id)) return undefined;
    if (string(state, "map") != string(launch, "asset")) return fail("payload identity mismatch");
    return id;
}

locate(map)
{
    if (!map_valid(map)) return fail("unsupported map key");
    for (i = 0; i < slots(); i++)
    {
        id = raw(i, "id");
        if (isdefined(id) && id == map) return i;
    }
    return -1;
}

live(head)
{
    return isdefined(head) && string(head, "state") == "committed" && number(head, "generation") >= 1;
}

reserved(slot)
{
    id = raw(slot, "id");
    if (!isdefined(id)) return 1;
    if (!id.size) return 0;
    h = marker(slot);
    if (!isdefined(h)) return 1;
    return string(h, "state") == "committed" || isdefined(at(h, "pending"));
}

read(map)
{
    slot = locate(map);
    if (!isdefined(slot) || slot < 0) return fail("no committed save");
    return read_slot(slot, map);
}

// Load gate: only the registry this build replays can be restored. A payload
// from an older revision still decodes for inspection (its missing fields are
// unknown, never an inferred empty value), but replaying it would half-apply a
// save, so the map-start gate must refuse it before the first mutation. The
// exceptions are v6, v7 and v8 (_savequit_schema::replayable): their missing
// rows (offhand, emulated_perks, afterlife) are named by the restore and left
// untouched.
read_restore(map)
{
    slot = locate(map);
    if (!isdefined(slot) || slot < 0) return fail("no committed save");
    h = marker(slot);
    if (!live(h)) return fail("no committed save");
    revision = number(h, "version");
    current = scripts\zm\_savequit_schema::version();
    if (!isdefined(revision)) return fail("save revision missing; start a fresh run");
    if (!scripts\zm\_savequit_schema::replayable(revision))
        return fail("save revision " + revision + " is not replayable by schema v" + current + "; start a fresh run");
    return read_slot(slot, map);
}

// Marker layout: absent is layout 1 (every v1-v8 save written before layout
// 2), 2 is the current writer. Anything else is refused by name, never guessed.
bank_layout(h)
{
    v = at(h, "layout");
    if (!isdefined(v)) return 1;
    if (scripts\zm\_savequit_codec::natural(v) && int(v.value) == layout()) return layout();
    return fail("unknown bank layout " + encode(v));
}

read_slot(slot, map)
{
    h = marker(slot);
    if (!live(h)) return fail("no committed save");
    generation = number(h, "generation"); bank = number(h, "bank"); count = number(h, "count");
    if (!scripts\zm\_savequit_codec::compatible(number(h, "version"), string(h, "schema")) || bank < 0 || bank > 1 || count < 1 || count > chunks()) return fail("invalid marker");
    shape = bank_layout(h);
    if (!isdefined(shape)) return undefined;
    payload = "";
    for (i = 0; i < count; i++)
    {
        if (shape == 1) part = layout1_chunk(slot, bank * chunks() + i, generation);
        else part = layout2_chunk(slot, bank * chunks() + i, generation, i == count - 1);
        if (!isdefined(part)) return undefined;
        payload += part;
    }
    if (scripts\zm\_savequit_bytes::sha256(payload) != string(h, "digest")) return fail("corrupt payload digest");
    state = scripts\zm\_savequit_codec::deserialize(payload);
    if (!isdefined(state)) return undefined;
    // Legacy map-only slots remain inspectable; never use them for an identity lookup.
    if (string(state, "map") == map) return state;
    id = state_key(state);
    if (!isdefined(id) || id != map) return fail("payload identity mismatch");
    return state;
}

// Layout 1: JSON [generation, "hex"] of at most 256 payload bytes.
layout1_chunk(slot, index, generation)
{
    pair = json(slot, "c" + index);
    if (!isdefined(pair) || pair.kind != "array" || pair.items.size != 2) return fail("missing/corrupt chunk");
    if (!scripts\zm\_savequit_codec::natural(pair.items[0]) || int(pair.items[0].value) != generation) return fail("mixed generation");
    if (pair.items[1].kind != "string" || pair.items[1].value.size > 2 * legacy_slice()) return fail("invalid chunk");
    return scripts\zm\_savequit_bytes::unhex(pair.items[1].value);
}

// Layout 2: "<generation>:" + the raw slice. Every chunk but the last carries
// exactly slice() bytes, so a lost or shortened middle chunk cannot pass.
layout2_chunk(slot, index, generation, last)
{
    text = raw(slot, "c" + index);
    if (!isdefined(text)) return undefined;
    colon = -1;
    for (j = 0; j < text.size && j < 11; j++)
        if (getsubstr(text, j, j + 1) == ":") { colon = j; break; }
    if (colon < 1) return fail("missing/corrupt chunk");
    if (!scripts\zm\_savequit_codec::natural(num(getsubstr(text, 0, colon))) || int(getsubstr(text, 0, colon)) != generation)
        return fail("mixed generation");
    part = getsubstr(text, colon + 1, text.size);
    if (!part.size || part.size > slice() || (!last && part.size != slice())) return fail("corrupt chunk");
    return part;
}

// Plans hold already encoded values: all sizes checked before the first setdvar.
// A plain array passed to a function is not reliably shared on the T6Requiem VM
// (measured 2026-10-29), so the builder carries it in a struct and returns the
// array for read-only application.
new_plan()
{
    plan = spawnstruct();
    plan.rows = [];
    return plan;
}

append(plan, slot, suffix, value)
{
    if (isdefined(level.sq_profile)) start = gettime();
    profile("encode_b64_before");
    token = scripts\zm\_savequit_bytes::b64(value);
    profile("encode_b64_after");
    if (isdefined(level.sq_profile)) level.sq_profile.encode_ms += gettime() - start;
    if (!isdefined(token) || token.size > value_cap()) return fail("value exceeds declared capacity");
    row = spawnstruct(); row.key = key(slot, suffix); row.value = token;
    plan.rows[plan.rows.size] = row;
    return 1;
}

profile(phase)
{
    if (isdefined(level.sq_profile) && level.sq_profile.logging)
        logprint("SQPROF " + phase + " " + gettime() + "\n");
}

apply(rows)
{
    for (i = 0; i < rows.size; i++)
    {
        profile("write_" + rows[i].key + "_before");
        setdvar(rows[i].key, rows[i].value);
        profile("write_" + rows[i].key + "_after");
    }
    return 1;
}

clear_plan(slot)
{
    plan = new_plan();
    append(plan, slot, "gen", "{\"state\":\"dead\",\"generation\":0}");
    for (i = 0; i < 2 * chunks(); i++) append(plan, slot, "c" + i, "");
    append(plan, slot, "meta", ""); append(plan, slot, "id", "");
    return plan.rows;
}

destroy(map)
{
    slot = locate(map);
    if (!isdefined(slot)) return undefined;
    if (slot >= 0) apply(clear_plan(slot));
    return 1;
}

metadata(state, generation)
{
    out = obj();
    put(out, "map", at(state, "map")); put(out, "key", str(state_key(state))); put(out, "round", at(state, "round"));
    put(out, "timestamp", at(state, "timestamp")); put(out, "character", at(state, "character"));
    put(out, "generation", num(generation));
    return out;
}

// Repair before eviction: corrupt indexes cannot hide live slots.
rebuild()
{
    for (slot = 0; slot < slots(); slot++)
    {
        map = raw(slot, "id");
        if (isdefined(map) && !map.size) continue;
        if (!isdefined(map) || !map_valid(map))
        {
            fail("unloadable identity buried"); apply(clear_plan(slot)); continue;
        }
        if (!reserved(slot)) { apply(clear_plan(slot)); continue; }
        h = marker(slot);
        if (!isdefined(h)) { fail("unloadable slot buried: " + map); apply(clear_plan(slot)); continue; }
        if (!live(h)) continue;
        // Preserve pre-v6 payloads; they cannot provide a launch key.
        if (!scripts\zm\_savequit_schema::replayable(number(h, "version"))) continue;
        state = read_slot(slot, map);
        if (!isdefined(state))
        {
            fail("unloadable slot buried: " + map); apply(clear_plan(slot)); continue;
        }
        indexes = obj();
        put(indexes, "" + number(h, "bank"), metadata(state, number(h, "generation")));
        plan = new_plan();
        if (!isdefined(append(plan, slot, "meta", encode(indexes)))) return undefined;
        apply(plan.rows);
    }
    return 1;
}

// Optional publication clock, separate from the unchanged v1 payload schema.
// Legacy markers rank before clocked markers; their timestamps only break ties.
order(head)
{
    if (!isdefined(at(head, "order"))) return 0;
    return number(head, "order");
}

next_order()
{
    maximum = 0;
    for (i = 0; i < slots(); i++)
    {
        // Empty identities cannot retain a save; interrupted clears may leave
        // arbitrary marker bytes behind. Occupied unreadable markers refuse:
        // their publication order cannot safely be inferred or skipped.
        id = raw(i, "id");
        if (!isdefined(id)) return undefined;
        if (!id.size) continue;
        h = marker(i);
        if (!isdefined(h)) return undefined;
        n = order(h);
        if (n < 0) return fail("invalid save clock");
        if (n > maximum) maximum = n;
        pending = at(h, "pending");
        if (!isdefined(pending)) continue;
        n = order(pending);
        if (n < 0) return fail("invalid pending clock");
        if (n > maximum) maximum = n;
    }
    if (maximum == 2147483647) return fail("save clock exhausted");
    return maximum + 1;
}

allocate(map)
{
    found = locate(map);
    if (!isdefined(found) || found >= 0) return found;
    for (i = 0; i < slots(); i++) if (!reserved(i)) return i;
    if (!isdefined(rebuild())) return undefined;
    for (i = 0; i < slots(); i++) if (!reserved(i)) return i;
    oldest = -1; timestamp = 2147483647; oldest_order = 2147483647;
    for (i = 0; i < slots(); i++)
    {
        h = marker(i);
        if (!live(h)) continue;
        indexes = json(i, "meta"); meta = at(indexes, "" + number(h, "bank"));
        stamp = number(meta, "timestamp");
        rank = order(h);
        if (rank < 0) return fail("invalid save clock");
        if (stamp >= 0 && (oldest < 0 || rank < oldest_order || (rank == oldest_order && stamp < timestamp)))
        { oldest = i; timestamp = stamp; oldest_order = rank; }
    }
    if (oldest < 0) return fail("no slot available and no live save to bury");
    return oldest;
}

plan(state, pending)
{
    if (isdefined(level.sq_profile)) start = gettime();
    profile("json_before");
    payload = scripts\zm\_savequit_codec::serialize(state);
    profile("json_after");
    if (isdefined(level.sq_profile)) level.sq_profile.json_ms = gettime() - start;
    // serialize() already refused anything over capacity() before building it
    // (bounded encoder); this second check keeps the bank bound local.
    if (!isdefined(payload)) return undefined;
    if (payload.size > capacity()) return capacity_error();
    map = state_key(state);
    if (!isdefined(map)) return undefined;
    clock = next_order();
    if (!isdefined(clock)) return undefined;
    slot = allocate(map);
    if (!isdefined(slot)) return undefined;
    id = raw(slot, "id");
    if (!isdefined(id)) return undefined;
    old = obj();
    if (id.size) old = marker(slot);
    if (!isdefined(old)) return undefined;
    same = id == map;
    generation = number(old, "generation");
    if (generation < 0) generation = 0;
    previous_pending = number(old, "pending_generation");
    if (previous_pending > generation) generation = previous_pending;
    if (generation == 2147483647) return fail("generation exhausted");
    generation++;
    bank = 0;
    if (same && number(old, "bank") >= 0) bank = 1 - number(old, "bank");
    if (bank < 0 || bank > 1) return fail("invalid old bank");
    count = int((payload.size + slice() - 1) / slice());
    if (isdefined(level.sq_profile))
    {
        level.sq_profile.payload_bytes = payload.size;
        level.sq_profile.chunks = count;
        level.sq_profile.payload = payload;
        level.sq_profile.map = map;
        level.sq_profile.identical = -1;
        if (isdefined(level.sq_profile_previous) && level.sq_profile_previous.map == map)
        {
            previous = level.sq_profile_previous.payload;
            level.sq_profile.identical = 0;
            for (j = 0; j < count; j++)
            {
                first = j * slice(); last = first + slice();
                if (last > payload.size) last = payload.size;
                prior_last = first + slice();
                if (prior_last > previous.size) prior_last = previous.size;
                if (first < previous.size && getsubstr(payload, first, last) == getsubstr(previous, first, prior_last)) level.sq_profile.identical++;
            }
        }
    }
    h = obj(); status = "committed";
    if (pending) status = "pending";
    put(h, "state", str(status)); put(h, "version", num(scripts\zm\_savequit_schema::version()));
    put(h, "schema", str(scripts\zm\_savequit_codec::fingerprint())); put(h, "generation", num(generation));
    put(h, "order", num(clock));
    put(h, "bank", num(bank)); put(h, "count", num(count)); put(h, "layout", num(layout()));
    put(h, "digest", str(scripts\zm\_savequit_bytes::sha256(payload)));
    indexes = obj();
    if (same)
    {
        candidate = json(slot, "meta");
        if (isdefined(candidate) && candidate.kind == "object") indexes = candidate;
    }
    put(indexes, "" + bank, metadata(state, generation));
    writes = new_plan();
    if (!same && raw(slot, "id") != "") writes.rows = clear_plan(slot);
    for (i = 0; i < chunks(); i++)
    {
        chunk_value = "";
        if (i < count)
        {
            end = (i + 1) * slice();
            if (end > payload.size) end = payload.size;
            if (isdefined(level.sq_profile)) start_chunk = gettime();
            profile("encode_chunk_before");
            chunk_value = "" + generation + ":" + getsubstr(payload, i * slice(), end);
            profile("encode_chunk_after");
            if (isdefined(level.sq_profile)) level.sq_profile.encode_ms += gettime() - start_chunk;
        }
        if (!isdefined(append(writes, slot, "c" + (bank * chunks() + i), chunk_value))) return undefined;
    }
    if (!isdefined(append(writes, slot, "id", map))) return undefined;
    if (!isdefined(append(writes, slot, "meta", encode(indexes)))) return undefined;
    if (pending)
    {
        wrapper = obj();
        if (same) wrapper = old;
        put(wrapper, "pending", h); put(wrapper, "pending_generation", num(generation)); h = wrapper;
    }
    if (!isdefined(append(writes, slot, "gen", encode(h)))) return undefined;
    return writes.rows;
}

write(state, pending)
{
    level.sq_error = "";
    if (isdefined(level.sq_profile)) start_plan = gettime();
    profile("plan_before");
    writes = plan(state, pending);
    profile("plan_after");
    if (isdefined(level.sq_profile)) level.sq_profile.plan_ms = gettime() - start_plan;
    if (!isdefined(writes)) return undefined;
    if (isdefined(level.sq_profile)) start = gettime();
    profile("write_before");
    result = apply(writes);
    profile("write_after");
    if (isdefined(level.sq_profile))
    {
        level.sq_profile.write_ms = gettime() - start;
        level.sq_profile.keys = writes.size;
        level.sq_profile.stored_bytes = 0;
        for (i = 0; i < writes.size; i++) level.sq_profile.stored_bytes += writes[i].value.size;
    }
    return result;
}

// Timings use the engine clock; validate its resolution against wall time before
// treating a zero as evidence that a synchronous phase was free.
publish_profile()
{
    p = level.sq_profile;
    setdvar("sq_diag_capture_ms", "" + p.capture_ms);
    setdvar("sq_diag_json_ms", "" + p.json_ms);
    setdvar("sq_diag_plan_ms", "" + p.plan_ms);
    setdvar("sq_diag_encode_ms", "" + p.encode_ms);
    setdvar("sq_diag_write_ms", "" + p.write_ms);
    setdvar("sq_diag_flush_ms", "" + p.flush_ms);
    setdvar("sq_diag_chunks", "" + p.chunks);
    setdvar("sq_diag_identical", "" + p.identical);
    level.sq_profile_previous = spawnstruct();
    level.sq_profile_previous.map = p.map;
    level.sq_profile_previous.payload = p.payload;
    setdvar("sq_diag_keys", "" + p.keys);
    setdvar("sq_diag_payload_bytes", "" + p.payload_bytes);
    setdvar("sq_diag_stored_bytes", "" + p.stored_bytes);
}

// Promotion requires the fresh round-two state, never relabels round-one data.
promote(state) { return write(state, 0); }

discard_pending(map)
{
    slot = locate(map);
    if (!isdefined(slot)) return undefined;
    if (slot < 0) return 1;
    old = marker(slot);
    if (!isdefined(old)) return undefined;
    if (!live(old)) return destroy(map);
    clean = obj();
    for (i = 0; i < old.keys.size; i++)
        if (old.keys[i] != "pending" && old.keys[i] != "pending_generation") put(clean, old.keys[i], old.items[i]);
    writes = new_plan();
    if (!isdefined(append(writes, slot, "gen", encode(clean)))) return undefined;
    pending = at(old, "pending");
    if (isdefined(pending))
    {
        bank = number(pending, "bank");
        if (bank < 0 || bank > 1 || bank == number(old, "bank")) return fail("invalid pending bank");
        for (i = 0; i < chunks(); i++) append(writes, slot, "c" + (bank * chunks() + i), "");
    }
    return apply(writes.rows);
}

// Optional installed-map list is an array of strings; undefined means repair only.
prune(installed)
{
    if (!isdefined(rebuild())) return undefined;
    if (!isdefined(installed)) return 1;
    for (slot = 0; slot < slots(); slot++)
    {
        map = raw(slot, "id");
        if (!isdefined(map) || !map.size || !live(marker(slot))) continue;
        found = 0;
        for (i = 0; i < installed.size; i++) if (installed[i] == string(at(json(slot, "meta"), "" + number(marker(slot), "bank")), "map")) found = 1;
        if (!found) apply(clear_plan(slot));
    }
    return 1;
}
