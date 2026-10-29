
/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

004ad040 <.text+0xac040>:
  4ad040:	53                   	push   ebx
  4ad041:	55                   	push   ebp
  4ad042:	8b 6c 24 0c          	mov    ebp,DWORD PTR [esp+0xc]
  4ad046:	8b 5d 00             	mov    ebx,DWORD PTR [ebp+0x0]
  4ad049:	56                   	push   esi
  4ad04a:	57                   	push   edi
  4ad04b:	33 ff                	xor    edi,edi
  4ad04d:	33 f6                	xor    esi,esi
  4ad04f:	90                   	nop
  4ad050:	8b 8e c8 2b d4 00    	mov    ecx,DWORD PTR [esi+0xd42bc8]
  4ad056:	8b c3                	mov    eax,ebx
  4ad058:	8a 10                	mov    dl,BYTE PTR [eax]
  4ad05a:	3a 11                	cmp    dl,BYTE PTR [ecx]
  4ad05c:	75 1a                	jne    0x4ad078
  4ad05e:	84 d2                	test   dl,dl
  4ad060:	74 12                	je     0x4ad074
  4ad062:	8a 50 01             	mov    dl,BYTE PTR [eax+0x1]
  4ad065:	3a 51 01             	cmp    dl,BYTE PTR [ecx+0x1]
  4ad068:	75 0e                	jne    0x4ad078
  4ad06a:	83 c0 02             	add    eax,0x2
  4ad06d:	83 c1 02             	add    ecx,0x2
  4ad070:	84 d2                	test   dl,dl
  4ad072:	75 e4                	jne    0x4ad058
  4ad074:	33 c0                	xor    eax,eax
  4ad076:	eb 05                	jmp    0x4ad07d
  4ad078:	1b c0                	sbb    eax,eax
  4ad07a:	83 d8 ff             	sbb    eax,0xffffffff
  4ad07d:	85 c0                	test   eax,eax
  4ad07f:	74 29                	je     0x4ad0aa
  4ad081:	83 c6 18             	add    esi,0x18
  4ad084:	47                   	inc    edi
  4ad085:	81 fe 50 1f 00 00    	cmp    esi,0x1f50
  4ad08b:	72 c3                	jb     0x4ad050
  4ad08d:	8b 54 24 20          	mov    edx,DWORD PTR [esp+0x20]
  4ad091:	8b 44 24 1c          	mov    eax,DWORD PTR [esp+0x1c]
  4ad095:	8b 4c 24 18          	mov    ecx,DWORD PTR [esp+0x18]
  4ad099:	52                   	push   edx
  4ad09a:	50                   	push   eax
  4ad09b:	51                   	push   ecx
  4ad09c:	55                   	push   ebp
  4ad09d:	e8 ce df 03 00       	call   0x4eb070
  4ad0a2:	83 c4 10             	add    esp,0x10
  4ad0a5:	5f                   	pop    edi
  4ad0a6:	5e                   	pop    esi
  4ad0a7:	5d                   	pop    ebp
  4ad0a8:	5b                   	pop    ebx
  4ad0a9:	c3                   	ret
  4ad0aa:	8d 04 7f             	lea    eax,[edi+edi*2]
  4ad0ad:	03 c0                	add    eax,eax
  4ad0af:	03 c0                	add    eax,eax
  4ad0b1:	8b 8c 00 c8 2b d4 00 	mov    ecx,DWORD PTR [eax+eax*1+0xd42bc8]
  4ad0b8:	89 4d 00             	mov    DWORD PTR [ebp+0x0],ecx
  4ad0bb:	8b 94 00 dc 2b d4 00 	mov    edx,DWORD PTR [eax+eax*1+0xd42bdc]
  4ad0c2:	8b 4c 24 18          	mov    ecx,DWORD PTR [esp+0x18]
  4ad0c6:	03 c0                	add    eax,eax
  4ad0c8:	89 11                	mov    DWORD PTR [ecx],edx
  4ad0ca:	8b 90 d0 2b d4 00    	mov    edx,DWORD PTR [eax+0xd42bd0]
  4ad0d0:	8b 4c 24 1c          	mov    ecx,DWORD PTR [esp+0x1c]
  4ad0d4:	5f                   	pop    edi
  4ad0d5:	89 11                	mov    DWORD PTR [ecx],edx
  4ad0d7:	8b 90 d4 2b d4 00    	mov    edx,DWORD PTR [eax+0xd42bd4]
  4ad0dd:	8b 4c 24 1c          	mov    ecx,DWORD PTR [esp+0x1c]
  4ad0e1:	5e                   	pop    esi
  4ad0e2:	5d                   	pop    ebp
  4ad0e3:	89 11                	mov    DWORD PTR [ecx],edx
  4ad0e5:	8b 80 d8 2b d4 00    	mov    eax,DWORD PTR [eax+0xd42bd8]
  4ad0eb:	5b                   	pop    ebx
  4ad0ec:	c3                   	ret
  4ad0ed:	cc                   	int3
  4ad0ee:	cc                   	int3
  4ad0ef:	cc                   	int3
  4ad0f0:	83 ec 10             	sub    esp,0x10
  4ad0f3:	f3 0f 10 44 24 14    	movss  xmm0,DWORD PTR [esp+0x14]
  4ad0f9:	f3 0f 59 05 e0 e4 c4 	mulss  xmm0,DWORD PTR ds:0xc4e4e0
  4ad100:	00
  4ad101:	8d 44 24 14          	lea    eax,[esp+0x14]
  4ad105:	8d 0c 24             	lea    ecx,[esp]
  4ad108:	f3 0f 11 44 24 0c    	movss  DWORD PTR [esp+0xc],xmm0
  4ad10e:	89 44 24 08          	mov    DWORD PTR [esp+0x8],eax
  4ad112:	89 4c 24 04          	mov    DWORD PTR [esp+0x4],ecx
  4ad116:	50                   	push   eax
  4ad117:	51                   	push   ecx
  4ad118:	d9 44 24 14          	fld    DWORD PTR [esp+0x14]
  4ad11c:	d9 fb                	fsincos
  4ad11e:	8b 4c 24 10          	mov    ecx,DWORD PTR [esp+0x10]
  4ad122:	8b 44 24 0c          	mov    eax,DWORD PTR [esp+0xc]
  4ad126:	d9 19                	fstp   DWORD PTR [ecx]
  4ad128:	d9 18                	fstp   DWORD PTR [eax]
  4ad12a:	59                   	pop    ecx
  4ad12b:	58                   	pop    eax
  4ad12c:	8b 44 24 18          	mov    eax,DWORD PTR [esp+0x18]
  4ad130:	f3 0f 10 44 24 14    	movss  xmm0,DWORD PTR [esp+0x14]
  4ad136:	f3 0f 10 14 24       	movss  xmm2,DWORD PTR [esp]
  4ad13b:	0f 57 c9             	xorps  xmm1,xmm1
  4ad13e:	85 c0                	test   eax,eax
  4ad140:	74 0e                	je     0x4ad150
  4ad142:	f3 0f 11 00          	movss  DWORD PTR [eax],xmm0
  4ad146:	f3 0f 11 50 04       	movss  DWORD PTR [eax+0x4],xmm2
  4ad14b:	f3 0f 11 48 08       	movss  DWORD PTR [eax+0x8],xmm1


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

004eb070 <.text+0xea070>:
  4eb070:	53                   	push   ebx
  4eb071:	55                   	push   ebp
  4eb072:	8b 6c 24 0c          	mov    ebp,DWORD PTR [esp+0xc]
  4eb076:	8b 5d 00             	mov    ebx,DWORD PTR [ebp+0x0]
  4eb079:	56                   	push   esi
  4eb07a:	57                   	push   edi
  4eb07b:	33 ff                	xor    edi,edi
  4eb07d:	33 f6                	xor    esi,esi
  4eb07f:	90                   	nop
  4eb080:	8b 8e c8 ac c6 00    	mov    ecx,DWORD PTR [esi+0xc6acc8]
  4eb086:	8b c3                	mov    eax,ebx
  4eb088:	8a 10                	mov    dl,BYTE PTR [eax]
  4eb08a:	3a 11                	cmp    dl,BYTE PTR [ecx]
  4eb08c:	75 1a                	jne    0x4eb0a8
  4eb08e:	84 d2                	test   dl,dl
  4eb090:	74 12                	je     0x4eb0a4
  4eb092:	8a 50 01             	mov    dl,BYTE PTR [eax+0x1]
  4eb095:	3a 51 01             	cmp    dl,BYTE PTR [ecx+0x1]
  4eb098:	75 0e                	jne    0x4eb0a8
  4eb09a:	83 c0 02             	add    eax,0x2
  4eb09d:	83 c1 02             	add    ecx,0x2
  4eb0a0:	84 d2                	test   dl,dl
  4eb0a2:	75 e4                	jne    0x4eb088
  4eb0a4:	33 c0                	xor    eax,eax
  4eb0a6:	eb 05                	jmp    0x4eb0ad
  4eb0a8:	1b c0                	sbb    eax,eax
  4eb0aa:	83 d8 ff             	sbb    eax,0xffffffff
  4eb0ad:	85 c0                	test   eax,eax
  4eb0af:	74 13                	je     0x4eb0c4
  4eb0b1:	83 c6 18             	add    esi,0x18
  4eb0b4:	47                   	inc    edi
  4eb0b5:	81 fe a0 14 00 00    	cmp    esi,0x14a0
  4eb0bb:	72 c3                	jb     0x4eb080
  4eb0bd:	5f                   	pop    edi
  4eb0be:	5e                   	pop    esi
  4eb0bf:	5d                   	pop    ebp
  4eb0c0:	33 c0                	xor    eax,eax
  4eb0c2:	5b                   	pop    ebx
  4eb0c3:	c3                   	ret
  4eb0c4:	8d 04 7f             	lea    eax,[edi+edi*2]
  4eb0c7:	03 c0                	add    eax,eax
  4eb0c9:	03 c0                	add    eax,eax
  4eb0cb:	8b 8c 00 c8 ac c6 00 	mov    ecx,DWORD PTR [eax+eax*1+0xc6acc8]
  4eb0d2:	89 4d 00             	mov    DWORD PTR [ebp+0x0],ecx
  4eb0d5:	8b 94 00 dc ac c6 00 	mov    edx,DWORD PTR [eax+eax*1+0xc6acdc]
  4eb0dc:	8b 4c 24 18          	mov    ecx,DWORD PTR [esp+0x18]
  4eb0e0:	03 c0                	add    eax,eax
  4eb0e2:	89 11                	mov    DWORD PTR [ecx],edx
  4eb0e4:	8b 90 d0 ac c6 00    	mov    edx,DWORD PTR [eax+0xc6acd0]
  4eb0ea:	8b 4c 24 1c          	mov    ecx,DWORD PTR [esp+0x1c]
  4eb0ee:	5f                   	pop    edi
  4eb0ef:	89 11                	mov    DWORD PTR [ecx],edx
  4eb0f1:	8b 90 d4 ac c6 00    	mov    edx,DWORD PTR [eax+0xc6acd4]
  4eb0f7:	8b 4c 24 1c          	mov    ecx,DWORD PTR [esp+0x1c]
  4eb0fb:	5e                   	pop    esi
  4eb0fc:	5d                   	pop    ebp
  4eb0fd:	89 11                	mov    DWORD PTR [ecx],edx
  4eb0ff:	8b 80 d8 ac c6 00    	mov    eax,DWORD PTR [eax+0xc6acd8]
  4eb105:	5b                   	pop    ebx
  4eb106:	c3                   	ret
  4eb107:	cc                   	int3
  4eb108:	cc                   	int3
  4eb109:	cc                   	int3
  4eb10a:	cc                   	int3
  4eb10b:	cc                   	int3
  4eb10c:	cc                   	int3
  4eb10d:	cc                   	int3
  4eb10e:	cc                   	int3
  4eb10f:	cc                   	int3
  4eb110:	56                   	push   esi
  4eb111:	8b 74 24 08          	mov    esi,DWORD PTR [esp+0x8]
  4eb115:	8b c6                	mov    eax,esi
  4eb117:	69 c0 a8 42 00 00    	imul   eax,eax,0x42a8
  4eb11d:	80 b8 e7 a8 de 02 00 	cmp    BYTE PTR [eax+0x2dea8e7],0x0
  4eb124:	75 2c                	jne    0x4eb152
  4eb126:	57                   	push   edi
  4eb127:	e8 64 4f 0f 00       	call   0x5e0090
  4eb12c:	8b f8                	mov    edi,eax
  4eb12e:	8b c6                	mov    eax,esi
  4eb130:	e8 ab d3 40 00       	call   0x8f84e0
  4eb135:	e8 56 4f 0f 00       	call   0x5e0090
  4eb13a:	89 04 b5 00 3f df 02 	mov    DWORD PTR [esi*4+0x2df3f00],eax
  4eb141:	8d 34 b5 b8 a8 de 02 	lea    esi,[esi*4+0x2dea8b8]
  4eb148:	e8 43 4f 0f 00       	call   0x5e0090
  4eb14d:	2b c7                	sub    eax,edi
  4eb14f:	01 06                	add    DWORD PTR [esi],eax
  4eb151:	5f                   	pop    edi
  4eb152:	5e                   	pop    esi
  4eb153:	c3                   	ret
  4eb154:	cc                   	int3
  4eb155:	cc                   	int3
  4eb156:	cc                   	int3
  4eb157:	cc                   	int3
  4eb158:	cc                   	int3
  4eb159:	cc                   	int3
  4eb15a:	cc                   	int3
  4eb15b:	cc                   	int3
  4eb15c:	cc                   	int3
  4eb15d:	cc                   	int3
  4eb15e:	cc                   	int3
  4eb15f:	cc                   	int3
  4eb160:	e8 db 48 0f 00       	call   0x5dfa40
  4eb165:	68 14 10 c0 00       	push   0xc01014
  4eb16a:	e8 c1 39 17 00       	call   0x65eb30
  4eb16f:	59                   	pop    ecx
  4eb170:	c3                   	ret
  4eb171:	cc                   	int3
  4eb172:	cc                   	int3
  4eb173:	cc                   	int3
  4eb174:	cc                   	int3
  4eb175:	cc                   	int3
  4eb176:	cc                   	int3
  4eb177:	cc                   	int3
  4eb178:	cc                   	int3
  4eb179:	cc                   	int3
  4eb17a:	cc                   	int3
  4eb17b:	cc                   	int3
  4eb17c:	cc                   	int3
  4eb17d:	cc                   	int3
  4eb17e:	cc                   	int3
  4eb17f:	cc                   	int3


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

