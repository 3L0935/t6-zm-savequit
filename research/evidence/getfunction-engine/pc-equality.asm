
/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

005add50 <.text+0x1acd50>:
  5add50:	53                   	push   ebx
  5add51:	8b 5c 24 08          	mov    ebx,DWORD PTR [esp+0x8]
  5add55:	55                   	push   ebp
  5add56:	56                   	push   esi
  5add57:	8b 74 24 18          	mov    esi,DWORD PTR [esp+0x18]
  5add5b:	8b 0e                	mov    ecx,DWORD PTR [esi]
  5add5d:	57                   	push   edi
  5add5e:	8b 7c 24 18          	mov    edi,DWORD PTR [esp+0x18]
  5add62:	8b 07                	mov    eax,DWORD PTR [edi]
  5add64:	3b c1                	cmp    eax,ecx
  5add66:	74 09                	je     0x5add71
  5add68:	53                   	push   ebx
  5add69:	e8 a2 4a 34 00       	call   0x8f2810
  5add6e:	83 c4 04             	add    esp,0x4
  5add71:	8b 07                	mov    eax,DWORD PTR [edi]
  5add73:	83 f8 0c             	cmp    eax,0xc
  5add76:	0f 87 e9 01 00 00    	ja     0x5adf65
  5add7c:	ff 24 85 78 df 5a 00 	jmp    DWORD PTR [eax*4+0x5adf78]
  5add83:	c7 07 07 00 00 00    	mov    DWORD PTR [edi],0x7
  5add89:	c7 47 04 01 00 00 00 	mov    DWORD PTR [edi+0x4],0x1
  5add90:	5f                   	pop    edi
  5add91:	5e                   	pop    esi
  5add92:	5d                   	pop    ebp
  5add93:	5b                   	pop    ebx
  5add94:	c3                   	ret
  5add95:	f3 0f 10 47 04       	movss  xmm0,DWORD PTR [edi+0x4]
  5add9a:	f3 0f 10 0d 80 e0 c3 	movss  xmm1,DWORD PTR ds:0xc3e080
  5adda1:	00 
  5adda2:	c7 07 07 00 00 00    	mov    DWORD PTR [edi],0x7
  5adda8:	f3 0f 5c 46 04       	subss  xmm0,DWORD PTR [esi+0x4]
  5addad:	0f 54 05 d0 17 c5 00 	andps  xmm0,XMMWORD PTR ds:0xc517d0
  5addb4:	0f 2f c8             	comiss xmm1,xmm0
  5addb7:	76 0d                	jbe    0x5addc6
  5addb9:	b8 01 00 00 00       	mov    eax,0x1
  5addbe:	89 47 04             	mov    DWORD PTR [edi+0x4],eax
  5addc1:	5f                   	pop    edi
  5addc2:	5e                   	pop    esi
  5addc3:	5d                   	pop    ebp
  5addc4:	5b                   	pop    ebx
  5addc5:	c3                   	ret
  5addc6:	33 c0                	xor    eax,eax
  5addc8:	89 47 04             	mov    DWORD PTR [edi+0x4],eax
  5addcb:	5f                   	pop    edi
  5addcc:	5e                   	pop    esi
  5addcd:	5d                   	pop    ebp
  5addce:	5b                   	pop    ebx
  5addcf:	c3                   	ret
  5addd0:	8b 4f 04             	mov    ecx,DWORD PTR [edi+0x4]
  5addd3:	c7 07 07 00 00 00    	mov    DWORD PTR [edi],0x7
  5addd9:	a1 a4 2d bf 02       	mov    eax,ds:0x2bf2da4
  5addde:	33 db                	xor    ebx,ebx
  5adde0:	3b 4e 04             	cmp    ecx,DWORD PTR [esi+0x4]
  5adde3:	8d 14 49             	lea    edx,[ecx+ecx*2]
  5adde6:	8d 14 d0             	lea    edx,[eax+edx*8]
  5adde9:	0f 94 c3             	sete   bl
  5addec:	8b ea                	mov    ebp,edx
  5addee:	83 c8 ff             	or     eax,0xffffffff
  5addf1:	f0 0f c1 45 00       	lock xadd DWORD PTR [ebp+0x0],eax
  5addf6:	48                   	dec    eax
  5addf7:	c1 e0 10             	shl    eax,0x10
  5addfa:	85 c0                	test   eax,eax
  5addfc:	75 0a                	jne    0x5ade08
  5addfe:	52                   	push   edx
  5addff:	51                   	push   ecx
  5ade00:	e8 ab 3f f4 ff       	call   0x4f1db0
  5ade05:	83 c4 08             	add    esp,0x8
  5ade08:	8b 76 04             	mov    esi,DWORD PTR [esi+0x4]
  5ade0b:	8b 15 a4 2d bf 02    	mov    edx,DWORD PTR ds:0x2bf2da4
  5ade11:	8d 0c 76             	lea    ecx,[esi+esi*2]
  5ade14:	8d 0c ca             	lea    ecx,[edx+ecx*8]
  5ade17:	8b d1                	mov    edx,ecx
  5ade19:	83 c8 ff             	or     eax,0xffffffff
  5ade1c:	f0 0f c1 02          	lock xadd DWORD PTR [edx],eax
  5ade20:	48                   	dec    eax
  5ade21:	c1 e0 10             	shl    eax,0x10
  5ade24:	85 c0                	test   eax,eax
  5ade26:	75 0a                	jne    0x5ade32
  5ade28:	51                   	push   ecx
  5ade29:	56                   	push   esi
  5ade2a:	e8 81 3f f4 ff       	call   0x4f1db0
  5ade2f:	83 c4 08             	add    esp,0x8
  5ade32:	89 5f 04             	mov    DWORD PTR [edi+0x4],ebx
  5ade35:	5f                   	pop    edi
  5ade36:	5e                   	pop    esi
  5ade37:	5d                   	pop    ebp
  5ade38:	5b                   	pop    ebx
  5ade39:	c3                   	ret
  5ade3a:	8b 4f 04             	mov    ecx,DWORD PTR [edi+0x4]
  5ade3d:	c7 07 07 00 00 00    	mov    DWORD PTR [edi],0x7
  5ade43:	8b 56 04             	mov    edx,DWORD PTR [esi+0x4]
  5ade46:	f3 0f 10 01          	movss  xmm0,DWORD PTR [ecx]
  5ade4a:	0f 2e 02             	ucomiss xmm0,DWORD PTR [edx]
  5ade4d:	9f                   	lahf
  5ade4e:	f6 c4 44             	test   ah,0x44
  5ade51:	7a 25                	jp     0x5ade78
  5ade53:	f3 0f 10 41 04       	movss  xmm0,DWORD PTR [ecx+0x4]
  5ade58:	0f 2e 42 04          	ucomiss xmm0,DWORD PTR [edx+0x4]
  5ade5c:	9f                   	lahf
  5ade5d:	f6 c4 44             	test   ah,0x44
  5ade60:	7a 16                	jp     0x5ade78
  5ade62:	f3 0f 10 41 08       	movss  xmm0,DWORD PTR [ecx+0x8]
  5ade67:	0f 2e 42 08          	ucomiss xmm0,DWORD PTR [edx+0x8]
  5ade6b:	9f                   	lahf
  5ade6c:	f6 c4 44             	test   ah,0x44
  5ade6f:	7a 07                	jp     0x5ade78
  5ade71:	bb 01 00 00 00       	mov    ebx,0x1
  5ade76:	eb 02                	jmp    0x5ade7a
  5ade78:	33 db                	xor    ebx,ebx
  5ade7a:	80 79 ff 00          	cmp    BYTE PTR [ecx-0x1],0x0
  5ade7e:	75 1c                	jne    0x5ade9c
  5ade80:	8d 41 fc             	lea    eax,[ecx-0x4]
  5ade83:	0f b7 08             	movzx  ecx,WORD PTR [eax]
  5ade86:	66 85 c9             	test   cx,cx
  5ade89:	74 06                	je     0x5ade91
  5ade8b:	49                   	dec    ecx
  5ade8c:	66 89 08             	mov    WORD PTR [eax],cx
  5ade8f:	eb 0b                	jmp    0x5ade9c
  5ade91:	6a 10                	push   0x10
  5ade93:	50                   	push   eax
  5ade94:	e8 37 30 fc ff       	call   0x570ed0
  5ade99:	83 c4 08             	add    esp,0x8
  5ade9c:	8b 76 04             	mov    esi,DWORD PTR [esi+0x4]
  5ade9f:	80 7e ff 00          	cmp    BYTE PTR [esi-0x1],0x0
  5adea3:	75 8d                	jne    0x5ade32
  5adea5:	0f b7 4e fc          	movzx  ecx,WORD PTR [esi-0x4]
  5adea9:	8d 46 fc             	lea    eax,[esi-0x4]
  5adeac:	66 85 c9             	test   cx,cx
  5adeaf:	74 0c                	je     0x5adebd
  5adeb1:	49                   	dec    ecx
  5adeb2:	66 89 08             	mov    WORD PTR [eax],cx
  5adeb5:	89 5f 04             	mov    DWORD PTR [edi+0x4],ebx
  5adeb8:	5f                   	pop    edi
  5adeb9:	5e                   	pop    esi
  5adeba:	5d                   	pop    ebp
  5adebb:	5b                   	pop    ebx
  5adebc:	c3                   	ret
  5adebd:	6a 10                	push   0x10
  5adebf:	50                   	push   eax
  5adec0:	e8 0b 30 fc ff       	call   0x570ed0
  5adec5:	83 c4 08             	add    esp,0x8
  5adec8:	89 5f 04             	mov    DWORD PTR [edi+0x4],ebx
  5adecb:	5f                   	pop    edi
  5adecc:	5e                   	pop    esi
  5adecd:	5d                   	pop    ebp
  5adece:	5b                   	pop    ebx
  5adecf:	c3                   	ret
  5aded0:	8b 47 04             	mov    eax,DWORD PTR [edi+0x4]
  5aded3:	8b cb                	mov    ecx,ebx
  5aded5:	c1 e1 09             	shl    ecx,0x9
  5aded8:	8b a9 00 a4 de 02    	mov    ebp,DWORD PTR [ecx+0x2dea400]
  5adede:	8b 54 c5 04          	mov    edx,DWORD PTR [ebp+eax*8+0x4]
  5adee2:	83 e2 7f             	and    edx,0x7f
  5adee5:	80 fa 15             	cmp    dl,0x15
  5adee8:	74 0f                	je     0x5adef9
  5adeea:	8b 4e 04             	mov    ecx,DWORD PTR [esi+0x4]
  5adeed:	8b 54 cd 04          	mov    edx,DWORD PTR [ebp+ecx*8+0x4]
  5adef1:	83 e2 7f             	and    edx,0x7f
  5adef4:	80 fa 15             	cmp    dl,0x15
  5adef7:	75 0e                	jne    0x5adf07
  5adef9:	8b cb                	mov    ecx,ebx
  5adefb:	6b c9 54             	imul   ecx,ecx,0x54
  5adefe:	80 b9 06 a8 de 02 00 	cmp    BYTE PTR [ecx+0x2dea806],0x0
  5adf05:	74 5e                	je     0x5adf65
  5adf07:	33 d2                	xor    edx,edx
  5adf09:	c7 07 07 00 00 00    	mov    DWORD PTR [edi],0x7
  5adf0f:	3b 46 04             	cmp    eax,DWORD PTR [esi+0x4]
  5adf12:	50                   	push   eax
  5adf13:	0f 94 c2             	sete   dl
  5adf16:	53                   	push   ebx
  5adf17:	8b ea                	mov    ebp,edx
  5adf19:	e8 a2 2e fa ff       	call   0x550dc0
  5adf1e:	8b 46 04             	mov    eax,DWORD PTR [esi+0x4]
  5adf21:	50                   	push   eax
  5adf22:	53                   	push   ebx
  5adf23:	e8 98 2e fa ff       	call   0x550dc0
  5adf28:	83 c4 10             	add    esp,0x10
  5adf2b:	89 6f 04             	mov    DWORD PTR [edi+0x4],ebp
  5adf2e:	5f                   	pop    edi
  5adf2f:	5e                   	pop    esi
  5adf30:	5d                   	pop    ebp
  5adf31:	5b                   	pop    ebx
  5adf32:	c3                   	ret
  5adf33:	8b 4f 04             	mov    ecx,DWORD PTR [edi+0x4]
  5adf36:	33 d2                	xor    edx,edx
  5adf38:	c7 07 07 00 00 00    	mov    DWORD PTR [edi],0x7
  5adf3e:	3b 4e 04             	cmp    ecx,DWORD PTR [esi+0x4]
  5adf41:	0f 94 c2             	sete   dl
  5adf44:	89 57 04             	mov    DWORD PTR [edi+0x4],edx
  5adf47:	5f                   	pop    edi
  5adf48:	5e                   	pop    esi
  5adf49:	5d                   	pop    ebp
  5adf4a:	5b                   	pop    ebx
  5adf4b:	c3                   	ret
  5adf4c:	c7 07 07 00 00 00    	mov    DWORD PTR [edi],0x7
  5adf52:	8b 47 04             	mov    eax,DWORD PTR [edi+0x4]
  5adf55:	33 c9                	xor    ecx,ecx
  5adf57:	3b 46 04             	cmp    eax,DWORD PTR [esi+0x4]
  5adf5a:	0f 94 c1             	sete   cl
  5adf5d:	89 4f 04             	mov    DWORD PTR [edi+0x4],ecx
  5adf60:	5f                   	pop    edi
  5adf61:	5e                   	pop    esi
  5adf62:	5d                   	pop    ebp
  5adf63:	5b                   	pop    ebx
  5adf64:	c3                   	ret
  5adf65:	56                   	push   esi
  5adf66:	57                   	push   edi
  5adf67:	53                   	push   ebx
  5adf68:	e8 93 37 01 00       	call   0x5c1700
  5adf6d:	83 c4 0c             	add    esp,0xc
  5adf70:	5f                   	pop    edi
  5adf71:	5e                   	pop    esi
  5adf72:	5d                   	pop    ebp
  5adf73:	5b                   	pop    ebx
  5adf74:	c3                   	ret
  5adf75:	8d 49 00             	lea    ecx,[ecx+0x0]
  5adf78:	83 dd 5a             	sbb    ebp,0x5a
  5adf7b:	00 d0                	add    al,dl
  5adf7d:	de 5a 00             	ficomp WORD PTR [edx+0x0]
  5adf80:	d0 dd                	rcr    ch,1
  5adf82:	5a                   	pop    edx
  5adf83:	00 d0                	add    al,dl
  5adf85:	dd 5a 00             	fstp   QWORD PTR [edx+0x0]
  5adf88:	3a de                	cmp    bl,dh
  5adf8a:	5a                   	pop    edx
  5adf8b:	00 65 df             	add    BYTE PTR [ebp-0x21],ah
  5adf8e:	5a                   	pop    edx
  5adf8f:	00 95 dd 5a 00 52    	add    BYTE PTR [ebp+0x52005add],dl
  5adf95:	df 5a 00             	fistp  WORD PTR [edx+0x0]
  5adf98:	65 df 5a 00          	fistp  WORD PTR gs:[edx+0x0]
  5adf9c:	65 df 5a 00          	fistp  WORD PTR gs:[edx+0x0]
  5adfa0:	4c                   	dec    esp
  5adfa1:	df 5a 00             	fistp  WORD PTR [edx+0x0]
  5adfa4:	65 df 5a 00          	fistp  WORD PTR gs:[edx+0x0]
  5adfa8:	33 df                	xor    ebx,edi
  5adfaa:	5a                   	pop    edx
	...


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

