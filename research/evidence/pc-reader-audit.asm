
/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

006a8750 <.text+0x2a7750>:
  6a8750:	a1 9c 3f 11 01       	mov    eax,ds:0x1113f9c
  6a8755:	8b 90 a8 80 04 00    	mov    edx,DWORD PTR [eax+0x480a8]
  6a875b:	8d 88 a8 80 04 00    	lea    ecx,[eax+0x480a8]
  6a8761:	89 90 60 0b 08 00    	mov    DWORD PTR [eax+0x80b60],edx
  6a8767:	d9 41 28             	fld    DWORD PTR [ecx+0x28]
  6a876a:	d9 98 64 0b 08 00    	fstp   DWORD PTR [eax+0x80b64]
  6a8770:	05 7c 0b 08 00       	add    eax,0x80b7c
  6a8775:	d9 41 2c             	fld    DWORD PTR [ecx+0x2c]
  6a8778:	50                   	push   eax
  6a8779:	d9 58 ec             	fstp   DWORD PTR [eax-0x14]
  6a877c:	51                   	push   ecx
  6a877d:	d9 41 30             	fld    DWORD PTR [ecx+0x30]
  6a8780:	d9 58 f0             	fstp   DWORD PTR [eax-0x10]
  6a8783:	d9 81 f8 01 00 00    	fld    DWORD PTR [ecx+0x1f8]
  6a8789:	d9 58 f4             	fstp   DWORD PTR [eax-0xc]
  6a878c:	d9 81 fc 01 00 00    	fld    DWORD PTR [ecx+0x1fc]
  6a8792:	d9 58 f8             	fstp   DWORD PTR [eax-0x8]
  6a8795:	d9 81 00 02 00 00    	fld    DWORD PTR [ecx+0x200]
  6a879b:	d9 58 fc             	fstp   DWORD PTR [eax-0x4]
  6a879e:	e8 5d 30 05 00       	call   0x6fb800
  6a87a3:	83 c4 08             	add    esp,0x8
  6a87a6:	c3                   	ret


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

006fb800 <.text+0x2fa800>:
  6fb800:	8b 44 24 04          	mov    eax,DWORD PTR [esp+0x4]
  6fb804:	8b 50 18             	mov    edx,DWORD PTR [eax+0x18]
  6fb807:	8b 4c 24 08          	mov    ecx,DWORD PTR [esp+0x8]
  6fb80b:	89 11                	mov    DWORD PTR [ecx],edx
  6fb80d:	8b 90 28 02 00 00    	mov    edx,DWORD PTR [eax+0x228]
  6fb813:	89 51 04             	mov    DWORD PTR [ecx+0x4],edx
  6fb816:	0f b7 90 58 01 00 00 	movzx  edx,WORD PTR [eax+0x158]
  6fb81d:	66 89 51 08          	mov    WORD PTR [ecx+0x8],dx
  6fb821:	f3 0f 7e 80 5c 01 00 	movq   xmm0,QWORD PTR [eax+0x15c]
  6fb828:	00
  6fb829:	66 0f d6 41 0c       	movq   QWORD PTR [ecx+0xc],xmm0
  6fb82e:	f3 0f 7e 80 64 01 00 	movq   xmm0,QWORD PTR [eax+0x164]
  6fb835:	00
  6fb836:	66 0f d6 41 14       	movq   QWORD PTR [ecx+0x14],xmm0
  6fb83b:	0f b7 90 7c 01 00 00 	movzx  edx,WORD PTR [eax+0x17c]
  6fb842:	66 89 51 1c          	mov    WORD PTR [ecx+0x1c],dx
  6fb846:	f3 0f 7e 80 80 01 00 	movq   xmm0,QWORD PTR [eax+0x180]
  6fb84d:	00
  6fb84e:	66 0f d6 41 20       	movq   QWORD PTR [ecx+0x20],xmm0
  6fb853:	f3 0f 7e 80 88 01 00 	movq   xmm0,QWORD PTR [eax+0x188]
  6fb85a:	00
  6fb85b:	66 0f d6 41 28       	movq   QWORD PTR [ecx+0x28],xmm0
  6fb860:	c3                   	ret
  6fb861:	cc                   	int3
  6fb862:	cc                   	int3
  6fb863:	cc                   	int3
  6fb864:	cc                   	int3
  6fb865:	cc                   	int3
  6fb866:	cc                   	int3
  6fb867:	cc                   	int3
  6fb868:	cc                   	int3
  6fb869:	cc                   	int3
  6fb86a:	cc                   	int3
  6fb86b:	cc                   	int3
  6fb86c:	cc                   	int3
  6fb86d:	cc                   	int3
  6fb86e:	cc                   	int3
  6fb86f:	cc                   	int3
  6fb870:	8b 44 24 04          	mov    eax,DWORD PTR [esp+0x4]
  6fb874:	8b 08                	mov    ecx,DWORD PTR [eax]
  6fb876:	6a ff                	push   0xffffffff
  6fb878:	51                   	push   ecx
  6fb879:	ff 15 90 a1 b6 00    	call   DWORD PTR ds:0xb6a190
  6fb87f:	c3                   	ret
  6fb880:	83 ec 08             	sub    esp,0x8
  6fb883:	57                   	push   edi
  6fb884:	68 00 0c 00 00       	push   0xc00
  6fb889:	8d 4c 24 08          	lea    ecx,[esp+0x8]
  6fb88d:	e8 0e f5 f3 ff       	call   0x63ada0
  6fb892:	8d 4c 24 04          	lea    ecx,[esp+0x4]
  6fb896:	e8 45 b0 ec ff       	call   0x5c68e0
  6fb89b:	8b f8                	mov    edi,eax
  6fb89d:	85 ff                	test   edi,edi
  6fb89f:	0f 84 96 00 00 00    	je     0x6fb93b
  6fb8a5:	56                   	push   esi
  6fb8a6:	8b 74 24 14          	mov    esi,DWORD PTR [esp+0x14]
  6fb8aa:	56                   	push   esi
  6fb8ab:	e8 c0 59 f7 ff       	call   0x671270
  6fb8b0:	68 80 00 00 00       	push   0x80
  6fb8b5:	03 f0                	add    esi,eax
  6fb8b7:	57                   	push   edi
  6fb8b8:	56                   	push   esi
  6fb8b9:	e8 72 8a f1 ff       	call   0x614330
  6fb8be:	68 dc 06 00 00       	push   0x6dc
  6fb8c3:	6a 00                	push   0x0
  6fb8c5:	68 90 6f 95 02       	push   0x2956f90
  6fb8ca:	e8 41 0b 37 00       	call   0xa6c410
  6fb8cf:	83 c4 1c             	add    esp,0x1c
  6fb8d2:	e8 b9 12 f2 ff       	call   0x61cb90
  6fb8d7:	5e                   	pop    esi
  6fb8d8:	85 c0                	test   eax,eax
  6fb8da:	74 5f                	je     0x6fb93b
  6fb8dc:	83 38 01             	cmp    DWORD PTR [eax],0x1
  6fb8df:	75 5a                	jne    0x6fb93b
  6fb8e1:	6a 05                	push   0x5
  6fb8e3:	68 d4 54 d5 00       	push   0xd554d4
  6fb8e8:	6a 05                	push   0x5
  6fb8ea:	e8 81 d3 19 00       	call   0x898c70
  6fb8ef:	83 c4 0c             	add    esp,0xc
  6fb8f2:	84 c0                	test   al,al
  6fb8f4:	74 45                	je     0x6fb93b
  6fb8f6:	e8 a5 18 1a 00       	call   0x89d1a0
  6fb8fb:	84 c0                	test   al,al
  6fb8fd:	74 3c                	je     0x6fb93b
  6fb8ff:	e8 6c 19 1a 00       	call   0x89d270
  6fb904:	68 00 dc 95 02       	push   0x295dc00
  6fb909:	68 c0 d2 89 00       	push   0x89d2c0
  6fb90e:	68 8c 16 c3 00       	push   0xc3168c
  6fb913:	e8 88 09 de ff       	call   0x4dc2a0
  6fb918:	83 c4 0c             	add    esp,0xc
  6fb91b:	80 3d df 6f 95 02 00 	cmp    BYTE PTR ds:0x2956fdf,0x0
  6fb922:	74 07                	je     0x6fb92b
  6fb924:	c6 05 6a 76 95 02 01 	mov    BYTE PTR ds:0x295766a,0x1
  6fb92b:	8d 4c 24 04          	lea    ecx,[esp+0x4]
  6fb92f:	e8 fc 9b e6 ff       	call   0x565530
  6fb934:	b0 01                	mov    al,0x1
  6fb936:	5f                   	pop    edi
  6fb937:	83 c4 08             	add    esp,0x8
  6fb93a:	c3                   	ret
  6fb93b:	8d 4c 24 04          	lea    ecx,[esp+0x4]
  6fb93f:	e8 ec 9b e6 ff       	call   0x565530
  6fb944:	32 c0                	xor    al,al
  6fb946:	5f                   	pop    edi
  6fb947:	83 c4 08             	add    esp,0x8
  6fb94a:	c3                   	ret
  6fb94b:	cc                   	int3
  6fb94c:	cc                   	int3
  6fb94d:	cc                   	int3
  6fb94e:	cc                   	int3
  6fb94f:	cc                   	int3
  6fb950:	80 3d 10 eb 20 03 00 	cmp    BYTE PTR ds:0x320eb10,0x0
  6fb957:	75 2f                	jne    0x6fb988
  6fb959:	56                   	push   esi
  6fb95a:	33 f6                	xor    esi,esi
  6fb95c:	8d 64 24 00          	lea    esp,[esp+0x0]
  6fb960:	8b 86 00 e5 01 01    	mov    eax,DWORD PTR [esi+0x101e500]
  6fb966:	50                   	push   eax
  6fb967:	e8 14 6e f1 ff       	call   0x612780
  6fb96c:	89 86 70 e9 20 03    	mov    DWORD PTR [esi+0x320e970],eax
  6fb972:	83 c6 04             	add    esi,0x4
  6fb975:	83 c4 04             	add    esp,0x4
  6fb978:	81 fe fc 00 00 00    	cmp    esi,0xfc
  6fb97e:	72 e0                	jb     0x6fb960
  6fb980:	c6 05 10 eb 20 03 01 	mov    BYTE PTR ds:0x320eb10,0x1
  6fb987:	5e                   	pop    esi
  6fb988:	c3                   	ret
  6fb989:	cc                   	int3
  6fb98a:	cc                   	int3
  6fb98b:	cc                   	int3
  6fb98c:	cc                   	int3
  6fb98d:	cc                   	int3
  6fb98e:	cc                   	int3
  6fb98f:	cc                   	int3
  6fb990:	6a 00                	push   0x0
  6fb992:	6a 00                	push   0x0
  6fb994:	6a 00                	push   0x0
  6fb996:	6a 00                	push   0x0
  6fb998:	ff 15 8c a1 b6 00    	call   DWORD PTR ds:0xb6a18c
  6fb99e:	a3 f0 00 85 02       	mov    ds:0x28500f0,eax
  6fb9a3:	c3                   	ret
  6fb9a4:	cc                   	int3
  6fb9a5:	cc                   	int3
  6fb9a6:	cc                   	int3
  6fb9a7:	cc                   	int3
  6fb9a8:	cc                   	int3
  6fb9a9:	cc                   	int3
  6fb9aa:	cc                   	int3
  6fb9ab:	cc                   	int3
  6fb9ac:	cc                   	int3
  6fb9ad:	cc                   	int3
  6fb9ae:	cc                   	int3
  6fb9af:	cc                   	int3
  6fb9b0:	8b 44 24 04          	mov    eax,DWORD PTR [esp+0x4]
  6fb9b4:	80 b8 fb 00 00 00 00 	cmp    BYTE PTR [eax+0xfb],0x0
  6fb9bb:	74 1c                	je     0x6fb9d9
  6fb9bd:	f7 80 88 01 00 00 00 	test   DWORD PTR [eax+0x188],0x2000
  6fb9c4:	20 00 00
  6fb9c7:	75 10                	jne    0x6fb9d9
  6fb9c9:	68 d0 fe 82 00       	push   0x82fed0
  6fb9ce:	6a 01                	push   0x1
  6fb9d0:	50                   	push   eax
  6fb9d1:	e8 0a 87 e9 ff       	call   0x5940e0
  6fb9d6:	83 c4 0c             	add    esp,0xc
  6fb9d9:	c3                   	ret
  6fb9da:	cc                   	int3
  6fb9db:	cc                   	int3
  6fb9dc:	cc                   	int3
  6fb9dd:	cc                   	int3
  6fb9de:	cc                   	int3
  6fb9df:	cc                   	int3
  6fb9e0:	a1 3c 56 01 01       	mov    eax,ds:0x101563c
  6fb9e5:	8b 4c 24 04          	mov    ecx,DWORD PTR [esp+0x4]
  6fb9e9:	50                   	push   eax
  6fb9ea:	68 d8 a6 ed 02       	push   0x2eda6d8
  6fb9ef:	51                   	push   ecx
  6fb9f0:	68 78 ff c7 00       	push   0xc7ff78
  6fb9f5:	e8 c6 51 eb ff       	call   0x5b0bc0
  6fb9fa:	83 c4 10             	add    esp,0x10
  6fb9fd:	c3                   	ret
  6fb9fe:	cc                   	int3
  6fb9ff:	cc                   	int3
  6fba00:	8b 4c 24 04          	mov    ecx,DWORD PTR [esp+0x4]
  6fba04:	8b 01                	mov    eax,DWORD PTR [ecx]
  6fba06:	8d 04 80             	lea    eax,[eax+eax*4]
  6fba09:	8b 04 85 10 91 d5 00 	mov    eax,DWORD PTR [eax*4+0xd59110]
  6fba10:	89 4c 24 04          	mov    DWORD PTR [esp+0x4],ecx
  6fba14:	ff e0                	jmp    eax
  6fba16:	cc                   	int3
  6fba17:	cc                   	int3
  6fba18:	cc                   	int3
  6fba19:	cc                   	int3
  6fba1a:	cc                   	int3
  6fba1b:	cc                   	int3
  6fba1c:	cc                   	int3
  6fba1d:	cc                   	int3
  6fba1e:	cc                   	int3
  6fba1f:	cc                   	int3
  6fba20:	53                   	push   ebx
  6fba21:	56                   	push   esi
  6fba22:	57                   	push   edi
  6fba23:	be 70 ad f2 02       	mov    esi,0x2f2ad70
  6fba28:	32 db                	xor    bl,bl
  6fba2a:	8d 9b 00 00 00 00    	lea    ebx,[ebx+0x0]
  6fba30:	38 5e f8             	cmp    BYTE PTR [esi-0x8],bl
  6fba33:	74 60                	je     0x6fba95
  6fba35:	8b be b8 05 00 00    	mov    edi,DWORD PTR [esi+0x5b8]
  6fba3b:	38 5e 47             	cmp    BYTE PTR [esi+0x47],bl
  6fba3e:	74 2c                	je     0x6fba6c
  6fba40:	38 5e 08             	cmp    BYTE PTR [esi+0x8],bl
  6fba43:	74 24                	je     0x6fba69
  6fba45:	e8 f6 55 01 00       	call   0x711040
  6fba4a:	e8 b1 91 ff ff       	call   0x6f4c00
  6fba4f:	50                   	push   eax
  6fba50:	56                   	push   esi
  6fba51:	e8 4a 8d e4 ff       	call   0x5447a0
  6fba56:	56                   	push   esi
  6fba57:	e8 34 53 33 00       	call   0xa30d90
  6fba5c:	83 c4 0c             	add    esp,0xc
  6fba5f:	e8 0c 33 22 00       	call   0x91ed70
  6fba64:	e8 27 56 01 00       	call   0x711090
  6fba69:	88 5e 47             	mov    BYTE PTR [esi+0x47],bl
  6fba6c:	56                   	push   esi
  6fba6d:	57                   	push   edi
  6fba6e:	e8 4d a8 ec ff       	call   0x5c62c0
  6fba73:	c6 46 f9 01          	mov    BYTE PTR [esi-0x7],0x1
  6fba77:	e8 84 91 ff ff       	call   0x6f4c00
  6fba7c:	50                   	push   eax
  6fba7d:	56                   	push   esi
  6fba7e:	e8 1d 8d e4 ff       	call   0x5447a0
  6fba83:	56                   	push   esi
  6fba84:	88 5e f9             	mov    BYTE PTR [esi-0x7],bl
  6fba87:	e8 44 51 f4 ff       	call   0x640bd0
  6fba8c:	88 5e 08             	mov    BYTE PTR [esi+0x8],bl
  6fba8f:	83 c4 14             	add    esp,0x14
  6fba92:	88 5e f8             	mov    BYTE PTR [esi-0x8],bl
  6fba95:	81 c6 a0 07 00 00    	add    esi,0x7a0
  6fba9b:	81 fe 30 db f2 02    	cmp    esi,0x2f2db30
  6fbaa1:	7c 8d                	jl     0x6fba30
  6fbaa3:	5f                   	pop    edi
  6fbaa4:	5e                   	pop    esi
  6fbaa5:	5b                   	pop    ebx
  6fbaa6:	c3                   	ret
  6fbaa7:	cc                   	int3
  6fbaa8:	cc                   	int3
  6fbaa9:	cc                   	int3
  6fbaaa:	cc                   	int3
  6fbaab:	cc                   	int3
  6fbaac:	cc                   	int3
  6fbaad:	cc                   	int3
  6fbaae:	cc                   	int3
  6fbaaf:	cc                   	int3


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