0050ff70 <.text+0x10ef70>:
  50ff70:	53                   	push   ebx
  50ff71:	55                   	push   ebp
  50ff72:	8b 6c 24 0c          	mov    ebp,DWORD PTR [esp+0xc]
  50ff76:	8b 5d 00             	mov    ebx,DWORD PTR [ebp+0x0]
  50ff79:	56                   	push   esi
  50ff7a:	57                   	push   edi
  50ff7b:	33 ff                	xor    edi,edi
  50ff7d:	33 f6                	xor    esi,esi
  50ff7f:	90                   	nop
  50ff80:	8b 8e 70 cc c7 00    	mov    ecx,DWORD PTR [esi+0xc7cc70]
  50ff86:	8b c3                	mov    eax,ebx
  50ff88:	8a 10                	mov    dl,BYTE PTR [eax]
  50ff8a:	3a 11                	cmp    dl,BYTE PTR [ecx]
  50ff8c:	75 1a                	jne    0x50ffa8
  50ff8e:	84 d2                	test   dl,dl
  50ff90:	74 12                	je     0x50ffa4
  50ff92:	8a 50 01             	mov    dl,BYTE PTR [eax+0x1]
  50ff95:	3a 51 01             	cmp    dl,BYTE PTR [ecx+0x1]
  50ff98:	75 0e                	jne    0x50ffa8
  50ff9a:	83 c0 02             	add    eax,0x2
  50ff9d:	83 c1 02             	add    ecx,0x2
  50ffa0:	84 d2                	test   dl,dl
  50ffa2:	75 e4                	jne    0x50ff88
  50ffa4:	33 c0                	xor    eax,eax
  50ffa6:	eb 05                	jmp    0x50ffad
  50ffa8:	1b c0                	sbb    eax,eax
  50ffaa:	83 d8 ff             	sbb    eax,0xffffffff
  50ffad:	85 c0                	test   eax,eax
  50ffaf:	74 13                	je     0x50ffc4
  50ffb1:	83 c6 18             	add    esi,0x18
  50ffb4:	47                   	inc    edi
  50ffb5:	81 fe 38 0a 00 00    	cmp    esi,0xa38
  50ffbb:	72 c3                	jb     0x50ff80
  50ffbd:	5f                   	pop    edi
  50ffbe:	5e                   	pop    esi
  50ffbf:	5d                   	pop    ebp
  50ffc0:	33 c0                	xor    eax,eax
  50ffc2:	5b                   	pop    ebx
  50ffc3:	c3                   	ret
  50ffc4:	8d 04 7f             	lea    eax,[edi+edi*2]
  50ffc7:	03 c0                	add    eax,eax
  50ffc9:	03 c0                	add    eax,eax
  50ffcb:	8b 8c 00 70 cc c7 00 	mov    ecx,DWORD PTR [eax+eax*1+0xc7cc70]
  50ffd2:	03 c0                	add    eax,eax
  50ffd4:	89 4d 00             	mov    DWORD PTR [ebp+0x0],ecx
  50ffd7:	8b 90 78 cc c7 00    	mov    edx,DWORD PTR [eax+0xc7cc78]
  50ffdd:	8b 4c 24 18          	mov    ecx,DWORD PTR [esp+0x18]
  50ffe1:	5f                   	pop    edi
  50ffe2:	89 11                	mov    DWORD PTR [ecx],edx
  50ffe4:	8b 90 7c cc c7 00    	mov    edx,DWORD PTR [eax+0xc7cc7c]
  50ffea:	8b 4c 24 18          	mov    ecx,DWORD PTR [esp+0x18]
  50ffee:	5e                   	pop    esi
  50ffef:	5d                   	pop    ebp
  50fff0:	89 11                	mov    DWORD PTR [ecx],edx
  50fff2:	8b 80 80 cc c7 00    	mov    eax,DWORD PTR [eax+0xc7cc80]
  50fff8:	5b                   	pop    ebx
  50fff9:	c3                   	ret
  50fffa:	cc                   	int3
  50fffb:	cc                   	int3
  50fffc:	cc                   	int3
  50fffd:	cc                   	int3
  50fffe:	cc                   	int3
  50ffff:	cc                   	int3
  510000:	53                   	push   ebx
  510001:	8b 5c 24 08          	mov    ebx,DWORD PTR [esp+0x8]
  510005:	56                   	push   esi
  510006:	57                   	push   edi
  510007:	8b f9                	mov    edi,ecx
  510009:	8b 77 0c             	mov    esi,DWORD PTR [edi+0xc]
  51000c:	23 f3                	and    esi,ebx
  51000e:	c1 e6 04             	shl    esi,0x4
  510011:	03 77 10             	add    esi,DWORD PTR [edi+0x10]
  510014:	8b 06                	mov    eax,DWORD PTR [esi]
  510016:	83 e0 0f             	and    eax,0xf
  510019:	3c 03                	cmp    al,0x3
  51001b:	75 26                	jne    0x510043
  51001d:	8b 06                	mov    eax,DWORD PTR [esi]
  51001f:	8b 56 04             	mov    edx,DWORD PTR [esi+0x4]
  510022:	b1 20                	mov    cl,0x20
  510024:	e8 c7 ea 55 00       	call   0xa6eaf0
  510029:	89 44 24 10          	mov    DWORD PTR [esp+0x10],eax
  51002d:	f3 0f 10 4c 24 10    	movss  xmm1,DWORD PTR [esp+0x10]
  510033:	0f 57 c0             	xorps  xmm0,xmm0
  510036:	f3 0f 2a c3          	cvtsi2ss xmm0,ebx
  51003a:	0f 2e c8             	ucomiss xmm1,xmm0
  51003d:	9f                   	lahf
  51003e:	f6 c4 44             	test   ah,0x44
  510041:	7b 1f                	jnp    0x510062
  510043:	8b 47 10             	mov    eax,DWORD PTR [edi+0x10]
  510046:	2b f0                	sub    esi,eax
  510048:	c1 fe 04             	sar    esi,0x4
  51004b:	8d 0c b5 04 00 00 00 	lea    ecx,[esi*4+0x4]
  510052:	2b c1                	sub    eax,ecx
  510054:	8b 30                	mov    esi,DWORD PTR [eax]
  510056:	85 f6                	test   esi,esi
  510058:	75 ba                	jne    0x510014
  51005a:	5f                   	pop    edi
  51005b:	5e                   	pop    esi
  51005c:	33 c0                	xor    eax,eax
  51005e:	5b                   	pop    ebx
  51005f:	c2 04 00             	ret    0x4
  510062:	5f                   	pop    edi
  510063:	8b c6                	mov    eax,esi
  510065:	5e                   	pop    esi
  510066:	5b                   	pop    ebx
  510067:	c2 04 00             	ret    0x4
  51006a:	cc                   	int3
  51006b:	cc                   	int3
  51006c:	cc                   	int3
  51006d:	cc                   	int3
  51006e:	cc                   	int3
  51006f:	cc                   	int3
  510070:	68 18 71 28 01       	push   0x1287118
  510075:	e8 76 22 f0 ff       	call   0x4122f0
  51007a:	83 c4 04             	add    esp,0x4
  51007d:	c3                   	ret
  51007e:	cc                   	int3
  51007f:	cc                   	int3


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

