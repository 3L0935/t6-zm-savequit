
/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/bin/plutonium-bootstrapper-win32.exe:     file format pei-i386


Disassembly of section .main:

12b3c01f <.main+0x20601f>:
12b3c01f:	a1 04 9c 74 12       	mov    eax,ds:0x12749c04
12b3c024:	0f 57 c0             	xorps  xmm0,xmm0
12b3c027:	0f 11 45 d8          	movups XMMWORD PTR [ebp-0x28],xmm0
12b3c02b:	89 45 d8             	mov    DWORD PTR [ebp-0x28],eax
12b3c02e:	66 a1 08 9c 74 12    	mov    ax,ds:0x12749c08
12b3c034:	66 89 45 dc          	mov    WORD PTR [ebp-0x24],ax
12b3c038:	a0 0a 9c 74 12       	mov    al,ds:0x12749c0a
12b3c03d:	c7 45 e8 07 00 00 00 	mov    DWORD PTR [ebp-0x18],0x7
12b3c044:	c7 45 ec 0f 00 00 00 	mov    DWORD PTR [ebp-0x14],0xf
12b3c04b:	88 45 de             	mov    BYTE PTR [ebp-0x22],al
12b3c04e:	c6 45 df 00          	mov    BYTE PTR [ebp-0x21],0x0
12b3c052:	6a 00                	push   0x0
12b3c054:	8d 45 d8             	lea    eax,[ebp-0x28]
12b3c057:	c7 45 fc 1a 00 00 00 	mov    DWORD PTR [ebp-0x4],0x1a
12b3c05e:	68 30 9f b3 12       	push   0x12b39f30
12b3c063:	50                   	push   eax
12b3c064:	e8 37 db ff ff       	call   0x12b39ba0
12b3c069:	8b 45 ec             	mov    eax,DWORD PTR [ebp-0x14]
12b3c06c:	83 c4 0c             	add    esp,0xc
12b3c06f:	83 f8 0f             	cmp    eax,0xf
12b3c072:	76 10                	jbe    0x12b3c084
12b3c074:	50                   	push   eax
12b3c075:	ff 75 d8             	push   DWORD PTR [ebp-0x28]
12b3c078:	8d 45 d8             	lea    eax,[ebp-0x28]
12b3c07b:	50                   	push   eax
12b3c07c:	e8 5f 39 ed ff       	call   0x12a0f9e0
12b3c081:	83 c4 0c             	add    esp,0xc


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/bin/plutonium-bootstrapper-win32.exe:     file format pei-i386


Disassembly of section .main:

