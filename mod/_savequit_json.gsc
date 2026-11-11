// Small ASCII JSON tree. Numbers keep their lexeme: no float rounding in storage.
// All public failures return undefined and set level.sq_error (never PrintLine).
//
// fail() invariant: a script graph includes this file or _savequit_diag, never
// both. Both define fail() and the two return values are load-bearing: undefined
// here (store::raw() and locate() guard on `.size`), 0 in _savequit_diag (seam
// bodies `return fail( ... )`). Never mix the two families in one script or
// include list.
fail(message)
{
    level.sq_error = message;
    return undefined;
}

node(kind, value)
{
    n = spawnstruct();
    n.kind = kind;
    n.value = value;
    n.items = [];
    n.keys = [];
    return n;
}

at(n, key)
{
    if (!isdefined(n) || n.kind != "object") return undefined;
    for (i = 0; i < n.keys.size; i++)
        if (n.keys[i] == key) return n.items[i];
    return undefined;
}

put(n, key, value)
{
    for (i = 0; i < n.keys.size; i++)
    {
        if (n.keys[i] == key)
        {
            n.items[i] = value;
            return;
        }
    }
    n.keys[n.keys.size] = key;
    n.items[n.items.size] = value;
}

push(n, value) { n.items[n.items.size] = value; }
str(value) { return node("string", value); }
num(value) { return node("number", "" + value); }
boolean(value) { if (value) return node("bool", "true"); return node("bool", "false"); }
null_node() { return node("null", "null"); }
obj() { return node("object", ""); }
arr() { return node("array", ""); }

// Printable ASCII is the protocol's entire string domain.
printable() { return " !\"#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\\]^_`abcdefghijklmnopqrstuvwxyz{|}~"; }
// Unpadded URL-safe base64 alphabet (transport layer, _savequit_bytes).
b64_alphabet() { return "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"; }

// Character lookup tables (research/perf-audit.md P1). Built once per level in
// level.sq_lookup and self-tested before first use: string array keys must be
// exact (case-sensitive) on the VM for ord/hex/base64 to decode correctly. If
// the self-test fails, .ok stays 0, every caller takes the original linear
// scan, and one log line says so. The tables are pure memo: no save state.
char_tables()
{
    t = level.sq_lookup;
    if (isdefined(t)) return t;
    t = spawnstruct();
    alphabet = printable();
    o = [];
    for (i = 0; i < alphabet.size; i++) o[getsubstr(alphabet, i, i + 1)] = i + 32;
    hx = [];
    alphabet = "0123456789abcdef";
    for (i = 0; i < 16; i++) hx[getsubstr(alphabet, i, i + 1)] = i;
    alphabet = "ABCDEF";
    for (i = 0; i < 6; i++) hx[getsubstr(alphabet, i, i + 1)] = i + 10;
    b = [];
    alphabet = b64_alphabet();
    for (i = 0; i < 64; i++) b[getsubstr(alphabet, i, i + 1)] = i;
    t.ord = o;
    t.hex = hx;
    t.b64 = b;
    t.ok = lookup_selftest(t);
    if (!t.ok) logprint("sq_lookup_fallback linear scans\n");
    level.sq_lookup = t;
    return t;
}

