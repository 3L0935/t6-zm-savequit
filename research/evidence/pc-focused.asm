
/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

00a30d90 <.text+0x62fd90>:
  a30d90:	c3                   	ret
  a30d91:	cc                   	int3
  a30d92:	cc                   	int3
  a30d93:	cc                   	int3
  a30d94:	cc                   	int3
  a30d95:	cc                   	int3
  a30d96:	cc                   	int3
  a30d97:	cc                   	int3
  a30d98:	cc                   	int3
  a30d99:	cc                   	int3
  a30d9a:	cc                   	int3
  a30d9b:	cc                   	int3
  a30d9c:	cc                   	int3
  a30d9d:	cc                   	int3
  a30d9e:	cc                   	int3
  a30d9f:	cc                   	int3


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

0081fb70 <.text+0x41eb70>:
  81fb70:	53                   	push   %ebx
  81fb71:	56                   	push   %esi
  81fb72:	57                   	push   %edi
  81fb73:	6a 00                	push   $0x0
  81fb75:	6a 00                	push   $0x0
  81fb77:	e8 e4 a4 c7 ff       	call   0x49a060
  81fb7c:	8b f0                	mov    %eax,%esi
  81fb7e:	b8 67 66 66 66       	mov    $0x66666667,%eax
  81fb83:	f7 ee                	imul   %esi
  81fb85:	c1 fa 02             	sar    $0x2,%edx
  81fb88:	8b c2                	mov    %edx,%eax
  81fb8a:	c1 e8 1f             	shr    $0x1f,%eax
  81fb8d:	03 c2                	add    %edx,%eax
  81fb8f:	8d 3c 80             	lea    (%eax,%eax,4),%edi
  81fb92:	03 ff                	add    %edi,%edi
  81fb94:	83 c4 08             	add    $0x8,%esp
  81fb97:	3b fe                	cmp    %esi,%edi
  81fb99:	7d 03                	jge    0x81fb9e
  81fb9b:	83 c7 0a             	add    $0xa,%edi
  81fb9e:	8b 5c 24 10          	mov    0x10(%esp),%ebx
  81fba2:	8b cb                	mov    %ebx,%ecx
  81fba4:	2b 0d 80 87 33 02    	sub    0x2338780,%ecx
  81fbaa:	b8 23 7a 3f ba       	mov    $0xba3f7a23,%eax
  81fbaf:	f7 e9                	imul   %ecx
  81fbb1:	03 d1                	add    %ecx,%edx
  81fbb3:	c1 fa 0e             	sar    $0xe,%edx
  81fbb6:	8b ca                	mov    %edx,%ecx
  81fbb8:	c1 e9 1f             	shr    $0x1f,%ecx
  81fbbb:	03 ca                	add    %edx,%ecx
  81fbbd:	b8 67 66 66 66       	mov    $0x66666667,%eax
  81fbc2:	69 c9 1c 03 00 00    	imul   $0x31c,%ecx,%ecx
  81fbc8:	f7 ef                	imul   %edi
  81fbca:	c1 fa 02             	sar    $0x2,%edx
  81fbcd:	81 c1 c0 13 1c 02    	add    $0x21c13c0,%ecx
  81fbd3:	8b 09                	mov    (%ecx),%ecx
  81fbd5:	8b fa                	mov    %edx,%edi
  81fbd7:	c1 ef 1f             	shr    $0x1f,%edi
  81fbda:	51                   	push   %ecx
  81fbdb:	03 fa                	add    %edx,%edi
  81fbdd:	e8 1e a5 dc ff       	call   0x5ea100
  81fbe2:	83 c4 04             	add    $0x4,%esp
  81fbe5:	89 b8 d8 00 00 00    	mov    %edi,0xd8(%eax)
  81fbeb:	85 f6                	test   %esi,%esi
  81fbed:	78 1b                	js     0x81fc0a
  81fbef:	81 fe 40 42 0f 00    	cmp    $0xf4240,%esi
  81fbf5:	7e 20                	jle    0x81fc17
  81fbf7:	be 40 42 0f 00       	mov    $0xf4240,%esi
  81fbfc:	5f                   	pop    %edi
  81fbfd:	89 b3 c8 55 00 00    	mov    %esi,0x55c8(%ebx)
  81fc03:	5e                   	pop    %esi
  81fc04:	5b                   	pop    %ebx
  81fc05:	e9 36 1f de ff       	jmp    0x601b40
  81fc0a:	81 fe c0 bd f0 ff    	cmp    $0xfff0bdc0,%esi
  81fc10:	7d 05                	jge    0x81fc17
  81fc12:	be c0 bd f0 ff       	mov    $0xfff0bdc0,%esi
  81fc17:	5f                   	pop    %edi
  81fc18:	89 b3 c8 55 00 00    	mov    %esi,0x55c8(%ebx)
  81fc1e:	5e                   	pop    %esi
  81fc1f:	5b                   	pop    %ebx
  81fc20:	e9 1b 1f de ff       	jmp    0x601b40
  81fc25:	cc                   	int3
  81fc26:	cc                   	int3
  81fc27:	cc                   	int3
  81fc28:	cc                   	int3
  81fc29:	cc                   	int3
  81fc2a:	cc                   	int3
  81fc2b:	cc                   	int3
  81fc2c:	cc                   	int3
  81fc2d:	cc                   	int3
  81fc2e:	cc                   	int3
  81fc2f:	cc                   	int3


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

0081fc30 <.text+0x41ec30>:
  81fc30:	56                   	push   %esi
  81fc31:	57                   	push   %edi
  81fc32:	6a 00                	push   $0x0
  81fc34:	6a 00                	push   $0x0
  81fc36:	e8 25 a4 c7 ff       	call   0x49a060
  81fc3b:	8b 7c 24 14          	mov    0x14(%esp),%edi
  81fc3f:	8b f0                	mov    %eax,%esi
  81fc41:	83 c4 08             	add    $0x8,%esp
  81fc44:	89 b7 20 56 00 00    	mov    %esi,0x5620(%edi)
  81fc4a:	e8 41 30 c4 ff       	call   0x462c90
  81fc4f:	33 c9                	xor    %ecx,%ecx
  81fc51:	83 c0 5c             	add    $0x5c,%eax
  81fc54:	83 38 03             	cmpl   $0x3,(%eax)
  81fc57:	74 12                	je     0x81fc6b
  81fc59:	41                   	inc    %ecx
  81fc5a:	83 c0 04             	add    $0x4,%eax
  81fc5d:	83 f9 05             	cmp    $0x5,%ecx
  81fc60:	7c f2                	jl     0x81fc54
  81fc62:	89 b7 cc 55 00 00    	mov    %esi,0x55cc(%edi)
  81fc68:	5f                   	pop    %edi
  81fc69:	5e                   	pop    %esi
  81fc6a:	c3                   	ret
  81fc6b:	85 c9                	test   %ecx,%ecx
  81fc6d:	78 07                	js     0x81fc76
  81fc6f:	89 b4 8f dc 55 00 00 	mov    %esi,0x55dc(%edi,%ecx,4)
  81fc76:	75 05                	jne    0x81fc7d
  81fc78:	e8 c3 1e de ff       	call   0x601b40
  81fc7d:	89 b7 cc 55 00 00    	mov    %esi,0x55cc(%edi)
  81fc83:	5f                   	pop    %edi
  81fc84:	5e                   	pop    %esi
  81fc85:	c3                   	ret
  81fc86:	cc                   	int3
  81fc87:	cc                   	int3
  81fc88:	cc                   	int3
  81fc89:	cc                   	int3
  81fc8a:	cc                   	int3
  81fc8b:	cc                   	int3
  81fc8c:	cc                   	int3
  81fc8d:	cc                   	int3
  81fc8e:	cc                   	int3
  81fc8f:	cc                   	int3
  81fc90:	56                   	push   %esi
  81fc91:	57                   	push   %edi
  81fc92:	6a 00                	push   $0x0
  81fc94:	6a 00                	push   $0x0
  81fc96:	e8 c5 a3 c7 ff       	call   0x49a060
  81fc9b:	8b 7c 24 14          	mov    0x14(%esp),%edi
  81fc9f:	8b f0                	mov    %eax,%esi
  81fca1:	83 c4 08             	add    $0x8,%esp
  81fca4:	89 b7 24 56 00 00    	mov    %esi,0x5624(%edi)
  81fcaa:	e8 e1 2f c4 ff       	call   0x462c90
  81fcaf:	33 c9                	xor    %ecx,%ecx
  81fcb1:	83 c0 5c             	add    $0x5c,%eax
  81fcb4:	83 38 04             	cmpl   $0x4,(%eax)
  81fcb7:	74 12                	je     0x81fccb
  81fcb9:	41                   	inc    %ecx
  81fcba:	83 c0 04             	add    $0x4,%eax
  81fcbd:	83 f9 05             	cmp    $0x5,%ecx
  81fcc0:	7c f2                	jl     0x81fcb4
  81fcc2:	89 b7 d4 55 00 00    	mov    %esi,0x55d4(%edi)
  81fcc8:	5f                   	pop    %edi
  81fcc9:	5e                   	pop    %esi
  81fcca:	c3                   	ret
  81fccb:	85 c9                	test   %ecx,%ecx
  81fccd:	78 07                	js     0x81fcd6
  81fccf:	89 b4 8f dc 55 00 00 	mov    %esi,0x55dc(%edi,%ecx,4)
  81fcd6:	75 05                	jne    0x81fcdd
  81fcd8:	e8 63 1e de ff       	call   0x601b40
  81fcdd:	89 b7 d4 55 00 00    	mov    %esi,0x55d4(%edi)
  81fce3:	5f                   	pop    %edi
  81fce4:	5e                   	pop    %esi
  81fce5:	c3                   	ret
  81fce6:	cc                   	int3
  81fce7:	cc                   	int3
  81fce8:	cc                   	int3
  81fce9:	cc                   	int3
  81fcea:	cc                   	int3
  81fceb:	cc                   	int3
  81fcec:	cc                   	int3
  81fced:	cc                   	int3
  81fcee:	cc                   	int3
  81fcef:	cc                   	int3
  81fcf0:	56                   	push   %esi
  81fcf1:	57                   	push   %edi
  81fcf2:	6a 00                	push   $0x0
  81fcf4:	6a 00                	push   $0x0
  81fcf6:	e8 65 a3 c7 ff       	call   0x49a060
  81fcfb:	8b 7c 24 14          	mov    0x14(%esp),%edi
  81fcff:	8b f0                	mov    %eax,%esi
  81fd01:	83 c4 08             	add    $0x8,%esp
  81fd04:	89 b7 28 56 00 00    	mov    %esi,0x5628(%edi)
  81fd0a:	e8 81 2f c4 ff       	call   0x462c90
  81fd0f:	33 c9                	xor    %ecx,%ecx
  81fd11:	83 c0 5c             	add    $0x5c,%eax
  81fd14:	83 38 05             	cmpl   $0x5,(%eax)
  81fd17:	74 12                	je     0x81fd2b
  81fd19:	41                   	inc    %ecx
  81fd1a:	83 c0 04             	add    $0x4,%eax
  81fd1d:	83 f9 05             	cmp    $0x5,%ecx
  81fd20:	7c f2                	jl     0x81fd14
  81fd22:	89 b7 d0 55 00 00    	mov    %esi,0x55d0(%edi)
  81fd28:	5f                   	pop    %edi
  81fd29:	5e                   	pop    %esi
  81fd2a:	c3                   	ret
  81fd2b:	85 c9                	test   %ecx,%ecx
  81fd2d:	78 07                	js     0x81fd36
  81fd2f:	89 b4 8f dc 55 00 00 	mov    %esi,0x55dc(%edi,%ecx,4)
  81fd36:	75 05                	jne    0x81fd3d
  81fd38:	e8 03 1e de ff       	call   0x601b40
  81fd3d:	89 b7 d0 55 00 00    	mov    %esi,0x55d0(%edi)
  81fd43:	5f                   	pop    %edi
  81fd44:	5e                   	pop    %esi
  81fd45:	c3                   	ret
  81fd46:	cc                   	int3
  81fd47:	cc                   	int3
  81fd48:	cc                   	int3
  81fd49:	cc                   	int3
  81fd4a:	cc                   	int3
  81fd4b:	cc                   	int3
  81fd4c:	cc                   	int3
  81fd4d:	cc                   	int3
  81fd4e:	cc                   	int3
  81fd4f:	cc                   	int3
  81fd50:	56                   	push   %esi
  81fd51:	57                   	push   %edi
  81fd52:	6a 00                	push   $0x0
  81fd54:	6a 00                	push   $0x0
  81fd56:	e8 05 a3 c7 ff       	call   0x49a060
  81fd5b:	8b 7c 24 14          	mov    0x14(%esp),%edi
  81fd5f:	8b f0                	mov    %eax,%esi
  81fd61:	83 c4 08             	add    $0x8,%esp
  81fd64:	89 b7 60 56 00 00    	mov    %esi,0x5660(%edi)
  81fd6a:	e8 21 2f c4 ff       	call   0x462c90
  81fd6f:	33 c9                	xor    %ecx,%ecx
  81fd71:	83 c0 5c             	add    $0x5c,%eax
  81fd74:	83 38 13             	cmpl   $0x13,(%eax)
  81fd77:	74 12                	je     0x81fd8b
  81fd79:	41                   	inc    %ecx
  81fd7a:	83 c0 04             	add    $0x4,%eax
  81fd7d:	83 f9 05             	cmp    $0x5,%ecx
  81fd80:	7c f2                	jl     0x81fd74
  81fd82:	89 b7 f0 55 00 00    	mov    %esi,0x55f0(%edi)
  81fd88:	5f                   	pop    %edi
  81fd89:	5e                   	pop    %esi
  81fd8a:	c3                   	ret
  81fd8b:	85 c9                	test   %ecx,%ecx
  81fd8d:	78 07                	js     0x81fd96
  81fd8f:	89 b4 8f dc 55 00 00 	mov    %esi,0x55dc(%edi,%ecx,4)
  81fd96:	75 05                	jne    0x81fd9d
  81fd98:	e8 a3 1d de ff       	call   0x601b40
  81fd9d:	89 b7 f0 55 00 00    	mov    %esi,0x55f0(%edi)
  81fda3:	5f                   	pop    %edi
  81fda4:	5e                   	pop    %esi
  81fda5:	c3                   	ret
  81fda6:	cc                   	int3
  81fda7:	cc                   	int3
  81fda8:	cc                   	int3
  81fda9:	cc                   	int3
  81fdaa:	cc                   	int3
  81fdab:	cc                   	int3
  81fdac:	cc                   	int3
  81fdad:	cc                   	int3
  81fdae:	cc                   	int3
  81fdaf:	cc                   	int3
  81fdb0:	56                   	push   %esi
  81fdb1:	57                   	push   %edi
  81fdb2:	6a 00                	push   $0x0
  81fdb4:	6a 00                	push   $0x0
  81fdb6:	e8 a5 a2 c7 ff       	call   0x49a060
  81fdbb:	8b 7c 24 14          	mov    0x14(%esp),%edi
  81fdbf:	8b f0                	mov    %eax,%esi
  81fdc1:	83 c4 08             	add    $0x8,%esp
  81fdc4:	89 b7 64 56 00 00    	mov    %esi,0x5664(%edi)
  81fdca:	e8 c1 2e c4 ff       	call   0x462c90
  81fdcf:	33 c9                	xor    %ecx,%ecx
  81fdd1:	83 c0 5c             	add    $0x5c,%eax
  81fdd4:	83 38 14             	cmpl   $0x14,(%eax)
  81fdd7:	74 12                	je     0x81fdeb
  81fdd9:	41                   	inc    %ecx
  81fdda:	83 c0 04             	add    $0x4,%eax
  81fddd:	83 f9 05             	cmp    $0x5,%ecx
  81fde0:	7c f2                	jl     0x81fdd4
  81fde2:	89 b7 f4 55 00 00    	mov    %esi,0x55f4(%edi)
  81fde8:	5f                   	pop    %edi
  81fde9:	5e                   	pop    %esi
  81fdea:	c3                   	ret
  81fdeb:	85 c9                	test   %ecx,%ecx
  81fded:	78 07                	js     0x81fdf6
  81fdef:	89 b4 8f dc 55 00 00 	mov    %esi,0x55dc(%edi,%ecx,4)
  81fdf6:	75 05                	jne    0x81fdfd
  81fdf8:	e8 43 1d de ff       	call   0x601b40
  81fdfd:	89                   	.byte 0x89
  81fdfe:	b7 f4                	mov    $0xf4,%bh


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

