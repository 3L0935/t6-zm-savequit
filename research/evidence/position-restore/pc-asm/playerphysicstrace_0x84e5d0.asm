
/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     format de fichier pei-i386


Déassemblage de la section .text :

0084e5d0 <.text+0x44d5d0>:
  84e5d0:	55                   	push   ebp
  84e5d1:	8b ec                	mov    ebp,esp
  84e5d3:	83 e4 f0             	and    esp,0xfffffff0
  84e5d6:	81 ec 90 00 00 00    	sub    esp,0x90
  84e5dc:	8d 44 24 10          	lea    eax,[esp+0x10]
  84e5e0:	50                   	push   eax
  84e5e1:	6a 00                	push   0x0
  84e5e3:	0f 57 c0             	xorps  xmm0,xmm0
  84e5e6:	6a 00                	push   0x0
  84e5e8:	0f 29 44 24 5c       	movaps XMMWORD PTR [esp+0x5c],xmm0
  84e5ed:	e8 0e cb c6 ff       	call   0x4bb100
  84e5f2:	8d 4c 24 10          	lea    ecx,[esp+0x10]
  84e5f6:	51                   	push   ecx
  84e5f7:	6a 01                	push   0x1
  84e5f9:	6a 00                	push   0x0
  84e5fb:	e8 00 cb c6 ff       	call   0x4bb100
  84e600:	83 c4 18             	add    esp,0x18
  84e603:	8d 4c 24 28          	lea    ecx,[esp+0x28]
  84e607:	e8 e4 d8 e2 ff       	call   0x67bef0
  84e60c:	8d 54 24 28          	lea    edx,[esp+0x28]
  84e610:	52                   	push   edx
  84e611:	68 11 00 82 00       	push   0x820011
  84e616:	68 ff 03 00 00       	push   0x3ff
  84e61b:	8d 44 24 10          	lea    eax,[esp+0x10]
  84e61f:	50                   	push   eax
  84e620:	68 78 17 c8 00       	push   0xc81778
  84e625:	68 6c 17 c8 00       	push   0xc8176c
  84e62a:	8d 4c 24 28          	lea    ecx,[esp+0x28]
  84e62e:	51                   	push   ecx
  84e62f:	8d 54 24 6c          	lea    edx,[esp+0x6c]
  84e633:	52                   	push   edx
  84e634:	e8 a7 bf ea ff       	call   0x6fa5e0
  84e639:	f3 0f 10 84 24 80 00 	movss  xmm0,DWORD PTR [esp+0x80]
  84e640:	00 00 
  84e642:	f3 0f 10 54 24 24    	movss  xmm2,DWORD PTR [esp+0x24]
  84e648:	f3 0f 5c 54 24 30    	subss  xmm2,DWORD PTR [esp+0x30]
  84e64e:	f3 0f 59 d0          	mulss  xmm2,xmm0
  84e652:	f3 0f 58 54 24 30    	addss  xmm2,DWORD PTR [esp+0x30]
  84e658:	f3 0f 11 54 24 3c    	movss  DWORD PTR [esp+0x3c],xmm2
  84e65e:	f3 0f 10 54 24 28    	movss  xmm2,DWORD PTR [esp+0x28]
  84e664:	f3 0f 5c 54 24 34    	subss  xmm2,DWORD PTR [esp+0x34]
  84e66a:	f3 0f 59 d0          	mulss  xmm2,xmm0
  84e66e:	f3 0f 58 54 24 34    	addss  xmm2,DWORD PTR [esp+0x34]
  84e674:	f3 0f 11 54 24 40    	movss  DWORD PTR [esp+0x40],xmm2
  84e67a:	f3 0f 10 54 24 2c    	movss  xmm2,DWORD PTR [esp+0x2c]
  84e680:	f3 0f 5c 54 24 38    	subss  xmm2,DWORD PTR [esp+0x38]
  84e686:	8d 44 24 3c          	lea    eax,[esp+0x3c]
  84e68a:	50                   	push   eax
  84e68b:	f3 0f 59 d0          	mulss  xmm2,xmm0
  84e68f:	f3 0f 58 54 24 3c    	addss  xmm2,DWORD PTR [esp+0x3c]
  84e695:	6a 00                	push   0x0
  84e697:	f3 0f 11 54 24 4c    	movss  DWORD PTR [esp+0x4c],xmm2
  84e69d:	e8 5e c4 ca ff       	call   0x4fab00
  84e6a2:	83 c4 28             	add    esp,0x28
  84e6a5:	8b e5                	mov    esp,ebp
  84e6a7:	5d                   	pop    ebp
  84e6a8:	c3                   	ret