0065df60 <.text+0x25cf60>:
  65df60:	53                   	push   ebx
  65df61:	55                   	push   ebp
  65df62:	8b 6c 24 0c          	mov    ebp,DWORD PTR [esp+0xc]
  65df66:	8b 5d 00             	mov    ebx,DWORD PTR [ebp+0x0]
  65df69:	56                   	push   esi
  65df6a:	57                   	push   edi
  65df6b:	33 ff                	xor    edi,edi
  65df6d:	33 f6                	xor    esi,esi
  65df6f:	90                   	nop
  65df70:	8b 8e 90 ca c6 00    	mov    ecx,DWORD PTR [esi+0xc6ca90]
  65df76:	8b c3                	mov    eax,ebx
  65df78:	8a 10                	mov    dl,BYTE PTR [eax]
  65df7a:	3a 11                	cmp    dl,BYTE PTR [ecx]
  65df7c:	75 1a                	jne    0x65df98
  65df7e:	84 d2                	test   dl,dl
  65df80:	74 12                	je     0x65df94
  65df82:	8a 50 01             	mov    dl,BYTE PTR [eax+0x1]
  65df85:	3a 51 01             	cmp    dl,BYTE PTR [ecx+0x1]
  65df88:	75 0e                	jne    0x65df98
  65df8a:	83 c0 02             	add    eax,0x2
  65df8d:	83 c1 02             	add    ecx,0x2
  65df90:	84 d2                	test   dl,dl
  65df92:	75 e4                	jne    0x65df78
  65df94:	33 c0                	xor    eax,eax
  65df96:	eb 05                	jmp    0x65df9d
  65df98:	1b c0                	sbb    eax,eax
  65df9a:	83 d8 ff             	sbb    eax,0xffffffff
  65df9d:	85 c0                	test   eax,eax
  65df9f:	74 13                	je     0x65dfb4
  65dfa1:	83 c6 18             	add    esi,0x18
  65dfa4:	47                   	inc    edi
  65dfa5:	81 fe 10 02 00 00    	cmp    esi,0x210
  65dfab:	72 c3                	jb     0x65df70
  65dfad:	5f                   	pop    edi
  65dfae:	5e                   	pop    esi
  65dfaf:	5d                   	pop    ebp
  65dfb0:	33 c0                	xor    eax,eax
  65dfb2:	5b                   	pop    ebx
  65dfb3:	c3                   	ret
  65dfb4:	8d 04 7f             	lea    eax,[edi+edi*2]
  65dfb7:	03 c0                	add    eax,eax
  65dfb9:	03 c0                	add    eax,eax
  65dfbb:	8b 8c 00 90 ca c6 00 	mov    ecx,DWORD PTR [eax+eax*1+0xc6ca90]
  65dfc2:	03 c0                	add    eax,eax
  65dfc4:	89 4d 00             	mov    DWORD PTR [ebp+0x0],ecx
  65dfc7:	8b 90 98 ca c6 00    	mov    edx,DWORD PTR [eax+0xc6ca98]
  65dfcd:	8b 4c 24 18          	mov    ecx,DWORD PTR [esp+0x18]
  65dfd1:	5f                   	pop    edi
  65dfd2:	89 11                	mov    DWORD PTR [ecx],edx
  65dfd4:	8b 90 9c ca c6 00    	mov    edx,DWORD PTR [eax+0xc6ca9c]
  65dfda:	8b 4c 24 18          	mov    ecx,DWORD PTR [esp+0x18]
  65dfde:	5e                   	pop    esi
  65dfdf:	5d                   	pop    ebp
  65dfe0:	89 11                	mov    DWORD PTR [ecx],edx
  65dfe2:	8b 80 a0 ca c6 00    	mov    eax,DWORD PTR [eax+0xc6caa0]
  65dfe8:	5b                   	pop    ebx
  65dfe9:	c3                   	ret
  65dfea:	cc                   	int3
  65dfeb:	cc                   	int3
  65dfec:	cc                   	int3
  65dfed:	cc                   	int3
  65dfee:	cc                   	int3
  65dfef:	cc                   	int3
  65dff0:	8b 54 24 08          	mov    edx,DWORD PTR [esp+0x8]
  65dff4:	56                   	push   esi
  65dff5:	85 d2                	test   edx,edx
  65dff7:	75 21                	jne    0x65e01a
  65dff9:	8b 74 24 10          	mov    esi,DWORD PTR [esp+0x10]
  65dffd:	8b 46 24             	mov    eax,DWORD PTR [esi+0x24]
  65e000:	89 10                	mov    DWORD PTR [eax],edx
  65e002:	83 c0 08             	add    eax,0x8
  65e005:	89 46 24             	mov    DWORD PTR [esi+0x24],eax
  65e008:	8b 44 24 08          	mov    eax,DWORD PTR [esp+0x8]
  65e00c:	50                   	push   eax
  65e00d:	6a fe                	push   0xfffffffe
  65e00f:	56                   	push   esi
  65e010:	e8 9b e0 f9 ff       	call   0x5fc0b0
  65e015:	83 c4 0c             	add    esp,0xc
  65e018:	5e                   	pop    esi
  65e019:	c3                   	ret
  65e01a:	8b c2                	mov    eax,edx
  65e01c:	8d 70 01             	lea    esi,[eax+0x1]
  65e01f:	90                   	nop
  65e020:	8a 08                	mov    cl,BYTE PTR [eax]
  65e022:	40                   	inc    eax
  65e023:	84 c9                	test   cl,cl
  65e025:	75 f9                	jne    0x65e020
  65e027:	2b c6                	sub    eax,esi
  65e029:	8b 74 24 10          	mov    esi,DWORD PTR [esp+0x10]
  65e02d:	50                   	push   eax
  65e02e:	52                   	push   edx
  65e02f:	56                   	push   esi
  65e030:	e8 fb 23 f3 ff       	call   0x590430
  65e035:	8b 44 24 14          	mov    eax,DWORD PTR [esp+0x14]
  65e039:	83 c4 0c             	add    esp,0xc
  65e03c:	50                   	push   eax
  65e03d:	6a fe                	push   0xfffffffe
  65e03f:	56                   	push   esi
  65e040:	e8 6b e0 f9 ff       	call   0x5fc0b0
  65e045:	83 c4 0c             	add    esp,0xc
  65e048:	5e                   	pop    esi
  65e049:	c3                   	ret
  65e04a:	cc                   	int3
  65e04b:	cc                   	int3
  65e04c:	cc                   	int3
  65e04d:	cc                   	int3
  65e04e:	cc                   	int3
  65e04f:	cc                   	int3
  65e050:	83 ec 14             	sub    esp,0x14
  65e053:	55                   	push   ebp
  65e054:	8b 6c 24 20          	mov    ebp,DWORD PTR [esp+0x20]
  65e058:	8b 45 04             	mov    eax,DWORD PTR [ebp+0x4]
  65e05b:	85 c0                	test   eax,eax
  65e05d:	0f 8e eb 00 00 00    	jle    0x65e14e
  65e063:	53                   	push   ebx
  65e064:	81 c5 68 5c 00 00    	add    ebp,0x5c68
  65e06a:	56                   	push   esi
  65e06b:	89 6c 24 0c          	mov    DWORD PTR [esp+0xc],ebp
  65e06f:	89                   	.byte 0x89


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

00473d00 <.text+0x72d00>:
  473d00:	53                   	push   ebx
  473d01:	55                   	push   ebp
  473d02:	8b 6c 24 0c          	mov    ebp,DWORD PTR [esp+0xc]
  473d06:	8b 5d 00             	mov    ebx,DWORD PTR [ebp+0x0]
  473d09:	56                   	push   esi
  473d0a:	57                   	push   edi
  473d0b:	33 ff                	xor    edi,edi
  473d0d:	33 f6                	xor    esi,esi
  473d0f:	90                   	nop
  473d10:	8b 8e 68 c1 c6 00    	mov    ecx,DWORD PTR [esi+0xc6c168]
  473d16:	8b c3                	mov    eax,ebx
  473d18:	8a 10                	mov    dl,BYTE PTR [eax]
  473d1a:	3a 11                	cmp    dl,BYTE PTR [ecx]
  473d1c:	75 1a                	jne    0x473d38
  473d1e:	84 d2                	test   dl,dl
  473d20:	74 12                	je     0x473d34
  473d22:	8a 50 01             	mov    dl,BYTE PTR [eax+0x1]
  473d25:	3a 51 01             	cmp    dl,BYTE PTR [ecx+0x1]
  473d28:	75 0e                	jne    0x473d38
  473d2a:	83 c0 02             	add    eax,0x2
  473d2d:	83 c1 02             	add    ecx,0x2
  473d30:	84 d2                	test   dl,dl
  473d32:	75 e4                	jne    0x473d18
  473d34:	33 c0                	xor    eax,eax
  473d36:	eb 05                	jmp    0x473d3d
  473d38:	1b c0                	sbb    eax,eax
  473d3a:	83 d8 ff             	sbb    eax,0xffffffff
  473d3d:	85 c0                	test   eax,eax
  473d3f:	74 13                	je     0x473d54
  473d41:	83 c6 18             	add    esi,0x18
  473d44:	47                   	inc    edi
  473d45:	81 fe e8 08 00 00    	cmp    esi,0x8e8
  473d4b:	72 c3                	jb     0x473d10
  473d4d:	5f                   	pop    edi
  473d4e:	5e                   	pop    esi
  473d4f:	5d                   	pop    ebp
  473d50:	33 c0                	xor    eax,eax
  473d52:	5b                   	pop    ebx
  473d53:	c3                   	ret
  473d54:	8d 04 7f             	lea    eax,[edi+edi*2]
  473d57:	03 c0                	add    eax,eax
  473d59:	03 c0                	add    eax,eax
  473d5b:	8b 8c 00 68 c1 c6 00 	mov    ecx,DWORD PTR [eax+eax*1+0xc6c168]
  473d62:	89 4d 00             	mov    DWORD PTR [ebp+0x0],ecx
  473d65:	8b 94 00 7c c1 c6 00 	mov    edx,DWORD PTR [eax+eax*1+0xc6c17c]
  473d6c:	8b 4c 24 18          	mov    ecx,DWORD PTR [esp+0x18]
  473d70:	03 c0                	add    eax,eax
  473d72:	89 11                	mov    DWORD PTR [ecx],edx
  473d74:	8b 90 70 c1 c6 00    	mov    edx,DWORD PTR [eax+0xc6c170]
  473d7a:	8b 4c 24 1c          	mov    ecx,DWORD PTR [esp+0x1c]
  473d7e:	5f                   	pop    edi
  473d7f:	89 11                	mov    DWORD PTR [ecx],edx
  473d81:	8b 90 74 c1 c6 00    	mov    edx,DWORD PTR [eax+0xc6c174]
  473d87:	8b 4c 24 1c          	mov    ecx,DWORD PTR [esp+0x1c]
  473d8b:	5e                   	pop    esi
  473d8c:	5d                   	pop    ebp
  473d8d:	89 11                	mov    DWORD PTR [ecx],edx
  473d8f:	8b 80 78 c1 c6 00    	mov    eax,DWORD PTR [eax+0xc6c178]
  473d95:	5b                   	pop    ebx
  473d96:	c3                   	ret
  473d97:	cc                   	int3
  473d98:	cc                   	int3
  473d99:	cc                   	int3
  473d9a:	cc                   	int3
  473d9b:	cc                   	int3
  473d9c:	cc                   	int3
  473d9d:	cc                   	int3
  473d9e:	cc                   	int3
  473d9f:	cc                   	int3
  473da0:	e8 cb a3 fb ff       	call   0x42e170
  473da5:	84 c0                	test   al,al
  473da7:	74 07                	je     0x473db0
  473da9:	b8 40 09 ad 02       	mov    eax,0x2ad0940
  473dae:	eb 31                	jmp    0x473de1
  473db0:	e8 5b 62 ff ff       	call   0x46a010
  473db5:	84 c0                	test   al,al
  473db7:	74 07                	je     0x473dc0
  473db9:	b8 cc 4f ad 02       	mov    eax,0x2ad4fcc
  473dbe:	eb 21                	jmp    0x473de1
  473dc0:	e8 4b 63 07 00       	call   0x4ea110
  473dc5:	84 c0                	test   al,al
  473dc7:	74 07                	je     0x473dd0
  473dc9:	b8 58 96 ad 02       	mov    eax,0x2ad9658
  473dce:	eb 11                	jmp    0x473de1
  473dd0:	e8 fb 5a 25 00       	call   0x6c98d0
  473dd5:	0f b6 c0             	movzx  eax,al
  473dd8:	f7 d8                	neg    eax
  473dda:	1b c0                	sbb    eax,eax
  473ddc:	25 e4 dc ad 02       	and    eax,0x2addce4
  473de1:	83 7c 24 04 00       	cmp    DWORD PTR [esp+0x4],0x0
  473de6:	8b 90 80 42 00 00    	mov    edx,DWORD PTR [eax+0x4280]
  473dec:	0f 95 c1             	setne  cl
  473def:	69 d2 28 04 00 00    	imul   edx,edx,0x428
  473df5:	88 8c 02 0c 04 00 00 	mov    BYTE PTR [edx+eax*1+0x40c],cl
  473dfc:	c3                   	ret
  473dfd:	cc                   	int3
  473dfe:	cc                   	int3
  473dff:	cc                   	int3
  473e00:	8b 44 24 08          	mov    eax,DWORD PTR [esp+0x8]
  473e04:	56                   	push   esi
  473e05:	50                   	push   eax
  473e06:	e8 95 88 fd ff       	call   0x44c6a0
  473e0b:	0f b6 c0             	movzx  eax,al
  473e0e:	83                   	.byte 0x83
  473e0f:	c4                   	.byte 0xc4


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

