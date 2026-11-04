from pathlib import Path
import sys,struct,hashlib,zlib,json,re
from Crypto.Cipher import Salsa20
src=Path(sys.argv[1]);out=Path(sys.argv[2]);b=src.read_bytes()
assert b[:12]==b'TAffu100\x93\0\0\0'
# Port of OAT v0.34.0 XChunk processors. Constants loaded from pinned source.
h=Path('artifacts/dlc5/extraction-probe/oat-source/src/ZoneCommon/Game/T6/ZoneConstantsT6.h').read_text()
key=bytes(int(x,16) for x in re.findall(r'0x([0-9A-Fa-f]{2})',h.split('SALSA20_KEY_TREYARCH_PC[]{')[1].split('};')[0]))
name=src.stem.encode()[:31];hashes=bytearray(name[(i//4)%len(name)] for i in range(200*4*20));idx=[0]*4
pos=12;chunks=[];result=bytearray();k=0
while pos+4<=len(b):
 if pos%0x80000>0x80000-4:pos+=0x80000-pos%0x80000
 n=struct.unpack_from('<I',b,pos)[0];pos+=4
 if n==0:break
 assert 0<n<=0x8000 and pos+n<=len(b),(pos,n)
 stream=k%4;ho=(idx[stream]*4+stream)*20
 plain=Salsa20.new(key=key,nonce=bytes(hashes[ho:ho+8])).decrypt(b[pos:pos+n]);sha=hashlib.sha1(plain).digest()
 idx[stream]=(idx[stream]+1)%200;ho=(idx[stream]*4+stream)*20
 for i in range(20):hashes[ho+i]^=sha[i]
 d=zlib.decompressobj(-15);data=d.decompress(plain)+d.flush();assert d.eof and not d.unused_data and len(data)<=0x8000
 chunks.append(dict(file_offset=pos,compressed=n,output_offset=len(result),output_size=len(data)))
 result.extend(data);pos+=n;k+=1
out.write_bytes(result);out.with_suffix('.json').write_text(json.dumps(dict(input=str(src),sha256=hashlib.sha256(b).hexdigest(),output_sha256=hashlib.sha256(result).hexdigest(),chunks=chunks,end=pos),indent=2))
print(src,len(b),'->',len(result),'chunks',k,'head',result[:64].hex(' '))
magic=bytes.fromhex('804753430d0a0006');print('GSC magic',result.count(magic))