007e1bc0 <.text+0x3e0bc0>:
  7e1bc0:	d9 41 3c             	fld    DWORD PTR [ecx+0x3c]
  7e1bc3:	d9 98 5c 4a 06 00    	fstp   DWORD PTR [eax+0x64a5c]
  7e1bc9:	d9 41 40             	fld    DWORD PTR [ecx+0x40]
  7e1bcc:	d9 98 60 4a 06 00    	fstp   DWORD PTR [eax+0x64a60]
  7e1bd2:	d9 41 44             	fld    DWORD PTR [ecx+0x44]
  7e1bd5:	d9 98 64 4a 06 00    	fstp   DWORD PTR [eax+0x64a64]
  7e1bdb:	d9 41 48             	fld    DWORD PTR [ecx+0x48]
  7e1bde:	d9 98 68 4a 06 00    	fstp   DWORD PTR [eax+0x64a68]
  7e1be4:	d9 41 4c             	fld    DWORD PTR [ecx+0x4c]
  7e1be7:	d9 98 6c 4a 06 00    	fstp   DWORD PTR [eax+0x64a6c]
  7e1bed:	d9 41 50             	fld    DWORD PTR [ecx+0x50]
  7e1bf0:	d9 98 70 4a 06 00    	fstp   DWORD PTR [eax+0x64a70]
  7e1bf6:	d9 41 54             	fld    DWORD PTR [ecx+0x54]
  7e1bf9:	d9 98 44 4a 06 00    	fstp   DWORD PTR [eax+0x64a44]
  7e1bff:	d9 41 58             	fld    DWORD PTR [ecx+0x58]
  7e1c02:	d9 98 48 4a 06 00    	fstp   DWORD PTR [eax+0x64a48]
  7e1c08:	d9 41 5c             	fld    DWORD PTR [ecx+0x5c]
  7e1c0b:	d9 98 4c 4a 06 00    	fstp   DWORD PTR [eax+0x64a4c]
  7e1c11:	d9 41 60             	fld    DWORD PTR [ecx+0x60]
  7e1c14:	d9 98 50 4a 06 00    	fstp   DWORD PTR [eax+0x64a50]
  7e1c1a:	d9 41 64             	fld    DWORD PTR [ecx+0x64]
  7e1c1d:	d9 98 54 4a 06 00    	fstp   DWORD PTR [eax+0x64a54]
  7e1c23:	d9 41 68             	fld    DWORD PTR [ecx+0x68]
  7e1c26:	d9 98 58 4a 06 00    	fstp   DWORD PTR [eax+0x64a58]
  7e1c2c:	d9 41 6c             	fld    DWORD PTR [ecx+0x6c]
  7e1c2f:	d9 98 38 4a 06 00    	fstp   DWORD PTR [eax+0x64a38]
  7e1c35:	d9 41 70             	fld    DWORD PTR [ecx+0x70]
  7e1c38:	d9 98 3c 4a 06 00    	fstp   DWORD PTR [eax+0x64a3c]
  7e1c3e:	d9 41 74             	fld    DWORD PTR [ecx+0x74]
  7e1c41:	d9 98 40 4a 06 00    	fstp   DWORD PTR [eax+0x64a40]
  7e1c47:	d9 81 90 00 00 00    	fld    DWORD PTR [ecx+0x90]
  7e1c4d:	d9 98 74 4a 06 00    	fstp   DWORD PTR [eax+0x64a74]
  7e1c53:	d9 81 94 00 00 00    	fld    DWORD PTR [ecx+0x94]
  7e1c59:	d9 98 78 4a 06 00    	fstp   DWORD PTR [eax+0x64a78]
  7e1c5f:	d9 81 98 00 00 00    	fld    DWORD PTR [ecx+0x98]
  7e1c65:	d9 98 7c 4a 06 00    	fstp   DWORD PTR [eax+0x64a7c]
  7e1c6b:	d9 41 0c             	fld    DWORD PTR [ecx+0xc]
  7e1c6e:	d9 98 48 ae 04 00    	fstp   DWORD PTR [eax+0x4ae48]
  7e1c74:	d9 41 24             	fld    DWORD PTR [ecx+0x24]
  7e1c77:	d9 98 58 ae 04 00    	fstp   DWORD PTR [eax+0x4ae58]
  7e1c7d:	d9 41 28             	fld    DWORD PTR [ecx+0x28]
  7e1c80:	d9 98 5c ae 04 00    	fstp   DWORD PTR [eax+0x4ae5c]
  7e1c86:	d9 41 2c             	fld    DWORD PTR [ecx+0x2c]
  7e1c89:	d9 98 60 ae 04 00    	fstp   DWORD PTR [eax+0x4ae60]
  7e1c8f:	d9 41 30             	fld    DWORD PTR [ecx+0x30]
  7e1c92:	d9 98 4c ae 04 00    	fstp   DWORD PTR [eax+0x4ae4c]
  7e1c98:	d9 41 34             	fld    DWORD PTR [ecx+0x34]
  7e1c9b:	d9 98 50 ae 04 00    	fstp   DWORD PTR [eax+0x4ae50]
  7e1ca1:	d9 41 38             	fld    DWORD PTR [ecx+0x38]
  7e1ca4:	d9 98 54 ae 04 00    	fstp   DWORD PTR [eax+0x4ae54]
  7e1caa:	c3                   	ret


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

00839e00 <.text+0x438e00>:
  839e00:	53                   	push   ebx
  839e01:	55                   	push   ebp
  839e02:	8b 6c 24 0c          	mov    ebp,DWORD PTR [esp+0xc]
  839e06:	56                   	push   esi
  839e07:	55                   	push   ebp
  839e08:	e8 f3 10 d6 ff       	call   0x59af00
  839e0d:	57                   	push   edi
  839e0e:	8b d8                	mov    ebx,eax
  839e10:	68 1c 03 00 00       	push   0x31c
  839e15:	53                   	push   ebx
  839e16:	e8 a5 a0 d1 ff       	call   0x553ec0
  839e1b:	83 c4 10             	add    esp,0x10
  839e1e:	be d8 a4 c6 00       	mov    esi,0xc6a4d8
  839e23:	53                   	push   ebx
  839e24:	57                   	push   edi
  839e25:	56                   	push   esi
  839e26:	e8 b5 16 bf ff       	call   0x42b4e0
  839e2b:	83 c6 08             	add    esi,0x8
  839e2e:	83 c4 0c             	add    esp,0xc
  839e31:	83 7e 04 00          	cmp    DWORD PTR [esi+0x4],0x0
  839e35:	75 ec                	jne    0x839e23
  839e37:	8b 87 08 03 00 00    	mov    eax,DWORD PTR [edi+0x308]
  839e3d:	85 c0                	test   eax,eax
  839e3f:	74 0f                	je     0x839e50
  839e41:	83 f8 ff             	cmp    eax,0xffffffff
  839e44:	74 0a                	je     0x839e50
  839e46:	c7 87 08 03 00 00 00 	mov    DWORD PTR [edi+0x308],0x0
  839e4d:	00 00 00
  839e50:	0f b7 87 d8 00 00 00 	movzx  eax,WORD PTR [edi+0xd8]
  839e57:	66 83 f8 06          	cmp    ax,0x6
  839e5b:	75 24                	jne    0x839e81
  839e5d:	8d 87 91 00 00 00    	lea    eax,[edi+0x91]
  839e63:	50                   	push   eax
  839e64:	6a 01                	push   0x1
  839e66:	55                   	push   ebp
  839e67:	e8 94 10 d6 ff       	call   0x59af00
  839e6c:	83 c4 04             	add    esp,0x4
  839e6f:	50                   	push   eax
  839e70:	e8 4b a0 d1 ff       	call   0x553ec0
  839e75:	83 c4 0c             	add    esp,0xc
  839e78:	8d 8f 92 00 00 00    	lea    ecx,[edi+0x92]
  839e7e:	51                   	push   ecx
  839e7f:	eb 28                	jmp    0x839ea9
  839e81:	66 83 f8 0e          	cmp    ax,0xe
  839e85:	75 36                	jne    0x839ebd
  839e87:	8d 97 93 00 00 00    	lea    edx,[edi+0x93]
  839e8d:	52                   	push   edx
  839e8e:	6a 01                	push   0x1
  839e90:	55                   	push   ebp
  839e91:	e8 6a 10 d6 ff       	call   0x59af00
  839e96:	83 c4 04             	add    esp,0x4
  839e99:	50                   	push   eax
  839e9a:	e8 21 a0 d1 ff       	call   0x553ec0
  839e9f:	83 c4 0c             	add    esp,0xc
  839ea2:	8d 87 94 00 00 00    	lea    eax,[edi+0x94]
  839ea8:	50                   	push   eax
  839ea9:	6a 02                	push   0x2
  839eab:	55                   	push   ebp
  839eac:	e8 4f 10 d6 ff       	call   0x59af00
  839eb1:	83 c4 04             	add    esp,0x4
  839eb4:	50                   	push   eax
  839eb5:	e8 06 a0 d1 ff       	call   0x553ec0
  839eba:	83 c4 0c             	add    esp,0xc
  839ebd:	55                   	push   ebp
  839ebe:	c6 87 74 01 00 00 61 	mov    BYTE PTR [edi+0x174],0x61
  839ec5:	e8 36 10 d6 ff       	call   0x59af00
  839eca:	50                   	push   eax
  839ecb:	57                   	push   edi
  839ecc:	e8 cf 8f cf ff       	call   0x532ea0
  839ed1:	83 c4 0c             	add    esp,0xc
  839ed4:	5e                   	pop    esi
  839ed5:	5d                   	pop    ebp
  839ed6:	5b                   	pop    ebx
  839ed7:	c3                   	ret


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

