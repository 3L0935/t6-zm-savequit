#!/usr/bin/env python3
"""Write an analysis COPY of a T6 PC v6 GSC buffer whose export table entries
are permuted into ascending bytecode-offset order. Each 12-byte entry is moved
intact; no other byte changes. Usage: sortexports.py <in.gsc> <out.gsc>"""
import struct, sys
d = bytearray(open(sys.argv[1], "rb").read())
eo = struct.unpack_from("<I", d, 0x1c)[0]
n = struct.unpack_from("<H", d, 0x34)[0]
ents = [bytes(d[eo + 12 * i: eo + 12 * i + 12]) for i in range(n)]
srt = sorted(ents, key=lambda e: struct.unpack_from("<I", e, 4)[0])
d[eo:eo + 12 * n] = b"".join(srt)
open(sys.argv[2], "wb").write(d)
moved = sum(a != b for a, b in zip(ents, srt))
print(sys.argv[1], "entries", n, "moved", moved)
