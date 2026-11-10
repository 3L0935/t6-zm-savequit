
/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     format de fichier pei-i386


Déassemblage de la section .text :

00821d30 <.text+0x420d30>:
  821d30:	8b 44 24 04          	mov    eax,DWORD PTR [esp+0x4]
  821d34:	8b c8                	mov    ecx,eax
  821d36:	83 ec 0c             	sub    esp,0xc
  821d39:	c1 e9 10             	shr    ecx,0x10
  821d3c:	56                   	push   esi
  821d3d:	85 c9                	test   ecx,ecx
  821d3f:	75 31                	jne    0x821d72
  821d41:	0f b7 c0             	movzx  eax,ax
  821d44:	8b f0                	mov    esi,eax
  821d46:	69 f6 1c 03 00 00    	imul   esi,esi,0x31c
  821d4c:	81 c6 c0 13 1c 02    	add    esi,0x21c13c0
  821d52:	39 8e 54 01 00 00    	cmp    DWORD PTR [esi+0x154],ecx
  821d58:	75 29                	jne    0x821d83
  821d5a:	50                   	push   eax
  821d5b:	68 c8 50 c2 00       	push   0xc250c8
  821d60:	e8 bb 83 c2 ff       	call   0x44a120
  821d65:	50                   	push   eax
  821d66:	6a 00                	push   0x0
  821d68:	e8 73 4a e9 ff       	call   0x6b67e0
  821d6d:	83 c4 10             	add    esp,0x10
  821d70:	eb 11                	jmp    0x821d83
  821d72:	68 50 b1 c4 00       	push   0xc4b150
  821d77:	6a 00                	push   0x0
  821d79:	e8 62 4a e9 ff       	call   0x6b67e0
  821d7e:	83 c4 08             	add    esp,0x8
  821d81:	33 f6                	xor    esi,esi
  821d83:	8d 54 24 04          	lea    edx,[esp+0x4]
  821d87:	52                   	push   edx
  821d88:	6a 00                	push   0x0
  821d8a:	6a 00                	push   0x0
  821d8c:	e8 6f 93 c9 ff       	call   0x4bb100
  821d91:	56                   	push   esi
  821d92:	e8 29 0f e6 ff       	call   0x682cc0
  821d97:	8b 86 54 01 00 00    	mov    eax,DWORD PTR [esi+0x154]
  821d9d:	f3 0f 10 44 24 14    	movss  xmm0,DWORD PTR [esp+0x14]
  821da3:	f3 0f 11 40 28       	movss  DWORD PTR [eax+0x28],xmm0
  821da8:	f3 0f 10 44 24 18    	movss  xmm0,DWORD PTR [esp+0x18]
  821dae:	f3 0f 11 40 2c       	movss  DWORD PTR [eax+0x2c],xmm0
  821db3:	f3 0f 10 44 24 1c    	movss  xmm0,DWORD PTR [esp+0x1c]
  821db9:	f3 0f 11 40 30       	movss  DWORD PTR [eax+0x30],xmm0
  821dbe:	8b 86 54 01 00 00    	mov    eax,DWORD PTR [esi+0x154]
  821dc4:	f3 0f 10 40 30       	movss  xmm0,DWORD PTR [eax+0x30]
  821dc9:	f3 0f 58 05 24 dd bf 	addss  xmm0,DWORD PTR ds:0xbfdd24
  821dd0:	00 
  821dd1:	f3 0f 11 40 30       	movss  DWORD PTR [eax+0x30],xmm0
  821dd6:	8b 86 54 01 00 00    	mov    eax,DWORD PTR [esi+0x154]
  821ddc:	83 b0 fc 00 00 00 02 	xor    DWORD PTR [eax+0xfc],0x2
  821de3:	8b 86 54 01 00 00    	mov    eax,DWORD PTR [esi+0x154]
  821de9:	6a 01                	push   0x1
  821deb:	6a 01                	push   0x1
  821ded:	56                   	push   esi
  821dee:	50                   	push   eax
  821def:	e8 ec 3a d7 ff       	call   0x5958e0
  821df4:	8b 86 54 01 00 00    	mov    eax,DWORD PTR [esi+0x154]
  821dfa:	d9 40 28             	fld    DWORD PTR [eax+0x28]
  821dfd:	56                   	push   esi
  821dfe:	d9 9e 34 01 00 00    	fstp   DWORD PTR [esi+0x134]
  821e04:	d9 40 2c             	fld    DWORD PTR [eax+0x2c]
  821e07:	d9 9e 38 01 00 00    	fstp   DWORD PTR [esi+0x138]
  821e0d:	d9 40 30             	fld    DWORD PTR [eax+0x30]
  821e10:	d9 9e 3c 01 00 00    	fstp   DWORD PTR [esi+0x13c]
  821e16:	e8 65 dc e5 ff       	call   0x67fa80
  821e1b:	83 c4 24             	add    esp,0x24
  821e1e:	5e                   	pop    esi
  821e1f:	83 c4 0c             	add    esp,0xc
  821e22:	c3                   	ret
