"""Read-only PE table extraction using bounds independently seen in resolvers.

Names describe behavior matches to guest symbols, not recovered PC debug names.
No guest name/ID join is used to select or label an individual PC row.
"""
import csv
import hashlib
import json
from pathlib import Path
import struct
import subprocess

ROOT = Path(__file__).resolve().parent
PC = Path('/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe')
data = PC.read_bytes()
u32 = lambda p: struct.unpack_from('<I', data, p)[0]
pe = u32(60)
section_table = pe + 24 + struct.unpack_from('<H', data, pe + 20)[0]
sections = [struct.unpack_from('<IIII', data, section_table + 40*i + 8)
            for i in range(struct.unpack_from('<H', data, pe + 6)[0])]
image_base = u32(pe + 24 + 28)
def offset(address):
    return next(raw + address - image_base - va for _, va, size, raw in sections
                if image_base + va <= address < image_base + va + size)
def string(address):
    start = offset(address)
    return data[start:data.index(0, start)].decode('ascii')

# base, bytes, resolver entry, behavioral table identity
TABLES = [
    (0xd42bc8, 0x1f50, 0x4ad040, 'functions'),
    (0xc6acc8, 0x14a0, 0x4eb070, 'common_functions'),
    (0xc7cc70, 0xa38, 0x50ff70, 'actor_methods'),
    (0xc6ca90, 0x210, 0x65df60, 'scriptent_methods'),
    (0xc6c168, 0x8e8, 0x473d00, 'common_methods'),
    (0xc6a0e8, 0x2b8, 0x495250, 'hud_methods'),
    (0xc68218, 0x1a10, 0x6f2db0, 'player_methods'),
    (0xd44b18, 0x1ad0, 0x85a440, 'builtin_methods'),
    (0xc6d0b0, 0xab0, 0x628ca0, 'vehicle_methods'),
    (0xc6aa00, 0x2b8, 0x5fec20, 'helicopter_methods'),
    (0xd3b038, 0x1770, 0x666590, 'client_functions'),
    (0xd3c838, 0x888, 0x670190, 'client_project_functions'),
    (0xc62c90, 0xf90, 0x539c40, 'client_methods'),
    (0xc63ca8, 0x450, 0x4a3a50, 'client_project_methods'),
]
rows = []
assembly = []
for base, size, resolver, label in TABLES:
    assembly.append(subprocess.check_output(
        ['objdump', '-d', '-Mintel', '--start-address='+hex(resolver),
         '--stop-address='+hex(resolver+0x110), str(PC)], text=True))
    for address in range(base, base+size, 24):
        words = struct.unpack_from('<6I', data, offset(address))
        name = string(words[0])
        assert name and all(32 <= ord(c) < 127 for c in name)
        assert 0x401000 <= words[4] < 0xb70000, (label, hex(address), words)
        rows.append(dict(table=label, entry=hex(address), name=name,
                         handler=hex(words[4]), words=[hex(w) for w in words]))
(ROOT/'pc-resolvers.asm').write_text('\n'.join(line.rstrip() for line in '\n'.join(assembly).splitlines())+'\n')
(ROOT/'pc-builtins.json').write_text(json.dumps(dict(
    path=str(PC), sha256=hashlib.sha256(data).hexdigest(), tables=[dict(
        table=t, base=hex(b), size=hex(s), count=s//24, resolver=hex(r))
        for b,s,r,t in TABLES], rows=rows), indent=2)+'\n')
with (ROOT/'pc-builtins.tsv').open('w') as stream:
    writer=csv.writer(stream, delimiter='\t', lineterminator='\n')
    writer.writerow(['table','entry','name','handler','builtin_id','min_args','max_args','flags'])
    for row in rows:
        w=row['words']
        writer.writerow([row['table'],row['entry'],row['name'],row['handler'],*w[1:4],w[5]])
print(len(rows), 'rows;', sum(s//24 for b,s,r,t in TABLES if not t.startswith('client')), 'server rows')
