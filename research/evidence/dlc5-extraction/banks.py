from pathlib import Path
import struct,hashlib,json
root=Path('/home/elo/Downloads/Requiem_DLC5/mods/dlc5');out=Path('artifacts/dlc5/extraction-probe/banks');out.mkdir(exist_ok=True)
records=[]
for p in sorted(root.glob('*.sab*')):
 b=p.read_bytes();magic,version,es,cs,ds,count,deps,pad,size,eo,co=struct.unpack_from('<8I3Q',b)
 assert magic==0x23585532 and version==14 and es==20 and size==len(b)
 assert eo+count*es<=len(b) and co+count*cs<=len(b)
 entries=[]
 for i in range(count):
  aid,n,off,frames,rate,ch,loop,fmt=struct.unpack_from('<4I4B',b,eo+i*es)
  assert off+n<=len(b)
  payload=b[off:off+n]
  entries.append(dict(id=aid,size=n,offset=off,format=fmt,sha256=hashlib.sha256(payload).hexdigest(),head=payload[:8].hex(),gsc_magic=payload.startswith(bytes.fromhex('804753430d0a0006'))))
  if 'prototype' in p.name:
   dest=out/p.name;dest.mkdir(exist_ok=True);(dest/f'{i:05}_{aid:08x}.bin').write_bytes(payload)
 records.append(dict(file=str(p),sha256=hashlib.sha256(b).hexdigest(),count=count,entry_offset=eo,entries=entries))
 print(p.name,count,'formats',sorted(set(e['format'] for e in entries)),'script_magic',sum(e['gsc_magic'] for e in entries))
(out/'manifest.json').write_text(json.dumps(records,indent=2))