0083a2b0 <.text+0x4392b0>:
  83a2b0:	83 ec 60             	sub    esp,0x60
  83a2b3:	53                   	push   ebx
  83a2b4:	55                   	push   ebp
  83a2b5:	56                   	push   esi
  83a2b6:	8b 74 24 70          	mov    esi,DWORD PTR [esp+0x70]
  83a2ba:	57                   	push   edi
  83a2bb:	56                   	push   esi
  83a2bc:	e8 3f 0c d6 ff       	call   0x59af00
  83a2c1:	68 8c 87 33 02       	push   0x233878c
  83a2c6:	8b e8                	mov    ebp,eax
  83a2c8:	6a 04                	push   0x4
  83a2ca:	55                   	push   ebp
  83a2cb:	c7 05 c0 87 33 02 01 	mov    DWORD PTR ds:0x23387c0,0x1
  83a2d2:	00 00 00
  83a2d5:	e8 e6 9b d1 ff       	call   0x553ec0
  83a2da:	68 14 8f 33 02       	push   0x2338f14
  83a2df:	6a 04                	push   0x4
  83a2e1:	55                   	push   ebp
  83a2e2:	e8 d9 9b d1 ff       	call   0x553ec0
  83a2e7:	68 24 8f 33 02       	push   0x2338f24
  83a2ec:	6a 04                	push   0x4
  83a2ee:	55                   	push   ebp
  83a2ef:	e8 cc 9b d1 ff       	call   0x553ec0
  83a2f4:	68 b4 99 33 02       	push   0x23399b4
  83a2f9:	6a 04                	push   0x4
  83a2fb:	55                   	push   ebp
  83a2fc:	e8 bf 9b d1 ff       	call   0x553ec0
  83a301:	68 3c c1 33 02       	push   0x233c13c
  83a306:	6a 04                	push   0x4
  83a308:	55                   	push   ebp
  83a309:	e8 b2 9b d1 ff       	call   0x553ec0
  83a30e:	83 c4 40             	add    esp,0x40
  83a311:	68 80 b7 33 02       	push   0x233b780
  83a316:	6a 28                	push   0x28
  83a318:	55                   	push   ebp
  83a319:	e8 a2 9b d1 ff       	call   0x553ec0
  83a31e:	68 a8 b7 33 02       	push   0x233b7a8
  83a323:	6a 04                	push   0x4
  83a325:	55                   	push   ebp
  83a326:	e8 95 9b d1 ff       	call   0x553ec0
  83a32b:	68 ac b7 33 02       	push   0x233b7ac
  83a330:	6a 28                	push   0x28
  83a332:	55                   	push   ebp
  83a333:	e8 88 9b d1 ff       	call   0x553ec0
  83a338:	68 d4 b7 33 02       	push   0x233b7d4
  83a33d:	6a 28                	push   0x28
  83a33f:	55                   	push   ebp
  83a340:	e8 7b 9b d1 ff       	call   0x553ec0
  83a345:	68 9c b6 33 02       	push   0x233b69c
  83a34a:	6a 04                	push   0x4
  83a34c:	55                   	push   ebp
  83a34d:	e8 6e 9b d1 ff       	call   0x553ec0
  83a352:	68 a0 b6 33 02       	push   0x233b6a0
  83a357:	6a 48                	push   0x48
  83a359:	55                   	push   ebp
  83a35a:	e8 61 9b d1 ff       	call   0x553ec0
  83a35f:	83 c4 48             	add    esp,0x48
  83a362:	68 40 6d 19 02       	push   0x2196d40
  83a367:	68 e0 50 02 00       	push   0x250e0
  83a36c:	55                   	push   ebp
  83a36d:	e8 4e 9b d1 ff       	call   0x553ec0
  83a372:	68 98 b6 33 02       	push   0x233b698
  83a377:	6a 04                	push   0x4
  83a379:	55                   	push   ebp
  83a37a:	e8 41 9b d1 ff       	call   0x553ec0
  83a37f:	68 78 b2 33 02       	push   0x233b278
  83a384:	6a 08                	push   0x8
  83a386:	55                   	push   ebp
  83a387:	e8 34 9b d1 ff       	call   0x553ec0
  83a38c:	68 80 b2 33 02       	push   0x233b280
  83a391:	6a 08                	push   0x8
  83a393:	55                   	push   ebp
  83a394:	e8 27 9b d1 ff       	call   0x553ec0
  83a399:	68 88 b2 33 02       	push   0x233b288
  83a39e:	6a 08                	push   0x8
  83a3a0:	55                   	push   ebp
  83a3a1:	e8 1a 9b d1 ff       	call   0x553ec0
  83a3a6:	68 50 b2 33 02       	push   0x233b250
  83a3ab:	6a 04                	push   0x4
  83a3ad:	55                   	push   ebp
  83a3ae:	e8 0d 9b d1 ff       	call   0x553ec0
  83a3b3:	83 c4 48             	add    esp,0x48
  83a3b6:	68 50 9a 33 02       	push   0x2339a50
  83a3bb:	a1 50 b2 33 02       	mov    eax,ds:0x233b250
  83a3c0:	8d 04 40             	lea    eax,[eax+eax*2]
  83a3c3:	03 c0                	add    eax,eax
  83a3c5:	03 c0                	add    eax,eax
  83a3c7:	50                   	push   eax
  83a3c8:	55                   	push   ebp
  83a3c9:	e8 f2 9a d1 ff       	call   0x553ec0
  83a3ce:	68 00 b7 33 02       	push   0x233b700
  83a3d3:	68 80 00 00 00       	push   0x80
  83a3d8:	55                   	push   ebp
  83a3d9:	e8 e2 9a d1 ff       	call   0x553ec0
  83a3de:	68 2c 94 df 02       	push   0x2df942c
  83a3e3:	6a 04                	push   0x4
  83a3e5:	55                   	push   ebp
  83a3e6:	e8 d5 9a d1 ff       	call   0x553ec0
  83a3eb:	55                   	push   ebp
  83a3ec:	e8 7f 66 da ff       	call   0x5e0a70
  83a3f1:	55                   	push   ebp
  83a3f2:	6a 01                	push   0x1
  83a3f4:	68 f1 03 00 00       	push   0x3f1
  83a3f9:	e8 32 e2 ff ff       	call   0x838630
  83a3fe:	55                   	push   ebp
  83a3ff:	6a 01                	push   0x1
  83a401:	6a 0a                	push   0xa
  83a403:	e8 28 e2 ff ff       	call   0x838630
  83a408:	83 c4 40             	add    esp,0x40
  83a40b:	8b fd                	mov    edi,ebp
  83a40d:	e8 6e f3 ff ff       	call   0x839780
  83a412:	55                   	push   ebp
  83a413:	e8 78 69 1f 00       	call   0xa30d90
  83a418:	8d 4c 24 14          	lea    ecx,[esp+0x14]
  83a41c:	51                   	push   ecx
  83a41d:	6a 04                	push   0x4
  83a41f:	55                   	push   ebp
  83a420:	e8 9b 9a d1 ff       	call   0x553ec0
  83a425:	8b 7c 24 20          	mov    edi,DWORD PTR [esp+0x20]
  83a429:	33 db                	xor    ebx,ebx
  83a42b:	83 c4 10             	add    esp,0x10
  83a42e:	3b fb                	cmp    edi,ebx
  83a430:	7c 4b                	jl     0x83a47d
  83a432:	81 ff 00 04 00 00    	cmp    edi,0x400
  83a438:	7c 19                	jl     0x83a453
  83a43a:	68 00 04 00 00       	push   0x400
  83a43f:	57                   	push   edi
  83a440:	68 60 2f c2 00       	push   0xc22f60
  83a445:	6a 01                	push   0x1
  83a447:	e8 54 6f dc ff       	call   0x6013a0
  83a44c:	8b 7c 24 20          	mov    edi,DWORD PTR [esp+0x20]
  83a450:	83 c4 10             	add    esp,0x10
  83a453:	69 ff 1c 03 00 00    	imul   edi,edi,0x31c
  83a459:	56                   	push   esi
  83a45a:	81 c7 c0 13 1c 02    	add    edi,0x21c13c0
  83a460:	e8 9b f9 ff ff       	call   0x839e00
  83a465:	8d 54 24 14          	lea    edx,[esp+0x14]
  83a469:	52                   	push   edx
  83a46a:	6a 04                	push   0x4
  83a46c:	55                   	push   ebp
  83a46d:	e8 4e 9a d1 ff       	call   0x553ec0
  83a472:	8b 7c 24 20          	mov    edi,DWORD PTR [esp+0x20]
  83a476:	83 c4 10             	add    esp,0x10
  83a479:	3b fb                	cmp    edi,ebx
  83a47b:	7d b5                	jge    0x83a432
  83a47d:	b8 6e 00 00 00       	mov    eax,0x6e
  83a482:	33 d2                	xor    edx,edx
  83a484:	89 1d 90 87 33 02    	mov    DWORD PTR ds:0x2338790,ebx
  83a48a:	89 15 94 87 33 02    	mov    DWORD PTR ds:0x2338794,edx
  83a490:	89 44 24 10          	mov    DWORD PTR [esp+0x10],eax
  83a494:	39 05 8c 87 33 02    	cmp    DWORD PTR ds:0x233878c,eax
  83a49a:	7e 63                	jle    0x83a4ff
  83a49c:	8d 64 24 00          	lea    esp,[esp+0x0]
  83a4a0:	8b c8                	mov    ecx,eax
  83a4a2:	69 c9 1c 03 00 00    	imul   ecx,ecx,0x31c
  83a4a8:	38 99 bb 14 1c 02    	cmp    BYTE PTR [ecx+0x21c14bb],bl
  83a4ae:	75 42                	jne    0x83a4f2
  83a4b0:	3b d3                	cmp    edx,ebx
  83a4b2:	74 12                	je     0x83a4c6
  83a4b4:	8d 81 c0 13 1c 02    	lea    eax,[ecx+0x21c13c0]
  83a4ba:	89 82 0c 03 00 00    	mov    DWORD PTR [edx+0x30c],eax
  83a4c0:	8b 44 24 10          	mov    eax,DWORD PTR [esp+0x10]
  83a4c4:	eb 0c                	jmp    0x83a4d2
  83a4c6:	8d 89 c0 13 1c 02    	lea    ecx,[ecx+0x21c13c0]
  83a4cc:	89 0d 90 87 33 02    	mov    DWORD PTR ds:0x2338790,ecx
  83a4d2:	69 c0 1c 03 00 00    	imul   eax,eax,0x31c
  83a4d8:	05 c0 13 1c 02       	add    eax,0x21c13c0
  83a4dd:	a3 94 87 33 02       	mov    ds:0x2338794,eax
  83a4e2:	89 98 0c 03 00 00    	mov    DWORD PTR [eax+0x30c],ebx
  83a4e8:	8b 44 24 10          	mov    eax,DWORD PTR [esp+0x10]
  83a4ec:	8b 15 94 87 33 02    	mov    edx,DWORD PTR ds:0x2338794
  83a4f2:	40                   	inc    eax
  83a4f3:	89 44 24 10          	mov    DWORD PTR [esp+0x10],eax
  83a4f7:	3b 05 8c 87 33 02    	cmp    eax,DWORD PTR ds:0x233878c
  83a4fd:	7c a1                	jl     0x83a4a0
  83a4ff:	33 c0                	xor    eax,eax
  83a501:	89 44 24 10          	mov    DWORD PTR [esp+0x10],eax
  83a505:	eb 09                	jmp    0x83a510
  83a507:	8d a4 24 00 00 00 00 	lea    esp,[esp+0x0]
  83a50e:	8b ff                	mov    edi,edi
  83a510:	69 c0 20 27 00 00    	imul   eax,eax,0x2720
  83a516:	03 05 ac 87 33 02    	add    eax,DWORD PTR ds:0x23387ac
  83a51c:	55                   	push   ebp
  83a51d:	e8 ce fb ff ff       	call   0x83a0f0
  83a522:	8b 44 24 14          	mov    eax,DWORD PTR [esp+0x14]
  83a526:	40                   	inc    eax
  83a527:	83 c4 04             	add    esp,0x4
  83a52a:	89 44 24 10          	mov    DWORD PTR [esp+0x10],eax
  83a52e:	83 f8 20             	cmp    eax,0x20
  83a531:	7c dd                	jl     0x83a510
  83a533:	33 c0                	xor    eax,eax
  83a535:	89 44 24 10          	mov    DWORD PTR [esp+0x10],eax
  83a539:	8d a4 24 00 00 00 00 	lea    esp,[esp+0x0]
  83a540:	69 c0 8c 00 00 00    	imul   eax,eax,0x8c
  83a546:	03 05 a8 87 33 02    	add    eax,DWORD PTR ds:0x23387a8
  83a54c:	8b f8                	mov    edi,eax
  83a54e:	8d b7 80 00 00 00    	lea    esi,[edi+0x80]
  83a554:	56                   	push   esi
  83a555:	6a 01                	push   0x1
  83a557:	55                   	push   ebp
  83a558:	e8 63 99 d1 ff       	call   0x553ec0
  83a55d:	83 c4 0c             	add    esp,0xc
  83a560:	38 1e                	cmp    BYTE PTR [esi],bl
  83a562:	74 27                	je     0x83a58b
  83a564:	57                   	push   edi
  83a565:	68 8c 00 00 00       	push   0x8c
  83a56a:	55                   	push   ebp
  83a56b:	e8 50 99 d1 ff       	call   0x553ec0
  83a570:	83 c4 0c             	add    esp,0xc
  83a573:	be 40 a7 c6 00       	mov    esi,0xc6a740
  83a578:	55                   	push   ebp
  83a579:	57                   	push   edi
  83a57a:	56                   	push   esi
  83a57b:	e8 60 0f bf ff       	call   0x42b4e0
  83a580:	83 c6 08             	add    esi,0x8
  83a583:	83 c4 0c             	add    esp,0xc
  83a586:	39 5e 04             	cmp    DWORD PTR [esi+0x4],ebx
  83a589:	75 ed                	jne    0x83a578
  83a58b:	8b 44 24 10          	mov    eax,DWORD PTR [esp+0x10]
  83a58f:	40                   	inc    eax
  83a590:	89 44 24 10          	mov    DWORD PTR [esp+0x10],eax
  83a594:	83 f8 48             	cmp    eax,0x48
  83a597:	7c a7                	jl     0x83a540
  83a599:	33 f6                	xor    esi,esi
  83a59b:	89 74 24 14          	mov    DWORD PTR [esp+0x14],esi
  83a59f:	90                   	nop
  83a5a0:	6a 40                	push   0x40
  83a5a2:	8d 54 24 34          	lea    edx,[esp+0x34]
  83a5a6:	52                   	push   edx
  83a5a7:	8d 86 82 0a 00 00    	lea    eax,[esi+0xa82]
  83a5ad:	50                   	push   eax
  83a5ae:	e8 0d 37 d6 ff       	call   0x59dcc0
  83a5b3:	83 c4 0c             	add    esp,0xc
  83a5b6:	80 7c 24 30 00       	cmp    BYTE PTR [esp+0x30],0x0
  83a5bb:	74 69                	je     0x83a626
  83a5bd:	8d 4c 24 30          	lea    ecx,[esp+0x30]
  83a5c1:	51                   	push   ecx
  83a5c2:	e8 19 62 d1 ff       	call   0x5507e0
  83a5c7:	8b d8                	mov    ebx,eax
  83a5c9:	53                   	push   ebx
  83a5ca:	e8 91 a4 c1 ff       	call   0x454a60
  83a5cf:	83 c4 08             	add    esp,0x8
  83a5d2:	89 44 24 18          	mov    DWORD PTR [esp+0x18],eax
  83a5d6:	be ac 01 00 00       	mov    esi,0x1ac
  83a5db:	8d b8 9c 01 00 00    	lea    edi,[eax+0x19c]
  83a5e1:	66 83 3c 06 00       	cmp    WORD PTR [esi+eax*1],0x0
  83a5e6:	77 1d                	ja     0x83a605
  83a5e8:	8b 17                	mov    edx,DWORD PTR [edi]
  83a5ea:	52                   	push   edx
  83a5eb:	e8 e0 a7 d4 ff       	call   0x584dd0
  83a5f0:	8b 0c 9d 58 9a 21 03 	mov    ecx,DWORD PTR [ebx*4+0x3219a58]
  83a5f7:	0f b6 c0             	movzx  eax,al
  83a5fa:	66 89 04 0e          	mov    WORD PTR [esi+ecx*1],ax
  83a5fe:	8b 44 24 1c          	mov    eax,DWORD PTR [esp+0x1c]
  83a602:	83 c4 04             	add    esp,0x4
  83a605:	83 c6 02             	add    esi,0x2
  83a608:	83 c7 04             	add    edi,0x4
  83a60b:	81 fe b4 01 00 00    	cmp    esi,0x1b4
  83a611:	7c ce                	jl     0x83a5e1
  83a613:	8b 90 6c 01 00 00    	mov    edx,DWORD PTR [eax+0x16c]
  83a619:	52                   	push   edx
  83a61a:	e8 b1 a7 d4 ff       	call   0x584dd0
  83a61f:	8b 74 24 18          	mov    esi,DWORD PTR [esp+0x18]
  83a623:	83 c4 04             	add    esp,0x4
  83a626:	46                   	inc    esi
  83a627:	89 74 24 14          	mov    DWORD PTR [esp+0x14],esi
  83a62b:	83 fe 20             	cmp    esi,0x20
  83a62e:	0f 8c 6c ff ff ff    	jl     0x83a5a0
  83a634:	33 f6                	xor    esi,esi
  83a636:	89 74 24 10          	mov    DWORD PTR [esp+0x10],esi
  83a63a:	8d 9b 00 00 00 00    	lea    ebx,[ebx+0x0]
  83a640:	69 f6 60 22 00 00    	imul   esi,esi,0x2260
  83a646:	03 35 98 87 33 02    	add    esi,DWORD PTR ds:0x2338798
  83a64c:	8b c5                	mov    eax,ebp
  83a64e:	e8 8d f8 ff ff       	call   0x839ee0
  83a653:	8b 74 24 10          	mov    esi,DWORD PTR [esp+0x10]
  83a657:	46                   	inc    esi
  83a658:	89 74 24 10          	mov    DWORD PTR [esp+0x10],esi
  83a65c:	83 fe 10             	cmp    esi,0x10
  83a65f:	7c df                	jl     0x83a640
  83a661:	55                   	push   ebp
  83a662:	e8 99 d6 d1 ff       	call   0x557d00
  83a667:	55                   	push   ebp
  83a668:	e8 e3 e6 e0 ff       	call   0x648d50
  83a66d:	83 c4 08             	add    esp,0x8
  83a670:	33 c0                	xor    eax,eax
  83a672:	89 44 24 10          	mov    DWORD PTR [esp+0x10],eax
  83a676:	eb 08                	jmp    0x83a680
  83a678:	8d a4 24 00 00 00 00 	lea    esp,[esp+0x0]
  83a67f:	90                   	nop
  83a680:	8b 74 24 74          	mov    esi,DWORD PTR [esp+0x74]
  83a684:	69 c0 1c 01 00 00    	imul   eax,eax,0x11c
  83a68a:	03 05 b8 87 33 02    	add    eax,DWORD PTR ds:0x23387b8
  83a690:	8b d8                	mov    ebx,eax
  83a692:	8d 44 24 18          	lea    eax,[esp+0x18]
  83a696:	50                   	push   eax
  83a697:	6a 04                	push   0x4
  83a699:	56                   	push   esi
  83a69a:	e8 61 08 d6 ff       	call   0x59af00
  83a69f:	83 c4 04             	add    esp,0x4
  83a6a2:	50                   	push   eax
  83a6a3:	e8 18 98 d1 ff       	call   0x553ec0
  83a6a8:	83 c4 0c             	add    esp,0xc
  83a6ab:	83 7c 24 18 00       	cmp    DWORD PTR [esp+0x18],0x0
  83a6b0:	74 32                	je     0x83a6e4
  83a6b2:	56                   	push   esi
  83a6b3:	e8 48 08 d6 ff       	call   0x59af00
  83a6b8:	53                   	push   ebx
  83a6b9:	8b f8                	mov    edi,eax
  83a6bb:	68 1c 01 00 00       	push   0x11c
  83a6c0:	57                   	push   edi
  83a6c1:	e8 fa 97 d1 ff       	call   0x553ec0
  83a6c6:	83 c4 10             	add    esp,0x10
  83a6c9:	be 20 a7 c6 00       	mov    esi,0xc6a720
  83a6ce:	8b ff                	mov    edi,edi
  83a6d0:	57                   	push   edi
  83a6d1:	53                   	push   ebx
  83a6d2:	56                   	push   esi
  83a6d3:	e8 08 0e bf ff       	call   0x42b4e0
  83a6d8:	83 c6 08             	add    esi,0x8
  83a6db:	83 c4 0c             	add    esp,0xc
  83a6de:	83 7e 04 00          	cmp    DWORD PTR [esi+0x4],0x0
  83a6e2:	75 ec                	jne    0x83a6d0
  83a6e4:	8b 44 24 10          	mov    eax,DWORD PTR [esp+0x10]
  83a6e8:	40                   	inc    eax
  83a6e9:	89 44 24 10          	mov    DWORD PTR [esp+0x10],eax
  83a6ed:	83 f8 20             	cmp    eax,0x20
  83a6f0:	7c 8e                	jl     0x83a680
  83a6f2:	be dc ec 3f 02       	mov    esi,0x23fecdc
  83a6f7:	56                   	push   esi
  83a6f8:	6a 04                	push   0x4
  83a6fa:	55                   	push   ebp
  83a6fb:	e8 c0 97 d1 ff       	call   0x553ec0
  83a700:	83 c4 0c             	add    esp,0xc
  83a703:	83 3e ff             	cmp    DWORD PTR [esi],0xffffffff
  83a706:	74 36                	je     0x83a73e
  83a708:	8d 4e 04             	lea    ecx,[esi+0x4]
  83a70b:	51                   	push   ecx
  83a70c:	6a 04                	push   0x4
  83a70e:	55                   	push   ebp
  83a70f:	e8 ac 97 d1 ff       	call   0x553ec0
  83a714:	8d 56 0c             	lea    edx,[esi+0xc]
  83a717:	52                   	push   edx
  83a718:	68 08 08 00 00       	push   0x808
  83a71d:	55                   	push   ebp
  83a71e:	e8 9d 97 d1 ff       	call   0x553ec0
  83a723:	8d 86 14 08 00 00    	lea    eax,[esi+0x814]
  83a729:	50                   	push   eax
  83a72a:	6a 01                	push   0x1
  83a72c:	55                   	push   ebp
  83a72d:	e8 8e 97 d1 ff       	call   0x553ec0
  83a732:	8b 4e fc             	mov    ecx,DWORD PTR [esi-0x4]
  83a735:	83 c4 24             	add    esp,0x24
  83a738:	89 8e cc 05 00 00    	mov    DWORD PTR [esi+0x5cc],ecx
  83a73e:	81 c6 20 08 00 00    	add    esi,0x820
  83a744:	81 fe dc 2d 40 02    	cmp    esi,0x2402ddc
  83a74a:	7c ab                	jl     0x83a6f7
  83a74c:	55                   	push   ebp
  83a74d:	c7 05 b0 87 33 02 08 	mov    DWORD PTR ds:0x23387b0,0x8
  83a754:	00 00 00
  83a757:	e8 64 70 eb ff       	call   0x6f17c0
  83a75c:	e8 1f a5 e8 ff       	call   0x6c4c80
  83a761:	8d 54 24 14          	lea    edx,[esp+0x14]
  83a765:	52                   	push   edx
  83a766:	6a 04                	push   0x4
  83a768:	55                   	push   ebp
  83a769:	e8 52 97 d1 ff       	call   0x553ec0
  83a76e:	8b 44 24 20          	mov    eax,DWORD PTR [esp+0x20]
  83a772:	83 c4 10             	add    esp,0x10
  83a775:	85 c0                	test   eax,eax
  83a777:	78 4e                	js     0x83a7c7
  83a779:	8d a4 24 00 00 00 00 	lea    esp,[esp+0x0]
  83a780:	83 f8 20             	cmp    eax,0x20
  83a783:	7c 16                	jl     0x83a79b
  83a785:	6a 20                	push   0x20
  83a787:	50                   	push   eax
  83a788:	68 74 09 c4 00       	push   0xc40974
  83a78d:	6a 01                	push   0x1
  83a78f:	e8 0c 6c dc ff       	call   0x6013a0
  83a794:	8b 44 24 20          	mov    eax,DWORD PTR [esp+0x20]
  83a798:	83 c4 10             	add    esp,0x10
  83a79b:	8d 04 40             	lea    eax,[eax+eax*2]
  83a79e:	c1 e0 04             	shl    eax,0x4
  83a7a1:	05 14 88 33 02       	add    eax,0x2338814
  83a7a6:	50                   	push   eax
  83a7a7:	6a 30                	push   0x30
  83a7a9:	55                   	push   ebp
  83a7aa:	e8 11 97 d1 ff       	call   0x553ec0
  83a7af:	8d 4c 24 1c          	lea    ecx,[esp+0x1c]
  83a7b3:	51                   	push   ecx
  83a7b4:	6a 04                	push   0x4
  83a7b6:	55                   	push   ebp
  83a7b7:	e8 04 97 d1 ff       	call   0x553ec0
  83a7bc:	8b 44 24 28          	mov    eax,DWORD PTR [esp+0x28]
  83a7c0:	83 c4 18             	add    esp,0x18
  83a7c3:	85 c0                	test   eax,eax
  83a7c5:	79 b9                	jns    0x83a780
  83a7c7:	55                   	push   ebp
  83a7c8:	e8 a3 d6 e9 ff       	call   0x6d7e70
  83a7cd:	8d 54 24 14          	lea    edx,[esp+0x14]
  83a7d1:	52                   	push   edx
  83a7d2:	6a 04                	push   0x4
  83a7d4:	55                   	push   ebp
  83a7d5:	e8 e6 96 d1 ff       	call   0x553ec0
  83a7da:	8b 44 24 20          	mov    eax,DWORD PTR [esp+0x20]
  83a7de:	83 c4 10             	add    esp,0x10
  83a7e1:	85 c0                	test   eax,eax
  83a7e3:	0f 88 4b 01 00 00    	js     0x83a934
  83a7e9:	8d a4 24 00 00 00 00 	lea    esp,[esp+0x0]
  83a7f0:	3b 05 c8 87 33 02    	cmp    eax,DWORD PTR ds:0x23387c8
  83a7f6:	7e 13                	jle    0x83a80b
  83a7f8:	68 00 78 c4 00       	push   0xc47800
  83a7fd:	6a 01                	push   0x1
  83a7ff:	e8 9c 6b dc ff       	call   0x6013a0
  83a804:	8b 44 24 18          	mov    eax,DWORD PTR [esp+0x18]
  83a808:	83 c4 08             	add    esp,0x8
  83a80b:	69 c0 f8 57 00 00    	imul   eax,eax,0x57f8
  83a811:	03 05 80 87 33 02    	add    eax,DWORD PTR ds:0x2338780
  83a817:	8b d8                	mov    ebx,eax
  83a819:	8b 44 24 74          	mov    eax,DWORD PTR [esp+0x74]
  83a81d:	50                   	push   eax
  83a81e:	e8 dd 06 d6 ff       	call   0x59af00
  83a823:	53                   	push   ebx
  83a824:	8b f8                	mov    edi,eax
  83a826:	68 f8 57 00 00       	push   0x57f8
  83a82b:	57                   	push   edi
  83a82c:	e8 8f 96 d1 ff       	call   0x553ec0
  83a831:	83 c4 10             	add    esp,0x10
  83a834:	be a0 a6 c6 00       	mov    esi,0xc6a6a0
  83a839:	8d a4 24 00 00 00 00 	lea    esp,[esp+0x0]
  83a840:	57                   	push   edi
  83a841:	53                   	push   ebx
  83a842:	56                   	push   esi
  83a843:	e8 98 0c bf ff       	call   0x42b4e0
  83a848:	83 c6 08             	add    esi,0x8
  83a84b:	83 c4 0c             	add    esp,0xc
  83a84e:	83 7e 04 00          	cmp    DWORD PTR [esi+0x4],0x0
  83a852:	75 ec                	jne    0x83a840
  83a854:	8b 44 24 10          	mov    eax,DWORD PTR [esp+0x10]
  83a858:	8b 0d 9c 06 8c 02    	mov    ecx,DWORD PTR ds:0x28c069c
  83a85e:	8b f0                	mov    esi,eax
  83a860:	0f af c8             	imul   ecx,eax
  83a863:	03 0d 98 06 8c 02    	add    ecx,DWORD PTR ds:0x28c0698
  83a869:	69 f6 80 e1 04 00    	imul   esi,esi,0x4e180
  83a86f:	03 35 c0 c9 8e 02    	add    esi,DWORD PTR ds:0x28ec9c0
  83a875:	8b fd                	mov    edi,ebp
  83a877:	8b 96 84 02 04 00    	mov    edx,DWORD PTR [esi+0x40284]
  83a87d:	89 8e 8c 55 00 00    	mov    DWORD PTR [esi+0x558c],ecx
  83a883:	89 93 24 54 00 00    	mov    DWORD PTR [ebx+0x5424],edx
  83a889:	8b 44 24 10          	mov    eax,DWORD PTR [esp+0x10]
  83a88d:	50                   	push   eax
  83a88e:	e8 bd f0 ff ff       	call   0x839950
  83a893:	8b 4c 24 78          	mov    ecx,DWORD PTR [esp+0x78]
  83a897:	83 c4 04             	add    esp,0x4
  83a89a:	80 79 10 00          	cmp    BYTE PTR [ecx+0x10],0x0
  83a89e:	75 6b                	jne    0x83a90b
  83a8a0:	8b 16                	mov    edx,DWORD PTR [esi]
  83a8a2:	89 96 f0 06 00 00    	mov    DWORD PTR [esi+0x6f0],edx
  83a8a8:	c7 06 02 00 00 00    	mov    DWORD PTR [esi],0x2
  83a8ae:	a1 68 68 8b 02       	mov    eax,ds:0x28b6868
  83a8b3:	89 86 90 02 04 00    	mov    DWORD PTR [esi+0x40290],eax
  83a8b9:	8b 0d b0 c9 8e 02    	mov    ecx,DWORD PTR ds:0x28ec9b0
  83a8bf:	89 8e e4 55 00 00    	mov    DWORD PTR [esi+0x55e4],ecx
  83a8c5:	8b 15 b0 c9 8e 02    	mov    edx,DWORD PTR ds:0x28ec9b0
  83a8cb:	89 96 e8 55 00 00    	mov    DWORD PTR [esi+0x55e8],edx
  83a8d1:	d9 83 f8 01 00 00    	fld    DWORD PTR [ebx+0x1f8]
  83a8d7:	d9 9b 98 00 00 00    	fstp   DWORD PTR [ebx+0x98]
  83a8dd:	d9 83 fc 01 00 00    	fld    DWORD PTR [ebx+0x1fc]
  83a8e3:	d9 9b 9c 00 00 00    	fstp   DWORD PTR [ebx+0x9c]
  83a8e9:	d9 83 00 02 00 00    	fld    DWORD PTR [ebx+0x200]
  83a8ef:	d9 9b a0 00 00 00    	fstp   DWORD PTR [ebx+0xa0]
  83a8f5:	8b 83 f4 54 00 00    	mov    eax,DWORD PTR [ebx+0x54f4]
  83a8fb:	8b 4c 24 10          	mov    ecx,DWORD PTR [esp+0x10]
  83a8ff:	50                   	push   eax
  83a900:	51                   	push   ecx
  83a901:	e8 4a 4d be ff       	call   0x41f650
  83a906:	83 c4 08             	add    esp,0x8
  83a909:	eb 0d                	jmp    0x83a918
  83a90b:	8b 54 24 10          	mov    edx,DWORD PTR [esp+0x10]
  83a90f:	52                   	push   edx
  83a910:	e8 ab d4 be ff       	call   0x427dc0
  83a915:	83 c4 04             	add    esp,0x4
  83a918:	8d 44 24 10          	lea    eax,[esp+0x10]
  83a91c:	50                   	push   eax
  83a91d:	6a 04                	push   0x4
  83a91f:	55                   	push   ebp
  83a920:	e8 9b 95 d1 ff       	call   0x553ec0
  83a925:	8b 44 24 1c          	mov    eax,DWORD PTR [esp+0x1c]
  83a929:	83 c4 0c             	add    esp,0xc
  83a92c:	85 c0                	test   eax,eax
  83a92e:	0f 89 bc fe ff ff    	jns    0x83a7f0
  83a934:	8b 4c 24 74          	mov    ecx,DWORD PTR [esp+0x74]
  83a938:	6a 05                	push   0x5
  83a93a:	51                   	push   ecx
  83a93b:	e8 d0 ce eb ff       	call   0x6f7810
  83a940:	8d 54 24 18          	lea    edx,[esp+0x18]
  83a944:	52                   	push   edx
  83a945:	6a 04                	push   0x4
  83a947:	55                   	push   ebp
  83a948:	e8 73 95 d1 ff       	call   0x553ec0
  83a94d:	8b 44 24 24          	mov    eax,DWORD PTR [esp+0x24]
  83a951:	33 db                	xor    ebx,ebx
  83a953:	83 c4 14             	add    esp,0x14
  83a956:	3b c3                	cmp    eax,ebx
  83a958:	0f 8c a7 00 00 00    	jl     0x83aa05
  83a95e:	8b ff                	mov    edi,edi
  83a960:	3d 00 04 00 00       	cmp    eax,0x400
  83a965:	7e 14                	jle    0x83a97b
  83a967:	50                   	push   eax
  83a968:	68 ec cd c4 00       	push   0xc4cdec
  83a96d:	6a 01                	push   0x1
  83a96f:	e8 2c 6a dc ff       	call   0x6013a0
  83a974:	8b 44 24 1c          	mov    eax,DWORD PTR [esp+0x1c]
  83a978:	83 c4 0c             	add    esp,0xc
  83a97b:	69 c0 1c 03 00 00    	imul   eax,eax,0x31c
  83a981:	05 c0 13 1c 02       	add    eax,0x21c13c0
  83a986:	50                   	push   eax
  83a987:	e8 a4 58 e3 ff       	call   0x670230
  83a98c:	8b 44 24 14          	mov    eax,DWORD PTR [esp+0x14]
  83a990:	50                   	push   eax
  83a991:	e8 5a 11 c0 ff       	call   0x43baf0
  83a996:	8b f8                	mov    edi,eax
  83a998:	83 c4 08             	add    esp,0x8
  83a99b:	3b fb                	cmp    edi,ebx
  83a99d:	75 14                	jne    0x83a9b3
  83a99f:	8b 4c 24 10          	mov    ecx,DWORD PTR [esp+0x10]
  83a9a3:	51                   	push   ecx
  83a9a4:	68 58 66 bf 00       	push   0xbf6658
  83a9a9:	6a 01                	push   0x1
  83a9ab:	e8 f0 69 dc ff       	call   0x6013a0
  83a9b0:	83 c4 0c             	add    esp,0xc
  83a9b3:	55                   	push   ebp
  83a9b4:	57                   	push   edi
  83a9b5:	e8 46 61 dc ff       	call   0x600b00
  83a9ba:	83 c4 08             	add    esp,0x8
  83a9bd:	33 f6                	xor    esi,esi
  83a9bf:	90                   	nop
  83a9c0:	8d 54 24 18          	lea    edx,[esp+0x18]
  83a9c4:	52                   	push   edx
  83a9c5:	6a 04                	push   0x4
  83a9c7:	55                   	push   ebp
  83a9c8:	e8 f3 94 d1 ff       	call   0x553ec0
  83a9cd:	8b 44 24 24          	mov    eax,DWORD PTR [esp+0x24]
  83a9d1:	89 44 b4 28          	mov    DWORD PTR [esp+esi*4+0x28],eax
  83a9d5:	46                   	inc    esi
  83a9d6:	83 c4 0c             	add    esp,0xc
  83a9d9:	83 fe 05             	cmp    esi,0x5
  83a9dc:	72 e2                	jb     0x83a9c0
  83a9de:	8d 4c 24 1c          	lea    ecx,[esp+0x1c]
  83a9e2:	51                   	push   ecx
  83a9e3:	57                   	push   edi
  83a9e4:	e8 f7 f8 d9 ff       	call   0x5da2e0
  83a9e9:	8d 54 24 18          	lea    edx,[esp+0x18]
  83a9ed:	52                   	push   edx
  83a9ee:	6a 04                	push   0x4
  83a9f0:	55                   	push   ebp
  83a9f1:	e8 ca 94 d1 ff       	call   0x553ec0
  83a9f6:	8b 44 24 24          	mov    eax,DWORD PTR [esp+0x24]
  83a9fa:	83 c4 14             	add    esp,0x14
  83a9fd:	3b c3                	cmp    eax,ebx
  83a9ff:	0f 8d 5b ff ff ff    	jge    0x83a960
  83aa05:	5f                   	pop    edi
  83aa06:	5e                   	pop    esi
  83aa07:	5d                   	pop    ebp
  83aa08:	89 1d c0 87 33 02    	mov    DWORD PTR ds:0x23387c0,ebx
  83aa0e:	5b                   	pop    ebx
  83aa0f:	83 c4 60             	add    esp,0x60
  83aa12:	c3                   	ret
  83aa13:	cc                   	int3
  83aa14:	cc                   	int3
  83aa15:	cc                   	int3
  83aa16:	cc                   	int3
  83aa17:	cc                   	int3
  83aa18:	cc                   	int3
  83aa19:	cc                   	int3
  83aa1a:	cc                   	int3
  83aa1b:	cc                   	int3
  83aa1c:	cc                   	int3
  83aa1d:	cc                   	int3
  83aa1e:	cc                   	int3
  83aa1f:	cc                   	int3
  83aa20:	8b 44 24 04          	mov    eax,DWORD PTR [esp+0x4]
  83aa24:	83 ec 08             	sub    esp,0x8
  83aa27:	56                   	push   esi
  83aa28:	57                   	push   edi
  83aa29:	50                   	push   eax
  83aa2a:	e8 d1 04 d6 ff       	call   0x59af00
  83aa2f:	8b f8                	mov    edi,eax
  83aa31:	6a 04                	push   0x4
  83aa33:	57                   	push   edi
  83aa34:	e8 07 d4 e8 ff       	call   0x6c7e40
  83aa39:	6a 00                	push   0x0
  83aa3b:	e8 40 dd e8 ff       	call   0x6c8780
  83aa40:	57                   	push   edi
  83aa41:	6a 01                	push   0x1
  83aa43:	6a 00                	push   0x0
  83aa45:	e8 26 76 db ff       	call   0x5f2070
  83aa4a:	6a 02                	push   0x2
  83aa4c:	57                   	push   edi
  83aa4d:	e8 ee d3 e8 ff       	call   0x6c7e40
  83aa52:	e8 99 dd ff ff       	call   0x8387f0
  83aa57:	57                   	push   edi
  83aa58:	e8 c3 67 e3 ff       	call   0x671220
  83aa5d:	57                   	push   edi
  83aa5e:	e8 1d f6 c3 ff       	call   0x47a080
  83aa63:	57                   	push   edi
  83aa64:	e8 27 61 c0 ff       	call   0x440b90
  83aa69:	57                   	push   edi
  83aa6a:	e8 51 10 d9 ff       	call   0x5cbac0
  83aa6f:	8b 0d e4 60 5b 02    	mov    ecx,DWORD PTR ds:0x25b60e4
  83aa75:	51                   	push   ecx
  83aa76:	e8 75 5f e5 ff       	call   0x6909f0
  83aa7b:	83 c4 38             	add    esp,0x38
  83aa7e:	85 c0                	test   eax,eax
  83aa80:	0f 8e 3a 01 00 00    	jle    0x83abc0
  83aa86:	33 c9                	xor    ecx,ecx
  83aa88:	8b d0                	mov    edx,eax
  83aa8a:	8d 9b 00 00 00 00    	lea    ebx,[ebx+0x0]
  83aa90:	8b 35 c0 c9 8e 02    	mov    esi,DWORD PTR ds:0x28ec9c0
  83aa96:	c7 04 31 00 00 00 00 	mov    DWORD PTR [ecx+esi*1],0x0
  83aa9d:	81 c1 80 e1 04 00    	add    ecx,0x4e180
  83aaa3:	4a                   	dec    edx
  83aaa4:	75 ea                	jne    0x83aa90
  83aaa6:	85 c0                	test   eax,eax
  83aaa8:	0f 8e 12 01 00 00    	jle    0x83abc0
  83aaae:	53                   	push   ebx
  83aaaf:	55                   	push   ebp
  83aab0:	33 db                	xor    ebx,ebx
  83aab2:	8b e8                	mov    ebp,eax
  83aab4:	8b 15 c0 c9 8e 02    	mov    edx,DWORD PTR ds:0x28ec9c0
  83aaba:	8d 44 24 11          	lea    eax,[esp+0x11]
  83aabe:	50                   	push   eax
  83aabf:	6a 01                	push   0x1
  83aac1:	57                   	push   edi
  83aac2:	8d 34 13             	lea    esi,[ebx+edx*1]
  83aac5:	e8 f6 93 d1 ff       	call   0x553ec0
  83aaca:	0f b6 44 24 1d       	movzx  eax,BYTE PTR [esp+0x1d]
  83aacf:	83 c4 0c             	add    esp,0xc
  83aad2:	89 06                	mov    DWORD PTR [esi],eax
  83aad4:	83 f8 03             	cmp    eax,0x3
  83aad7:	0f 8c d4 00 00 00    	jl     0x83abb1
  83aadd:	8d 4c 24 12          	lea    ecx,[esp+0x12]
  83aae1:	51                   	push   ecx
  83aae2:	6a 01                	push   0x1
  83aae4:	57                   	push   edi
  83aae5:	e8 d6 93 d1 ff       	call   0x553ec0
  83aaea:	0f b6 54 24 1e       	movzx  edx,BYTE PTR [esp+0x1e]
  83aaef:	8d 44 24 20          	lea    eax,[esp+0x20]
  83aaf3:	50                   	push   eax
  83aaf4:	6a 02                	push   0x2
  83aaf6:	57                   	push   edi
  83aaf7:	89 96 8c 02 04 00    	mov    DWORD PTR [esi+0x4028c],edx
  83aafd:	e8 be 93 d1 ff       	call   0x553ec0
  83ab02:	66 8b 44 24 2c       	mov    ax,WORD PTR [esp+0x2c]
  83ab07:	83 c4 18             	add    esp,0x18
  83ab0a:	66 85 c0             	test   ax,ax
  83ab0d:	74 17                	je     0x83ab26
  83ab0f:	0f bf c8             	movsx  ecx,ax
  83ab12:	51                   	push   ecx
  83ab13:	6a 00                	push   0x0
  83ab15:	e8 46 cb e5 ff       	call   0x697660
  83ab1a:	0f b7 d0             	movzx  edx,ax
  83ab1d:	83 c4 08             	add    esp,0x8
  83ab20:	89 96 84 02 04 00    	mov    DWORD PTR [esi+0x40284],edx
  83ab26:	83 7c 24 24 00       	cmp    DWORD PTR [esp+0x24],0x0
  83ab2b:	0f 85 80 00 00 00    	jne    0x83abb1
  83ab31:	8d 86 98 02 04 00    	lea    eax,[esi+0x40298]
  83ab37:	50                   	push   eax
  83ab38:	68 00 c4 00 00       	push   0xc400
  83ab3d:	57                   	push   edi
  83ab3e:	e8 7d 93 d1 ff       	call   0x553ec0
  83ab43:	8d 8e 50 e0 04 00    	lea    ecx,[esi+0x4e050]
  83ab49:	51                   	push   ecx
  83ab4a:	6a 08                	push   0x8
  83ab4c:	57                   	push   edi
  83ab4d:	e8 6e 93 d1 ff       	call   0x553ec0
  83ab52:	8d 54 24 2b          	lea    edx,[esp+0x2b]
  83ab56:	52                   	push   edx
  83ab57:	6a 01                	push   0x1
  83ab59:	57                   	push   edi
  83ab5a:	e8 61 93 d1 ff       	call   0x553ec0
  83ab5f:	83 c4 24             	add    esp,0x24
  83ab62:	80 7c 24 13 00       	cmp    BYTE PTR [esp+0x13],0x0
  83ab67:	74 15                	je     0x83ab7e
  83ab69:	8d 86 c2 c7 04 00    	lea    eax,[esi+0x4c7c2]
  83ab6f:	50                   	push   eax
  83ab70:	68 80 18 00 00       	push   0x1880
  83ab75:	57                   	push   edi
  83ab76:	e8 45 93 d1 ff       	call   0x553ec0
  83ab7b:	83 c4 0c             	add    esp,0xc
  83ab7e:	8d 8e 98 c6 04 00    	lea    ecx,[esi+0x4c698]
  83ab84:	51                   	push   ecx
  83ab85:	6a 20                	push   0x20
  83ab87:	57                   	push   edi
  83ab88:	e8 33 93 d1 ff       	call   0x553ec0
  83ab8d:	8d 96 b8 c6 04 00    	lea    edx,[esi+0x4c6b8]
  83ab93:	52                   	push   edx
  83ab94:	68 00 01 00 00       	push   0x100
  83ab99:	57                   	push   edi
  83ab9a:	e8 21 93 d1 ff       	call   0x553ec0
  83ab9f:	81 c6 b8 c7 04 00    	add    esi,0x4c7b8
  83aba5:	56                   	push   esi
  83aba6:	6a 0a                	push   0xa
  83aba8:	57                   	push   edi
  83aba9:	e8 12 93 d1 ff       	call   0x553ec0
  83abae:	83 c4 24             	add    esp,0x24
  83abb1:	81 c3 80 e1 04 00    	add    ebx,0x4e180
  83abb7:	4d                   	dec    ebp
  83abb8:	0f 85 f6 fe ff ff    	jne    0x83aab4
  83abbe:	5d                   	pop    ebp
  83abbf:	5b                   	pop    ebx
  83abc0:	8d 44 24 0c          	lea    eax,[esp+0xc]
  83abc4:	50                   	push   eax
  83abc5:	6a 04                	push   0x4
  83abc7:	57                   	push   edi
  83abc8:	e8 f3 92 d1 ff       	call   0x553ec0
  83abcd:	8b 4c 24 18          	mov    ecx,DWORD PTR [esp+0x18]
  83abd1:	8d 54 24 18          	lea    edx,[esp+0x18]
  83abd5:	52                   	push   edx
  83abd6:	6a 04                	push   0x4
  83abd8:	57                   	push   edi
  83abd9:	89 0d 30 ca 8e 02    	mov    DWORD PTR ds:0x28eca30,ecx
  83abdf:	e8 dc 92 d1 ff       	call   0x553ec0
  83abe4:	8b 44 24 24          	mov    eax,DWORD PTR [esp+0x24]
  83abe8:	68 2c 90 8f 02       	push   0x28f902c
  83abed:	68 80 00 00 00       	push   0x80
  83abf2:	57                   	push   edi
  83abf3:	a3 34 ca 8e 02       	mov    ds:0x28eca34,eax
  83abf8:	e8 c3 92 d1 ff       	call   0x553ec0
  83abfd:	68 f0 ad 8f 02       	push   0x28fadf0
  83ac02:	6a 0c                	push   0xc
  83ac04:	57                   	push   edi
  83ac05:	e8 b6 92 d1 ff       	call   0x553ec0
  83ac0a:	68 08 ae 8f 02       	push   0x28fae08
  83ac0f:	6a 0c                	push   0xc
  83ac11:	57                   	push   edi
  83ac12:	e8 a9 92 d1 ff       	call   0x553ec0
  83ac17:	68 fc ad 8f 02       	push   0x28fadfc
  83ac1c:	6a 0c                	push   0xc
  83ac1e:	57                   	push   edi
  83ac1f:	e8 9c 92 d1 ff       	call   0x553ec0
  83ac24:	83 c4 48             	add    esp,0x48
  83ac27:	6a 03                	push   0x3
  83ac29:	57                   	push   edi
  83ac2a:	e8 11 d2 e8 ff       	call   0x6c7e40
  83ac2f:	83 c4 08             	add    esp,0x8
  83ac32:	83 7c 24 18 00       	cmp    DWORD PTR [esp+0x18],0x0
  83ac37:	74 0d                	je     0x83ac46
  83ac39:	8b 4c 24 14          	mov    ecx,DWORD PTR [esp+0x14]
  83ac3d:	51                   	push   ecx
  83ac3e:	e8 6d f6 ff ff       	call   0x83a2b0
  83ac43:	83 c4 04             	add    esp,0x4
  83ac46:	e8 a5 e1 ff ff       	call   0x838df0
  83ac4b:	6a 06                	push   0x6
  83ac4d:	57                   	push   edi
  83ac4e:	e8 ed d1 e8 ff       	call   0x6c7e40
  83ac53:	8d 54 24 20          	lea    edx,[esp+0x20]
  83ac57:	52                   	push   edx
  83ac58:	6a 01                	push   0x1
  83ac5a:	57                   	push   edi
  83ac5b:	e8 60 92 d1 ff       	call   0x553ec0
  83ac60:	6a ff                	push   0xffffffff
  83ac62:	57                   	push   edi
  83ac63:	e8 d8 d1 e8 ff       	call   0x6c7e40
  83ac68:	83 c4 1c             	add    esp,0x1c
  83ac6b:	80 7f 25 00          	cmp    BYTE PTR [edi+0x25],0x0
  83ac6f:	5f                   	pop    edi
  83ac70:	5e                   	pop    esi
  83ac71:	74 11                	je     0x83ac84
  83ac73:	68 84 df bd 00       	push   0xbddf84
  83ac78:	6a 01                	push   0x1
  83ac7a:	6a 01                	push   0x1
  83ac7c:	e8 3f 30 c3 ff       	call   0x46dcc0
  83ac81:	83 c4 0c             	add    esp,0xc
  83ac84:	6a 00                	push   0x0
  83ac86:	e8 15 cc d5 ff       	call   0x5978a0
  83ac8b:	83 c4 0c             	add    esp,0xc
  83ac8e:	c3                   	ret
  83ac8f:	cc                   	int3


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

