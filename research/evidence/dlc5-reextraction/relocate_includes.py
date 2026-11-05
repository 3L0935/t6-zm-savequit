#!/usr/bin/env python3
"""Analysis COPY of a T6 PC v6 GSC buffer whose include table lies inside the
pre-code string pool: the table's 4*N bytes are appended at end of file, the
header include offset points there, and the vacated bytes become 0x00 (empty
strings). Code, strings, imports and exports are unchanged.
Usage: relocate_includes.py <in.gsc> <out.gsc>"""
import struct, sys
d = bytearray(open(sys.argv[1], "rb").read())
inc = struct.unpack_from("<I", d, 0x0c)[0]; n = d[0x3c]
cseg = struct.unpack_from("<I", d, 0x14)[0]
assert inc < cseg, "include table is not before cseg; nothing to relocate"
tab = bytes(d[inc:inc + 4 * n])
d[inc:inc + 4 * n] = b"\0" * (4 * n)
while len(d) % 4:
    d.append(0)
new = len(d); d += tab
struct.pack_into("<I", d, 0x0c, new)
open(sys.argv[2], "wb").write(d)
print("moved %d include entries 0x%x -> 0x%x" % (n, inc, new))