005c1700 <.text+0x1c0700>:
  5c1700:	53                   	push   ebx
  5c1701:	8b 5c 24 08          	mov    ebx,DWORD PTR [esp+0x8]
  5c1705:	8b c3                	mov    eax,ebx
  5c1707:	6b c0 54             	imul   eax,eax,0x54
  5c170a:	83 b8 08 a8 de 02 00 	cmp    DWORD PTR [eax+0x2dea808],0x0
  5c1711:	55                   	push   ebp
  5c1712:	56                   	push   esi
  5c1713:	8b 74 24 18          	mov    esi,DWORD PTR [esp+0x18]
  5c1717:	57                   	push   edi
  5c1718:	8b 7c 24 18          	mov    edi,DWORD PTR [esp+0x18]
  5c171c:	75 58                	jne    0x5c1776
  5c171e:	8b 0e                	mov    ecx,DWORD PTR [esi]
  5c1720:	8b 2f                	mov    ebp,DWORD PTR [edi]
  5c1722:	57                   	push   edi
  5c1723:	53                   	push   ebx
  5c1724:	89 4c 24 1c          	mov    DWORD PTR [esp+0x1c],ecx
  5c1728:	e8 e3 07 04 00       	call   0x601f10
  5c172d:	56                   	push   esi
  5c172e:	53                   	push   ebx
  5c172f:	e8 dc 07 04 00       	call   0x601f10
  5c1734:	8b 54 24 24          	mov    edx,DWORD PTR [esp+0x24]
  5c1738:	8b 04 95 38 4d d6 00 	mov    eax,DWORD PTR [edx*4+0xd64d38]
  5c173f:	8b 0c ad 38 4d d6 00 	mov    ecx,DWORD PTR [ebp*4+0xd64d38]
  5c1746:	8b 56 04             	mov    edx,DWORD PTR [esi+0x4]
  5c1749:	83 c4 10             	add    esp,0x10
  5c174c:	50                   	push   eax
  5c174d:	51                   	push   ecx
  5c174e:	52                   	push   edx
  5c174f:	e8 dc 0a f7 ff       	call   0x532230
  5c1754:	83 c4 04             	add    esp,0x4
  5c1757:	50                   	push   eax
  5c1758:	8b 47 04             	mov    eax,DWORD PTR [edi+0x4]
  5c175b:	50                   	push   eax
  5c175c:	e8 cf 0a f7 ff       	call   0x532230
  5c1761:	83 c4 04             	add    esp,0x4
  5c1764:	50                   	push   eax
  5c1765:	68 00 08 c2 00       	push   0xc20800
  5c176a:	e8 b1 89 e8 ff       	call   0x44a120
  5c176f:	83 c4 14             	add    esp,0x14
  5c1772:	8b e8                	mov    ebp,eax
  5c1774:	eb 02                	jmp    0x5c1778
  5c1776:	33 ed                	xor    ebp,ebp
  5c1778:	8b 4f 04             	mov    ecx,DWORD PTR [edi+0x4]
  5c177b:	8b 07                	mov    eax,DWORD PTR [edi]
  5c177d:	51                   	push   ecx
  5c177e:	50                   	push   eax
  5c177f:	53                   	push   ebx
  5c1780:	e8 4b d0 e6 ff       	call   0x42e7d0
  5c1785:	c7 07 00 00 00 00    	mov    DWORD PTR [edi],0x0
  5c178b:	8b 4e 04             	mov    ecx,DWORD PTR [esi+0x4]
  5c178e:	8b 06                	mov    eax,DWORD PTR [esi]
  5c1790:	51                   	push   ecx
  5c1791:	50                   	push   eax
  5c1792:	53                   	push   ebx
  5c1793:	e8 38 d0 e6 ff       	call   0x42e7d0
  5c1798:	6a 00                	push   0x0
  5c179a:	55                   	push   ebp
  5c179b:	53                   	push   ebx
  5c179c:	c7 06 00 00 00 00    	mov    DWORD PTR [esi],0x0
  5c17a2:	e8 19 6a 02 00       	call   0x5e81c0
  5c17a7:	83 c4 24             	add    esp,0x24
  5c17aa:	5f                   	pop    edi
  5c17ab:	5e                   	pop    esi
  5c17ac:	5d                   	pop    ebp
  5c17ad:	5b                   	pop    ebx
  5c17ae:	c3                   	ret
  5c17af:	cc                   	int3


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