00820190 <.text+0x41f190>:
  820190:	56                   	push   %esi
  820191:	57                   	push   %edi
  820192:	6a 00                	push   $0x0
  820194:	6a 00                	push   $0x0
  820196:	e8 c5 9e c7 ff       	call   0x49a060
  82019b:	8b 7c 24 14          	mov    0x14(%esp),%edi
  82019f:	8b f0                	mov    %eax,%esi
  8201a1:	83 c4 08             	add    $0x8,%esp
  8201a4:	89 b7 5c 56 00 00    	mov    %esi,0x565c(%edi)
  8201aa:	e8 e1 2a c4 ff       	call   0x462c90
  8201af:	33 c9                	xor    %ecx,%ecx
  8201b1:	83 c0 5c             	add    $0x5c,%eax
  8201b4:	83 38 12             	cmpl   $0x12,(%eax)
  8201b7:	74 12                	je     0x8201cb
  8201b9:	41                   	inc    %ecx
  8201ba:	83 c0 04             	add    $0x4,%eax
  8201bd:	83 f9 05             	cmp    $0x5,%ecx
  8201c0:	7c f2                	jl     0x8201b4
  8201c2:	89 b7 f8 55 00 00    	mov    %esi,0x55f8(%edi)
  8201c8:	5f                   	pop    %edi
  8201c9:	5e                   	pop    %esi
  8201ca:	c3                   	ret
  8201cb:	85 c9                	test   %ecx,%ecx
  8201cd:	78 07                	js     0x8201d6
  8201cf:	89 b4 8f dc 55 00 00 	mov    %esi,0x55dc(%edi,%ecx,4)
  8201d6:	75 05                	jne    0x8201dd
  8201d8:	e8 63 19 de ff       	call   0x601b40
  8201dd:	89 b7 f8 55 00 00    	mov    %esi,0x55f8(%edi)
  8201e3:	5f                   	pop    %edi
  8201e4:	5e                   	pop    %esi
  8201e5:	c3                   	ret
  8201e6:	cc                   	int3
  8201e7:	cc                   	int3
  8201e8:	cc                   	int3
  8201e9:	cc                   	int3
  8201ea:	cc                   	int3
  8201eb:	cc                   	int3
  8201ec:	cc                   	int3
  8201ed:	cc                   	int3
  8201ee:	cc                   	int3
  8201ef:	cc                   	int3
  8201f0:	56                   	push   %esi
  8201f1:	57                   	push   %edi
  8201f2:	6a 00                	push   $0x0
  8201f4:	6a 00                	push   $0x0
  8201f6:	e8 65 9e c7 ff       	call   0x49a060
  8201fb:	8b 7c 24 14          	mov    0x14(%esp),%edi
  8201ff:	8b f0                	mov    %eax,%esi
  820201:	83 c4 08             	add    $0x8,%esp
  820204:	89 b7 68 56 00 00    	mov    %esi,0x5668(%edi)
  82020a:	e8 81 2a c4 ff       	call   0x462c90
  82020f:	33 c9                	xor    %ecx,%ecx
  820211:	83 c0 5c             	add    $0x5c,%eax
  820214:	83 38 15             	cmpl   $0x15,(%eax)
  820217:	74 0c                	je     0x820225
  820219:	41                   	inc    %ecx
  82021a:	83 c0 04             	add    $0x4,%eax
  82021d:	83 f9 05             	cmp    $0x5,%ecx
  820220:	7c f2                	jl     0x820214
  820222:	5f                   	pop    %edi
  820223:	5e                   	pop    %esi
  820224:	c3                   	ret
  820225:	85 c9                	test   %ecx,%ecx
  820227:	78 07                	js     0x820230
  820229:	89 b4 8f dc 55 00 00 	mov    %esi,0x55dc(%edi,%ecx,4)


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

00825950 <.text+0x424950>:
  825950:	8b 44 24 04          	mov    0x4(%esp),%eax
  825954:	8b c8                	mov    %eax,%ecx
  825956:	c1 e9 10             	shr    $0x10,%ecx
  825959:	56                   	push   %esi
  82595a:	85 c9                	test   %ecx,%ecx
  82595c:	75 31                	jne    0x82598f
  82595e:	0f b7 c0             	movzwl %ax,%eax
  825961:	8b f0                	mov    %eax,%esi
  825963:	69 f6 1c 03 00 00    	imul   $0x31c,%esi,%esi
  825969:	81 c6 c0 13 1c 02    	add    $0x21c13c0,%esi
  82596f:	39 8e 54 01 00 00    	cmp    %ecx,0x154(%esi)
  825975:	75 29                	jne    0x8259a0
  825977:	50                   	push   %eax
  825978:	68 c8 50 c2 00       	push   $0xc250c8
  82597d:	e8 9e 47 c2 ff       	call   0x44a120
  825982:	50                   	push   %eax
  825983:	6a 00                	push   $0x0
  825985:	e8 56 0e e9 ff       	call   0x6b67e0
  82598a:	83 c4 10             	add    $0x10,%esp
  82598d:	eb 11                	jmp    0x8259a0
  82598f:	68 50 b1 c4 00       	push   $0xc4b150
  825994:	6a 00                	push   $0x0
  825996:	e8 45 0e e9 ff       	call   0x6b67e0
  82599b:	83 c4 08             	add    $0x8,%esp
  82599e:	33 f6                	xor    %esi,%esi
  8259a0:	6a 00                	push   $0x0
  8259a2:	6a 00                	push   $0x0
  8259a4:	e8 67 27 c6 ff       	call   0x488110
  8259a9:	50                   	push   %eax
  8259aa:	e8 21 f4 d5 ff       	call   0x584dd0
  8259af:	83 c4 0c             	add    $0xc,%esp
  8259b2:	85 c0                	test   %eax,%eax
  8259b4:	74 04                	je     0x8259ba
  8259b6:	84 c0                	test   %al,%al
  8259b8:	75 0e                	jne    0x8259c8
  8259ba:	6a 00                	push   $0x0
  8259bc:	6a 00                	push   $0x0
  8259be:	e8 7d e0 e1 ff       	call   0x643a40
  8259c3:	83 c4 08             	add    $0x8,%esp
  8259c6:	5e                   	pop    %esi
  8259c7:	c3                   	ret
  8259c8:	8b 96 54 01 00 00    	mov    0x154(%esi),%edx
  8259ce:	50                   	push   %eax
  8259cf:	52                   	push   %edx
  8259d0:	e8 bb da d7 ff       	call   0x5a3490
  8259d5:	50                   	push   %eax
  8259d6:	6a 00                	push   $0x0
  8259d8:	e8 63 e0 e1 ff       	call   0x643a40
  8259dd:	83 c4 10             	add    $0x10,%esp
  8259e0:	5e                   	pop    %esi
  8259e1:	c3                   	ret
  8259e2:	cc                   	int3
  8259e3:	cc                   	int3
  8259e4:	cc                   	int3
  8259e5:	cc                   	int3
  8259e6:	cc                   	int3
  8259e7:	cc                   	int3
  8259e8:	cc                   	int3
  8259e9:	cc                   	int3
  8259ea:	cc                   	int3
  8259eb:	cc                   	int3
  8259ec:	cc                   	int3
  8259ed:	cc                   	int3
  8259ee:	cc                   	int3
  8259ef:	cc                   	int3
  8259f0:	8b 44 24 04          	mov    0x4(%esp),%eax
  8259f4:	8b c8                	mov    %eax,%ecx
  8259f6:	c1 e9 10             	shr    $0x10,%ecx
  8259f9:	53                   	push   %ebx
  8259fa:	56                   	push   %esi
  8259fb:	85 c9                	test   %ecx,%ecx
  8259fd:	75 31                	jne    0x825a30
  8259ff:	0f b7 c0             	movzwl %ax,%eax
  825a02:	8b f0                	mov    %eax,%esi
  825a04:	69 f6 1c 03 00 00    	imul   $0x31c,%esi,%esi
  825a0a:	81 c6 c0 13 1c 02    	add    $0x21c13c0,%esi
  825a10:	39 8e 54 01 00 00    	cmp    %ecx,0x154(%esi)
  825a16:	75 29                	jne    0x825a41
  825a18:	50                   	push   %eax
  825a19:	68 c8 50 c2 00       	push   $0xc250c8
  825a1e:	e8 fd 46 c2 ff       	call   0x44a120
  825a23:	50                   	push   %eax
  825a24:	6a 00                	push   $0x0
  825a26:	e8 b5 0d e9 ff       	call   0x6b67e0
  825a2b:	83 c4 10             	add    $0x10,%esp
  825a2e:	eb 11                	jmp    0x825a41
  825a30:	68 50 b1 c4 00       	push   $0xc4b150
  825a35:	6a 00                	push   $0x0
  825a37:	e8 a4 0d e9 ff       	call   0x6b67e0
  825a3c:	83 c4 08             	add    $0x8,%esp
  825a3f:	33 f6                	xor    %esi,%esi
  825a41:	6a 00                	push   $0x0
  825a43:	6a 00                	push   $0x0
  825a45:	e8 c6 26 c6 ff       	call   0x488110
  825a4a:	50                   	push   %eax
  825a4b:	e8 80 f3 d5 ff       	call   0x584dd0
  825a50:	8b d8                	mov    %eax,%ebx
  825a52:	83 c4 0c             	add    $0xc,%esp
  825a55:	85 db                	test   %ebx,%ebx
  825a57:	74 04                	je     0x825a5d
  825a59:	84 db                	test   %bl,%bl
  825a5b:	75 0f                	jne    0x825a6c
  825a5d:	6a 00                	push   $0x0
  825a5f:	6a 00                	push   $0x0
  825a61:	e8 da df e1 ff       	call   0x643a40
  825a66:	83 c4 08             	add    $0x8,%esp
  825a69:	5e                   	pop    %esi
  825a6a:	5b                   	pop    %ebx
  825a6b:	c3                   	ret
  825a6c:	53                   	push   %ebx
  825a6d:	e8 ce e5 e8 ff       	call   0x6b4040
  825a72:	83 c4 04             	add    $0x4,%esp
  825a75:	53                   	push   %ebx
  825a76:	85 c0                	test   %eax,%eax
  825a78:	74 1a                	je     0x825a94
  825a7a:	8b 96 54 01 00 00    	mov    0x154(%esi),%edx
  825a80:	52                   	push   %edx
  825a81:	e8 0a da d7 ff       	call   0x5a3490
  825a86:	50                   	push   %eax
  825a87:	6a 00                	push   $0x0
  825a89:	e8 b2 df e1 ff       	call   0x643a40
  825a8e:	83 c4 10             	add    $0x10,%esp
  825a91:	5e                   	pop    %esi
  825a92:	5b                   	pop    %ebx
  825a93:	c3                   	ret
  825a94:	8b 86 54 01 00 00    	mov    0x154(%esi),%eax
  825a9a:	50                   	push   %eax
  825a9b:	e8 20 e3 be ff       	call   0x413dc0
  825aa0:	50                   	push   %eax
  825aa1:	6a 00                	push   $0x0
  825aa3:	e8 98 df e1 ff       	call   0x643a40
  825aa8:	83 c4 10             	add    $0x10,%esp
  825aab:	5e                   	pop    %esi
  825aac:	5b                   	pop    %ebx
  825aad:	c3                   	ret
  825aae:	cc                   	int3
  825aaf:	cc                   	int3


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

