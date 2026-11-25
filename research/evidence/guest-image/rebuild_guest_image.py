#!/usr/bin/env python3
"""Rebuild the initialised data image of a T6Requiem guest ELF, offline.

The guest's builtin tables point at strings that live in .bss and are filled
at start-up by `ghidra_copy_image_data` (copy records, then pointer fixups).
A static reader that skips that step sees empty names. This script applies,
without executing the target: the R_AARCH64_P32_RELATIVE relocations, the copy
records and the fixups, then finds every 24-byte builtin row whose name is one
of the requested builtins and prints its handler with the handler's symbol.

Addresses are those read in the 2.4.1 guest (`ghidra_copy_image_data.part.0`
0x94afe4): records at 0x1100420 (12 B: dst, source offset, size), source base = GOT
word 0x121c2d4, end 0x1100420 + 0x87cfc (size 10 at nine fixed float
destinations is an x87 long double converted to a double: copied raw here, no
builtin row uses those); fixups at 0x118ba94 (16 B: dst offset, value, addend,
next base), first base 0x1488e50, until a zero next base. Other builds need
their own addresses.

    python3 research/evidence/guest-image/rebuild_guest_image.py <guest.elf> openfile fprintln ...
"""
import bisect
import struct
import subprocess
import sys

R_AARCH64_P32_RELATIVE = 183
RECORDS = 0x1100420
RECORDS_END = RECORDS + 0x87000 + 0xcfc
SOURCE_GOT = 0x121c2d4
FIXUPS = 0x118ba94
FIXUP_BASE = 0x1488e50


def u32(data, offset):
    return struct.unpack_from('<I', data, offset)[0]


def image(path):
    data = open(path, 'rb').read()
    assert data[:6] == b'\x7fELF\x01\x01'
    shoff = u32(data, 32)
    entsize, count = struct.unpack_from('<HH', data, 46)
    sections = [struct.unpack_from('<10I', data, shoff + i * entsize) for i in range(count)]
    top = max(s[3] + s[5] for s in sections if s[1] in (1, 8) and s[2] & 2)
    mem = bytearray(top + 0x1000)
    for s in sections:
        if s[2] & 2 and s[1] != 8:
            mem[s[3]:s[3] + s[5]] = data[s[4]:s[4] + s[5]]
    for s in sections:
        if s[1] == 4:
            for off in range(s[4], s[4] + s[5], s[9]):
                dst, info, add = struct.unpack_from('<IIi', data, off)
                if info == R_AARCH64_P32_RELATIVE:
                    struct.pack_into('<I', mem, dst, add & 0xffffffff)
    source = u32(mem, SOURCE_GOT)
    copied = 0
    for rec in range(RECORDS, RECORDS_END, 12):
        dst, off, size = struct.unpack_from('<III', mem, rec)
        if size == 0:
            continue
        mem[dst:dst + size] = mem[source + off:source + off + size]
        copied += 1
    fixed = 0
    cursor = FIXUPS
    base = FIXUP_BASE
    while base:
        dst_off, value, add, next_base = struct.unpack_from('<IIII', mem, cursor)
        struct.pack_into('<I', mem, (dst_off + base) & 0xffffffff, (value + add) & 0xffffffff)
        fixed += 1
        base = next_base
        cursor += 16
    return mem, copied, fixed


def symbols(path):
    rows = []
    for line in subprocess.check_output(['nm', '-n', '--defined-only', path], text=True).splitlines():
        parts = line.split(None, 2)
        if len(parts) == 3 and parts[1].lower() == 't':
            rows.append((int(parts[0], 16), parts[2]))
    return rows


def name_at(syms, address):
    index = bisect.bisect_right([a for a, _ in syms], address) - 1
    if index < 0:
        return '?'
    base, name = syms[index]
    return name if base == address else f'{name}+0x{address - base:x}'


def main(argv):
    path, wanted = argv[1], argv[2:]
    mem, copied, fixed = image(path)
    print(f'copy records applied: {copied}, fixups applied: {fixed}')
    syms = symbols(path)
    for name in wanted:
        needle = name.encode() + b'\0'
        strings = []
        start = 0
        while True:
            at = mem.find(needle, start)
            if at < 0:
                break
            if at == 0 or mem[at - 1] == 0:
                strings.append(at)
            start = at + 1
        hits = []
        targets = set(strings)
        for row in range(0, len(mem) - 24, 4):
            if u32(mem, row) in targets:
                words = struct.unpack_from('<6I', mem, row)
                if words[1] < 0x10000 and words[2] <= 16 and words[3] <= 16 and 0x100000 <= words[4] < 0xa90000:
                    hits.append((row, words))
        print(f'{name}: {len(strings)} string(s), {len(hits)} builtin row(s)')
        for row, words in hits:
            print(f'  row 0x{row:x} id 0x{words[1]:x} args {words[2]}..{words[3]} '
                  f'handler 0x{words[4]:x} {name_at(syms, words[4])}')


if __name__ == '__main__':
    main(sys.argv)
