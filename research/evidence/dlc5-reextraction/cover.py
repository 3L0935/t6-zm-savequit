#!/usr/bin/env python3
"""Cover all exports of an offset-sorted analysis copy with export ranges that
gsc-tool decompiles, by recursive halving (subset.py framing). Concatenates
the decompiled ranges in offset order into <out.gsc> (includes kept once) and
writes <out.gsc>.ranges.json. Single exports that still fail are listed and
skipped. Usage: cover.py <sorted.gsc> <gsc-tool> <work> <out.gsc>"""
import glob, json, os, shutil, struct, subprocess, sys
src, tool, work, outp = sys.argv[1:5]
d0 = open(src, "rb").read()
eo = struct.unpack_from("<I", d0, 0x1c)[0]; n = struct.unpack_from("<H", d0, 0x34)[0]
cs = struct.unpack_from("<I", d0, 0x14)[0]; csz = struct.unpack_from("<I", d0, 0x2c)[0]
ents = [bytes(d0[eo + 12 * i: eo + 12 * i + 12]) for i in range(n)]
offs = [struct.unpack_from("<I", e, 4)[0] for e in ents]
assert offs == sorted(offs)


def attempt(lo, hi):
    d = bytearray(d0)
    d[eo:eo + 12 * n] = b"".join(ents[lo:hi]) + b"\0" * 12 * (n - (hi - lo))
    struct.pack_into("<H", d, 0x34, hi - lo)
    if hi < n:
        struct.pack_into("<I", d, 0x2c, offs[hi] - cs)
    w = os.path.join(work, "%03d-%03d" % (lo, hi)); shutil.rmtree(w, ignore_errors=True); os.makedirs(w)
    f = os.path.join(w, os.path.basename(src)); open(f, "wb").write(d)
    p = subprocess.run([tool, "-m", "decomp", "-g", "t6", "-s", "pc", f], cwd=w, capture_output=True, text=True, timeout=120)
    out = glob.glob(os.path.join(w, "decompiled", "**", "*.gsc"), recursive=True)
    return out[0] if p.returncode == 0 and out else None


ok, bad = [], []
def solve(lo, hi):
    r = attempt(lo, hi)
    if r:
        ok.append((lo, hi, r)); return
    if hi - lo == 1:
        bad.append(lo); return
    mid = (lo + hi) // 2
    solve(lo, mid); solve(mid, hi)

solve(0, n)
ok.sort()
text, first = [], True
for lo, hi, f in ok:
    t = open(f, encoding="latin-1").read()
    if not first:
        t = "\n".join(l for l in t.splitlines() if not l.startswith("#include")) + "\n"
    text.append(t); first = False
open(outp, "w", encoding="latin-1").write("\n".join(text))
json.dump({"ranges": [[lo, hi] for lo, hi, _ in ok], "failed_single_exports": bad}, open(outp + ".ranges.json", "w"))
print(os.path.basename(src), "ranges", [(lo, hi) for lo, hi, _ in ok], "failed", bad)
