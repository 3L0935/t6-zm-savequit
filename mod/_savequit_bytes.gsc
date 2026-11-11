// Pure script SHA-256 and unpadded URL-safe base64; no engine hash/JSON API.
//
// 32-bit logical shift right of a signed VM int: shr(x, n) is
// (x >> n) & (0x7fffffff >> (n - 1)), and rotr(x, n) is shr(x, n) | (x << (32 - n)).
// sha256() inlines both with the masks precomputed per n (research/perf-audit.md
// P2): 2 -> 0x3fffffff, 3 -> 0x1fffffff, 6 -> 0x3ffffff, 7 -> 0x1ffffff,
// 10 -> 0x3fffff, 11 -> 0x1fffff, 13 -> 0x7ffff, 17 -> 0x7fff, 18 -> 0x3fff,
// 19 -> 0x1fff, 22 -> 0x3ff, 25 -> 0x7f.

hex32(x)
{
    alphabet = "0123456789abcdef";
    out = "";
    for (i = 7; i >= 0; i--)
    {
        d = (x >> (i * 4)) & 15;
        out += getsubstr(alphabet, d, d + 1);
    }
    return out;
}

sha256(text)
{
    bytes = [];
    for (i = 0; i < text.size; i++) bytes[i] = scripts\zm\_savequit_json::ord(getsubstr(text, i, i + 1));
    bytes[bytes.size] = 128;
    while (bytes.size % 64 != 56) bytes[bytes.size] = 0;
    for (i = 0; i < 4; i++) bytes[bytes.size] = 0;
    bits = text.size * 8;
    for (i = 3; i >= 0; i--) bytes[bytes.size] = (bits >> (i * 8)) & 255;
    h = initial();
    k = constants();
    for (offset = 0; offset < bytes.size; offset += 64)
    {
        w = [];
        for (i = 0; i < 16; i++)
        {
            j = offset + i * 4;
            w[i] = (bytes[j] << 24) | (bytes[j + 1] << 16) | (bytes[j + 2] << 8) | bytes[j + 3];
        }
        for (i = 16; i < 64; i++)
        {
            x = w[i - 15]; y = w[i - 2];
            s0 = (((x >> 7) & 0x1ffffff) | (x << 25)) ^ (((x >> 18) & 0x3fff) | (x << 14)) ^ ((x >> 3) & 0x1fffffff);
            s1 = (((y >> 17) & 0x7fff) | (y << 15)) ^ (((y >> 19) & 0x1fff) | (y << 13)) ^ ((y >> 10) & 0x3fffff);
            w[i] = (w[i - 16] + s0 + w[i - 7] + s1) & -1;
        }
        a = h[0]; b = h[1]; c = h[2]; d = h[3];
        e = h[4]; f = h[5]; g = h[6]; hh = h[7];
        for (i = 0; i < 64; i++)
        {
            s1 = (((e >> 6) & 0x3ffffff) | (e << 26)) ^ (((e >> 11) & 0x1fffff) | (e << 21)) ^ (((e >> 25) & 0x7f) | (e << 7));
            ch = (e & f) ^ ((~e) & g);
            t1 = (hh + s1 + ch + k[i] + w[i]) & -1;
            s0 = (((a >> 2) & 0x3fffffff) | (a << 30)) ^ (((a >> 13) & 0x7ffff) | (a << 19)) ^ (((a >> 22) & 0x3ff) | (a << 10));
            maj = (a & b) ^ (a & c) ^ (b & c);
            t2 = (s0 + maj) & -1;
            hh = g; g = f; f = e; e = (d + t1) & -1;
            d = c; c = b; b = a; a = (t1 + t2) & -1;
        }
        h[0] = (h[0] + a) & -1; h[1] = (h[1] + b) & -1;
        h[2] = (h[2] + c) & -1; h[3] = (h[3] + d) & -1;
        h[4] = (h[4] + e) & -1; h[5] = (h[5] + f) & -1;
        h[6] = (h[6] + g) & -1; h[7] = (h[7] + hh) & -1;
    }
    out = "";
    for (i = 0; i < 8; i++) out += hex32(h[i]);
    return out;
}

// Two lowercase nibbles per byte. ord() is -1 only outside printable ASCII,
// which the old hex32()-based form also turned into "ff"; keep that.
hex(text)
{
    digits = "0123456789abcdef";
    out = "";
    for (i = 0; i < text.size; i++)
    {
        n = scripts\zm\_savequit_json::ord(getsubstr(text, i, i + 1)) & 255;
        hi = n >> 4; lo = n & 15;
        out += getsubstr(digits, hi, hi + 1) + getsubstr(digits, lo, lo + 1);
    }
    return out;
}

