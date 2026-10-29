"""Retain bounded native reader/snapshot bodies and guest direct-call graph.

Only statically encoded AArch64 BL and B-immediate edges are decoded. Indirect
calls, runtime patches and callbacks are not resolved. Never executes the game.
"""
from collections import deque
import bisect
import hashlib
import json
from pathlib import Path
import struct
import subprocess

OUT=Path(__file__).resolve().parent
GUEST=Path('/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf')
PC=Path('/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe')
symbols=[]
for line in subprocess.check_output(['nm','-S','-C',str(GUEST)],text=True).splitlines():
    p=line.split(' ',3)
    if len(p)==4 and p[2].lower()=='t':symbols.append((int(p[0],16),int(p[1],16),p[3]))
symbols.sort()
starts=[a for a,s,n in symbols]
start_set=set(starts)
def owner(address):
    i=bisect.bisect_right(starts,address)-1
    return symbols[i] if i>=0 and address<symbols[i][0]+symbols[i][1] else None

names=['G_PreLoadGame','VerifySaveGame','G_LoadGame','G_LoadMainState','G_LoadLevelState',
       'ReadEntity','G_ReadStruct','CG_SavePlayerState','CG_SaveWeaponState',
       'CG_ExtractTransPlayerState','MemFile_ReadData',
       'MemFile_WriteDataInternal','MemFile_WriteDataFlushInternal','XAnimLoadAnimInfo',
       'XAnimLoadAnimTree','FS_WriteFile','SaveMemory_CalculateChecksum',
       'LoadWeapons','Scr_LoadScoreInfo','Scr_LoadPre']
chosen=[x for x in symbols if x[2].split('(')[0] in names]
assembly=[]
for address,size,name in chosen:
    assembly.append(subprocess.check_output(['llvm-objdump','-d','--demangle',
        '--start-address='+hex(address),'--stop-address='+hex(address+size),str(GUEST)],text=True))
(OUT/'guest-reader-audit.asm').write_text('\n'.join(line.rstrip() for line in '\n'.join(assembly).splitlines())+'\n')
raw=GUEST.read_bytes()
edges={}
# ELF's executable .text identity was checked with readelf: offset == VA.
for address in range(0x18e000,0x18e000+0xfea960,4):
    word=struct.unpack_from('<I',raw,address)[0]
    if word&0xfc000000 not in (0x94000000,0x14000000):continue
    imm=word&0x3ffffff
    if imm&0x2000000:imm-=0x4000000
    target=address+4*imm
    source=owner(address)
    if source and target in start_set and target!=source[0]:
        edges.setdefault(source[0],[]).append((address,target))
def ident(address):
    value=owner(address)
    return dict(address=hex(address),symbol=value[2] if value else None)
def path_to(root,target):
    pending=deque([(root,[])])
    seen={root}
    while pending:
        source,path=pending.popleft()
        if source==target:return path
        for site,dst in edges.get(source,[]):
            if dst not in seen:
                seen.add(dst);pending.append((dst,path+[dict(site=hex(site),source=ident(source),target=ident(dst))]))
    return None
report=dict(sha256=hashlib.sha256(raw).hexdigest(),
            scope='AArch64 .text direct BL and B edges; no indirect edges',functions=[])
for address,size,name in chosen:
    report['functions'].append(dict(address=hex(address),size=hex(size),symbol=name,
        outgoing=[dict(site=hex(site),target=ident(dst)) for site,dst in edges.get(address,[])],
        incoming=[dict(site=hex(site),source=ident(src)) for src,es in edges.items()
                  for site,dst in es if dst==address],
        paths_to_write={hex(dst):path_to(address,dst) for dst in (0xddb3c4,0xddb188,0x8e2534)}))
(OUT/'guest-reader-graph.json').write_text(json.dumps(report,indent=2)+'\n')
ranges=[(0x6a8750,0x6a87a7),(0x6fb800,0x6fbab0),(0x7e1bc0,0x7e1cab),
        (0x839e00,0x839ed8),(0x83a2b0,0x83ac90),(0x6ab3a0,0x6ab482),
        (0x553ec0,0x553fa7),(0x6c7e40,0x6c7e7b),(0x486120,0x4861c0),
        (0x4f0460,0x4f04c0),(0x8387f0,0x838df0),(0x671220,0x67126d),
        (0x5f2070,0x5f2180),(0x67ef70,0x67efc0)]
assembly=[]
for start,end in ranges:
    assembly.append(subprocess.check_output(['objdump','-d','-Mintel',
        '--start-address='+hex(start),'--stop-address='+hex(end),str(PC)],text=True))
(OUT/'pc-reader-audit.asm').write_text('\n'.join(line.rstrip() for line in '\n'.join(assembly).splitlines())+'\n')
print(len(chosen),'guest functions;',len(ranges),'PC ranges')
for x in report['functions']:
    if x['symbol'].startswith(('G_LoadMainState','G_LoadLevelState','ReadEntity')):
        print(x['symbol'], {k:None if v is None else len(v) for k,v in x['paths_to_write'].items()})