005a3490 <.text+0x1a2490>:
  5a3490:	8b 44 24 08          	mov    0x8(%esp),%eax
  5a3494:	56                   	push   %esi
  5a3495:	50                   	push   %eax
  5a3496:	e8 65 8e 02 00       	call   0x5cc300
  5a349b:	8b 74 24 0c          	mov    0xc(%esp),%esi
  5a349f:	83 c4 04             	add    $0x4,%esp
  5a34a2:	33 c9                	xor    %ecx,%ecx
  5a34a4:	8d 96 48 02 00 00    	lea    0x248(%esi),%edx
  5a34aa:	8d 9b 00 00 00 00    	lea    0x0(%ebx),%ebx
  5a34b0:	39 02                	cmp    %eax,(%edx)
  5a34b2:	74 0d                	je     0x5a34c1
  5a34b4:	41                   	inc    %ecx
  5a34b5:	83 c2 1c             	add    $0x1c,%edx
  5a34b8:	83 f9 0f             	cmp    $0xf,%ecx
  5a34bb:	7c f3                	jl     0x5a34b0
  5a34bd:	33 c0                	xor    %eax,%eax
  5a34bf:	5e                   	pop    %esi
  5a34c0:	c3                   	ret
  5a34c1:	8b 84 8e 28 04 00 00 	mov    0x428(%esi,%ecx,4),%eax
  5a34c8:	5e                   	pop    %esi
  5a34c9:	c3                   	ret
  5a34ca:	cc                   	int3
  5a34cb:	cc                   	int3
  5a34cc:	cc                   	int3
  5a34cd:	cc                   	int3
  5a34ce:	cc                   	int3
  5a34cf:	cc                   	int3


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

00413dc0 <.text+0x12dc0>:
  413dc0:	8b 44 24 08          	mov    0x8(%esp),%eax
  413dc4:	56                   	push   %esi
  413dc5:	50                   	push   %eax
  413dc6:	e8 45 03 02 00       	call   0x434110
  413dcb:	8b 74 24 0c          	mov    0xc(%esp),%esi
  413dcf:	83 c4 04             	add    $0x4,%esp
  413dd2:	33 c9                	xor    %ecx,%ecx
  413dd4:	8d 96 48 02 00 00    	lea    0x248(%esi),%edx
  413dda:	8d 9b 00 00 00 00    	lea    0x0(%ebx),%ebx
  413de0:	39 02                	cmp    %eax,(%edx)
  413de2:	74 0d                	je     0x413df1
  413de4:	41                   	inc    %ecx
  413de5:	83 c2 1c             	add    $0x1c,%edx
  413de8:	83 f9 0f             	cmp    $0xf,%ecx
  413deb:	7c f3                	jl     0x413de0
  413ded:	33 c0                	xor    %eax,%eax
  413def:	5e                   	pop    %esi
  413df0:	c3                   	ret
  413df1:	8b 84 8e ec 03 00 00 	mov    0x3ec(%esi,%ecx,4),%eax
  413df8:	5e                   	pop    %esi
  413df9:	c3                   	ret
  413dfa:	cc                   	int3
  413dfb:	cc                   	int3
  413dfc:	cc                   	int3
  413dfd:	cc                   	int3
  413dfe:	cc                   	int3
  413dff:	cc                   	int3


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

00828810 <.text+0x427810>:
  828810:	8b 44 24 04          	mov    0x4(%esp),%eax
  828814:	8b c8                	mov    %eax,%ecx
  828816:	c1 e9 10             	shr    $0x10,%ecx
  828819:	56                   	push   %esi
  82881a:	57                   	push   %edi
  82881b:	85 c9                	test   %ecx,%ecx
  82881d:	75 31                	jne    0x828850
  82881f:	0f b7 c0             	movzwl %ax,%eax
  828822:	8b f0                	mov    %eax,%esi
  828824:	69 f6 1c 03 00 00    	imul   $0x31c,%esi,%esi
  82882a:	81 c6 c0 13 1c 02    	add    $0x21c13c0,%esi
  828830:	39 8e 54 01 00 00    	cmp    %ecx,0x154(%esi)
  828836:	75 29                	jne    0x828861
  828838:	50                   	push   %eax
  828839:	68 c8 50 c2 00       	push   $0xc250c8
  82883e:	e8 dd 18 c2 ff       	call   0x44a120
  828843:	50                   	push   %eax
  828844:	6a 00                	push   $0x0
  828846:	e8 95 df e8 ff       	call   0x6b67e0
  82884b:	83 c4 10             	add    $0x10,%esp
  82884e:	eb 11                	jmp    0x828861
  828850:	68 50 b1 c4 00       	push   $0xc4b150
  828855:	6a 00                	push   $0x0
  828857:	e8 84 df e8 ff       	call   0x6b67e0
  82885c:	83 c4 08             	add    $0x8,%esp
  82885f:	33 f6                	xor    %esi,%esi
  828861:	53                   	push   %ebx
  828862:	6a 00                	push   $0x0
  828864:	6a 00                	push   $0x0
  828866:	e8 a5 f8 c5 ff       	call   0x488110
  82886b:	8b d8                	mov    %eax,%ebx
  82886d:	53                   	push   %ebx
  82886e:	e8 9d c6 e8 ff       	call   0x6b4f10
  828873:	8b f8                	mov    %eax,%edi
  828875:	83 c4 0c             	add    $0xc,%esp
  828878:	83 ff 3f             	cmp    $0x3f,%edi
  82887b:	75 1b                	jne    0x828898
  82887d:	6a 00                	push   $0x0
  82887f:	53                   	push   %ebx
  828880:	68 cc 08 c4 00       	push   $0xc408cc
  828885:	e8 96 18 c2 ff       	call   0x44a120
  82888a:	83 c4 08             	add    $0x8,%esp
  82888d:	50                   	push   %eax
  82888e:	6a 00                	push   $0x0
  828890:	e8 2b f9 db ff       	call   0x5e81c0
  828895:	83 c4 0c             	add    $0xc,%esp
  828898:	8b b6 54 01 00 00    	mov    0x154(%esi),%esi
  82889e:	8b cf                	mov    %edi,%ecx
  8288a0:	83 e1 1f             	and    $0x1f,%ecx
  8288a3:	ba 01 00 00 00       	mov    $0x1,%edx
  8288a8:	d3 e2                	shl    %cl,%edx
  8288aa:	8b c7                	mov    %edi,%eax
  8288ac:	c1 f8 05             	sar    $0x5,%eax
  8288af:	5b                   	pop    %ebx
  8288b0:	23 94 86 48 05 00 00 	and    0x548(%esi,%eax,4),%edx
  8288b7:	f7 da                	neg    %edx
  8288b9:	1b d2                	sbb    %edx,%edx
  8288bb:	f7 da                	neg    %edx
  8288bd:	85 d2                	test   %edx,%edx
  8288bf:	7e 13                	jle    0x8288d4
  8288c1:	b0 01                	mov    $0x1,%al
  8288c3:	0f b6 c8             	movzbl %al,%ecx
  8288c6:	51                   	push   %ecx
  8288c7:	6a 00                	push   $0x0
  8288c9:	e8 72 b1 e1 ff       	call   0x643a40
  8288ce:	83 c4 08             	add    $0x8,%esp
  8288d1:	5f                   	pop    %edi
  8288d2:	5e                   	pop    %esi
  8288d3:	c3                   	ret
  8288d4:	56                   	push   %esi
  8288d5:	e8 96 47 e9 ff       	call   0x6bd070
  8288da:	57                   	push   %edi
  8288db:	50                   	push   %eax
  8288dc:	e8 2f 57 e7 ff       	call   0x69e010
  8288e1:	0f b6 c8             	movzbl %al,%ecx
  8288e4:	83 c4 0c             	add    $0xc,%esp
  8288e7:	51                   	push   %ecx
  8288e8:	6a 00                	push   $0x0
  8288ea:	e8 51 b1 e1 ff       	call   0x643a40
  8288ef:	83 c4 08             	add    $0x8,%esp
  8288f2:	5f                   	pop    %edi
  8288f3:	5e                   	pop    %esi
  8288f4:	c3                   	ret
  8288f5:	cc                   	int3
  8288f6:	cc                   	int3
  8288f7:	cc                   	int3
  8288f8:	cc                   	int3
  8288f9:	cc                   	int3
  8288fa:	cc                   	int3
  8288fb:	cc                   	int3
  8288fc:	cc                   	int3
  8288fd:	cc                   	int3
  8288fe:	cc                   	int3
  8288ff:	cc                   	int3


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

004f7870 <.text+0xf6870>:
  4f7870:	8b 44 24 04          	mov    0x4(%esp),%eax
  4f7874:	81 ec 00 04 00 00    	sub    $0x400,%esp
  4f787a:	53                   	push   %ebx
  4f787b:	8b c8                	mov    %eax,%ecx
  4f787d:	c1 e9 10             	shr    $0x10,%ecx
  4f7880:	56                   	push   %esi
  4f7881:	57                   	push   %edi
  4f7882:	85 c9                	test   %ecx,%ecx
  4f7884:	75 31                	jne    0x4f78b7
  4f7886:	0f b7 c0             	movzwl %ax,%eax
  4f7889:	8b f0                	mov    %eax,%esi
  4f788b:	69 f6 1c 03 00 00    	imul   $0x31c,%esi,%esi
  4f7891:	81 c6 c0 13 1c 02    	add    $0x21c13c0,%esi
  4f7897:	39 8e 54 01 00 00    	cmp    %ecx,0x154(%esi)
  4f789d:	75 29                	jne    0x4f78c8
  4f789f:	50                   	push   %eax
  4f78a0:	68 c8 50 c2 00       	push   $0xc250c8
  4f78a5:	e8 76 28 f5 ff       	call   0x44a120
  4f78aa:	50                   	push   %eax
  4f78ab:	6a 00                	push   $0x0
  4f78ad:	e8 2e ef 1b 00       	call   0x6b67e0
  4f78b2:	83 c4 10             	add    $0x10,%esp
  4f78b5:	eb 11                	jmp    0x4f78c8
  4f78b7:	68 50 b1 c4 00       	push   $0xc4b150
  4f78bc:	6a 00                	push   $0x0
  4f78be:	e8 1d ef 1b 00       	call   0x6b67e0
  4f78c3:	83 c4 08             	add    $0x8,%esp
  4f78c6:	33 f6                	xor    %esi,%esi
  4f78c8:	6a 00                	push   $0x0
  4f78ca:	e8 a1 95 fc ff       	call   0x4c0e70
  4f78cf:	83 c4 04             	add    $0x4,%esp
  4f78d2:	33 ff                	xor    %edi,%edi
  4f78d4:	eb 0a                	jmp    0x4f78e0
  4f78d6:	8d a4 24 00 00 00 00 	lea    0x0(%esp),%esp
  4f78dd:	8d 49 00             	lea    0x0(%ecx),%ecx
  4f78e0:	8b 96 54 01 00 00    	mov    0x154(%esi),%edx
  4f78e6:	8b 9c 3a 48 02 00 00 	mov    0x248(%edx,%edi,1),%ebx
  4f78ed:	85 db                	test   %ebx,%ebx
  4f78ef:	74 42                	je     0x4f7933
  4f78f1:	84 db                	test   %bl,%bl
  4f78f3:	74 3e                	je     0x4f7933
  4f78f5:	53                   	push   %ebx
  4f78f6:	e8 b5 8d 09 00       	call   0x5906b0
  4f78fb:	83 c4 04             	add    $0x4,%esp
  4f78fe:	83 78 2c 00          	cmpl   $0x0,0x2c(%eax)
  4f7902:	75 2f                	jne    0x4f7933
  4f7904:	53                   	push   %ebx
  4f7905:	e8 66 70 f7 ff       	call   0x46e970
  4f790a:	83 c4 04             	add    $0x4,%esp
  4f790d:	84 c0                	test   %al,%al
  4f790f:	75 22                	jne    0x4f7933
  4f7911:	68 00 04 00 00       	push   $0x400
  4f7916:	8d 44 24 10          	lea    0x10(%esp),%eax
  4f791a:	50                   	push   %eax
  4f791b:	53                   	push   %ebx
  4f791c:	e8 2f 58 04 00       	call   0x53d150
  4f7921:	50                   	push   %eax
  4f7922:	6a 00                	push   $0x0
  4f7924:	e8 47 01 1b 00       	call   0x6a7a70
  4f7929:	6a 00                	push   $0x0
  4f792b:	e8 10 3c fc ff       	call   0x4bb540
  4f7930:	83 c4 18             	add    $0x18,%esp
  4f7933:	83 c7 1c             	add    $0x1c,%edi
  4f7936:	81 ff a4 01 00 00    	cmp    $0x1a4,%edi
  4f793c:	7c a2                	jl     0x4f78e0
  4f793e:	5f                   	pop    %edi
  4f793f:	5e                   	pop    %esi
  4f7940:	5b                   	pop    %ebx
  4f7941:	81 c4 00 04 00 00    	add    $0x400,%esp
  4f7947:	c3                   	ret
  4f7948:	cc                   	int3
  4f7949:	cc                   	int3
  4f794a:	cc                   	int3
  4f794b:	cc                   	int3
  4f794c:	cc                   	int3
  4f794d:	cc                   	int3
  4f794e:	cc                   	int3
  4f794f:	cc                   	int3


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