// Every key reads back its own value and absent keys stay absent. A VM that
// folds case collides "A"/"a" in .ord and .b64 and fails here.
lookup_selftest(t)
{
    if (!isdefined(t) || !isdefined(t.ord) || !isdefined(t.hex) || !isdefined(t.b64)) return 0;
    alphabet = printable();
    for (i = 0; i < alphabet.size; i++)
        if (!same_int(t.ord[getsubstr(alphabet, i, i + 1)], i + 32)) return 0;
    alphabet = "0123456789abcdef";
    for (i = 0; i < 16; i++)
        if (!same_int(t.hex[getsubstr(alphabet, i, i + 1)], i)) return 0;
    alphabet = "ABCDEF";
    for (i = 0; i < 6; i++)
        if (!same_int(t.hex[getsubstr(alphabet, i, i + 1)], i + 10)) return 0;
    alphabet = b64_alphabet();
    for (i = 0; i < 64; i++)
        if (!same_int(t.b64[getsubstr(alphabet, i, i + 1)], i)) return 0;
    if (isdefined(t.ord["\t"]) || isdefined(t.ord["ab"])) return 0;
    if (isdefined(t.hex["g"]) || isdefined(t.hex["G"]) || isdefined(t.hex[" "])) return 0;
    if (isdefined(t.b64["+"]) || isdefined(t.b64["/"]) || isdefined(t.b64["="])) return 0;
    return 1;
}

same_int(v, want) { return isdefined(v) && v == want; }

ord(c)
{
    t = char_tables();
    if (t.ok)
    {
        v = t.ord[c];
        if (!isdefined(v)) return -1;
        return v;
    }
    return ord_linear(c);
}

ord_linear(c)
{
    alphabet = printable();
    for (i = 0; i < alphabet.size; i++)
        if (getsubstr(alphabet, i, i + 1) == c) return i + 32;
    return -1;
}

chr(code)
{
    if (code < 32 || code > 126) return fail("non-printable ASCII");
    return getsubstr(printable(), code - 32, code - 31);
}

// The save path's named refusal (research/save-bank-extension.md §4.3).
capacity_exceeded(budget) { return fail("payload exceeds bank capacity (" + budget + " bytes)"); }

// `budget`, when defined, bounds the result in characters. Escaping at most
// doubles a value, so only a value that could cross it pays a per-character check.
quote(value, budget)
{
    limit = -1;
    if (isdefined(budget) && value.size * 2 + 2 > budget) limit = budget - 1;
    out = "\"";
    for (i = 0; i < value.size; i++)
    {
        c = getsubstr(value, i, i + 1);
        if (ord(c) < 0) return fail("non-printable string");
        if (c == "\"" || c == "\\") out += "\\";
        out += c;
        if (limit >= 0 && out.size > limit) return capacity_exceeded(budget);
    }
    return out + "\"";
}

// Bounded serializer. The engine refuses a GSC string over 8191 characters
// (guest 2.3 Scr_EvalPlus 0x920ebc, a script error that killed the port in
// probe v1), so the save path passes `budget` (the bank capacity): every
// concatenation is checked before it happens, no string built here exceeds
// the budget, and an oversized tree is refused with the named capacity
// error. Without a budget the encoder is unbounded, as before.
encode(n, budget)
{
    if (!isdefined(n)) return fail("undefined JSON node");
    if (n.kind == "string") return quote(n.value, budget);
    if (n.kind == "number" || n.kind == "bool" || n.kind == "null") return n.value;
    out = "[";
    end = "]";
    if (n.kind == "object") { out = "{"; end = "}"; }
    for (i = 0; i < n.items.size; i++)
    {
        piece = "";
        if (i) piece = ",";
        if (n.kind == "object")
        {
            name = quote(n.keys[i], budget);
            if (!isdefined(name)) return undefined;
            piece += name + ":";
        }
        value = encode(n.items[i], budget);
        if (!isdefined(value)) return undefined;
        // +1 keeps room for the closing bracket.
        if (isdefined(budget) && out.size + piece.size + value.size + 1 > budget) return capacity_exceeded(budget);
        out += piece + value;
    }
    return out + end;
}

parse(text)
{
    p = spawnstruct();
    p.text = text;
    p.pos = 0;
    p.bad = 0;
    n = value(p, 0);
    space(p);
    if (p.bad || p.pos != text.size) return fail("malformed JSON");
    return n;
}

peek(p)
{
    if (p.pos >= p.text.size) return "";
    return getsubstr(p.text, p.pos, p.pos + 1);
}
space(p)
{
    while (p.pos < p.text.size && (peek(p) == " " || peek(p) == "\n" || peek(p) == "\r" || peek(p) == "\t")) p.pos++;
}