00495250 <.text+0x94250>:
  495250:	53                   	push   ebx
  495251:	55                   	push   ebp
  495252:	8b 6c 24 0c          	mov    ebp,DWORD PTR [esp+0xc]
  495256:	8b 5d 00             	mov    ebx,DWORD PTR [ebp+0x0]
  495259:	56                   	push   esi
  49525a:	57                   	push   edi
  49525b:	33 ff                	xor    edi,edi
  49525d:	33 f6                	xor    esi,esi
  49525f:	90                   	nop
  495260:	8b 8e e8 a0 c6 00    	mov    ecx,DWORD PTR [esi+0xc6a0e8]
  495266:	8b c3                	mov    eax,ebx
  495268:	8a 10                	mov    dl,BYTE PTR [eax]
  49526a:	3a 11                	cmp    dl,BYTE PTR [ecx]
  49526c:	75 1a                	jne    0x495288
  49526e:	84 d2                	test   dl,dl
  495270:	74 12                	je     0x495284
  495272:	8a 50 01             	mov    dl,BYTE PTR [eax+0x1]
  495275:	3a 51 01             	cmp    dl,BYTE PTR [ecx+0x1]
  495278:	75 0e                	jne    0x495288
  49527a:	83 c0 02             	add    eax,0x2
  49527d:	83 c1 02             	add    ecx,0x2
  495280:	84 d2                	test   dl,dl
  495282:	75 e4                	jne    0x495268
  495284:	33 c0                	xor    eax,eax
  495286:	eb 05                	jmp    0x49528d
  495288:	1b c0                	sbb    eax,eax
  49528a:	83 d8 ff             	sbb    eax,0xffffffff
  49528d:	85 c0                	test   eax,eax
  49528f:	74 13                	je     0x4952a4
  495291:	83 c6 18             	add    esi,0x18
  495294:	47                   	inc    edi
  495295:	81 fe b8 02 00 00    	cmp    esi,0x2b8
  49529b:	72 c3                	jb     0x495260
  49529d:	5f                   	pop    edi
  49529e:	5e                   	pop    esi
  49529f:	5d                   	pop    ebp
  4952a0:	33 c0                	xor    eax,eax
  4952a2:	5b                   	pop    ebx
  4952a3:	c3                   	ret
  4952a4:	8d 04 7f             	lea    eax,[edi+edi*2]
  4952a7:	03 c0                	add    eax,eax
  4952a9:	03 c0                	add    eax,eax
  4952ab:	8b 8c 00 e8 a0 c6 00 	mov    ecx,DWORD PTR [eax+eax*1+0xc6a0e8]
  4952b2:	03 c0                	add    eax,eax
  4952b4:	89 4d 00             	mov    DWORD PTR [ebp+0x0],ecx
  4952b7:	8b 90 f0 a0 c6 00    	mov    edx,DWORD PTR [eax+0xc6a0f0]
  4952bd:	8b 4c 24 18          	mov    ecx,DWORD PTR [esp+0x18]
  4952c1:	5f                   	pop    edi
  4952c2:	89 11                	mov    DWORD PTR [ecx],edx
  4952c4:	8b 90 f4 a0 c6 00    	mov    edx,DWORD PTR [eax+0xc6a0f4]
  4952ca:	8b 4c 24 18          	mov    ecx,DWORD PTR [esp+0x18]
  4952ce:	5e                   	pop    esi
  4952cf:	5d                   	pop    ebp
  4952d0:	89 11                	mov    DWORD PTR [ecx],edx
  4952d2:	8b 80 f8 a0 c6 00    	mov    eax,DWORD PTR [eax+0xc6a0f8]
  4952d8:	5b                   	pop    ebx
  4952d9:	c3                   	ret
  4952da:	cc                   	int3
  4952db:	cc                   	int3
  4952dc:	cc                   	int3
  4952dd:	cc                   	int3
  4952de:	cc                   	int3
  4952df:	cc                   	int3
  4952e0:	a1 24 c4 2b 01       	mov    eax,ds:0x12bc424
  4952e5:	80 78 02 00          	cmp    BYTE PTR [eax+0x2],0x0
  4952e9:	8b 0d 64 ca 2b 01    	mov    ecx,DWORD PTR ds:0x12bca64
  4952ef:	74 59                	je     0x49534a
  4952f1:	83 39 00             	cmp    DWORD PTR [ecx],0x0
  4952f4:	0f 84 a8 00 00 00    	je     0x4953a2
  4952fa:	6a 00                	push   0x0
  4952fc:	e8 6f f8 0c 00       	call   0x564b70
  495301:	8b 15 64 ca 2b 01    	mov    edx,DWORD PTR ds:0x12bca64
  495307:	89 02                	mov    DWORD PTR [edx],eax
  495309:	a1 64 ca 2b 01       	mov    eax,ds:0x12bca64
  49530e:	8b 08                	mov    ecx,DWORD PTR [eax]
  495310:	8b 15 24 c4 2b 01    	mov    edx,DWORD PTR ds:0x12bc424
  495316:	89 0d c4 cb 2b 01    	mov    DWORD PTR ds:0x12bcbc4,ecx
  49531c:	0f b7 02             	movzx  eax,WORD PTR [edx]
  49531f:	83 c4 04             	add    esp,0x4
  495322:	66 85 c0             	test   ax,ax
  495325:	74 11                	je     0x495338
  495327:	40                   	inc    eax
  495328:	8d 04 40             	lea    eax,[eax+eax*2]
  49532b:	50                   	push   eax
  49532c:	51                   	push   ecx
  49532d:	6a 01                	push   0x1
  49532f:	e8 0c 24 fe ff       	call   0x477740
  495334:	83 c4 0c             	add    esp,0xc
  495337:	c3                   	ret
  495338:	33 c0                	xor    eax,eax
  49533a:	8d 04 40             	lea    eax,[eax+eax*2]
  49533d:	50                   	push   eax
  49533e:	51                   	push   ecx
  49533f:	6a 01                	push   0x1
  495341:	e8 fa 23 fe ff       	call   0x477740
  495346:	83 c4 0c             	add    esp,0xc
  495349:	c3                   	ret
  49534a:	83 39 00             	cmp    DWORD PTR [ecx],0x0
  49534d:	74 53                	je     0x4953a2
  49534f:	6a 03                	push   0x3
  495351:	e8 1a f8 0c 00       	call   0x564b70
  495356:	8b 15 64 ca 2b 01    	mov    edx,DWORD PTR ds:0x12bca64
  49535c:	89 02                	mov    DWORD PTR [edx],eax
  49535e:	a1                   	.byte 0xa1
  49535f:	64                   	fs


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

006f2db0 <.text+0x2f1db0>:
  6f2db0:	53                   	push   ebx
  6f2db1:	55                   	push   ebp
  6f2db2:	8b 6c 24 0c          	mov    ebp,DWORD PTR [esp+0xc]
  6f2db6:	8b 5d 00             	mov    ebx,DWORD PTR [ebp+0x0]
  6f2db9:	56                   	push   esi
  6f2dba:	57                   	push   edi
  6f2dbb:	33 ff                	xor    edi,edi
  6f2dbd:	33 f6                	xor    esi,esi
  6f2dbf:	90                   	nop
  6f2dc0:	8b 8e 18 82 c6 00    	mov    ecx,DWORD PTR [esi+0xc68218]
  6f2dc6:	8b c3                	mov    eax,ebx
  6f2dc8:	8a 10                	mov    dl,BYTE PTR [eax]
  6f2dca:	3a 11                	cmp    dl,BYTE PTR [ecx]
  6f2dcc:	75 1a                	jne    0x6f2de8
  6f2dce:	84 d2                	test   dl,dl
  6f2dd0:	74 12                	je     0x6f2de4
  6f2dd2:	8a 50 01             	mov    dl,BYTE PTR [eax+0x1]
  6f2dd5:	3a 51 01             	cmp    dl,BYTE PTR [ecx+0x1]
  6f2dd8:	75 0e                	jne    0x6f2de8
  6f2dda:	83 c0 02             	add    eax,0x2
  6f2ddd:	83 c1 02             	add    ecx,0x2
  6f2de0:	84 d2                	test   dl,dl
  6f2de2:	75 e4                	jne    0x6f2dc8
  6f2de4:	33 c0                	xor    eax,eax
  6f2de6:	eb 05                	jmp    0x6f2ded
  6f2de8:	1b c0                	sbb    eax,eax
  6f2dea:	83 d8 ff             	sbb    eax,0xffffffff
  6f2ded:	85 c0                	test   eax,eax
  6f2def:	74 13                	je     0x6f2e04
  6f2df1:	83 c6 18             	add    esi,0x18
  6f2df4:	47                   	inc    edi
  6f2df5:	81 fe 10 1a 00 00    	cmp    esi,0x1a10
  6f2dfb:	72 c3                	jb     0x6f2dc0
  6f2dfd:	5f                   	pop    edi
  6f2dfe:	5e                   	pop    esi
  6f2dff:	5d                   	pop    ebp
  6f2e00:	33 c0                	xor    eax,eax
  6f2e02:	5b                   	pop    ebx
  6f2e03:	c3                   	ret
  6f2e04:	8d 04 7f             	lea    eax,[edi+edi*2]
  6f2e07:	03 c0                	add    eax,eax
  6f2e09:	03 c0                	add    eax,eax
  6f2e0b:	8b 8c 00 18 82 c6 00 	mov    ecx,DWORD PTR [eax+eax*1+0xc68218]
  6f2e12:	03 c0                	add    eax,eax
  6f2e14:	89 4d 00             	mov    DWORD PTR [ebp+0x0],ecx
  6f2e17:	8b 90 20 82 c6 00    	mov    edx,DWORD PTR [eax+0xc68220]
  6f2e1d:	8b 4c 24 18          	mov    ecx,DWORD PTR [esp+0x18]
  6f2e21:	5f                   	pop    edi
  6f2e22:	89 11                	mov    DWORD PTR [ecx],edx
  6f2e24:	8b 90 24 82 c6 00    	mov    edx,DWORD PTR [eax+0xc68224]
  6f2e2a:	8b 4c 24 18          	mov    ecx,DWORD PTR [esp+0x18]
  6f2e2e:	5e                   	pop    esi
  6f2e2f:	5d                   	pop    ebp
  6f2e30:	89 11                	mov    DWORD PTR [ecx],edx
  6f2e32:	8b 80 28 82 c6 00    	mov    eax,DWORD PTR [eax+0xc68228]
  6f2e38:	5b                   	pop    ebx
  6f2e39:	c3                   	ret
  6f2e3a:	cc                   	int3
  6f2e3b:	cc                   	int3
  6f2e3c:	cc                   	int3
  6f2e3d:	cc                   	int3
  6f2e3e:	cc                   	int3
  6f2e3f:	cc                   	int3
  6f2e40:	8b 44 24 04          	mov    eax,DWORD PTR [esp+0x4]
  6f2e44:	81 38 05 00 00 c0    	cmp    DWORD PTR [eax],0xc0000005
  6f2e4a:	75 24                	jne    0x6f2e70
  6f2e4c:	8b 4c 24 08          	mov    ecx,DWORD PTR [esp+0x8]
  6f2e50:	8b 44 24 0c          	mov    eax,DWORD PTR [esp+0xc]
  6f2e54:	8b 51 0c             	mov    edx,DWORD PTR [ecx+0xc]
  6f2e57:	89 90 b8 00 00 00    	mov    DWORD PTR [eax+0xb8],edx
  6f2e5d:	89 88 c4 00 00 00    	mov    DWORD PTR [eax+0xc4],ecx
  6f2e63:	c7 80 b0 00 00 00 af 	mov    DWORD PTR [eax+0xb0],0x8000deaf
  6f2e6a:	de 00 80
  6f2e6d:	33 c0                	xor    eax,eax
  6f2e6f:	c3                   	ret
  6f2e70:	b8 01 00 00 00       	mov    eax,0x1
  6f2e75:	c3                   	ret
  6f2e76:	cc                   	int3
  6f2e77:	cc                   	int3
  6f2e78:	cc                   	int3
  6f2e79:	cc                   	int3
  6f2e7a:	cc                   	int3
  6f2e7b:	cc                   	int3
  6f2e7c:	cc                   	int3
  6f2e7d:	cc                   	int3
  6f2e7e:	cc                   	int3
  6f2e7f:	cc                   	int3
  6f2e80:	8b 0d 9c 3f 11 01    	mov    ecx,DWORD PTR ds:0x1113f9c
  6f2e86:	55                   	push   ebp
  6f2e87:	56                   	push   esi
  6f2e88:	57                   	push   edi
  6f2e89:	8b 7c 24 14          	mov    edi,DWORD PTR [esp+0x14]
  6f2e8d:	8a 97 b4 02 00 00    	mov    dl,BYTE PTR [edi+0x2b4]
  6f2e93:	88 57 02             	mov    BYTE PTR [edi+0x2],dl
  6f2e96:	0f b6 97 cf 02 00 00 	movzx  edx,BYTE PTR [edi+0x2cf]
  6f2e9d:	8d 87 dc 01 00 00    	lea    eax,[edi+0x1dc]
  6f2ea3:	69 d2 08 08 00 00    	imul   edx,edx,0x808
  6f2ea9:	8d ac 0a 60 9a 06 00 	lea    ebp,[edx+ecx*1+0x69a60]
  6f2eb0:	33 f6                	xor    esi,esi
  6f2eb2:	39 75 00             	cmp    DWORD PTR [ebp+0x0],esi
  6f2eb5:	75 07                	jne    0x6f2ebe
  6f2eb7:	89 77 68             	mov    DWORD PTR [edi+0x68],esi
  6f2eba:	5f                   	pop    edi
  6f2ebb:	5e                   	pop    esi
  6f2ebc:	5d                   	pop    ebp
  6f2ebd:	c3                   	ret
  6f2ebe:	8b                   	.byte 0x8b
  6f2ebf:	89                   	.byte 0x89


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