007be890 <.text+0x3bd890>:
  7be890:	81 ec 00 04 00 00    	sub    $0x400,%esp
  7be896:	56                   	push   %esi
  7be897:	57                   	push   %edi
  7be898:	6a 00                	push   $0x0
  7be89a:	6a 01                	push   $0x1
  7be89c:	e8 6f 98 cc ff       	call   0x488110
  7be8a1:	6a 01                	push   $0x1
  7be8a3:	6a 01                	push   $0x1
  7be8a5:	8b f8                	mov    %eax,%edi
  7be8a7:	e8 64 98 cc ff       	call   0x488110
  7be8ac:	8d 4c 24 18          	lea    0x18(%esp),%ecx
  7be8b0:	8b f0                	mov    %eax,%esi
  7be8b2:	8b c1                	mov    %ecx,%eax
  7be8b4:	83 c4 10             	add    $0x10,%esp
  7be8b7:	33 d2                	xor    %edx,%edx
  7be8b9:	2b f0                	sub    %eax,%esi
  7be8bb:	eb 03                	jmp    0x7be8c0
  7be8bd:	8d 49 00             	lea    0x0(%ecx),%ecx
  7be8c0:	8a 04 0e             	mov    (%esi,%ecx,1),%al
  7be8c3:	84 c0                	test   %al,%al
  7be8c5:	74 13                	je     0x7be8da
  7be8c7:	88 01                	mov    %al,(%ecx)
  7be8c9:	3c 22                	cmp    $0x22,%al
  7be8cb:	75 03                	jne    0x7be8d0
  7be8cd:	c6 01 27             	movb   $0x27,(%ecx)
  7be8d0:	42                   	inc    %edx
  7be8d1:	41                   	inc    %ecx
  7be8d2:	81 fa ff 03 00 00    	cmp    $0x3ff,%edx
  7be8d8:	7c e6                	jl     0x7be8c0
  7be8da:	57                   	push   %edi
  7be8db:	c6 01 00             	movb   $0x0,(%ecx)
  7be8de:	e8 1d e4 f2 ff       	call   0x6ecd00
  7be8e3:	83 c4 04             	add    $0x4,%esp
  7be8e6:	84 c0                	test   %al,%al
  7be8e8:	75 24                	jne    0x7be90e
  7be8ea:	6a 00                	push   $0x0
  7be8ec:	57                   	push   %edi
  7be8ed:	68 60 a5 bc 00       	push   $0xbca560
  7be8f2:	e8 29 b8 c8 ff       	call   0x44a120
  7be8f7:	83 c4 08             	add    $0x8,%esp
  7be8fa:	50                   	push   %eax
  7be8fb:	6a 01                	push   $0x1
  7be8fd:	e8 be 98 e2 ff       	call   0x5e81c0
  7be902:	83 c4 0c             	add    $0xc,%esp
  7be905:	5f                   	pop    %edi
  7be906:	5e                   	pop    %esi
  7be907:	81 c4 00 04 00 00    	add    $0x400,%esp
  7be90d:	c3                   	ret
  7be90e:	57                   	push   %edi
  7be90f:	e8 6c 53 eb ff       	call   0x673c80
  7be914:	8b f0                	mov    %eax,%esi
  7be916:	56                   	push   %esi
  7be917:	e8 84 a8 ea ff       	call   0x6691a0
  7be91c:	83 c4 08             	add    $0x8,%esp
  7be91f:	85 f6                	test   %esi,%esi
  7be921:	74 28                	je     0x7be94b
  7be923:	8b f0                	mov    %eax,%esi
  7be925:	81 e6 00 40 00 00    	and    $0x4000,%esi
  7be92b:	75 1a                	jne    0x7be947
  7be92d:	56                   	push   %esi
  7be92e:	57                   	push   %edi
  7be92f:	68 b0 b0 c3 00       	push   $0xc3b0b0
  7be934:	e8 e7 b7 c8 ff       	call   0x44a120
  7be939:	83 c4 08             	add    $0x8,%esp
  7be93c:	50                   	push   %eax
  7be93d:	6a 01                	push   $0x1
  7be93f:	e8 7c 98 e2 ff       	call   0x5e81c0
  7be944:	83 c4 0c             	add    $0xc,%esp
  7be947:	85 f6                	test   %esi,%esi
  7be949:	74 12                	je     0x7be95d
  7be94b:	6a 00                	push   $0x0
  7be94d:	6a 02                	push   $0x2
  7be94f:	8d 4c 24 10          	lea    0x10(%esp),%ecx
  7be953:	51                   	push   %ecx
  7be954:	57                   	push   %edi
  7be955:	e8 b6 b7 df ff       	call   0x5ba110
  7be95a:	83 c4 10             	add    $0x10,%esp
  7be95d:	5f                   	pop    %edi
  7be95e:	5e                   	pop    %esi
  7be95f:	81 c4 00 04 00 00    	add    $0x400,%esp
  7be965:	c3                   	ret
  7be966:	cc                   	int3
  7be967:	cc                   	int3
  7be968:	cc                   	int3
  7be969:	cc                   	int3
  7be96a:	cc                   	int3
  7be96b:	cc                   	int3
  7be96c:	cc                   	int3
  7be96d:	cc                   	int3
  7be96e:	cc                   	int3
  7be96f:	cc                   	int3
  7be970:	81 ec 00 04 00 00    	sub    $0x400,%esp
  7be976:	57                   	push   %edi
  7be977:	6a 00                	push   $0x0
  7be979:	6a 01                	push   $0x1
  7be97b:	e8 90 97 cc ff       	call   0x488110
  7be980:	6a 01                	push   $0x1
  7be982:	6a 01                	push   $0x1
  7be984:	8b f8                	mov    %eax,%edi
  7be986:	e8 55 4f dd ff       	call   0x5938e0
  7be98b:	83 c4 10             	add    $0x10,%esp
  7be98e:	83 f8 03             	cmp    $0x3,%eax
  7be991:	75 19                	jne    0x7be9ac
  7be993:	6a 00                	push   $0x0
  7be995:	68 44 88 be 00       	push   $0xbe8844
  7be99a:	6a 01                	push   $0x1
  7be99c:	e8 1f 98 e2 ff       	call   0x5e81c0
  7be9a1:	83 c4 0c             	add    $0xc,%esp
  7be9a4:	5f                   	pop    %edi
  7be9a5:	81 c4 00 04 00 00    	add    $0x400,%esp
  7be9ab:	c3                   	ret
  7be9ac:	56                   	push   %esi
  7be9ad:	6a 01                	push   $0x1
  7be9af:	6a 01                	push   $0x1
  7be9b1:	e8 5a 97 cc ff       	call   0x488110
  7be9b6:	68 00 04 00 00       	push   $0x400
  7be9bb:	8b f0                	mov    %eax,%esi
  7be9bd:	8d 44 24 14          	lea    0x14(%esp),%eax
  7be9c1:	6a 00                	push   $0x0
  7be9c3:	50                   	push   %eax
  7be9c4:	e8 47 da 2a 00       	call   0xa6c410
  7be9c9:	8d 4c 24 1c          	lea    0x1c(%esp),%ecx
  7be9cd:	83 c4 14             	add    $0x14,%esp
  7be9d0:	33 d2                	xor    %edx,%edx
  7be9d2:	2b f1                	sub    %ecx,%esi
  7be9d4:	8d 4c 14 08          	lea    0x8(%esp,%edx,1),%ecx
  7be9d8:	8a 04 0e             	mov    (%esi,%ecx,1),%al
  7be9db:	84 c0                	test   %al,%al
  7be9dd:	74 12                	je     0x7be9f1
  7be9df:	88 01                	mov    %al,(%ecx)
  7be9e1:	3c 22                	cmp    $0x22,%al
  7be9e3:	75 03                	jne    0x7be9e8
  7be9e5:	c6 01 27             	movb   $0x27,(%ecx)
  7be9e8:	42                   	inc    %edx
  7be9e9:	81 fa 00 50 00 00    	cmp    $0x5000,%edx
  7be9ef:	7c e3                	jl     0x7be9d4
  7be9f1:	57                   	push   %edi
  7be9f2:	e8 09 e3 f2 ff       	call   0x6ecd00
  7be9f7:	83 c4 04             	add    $0x4,%esp
  7be9fa:	5e                   	pop    %esi
  7be9fb:	84 c0                	test   %al,%al
  7be9fd:	75 23                	jne    0x7bea22
  7be9ff:	6a 00                	push   $0x0
  7bea01:	57                   	push   %edi
  7bea02:	68 60 a5 bc 00       	push   $0xbca560
  7bea07:	e8 14 b7 c8 ff       	call   0x44a120
  7bea0c:	83 c4 08             	add    $0x8,%esp
  7bea0f:	50                   	push   %eax
  7bea10:	6a 01                	push   $0x1
  7bea12:	e8 a9 97 e2 ff       	call   0x5e81c0
  7bea17:	83 c4 0c             	add    $0xc,%esp
  7bea1a:	5f                   	pop    %edi
  7bea1b:	81 c4 00 04 00 00    	add    $0x400,%esp
  7bea21:	c3                   	ret
  7bea22:	57                   	push   %edi
  7bea23:	e8 58 52 eb ff       	call   0x673c80
  7bea28:	83 c4 04             	add    $0x4,%esp
  7bea2b:	85 c0                	test   %eax,%eax
  7bea2d:	75 09                	jne    0x7bea38
  7bea2f:	50                   	push   %eax
  7bea30:	57                   	push   %edi
  7bea31:	68 f0 22 c3 00       	push   $0xc322f0
  7bea36:	eb cf                	jmp    0x7bea07
  7bea38:	50                   	push   %eax
  7bea39:	e8 62 a7 ea ff       	call   0x6691a0
  7bea3e:	83 c4 04             	add    $0x4,%esp
  7bea41:	6a 00                	push   $0x0
  7bea43:	a9 00 10 00 00       	test   $0x1000,%eax
  7bea48:	75 17                	jne    0x7bea61
  7bea4a:	68 68 4f bd 00       	push   $0xbd4f68
  7bea4f:	6a 01                	push   $0x1
  7bea51:	e8 6a 97 e2 ff       	call   0x5e81c0
  7bea56:	83 c4 0c             	add    $0xc,%esp
  7bea59:	5f                   	pop    %edi
  7bea5a:	81 c4 00 04 00 00    	add    $0x400,%esp
  7bea60:	c3                   	ret
  7bea61:	6a 02                	push   $0x2
  7bea63:	8d 54 24 0c          	lea    0xc(%esp),%edx
  7bea67:	52                   	push   %edx
  7bea68:	57                   	push   %edi
  7bea69:	e8 a2 b6 df ff       	call   0x5ba110
  7bea6e:	83 c4 10             	add    $0x10,%esp
  7bea71:	5f                   	pop    %edi
  7bea72:	81 c4 00 04 00 00    	add    $0x400,%esp
  7bea78:	c3                   	ret
  7bea79:	cc                   	int3
  7bea7a:	cc                   	int3
  7bea7b:	cc                   	int3
  7bea7c:	cc                   	int3
  7bea7d:	cc                   	int3
  7bea7e:	cc                   	int3
  7bea7f:	cc                   	int3


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

