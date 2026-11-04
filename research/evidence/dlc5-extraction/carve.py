from pathlib import Path
import struct,hashlib,json,sys,subprocess,tempfile,re
sys.path.insert(0,'tools');from gsc_sources import exports
b=Path(sys.argv[1]).read_bytes();out=Path(sys.argv[2]).resolve();out.mkdir(parents=True,exist_ok=True);magic=bytes.fromhex('804753430d0a0006');p=0;records=[]
while (p:=b.find(magic,p))>=0:
 nameoff=struct.unpack_from('<H',b,p+0x30)[0];assert nameoff==64
 embedded_name=b[p+nameoff:b.index(0,p+nameoff)].decode()
 outer=b.rfind(b'\xff\xff\xff\xff',max(0,p-256),p);outername=b[outer+4:p]
 assert outername.endswith(b'\0') and b'\0' not in outername[:-1]
 name=outername[:-1].decode();assert name.endswith(('.gsc','.csc'))
 assert not embedded_name or embedded_name==name
 assert '..' not in name.split('/') and not name.startswith('/')
 size=struct.unpack_from('<I',b,outer-4)[0];assert size==struct.unpack_from('<I',b,p+0x28)[0];assert p+size<=len(b)
 data=b[p:p+size];ex=exports(data);dest=out/name;dest.parent.mkdir(parents=True,exist_ok=True);dest.write_bytes(data)
 rec=dict(name=name,embedded_name=embedded_name,offset=p,size=size,sha256=hashlib.sha256(data).hexdigest(),exports=ex)
 for mode in ['disasm','decomp']:
  args=['/home/elo/.local/share/t6-savequit/tools/gsc/gsc-tool','-m',mode,'-g','t6','-s','pc','-i','client' if name.endswith('.csc') else 'server',str(dest)]
  with tempfile.TemporaryDirectory(dir=out) as temporary:
   q=subprocess.run(args,cwd=temporary,capture_output=True,timeout=60)
   generated=Path(temporary)/('disassembled' if mode=='disasm' else 'decompiled')/'t6'/(dest.name+('asm' if mode=='disasm' else ''))
   rec[mode+'_exit']=q.returncode
   if q.returncode==0:
    assert generated.is_file() and generated.stat().st_size
    target=out/('assembly' if mode=='disasm' else 'source')/name
    if mode=='disasm':target=target.with_suffix(target.suffix+'asm')
    target.parent.mkdir(parents=True,exist_ok=True);target.write_bytes(generated.read_bytes())
    rec[mode+'_sha256']=hashlib.sha256(target.read_bytes()).hexdigest()
    rec[mode+'_path']=str(target.relative_to(out))
    if mode=='disasm':
     assert re.findall(r'^sub:(\w+) ',target.read_text(),re.M)==[e['name'] for e in ex]
    else:
     assert re.findall(r'^(\w+)\([^\n]*\)\s*\n\{',target.read_text(),re.M)==[e['name'] for e in ex]
  log=out/'logs'/(name.replace('/','_')+'.'+mode+'.txt');log.parent.mkdir(exist_ok=True);log.write_bytes(q.stdout+q.stderr)
 records.append(rec);print(name,size,len(ex),rec['decomp_exit']);p+=size
(out/'manifest.json').write_text(json.dumps(records,indent=2))
