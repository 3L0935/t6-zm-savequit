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
ord(c)
{
    alphabet = " !\"#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\\]^_`abcdefghijklmnopqrstuvwxyz{|}~";
    for (i = 0; i < alphabet.size; i++)
        if (getsubstr(alphabet, i, i + 1) == c) return i + 32;
    return -1;
}

chr(code)
{
    alphabet = " !\"#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\\]^_`abcdefghijklmnopqrstuvwxyz{|}~";
    if (code < 32 || code > 126) return fail("non-printable ASCII");
    return getsubstr(alphabet, code - 32, code - 31);
}

quote(value)
{
    out = "\"";
    for (i = 0; i < value.size; i++)
    {
        c = getsubstr(value, i, i + 1);
        if (ord(c) < 0) return fail("non-printable string");
        if (c == "\"" || c == "\\") out += "\\";
        out += c;
    }
    return out + "\"";
}

encode(n)
{
    if (!isdefined(n)) return fail("undefined JSON node");
    if (n.kind == "string") return quote(n.value);
    if (n.kind == "number" || n.kind == "bool" || n.kind == "null") return n.value;
    out = "[";
    end = "]";
    if (n.kind == "object") { out = "{"; end = "}"; }
    for (i = 0; i < n.items.size; i++)
    {
        if (i) out += ",";
        if (n.kind == "object") out += quote(n.keys[i]) + ":";
        value = encode(n.items[i]);
        if (!isdefined(value)) return undefined;
        out += value;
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
