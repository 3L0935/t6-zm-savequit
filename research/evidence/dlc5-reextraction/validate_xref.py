#!/usr/bin/env python3
"""Check xref.py attribution against a decompiled source: every string and
imported function name attributed to export F must occur inside F's body.
Usage: validate_xref.py <xref.json> <source.gsc>"""
import json, re, sys

x = json.load(open(sys.argv[1]))
src = open(sys.argv[2], encoding="latin-1").read()
heads = [(m.start(), m.group(1).lower()) for m in re.finditer(r"^(\w+)\([^\n]*\)\s*\n\{", src, re.M)]
bodies = {}
for (s, n), nxt in zip(heads, heads[1:] + [(len(src), None)]):
    bodies[n] = src[s:nxt[0]].lower()
tot = ok = 0; miss = []
for e in x["exports"]:
    b = bodies.get(e["name"].lower())
    if b is None:
        miss.append(("no-body", e["name"])); continue
    for r in e["refs"]:
        v = r["value"].lower()
        needle = v.split("::")[-1] if r["kind"].startswith("call") else v
        tot += 1
        if needle in b:
            ok += 1
        else:
            miss.append((e["name"], r["kind"], r["value"]))
print(sys.argv[1], "refs=%d matched=%d exports=%d bodies=%d" % (tot, ok, len(x["exports"]), len(bodies)))
for m in miss[:8]:
    print("  miss", m)