0083ce80 <.text+0x43be80>:
  83ce80:	81 ec 04 08 00 00    	sub    $0x804,%esp
  83ce86:	53                   	push   %ebx
  83ce87:	55                   	push   %ebp
  83ce88:	56                   	push   %esi
  83ce89:	57                   	push   %edi
  83ce8a:	6a 00                	push   $0x0
  83ce8c:	6a 00                	push   $0x0
  83ce8e:	e8 7d b2 c4 ff       	call   0x488110
  83ce93:	8b f0                	mov    %eax,%esi
  83ce95:	56                   	push   %esi
  83ce96:	89 74 24 1c          	mov    %esi,0x1c(%esp)
  83ce9a:	e8 61 fe ea ff       	call   0x6ecd00
  83ce9f:	83 c4 0c             	add    $0xc,%esp
  83cea2:	84 c0                	test   %al,%al
  83cea4:	75 1b                	jne    0x83cec1
  83cea6:	6a 00                	push   $0x0
  83cea8:	56                   	push   %esi
  83cea9:	68 60 a5 bc 00       	push   $0xbca560
  83ceae:	e8 6d d2 c0 ff       	call   0x44a120
  83ceb3:	83 c4 08             	add    $0x8,%esp
  83ceb6:	50                   	push   %eax
  83ceb7:	6a 00                	push   $0x0
  83ceb9:	e8 02 b3 da ff       	call   0x5e81c0
  83cebe:	83 c4 0c             	add    $0xc,%esp
  83cec1:	6a 01                	push   $0x1
  83cec3:	6a 00                	push   $0x0
  83cec5:	e8 16 6a d5 ff       	call   0x5938e0
  83ceca:	83 c4 08             	add    $0x8,%esp
  83cecd:	83 f8 03             	cmp    $0x3,%eax
  83ced0:	75 2b                	jne    0x83cefd
  83ced2:	68 00 04 00 00       	push   $0x400
  83ced7:	8d 44 24 18          	lea    0x18(%esp),%eax
  83cedb:	50                   	push   %eax
  83cedc:	68 44 b7 c0 00       	push   $0xc0b744
  83cee1:	6a 00                	push   $0x0
  83cee3:	e8 b8 3f e4 ff       	call   0x680ea0
  83cee8:	83 c4 04             	add    $0x4,%esp
  83ceeb:	48                   	dec    %eax
  83ceec:	50                   	push   %eax
  83ceed:	6a 01                	push   $0x1
  83ceef:	e8 7c 3d c5 ff       	call   0x490c70
  83cef4:	83 c4 14             	add    $0x14,%esp
  83cef7:	8d 6c 24 14          	lea    0x14(%esp),%ebp
  83cefb:	eb 0e                	jmp    0x83cf0b
  83cefd:	6a 01                	push   $0x1
  83ceff:	6a 00                	push   $0x0
  83cf01:	e8 0a b2 c4 ff       	call   0x488110
  83cf06:	83 c4 08             	add    $0x8,%esp
  83cf09:	8b e8                	mov    %eax,%ebp
  83cf0b:	8d b4 24 14 04 00 00 	lea    0x414(%esp),%esi
  83cf12:	8b dd                	mov    %ebp,%ebx
  83cf14:	8b ce                	mov    %esi,%ecx
  83cf16:	33 ff                	xor    %edi,%edi
  83cf18:	2b d9                	sub    %ecx,%ebx
  83cf1a:	8d 9b 00 00 00 00    	lea    0x0(%ebx),%ebx
  83cf20:	0f b6 04 33          	movzbl (%ebx,%esi,1),%eax
  83cf24:	84 c0                	test   %al,%al
  83cf26:	74 1a                	je     0x83cf42
  83cf28:	50                   	push   %eax
  83cf29:	e8 b2 b9 e7 ff       	call   0x6b88e0
  83cf2e:	83 c4 04             	add    $0x4,%esp
  83cf31:	3c 22                	cmp    $0x22,%al
  83cf33:	75 03                	jne    0x83cf38
  83cf35:	c6 06 27             	movb   $0x27,(%esi)
  83cf38:	47                   	inc    %edi
  83cf39:	46                   	inc    %esi
  83cf3a:	81 ff ff 03 00 00    	cmp    $0x3ff,%edi
  83cf40:	7c de                	jl     0x83cf20
  83cf42:	c6 06 00             	movb   $0x0,(%esi)
  83cf45:	8b 74 24 10          	mov    0x10(%esp),%esi
  83cf49:	55                   	push   %ebp
  83cf4a:	56                   	push   %esi
  83cf4b:	e8 c0 d3 d9 ff       	call   0x5da310
  83cf50:	56                   	push   %esi
  83cf51:	e8 2a 6d e3 ff       	call   0x673c80
  83cf56:	68 00 04 00 00       	push   $0x400
  83cf5b:	50                   	push   %eax
  83cf5c:	e8 9f ba ca ff       	call   0x4e8a00
  83cf61:	83 c4 14             	add    $0x14,%esp
  83cf64:	5f                   	pop    %edi
  83cf65:	5e                   	pop    %esi
  83cf66:	5d                   	pop    %ebp
  83cf67:	5b                   	pop    %ebx
  83cf68:	81 c4 04 08 00 00    	add    $0x804,%esp
  83cf6e:	c3                   	ret
  83cf6f:	cc                   	int3
  83cf70:	56                   	push   %esi
  83cf71:	57                   	push   %edi
  83cf72:	6a 00                	push   $0x0
  83cf74:	6a 00                	push   $0x0
  83cf76:	e8 95 b1 c4 ff       	call   0x488110
  83cf7b:	6a 01                	push   $0x1
  83cf7d:	6a 00                	push   $0x0
  83cf7f:	8b f0                	mov    %eax,%esi
  83cf81:	e8 da d0 c5 ff       	call   0x49a060
  83cf86:	56                   	push   %esi
  83cf87:	8b f8                	mov    %eax,%edi
  83cf89:	e8 f2 6c e3 ff       	call   0x673c80
  83cf8e:	83 c4 14             	add    $0x14,%esp
  83cf91:	85 c0                	test   %eax,%eax
  83cf93:	74 0d                	je     0x83cfa2
  83cf95:	57                   	push   %edi
  83cf96:	50                   	push   %eax
  83cf97:	e8 74 9b c1 ff       	call   0x456b10
  83cf9c:	83 c4 08             	add    $0x8,%esp
  83cf9f:	5f                   	pop    %edi
  83cfa0:	5e                   	pop    %esi
  83cfa1:	c3                   	ret
  83cfa2:	68 6c 9a c5 00       	push   $0xc59a6c
  83cfa7:	68 00 40 00 00       	push   $0x4000
  83cfac:	68 ff ff ff 7f       	push   $0x7fffffff
  83cfb1:	68 00 00 00 80       	push   $0x80000000
  83cfb6:	57                   	push   %edi
  83cfb7:	56                   	push   %esi
  83cfb8:	e8 b3 6d d6 ff       	call   0x5a3d70
  83cfbd:	83 c4 18             	add    $0x18,%esp
  83cfc0:	5f                   	pop    %edi
  83cfc1:	5e                   	pop    %esi
  83cfc2:	c3                   	ret
  83cfc3:	cc                   	int3
  83cfc4:	cc                   	int3
  83cfc5:	cc                   	int3
  83cfc6:	cc                   	int3
  83cfc7:	cc                   	int3
  83cfc8:	cc                   	int3
  83cfc9:	cc                   	int3
  83cfca:	cc                   	int3
  83cfcb:	cc                   	int3
  83cfcc:	cc                   	int3
  83cfcd:	cc                   	int3
  83cfce:	cc                   	int3
  83cfcf:	cc                   	int3
  83cfd0:	81 ec 04 08 00 00    	sub    $0x804,%esp
  83cfd6:	56                   	push   %esi
  83cfd7:	6a 00                	push   $0x0
  83cfd9:	6a 00                	push   $0x0
  83cfdb:	e8 30 b1 c4 ff       	call   0x488110
  83cfe0:	8b f0                	mov    %eax,%esi
  83cfe2:	56                   	push   %esi
  83cfe3:	89 74 24 10          	mov    %esi,0x10(%esp)
  83cfe7:	e8 14 fd ea ff       	call   0x6ecd00
  83cfec:	83 c4 0c             	add    $0xc,%esp
  83cfef:	84 c0                	test   %al,%al
  83cff1:	75 1b                	jne    0x83d00e
  83cff3:	6a 00                	push   $0x0
  83cff5:	56                   	push   %esi
  83cff6:	68 60 a5 bc 00       	push   $0xbca560
  83cffb:	e8 20 d1 c0 ff       	call   0x44a120


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

006a68e0 <.text+0x2a58e0>:
  6a68e0:	56                   	push   %esi
  6a68e1:	6a 00                	push   $0x0
  6a68e3:	6a 00                	push   $0x0
  6a68e5:	e8 26 18 de ff       	call   0x488110
  6a68ea:	8b f0                	mov    %eax,%esi
  6a68ec:	56                   	push   %esi
  6a68ed:	e8 0e ef f5 ff       	call   0x605800
  6a68f2:	83 c4 0c             	add    $0xc,%esp
  6a68f5:	84 c0                	test   %al,%al
  6a68f7:	74 1e                	je     0x6a6917
  6a68f9:	6a 01                	push   $0x1
  6a68fb:	6a 00                	push   $0x0
  6a68fd:	e8 0e 18 de ff       	call   0x488110
  6a6902:	83 c4 08             	add    $0x8,%esp
  6a6905:	50                   	push   %eax
  6a6906:	e8 f5 dd d8 ff       	call   0x434700
  6a690b:	50                   	push   %eax
  6a690c:	56                   	push   %esi
  6a690d:	e8 de ed e0 ff       	call   0x4b56f0
  6a6912:	83 c4 0c             	add    $0xc,%esp
  6a6915:	5e                   	pop    %esi
  6a6916:	c3                   	ret
  6a6917:	6a 00                	push   $0x0
  6a6919:	56                   	push   %esi
  6a691a:	68 2c d3 c3 00       	push   $0xc3d32c
  6a691f:	e8 fc 37 da ff       	call   0x44a120
  6a6924:	83 c4 08             	add    $0x8,%esp
  6a6927:	50                   	push   %eax
  6a6928:	6a 00                	push   $0x0
  6a692a:	e8 91 18 f4 ff       	call   0x5e81c0
  6a692f:	83 c4 0c             	add    $0xc,%esp
  6a6932:	5e                   	pop    %esi
  6a6933:	c3                   	ret
  6a6934:	cc                   	int3
  6a6935:	cc                   	int3
  6a6936:	cc                   	int3
  6a6937:	cc                   	int3
  6a6938:	cc                   	int3
  6a6939:	cc                   	int3
  6a693a:	cc                   	int3
  6a693b:	cc                   	int3
  6a693c:	cc                   	int3
  6a693d:	cc                   	int3
  6a693e:	cc                   	int3
  6a693f:	cc                   	int3
  6a6940:	8b 54 24 04          	mov    0x4(%esp),%edx
  6a6944:	32 c0                	xor    %al,%al
  6a6946:	85 d2                	test   %edx,%edx
  6a6948:	74 4e                	je     0x6a6998
  6a694a:	f3 0f 10 52 04       	movss  0x4(%edx),%xmm2
  6a694f:	f3 0f 10 1a          	movss  (%edx),%xmm3
  6a6953:	f3 0f 10 62 08       	movss  0x8(%edx),%xmm4
  6a6958:	0f 57 c9             	xorps  %xmm1,%xmm1
  6a695b:	32 c9                	xor    %cl,%cl
  6a695d:	ba 08 79 d5 00       	mov    $0xd57908,%edx
  6a6962:	f3 0f 10 42 f8       	movss  -0x8(%edx),%xmm0
  6a6967:	f3 0f 10 6a fc       	movss  -0x4(%edx),%xmm5
  6a696c:	f3 0f 59 ea          	mulss  %xmm2,%xmm5
  6a6970:	f3 0f 59 c3          	mulss  %xmm3,%xmm0
  6a6974:	f3 0f 58 c5          	addss  %xmm5,%xmm0
  6a6978:	f3 0f 10 2a          	movss  (%edx),%xmm5
  6a697c:	f3 0f 59 ec          	mulss  %xmm4,%xmm5
  6a6980:	f3 0f 58 c5          	addss  %xmm5,%xmm0
  6a6984:	0f 2f c1             	comiss %xmm1,%xmm0
  6a6987:	76 05                	jbe    0x6a698e
  6a6989:	0f 28 c8             	movaps %xmm0,%xmm1
  6a698c:	8a c1                	mov    %cl,%al
  6a698e:	fe c1                	inc    %cl
  6a6990:	83 c2 0c             	add    $0xc,%edx
  6a6993:	80 f9 a2             	cmp    $0xa2,%cl
  6a6996:	72 ca                	jb     0x6a6962
  6a6998:	c3                   	ret
  6a6999:	cc                   	int3
  6a699a:	cc                   	int3
  6a699b:	cc                   	int3
  6a699c:	cc                   	int3
  6a699d:	cc                   	int3
  6a699e:	cc                   	int3
  6a699f:	cc                   	int3
  6a69a0:	8b 44 24 04          	mov    0x4(%esp),%eax
  6a69a4:	57                   	push   %edi
  6a69a5:	33 ff                	xor    %edi,%edi
  6a69a7:	85 c0                	test   %eax,%eax
  6a69a9:	75 02                	jne    0x6a69ad
  6a69ab:	5f                   	pop    %edi
  6a69ac:	c3                   	ret
  6a69ad:	53                   	push   %ebx
  6a69ae:	8b 5c 24 10          	mov    0x10(%esp),%ebx
  6a69b2:	33 c9                	xor    %ecx,%ecx
  6a69b4:	85 db                	test   %ebx,%ebx
  6a69b6:	7e 22                	jle    0x6a69da
  6a69b8:	56                   	push   %esi
  6a69b9:	be 77 00 00 00       	mov    $0x77,%esi
  6a69be:	2b f0                	sub    %eax,%esi
  6a69c0:	55                   	push   %ebp
  6a69c1:	8a 10                	mov    (%eax),%dl
  6a69c3:	84 d2                	test   %dl,%dl
  6a69c5:	74 11                	je     0x6a69d8
  6a69c7:	0f be d2             	movsbl %dl,%edx
  6a69ca:	8d 2c 06             	lea    (%esi,%eax,1),%ebp
  6a69cd:	0f af ea             	imul   %edx,%ebp
  6a69d0:	41                   	inc    %ecx
  6a69d1:	03 fd                	add    %ebp,%edi
  6a69d3:	40                   	inc    %eax
  6a69d4:	3b cb                	cmp    %ebx,%ecx
  6a69d6:	7c e9                	jl     0x6a69c1
  6a69d8:	5d                   	pop    %ebp
  6a69d9:	5e                   	pop    %esi
  6a69da:	8b c7                	mov    %edi,%eax
  6a69dc:	c1 f8 0a             	sar    $0xa,%eax
  6a69df:	33 c7                	xor    %edi,%eax
  6a69e1:	c1 f8 0a             	sar    $0xa,%eax
  6a69e4:	5b                   	pop    %ebx
  6a69e5:	33 c7                	xor    %edi,%eax
  6a69e7:	5f                   	pop    %edi
  6a69e8:	c3                   	ret
  6a69e9:	cc                   	int3
  6a69ea:	cc                   	int3
  6a69eb:	cc                   	int3
  6a69ec:	cc                   	int3
  6a69ed:	cc                   	int3
  6a69ee:	cc                   	int3
  6a69ef:	cc                   	int3
  6a69f0:	68 4c 8a 8f 02       	push   $0x28f8a4c
  6a69f5:	e8 c6 2c 02 00       	call   0x6c96c0
  6a69fa:	f3 0f 7e 44 24 10    	movq   0x10(%esp),%xmm0


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