12b39ba0 <.main+0x203ba0>:
12b39ba0:	55                   	push   ebp
12b39ba1:	8b ec                	mov    ebp,esp
12b39ba3:	6a ff                	push   0xffffffff
12b39ba5:	68 f5 c8 f2 12       	push   0x12f2c8f5
12b39baa:	64 a1 00 00 00 00    	mov    eax,fs:0x0
12b39bb0:	50                   	push   eax
12b39bb1:	83 ec 48             	sub    esp,0x48
12b39bb4:	a1 c0 df 40 12       	mov    eax,ds:0x1240dfc0
12b39bb9:	33 c5                	xor    eax,ebp
12b39bbb:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
12b39bbe:	53                   	push   ebx
12b39bbf:	56                   	push   esi
12b39bc0:	57                   	push   edi
12b39bc1:	50                   	push   eax
12b39bc2:	8d 45 f4             	lea    eax,[ebp-0xc]
12b39bc5:	64 a3 00 00 00 00    	mov    fs:0x0,eax
12b39bcb:	80 7d 10 00          	cmp    BYTE PTR [ebp+0x10],0x0
12b39bcf:	8b 5d 08             	mov    ebx,DWORD PTR [ebp+0x8]
12b39bd2:	0f 84 6c 01 00 00    	je     0x12b39d44
12b39bd8:	8b 3d 1c d1 70 12    	mov    edi,DWORD PTR ds:0x1270d11c
12b39bde:	a1 20 d1 70 12       	mov    eax,ds:0x1270d120
12b39be3:	3b f8                	cmp    edi,eax
12b39be5:	0f 84 9a 00 00 00    	je     0x12b39c85
12b39beb:	0f 1f 44 00 00       	nop    DWORD PTR [eax+eax*1+0x0]
12b39bf0:	83 7b 14 0f          	cmp    DWORD PTR [ebx+0x14],0xf
12b39bf4:	8b d3                	mov    edx,ebx
12b39bf6:	76 02                	jbe    0x12b39bfa
12b39bf8:	8b 13                	mov    edx,DWORD PTR [ebx]
12b39bfa:	83 7f 14 0f          	cmp    DWORD PTR [edi+0x14],0xf
12b39bfe:	8b f7                	mov    esi,edi
12b39c00:	8b 4f 10             	mov    ecx,DWORD PTR [edi+0x10]
12b39c03:	76 02                	jbe    0x12b39c07
12b39c05:	8b 37                	mov    esi,DWORD PTR [edi]
12b39c07:	3b 4b 10             	cmp    ecx,DWORD PTR [ebx+0x10]
12b39c0a:	75 6e                	jne    0x12b39c7a
12b39c0c:	85 c9                	test   ecx,ecx
12b39c0e:	0f 84 cb 00 00 00    	je     0x12b39cdf
12b39c14:	83 e9 04             	sub    ecx,0x4
12b39c17:	72 18                	jb     0x12b39c31
12b39c19:	0f 1f 80 00 00 00 00 	nop    DWORD PTR [eax+0x0]
12b39c20:	8b 06                	mov    eax,DWORD PTR [esi]
12b39c22:	3b 02                	cmp    eax,DWORD PTR [edx]
12b39c24:	75 10                	jne    0x12b39c36
12b39c26:	83 c6 04             	add    esi,0x4
12b39c29:	83 c2 04             	add    edx,0x4
12b39c2c:	83 e9 04             	sub    ecx,0x4
12b39c2f:	73 ef                	jae    0x12b39c20
12b39c31:	83 f9 fc             	cmp    ecx,0xfffffffc
12b39c34:	74 34                	je     0x12b39c6a
12b39c36:	8a 06                	mov    al,BYTE PTR [esi]
12b39c38:	3a 02                	cmp    al,BYTE PTR [edx]
12b39c3a:	75 27                	jne    0x12b39c63
12b39c3c:	83 f9 fd             	cmp    ecx,0xfffffffd
12b39c3f:	74 29                	je     0x12b39c6a
12b39c41:	8a 46 01             	mov    al,BYTE PTR [esi+0x1]
12b39c44:	3a 42 01             	cmp    al,BYTE PTR [edx+0x1]
12b39c47:	75 1a                	jne    0x12b39c63
12b39c49:	83 f9 fe             	cmp    ecx,0xfffffffe
12b39c4c:	74 1c                	je     0x12b39c6a
12b39c4e:	8a 46 02             	mov    al,BYTE PTR [esi+0x2]
12b39c51:	3a 42 02             	cmp    al,BYTE PTR [edx+0x2]
12b39c54:	75 0d                	jne    0x12b39c63
12b39c56:	83 f9 ff             	cmp    ecx,0xffffffff
12b39c59:	74 0f                	je     0x12b39c6a
12b39c5b:	8a 46 03             	mov    al,BYTE PTR [esi+0x3]
12b39c5e:	3a 42 03             	cmp    al,BYTE PTR [edx+0x3]
12b39c61:	74 07                	je     0x12b39c6a
12b39c63:	1b c0                	sbb    eax,eax
12b39c65:	83 c8 01             	or     eax,0x1
12b39c68:	eb 02                	jmp    0x12b39c6c
12b39c6a:	33 c0                	xor    eax,eax
12b39c6c:	85 c0                	test   eax,eax
12b39c6e:	0f 94 c0             	sete   al
12b39c71:	84 c0                	test   al,al
12b39c73:	75 6a                	jne    0x12b39cdf
12b39c75:	a1 20 d1 70 12       	mov    eax,ds:0x1270d120
12b39c7a:	83 c7 20             	add    edi,0x20
12b39c7d:	3b f8                	cmp    edi,eax
12b39c7f:	0f 85 6b ff ff ff    	jne    0x12b39bf0
12b39c85:	ff 05 ec 86 40 12    	inc    DWORD PTR ds:0x124086ec
12b39c8b:	8d 4d c4             	lea    ecx,[ebp-0x3c]
12b39c8e:	53                   	push   ebx
12b39c8f:	e8 6c 3b ea ff       	call   0x129dd800
12b39c94:	a1 ec 86 40 12       	mov    eax,ds:0x124086ec
12b39c99:	89 45 dc             	mov    DWORD PTR [ebp-0x24],eax
12b39c9c:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
12b39c9f:	89 45 e0             	mov    DWORD PTR [ebp-0x20],eax
12b39ca2:	8d 45 c4             	lea    eax,[ebp-0x3c]
12b39ca5:	c7 45 fc 01 00 00 00 	mov    DWORD PTR [ebp-0x4],0x1
12b39cac:	50                   	push   eax
12b39cad:	b9 1c d1 70 12       	mov    ecx,0x1270d11c
12b39cb2:	e8 79 fe ff ff       	call   0x12b39b30
12b39cb7:	8d 4d c4             	lea    ecx,[ebp-0x3c]
12b39cba:	c7 45 fc ff ff ff ff 	mov    DWORD PTR [ebp-0x4],0xffffffff
12b39cc1:	e8 ba 01 ea ff       	call   0x129d9e80
12b39cc6:	0f b7 05 ec 86 40 12 	movzx  eax,WORD PTR ds:0x124086ec
12b39ccd:	8b 0d d0 d9 45 12    	mov    ecx,DWORD PTR ds:0x1245d9d0
12b39cd3:	50                   	push   eax
12b39cd4:	53                   	push   ebx
12b39cd5:	e8 96 ab 1e 00       	call   0x12d24870
12b39cda:	e9 5f 01 00 00       	jmp    0x12b39e3e
12b39cdf:	c7 45 b4 d0 98 74 12 	mov    DWORD PTR [ebp-0x4c],0x127498d0
12b39ce6:	c7 45 b8 31 00 00 00 	mov    DWORD PTR [ebp-0x48],0x31
12b39ced:	83 7b 14 0f          	cmp    DWORD PTR [ebx+0x14],0xf
12b39cf1:	8b cb                	mov    ecx,ebx
12b39cf3:	76 02                	jbe    0x12b39cf7
12b39cf5:	8b 0b                	mov    ecx,DWORD PTR [ebx]
12b39cf7:	8b 43 10             	mov    eax,DWORD PTR [ebx+0x10]
12b39cfa:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
12b39cfd:	8d 45 e4             	lea    eax,[ebp-0x1c]
12b39d00:	89 45 c0             	mov    DWORD PTR [ebp-0x40],eax
12b39d03:	8d 45 bc             	lea    eax,[ebp-0x44]
12b39d06:	50                   	push   eax
12b39d07:	8d 45 b4             	lea    eax,[ebp-0x4c]
12b39d0a:	89 4d e8             	mov    DWORD PTR [ebp-0x18],ecx
12b39d0d:	50                   	push   eax
12b39d0e:	8d 45 ac             	lea    eax,[ebp-0x54]
12b39d11:	c7 45 e4 00 00 00 c0 	mov    DWORD PTR [ebp-0x1c],0xc0000000
12b39d18:	50                   	push   eax
12b39d19:	6a 04                	push   0x4
12b39d1b:	c7 45 fc ff ff ff ff 	mov    DWORD PTR [ebp-0x4],0xffffffff
12b39d22:	c7 45 bc 01 00 00 00 	mov    DWORD PTR [ebp-0x44],0x1
12b39d29:	c7 45 ac 03 10 73 12 	mov    DWORD PTR [ebp-0x54],0x12731003
12b39d30:	c7 45 b0 00 00 00 00 	mov    DWORD PTR [ebp-0x50],0x0
12b39d37:	e8 e4 06 31 00       	call   0x12e4a420
12b39d3c:	83 c4 10             	add    esp,0x10
12b39d3f:	e9 fa 00 00 00       	jmp    0x12b39e3e
12b39d44:	8b 3d 10 d1 70 12    	mov    edi,DWORD PTR ds:0x1270d110
12b39d4a:	a1 14 d1 70 12       	mov    eax,ds:0x1270d114
12b39d4f:	3b f8                	cmp    edi,eax
12b39d51:	0f 84 92 00 00 00    	je     0x12b39de9
12b39d57:	83 7b 14 0f          	cmp    DWORD PTR [ebx+0x14],0xf
12b39d5b:	8b d3                	mov    edx,ebx
12b39d5d:	76 02                	jbe    0x12b39d61
12b39d5f:	8b 13                	mov    edx,DWORD PTR [ebx]
12b39d61:	83 7f 14 0f          	cmp    DWORD PTR [edi+0x14],0xf
12b39d65:	8b f7                	mov    esi,edi
12b39d67:	8b 4f 10             	mov    ecx,DWORD PTR [edi+0x10]
12b39d6a:	76 02                	jbe    0x12b39d6e
12b39d6c:	8b 37                	mov    esi,DWORD PTR [edi]
12b39d6e:	3b 4b 10             	cmp    ecx,DWORD PTR [ebx+0x10]
12b39d71:	75 6b                	jne    0x12b39dde
12b39d73:	85 c9                	test   ecx,ecx
12b39d75:	0f 84 df 00 00 00    	je     0x12b39e5a
12b39d7b:	83 e9 04             	sub    ecx,0x4
12b39d7e:	72 11                	jb     0x12b39d91
12b39d80:	8b 06                	mov    eax,DWORD PTR [esi]
12b39d82:	3b 02                	cmp    eax,DWORD PTR [edx]
12b39d84:	75 10                	jne    0x12b39d96
12b39d86:	83 c6 04             	add    esi,0x4
12b39d89:	83 c2 04             	add    edx,0x4
12b39d8c:	83 e9 04             	sub    ecx,0x4
12b39d8f:	73 ef                	jae    0x12b39d80
12b39d91:	83 f9 fc             	cmp    ecx,0xfffffffc
12b39d94:	74 34                	je     0x12b39dca
12b39d96:	8a 06                	mov    al,BYTE PTR [esi]
12b39d98:	3a 02                	cmp    al,BYTE PTR [edx]
12b39d9a:	75 27                	jne    0x12b39dc3
12b39d9c:	83 f9 fd             	cmp    ecx,0xfffffffd
12b39d9f:	74 29                	je     0x12b39dca
12b39da1:	8a 46 01             	mov    al,BYTE PTR [esi+0x1]
12b39da4:	3a 42 01             	cmp    al,BYTE PTR [edx+0x1]
12b39da7:	75 1a                	jne    0x12b39dc3
12b39da9:	83 f9 fe             	cmp    ecx,0xfffffffe
12b39dac:	74 1c                	je     0x12b39dca
12b39dae:	8a 46 02             	mov    al,BYTE PTR [esi+0x2]
12b39db1:	3a 42 02             	cmp    al,BYTE PTR [edx+0x2]
12b39db4:	75 0d                	jne    0x12b39dc3
12b39db6:	83 f9 ff             	cmp    ecx,0xffffffff
12b39db9:	74 0f                	je     0x12b39dca
12b39dbb:	8a 46 03             	mov    al,BYTE PTR [esi+0x3]
12b39dbe:	3a 42 03             	cmp    al,BYTE PTR [edx+0x3]
12b39dc1:	74 07                	je     0x12b39dca
12b39dc3:	1b c0                	sbb    eax,eax
12b39dc5:	83 c8 01             	or     eax,0x1
12b39dc8:	eb 02                	jmp    0x12b39dcc
12b39dca:	33 c0                	xor    eax,eax
12b39dcc:	85 c0                	test   eax,eax
12b39dce:	0f 94 c0             	sete   al
12b39dd1:	84 c0                	test   al,al
12b39dd3:	0f 85 81 00 00 00    	jne    0x12b39e5a
12b39dd9:	a1 14 d1 70 12       	mov    eax,ds:0x1270d114
12b39dde:	83 c7 20             	add    edi,0x20
12b39de1:	3b f8                	cmp    edi,eax
12b39de3:	0f 85 6e ff ff ff    	jne    0x12b39d57
12b39de9:	ff 05 e8 86 40 12    	inc    DWORD PTR ds:0x124086e8
12b39def:	8d 4d c4             	lea    ecx,[ebp-0x3c]
12b39df2:	53                   	push   ebx
12b39df3:	e8 08 3a ea ff       	call   0x129dd800
12b39df8:	a1 e8 86 40 12       	mov    eax,ds:0x124086e8
12b39dfd:	89 45 dc             	mov    DWORD PTR [ebp-0x24],eax
12b39e00:	8b 45 0c             	mov    eax,DWORD PTR [ebp+0xc]
12b39e03:	89 45 e0             	mov    DWORD PTR [ebp-0x20],eax
12b39e06:	8d 45 c4             	lea    eax,[ebp-0x3c]
12b39e09:	c7 45 fc 03 00 00 00 	mov    DWORD PTR [ebp-0x4],0x3
12b39e10:	50                   	push   eax
12b39e11:	b9 10 d1 70 12       	mov    ecx,0x1270d110
12b39e16:	e8 15 fd ff ff       	call   0x12b39b30
12b39e1b:	8d 4d c4             	lea    ecx,[ebp-0x3c]
12b39e1e:	c7 45 fc ff ff ff ff 	mov    DWORD PTR [ebp-0x4],0xffffffff
12b39e25:	e8 56 00 ea ff       	call   0x129d9e80
12b39e2a:	0f b7 05 e8 86 40 12 	movzx  eax,WORD PTR ds:0x124086e8
12b39e31:	8b 0d d0 d9 45 12    	mov    ecx,DWORD PTR ds:0x1245d9d0
12b39e37:	50                   	push   eax
12b39e38:	53                   	push   ebx
12b39e39:	e8 c2 93 1e 00       	call   0x12d23200
12b39e3e:	8b 4d f4             	mov    ecx,DWORD PTR [ebp-0xc]
12b39e41:	64 89 0d 00 00 00 00 	mov    DWORD PTR fs:0x0,ecx
12b39e48:	59                   	pop    ecx
12b39e49:	5f                   	pop    edi
12b39e4a:	5e                   	pop    esi
12b39e4b:	5b                   	pop    ebx
12b39e4c:	8b 4d f0             	mov    ecx,DWORD PTR [ebp-0x10]
12b39e4f:	33 cd                	xor    ecx,ebp
12b39e51:	e8 6b 2e 26 00       	call   0x12d9ccc1
12b39e56:	8b e5                	mov    esp,ebp
12b39e58:	5d                   	pop    ebp
12b39e59:	c3                   	ret
12b39e5a:	c7 45 b4 04 99 74 12 	mov    DWORD PTR [ebp-0x4c],0x12749904
12b39e61:	c7 45 b8 33 00 00 00 	mov    DWORD PTR [ebp-0x48],0x33
12b39e68:	83 7b 14 0f          	cmp    DWORD PTR [ebx+0x14],0xf
12b39e6c:	8b cb                	mov    ecx,ebx
12b39e6e:	76 02                	jbe    0x12b39e72
12b39e70:	8b 0b                	mov    ecx,DWORD PTR [ebx]
12b39e72:	8b 43 10             	mov    eax,DWORD PTR [ebx+0x10]
12b39e75:	89 45 ec             	mov    DWORD PTR [ebp-0x14],eax
12b39e78:	8d 45 e4             	lea    eax,[ebp-0x1c]
12b39e7b:	89 45 b0             	mov    DWORD PTR [ebp-0x50],eax
12b39e7e:	8d 45 ac             	lea    eax,[ebp-0x54]
12b39e81:	50                   	push   eax
12b39e82:	8d 45 b4             	lea    eax,[ebp-0x4c]
12b39e85:	89 4d e8             	mov    DWORD PTR [ebp-0x18],ecx
12b39e88:	50                   	push   eax
12b39e89:	8d 45 bc             	lea    eax,[ebp-0x44]
12b39e8c:	c7 45 e4 00 00 00 c0 	mov    DWORD PTR [ebp-0x1c],0xc0000000
12b39e93:	50                   	push   eax
12b39e94:	6a 04                	push   0x4
12b39e96:	c7 45 fc ff ff ff ff 	mov    DWORD PTR [ebp-0x4],0xffffffff
12b39e9d:	c7 45 ac 01 00 00 00 	mov    DWORD PTR [ebp-0x54],0x1
12b39ea4:	c7 45 bc 03 10 73 12 	mov    DWORD PTR [ebp-0x44],0x12731003
12b39eab:	c7 45 c0 00 00 00 00 	mov    DWORD PTR [ebp-0x40],0x0
12b39eb2:	e8 69 05 31 00       	call   0x12e4a420
12b39eb7:	83 c4 10             	add    esp,0x10
12b39eba:	eb 82                	jmp    0x12b39e3e
12b39ebc:	cc                   	int3
12b39ebd:	cc                   	int3
12b39ebe:	cc                   	int3
12b39ebf:	cc                   	int3


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/bin/plutonium-bootstrapper-win32.exe:     file format pei-i386


