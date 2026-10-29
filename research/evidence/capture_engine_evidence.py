import pathlib,re,subprocess
lines=subprocess.check_output(['nm','-S','-C','/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf'],text=True).splitlines()
pattern=r'^(G_SaveWeaponState\(|CG_SavePlayerState\(|CG_SaveWeaponState\(|ReadEntity\(|Scr_GetFunction\(|Scr_GetMethod\(|CScr_GetFunction\(|CScr_SetSavedDvar\(|GScr_SetDvar\(|GScr_SetLocalProfileVar\(|BG_GetHeldWeaponSlot\(|BG_GetAmmoInClip\(|BG_GetAmmoNotInClip\(|BG_HasPerk\(|PlayerCmd_GetWeaponsListPrimaries\(|G_GetPlayerWeapon\(|ClientScr_Set(Score|Kills|Downs|Headshots)\(|G_LoadMainState\(|G_LoadLevelState\(|G_PreLoadGame\(|VerifySaveGame\(|G_LoadGame\(|Com_WriteConfigToFile\(|Com_WriteConfig_f\(|Dvar_WriteVariables\(|scrpluto_cmdExec\(|ghidra_copy_image_data$|Dvar_SetA_f\(|Dvar_AddCommands\(|Dvar_Init\(|GScr_LoadLevelScript\(|BG_GetViewmodelWeaponIndex\(|Scr_GetObjectField\(|Scr_SetObjectField\(|PlayerCmd_HasPerk\(|PlayerCmd_GetWeaponAmmoClip\(|PlayerCmd_GetWeaponAmmoStock\(|Recorder_GotoTime_f\(|Scr_ReadFile\(|Scr_PlutoGetFunction_NotRetail\()'
out=[]
additional = ['Player_GetMethod','ScriptEnt_GetMethod','ScriptVehicle_GetMethod',
 'HudElem_GetMethod','Helicopter_GetMethod','Actor_GetMethod','BuiltIn_GetCommonMethod',
 'BuiltIn_GetMethod','Scr_GetDvar','Scr_GetDvarInt','Scr_GetDvarFloat','FindVariable',
 'GetVariable','Scr_GetEntityField','Scr_GetVariableFieldIndex','Scr_InitSystem',
 'CG_ExtractTransPlayerState','PlayerCmd_getCurrentOffhand',
 'PlayerCmd_getOffhandSecondaryClass','PlayerCmd_setOffhandPrimaryClass',
 'PlayerCmd_setOffhandSecondaryClass','GScr_GetLocalProfileString',
 'GamerProfile_SetVariableFromString_Internal','scrpluto_cmdExec_sv','FS_WriteFile']
pattern += '|' + '|'.join('^'+re.escape(name)+r'\(' for name in additional)
for l in lines:
 parts=l.split(' ',3)
 if len(parts)<4:continue
 a,s,t,name=parts
 if not re.search(pattern,name):continue
 out.append(subprocess.check_output(['llvm-objdump','-d','--demangle','--start-address=0x'+a,'--stop-address='+hex(int(a,16)+int(s,16)),'/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf'],text=True))
pathlib.Path('research/evidence/guest-focused.asm').write_text('\n'.join(out))
print('captured',len(out),'functions')

selected=[l for l in lines if re.search(r'G_Save|G_Load|G_PreLoad|VerifySave|SaveMemory|MemFile_Write|CG_Save|ReadEntity|Scr_GetFunction|Scr_GetMethod|Dvar_SetA|Com_WriteConfig|BG_GetAmmo|BG_HasPerk|ClientScr_Set(Score|Kills|Downs|Headshots)|ghidra_image|ghidra_data_image|g_clients$|g_entities$| level$| [BDd] (functions|common_functions|client_functions|client_project_functions|methods.*|s_methods.*|client_methods|client_project_methods)$',l)]
pathlib.Path('research/evidence/guest-symbols.txt').write_text('\n'.join(selected)+'\n')
exe='/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe'
ranges=[(0xa30d90,0xa30da0),(0x81fb70,0x81fc30),(0x81fc30,0x81fe00),(0x820190,0x820230),(0x825950,0x825ab0),(0x5a3490,0x5a34d0),(0x413dc0,0x413e00),(0x828810,0x828900),(0x4f7870,0x4f7950),(0x7be890,0x7bea80),(0x83ce80,0x83d000),(0x6a68e0,0x6a6a00)]
ranges += [(0x81f000,0x81f0d0),(0x64f490,0x64f590),(0x5f5780,0x5f5830),
 (0x54ddb0,0x54df00),(0x5a0e60,0x5a0f90),(0x6913dc,0x6913f0),
 (0x88d130,0x88d144),(0x409dc0,0x409e1b),(0x49ea70,0x49eb34),
 (0x5f3e60,0x5f3e73),(0x88df40,0x88df9b),(0x4e8a00,0x4e8a2a)]
pc_dumps=[]
for i,(a,z) in enumerate(ranges):
 dump=subprocess.check_output(['objdump','-d','--start-address='+hex(a),'--stop-address='+hex(z),exe],text=True)
 if i>=12:dump='\n'.join(line.rstrip() for line in dump.splitlines())+'\n'
 pc_dumps.append(dump)
pathlib.Path('research/evidence/pc-focused.asm').write_text('\n'.join(pc_dumps))
pathlib.Path('research/evidence/save-symbol-audit.txt').write_text('\n'.join(
 l for l in lines if len(l.split(' ',3))==4 and l.split(' ',3)[2].lower()=='t'
 and ('Save' in l.split(' ',3)[3] or 'Write' in l.split(' ',3)[3]))+'\n')
