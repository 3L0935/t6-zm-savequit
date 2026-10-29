"""Capture artifact-scoped persistence evidence without executing any target."""
import hashlib
import json
from pathlib import Path
import struct
import subprocess

OUT=Path(__file__).resolve().parent
PLUTO=Path('/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/bin/plutonium-bootstrapper-win32.exe')
BO3=Path('/home/elo/SSD2TB/SteamLibrary/steamapps/workshop/content/311210/3694474709/zm_mod.ff')
PC=Path('/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe')
UNLINKER=Path('/home/elo/.local/share/t6-savequit/tools/oat/Unlinker')
sha=lambda path:hashlib.sha256(path.read_bytes()).hexdigest()
ranges=[(0x12b3c01f,0x12b3c084),(0x12b39ba0,0x12b39ec0),
        (0x12b39f30,0x12b3a150),(0x12b3a180,0x12b3a240),
        (0x12a102ce,0x12a10302),(0x12a11a30,0x12a11aca)]
parts=[]
for a,z in ranges:
    parts.append(subprocess.check_output(['objdump','-d','-Mintel',
        '--start-address='+hex(a),'--stop-address='+hex(z),str(PLUTO)],text=True))
parts.append(subprocess.check_output(['objdump','-s','--start-address=0x1273697c',
    '--stop-address=0x1273698c',str(PLUTO)],text=True))
parts.append(subprocess.check_output(['objdump','-s','--start-address=0x124086c0',
    '--stop-address=0x124086e0',str(PLUTO)],text=True))
(OUT/'pluto-cmdexec-audit.asm').write_text('\n'.join(line.rstrip() for line in '\n'.join(parts).splitlines())+'\n')
result=subprocess.run([str(UNLINKER),'--no-color','--list',str(BO3)],
                      capture_output=True,text=True,timeout=60)
(OUT/'bo3-reference-attempt.txt').write_text(
    'argv: '+json.dumps([str(UNLINKER),'--no-color','--list',str(BO3)])+'\n'+
    'input_sha256: '+sha(BO3)+'\nUnlinker_sha256: '+sha(UNLINKER)+'\n'+
    'exit: '+str(result.returncode)+'\n'+result.stdout+result.stderr)
# PE32 .rdata mapping established by section headers; report absolute-pointer
# occurrences anywhere in the FILE, not runtime references or decoded xrefs.
b=PC.read_bytes();strings=[]
start=0
while (start:=b.find(b'G_PreLoadGame:',start))>=0:
    end=b.index(0,start);address=start+0x401c00
    needle=struct.pack('<I',address);refs=[];at=0
    while (at:=b.find(needle,at))>=0:refs.append(hex(at));at+=1
    strings.append(dict(text=b[start:end].decode(),file_offset=hex(start),
                        va=hex(address),absolute_pointer_file_offsets=refs))
    start=end+1
(OUT/'persistence-artifact-audit.json').write_text(json.dumps(dict(
    pc=dict(path=str(PC),sha256=sha(PC),preload_error_strings=strings,
            limitation='Pointer byte search only; relative/computed references remain unknown'),
    plutonium=dict(path=str(PLUTO),sha256=sha(PLUTO),
        cmdexec_registration='0x12b3c064',candidate_handler='0x12b39f30',
        registrar='0x12b39ba0',dispatch_population='0x12b3a180',
        limitation='Registration is observed; binding of this component and its indirect command sink to T6 ZM is not established'),
    bo3=dict(path=str(BO3),sha256=sha(BO3),header_hex=BO3.read_bytes()[:16].hex(),
             unlinker_exit=result.returncode)),indent=2)+'\n')
print('BO3 Unlinker exit',result.returncode,'; PC preload error strings',len(strings))