006ab3a0 <.text+0x2aa3a0>:
  6ab3a0:	56                   	push   esi
  6ab3a1:	8b 74 24 10          	mov    esi,DWORD PTR [esp+0x10]
  6ab3a5:	85 f6                	test   esi,esi
  6ab3a7:	74 50                	je     0x6ab3f9
  6ab3a9:	a1 20 31 bd 02       	mov    eax,ds:0x2bd3120
  6ab3ae:	6a 00                	push   0x0
  6ab3b0:	50                   	push   eax
  6ab3b1:	e8 5a b7 da ff       	call   0x456b10
  6ab3b6:	6a 00                	push   0x0
  6ab3b8:	e8 f3 39 e0 ff       	call   0x4aedb0
  6ab3bd:	8b 0d 20 31 bd 02    	mov    ecx,DWORD PTR ds:0x2bd3120
  6ab3c3:	6a 01                	push   0x1
  6ab3c5:	51                   	push   ecx
  6ab3c6:	e8 45 b7 da ff       	call   0x456b10
  6ab3cb:	e8 50 72 04 00       	call   0x6f2620
  6ab3d0:	e8 2b 05 04 00       	call   0x6eb900
  6ab3d5:	e8 76 82 e7 ff       	call   0x523650
  6ab3da:	68 00 06 00 00       	push   0x600
  6ab3df:	6a 00                	push   0x0
  6ab3e1:	68 14 88 33 02       	push   0x2338814
  6ab3e6:	e8 25 10 3c 00       	call   0xa6c410
  6ab3eb:	6a 01                	push   0x1
  6ab3ed:	6a 01                	push   0x1
  6ab3ef:	6a 00                	push   0x0
  6ab3f1:	e8 1a a1 ff ff       	call   0x6a5510
  6ab3f6:	83 c4 2c             	add    esp,0x2c
  6ab3f9:	e8 32 e7 f8 ff       	call   0x639b30
  6ab3fe:	e8 8d 91 fb ff       	call   0x664590
  6ab403:	8b 54 24 14          	mov    edx,DWORD PTR [esp+0x14]
  6ab407:	8b 44 24 0c          	mov    eax,DWORD PTR [esp+0xc]
  6ab40b:	52                   	push   edx
  6ab40c:	56                   	push   esi
  6ab40d:	50                   	push   eax
  6ab40e:	e8 0d f6 18 00       	call   0x83aa20
  6ab413:	83 c4 0c             	add    esp,0xc
  6ab416:	85 f6                	test   esi,esi
  6ab418:	74 66                	je     0x6ab480
  6ab41a:	be b8 14 1c 02       	mov    esi,0x21c14b8
  6ab41f:	90                   	nop
  6ab420:	80 7e 03 00          	cmp    BYTE PTR [esi+0x3],0x0
  6ab424:	74 14                	je     0x6ab43a
  6ab426:	80 3e 00             	cmp    BYTE PTR [esi],0x0
  6ab429:	74 0f                	je     0x6ab43a
  6ab42b:	8d 8e 08 ff ff ff    	lea    ecx,[esi-0xf8]
  6ab431:	51                   	push   ecx
  6ab432:	e8 49 46 fd ff       	call   0x67fa80
  6ab437:	83 c4 04             	add    esp,0x4
  6ab43a:	81 c6 1c 03 00 00    	add    esi,0x31c
  6ab440:	81 fe b8 84 28 02    	cmp    esi,0x22884b8
  6ab446:	7c d8                	jl     0x6ab420
  6ab448:	8b 15 ac 87 33 02    	mov    edx,DWORD PTR ds:0x23387ac
  6ab44e:	a1 80 87 33 02       	mov    eax,ds:0x2338780
  6ab453:	8b 0d 8c 87 33 02    	mov    ecx,DWORD PTR ds:0x233878c
  6ab459:	68 20 27 00 00       	push   0x2720
  6ab45e:	52                   	push   edx
  6ab45f:	8b 15 84 87 33 02    	mov    edx,DWORD PTR ds:0x2338784
  6ab465:	68 f8 57 00 00       	push   0x57f8
  6ab46a:	50                   	push   eax
  6ab46b:	68 1c 03 00 00       	push   0x31c
  6ab470:	51                   	push   ecx
  6ab471:	52                   	push   edx
  6ab472:	e8 19 c8 f0 ff       	call   0x5b7c90
  6ab477:	83 c4 1c             	add    esp,0x1c
  6ab47a:	5e                   	pop    esi
  6ab47b:	e9 60 83 d6 ff       	jmp    0x4137e0
  6ab480:	5e                   	pop    esi
  6ab481:	c3                   	ret


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