0081f000 <.text+0x41e000>:
  81f000:	d9 41 0c             	flds   0xc(%ecx)
  81f003:	d9 98 a8 57 00 00    	fstps  0x57a8(%eax)
  81f009:	d9 41 24             	flds   0x24(%ecx)
  81f00c:	d9 98 84 57 00 00    	fstps  0x5784(%eax)
  81f012:	d9 41 28             	flds   0x28(%ecx)
  81f015:	d9 98 88 57 00 00    	fstps  0x5788(%eax)
  81f01b:	d9 41 2c             	flds   0x2c(%ecx)
  81f01e:	d9 98 8c 57 00 00    	fstps  0x578c(%eax)
  81f024:	d9 41 30             	flds   0x30(%ecx)
  81f027:	d9 98 90 57 00 00    	fstps  0x5790(%eax)
  81f02d:	d9 41 34             	flds   0x34(%ecx)
  81f030:	d9 98 94 57 00 00    	fstps  0x5794(%eax)
  81f036:	d9 41 38             	flds   0x38(%ecx)
  81f039:	d9 98 98 57 00 00    	fstps  0x5798(%eax)
  81f03f:	d9 41 3c             	flds   0x3c(%ecx)
  81f042:	d9 98 9c 57 00 00    	fstps  0x579c(%eax)
  81f048:	d9 41 40             	flds   0x40(%ecx)
  81f04b:	d9 98 a0 57 00 00    	fstps  0x57a0(%eax)
  81f051:	d9 41 44             	flds   0x44(%ecx)
  81f054:	d9 98 a4 57 00 00    	fstps  0x57a4(%eax)
  81f05a:	d9 41 48             	flds   0x48(%ecx)
  81f05d:	d9 98 b0 57 00 00    	fstps  0x57b0(%eax)
  81f063:	d9 41 4c             	flds   0x4c(%ecx)
  81f066:	d9 98 b4 57 00 00    	fstps  0x57b4(%eax)
  81f06c:	d9 41 50             	flds   0x50(%ecx)
  81f06f:	d9 98 b8 57 00 00    	fstps  0x57b8(%eax)
  81f075:	d9 41 54             	flds   0x54(%ecx)
  81f078:	d9 98 78 57 00 00    	fstps  0x5778(%eax)
  81f07e:	d9 41 58             	flds   0x58(%ecx)
  81f081:	d9 98 7c 57 00 00    	fstps  0x577c(%eax)
  81f087:	d9 41 5c             	flds   0x5c(%ecx)
  81f08a:	d9 98 80 57 00 00    	fstps  0x5780(%eax)
  81f090:	d9 41 60             	flds   0x60(%ecx)
  81f093:	d9 98 6c 57 00 00    	fstps  0x576c(%eax)
  81f099:	d9 41 64             	flds   0x64(%ecx)
  81f09c:	d9 98 70 57 00 00    	fstps  0x5770(%eax)
  81f0a2:	d9 41 68             	flds   0x68(%ecx)
  81f0a5:	d9 98 74 57 00 00    	fstps  0x5774(%eax)
  81f0ab:	d9 41 6c             	flds   0x6c(%ecx)
  81f0ae:	d9 98 60 57 00 00    	fstps  0x5760(%eax)
  81f0b4:	d9 41 70             	flds   0x70(%ecx)
  81f0b7:	d9 98 64 57 00 00    	fstps  0x5764(%eax)
  81f0bd:	d9 41 74             	flds   0x74(%ecx)
  81f0c0:	d9 98 68 57 00 00    	fstps  0x5768(%eax)
  81f0c6:	c3                   	ret
  81f0c7:	cc                   	int3
  81f0c8:	cc                   	int3
  81f0c9:	cc                   	int3
  81f0ca:	cc                   	int3
  81f0cb:	cc                   	int3
  81f0cc:	cc                   	int3
  81f0cd:	cc                   	int3
  81f0ce:	cc                   	int3
  81f0cf:	cc                   	int3


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

0064f490 <.text+0x24e490>:
  64f490:	8b 44 24 04          	mov    0x4(%esp),%eax
  64f494:	8b c8                	mov    %eax,%ecx
  64f496:	81 ec 00 04 00 00    	sub    $0x400,%esp
  64f49c:	c1 e9 10             	shr    $0x10,%ecx
  64f49f:	56                   	push   %esi
  64f4a0:	85 c9                	test   %ecx,%ecx
  64f4a2:	75 31                	jne    0x64f4d5
  64f4a4:	0f b7 c0             	movzwl %ax,%eax
  64f4a7:	8b f0                	mov    %eax,%esi
  64f4a9:	69 f6 1c 03 00 00    	imul   $0x31c,%esi,%esi
  64f4af:	81 c6 c0 13 1c 02    	add    $0x21c13c0,%esi
  64f4b5:	39 8e 54 01 00 00    	cmp    %ecx,0x154(%esi)
  64f4bb:	75 29                	jne    0x64f4e6
  64f4bd:	50                   	push   %eax
  64f4be:	68 c8 50 c2 00       	push   $0xc250c8
  64f4c3:	e8 58 ac df ff       	call   0x44a120
  64f4c8:	50                   	push   %eax
  64f4c9:	6a 00                	push   $0x0
  64f4cb:	e8 10 73 06 00       	call   0x6b67e0
  64f4d0:	83 c4 10             	add    $0x10,%esp
  64f4d3:	eb 11                	jmp    0x64f4e6
  64f4d5:	68 50 b1 c4 00       	push   $0xc4b150
  64f4da:	6a 00                	push   $0x0
  64f4dc:	e8 ff 72 06 00       	call   0x6b67e0
  64f4e1:	83 c4 08             	add    $0x8,%esp
  64f4e4:	33 f6                	xor    %esi,%esi
  64f4e6:	8b b6 54 01 00 00    	mov    0x154(%esi),%esi
  64f4ec:	83 be 10 54 00 00 00 	cmpl   $0x0,0x5410(%esi)
  64f4f3:	75 3d                	jne    0x64f532
  64f4f5:	8b 86 a4 01 00 00    	mov    0x1a4(%esi),%eax
  64f4fb:	25 ff 00 00 00       	and    $0xff,%eax
  64f500:	76 30                	jbe    0x64f532
  64f502:	3d ff 00 00 00       	cmp    $0xff,%eax
  64f507:	74 29                	je     0x64f532
  64f509:	8b 86 a4 01 00 00    	mov    0x1a4(%esi),%eax
  64f50f:	68 00 04 00 00       	push   $0x400
  64f514:	8d 54 24 08          	lea    0x8(%esp),%edx
  64f518:	52                   	push   %edx
  64f519:	50                   	push   %eax
  64f51a:	e8 31 dc ee ff       	call   0x53d150
  64f51f:	50                   	push   %eax
  64f520:	6a 00                	push   $0x0
  64f522:	e8 49 85 05 00       	call   0x6a7a70
  64f527:	83 c4 14             	add    $0x14,%esp
  64f52a:	5e                   	pop    %esi
  64f52b:	81 c4 00 04 00 00    	add    $0x400,%esp
  64f531:	c3                   	ret
  64f532:	68 70 55 c4 00       	push   $0xc45570
  64f537:	6a 00                	push   $0x0
  64f539:	e8 32 85 05 00       	call   0x6a7a70
  64f53e:	83 c4 08             	add    $0x8,%esp
  64f541:	5e                   	pop    %esi
  64f542:	81 c4 00 04 00 00    	add    $0x400,%esp
  64f548:	c3                   	ret
  64f549:	cc                   	int3
  64f54a:	cc                   	int3
  64f54b:	cc                   	int3
  64f54c:	cc                   	int3
  64f54d:	cc                   	int3
  64f54e:	cc                   	int3
  64f54f:	cc                   	int3
  64f550:	55                   	push   %ebp
  64f551:	8b ec                	mov    %esp,%ebp
  64f553:	83 e4 f8             	and    $0xfffffff8,%esp
  64f556:	83 ec 24             	sub    $0x24,%esp
  64f559:	8b 81 a8 5d 00 00    	mov    0x5da8(%ecx),%eax
  64f55f:	53                   	push   %ebx
  64f560:	56                   	push   %esi
  64f561:	c7 81 b8 5d 00 00 00 	movl   $0x0,0x5db8(%ecx)
  64f568:	00 00 00
  64f56b:	8b 98 78 0f 00 00    	mov    0xf78(%eax),%ebx
  64f571:	8b b0 08 16 00 00    	mov    0x1608(%eax),%esi
  64f577:	57                   	push   %edi
  64f578:	8b 7d 08             	mov    0x8(%ebp),%edi
  64f57b:	89 4c 24 10          	mov    %ecx,0x10(%esp)
  64f57f:	3b fb                	cmp    %ebx,%edi
  64f581:	0f 84 de 00 00 00    	je     0x64f665
  64f587:	57                   	push   %edi
  64f588:	53                   	push   %ebx
  64f589:	e8 a2 3a f8 ff       	call   0x5d3030
  64f58e:	89                   	.byte 0x89
  64f58f:	44                   	inc    %esp


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

