"""Offline ELF32/AArch64 guest initialization reconstruction; never execute target."""
import struct, pathlib, hashlib, json, csv, subprocess
p=pathlib.Path('/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf'); b=p.read_bytes()
u=lambda data,off=0:struct.unpack_from('<I',data,off)[0]
assert b[:6]==b'\x7fELF\x01\x01'
shoff=u(b,32); ents,n=struct.unpack_from('<HH',b,46)
sections=[struct.unpack_from('<10I',b,shoff+i*ents) for i in range(n)]
mem=bytearray(0x5000000)
for s in sections:
 if s[2]&2 and s[1]!=8:mem[s[3]:s[3]+s[5]]=b[s[4]:s[4]+s[5]]
for s in sections:
 if s[1]==4:
  for off in range(s[4],s[4]+s[5],s[9]):
   dst,info,add=struct.unpack_from('<IIi',b,off)
   assert info==183,(hex(dst),info)
   struct.pack_into('<I',mem,dst,add&0xffffffff)
# ghidra_copy_image_data 0x1000280: 46357 copy records, then fixups until dst==0.
for i in range(46357):
 dst,off,size=struct.unpack_from('<III',mem,0x17e2598+12*i)
 mem[dst:dst+size]=mem[0x1231a10+off:0x1231a10+off+size]
for i in range(0x8f750//16):
 dst,off,base,add=struct.unpack_from('<IIII',mem,0x186bfd0+16*i)
 if not dst:break
 struct.pack_into('<I',mem,dst+off,(base+add)&0xffffffff)
def string(a):
 assert 0<a<len(mem),hex(a)
 return mem[a:mem.index(0,a)].decode('ascii')
def rows(base,size,stride,label,handler=16):
 result=[]
 for off in range(0,size,stride):
  vals=struct.unpack_from('<'+'I'*(stride//4),mem,base+off)
  result.append(dict(table=label,entry=hex(base+off),name=string(vals[0]),handler=hex(vals[handler//4]),words=[hex(x) for x in vals]))
 return result
r=rows(0x1ed8048,0x1f50,24,'functions')+rows(0x1d052b0,0x14a0,24,'common_functions')
pathlib.Path('research/evidence/guest-builtins.json').write_text(json.dumps(r,indent=2)+'\n')
pathlib.Path('/tmp/t6-guest-memory.bin').write_bytes(mem)
print('sha256',hashlib.sha256(b).hexdigest(),'functions',len(r))
for x in r:
 if any(t in x['name'] for t in ['file','dvar','save','json','array','string','print']):print(x)
extra=[]
for base,size,label in [(0x1c7ffa8,0x1770,'client_functions'),(0x1c826a8,0x888,'client_project_functions'),(0x30876b8,0xa38,'methods__00abaa60'),(0x30880f0,0x210,'methods__00ac9970'),(0x3088300,0x8e8,'methods__00acb048'),(0x3088be8,0x2b8,'methods__00acc670'),(0x3088ea0,0x1a10,'methods__00acc988'),(0x308a8b0,0x1ad0,'methods__00bd0608'),(0x37e1598,0xab0,'s_methods__00ac8ad8'),(0x37e2048,0x2b8,'s_methods__00acb940'),(0x1c81718,0xf90,'client_methods'),(0x1c82f30,0x450,'client_project_methods')]:
 extra+=rows(base,size,24,label)
pathlib.Path('research/evidence/guest-builtins.json').write_text(json.dumps(r+extra,indent=2)+'\n')
pl=[]
for base,size,label in [(0x17e1090,0x8c,'pluto_functions'),(0x17e1120,0x12c,'pluto_methods')]:
 for off in range(0,size,20):
  vs=struct.unpack_from('<5I',mem,base+off)
  if not vs[0]:continue
  pl.append(dict(table=label,entry=hex(base+off),name=string(vs[0]),server_handler=hex(vs[1]),client_handler=hex(vs[2]),min_args=vs[3],max_args=vs[4]))
pathlib.Path('research/evidence/guest-pluto-builtins.json').write_text(json.dumps(pl,indent=2)+'\n')
print('TOTAL',len(r+extra),'PLUTO',pl)
for base,size,stride,label in [(0x1e95888,0xc4,28,'entity'),(0x1ebb640,0x6a0,32,'client')]:
 fields=[]
 for off in range(0,size,stride):
  vs=struct.unpack_from('<'+'I'*(stride//4),mem,base+off)
  fields.append(dict(entry=hex(base+off),name=string(vs[0]) if vs[0] else '',offset=hex(vs[2]),words=[hex(x) for x in vs]))
 pathlib.Path('research/evidence/guest-'+label+'-fields.json').write_text(json.dumps(fields,indent=2)+'\n')
symbols={}
for line in subprocess.check_output(['nm','-S','-C',str(p)],text=True).splitlines():
 parts=line.split(' ',3)
 if len(parts)==4 and parts[2].lower()=='t':symbols.setdefault(int(parts[0],16),parts[3])
with pathlib.Path('research/evidence/guest-server-builtins.tsv').open('w') as f:
 writer=csv.writer(f,delimiter='\t',lineterminator='\n')
 writer.writerow(['table','entry','name','handler','handler_symbol','builtin_id','min_args','max_args','flags'])
 for row in r+extra:
  if row['table'].startswith('client'):continue
  vs=row['words']
  writer.writerow([row['table'],row['entry'],row['name'],row['handler'],
   symbols.get(int(row['handler'],16),'UNKNOWN'),vs[1],vs[2],vs[3],vs[5]])