008f2810 <.text+0x4f1810>:
  8f2810:	83 f8 06             	cmp    eax,0x6
  8f2813:	75 19                	jne    0x8f282e
  8f2815:	83 f9 07             	cmp    ecx,0x7
  8f2818:	0f 85 b7 00 00 00    	jne    0x8f28d5
  8f281e:	66 0f 6e 46 04       	movd   xmm0,DWORD PTR [esi+0x4]
  8f2823:	0f 5b c0             	cvtdq2ps xmm0,xmm0
  8f2826:	89 06                	mov    DWORD PTR [esi],eax
  8f2828:	f3 0f 11 46 04       	movss  DWORD PTR [esi+0x4],xmm0
  8f282d:	c3                   	ret
  8f282e:	83 f8 07             	cmp    eax,0x7
  8f2831:	75 19                	jne    0x8f284c
  8f2833:	83 f9 06             	cmp    ecx,0x6
  8f2836:	0f 85 99 00 00 00    	jne    0x8f28d5
  8f283c:	66 0f 6e 47 04       	movd   xmm0,DWORD PTR [edi+0x4]
  8f2841:	0f 5b c0             	cvtdq2ps xmm0,xmm0
  8f2844:	89 0f                	mov    DWORD PTR [edi],ecx
  8f2846:	f3 0f 11 47 04       	movss  DWORD PTR [edi+0x4],xmm0
  8f284b:	c3                   	ret
  8f284c:	83 f8 04             	cmp    eax,0x4
  8f284f:	0f 85 80 00 00 00    	jne    0x8f28d5
  8f2855:	83 f9 06             	cmp    ecx,0x6
  8f2858:	75 31                	jne    0x8f288b
  8f285a:	6a 02                	push   0x2
  8f285c:	6a 10                	push   0x10
  8f285e:	e8 ad 65 d7 ff       	call   0x668e10
  8f2863:	c7 00 00 00 00 00    	mov    DWORD PTR [eax],0x0
  8f2869:	d9 46 04             	fld    DWORD PTR [esi+0x4]
  8f286c:	83 c4 08             	add    esp,0x8
  8f286f:	d9 58 04             	fstp   DWORD PTR [eax+0x4]
  8f2872:	d9 46 04             	fld    DWORD PTR [esi+0x4]
  8f2875:	83 c0 04             	add    eax,0x4
  8f2878:	d9 58 04             	fstp   DWORD PTR [eax+0x4]
  8f287b:	d9 46 04             	fld    DWORD PTR [esi+0x4]
  8f287e:	d9 58 08             	fstp   DWORD PTR [eax+0x8]
  8f2881:	89 46 04             	mov    DWORD PTR [esi+0x4],eax
  8f2884:	c7 06 04 00 00 00    	mov    DWORD PTR [esi],0x4
  8f288a:	c3                   	ret
  8f288b:	83 f9 07             	cmp    ecx,0x7
  8f288e:	75 45                	jne    0x8f28d5
  8f2890:	6a 02                	push   0x2
  8f2892:	6a 10                	push   0x10
  8f2894:	e8 77 65 d7 ff       	call   0x668e10
  8f2899:	c7 00 00 00 00 00    	mov    DWORD PTR [eax],0x0
  8f289f:	66 0f 6e 46 04       	movd   xmm0,DWORD PTR [esi+0x4]
  8f28a4:	83 c4 08             	add    esp,0x8
  8f28a7:	83 c0 04             	add    eax,0x4
  8f28aa:	0f 5b c0             	cvtdq2ps xmm0,xmm0
  8f28ad:	f3 0f 11 00          	movss  DWORD PTR [eax],xmm0
  8f28b1:	66 0f 6e 46 04       	movd   xmm0,DWORD PTR [esi+0x4]
  8f28b6:	0f 5b c0             	cvtdq2ps xmm0,xmm0
  8f28b9:	f3 0f 11 40 04       	movss  DWORD PTR [eax+0x4],xmm0
  8f28be:	66 0f 6e 46 04       	movd   xmm0,DWORD PTR [esi+0x4]
  8f28c3:	0f 5b c0             	cvtdq2ps xmm0,xmm0
  8f28c6:	f3 0f 11 40 08       	movss  DWORD PTR [eax+0x8],xmm0
  8f28cb:	89 46 04             	mov    DWORD PTR [esi+0x4],eax
  8f28ce:	c7 06 04 00 00 00    	mov    DWORD PTR [esi],0x4
  8f28d4:	c3                   	ret
  8f28d5:	83 f9 04             	cmp    ecx,0x4
  8f28d8:	75 70                	jne    0x8f294a
  8f28da:	83 f8 06             	cmp    eax,0x6
  8f28dd:	75 31                	jne    0x8f2910
  8f28df:	6a 02                	push   0x2
  8f28e1:	6a 10                	push   0x10
  8f28e3:	e8 28 65 d7 ff       	call   0x668e10
  8f28e8:	c7 00 00 00 00 00    	mov    DWORD PTR [eax],0x0
  8f28ee:	d9 47 04             	fld    DWORD PTR [edi+0x4]
  8f28f1:	83 c4 08             	add    esp,0x8
  8f28f4:	d9 58 04             	fstp   DWORD PTR [eax+0x4]
  8f28f7:	d9 47 04             	fld    DWORD PTR [edi+0x4]
  8f28fa:	83 c0 04             	add    eax,0x4
  8f28fd:	d9 58 04             	fstp   DWORD PTR [eax+0x4]
  8f2900:	d9 47 04             	fld    DWORD PTR [edi+0x4]
  8f2903:	d9 58 08             	fstp   DWORD PTR [eax+0x8]
  8f2906:	89 47 04             	mov    DWORD PTR [edi+0x4],eax
  8f2909:	c7 07 04 00 00 00    	mov    DWORD PTR [edi],0x4
  8f290f:	c3                   	ret
  8f2910:	83 f8 07             	cmp    eax,0x7
  8f2913:	75 35                	jne    0x8f294a
  8f2915:	e8 a6 f6 ff ff       	call   0x8f1fc0
  8f291a:	66 0f 6e 47 04       	movd   xmm0,DWORD PTR [edi+0x4]
  8f291f:	0f 5b c0             	cvtdq2ps xmm0,xmm0
  8f2922:	f3 0f 11 00          	movss  DWORD PTR [eax],xmm0
  8f2926:	66 0f 6e 47 04       	movd   xmm0,DWORD PTR [edi+0x4]
  8f292b:	0f 5b c0             	cvtdq2ps xmm0,xmm0
  8f292e:	f3 0f 11 40 04       	movss  DWORD PTR [eax+0x4],xmm0
  8f2933:	66 0f 6e 47 04       	movd   xmm0,DWORD PTR [edi+0x4]
  8f2938:	0f 5b c0             	cvtdq2ps xmm0,xmm0
  8f293b:	f3 0f 11 40 08       	movss  DWORD PTR [eax+0x8],xmm0
  8f2940:	89 47 04             	mov    DWORD PTR [edi+0x4],eax
  8f2943:	c7 07 04 00 00 00    	mov    DWORD PTR [edi],0x4
  8f2949:	c3                   	ret
  8f294a:	8b 44 24 04          	mov    eax,DWORD PTR [esp+0x4]
  8f294e:	56                   	push   esi
  8f294f:	57                   	push   edi
  8f2950:	50                   	push   eax
  8f2951:	e8 aa ed cc ff       	call   0x5c1700
  8f2956:	83 c4 0c             	add    esp,0xc
  8f2959:	c3                   	ret
  8f295a:	cc                   	int3
  8f295b:	cc                   	int3
  8f295c:	cc                   	int3
  8f295d:	cc                   	int3
  8f295e:	cc                   	int3
  8f295f:	cc                   	int3