005f5780 <.text+0x1f4780>:
  5f5780:	8b 44 24 04          	mov    0x4(%esp),%eax
  5f5784:	8b c8                	mov    %eax,%ecx
  5f5786:	c1 e9 10             	shr    $0x10,%ecx
  5f5789:	56                   	push   %esi
  5f578a:	85 c9                	test   %ecx,%ecx
  5f578c:	75 31                	jne    0x5f57bf
  5f578e:	0f b7 c0             	movzwl %ax,%eax
  5f5791:	8b f0                	mov    %eax,%esi
  5f5793:	69 f6 1c 03 00 00    	imul   $0x31c,%esi,%esi
  5f5799:	81 c6 c0 13 1c 02    	add    $0x21c13c0,%esi
  5f579f:	39 8e 54 01 00 00    	cmp    %ecx,0x154(%esi)
  5f57a5:	75 29                	jne    0x5f57d0
  5f57a7:	50                   	push   %eax
  5f57a8:	68 c8 50 c2 00       	push   $0xc250c8
  5f57ad:	e8 6e 49 e5 ff       	call   0x44a120
  5f57b2:	50                   	push   %eax
  5f57b3:	6a 00                	push   $0x0
  5f57b5:	e8 26 10 0c 00       	call   0x6b67e0
  5f57ba:	83 c4 10             	add    $0x10,%esp
  5f57bd:	eb 11                	jmp    0x5f57d0
  5f57bf:	68 50 b1 c4 00       	push   $0xc4b150
  5f57c4:	6a 00                	push   $0x0
  5f57c6:	e8 15 10 0c 00       	call   0x6b67e0
  5f57cb:	83 c4 08             	add    $0x8,%esp
  5f57ce:	33 f6                	xor    %esi,%esi
  5f57d0:	8b 96 54 01 00 00    	mov    0x154(%esi),%edx
  5f57d6:	83 ba a8 01 00 00 01 	cmpl   $0x1,0x1a8(%edx)
  5f57dd:	5e                   	pop    %esi
  5f57de:	75 13                	jne    0x5f57f3
  5f57e0:	0f b7 05 fa 72 4b 02 	movzwl 0x24b72fa,%eax
  5f57e7:	50                   	push   %eax
  5f57e8:	6a 00                	push   $0x0
  5f57ea:	e8 d1 b0 09 00       	call   0x6908c0
  5f57ef:	83 c4 08             	add    $0x8,%esp
  5f57f2:	c3                   	ret
  5f57f3:	0f b7 0d fc 72 4b 02 	movzwl 0x24b72fc,%ecx
  5f57fa:	51                   	push   %ecx
  5f57fb:	6a 00                	push   $0x0
  5f57fd:	e8 be b0 09 00       	call   0x6908c0
  5f5802:	83 c4 08             	add    $0x8,%esp
  5f5805:	c3                   	ret
  5f5806:	cc                   	int3
  5f5807:	cc                   	int3
  5f5808:	cc                   	int3
  5f5809:	cc                   	int3
  5f580a:	cc                   	int3
  5f580b:	cc                   	int3
  5f580c:	cc                   	int3
  5f580d:	cc                   	int3
  5f580e:	cc                   	int3
  5f580f:	cc                   	int3
  5f5810:	53                   	push   %ebx
  5f5811:	55                   	push   %ebp
  5f5812:	56                   	push   %esi
  5f5813:	8b f1                	mov    %ecx,%esi
  5f5815:	8b 4c 24 10          	mov    0x10(%esp),%ecx
  5f5819:	8b 41 08             	mov    0x8(%ecx),%eax
  5f581c:	8d 50 01             	lea    0x1(%eax),%edx
  5f581f:	33 db                	xor    %ebx,%ebx
  5f5821:	33 ed                	xor    %ebp,%ebp
  5f5823:	85 d2                	test   %edx,%edx
  5f5825:	0f 84 a8 00 00 00    	je     0x5f58d3
  5f582b:	57                   	push   %edi
  5f582c:	8d 64 24 00          	lea    0x0(%esp),%esp


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

0054ddb0 <.text+0x14cdb0>:
  54ddb0:	8b 44 24 04          	mov    0x4(%esp),%eax
  54ddb4:	8b c8                	mov    %eax,%ecx
  54ddb6:	c1 e9 10             	shr    $0x10,%ecx
  54ddb9:	56                   	push   %esi
  54ddba:	85 c9                	test   %ecx,%ecx
  54ddbc:	75 31                	jne    0x54ddef
  54ddbe:	0f b7 c0             	movzwl %ax,%eax
  54ddc1:	8b f0                	mov    %eax,%esi
  54ddc3:	69 f6 1c 03 00 00    	imul   $0x31c,%esi,%esi
  54ddc9:	81 c6 c0 13 1c 02    	add    $0x21c13c0,%esi
  54ddcf:	39 8e 54 01 00 00    	cmp    %ecx,0x154(%esi)
  54ddd5:	75 29                	jne    0x54de00
  54ddd7:	50                   	push   %eax
  54ddd8:	68 c8 50 c2 00       	push   $0xc250c8
  54dddd:	e8 3e c3 ef ff       	call   0x44a120
  54dde2:	50                   	push   %eax
  54dde3:	6a 00                	push   $0x0
  54dde5:	e8 f6 89 16 00       	call   0x6b67e0
  54ddea:	83 c4 10             	add    $0x10,%esp
  54dded:	eb 11                	jmp    0x54de00
  54ddef:	68 50 b1 c4 00       	push   $0xc4b150
  54ddf4:	6a 00                	push   $0x0
  54ddf6:	e8 e5 89 16 00       	call   0x6b67e0
  54ddfb:	83 c4 08             	add    $0x8,%esp
  54ddfe:	33 f6                	xor    %esi,%esi
  54de00:	6a 00                	push   $0x0
  54de02:	6a 00                	push   $0x0
  54de04:	e8 07 a3 f3 ff       	call   0x488110
  54de09:	50                   	push   %eax
  54de0a:	e8 e1 9e f2 ff       	call   0x477cf0
  54de0f:	50                   	push   %eax
  54de10:	e8 9b 28 04 00       	call   0x5906b0
  54de15:	b9 01 00 00 00       	mov    $0x1,%ecx
  54de1a:	83 c4 10             	add    $0x10,%esp
  54de1d:	39 48 64             	cmp    %ecx,0x64(%eax)
  54de20:	75 5b                	jne    0x54de7d
  54de22:	8b 40 60             	mov    0x60(%eax),%eax
  54de25:	2b c1                	sub    %ecx,%eax
  54de27:	74 35                	je     0x54de5e
  54de29:	83 e8 03             	sub    $0x3,%eax
  54de2c:	74 13                	je     0x54de41
  54de2e:	6a 00                	push   $0x0
  54de30:	68 04 d6 c3 00       	push   $0xc3d604
  54de35:	6a 00                	push   $0x0
  54de37:	e8 84 a3 09 00       	call   0x5e81c0
  54de3c:	83 c4 0c             	add    $0xc,%esp
  54de3f:	5e                   	pop    %esi
  54de40:	c3                   	ret
  54de41:	8b 96 54 01 00 00    	mov    0x154(%esi),%edx
  54de47:	68 c8 97 c3 00       	push   $0xc397c8
  54de4c:	6a 00                	push   $0x0
  54de4e:	89 8a ac 01 00 00    	mov    %ecx,0x1ac(%edx)
  54de54:	e8 17 9c 15 00       	call   0x6a7a70
  54de59:	83 c4 08             	add    $0x8,%esp
  54de5c:	5e                   	pop    %esi
  54de5d:	c3                   	ret
  54de5e:	8b 86 54 01 00 00    	mov    0x154(%esi),%eax
  54de64:	68 74 58 c2 00       	push   $0xc25874
  54de69:	6a 00                	push   $0x0
  54de6b:	c7 80 ac 01 00 00 00 	movl   $0x0,0x1ac(%eax)
  54de72:	00 00 00
  54de75:	e8 f6 9b 15 00       	call   0x6a7a70
  54de7a:	83 c4 08             	add    $0x8,%esp
  54de7d:	5e                   	pop    %esi
  54de7e:	c3                   	ret
  54de7f:	cc                   	int3
  54de80:	53                   	push   %ebx
  54de81:	8b 5c 24 08          	mov    0x8(%esp),%ebx
  54de85:	85 db                	test   %ebx,%ebx
  54de87:	74 78                	je     0x54df01
  54de89:	80 3b 00             	cmpb   $0x0,(%ebx)
  54de8c:	74 73                	je     0x54df01
  54de8e:	a1 d0 28 62 02       	mov    0x26228d0,%eax
  54de93:	56                   	push   %esi
  54de94:	33 f6                	xor    %esi,%esi
  54de96:	57                   	push   %edi
  54de97:	85 c0                	test   %eax,%eax
  54de99:	7e 34                	jle    0x54decf
  54de9b:	bf 90 1e 62 02       	mov    $0x2621e90,%edi
  54dea0:	53                   	push   %ebx
  54dea1:	57                   	push   %edi
  54dea2:	e8 19 f0 0c 00       	call   0x61cec0
  54dea7:	83 c4 08             	add    $0x8,%esp
  54deaa:	85 c0                	test   %eax,%eax
  54deac:	74 1b                	je     0x54dec9
  54deae:	a1 d0 28 62 02       	mov    0x26228d0,%eax
  54deb3:	46                   	inc    %esi
  54deb4:	81 c7 48 01 00 00    	add    $0x148,%edi
  54deba:	3b f0                	cmp    %eax,%esi
  54debc:	7c e2                	jl     0x54dea0
  54debe:	83 fe 08             	cmp    $0x8,%esi
  54dec1:	75 0c                	jne    0x54decf
  54dec3:	5f                   	pop    %edi
  54dec4:	5e                   	pop    %esi
  54dec5:	33 c0                	xor    %eax,%eax
  54dec7:	5b                   	pop    %ebx
  54dec8:	c3                   	ret
  54dec9:	8b c7                	mov    %edi,%eax
  54decb:	5f                   	pop    %edi
  54decc:	5e                   	pop    %esi
  54decd:	5b                   	pop    %ebx
  54dece:	c3                   	ret
  54decf:	f3 0f 10 05 24 dd bf 	movss  0xbfdd24,%xmm0
  54ded6:	00
  54ded7:	8b f0                	mov    %eax,%esi
  54ded9:	69 f6 48 01 00 00    	imul   $0x148,%esi,%esi
  54dedf:	51                   	push   %ecx
  54dee0:	f3 0f 11 04 24       	movss  %xmm0,(%esp)
  54dee5:	81 c6 90 1e 62 02    	add    $0x2621e90,%esi
  54deeb:	40                   	inc    %eax
  54deec:	53                   	push   %ebx
  54deed:	56                   	push   %esi
  54deee:	a3 d0 28 62 02       	mov    %eax,0x26228d0
  54def3:	e8 e8 7d fd ff       	call   0x525ce0
  54def8:	83 c4 0c             	add    $0xc,%esp
  54defb:	5f                   	pop    %edi
  54defc:	8b c6                	mov    %esi,%eax
  54defe:	5e                   	pop    %esi
  54deff:	5b                   	pop    %ebx


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

005a0e60 <.text+0x19fe60>:
  5a0e60:	8b 44 24 04          	mov    0x4(%esp),%eax
  5a0e64:	8b c8                	mov    %eax,%ecx
  5a0e66:	c1 e9 10             	shr    $0x10,%ecx
  5a0e69:	56                   	push   %esi
  5a0e6a:	85 c9                	test   %ecx,%ecx
  5a0e6c:	75 31                	jne    0x5a0e9f
  5a0e6e:	0f b7 c0             	movzwl %ax,%eax
  5a0e71:	8b f0                	mov    %eax,%esi
  5a0e73:	69 f6 1c 03 00 00    	imul   $0x31c,%esi,%esi
  5a0e79:	81 c6 c0 13 1c 02    	add    $0x21c13c0,%esi
  5a0e7f:	39 8e 54 01 00 00    	cmp    %ecx,0x154(%esi)
  5a0e85:	75 29                	jne    0x5a0eb0
  5a0e87:	50                   	push   %eax
  5a0e88:	68 c8 50 c2 00       	push   $0xc250c8
  5a0e8d:	e8 8e 92 ea ff       	call   0x44a120
  5a0e92:	50                   	push   %eax
  5a0e93:	6a 00                	push   $0x0
  5a0e95:	e8 46 59 11 00       	call   0x6b67e0
  5a0e9a:	83 c4 10             	add    $0x10,%esp
  5a0e9d:	eb 11                	jmp    0x5a0eb0
  5a0e9f:	68 50 b1 c4 00       	push   $0xc4b150
  5a0ea4:	6a 00                	push   $0x0
  5a0ea6:	e8 35 59 11 00       	call   0x6b67e0
  5a0eab:	83 c4 08             	add    $0x8,%esp
  5a0eae:	33 f6                	xor    %esi,%esi
  5a0eb0:	6a 00                	push   $0x0
  5a0eb2:	6a 00                	push   $0x0
  5a0eb4:	e8 57 72 ee ff       	call   0x488110
  5a0eb9:	50                   	push   %eax
  5a0eba:	e8 31 6e ed ff       	call   0x477cf0
  5a0ebf:	50                   	push   %eax
  5a0ec0:	e8 eb f7 fe ff       	call   0x5906b0
  5a0ec5:	83 c4 10             	add    $0x10,%esp
  5a0ec8:	83 78 64 02          	cmpl   $0x2,0x64(%eax)
  5a0ecc:	75 40                	jne    0x5a0f0e
  5a0ece:	8b 40 60             	mov    0x60(%eax),%eax
  5a0ed1:	83 e8 02             	sub    $0x2,%eax
  5a0ed4:	74 28                	je     0x5a0efe
  5a0ed6:	48                   	dec    %eax
  5a0ed7:	74 13                	je     0x5a0eec
  5a0ed9:	6a 00                	push   $0x0
  5a0edb:	68 c8 cf bd 00       	push   $0xbdcfc8
  5a0ee0:	6a 00                	push   $0x0
  5a0ee2:	e8 d9 72 04 00       	call   0x5e81c0
  5a0ee7:	83 c4 0c             	add    $0xc,%esp
  5a0eea:	5e                   	pop    %esi
  5a0eeb:	c3                   	ret
  5a0eec:	8b 96 54 01 00 00    	mov    0x154(%esi),%edx
  5a0ef2:	c7 82 a8 01 00 00 01 	movl   $0x1,0x1a8(%edx)
  5a0ef9:	00 00 00
  5a0efc:	5e                   	pop    %esi
  5a0efd:	c3                   	ret
  5a0efe:	8b 86 54 01 00 00    	mov    0x154(%esi),%eax
  5a0f04:	c7 80 a8 01 00 00 00 	movl   $0x0,0x1a8(%eax)
  5a0f0b:	00 00 00
  5a0f0e:	5e                   	pop    %esi
  5a0f0f:	c3                   	ret
  5a0f10:	8b 44 24 04          	mov    0x4(%esp),%eax
  5a0f14:	85 c0                	test   %eax,%eax
  5a0f16:	7f 05                	jg     0x5a0f1d
  5a0f18:	b8 fa 00 00 00       	mov    $0xfa,%eax
  5a0f1d:	6b c0 74             	imul   $0x74,%eax,%eax
  5a0f20:	68 4c 4d c4 00       	push   $0xc44d4c
  5a0f25:	50                   	push   %eax
  5a0f26:	e8 05 88 0d 00       	call   0x679730
  5a0f2b:	83 c4 08             	add    $0x8,%esp
  5a0f2e:	a3 b8 5b be 02       	mov    %eax,0x2be5bb8
  5a0f33:	c3                   	ret
  5a0f34:	cc                   	int3
  5a0f35:	cc                   	int3
  5a0f36:	cc                   	int3
  5a0f37:	cc                   	int3
  5a0f38:	cc                   	int3
  5a0f39:	cc                   	int3
  5a0f3a:	cc                   	int3
  5a0f3b:	cc                   	int3
  5a0f3c:	cc                   	int3
  5a0f3d:	cc                   	int3
  5a0f3e:	cc                   	int3
  5a0f3f:	cc                   	int3
  5a0f40:	8b 44 24 04          	mov    0x4(%esp),%eax
  5a0f44:	50                   	push   %eax
  5a0f45:	e8 76 bb 08 00       	call   0x62cac0
  5a0f4a:	8b 48 1c             	mov    0x1c(%eax),%ecx
  5a0f4d:	8b 54 24 0c          	mov    0xc(%esp),%edx
  5a0f51:	8b 04 91             	mov    (%ecx,%edx,4),%eax
  5a0f54:	d9 80 ac 00 00 00    	flds   0xac(%eax)
  5a0f5a:	8b 4c 24 10          	mov    0x10(%esp),%ecx
  5a0f5e:	d9 19                	fstps  (%ecx)
  5a0f60:	83 c4 04             	add    $0x4,%esp
  5a0f63:	d9 80 b0 00 00 00    	flds   0xb0(%eax)
  5a0f69:	d9 59 04             	fstps  0x4(%ecx)
  5a0f6c:	d9 80 b4 00 00 00    	flds   0xb4(%eax)
  5a0f72:	d9 59 08             	fstps  0x8(%ecx)
  5a0f75:	c3                   	ret
  5a0f76:	cc                   	int3
  5a0f77:	cc                   	int3
  5a0f78:	cc                   	int3
  5a0f79:	cc                   	int3
  5a0f7a:	cc                   	int3
  5a0f7b:	cc                   	int3
  5a0f7c:	cc                   	int3
  5a0f7d:	cc                   	int3
  5a0f7e:	cc                   	int3
  5a0f7f:	cc                   	int3
  5a0f80:	83 ec 6c             	sub    $0x6c,%esp
  5a0f83:	56                   	push   %esi
  5a0f84:	8b 74 24 74          	mov    0x74(%esp),%esi
  5a0f88:	57                   	push   %edi
  5a0f89:	8d 44 24 08          	lea    0x8(%esp),%eax
  5a0f8d:	50                   	push   %eax
  5a0f8e:	8d                   	.byte 0x8d
  5a0f8f:	be                   	.byte 0xbe


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

