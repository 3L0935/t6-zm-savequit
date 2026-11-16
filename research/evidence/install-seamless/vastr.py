#!/usr/bin/env python3
"""Print NUL-terminated strings at virtual addresses of an ELF32 file (PT_LOAD mapping)."""
import struct, sys

path = sys.argv[1]
data = open(path, "rb").read()
phoff = struct.unpack_from("<I", data, 0x1C)[0]
phentsize, phnum = struct.unpack_from("<HH", data, 0x2A)
loads = []
for i in range(phnum):
    p_type, p_offset, p_vaddr, _, p_filesz, _, _, _ = struct.unpack_from("<8I", data, phoff + i * phentsize)
    if p_type == 1:
        loads.append((p_vaddr, p_offset, p_filesz))

def va2off(va):
    for v, o, sz in loads:
        if v <= va < v + sz:
            return o + va - v
    return None

for a in sys.argv[2:]:
    va = int(a, 16)
    off = va2off(va)
    if off is None:
        print(f"{a}\t<unmapped>")
        continue
    end = data.index(b"\0", off)
    print(f"{a}\tfile+0x{off:x}\t{data[off:end]!r}")