Disassembly of section .main:

12b39f30 <.main+0x203f30>:
12b39f30:	55                   	push   ebp
12b39f31:	8b ec                	mov    ebp,esp
12b39f33:	6a ff                	push   0xffffffff
12b39f35:	68 cd 7d f1 12       	push   0x12f17dcd
12b39f3a:	64 a1 00 00 00 00    	mov    eax,fs:0x0
12b39f40:	50                   	push   eax
12b39f41:	83 ec 28             	sub    esp,0x28
12b39f44:	a1 c0 df 40 12       	mov    eax,ds:0x1240dfc0
12b39f49:	33 c5                	xor    eax,ebp
12b39f4b:	89 45 f0             	mov    DWORD PTR [ebp-0x10],eax
12b39f4e:	56                   	push   esi
12b39f4f:	57                   	push   edi
12b39f50:	50                   	push   eax
12b39f51:	8d 45 f4             	lea    eax,[ebp-0xc]
12b39f54:	64 a3 00 00 00 00    	mov    fs:0x0,eax
12b39f5a:	ff 15 cc 86 40 12    	call   DWORD PTR ds:0x124086cc
12b39f60:	83 f8 01             	cmp    eax,0x1
12b39f63:	74 0d                	je     0x12b39f72
12b39f65:	68 d8 99 74 12       	push   0x127499d8
12b39f6a:	e8 81 51 ed ff       	call   0x12a0f0f0
12b39f6f:	83 c4 04             	add    esp,0x4
12b39f72:	a1 d0 86 40 12       	mov    eax,ds:0x124086d0
12b39f77:	6a 00                	push   0x0
12b39f79:	ff d0                	call   eax
12b39f7b:	8b d0                	mov    edx,eax
12b39f7d:	c7 45 e8 00 00 00 00 	mov    DWORD PTR [ebp-0x18],0x0
12b39f84:	8b ca                	mov    ecx,edx
12b39f86:	c7 45 ec 00 00 00 00 	mov    DWORD PTR [ebp-0x14],0x0
12b39f8d:	0f 57 c0             	xorps  xmm0,xmm0
12b39f90:	83 c4 04             	add    esp,0x4
12b39f93:	0f 11 45 d8          	movups XMMWORD PTR [ebp-0x28],xmm0
12b39f97:	8d 71 01             	lea    esi,[ecx+0x1]
12b39f9a:	66 0f 1f 44 00 00    	nop    WORD PTR [eax+eax*1+0x0]
12b39fa0:	8a 01                	mov    al,BYTE PTR [ecx]
12b39fa2:	41                   	inc    ecx
12b39fa3:	84 c0                	test   al,al
12b39fa5:	75 f9                	jne    0x12b39fa0
12b39fa7:	2b ce                	sub    ecx,esi
12b39fa9:	51                   	push   ecx
12b39faa:	52                   	push   edx
12b39fab:	8d 4d d8             	lea    ecx,[ebp-0x28]
12b39fae:	e8 7d e9 e9 ff       	call   0x129d8930
12b39fb3:	8b 4d e8             	mov    ecx,DWORD PTR [ebp-0x18]
12b39fb6:	c7 45 fc 00 00 00 00 	mov    DWORD PTR [ebp-0x4],0x0
12b39fbd:	89 4d cc             	mov    DWORD PTR [ebp-0x34],ecx
12b39fc0:	85 c9                	test   ecx,ecx
12b39fc2:	0f 84 1e 01 00 00    	je     0x12b3a0e6
12b39fc8:	8b 7d ec             	mov    edi,DWORD PTR [ebp-0x14]
12b39fcb:	8d 45 d8             	lea    eax,[ebp-0x28]
12b39fce:	8b 75 d8             	mov    esi,DWORD PTR [ebp-0x28]
12b39fd1:	83 ff 0f             	cmp    edi,0xf
12b39fd4:	0f 47 c6             	cmova  eax,esi
12b39fd7:	80 7c 01 ff 0a       	cmp    BYTE PTR [ecx+eax*1-0x1],0xa
12b39fdc:	0f 84 ef 00 00 00    	je     0x12b3a0d1
12b39fe2:	3b cf                	cmp    ecx,edi
12b39fe4:	73 1d                	jae    0x12b3a003
12b39fe6:	8d 41 01             	lea    eax,[ecx+0x1]
12b39fe9:	83 ff 0f             	cmp    edi,0xf
12b39fec:	89 45 e8             	mov    DWORD PTR [ebp-0x18],eax
12b39fef:	8d 45 d8             	lea    eax,[ebp-0x28]
12b39ff2:	0f 47 c6             	cmova  eax,esi
12b39ff5:	66 c7 04 08 0a 00    	mov    WORD PTR [eax+ecx*1],0xa
12b39ffb:	8b 75 d8             	mov    esi,DWORD PTR [ebp-0x28]
12b39ffe:	e9 cb 00 00 00       	jmp    0x12b3a0ce
12b3a003:	ba ff ff ff 7f       	mov    edx,0x7fffffff
12b3a008:	8b c2                	mov    eax,edx
12b3a00a:	2b c1                	sub    eax,ecx
12b3a00c:	83 f8 01             	cmp    eax,0x1
12b3a00f:	0f 82 1c 01 00 00    	jb     0x12b3a131
12b3a015:	8d 41 01             	lea    eax,[ecx+0x1]
12b3a018:	8b c8                	mov    ecx,eax
12b3a01a:	89 45 d0             	mov    DWORD PTR [ebp-0x30],eax
12b3a01d:	83 c9 0f             	or     ecx,0xf
12b3a020:	3b ca                	cmp    ecx,edx
12b3a022:	76 04                	jbe    0x12b3a028
12b3a024:	8b ca                	mov    ecx,edx
12b3a026:	eb 18                	jmp    0x12b3a040
12b3a028:	8b c7                	mov    eax,edi
12b3a02a:	d1 e8                	shr    eax,1
12b3a02c:	2b d0                	sub    edx,eax
12b3a02e:	3b fa                	cmp    edi,edx
12b3a030:	76 07                	jbe    0x12b3a039
12b3a032:	b9 ff ff ff 7f       	mov    ecx,0x7fffffff
12b3a037:	eb 07                	jmp    0x12b3a040
12b3a039:	03 c7                	add    eax,edi
12b3a03b:	3b c8                	cmp    ecx,eax
12b3a03d:	0f 42 c8             	cmovb  ecx,eax
12b3a040:	8d 45 d4             	lea    eax,[ebp-0x2c]
12b3a043:	89 4d d4             	mov    DWORD PTR [ebp-0x2c],ecx
12b3a046:	50                   	push   eax
12b3a047:	8d 45 d8             	lea    eax,[ebp-0x28]
12b3a04a:	50                   	push   eax
12b3a04b:	e8 e0 9d ea ff       	call   0x129e3e30
12b3a050:	8b 4d d4             	mov    ecx,DWORD PTR [ebp-0x2c]
12b3a053:	8b f0                	mov    esi,eax
12b3a055:	8b 45 d0             	mov    eax,DWORD PTR [ebp-0x30]
12b3a058:	83 c4 08             	add    esp,0x8
12b3a05b:	89 45 e8             	mov    DWORD PTR [ebp-0x18],eax
12b3a05e:	8b 45 cc             	mov    eax,DWORD PTR [ebp-0x34]
12b3a061:	89 4d ec             	mov    DWORD PTR [ebp-0x14],ecx
12b3a064:	50                   	push   eax
12b3a065:	8d 0c 30             	lea    ecx,[eax+esi*1]
12b3a068:	89 4d d0             	mov    DWORD PTR [ebp-0x30],ecx
12b3a06b:	83 ff 0f             	cmp    edi,0xf
12b3a06e:	76 46                	jbe    0x12b3a0b6
12b3a070:	8b 4d d8             	mov    ecx,DWORD PTR [ebp-0x28]
12b3a073:	51                   	push   ecx
12b3a074:	56                   	push   esi
12b3a075:	89 4d d4             	mov    DWORD PTR [ebp-0x2c],ecx
12b3a078:	e8 33 49 26 00       	call   0x12d9e9b0
12b3a07d:	8b 45 d0             	mov    eax,DWORD PTR [ebp-0x30]
12b3a080:	47                   	inc    edi
12b3a081:	83 c4 0c             	add    esp,0xc
12b3a084:	66 c7 00 0a 00       	mov    WORD PTR [eax],0xa
12b3a089:	8b 45 d4             	mov    eax,DWORD PTR [ebp-0x2c]
12b3a08c:	81 ff 00 10 00 00    	cmp    edi,0x1000
12b3a092:	72 16                	jb     0x12b3a0aa
12b3a094:	8b 48 fc             	mov    ecx,DWORD PTR [eax-0x4]
12b3a097:	83 c7 23             	add    edi,0x23
12b3a09a:	2b c1                	sub    eax,ecx
12b3a09c:	83 c0 fc             	add    eax,0xfffffffc
12b3a09f:	83 f8 1f             	cmp    eax,0x1f
12b3a0a2:	0f 87 8e 00 00 00    	ja     0x12b3a136
12b3a0a8:	8b c1                	mov    eax,ecx
12b3a0aa:	57                   	push   edi
12b3a0ab:	50                   	push   eax
12b3a0ac:	e8 af 29 26 00       	call   0x12d9ca60
12b3a0b1:	83 c4 08             	add    esp,0x8
12b3a0b4:	eb 15                	jmp    0x12b3a0cb
12b3a0b6:	8d 45 d8             	lea    eax,[ebp-0x28]
12b3a0b9:	50                   	push   eax
12b3a0ba:	56                   	push   esi
12b3a0bb:	e8 f0 48 26 00       	call   0x12d9e9b0
12b3a0c0:	8b 45 d0             	mov    eax,DWORD PTR [ebp-0x30]
12b3a0c3:	83 c4 0c             	add    esp,0xc
12b3a0c6:	66 c7 00 0a 00       	mov    WORD PTR [eax],0xa
12b3a0cb:	89 75 d8             	mov    DWORD PTR [ebp-0x28],esi
12b3a0ce:	8b 7d ec             	mov    edi,DWORD PTR [ebp-0x14]
12b3a0d1:	83 ff 0f             	cmp    edi,0xf
12b3a0d4:	8d 45 d8             	lea    eax,[ebp-0x28]
12b3a0d7:	0f 47 c6             	cmova  eax,esi
12b3a0da:	50                   	push   eax
12b3a0db:	6a 00                	push   0x0
12b3a0dd:	ff 15 98 d8 45 12    	call   DWORD PTR ds:0x1245d898
12b3a0e3:	83 c4 08             	add    esp,0x8
12b3a0e6:	8b 4d ec             	mov    ecx,DWORD PTR [ebp-0x14]
12b3a0e9:	83 f9 0f             	cmp    ecx,0xf
12b3a0ec:	76 28                	jbe    0x12b3a116
12b3a0ee:	8b 55 d8             	mov    edx,DWORD PTR [ebp-0x28]
12b3a0f1:	41                   	inc    ecx
12b3a0f2:	8b c2                	mov    eax,edx
12b3a0f4:	81 f9 00 10 00 00    	cmp    ecx,0x1000
12b3a0fa:	72 10                	jb     0x12b3a10c
12b3a0fc:	8b 50 fc             	mov    edx,DWORD PTR [eax-0x4]
12b3a0ff:	83 c1 23             	add    ecx,0x23
12b3a102:	2b c2                	sub    eax,edx
12b3a104:	83 c0 fc             	add    eax,0xfffffffc
12b3a107:	83 f8 1f             	cmp    eax,0x1f
12b3a10a:	77 2a                	ja     0x12b3a136
12b3a10c:	51                   	push   ecx
12b3a10d:	52                   	push   edx
12b3a10e:	e8 4d 29 26 00       	call   0x12d9ca60
12b3a113:	83 c4 08             	add    esp,0x8
12b3a116:	8b 4d f4             	mov    ecx,DWORD PTR [ebp-0xc]
12b3a119:	64 89 0d 00 00 00 00 	mov    DWORD PTR fs:0x0,ecx
12b3a120:	59                   	pop    ecx
12b3a121:	5f                   	pop    edi
12b3a122:	5e                   	pop    esi
12b3a123:	8b 4d f0             	mov    ecx,DWORD PTR [ebp-0x10]
12b3a126:	33 cd                	xor    ecx,ebp
12b3a128:	e8 94 2b 26 00       	call   0x12d9ccc1
12b3a12d:	8b e5                	mov    esp,ebp
12b3a12f:	5d                   	pop    ebp
12b3a130:	c3                   	ret
12b3a131:	e8 aa fd e9 ff       	call   0x129d9ee0
12b3a136:	6a 00                	push   0x0
12b3a138:	6a 00                	push   0x0
12b3a13a:	6a 00                	push   0x0
12b3a13c:	6a 00                	push   0x0
12b3a13e:	6a 00                	push   0x0
12b3a140:	e8 b7 40 27 00       	call   0x12dae1fc
12b3a145:	cc                   	int3
12b3a146:	cc                   	int3
12b3a147:	cc                   	int3
12b3a148:	cc                   	int3
12b3a149:	cc                   	int3
12b3a14a:	cc                   	int3
12b3a14b:	cc                   	int3
12b3a14c:	cc                   	int3
12b3a14d:	cc                   	int3
12b3a14e:	cc                   	int3
12b3a14f:	cc                   	int3


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/bin/plutonium-bootstrapper-win32.exe:     file format pei-i386


