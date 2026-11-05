#!/usr/bin/env python3
"""Analysis COPY keeping only exports [lo, hi) of an offset-sorted table; the
cseg end is cut at export hi's start (or kept when hi == count). Runs gsc-tool
disasm and decomp in <work>. Code, strings and imports are untouched.
Usage: subset.py <sorted.gsc> <gsc-tool> <work> <lo> <hi>"""
import os, shutil, struct, subprocess, sys
src, tool, work, lo, hi = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4]), int(sys.argv[5])
d = bytearray(open(src, "rb").read())
eo = struct.unpack_from("<I", d, 0x1c)[0]; n = struct.unpack_from("<H", d, 0x34)[0]
cs = struct.unpack_from("<I", d, 0x14)[0]; csz = struct.unpack_from("<I", d, 0x2c)[0]
ents = [bytes(d[eo + 12 * i: eo + 12 * i + 12]) for i in range(n)]
offs = [struct.unpack_from("<I", e, 4)[0] for e in ents]
assert offs == sorted(offs)
keep = ents[lo:hi]
d[eo:eo + 12 * n] = b"".join(keep) + b"\0" * 12 * (n - len(keep))
struct.pack_into("<H", d, 0x34, len(keep))
if hi < n:
    struct.pack_into("<I", d, 0x2c, offs[hi] - cs)
shutil.rmtree(work, ignore_errors=True); os.makedirs(work)
f = os.path.join(work, os.path.basename(src)); open(f, "wb").write(d)
for mode in ("disasm", "decomp"):
    p = subprocess.run([tool, "-m", mode, "-g", "t6", "-s", "pc", f], cwd=work, capture_output=True, text=True, timeout=120)
    print(os.path.basename(src), "[%d,%d)" % (lo, hi), mode, "ok" if p.returncode == 0 else ((p.stdout + p.stderr).strip().splitlines() or ["rc=%d" % p.returncode])[-1].split(" at /")[0])
