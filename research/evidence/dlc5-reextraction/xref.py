#!/usr/bin/env python3
"""Rebuild per-export cross-references from a T6 PC v6 GSC buffer's header tables.

No instruction decoding: every fact comes from the include, string-fixup,
import, animtree and export tables. Each fixup/import reference is a code
offset; it is attributed to the export whose [start, next start) range holds
it. Usage: xref.py <buffer.gsc> <out.json>. Exits non-zero on any bound error.
"""
import json, struct, sys

MAGIC = bytes.fromhex("804753430d0a0006")


def cstr(d, o):
    return d[o:d.index(0, o)].decode("latin-1")


def parse(d):
    assert d[:8] == MAGIC, "not T6 PC v6"
    (crc, inc, anim, cseg, strfix, exp, imp, fix, prof, csize) = struct.unpack_from("<10I", d, 8)
    (name, nstr, nexp, nimp, nfix, nprof) = struct.unpack_from("<6H", d, 0x30)
    (ninc, nanim, flags) = struct.unpack_from("<3B", d, 0x3c)
    assert cseg + csize <= len(d) and prof <= len(d)
    hdr = dict(crc=crc, cseg=cseg, cseg_size=csize, size=len(d), name=cstr(d, name),
               counts=dict(strings=nstr, exports=nexp, imports=nimp, fixups=nfix,
                           includes=ninc, animtrees=nanim))
    includes = [cstr(d, struct.unpack_from("<I", d, inc + 4 * i)[0]) for i in range(ninc)]
    exports = []
    for i in range(nexp):
        _, code, nm, params, fl = struct.unpack_from("<IIHBB", d, exp + 12 * i)
        assert cseg <= code < cseg + csize, "export outside cseg"
        exports.append(dict(name=cstr(d, nm), offset=code, params=params, flags=fl))
    order = sorted(exports, key=lambda e: e["offset"])
    for a, b in zip(order, order[1:] + [None]):
        a["end"] = b["offset"] if b else cseg + csize
    refs = []  # (code offset, kind, value)
    p = strfix
    for _ in range(nstr):
        so, n, typ = struct.unpack_from("<HBB", d, p); p += 4
        s = cstr(d, so)
        for k in range(n):
            r = struct.unpack_from("<I", d, p + 4 * k)[0]
            assert cseg <= r < cseg + csize, "string ref outside cseg"
            refs.append((r, "str" if typ == 0 else "str%d" % typ, s))
        p += 4 * n
    assert p == fix, "string table does not end at fixup table (0x%x != 0x%x)" % (p, fix)
    p = imp
    for _ in range(nimp):
        nm, ns, n, params, fl = struct.unpack_from("<HHHBB", d, p); p += 8
        target = "%s::%s" % (cstr(d, ns), cstr(d, nm))
        for k in range(n):
            r = struct.unpack_from("<I", d, p + 4 * k)[0]
            assert cseg <= r < cseg + csize, "import ref outside cseg"
            refs.append((r, "call/%d/0x%02x" % (params, fl), target))
        p += 4 * n
    assert p == anim, "import table does not end at animtree table (0x%x != 0x%x)" % (p, anim)
    refs.sort()
    idx = 0
    for e in order:
        e["refs"] = []
        while idx < len(refs) and refs[idx][0] < e["end"]:
            r = refs[idx]
            if r[0] >= e["offset"]:
                e["refs"].append(dict(at=r[0] - e["offset"], kind=r[1], value=r[2]))
            idx += 1
    return dict(header=hdr, includes=includes, exports=order)


if __name__ == "__main__":
    data = open(sys.argv[1], "rb").read()
    out = parse(data)
    json.dump(out, open(sys.argv[2], "w"), indent=1)
    h = out["header"]
    print(sys.argv[1], h["counts"], "refs:", sum(len(e["refs"]) for e in out["exports"]))
