#!/usr/bin/env python3
"""Per-export isolation of a T6 PC v6 GSC buffer for gsc-tool disassembly.

For export i, writes a COPY whose export table holds only that export
(entry rewritten at slot 0, count 1) and whose cseg_size ends at that export's
end (next export start). Instruction bytes, strings, imports and fixups are
untouched. The copy is an analysis vehicle, never a game asset.
Usage: isolate.py <buffer.gsc> <gsc-tool> <workdir> <out.json>
"""
import json, os, re, shutil, struct, subprocess, sys
sys.path.insert(0, os.path.dirname(__file__))
from xref import parse  # noqa: E402

src, tool, work, outp = sys.argv[1:5]
data = open(src, "rb").read()
info = parse(data)
exp_off = struct.unpack_from("<I", data, 0x1c)[0]
cseg = struct.unpack_from("<I", data, 0x14)[0]
by_off = {}
for i in range(struct.unpack_from("<H", data, 0x34)[0]):
    by_off[struct.unpack_from("<I", data, exp_off + 12 * i + 4)[0]] = data[exp_off + 12 * i: exp_off + 12 * i + 12]
os.makedirs(work, exist_ok=True)
results = []
for e in info["exports"]:
    b = bytearray(data)
    b[exp_off:exp_off + 12] = by_off[e["offset"]]
    struct.pack_into("<H", b, 0x34, 1)
    if os.environ.get("ISOLATE_CSEG", "end") == "end":
        struct.pack_into("<I", b, 0x2c, e["end"] - cseg)
    d = os.path.join(work, e["name"]); shutil.rmtree(d, ignore_errors=True); os.makedirs(d)
    f = os.path.join(d, os.path.basename(src))
    open(f, "wb").write(b)
    r = {"name": e["name"], "offset": e["offset"], "size": e["end"] - e["offset"]}
    for mode in ("disasm", "decomp"):
        p = subprocess.run([tool, "-m", mode, "-g", "t6", "-s", "pc", f], cwd=d,
                           capture_output=True, text=True, timeout=60)
        log = (p.stdout + p.stderr).strip().splitlines()
        err = [l for l in log if "ERROR" in l or "map::at" in l or "exception" in l.lower()]
        r[mode] = "ok" if not err and p.returncode == 0 else ("fail: " + (err[0] if err else "rc=%d" % p.returncode))
    results.append(r)
json.dump(results, open(outp, "w"), indent=1)
for k in ("disasm", "decomp"):
    print(k, "ok=%d/%d" % (sum(r[k] == "ok" for r in results), len(results)))
for r in results:
    if r["disasm"] != "ok" or r["decomp"] != "ok":
        print(" ", r["name"], hex(r["offset"]), r["size"], "|", r["disasm"], "|", r["decomp"])
