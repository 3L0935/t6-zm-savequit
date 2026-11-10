
/home/elo/HDD/jeux/Plutonium/drive_c/users/elo/AppData/Local/Plutonium/games/t6zm.exe:     format de fichier pei-i386


Déassemblage de la section .text :

0084c550 <.text+0x44b550>:
  84c550:	83 ec 24             	sub    esp,0x24
  84c553:	8d 04 24             	lea    eax,[esp]
  84c556:	50                   	push   eax
  84c557:	6a 00                	push   0x0
  84c559:	6a 00                	push   0x0
  84c55b:	e8 a0 eb c6 ff       	call   0x4bb100
  84c560:	f3 0f 10 1d 74 17 c8 	movss  xmm3,DWORD PTR ds:0xc81774
  84c567:	00 
  84c568:	f3 0f 58 5c 24 14    	addss  xmm3,DWORD PTR [esp+0x14]
  84c56e:	f3 0f 10 05 7c 17 c8 	movss  xmm0,DWORD PTR ds:0xc8177c
  84c575:	00 
  84c576:	f3 0f 58 44 24 10    	addss  xmm0,DWORD PTR [esp+0x10]
  84c57c:	f3 0f 10 0d 6c 17 c8 	movss  xmm1,DWORD PTR ds:0xc8176c
  84c583:	00 
  84c584:	f3 0f 10 15 70 17 c8 	movss  xmm2,DWORD PTR ds:0xc81770
  84c58b:	00 
  84c58c:	f3 0f 58 4c 24 0c    	addss  xmm1,DWORD PTR [esp+0xc]
  84c592:	f3 0f 58 54 24 10    	addss  xmm2,DWORD PTR [esp+0x10]
  84c598:	f3 0f 11 5c 24 2c    	movss  DWORD PTR [esp+0x2c],xmm3
  84c59e:	f3 0f 10 1d 78 17 c8 	movss  xmm3,DWORD PTR ds:0xc81778
  84c5a5:	00 
  84c5a6:	f3 0f 58 5c 24 0c    	addss  xmm3,DWORD PTR [esp+0xc]
  84c5ac:	f3 0f 11 44 24 1c    	movss  DWORD PTR [esp+0x1c],xmm0
  84c5b2:	f3 0f 10 05 80 17 c8 	movss  xmm0,DWORD PTR ds:0xc81780
  84c5b9:	00 
  84c5ba:	f3 0f 58 44 24 14    	addss  xmm0,DWORD PTR [esp+0x14]
  84c5c0:	8d 4c 24 18          	lea    ecx,[esp+0x18]
  84c5c4:	8d 54 24 24          	lea    edx,[esp+0x24]
  84c5c8:	f3 0f 11 4c 24 24    	movss  DWORD PTR [esp+0x24],xmm1
  84c5ce:	f3 0f 11 54 24 28    	movss  DWORD PTR [esp+0x28],xmm2
  84c5d4:	f3 0f 11 5c 24 18    	movss  DWORD PTR [esp+0x18],xmm3
  84c5da:	f3 0f 11 44 24 20    	movss  DWORD PTR [esp+0x20],xmm0
  84c5e0:	e8 db fe ff ff       	call   0x84c4c0
  84c5e5:	83 c4 30             	add    esp,0x30
  84c5e8:	c3                   	ret