0085a440 <.text+0x459440>:
  85a440:	53                   	push   ebx
  85a441:	55                   	push   ebp
  85a442:	8b 6c 24 0c          	mov    ebp,DWORD PTR [esp+0xc]
  85a446:	8b 5d 00             	mov    ebx,DWORD PTR [ebp+0x0]
  85a449:	56                   	push   esi
  85a44a:	57                   	push   edi
  85a44b:	33 ff                	xor    edi,edi
  85a44d:	33 f6                	xor    esi,esi
  85a44f:	90                   	nop
  85a450:	8b 8e 18 4b d4 00    	mov    ecx,DWORD PTR [esi+0xd44b18]
  85a456:	8b c3                	mov    eax,ebx
  85a458:	8a 10                	mov    dl,BYTE PTR [eax]
  85a45a:	3a 11                	cmp    dl,BYTE PTR [ecx]
  85a45c:	75 1a                	jne    0x85a478
  85a45e:	84 d2                	test   dl,dl
  85a460:	74 12                	je     0x85a474
  85a462:	8a 50 01             	mov    dl,BYTE PTR [eax+0x1]
  85a465:	3a 51 01             	cmp    dl,BYTE PTR [ecx+0x1]
  85a468:	75 0e                	jne    0x85a478
  85a46a:	83 c0 02             	add    eax,0x2
  85a46d:	83 c1 02             	add    ecx,0x2
  85a470:	84 d2                	test   dl,dl
  85a472:	75 e4                	jne    0x85a458
  85a474:	33 c0                	xor    eax,eax
  85a476:	eb 05                	jmp    0x85a47d
  85a478:	1b c0                	sbb    eax,eax
  85a47a:	83 d8 ff             	sbb    eax,0xffffffff
  85a47d:	85 c0                	test   eax,eax
  85a47f:	74 13                	je     0x85a494
  85a481:	83 c6 18             	add    esi,0x18
  85a484:	47                   	inc    edi
  85a485:	81 fe d0 1a 00 00    	cmp    esi,0x1ad0
  85a48b:	72 c3                	jb     0x85a450
  85a48d:	5f                   	pop    edi
  85a48e:	5e                   	pop    esi
  85a48f:	5d                   	pop    ebp
  85a490:	33 c0                	xor    eax,eax
  85a492:	5b                   	pop    ebx
  85a493:	c3                   	ret
  85a494:	8d 04 7f             	lea    eax,[edi+edi*2]
  85a497:	03 c0                	add    eax,eax
  85a499:	03 c0                	add    eax,eax
  85a49b:	8b 8c 00 18 4b d4 00 	mov    ecx,DWORD PTR [eax+eax*1+0xd44b18]
  85a4a2:	89 4d 00             	mov    DWORD PTR [ebp+0x0],ecx
  85a4a5:	8b 94 00 2c 4b d4 00 	mov    edx,DWORD PTR [eax+eax*1+0xd44b2c]
  85a4ac:	8b 4c 24 18          	mov    ecx,DWORD PTR [esp+0x18]
  85a4b0:	03 c0                	add    eax,eax
  85a4b2:	89 11                	mov    DWORD PTR [ecx],edx
  85a4b4:	8b 90 20 4b d4 00    	mov    edx,DWORD PTR [eax+0xd44b20]
  85a4ba:	8b 4c 24 1c          	mov    ecx,DWORD PTR [esp+0x1c]
  85a4be:	5f                   	pop    edi
  85a4bf:	89 11                	mov    DWORD PTR [ecx],edx
  85a4c1:	8b 90 24 4b d4 00    	mov    edx,DWORD PTR [eax+0xd44b24]
  85a4c7:	8b 4c 24 1c          	mov    ecx,DWORD PTR [esp+0x1c]
  85a4cb:	5e                   	pop    esi
  85a4cc:	5d                   	pop    ebp
  85a4cd:	89 11                	mov    DWORD PTR [ecx],edx
  85a4cf:	8b 80 28 4b d4 00    	mov    eax,DWORD PTR [eax+0xd44b28]
  85a4d5:	5b                   	pop    ebx
  85a4d6:	c3                   	ret
  85a4d7:	cc                   	int3
  85a4d8:	cc                   	int3
  85a4d9:	cc                   	int3
  85a4da:	cc                   	int3
  85a4db:	cc                   	int3
  85a4dc:	cc                   	int3
  85a4dd:	cc                   	int3
  85a4de:	cc                   	int3
  85a4df:	cc                   	int3
  85a4e0:	83 ec 08             	sub    esp,0x8
  85a4e3:	55                   	push   ebp
  85a4e4:	68 80 10 00 00       	push   0x1080
  85a4e9:	6a 00                	push   0x0
  85a4eb:	68 30 94 3f 02       	push   0x23f9430
  85a4f0:	e8 1b 1f 21 00       	call   0xa6c410
  85a4f5:	6a ff                	push   0xffffffff
  85a4f7:	6a 01                	push   0x1
  85a4f9:	68 c0 2b bd 00       	push   0xbd2bc0
  85a4fe:	6a 29                	push   0x29
  85a500:	33 ed                	xor    ebp,ebp
  85a502:	e8 59 4f be ff       	call   0x43f460
  85a507:	83 c4 1c             	add    esp,0x1c
  85a50a:	85 c0                	test   eax,eax
  85a50c:	0f 84 01 01 00 00    	je     0x85a613
  85a512:	8b 40 08             	mov    eax,DWORD PTR [eax+0x8]
  85a515:	8d 4c 24 04          	lea    ecx,[esp+0x4]
  85a519:	53                   	push   ebx
  85a51a:	51                   	push   ecx
  85a51b:	89 44 24 0c          	mov    DWORD PTR [esp+0xc],eax
  85a51f:	e8 cc 8e ca ff       	call   0x5033f0
  85a524:	83 c4 04             	add    esp,0x4
  85a527:	8b d8                	mov    ebx,eax
  85a529:	39 6c 24 08          	cmp    DWORD PTR [esp+0x8],ebp
  85a52d:	0f 84 df 00 00 00    	je     0x85a612
  85a533:	57                   	push   edi
  85a534:	bf b0 94 3f 02       	mov    edi,0x23f94b0
  85a539:	56                   	push   esi
  85a53a:	8d 9b 00 00 00 00    	lea    ebx,[ebx+0x0]
  85a540:	81 ff 30 a5 3f 02    	cmp    edi,0x23fa530
  85a546:	0f 84 c4 00 00 00    	je     0x85a610
  85a54c:	6a 40                	push   0x40
  85a54e:	8d                   	.byte 0x8d
  85a54f:	77                   	.byte 0x77


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

00628ca0 <.text+0x227ca0>:
  628ca0:	53                   	push   ebx
  628ca1:	55                   	push   ebp
  628ca2:	8b 6c 24 0c          	mov    ebp,DWORD PTR [esp+0xc]
  628ca6:	8b 5d 00             	mov    ebx,DWORD PTR [ebp+0x0]
  628ca9:	56                   	push   esi
  628caa:	57                   	push   edi
  628cab:	33 ff                	xor    edi,edi
  628cad:	33 f6                	xor    esi,esi
  628caf:	90                   	nop
  628cb0:	8b 8e b0 d0 c6 00    	mov    ecx,DWORD PTR [esi+0xc6d0b0]
  628cb6:	8b c3                	mov    eax,ebx
  628cb8:	8a 10                	mov    dl,BYTE PTR [eax]
  628cba:	3a 11                	cmp    dl,BYTE PTR [ecx]
  628cbc:	75 1a                	jne    0x628cd8
  628cbe:	84 d2                	test   dl,dl
  628cc0:	74 12                	je     0x628cd4
  628cc2:	8a 50 01             	mov    dl,BYTE PTR [eax+0x1]
  628cc5:	3a 51 01             	cmp    dl,BYTE PTR [ecx+0x1]
  628cc8:	75 0e                	jne    0x628cd8
  628cca:	83 c0 02             	add    eax,0x2
  628ccd:	83 c1 02             	add    ecx,0x2
  628cd0:	84 d2                	test   dl,dl
  628cd2:	75 e4                	jne    0x628cb8
  628cd4:	33 c0                	xor    eax,eax
  628cd6:	eb 05                	jmp    0x628cdd
  628cd8:	1b c0                	sbb    eax,eax
  628cda:	83 d8 ff             	sbb    eax,0xffffffff
  628cdd:	85 c0                	test   eax,eax
  628cdf:	74 13                	je     0x628cf4
  628ce1:	83 c6 18             	add    esi,0x18
  628ce4:	47                   	inc    edi
  628ce5:	81 fe b0 0a 00 00    	cmp    esi,0xab0
  628ceb:	72 c3                	jb     0x628cb0
  628ced:	5f                   	pop    edi
  628cee:	5e                   	pop    esi
  628cef:	5d                   	pop    ebp
  628cf0:	33 c0                	xor    eax,eax
  628cf2:	5b                   	pop    ebx
  628cf3:	c3                   	ret
  628cf4:	8d 04 7f             	lea    eax,[edi+edi*2]
  628cf7:	03 c0                	add    eax,eax
  628cf9:	03 c0                	add    eax,eax
  628cfb:	8b 8c 00 b0 d0 c6 00 	mov    ecx,DWORD PTR [eax+eax*1+0xc6d0b0]
  628d02:	03 c0                	add    eax,eax
  628d04:	89 4d 00             	mov    DWORD PTR [ebp+0x0],ecx
  628d07:	8b 90 b8 d0 c6 00    	mov    edx,DWORD PTR [eax+0xc6d0b8]
  628d0d:	8b 4c 24 18          	mov    ecx,DWORD PTR [esp+0x18]
  628d11:	5f                   	pop    edi
  628d12:	89 11                	mov    DWORD PTR [ecx],edx
  628d14:	8b 90 bc d0 c6 00    	mov    edx,DWORD PTR [eax+0xc6d0bc]
  628d1a:	8b 4c 24 18          	mov    ecx,DWORD PTR [esp+0x18]
  628d1e:	5e                   	pop    esi
  628d1f:	5d                   	pop    ebp
  628d20:	89 11                	mov    DWORD PTR [ecx],edx
  628d22:	8b 80 c0 d0 c6 00    	mov    eax,DWORD PTR [eax+0xc6d0c0]
  628d28:	5b                   	pop    ebx
  628d29:	c3                   	ret
  628d2a:	cc                   	int3
  628d2b:	cc                   	int3
  628d2c:	cc                   	int3
  628d2d:	cc                   	int3
  628d2e:	cc                   	int3
  628d2f:	cc                   	int3
  628d30:	68 6c 9a c5 00       	push   0xc59a6c
  628d35:	68 80 00 00 00       	push   0x80
  628d3a:	68 ff ff ff 7f       	push   0x7fffffff
  628d3f:	6a 00                	push   0x0
  628d41:	6a 00                	push   0x0
  628d43:	68 54 ff bf 00       	push   0xbfff54
  628d48:	e8 23 b0 f7 ff       	call   0x5a3d70
  628d4d:	68 6c 9a c5 00       	push   0xc59a6c
  628d52:	68 80 00 00 00       	push   0x80
  628d57:	6a 64                	push   0x64
  628d59:	6a 00                	push   0x0
  628d5b:	6a 14                	push   0x14
  628d5d:	68 fc 74 bf 00       	push   0xbf74fc
  628d62:	a3 48 2d be 02       	mov    ds:0x2be2d48,eax
  628d67:	e8 04 b0 f7 ff       	call   0x5a3d70
  628d6c:	68 6c 9a c5 00       	push   0xc59a6c
  628d71:	68 00 10 00 00       	push   0x1000
  628d76:	68 ff ff ff 7f       	push   0x7fffffff
  628d7b:	6a 00                	push   0x0
  628d7d:	68 28 23 00 00       	push   0x2328
  628d82:	68 ec 63 bf 00       	push   0xbf63ec
  628d87:	a3 38 2d be 02       	mov    ds:0x2be2d38,eax
  628d8c:	e8 df af f7 ff       	call   0x5a3d70
  628d91:	f3 0f 10 05 18 45 c4 	movss  xmm0,DWORD PTR ds:0xc44518
  628d98:	00
  628d99:	83 c4 48             	add    esp,0x48
  628d9c:	68 6c 9a c5 00       	push   0xc59a6c
  628da1:	68 80 00 00 00       	push   0x80
  628da6:	83 ec 0c             	sub    esp,0xc
  628da9:	f3 0f 11 44 24 08    	movss  DWORD PTR [esp+0x8],xmm0
  628daf:	0f                   	.byte 0xf


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