006913dc <.text+0x2903dc>:
  6913dc:	68 90 3d 60 02       	push   $0x2603d90
  6913e1:	68 c0 9d 40 00       	push   $0x409dc0
  6913e6:	68 5c 70 bc 00       	push   $0xbc705c
  6913eb:	e8 b0 ae e4 ff       	call   0x4dc2a0


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

0088d130 <.text+0x48c130>:
  88d130:	68 cc c6 5b 02       	push   $0x25bc6cc
  88d135:	68 70 ea 49 00       	push   $0x49ea70
  88d13a:	68 d8 f4 be 00       	push   $0xbef4d8
  88d13f:	e8 5c f1 c4 ff       	call   0x4dc2a0


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

00409dc0 <.text+0x8dc0>:
  409dc0:	6a 04                	push   $0x4
  409dc2:	e8 79 09 19 00       	call   0x59a740
  409dc7:	8b 08                	mov    (%eax),%ecx
  409dc9:	83 c4 04             	add    $0x4,%esp
  409dcc:	83 bc 88 84 00 00 00 	cmpl   $0x3,0x84(%eax,%ecx,4)
  409dd3:	03
  409dd4:	7c 44                	jl     0x409e1a
  409dd6:	e8 25 2e 19 00       	call   0x59cc00
  409ddb:	6a 04                	push   $0x4
  409ddd:	e8 5e 09 19 00       	call   0x59a740
  409de2:	8b 08                	mov    (%eax),%ecx
  409de4:	83 c4 04             	add    $0x4,%esp
  409de7:	83 bc 88 84 00 00 00 	cmpl   $0x1,0x84(%eax,%ecx,4)
  409dee:	01
  409def:	7e 0c                	jle    0x409dfd
  409df1:	8b 94 88 a4 00 00 00 	mov    0xa4(%eax,%ecx,4),%edx
  409df8:	8b 42 04             	mov    0x4(%edx),%eax
  409dfb:	eb 05                	jmp    0x409e02
  409dfd:	b8 6c 9a c5 00       	mov    $0xc59a6c,%eax
  409e02:	50                   	push   %eax
  409e03:	e8 78 9e 26 00       	call   0x673c80
  409e08:	83 c4 04             	add    $0x4,%esp
  409e0b:	85 c0                	test   %eax,%eax
  409e0d:	74 0b                	je     0x409e1a
  409e0f:	6a 01                	push   $0x1
  409e11:	50                   	push   %eax
  409e12:	e8 e9 eb 0d 00       	call   0x4e8a00
  409e17:	83 c4 08             	add    $0x8,%esp
  409e1a:	c3                   	ret


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

0049ea70 <.text+0x9da70>:
  49ea70:	81 ec 80 00 00 00    	sub    $0x80,%esp
  49ea76:	6a 04                	push   $0x4
  49ea78:	e8 c3 bc 0f 00       	call   0x59a740
  49ea7d:	8b 08                	mov    (%eax),%ecx
  49ea7f:	83 c4 04             	add    $0x4,%esp
  49ea82:	83 bc 88 84 00 00 00 	cmpl   $0x2,0x84(%eax,%ecx,4)
  49ea89:	02
  49ea8a:	0f 85 92 00 00 00    	jne    0x49eb22
  49ea90:	6a 04                	push   $0x4
  49ea92:	e8 a9 bc 0f 00       	call   0x59a740
  49ea97:	8b 08                	mov    (%eax),%ecx
  49ea99:	83 c4 04             	add    $0x4,%esp
  49ea9c:	83 bc 88 84 00 00 00 	cmpl   $0x1,0x84(%eax,%ecx,4)
  49eaa3:	01
  49eaa4:	7e 0c                	jle    0x49eab2
  49eaa6:	8b 94 88 a4 00 00 00 	mov    0xa4(%eax,%ecx,4),%edx
  49eaad:	8b 42 04             	mov    0x4(%edx),%eax
  49eab0:	eb 05                	jmp    0x49eab7
  49eab2:	b8 6c 9a c5 00       	mov    $0xc59a6c,%eax
  49eab7:	56                   	push   %esi
  49eab8:	68 80 00 00 00       	push   $0x80
  49eabd:	50                   	push   %eax
  49eabe:	8d 44 24 0c          	lea    0xc(%esp),%eax
  49eac2:	50                   	push   %eax
  49eac3:	e8 48 65 1b 00       	call   0x655010
  49eac8:	68 00 97 c0 00       	push   $0xc09700
  49eacd:	8d 4c 24 14          	lea    0x14(%esp),%ecx
  49ead1:	68 80 00 00 00       	push   $0x80
  49ead6:	51                   	push   %ecx
  49ead7:	e8 34 78 13 00       	call   0x5d6310
  49eadc:	8b 15 e4 1e 9c 02    	mov    0x29c1ee4,%edx
  49eae2:	52                   	push   %edx
  49eae3:	e8 08 4c 12 00       	call   0x5c36f0
  49eae8:	50                   	push   %eax
  49eae9:	8d 44 24 24          	lea    0x24(%esp),%eax
  49eaed:	68 b0 71 be 00       	push   $0xbe71b0
  49eaf2:	50                   	push   %eax
  49eaf3:	e8 a8 26 f9 ff       	call   0x4311a0
  49eaf8:	8b f0                	mov    %eax,%esi
  49eafa:	83 c4 28             	add    $0x28,%esp
  49eafd:	85 f6                	test   %esi,%esi
  49eaff:	74 20                	je     0x49eb21
  49eb01:	68 e0 17 c2 00       	push   $0xc217e0
  49eb06:	56                   	push   %esi
  49eb07:	e8 04 e0 19 00       	call   0x63cb10
  49eb0c:	56                   	push   %esi
  49eb0d:	e8 4e 53 15 00       	call   0x5f3e60
  49eb12:	56                   	push   %esi
  49eb13:	e8 98 05 03 00       	call   0x4cf0b0
  49eb18:	56                   	push   %esi
  49eb19:	e8 42 da 1a 00       	call   0x64c560
  49eb1e:	83 c4 14             	add    $0x14,%esp
  49eb21:	5e                   	pop    %esi
  49eb22:	81 c4 80 00 00 00    	add    $0x80,%esp
  49eb28:	c3                   	ret
  49eb29:	cc                   	int3
  49eb2a:	cc                   	int3
  49eb2b:	cc                   	int3
  49eb2c:	cc                   	int3
  49eb2d:	cc                   	int3
  49eb2e:	cc                   	int3
  49eb2f:	cc                   	int3
  49eb30:	56                   	push   %esi
  49eb31:	8b                   	.byte 0x8b
  49eb32:	74 24                	je     0x49eb58


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

005f3e60 <.text+0x1f2e60>:
  5f3e60:	8d 44 24 04          	lea    0x4(%esp),%eax
  5f3e64:	50                   	push   %eax
  5f3e65:	68 40 df 88 00       	push   $0x88df40
  5f3e6a:	e8 f1 b4 ff ff       	call   0x5ef360
  5f3e6f:	83 c4 08             	add    $0x8,%esp
  5f3e72:	c3                   	ret


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

0088df40 <.text+0x48cf40>:
  88df40:	56                   	push   %esi
  88df41:	8b 74 24 08          	mov    0x8(%esp),%esi
  88df45:	68 34 d7 bf 00       	push   $0xbfd734
  88df4a:	56                   	push   %esi
  88df4b:	e8 90 51 c6 ff       	call   0x4f30e0
  88df50:	83 c4 04             	add    $0x4,%esp
  88df53:	50                   	push   %eax
  88df54:	e8 67 ef d8 ff       	call   0x61cec0
  88df59:	83 c4 08             	add    $0x8,%esp
  88df5c:	85 c0                	test   %eax,%eax
  88df5e:	74 37                	je     0x88df97
  88df60:	56                   	push   %esi
  88df61:	e8 3a b2 dd ff       	call   0x6691a0
  88df66:	83 c4 04             	add    $0x4,%esp
  88df69:	a8 01                	test   $0x1,%al
  88df6b:	74 2a                	je     0x88df97
  88df6d:	8b 44 24 0c          	mov    0xc(%esp),%eax
  88df71:	57                   	push   %edi
  88df72:	8b 38                	mov    (%eax),%edi
  88df74:	56                   	push   %esi
  88df75:	e8 36 e6 ba ff       	call   0x43c5b0
  88df7a:	83 c4 04             	add    $0x4,%esp
  88df7d:	50                   	push   %eax
  88df7e:	56                   	push   %esi
  88df7f:	e8 5c 51 c6 ff       	call   0x4f30e0
  88df84:	83 c4 04             	add    $0x4,%esp
  88df87:	50                   	push   %eax
  88df88:	68 c8 90 c2 00       	push   $0xc290c8
  88df8d:	57                   	push   %edi
  88df8e:	e8 7d eb da ff       	call   0x63cb10
  88df93:	83 c4 10             	add    $0x10,%esp
  88df96:	5f                   	pop    %edi
  88df97:	5e                   	pop    %esi
  88df98:	c3                   	ret
  88df99:	cc                   	int3
  88df9a:	cc                   	int3


/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     file format pei-i386


Disassembly of section .text:

004e8a00 <.text+0xe7a00>:
  4e8a00:	8b 44 24 08          	mov    0x8(%esp),%eax
  4e8a04:	b9 f0 40 02 00       	mov    $0x240f0,%ecx
  4e8a09:	a9 00 00 02 00       	test   $0x20000,%eax
  4e8a0e:	74 0e                	je     0x4e8a1e
  4e8a10:	80 3d 58 ff a4 02 00 	cmpb   $0x0,0x2a4ff58
  4e8a17:	74 05                	je     0x4e8a1e
  4e8a19:	b9 f0 40 00 00       	mov    $0x40f0,%ecx
  4e8a1e:	85 c8                	test   %ecx,%eax
  4e8a20:	75 07                	jne    0x4e8a29
  4e8a22:	8b 4c 24 04          	mov    0x4(%esp),%ecx
  4e8a26:	09 41 0c             	or     %eax,0xc(%ecx)
  4e8a29:	c3                   	ret