00553ec0 <.text+0x152ec0>:
  553ec0:	53                   	push   ebx
  553ec1:	8b 5c 24 0c          	mov    ebx,DWORD PTR [esp+0xc]
  553ec5:	85 db                	test   ebx,ebx
  553ec7:	0f 84 98 00 00 00    	je     0x553f65
  553ecd:	56                   	push   esi
  553ece:	8b 74 24 0c          	mov    esi,DWORD PTR [esp+0xc]
  553ed2:	80 7e 25 00          	cmp    BYTE PTR [esi+0x25],0x0
  553ed6:	0f 85 88 00 00 00    	jne    0x553f64
  553edc:	80 7e 26 00          	cmp    BYTE PTR [esi+0x26],0x0
  553ee0:	0f 84 81 00 00 00    	je     0x553f67
  553ee6:	55                   	push   ebp
  553ee7:	8b eb                	mov    ebp,ebx
  553ee9:	85 db                	test   ebx,ebx
  553eeb:	7e 76                	jle    0x553f63
  553eed:	57                   	push   edi
  553eee:	8b ff                	mov    edi,edi
  553ef0:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  553ef3:	3b 46 2c             	cmp    eax,DWORD PTR [esi+0x2c]
  553ef6:	75 3e                	jne    0x553f36
  553ef8:	8b 46 08             	mov    eax,DWORD PTR [esi+0x8]
  553efb:	8b 0e                	mov    ecx,DWORD PTR [esi]
  553efd:	8b 3c 01             	mov    edi,DWORD PTR [ecx+eax*1]
  553f00:	6a 00                	push   0x0
  553f02:	8d 54 24 1c          	lea    edx,[esp+0x1c]
  553f06:	52                   	push   edx
  553f07:	83 c0 04             	add    eax,0x4
  553f0a:	8d 56 30             	lea    edx,[esi+0x30]
  553f0d:	52                   	push   edx
  553f0e:	89 46 08             	mov    DWORD PTR [esi+0x8],eax
  553f11:	03 c1                	add    eax,ecx
  553f13:	57                   	push   edi
  553f14:	50                   	push   eax
  553f15:	c7 44 24 2c f8 7f 00 	mov    DWORD PTR [esp+0x2c],0x7ff8
  553f1c:	00
  553f1d:	e8 be d8 1b 00       	call   0x7117e0
  553f22:	8b 44 24 2c          	mov    eax,DWORD PTR [esp+0x2c]
  553f26:	83 c4 14             	add    esp,0x14
  553f29:	01 7e 08             	add    DWORD PTR [esi+0x8],edi
  553f2c:	89 46 2c             	mov    DWORD PTR [esi+0x2c],eax
  553f2f:	c7 46 10 00 00 00 00 	mov    DWORD PTR [esi+0x10],0x0
  553f36:	8b 7e 2c             	mov    edi,DWORD PTR [esi+0x2c]
  553f39:	3b fd                	cmp    edi,ebp
  553f3b:	7c 02                	jl     0x553f3f
  553f3d:	8b fd                	mov    edi,ebp
  553f3f:	8b 4e 10             	mov    ecx,DWORD PTR [esi+0x10]
  553f42:	8b c3                	mov    eax,ebx
  553f44:	2b c5                	sub    eax,ebp
  553f46:	03 44 24 1c          	add    eax,DWORD PTR [esp+0x1c]
  553f4a:	57                   	push   edi
  553f4b:	8d 54 31 30          	lea    edx,[ecx+esi*1+0x30]
  553f4f:	52                   	push   edx
  553f50:	50                   	push   eax
  553f51:	e8 4a 81 51 00       	call   0xa6c0a0
  553f56:	01 7e 10             	add    DWORD PTR [esi+0x10],edi
  553f59:	2b ef                	sub    ebp,edi
  553f5b:	83 c4 0c             	add    esp,0xc
  553f5e:	85 ed                	test   ebp,ebp
  553f60:	7f 8e                	jg     0x553ef0
  553f62:	5f                   	pop    edi
  553f63:	5d                   	pop    ebp
  553f64:	5e                   	pop    esi
  553f65:	5b                   	pop    ebx
  553f66:	c3                   	ret
  553f67:	8b 46 08             	mov    eax,DWORD PTR [esi+0x8]
  553f6a:	8d 0c 18             	lea    ecx,[eax+ebx*1]
  553f6d:	3b 4e 04             	cmp    ecx,DWORD PTR [esi+0x4]
  553f70:	7e 1c                	jle    0x553f8e
  553f72:	80 7e 24 00          	cmp    BYTE PTR [esi+0x24],0x0
  553f76:	74 0f                	je     0x553f87
  553f78:	68 98 ee c2 00       	push   0xc2ee98
  553f7d:	6a 01                	push   0x1
  553f7f:	e8 1c d4 0a 00       	call   0x6013a0
  553f84:	83 c4 08             	add    esp,0x8
  553f87:	c6 46 25 01          	mov    BYTE PTR [esi+0x25],0x1
  553f8b:	5e                   	pop    esi
  553f8c:	5b                   	pop    ebx
  553f8d:	c3                   	ret
  553f8e:	8b 16                	mov    edx,DWORD PTR [esi]
  553f90:	03 d0                	add    edx,eax
  553f92:	8b 44 24 14          	mov    eax,DWORD PTR [esp+0x14]
  553f96:	53                   	push   ebx
  553f97:	52                   	push   edx
  553f98:	50                   	push   eax
  553f99:	e8 02 81 51 00       	call   0xa6c0a0
  553f9e:	01 5e 08             	add    DWORD PTR [esi+0x8],ebx
  553fa1:	83 c4 0c             	add    esp,0xc
  553fa4:	5e                   	pop    esi
  553fa5:	5b                   	pop    ebx
  553fa6:	c3                   	ret


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

