#include scripts\zm\_savequit_json;

// Public state representation: JSON object tree (see README). Sole field list
// remains _savequit_schema; fingerprint is calculated from it, never copied.
fingerprint(revision)
{
    if (!isdefined(revision)) revision = scripts\zm\_savequit_schema::version();
    if (!isdefined(level.sq_schema_fingerprints)) level.sq_schema_fingerprints = [];
    if (isdefined(level.sq_schema_fingerprints[revision])) return level.sq_schema_fingerprints[revision];
    rows = scripts\zm\_savequit_schema::fields(revision);
    table = arr();
    for (i = 0; i < rows.size; i++)
    {
        row = arr();
        push(row, str(rows[i].key)); push(row, str(rows[i].source));
        push(row, str(rows[i].type)); push(row, str(rows[i].fallback));
        push(table, row);
    }
    level.sq_schema_fingerprints[revision] = scripts\zm\_savequit_bytes::sha256(encode(table));
    return level.sq_schema_fingerprints[revision];
}

natural(n)
{
    if (!isdefined(n) || n.kind != "number") return 0;
    s = n.value;
    if (!s.size || s.size > 10) return 0;
    for (i = 0; i < s.size; i++) if (!digit(getsubstr(s, i, i + 1))) return 0;
    if (s.size > 1 && getsubstr(s, 0, 1) == "0") return 0;
    // Lexical bound avoids overflowing int() before validation.
    if (s.size == 10)
    {
        limit = "2147483647";
        for (i = 0; i < 10; i++)
        {
            a = ord(getsubstr(s, i, i + 1)); b = ord(getsubstr(limit, i, i + 1));
            if (a < b) break;
            if (a > b) return 0;
        }
    }
    return 1;
}

text(n)
{
    if (!isdefined(n) || n.kind != "string" || n.value.size > 128) return 0;
    for (i = 0; i < n.value.size; i++) if (ord(getsubstr(n.value, i, i + 1)) < 0) return 0;
    return 1;
}

// Compare decimal magnitude before any native float conversion. This accepts
// Python's full finite vector domain, including values rounding to FLT_MAX.
bounded_decimal(s)
{
    parsed = parse(s);
    if (!isdefined(parsed) || parsed.kind != "number") return 0;
    digits = ""; fractional = 0; after_dot = 0; exponent = 0;
    i = 0;
    if (getsubstr(s, 0, 1) == "-") i++;
    while (i < s.size)
    {
        c = getsubstr(s, i, i + 1);
        if (c == "e" || c == "E") break;
        if (c == ".") after_dot = 1;
        else
        {
            digits += c;
            if (after_dot) fractional++;
        }
        i++;
    }
    if (i < s.size)
    {
        i++; sign = 1;
        c = getsubstr(s, i, i + 1);
        if (c == "-") { sign = -1; i++; }
        else if (c == "+") i++;
        while (i < s.size)
        {
            // Saturation is enough for a payload bounded to 6016 bytes (it
            // stays exact below about 9960, research/storage.md §A.5).
            if (exponent < 10000) exponent = exponent * 10 + ord(getsubstr(s, i, i + 1)) - 48;
            i++;
        }
        exponent *= sign;
    }
    first = 0;
    while (first < digits.size && getsubstr(digits, first, first + 1) == "0") first++;
    if (first == digits.size) return 1;
    magnitude = digits.size - first + exponent - fractional;
    if (magnitude < 39) return 1;
    if (magnitude > 39) return 0;
    limit = "340282350000000000000000000000000000000";
    for (j = 0; j < digits.size - first || j < 39; j++)
    {
        a = 48; b = 48;
        if (first + j < digits.size) a = ord(getsubstr(digits, first + j, first + j + 1));
        if (j < 39) b = ord(getsubstr(limit, j, j + 1));
        if (a < b) return 1;
        if (a > b) return 0;
    }
    return 1;
}

