#!/usr/bin/env python3
"""Prefix bisection: analysis COPY keeping only the first k exports in offset
order (table must already be sorted) and cseg_size ending at export k's start.
Prints gsc-tool disasm verdict per k. Usage: prefix.py <sorted.gsc> <gsc-tool> <work> k1 [k2 ...]"""
import os, struct, subprocess, sys
src, tool, work = sys.argv[1:4]
d0 = open(src, "rb").read()
eo = struct.unpack_from("<I", d0, 0x1c)[0]; n = struct.unpack_from("<H", d0, 0x34)[0]
cs = struct.unpack_from("<I", d0, 0x14)[0]; csz = struct.unpack_from("<I", d0, 0x2c)[0]
offs = [struct.unpack_from("<I", d0, eo + 12 * i + 4)[0] for i in range(n)]
assert offs == sorted(offs)
os.makedirs(work, exist_ok=True)
for k in map(int, sys.argv[4:]):
    d = bytearray(d0)
    struct.pack_into("<H", d, 0x34, k)
    struct.pack_into("<I", d, 0x2c, (offs[k] if k < n else cs + csz) - cs)
    f = os.path.join(work, os.path.basename(src)); open(f, "wb").write(d)
    p = subprocess.run([tool, "-m", "disasm", "-g", "t6", "-s", "pc", f], cwd=work, capture_output=True, text=True, timeout=60)
    o = (p.stdout + p.stderr).strip().splitlines()[-1]
    print(k, "ok" if p.returncode == 0 else o.split(" at /")[0])