006c7e40 <.text+0x2c6e40>:
  6c7e40:	8b 4c 24 04          	mov    ecx,DWORD PTR [esp+0x4]
  6c7e44:	53                   	push   ebx
  6c7e45:	33 db                	xor    ebx,ebx
  6c7e47:	38 59 25             	cmp    BYTE PTR [ecx+0x25],bl
  6c7e4a:	75 2d                	jne    0x6c7e79
  6c7e4c:	8b 54 24 0c          	mov    edx,DWORD PTR [esp+0xc]
  6c7e50:	89 51 14             	mov    DWORD PTR [ecx+0x14],edx
  6c7e53:	3b d3                	cmp    edx,ebx
  6c7e55:	7c 22                	jl     0x6c7e79
  6c7e57:	33 c0                	xor    eax,eax
  6c7e59:	89 59 1c             	mov    DWORD PTR [ecx+0x1c],ebx
  6c7e5c:	89 59 20             	mov    DWORD PTR [ecx+0x20],ebx
  6c7e5f:	3b d3                	cmp    edx,ebx
  6c7e61:	74 0a                	je     0x6c7e6d
  6c7e63:	56                   	push   esi
  6c7e64:	8b 31                	mov    esi,DWORD PTR [ecx]
  6c7e66:	03 04 06             	add    eax,DWORD PTR [esi+eax*1]
  6c7e69:	4a                   	dec    edx
  6c7e6a:	75 fa                	jne    0x6c7e66
  6c7e6c:	5e                   	pop    esi
  6c7e6d:	83 c0 04             	add    eax,0x4
  6c7e70:	89 41 08             	mov    DWORD PTR [ecx+0x8],eax
  6c7e73:	89 59 2c             	mov    DWORD PTR [ecx+0x2c],ebx
  6c7e76:	89 59 10             	mov    DWORD PTR [ecx+0x10],ebx
  6c7e79:	5b                   	pop    ebx
  6c7e7a:	c3                   	ret


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

00486120 <.text+0x85120>:
  486120:	53                   	push   ebx
  486121:	8b 5c 24 08          	mov    ebx,DWORD PTR [esp+0x8]
  486125:	55                   	push   ebp
  486126:	8b 6c 24 10          	mov    ebp,DWORD PTR [esp+0x10]
  48612a:	56                   	push   esi
  48612b:	8b 74 24 1c          	mov    esi,DWORD PTR [esp+0x1c]
  48612f:	57                   	push   edi
  486130:	8b 7c 24 1c          	mov    edi,DWORD PTR [esp+0x1c]
  486134:	56                   	push   esi
  486135:	57                   	push   edi
  486136:	53                   	push   ebx
  486137:	c7 45 00 00 00 00 00 	mov    DWORD PTR [ebp+0x0],0x0
  48613e:	e8 6d cc 26 00       	call   0x6f2db0
  486143:	83 c4 0c             	add    esp,0xc
  486146:	85 c0                	test   eax,eax
  486148:	75 67                	jne    0x4861b1
  48614a:	56                   	push   esi
  48614b:	57                   	push   edi
  48614c:	53                   	push   ebx
  48614d:	e8 0e 7e 1d 00       	call   0x65df60
  486152:	83 c4 0c             	add    esp,0xc
  486155:	85 c0                	test   eax,eax
  486157:	75 58                	jne    0x4861b1
  486159:	56                   	push   esi
  48615a:	57                   	push   edi
  48615b:	53                   	push   ebx
  48615c:	e8 3f 2b 1a 00       	call   0x628ca0
  486161:	83 c4 0c             	add    esp,0xc
  486164:	85 c0                	test   eax,eax
  486166:	75 49                	jne    0x4861b1
  486168:	56                   	push   esi
  486169:	57                   	push   edi
  48616a:	53                   	push   ebx
  48616b:	e8 e0 f0 00 00       	call   0x495250
  486170:	83 c4 0c             	add    esp,0xc
  486173:	85 c0                	test   eax,eax
  486175:	75 3a                	jne    0x4861b1
  486177:	56                   	push   esi
  486178:	57                   	push   edi
  486179:	53                   	push   ebx
  48617a:	e8 a1 8a 17 00       	call   0x5fec20
  48617f:	83 c4 0c             	add    esp,0xc
  486182:	85 c0                	test   eax,eax
  486184:	75 2b                	jne    0x4861b1
  486186:	56                   	push   esi
  486187:	57                   	push   edi
  486188:	53                   	push   ebx
  486189:	e8 e2 9d 08 00       	call   0x50ff70
  48618e:	83 c4 0c             	add    esp,0xc
  486191:	85 c0                	test   eax,eax
  486193:	75 1c                	jne    0x4861b1
  486195:	56                   	push   esi
  486196:	57                   	push   edi
  486197:	55                   	push   ebp
  486198:	53                   	push   ebx
  486199:	e8 62 db fe ff       	call   0x473d00
  48619e:	83 c4 10             	add    esp,0x10
  4861a1:	85 c0                	test   eax,eax
  4861a3:	75 0c                	jne    0x4861b1
  4861a5:	56                   	push   esi
  4861a6:	57                   	push   edi
  4861a7:	55                   	push   ebp
  4861a8:	53                   	push   ebx
  4861a9:	e8 92 42 3d 00       	call   0x85a440
  4861ae:	83 c4 10             	add    esp,0x10
  4861b1:	5f                   	pop    edi
  4861b2:	5e                   	pop    esi
  4861b3:	5d                   	pop    ebp
  4861b4:	5b                   	pop    ebx
  4861b5:	c3                   	ret
  4861b6:	cc                   	int3
  4861b7:	cc                   	int3
  4861b8:	cc                   	int3
  4861b9:	cc                   	int3
  4861ba:	cc                   	int3
  4861bb:	cc                   	int3
  4861bc:	cc                   	int3
  4861bd:	cc                   	int3
  4861be:	cc                   	int3
  4861bf:	cc                   	int3


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

004f0460 <.text+0xef460>:
  4f0460:	c6                   	(bad)
  4f0461:	8d 50 01             	lea    edx,[eax+0x1]
  4f0464:	8a 08                	mov    cl,BYTE PTR [eax]
  4f0466:	40                   	inc    eax
  4f0467:	84 c9                	test   cl,cl
  4f0469:	75 f9                	jne    0x4f0464
  4f046b:	2b c2                	sub    eax,edx
  4f046d:	0f 85 1b 01 00 00    	jne    0x4f058e
  4f0473:	85 db                	test   ebx,ebx
  4f0475:	75 1b                	jne    0x4f0492
  4f0477:	8d 44 24 1c          	lea    eax,[esp+0x1c]
  4f047b:	50                   	push   eax
  4f047c:	8d 4c 24 28          	lea    ecx,[esp+0x28]
  4f0480:	51                   	push   ecx
  4f0481:	8d 54 24 28          	lea    edx,[esp+0x28]
  4f0485:	52                   	push   edx
  4f0486:	8d 44 24 24          	lea    eax,[esp+0x24]
  4f048a:	50                   	push   eax
  4f048b:	e8 b0 cb fb ff       	call   0x4ad040
  4f0490:	eb 19                	jmp    0x4f04ab
  4f0492:	8d 4c 24 1c          	lea    ecx,[esp+0x1c]
  4f0496:	51                   	push   ecx
  4f0497:	8d 54 24 28          	lea    edx,[esp+0x28]
  4f049b:	52                   	push   edx
  4f049c:	8d 44 24 28          	lea    eax,[esp+0x28]
  4f04a0:	50                   	push   eax
  4f04a1:	8d 4c 24 24          	lea    ecx,[esp+0x24]
  4f04a5:	51                   	push   ecx
  4f04a6:	e8 e5 60 17 00       	call   0x666590
  4f04ab:	8b e8                	mov    ebp,eax
  4f04ad:	83 c4 10             	add    esp,0x10
  4f04b0:	85 ed                	test   ebp,ebp
  4f04b2:	0f 84 d6 00 00 00    	je     0x4f058e
  4f04b8:	83 7c 24 20 01       	cmp    DWORD PTR [esp+0x20],0x1
  4f04bd:	75 32                	jne    0x4f04f1
  4f04bf:	f6                   	.byte 0xf6


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

