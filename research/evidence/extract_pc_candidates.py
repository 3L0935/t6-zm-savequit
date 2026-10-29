import pathlib,struct,json
p=pathlib.Path('/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe');b=p.read_bytes();u=lambda o:struct.unpack_from('<I',b,o)[0]
pe=u(60);ns=struct.unpack_from('<H',b,pe+6)[0];os=struct.unpack_from('<H',b,pe+20)[0];base=u(pe+24+28);secs=[]
for i in range(ns):
 o=pe+24+os+i*40;vs,va,sz,raw=struct.unpack_from('<IIII',b,o+8);secs.append((base+va,sz,raw))
def addr(o):
 return next((v+o-r for v,s,r in secs if r<=o<r+s),None)
def offset(a):
 return next((r+a-v for v,s,r in secs if v<=a<v+s),None)
for name in ['openfile','closefile','fprintln','fprintfields','setdvar','setsaveddvar','setlocalprofilevar']:
 start=0
 while True:
  off=b.find(name.encode()+b'\0',start)
  if off<0:break
  start=off+1;a=addr(off)
  if a is None:continue
  pat=struct.pack('<I',a);pos=0
  while True:
   j=b.find(pat,pos)
   if j<0:break
   pos=j+1
   if j%4==0:print(name,'string',hex(a),'ref',hex(addr(j) or 0),'words',*[hex(u(j+k)) for k in range(0,28,4)])
for name in ['score','kills','downs','headshots']:
 pat=name.encode()+b'\0';start=0
 while (start:=b.find(pat,start))>=0:
  a=addr(start);start+=1
  if not a:continue
  needle=struct.pack('<I',a);j=0
  while (j:=b.find(needle,j))>=0:
   if j%4==0:
    vs=[u(j+k) for k in range(0,32,4)]
    if vs[1]<0x1000 and vs[2]<0x10000:print('FIELD',name,hex(addr(j) or 0),*[hex(x) for x in vs])
   j+=1
# Exact name + builtin ID + arity signature joins; multiple records are kept.
r=[]
for row in json.loads(pathlib.Path('research/evidence/guest-builtins.json').read_text()):
 name=row['name'];words=row['words'];at=0
 while (at:=b.find(name.encode()+b'\0',at))>=0:
  a=addr(at);at+=1
  if not a:continue
  needle=struct.pack('<4I',a,*[int(x,16) for x in words[1:4]]);j=0
  while (j:=b.find(needle,j))>=0:
   if j%4==0:r.append(dict(name=name,guest_table=row['table'],guest_entry=row['entry'],guest_handler=row['handler'],pc_entry=hex(addr(j)),pc_handler=hex(u(j+16)),pc_file_offset=hex(j)))
   j+=1
pathlib.Path('research/evidence/pc-builtin-candidates.json').write_text(json.dumps(r,indent=2)+'\n')
print('joined',len(r))
