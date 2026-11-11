// The `craft` object: the ONE declaration, shared by every `_zm_craftables`
// map. Design: research/craftables-shared.md §7.1.
//
//   { "pieces": "<one letter per row piece, table order>",
//     "tables": "<one char per open row, table order>",
//     "<ext>":  <int> }
//
// `pieces` alphabet: F floor (spawned, not taken), H held (shared inventory),
// C crafted, N not spawned (a `late` row only, all five or none). A `none`
// table row is never C; a need_all row is all C or has no C. `tables`: per
// open row, the index of its open table in the ascending order of the table
// origins (`0`..open_tables-1), or `-` when the row is not crafted; two rows
// never share an index. `<ext>` is exactly the header's extension key, an
// integer in 0..ext_max. No other key, no null.
//
// The builder and the strict parser below are the only code that knows this
// shape; capture, plan, replay and the offline tests go through them. The
// object rides inside the map's own world model in the existing `power`
// envelope (no schema row, no fingerprint change).

alphabet() { return "FHCN"; }

// Number of letters of the table, and the first letter of each row.
offsets(rows)
{
    out = spawnstruct();
    out.start = [];
    total = 0;
    for (i = 0; i < rows.size; i++)
    {
        out.start[i] = total;
        total += scripts\zm\_savequit_craft_rows::list(rows[i].pieces).size;
    }
    out.total = total;
    return out;
}

// The letters of row i inside a full `pieces` string.
letters(pieces, rows, i)
{
    at = offsets(rows);
    n = scripts\zm\_savequit_craft_rows::list(rows[i].pieces).size;
    return getsubstr(pieces, at.start[i], at.start[i] + n);
}

// Count of `letter` in a string.
count(text, letter)
{
    n = 0;
    for (i = 0; i < text.size; i++)
        if (getsubstr(text, i, i + 1) == letter) n++;
    return n;
}

// Index of an open row among the open rows, -1 for any other row.
open_index(rows, i)
{
    if (rows[i].table != "open") return -1;
    n = 0;
    for (j = 0; j < i; j++)
        if (rows[j].table == "open") n++;
    return n;
}

open_count(rows)
{
    n = 0;
    for (i = 0; i < rows.size; i++)
        if (rows[i].table == "open") n++;
    return n;
}

// Builder. pieces/tables: strings already in table order; ext: int.
build(header, rows, pieces, tables, ext)
{
    out = scripts\zm\_savequit_json::obj();
    scripts\zm\_savequit_json::put(out, "pieces", scripts\zm\_savequit_json::str(pieces));
    scripts\zm\_savequit_json::put(out, "tables", scripts\zm\_savequit_json::str(tables));
    scripts\zm\_savequit_json::put(out, header.ext, scripts\zm\_savequit_json::num(ext));
    return out;
}

// Strict parser. Returns { pieces, tables, ext } or undefined with
// level.sq_error = "<tag>: refuse:craft-bad-shape:<rule>". Read-only.
parse(node, header, rows)
{
    if (!isdefined(node) || node.kind != "object") return bad(header, "object");
    if (node.keys.size != 3) return bad(header, "keys");
    pieces = scripts\zm\_savequit_json::at(node, "pieces");
    if (!isdefined(pieces) || pieces.kind != "string") return bad(header, "pieces");
    tables = scripts\zm\_savequit_json::at(node, "tables");
    if (!isdefined(tables) || tables.kind != "string") return bad(header, "tables");
    ext = scripts\zm\_savequit_json::at(node, header.ext);
    if (!isdefined(ext) || ext.kind != "number") return bad(header, header.ext);
    if (!scripts\zm\_savequit_codec::natural(ext)) return bad(header, header.ext);
    value = int(ext.value);
    if (value < 0 || value > header.ext_max) return bad(header, header.ext + " range");
    at = offsets(rows);
    if (pieces.value.size != at.total) return bad(header, "pieces length");
    for (i = 0; i < pieces.value.size; i++)
        if (!issubstr(alphabet(), getsubstr(pieces.value, i, i + 1))) return bad(header, "pieces alphabet");
    if (tables.value.size != open_count(rows)) return bad(header, "tables length");
    used = "";
    for (i = 0; i < rows.size; i++)
    {
        r = rows[i];
        mine = letters(pieces.value, rows, i);
        crafted = count(mine, "C");
        missing = count(mine, "N");
        if (missing && (!r.late || missing != mine.size)) return bad(header, "N " + r.name);
        if (r.table == "none" && crafted) return bad(header, "C " + r.name);
        if (r.need_all == 1 && crafted && crafted != mine.size) return bad(header, "partial " + r.name);
        k = open_index(rows, i);
        if (k < 0) continue;
        c = getsubstr(tables.value, k, k + 1);
        if (crafted != mine.size)
        {
            if (c != "-") return bad(header, "table without craft " + r.name);
            continue;
        }
        if (c == "-") return bad(header, "craft without table " + r.name);
        slot = table_value(c, header.open_tables);
        if (slot < 0) return bad(header, "table index " + r.name);
        if (issubstr(used, c)) return bad(header, "shared table " + r.name);
        used += c;
    }
    out = spawnstruct();
    out.pieces = pieces.value;
    out.tables = tables.value;
    out.ext = value;
    return out;
}

// The open-table index a char names, -1 when it is not one.
table_value(c, open_tables)
{
    for (i = 0; i < open_tables; i++)
        if (c == "" + i) return i;
    return -1;
}

bad(header, rule)
{
    level.sq_error = header.tag + ": refuse:craft-bad-shape:" + rule;
    return undefined;
}