005fec20 <.text+0x1fdc20>:
  5fec20:	53                   	push   ebx
  5fec21:	55                   	push   ebp
  5fec22:	8b 6c 24 0c          	mov    ebp,DWORD PTR [esp+0xc]
  5fec26:	8b 5d 00             	mov    ebx,DWORD PTR [ebp+0x0]
  5fec29:	56                   	push   esi
  5fec2a:	57                   	push   edi
  5fec2b:	33 ff                	xor    edi,edi
  5fec2d:	33 f6                	xor    esi,esi
  5fec2f:	90                   	nop
  5fec30:	8b 8e 00 aa c6 00    	mov    ecx,DWORD PTR [esi+0xc6aa00]
  5fec36:	8b c3                	mov    eax,ebx
  5fec38:	8a 10                	mov    dl,BYTE PTR [eax]
  5fec3a:	3a 11                	cmp    dl,BYTE PTR [ecx]
  5fec3c:	75 1a                	jne    0x5fec58
  5fec3e:	84 d2                	test   dl,dl
  5fec40:	74 12                	je     0x5fec54
  5fec42:	8a 50 01             	mov    dl,BYTE PTR [eax+0x1]
  5fec45:	3a 51 01             	cmp    dl,BYTE PTR [ecx+0x1]
  5fec48:	75 0e                	jne    0x5fec58
  5fec4a:	83 c0 02             	add    eax,0x2
  5fec4d:	83 c1 02             	add    ecx,0x2
  5fec50:	84 d2                	test   dl,dl
  5fec52:	75 e4                	jne    0x5fec38
  5fec54:	33 c0                	xor    eax,eax
  5fec56:	eb 05                	jmp    0x5fec5d
  5fec58:	1b c0                	sbb    eax,eax
  5fec5a:	83 d8 ff             	sbb    eax,0xffffffff
  5fec5d:	85 c0                	test   eax,eax
  5fec5f:	74 13                	je     0x5fec74
  5fec61:	83 c6 18             	add    esi,0x18
  5fec64:	47                   	inc    edi
  5fec65:	81 fe b8 02 00 00    	cmp    esi,0x2b8
  5fec6b:	72 c3                	jb     0x5fec30
  5fec6d:	5f                   	pop    edi
  5fec6e:	5e                   	pop    esi
  5fec6f:	5d                   	pop    ebp
  5fec70:	33 c0                	xor    eax,eax
  5fec72:	5b                   	pop    ebx
  5fec73:	c3                   	ret
  5fec74:	8d 04 7f             	lea    eax,[edi+edi*2]
  5fec77:	03 c0                	add    eax,eax
  5fec79:	03 c0                	add    eax,eax
  5fec7b:	8b 8c 00 00 aa c6 00 	mov    ecx,DWORD PTR [eax+eax*1+0xc6aa00]
  5fec82:	03 c0                	add    eax,eax
  5fec84:	89 4d 00             	mov    DWORD PTR [ebp+0x0],ecx
  5fec87:	8b 90 08 aa c6 00    	mov    edx,DWORD PTR [eax+0xc6aa08]
  5fec8d:	8b 4c 24 18          	mov    ecx,DWORD PTR [esp+0x18]
  5fec91:	5f                   	pop    edi
  5fec92:	89 11                	mov    DWORD PTR [ecx],edx
  5fec94:	8b 90 0c aa c6 00    	mov    edx,DWORD PTR [eax+0xc6aa0c]
  5fec9a:	8b 4c 24 18          	mov    ecx,DWORD PTR [esp+0x18]
  5fec9e:	5e                   	pop    esi
  5fec9f:	5d                   	pop    ebp
  5feca0:	89 11                	mov    DWORD PTR [ecx],edx
  5feca2:	8b 80 10 aa c6 00    	mov    eax,DWORD PTR [eax+0xc6aa10]
  5feca8:	5b                   	pop    ebx
  5feca9:	c3                   	ret
  5fecaa:	cc                   	int3
  5fecab:	cc                   	int3
  5fecac:	cc                   	int3
  5fecad:	cc                   	int3
  5fecae:	cc                   	int3
  5fecaf:	cc                   	int3
  5fecb0:	55                   	push   ebp
  5fecb1:	8b 6c 24 0c          	mov    ebp,DWORD PTR [esp+0xc]
  5fecb5:	56                   	push   esi
  5fecb6:	8b 74 24 0c          	mov    esi,DWORD PTR [esp+0xc]
  5fecba:	57                   	push   edi
  5fecbb:	8b be 58 76 08 00    	mov    edi,DWORD PTR [esi+0x87658]
  5fecc1:	85 ff                	test   edi,edi
  5fecc3:	74 2f                	je     0x5fecf4
  5fecc5:	8b 96 48 6b 08 00    	mov    edx,DWORD PTR [esi+0x86b48]
  5feccb:	33 c0                	xor    eax,eax
  5feccd:	85 d2                	test   edx,edx
  5feccf:	7e 23                	jle    0x5fecf4
  5fecd1:	8d 8e 3c 4c 08 00    	lea    ecx,[esi+0x84c3c]
  5fecd7:	39 39                	cmp    DWORD PTR [ecx],edi
  5fecd9:	74 0d                	je     0x5fece8
  5fecdb:	40                   	inc    eax
  5fecdc:	81 c1 fc 00 00 00    	add    ecx,0xfc
  5fece2:	3b c2                	cmp    eax,edx
  5fece4:	7c f1                	jl     0x5fecd7
  5fece6:	eb 0c                	jmp    0x5fecf4
  5fece8:	39 45 00             	cmp    DWORD PTR [ebp+0x0],eax
  5feceb:	74 04                	je     0x5fecf1
  5feced:	c6 45 28 01          	mov    BYTE PTR [ebp+0x28],0x1
  5fecf1:	89 45 00             	mov    DWORD PTR [ebp+0x0],eax
  5fecf4:	8b be 5c 76 08 00    	mov    edi,DWORD PTR [esi+0x8765c]
  5fecfa:	85 ff                	test   edi,edi
  5fecfc:	74 2f                	je     0x5fed2d
  5fecfe:	8b 96 48 6b 08 00    	mov    edx,DWORD PTR [esi+0x86b48]
  5fed04:	33 c0                	xor    eax,eax
  5fed06:	85 d2                	test   edx,edx
  5fed08:	7e 23                	jle    0x5fed2d
  5fed0a:	8d 8e 3c 4c 08 00    	lea    ecx,[esi+0x84c3c]
  5fed10:	39 39                	cmp    DWORD PTR [ecx],edi
  5fed12:	75 05                	jne    0x5fed19
  5fed14:	39 45 08             	cmp    DWORD PTR [ebp+0x8],eax
  5fed17:	75 0d                	jne    0x5fed26
  5fed19:	40                   	inc    eax
  5fed1a:	81 c1 fc 00 00 00    	add    ecx,0xfc
  5fed20:	3b c2                	cmp    eax,edx
  5fed22:	7c ec                	jl     0x5fed10
  5fed24:	eb 07                	jmp    0x5fed2d
  5fed26:	c6 45 28 01          	mov    BYTE PTR [ebp+0x28],0x1
  5fed2a:	89 45 08             	mov    DWORD PTR [ebp+0x8],eax
  5fed2d:	8b 45 00             	mov    eax,DWORD PTR [ebp+0x0]


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

