"""Offline reconstruction of the T6Requiem Beta 2.3 guest builtin tables.

Adapted from research/evidence/extract_guest_tables.py (2.1 guest). Constants are
read from the 2.3 ghidra_copy_image_data body (0x1007644): copy records at
0x183c2b8 (46357 x 12 bytes; size==10 means an x87 80-bit value converted to a
double), blob base = *(u32*)0x1956be8, fixups at 0x18c63f8 (16 bytes, until
dst==0). Table bases come from the ELF symbol table (functions, common_functions,
methods__*). Never executes the target.
"""
import struct, pathlib, hashlib, subprocess, sys

ELF = pathlib.Path('/home/elo/.hermes/evidence/t6requiem-2.3-apk/extracted/assets/guest/t6zm_guest.elf')
b = ELF.read_bytes()
u = lambda data, off=0: struct.unpack_from('<I', data, off)[0]
assert b[:6] == b'\x7fELF\x01\x01'
shoff = u(b, 32); ents, n = struct.unpack_from('<HH', b, 46)
sections = [struct.unpack_from('<10I', b, shoff + i * ents) for i in range(n)]
mem = bytearray(0x5000000)
for s in sections:
    if s[2] & 2 and s[1] != 8:
        mem[s[3]:s[3] + s[5]] = b[s[4]:s[4] + s[5]]
for s in sections:
    if s[1] == 4:
        for off in range(s[4], s[4] + s[5], s[9]):
            dst, info, add = struct.unpack_from('<IIi', b, off)
            assert info == 183, (hex(dst), info)
            struct.pack_into('<I', mem, dst, add & 0xffffffff)

blob = u(mem, 0x1956be8)
x87 = 0
for i in range(46357):
    dst, off, size = struct.unpack_from('<III', mem, 0x183c2b8 + 12 * i)
    src = blob + off
    if size == 10:
        # The native path converts an 80-bit x87 value to a double only when
        # ghidra_is_x87_value accepts it; otherwise it copies 10 raw bytes.
        # A 9-character NUL-terminated ASCII name (e.g. "setorigin") is a raw
        # copy; anything else is treated as x87 and skipped (not needed here).
        raw = bytes(mem[src:src + 10])
        if raw[9] == 0 and all(32 <= c < 127 for c in raw[:9]):
            mem[dst:dst + 10] = raw
        else:
            x87 += 1
        continue
    mem[dst:dst + size] = mem[src:src + size]
i = 0
while True:
    dst, off, base, add = struct.unpack_from('<IIII', mem, 0x18c63f8 + 16 * i)
    if not dst:
        break
    struct.pack_into('<I', mem, dst + off, (base + add) & 0xffffffff)
    i += 1

def string(a):
    if not (0 < a < len(mem)):
        return None
    try:
        return mem[a:mem.index(0, a)].decode('ascii')
    except UnicodeDecodeError:
        return None

syms = {}
sizes = {}
for line in subprocess.check_output(['nm', '-S', str(ELF)], text=True).splitlines():
    parts = line.split()
    if len(parts) == 4:
        syms[parts[3]] = int(parts[0], 16); sizes[parts[3]] = int(parts[1], 16)
names = {}
for line in subprocess.check_output(['nm', '-C', str(ELF)], text=True).splitlines():
    parts = line.split(' ', 2)
    if len(parts) == 3 and parts[1] in 'Tt':
        names.setdefault(int(parts[0], 16), parts[2])

print('# sha256', hashlib.sha256(b).hexdigest(), 'blob', hex(blob), 'x87 records skipped', x87, 'fixups', i)
print('table\tentry\tname\thandler\thandler_symbol\tbuiltin_id\tmin_args\tmax_args\tflags')
tables = ['functions', 'common_functions'] + sorted(k for k in syms if k.startswith('methods__') or k.startswith('s_methods__'))
for t in tables:
    base, size = syms[t], sizes.get(t, 0)
    for off in range(0, size, 24):
        name_p, bid, mn, mx, handler, flags = struct.unpack_from('<6I', mem, base + off)
        nm_ = string(name_p)
        if nm_ is None:
            continue
        print('\t'.join([t, hex(base + off), nm_, hex(handler), names.get(handler, '?'), hex(bid), hex(mn), hex(mx), hex(flags)]))