Disassembly of section .main:

12b3a180 <.main+0x204180>:
12b3a180:	55                   	push   ebp
12b3a181:	8b ec                	mov    ebp,esp
12b3a183:	56                   	push   esi
12b3a184:	ff 75 0c             	push   DWORD PTR [ebp+0xc]
12b3a187:	b8 c0 77 52 00       	mov    eax,0x5277c0
12b3a18c:	ff 75 08             	push   DWORD PTR [ebp+0x8]
12b3a18f:	ff d0                	call   eax
12b3a191:	8b 0d 2c d1 70 12    	mov    ecx,DWORD PTR ds:0x1270d12c
12b3a197:	83 c4 08             	add    esp,0x8
12b3a19a:	8b 01                	mov    eax,DWORD PTR [ecx]
12b3a19c:	3b c1                	cmp    eax,ecx
12b3a19e:	74 24                	je     0x12b3a1c4
12b3a1a0:	8b 50 08             	mov    edx,DWORD PTR [eax+0x8]
12b3a1a3:	8b 70 0c             	mov    esi,DWORD PTR [eax+0xc]
12b3a1a6:	81 fa 00 80 00 00    	cmp    edx,0x8000
12b3a1ac:	7d 09                	jge    0x12b3a1b7
12b3a1ae:	89 34 95 a0 b9 70 12 	mov    DWORD PTR [edx*4+0x1270b9a0],esi
12b3a1b5:	eb 07                	jmp    0x12b3a1be
12b3a1b7:	89 34 95 00 c3 6e 12 	mov    DWORD PTR [edx*4+0x126ec300],esi
12b3a1be:	8b 00                	mov    eax,DWORD PTR [eax]
12b3a1c0:	3b c1                	cmp    eax,ecx
12b3a1c2:	75 dc                	jne    0x12b3a1a0
12b3a1c4:	8b 35 14 d1 70 12    	mov    esi,DWORD PTR ds:0x1270d114
12b3a1ca:	a1 10 d1 70 12       	mov    eax,ds:0x1270d110
12b3a1cf:	3b c6                	cmp    eax,esi
12b3a1d1:	74 25                	je     0x12b3a1f8
12b3a1d3:	8b 48 18             	mov    ecx,DWORD PTR [eax+0x18]
12b3a1d6:	8b 50 1c             	mov    edx,DWORD PTR [eax+0x1c]
12b3a1d9:	81 f9 00 80 00 00    	cmp    ecx,0x8000
12b3a1df:	7d 09                	jge    0x12b3a1ea
12b3a1e1:	89 14 8d a0 b9 70 12 	mov    DWORD PTR [ecx*4+0x1270b9a0],edx
12b3a1e8:	eb 07                	jmp    0x12b3a1f1
12b3a1ea:	89 14 8d 00 c3 6e 12 	mov    DWORD PTR [ecx*4+0x126ec300],edx
12b3a1f1:	83 c0 20             	add    eax,0x20
12b3a1f4:	3b c6                	cmp    eax,esi
12b3a1f6:	75 db                	jne    0x12b3a1d3
12b3a1f8:	8b 35 20 d1 70 12    	mov    esi,DWORD PTR ds:0x1270d120
12b3a1fe:	a1 1c d1 70 12       	mov    eax,ds:0x1270d11c
12b3a203:	3b c6                	cmp    eax,esi
12b3a205:	74 2e                	je     0x12b3a235
12b3a207:	66 0f 1f 84 00 00 00 	nop    WORD PTR [eax+eax*1+0x0]
12b3a20e:	00 00
12b3a210:	8b 48 18             	mov    ecx,DWORD PTR [eax+0x18]
12b3a213:	8b 50 1c             	mov    edx,DWORD PTR [eax+0x1c]
12b3a216:	81 f9 00 80 00 00    	cmp    ecx,0x8000
12b3a21c:	7d 09                	jge    0x12b3a227
12b3a21e:	89 14 8d a0 b9 70 12 	mov    DWORD PTR [ecx*4+0x1270b9a0],edx
12b3a225:	eb 07                	jmp    0x12b3a22e
12b3a227:	89 14 8d 00 c3 6e 12 	mov    DWORD PTR [ecx*4+0x126ec300],edx
12b3a22e:	83 c0 20             	add    eax,0x20
12b3a231:	3b c6                	cmp    eax,esi
12b3a233:	75 db                	jne    0x12b3a210
12b3a235:	5e                   	pop    esi
12b3a236:	5d                   	pop    ebp
12b3a237:	c3                   	ret
12b3a238:	cc                   	int3
12b3a239:	cc                   	int3
12b3a23a:	cc                   	int3
12b3a23b:	cc                   	int3
12b3a23c:	cc                   	int3
12b3a23d:	cc                   	int3
12b3a23e:	cc                   	int3
12b3a23f:	cc                   	int3


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/bin/plutonium-bootstrapper-win32.exe:     file format pei-i386