00666590 <.text+0x265590>:
  666590:	53                   	push   ebx
  666591:	55                   	push   ebp
  666592:	8b 6c 24 0c          	mov    ebp,DWORD PTR [esp+0xc]
  666596:	8b 5d 00             	mov    ebx,DWORD PTR [ebp+0x0]
  666599:	56                   	push   esi
  66659a:	57                   	push   edi
  66659b:	33 ff                	xor    edi,edi
  66659d:	33 f6                	xor    esi,esi
  66659f:	90                   	nop
  6665a0:	8b 8e 38 b0 d3 00    	mov    ecx,DWORD PTR [esi+0xd3b038]
  6665a6:	8b c3                	mov    eax,ebx
  6665a8:	8a 10                	mov    dl,BYTE PTR [eax]
  6665aa:	3a 11                	cmp    dl,BYTE PTR [ecx]
  6665ac:	75 1a                	jne    0x6665c8
  6665ae:	84 d2                	test   dl,dl
  6665b0:	74 12                	je     0x6665c4
  6665b2:	8a 50 01             	mov    dl,BYTE PTR [eax+0x1]
  6665b5:	3a 51 01             	cmp    dl,BYTE PTR [ecx+0x1]
  6665b8:	75 0e                	jne    0x6665c8
  6665ba:	83 c0 02             	add    eax,0x2
  6665bd:	83 c1 02             	add    ecx,0x2
  6665c0:	84 d2                	test   dl,dl
  6665c2:	75 e4                	jne    0x6665a8
  6665c4:	33 c0                	xor    eax,eax
  6665c6:	eb 05                	jmp    0x6665cd
  6665c8:	1b c0                	sbb    eax,eax
  6665ca:	83 d8 ff             	sbb    eax,0xffffffff
  6665cd:	85 c0                	test   eax,eax
  6665cf:	74 29                	je     0x6665fa
  6665d1:	83 c6 18             	add    esi,0x18
  6665d4:	47                   	inc    edi
  6665d5:	81 fe 70 17 00 00    	cmp    esi,0x1770
  6665db:	72 c3                	jb     0x6665a0
  6665dd:	8b 54 24 20          	mov    edx,DWORD PTR [esp+0x20]
  6665e1:	8b 44 24 1c          	mov    eax,DWORD PTR [esp+0x1c]
  6665e5:	8b 4c 24 18          	mov    ecx,DWORD PTR [esp+0x18]
  6665e9:	52                   	push   edx
  6665ea:	50                   	push   eax
  6665eb:	51                   	push   ecx
  6665ec:	55                   	push   ebp
  6665ed:	e8 9e 9b 00 00       	call   0x670190
  6665f2:	83 c4 10             	add    esp,0x10
  6665f5:	5f                   	pop    edi
  6665f6:	5e                   	pop    esi
  6665f7:	5d                   	pop    ebp
  6665f8:	5b                   	pop    ebx
  6665f9:	c3                   	ret
  6665fa:	8d 04 7f             	lea    eax,[edi+edi*2]
  6665fd:	03 c0                	add    eax,eax
  6665ff:	03 c0                	add    eax,eax
  666601:	8b 8c 00 38 b0 d3 00 	mov    ecx,DWORD PTR [eax+eax*1+0xd3b038]
  666608:	89 4d 00             	mov    DWORD PTR [ebp+0x0],ecx
  66660b:	8b 94 00 4c b0 d3 00 	mov    edx,DWORD PTR [eax+eax*1+0xd3b04c]
  666612:	8b 4c 24 18          	mov    ecx,DWORD PTR [esp+0x18]
  666616:	03 c0                	add    eax,eax
  666618:	89 11                	mov    DWORD PTR [ecx],edx
  66661a:	8b 90 40 b0 d3 00    	mov    edx,DWORD PTR [eax+0xd3b040]
  666620:	8b 4c 24 1c          	mov    ecx,DWORD PTR [esp+0x1c]
  666624:	5f                   	pop    edi
  666625:	89 11                	mov    DWORD PTR [ecx],edx
  666627:	8b 90 44 b0 d3 00    	mov    edx,DWORD PTR [eax+0xd3b044]
  66662d:	8b 4c 24 1c          	mov    ecx,DWORD PTR [esp+0x1c]
  666631:	5e                   	pop    esi
  666632:	5d                   	pop    ebp
  666633:	89 11                	mov    DWORD PTR [ecx],edx
  666635:	8b 80 48 b0 d3 00    	mov    eax,DWORD PTR [eax+0xd3b048]
  66663b:	5b                   	pop    ebx
  66663c:	c3                   	ret
  66663d:	cc                   	int3
  66663e:	cc                   	int3
  66663f:	cc                   	int3
  666640:	53                   	push   ebx
  666641:	8b 5c 24 0c          	mov    ebx,DWORD PTR [esp+0xc]
  666645:	55                   	push   ebp
  666646:	56                   	push   esi
  666647:	8b 74 24 10          	mov    esi,DWORD PTR [esp+0x10]
  66664b:	57                   	push   edi
  66664c:	8b fb                	mov    edi,ebx
  66664e:	69 ff 48 01 00 00    	imul   edi,edi,0x148
  666654:	03 fe                	add    edi,esi
  666656:	0f b6 87 08 02 00 00 	movzx  eax,BYTE PTR [edi+0x208]
  66665d:	8d af 08 02 00 00    	lea    ebp,[edi+0x208]
  666663:	89 44 24 18          	mov    DWORD PTR [esp+0x18],eax
  666667:	83 f8 02             	cmp    eax,0x2
  66666a:	0f 8e b1 00 00 00    	jle    0x666721
  666670:	80 7c 24 1c 00       	cmp    BYTE PTR [esp+0x1c],0x0
  666675:	74 4d                	je     0x6666c4
  666677:	8b 4c 24 20          	mov    ecx,DWORD PTR [esp+0x20]
  66667b:	8b 96 c4 95 00 00    	mov    edx,DWORD PTR [esi+0x95c4]
  666681:	6a 01                	push   0x1
  666683:	51                   	push   ecx
  666684:	52                   	push   edx
  666685:	68 c0 b1 bc 00       	push   0xbcb1c0
  66668a:	e8 91 3a de ff       	call   0x44a120
  66668f:	f3 0f 7e 87 a4 02 00 	movq   xmm0,QWORD PTR [edi+0x2a4]
  666696:	00
  666697:	8b 8f b4 02 00 00    	mov    ecx,DWORD PTR [edi+0x2b4]
  66669d:	83 c4 0c             	add    esp,0xc


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

00670190 <.text+0x26f190>:
  670190:	53                   	push   ebx
  670191:	55                   	push   ebp
  670192:	8b 6c 24 0c          	mov    ebp,DWORD PTR [esp+0xc]
  670196:	8b 5d 00             	mov    ebx,DWORD PTR [ebp+0x0]
  670199:	56                   	push   esi
  67019a:	57                   	push   edi
  67019b:	33 ff                	xor    edi,edi
  67019d:	33 f6                	xor    esi,esi
  67019f:	90                   	nop
  6701a0:	8b 8e 38 c8 d3 00    	mov    ecx,DWORD PTR [esi+0xd3c838]
  6701a6:	8b c3                	mov    eax,ebx
  6701a8:	8a 10                	mov    dl,BYTE PTR [eax]
  6701aa:	3a 11                	cmp    dl,BYTE PTR [ecx]
  6701ac:	75 1a                	jne    0x6701c8
  6701ae:	84 d2                	test   dl,dl
  6701b0:	74 12                	je     0x6701c4
  6701b2:	8a 50 01             	mov    dl,BYTE PTR [eax+0x1]
  6701b5:	3a 51 01             	cmp    dl,BYTE PTR [ecx+0x1]
  6701b8:	75 0e                	jne    0x6701c8
  6701ba:	83 c0 02             	add    eax,0x2
  6701bd:	83 c1 02             	add    ecx,0x2
  6701c0:	84 d2                	test   dl,dl
  6701c2:	75 e4                	jne    0x6701a8
  6701c4:	33 c0                	xor    eax,eax
  6701c6:	eb 05                	jmp    0x6701cd
  6701c8:	1b c0                	sbb    eax,eax
  6701ca:	83 d8 ff             	sbb    eax,0xffffffff
  6701cd:	85 c0                	test   eax,eax
  6701cf:	74 13                	je     0x6701e4
  6701d1:	83 c6 18             	add    esi,0x18
  6701d4:	47                   	inc    edi
  6701d5:	81 fe 88 08 00 00    	cmp    esi,0x888
  6701db:	72 c3                	jb     0x6701a0
  6701dd:	5f                   	pop    edi
  6701de:	5e                   	pop    esi
  6701df:	5d                   	pop    ebp
  6701e0:	33 c0                	xor    eax,eax
  6701e2:	5b                   	pop    ebx
  6701e3:	c3                   	ret
  6701e4:	8d 04 7f             	lea    eax,[edi+edi*2]
  6701e7:	03 c0                	add    eax,eax
  6701e9:	03 c0                	add    eax,eax
  6701eb:	8b 8c 00 38 c8 d3 00 	mov    ecx,DWORD PTR [eax+eax*1+0xd3c838]
  6701f2:	89 4d 00             	mov    DWORD PTR [ebp+0x0],ecx
  6701f5:	8b 94 00 4c c8 d3 00 	mov    edx,DWORD PTR [eax+eax*1+0xd3c84c]
  6701fc:	8b 4c 24 18          	mov    ecx,DWORD PTR [esp+0x18]
  670200:	03 c0                	add    eax,eax
  670202:	89 11                	mov    DWORD PTR [ecx],edx
  670204:	8b 90 40 c8 d3 00    	mov    edx,DWORD PTR [eax+0xd3c840]
  67020a:	8b 4c 24 1c          	mov    ecx,DWORD PTR [esp+0x1c]
  67020e:	5f                   	pop    edi
  67020f:	89 11                	mov    DWORD PTR [ecx],edx
  670211:	8b 90 44 c8 d3 00    	mov    edx,DWORD PTR [eax+0xd3c844]
  670217:	8b 4c 24 1c          	mov    ecx,DWORD PTR [esp+0x1c]
  67021b:	5e                   	pop    esi
  67021c:	5d                   	pop    ebp
  67021d:	89 11                	mov    DWORD PTR [ecx],edx
  67021f:	8b 80 48 c8 d3 00    	mov    eax,DWORD PTR [eax+0xd3c848]
  670225:	5b                   	pop    ebx
  670226:	c3                   	ret
  670227:	cc                   	int3
  670228:	cc                   	int3
  670229:	cc                   	int3
  67022a:	cc                   	int3
  67022b:	cc                   	int3
  67022c:	cc                   	int3
  67022d:	cc                   	int3
  67022e:	cc                   	int3
  67022f:	cc                   	int3
  670230:	81 ec 84 04 00 00    	sub    esp,0x484
  670236:	56                   	push   esi
  670237:	8b b4 24 8c 04 00 00 	mov    esi,DWORD PTR [esp+0x48c]
  67023e:	8b 06                	mov    eax,DWORD PTR [esi]
  670240:	50                   	push   eax
  670241:	e8 2a 2b e8 ff       	call   0x4f2d70
  670246:	83 c4 04             	add    esp,0x4
  670249:	83 be 54 01 00 00 00 	cmp    DWORD PTR [esi+0x154],0x0
  670250:	74 0d                	je     0x67025f
  670252:	e8 69 d4 1e 00       	call   0x85d6c0
  670257:	5e                   	pop    esi
  670258:	81 c4 84 04 00 00    	add    esp,0x484
  67025e:	c3                   	ret
  67025f:	57                   	push   edi
  670260:	0f b7 be d8 00 00 00 	movzx  edi,WORD PTR [esi+0xd8]
  670267:	66 83 ff 02          	cmp    di,0x2
  67026b:	75 0e                	jne    0x67027b
  67026d:	e8 ae d4 1e 00       	call   0x85d720
  670272:	5f                   	pop    edi
  670273:	5e                   	pop    esi
  670274:	81 c4 84 04 00 00    	add    esp,0x484
  67027a:	c3                   	ret
  67027b:	55                   	push   ebp
  67027c:	0f b7 ae 6c 01 00 00 	movzx  ebp,WORD PTR [esi+0x16c]
  670283:	66 85 ed             	test   bp,bp
  670286:	75 27                	jne    0x6702af
  670288:	83 be 68 01 00 00 00 	cmp    DWORD PTR [esi+0x168],0x0
  67028f:	74 09                	je     0x67029a
  670291:	56                   	push   esi
  670292:	e8 69 8b de ff       	call   0x458e00
  670297:	83 c4 04             	add    esp,0x4
  67029a:	6a 00                	push   0x0
  67029c:	56                   	push   esi
  67029d:	e8                   	.byte 0xe8
  67029e:	6e                   	outs   dx,BYTE PTR ds:[esi]
  67029f:	77                   	.byte 0x77


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