008387f0 <.text+0x4377f0>:
  8387f0:	81 ec 08 01 00 00    	sub    esp,0x108
  8387f6:	53                   	push   ebx
  8387f7:	56                   	push   esi
  8387f8:	8d 44 24 0c          	lea    eax,[esp+0xc]
  8387fc:	50                   	push   eax
  8387fd:	6a 04                	push   0x4
  8387ff:	57                   	push   edi
  838800:	e8 bb b6 d1 ff       	call   0x553ec0
  838805:	bb 01 00 00 00       	mov    ebx,0x1
  83880a:	83 c4 0c             	add    esp,0xc
  83880d:	39 5c 24 0c          	cmp    DWORD PTR [esp+0xc],ebx
  838811:	76 7c                	jbe    0x83888f
  838813:	8d 4c 24 0b          	lea    ecx,[esp+0xb]
  838817:	51                   	push   ecx
  838818:	6a 01                	push   0x1
  83881a:	57                   	push   edi
  83881b:	e8 a0 b6 d1 ff       	call   0x553ec0
  838820:	0f b6 74 24 17       	movzx  esi,BYTE PTR [esp+0x17]
  838825:	83 c4 0c             	add    esp,0xc
  838828:	81 fe 00 01 00 00    	cmp    esi,0x100
  83882e:	7c 0f                	jl     0x83883f
  838830:	68 d4 69 c1 00       	push   0xc169d4
  838835:	6a 01                	push   0x1
  838837:	e8 64 8b dc ff       	call   0x6013a0
  83883c:	83 c4 08             	add    esp,0x8
  83883f:	8d 54 24 10          	lea    edx,[esp+0x10]
  838843:	52                   	push   edx
  838844:	56                   	push   esi
  838845:	57                   	push   edi
  838846:	e8 75 b6 d1 ff       	call   0x553ec0
  83884b:	8d 44 24 1c          	lea    eax,[esp+0x1c]
  83884f:	68 e0 8b 54 00       	push   0x548be0
  838854:	50                   	push   eax
  838855:	c6 44 34 24 00       	mov    BYTE PTR [esp+esi*1+0x24],0x0
  83885a:	e8 a1 c5 e4 ff       	call   0x684e00
  83885f:	83 c4 14             	add    esp,0x14
  838862:	3b c3                	cmp    eax,ebx
  838864:	75 37                	jne    0x83889d
  838866:	8d 53 01             	lea    edx,[ebx+0x1]
  838869:	33 d3                	xor    edx,ebx
  83886b:	81 e2 ff 00 00 00    	and    edx,0xff
  838871:	8b cb                	mov    ecx,ebx
  838873:	33 da                	xor    ebx,edx
  838875:	0f b6 c3             	movzx  eax,bl
  838878:	81 e1 ff 00 00 00    	and    ecx,0xff
  83887e:	c7 04 8d 30 be 1b 02 	mov    DWORD PTR [ecx*4+0x21bbe30],0x1
  838885:	01 00 00 00
  838889:	3b 44 24 0c          	cmp    eax,DWORD PTR [esp+0xc]
  83888d:	72 84                	jb     0x838813
  83888f:	5e                   	pop    esi
  838890:	b8 01 00 00 00       	mov    eax,0x1
  838895:	5b                   	pop    ebx
  838896:	81 c4 08 01 00 00    	add    esp,0x108
  83889c:	c3                   	ret
  83889d:	5e                   	pop    esi
  83889e:	33 c0                	xor    eax,eax
  8388a0:	5b                   	pop    ebx
  8388a1:	81 c4 08 01 00 00    	add    esp,0x108
  8388a7:	c3                   	ret
  8388a8:	cc                   	int3
  8388a9:	cc                   	int3
  8388aa:	cc                   	int3
  8388ab:	cc                   	int3
  8388ac:	cc                   	int3
  8388ad:	cc                   	int3
  8388ae:	cc                   	int3
  8388af:	cc                   	int3
  8388b0:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  8388b3:	83 ec 18             	sub    esp,0x18
  8388b6:	53                   	push   ebx
  8388b7:	8b 1d a8 b4 31 02    	mov    ebx,DWORD PTR ds:0x231b4a8
  8388bd:	55                   	push   ebp
  8388be:	57                   	push   edi
  8388bf:	bf 04 00 00 00       	mov    edi,0x4
  8388c4:	03 c7                	add    eax,edi
  8388c6:	3d f8 7f 00 00       	cmp    eax,0x7ff8
  8388cb:	72 09                	jb     0x8388d6
  8388cd:	56                   	push   esi
  8388ce:	e8 cd 4b e7 ff       	call   0x6ad4a0
  8388d3:	83 c4 04             	add    esp,0x4
  8388d6:	8b 4e 10             	mov    ecx,DWORD PTR [esi+0x10]
  8388d9:	88 5c 31 30          	mov    BYTE PTR [ecx+esi*1+0x30],bl
  8388dd:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  8388e0:	8b d3                	mov    edx,ebx
  8388e2:	c1 fa 08             	sar    edx,0x8
  8388e5:	88 54 30 31          	mov    BYTE PTR [eax+esi*1+0x31],dl
  8388e9:	8b 56 10             	mov    edx,DWORD PTR [esi+0x10]
  8388ec:	8b cb                	mov    ecx,ebx
  8388ee:	c1 f9 10             	sar    ecx,0x10
  8388f1:	88 4c 32 32          	mov    BYTE PTR [edx+esi*1+0x32],cl
  8388f5:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  8388f8:	c1 fb 18             	sar    ebx,0x18
  8388fb:	88 5c 30 33          	mov    BYTE PTR [eax+esi*1+0x33],bl
  8388ff:	01 7e 10             	add    DWORD PTR [esi+0x10],edi
  838902:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838905:	8b 1d 3c d3 31 02    	mov    ebx,DWORD PTR ds:0x231d33c
  83890b:	83 c0 04             	add    eax,0x4
  83890e:	3d f8 7f 00 00       	cmp    eax,0x7ff8
  838913:	72 09                	jb     0x83891e
  838915:	56                   	push   esi
  838916:	e8 85 4b e7 ff       	call   0x6ad4a0
  83891b:	83 c4 04             	add    esp,0x4
  83891e:	8b 4e 10             	mov    ecx,DWORD PTR [esi+0x10]
  838921:	88 5c 31 30          	mov    BYTE PTR [ecx+esi*1+0x30],bl
  838925:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838928:	8b d3                	mov    edx,ebx
  83892a:	c1 fa 08             	sar    edx,0x8
  83892d:	88 54 30 31          	mov    BYTE PTR [eax+esi*1+0x31],dl
  838931:	8b 56 10             	mov    edx,DWORD PTR [esi+0x10]
  838934:	8b cb                	mov    ecx,ebx
  838936:	c1 f9 10             	sar    ecx,0x10
  838939:	88 4c 32 32          	mov    BYTE PTR [edx+esi*1+0x32],cl
  83893d:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838940:	c1 fb 18             	sar    ebx,0x18
  838943:	88 5c 30 33          	mov    BYTE PTR [eax+esi*1+0x33],bl
  838947:	01 7e 10             	add    DWORD PTR [esi+0x10],edi
  83894a:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  83894d:	8b 1d 40 d3 31 02    	mov    ebx,DWORD PTR ds:0x231d340
  838953:	83 c0 04             	add    eax,0x4
  838956:	3d f8 7f 00 00       	cmp    eax,0x7ff8
  83895b:	72 09                	jb     0x838966
  83895d:	56                   	push   esi
  83895e:	e8 3d 4b e7 ff       	call   0x6ad4a0
  838963:	83 c4 04             	add    esp,0x4
  838966:	8b 4e 10             	mov    ecx,DWORD PTR [esi+0x10]
  838969:	88 5c 31 30          	mov    BYTE PTR [ecx+esi*1+0x30],bl
  83896d:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838970:	8b d3                	mov    edx,ebx
  838972:	c1 fa 08             	sar    edx,0x8
  838975:	88 54 30 31          	mov    BYTE PTR [eax+esi*1+0x31],dl
  838979:	8b 56 10             	mov    edx,DWORD PTR [esi+0x10]
  83897c:	8b cb                	mov    ecx,ebx
  83897e:	c1 f9 10             	sar    ecx,0x10
  838981:	88 4c 32 32          	mov    BYTE PTR [edx+esi*1+0x32],cl
  838985:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838988:	c1 fb 18             	sar    ebx,0x18
  83898b:	88 5c 30 33          	mov    BYTE PTR [eax+esi*1+0x33],bl
  83898f:	01 7e 10             	add    DWORD PTR [esi+0x10],edi
  838992:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838995:	bd 30 b7 31 02       	mov    ebp,0x231b730
  83899a:	89 6c 24 10          	mov    DWORD PTR [esp+0x10],ebp
  83899e:	eb 05                	jmp    0x8389a5
  8389a0:	bf 04 00 00 00       	mov    edi,0x4
  8389a5:	8b 9d 7c fd ff ff    	mov    ebx,DWORD PTR [ebp-0x284]
  8389ab:	83 c0 04             	add    eax,0x4
  8389ae:	3d f8 7f 00 00       	cmp    eax,0x7ff8
  8389b3:	72 09                	jb     0x8389be
  8389b5:	56                   	push   esi
  8389b6:	e8 e5 4a e7 ff       	call   0x6ad4a0
  8389bb:	83 c4 04             	add    esp,0x4
  8389be:	8b 4e 10             	mov    ecx,DWORD PTR [esi+0x10]
  8389c1:	88 5c 31 30          	mov    BYTE PTR [ecx+esi*1+0x30],bl
  8389c5:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  8389c8:	8b d3                	mov    edx,ebx
  8389ca:	c1 fa 08             	sar    edx,0x8
  8389cd:	88 54 30 31          	mov    BYTE PTR [eax+esi*1+0x31],dl
  8389d1:	8b 56 10             	mov    edx,DWORD PTR [esi+0x10]
  8389d4:	8b cb                	mov    ecx,ebx
  8389d6:	c1 f9 10             	sar    ecx,0x10
  8389d9:	88 4c 32 32          	mov    BYTE PTR [edx+esi*1+0x32],cl
  8389dd:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  8389e0:	c1 fb 18             	sar    ebx,0x18
  8389e3:	88 5c 30 33          	mov    BYTE PTR [eax+esi*1+0x33],bl
  8389e7:	01 7e 10             	add    DWORD PTR [esi+0x10],edi
  8389ea:	83 bd 7c fd ff ff 00 	cmp    DWORD PTR [ebp-0x284],0x0
  8389f1:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  8389f4:	c7 44 24 18 00 00 00 	mov    DWORD PTR [esp+0x18],0x0
  8389fb:	00
  8389fc:	0f 8e d0 02 00 00    	jle    0x838cd2
  838a02:	81 c5 80 fd ff ff    	add    ebp,0xfffffd80
  838a08:	89 6c 24 14          	mov    DWORD PTR [esp+0x14],ebp
  838a0c:	8d 64 24 00          	lea    esp,[esp+0x0]
  838a10:	8b 4c 24 14          	mov    ecx,DWORD PTR [esp+0x14]
  838a14:	8b 39                	mov    edi,DWORD PTR [ecx]
  838a16:	0f b7 57 0c          	movzx  edx,WORD PTR [edi+0xc]
  838a1a:	52                   	push   edx
  838a1b:	e8 10 98 cf ff       	call   0x532230
  838a20:	83 c4 04             	add    esp,0x4
  838a23:	8b e8                	mov    ebp,eax
  838a25:	8d 50 01             	lea    edx,[eax+0x1]
  838a28:	8a 08                	mov    cl,BYTE PTR [eax]
  838a2a:	40                   	inc    eax
  838a2b:	84 c9                	test   cl,cl
  838a2d:	75 f9                	jne    0x838a28
  838a2f:	2b c2                	sub    eax,edx
  838a31:	8b d8                	mov    ebx,eax
  838a33:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838a36:	8d 48 01             	lea    ecx,[eax+0x1]
  838a39:	88 5c 24 0f          	mov    BYTE PTR [esp+0xf],bl
  838a3d:	81 f9 f8 7f 00 00    	cmp    ecx,0x7ff8
  838a43:	7c 12                	jl     0x838a57
  838a45:	8d 54 24 0f          	lea    edx,[esp+0xf]
  838a49:	52                   	push   edx
  838a4a:	6a 01                	push   0x1
  838a4c:	56                   	push   esi
  838a4d:	e8 8e 5c da ff       	call   0x5de6e0
  838a52:	83 c4 0c             	add    esp,0xc
  838a55:	eb 07                	jmp    0x838a5e
  838a57:	88 5c 30 30          	mov    BYTE PTR [eax+esi*1+0x30],bl
  838a5b:	ff 46 10             	inc    DWORD PTR [esi+0x10]
  838a5e:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838a61:	8d 0c 18             	lea    ecx,[eax+ebx*1]
  838a64:	81 f9 f8 7f 00 00    	cmp    ecx,0x7ff8
  838a6a:	7c 0d                	jl     0x838a79
  838a6c:	55                   	push   ebp
  838a6d:	53                   	push   ebx
  838a6e:	56                   	push   esi
  838a6f:	e8 6c 5c da ff       	call   0x5de6e0
  838a74:	83 c4 0c             	add    esp,0xc
  838a77:	eb 12                	jmp    0x838a8b
  838a79:	53                   	push   ebx
  838a7a:	8d 54 30 30          	lea    edx,[eax+esi*1+0x30]
  838a7e:	55                   	push   ebp
  838a7f:	52                   	push   edx
  838a80:	e8 1b 36 23 00       	call   0xa6c0a0
  838a85:	83 c4 0c             	add    esp,0xc
  838a88:	01 5e 10             	add    DWORD PTR [esi+0x10],ebx
  838a8b:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838a8e:	8b 5f 10             	mov    ebx,DWORD PTR [edi+0x10]
  838a91:	bd 04 00 00 00       	mov    ebp,0x4
  838a96:	03 c5                	add    eax,ebp
  838a98:	3d f8 7f 00 00       	cmp    eax,0x7ff8
  838a9d:	72 09                	jb     0x838aa8
  838a9f:	56                   	push   esi
  838aa0:	e8 fb 49 e7 ff       	call   0x6ad4a0
  838aa5:	83 c4 04             	add    esp,0x4
  838aa8:	8b 4e 10             	mov    ecx,DWORD PTR [esi+0x10]
  838aab:	88 5c 31 30          	mov    BYTE PTR [ecx+esi*1+0x30],bl
  838aaf:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838ab2:	8b d3                	mov    edx,ebx
  838ab4:	c1 fa 08             	sar    edx,0x8
  838ab7:	88 54 30 31          	mov    BYTE PTR [eax+esi*1+0x31],dl
  838abb:	8b 56 10             	mov    edx,DWORD PTR [esi+0x10]
  838abe:	8b cb                	mov    ecx,ebx
  838ac0:	c1 f9 10             	sar    ecx,0x10
  838ac3:	88 4c 32 32          	mov    BYTE PTR [edx+esi*1+0x32],cl
  838ac7:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838aca:	c1 fb 18             	sar    ebx,0x18
  838acd:	88 5c 30 33          	mov    BYTE PTR [eax+esi*1+0x33],bl
  838ad1:	01 6e 10             	add    DWORD PTR [esi+0x10],ebp
  838ad4:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838ad7:	8b 5f 14             	mov    ebx,DWORD PTR [edi+0x14]
  838ada:	83 c0 04             	add    eax,0x4
  838add:	3d f8 7f 00 00       	cmp    eax,0x7ff8
  838ae2:	72 09                	jb     0x838aed
  838ae4:	56                   	push   esi
  838ae5:	e8 b6 49 e7 ff       	call   0x6ad4a0
  838aea:	83 c4 04             	add    esp,0x4
  838aed:	8b 4e 10             	mov    ecx,DWORD PTR [esi+0x10]
  838af0:	88 5c 31 30          	mov    BYTE PTR [ecx+esi*1+0x30],bl
  838af4:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838af7:	8b d3                	mov    edx,ebx
  838af9:	c1 fa 08             	sar    edx,0x8
  838afc:	88 54 30 31          	mov    BYTE PTR [eax+esi*1+0x31],dl
  838b00:	8b 56 10             	mov    edx,DWORD PTR [esi+0x10]
  838b03:	8b cb                	mov    ecx,ebx
  838b05:	c1 f9 10             	sar    ecx,0x10
  838b08:	88 4c 32 32          	mov    BYTE PTR [edx+esi*1+0x32],cl
  838b0c:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838b0f:	c1 fb 18             	sar    ebx,0x18
  838b12:	88 5c 30 33          	mov    BYTE PTR [eax+esi*1+0x33],bl
  838b16:	01 6e 10             	add    DWORD PTR [esi+0x10],ebp
  838b19:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838b1c:	f3 0f 10 47 18       	movss  xmm0,DWORD PTR [edi+0x18]
  838b21:	83 c0 04             	add    eax,0x4
  838b24:	f3 0f 11 44 24 1c    	movss  DWORD PTR [esp+0x1c],xmm0
  838b2a:	3d f8 7f 00 00       	cmp    eax,0x7ff8
  838b2f:	72 09                	jb     0x838b3a
  838b31:	56                   	push   esi
  838b32:	e8 69 49 e7 ff       	call   0x6ad4a0
  838b37:	83 c4 04             	add    esp,0x4
  838b3a:	8b 4e 10             	mov    ecx,DWORD PTR [esi+0x10]
  838b3d:	8b 44 24 1c          	mov    eax,DWORD PTR [esp+0x1c]
  838b41:	88 44 31 30          	mov    BYTE PTR [ecx+esi*1+0x30],al
  838b45:	8b 4e 10             	mov    ecx,DWORD PTR [esi+0x10]
  838b48:	8b d0                	mov    edx,eax
  838b4a:	c1 ea 08             	shr    edx,0x8
  838b4d:	88 54 31 31          	mov    BYTE PTR [ecx+esi*1+0x31],dl
  838b51:	8b 4e 10             	mov    ecx,DWORD PTR [esi+0x10]
  838b54:	8b d0                	mov    edx,eax
  838b56:	c1 ea 10             	shr    edx,0x10
  838b59:	88 54 31 32          	mov    BYTE PTR [ecx+esi*1+0x32],dl
  838b5d:	8b 56 10             	mov    edx,DWORD PTR [esi+0x10]
  838b60:	c1 e8 18             	shr    eax,0x18
  838b63:	88 44 32 33          	mov    BYTE PTR [edx+esi*1+0x33],al
  838b67:	01 6e 10             	add    DWORD PTR [esi+0x10],ebp
  838b6a:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838b6d:	f3 0f 10 47 1c       	movss  xmm0,DWORD PTR [edi+0x1c]
  838b72:	83 c0 04             	add    eax,0x4
  838b75:	f3 0f 11 44 24 20    	movss  DWORD PTR [esp+0x20],xmm0
  838b7b:	3d f8 7f 00 00       	cmp    eax,0x7ff8
  838b80:	72 09                	jb     0x838b8b
  838b82:	56                   	push   esi
  838b83:	e8 18 49 e7 ff       	call   0x6ad4a0
  838b88:	83 c4 04             	add    esp,0x4
  838b8b:	8b 4e 10             	mov    ecx,DWORD PTR [esi+0x10]
  838b8e:	8b 44 24 20          	mov    eax,DWORD PTR [esp+0x20]
  838b92:	88 44 31 30          	mov    BYTE PTR [ecx+esi*1+0x30],al
  838b96:	8b 4e 10             	mov    ecx,DWORD PTR [esi+0x10]
  838b99:	8b d0                	mov    edx,eax
  838b9b:	c1 ea 08             	shr    edx,0x8
  838b9e:	88 54 31 31          	mov    BYTE PTR [ecx+esi*1+0x31],dl
  838ba2:	8b 4e 10             	mov    ecx,DWORD PTR [esi+0x10]
  838ba5:	8b d0                	mov    edx,eax
  838ba7:	c1 ea 10             	shr    edx,0x10
  838baa:	88 54 31 32          	mov    BYTE PTR [ecx+esi*1+0x32],dl
  838bae:	8b 56 10             	mov    edx,DWORD PTR [esi+0x10]
  838bb1:	c1 e8 18             	shr    eax,0x18
  838bb4:	88 44 32 33          	mov    BYTE PTR [edx+esi*1+0x33],al
  838bb8:	01 6e 10             	add    DWORD PTR [esi+0x10],ebp
  838bbb:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838bbe:	8b 5f 20             	mov    ebx,DWORD PTR [edi+0x20]
  838bc1:	83 c0 04             	add    eax,0x4
  838bc4:	3d f8 7f 00 00       	cmp    eax,0x7ff8
  838bc9:	72 09                	jb     0x838bd4
  838bcb:	56                   	push   esi
  838bcc:	e8 cf 48 e7 ff       	call   0x6ad4a0
  838bd1:	83 c4 04             	add    esp,0x4
  838bd4:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838bd7:	88 5c 30 30          	mov    BYTE PTR [eax+esi*1+0x30],bl
  838bdb:	8b 56 10             	mov    edx,DWORD PTR [esi+0x10]
  838bde:	8b cb                	mov    ecx,ebx
  838be0:	c1 f9 08             	sar    ecx,0x8
  838be3:	88 4c 32 31          	mov    BYTE PTR [edx+esi*1+0x31],cl
  838be7:	8b 4e 10             	mov    ecx,DWORD PTR [esi+0x10]
  838bea:	8b c3                	mov    eax,ebx
  838bec:	c1 f8 10             	sar    eax,0x10
  838bef:	88 44 31 32          	mov    BYTE PTR [ecx+esi*1+0x32],al
  838bf3:	8b 56 10             	mov    edx,DWORD PTR [esi+0x10]
  838bf6:	c1 fb 18             	sar    ebx,0x18
  838bf9:	88 5c 32 33          	mov    BYTE PTR [edx+esi*1+0x33],bl
  838bfd:	01 6e 10             	add    DWORD PTR [esi+0x10],ebp
  838c00:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838c03:	8b 5f 24             	mov    ebx,DWORD PTR [edi+0x24]
  838c06:	83 c0 04             	add    eax,0x4
  838c09:	3d f8 7f 00 00       	cmp    eax,0x7ff8
  838c0e:	72 09                	jb     0x838c19
  838c10:	56                   	push   esi
  838c11:	e8 8a 48 e7 ff       	call   0x6ad4a0
  838c16:	83 c4 04             	add    esp,0x4
  838c19:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838c1c:	88 5c 30 30          	mov    BYTE PTR [eax+esi*1+0x30],bl
  838c20:	8b 56 10             	mov    edx,DWORD PTR [esi+0x10]
  838c23:	8b cb                	mov    ecx,ebx
  838c25:	c1 f9 08             	sar    ecx,0x8
  838c28:	88 4c 32 31          	mov    BYTE PTR [edx+esi*1+0x31],cl
  838c2c:	8b 4e 10             	mov    ecx,DWORD PTR [esi+0x10]
  838c2f:	8b c3                	mov    eax,ebx
  838c31:	c1 f8 10             	sar    eax,0x10
  838c34:	88 44 31 32          	mov    BYTE PTR [ecx+esi*1+0x32],al
  838c38:	8b 56 10             	mov    edx,DWORD PTR [esi+0x10]
  838c3b:	c1 fb 18             	sar    ebx,0x18
  838c3e:	88 5c 32 33          	mov    BYTE PTR [edx+esi*1+0x33],bl
  838c42:	01 6e 10             	add    DWORD PTR [esi+0x10],ebp
  838c45:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838c48:	8a 5f 2c             	mov    bl,BYTE PTR [edi+0x2c]
  838c4b:	40                   	inc    eax
  838c4c:	3d f8 7f 00 00       	cmp    eax,0x7ff8
  838c51:	72 09                	jb     0x838c5c
  838c53:	56                   	push   esi
  838c54:	e8 47 48 e7 ff       	call   0x6ad4a0
  838c59:	83 c4 04             	add    esp,0x4
  838c5c:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838c5f:	88 5c 30 30          	mov    BYTE PTR [eax+esi*1+0x30],bl
  838c63:	ff 46 10             	inc    DWORD PTR [esi+0x10]
  838c66:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838c69:	8b 5f 30             	mov    ebx,DWORD PTR [edi+0x30]
  838c6c:	83 c0 04             	add    eax,0x4
  838c6f:	3d f8 7f 00 00       	cmp    eax,0x7ff8
  838c74:	72 09                	jb     0x838c7f
  838c76:	56                   	push   esi
  838c77:	e8 24 48 e7 ff       	call   0x6ad4a0
  838c7c:	83 c4 04             	add    esp,0x4
  838c7f:	8b 4e 10             	mov    ecx,DWORD PTR [esi+0x10]
  838c82:	01 6c 24 14          	add    DWORD PTR [esp+0x14],ebp
  838c86:	88 5c 31 30          	mov    BYTE PTR [ecx+esi*1+0x30],bl
  838c8a:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838c8d:	8b d3                	mov    edx,ebx
  838c8f:	c1 fa 08             	sar    edx,0x8
  838c92:	88 54 30 31          	mov    BYTE PTR [eax+esi*1+0x31],dl
  838c96:	8b 56 10             	mov    edx,DWORD PTR [esi+0x10]
  838c99:	8b cb                	mov    ecx,ebx
  838c9b:	c1 f9 10             	sar    ecx,0x10
  838c9e:	88 4c 32 32          	mov    BYTE PTR [edx+esi*1+0x32],cl
  838ca2:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838ca5:	8b 4c 24 18          	mov    ecx,DWORD PTR [esp+0x18]
  838ca9:	8b 54 24 10          	mov    edx,DWORD PTR [esp+0x10]
  838cad:	c1 fb 18             	sar    ebx,0x18
  838cb0:	88 5c 30 33          	mov    BYTE PTR [eax+esi*1+0x33],bl
  838cb4:	01 6e 10             	add    DWORD PTR [esi+0x10],ebp
  838cb7:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838cba:	41                   	inc    ecx
  838cbb:	89 4c 24 18          	mov    DWORD PTR [esp+0x18],ecx
  838cbf:	3b 8a 7c fd ff ff    	cmp    ecx,DWORD PTR [edx-0x284]
  838cc5:	0f 8c 45 fd ff ff    	jl     0x838a10
  838ccb:	8b ea                	mov    ebp,edx
  838ccd:	bf 04 00 00 00       	mov    edi,0x4
  838cd2:	8b 5d 00             	mov    ebx,DWORD PTR [ebp+0x0]
  838cd5:	83 c0 04             	add    eax,0x4
  838cd8:	3d f8 7f 00 00       	cmp    eax,0x7ff8
  838cdd:	72 09                	jb     0x838ce8
  838cdf:	56                   	push   esi
  838ce0:	e8 bb 47 e7 ff       	call   0x6ad4a0
  838ce5:	83 c4 04             	add    esp,0x4
  838ce8:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838ceb:	88 5c 30 30          	mov    BYTE PTR [eax+esi*1+0x30],bl
  838cef:	8b 56 10             	mov    edx,DWORD PTR [esi+0x10]
  838cf2:	8b cb                	mov    ecx,ebx
  838cf4:	c1 f9 08             	sar    ecx,0x8
  838cf7:	88 4c 32 31          	mov    BYTE PTR [edx+esi*1+0x31],cl
  838cfb:	8b 4e 10             	mov    ecx,DWORD PTR [esi+0x10]
  838cfe:	8b c3                	mov    eax,ebx
  838d00:	c1 f8 10             	sar    eax,0x10
  838d03:	88 44 31 32          	mov    BYTE PTR [ecx+esi*1+0x32],al
  838d07:	8b 56 10             	mov    edx,DWORD PTR [esi+0x10]
  838d0a:	c1 fb 18             	sar    ebx,0x18
  838d0d:	88 5c 32 33          	mov    BYTE PTR [edx+esi*1+0x33],bl
  838d11:	01 7e 10             	add    DWORD PTR [esi+0x10],edi
  838d14:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838d17:	33 ff                	xor    edi,edi
  838d19:	39 7d 00             	cmp    DWORD PTR [ebp+0x0],edi
  838d1c:	0f 8e a1 00 00 00    	jle    0x838dc3
  838d22:	8b 4d 04             	mov    ecx,DWORD PTR [ebp+0x4]
  838d25:	8b 1c f9             	mov    ebx,DWORD PTR [ecx+edi*8]
  838d28:	83 c0 04             	add    eax,0x4
  838d2b:	8d 2c f9             	lea    ebp,[ecx+edi*8]
  838d2e:	3d f8 7f 00 00       	cmp    eax,0x7ff8
  838d33:	72 09                	jb     0x838d3e
  838d35:	56                   	push   esi
  838d36:	e8 65 47 e7 ff       	call   0x6ad4a0
  838d3b:	83 c4 04             	add    esp,0x4
  838d3e:	8b 56 10             	mov    edx,DWORD PTR [esi+0x10]
  838d41:	88 5c 32 30          	mov    BYTE PTR [edx+esi*1+0x30],bl
  838d45:	8b 4e 10             	mov    ecx,DWORD PTR [esi+0x10]
  838d48:	8b c3                	mov    eax,ebx
  838d4a:	c1 f8 08             	sar    eax,0x8
  838d4d:	88 44 31 31          	mov    BYTE PTR [ecx+esi*1+0x31],al
  838d51:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838d54:	8b d3                	mov    edx,ebx
  838d56:	c1 fa 10             	sar    edx,0x10
  838d59:	88 54 30 32          	mov    BYTE PTR [eax+esi*1+0x32],dl
  838d5d:	8b 4e 10             	mov    ecx,DWORD PTR [esi+0x10]
  838d60:	c1 fb 18             	sar    ebx,0x18
  838d63:	88 5c 31 33          	mov    BYTE PTR [ecx+esi*1+0x33],bl
  838d67:	83 46 10 04          	add    DWORD PTR [esi+0x10],0x4
  838d6b:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838d6e:	8b 5d 04             	mov    ebx,DWORD PTR [ebp+0x4]
  838d71:	83 c0 04             	add    eax,0x4
  838d74:	3d f8 7f 00 00       	cmp    eax,0x7ff8
  838d79:	72 09                	jb     0x838d84
  838d7b:	56                   	push   esi
  838d7c:	e8 1f 47 e7 ff       	call   0x6ad4a0
  838d81:	83 c4 04             	add    esp,0x4
  838d84:	8b 56 10             	mov    edx,DWORD PTR [esi+0x10]
  838d87:	88 5c 32 30          	mov    BYTE PTR [edx+esi*1+0x30],bl
  838d8b:	8b 4e 10             	mov    ecx,DWORD PTR [esi+0x10]
  838d8e:	8b c3                	mov    eax,ebx
  838d90:	c1 f8 08             	sar    eax,0x8
  838d93:	88 44 31 31          	mov    BYTE PTR [ecx+esi*1+0x31],al
  838d97:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838d9a:	8b d3                	mov    edx,ebx
  838d9c:	c1 fa 10             	sar    edx,0x10
  838d9f:	88 54 30 32          	mov    BYTE PTR [eax+esi*1+0x32],dl
  838da3:	8b 4e 10             	mov    ecx,DWORD PTR [esi+0x10]
  838da6:	8b 54 24 10          	mov    edx,DWORD PTR [esp+0x10]
  838daa:	c1 fb 18             	sar    ebx,0x18
  838dad:	88 5c 31 33          	mov    BYTE PTR [ecx+esi*1+0x33],bl
  838db1:	83 46 10 04          	add    DWORD PTR [esi+0x10],0x4
  838db5:	8b 46 10             	mov    eax,DWORD PTR [esi+0x10]
  838db8:	47                   	inc    edi
  838db9:	8b ea                	mov    ebp,edx
  838dbb:	3b 3a                	cmp    edi,DWORD PTR [edx]
  838dbd:	0f 8c 5f ff ff ff    	jl     0x838d22
  838dc3:	81 c5 8c 02 00 00    	add    ebp,0x28c
  838dc9:	89 6c 24 10          	mov    DWORD PTR [esp+0x10],ebp
  838dcd:	81 fd c0 d5 31 02    	cmp    ebp,0x231d5c0
  838dd3:	0f 8c c7 fb ff ff    	jl     0x8389a0
  838dd9:	5f                   	pop    edi
  838dda:	5d                   	pop    ebp
  838ddb:	b8 01 00 00 00       	mov    eax,0x1
  838de0:	5b                   	pop    ebx
  838de1:	83 c4 18             	add    esp,0x18
  838de4:	c3                   	ret
  838de5:	cc                   	int3
  838de6:	cc                   	int3
  838de7:	cc                   	int3
  838de8:	cc                   	int3
  838de9:	cc                   	int3
  838dea:	cc                   	int3
  838deb:	cc                   	int3
  838dec:	cc                   	int3
  838ded:	cc                   	int3
  838dee:	cc                   	int3
  838def:	cc                   	int3


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