unhex(text)
{
    if (text.size % 2) return scripts\zm\_savequit_json::fail("odd hex chunk");
    out = "";
    for (i = 0; i < text.size; i += 2)
    {
        a = scripts\zm\_savequit_json::hex_digit(getsubstr(text, i, i + 1));
        b = scripts\zm\_savequit_json::hex_digit(getsubstr(text, i + 1, i + 2));
        if (a < 0 || b < 0) return scripts\zm\_savequit_json::fail("invalid hex chunk");
        c = scripts\zm\_savequit_json::chr(a * 16 + b);
        if (!isdefined(c)) return undefined;
        out += c;
    }
    return out;
}

b64(text)
{
    alphabet = scripts\zm\_savequit_json::b64_alphabet();
    out = ""; acc = 0; bits = 0;
    for (i = 0; i < text.size; i++)
    {
        c = scripts\zm\_savequit_json::ord(getsubstr(text, i, i + 1));
        if (c < 0) return scripts\zm\_savequit_json::fail("invalid transport ASCII");
        acc = (acc << 8) | c; bits += 8;
        while (bits >= 6)
        {
            bits -= 6; d = (acc >> bits) & 63;
            out += getsubstr(alphabet, d, d + 1);
        }
        acc = acc & ((1 << bits) - 1);
    }
    if (bits) { d = (acc << (6 - bits)) & 63; out += getsubstr(alphabet, d, d + 1); }
    return out;
}

unb64(text)
{
    alphabet = scripts\zm\_savequit_json::b64_alphabet();
    tables = scripts\zm\_savequit_json::char_tables();
    out = ""; acc = 0; bits = 0;
    // The writer's cap (_savequit_store::value_cap): anything longer was never
    // written by us, and the engine would have cut it at 1023 characters.
    if (text.size > 1020 || text.size % 4 == 1) return scripts\zm\_savequit_json::fail("invalid token length");
    for (i = 0; i < text.size; i++)
    {
        c = getsubstr(text, i, i + 1); d = -1;
        if (tables.ok)
        {
            v = tables.b64[c];
            if (isdefined(v)) d = v;
        }
        else
        {
            for (j = 0; j < 64; j++) if (getsubstr(alphabet, j, j + 1) == c) { d = j; break; }
        }
        if (d < 0) return scripts\zm\_savequit_json::fail("invalid base64 token");
        acc = (acc << 6) | d; bits += 6;
        if (bits >= 8)
        {
            bits -= 8;
            c = scripts\zm\_savequit_json::chr((acc >> bits) & 255);
            if (!isdefined(c)) return undefined;
            out += c;
        }
        acc = acc & ((1 << bits) - 1);
    }
    if (acc) return scripts\zm\_savequit_json::fail("noncanonical base64 tail");
    return out;
}

initial()
{
    a = [];
    a[0] = 1779033703;
    a[1] = -1150833019;
    a[2] = 1013904242;
    a[3] = -1521486534;
    a[4] = 1359893119;
    a[5] = -1694144372;
    a[6] = 528734635;
    a[7] = 1541459225;
    return a;
}

constants()
{
    a = [];
    a[0] = 1116352408;
    a[1] = 1899447441;
    a[2] = -1245643825;
    a[3] = -373957723;
    a[4] = 961987163;
    a[5] = 1508970993;
    a[6] = -1841331548;
    a[7] = -1424204075;
    a[8] = -670586216;
    a[9] = 310598401;
    a[10] = 607225278;
    a[11] = 1426881987;
    a[12] = 1925078388;
    a[13] = -2132889090;
    a[14] = -1680079193;
    a[15] = -1046744716;
    a[16] = -459576895;
    a[17] = -272742522;
    a[18] = 264347078;
    a[19] = 604807628;
    a[20] = 770255983;
    a[21] = 1249150122;
    a[22] = 1555081692;
    a[23] = 1996064986;
    a[24] = -1740746414;
    a[25] = -1473132947;
    a[26] = -1341970488;
    a[27] = -1084653625;
    a[28] = -958395405;
    a[29] = -710438585;
    a[30] = 113926993;
    a[31] = 338241895;
    a[32] = 666307205;
    a[33] = 773529912;
    a[34] = 1294757372;
    a[35] = 1396182291;
    a[36] = 1695183700;
    a[37] = 1986661051;
    a[38] = -2117940946;
    a[39] = -1838011259;
    a[40] = -1564481375;
    a[41] = -1474664885;
    a[42] = -1035236496;
    a[43] = -949202525;
    a[44] = -778901479;
    a[45] = -694614492;
    a[46] = -200395387;
    a[47] = 275423344;
    a[48] = 430227734;
    a[49] = 506948616;
    a[50] = 659060556;
    a[51] = 883997877;
    a[52] = 958139571;
    a[53] = 1322822218;
    a[54] = 1537002063;
    a[55] = 1747873779;
    a[56] = 1955562222;
    a[57] = 2024104815;
    a[58] = -2067236844;
    a[59] = -1933114872;
    a[60] = -1866530822;
    a[61] = -1538233109;
    a[62] = -1090935817;
    a[63] = -965641998;
    return a;
}