valid(kind, n)
{
    if (!isdefined(n)) return 0;
    if (kind == "launch")
    {
        if (n.kind != "object" || n.keys.size != 3) return 0;
        asset = at(n, "asset"); mode = at(n, "mode"); location = at(n, "location");
        return text(asset) && asset.value.size && text(mode) && mode.value.size && text(location) && location.value.size;
    }
    if (kind == "optional_buildables") return scripts\zm\_savequit_buildables_format::valid(n);
    if (kind == "optional_deployed") return scripts\zm\_savequit_deployed_format::valid(n);
    if (kind == "optional_offhand") return scripts\zm\_savequit_offhand_format::valid(n);
    if (kind == "optional_natural") return n.kind == "null" || natural(n);
    if (kind == "natural") return natural(n);
    if (kind == "positive") return natural(n) && n.value != "0";
    if (kind == "text") return text(n);
    // null = not observed; else the `ids` rule (research/emulated-perks.md §4).
    if (kind == "optional_ids") return n.kind == "null" || valid("ids", n);
    // null = not an afterlife map, or a v6-v8 save; else an object whose exact
    // shape the Mob planner owns, so a malformed row is refused by its name
    // (refuse:prison-afterlife-bad-shape) instead of corrupting the whole
    // save (_savequit_prison_format::parse_afterlife).
    if (kind == "optional_afterlife") return n.kind == "null" || n.kind == "object";
    // null = a v6-v9 save; else the shape _savequit_pacing declares.
    if (kind == "optional_pacing") return scripts\zm\_savequit_pacing::valid(n);
    if (kind == "ids")
    {
        if (n.kind != "array") return 0;
        for (i = 0; i < n.items.size; i++)
        {
            if (!text(n.items[i]) || !n.items[i].value.size) return 0;
            for (j = 0; j < i; j++) if (n.items[j].value == n.items[i].value) return 0;
        }
        return 1;
    }
    if (kind == "map_state")
    {
        if (n.kind != "object") return 0;
        if (!n.keys.size) return 1;
        if (n.keys.size != 3) return 0;
        model = at(n, "model"); revision = at(n, "version"); data = at(n, "data");
        return text(model) && model.value.size && natural(revision) && revision.value != "0"
            && isdefined(data) && data.kind == "object";
    }
    if (kind == "flags")
    {
        if (n.kind != "object") return 0;
        for (i = 0; i < n.items.size; i++)
            if (!text(str(n.keys[i])) || !n.keys[i].size || n.items[i].kind != "bool") return 0;
        return 1;
    }
    if (kind == "vector3")
    {
        if (n.kind != "array" || n.items.size != 3) return 0;
        for (i = 0; i < 3; i++)
        {
            if (n.items[i].kind != "number") return 0;
            if (!bounded_decimal(n.items[i].value)) return 0;
        }
        return 1;
    }
    if (kind == "decimal")
    {
        if (n.kind != "number") return 0;
        if (getsubstr(n.value, 0, 1) == "-") return 0;
        return bounded_decimal(n.value);
    }
    if (kind == "weapons2" || kind == "weapons3")
    {
        count = 3;
        if (kind == "weapons2") count = 2;
        if (n.kind != "array" || n.items.size != count) return 0;
        for (i = 0; i < count; i++)
        {
            w = n.items[i];
            if (w.kind == "null") continue;
            if (w.kind != "object" || w.keys.size != 4) return 0;
            id = at(w, "id");
            if (!text(id) || !id.value.size || !natural(at(w, "clip")) || !natural(at(w, "reserve")) || !natural(at(w, "upgrade"))) return 0;
        }
        return 1;
    }
    return 0;
}

validate(state)
{
    rows = scripts\zm\_savequit_schema::fields();
    if (!isdefined(state) || state.kind != "object") return fail("missing/unexpected field");
    if (state.keys.size != rows.size) return fail("missing/unexpected field: " + state.keys.size + "/" + rows.size);
    for (i = 0; i < rows.size; i++)
        if (!valid(rows[i].type, at(state, rows[i].key))) return fail("invalid field: " + rows[i].key);
    return state;
}

serialize(state)
{
    if (!isdefined(validate(state))) return undefined;
    out = obj();
    put(out, "version", num(scripts\zm\_savequit_schema::version()));
    put(out, "schema", str(fingerprint()));
    fields = arr(); rows = scripts\zm\_savequit_schema::fields();
    for (i = 0; i < rows.size; i++)
    {
        pair = arr(); push(pair, str(rows[i].key)); push(pair, at(state, rows[i].key)); push(fields, pair);
    }
    put(out, "fields", fields);
    // Bounded by the bank capacity: an oversized state is refused here, by
    // name, before any string can reach the engine's 8191-character bound.
    return encode(out, scripts\zm\_savequit_store::capacity());
}

deserialize(payload)
{
    out = parse(payload);
    if (!isdefined(out) || out.kind != "object" || out.keys.size != 3) return fail("invalid envelope");
    version = at(out, "version"); schema = at(out, "schema"); fields = at(out, "fields");
    if (!natural(version) || !text(schema) || !compatible(int(version.value), schema.value)) return fail("incompatible version/schema");
    rows = scripts\zm\_savequit_schema::fields(int(version.value));
    if (!isdefined(fields) || fields.kind != "array" || fields.items.size != rows.size) return fail("invalid fields");
    state = obj();
    for (i = 0; i < rows.size; i++)
    {
        pair = fields.items[i];
        if (pair.kind != "array" || pair.items.size != 2 || pair.items[0].kind != "string" || pair.items[0].value != rows[i].key) return fail("missing/duplicate/reordered field");
        if (!valid(rows[i].type, pair.items[1])) return fail("invalid field: " + rows[i].key);
        put(state, rows[i].key, pair.items[1]);
    }
    if (int(version.value) == 1)
    {
        weapons = at(state, "weapons");
        if (!valid("weapons2", weapons)) return fail("invalid v1 weapons");
        push(weapons, null_node());
    }
    // Every revision registry is a prefix of the current one: fields added
    // after it (solo_*, buildables, deployed, launch, offhand, emulated_perks, afterlife, pacing) decode as unknown, never as an
    // inferred empty value.
    current = scripts\zm\_savequit_schema::fields();
    for (i = rows.size; i < current.size; i++) put(state, current[i].key, null_node());
    if (int(version.value) < 7) return state;
    return validate(state);
}

compatible(revision, schema)
{
    if (revision != 1 && revision != 2 && revision != 3 && revision != 4 && revision != 5 && revision != 6 && revision != 7 && revision != 8 && revision != 9 && revision != scripts\zm\_savequit_schema::version()) return 0;
    return schema == fingerprint(revision);
}