Disassembly of section .main:

12a102ce <.main+0xda2ce>:
12a102ce:	e8 5d 17 00 00       	call   0x12a11a30
12a102d3:	84 c0                	test   al,al
12a102d5:	ba 80 56 54 00       	mov    edx,0x545680
12a102da:	b9 90 7c 45 00       	mov    ecx,0x457c90
12a102df:	0f 45 ca             	cmovne ecx,edx
12a102e2:	89 0d 98 d8 45 12    	mov    DWORD PTR ds:0x1245d898,ecx
12a102e8:	e8 43 17 00 00       	call   0x12a11a30
12a102ed:	84 c0                	test   al,al
12a102ef:	ba d0 58 54 00       	mov    edx,0x5458d0
12a102f4:	b9 70 5e 48 00       	mov    ecx,0x485e70
12a102f9:	0f 45 ca             	cmovne ecx,edx
12a102fc:	89 0d 9c d8 45 12    	mov    DWORD PTR ds:0x1245d89c,ecx


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/bin/plutonium-bootstrapper-win32.exe:     file format pei-i386


Disassembly of section .main:

12a11a30 <.main+0xdba30>:
12a11a30:	55                   	push   ebp
12a11a31:	8b ec                	mov    ebp,esp
12a11a33:	83 ec 20             	sub    esp,0x20
12a11a36:	a1 c0 df 40 12       	mov    eax,ds:0x1240dfc0
12a11a3b:	33 c5                	xor    eax,ebp
12a11a3d:	89 45 fc             	mov    DWORD PTR [ebp-0x4],eax
12a11a40:	80 3d 0d d9 45 12 00 	cmp    BYTE PTR ds:0x1245d90d,0x0
12a11a47:	75 6e                	jne    0x12a11ab7
12a11a49:	a1 7c 69 73 12       	mov    eax,ds:0x1273697c
12a11a4e:	0f 57 c0             	xorps  xmm0,xmm0
12a11a51:	0f 11 45 e4          	movups XMMWORD PTR [ebp-0x1c],xmm0
12a11a55:	b9 a8 1e 80 00       	mov    ecx,0x801ea8
12a11a5a:	89 45 e4             	mov    DWORD PTR [ebp-0x1c],eax
12a11a5d:	66 a1 80 69 73 12    	mov    ax,ds:0x12736980
12a11a63:	c7 45 f4 06 00 00 00 	mov    DWORD PTR [ebp-0xc],0x6
12a11a6a:	c7 45 f8 0f 00 00 00 	mov    DWORD PTR [ebp-0x8],0xf
12a11a71:	66 89 45 e8          	mov    WORD PTR [ebp-0x18],ax
12a11a75:	8d 51 01             	lea    edx,[ecx+0x1]
12a11a78:	c6 45 ea 00          	mov    BYTE PTR [ebp-0x16],0x0
12a11a7c:	0f 1f 40 00          	nop    DWORD PTR [eax+0x0]
12a11a80:	8a 01                	mov    al,BYTE PTR [ecx]
12a11a82:	41                   	inc    ecx
12a11a83:	84 c0                	test   al,al
12a11a85:	75 f9                	jne    0x12a11a80
12a11a87:	2b ca                	sub    ecx,edx
12a11a89:	8d 45 e4             	lea    eax,[ebp-0x1c]
12a11a8c:	51                   	push   ecx
12a11a8d:	68 a8 1e 80 00       	push   0x801ea8
12a11a92:	6a 06                	push   0x6
12a11a94:	50                   	push   eax
12a11a95:	e8 36 b3 fc ff       	call   0x129dcdd0
12a11a9a:	83 c4 10             	add    esp,0x10
12a11a9d:	a2 0c d9 45 12       	mov    ds:0x1245d90c,al
12a11aa2:	c6 05 0d d9 45 12 01 	mov    BYTE PTR ds:0x1245d90d,0x1
12a11aa9:	8b 4d fc             	mov    ecx,DWORD PTR [ebp-0x4]
12a11aac:	33 cd                	xor    ecx,ebp
12a11aae:	e8 0e b2 38 00       	call   0x12d9ccc1
12a11ab3:	8b e5                	mov    esp,ebp
12a11ab5:	5d                   	pop    ebp
12a11ab6:	c3                   	ret
12a11ab7:	8b 4d fc             	mov    ecx,DWORD PTR [ebp-0x4]
12a11aba:	a0 0c d9 45 12       	mov    al,ds:0x1245d90c
12a11abf:	33 cd                	xor    ecx,ebp
12a11ac1:	e8 fb b1 38 00       	call   0x12d9ccc1
12a11ac6:	8b e5                	mov    esp,ebp
12a11ac8:	5d                   	pop    ebp
12a11ac9:	c3                   	ret


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/bin/plutonium-bootstrapper-win32.exe:     file format pei-i386

Contents of section .clr:
 1273697c 49573520 4d500000 49573500 77686974  IW5 MP..IW5.whit


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/bin/plutonium-bootstrapper-win32.exe:     file format pei-i386

Contents of section .cld:
 124086c0 c09b5800 90ec5b00 c0dc5b00 10aa5600  ..X...[...[...V.
 124086d0 d0a35600 10a05600 20aa5600 00ac5600  ..V...V. .V...V.