00671220 <.text+0x270220>:
  671220:	51                   	push   ecx
  671221:	53                   	push   ebx
  671222:	8b 5c 24 0c          	mov    ebx,DWORD PTR [esp+0xc]
  671226:	56                   	push   esi
  671227:	8d 44 24 08          	lea    eax,[esp+0x8]
  67122b:	50                   	push   eax
  67122c:	6a 04                	push   0x4
  67122e:	53                   	push   ebx
  67122f:	e8 8c 2c ee ff       	call   0x553ec0
  671234:	8b 44 24 14          	mov    eax,DWORD PTR [esp+0x14]
  671238:	83 c4 0c             	add    esp,0xc
  67123b:	33 f6                	xor    esi,esi
  67123d:	a3 b0 93 3f 02       	mov    ds:0x23f93b0,eax
  671242:	85 c0                	test   eax,eax
  671244:	7e 23                	jle    0x671269
  671246:	57                   	push   edi
  671247:	bf b0 7b 3f 02       	mov    edi,0x23f7bb0
  67124c:	8d 64 24 00          	lea    esp,[esp+0x0]
  671250:	57                   	push   edi
  671251:	6a 0c                	push   0xc
  671253:	53                   	push   ebx
  671254:	e8 67 2c ee ff       	call   0x553ec0
  671259:	46                   	inc    esi
  67125a:	83 c4 0c             	add    esp,0xc
  67125d:	83 c7 0c             	add    edi,0xc
  671260:	3b 35 b0 93 3f 02    	cmp    esi,DWORD PTR ds:0x23f93b0
  671266:	7c e8                	jl     0x671250
  671268:	5f                   	pop    edi
  671269:	5e                   	pop    esi
  67126a:	5b                   	pop    ebx
  67126b:	59                   	pop    ecx
  67126c:	c3                   	ret


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

005f2070 <.text+0x1f1070>:
  5f2070:	83 ec 10             	sub    esp,0x10
  5f2073:	53                   	push   ebx
  5f2074:	55                   	push   ebp
  5f2075:	56                   	push   esi
  5f2076:	57                   	push   edi
  5f2077:	8b 7c 24 2c          	mov    edi,DWORD PTR [esp+0x2c]
  5f207b:	8d 44 24 14          	lea    eax,[esp+0x14]
  5f207f:	50                   	push   eax
  5f2080:	6a 04                	push   0x4
  5f2082:	57                   	push   edi
  5f2083:	e8 38 1e f6 ff       	call   0x553ec0
  5f2088:	8b 5c 24 30          	mov    ebx,DWORD PTR [esp+0x30]
  5f208c:	8b 4c 24 20          	mov    ecx,DWORD PTR [esp+0x20]
  5f2090:	8b f3                	mov    esi,ebx
  5f2092:	6b f6 54             	imul   esi,esi,0x54
  5f2095:	8d 54 24 30          	lea    edx,[esp+0x30]
  5f2099:	52                   	push   edx
  5f209a:	6a 02                	push   0x2
  5f209c:	57                   	push   edi
  5f209d:	89 8e 10 a8 de 02    	mov    DWORD PTR [esi+0x2dea810],ecx
  5f20a3:	e8 18 1e f6 ff       	call   0x553ec0
  5f20a8:	8b 8e 4c a8 de 02    	mov    ecx,DWORD PTR [esi+0x2dea84c]
  5f20ae:	66 8b 44 24 3c       	mov    ax,WORD PTR [esp+0x3c]
  5f20b3:	68 00 00 01 00       	push   0x10000
  5f20b8:	6a 00                	push   0x0
  5f20ba:	51                   	push   ecx
  5f20bb:	66 89 86 32 a8 de 02 	mov    WORD PTR [esi+0x2dea832],ax
  5f20c2:	e8 09 ce ed ff       	call   0x4ceed0
  5f20c7:	8b 96 50 a8 de 02    	mov    edx,DWORD PTR [esi+0x2dea850]
  5f20cd:	68 00 00 01 00       	push   0x10000
  5f20d2:	6a 00                	push   0x0
  5f20d4:	52                   	push   edx
  5f20d5:	e8 f6 cd ed ff       	call   0x4ceed0
  5f20da:	a1 e4 98 3e 03       	mov    eax,ds:0x33e98e4
  5f20df:	64 8b 0d 2c 00 00 00 	mov    ecx,DWORD PTR fs:0x2c
  5f20e6:	8b 04 81             	mov    eax,DWORD PTR [ecx+eax*4]
  5f20e9:	66 0f ef c0          	pxor   xmm0,xmm0
  5f20ed:	66 0f d6 80 18 1a 00 	movq   QWORD PTR [eax+0x1a18],xmm0
  5f20f4:	00
  5f20f5:	bd 01 00 00 00       	mov    ebp,0x1
  5f20fa:	66 0f d6 80 20 1a 00 	movq   QWORD PTR [eax+0x1a20],xmm0
  5f2101:	00
  5f2102:	8b d5                	mov    edx,ebp
  5f2104:	83 c4 30             	add    esp,0x30
  5f2107:	66 0f d6 80 28 1a 00 	movq   QWORD PTR [eax+0x1a28],xmm0
  5f210e:	00
  5f210f:	66 0f d6 80 30 1a 00 	movq   QWORD PTR [eax+0x1a30],xmm0
  5f2116:	00
  5f2117:	c7 80 14 1a 00 00 00 	mov    DWORD PTR [eax+0x1a14],0x0
  5f211e:	00 00 00
  5f2121:	66 3b 96 32 a8 de 02 	cmp    dx,WORD PTR [esi+0x2dea832]
  5f2128:	77 2f                	ja     0x5f2159
  5f212a:	8d 9b 00 00 00 00    	lea    ebx,[ebx+0x0]
  5f2130:	53                   	push   ebx
  5f2131:	e8 9a c8 10 00       	call   0x6fe9d0
  5f2136:	8b 8e 50 a8 de 02    	mov    ecx,DWORD PTR [esi+0x2dea850]
  5f213c:	66 89 04 69          	mov    WORD PTR [ecx+ebp*2],ax
  5f2140:	8b 96 4c a8 de 02    	mov    edx,DWORD PTR [esi+0x2dea84c]
  5f2146:	66 89 2c 42          	mov    WORD PTR [edx+eax*2],bp
  5f214a:	0f b7 86 32 a8 de 02 	movzx  eax,WORD PTR [esi+0x2dea832]
  5f2151:	45                   	inc    ebp
  5f2152:	83 c4 04             	add    esp,0x4
  5f2155:	3b e8                	cmp    ebp,eax
  5f2157:	76 d7                	jbe    0x5f2130
  5f2159:	bd 01 00 00 00       	mov    ebp,0x1
  5f215e:	8b cd                	mov    ecx,ebp
  5f2160:	66 3b 8e 32 a8 de 02 	cmp    cx,WORD PTR [esi+0x2dea832]
  5f2167:	77 28                	ja     0x5f2191
  5f2169:	8d a4 24 00 00 00 00 	lea    esp,[esp+0x0]
  5f2170:	8b 96 50 a8 de 02    	mov    edx,DWORD PTR [esi+0x2dea850]
  5f2176:	0f b7 04 6a          	movzx  eax,WORD PTR [edx+ebp*2]
  5f217a:	57                   	push   edi
  5f217b:	50                   	push   eax
  5f217c:	53                   	push   ebx
  5f217d:	e8                   	.byte 0xe8
  5f217e:	1e                   	push   ds
  5f217f:	c9                   	leave


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

0067ef70 <.text+0x27df70>:
  67ef70:	ec                   	in     al,dx
  67ef71:	b0 be                	mov    al,0xbe
  67ef73:	00 e8                	add    al,ch
  67ef75:	a7                   	cmps   DWORD PTR ds:[esi],DWORD PTR es:[edi]
  67ef76:	b1 dc                	mov    cl,0xdc
  67ef78:	ff 50 6a             	call   DWORD PTR [eax+0x6a]
  67ef7b:	16                   	push   ss
  67ef7c:	e8 bf 4e ff ff       	call   0x673e40
  67ef81:	53                   	push   ebx
  67ef82:	e8 79 88 e4 ff       	call   0x4c7800
  67ef87:	8b 44 24 30          	mov    eax,DWORD PTR [esp+0x30]
  67ef8b:	83 c4 24             	add    esp,0x24
  67ef8e:	3b c3                	cmp    eax,ebx
  67ef90:	74 4d                	je     0x67efdf
  67ef92:	53                   	push   ebx
  67ef93:	6a 01                	push   0x1
  67ef95:	50                   	push   eax
  67ef96:	53                   	push   ebx
  67ef97:	e8 04 c4 02 00       	call   0x6ab3a0
  67ef9c:	64 8b 15 2c 00 00 00 	mov    edx,DWORD PTR fs:0x2c
  67efa3:	a1 e4 98 3e 03       	mov    eax,ds:0x33e98e4
  67efa8:	8b 0c 82             	mov    ecx,DWORD PTR [edx+eax*4]
  67efab:	6a 01                	push   0x1
  67efad:	89 99 50 1a 00 00    	mov    DWORD PTR [ecx+0x1a50],ebx
  67efb3:	c7 05 c0 87 33 02 01 	mov    DWORD PTR ds:0x23387c0,0x1
  67efba:	00 00 00
  67efbd:	e8                   	.byte 0xe8
  67efbe:	6e                   	outs   dx,BYTE PTR ds:[esi]
  67efbf:	fa                   	cli