string_value(p)
{
    p.pos++;
    out = "";
    while (p.pos < p.text.size)
    {
        c = peek(p);
        p.pos++;
        if (c == "\"") return out;
        if (c == "\\")
        {
            c = peek(p);
            p.pos++;
            if (c == "u")
            {
                code = 0;
                for (j = 0; j < 4; j++)
                {
                    d = hex_digit(peek(p));
                    p.pos++;
                    if (d < 0) { p.bad = 1; return ""; }
                    code = code * 16 + d;
                }
                c = chr(code);
                if (!isdefined(c)) { p.bad = 1; return ""; }
            }
            else if (c != "\"" && c != "\\" && c != "/") { p.bad = 1; return ""; }
        }
        if (ord(c) < 0) { p.bad = 1; return ""; }
        out += c;
    }
    p.bad = 1;
    return "";
}

hex_digit(c)
{
    t = char_tables();
    if (t.ok)
    {
        v = t.hex[c];
        if (!isdefined(v)) return -1;
        return v;
    }
    return hex_digit_linear(c);
}

hex_digit_linear(c)
{
    alphabet = "0123456789abcdef";
    for (i = 0; i < 16; i++) if (getsubstr(alphabet, i, i + 1) == c) return i;
    alphabet = "ABCDEF";
    for (i = 0; i < 6; i++) if (getsubstr(alphabet, i, i + 1) == c) return i + 10;
    return -1;
}

digit(c) { return c.size == 1 && ord(c) >= 48 && ord(c) <= 57; }

value(p, depth)
{
    space(p);
    if (depth > 16 || p.pos >= p.text.size) { p.bad = 1; return undefined; }
    c = peek(p);
    if (c == "\"") return str(string_value(p));
    if (c == "{" || c == "[")
    {
        n = arr();
        end = "]";
        if (c == "{") { n = obj(); end = "}"; }
        p.pos++;
        space(p);
        if (peek(p) == end) { p.pos++; return n; }
        while (!p.bad)
        {
            key = "";
            if (n.kind == "object")
            {
                if (peek(p) != "\"") { p.bad = 1; break; }
                key = string_value(p);
                space(p);
                if (peek(p) != ":" || isdefined(at(n, key))) { p.bad = 1; break; }
                p.pos++;
            }
            child = value(p, depth + 1);
            if (!isdefined(child)) { p.bad = 1; break; }
            if (n.kind == "object") put(n, key, child);
            else push(n, child);
            space(p);
            c = peek(p);
            p.pos++;
            if (c == end) return n;
            if (c != ",") { p.bad = 1; break; }
            space(p);
        }
        return undefined;
    }
    literals = [];
    literals[0] = "true"; literals[1] = "false"; literals[2] = "null";
    for (i = 0; i < 3; i++)
    {
        token = literals[i];
        if (p.pos + token.size <= p.text.size && getsubstr(p.text, p.pos, p.pos + token.size) == token)
        {
            p.pos += token.size;
            if (i == 2) return node("null", token);
            return node("bool", token);
        }
    }
    start = p.pos;
    if (peek(p) == "-") p.pos++;
    if (peek(p) == "0") p.pos++;
    else
    {
        if (!digit(peek(p))) { p.bad = 1; return undefined; }
        while (digit(peek(p))) p.pos++;
    }
    if (peek(p) == ".")
    {
        p.pos++;
        if (!digit(peek(p))) p.bad = 1;
        while (digit(peek(p))) p.pos++;
    }
    if (peek(p) == "e" || peek(p) == "E")
    {
        p.pos++;
        if (peek(p) == "+" || peek(p) == "-") p.pos++;
        if (!digit(peek(p))) p.bad = 1;
        while (digit(peek(p))) p.pos++;
    }
    return node("number", getsubstr(p.text, start, p.pos));
}