00539c40 <.text+0x138c40>:
  539c40:	53                   	push   ebx
  539c41:	55                   	push   ebp
  539c42:	8b 6c 24 0c          	mov    ebp,DWORD PTR [esp+0xc]
  539c46:	8b 5d 00             	mov    ebx,DWORD PTR [ebp+0x0]
  539c49:	56                   	push   esi
  539c4a:	57                   	push   edi
  539c4b:	33 ff                	xor    edi,edi
  539c4d:	33 f6                	xor    esi,esi
  539c4f:	90                   	nop
  539c50:	8b 8e 90 2c c6 00    	mov    ecx,DWORD PTR [esi+0xc62c90]
  539c56:	8b c3                	mov    eax,ebx
  539c58:	8a 10                	mov    dl,BYTE PTR [eax]
  539c5a:	3a 11                	cmp    dl,BYTE PTR [ecx]
  539c5c:	75 1a                	jne    0x539c78
  539c5e:	84 d2                	test   dl,dl
  539c60:	74 12                	je     0x539c74
  539c62:	8a 50 01             	mov    dl,BYTE PTR [eax+0x1]
  539c65:	3a 51 01             	cmp    dl,BYTE PTR [ecx+0x1]
  539c68:	75 0e                	jne    0x539c78
  539c6a:	83 c0 02             	add    eax,0x2
  539c6d:	83 c1 02             	add    ecx,0x2
  539c70:	84 d2                	test   dl,dl
  539c72:	75 e4                	jne    0x539c58
  539c74:	33 c0                	xor    eax,eax
  539c76:	eb 05                	jmp    0x539c7d
  539c78:	1b c0                	sbb    eax,eax
  539c7a:	83 d8 ff             	sbb    eax,0xffffffff
  539c7d:	85 c0                	test   eax,eax
  539c7f:	74 29                	je     0x539caa
  539c81:	83 c6 18             	add    esi,0x18
  539c84:	47                   	inc    edi
  539c85:	81 fe 90 0f 00 00    	cmp    esi,0xf90
  539c8b:	72 c3                	jb     0x539c50
  539c8d:	8b 54 24 20          	mov    edx,DWORD PTR [esp+0x20]
  539c91:	8b 44 24 1c          	mov    eax,DWORD PTR [esp+0x1c]
  539c95:	8b 4c 24 18          	mov    ecx,DWORD PTR [esp+0x18]
  539c99:	52                   	push   edx
  539c9a:	50                   	push   eax
  539c9b:	51                   	push   ecx
  539c9c:	55                   	push   ebp
  539c9d:	e8 ae 9d f6 ff       	call   0x4a3a50
  539ca2:	83 c4 10             	add    esp,0x10
  539ca5:	5f                   	pop    edi
  539ca6:	5e                   	pop    esi
  539ca7:	5d                   	pop    ebp
  539ca8:	5b                   	pop    ebx
  539ca9:	c3                   	ret
  539caa:	8d 04 7f             	lea    eax,[edi+edi*2]
  539cad:	03 c0                	add    eax,eax
  539caf:	03 c0                	add    eax,eax
  539cb1:	8b 8c 00 90 2c c6 00 	mov    ecx,DWORD PTR [eax+eax*1+0xc62c90]
  539cb8:	89 4d 00             	mov    DWORD PTR [ebp+0x0],ecx
  539cbb:	8b 94 00 a4 2c c6 00 	mov    edx,DWORD PTR [eax+eax*1+0xc62ca4]
  539cc2:	8b 4c 24 18          	mov    ecx,DWORD PTR [esp+0x18]
  539cc6:	03 c0                	add    eax,eax
  539cc8:	89 11                	mov    DWORD PTR [ecx],edx
  539cca:	8b 90 98 2c c6 00    	mov    edx,DWORD PTR [eax+0xc62c98]
  539cd0:	8b 4c 24 1c          	mov    ecx,DWORD PTR [esp+0x1c]
  539cd4:	5f                   	pop    edi
  539cd5:	89 11                	mov    DWORD PTR [ecx],edx
  539cd7:	8b 90 9c 2c c6 00    	mov    edx,DWORD PTR [eax+0xc62c9c]
  539cdd:	8b 4c 24 1c          	mov    ecx,DWORD PTR [esp+0x1c]
  539ce1:	5e                   	pop    esi
  539ce2:	5d                   	pop    ebp
  539ce3:	89 11                	mov    DWORD PTR [ecx],edx
  539ce5:	8b 80 a0 2c c6 00    	mov    eax,DWORD PTR [eax+0xc62ca0]
  539ceb:	5b                   	pop    ebx
  539cec:	c3                   	ret
  539ced:	cc                   	int3
  539cee:	cc                   	int3
  539cef:	cc                   	int3
  539cf0:	51                   	push   ecx
  539cf1:	56                   	push   esi
  539cf2:	33 f6                	xor    esi,esi
  539cf4:	89 74 24 04          	mov    DWORD PTR [esp+0x4],esi
  539cf8:	39 35 e0 45 18 02    	cmp    DWORD PTR ds:0x21845e0,esi
  539cfe:	0f 8e 44 01 00 00    	jle    0x539e48
  539d04:	53                   	push   ebx
  539d05:	55                   	push   ebp
  539d06:	57                   	push   edi
  539d07:	56                   	push   esi
  539d08:	e8 73 bf ed ff       	call   0x415c80
  539d0d:	56                   	push   esi
  539d0e:	e8 6d bf ed ff       	call   0x415c80
  539d13:	83 c4 08             	add    esp,0x8
  539d16:	8b f8                	mov    edi,eax
  539d18:	33 ed                	xor    ebp,ebp
  539d1a:	8d 9b 00 00 00 00    	lea    ebx,[ebx+0x0]
  539d20:	8b cd                	mov    ecx,ebp
  539d22:	83 e1 1f             	and    ecx,0x1f
  539d25:	b8 01 00 00 00       	mov    eax,0x1
  539d2a:	d3 e0                	shl    eax,cl
  539d2c:	8b cd                	mov    ecx,ebp
  539d2e:	c1 f9 05             	sar    ecx,0x5
  539d31:	85 84 8f d8 02 00 00 	test   DWORD PTR [edi+ecx*4+0x2d8],eax
  539d38:	0f 84 c9 00 00 00    	je     0x539e07
  539d3e:	8b d5                	mov    edx,ebp
  539d40:	c1 e2 04             	shl    edx,0x4
  539d43:	03 d5                	add    edx,ebp
  539d45:	0f b7 f2             	movzx  esi,dx
  539d48:	c1 e6 04             	shl    esi,0x4
  539d4b:	03                   	.byte 0x3
  539d4c:	b7 a0                	mov    bh,0xa0
  539d4e:	02 00                	add    al,BYTE PTR [eax]


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

004a3a50 <.text+0xa2a50>:
  4a3a50:	53                   	push   ebx
  4a3a51:	55                   	push   ebp
  4a3a52:	8b 6c 24 0c          	mov    ebp,DWORD PTR [esp+0xc]
  4a3a56:	8b 5d 00             	mov    ebx,DWORD PTR [ebp+0x0]
  4a3a59:	56                   	push   esi
  4a3a5a:	57                   	push   edi
  4a3a5b:	33 ff                	xor    edi,edi
  4a3a5d:	33 f6                	xor    esi,esi
  4a3a5f:	90                   	nop
  4a3a60:	8b 8e a8 3c c6 00    	mov    ecx,DWORD PTR [esi+0xc63ca8]
  4a3a66:	8b c3                	mov    eax,ebx
  4a3a68:	8a 10                	mov    dl,BYTE PTR [eax]
  4a3a6a:	3a 11                	cmp    dl,BYTE PTR [ecx]
  4a3a6c:	75 1a                	jne    0x4a3a88
  4a3a6e:	84 d2                	test   dl,dl
  4a3a70:	74 12                	je     0x4a3a84
  4a3a72:	8a 50 01             	mov    dl,BYTE PTR [eax+0x1]
  4a3a75:	3a 51 01             	cmp    dl,BYTE PTR [ecx+0x1]
  4a3a78:	75 0e                	jne    0x4a3a88
  4a3a7a:	83 c0 02             	add    eax,0x2
  4a3a7d:	83 c1 02             	add    ecx,0x2
  4a3a80:	84 d2                	test   dl,dl
  4a3a82:	75 e4                	jne    0x4a3a68
  4a3a84:	33 c0                	xor    eax,eax
  4a3a86:	eb 05                	jmp    0x4a3a8d
  4a3a88:	1b c0                	sbb    eax,eax
  4a3a8a:	83 d8 ff             	sbb    eax,0xffffffff
  4a3a8d:	85 c0                	test   eax,eax
  4a3a8f:	74 13                	je     0x4a3aa4
  4a3a91:	83 c6 18             	add    esi,0x18
  4a3a94:	47                   	inc    edi
  4a3a95:	81 fe 50 04 00 00    	cmp    esi,0x450
  4a3a9b:	72 c3                	jb     0x4a3a60
  4a3a9d:	5f                   	pop    edi
  4a3a9e:	5e                   	pop    esi
  4a3a9f:	5d                   	pop    ebp
  4a3aa0:	33 c0                	xor    eax,eax
  4a3aa2:	5b                   	pop    ebx
  4a3aa3:	c3                   	ret
  4a3aa4:	8d 04 7f             	lea    eax,[edi+edi*2]
  4a3aa7:	03 c0                	add    eax,eax
  4a3aa9:	03 c0                	add    eax,eax
  4a3aab:	8b 8c 00 a8 3c c6 00 	mov    ecx,DWORD PTR [eax+eax*1+0xc63ca8]
  4a3ab2:	89 4d 00             	mov    DWORD PTR [ebp+0x0],ecx
  4a3ab5:	8b 94 00 bc 3c c6 00 	mov    edx,DWORD PTR [eax+eax*1+0xc63cbc]
  4a3abc:	8b 4c 24 18          	mov    ecx,DWORD PTR [esp+0x18]
  4a3ac0:	03 c0                	add    eax,eax
  4a3ac2:	89 11                	mov    DWORD PTR [ecx],edx
  4a3ac4:	8b 90 b0 3c c6 00    	mov    edx,DWORD PTR [eax+0xc63cb0]
  4a3aca:	8b 4c 24 1c          	mov    ecx,DWORD PTR [esp+0x1c]
  4a3ace:	5f                   	pop    edi
  4a3acf:	89 11                	mov    DWORD PTR [ecx],edx
  4a3ad1:	8b 90 b4 3c c6 00    	mov    edx,DWORD PTR [eax+0xc63cb4]
  4a3ad7:	8b 4c 24 1c          	mov    ecx,DWORD PTR [esp+0x1c]
  4a3adb:	5e                   	pop    esi
  4a3adc:	5d                   	pop    ebp
  4a3add:	89 11                	mov    DWORD PTR [ecx],edx
  4a3adf:	8b 80 b8 3c c6 00    	mov    eax,DWORD PTR [eax+0xc63cb8]
  4a3ae5:	5b                   	pop    ebx
  4a3ae6:	c3                   	ret
  4a3ae7:	cc                   	int3
  4a3ae8:	cc                   	int3
  4a3ae9:	cc                   	int3
  4a3aea:	cc                   	int3
  4a3aeb:	cc                   	int3
  4a3aec:	cc                   	int3
  4a3aed:	cc                   	int3
  4a3aee:	cc                   	int3
  4a3aef:	cc                   	int3
  4a3af0:	8b 44 24 04          	mov    eax,DWORD PTR [esp+0x4]
  4a3af4:	8b 80 68 01 00 00    	mov    eax,DWORD PTR [eax+0x168]
  4a3afa:	d9 80 b0 01 00 00    	fld    DWORD PTR [eax+0x1b0]
  4a3b00:	8b 4c 24 08          	mov    ecx,DWORD PTR [esp+0x8]
  4a3b04:	d9 98 bc 01 00 00    	fstp   DWORD PTR [eax+0x1bc]
  4a3b0a:	d9 80 b4 01 00 00    	fld    DWORD PTR [eax+0x1b4]
  4a3b10:	d9 98 c0 01 00 00    	fstp   DWORD PTR [eax+0x1c0]
  4a3b16:	d9 80 b8 01 00 00    	fld    DWORD PTR [eax+0x1b8]
  4a3b1c:	d9 98 c4 01 00 00    	fstp   DWORD PTR [eax+0x1c4]
  4a3b22:	d9 80 c8 01 00 00    	fld    DWORD PTR [eax+0x1c8]
  4a3b28:	d9 98 d4 01 00 00    	fstp   DWORD PTR [eax+0x1d4]
  4a3b2e:	d9 80 cc 01 00 00    	fld    DWORD PTR [eax+0x1cc]
  4a3b34:	d9 98 d8 01 00 00    	fstp   DWORD PTR [eax+0x1d8]
  4a3b3a:	d9 80 d0 01 00 00    	fld    DWORD PTR [eax+0x1d0]
  4a3b40:	d9 98 dc 01 00 00    	fstp   DWORD PTR [eax+0x1dc]
  4a3b46:	d9 01                	fld    DWORD PTR [ecx]
  4a3b48:	d9 98 b0 01 00 00    	fstp   DWORD PTR [eax+0x1b0]
  4a3b4e:	d9 41 04             	fld    DWORD PTR [ecx+0x4]
  4a3b51:	d9 98 b4 01 00 00    	fstp   DWORD PTR [eax+0x1b4]
  4a3b57:	d9 41 08             	fld    DWORD PTR [ecx+0x8]
  4a3b5a:	d9 98 b8 01 00 00    	fstp   DWORD PTR [eax+0x1b8]
