
/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

0037b254 <CG_ExtractTransPlayerState(playerState_s*, transPlayerState_t*)>:
  37b254: d10043ff     	sub	sp, sp, #0x10
  37b258: b9000fe0     	str	w0, [sp, #0xc]
  37b25c: b9000be1     	str	w1, [sp, #0x8]
  37b260: b9400fe0     	ldr	w0, [sp, #0xc]
  37b264: b9401801     	ldr	w1, [x0, #0x18]
  37b268: b9400be0     	ldr	w0, [sp, #0x8]
  37b26c: b9000001     	str	w1, [x0]
  37b270: b9400fe0     	ldr	w0, [sp, #0xc]
  37b274: b9422801     	ldr	w1, [x0, #0x228]
  37b278: b9400be0     	ldr	w0, [sp, #0x8]
  37b27c: b9000401     	str	w1, [x0, #0x4]
  37b280: b9400fe0     	ldr	w0, [sp, #0xc]
  37b284: 79c2b001     	ldrsh	w1, [x0, #0x158]
  37b288: b9400be0     	ldr	w0, [sp, #0x8]
  37b28c: 79001001     	strh	w1, [x0, #0x8]
  37b290: b9400fe0     	ldr	w0, [sp, #0xc]
  37b294: 11057000     	add	w0, w0, #0x15c
  37b298: 2a0003e1     	mov	w1, w0
  37b29c: b9400be0     	ldr	w0, [sp, #0x8]
  37b2a0: 11003000     	add	w0, w0, #0xc
  37b2a4: 2a0003e0     	mov	w0, w0
  37b2a8: f9400021     	ldr	x1, [x1]
  37b2ac: f9000001     	str	x1, [x0]
  37b2b0: b9400fe0     	ldr	w0, [sp, #0xc]
  37b2b4: 11057000     	add	w0, w0, #0x15c
  37b2b8: 2a0003e0     	mov	w0, w0
  37b2bc: 11002000     	add	w0, w0, #0x8
  37b2c0: 2a0003e1     	mov	w1, w0
  37b2c4: b9400be0     	ldr	w0, [sp, #0x8]
  37b2c8: 11003000     	add	w0, w0, #0xc
  37b2cc: 2a0003e0     	mov	w0, w0
  37b2d0: 11002000     	add	w0, w0, #0x8
  37b2d4: 2a0003e0     	mov	w0, w0
  37b2d8: f9400021     	ldr	x1, [x1]
  37b2dc: f9000001     	str	x1, [x0]
  37b2e0: b9400fe0     	ldr	w0, [sp, #0xc]
  37b2e4: 79c2f801     	ldrsh	w1, [x0, #0x17c]
  37b2e8: b9400be0     	ldr	w0, [sp, #0x8]
  37b2ec: 79003801     	strh	w1, [x0, #0x1c]
  37b2f0: b9400fe0     	ldr	w0, [sp, #0xc]
  37b2f4: 11060000     	add	w0, w0, #0x180
  37b2f8: 2a0003e1     	mov	w1, w0
  37b2fc: b9400be0     	ldr	w0, [sp, #0x8]
  37b300: 11008000     	add	w0, w0, #0x20
  37b304: 2a0003e0     	mov	w0, w0
  37b308: f9400021     	ldr	x1, [x1]
  37b30c: f9000001     	str	x1, [x0]
  37b310: b9400fe0     	ldr	w0, [sp, #0xc]
  37b314: 11060000     	add	w0, w0, #0x180
  37b318: 2a0003e0     	mov	w0, w0
  37b31c: 11002000     	add	w0, w0, #0x8
  37b320: 2a0003e1     	mov	w1, w0
  37b324: b9400be0     	ldr	w0, [sp, #0x8]
  37b328: 11008000     	add	w0, w0, #0x20
  37b32c: 2a0003e0     	mov	w0, w0
  37b330: 11002000     	add	w0, w0, #0x8
  37b334: 2a0003e0     	mov	w0, w0
  37b338: f9400021     	ldr	x1, [x1]
  37b33c: f9000001     	str	x1, [x0]
  37b340: d503201f     	nop
  37b344: 910043ff     	add	sp, sp, #0x10
  37b348: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

0037e028 <CG_SavePlayerState()>:
  37e028: a9be7bfd     	stp	x29, x30, [sp, #-0x20]!
  37e02c: 910003fd     	mov	x29, sp
  37e030: d000ac20     	adrp	x0, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  37e034: b9461000     	ldr	w0, [x0, #0x610]
  37e038: b9400000     	ldr	w0, [x0]
  37e03c: b9001fe0     	str	w0, [sp, #0x1c]
  37e040: d000ac20     	adrp	x0, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  37e044: b9461000     	ldr	w0, [x0, #0x610]
  37e048: b9400001     	ldr	w1, [x0]
  37e04c: d000ac20     	adrp	x0, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  37e050: b9461000     	ldr	w0, [x0, #0x610]
  37e054: b9400000     	ldr	w0, [x0]
  37e058: 91412021     	add	x1, x1, #0x48, lsl #12  // =0x48000
  37e05c: b940a821     	ldr	w1, [x1, #0xa8]
  37e060: 91420000     	add	x0, x0, #0x80, lsl #12  // =0x80000
  37e064: b90b6001     	str	w1, [x0, #0xb60]
  37e068: b9401fe0     	ldr	w0, [sp, #0x1c]
  37e06c: 91412000     	add	x0, x0, #0x48, lsl #12  // =0x48000
  37e070: bd40d01f     	ldr	s31, [x0, #0xd0]
  37e074: b9401fe0     	ldr	w0, [sp, #0x1c]
  37e078: 91420000     	add	x0, x0, #0x80, lsl #12  // =0x80000
  37e07c: bd0b641f     	str	s31, [x0, #0xb64]
  37e080: b9401fe0     	ldr	w0, [sp, #0x1c]
  37e084: 91412000     	add	x0, x0, #0x48, lsl #12  // =0x48000
  37e088: bd40d41f     	ldr	s31, [x0, #0xd4]
  37e08c: b9401fe0     	ldr	w0, [sp, #0x1c]
  37e090: 91420000     	add	x0, x0, #0x80, lsl #12  // =0x80000
  37e094: bd0b681f     	str	s31, [x0, #0xb68]
  37e098: b9401fe0     	ldr	w0, [sp, #0x1c]
  37e09c: 91412000     	add	x0, x0, #0x48, lsl #12  // =0x48000
  37e0a0: bd40d81f     	ldr	s31, [x0, #0xd8]
  37e0a4: b9401fe0     	ldr	w0, [sp, #0x1c]
  37e0a8: 91420000     	add	x0, x0, #0x80, lsl #12  // =0x80000
  37e0ac: bd0b6c1f     	str	s31, [x0, #0xb6c]
  37e0b0: b9401fe0     	ldr	w0, [sp, #0x1c]
  37e0b4: 91412000     	add	x0, x0, #0x48, lsl #12  // =0x48000
  37e0b8: bd42a01f     	ldr	s31, [x0, #0x2a0]
  37e0bc: b9401fe0     	ldr	w0, [sp, #0x1c]
  37e0c0: 91420000     	add	x0, x0, #0x80, lsl #12  // =0x80000
  37e0c4: bd0b701f     	str	s31, [x0, #0xb70]
  37e0c8: b9401fe0     	ldr	w0, [sp, #0x1c]
  37e0cc: 91412000     	add	x0, x0, #0x48, lsl #12  // =0x48000
  37e0d0: bd42a41f     	ldr	s31, [x0, #0x2a4]
  37e0d4: b9401fe0     	ldr	w0, [sp, #0x1c]
  37e0d8: 91420000     	add	x0, x0, #0x80, lsl #12  // =0x80000
  37e0dc: bd0b741f     	str	s31, [x0, #0xb74]
  37e0e0: b9401fe0     	ldr	w0, [sp, #0x1c]
  37e0e4: 91412000     	add	x0, x0, #0x48, lsl #12  // =0x48000
  37e0e8: bd42a81f     	ldr	s31, [x0, #0x2a8]
  37e0ec: b9401fe0     	ldr	w0, [sp, #0x1c]
  37e0f0: 91420000     	add	x0, x0, #0x80, lsl #12  // =0x80000
  37e0f4: bd0b781f     	str	s31, [x0, #0xb78]
  37e0f8: b9401fe1     	ldr	w1, [sp, #0x1c]
  37e0fc: 52901500     	mov	w0, #0x80a8             // =32936
  37e100: 72a00080     	movk	w0, #0x4, lsl #16
  37e104: 0b000020     	add	w0, w1, w0
  37e108: 2a0003e2     	mov	w2, w0
  37e10c: b9401fe1     	ldr	w1, [sp, #0x1c]
  37e110: 52816f80     	mov	w0, #0xb7c              // =2940
  37e114: 72a00100     	movk	w0, #0x8, lsl #16
  37e118: 0b000020     	add	w0, w1, w0
  37e11c: 2a0003e0     	mov	w0, w0
  37e120: 2a0003e1     	mov	w1, w0
  37e124: 2a0203e0     	mov	w0, w2
  37e128: 97fff44b     	bl	0x37b254 <CG_ExtractTransPlayerState(playerState_s*, transPlayerState_t*)>
  37e12c: d503201f     	nop
  37e130: a8c27bfd     	ldp	x29, x30, [sp], #0x20
  37e134: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

004b65c0 <ReadEntity(gentity_t*, SaveGame*)>:
  4b65c0: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  4b65c4: 910003fd     	mov	x29, sp
  4b65c8: b9001fe0     	str	w0, [sp, #0x1c]
  4b65cc: b9001be1     	str	w1, [sp, #0x18]
  4b65d0: b9401be0     	ldr	w0, [sp, #0x18]
  4b65d4: 11120000     	add	w0, w0, #0x480
  4b65d8: b9002be0     	str	w0, [sp, #0x28]
  4b65dc: b9402be3     	ldr	w3, [sp, #0x28]
  4b65e0: 52806382     	mov	w2, #0x31c              // =796
  4b65e4: b9401fe1     	ldr	w1, [sp, #0x1c]
  4b65e8: d000a220     	adrp	x0, 0x18fc000 <LUI_UIElementMethods_S7INIT_fallback+0x3e8>
  4b65ec: b947cc00     	ldr	w0, [x0, #0x7cc]
  4b65f0: 940a5036     	bl	0x74a6c8 <G_ReadStruct(saveField_t*, unsigned char*, int, MemoryFile*)>
  4b65f4: b9401fe0     	ldr	w0, [sp, #0x1c]
  4b65f8: b9430800     	ldr	w0, [x0, #0x308]
  4b65fc: 7100001f     	cmp	w0, #0x0
  4b6600: 540000e0     	b.eq	0x4b661c <ReadEntity(gentity_t*, SaveGame*)+0x5c>
  4b6604: b9401fe0     	ldr	w0, [sp, #0x1c]
  4b6608: b9430800     	ldr	w0, [x0, #0x308]
  4b660c: 3100041f     	cmn	w0, #0x1
  4b6610: 54000060     	b.eq	0x4b661c <ReadEntity(gentity_t*, SaveGame*)+0x5c>
  4b6614: b9401fe0     	ldr	w0, [sp, #0x1c]
  4b6618: b903081f     	str	wzr, [x0, #0x308]
  4b661c: b9401fe0     	ldr	w0, [sp, #0x1c]
  4b6620: 7941b000     	ldrh	w0, [x0, #0xd8]
  4b6624: 79004fe0     	strh	w0, [sp, #0x26]
  4b6628: 79c04fe0     	ldrsh	w0, [sp, #0x26]
  4b662c: 7100181f     	cmp	w0, #0x6
  4b6630: 54000201     	b.ne	0x4b6670 <ReadEntity(gentity_t*, SaveGame*)+0xb0>
  4b6634: b9401fe0     	ldr	w0, [sp, #0x1c]
  4b6638: 11024000     	add	w0, w0, #0x90
  4b663c: 2a0003e0     	mov	w0, w0
  4b6640: 11000400     	add	w0, w0, #0x1
  4b6644: 2a0003e0     	mov	w0, w0
  4b6648: 2a0003e2     	mov	w2, w0
  4b664c: 52800021     	mov	w1, #0x1                // =1
  4b6650: b9402be0     	ldr	w0, [sp, #0x28]
  4b6654: 94249227     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  4b6658: b9401fe0     	ldr	w0, [sp, #0x1c]
  4b665c: 11024000     	add	w0, w0, #0x90
  4b6660: 2a0003e0     	mov	w0, w0
  4b6664: 11000800     	add	w0, w0, #0x2
  4b6668: b9002fe0     	str	w0, [sp, #0x2c]
  4b666c: 14000012     	b	0x4b66b4 <ReadEntity(gentity_t*, SaveGame*)+0xf4>
  4b6670: 79c04fe0     	ldrsh	w0, [sp, #0x26]
  4b6674: 7100381f     	cmp	w0, #0xe
  4b6678: 54000281     	b.ne	0x4b66c8 <ReadEntity(gentity_t*, SaveGame*)+0x108>
  4b667c: b9401fe0     	ldr	w0, [sp, #0x1c]
  4b6680: 11024000     	add	w0, w0, #0x90
  4b6684: 2a0003e0     	mov	w0, w0
  4b6688: 11000c00     	add	w0, w0, #0x3
  4b668c: 2a0003e0     	mov	w0, w0
  4b6690: 2a0003e2     	mov	w2, w0
  4b6694: 52800021     	mov	w1, #0x1                // =1
  4b6698: b9402be0     	ldr	w0, [sp, #0x28]
  4b669c: 94249215     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  4b66a0: b9401fe0     	ldr	w0, [sp, #0x1c]
  4b66a4: 11024000     	add	w0, w0, #0x90
  4b66a8: 2a0003e0     	mov	w0, w0
  4b66ac: 11001000     	add	w0, w0, #0x4
  4b66b0: b9002fe0     	str	w0, [sp, #0x2c]
  4b66b4: b9402fe2     	ldr	w2, [sp, #0x2c]
  4b66b8: 52800041     	mov	w1, #0x2                // =2
  4b66bc: b9402be0     	ldr	w0, [sp, #0x28]
  4b66c0: 9424920c     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  4b66c4: 14000002     	b	0x4b66cc <ReadEntity(gentity_t*, SaveGame*)+0x10c>
  4b66c8: d503201f     	nop
  4b66cc: b9401fe0     	ldr	w0, [sp, #0x1c]
  4b66d0: 52800c21     	mov	w1, #0x61               // =97
  4b66d4: 3905d001     	strb	w1, [x0, #0x174]
  4b66d8: b9402be1     	ldr	w1, [sp, #0x28]
  4b66dc: b9401fe0     	ldr	w0, [sp, #0x1c]
  4b66e0: 9426e27d     	bl	0xe6f0d4 <ReadEntityDisconnectedLinks(gentity_t*, MemoryFile*)>
  4b66e4: d503201f     	nop
  4b66e8: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  4b66ec: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

0056ed3c <VerifySaveGame(SaveGame*, SaveHeader*)>:
  56ed3c: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  56ed40: 910003fd     	mov	x29, sp
  56ed44: b9001fe0     	str	w0, [sp, #0x1c]
  56ed48: b9001be1     	str	w1, [sp, #0x18]
  56ed4c: b9401be0     	ldr	w0, [sp, #0x18]
  56ed50: b9400000     	ldr	w0, [x0]
  56ed54: 7101241f     	cmp	w0, #0x49
  56ed58: 540001a0     	b.eq	0x56ed8c <VerifySaveGame(SaveGame*, SaveHeader*)+0x50>
  56ed5c: b9401be0     	ldr	w0, [sp, #0x18]
  56ed60: b9400001     	ldr	w1, [x0]
  56ed64: b9401be0     	ldr	w0, [sp, #0x18]
  56ed68: 11048000     	add	w0, w0, #0x120
  56ed6c: 2a0003e0     	mov	w0, w0
  56ed70: 2a0003e4     	mov	w4, w0
  56ed74: 52800923     	mov	w3, #0x49               // =73
  56ed78: 2a0103e2     	mov	w2, w1
  56ed7c: 90006200     	adrp	x0, 0x11ae000 <NAN+0xc90>
  56ed80: 113ac001     	add	w1, w0, #0xeb0
  56ed84: 52800020     	mov	w0, #0x1                // =1
  56ed88: 9413a14b     	bl	0xa572b4 <G_SaveError(int, char*, ...)>
  56ed8c: b9401be0     	ldr	w0, [sp, #0x18]
  56ed90: b942b000     	ldr	w0, [x0, #0x2b0]
  56ed94: 7120ac1f     	cmp	w0, #0x82b
  56ed98: 54000260     	b.eq	0x56ede4 <VerifySaveGame(SaveGame*, SaveHeader*)+0xa8>
  56ed9c: b9401be0     	ldr	w0, [sp, #0x18]
  56eda0: b942b000     	ldr	w0, [x0, #0x2b0]
  56eda4: 12003c01     	and	w1, w0, #0xffff
  56eda8: b9401be0     	ldr	w0, [sp, #0x18]
  56edac: b942b000     	ldr	w0, [x0, #0x2b0]
  56edb0: 53107c02     	lsr	w2, w0, #16
  56edb4: b9401be0     	ldr	w0, [sp, #0x18]
  56edb8: 11048000     	add	w0, w0, #0x120
  56edbc: 2a0003e0     	mov	w0, w0
  56edc0: 2a0003e6     	mov	w6, w0
  56edc4: 52800005     	mov	w5, #0x0                // =0
  56edc8: 52810564     	mov	w4, #0x82b              // =2091
  56edcc: 2a0203e3     	mov	w3, w2
  56edd0: 2a0103e2     	mov	w2, w1
  56edd4: 90006200     	adrp	x0, 0x11ae000 <NAN+0xc90>
  56edd8: 113bc001     	add	w1, w0, #0xef0
  56eddc: 52800020     	mov	w0, #0x1                // =1
  56ede0: 9413a135     	bl	0xa572b4 <G_SaveError(int, char*, ...)>
  56ede4: b9401fe0     	ldr	w0, [sp, #0x1c]
  56ede8: 94263200     	bl	0xefb5e8 <SaveMemory_CalculateChecksum(SaveGame*)>
  56edec: b9002fe0     	str	w0, [sp, #0x2c]
  56edf0: b9401be0     	ldr	w0, [sp, #0x18]
  56edf4: b9400800     	ldr	w0, [x0, #0x8]
  56edf8: b9402fe1     	ldr	w1, [sp, #0x2c]
  56edfc: 6b00003f     	cmp	w1, w0
  56ee00: 540001c0     	b.eq	0x56ee38 <VerifySaveGame(SaveGame*, SaveHeader*)+0xfc>
  56ee04: b9401be0     	ldr	w0, [sp, #0x18]
  56ee08: b9400801     	ldr	w1, [x0, #0x8]
  56ee0c: b9401be0     	ldr	w0, [sp, #0x18]
  56ee10: 11048000     	add	w0, w0, #0x120
  56ee14: 2a0003e0     	mov	w0, w0
  56ee18: 2a0003e4     	mov	w4, w0
  56ee1c: 2a0103e3     	mov	w3, w1
  56ee20: b9402fe2     	ldr	w2, [sp, #0x2c]
  56ee24: 90006200     	adrp	x0, 0x11ae000 <NAN+0xc90>
  56ee28: 113d2001     	add	w1, w0, #0xf48
  56ee2c: 52800020     	mov	w0, #0x1                // =1
  56ee30: 9413a121     	bl	0xa572b4 <G_SaveError(int, char*, ...)>
  56ee34: d503201f     	nop
  56ee38: d503201f     	nop
  56ee3c: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  56ee40: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

0059f16c <XAnimLoadAnimInfo(XAnimInfo*, MemoryFile*)>:
  59f16c: a9bc7bfd     	stp	x29, x30, [sp, #-0x40]!
  59f170: 910003fd     	mov	x29, sp
  59f174: b9001fe0     	str	w0, [sp, #0x1c]
  59f178: b9001be1     	str	w1, [sp, #0x18]
  59f17c: 910093e0     	add	x0, sp, #0x24
  59f180: 2a0003e2     	mov	w2, w0
  59f184: 52800041     	mov	w1, #0x2                // =2
  59f188: b9401be0     	ldr	w0, [sp, #0x18]
  59f18c: 9420ef59     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  59f190: b94027e0     	ldr	w0, [sp, #0x24]
  59f194: 13003c01     	sxth	w1, w0
  59f198: b9401fe0     	ldr	w0, [sp, #0x1c]
  59f19c: 79000401     	strh	w1, [x0, #0x2]
  59f1a0: 910093e0     	add	x0, sp, #0x24
  59f1a4: 2a0003e2     	mov	w2, w0
  59f1a8: 52800041     	mov	w1, #0x2                // =2
  59f1ac: b9401be0     	ldr	w0, [sp, #0x18]
  59f1b0: 9420ef50     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  59f1b4: b94027e0     	ldr	w0, [sp, #0x24]
  59f1b8: 12003c01     	and	w1, w0, #0xffff
  59f1bc: b9401fe0     	ldr	w0, [sp, #0x1c]
  59f1c0: 79000001     	strh	w1, [x0]
  59f1c4: 910093e0     	add	x0, sp, #0x24
  59f1c8: 2a0003e2     	mov	w2, w0
  59f1cc: 52800041     	mov	w1, #0x2                // =2
  59f1d0: b9401be0     	ldr	w0, [sp, #0x18]
  59f1d4: 9420ef47     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  59f1d8: b94027e0     	ldr	w0, [sp, #0x24]
  59f1dc: 12003c01     	and	w1, w0, #0xffff
  59f1e0: b9401fe0     	ldr	w0, [sp, #0x1c]
  59f1e4: 79000c01     	strh	w1, [x0, #0x6]
  59f1e8: 910093e0     	add	x0, sp, #0x24
  59f1ec: 2a0003e2     	mov	w2, w0
  59f1f0: 52800021     	mov	w1, #0x1                // =1
  59f1f4: b9401be0     	ldr	w0, [sp, #0x18]
  59f1f8: 9420ef3e     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  59f1fc: b94027e0     	ldr	w0, [sp, #0x24]
  59f200: 13001c00     	sxtb	w0, w0
  59f204: 7100001f     	cmp	w0, #0x0
  59f208: 54000061     	b.ne	0x59f214 <XAnimLoadAnimInfo(XAnimInfo*, MemoryFile*)+0xa8>
  59f20c: 79007fff     	strh	wzr, [sp, #0x3e]
  59f210: 1400001c     	b	0x59f280 <XAnimLoadAnimInfo(XAnimInfo*, MemoryFile*)+0x114>
  59f214: b9401be0     	ldr	w0, [sp, #0x18]
  59f218: 9420ee78     	bl	0xddabf8 <MemFile_ReadCString(MemoryFile*)>
  59f21c: b90037e0     	str	w0, [sp, #0x34]
  59f220: b94037e0     	ldr	w0, [sp, #0x34]
  59f224: b9003be0     	str	w0, [sp, #0x38]
  59f228: b9403be0     	ldr	w0, [sp, #0x38]
  59f22c: 39400000     	ldrb	w0, [x0]
  59f230: 3900cfe0     	strb	w0, [sp, #0x33]
  59f234: b9403be0     	ldr	w0, [sp, #0x38]
  59f238: 11000400     	add	w0, w0, #0x1
  59f23c: b9003be0     	str	w0, [sp, #0x38]
  59f240: 39c0cfe0     	ldrsb	w0, [sp, #0x33]
  59f244: 7100001f     	cmp	w0, #0x0
  59f248: 54ffff01     	b.ne	0x59f228 <XAnimLoadAnimInfo(XAnimInfo*, MemoryFile*)+0xbc>
  59f24c: b94037e0     	ldr	w0, [sp, #0x34]
  59f250: 4b0003e0     	neg	w0, w0
  59f254: 2a0003e1     	mov	w1, w0
  59f258: b9403be0     	ldr	w0, [sp, #0x38]
  59f25c: 0b010000     	add	w0, w0, w1
  59f260: 2a0003e0     	mov	w0, w0
  59f264: 2a0003e2     	mov	w2, w0
  59f268: 52800001     	mov	w1, #0x0                // =0
  59f26c: b94037e0     	ldr	w0, [sp, #0x34]
  59f270: 940dcd39     	bl	0x912754 <SL_GetStringOfSize(char*, unsigned int, unsigned int)>
  59f274: b9002fe0     	str	w0, [sp, #0x2c]
  59f278: b9402fe0     	ldr	w0, [sp, #0x2c]
  59f27c: 79007fe0     	strh	w0, [sp, #0x3e]
  59f280: b9401fe0     	ldr	w0, [sp, #0x1c]
  59f284: 79407fe1     	ldrh	w1, [sp, #0x3e]
  59f288: 79000801     	strh	w1, [x0, #0x4]
  59f28c: b9401fe0     	ldr	w0, [sp, #0x1c]
  59f290: 11006000     	add	w0, w0, #0x18
  59f294: b9002be0     	str	w0, [sp, #0x28]
  59f298: b9401be0     	ldr	w0, [sp, #0x18]
  59f29c: 3940a000     	ldrb	w0, [x0, #0x28]
  59f2a0: 7100001f     	cmp	w0, #0x0
  59f2a4: 540003c0     	b.eq	0x59f31c <XAnimLoadAnimInfo(XAnimInfo*, MemoryFile*)+0x1b0>
  59f2a8: b9401be0     	ldr	w0, [sp, #0x18]
  59f2ac: b9401000     	ldr	w0, [x0, #0x10]
  59f2b0: 11008001     	add	w1, w0, #0x20
  59f2b4: 528ffee0     	mov	w0, #0x7ff7             // =32759
  59f2b8: 6b00003f     	cmp	w1, w0
  59f2bc: 540000cd     	b.le	0x59f2d4 <XAnimLoadAnimInfo(XAnimInfo*, MemoryFile*)+0x168>
  59f2c0: b9402be2     	ldr	w2, [sp, #0x28]
  59f2c4: 52800401     	mov	w1, #0x20               // =32
  59f2c8: b9401be0     	ldr	w0, [sp, #0x18]
  59f2cc: 9420f03e     	bl	0xddb3c4 <MemFile_WriteDataInternal(MemoryFile*, int, void*)>
  59f2d0: 14000018     	b	0x59f330 <XAnimLoadAnimInfo(XAnimInfo*, MemoryFile*)+0x1c4>
  59f2d4: b9401be0     	ldr	w0, [sp, #0x18]
  59f2d8: 1100c000     	add	w0, w0, #0x30
  59f2dc: 2a0003e2     	mov	w2, w0
  59f2e0: b9401be0     	ldr	w0, [sp, #0x18]
  59f2e4: b9401000     	ldr	w0, [x0, #0x10]
  59f2e8: 2a0003e1     	mov	w1, w0
  59f2ec: 2a0203e0     	mov	w0, w2
  59f2f0: 0b000020     	add	w0, w1, w0
  59f2f4: 2a0003e0     	mov	w0, w0
  59f2f8: 52800402     	mov	w2, #0x20               // =32
  59f2fc: b9402be1     	ldr	w1, [sp, #0x28]
  59f300: 97efef52     	bl	0x19b048 <unsigned char* memcpy<unsigned char*, unsigned char*, int>(unsigned char*, unsigned char*, int)>
  59f304: b9401be0     	ldr	w0, [sp, #0x18]
  59f308: b9401000     	ldr	w0, [x0, #0x10]
  59f30c: 11008001     	add	w1, w0, #0x20
  59f310: b9401be0     	ldr	w0, [sp, #0x18]
  59f314: b9001001     	str	w1, [x0, #0x10]
  59f318: 14000006     	b	0x59f330 <XAnimLoadAnimInfo(XAnimInfo*, MemoryFile*)+0x1c4>
  59f31c: b9402be2     	ldr	w2, [sp, #0x28]
  59f320: 52800401     	mov	w1, #0x20               // =32
  59f324: b9401be0     	ldr	w0, [sp, #0x18]
  59f328: 9420eef2     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  59f32c: d503201f     	nop
  59f330: a8c47bfd     	ldp	x29, x30, [sp], #0x40
  59f334: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00610140 <CG_SaveWeaponState(weaponState_t*, cg_t*)>:
  610140: d10043ff     	sub	sp, sp, #0x10
  610144: b9000fe0     	str	w0, [sp, #0xc]
  610148: b9000be1     	str	w1, [sp, #0x8]
  61014c: b9400fe0     	ldr	w0, [sp, #0xc]
  610150: bd403c1f     	ldr	s31, [x0, #0x3c]
  610154: b9400be0     	ldr	w0, [sp, #0x8]
  610158: 91419000     	add	x0, x0, #0x64, lsl #12  // =0x64000
  61015c: bd0a5c1f     	str	s31, [x0, #0xa5c]
  610160: b9400fe0     	ldr	w0, [sp, #0xc]
  610164: bd40401f     	ldr	s31, [x0, #0x40]
  610168: b9400be0     	ldr	w0, [sp, #0x8]
  61016c: 91419000     	add	x0, x0, #0x64, lsl #12  // =0x64000
  610170: bd0a601f     	str	s31, [x0, #0xa60]
  610174: b9400fe0     	ldr	w0, [sp, #0xc]
  610178: bd40441f     	ldr	s31, [x0, #0x44]
  61017c: b9400be0     	ldr	w0, [sp, #0x8]
  610180: 91419000     	add	x0, x0, #0x64, lsl #12  // =0x64000
  610184: bd0a641f     	str	s31, [x0, #0xa64]
  610188: b9400fe0     	ldr	w0, [sp, #0xc]
  61018c: bd40481f     	ldr	s31, [x0, #0x48]
  610190: b9400be0     	ldr	w0, [sp, #0x8]
  610194: 91419000     	add	x0, x0, #0x64, lsl #12  // =0x64000
  610198: bd0a681f     	str	s31, [x0, #0xa68]
  61019c: b9400fe0     	ldr	w0, [sp, #0xc]
  6101a0: bd404c1f     	ldr	s31, [x0, #0x4c]
  6101a4: b9400be0     	ldr	w0, [sp, #0x8]
  6101a8: 91419000     	add	x0, x0, #0x64, lsl #12  // =0x64000
  6101ac: bd0a6c1f     	str	s31, [x0, #0xa6c]
  6101b0: b9400fe0     	ldr	w0, [sp, #0xc]
  6101b4: bd40501f     	ldr	s31, [x0, #0x50]
  6101b8: b9400be0     	ldr	w0, [sp, #0x8]
  6101bc: 91419000     	add	x0, x0, #0x64, lsl #12  // =0x64000
  6101c0: bd0a701f     	str	s31, [x0, #0xa70]
  6101c4: b9400fe0     	ldr	w0, [sp, #0xc]
  6101c8: bd40541f     	ldr	s31, [x0, #0x54]
  6101cc: b9400be0     	ldr	w0, [sp, #0x8]
  6101d0: 91419000     	add	x0, x0, #0x64, lsl #12  // =0x64000
  6101d4: bd0a441f     	str	s31, [x0, #0xa44]
  6101d8: b9400fe0     	ldr	w0, [sp, #0xc]
  6101dc: bd40581f     	ldr	s31, [x0, #0x58]
  6101e0: b9400be0     	ldr	w0, [sp, #0x8]
  6101e4: 91419000     	add	x0, x0, #0x64, lsl #12  // =0x64000
  6101e8: bd0a481f     	str	s31, [x0, #0xa48]
  6101ec: b9400fe0     	ldr	w0, [sp, #0xc]
  6101f0: bd405c1f     	ldr	s31, [x0, #0x5c]
  6101f4: b9400be0     	ldr	w0, [sp, #0x8]
  6101f8: 91419000     	add	x0, x0, #0x64, lsl #12  // =0x64000
  6101fc: bd0a4c1f     	str	s31, [x0, #0xa4c]
  610200: b9400fe0     	ldr	w0, [sp, #0xc]
  610204: bd40601f     	ldr	s31, [x0, #0x60]
  610208: b9400be0     	ldr	w0, [sp, #0x8]
  61020c: 91419000     	add	x0, x0, #0x64, lsl #12  // =0x64000
  610210: bd0a501f     	str	s31, [x0, #0xa50]
  610214: b9400fe0     	ldr	w0, [sp, #0xc]
  610218: bd40641f     	ldr	s31, [x0, #0x64]
  61021c: b9400be0     	ldr	w0, [sp, #0x8]
  610220: 91419000     	add	x0, x0, #0x64, lsl #12  // =0x64000
  610224: bd0a541f     	str	s31, [x0, #0xa54]
  610228: b9400fe0     	ldr	w0, [sp, #0xc]
  61022c: bd40681f     	ldr	s31, [x0, #0x68]
  610230: b9400be0     	ldr	w0, [sp, #0x8]
  610234: 91419000     	add	x0, x0, #0x64, lsl #12  // =0x64000
  610238: bd0a581f     	str	s31, [x0, #0xa58]
  61023c: b9400fe0     	ldr	w0, [sp, #0xc]
  610240: bd406c1f     	ldr	s31, [x0, #0x6c]
  610244: b9400be0     	ldr	w0, [sp, #0x8]
  610248: 91419000     	add	x0, x0, #0x64, lsl #12  // =0x64000
  61024c: bd0a381f     	str	s31, [x0, #0xa38]
  610250: b9400fe0     	ldr	w0, [sp, #0xc]
  610254: bd40701f     	ldr	s31, [x0, #0x70]
  610258: b9400be0     	ldr	w0, [sp, #0x8]
  61025c: 91419000     	add	x0, x0, #0x64, lsl #12  // =0x64000
  610260: bd0a3c1f     	str	s31, [x0, #0xa3c]
  610264: b9400fe0     	ldr	w0, [sp, #0xc]
  610268: bd40741f     	ldr	s31, [x0, #0x74]
  61026c: b9400be0     	ldr	w0, [sp, #0x8]
  610270: 91419000     	add	x0, x0, #0x64, lsl #12  // =0x64000
  610274: bd0a401f     	str	s31, [x0, #0xa40]
  610278: b9400fe0     	ldr	w0, [sp, #0xc]
  61027c: bd40901f     	ldr	s31, [x0, #0x90]
  610280: b9400be0     	ldr	w0, [sp, #0x8]
  610284: 91419000     	add	x0, x0, #0x64, lsl #12  // =0x64000
  610288: bd0a741f     	str	s31, [x0, #0xa74]
  61028c: b9400fe0     	ldr	w0, [sp, #0xc]
  610290: bd40941f     	ldr	s31, [x0, #0x94]
  610294: b9400be0     	ldr	w0, [sp, #0x8]
  610298: 91419000     	add	x0, x0, #0x64, lsl #12  // =0x64000
  61029c: bd0a781f     	str	s31, [x0, #0xa78]
  6102a0: b9400fe0     	ldr	w0, [sp, #0xc]
  6102a4: bd40981f     	ldr	s31, [x0, #0x98]
  6102a8: b9400be0     	ldr	w0, [sp, #0x8]
  6102ac: 91419000     	add	x0, x0, #0x64, lsl #12  // =0x64000
  6102b0: bd0a7c1f     	str	s31, [x0, #0xa7c]
  6102b4: b9400fe0     	ldr	w0, [sp, #0xc]
  6102b8: bd400c1f     	ldr	s31, [x0, #0xc]
  6102bc: b9400be0     	ldr	w0, [sp, #0x8]
  6102c0: 91412000     	add	x0, x0, #0x48, lsl #12  // =0x48000
  6102c4: bd2e481f     	str	s31, [x0, #0x2e48]
  6102c8: b9400fe0     	ldr	w0, [sp, #0xc]
  6102cc: bd40241f     	ldr	s31, [x0, #0x24]
  6102d0: b9400be0     	ldr	w0, [sp, #0x8]
  6102d4: 91412000     	add	x0, x0, #0x48, lsl #12  // =0x48000
  6102d8: bd2e581f     	str	s31, [x0, #0x2e58]
  6102dc: b9400fe0     	ldr	w0, [sp, #0xc]
  6102e0: bd40281f     	ldr	s31, [x0, #0x28]
  6102e4: b9400be0     	ldr	w0, [sp, #0x8]
  6102e8: 91412000     	add	x0, x0, #0x48, lsl #12  // =0x48000
  6102ec: bd2e5c1f     	str	s31, [x0, #0x2e5c]
  6102f0: b9400fe0     	ldr	w0, [sp, #0xc]
  6102f4: bd402c1f     	ldr	s31, [x0, #0x2c]
  6102f8: b9400be0     	ldr	w0, [sp, #0x8]
  6102fc: 91412000     	add	x0, x0, #0x48, lsl #12  // =0x48000
  610300: bd2e601f     	str	s31, [x0, #0x2e60]
  610304: b9400fe0     	ldr	w0, [sp, #0xc]
  610308: bd40301f     	ldr	s31, [x0, #0x30]
  61030c: b9400be0     	ldr	w0, [sp, #0x8]
  610310: 91412000     	add	x0, x0, #0x48, lsl #12  // =0x48000
  610314: bd2e4c1f     	str	s31, [x0, #0x2e4c]
  610318: b9400fe0     	ldr	w0, [sp, #0xc]
  61031c: bd40341f     	ldr	s31, [x0, #0x34]
  610320: b9400be0     	ldr	w0, [sp, #0x8]
  610324: 91412000     	add	x0, x0, #0x48, lsl #12  // =0x48000
  610328: bd2e501f     	str	s31, [x0, #0x2e50]
  61032c: b9400fe0     	ldr	w0, [sp, #0xc]
  610330: bd40381f     	ldr	s31, [x0, #0x38]
  610334: b9400be0     	ldr	w0, [sp, #0x8]
  610338: 91412000     	add	x0, x0, #0x48, lsl #12  // =0x48000
  61033c: bd2e541f     	str	s31, [x0, #0x2e54]
  610340: d503201f     	nop
  610344: 910043ff     	add	sp, sp, #0x10
  610348: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00744b5c <G_LoadLevelState(SaveGame*)>:
  744b5c: a9a87bfd     	stp	x29, x30, [sp, #-0x180]!
  744b60: 910003fd     	mov	x29, sp
  744b64: b9001fe0     	str	w0, [sp, #0x1c]
  744b68: b9401fe0     	ldr	w0, [sp, #0x1c]
  744b6c: b90143e0     	str	w0, [sp, #0x140]
  744b70: b9401fe0     	ldr	w0, [sp, #0x1c]
  744b74: 11120000     	add	w0, w0, #0x480
  744b78: b9013fe0     	str	w0, [sp, #0x13c]
  744b7c: b0008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744b80: b94e5800     	ldr	w0, [x0, #0xe58]
  744b84: 52800021     	mov	w1, #0x1                // =1
  744b88: b9004001     	str	w1, [x0, #0x40]
  744b8c: b0008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744b90: b94e5800     	ldr	w0, [x0, #0xe58]
  744b94: 11003002     	add	w2, w0, #0xc
  744b98: 52800081     	mov	w1, #0x4                // =4
  744b9c: b9413fe0     	ldr	w0, [sp, #0x13c]
  744ba0: 941a58d4     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  744ba4: b0008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744ba8: b94e5800     	ldr	w0, [x0, #0xe58]
  744bac: 111e5002     	add	w2, w0, #0x794
  744bb0: 52800081     	mov	w1, #0x4                // =4
  744bb4: b9413fe0     	ldr	w0, [sp, #0x13c]
  744bb8: 941a58ce     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  744bbc: b0008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744bc0: b94e5800     	ldr	w0, [x0, #0xe58]
  744bc4: 111e9002     	add	w2, w0, #0x7a4
  744bc8: 52800081     	mov	w1, #0x4                // =4
  744bcc: b9413fe0     	ldr	w0, [sp, #0x13c]
  744bd0: 941a58c8     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  744bd4: b0008e01     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744bd8: b94e5821     	ldr	w1, [x1, #0xe58]
  744bdc: 52824680     	mov	w0, #0x1234             // =4660
  744be0: 0b000022     	add	w2, w1, w0
  744be4: 52800081     	mov	w1, #0x4                // =4
  744be8: b9413fe0     	ldr	w0, [sp, #0x13c]
  744bec: 941a58c1     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  744bf0: b0008e01     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744bf4: b94e5821     	ldr	w1, [x1, #0xe58]
  744bf8: 52873780     	mov	w0, #0x39bc             // =14780
  744bfc: 0b000022     	add	w2, w1, w0
  744c00: 52800081     	mov	w1, #0x4                // =4
  744c04: b9413fe0     	ldr	w0, [sp, #0x13c]
  744c08: 941a58ba     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  744c0c: b0008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744c10: b94e5800     	ldr	w0, [x0, #0xe58]
  744c14: 11400c02     	add	w2, w0, #0x3, lsl #12   // =0x3000
  744c18: 52800501     	mov	w1, #0x28               // =40
  744c1c: b9413fe0     	ldr	w0, [sp, #0x13c]
  744c20: 941a58b4     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  744c24: b0008e01     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744c28: b94e5821     	ldr	w1, [x1, #0xe58]
  744c2c: 52860500     	mov	w0, #0x3028             // =12328
  744c30: 0b000022     	add	w2, w1, w0
  744c34: 52800081     	mov	w1, #0x4                // =4
  744c38: b9413fe0     	ldr	w0, [sp, #0x13c]
  744c3c: 941a58ad     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  744c40: b0008e01     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744c44: b94e5821     	ldr	w1, [x1, #0xe58]
  744c48: 52860580     	mov	w0, #0x302c             // =12332
  744c4c: 0b000022     	add	w2, w1, w0
  744c50: 52800501     	mov	w1, #0x28               // =40
  744c54: b9413fe0     	ldr	w0, [sp, #0x13c]
  744c58: 941a58a6     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  744c5c: b0008e01     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744c60: b94e5821     	ldr	w1, [x1, #0xe58]
  744c64: 52860a80     	mov	w0, #0x3054             // =12372
  744c68: 0b000022     	add	w2, w1, w0
  744c6c: 52800501     	mov	w1, #0x28               // =40
  744c70: b9413fe0     	ldr	w0, [sp, #0x13c]
  744c74: 941a589f     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  744c78: b0008e01     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744c7c: b94e5821     	ldr	w1, [x1, #0xe58]
  744c80: 5285e380     	mov	w0, #0x2f1c             // =12060
  744c84: 0b000022     	add	w2, w1, w0
  744c88: 52800081     	mov	w1, #0x4                // =4
  744c8c: b9413fe0     	ldr	w0, [sp, #0x13c]
  744c90: 941a5898     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  744c94: b0008e01     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744c98: b94e5821     	ldr	w1, [x1, #0xe58]
  744c9c: 5285e400     	mov	w0, #0x2f20             // =12064
  744ca0: 0b000022     	add	w2, w1, w0
  744ca4: 52800901     	mov	w1, #0x48               // =72
  744ca8: b9413fe0     	ldr	w0, [sp, #0x13c]
  744cac: 941a5891     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  744cb0: b0008e02     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744cb4: b94e5442     	ldr	w2, [x2, #0xe54]
  744cb8: 528a1c01     	mov	w1, #0x50e0             // =20704
  744cbc: 72a00041     	movk	w1, #0x2, lsl #16
  744cc0: b9413fe0     	ldr	w0, [sp, #0x13c]
  744cc4: 941a588b     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  744cc8: b0008e01     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744ccc: b94e5821     	ldr	w1, [x1, #0xe58]
  744cd0: 5285e300     	mov	w0, #0x2f18             // =12056
  744cd4: 0b000022     	add	w2, w1, w0
  744cd8: 52800081     	mov	w1, #0x4                // =4
  744cdc: b9413fe0     	ldr	w0, [sp, #0x13c]
  744ce0: 941a5884     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  744ce4: b0008e01     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744ce8: b94e5821     	ldr	w1, [x1, #0xe58]
  744cec: 52855f00     	mov	w0, #0x2af8             // =11000
  744cf0: 0b000022     	add	w2, w1, w0
  744cf4: 52800101     	mov	w1, #0x8                // =8
  744cf8: b9413fe0     	ldr	w0, [sp, #0x13c]
  744cfc: 941a587d     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  744d00: b0008e01     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744d04: b94e5821     	ldr	w1, [x1, #0xe58]
  744d08: 52856000     	mov	w0, #0x2b00             // =11008
  744d0c: 0b000022     	add	w2, w1, w0
  744d10: 52800101     	mov	w1, #0x8                // =8
  744d14: b9413fe0     	ldr	w0, [sp, #0x13c]
  744d18: 941a5876     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  744d1c: b0008e01     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744d20: b94e5821     	ldr	w1, [x1, #0xe58]
  744d24: 52856100     	mov	w0, #0x2b08             // =11016
  744d28: 0b000022     	add	w2, w1, w0
  744d2c: 52800101     	mov	w1, #0x8                // =8
  744d30: b9413fe0     	ldr	w0, [sp, #0x13c]
  744d34: 941a586f     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  744d38: b0008e01     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744d3c: b94e5821     	ldr	w1, [x1, #0xe58]
  744d40: 52855a00     	mov	w0, #0x2ad0             // =10960
  744d44: 0b000022     	add	w2, w1, w0
  744d48: 52800081     	mov	w1, #0x4                // =4
  744d4c: b9413fe0     	ldr	w0, [sp, #0x13c]
  744d50: 941a5868     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  744d54: b0008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744d58: b94e5800     	ldr	w0, [x0, #0xe58]
  744d5c: b96ad001     	ldr	w1, [x0, #0x2ad0]
  744d60: 2a0103e0     	mov	w0, w1
  744d64: 531f7800     	lsl	w0, w0, #1
  744d68: 0b010000     	add	w0, w0, w1
  744d6c: 531e7400     	lsl	w0, w0, #2
  744d70: 2a0003e3     	mov	w3, w0
  744d74: b0008e01     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744d78: b94e5821     	ldr	w1, [x1, #0xe58]
  744d7c: 52825a00     	mov	w0, #0x12d0             // =4816
  744d80: 0b000022     	add	w2, w1, w0
  744d84: 2a0303e1     	mov	w1, w3
  744d88: b9413fe0     	ldr	w0, [sp, #0x13c]
  744d8c: 941a5859     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  744d90: b0008e01     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744d94: b94e5821     	ldr	w1, [x1, #0xe58]
  744d98: 5285f000     	mov	w0, #0x2f80             // =12160
  744d9c: 0b000022     	add	w2, w1, w0
  744da0: 52801001     	mov	w1, #0x80               // =128
  744da4: b9413fe0     	ldr	w0, [sp, #0x13c]
  744da8: 941a5852     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  744dac: b0008e02     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744db0: b948a442     	ldr	w2, [x2, #0x8a4]
  744db4: 52800081     	mov	w1, #0x4                // =4
  744db8: b9413fe0     	ldr	w0, [sp, #0x13c]
  744dbc: 941a584d     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  744dc0: b0008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744dc4: b94e5800     	ldr	w0, [x0, #0xe58]
  744dc8: b9400c01     	ldr	w1, [x0, #0xc]
  744dcc: b0008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744dd0: b94e5800     	ldr	w0, [x0, #0xe58]
  744dd4: b9479402     	ldr	w2, [x0, #0x794]
  744dd8: b0008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744ddc: b94e5800     	ldr	w0, [x0, #0xe58]
  744de0: b947a403     	ldr	w3, [x0, #0x7a4]
  744de4: b0008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744de8: b94e5800     	ldr	w0, [x0, #0xe58]
  744dec: b979bc04     	ldr	w4, [x0, #0x39bc]
  744df0: b0008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744df4: b94e5800     	ldr	w0, [x0, #0xe58]
  744df8: b9702800     	ldr	w0, [x0, #0x3028]
  744dfc: 2a0003e6     	mov	w6, w0
  744e00: 2a0403e5     	mov	w5, w4
  744e04: 2a0303e4     	mov	w4, w3
  744e08: 2a0203e3     	mov	w3, w2
  744e0c: 2a0103e2     	mov	w2, w1
  744e10: d00053c0     	adrp	x0, 0x11be000 <NAN+0xb8>
  744e14: 1106a001     	add	w1, w0, #0x1a8
  744e18: 52800000     	mov	w0, #0x0                // =0
  744e1c: 9406cdf2     	bl	0x8f85e4 <Com_Printf(int, char*, ...)>
  744e20: 52808001     	mov	w1, #0x400              // =1024
  744e24: b9413fe0     	ldr	w0, [sp, #0x13c]
  744e28: 97fea533     	bl	0x6ee2f4 <Dvar_LoadDvarsAddFlags(MemoryFile*, unsigned short)>
  744e2c: b9413fe2     	ldr	w2, [sp, #0x13c]
  744e30: 52800021     	mov	w1, #0x1                // =1
  744e34: 52807e20     	mov	w0, #0x3f1              // =1009
  744e38: 97f78182     	bl	0x525440 <SV_LoadConfigstrings(int, int, MemoryFile*)>
  744e3c: b9413fe2     	ldr	w2, [sp, #0x13c]
  744e40: 52800021     	mov	w1, #0x1                // =1
  744e44: 52800140     	mov	w0, #0xa                // =10
  744e48: 97f7817e     	bl	0x525440 <SV_LoadConfigstrings(int, int, MemoryFile*)>
  744e4c: b9413fe0     	ldr	w0, [sp, #0x13c]
  744e50: 94030999     	bl	0x8074b4 <LoadPlayerCorpses(MemoryFile*)>
  744e54: 910413e0     	add	x0, sp, #0x104
  744e58: 2a0003e2     	mov	w2, w0
  744e5c: 52800081     	mov	w1, #0x4                // =4
  744e60: b9413fe0     	ldr	w0, [sp, #0x13c]
  744e64: 941a5823     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  744e68: b90153ff     	str	wzr, [sp, #0x150]
  744e6c: b94107e0     	ldr	w0, [sp, #0x104]
  744e70: b9017be0     	str	w0, [sp, #0x178]
  744e74: 1400001c     	b	0x744ee4 <G_LoadLevelState(SaveGame*)+0x388>
  744e78: b9417be0     	ldr	w0, [sp, #0x178]
  744e7c: b90107e0     	str	w0, [sp, #0x104]
  744e80: b9417be0     	ldr	w0, [sp, #0x178]
  744e84: 710ffc1f     	cmp	w0, #0x3ff
  744e88: 540000ed     	b.le	0x744ea4 <G_LoadLevelState(SaveGame*)+0x348>
  744e8c: 52808003     	mov	w3, #0x400              // =1024
  744e90: b9417be2     	ldr	w2, [sp, #0x178]
  744e94: d00053c0     	adrp	x0, 0x11be000 <NAN+0xb8>
  744e98: 11074001     	add	w1, w0, #0x1d0
  744e9c: 52800020     	mov	w0, #0x1                // =1
  744ea0: 9406c539     	bl	0x8f6384 <Com_Error(int, char*, ...)>
  744ea4: b9417be1     	ldr	w1, [sp, #0x178]
  744ea8: 52806380     	mov	w0, #0x31c              // =796
  744eac: 1b007c21     	mul	w1, w1, w0
  744eb0: f0008de0     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  744eb4: b947d400     	ldr	w0, [x0, #0x7d4]
  744eb8: 0b000020     	add	w0, w1, w0
  744ebc: 2a0003e0     	mov	w0, w0
  744ec0: b94143e1     	ldr	w1, [sp, #0x140]
  744ec4: 97f5c5bf     	bl	0x4b65c0 <ReadEntity(gentity_t*, SaveGame*)>
  744ec8: 910413e0     	add	x0, sp, #0x104
  744ecc: 2a0003e2     	mov	w2, w0
  744ed0: 52800081     	mov	w1, #0x4                // =4
  744ed4: b9413fe0     	ldr	w0, [sp, #0x13c]
  744ed8: 941a5806     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  744edc: b94107e0     	ldr	w0, [sp, #0x104]
  744ee0: b9017be0     	str	w0, [sp, #0x178]
  744ee4: b9417be0     	ldr	w0, [sp, #0x178]
  744ee8: 7100001f     	cmp	w0, #0x0
  744eec: 54fffc6a     	b.ge	0x744e78 <G_LoadLevelState(SaveGame*)+0x31c>
  744ef0: b9015fff     	str	wzr, [sp, #0x15c]
  744ef4: 52800dc0     	mov	w0, #0x6e               // =110
  744ef8: b90167e0     	str	w0, [sp, #0x164]
  744efc: b0008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744f00: b94e5800     	ldr	w0, [x0, #0xe58]
  744f04: b900101f     	str	wzr, [x0, #0x10]
  744f08: b0008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744f0c: b94e5800     	ldr	w0, [x0, #0xe58]
  744f10: b900141f     	str	wzr, [x0, #0x14]
  744f14: b0008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744f18: b94e5800     	ldr	w0, [x0, #0xe58]
  744f1c: b9400c00     	ldr	w0, [x0, #0xc]
  744f20: 7101b81f     	cmp	w0, #0x6e
  744f24: 5400060d     	b.le	0x744fe4 <G_LoadLevelState(SaveGame*)+0x488>
  744f28: f0008de0     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  744f2c: b947d400     	ldr	w0, [x0, #0x7d4]
  744f30: 11182000     	add	w0, w0, #0x608
  744f34: 11405400     	add	w0, w0, #0x15, lsl #12  // =0x15000
  744f38: b90173e0     	str	w0, [sp, #0x170]
  744f3c: b94173e0     	ldr	w0, [sp, #0x170]
  744f40: 3943ec00     	ldrb	w0, [x0, #0xfb]
  744f44: 7100001f     	cmp	w0, #0x0
  744f48: 54000361     	b.ne	0x744fb4 <G_LoadLevelState(SaveGame*)+0x458>
  744f4c: b94173e0     	ldr	w0, [sp, #0x170]
  744f50: b90177e0     	str	w0, [sp, #0x174]
  744f54: b9415fe0     	ldr	w0, [sp, #0x15c]
  744f58: 7100001f     	cmp	w0, #0x0
  744f5c: 54000100     	b.eq	0x744f7c <G_LoadLevelState(SaveGame*)+0x420>
  744f60: b9415fe0     	ldr	w0, [sp, #0x15c]
  744f64: b94173e1     	ldr	w1, [sp, #0x170]
  744f68: b9030c01     	str	w1, [x0, #0x30c]
  744f6c: b0008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744f70: b94e5800     	ldr	w0, [x0, #0xe58]
  744f74: b9401000     	ldr	w0, [x0, #0x10]
  744f78: b90177e0     	str	w0, [sp, #0x174]
  744f7c: b0008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744f80: b94e5800     	ldr	w0, [x0, #0xe58]
  744f84: b94177e1     	ldr	w1, [sp, #0x174]
  744f88: b9001001     	str	w1, [x0, #0x10]
  744f8c: b0008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744f90: b94e5800     	ldr	w0, [x0, #0xe58]
  744f94: b94173e1     	ldr	w1, [sp, #0x170]
  744f98: b9001401     	str	w1, [x0, #0x14]
  744f9c: b94173e0     	ldr	w0, [sp, #0x170]
  744fa0: b9030c1f     	str	wzr, [x0, #0x30c]
  744fa4: b0008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744fa8: b94e5800     	ldr	w0, [x0, #0xe58]
  744fac: b9401400     	ldr	w0, [x0, #0x14]
  744fb0: b9015fe0     	str	w0, [sp, #0x15c]
  744fb4: b94167e0     	ldr	w0, [sp, #0x164]
  744fb8: 11000400     	add	w0, w0, #0x1
  744fbc: b90167e0     	str	w0, [sp, #0x164]
  744fc0: b94173e0     	ldr	w0, [sp, #0x170]
  744fc4: 110c7000     	add	w0, w0, #0x31c
  744fc8: b90173e0     	str	w0, [sp, #0x170]
  744fcc: b0008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744fd0: b94e5800     	ldr	w0, [x0, #0xe58]
  744fd4: b9400c00     	ldr	w0, [x0, #0xc]
  744fd8: b94167e1     	ldr	w1, [sp, #0x164]
  744fdc: 6b00003f     	cmp	w1, w0
  744fe0: 54fffaeb     	b.lt	0x744f3c <G_LoadLevelState(SaveGame*)+0x3e0>
  744fe4: b90167ff     	str	wzr, [sp, #0x164]
  744fe8: b0008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  744fec: b94e5800     	ldr	w0, [x0, #0xe58]
  744ff0: b9402c00     	ldr	w0, [x0, #0x2c]
  744ff4: 11004000     	add	w0, w0, #0x10
  744ff8: 2a0003e0     	mov	w0, w0
  744ffc: 2a0003e1     	mov	w1, w0
  745000: b94167e0     	ldr	w0, [sp, #0x164]
  745004: 0b000020     	add	w0, w1, w0
  745008: 51004000     	sub	w0, w0, #0x10
  74500c: 2a0003e0     	mov	w0, w0
  745010: b9413fe1     	ldr	w1, [sp, #0x13c]
  745014: 97f5c24c     	bl	0x4b5944 <ReadActor(actor_t*, MemoryFile*)>
  745018: b94167e1     	ldr	w1, [sp, #0x164]
  74501c: 5284e400     	mov	w0, #0x2720             // =10016
  745020: 0b000020     	add	w0, w1, w0
  745024: b90167e0     	str	w0, [sp, #0x164]
  745028: b94167e1     	ldr	w1, [sp, #0x164]
  74502c: 529c7fe0     	mov	w0, #0xe3ff             // =58367
  745030: 72a00080     	movk	w0, #0x4, lsl #16
  745034: 6b00003f     	cmp	w1, w0
  745038: 54fffd8d     	b.le	0x744fe8 <G_LoadLevelState(SaveGame*)+0x48c>
  74503c: 90008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  745040: b94e5800     	ldr	w0, [x0, #0xe58]
  745044: b9402800     	ldr	w0, [x0, #0x28]
  745048: 11013000     	add	w0, w0, #0x4c
  74504c: 2a0003e0     	mov	w0, w0
  745050: 2a0003e1     	mov	w1, w0
  745054: b94153e0     	ldr	w0, [sp, #0x150]
  745058: 0b000020     	add	w0, w1, w0
  74505c: 51013000     	sub	w0, w0, #0x4c
  745060: b9013be0     	str	w0, [sp, #0x138]
  745064: b9413be0     	ldr	w0, [sp, #0x138]
  745068: 11020000     	add	w0, w0, #0x80
  74506c: b90137e0     	str	w0, [sp, #0x134]
  745070: b94137e2     	ldr	w2, [sp, #0x134]
  745074: 52800021     	mov	w1, #0x1                // =1
  745078: b9413fe0     	ldr	w0, [sp, #0x13c]
  74507c: 941a579d     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  745080: b94137e0     	ldr	w0, [sp, #0x134]
  745084: 39400000     	ldrb	w0, [x0]
  745088: 7100001f     	cmp	w0, #0x0
  74508c: 540001e0     	b.eq	0x7450c8 <G_LoadLevelState(SaveGame*)+0x56c>
  745090: b00053c0     	adrp	x0, 0x11be000 <NAN+0xb8>
  745094: 11084001     	add	w1, w0, #0x210
  745098: 52800000     	mov	w0, #0x0                // =0
  74509c: 9406cd52     	bl	0x8f85e4 <Com_Printf(int, char*, ...)>
  7450a0: b9413fe3     	ldr	w3, [sp, #0x13c]
  7450a4: 52801182     	mov	w2, #0x8c               // =140
  7450a8: b9413be1     	ldr	w1, [sp, #0x138]
  7450ac: 90008dc0     	adrp	x0, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  7450b0: b9442800     	ldr	w0, [x0, #0x428]
  7450b4: 94001585     	bl	0x74a6c8 <G_ReadStruct(saveField_t*, unsigned char*, int, MemoryFile*)>
  7450b8: b00053c0     	adrp	x0, 0x11be000 <NAN+0xb8>
  7450bc: 1108a001     	add	w1, w0, #0x228
  7450c0: 52800000     	mov	w0, #0x0                // =0
  7450c4: 9406cd48     	bl	0x8f85e4 <Com_Printf(int, char*, ...)>
  7450c8: b94153e0     	ldr	w0, [sp, #0x150]
  7450cc: 11023000     	add	w0, w0, #0x8c
  7450d0: b90153e0     	str	w0, [sp, #0x150]
  7450d4: b94153e1     	ldr	w1, [sp, #0x150]
  7450d8: 5284ebe0     	mov	w0, #0x275f             // =10079
  7450dc: 6b00003f     	cmp	w1, w0
  7450e0: 54fffaed     	b.le	0x74503c <G_LoadLevelState(SaveGame*)+0x4e0>
  7450e4: 52815040     	mov	w0, #0xa82              // =2690
  7450e8: b90147e0     	str	w0, [sp, #0x144]
  7450ec: 90008dc1     	adrp	x1, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  7450f0: b94b4421     	ldr	w1, [x1, #0xb44]
  7450f4: 5283a500     	mov	w0, #0x1d28             // =7464
  7450f8: 0b000020     	add	w0, w1, w0
  7450fc: 2a0003e0     	mov	w0, w0
  745100: b90107e0     	str	w0, [sp, #0x104]
  745104: 52800400     	mov	w0, #0x20               // =32
  745108: b900b3e0     	str	w0, [sp, #0xb0]
  74510c: b94147e0     	ldr	w0, [sp, #0x144]
  745110: b90153e0     	str	w0, [sp, #0x150]
  745114: b94147e0     	ldr	w0, [sp, #0x144]
  745118: 7100001f     	cmp	w0, #0x0
  74511c: 5400008b     	b.lt	0x74512c <G_LoadLevelState(SaveGame*)+0x5d0>
  745120: b94147e0     	ldr	w0, [sp, #0x144]
  745124: 712bd41f     	cmp	w0, #0xaf5
  745128: 540000cd     	b.le	0x745140 <G_LoadLevelState(SaveGame*)+0x5e4>
  74512c: b94147e2     	ldr	w2, [sp, #0x144]
  745130: b00053c0     	adrp	x0, 0x11be000 <NAN+0xb8>
  745134: 1108c001     	add	w1, w0, #0x230
  745138: 52800020     	mov	w0, #0x1                // =1
  74513c: 9406c492     	bl	0x8f6384 <Com_Error(int, char*, ...)>
  745140: b94107e0     	ldr	w0, [sp, #0x104]
  745144: 79400000     	ldrh	w0, [x0]
  745148: 7100001f     	cmp	w0, #0x0
  74514c: 54000240     	b.eq	0x745194 <G_LoadLevelState(SaveGame*)+0x638>
  745150: d0008de0     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  745154: b945d800     	ldr	w0, [x0, #0x5d8]
  745158: b9400002     	ldr	w2, [x0]
  74515c: b94107e0     	ldr	w0, [sp, #0x104]
  745160: 79400000     	ldrh	w0, [x0]
  745164: 2a0003e1     	mov	w1, w0
  745168: 2a0103e0     	mov	w0, w1
  74516c: 531f7800     	lsl	w0, w0, #1
  745170: 0b010000     	add	w0, w0, w1
  745174: 531d7000     	lsl	w0, w0, #3
  745178: 11001000     	add	w0, w0, #0x4
  74517c: 2a0203e1     	mov	w1, w2
  745180: 0b010000     	add	w0, w0, w1
  745184: b9017fe0     	str	w0, [sp, #0x17c]
  745188: b9417fe0     	ldr	w0, [sp, #0x17c]
  74518c: 7100001f     	cmp	w0, #0x0
  745190: 54000061     	b.ne	0x74519c <G_LoadLevelState(SaveGame*)+0x640>
  745194: 52800020     	mov	w0, #0x1                // =1
  745198: 14000002     	b	0x7451a0 <G_LoadLevelState(SaveGame*)+0x644>
  74519c: 52800000     	mov	w0, #0x0                // =0
  7451a0: 12000000     	and	w0, w0, #0x1
  7451a4: 7100001f     	cmp	w0, #0x0
  7451a8: 54000060     	b.eq	0x7451b4 <G_LoadLevelState(SaveGame*)+0x658>
  7451ac: 390083ff     	strb	wzr, [sp, #0x20]
  7451b0: 14000066     	b	0x745348 <G_LoadLevelState(SaveGame*)+0x7ec>
  7451b4: 52800800     	mov	w0, #0x40               // =64
  7451b8: b90167e0     	str	w0, [sp, #0x164]
  7451bc: b9417fe0     	ldr	w0, [sp, #0x17c]
  7451c0: 51000400     	sub	w0, w0, #0x1
  7451c4: b9016fe0     	str	w0, [sp, #0x16c]
  7451c8: b9416fe0     	ldr	w0, [sp, #0x16c]
  7451cc: 39400400     	ldrb	w0, [x0, #0x1]
  7451d0: 3904cfe0     	strb	w0, [sp, #0x133]
  7451d4: b9416fe0     	ldr	w0, [sp, #0x16c]
  7451d8: 11000400     	add	w0, w0, #0x1
  7451dc: b9016fe0     	str	w0, [sp, #0x16c]
  7451e0: b9416fe1     	ldr	w1, [sp, #0x16c]
  7451e4: b9417fe0     	ldr	w0, [sp, #0x17c]
  7451e8: 4b000020     	sub	w0, w1, w0
  7451ec: 2a0003e1     	mov	w1, w0
  7451f0: 910083e0     	add	x0, sp, #0x20
  7451f4: 0b000020     	add	w0, w1, w0
  7451f8: 2a0003e0     	mov	w0, w0
  7451fc: 3944cfe1     	ldrb	w1, [sp, #0x133]
  745200: 39000001     	strb	w1, [x0]
  745204: 39c4cfe0     	ldrsb	w0, [sp, #0x133]
  745208: 7100001f     	cmp	w0, #0x0
  74520c: 54000100     	b.eq	0x74522c <G_LoadLevelState(SaveGame*)+0x6d0>
  745210: b94167e0     	ldr	w0, [sp, #0x164]
  745214: 51000400     	sub	w0, w0, #0x1
  745218: b90167e0     	str	w0, [sp, #0x164]
  74521c: b94167e0     	ldr	w0, [sp, #0x164]
  745220: 7100001f     	cmp	w0, #0x0
  745224: 54fffd21     	b.ne	0x7451c8 <G_LoadLevelState(SaveGame*)+0x66c>
  745228: 14000002     	b	0x745230 <G_LoadLevelState(SaveGame*)+0x6d4>
  74522c: d503201f     	nop
  745230: 3904cbff     	strb	wzr, [sp, #0x132]
  745234: 39c083e0     	ldrsb	w0, [sp, #0x20]
  745238: 7100001f     	cmp	w0, #0x0
  74523c: 54000860     	b.eq	0x745348 <G_LoadLevelState(SaveGame*)+0x7ec>
  745240: 910083e0     	add	x0, sp, #0x20
  745244: 940d61e2     	bl	0xa9d9cc <VEH_GetDefFromName(char*)>
  745248: b90153e0     	str	w0, [sp, #0x150]
  74524c: f0008dc1     	adrp	x1, 0x1900000 <_GLOBAL_OFFSET_TABLE_+0x3a98>
  745250: b949c021     	ldr	w1, [x1, #0x9c0]
  745254: b94153e0     	ldr	w0, [sp, #0x150]
  745258: 531e7400     	lsl	w0, w0, #2
  74525c: 93407c00     	sxtw	x0, w0
  745260: b8606820     	ldr	w0, [x1, x0]
  745264: b9012fe0     	str	w0, [sp, #0x12c]
  745268: 52803580     	mov	w0, #0x1ac              // =428
  74526c: b90167e0     	str	w0, [sp, #0x164]
  745270: b9412fe0     	ldr	w0, [sp, #0x12c]
  745274: 11067000     	add	w0, w0, #0x19c
  745278: b9015be0     	str	w0, [sp, #0x158]
  74527c: b9412fe0     	ldr	w0, [sp, #0x12c]
  745280: 11012000     	add	w0, w0, #0x48
  745284: 2a0003e0     	mov	w0, w0
  745288: 2a0003e1     	mov	w1, w0
  74528c: b94167e0     	ldr	w0, [sp, #0x164]
  745290: 0b000020     	add	w0, w1, w0
  745294: 51012000     	sub	w0, w0, #0x48
  745298: 2a0003e0     	mov	w0, w0
  74529c: 79c00000     	ldrsh	w0, [x0]
  7452a0: 7100001f     	cmp	w0, #0x0
  7452a4: 54000321     	b.ne	0x745308 <G_LoadLevelState(SaveGame*)+0x7ac>
  7452a8: b9415be0     	ldr	w0, [sp, #0x158]
  7452ac: b9400000     	ldr	w0, [x0]
  7452b0: 90008de1     	adrp	x1, 0x1901000 <_GLOBAL_OFFSET_TABLE_+0x4a98>
  7452b4: b94cd821     	ldr	w1, [x1, #0xcd8]
  7452b8: 97ee893d     	bl	0x2e77ac <BG_GetWeaponForFullName(char*, Weapon (*)(char*))>
  7452bc: b9010be0     	str	w0, [sp, #0x108]
  7452c0: b9410be0     	ldr	w0, [sp, #0x108]
  7452c4: 12003c01     	and	w1, w0, #0xffff
  7452c8: f0008dc2     	adrp	x2, 0x1900000 <_GLOBAL_OFFSET_TABLE_+0x3a98>
  7452cc: b949c042     	ldr	w2, [x2, #0x9c0]
  7452d0: b94153e0     	ldr	w0, [sp, #0x150]
  7452d4: 531e7400     	lsl	w0, w0, #2
  7452d8: 93407c00     	sxtw	x0, w0
  7452dc: b8606840     	ldr	w0, [x2, x0]
  7452e0: 11012000     	add	w0, w0, #0x48
  7452e4: 2a0003e0     	mov	w0, w0
  7452e8: 2a0003e2     	mov	w2, w0
  7452ec: b94167e0     	ldr	w0, [sp, #0x164]
  7452f0: 0b000040     	add	w0, w2, w0
  7452f4: 51012000     	sub	w0, w0, #0x48
  7452f8: 2a0003e0     	mov	w0, w0
  7452fc: 12001c21     	and	w1, w1, #0xff
  745300: 12003c21     	and	w1, w1, #0xffff
  745304: 79000001     	strh	w1, [x0]
  745308: b94167e0     	ldr	w0, [sp, #0x164]
  74530c: 11000800     	add	w0, w0, #0x2
  745310: b90167e0     	str	w0, [sp, #0x164]
  745314: b9415be0     	ldr	w0, [sp, #0x158]
  745318: 11001000     	add	w0, w0, #0x4
  74531c: b9015be0     	str	w0, [sp, #0x158]
  745320: b94167e0     	ldr	w0, [sp, #0x164]
  745324: 7106cc1f     	cmp	w0, #0x1b3
  745328: 54fffaad     	b.le	0x74527c <G_LoadLevelState(SaveGame*)+0x720>
  74532c: b9412fe0     	ldr	w0, [sp, #0x12c]
  745330: b9416c00     	ldr	w0, [x0, #0x16c]
  745334: 90008de1     	adrp	x1, 0x1901000 <_GLOBAL_OFFSET_TABLE_+0x4a98>
  745338: b94cd821     	ldr	w1, [x1, #0xcd8]
  74533c: 97ee891c     	bl	0x2e77ac <BG_GetWeaponForFullName(char*, Weapon (*)(char*))>
  745340: b94147e0     	ldr	w0, [sp, #0x144]
  745344: b90153e0     	str	w0, [sp, #0x150]
  745348: b94107e0     	ldr	w0, [sp, #0x104]
  74534c: 11000800     	add	w0, w0, #0x2
  745350: 2a0003e0     	mov	w0, w0
  745354: b90107e0     	str	w0, [sp, #0x104]
  745358: b94153e0     	ldr	w0, [sp, #0x150]
  74535c: 11000400     	add	w0, w0, #0x1
  745360: b90147e0     	str	w0, [sp, #0x144]
  745364: b940b3e0     	ldr	w0, [sp, #0xb0]
  745368: 51000400     	sub	w0, w0, #0x1
  74536c: b900b3e0     	str	w0, [sp, #0xb0]
  745370: b940b3e0     	ldr	w0, [sp, #0xb0]
  745374: 7100001f     	cmp	w0, #0x0
  745378: 54ffeca1     	b.ne	0x74510c <G_LoadLevelState(SaveGame*)+0x5b0>
  74537c: b90153ff     	str	wzr, [sp, #0x150]
  745380: b900b3ff     	str	wzr, [sp, #0xb0]
  745384: 90008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  745388: b94e5800     	ldr	w0, [x0, #0xe58]
  74538c: b9401800     	ldr	w0, [x0, #0x18]
  745390: 1101d000     	add	w0, w0, #0x74
  745394: 2a0003e0     	mov	w0, w0
  745398: 2a0003e1     	mov	w1, w0
  74539c: b94153e0     	ldr	w0, [sp, #0x150]
  7453a0: 0b000020     	add	w0, w1, w0
  7453a4: 5101d000     	sub	w0, w0, #0x74
  7453a8: 2a0003e0     	mov	w0, w0
  7453ac: b9413fe1     	ldr	w1, [sp, #0x13c]
  7453b0: 97f5c606     	bl	0x4b6bc8 <ReadVehicle(vehicle_t*, MemoryFile*)>
  7453b4: b94153e1     	ldr	w1, [sp, #0x150]
  7453b8: 52844c00     	mov	w0, #0x2260             // =8800
  7453bc: 0b000020     	add	w0, w1, w0
  7453c0: b90153e0     	str	w0, [sp, #0x150]
  7453c4: b94153e1     	ldr	w1, [sp, #0x150]
  7453c8: 5284bfe0     	mov	w0, #0x25ff             // =9727
  7453cc: 72a00040     	movk	w0, #0x2, lsl #16
  7453d0: 6b00003f     	cmp	w1, w0
  7453d4: 54fffd8d     	b.le	0x745384 <G_LoadLevelState(SaveGame*)+0x828>
  7453d8: b9413fe0     	ldr	w0, [sp, #0x13c]
  7453dc: 940d8fac     	bl	0xaa928c <G_LoadVehiclePaths(MemoryFile*)>
  7453e0: b9413fe0     	ldr	w0, [sp, #0x13c]
  7453e4: 940d8f54     	bl	0xaa9134 <G_LoadVehicleHeightMeshes(MemoryFile*)>
  7453e8: b90153ff     	str	wzr, [sp, #0x150]
  7453ec: 52800400     	mov	w0, #0x20               // =32
  7453f0: b90107e0     	str	w0, [sp, #0x104]
  7453f4: 90008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  7453f8: b94e5800     	ldr	w0, [x0, #0xe58]
  7453fc: b9403800     	ldr	w0, [x0, #0x38]
  745400: 1100d000     	add	w0, w0, #0x34
  745404: b9012be0     	str	w0, [sp, #0x128]
  745408: 9102c3e0     	add	x0, sp, #0xb0
  74540c: 2a0003e2     	mov	w2, w0
  745410: 52800081     	mov	w1, #0x4                // =4
  745414: b9413fe0     	ldr	w0, [sp, #0x13c]
  745418: 941a56b6     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  74541c: b940b3e0     	ldr	w0, [sp, #0xb0]
  745420: 7100001f     	cmp	w0, #0x0
  745424: 54000180     	b.eq	0x745454 <G_LoadLevelState(SaveGame*)+0x8f8>
  745428: b9412be1     	ldr	w1, [sp, #0x128]
  74542c: b94153e0     	ldr	w0, [sp, #0x150]
  745430: 0b000020     	add	w0, w1, w0
  745434: 5100d000     	sub	w0, w0, #0x34
  745438: 2a0003e0     	mov	w0, w0
  74543c: b9413fe3     	ldr	w3, [sp, #0x13c]
  745440: 52802382     	mov	w2, #0x11c              // =284
  745444: 2a0003e1     	mov	w1, w0
  745448: 90008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  74544c: b943e400     	ldr	w0, [x0, #0x3e4]
  745450: 9400149e     	bl	0x74a6c8 <G_ReadStruct(saveField_t*, unsigned char*, int, MemoryFile*)>
  745454: b94153e0     	ldr	w0, [sp, #0x150]
  745458: 11047000     	add	w0, w0, #0x11c
  74545c: b90153e0     	str	w0, [sp, #0x150]
  745460: b94153e1     	ldr	w1, [sp, #0x150]
  745464: 52846fe0     	mov	w0, #0x237f             // =9087
  745468: 6b00003f     	cmp	w1, w0
  74546c: 54fffc4d     	b.le	0x7453f4 <G_LoadLevelState(SaveGame*)+0x898>
  745470: 90008dc1     	adrp	x1, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  745474: b9483021     	ldr	w1, [x1, #0x830]
  745478: 528b2280     	mov	w0, #0x5914             // =22804
  74547c: 0b000020     	add	w0, w1, w0
  745480: b9014fe0     	str	w0, [sp, #0x14c]
  745484: b9414fe2     	ldr	w2, [sp, #0x14c]
  745488: 52800081     	mov	w1, #0x4                // =4
  74548c: b9413fe0     	ldr	w0, [sp, #0x13c]
  745490: 941a5698     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  745494: b9414fe0     	ldr	w0, [sp, #0x14c]
  745498: b9400000     	ldr	w0, [x0]
  74549c: 3100041f     	cmn	w0, #0x1
  7454a0: 540003c0     	b.eq	0x745518 <G_LoadLevelState(SaveGame*)+0x9bc>
  7454a4: b9414fe0     	ldr	w0, [sp, #0x14c]
  7454a8: 11001000     	add	w0, w0, #0x4
  7454ac: 2a0003e0     	mov	w0, w0
  7454b0: 2a0003e2     	mov	w2, w0
  7454b4: 52800081     	mov	w1, #0x4                // =4
  7454b8: b9413fe0     	ldr	w0, [sp, #0x13c]
  7454bc: 941a568d     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  7454c0: b9414fe0     	ldr	w0, [sp, #0x14c]
  7454c4: 11003000     	add	w0, w0, #0xc
  7454c8: 2a0003e0     	mov	w0, w0
  7454cc: 2a0003e2     	mov	w2, w0
  7454d0: 52810101     	mov	w1, #0x808              // =2056
  7454d4: b9413fe0     	ldr	w0, [sp, #0x13c]
  7454d8: 941a5686     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  7454dc: b9414fe0     	ldr	w0, [sp, #0x14c]
  7454e0: 11205000     	add	w0, w0, #0x814
  7454e4: 2a0003e0     	mov	w0, w0
  7454e8: 2a0003e2     	mov	w2, w0
  7454ec: 52800021     	mov	w1, #0x1                // =1
  7454f0: b9413fe0     	ldr	w0, [sp, #0x13c]
  7454f4: 941a567f     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  7454f8: b9414fe0     	ldr	w0, [sp, #0x14c]
  7454fc: 51001000     	sub	w0, w0, #0x4
  745500: 2a0003e0     	mov	w0, w0
  745504: b9400001     	ldr	w1, [x0]
  745508: b9414fe0     	ldr	w0, [sp, #0x14c]
  74550c: 11173000     	add	w0, w0, #0x5cc
  745510: 2a0003e0     	mov	w0, w0
  745514: b9000001     	str	w1, [x0]
  745518: b9414fe0     	ldr	w0, [sp, #0x14c]
  74551c: 11208000     	add	w0, w0, #0x820
  745520: b9014fe0     	str	w0, [sp, #0x14c]
  745524: b9414fe1     	ldr	w1, [sp, #0x14c]
  745528: 90008dc2     	adrp	x2, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  74552c: b9483042     	ldr	w2, [x2, #0x830]
  745530: 52934280     	mov	w0, #0x9a14             // =39444
  745534: 0b000040     	add	w0, w2, w0
  745538: 6b00003f     	cmp	w1, w0
  74553c: 54fffa4b     	b.lt	0x745484 <G_LoadLevelState(SaveGame*)+0x928>
  745540: 90008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  745544: b94e5800     	ldr	w0, [x0, #0xe58]
  745548: 52800101     	mov	w1, #0x8                // =8
  74554c: b9003001     	str	w1, [x0, #0x30]
  745550: b9413fe0     	ldr	w0, [sp, #0x13c]
  745554: 94095176     	bl	0x999b2c <Destructible_LoadDestructibles(MemoryFile*)>
  745558: 940cfdd9     	bl	0xa84cbc <G_LoadTargets()>
  74555c: 910413e0     	add	x0, sp, #0x104
  745560: 2a0003e2     	mov	w2, w0
  745564: 52800081     	mov	w1, #0x4                // =4
  745568: b9413fe0     	ldr	w0, [sp, #0x13c]
  74556c: 941a5661     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  745570: b94107e0     	ldr	w0, [sp, #0x104]
  745574: b9017be0     	str	w0, [sp, #0x178]
  745578: 14000020     	b	0x7455f8 <G_LoadLevelState(SaveGame*)+0xa9c>
  74557c: b9417be0     	ldr	w0, [sp, #0x178]
  745580: 71007c1f     	cmp	w0, #0x1f
  745584: 540000ed     	b.le	0x7455a0 <G_LoadLevelState(SaveGame*)+0xa44>
  745588: 52800403     	mov	w3, #0x20               // =32
  74558c: b9417be2     	ldr	w2, [sp, #0x178]
  745590: b00053c0     	adrp	x0, 0x11be000 <NAN+0xb8>
  745594: 11096001     	add	w1, w0, #0x258
  745598: 52800020     	mov	w0, #0x1                // =1
  74559c: 9406c37a     	bl	0x8f6384 <Com_Error(int, char*, ...)>
  7455a0: b9417be1     	ldr	w1, [sp, #0x178]
  7455a4: 2a0103e0     	mov	w0, w1
  7455a8: 531f7800     	lsl	w0, w0, #1
  7455ac: 0b010000     	add	w0, w0, w1
  7455b0: 531c6c00     	lsl	w0, w0, #4
  7455b4: 2a0003e1     	mov	w1, w0
  7455b8: 90008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  7455bc: b94e5800     	ldr	w0, [x0, #0xe58]
  7455c0: 11025000     	add	w0, w0, #0x94
  7455c4: 0b000020     	add	w0, w1, w0
  7455c8: 2a0003e0     	mov	w0, w0
  7455cc: 2a0003e2     	mov	w2, w0
  7455d0: 52800601     	mov	w1, #0x30               // =48
  7455d4: b9413fe0     	ldr	w0, [sp, #0x13c]
  7455d8: 941a5646     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  7455dc: 910413e0     	add	x0, sp, #0x104
  7455e0: 2a0003e2     	mov	w2, w0
  7455e4: 52800081     	mov	w1, #0x4                // =4
  7455e8: b9413fe0     	ldr	w0, [sp, #0x13c]
  7455ec: 941a5641     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  7455f0: b94107e0     	ldr	w0, [sp, #0x104]
  7455f4: b9017be0     	str	w0, [sp, #0x178]
  7455f8: b9417be0     	ldr	w0, [sp, #0x178]
  7455fc: b90107e0     	str	w0, [sp, #0x104]
  745600: b9417be0     	ldr	w0, [sp, #0x178]
  745604: 2a2003e0     	mvn	w0, w0
  745608: 531f7c00     	lsr	w0, w0, #31
  74560c: 12001c00     	and	w0, w0, #0xff
  745610: 12000000     	and	w0, w0, #0x1
  745614: 7100001f     	cmp	w0, #0x0
  745618: 54fffb21     	b.ne	0x74557c <G_LoadLevelState(SaveGame*)+0xa20>
  74561c: b9413fe0     	ldr	w0, [sp, #0x13c]
  745620: 97eeeb25     	bl	0x3002b4 <Bot_Load(MemoryFile*)>
  745624: 910413e0     	add	x0, sp, #0x104
  745628: 2a0003e2     	mov	w2, w0
  74562c: 52800081     	mov	w1, #0x4                // =4
  745630: b9413fe0     	ldr	w0, [sp, #0x13c]
  745634: 941a562f     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  745638: b94107e0     	ldr	w0, [sp, #0x104]
  74563c: b9017be0     	str	w0, [sp, #0x178]
  745640: 14000110     	b	0x745a80 <G_LoadLevelState(SaveGame*)+0xf24>
  745644: 90008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  745648: b94e5800     	ldr	w0, [x0, #0xe58]
  74564c: b9404801     	ldr	w1, [x0, #0x48]
  745650: b9417be0     	ldr	w0, [sp, #0x178]
  745654: 6b00003f     	cmp	w1, w0
  745658: 540000aa     	b.ge	0x74566c <G_LoadLevelState(SaveGame*)+0xb10>
  74565c: b00053c0     	adrp	x0, 0x11be000 <NAN+0xb8>
  745660: 110a6001     	add	w1, w0, #0x298
  745664: 52800020     	mov	w0, #0x1                // =1
  745668: 9406c347     	bl	0x8f6384 <Com_Error(int, char*, ...)>
  74566c: 90008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  745670: b94e5800     	ldr	w0, [x0, #0xe58]
  745674: b9400002     	ldr	w2, [x0]
  745678: b9417be1     	ldr	w1, [sp, #0x178]
  74567c: 528b0100     	mov	w0, #0x5808             // =22536
  745680: 1b007c20     	mul	w0, w1, w0
  745684: 2a0203e1     	mov	w1, w2
  745688: 0b010000     	add	w0, w0, w1
  74568c: b9011be0     	str	w0, [sp, #0x118]
  745690: b9413fe3     	ldr	w3, [sp, #0x13c]
  745694: 528b0102     	mov	w2, #0x5808             // =22536
  745698: b9411be1     	ldr	w1, [sp, #0x118]
  74569c: b0008de0     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  7456a0: b94c1800     	ldr	w0, [x0, #0xc18]
  7456a4: 94001409     	bl	0x74a6c8 <G_ReadStruct(saveField_t*, unsigned char*, int, MemoryFile*)>
  7456a8: b9417be1     	ldr	w1, [sp, #0x178]
  7456ac: 529c3000     	mov	w0, #0xe180             // =57728
  7456b0: 72a00080     	movk	w0, #0x4, lsl #16
  7456b4: 1b007c20     	mul	w0, w1, w0
  7456b8: b900b3e0     	str	w0, [sp, #0xb0]
  7456bc: b0008de0     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  7456c0: b94cc000     	ldr	w0, [x0, #0xcc0]
  7456c4: b946c002     	ldr	w2, [x0, #0x6c0]
  7456c8: b9417be1     	ldr	w1, [sp, #0x178]
  7456cc: 529c3000     	mov	w0, #0xe180             // =57728
  7456d0: 72a00080     	movk	w0, #0x4, lsl #16
  7456d4: 1b007c20     	mul	w0, w1, w0
  7456d8: 2a0203e1     	mov	w1, w2
  7456dc: 0b010000     	add	w0, w0, w1
  7456e0: b90117e0     	str	w0, [sp, #0x114]
  7456e4: 90008dc0     	adrp	x0, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  7456e8: b94b4400     	ldr	w0, [x0, #0xb44]
  7456ec: 91402000     	add	x0, x0, #0x8, lsl #12   // =0x8000
  7456f0: b95e1000     	ldr	w0, [x0, #0x1e10]
  7456f4: 2a0003e2     	mov	w2, w0
  7456f8: 90008dc0     	adrp	x0, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  7456fc: b94b4400     	ldr	w0, [x0, #0xb44]
  745700: 91402000     	add	x0, x0, #0x8, lsl #12   // =0x8000
  745704: b95e1401     	ldr	w1, [x0, #0x1e14]
  745708: b9417be0     	ldr	w0, [sp, #0x178]
  74570c: 1b007c20     	mul	w0, w1, w0
  745710: 0b000040     	add	w0, w2, w0
  745714: 2a0003e1     	mov	w1, w0
  745718: b94117e0     	ldr	w0, [sp, #0x114]
  74571c: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  745720: b9159401     	str	w1, [x0, #0x1594]
  745724: b94117e0     	ldr	w0, [sp, #0x114]
  745728: 91410000     	add	x0, x0, #0x40, lsl #12  // =0x40000
  74572c: 79450801     	ldrh	w1, [x0, #0x284]
  745730: b9411be0     	ldr	w0, [sp, #0x118]
  745734: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  745738: 79284801     	strh	w1, [x0, #0x1424]
  74573c: b9417be0     	ldr	w0, [sp, #0x178]
  745740: 2a0003e1     	mov	w1, w0
  745744: b9413fe0     	ldr	w0, [sp, #0x13c]
  745748: 97f5c225     	bl	0x4b5fdc <ReadClientInfo(MemoryFile*, unsigned int)>
  74574c: d0008dc0     	adrp	x0, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  745750: b94a1c00     	ldr	w0, [x0, #0xa1c]
  745754: b9400000     	ldr	w0, [x0]
  745758: b90153e0     	str	w0, [sp, #0x150]
  74575c: b9401fe0     	ldr	w0, [sp, #0x1c]
  745760: 39404000     	ldrb	w0, [x0, #0x10]
  745764: 7100001f     	cmp	w0, #0x0
  745768: 540017a1     	b.ne	0x745a5c <G_LoadLevelState(SaveGame*)+0xf00>
  74576c: b0008de0     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  745770: b944f400     	ldr	w0, [x0, #0x4f4]
  745774: b9400000     	ldr	w0, [x0]
  745778: 12001c00     	and	w0, w0, #0xff
  74577c: 121e0000     	and	w0, w0, #0x4
  745780: 39044fe0     	strb	w0, [sp, #0x113]
  745784: b94117e0     	ldr	w0, [sp, #0x114]
  745788: b9400001     	ldr	w1, [x0]
  74578c: b94117e0     	ldr	w0, [sp, #0x114]
  745790: b906f001     	str	w1, [x0, #0x6f0]
  745794: b94117e0     	ldr	w0, [sp, #0x114]
  745798: 52800041     	mov	w1, #0x2                // =2
  74579c: b9000001     	str	w1, [x0]
  7457a0: b94117e0     	ldr	w0, [sp, #0x114]
  7457a4: 91410000     	add	x0, x0, #0x40, lsl #12  // =0x40000
  7457a8: b94153e1     	ldr	w1, [sp, #0x150]
  7457ac: b9028c01     	str	w1, [x0, #0x28c]
  7457b0: b0008de0     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  7457b4: b94cc000     	ldr	w0, [x0, #0xcc0]
  7457b8: b946b001     	ldr	w1, [x0, #0x6b0]
  7457bc: b94117e0     	ldr	w0, [sp, #0x114]
  7457c0: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  7457c4: b915ec01     	str	w1, [x0, #0x15ec]
  7457c8: b0008de0     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  7457cc: b94cc000     	ldr	w0, [x0, #0xcc0]
  7457d0: b946b001     	ldr	w1, [x0, #0x6b0]
  7457d4: b94117e0     	ldr	w0, [sp, #0x114]
  7457d8: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  7457dc: b915f001     	str	w1, [x0, #0x15f0]
  7457e0: b9411be0     	ldr	w0, [sp, #0x118]
  7457e4: bd41f81f     	ldr	s31, [x0, #0x1f8]
  7457e8: b9411be0     	ldr	w0, [sp, #0x118]
  7457ec: bd00981f     	str	s31, [x0, #0x98]
  7457f0: b9411be0     	ldr	w0, [sp, #0x118]
  7457f4: bd41fc1f     	ldr	s31, [x0, #0x1fc]
  7457f8: b9411be0     	ldr	w0, [sp, #0x118]
  7457fc: bd009c1f     	str	s31, [x0, #0x9c]
  745800: b9411be0     	ldr	w0, [sp, #0x118]
  745804: bd42001f     	ldr	s31, [x0, #0x200]
  745808: b9411be0     	ldr	w0, [sp, #0x118]
  74580c: bd00a01f     	str	s31, [x0, #0xa0]
  745810: b9411be0     	ldr	w0, [sp, #0x118]
  745814: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  745818: b9550400     	ldr	w0, [x0, #0x1504]
  74581c: b9010fe0     	str	w0, [sp, #0x10c]
  745820: 39444fe0     	ldrb	w0, [sp, #0x113]
  745824: 121e0000     	and	w0, w0, #0x4
  745828: 7100001f     	cmp	w0, #0x0
  74582c: 540011c1     	b.ne	0x745a64 <G_LoadLevelState(SaveGame*)+0xf08>
  745830: b0008de0     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  745834: b94cc000     	ldr	w0, [x0, #0xcc0]
  745838: b946c001     	ldr	w1, [x0, #0x6c0]
  74583c: 52805280     	mov	w0, #0x294              // =660
  745840: 72a00080     	movk	w0, #0x4, lsl #16
  745844: 0b000020     	add	w0, w1, w0
  745848: 2a0003e1     	mov	w1, w0
  74584c: b940b3e0     	ldr	w0, [sp, #0xb0]
  745850: 51003000     	sub	w0, w0, #0xc
  745854: 0b010000     	add	w0, w0, w1
  745858: 2a0003e0     	mov	w0, w0
  74585c: b9400000     	ldr	w0, [x0]
  745860: 7100001f     	cmp	w0, #0x0
  745864: 54001001     	b.ne	0x745a64 <G_LoadLevelState(SaveGame*)+0xf08>
  745868: b9417be1     	ldr	w1, [sp, #0x178]
  74586c: f0008de2     	adrp	x2, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  745870: b944a042     	ldr	w2, [x2, #0x4a0]
  745874: 2a0103e0     	mov	w0, w1
  745878: 531d7000     	lsl	w0, w0, #3
  74587c: 0b010000     	add	w0, w0, w1
  745880: 531d7000     	lsl	w0, w0, #3
  745884: 11014000     	add	w0, w0, #0x50
  745888: 93407c00     	sxtw	x0, w0
  74588c: 8b000040     	add	x0, x2, x0
  745890: f9400c00     	ldr	x0, [x0, #0x18]
  745894: b90153e0     	str	w0, [sp, #0x150]
  745898: b9417be1     	ldr	w1, [sp, #0x178]
  74589c: 2a0103e0     	mov	w0, w1
  7458a0: 531d7000     	lsl	w0, w0, #3
  7458a4: 0b010000     	add	w0, w0, w1
  7458a8: 531d7000     	lsl	w0, w0, #3
  7458ac: 11014001     	add	w1, w0, #0x50
  7458b0: f0008de0     	adrp	x0, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  7458b4: b944a000     	ldr	w0, [x0, #0x4a0]
  7458b8: 0b000020     	add	w0, w1, w0
  7458bc: 11006000     	add	w0, w0, #0x18
  7458c0: 2a0003e0     	mov	w0, w0
  7458c4: 11001000     	add	w0, w0, #0x4
  7458c8: 2a0003e0     	mov	w0, w0
  7458cc: b9400000     	ldr	w0, [x0]
  7458d0: b90167e0     	str	w0, [sp, #0x164]
  7458d4: b94153e0     	ldr	w0, [sp, #0x150]
  7458d8: 7100001f     	cmp	w0, #0x0
  7458dc: 54000181     	b.ne	0x74590c <G_LoadLevelState(SaveGame*)+0xdb0>
  7458e0: b94167e0     	ldr	w0, [sp, #0x164]
  7458e4: 7100001f     	cmp	w0, #0x0
  7458e8: 54000121     	b.ne	0x74590c <G_LoadLevelState(SaveGame*)+0xdb0>
  7458ec: b9417be4     	ldr	w4, [sp, #0x178]
  7458f0: 52800003     	mov	w3, #0x0                // =0
  7458f4: 52800002     	mov	w2, #0x0                // =0
  7458f8: b00053c0     	adrp	x0, 0x11be000 <NAN+0xb8>
  7458fc: 110b2001     	add	w1, w0, #0x2c8
  745900: 52800340     	mov	w0, #0x1a               // =26
  745904: 9406ca78     	bl	0x8f82e4 <Com_PrintError(int, char*, ...)>
  745908: 14000057     	b	0x745a64 <G_LoadLevelState(SaveGame*)+0xf08>
  74590c: b90163ff     	str	wzr, [sp, #0x160]
  745910: 90008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  745914: b94b6c00     	ldr	w0, [x0, #0xb6c]
  745918: 11090000     	add	w0, w0, #0x240
  74591c: b9016be0     	str	w0, [sp, #0x168]
  745920: b9416be0     	ldr	w0, [sp, #0x168]
  745924: 5100e000     	sub	w0, w0, #0x38
  745928: 2a0003e0     	mov	w0, w0
  74592c: 39400000     	ldrb	w0, [x0]
  745930: 7100041f     	cmp	w0, #0x1
  745934: 540005e9     	b.ls	0x7459f0 <G_LoadLevelState(SaveGame*)+0xe94>
  745938: b9416be0     	ldr	w0, [sp, #0x168]
  74593c: f9400000     	ldr	x0, [x0]
  745940: 2a0003e1     	mov	w1, w0
  745944: b94153e0     	ldr	w0, [sp, #0x150]
  745948: 6b01001f     	cmp	w0, w1
  74594c: 54000521     	b.ne	0x7459f0 <G_LoadLevelState(SaveGame*)+0xe94>
  745950: b9416be0     	ldr	w0, [sp, #0x168]
  745954: 11001000     	add	w0, w0, #0x4
  745958: 2a0003e0     	mov	w0, w0
  74595c: b9400000     	ldr	w0, [x0]
  745960: b94167e1     	ldr	w1, [sp, #0x164]
  745964: 6b00003f     	cmp	w1, w0
  745968: 54000441     	b.ne	0x7459f0 <G_LoadLevelState(SaveGame*)+0xe94>
  74596c: b94163e0     	ldr	w0, [sp, #0x160]
  745970: 3100041f     	cmn	w0, #0x1
  745974: 540005a0     	b.eq	0x745a28 <G_LoadLevelState(SaveGame*)+0xecc>
  745978: 90008e01     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  74597c: b94b6c21     	ldr	w1, [x1, #0xb6c]
  745980: b94163e2     	ldr	w2, [sp, #0x160]
  745984: 52802900     	mov	w0, #0x148              // =328
  745988: 1b007c40     	mul	w0, w2, w0
  74598c: 110bc000     	add	w0, w0, #0x2f0
  745990: 93407c00     	sxtw	x0, w0
  745994: 8b000020     	add	x0, x1, x0
  745998: b9410fe1     	ldr	w1, [sp, #0x10c]
  74599c: b9001001     	str	w1, [x0, #0x10]
  7459a0: 90008e01     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  7459a4: b94b6c21     	ldr	w1, [x1, #0xb6c]
  7459a8: b94163e2     	ldr	w2, [sp, #0x160]
  7459ac: 52802900     	mov	w0, #0x148              // =328
  7459b0: 1b007c40     	mul	w0, w2, w0
  7459b4: 110bc000     	add	w0, w0, #0x2f0
  7459b8: 93407c00     	sxtw	x0, w0
  7459bc: 8b000020     	add	x0, x1, x0
  7459c0: b9410fe1     	ldr	w1, [sp, #0x10c]
  7459c4: b9001401     	str	w1, [x0, #0x14]
  7459c8: 90008e01     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  7459cc: b94b6c21     	ldr	w1, [x1, #0xb6c]
  7459d0: b94163e2     	ldr	w2, [sp, #0x160]
  7459d4: 52802900     	mov	w0, #0x148              // =328
  7459d8: 1b007c40     	mul	w0, w2, w0
  7459dc: 110bc000     	add	w0, w0, #0x2f0
  7459e0: 93407c00     	sxtw	x0, w0
  7459e4: 8b000020     	add	x0, x1, x0
  7459e8: b900181f     	str	wzr, [x0, #0x18]
  7459ec: 1400001e     	b	0x745a64 <G_LoadLevelState(SaveGame*)+0xf08>
  7459f0: b9416be0     	ldr	w0, [sp, #0x168]
  7459f4: 11052000     	add	w0, w0, #0x148
  7459f8: b9016be0     	str	w0, [sp, #0x168]
  7459fc: b94163e0     	ldr	w0, [sp, #0x160]
  745a00: 11000400     	add	w0, w0, #0x1
  745a04: b90163e0     	str	w0, [sp, #0x160]
  745a08: b9416be1     	ldr	w1, [sp, #0x168]
  745a0c: 90008e02     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  745a10: b94b6c42     	ldr	w2, [x2, #0xb6c]
  745a14: 52832a00     	mov	w0, #0x1950             // =6480
  745a18: 0b000040     	add	w0, w2, w0
  745a1c: 6b00003f     	cmp	w1, w0
  745a20: 54fff80b     	b.lt	0x745920 <G_LoadLevelState(SaveGame*)+0xdc4>
  745a24: 14000002     	b	0x745a2c <G_LoadLevelState(SaveGame*)+0xed0>
  745a28: d503201f     	nop
  745a2c: 90008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  745a30: b94b6c00     	ldr	w0, [x0, #0xb6c]
  745a34: 91402000     	add	x0, x0, #0x8, lsl #12   // =0x8000
  745a38: b955c000     	ldr	w0, [x0, #0x15c0]
  745a3c: 2a0003e4     	mov	w4, w0
  745a40: b94167e3     	ldr	w3, [sp, #0x164]
  745a44: b94153e2     	ldr	w2, [sp, #0x150]
  745a48: b00053c0     	adrp	x0, 0x11be000 <NAN+0xb8>
  745a4c: 110c2001     	add	w1, w0, #0x308
  745a50: 52800160     	mov	w0, #0xb                // =11
  745a54: 9406cc4f     	bl	0x8f8b90 <Com_PrintWarning(int, char*, ...)>
  745a58: 14000003     	b	0x745a64 <G_LoadLevelState(SaveGame*)+0xf08>
  745a5c: b9417be0     	ldr	w0, [sp, #0x178]
  745a60: 940b2b9c     	bl	0xa108d0 <ClientUserinfoChanged(unsigned int)>
  745a64: 910413e0     	add	x0, sp, #0x104
  745a68: 2a0003e2     	mov	w2, w0
  745a6c: 52800081     	mov	w1, #0x4                // =4
  745a70: b9413fe0     	ldr	w0, [sp, #0x13c]
  745a74: 941a551f     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  745a78: b94107e0     	ldr	w0, [sp, #0x104]
  745a7c: b9017be0     	str	w0, [sp, #0x178]
  745a80: b9417be0     	ldr	w0, [sp, #0x178]
  745a84: b90107e0     	str	w0, [sp, #0x104]
  745a88: b9417be0     	ldr	w0, [sp, #0x178]
  745a8c: 2a2003e0     	mvn	w0, w0
  745a90: 531f7c00     	lsr	w0, w0, #31
  745a94: 12001c00     	and	w0, w0, #0xff
  745a98: 12000000     	and	w0, w0, #0x1
  745a9c: 7100001f     	cmp	w0, #0x0
  745aa0: 54ffdd21     	b.ne	0x745644 <G_LoadLevelState(SaveGame*)+0xae8>
  745aa4: 528000a0     	mov	w0, #0x5                // =5
  745aa8: b90153e0     	str	w0, [sp, #0x150]
  745aac: b94143e0     	ldr	w0, [sp, #0x140]
  745ab0: 39529400     	ldrb	w0, [x0, #0x4a5]
  745ab4: 7100001f     	cmp	w0, #0x0
  745ab8: 54000441     	b.ne	0x745b40 <G_LoadLevelState(SaveGame*)+0xfe4>
  745abc: b9413fe0     	ldr	w0, [sp, #0x13c]
  745ac0: b9400000     	ldr	w0, [x0]
  745ac4: b90137e0     	str	w0, [sp, #0x134]
  745ac8: b94143e0     	ldr	w0, [sp, #0x140]
  745acc: 528000a1     	mov	w1, #0x5                // =5
  745ad0: b9049401     	str	w1, [x0, #0x494]
  745ad4: b94143e0     	ldr	w0, [sp, #0x140]
  745ad8: b9049c1f     	str	wzr, [x0, #0x49c]
  745adc: b94143e0     	ldr	w0, [sp, #0x140]
  745ae0: b904a01f     	str	wzr, [x0, #0x4a0]
  745ae4: b90167ff     	str	wzr, [sp, #0x164]
  745ae8: b94167e0     	ldr	w0, [sp, #0x164]
  745aec: b94137e1     	ldr	w1, [sp, #0x134]
  745af0: 0b000020     	add	w0, w1, w0
  745af4: 2a0003e0     	mov	w0, w0
  745af8: b9400000     	ldr	w0, [x0]
  745afc: b94167e1     	ldr	w1, [sp, #0x164]
  745b00: 0b000020     	add	w0, w1, w0
  745b04: b90167e0     	str	w0, [sp, #0x164]
  745b08: b94153e0     	ldr	w0, [sp, #0x150]
  745b0c: 51000400     	sub	w0, w0, #0x1
  745b10: b90153e0     	str	w0, [sp, #0x150]
  745b14: b94153e0     	ldr	w0, [sp, #0x150]
  745b18: 7100001f     	cmp	w0, #0x0
  745b1c: 54fffe61     	b.ne	0x745ae8 <G_LoadLevelState(SaveGame*)+0xf8c>
  745b20: b94167e0     	ldr	w0, [sp, #0x164]
  745b24: 11001001     	add	w1, w0, #0x4
  745b28: b94143e0     	ldr	w0, [sp, #0x140]
  745b2c: b9048801     	str	w1, [x0, #0x488]
  745b30: b94143e0     	ldr	w0, [sp, #0x140]
  745b34: b904ac1f     	str	wzr, [x0, #0x4ac]
  745b38: b94143e0     	ldr	w0, [sp, #0x140]
  745b3c: b904901f     	str	wzr, [x0, #0x490]
  745b40: 910413e0     	add	x0, sp, #0x104
  745b44: 2a0003e2     	mov	w2, w0
  745b48: 52800081     	mov	w1, #0x4                // =4
  745b4c: b9413fe0     	ldr	w0, [sp, #0x13c]
  745b50: 941a54e8     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  745b54: b94107e0     	ldr	w0, [sp, #0x104]
  745b58: b9017be0     	str	w0, [sp, #0x178]
  745b5c: b9417be0     	ldr	w0, [sp, #0x178]
  745b60: 7100001f     	cmp	w0, #0x0
  745b64: 540000aa     	b.ge	0x745b78 <G_LoadLevelState(SaveGame*)+0x101c>
  745b68: 90008e00     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  745b6c: b94e5800     	ldr	w0, [x0, #0xe58]
  745b70: b900401f     	str	wzr, [x0, #0x40]
  745b74: 14000062     	b	0x745cfc <G_LoadLevelState(SaveGame*)+0x11a0>
  745b78: b9417be0     	ldr	w0, [sp, #0x178]
  745b7c: b90107e0     	str	w0, [sp, #0x104]
  745b80: b9417be0     	ldr	w0, [sp, #0x178]
  745b84: 7110001f     	cmp	w0, #0x400
  745b88: 540000cd     	b.le	0x745ba0 <G_LoadLevelState(SaveGame*)+0x1044>
  745b8c: b9417be2     	ldr	w2, [sp, #0x178]
  745b90: b00053c0     	adrp	x0, 0x11be000 <NAN+0xb8>
  745b94: 110ce001     	add	w1, w0, #0x338
  745b98: 52800020     	mov	w0, #0x1                // =1
  745b9c: 9406c1fa     	bl	0x8f6384 <Com_Error(int, char*, ...)>
  745ba0: b9417be1     	ldr	w1, [sp, #0x178]
  745ba4: 52806380     	mov	w0, #0x31c              // =796
  745ba8: 1b007c21     	mul	w1, w1, w0
  745bac: d0008de0     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  745bb0: b947d400     	ldr	w0, [x0, #0x7d4]
  745bb4: 0b000020     	add	w0, w1, w0
  745bb8: 2a0003e0     	mov	w0, w0
  745bbc: 940d18c9     	bl	0xa8bee0 <G_DObjLoad(gentity_t*)>
  745bc0: b9417be0     	ldr	w0, [sp, #0x178]
  745bc4: 90008dc1     	adrp	x1, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  745bc8: b9403821     	ldr	w1, [x1, #0x38]
  745bcc: 531f7800     	lsl	w0, w0, #1
  745bd0: 93407c00     	sxtw	x0, w0
  745bd4: 78e06820     	ldrsh	w0, [x1, x0]
  745bd8: 7100001f     	cmp	w0, #0x0
  745bdc: 54000141     	b.ne	0x745c04 <G_LoadLevelState(SaveGame*)+0x10a8>
  745be0: b90157ff     	str	wzr, [sp, #0x154]
  745be4: 14000002     	b	0x745bec <G_LoadLevelState(SaveGame*)+0x1090>
  745be8: d503201f     	nop
  745bec: b9417be2     	ldr	w2, [sp, #0x178]
  745bf0: b00053c0     	adrp	x0, 0x11be000 <NAN+0xb8>
  745bf4: 110da001     	add	w1, w0, #0x368
  745bf8: 52800020     	mov	w0, #0x1                // =1
  745bfc: 9406c1e2     	bl	0x8f6384 <Com_Error(int, char*, ...)>
  745c00: 14000011     	b	0x745c44 <G_LoadLevelState(SaveGame*)+0x10e8>
  745c04: b9417be0     	ldr	w0, [sp, #0x178]
  745c08: 90008dc1     	adrp	x1, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  745c0c: b9403821     	ldr	w1, [x1, #0x38]
  745c10: 531f7800     	lsl	w0, w0, #1
  745c14: 93407c00     	sxtw	x0, w0
  745c18: 78e06820     	ldrsh	w0, [x1, x0]
  745c1c: 2a0003e1     	mov	w1, w0
  745c20: 52800f80     	mov	w0, #0x7c               // =124
  745c24: 1b007c21     	mul	w1, w1, w0
  745c28: b0008dc0     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  745c2c: b9452000     	ldr	w0, [x0, #0x520]
  745c30: 0b000020     	add	w0, w1, w0
  745c34: b90157e0     	str	w0, [sp, #0x154]
  745c38: b94157e0     	ldr	w0, [sp, #0x154]
  745c3c: 7100001f     	cmp	w0, #0x0
  745c40: 54fffd40     	b.eq	0x745be8 <G_LoadLevelState(SaveGame*)+0x108c>
  745c44: b9413fe1     	ldr	w1, [sp, #0x13c]
  745c48: b94157e0     	ldr	w0, [sp, #0x154]
  745c4c: 9422c183     	bl	0xff6258 <XAnimLoadAnimTree(DObj*, MemoryFile*)>
  745c50: b9014bff     	str	wzr, [sp, #0x148]
  745c54: 910073e0     	add	x0, sp, #0x1c
  745c58: 2a0003e2     	mov	w2, w0
  745c5c: 52800081     	mov	w1, #0x4                // =4
  745c60: b9413fe0     	ldr	w0, [sp, #0x13c]
  745c64: 941a54a3     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  745c68: 910183e0     	add	x0, sp, #0x60
  745c6c: 2a0003e1     	mov	w1, w0
  745c70: b9414be0     	ldr	w0, [sp, #0x148]
  745c74: 531e7400     	lsl	w0, w0, #2
  745c78: 0b000020     	add	w0, w1, w0
  745c7c: 2a0003e0     	mov	w0, w0
  745c80: b9401fe1     	ldr	w1, [sp, #0x1c]
  745c84: b9000001     	str	w1, [x0]
  745c88: b9414be0     	ldr	w0, [sp, #0x148]
  745c8c: 11000400     	add	w0, w0, #0x1
  745c90: b9014be0     	str	w0, [sp, #0x148]
  745c94: b9414be0     	ldr	w0, [sp, #0x148]
  745c98: 7100101f     	cmp	w0, #0x4
  745c9c: 54fffdc9     	b.ls	0x745c54 <G_LoadLevelState(SaveGame*)+0x10f8>
  745ca0: b94157e0     	ldr	w0, [sp, #0x154]
  745ca4: 11017000     	add	w0, w0, #0x5c
  745ca8: 2a0003e0     	mov	w0, w0
  745cac: f94033e1     	ldr	x1, [sp, #0x60]
  745cb0: f9000001     	str	x1, [x0]
  745cb4: b94157e0     	ldr	w0, [sp, #0x154]
  745cb8: 11017000     	add	w0, w0, #0x5c
  745cbc: 2a0003e0     	mov	w0, w0
  745cc0: 11002000     	add	w0, w0, #0x8
  745cc4: 2a0003e0     	mov	w0, w0
  745cc8: f94093e1     	ldr	x1, [sp, #0x120]
  745ccc: f9000001     	str	x1, [x0]
  745cd0: b94157e0     	ldr	w0, [sp, #0x154]
  745cd4: b9411fe1     	ldr	w1, [sp, #0x11c]
  745cd8: b9006c01     	str	w1, [x0, #0x6c]
  745cdc: 910413e0     	add	x0, sp, #0x104
  745ce0: 2a0003e2     	mov	w2, w0
  745ce4: 52800081     	mov	w1, #0x4                // =4
  745ce8: b9413fe0     	ldr	w0, [sp, #0x13c]
  745cec: 941a5481     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  745cf0: b94107e0     	ldr	w0, [sp, #0x104]
  745cf4: b9017be0     	str	w0, [sp, #0x178]
  745cf8: 17ffff99     	b	0x745b5c <G_LoadLevelState(SaveGame*)+0x1000>
  745cfc: a8d87bfd     	ldp	x29, x30, [sp], #0x180
  745d00: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00745d04 <G_LoadMainState(SaveGame*)>:
  745d04: a9ba7bfd     	stp	x29, x30, [sp, #-0x60]!
  745d08: 910003fd     	mov	x29, sp
  745d0c: b9001fe0     	str	w0, [sp, #0x1c]
  745d10: b9401fe0     	ldr	w0, [sp, #0x1c]
  745d14: 11120000     	add	w0, w0, #0x480
  745d18: b90047e0     	str	w0, [sp, #0x44]
  745d1c: b9401fe0     	ldr	w0, [sp, #0x1c]
  745d20: 39529400     	ldrb	w0, [x0, #0x4a5]
  745d24: 7100001f     	cmp	w0, #0x0
  745d28: 54000441     	b.ne	0x745db0 <G_LoadMainState(SaveGame*)+0xac>
  745d2c: 52800080     	mov	w0, #0x4                // =4
  745d30: b90057e0     	str	w0, [sp, #0x54]
  745d34: b9401fe0     	ldr	w0, [sp, #0x1c]
  745d38: 52800081     	mov	w1, #0x4                // =4
  745d3c: b9049401     	str	w1, [x0, #0x494]
  745d40: b9401fe0     	ldr	w0, [sp, #0x1c]
  745d44: b9049c1f     	str	wzr, [x0, #0x49c]
  745d48: b9401fe0     	ldr	w0, [sp, #0x1c]
  745d4c: b904a01f     	str	wzr, [x0, #0x4a0]
  745d50: b9005fff     	str	wzr, [sp, #0x5c]
  745d54: b94047e0     	ldr	w0, [sp, #0x44]
  745d58: b9400001     	ldr	w1, [x0]
  745d5c: b9405fe0     	ldr	w0, [sp, #0x5c]
  745d60: 0b010000     	add	w0, w0, w1
  745d64: 2a0003e0     	mov	w0, w0
  745d68: b9400000     	ldr	w0, [x0]
  745d6c: b9405fe1     	ldr	w1, [sp, #0x5c]
  745d70: 0b000020     	add	w0, w1, w0
  745d74: b9005fe0     	str	w0, [sp, #0x5c]
  745d78: b94057e0     	ldr	w0, [sp, #0x54]
  745d7c: 51000400     	sub	w0, w0, #0x1
  745d80: b90057e0     	str	w0, [sp, #0x54]
  745d84: b94057e0     	ldr	w0, [sp, #0x54]
  745d88: 7100001f     	cmp	w0, #0x0
  745d8c: 54fffe41     	b.ne	0x745d54 <G_LoadMainState(SaveGame*)+0x50>
  745d90: b9405fe0     	ldr	w0, [sp, #0x5c]
  745d94: 11001001     	add	w1, w0, #0x4
  745d98: b9401fe0     	ldr	w0, [sp, #0x1c]
  745d9c: b9048801     	str	w1, [x0, #0x488]
  745da0: b9401fe0     	ldr	w0, [sp, #0x1c]
  745da4: b904ac1f     	str	wzr, [x0, #0x4ac]
  745da8: b9401fe0     	ldr	w0, [sp, #0x1c]
  745dac: b904901f     	str	wzr, [x0, #0x490]
  745db0: 940c66e1     	bl	0xa5f934 <GScr_FreeScripts()>
  745db4: b94047e0     	ldr	w0, [sp, #0x44]
  745db8: 940726e8     	bl	0x90f958 <Scr_LoadPre(MemoryFile*)>
  745dbc: b9401fe0     	ldr	w0, [sp, #0x1c]
  745dc0: 39529400     	ldrb	w0, [x0, #0x4a5]
  745dc4: 7100001f     	cmp	w0, #0x0
  745dc8: 54000441     	b.ne	0x745e50 <G_LoadMainState(SaveGame*)+0x14c>
  745dcc: 52800040     	mov	w0, #0x2                // =2
  745dd0: b90057e0     	str	w0, [sp, #0x54]
  745dd4: b9401fe0     	ldr	w0, [sp, #0x1c]
  745dd8: 52800041     	mov	w1, #0x2                // =2
  745ddc: b9049401     	str	w1, [x0, #0x494]
  745de0: b9401fe0     	ldr	w0, [sp, #0x1c]
  745de4: b9049c1f     	str	wzr, [x0, #0x49c]
  745de8: b9401fe0     	ldr	w0, [sp, #0x1c]
  745dec: b904a01f     	str	wzr, [x0, #0x4a0]
  745df0: b9005fff     	str	wzr, [sp, #0x5c]
  745df4: b94047e0     	ldr	w0, [sp, #0x44]
  745df8: b9400001     	ldr	w1, [x0]
  745dfc: b9405fe0     	ldr	w0, [sp, #0x5c]
  745e00: 0b010000     	add	w0, w0, w1
  745e04: 2a0003e0     	mov	w0, w0
  745e08: b9400000     	ldr	w0, [x0]
  745e0c: b9405fe1     	ldr	w1, [sp, #0x5c]
  745e10: 0b000020     	add	w0, w1, w0
  745e14: b9005fe0     	str	w0, [sp, #0x5c]
  745e18: b94057e0     	ldr	w0, [sp, #0x54]
  745e1c: 51000400     	sub	w0, w0, #0x1
  745e20: b90057e0     	str	w0, [sp, #0x54]
  745e24: b94057e0     	ldr	w0, [sp, #0x54]
  745e28: 7100001f     	cmp	w0, #0x0
  745e2c: 54fffe41     	b.ne	0x745df4 <G_LoadMainState(SaveGame*)+0xf0>
  745e30: b9405fe0     	ldr	w0, [sp, #0x5c]
  745e34: 11001001     	add	w1, w0, #0x4
  745e38: b9401fe0     	ldr	w0, [sp, #0x1c]
  745e3c: b9048801     	str	w1, [x0, #0x488]
  745e40: b9401fe0     	ldr	w0, [sp, #0x1c]
  745e44: b904ac1f     	str	wzr, [x0, #0x4ac]
  745e48: b9401fe0     	ldr	w0, [sp, #0x1c]
  745e4c: b904901f     	str	wzr, [x0, #0x490]
  745e50: b94047e0     	ldr	w0, [sp, #0x44]
  745e54: 9403084b     	bl	0x807f80 <LoadWeapons(MemoryFile*)>
  745e58: b94047e0     	ldr	w0, [sp, #0x44]
  745e5c: 940c5ca7     	bl	0xa5d0f8 <Scr_LoadScoreInfo(MemoryFile*)>
  745e60: b94047e0     	ldr	w0, [sp, #0x44]
  745e64: 940ccedc     	bl	0xa799d4 <SpawnSystem_Load(MemoryFile*)>
  745e68: b94047e0     	ldr	w0, [sp, #0x44]
  745e6c: 9410c36c     	bl	0xb76c1c <GlassesServer__Load(MemoryFile*)>
  745e70: b94047e0     	ldr	w0, [sp, #0x44]
  745e74: 940c48dd     	bl	0xa581e8 <ReadPathNodes(MemoryFile*)>
  745e78: b0008e00     	adrp	x0, 0x1906000 <_GLOBAL_OFFSET_TABLE_+0x9a98>
  745e7c: b9401400     	ldr	w0, [x0, #0x14]
  745e80: b9400000     	ldr	w0, [x0]
  745e84: f100001f     	cmp	x0, #0x0
  745e88: 54000061     	b.ne	0x745e94 <G_LoadMainState(SaveGame*)+0x190>
  745e8c: b9005bff     	str	wzr, [sp, #0x58]
  745e90: 1400002b     	b	0x745f3c <G_LoadMainState(SaveGame*)+0x238>
  745e94: b0008e00     	adrp	x0, 0x1906000 <_GLOBAL_OFFSET_TABLE_+0x9a98>
  745e98: b9401400     	ldr	w0, [x0, #0x14]
  745e9c: b9400000     	ldr	w0, [x0]
  745ea0: b9401000     	ldr	w0, [x0, #0x10]
  745ea4: b90043e0     	str	w0, [sp, #0x40]
  745ea8: b94043e0     	ldr	w0, [sp, #0x40]
  745eac: 7100181f     	cmp	w0, #0x6
  745eb0: 54000080     	b.eq	0x745ec0 <G_LoadMainState(SaveGame*)+0x1bc>
  745eb4: b94043e0     	ldr	w0, [sp, #0x40]
  745eb8: 71001c1f     	cmp	w0, #0x7
  745ebc: 540000e1     	b.ne	0x745ed8 <G_LoadMainState(SaveGame*)+0x1d4>
  745ec0: b0008e00     	adrp	x0, 0x1906000 <_GLOBAL_OFFSET_TABLE_+0x9a98>
  745ec4: b9401400     	ldr	w0, [x0, #0x14]
  745ec8: b9400000     	ldr	w0, [x0]
  745ecc: b9401800     	ldr	w0, [x0, #0x18]
  745ed0: b9005be0     	str	w0, [sp, #0x58]
  745ed4: 1400001a     	b	0x745f3c <G_LoadMainState(SaveGame*)+0x238>
  745ed8: b94043e0     	ldr	w0, [sp, #0x40]
  745edc: 7100041f     	cmp	w0, #0x1
  745ee0: 540000e1     	b.ne	0x745efc <G_LoadMainState(SaveGame*)+0x1f8>
  745ee4: b0008e00     	adrp	x0, 0x1906000 <_GLOBAL_OFFSET_TABLE_+0x9a98>
  745ee8: b9401400     	ldr	w0, [x0, #0x14]
  745eec: b9400000     	ldr	w0, [x0]
  745ef0: 39406000     	ldrb	w0, [x0, #0x18]
  745ef4: b9005be0     	str	w0, [sp, #0x58]
  745ef8: 14000011     	b	0x745f3c <G_LoadMainState(SaveGame*)+0x238>
  745efc: b94043e0     	ldr	w0, [sp, #0x40]
  745f00: 7100081f     	cmp	w0, #0x2
  745f04: 54000101     	b.ne	0x745f24 <G_LoadMainState(SaveGame*)+0x220>
  745f08: b0008e00     	adrp	x0, 0x1906000 <_GLOBAL_OFFSET_TABLE_+0x9a98>
  745f0c: b9401400     	ldr	w0, [x0, #0x14]
  745f10: b9400000     	ldr	w0, [x0]
  745f14: bd40181f     	ldr	s31, [x0, #0x18]
  745f18: 7ea1bbff     	fcvtzu	s31, s31
  745f1c: bd005bff     	str	s31, [sp, #0x58]
  745f20: 14000007     	b	0x745f3c <G_LoadMainState(SaveGame*)+0x238>
  745f24: b0008e00     	adrp	x0, 0x1906000 <_GLOBAL_OFFSET_TABLE_+0x9a98>
  745f28: b9401400     	ldr	w0, [x0, #0x14]
  745f2c: b9400000     	ldr	w0, [x0]
  745f30: b9401800     	ldr	w0, [x0, #0x18]
  745f34: 94128556     	bl	0xbe748c <atoi(char*)>
  745f38: b9005be0     	str	w0, [sp, #0x58]
  745f3c: b9405be0     	ldr	w0, [sp, #0x58]
  745f40: 7100001f     	cmp	w0, #0x0
  745f44: 54001d6d     	b.le	0x7462f0 <G_LoadMainState(SaveGame*)+0x5ec>
  745f48: b9005fff     	str	wzr, [sp, #0x5c]
  745f4c: b9405be0     	ldr	w0, [sp, #0x58]
  745f50: b90053e0     	str	w0, [sp, #0x50]
  745f54: b0008de0     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  745f58: b94cc000     	ldr	w0, [x0, #0xcc0]
  745f5c: b946c000     	ldr	w0, [x0, #0x6c0]
  745f60: 1101b000     	add	w0, w0, #0x6c
  745f64: 2a0003e1     	mov	w1, w0
  745f68: b9405fe0     	ldr	w0, [sp, #0x5c]
  745f6c: 5101b000     	sub	w0, w0, #0x6c
  745f70: 0b010000     	add	w0, w0, w1
  745f74: b9003fe0     	str	w0, [sp, #0x3c]
  745f78: b9403fe0     	ldr	w0, [sp, #0x3c]
  745f7c: 3900001f     	strb	wzr, [x0]
  745f80: b9403fe0     	ldr	w0, [sp, #0x3c]
  745f84: 11000400     	add	w0, w0, #0x1
  745f88: 2a0003e0     	mov	w0, w0
  745f8c: 3900001f     	strb	wzr, [x0]
  745f90: b9403fe0     	ldr	w0, [sp, #0x3c]
  745f94: 11000800     	add	w0, w0, #0x2
  745f98: 2a0003e0     	mov	w0, w0
  745f9c: 3900001f     	strb	wzr, [x0]
  745fa0: b9403fe0     	ldr	w0, [sp, #0x3c]
  745fa4: 11000c00     	add	w0, w0, #0x3
  745fa8: 2a0003e0     	mov	w0, w0
  745fac: 3900001f     	strb	wzr, [x0]
  745fb0: b9405fe1     	ldr	w1, [sp, #0x5c]
  745fb4: 529c3000     	mov	w0, #0xe180             // =57728
  745fb8: 72a00080     	movk	w0, #0x4, lsl #16
  745fbc: 0b000020     	add	w0, w1, w0
  745fc0: b9005fe0     	str	w0, [sp, #0x5c]
  745fc4: b94053e0     	ldr	w0, [sp, #0x50]
  745fc8: 51000400     	sub	w0, w0, #0x1
  745fcc: b90053e0     	str	w0, [sp, #0x50]
  745fd0: b94053e0     	ldr	w0, [sp, #0x50]
  745fd4: 7100001f     	cmp	w0, #0x0
  745fd8: 54fffbe1     	b.ne	0x745f54 <G_LoadMainState(SaveGame*)+0x250>
  745fdc: b9405be0     	ldr	w0, [sp, #0x58]
  745fe0: 7100001f     	cmp	w0, #0x0
  745fe4: 5400186d     	b.le	0x7462f0 <G_LoadMainState(SaveGame*)+0x5ec>
  745fe8: b9004fff     	str	wzr, [sp, #0x4c]
  745fec: b9405be0     	ldr	w0, [sp, #0x58]
  745ff0: b9004be0     	str	w0, [sp, #0x48]
  745ff4: b0008de0     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  745ff8: b94cc000     	ldr	w0, [x0, #0xcc0]
  745ffc: b946c000     	ldr	w0, [x0, #0x6c0]
  746000: 1101b000     	add	w0, w0, #0x6c
  746004: 2a0003e1     	mov	w1, w0
  746008: b9404fe0     	ldr	w0, [sp, #0x4c]
  74600c: 5101b000     	sub	w0, w0, #0x6c
  746010: 0b010000     	add	w0, w0, w1
  746014: b9003fe0     	str	w0, [sp, #0x3c]
  746018: 91009fe0     	add	x0, sp, #0x27
  74601c: 2a0003e2     	mov	w2, w0
  746020: 52800021     	mov	w1, #0x1                // =1
  746024: b94047e0     	ldr	w0, [sp, #0x44]
  746028: 941a53b2     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  74602c: 39409fe0     	ldrb	w0, [sp, #0x27]
  746030: 2a0003e1     	mov	w1, w0
  746034: b9403fe0     	ldr	w0, [sp, #0x3c]
  746038: b9000001     	str	w1, [x0]
  74603c: 39409fe0     	ldrb	w0, [sp, #0x27]
  746040: 7100081f     	cmp	w0, #0x2
  746044: 54001409     	b.ls	0x7462c4 <G_LoadMainState(SaveGame*)+0x5c0>
  746048: 91009be0     	add	x0, sp, #0x26
  74604c: 2a0003e2     	mov	w2, w0
  746050: 52800021     	mov	w1, #0x1                // =1
  746054: b94047e0     	ldr	w0, [sp, #0x44]
  746058: 941a53a6     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  74605c: 39409be2     	ldrb	w2, [sp, #0x26]
  746060: b9403fe1     	ldr	w1, [sp, #0x3c]
  746064: 52805100     	mov	w0, #0x288              // =648
  746068: 72a00080     	movk	w0, #0x4, lsl #16
  74606c: 0b000020     	add	w0, w1, w0
  746070: 2a0003e0     	mov	w0, w0
  746074: 2a0203e1     	mov	w1, w2
  746078: b9000001     	str	w1, [x0]
  74607c: 910083e0     	add	x0, sp, #0x20
  746080: 2a0003e2     	mov	w2, w0
  746084: 52800041     	mov	w1, #0x2                // =2
  746088: b94047e0     	ldr	w0, [sp, #0x44]
  74608c: 941a5399     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  746090: 79c043e0     	ldrsh	w0, [sp, #0x20]
  746094: 7100001f     	cmp	w0, #0x0
  746098: 540009a0     	b.eq	0x7461cc <G_LoadMainState(SaveGame*)+0x4c8>
  74609c: 79c043e0     	ldrsh	w0, [sp, #0x20]
  7460a0: b9005fe0     	str	w0, [sp, #0x5c]
  7460a4: b9405fe0     	ldr	w0, [sp, #0x5c]
  7460a8: 7100001f     	cmp	w0, #0x0
  7460ac: 54000061     	b.ne	0x7460b8 <G_LoadMainState(SaveGame*)+0x3b4>
  7460b0: b9005bff     	str	wzr, [sp, #0x58]
  7460b4: 1400003e     	b	0x7461ac <G_LoadMainState(SaveGame*)+0x4a8>
  7460b8: 90008dc0     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  7460bc: b9478c00     	ldr	w0, [x0, #0x78c]
  7460c0: b9405001     	ldr	w1, [x0, #0x50]
  7460c4: b9405fe0     	ldr	w0, [sp, #0x5c]
  7460c8: 531f7800     	lsl	w0, w0, #1
  7460cc: 0b010000     	add	w0, w0, w1
  7460d0: 2a0003e0     	mov	w0, w0
  7460d4: 79400000     	ldrh	w0, [x0]
  7460d8: b9005be0     	str	w0, [sp, #0x58]
  7460dc: 90008dc0     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  7460e0: b9478c00     	ldr	w0, [x0, #0x78c]
  7460e4: b9405001     	ldr	w1, [x0, #0x50]
  7460e8: b9405fe0     	ldr	w0, [sp, #0x5c]
  7460ec: 531f7800     	lsl	w0, w0, #1
  7460f0: 0b010000     	add	w0, w0, w1
  7460f4: 2a0003e0     	mov	w0, w0
  7460f8: 79400000     	ldrh	w0, [x0]
  7460fc: 7100001f     	cmp	w0, #0x0
  746100: 540002e1     	b.ne	0x74615c <G_LoadMainState(SaveGame*)+0x458>
  746104: 9100b3e0     	add	x0, sp, #0x2c
  746108: 2a0003e1     	mov	w1, w0
  74610c: 52800000     	mov	w0, #0x0                // =0
  746110: 97f33ad4     	bl	0x414c60 <AllocVariable(int, unsigned int*)>
  746114: b9003be0     	str	w0, [sp, #0x38]
  746118: b9403be0     	ldr	w0, [sp, #0x38]
  74611c: 52800241     	mov	w1, #0x12               // =18
  746120: b9000401     	str	w1, [x0, #0x4]
  746124: b9403be0     	ldr	w0, [sp, #0x38]
  746128: 7900001f     	strh	wzr, [x0]
  74612c: 90008dc0     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  746130: b9478c00     	ldr	w0, [x0, #0x78c]
  746134: b9405001     	ldr	w1, [x0, #0x50]
  746138: b9405fe0     	ldr	w0, [sp, #0x5c]
  74613c: 531f7800     	lsl	w0, w0, #1
  746140: 0b010000     	add	w0, w0, w1
  746144: 2a0003e0     	mov	w0, w0
  746148: b94037e1     	ldr	w1, [sp, #0x34]
  74614c: 12003c21     	and	w1, w1, #0xffff
  746150: 79000001     	strh	w1, [x0]
  746154: b94037e0     	ldr	w0, [sp, #0x34]
  746158: b9005be0     	str	w0, [sp, #0x58]
  74615c: b0008dc0     	adrp	x0, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  746160: b946f400     	ldr	w0, [x0, #0x6f4]
  746164: b9400001     	ldr	w1, [x0]
  746168: b9405be0     	ldr	w0, [sp, #0x58]
  74616c: 531d7000     	lsl	w0, w0, #3
  746170: 0b010000     	add	w0, w0, w1
  746174: 2a0003e0     	mov	w0, w0
  746178: 79400000     	ldrh	w0, [x0]
  74617c: 13003c00     	sxth	w0, w0
  746180: 11000400     	add	w0, w0, #0x1
  746184: 13003c02     	sxth	w2, w0
  746188: b0008dc0     	adrp	x0, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  74618c: b946f400     	ldr	w0, [x0, #0x6f4]
  746190: b9400001     	ldr	w1, [x0]
  746194: b9405be0     	ldr	w0, [sp, #0x58]
  746198: 531d7000     	lsl	w0, w0, #3
  74619c: 0b010000     	add	w0, w0, w1
  7461a0: 2a0003e0     	mov	w0, w0
  7461a4: 12003c41     	and	w1, w2, #0xffff
  7461a8: 79000001     	strh	w1, [x0]
  7461ac: b9403fe1     	ldr	w1, [sp, #0x3c]
  7461b0: 52805080     	mov	w0, #0x284              // =644
  7461b4: 72a00080     	movk	w0, #0x4, lsl #16
  7461b8: 0b000020     	add	w0, w1, w0
  7461bc: 2a0003e0     	mov	w0, w0
  7461c0: b9405be1     	ldr	w1, [sp, #0x58]
  7461c4: 13003c21     	sxth	w1, w1
  7461c8: 79000001     	strh	w1, [x0]
  7461cc: b9403fe1     	ldr	w1, [sp, #0x3c]
  7461d0: 52805280     	mov	w0, #0x294              // =660
  7461d4: 72a00080     	movk	w0, #0x4, lsl #16
  7461d8: 0b000020     	add	w0, w1, w0
  7461dc: 2a0003e0     	mov	w0, w0
  7461e0: 2a0003e2     	mov	w2, w0
  7461e4: 52988001     	mov	w1, #0xc400             // =50176
  7461e8: b94047e0     	ldr	w0, [sp, #0x44]
  7461ec: 941a5341     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  7461f0: b9403fe1     	ldr	w1, [sp, #0x3c]
  7461f4: 529c0900     	mov	w0, #0xe048             // =57416
  7461f8: 72a00080     	movk	w0, #0x4, lsl #16
  7461fc: 0b000020     	add	w0, w1, w0
  746200: 2a0003e0     	mov	w0, w0
  746204: 2a0003e2     	mov	w2, w0
  746208: 52800101     	mov	w1, #0x8                // =8
  74620c: b94047e0     	ldr	w0, [sp, #0x44]
  746210: 941a5338     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  746214: 910097e0     	add	x0, sp, #0x25
  746218: 2a0003e2     	mov	w2, w0
  74621c: 52800021     	mov	w1, #0x1                // =1
  746220: b94047e0     	ldr	w0, [sp, #0x44]
  746224: 941a5333     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  746228: 39c097e0     	ldrsb	w0, [sp, #0x25]
  74622c: 7100001f     	cmp	w0, #0x0
  746230: 54000140     	b.eq	0x746258 <G_LoadMainState(SaveGame*)+0x554>
  746234: b9403fe1     	ldr	w1, [sp, #0x3c]
  746238: 5298f7c0     	mov	w0, #0xc7be             // =51134
  74623c: 72a00080     	movk	w0, #0x4, lsl #16
  746240: 0b000020     	add	w0, w1, w0
  746244: 2a0003e0     	mov	w0, w0
  746248: 2a0003e2     	mov	w2, w0
  74624c: 52831001     	mov	w1, #0x1880             // =6272
  746250: b94047e0     	ldr	w0, [sp, #0x44]
  746254: 941a5327     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  746258: b9403fe1     	ldr	w1, [sp, #0x3c]
  74625c: 5298d280     	mov	w0, #0xc694             // =50836
  746260: 72a00080     	movk	w0, #0x4, lsl #16
  746264: 0b000020     	add	w0, w1, w0
  746268: 2a0003e0     	mov	w0, w0
  74626c: 2a0003e2     	mov	w2, w0
  746270: 52800401     	mov	w1, #0x20               // =32
  746274: b94047e0     	ldr	w0, [sp, #0x44]
  746278: 941a531e     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  74627c: b9403fe1     	ldr	w1, [sp, #0x3c]
  746280: 5298d680     	mov	w0, #0xc6b4             // =50868
  746284: 72a00080     	movk	w0, #0x4, lsl #16
  746288: 0b000020     	add	w0, w1, w0
  74628c: 2a0003e0     	mov	w0, w0
  746290: 2a0003e2     	mov	w2, w0
  746294: 52802001     	mov	w1, #0x100              // =256
  746298: b94047e0     	ldr	w0, [sp, #0x44]
  74629c: 941a5315     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  7462a0: b9403fe1     	ldr	w1, [sp, #0x3c]
  7462a4: 5298f680     	mov	w0, #0xc7b4             // =51124
  7462a8: 72a00080     	movk	w0, #0x4, lsl #16
  7462ac: 0b000020     	add	w0, w1, w0
  7462b0: 2a0003e0     	mov	w0, w0
  7462b4: 2a0003e2     	mov	w2, w0
  7462b8: 52800141     	mov	w1, #0xa                // =10
  7462bc: b94047e0     	ldr	w0, [sp, #0x44]
  7462c0: 941a530c     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  7462c4: b9404fe1     	ldr	w1, [sp, #0x4c]
  7462c8: 529c3000     	mov	w0, #0xe180             // =57728
  7462cc: 72a00080     	movk	w0, #0x4, lsl #16
  7462d0: 0b000020     	add	w0, w1, w0
  7462d4: b9004fe0     	str	w0, [sp, #0x4c]
  7462d8: b9404be0     	ldr	w0, [sp, #0x48]
  7462dc: 51000400     	sub	w0, w0, #0x1
  7462e0: b9004be0     	str	w0, [sp, #0x48]
  7462e4: b9404be0     	ldr	w0, [sp, #0x48]
  7462e8: 7100001f     	cmp	w0, #0x0
  7462ec: 54ffe841     	b.ne	0x745ff4 <G_LoadMainState(SaveGame*)+0x2f0>
  7462f0: 9100b3e0     	add	x0, sp, #0x2c
  7462f4: 2a0003e2     	mov	w2, w0
  7462f8: 52800081     	mov	w1, #0x4                // =4
  7462fc: b94047e0     	ldr	w0, [sp, #0x44]
  746300: 941a52fc     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  746304: b94037e1     	ldr	w1, [sp, #0x34]
  746308: 90008de0     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  74630c: b94cc000     	ldr	w0, [x0, #0xcc0]
  746310: b9073001     	str	w1, [x0, #0x730]
  746314: 9100b3e0     	add	x0, sp, #0x2c
  746318: 2a0003e2     	mov	w2, w0
  74631c: 52800081     	mov	w1, #0x4                // =4
  746320: b94047e0     	ldr	w0, [sp, #0x44]
  746324: 941a52f3     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  746328: b94037e1     	ldr	w1, [sp, #0x34]
  74632c: 90008de0     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  746330: b94cc000     	ldr	w0, [x0, #0xcc0]
  746334: b9073401     	str	w1, [x0, #0x734]
  746338: 90008de1     	adrp	x1, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  74633c: b94cc021     	ldr	w1, [x1, #0xcc0]
  746340: 5299a580     	mov	w0, #0xcd2c             // =52524
  746344: 0b000022     	add	w2, w1, w0
  746348: 52801001     	mov	w1, #0x80               // =128
  74634c: b94047e0     	ldr	w0, [sp, #0x44]
  746350: 941a52e8     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  746354: 90008de1     	adrp	x1, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  746358: b94cc021     	ldr	w1, [x1, #0xcc0]
  74635c: 529d5e00     	mov	w0, #0xeaf0             // =60144
  746360: 0b000022     	add	w2, w1, w0
  746364: 52800181     	mov	w1, #0xc                // =12
  746368: b94047e0     	ldr	w0, [sp, #0x44]
  74636c: 941a52e1     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  746370: 90008de1     	adrp	x1, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  746374: b94cc021     	ldr	w1, [x1, #0xcc0]
  746378: 529d6100     	mov	w0, #0xeb08             // =60168
  74637c: 0b000022     	add	w2, w1, w0
  746380: 52800181     	mov	w1, #0xc                // =12
  746384: b94047e0     	ldr	w0, [sp, #0x44]
  746388: 941a52da     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  74638c: 90008de1     	adrp	x1, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  746390: b94cc021     	ldr	w1, [x1, #0xcc0]
  746394: 529d5f80     	mov	w0, #0xeafc             // =60156
  746398: 0b000022     	add	w2, w1, w0
  74639c: 52800181     	mov	w1, #0xc                // =12
  7463a0: b94047e0     	ldr	w0, [sp, #0x44]
  7463a4: 941a52d3     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  7463a8: b9401fe0     	ldr	w0, [sp, #0x1c]
  7463ac: 39529400     	ldrb	w0, [x0, #0x4a5]
  7463b0: 7100001f     	cmp	w0, #0x0
  7463b4: 54000441     	b.ne	0x74643c <G_LoadMainState(SaveGame*)+0x738>
  7463b8: 52800060     	mov	w0, #0x3                // =3
  7463bc: b90057e0     	str	w0, [sp, #0x54]
  7463c0: b9401fe0     	ldr	w0, [sp, #0x1c]
  7463c4: 52800061     	mov	w1, #0x3                // =3
  7463c8: b9049401     	str	w1, [x0, #0x494]
  7463cc: b9401fe0     	ldr	w0, [sp, #0x1c]
  7463d0: b9049c1f     	str	wzr, [x0, #0x49c]
  7463d4: b9401fe0     	ldr	w0, [sp, #0x1c]
  7463d8: b904a01f     	str	wzr, [x0, #0x4a0]
  7463dc: b9005fff     	str	wzr, [sp, #0x5c]
  7463e0: b94047e0     	ldr	w0, [sp, #0x44]
  7463e4: b9400001     	ldr	w1, [x0]
  7463e8: b9405fe0     	ldr	w0, [sp, #0x5c]
  7463ec: 0b010000     	add	w0, w0, w1
  7463f0: 2a0003e0     	mov	w0, w0
  7463f4: b9400000     	ldr	w0, [x0]
  7463f8: b9405fe1     	ldr	w1, [sp, #0x5c]
  7463fc: 0b000020     	add	w0, w1, w0
  746400: b9005fe0     	str	w0, [sp, #0x5c]
  746404: b94057e0     	ldr	w0, [sp, #0x54]
  746408: 51000400     	sub	w0, w0, #0x1
  74640c: b90057e0     	str	w0, [sp, #0x54]
  746410: b94057e0     	ldr	w0, [sp, #0x54]
  746414: 7100001f     	cmp	w0, #0x0
  746418: 54fffe41     	b.ne	0x7463e0 <G_LoadMainState(SaveGame*)+0x6dc>
  74641c: b9405fe0     	ldr	w0, [sp, #0x5c]
  746420: 11001001     	add	w1, w0, #0x4
  746424: b9401fe0     	ldr	w0, [sp, #0x1c]
  746428: b9048801     	str	w1, [x0, #0x488]
  74642c: b9401fe0     	ldr	w0, [sp, #0x1c]
  746430: b904ac1f     	str	wzr, [x0, #0x4ac]
  746434: b9401fe0     	ldr	w0, [sp, #0x1c]
  746438: b904901f     	str	wzr, [x0, #0x490]
  74643c: b94033e0     	ldr	w0, [sp, #0x30]
  746440: 97fff9c7     	bl	0x744b5c <G_LoadLevelState(SaveGame*)>
  746444: b94047e0     	ldr	w0, [sp, #0x44]
  746448: 97fff8f2     	bl	0x744810 <G_LoadLevelBGS(MemoryFile*)>
  74644c: b9401fe0     	ldr	w0, [sp, #0x1c]
  746450: 39529400     	ldrb	w0, [x0, #0x4a5]
  746454: 7100001f     	cmp	w0, #0x0
  746458: 54000441     	b.ne	0x7464e0 <G_LoadMainState(SaveGame*)+0x7dc>
  74645c: 528000c0     	mov	w0, #0x6                // =6
  746460: b90057e0     	str	w0, [sp, #0x54]
  746464: b9401fe0     	ldr	w0, [sp, #0x1c]
  746468: 528000c1     	mov	w1, #0x6                // =6
  74646c: b9049401     	str	w1, [x0, #0x494]
  746470: b9401fe0     	ldr	w0, [sp, #0x1c]
  746474: b9049c1f     	str	wzr, [x0, #0x49c]
  746478: b9401fe0     	ldr	w0, [sp, #0x1c]
  74647c: b904a01f     	str	wzr, [x0, #0x4a0]
  746480: b9005fff     	str	wzr, [sp, #0x5c]
  746484: b94047e0     	ldr	w0, [sp, #0x44]
  746488: b9400001     	ldr	w1, [x0]
  74648c: b9405fe0     	ldr	w0, [sp, #0x5c]
  746490: 0b010000     	add	w0, w0, w1
  746494: 2a0003e0     	mov	w0, w0
  746498: b9400000     	ldr	w0, [x0]
  74649c: b9405fe1     	ldr	w1, [sp, #0x5c]
  7464a0: 0b000020     	add	w0, w1, w0
  7464a4: b9005fe0     	str	w0, [sp, #0x5c]
  7464a8: b94057e0     	ldr	w0, [sp, #0x54]
  7464ac: 51000400     	sub	w0, w0, #0x1
  7464b0: b90057e0     	str	w0, [sp, #0x54]
  7464b4: b94057e0     	ldr	w0, [sp, #0x54]
  7464b8: 7100001f     	cmp	w0, #0x0
  7464bc: 54fffe41     	b.ne	0x746484 <G_LoadMainState(SaveGame*)+0x780>
  7464c0: b9405fe0     	ldr	w0, [sp, #0x5c]
  7464c4: 11001001     	add	w1, w0, #0x4
  7464c8: b9401fe0     	ldr	w0, [sp, #0x1c]
  7464cc: b9048801     	str	w1, [x0, #0x488]
  7464d0: b9401fe0     	ldr	w0, [sp, #0x1c]
  7464d4: b904ac1f     	str	wzr, [x0, #0x4ac]
  7464d8: b9401fe0     	ldr	w0, [sp, #0x1c]
  7464dc: b904901f     	str	wzr, [x0, #0x490]
  7464e0: 9100a3e0     	add	x0, sp, #0x28
  7464e4: 2a0003e2     	mov	w2, w0
  7464e8: 52800021     	mov	w1, #0x1                // =1
  7464ec: b94047e0     	ldr	w0, [sp, #0x44]
  7464f0: 941a5280     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  7464f4: b9401fe0     	ldr	w0, [sp, #0x1c]
  7464f8: 39529400     	ldrb	w0, [x0, #0x4a5]
  7464fc: 7100001f     	cmp	w0, #0x0
  746500: 540000c1     	b.ne	0x746518 <G_LoadMainState(SaveGame*)+0x814>
  746504: b9401fe0     	ldr	w0, [sp, #0x1c]
  746508: 12800001     	mov	w1, #-0x1               // =-1
  74650c: b9049401     	str	w1, [x0, #0x494]
  746510: 94072640     	bl	0x90fe10 <Scr_LoadShutdown()>
  746514: 14000007     	b	0x746530 <G_LoadMainState(SaveGame*)+0x82c>
  746518: 900053c0     	adrp	x0, 0x11be000 <NAN+0xb8>
  74651c: 110e8001     	add	w1, w0, #0x3a0
  746520: 52800020     	mov	w0, #0x1                // =1
  746524: 940c4364     	bl	0xa572b4 <G_SaveError(int, char*, ...)>
  746528: 9407263a     	bl	0x90fe10 <Scr_LoadShutdown()>
  74652c: d503201f     	nop
  746530: a8c67bfd     	ldp	x29, x30, [sp], #0x60
  746534: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

0074a6c8 <G_ReadStruct(saveField_t*, unsigned char*, int, MemoryFile*)>:
  74a6c8: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  74a6cc: 910003fd     	mov	x29, sp
  74a6d0: b9001fe0     	str	w0, [sp, #0x1c]
  74a6d4: b9001be1     	str	w1, [sp, #0x18]
  74a6d8: b90017e2     	str	w2, [sp, #0x14]
  74a6dc: b90013e3     	str	w3, [sp, #0x10]
  74a6e0: b9401be2     	ldr	w2, [sp, #0x18]
  74a6e4: b94017e1     	ldr	w1, [sp, #0x14]
  74a6e8: b94013e0     	ldr	w0, [sp, #0x10]
  74a6ec: 941a4201     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  74a6f0: b9401fe0     	ldr	w0, [sp, #0x1c]
  74a6f4: 11001000     	add	w0, w0, #0x4
  74a6f8: b90027e0     	str	w0, [sp, #0x24]
  74a6fc: b94027e0     	ldr	w0, [sp, #0x24]
  74a700: b9400000     	ldr	w0, [x0]
  74a704: b9002fe0     	str	w0, [sp, #0x2c]
  74a708: b9402fe0     	ldr	w0, [sp, #0x2c]
  74a70c: 7100001f     	cmp	w0, #0x0
  74a710: 54000660     	b.eq	0x74a7dc <G_ReadStruct(saveField_t*, unsigned char*, int, MemoryFile*)+0x114>
  74a714: b94027e0     	ldr	w0, [sp, #0x24]
  74a718: 51001000     	sub	w0, w0, #0x4
  74a71c: 2a0003e0     	mov	w0, w0
  74a720: b94013e2     	ldr	w2, [sp, #0x10]
  74a724: b9401be1     	ldr	w1, [sp, #0x18]
  74a728: 940c3321     	bl	0xa573ac <ReadField(saveField_t*, unsigned char*, MemoryFile*)>
  74a72c: b94027e0     	ldr	w0, [sp, #0x24]
  74a730: b9400000     	ldr	w0, [x0]
  74a734: b9002fe0     	str	w0, [sp, #0x2c]
  74a738: b9402fe0     	ldr	w0, [sp, #0x2c]
  74a73c: 71002c1f     	cmp	w0, #0xb
  74a740: 54000181     	b.ne	0x74a770 <G_ReadStruct(saveField_t*, unsigned char*, int, MemoryFile*)+0xa8>
  74a744: b9401be0     	ldr	w0, [sp, #0x18]
  74a748: 39400000     	ldrb	w0, [x0]
  74a74c: b9002be0     	str	w0, [sp, #0x28]
  74a750: 900053a0     	adrp	x0, 0x11be000 <NAN+0xb8>
  74a754: 1119c000     	add	w0, w0, #0x670
  74a758: b90023e0     	str	w0, [sp, #0x20]
  74a75c: b9402be2     	ldr	w2, [sp, #0x28]
  74a760: b94023e1     	ldr	w1, [sp, #0x20]
  74a764: 52800000     	mov	w0, #0x0                // =0
  74a768: 9406b79f     	bl	0x8f85e4 <Com_Printf(int, char*, ...)>
  74a76c: 14000015     	b	0x74a7c0 <G_ReadStruct(saveField_t*, unsigned char*, int, MemoryFile*)+0xf8>
  74a770: b9402fe0     	ldr	w0, [sp, #0x2c]
  74a774: 7100301f     	cmp	w0, #0xc
  74a778: 54000101     	b.ne	0x74a798 <G_ReadStruct(saveField_t*, unsigned char*, int, MemoryFile*)+0xd0>
  74a77c: b9401be0     	ldr	w0, [sp, #0x18]
  74a780: 39400000     	ldrb	w0, [x0]
  74a784: b9002be0     	str	w0, [sp, #0x28]
  74a788: 900053a0     	adrp	x0, 0x11be000 <NAN+0xb8>
  74a78c: 111a0000     	add	w0, w0, #0x680
  74a790: b90023e0     	str	w0, [sp, #0x20]
  74a794: 17fffff2     	b	0x74a75c <G_ReadStruct(saveField_t*, unsigned char*, int, MemoryFile*)+0x94>
  74a798: b9402fe0     	ldr	w0, [sp, #0x2c]
  74a79c: 7100181f     	cmp	w0, #0x6
  74a7a0: 54000101     	b.ne	0x74a7c0 <G_ReadStruct(saveField_t*, unsigned char*, int, MemoryFile*)+0xf8>
  74a7a4: b9401be0     	ldr	w0, [sp, #0x18]
  74a7a8: 39400000     	ldrb	w0, [x0]
  74a7ac: b9002be0     	str	w0, [sp, #0x28]
  74a7b0: 900053a0     	adrp	x0, 0x11be000 <NAN+0xb8>
  74a7b4: 111a4000     	add	w0, w0, #0x690
  74a7b8: b90023e0     	str	w0, [sp, #0x20]
  74a7bc: 17ffffe8     	b	0x74a75c <G_ReadStruct(saveField_t*, unsigned char*, int, MemoryFile*)+0x94>
  74a7c0: b94027e0     	ldr	w0, [sp, #0x24]
  74a7c4: 11002000     	add	w0, w0, #0x8
  74a7c8: b90027e0     	str	w0, [sp, #0x24]
  74a7cc: b94027e0     	ldr	w0, [sp, #0x24]
  74a7d0: b9400000     	ldr	w0, [x0]
  74a7d4: b9002fe0     	str	w0, [sp, #0x2c]
  74a7d8: 17ffffcc     	b	0x74a708 <G_ReadStruct(saveField_t*, unsigned char*, int, MemoryFile*)+0x40>
  74a7dc: d503201f     	nop
  74a7e0: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  74a7e4: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00807f80 <LoadWeapons(MemoryFile*)>:
  807f80: a9ac7bfd     	stp	x29, x30, [sp, #-0x140]!
  807f84: 910003fd     	mov	x29, sp
  807f88: b9001fe0     	str	w0, [sp, #0x1c]
  807f8c: 9104a3e0     	add	x0, sp, #0x128
  807f90: 2a0003e2     	mov	w2, w0
  807f94: 52800081     	mov	w1, #0x4                // =4
  807f98: b9401fe0     	ldr	w0, [sp, #0x1c]
  807f9c: 94174bd5     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  807fa0: 52800020     	mov	w0, #0x1                // =1
  807fa4: b9013fe0     	str	w0, [sp, #0x13c]
  807fa8: b9412be0     	ldr	w0, [sp, #0x128]
  807fac: 7100041f     	cmp	w0, #0x1
  807fb0: 540007c9     	b.ls	0x8080a8 <LoadWeapons(MemoryFile*)+0x128>
  807fb4: 9104bfe0     	add	x0, sp, #0x12f
  807fb8: 2a0003e2     	mov	w2, w0
  807fbc: 52800021     	mov	w1, #0x1                // =1
  807fc0: b9401fe0     	ldr	w0, [sp, #0x1c]
  807fc4: 94174bcb     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  807fc8: 3944bfe0     	ldrb	w0, [sp, #0x12f]
  807fcc: b9013be0     	str	w0, [sp, #0x138]
  807fd0: b9413be0     	ldr	w0, [sp, #0x138]
  807fd4: 7103fc1f     	cmp	w0, #0xff
  807fd8: 540000a9     	b.ls	0x807fec <LoadWeapons(MemoryFile*)+0x6c>
  807fdc: b0004e20     	adrp	x0, 0x11cc000 <NAN+0x6b8>
  807fe0: 1108c001     	add	w1, w0, #0x230
  807fe4: 52800020     	mov	w0, #0x1                // =1
  807fe8: 9403b8e7     	bl	0x8f6384 <Com_Error(int, char*, ...)>
  807fec: b9413be0     	ldr	w0, [sp, #0x138]
  807ff0: 910083e1     	add	x1, sp, #0x20
  807ff4: 2a0103e2     	mov	w2, w1
  807ff8: 2a0003e1     	mov	w1, w0
  807ffc: b9401fe0     	ldr	w0, [sp, #0x1c]
  808000: 94174bbc     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  808004: b9813be0     	ldrsw	x0, [sp, #0x138]
  808008: 910083e1     	add	x1, sp, #0x20
  80800c: 3820683f     	strb	wzr, [x1, x0]
  808010: 910083e0     	add	x0, sp, #0x20
  808014: 900087c1     	adrp	x1, 0x1900000 <_GLOBAL_OFFSET_TABLE_+0x3a98>
  808018: b9436c21     	ldr	w1, [x1, #0x36c]
  80801c: 97eb7e6c     	bl	0x2e79cc <BG_GetWeaponForName(char*, void (*)(unsigned int))>
  808020: b90133e0     	str	w0, [sp, #0x130]
  808024: b94133e0     	ldr	w0, [sp, #0x130]
  808028: b9413fe1     	ldr	w1, [sp, #0x13c]
  80802c: 6b00003f     	cmp	w1, w0
  808030: 54000120     	b.eq	0x808054 <LoadWeapons(MemoryFile*)+0xd4>
  808034: 910083e0     	add	x0, sp, #0x20
  808038: 2a0003e2     	mov	w2, w0
  80803c: 90004e20     	adrp	x0, 0x11cc000 <NAN+0x6b8>
  808040: 110c8001     	add	w1, w0, #0x320
  808044: 528001e0     	mov	w0, #0xf                // =15
  808048: 9403c167     	bl	0x8f85e4 <Com_Printf(int, char*, ...)>
  80804c: 52800000     	mov	w0, #0x0                // =0
  808050: 14000017     	b	0x8080ac <LoadWeapons(MemoryFile*)+0x12c>
  808054: b9413fe0     	ldr	w0, [sp, #0x13c]
  808058: 11000401     	add	w1, w0, #0x1
  80805c: b9413fe0     	ldr	w0, [sp, #0x13c]
  808060: 4a000020     	eor	w0, w1, w0
  808064: 12001c00     	and	w0, w0, #0xff
  808068: b9413fe1     	ldr	w1, [sp, #0x13c]
  80806c: 4a000020     	eor	w0, w1, w0
  808070: b9013be0     	str	w0, [sp, #0x138]
  808074: d00087e1     	adrp	x1, 0x1906000 <_GLOBAL_OFFSET_TABLE_+0x9a98>
  808078: b94e8821     	ldr	w1, [x1, #0xe88]
  80807c: b9413fe0     	ldr	w0, [sp, #0x13c]
  808080: 531e7400     	lsl	w0, w0, #2
  808084: 93407c00     	sxtw	x0, w0
  808088: 52800022     	mov	w2, #0x1                // =1
  80808c: b8206822     	str	w2, [x1, x0]
  808090: b9413be0     	ldr	w0, [sp, #0x138]
  808094: b9013fe0     	str	w0, [sp, #0x13c]
  808098: b9412be0     	ldr	w0, [sp, #0x128]
  80809c: b9413be1     	ldr	w1, [sp, #0x138]
  8080a0: 6b00003f     	cmp	w1, w0
  8080a4: 54fff883     	b.lo	0x807fb4 <LoadWeapons(MemoryFile*)+0x34>
  8080a8: 52800020     	mov	w0, #0x1                // =1
  8080ac: a8d47bfd     	ldp	x29, x30, [sp], #0x140
  8080b0: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

008e2534 <FS_WriteFile(char*, void*, int)>:
  8e2534: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  8e2538: 910003fd     	mov	x29, sp
  8e253c: b9001fe0     	str	w0, [sp, #0x1c]
  8e2540: b9001be1     	str	w1, [sp, #0x18]
  8e2544: b90017e2     	str	w2, [sp, #0x14]
  8e2548: 52800002     	mov	w2, #0x0                // =0
  8e254c: 90008121     	adrp	x1, 0x1906000 <_GLOBAL_OFFSET_TABLE_+0x9a98>
  8e2550: b945c021     	ldr	w1, [x1, #0x5c0]
  8e2554: b9401fe0     	ldr	w0, [sp, #0x1c]
  8e2558: 97f8c473     	bl	0x713724 <FS_FOpenFileWriteToDirForThread(char*, char*, int)>
  8e255c: b9002fe0     	str	w0, [sp, #0x2c]
  8e2560: b9402fe0     	ldr	w0, [sp, #0x2c]
  8e2564: 7100001f     	cmp	w0, #0x0
  8e2568: 54000101     	b.ne	0x8e2588 <FS_WriteFile(char*, void*, int)+0x54>
  8e256c: b9401fe2     	ldr	w2, [sp, #0x1c]
  8e2570: d00047a0     	adrp	x0, 0x11d8000 <NAN+0x1c0>
  8e2574: 111ae001     	add	w1, w0, #0x6b8
  8e2578: 528001e0     	mov	w0, #0xf                // =15
  8e257c: 9400581a     	bl	0x8f85e4 <Com_Printf(int, char*, ...)>
  8e2580: 52800000     	mov	w0, #0x0                // =0
  8e2584: 14000011     	b	0x8e25c8 <FS_WriteFile(char*, void*, int)+0x94>
  8e2588: b9402fe2     	ldr	w2, [sp, #0x2c]
  8e258c: b94017e1     	ldr	w1, [sp, #0x14]
  8e2590: b9401be0     	ldr	w0, [sp, #0x18]
  8e2594: 97ffff94     	bl	0x8e23e4 <FS_Write(void*, int, int)>
  8e2598: b9002be0     	str	w0, [sp, #0x28]
  8e259c: b9402fe0     	ldr	w0, [sp, #0x2c]
  8e25a0: 97fff1b0     	bl	0x8dec60 <FS_FCloseFile(int)>
  8e25a4: b9402be1     	ldr	w1, [sp, #0x28]
  8e25a8: b94017e0     	ldr	w0, [sp, #0x14]
  8e25ac: 6b00003f     	cmp	w1, w0
  8e25b0: 54000061     	b.ne	0x8e25bc <FS_WriteFile(char*, void*, int)+0x88>
  8e25b4: 52800020     	mov	w0, #0x1                // =1
  8e25b8: 14000004     	b	0x8e25c8 <FS_WriteFile(char*, void*, int)+0x94>
  8e25bc: b9401fe0     	ldr	w0, [sp, #0x1c]
  8e25c0: 97fff038     	bl	0x8de6a0 <FS_Delete(char*)>
  8e25c4: 52800000     	mov	w0, #0x0                // =0
  8e25c8: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  8e25cc: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

0090f958 <Scr_LoadPre(MemoryFile*)>:
  90f958: a9bc7bfd     	stp	x29, x30, [sp, #-0x40]!
  90f95c: 910003fd     	mov	x29, sp
  90f960: b9001fe0     	str	w0, [sp, #0x1c]
  90f964: 910083e0     	add	x0, sp, #0x20
  90f968: 2a0003e2     	mov	w2, w0
  90f96c: 52800081     	mov	w1, #0x4                // =4
  90f970: b9401fe0     	ldr	w0, [sp, #0x1c]
  90f974: 94132d5f     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  90f978: b94023e0     	ldr	w0, [sp, #0x20]
  90f97c: 2a0003e1     	mov	w1, w0
  90f980: f0007f60     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  90f984: b9478c00     	ldr	w0, [x0, #0x78c]
  90f988: b9001001     	str	w1, [x0, #0x10]
  90f98c: 910083e0     	add	x0, sp, #0x20
  90f990: 2a0003e2     	mov	w2, w0
  90f994: 52800041     	mov	w1, #0x2                // =2
  90f998: b9401fe0     	ldr	w0, [sp, #0x1c]
  90f99c: 94132d55     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  90f9a0: 910083e0     	add	x0, sp, #0x20
  90f9a4: 2a0003e0     	mov	w0, w0
  90f9a8: 79400001     	ldrh	w1, [x0]
  90f9ac: f0007f60     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  90f9b0: b9478c00     	ldr	w0, [x0, #0x78c]
  90f9b4: 79006401     	strh	w1, [x0, #0x32]
  90f9b8: f0007f60     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  90f9bc: b9478c00     	ldr	w0, [x0, #0x78c]
  90f9c0: b9404c00     	ldr	w0, [x0, #0x4c]
  90f9c4: 52980002     	mov	w2, #0xc000             // =49152
  90f9c8: 52800001     	mov	w1, #0x0                // =0
  90f9cc: 940bc8dd     	bl	0xc01d40 <memset(unsigned char*, unsigned char, unsigned long)>
  90f9d0: f0007f60     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  90f9d4: b9478c00     	ldr	w0, [x0, #0x78c]
  90f9d8: b9405000     	ldr	w0, [x0, #0x50]
  90f9dc: 52980002     	mov	w2, #0xc000             // =49152
  90f9e0: 52800001     	mov	w1, #0x0                // =0
  90f9e4: 940bc8d7     	bl	0xc01d40 <memset(unsigned char*, unsigned char, unsigned long)>
  90f9e8: 97e5e549     	bl	0x288f0c <ghidra_engine_tls_array()>
  90f9ec: 2a0003e0     	mov	w0, w0
  90f9f0: b9400000     	ldr	w0, [x0]
  90f9f4: b9003be0     	str	w0, [sp, #0x38]
  90f9f8: b9403be0     	ldr	w0, [sp, #0x38]
  90f9fc: 1100a000     	add	w0, w0, #0x28
  90fa00: 2a0003e0     	mov	w0, w0
  90fa04: f900001f     	str	xzr, [x0]
  90fa08: b9403be0     	ldr	w0, [sp, #0x38]
  90fa0c: 1100c000     	add	w0, w0, #0x30
  90fa10: 2a0003e0     	mov	w0, w0
  90fa14: f900001f     	str	xzr, [x0]
  90fa18: b9403be0     	ldr	w0, [sp, #0x38]
  90fa1c: 1100e000     	add	w0, w0, #0x38
  90fa20: 2a0003e0     	mov	w0, w0
  90fa24: f900001f     	str	xzr, [x0]
  90fa28: 52800020     	mov	w0, #0x1                // =1
  90fa2c: b9003fe0     	str	w0, [sp, #0x3c]
  90fa30: b9403be0     	ldr	w0, [sp, #0x38]
  90fa34: 11010000     	add	w0, w0, #0x40
  90fa38: 2a0003e0     	mov	w0, w0
  90fa3c: f900001f     	str	xzr, [x0]
  90fa40: b9403be0     	ldr	w0, [sp, #0x38]
  90fa44: 11001000     	add	w0, w0, #0x4
  90fa48: 2a0003e0     	mov	w0, w0
  90fa4c: b900001f     	str	wzr, [x0]
  90fa50: f0007f60     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  90fa54: b9478c00     	ldr	w0, [x0, #0x78c]
  90fa58: 79406400     	ldrh	w0, [x0, #0x32]
  90fa5c: 7100001f     	cmp	w0, #0x0
  90fa60: 54000520     	b.eq	0x90fb04 <Scr_LoadPre(MemoryFile*)+0x1ac>
  90fa64: 910083e0     	add	x0, sp, #0x20
  90fa68: 2a0003e1     	mov	w1, w0
  90fa6c: 52800000     	mov	w0, #0x0                // =0
  90fa70: 97ec147c     	bl	0x414c60 <AllocVariable(int, unsigned int*)>
  90fa74: b90037e0     	str	w0, [sp, #0x34]
  90fa78: b94037e0     	ldr	w0, [sp, #0x34]
  90fa7c: 52800241     	mov	w1, #0x12               // =18
  90fa80: b9000401     	str	w1, [x0, #0x4]
  90fa84: b94037e0     	ldr	w0, [sp, #0x34]
  90fa88: 7900001f     	strh	wzr, [x0]
  90fa8c: b94023e2     	ldr	w2, [sp, #0x20]
  90fa90: f0007f60     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  90fa94: b9478c00     	ldr	w0, [x0, #0x78c]
  90fa98: b9405001     	ldr	w1, [x0, #0x50]
  90fa9c: b9403fe0     	ldr	w0, [sp, #0x3c]
  90faa0: 531f7800     	lsl	w0, w0, #1
  90faa4: 0b010000     	add	w0, w0, w1
  90faa8: 2a0003e0     	mov	w0, w0
  90faac: 12003c41     	and	w1, w2, #0xffff
  90fab0: 79000001     	strh	w1, [x0]
  90fab4: f0007f60     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  90fab8: b9478c00     	ldr	w0, [x0, #0x78c]
  90fabc: b9404c01     	ldr	w1, [x0, #0x4c]
  90fac0: b94023e0     	ldr	w0, [sp, #0x20]
  90fac4: 531f7800     	lsl	w0, w0, #1
  90fac8: 0b010000     	add	w0, w0, w1
  90facc: 2a0003e0     	mov	w0, w0
  90fad0: b9403fe1     	ldr	w1, [sp, #0x3c]
  90fad4: 12003c21     	and	w1, w1, #0xffff
  90fad8: 79000001     	strh	w1, [x0]
  90fadc: b9403fe0     	ldr	w0, [sp, #0x3c]
  90fae0: 11000400     	add	w0, w0, #0x1
  90fae4: b9003fe0     	str	w0, [sp, #0x3c]
  90fae8: f0007f60     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  90faec: b9478c00     	ldr	w0, [x0, #0x78c]
  90faf0: 79406400     	ldrh	w0, [x0, #0x32]
  90faf4: 2a0003e1     	mov	w1, w0
  90faf8: b9403fe0     	ldr	w0, [sp, #0x3c]
  90fafc: 6b01001f     	cmp	w0, w1
  90fb00: 54fffb29     	b.ls	0x90fa64 <Scr_LoadPre(MemoryFile*)+0x10c>
  90fb04: 52800020     	mov	w0, #0x1                // =1
  90fb08: b9003fe0     	str	w0, [sp, #0x3c]
  90fb0c: f0007f60     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  90fb10: b9478c00     	ldr	w0, [x0, #0x78c]
  90fb14: 79406400     	ldrh	w0, [x0, #0x32]
  90fb18: 7100001f     	cmp	w0, #0x0
  90fb1c: 540002a0     	b.eq	0x90fb70 <Scr_LoadPre(MemoryFile*)+0x218>
  90fb20: f0007f60     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  90fb24: b9478c00     	ldr	w0, [x0, #0x78c]
  90fb28: b9405001     	ldr	w1, [x0, #0x50]
  90fb2c: b9403fe0     	ldr	w0, [sp, #0x3c]
  90fb30: 531f7800     	lsl	w0, w0, #1
  90fb34: 0b010000     	add	w0, w0, w1
  90fb38: 2a0003e0     	mov	w0, w0
  90fb3c: 79400000     	ldrh	w0, [x0]
  90fb40: b9401fe1     	ldr	w1, [sp, #0x1c]
  90fb44: 97fffd78     	bl	0x90f124 <Scr_DoLoadObjectInfo(unsigned short, MemoryFile*)>
  90fb48: b9403fe0     	ldr	w0, [sp, #0x3c]
  90fb4c: 11000400     	add	w0, w0, #0x1
  90fb50: b9003fe0     	str	w0, [sp, #0x3c]
  90fb54: f0007f60     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  90fb58: b9478c00     	ldr	w0, [x0, #0x78c]
  90fb5c: 79406400     	ldrh	w0, [x0, #0x32]
  90fb60: 2a0003e1     	mov	w1, w0
  90fb64: b9403fe0     	ldr	w0, [sp, #0x3c]
  90fb68: 6b01001f     	cmp	w0, w1
  90fb6c: 54fffda9     	b.ls	0x90fb20 <Scr_LoadPre(MemoryFile*)+0x1c8>
  90fb70: 910083e0     	add	x0, sp, #0x20
  90fb74: 2a0003e1     	mov	w1, w0
  90fb78: 52800000     	mov	w0, #0x0                // =0
  90fb7c: 97ec1379     	bl	0x414960 <AllocChildVariable(int, unsigned short*)>
  90fb80: b90033e0     	str	w0, [sp, #0x30]
  90fb84: b94023e0     	ldr	w0, [sp, #0x20]
  90fb88: 12003c01     	and	w1, w0, #0xffff
  90fb8c: f0007f60     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  90fb90: b9478c00     	ldr	w0, [x0, #0x78c]
  90fb94: b9002001     	str	w1, [x0, #0x20]
  90fb98: b94033e0     	ldr	w0, [sp, #0x30]
  90fb9c: 3900181f     	strb	wzr, [x0, #0x6]
  90fba0: b94033e0     	ldr	w0, [sp, #0x30]
  90fba4: 7900141f     	strh	wzr, [x0, #0xa]
  90fba8: 910083e0     	add	x0, sp, #0x20
  90fbac: b9401fe2     	ldr	w2, [sp, #0x1c]
  90fbb0: 2a0003e1     	mov	w1, w0
  90fbb4: 52800000     	mov	w0, #0x0                // =0
  90fbb8: 97fffcd8     	bl	0x90ef18 <Scr_DoLoadEntryInternal(int, VariableValue*, MemoryFile*)>
  90fbbc: 910083e0     	add	x0, sp, #0x20
  90fbc0: 2a0003e1     	mov	w1, w0
  90fbc4: 90007f80     	adrp	x0, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  90fbc8: b946f400     	ldr	w0, [x0, #0x6f4]
  90fbcc: b9418002     	ldr	w2, [x0, #0x180]
  90fbd0: f0007f60     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  90fbd4: b9478c00     	ldr	w0, [x0, #0x78c]
  90fbd8: b9402000     	ldr	w0, [x0, #0x20]
  90fbdc: 531c6c00     	lsl	w0, w0, #4
  90fbe0: 0b020000     	add	w0, w0, w2
  90fbe4: 2a0003e0     	mov	w0, w0
  90fbe8: 39400021     	ldrb	w1, [x1]
  90fbec: 39001801     	strb	w1, [x0, #0x6]
  90fbf0: 90007f80     	adrp	x0, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  90fbf4: b946f400     	ldr	w0, [x0, #0x6f4]
  90fbf8: b9418001     	ldr	w1, [x0, #0x180]
  90fbfc: f0007f60     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  90fc00: b9478c00     	ldr	w0, [x0, #0x78c]
  90fc04: b9402000     	ldr	w0, [x0, #0x20]
  90fc08: 531c6c00     	lsl	w0, w0, #4
  90fc0c: 0b010000     	add	w0, w0, w1
  90fc10: 2a0003e0     	mov	w0, w0
  90fc14: b94027e1     	ldr	w1, [sp, #0x24]
  90fc18: b9000001     	str	w1, [x0]
  90fc1c: 9100afe0     	add	x0, sp, #0x2b
  90fc20: 2a0003e2     	mov	w2, w0
  90fc24: 52800021     	mov	w1, #0x1                // =1
  90fc28: b9401fe0     	ldr	w0, [sp, #0x1c]
  90fc2c: 94132cb1     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  90fc30: 3940afe0     	ldrb	w0, [sp, #0x2b]
  90fc34: 2a0003e2     	mov	w2, w0
  90fc38: b9401fe1     	ldr	w1, [sp, #0x1c]
  90fc3c: 52800000     	mov	w0, #0x0                // =0
  90fc40: 97e235ff     	bl	0x19d43c <unsigned int Scr_ReadId<scriptInstance_t__enumerators, MemoryFile*, unsigned int>(scriptInstance_t__enumerators, MemoryFile*, unsigned int)>
  90fc44: 2a0003e1     	mov	w1, w0
  90fc48: f0007f60     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  90fc4c: b9478c00     	ldr	w0, [x0, #0x78c]
  90fc50: b9001c01     	str	w1, [x0, #0x1c]
  90fc54: 9100afe0     	add	x0, sp, #0x2b
  90fc58: 2a0003e2     	mov	w2, w0
  90fc5c: 52800021     	mov	w1, #0x1                // =1
  90fc60: b9401fe0     	ldr	w0, [sp, #0x1c]
  90fc64: 94132ca3     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  90fc68: 3940afe0     	ldrb	w0, [sp, #0x2b]
  90fc6c: 2a0003e2     	mov	w2, w0
  90fc70: b9401fe1     	ldr	w1, [sp, #0x1c]
  90fc74: 52800000     	mov	w0, #0x0                // =0
  90fc78: 97e235f1     	bl	0x19d43c <unsigned int Scr_ReadId<scriptInstance_t__enumerators, MemoryFile*, unsigned int>(scriptInstance_t__enumerators, MemoryFile*, unsigned int)>
  90fc7c: 2a0003e1     	mov	w1, w0
  90fc80: f0007f60     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  90fc84: b9478c00     	ldr	w0, [x0, #0x78c]
  90fc88: b9002401     	str	w1, [x0, #0x24]
  90fc8c: 9100afe0     	add	x0, sp, #0x2b
  90fc90: 2a0003e2     	mov	w2, w0
  90fc94: 52800021     	mov	w1, #0x1                // =1
  90fc98: b9401fe0     	ldr	w0, [sp, #0x1c]
  90fc9c: 94132c95     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  90fca0: 3940afe0     	ldrb	w0, [sp, #0x2b]
  90fca4: 2a0003e2     	mov	w2, w0
  90fca8: b9401fe1     	ldr	w1, [sp, #0x1c]
  90fcac: 52800000     	mov	w0, #0x0                // =0
  90fcb0: 97e235e3     	bl	0x19d43c <unsigned int Scr_ReadId<scriptInstance_t__enumerators, MemoryFile*, unsigned int>(scriptInstance_t__enumerators, MemoryFile*, unsigned int)>
  90fcb4: 2a0003e1     	mov	w1, w0
  90fcb8: f0007f60     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  90fcbc: b9478c00     	ldr	w0, [x0, #0x78c]
  90fcc0: b9001401     	str	w1, [x0, #0x14]
  90fcc4: 9100afe0     	add	x0, sp, #0x2b
  90fcc8: 2a0003e2     	mov	w2, w0
  90fccc: 52800021     	mov	w1, #0x1                // =1
  90fcd0: b9401fe0     	ldr	w0, [sp, #0x1c]
  90fcd4: 94132c87     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  90fcd8: 3940afe0     	ldrb	w0, [sp, #0x2b]
  90fcdc: 2a0003e2     	mov	w2, w0
  90fce0: b9401fe1     	ldr	w1, [sp, #0x1c]
  90fce4: 52800000     	mov	w0, #0x0                // =0
  90fce8: 97e235d5     	bl	0x19d43c <unsigned int Scr_ReadId<scriptInstance_t__enumerators, MemoryFile*, unsigned int>(scriptInstance_t__enumerators, MemoryFile*, unsigned int)>
  90fcec: 2a0003e1     	mov	w1, w0
  90fcf0: f0007f60     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  90fcf4: b9478c00     	ldr	w0, [x0, #0x78c]
  90fcf8: b9001801     	str	w1, [x0, #0x18]
  90fcfc: 9100afe0     	add	x0, sp, #0x2b
  90fd00: 2a0003e2     	mov	w2, w0
  90fd04: 52800021     	mov	w1, #0x1                // =1
  90fd08: b9401fe0     	ldr	w0, [sp, #0x1c]
  90fd0c: 94132c79     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  90fd10: 3940afe0     	ldrb	w0, [sp, #0x2b]
  90fd14: 2a0003e2     	mov	w2, w0
  90fd18: b9401fe1     	ldr	w1, [sp, #0x1c]
  90fd1c: 52800000     	mov	w0, #0x0                // =0
  90fd20: 97e235c7     	bl	0x19d43c <unsigned int Scr_ReadId<scriptInstance_t__enumerators, MemoryFile*, unsigned int>(scriptInstance_t__enumerators, MemoryFile*, unsigned int)>
  90fd24: 2a0003e1     	mov	w1, w0
  90fd28: f0007f60     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  90fd2c: b9478c00     	ldr	w0, [x0, #0x78c]
  90fd30: b9002801     	str	w1, [x0, #0x28]
  90fd34: b9003fff     	str	wzr, [sp, #0x3c]
  90fd38: 9100afe0     	add	x0, sp, #0x2b
  90fd3c: 2a0003e2     	mov	w2, w0
  90fd40: 52800021     	mov	w1, #0x1                // =1
  90fd44: b9401fe0     	ldr	w0, [sp, #0x1c]
  90fd48: 94132c6a     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  90fd4c: 3940afe0     	ldrb	w0, [sp, #0x2b]
  90fd50: 2a0003e2     	mov	w2, w0
  90fd54: b9401fe1     	ldr	w1, [sp, #0x1c]
  90fd58: 52800000     	mov	w0, #0x0                // =0
  90fd5c: 97e235b8     	bl	0x19d43c <unsigned int Scr_ReadId<scriptInstance_t__enumerators, MemoryFile*, unsigned int>(scriptInstance_t__enumerators, MemoryFile*, unsigned int)>
  90fd60: b9002fe0     	str	w0, [sp, #0x2c]
  90fd64: f0007f80     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  90fd68: b949fc00     	ldr	w0, [x0, #0x9fc]
  90fd6c: b9400000     	ldr	w0, [x0]
  90fd70: 2a0003e1     	mov	w1, w0
  90fd74: b9403fe0     	ldr	w0, [sp, #0x3c]
  90fd78: 0b000020     	add	w0, w1, w0
  90fd7c: 2a0003e0     	mov	w0, w0
  90fd80: b9402fe1     	ldr	w1, [sp, #0x2c]
  90fd84: 13003c21     	sxth	w1, w1
  90fd88: 79000001     	strh	w1, [x0]
  90fd8c: 910083e0     	add	x0, sp, #0x20
  90fd90: 2a0003e2     	mov	w2, w0
  90fd94: 52800021     	mov	w1, #0x1                // =1
  90fd98: b9401fe0     	ldr	w0, [sp, #0x1c]
  90fd9c: 94132c55     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  90fda0: b94023e0     	ldr	w0, [sp, #0x20]
  90fda4: 12001c00     	and	w0, w0, #0xff
  90fda8: 2a0003e2     	mov	w2, w0
  90fdac: b9401fe1     	ldr	w1, [sp, #0x1c]
  90fdb0: 52800000     	mov	w0, #0x0                // =0
  90fdb4: 97e23590     	bl	0x19d3f4 <unsigned int Scr_ReadId<scriptInstance_t__enumerators, MemoryFile*, int>(scriptInstance_t__enumerators, MemoryFile*, int)>
  90fdb8: b9002fe0     	str	w0, [sp, #0x2c]
  90fdbc: f0007f80     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  90fdc0: b949fc00     	ldr	w0, [x0, #0x9fc]
  90fdc4: b9400000     	ldr	w0, [x0]
  90fdc8: 11000800     	add	w0, w0, #0x2
  90fdcc: 2a0003e0     	mov	w0, w0
  90fdd0: 2a0003e1     	mov	w1, w0
  90fdd4: b9403fe0     	ldr	w0, [sp, #0x3c]
  90fdd8: 0b000020     	add	w0, w1, w0
  90fddc: 2a0003e0     	mov	w0, w0
  90fde0: b9402fe1     	ldr	w1, [sp, #0x2c]
  90fde4: 13003c21     	sxth	w1, w1
  90fde8: 79000001     	strh	w1, [x0]
  90fdec: b9403fe0     	ldr	w0, [sp, #0x3c]
  90fdf0: 11003000     	add	w0, w0, #0xc
  90fdf4: b9003fe0     	str	w0, [sp, #0x3c]
  90fdf8: b9403fe0     	ldr	w0, [sp, #0x3c]
  90fdfc: 71011c1f     	cmp	w0, #0x47
  90fe00: 54fff9c9     	b.ls	0x90fd38 <Scr_LoadPre(MemoryFile*)+0x3e0>
  90fe04: d503201f     	nop
  90fe08: a8c47bfd     	ldp	x29, x30, [sp], #0x40
  90fe0c: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00a56d08 <G_LoadGame(SaveGame*)>:
  a56d08: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  a56d0c: 910003fd     	mov	x29, sp
  a56d10: b9001fe0     	str	w0, [sp, #0x1c]
  a56d14: 90007560     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a56d18: b94fec00     	ldr	w0, [x0, #0xfec]
  a56d1c: b9400000     	ldr	w0, [x0]
  a56d20: 52800002     	mov	w2, #0x0                // =0
  a56d24: 52800001     	mov	w1, #0x0                // =0
  a56d28: 97fd448f     	bl	0x9a7f64 <Dvar_SetIntFromSource(dvar_t*, int, int)>
  a56d2c: 52800000     	mov	w0, #0x0                // =0
  a56d30: 97ff9a96     	bl	0xa3d788 <G_FreeEntities(bool)>
  a56d34: 90007560     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a56d38: b94fec00     	ldr	w0, [x0, #0xfec]
  a56d3c: b9400000     	ldr	w0, [x0]
  a56d40: 52800002     	mov	w2, #0x0                // =0
  a56d44: 52800021     	mov	w1, #0x1                // =1
  a56d48: 97fd4487     	bl	0x9a7f64 <Dvar_SetIntFromSource(dvar_t*, int, int)>
  a56d4c: 97ff51a5     	bl	0xa2b3e0 <HudElem_DestroyAll()>
  a56d50: 97ddcad0     	bl	0x1c9890 <Path_ShutdownBadPlaces()>
  a56d54: b9002bff     	str	wzr, [sp, #0x28]
  a56d58: f0007560     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a56d5c: b944a400     	ldr	w0, [x0, #0x4a4]
  a56d60: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  a56d64: b9500400     	ldr	w0, [x0, #0x1004]
  a56d68: 7100001f     	cmp	w0, #0x0
  a56d6c: 54000200     	b.eq	0xa56dac <G_LoadGame(SaveGame*)+0xa4>
  a56d70: b9402be0     	ldr	w0, [sp, #0x28]
  a56d74: 52800042     	mov	w2, #0x2                // =2
  a56d78: 2a0003e1     	mov	w1, w0
  a56d7c: 52800000     	mov	w0, #0x0                // =0
  a56d80: 97fb132f     	bl	0x91ba3c <Scr_FreeEntityNum(int, int, unsigned int)>
  a56d84: b9402be0     	ldr	w0, [sp, #0x28]
  a56d88: 11000400     	add	w0, w0, #0x1
  a56d8c: b9002be0     	str	w0, [sp, #0x28]
  a56d90: f0007560     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a56d94: b944a400     	ldr	w0, [x0, #0x4a4]
  a56d98: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  a56d9c: b9500400     	ldr	w0, [x0, #0x1004]
  a56da0: b9402be1     	ldr	w1, [sp, #0x28]
  a56da4: 6b00003f     	cmp	w1, w0
  a56da8: 54fffe43     	b.lo	0xa56d70 <G_LoadGame(SaveGame*)+0x68>
  a56dac: 94014848     	bl	0xaa8ecc <G_FreeVehiclePathsScriptInfo()>
  a56db0: 5280c002     	mov	w2, #0x600              // =1536
  a56db4: 52800001     	mov	w1, #0x0                // =0
  a56db8: f0007560     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a56dbc: b94e5800     	ldr	w0, [x0, #0xe58]
  a56dc0: 11025000     	add	w0, w0, #0x94
  a56dc4: 9406abdf     	bl	0xc01d40 <memset(unsigned char*, unsigned char, unsigned long)>
  a56dc8: 52800021     	mov	w1, #0x1                // =1
  a56dcc: 52800000     	mov	w0, #0x0                // =0
  a56dd0: 97fb3453     	bl	0x923f1c <Scr_ShutdownSystem(int, bool)>
  a56dd4: 9401c48a     	bl	0xac7ffc <G_SetupWeaponDef()>
  a56dd8: 94104b00     	bl	0xe699d8 <Path_InitPaths()>
  a56ddc: b9401fe0     	ldr	w0, [sp, #0x1c]
  a56de0: 97f3bbc9     	bl	0x745d04 <G_LoadMainState(SaveGame*)>
  a56de4: b0007560     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a56de8: b947d400     	ldr	w0, [x0, #0x7d4]
  a56dec: 1103e000     	add	w0, w0, #0xf8
  a56df0: b9002fe0     	str	w0, [sp, #0x2c]
  a56df4: b9402fe0     	ldr	w0, [sp, #0x2c]
  a56df8: 39400c00     	ldrb	w0, [x0, #0x3]
  a56dfc: 7100001f     	cmp	w0, #0x0
  a56e00: 54000120     	b.eq	0xa56e24 <G_LoadGame(SaveGame*)+0x11c>
  a56e04: b9402fe0     	ldr	w0, [sp, #0x2c]
  a56e08: 39400000     	ldrb	w0, [x0]
  a56e0c: 7100001f     	cmp	w0, #0x0
  a56e10: 540000a0     	b.eq	0xa56e24 <G_LoadGame(SaveGame*)+0x11c>
  a56e14: b9402fe0     	ldr	w0, [sp, #0x2c]
  a56e18: 5103e000     	sub	w0, w0, #0xf8
  a56e1c: 2a0003e0     	mov	w0, w0
  a56e20: 94150610     	bl	0xf98660 <SV_LinkEntity(gentity_t*)>
  a56e24: b9402fe0     	ldr	w0, [sp, #0x2c]
  a56e28: 110c7000     	add	w0, w0, #0x31c
  a56e2c: b9002fe0     	str	w0, [sp, #0x2c]
  a56e30: b9402fe1     	ldr	w1, [sp, #0x2c]
  a56e34: b0007562     	adrp	x2, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a56e38: b947d442     	ldr	w2, [x2, #0x7d4]
  a56e3c: 528e1f00     	mov	w0, #0x70f8             // =28920
  a56e40: 72a00180     	movk	w0, #0xc, lsl #16
  a56e44: 0b000040     	add	w0, w2, w0
  a56e48: 6b00003f     	cmp	w1, w0
  a56e4c: 54fffd4b     	b.lt	0xa56df4 <G_LoadGame(SaveGame*)+0xec>
  a56e50: f0007560     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a56e54: b94e5800     	ldr	w0, [x0, #0xe58]
  a56e58: b9400c01     	ldr	w1, [x0, #0xc]
  a56e5c: f0007520     	adrp	x0, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  a56e60: b94b4400     	ldr	w0, [x0, #0xb44]
  a56e64: 91402000     	add	x0, x0, #0x8, lsl #12   // =0x8000
  a56e68: b91e1801     	str	w1, [x0, #0x1e18]
  a56e6c: f0007560     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a56e70: b94e5800     	ldr	w0, [x0, #0xe58]
  a56e74: b9400401     	ldr	w1, [x0, #0x4]
  a56e78: f0007520     	adrp	x0, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  a56e7c: b94b4400     	ldr	w0, [x0, #0xb44]
  a56e80: 91402000     	add	x0, x0, #0x8, lsl #12   // =0x8000
  a56e84: b91e1001     	str	w1, [x0, #0x1e10]
  a56e88: f0007520     	adrp	x0, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  a56e8c: b94b4400     	ldr	w0, [x0, #0xb44]
  a56e90: 91402000     	add	x0, x0, #0x8, lsl #12   // =0x8000
  a56e94: 52806381     	mov	w1, #0x31c              // =796
  a56e98: b91e1401     	str	w1, [x0, #0x1e14]
  a56e9c: f0007560     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a56ea0: b94e5800     	ldr	w0, [x0, #0xe58]
  a56ea4: b9400000     	ldr	w0, [x0]
  a56ea8: aa0003e1     	mov	x1, x0
  a56eac: f0007520     	adrp	x0, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  a56eb0: b94b4400     	ldr	w0, [x0, #0xb44]
  a56eb4: 91402000     	add	x0, x0, #0x8, lsl #12   // =0x8000
  a56eb8: b91e1c01     	str	w1, [x0, #0x1e1c]
  a56ebc: f0007520     	adrp	x0, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  a56ec0: b94b4400     	ldr	w0, [x0, #0xb44]
  a56ec4: 91402000     	add	x0, x0, #0x8, lsl #12   // =0x8000
  a56ec8: 528b0101     	mov	w1, #0x5808             // =22536
  a56ecc: b91e2001     	str	w1, [x0, #0x1e20]
  a56ed0: f0007560     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a56ed4: b94e5800     	ldr	w0, [x0, #0xe58]
  a56ed8: b9402c01     	ldr	w1, [x0, #0x2c]
  a56edc: f0007520     	adrp	x0, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  a56ee0: b94b4400     	ldr	w0, [x0, #0xb44]
  a56ee4: 91402000     	add	x0, x0, #0x8, lsl #12   // =0x8000
  a56ee8: b91e2401     	str	w1, [x0, #0x1e24]
  a56eec: f0007520     	adrp	x0, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  a56ef0: b94b4400     	ldr	w0, [x0, #0xb44]
  a56ef4: 91402000     	add	x0, x0, #0x8, lsl #12   // =0x8000
  a56ef8: 5284e401     	mov	w1, #0x2720             // =10016
  a56efc: b91e2801     	str	w1, [x0, #0x1e28]
  a56f00: f0007520     	adrp	x0, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  a56f04: b9483000     	ldr	w0, [x0, #0x830]
  a56f08: b9405800     	ldr	w0, [x0, #0x58]
  a56f0c: 52800002     	mov	w2, #0x0                // =0
  a56f10: 2a0003e1     	mov	w1, w0
  a56f14: 52800000     	mov	w0, #0x0                // =0
  a56f18: 97fb27b9     	bl	0x920dfc <Scr_ExecThread(int, int, unsigned int)>
  a56f1c: 79004fe0     	strh	w0, [sp, #0x26]
  a56f20: 79404fe0     	ldrh	w0, [sp, #0x26]
  a56f24: 2a0003e1     	mov	w1, w0
  a56f28: 52800000     	mov	w0, #0x0                // =0
  a56f2c: 97dd433a     	bl	0x1a7c14 <void RemoveRefToObject<scriptInstance_t__enumerators, unsigned int>(scriptInstance_t__enumerators, unsigned int)>
  a56f30: d503201f     	nop
  a56f34: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  a56f38: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00a57088 <G_PreLoadGame(SaveGame**, int*)>:
  a57088: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  a5708c: 910003fd     	mov	x29, sp
  a57090: b9001fe0     	str	w0, [sp, #0x1c]
  a57094: b9001be1     	str	w1, [sp, #0x18]
  a57098: 97ff9966     	bl	0xa3d630 <G_ClearLowHunk()>
  a5709c: f0007540     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a570a0: b9412800     	ldr	w0, [x0, #0x128]
  a570a4: b9400c01     	ldr	w1, [x0, #0xc]
  a570a8: d0007520     	adrp	x0, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  a570ac: b944dc00     	ldr	w0, [x0, #0x4dc]
  a570b0: b9030401     	str	w1, [x0, #0x304]
  a570b4: b9401fe0     	ldr	w0, [sp, #0x1c]
  a570b8: f0007541     	adrp	x1, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a570bc: b9412821     	ldr	w1, [x1, #0x128]
  a570c0: b9000001     	str	w1, [x0]
  a570c4: f0007540     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a570c8: b94d1800     	ldr	w0, [x0, #0xd18]
  a570cc: b9400000     	ldr	w0, [x0]
  a570d0: 7100001f     	cmp	w0, #0x0
  a570d4: 54000141     	b.ne	0xa570fc <G_PreLoadGame(SaveGame**, int*)+0x74>
  a570d8: 941c4013     	bl	0x1167124 <timeGetTime>
  a570dc: 2a0003e1     	mov	w1, w0
  a570e0: d0007540     	adrp	x0, 0x1901000 <_GLOBAL_OFFSET_TABLE_+0x4a98>
  a570e4: b94dd400     	ldr	w0, [x0, #0xdd4]
  a570e8: b9000001     	str	w1, [x0]
  a570ec: f0007540     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a570f0: b94d1800     	ldr	w0, [x0, #0xd18]
  a570f4: 52800021     	mov	w1, #0x1                // =1
  a570f8: b9000001     	str	w1, [x0]
  a570fc: 941c400a     	bl	0x1167124 <timeGetTime>
  a57100: b9002fe0     	str	w0, [sp, #0x2c]
  a57104: d0007540     	adrp	x0, 0x1901000 <_GLOBAL_OFFSET_TABLE_+0x4a98>
  a57108: b94dd400     	ldr	w0, [x0, #0xdd4]
  a5710c: b9400000     	ldr	w0, [x0]
  a57110: 2a0003e1     	mov	w1, w0
  a57114: b9402fe0     	ldr	w0, [sp, #0x2c]
  a57118: 4b010000     	sub	w0, w0, w1
  a5711c: 2a0003e1     	mov	w1, w0
  a57120: d0007520     	adrp	x0, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  a57124: b944dc00     	ldr	w0, [x0, #0x4dc]
  a57128: b9030801     	str	w1, [x0, #0x308]
  a5712c: d0007520     	adrp	x0, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  a57130: b944dc00     	ldr	w0, [x0, #0x4dc]
  a57134: b9430401     	ldr	w1, [x0, #0x304]
  a57138: d0007520     	adrp	x0, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  a5713c: b944dc00     	ldr	w0, [x0, #0x4dc]
  a57140: b9430800     	ldr	w0, [x0, #0x308]
  a57144: 2a0003e3     	mov	w3, w0
  a57148: 2a0103e2     	mov	w2, w1
  a5714c: d0003cc0     	adrp	x0, 0x11f1000 <NAN+0xfc0>
  a57150: 11262001     	add	w1, w0, #0x988
  a57154: 52800660     	mov	w0, #0x33               // =51
  a57158: 97fa8523     	bl	0x8f85e4 <Com_Printf(int, char*, ...)>
  a5715c: 90007580     	adrp	x0, 0x1907000 <_GLOBAL_OFFSET_TABLE_+0xaa98>
  a57160: b940c400     	ldr	w0, [x0, #0xc4]
  a57164: 39400000     	ldrb	w0, [x0]
  a57168: 7100001f     	cmp	w0, #0x0
  a5716c: 540000a1     	b.ne	0xa57180 <G_PreLoadGame(SaveGame**, int*)+0xf8>
  a57170: 90007580     	adrp	x0, 0x1907000 <_GLOBAL_OFFSET_TABLE_+0xaa98>
  a57174: b940c400     	ldr	w0, [x0, #0xc4]
  a57178: 52800021     	mov	w1, #0x1                // =1
  a5717c: 39000001     	strb	w1, [x0]
  a57180: f0007540     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a57184: b9412800     	ldr	w0, [x0, #0x128]
  a57188: b9445c01     	ldr	w1, [x0, #0x45c]
  a5718c: f0007540     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a57190: b9412800     	ldr	w0, [x0, #0x128]
  a57194: b9048401     	str	w1, [x0, #0x484]
  a57198: d0007560     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a5719c: b94dc400     	ldr	w0, [x0, #0xdc4]
  a571a0: b9400001     	ldr	w1, [x0]
  a571a4: f0007540     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a571a8: b9412800     	ldr	w0, [x0, #0x128]
  a571ac: b9048001     	str	w1, [x0, #0x480]
  a571b0: f0007540     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a571b4: b9412800     	ldr	w0, [x0, #0x128]
  a571b8: b904981f     	str	wzr, [x0, #0x498]
  a571bc: f0007540     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a571c0: b9412800     	ldr	w0, [x0, #0x128]
  a571c4: 52800021     	mov	w1, #0x1                // =1
  a571c8: 39129001     	strb	w1, [x0, #0x4a4]
  a571cc: f0007540     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a571d0: b9412800     	ldr	w0, [x0, #0x128]
  a571d4: 3912941f     	strb	wzr, [x0, #0x4a5]
  a571d8: f0007540     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a571dc: b9412800     	ldr	w0, [x0, #0x128]
  a571e0: 52800021     	mov	w1, #0x1                // =1
  a571e4: 39129801     	strb	w1, [x0, #0x4a6]
  a571e8: f0007540     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a571ec: b9412800     	ldr	w0, [x0, #0x128]
  a571f0: 39129c1f     	strb	wzr, [x0, #0x4a7]
  a571f4: f0007540     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a571f8: b9412800     	ldr	w0, [x0, #0x128]
  a571fc: 3912a01f     	strb	wzr, [x0, #0x4a8]
  a57200: f0007540     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a57204: b9412800     	ldr	w0, [x0, #0x128]
  a57208: b904941f     	str	wzr, [x0, #0x494]
  a5720c: f0007540     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a57210: b9412800     	ldr	w0, [x0, #0x128]
  a57214: b9049c1f     	str	wzr, [x0, #0x49c]
  a57218: f0007540     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a5721c: b9412800     	ldr	w0, [x0, #0x128]
  a57220: b904a01f     	str	wzr, [x0, #0x4a0]
  a57224: f0007540     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a57228: b9412800     	ldr	w0, [x0, #0x128]
  a5722c: 52800081     	mov	w1, #0x4                // =4
  a57230: b9048801     	str	w1, [x0, #0x488]
  a57234: f0007540     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a57238: b9412800     	ldr	w0, [x0, #0x128]
  a5723c: b904ac1f     	str	wzr, [x0, #0x4ac]
  a57240: f0007540     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a57244: b9412800     	ldr	w0, [x0, #0x128]
  a57248: b904901f     	str	wzr, [x0, #0x490]
  a5724c: b9401fe0     	ldr	w0, [sp, #0x1c]
  a57250: b9400000     	ldr	w0, [x0]
  a57254: f0007541     	adrp	x1, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a57258: b9412821     	ldr	w1, [x1, #0x128]
  a5725c: 97ec5eb8     	bl	0x56ed3c <VerifySaveGame(SaveGame*, SaveHeader*)>
  a57260: 52800001     	mov	w1, #0x0                // =0
  a57264: f0007540     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a57268: b9412800     	ldr	w0, [x0, #0x128]
  a5726c: 11120000     	add	w0, w0, #0x480
  a57270: 97f25c21     	bl	0x6ee2f4 <Dvar_LoadDvarsAddFlags(MemoryFile*, unsigned short)>
  a57274: f0007560     	adrp	x0, 0x1906000 <_GLOBAL_OFFSET_TABLE_+0x9a98>
  a57278: b9401400     	ldr	w0, [x0, #0x14]
  a5727c: b9400000     	ldr	w0, [x0]
  a57280: 3900501f     	strb	wzr, [x0, #0x14]
  a57284: f0007540     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a57288: b9412800     	ldr	w0, [x0, #0x128]
  a5728c: 11120000     	add	w0, w0, #0x480
  a57290: 97ffff2b     	bl	0xa56f3c <G_LoadInitState(MemoryFile*)>
  a57294: f0007540     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a57298: b94cc000     	ldr	w0, [x0, #0xcc0]
  a5729c: b946b001     	ldr	w1, [x0, #0x6b0]
  a572a0: b9401be0     	ldr	w0, [sp, #0x18]
  a572a4: b9000001     	str	w1, [x0]
  a572a8: d503201f     	nop
  a572ac: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  a572b0: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00a5d0f8 <Scr_LoadScoreInfo(MemoryFile*)>:
  a5d0f8: a9bb7bfd     	stp	x29, x30, [sp, #-0x50]!
  a5d0fc: 910003fd     	mov	x29, sp
  a5d100: b9001fe0     	str	w0, [sp, #0x1c]
  a5d104: 910093e0     	add	x0, sp, #0x24
  a5d108: 2a0003e2     	mov	w2, w0
  a5d10c: 52800081     	mov	w1, #0x4                // =4
  a5d110: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5d114: 940df777     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  a5d118: b94027e0     	ldr	w0, [sp, #0x24]
  a5d11c: b90043e0     	str	w0, [sp, #0x40]
  a5d120: b94027e1     	ldr	w1, [sp, #0x24]
  a5d124: f0007520     	adrp	x0, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  a5d128: b9478800     	ldr	w0, [x0, #0x788]
  a5d12c: b9180001     	str	w1, [x0, #0x1800]
  a5d130: b90027ff     	str	wzr, [sp, #0x24]
  a5d134: b94043e0     	ldr	w0, [sp, #0x40]
  a5d138: 7100001f     	cmp	w0, #0x0
  a5d13c: 54001a0d     	b.le	0xa5d47c <Scr_LoadScoreInfo(MemoryFile*)+0x384>
  a5d140: f0007520     	adrp	x0, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  a5d144: b9478800     	ldr	w0, [x0, #0x788]
  a5d148: b9004fe0     	str	w0, [sp, #0x4c]
  a5d14c: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5d150: 39409400     	ldrb	w0, [x0, #0x25]
  a5d154: 7100001f     	cmp	w0, #0x0
  a5d158: 54001781     	b.ne	0xa5d448 <Scr_LoadScoreInfo(MemoryFile*)+0x350>
  a5d15c: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5d160: 39409800     	ldrb	w0, [x0, #0x26]
  a5d164: 7100001f     	cmp	w0, #0x0
  a5d168: 54000ac1     	b.ne	0xa5d2c0 <Scr_LoadScoreInfo(MemoryFile*)+0x1c8>
  a5d16c: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5d170: b9400800     	ldr	w0, [x0, #0x8]
  a5d174: b90043e0     	str	w0, [sp, #0x40]
  a5d178: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5d17c: b9400401     	ldr	w1, [x0, #0x4]
  a5d180: b94043e0     	ldr	w0, [sp, #0x40]
  a5d184: 11003000     	add	w0, w0, #0xc
  a5d188: 6b00003f     	cmp	w1, w0
  a5d18c: 5400022a     	b.ge	0xa5d1d0 <Scr_LoadScoreInfo(MemoryFile*)+0xd8>
  a5d190: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5d194: 39409000     	ldrb	w0, [x0, #0x24]
  a5d198: 7100001f     	cmp	w0, #0x0
  a5d19c: 540000a0     	b.eq	0xa5d1b0 <Scr_LoadScoreInfo(MemoryFile*)+0xb8>
  a5d1a0: 90003ca0     	adrp	x0, 0x11f1000 <NAN+0xfc0>
  a5d1a4: 113e4001     	add	w1, w0, #0xf90
  a5d1a8: 52800020     	mov	w0, #0x1                // =1
  a5d1ac: 97fa6476     	bl	0x8f6384 <Com_Error(int, char*, ...)>
  a5d1b0: 90003ca0     	adrp	x0, 0x11f1000 <NAN+0xfc0>
  a5d1b4: 113e4001     	add	w1, w0, #0xf90
  a5d1b8: 528001e0     	mov	w0, #0xf                // =15
  a5d1bc: 97fa6d0a     	bl	0x8f85e4 <Com_Printf(int, char*, ...)>
  a5d1c0: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5d1c4: 52800021     	mov	w1, #0x1                // =1
  a5d1c8: 39009401     	strb	w1, [x0, #0x25]
  a5d1cc: 1400009f     	b	0xa5d448 <Scr_LoadScoreInfo(MemoryFile*)+0x350>
  a5d1d0: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5d1d4: b9400000     	ldr	w0, [x0]
  a5d1d8: b9003be0     	str	w0, [sp, #0x38]
  a5d1dc: b94043e0     	ldr	w0, [sp, #0x40]
  a5d1e0: b9403be1     	ldr	w1, [sp, #0x38]
  a5d1e4: 0b000020     	add	w0, w1, w0
  a5d1e8: 2a0003e0     	mov	w0, w0
  a5d1ec: f9400000     	ldr	x0, [x0]
  a5d1f0: f9001be0     	str	x0, [sp, #0x30]
  a5d1f4: f9401be0     	ldr	x0, [sp, #0x30]
  a5d1f8: 2a0003e1     	mov	w1, w0
  a5d1fc: b9404fe0     	ldr	w0, [sp, #0x4c]
  a5d200: b9000001     	str	w1, [x0]
  a5d204: f9401be0     	ldr	x0, [sp, #0x30]
  a5d208: d360fc00     	lsr	x0, x0, #32
  a5d20c: 1e27001f     	fmov	s31, w0
  a5d210: 5e21dbff     	scvtf	s31, s31
  a5d214: b9404fe0     	ldr	w0, [sp, #0x4c]
  a5d218: bd00041f     	str	s31, [x0, #0x4]
  a5d21c: b94043e0     	ldr	w0, [sp, #0x40]
  a5d220: 11002000     	add	w0, w0, #0x8
  a5d224: b9403be1     	ldr	w1, [sp, #0x38]
  a5d228: 0b000020     	add	w0, w1, w0
  a5d22c: b9003be0     	str	w0, [sp, #0x38]
  a5d230: b9403be0     	ldr	w0, [sp, #0x38]
  a5d234: 39400400     	ldrb	w0, [x0, #0x1]
  a5d238: 3900bfe0     	strb	w0, [sp, #0x2f]
  a5d23c: b9403be0     	ldr	w0, [sp, #0x38]
  a5d240: 39400800     	ldrb	w0, [x0, #0x2]
  a5d244: 3900bbe0     	strb	w0, [sp, #0x2e]
  a5d248: b9403be0     	ldr	w0, [sp, #0x38]
  a5d24c: 39400c00     	ldrb	w0, [x0, #0x3]
  a5d250: 3900b7e0     	strb	w0, [sp, #0x2d]
  a5d254: b9404fe0     	ldr	w0, [sp, #0x4c]
  a5d258: 11002000     	add	w0, w0, #0x8
  a5d25c: 2a0003e0     	mov	w0, w0
  a5d260: b9403be1     	ldr	w1, [sp, #0x38]
  a5d264: 39400021     	ldrb	w1, [x1]
  a5d268: 39000001     	strb	w1, [x0]
  a5d26c: b9404fe0     	ldr	w0, [sp, #0x4c]
  a5d270: 11002400     	add	w0, w0, #0x9
  a5d274: 2a0003e0     	mov	w0, w0
  a5d278: 3940bfe1     	ldrb	w1, [sp, #0x2f]
  a5d27c: 39000001     	strb	w1, [x0]
  a5d280: b9404fe0     	ldr	w0, [sp, #0x4c]
  a5d284: 11002800     	add	w0, w0, #0xa
  a5d288: 2a0003e0     	mov	w0, w0
  a5d28c: 3940bbe1     	ldrb	w1, [sp, #0x2e]
  a5d290: 39000001     	strb	w1, [x0]
  a5d294: b9404fe0     	ldr	w0, [sp, #0x4c]
  a5d298: 11002c00     	add	w0, w0, #0xb
  a5d29c: 2a0003e0     	mov	w0, w0
  a5d2a0: 3940b7e1     	ldrb	w1, [sp, #0x2d]
  a5d2a4: 39000001     	strb	w1, [x0]
  a5d2a8: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5d2ac: b9400800     	ldr	w0, [x0, #0x8]
  a5d2b0: 11003001     	add	w1, w0, #0xc
  a5d2b4: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5d2b8: b9000801     	str	w1, [x0, #0x8]
  a5d2bc: 14000063     	b	0xa5d448 <Scr_LoadScoreInfo(MemoryFile*)+0x350>
  a5d2c0: 52800180     	mov	w0, #0xc                // =12
  a5d2c4: b9004be0     	str	w0, [sp, #0x48]
  a5d2c8: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5d2cc: b9401001     	ldr	w1, [x0, #0x10]
  a5d2d0: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5d2d4: b9402c00     	ldr	w0, [x0, #0x2c]
  a5d2d8: 6b00003f     	cmp	w1, w0
  a5d2dc: 54000601     	b.ne	0xa5d39c <Scr_LoadScoreInfo(MemoryFile*)+0x2a4>
  a5d2e0: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5d2e4: b9400002     	ldr	w2, [x0]
  a5d2e8: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5d2ec: b9400800     	ldr	w0, [x0, #0x8]
  a5d2f0: 2a0003e1     	mov	w1, w0
  a5d2f4: 2a0203e0     	mov	w0, w2
  a5d2f8: 0b000020     	add	w0, w1, w0
  a5d2fc: 2a0003e0     	mov	w0, w0
  a5d300: b9400000     	ldr	w0, [x0]
  a5d304: b9003fe0     	str	w0, [sp, #0x3c]
  a5d308: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5d30c: b9400800     	ldr	w0, [x0, #0x8]
  a5d310: 11001000     	add	w0, w0, #0x4
  a5d314: b90043e0     	str	w0, [sp, #0x40]
  a5d318: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5d31c: b94043e1     	ldr	w1, [sp, #0x40]
  a5d320: b9000801     	str	w1, [x0, #0x8]
  a5d324: 528fff00     	mov	w0, #0x7ff8             // =32760
  a5d328: b9002be0     	str	w0, [sp, #0x28]
  a5d32c: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5d330: b9400001     	ldr	w1, [x0]
  a5d334: b94043e0     	ldr	w0, [sp, #0x40]
  a5d338: 0b010000     	add	w0, w0, w1
  a5d33c: 2a0003e4     	mov	w4, w0
  a5d340: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5d344: 1100c000     	add	w0, w0, #0x30
  a5d348: 2a0003e0     	mov	w0, w0
  a5d34c: 9100a3e1     	add	x1, sp, #0x28
  a5d350: 2a0103e3     	mov	w3, w1
  a5d354: 2a0003e2     	mov	w2, w0
  a5d358: b9403fe1     	ldr	w1, [sp, #0x3c]
  a5d35c: 2a0403e0     	mov	w0, w4
  a5d360: 9401d0d8     	bl	0xad16c0 <lzopro_lzo1x_decompress(unsigned char*, unsigned int, unsigned char*, unsigned int*)>
  a5d364: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5d368: b9400800     	ldr	w0, [x0, #0x8]
  a5d36c: 2a0003e1     	mov	w1, w0
  a5d370: b9403fe0     	ldr	w0, [sp, #0x3c]
  a5d374: 0b000020     	add	w0, w1, w0
  a5d378: 2a0003e1     	mov	w1, w0
  a5d37c: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5d380: b9000801     	str	w1, [x0, #0x8]
  a5d384: b9402be0     	ldr	w0, [sp, #0x28]
  a5d388: 2a0003e1     	mov	w1, w0
  a5d38c: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5d390: b9002c01     	str	w1, [x0, #0x2c]
  a5d394: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5d398: b900101f     	str	wzr, [x0, #0x10]
  a5d39c: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5d3a0: b9402c00     	ldr	w0, [x0, #0x2c]
  a5d3a4: b90047e0     	str	w0, [sp, #0x44]
  a5d3a8: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5d3ac: b9402c01     	ldr	w1, [x0, #0x2c]
  a5d3b0: b9404be0     	ldr	w0, [sp, #0x48]
  a5d3b4: 6b00003f     	cmp	w1, w0
  a5d3b8: 5400006b     	b.lt	0xa5d3c4 <Scr_LoadScoreInfo(MemoryFile*)+0x2cc>
  a5d3bc: b9404be0     	ldr	w0, [sp, #0x48]
  a5d3c0: b90047e0     	str	w0, [sp, #0x44]
  a5d3c4: b9404fe1     	ldr	w1, [sp, #0x4c]
  a5d3c8: b9404be0     	ldr	w0, [sp, #0x48]
  a5d3cc: 4b000020     	sub	w0, w1, w0
  a5d3d0: 11003000     	add	w0, w0, #0xc
  a5d3d4: 2a0003e3     	mov	w3, w0
  a5d3d8: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5d3dc: 1100c000     	add	w0, w0, #0x30
  a5d3e0: 2a0003e2     	mov	w2, w0
  a5d3e4: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5d3e8: b9401000     	ldr	w0, [x0, #0x10]
  a5d3ec: 2a0003e1     	mov	w1, w0
  a5d3f0: 2a0203e0     	mov	w0, w2
  a5d3f4: 0b000020     	add	w0, w1, w0
  a5d3f8: 2a0003e0     	mov	w0, w0
  a5d3fc: b94047e2     	ldr	w2, [sp, #0x44]
  a5d400: 2a0003e1     	mov	w1, w0
  a5d404: 2a0303e0     	mov	w0, w3
  a5d408: 940691a6     	bl	0xc01aa0 <memcpy(unsigned char*, unsigned char*, unsigned long)>
  a5d40c: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5d410: b9401000     	ldr	w0, [x0, #0x10]
  a5d414: 2a0003e1     	mov	w1, w0
  a5d418: b94047e0     	ldr	w0, [sp, #0x44]
  a5d41c: 0b000020     	add	w0, w1, w0
  a5d420: 2a0003e1     	mov	w1, w0
  a5d424: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5d428: b9001001     	str	w1, [x0, #0x10]
  a5d42c: b9404be1     	ldr	w1, [sp, #0x48]
  a5d430: b94047e0     	ldr	w0, [sp, #0x44]
  a5d434: 4b000020     	sub	w0, w1, w0
  a5d438: b9004be0     	str	w0, [sp, #0x48]
  a5d43c: b9404be0     	ldr	w0, [sp, #0x48]
  a5d440: 7100001f     	cmp	w0, #0x0
  a5d444: 54fff42c     	b.gt	0xa5d2c8 <Scr_LoadScoreInfo(MemoryFile*)+0x1d0>
  a5d448: b94027e0     	ldr	w0, [sp, #0x24]
  a5d44c: 11000400     	add	w0, w0, #0x1
  a5d450: b90027e0     	str	w0, [sp, #0x24]
  a5d454: b9404fe0     	ldr	w0, [sp, #0x4c]
  a5d458: 11003000     	add	w0, w0, #0xc
  a5d45c: b9004fe0     	str	w0, [sp, #0x4c]
  a5d460: f0007520     	adrp	x0, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  a5d464: b9478800     	ldr	w0, [x0, #0x788]
  a5d468: b9580001     	ldr	w1, [x0, #0x1800]
  a5d46c: b94027e0     	ldr	w0, [sp, #0x24]
  a5d470: 6b00003f     	cmp	w1, w0
  a5d474: 54ffe6cc     	b.gt	0xa5d14c <Scr_LoadScoreInfo(MemoryFile*)+0x54>
  a5d478: d503201f     	nop
  a5d47c: d503201f     	nop
  a5d480: a8c57bfd     	ldp	x29, x30, [sp], #0x50
  a5d484: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00ddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>:
  ddaef0: a9bc7bfd     	stp	x29, x30, [sp, #-0x40]!
  ddaef4: 910003fd     	mov	x29, sp
  ddaef8: b9001fe0     	str	w0, [sp, #0x1c]
  ddaefc: b9001be1     	str	w1, [sp, #0x18]
  ddaf00: b90017e2     	str	w2, [sp, #0x14]
  ddaf04: b9401be0     	ldr	w0, [sp, #0x18]
  ddaf08: b90037e0     	str	w0, [sp, #0x34]
  ddaf0c: b9401be0     	ldr	w0, [sp, #0x18]
  ddaf10: 7100001f     	cmp	w0, #0x0
  ddaf14: 54001340     	b.eq	0xddb17c <MemFile_ReadData(MemoryFile*, int, void*)+0x28c>
  ddaf18: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddaf1c: 39409400     	ldrb	w0, [x0, #0x25]
  ddaf20: 7100001f     	cmp	w0, #0x0
  ddaf24: 540012c1     	b.ne	0xddb17c <MemFile_ReadData(MemoryFile*, int, void*)+0x28c>
  ddaf28: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddaf2c: 39409800     	ldrb	w0, [x0, #0x26]
  ddaf30: 7100001f     	cmp	w0, #0x0
  ddaf34: 54000581     	b.ne	0xddafe4 <MemFile_ReadData(MemoryFile*, int, void*)+0xf4>
  ddaf38: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddaf3c: b9400401     	ldr	w1, [x0, #0x4]
  ddaf40: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddaf44: b9400802     	ldr	w2, [x0, #0x8]
  ddaf48: b9401be0     	ldr	w0, [sp, #0x18]
  ddaf4c: 0b000040     	add	w0, w2, w0
  ddaf50: 6b00003f     	cmp	w1, w0
  ddaf54: 5400022a     	b.ge	0xddaf98 <MemFile_ReadData(MemoryFile*, int, void*)+0xa8>
  ddaf58: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddaf5c: 39409000     	ldrb	w0, [x0, #0x24]
  ddaf60: 7100001f     	cmp	w0, #0x0
  ddaf64: 540000a0     	b.eq	0xddaf78 <MemFile_ReadData(MemoryFile*, int, void*)+0x88>
  ddaf68: d00021e0     	adrp	x0, 0x1218000 <NAN+0x3c8>
  ddaf6c: 111c2001     	add	w1, w0, #0x708
  ddaf70: 52800020     	mov	w0, #0x1                // =1
  ddaf74: 97ec6d04     	bl	0x8f6384 <Com_Error(int, char*, ...)>
  ddaf78: d00021e0     	adrp	x0, 0x1218000 <NAN+0x3c8>
  ddaf7c: 111c2001     	add	w1, w0, #0x708
  ddaf80: 528001e0     	mov	w0, #0xf                // =15
  ddaf84: 97ec7598     	bl	0x8f85e4 <Com_Printf(int, char*, ...)>
  ddaf88: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddaf8c: 52800021     	mov	w1, #0x1                // =1
  ddaf90: 39009401     	strb	w1, [x0, #0x25]
  ddaf94: 1400007b     	b	0xddb180 <MemFile_ReadData(MemoryFile*, int, void*)+0x290>
  ddaf98: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddaf9c: b9400002     	ldr	w2, [x0]
  ddafa0: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddafa4: b9400800     	ldr	w0, [x0, #0x8]
  ddafa8: 2a0003e1     	mov	w1, w0
  ddafac: 2a0203e0     	mov	w0, w2
  ddafb0: 0b000020     	add	w0, w1, w0
  ddafb4: 2a0003e1     	mov	w1, w0
  ddafb8: b9401be0     	ldr	w0, [sp, #0x18]
  ddafbc: 2a0003e2     	mov	w2, w0
  ddafc0: b94017e0     	ldr	w0, [sp, #0x14]
  ddafc4: 97cf0021     	bl	0x19b048 <unsigned char* memcpy<unsigned char*, unsigned char*, int>(unsigned char*, unsigned char*, int)>
  ddafc8: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddafcc: b9400801     	ldr	w1, [x0, #0x8]
  ddafd0: b94037e0     	ldr	w0, [sp, #0x34]
  ddafd4: 0b000021     	add	w1, w1, w0
  ddafd8: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddafdc: b9000801     	str	w1, [x0, #0x8]
  ddafe0: 14000067     	b	0xddb17c <MemFile_ReadData(MemoryFile*, int, void*)+0x28c>
  ddafe4: b9401be0     	ldr	w0, [sp, #0x18]
  ddafe8: b9003fe0     	str	w0, [sp, #0x3c]
  ddafec: b9401be0     	ldr	w0, [sp, #0x18]
  ddaff0: 7100001f     	cmp	w0, #0x0
  ddaff4: 54000c4d     	b.le	0xddb17c <MemFile_ReadData(MemoryFile*, int, void*)+0x28c>
  ddaff8: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddaffc: b9401001     	ldr	w1, [x0, #0x10]
  ddb000: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb004: b9402c00     	ldr	w0, [x0, #0x2c]
  ddb008: 6b00003f     	cmp	w1, w0
  ddb00c: 540005e1     	b.ne	0xddb0c8 <MemFile_ReadData(MemoryFile*, int, void*)+0x1d8>
  ddb010: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb014: b9400002     	ldr	w2, [x0]
  ddb018: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb01c: b9400800     	ldr	w0, [x0, #0x8]
  ddb020: 2a0003e1     	mov	w1, w0
  ddb024: 2a0203e0     	mov	w0, w2
  ddb028: 0b000020     	add	w0, w1, w0
  ddb02c: 2a0003e0     	mov	w0, w0
  ddb030: b9400000     	ldr	w0, [x0]
  ddb034: b90033e0     	str	w0, [sp, #0x30]
  ddb038: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb03c: b9400800     	ldr	w0, [x0, #0x8]
  ddb040: 11001000     	add	w0, w0, #0x4
  ddb044: b9002fe0     	str	w0, [sp, #0x2c]
  ddb048: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb04c: b9402fe1     	ldr	w1, [sp, #0x2c]
  ddb050: b9000801     	str	w1, [x0, #0x8]
  ddb054: 528fff00     	mov	w0, #0x7ff8             // =32760
  ddb058: b9001be0     	str	w0, [sp, #0x18]
  ddb05c: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb060: b9400001     	ldr	w1, [x0]
  ddb064: b9402fe0     	ldr	w0, [sp, #0x2c]
  ddb068: 0b010000     	add	w0, w0, w1
  ddb06c: 2a0003e4     	mov	w4, w0
  ddb070: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb074: 1100c000     	add	w0, w0, #0x30
  ddb078: 2a0003e0     	mov	w0, w0
  ddb07c: 910063e1     	add	x1, sp, #0x18
  ddb080: 2a0103e3     	mov	w3, w1
  ddb084: 2a0003e2     	mov	w2, w0
  ddb088: b94033e1     	ldr	w1, [sp, #0x30]
  ddb08c: 2a0403e0     	mov	w0, w4
  ddb090: 97f3d98c     	bl	0xad16c0 <lzopro_lzo1x_decompress(unsigned char*, unsigned int, unsigned char*, unsigned int*)>
  ddb094: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb098: b9400800     	ldr	w0, [x0, #0x8]
  ddb09c: 2a0003e1     	mov	w1, w0
  ddb0a0: b94033e0     	ldr	w0, [sp, #0x30]
  ddb0a4: 0b000020     	add	w0, w1, w0
  ddb0a8: 2a0003e1     	mov	w1, w0
  ddb0ac: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb0b0: b9000801     	str	w1, [x0, #0x8]
  ddb0b4: b9401be1     	ldr	w1, [sp, #0x18]
  ddb0b8: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb0bc: b9002c01     	str	w1, [x0, #0x2c]
  ddb0c0: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb0c4: b900101f     	str	wzr, [x0, #0x10]
  ddb0c8: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb0cc: b9402c00     	ldr	w0, [x0, #0x2c]
  ddb0d0: b9003be0     	str	w0, [sp, #0x38]
  ddb0d4: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb0d8: b9402c01     	ldr	w1, [x0, #0x2c]
  ddb0dc: b9403fe0     	ldr	w0, [sp, #0x3c]
  ddb0e0: 6b00003f     	cmp	w1, w0
  ddb0e4: 5400006b     	b.lt	0xddb0f0 <MemFile_ReadData(MemoryFile*, int, void*)+0x200>
  ddb0e8: b9403fe0     	ldr	w0, [sp, #0x3c]
  ddb0ec: b9003be0     	str	w0, [sp, #0x38]
  ddb0f0: b94037e1     	ldr	w1, [sp, #0x34]
  ddb0f4: b9403fe0     	ldr	w0, [sp, #0x3c]
  ddb0f8: 4b000021     	sub	w1, w1, w0
  ddb0fc: b94017e0     	ldr	w0, [sp, #0x14]
  ddb100: 0b000020     	add	w0, w1, w0
  ddb104: 2a0003e3     	mov	w3, w0
  ddb108: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb10c: 1100c000     	add	w0, w0, #0x30
  ddb110: 2a0003e2     	mov	w2, w0
  ddb114: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb118: b9401000     	ldr	w0, [x0, #0x10]
  ddb11c: 2a0003e1     	mov	w1, w0
  ddb120: 2a0203e0     	mov	w0, w2
  ddb124: 0b000020     	add	w0, w1, w0
  ddb128: 2a0003e0     	mov	w0, w0
  ddb12c: b9403be2     	ldr	w2, [sp, #0x38]
  ddb130: 2a0003e1     	mov	w1, w0
  ddb134: 2a0303e0     	mov	w0, w3
  ddb138: 97f89a5a     	bl	0xc01aa0 <memcpy(unsigned char*, unsigned char*, unsigned long)>
  ddb13c: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb140: b9401000     	ldr	w0, [x0, #0x10]
  ddb144: 2a0003e1     	mov	w1, w0
  ddb148: b9403be0     	ldr	w0, [sp, #0x38]
  ddb14c: 0b000020     	add	w0, w1, w0
  ddb150: 2a0003e1     	mov	w1, w0
  ddb154: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb158: b9001001     	str	w1, [x0, #0x10]
  ddb15c: b9403fe1     	ldr	w1, [sp, #0x3c]
  ddb160: b9403be0     	ldr	w0, [sp, #0x38]
  ddb164: 4b000020     	sub	w0, w1, w0
  ddb168: b9003fe0     	str	w0, [sp, #0x3c]
  ddb16c: b9403fe0     	ldr	w0, [sp, #0x3c]
  ddb170: 7100001f     	cmp	w0, #0x0
  ddb174: 54fff42c     	b.gt	0xddaff8 <MemFile_ReadData(MemoryFile*, int, void*)+0x108>
  ddb178: 14000002     	b	0xddb180 <MemFile_ReadData(MemoryFile*, int, void*)+0x290>
  ddb17c: d503201f     	nop
  ddb180: a8c47bfd     	ldp	x29, x30, [sp], #0x40
  ddb184: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00ddb188 <MemFile_WriteDataFlushInternal(MemoryFile*)>:
  ddb188: a9bc7bfd     	stp	x29, x30, [sp, #-0x40]!
  ddb18c: 910003fd     	mov	x29, sp
  ddb190: b9001fe0     	str	w0, [sp, #0x1c]
  ddb194: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb198: 39409800     	ldrb	w0, [x0, #0x26]
  ddb19c: 7100001f     	cmp	w0, #0x0
  ddb1a0: 54000681     	b.ne	0xddb270 <MemFile_WriteDataFlushInternal(MemoryFile*)+0xe8>
  ddb1a4: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb1a8: b9400401     	ldr	w1, [x0, #0x4]
  ddb1ac: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb1b0: b9400802     	ldr	w2, [x0, #0x8]
  ddb1b4: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb1b8: b9401000     	ldr	w0, [x0, #0x10]
  ddb1bc: 0b000040     	add	w0, w2, w0
  ddb1c0: 6b00003f     	cmp	w1, w0
  ddb1c4: 5400026a     	b.ge	0xddb210 <MemFile_WriteDataFlushInternal(MemoryFile*)+0x88>
  ddb1c8: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb1cc: 39409000     	ldrb	w0, [x0, #0x24]
  ddb1d0: 7100001f     	cmp	w0, #0x0
  ddb1d4: 540000a0     	b.eq	0xddb1e8 <MemFile_WriteDataFlushInternal(MemoryFile*)+0x60>
  ddb1d8: b00021e0     	adrp	x0, 0x1218000 <NAN+0x3c8>
  ddb1dc: 111ca001     	add	w1, w0, #0x728
  ddb1e0: 52800020     	mov	w0, #0x1                // =1
  ddb1e4: 97ec6c68     	bl	0x8f6384 <Com_Error(int, char*, ...)>
  ddb1e8: b00021e0     	adrp	x0, 0x1218000 <NAN+0x3c8>
  ddb1ec: 111ca001     	add	w1, w0, #0x728
  ddb1f0: 528001e0     	mov	w0, #0xf                // =15
  ddb1f4: 97ec74fc     	bl	0x8f85e4 <Com_Printf(int, char*, ...)>
  ddb1f8: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb1fc: 52800021     	mov	w1, #0x1                // =1
  ddb200: 39009401     	strb	w1, [x0, #0x25]
  ddb204: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb208: b900101f     	str	wzr, [x0, #0x10]
  ddb20c: 1400006c     	b	0xddb3bc <MemFile_WriteDataFlushInternal(MemoryFile*)+0x234>
  ddb210: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb214: b9400002     	ldr	w2, [x0]
  ddb218: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb21c: b9400800     	ldr	w0, [x0, #0x8]
  ddb220: 2a0003e1     	mov	w1, w0
  ddb224: 2a0203e0     	mov	w0, w2
  ddb228: 0b000020     	add	w0, w1, w0
  ddb22c: 2a0003e3     	mov	w3, w0
  ddb230: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb234: 1100c000     	add	w0, w0, #0x30
  ddb238: 2a0003e1     	mov	w1, w0
  ddb23c: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb240: b9401000     	ldr	w0, [x0, #0x10]
  ddb244: 2a0003e2     	mov	w2, w0
  ddb248: 2a0303e0     	mov	w0, w3
  ddb24c: 97ceff7f     	bl	0x19b048 <unsigned char* memcpy<unsigned char*, unsigned char*, int>(unsigned char*, unsigned char*, int)>
  ddb250: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb254: b9400801     	ldr	w1, [x0, #0x8]
  ddb258: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb25c: b9401000     	ldr	w0, [x0, #0x10]
  ddb260: 0b000021     	add	w1, w1, w0
  ddb264: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb268: b9000801     	str	w1, [x0, #0x8]
  ddb26c: 14000051     	b	0xddb3b0 <MemFile_WriteDataFlushInternal(MemoryFile*)+0x228>
  ddb270: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb274: b9401000     	ldr	w0, [x0, #0x10]
  ddb278: 7100001f     	cmp	w0, #0x0
  ddb27c: 540009ad     	b.le	0xddb3b0 <MemFile_WriteDataFlushInternal(MemoryFile*)+0x228>
  ddb280: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb284: b9400401     	ldr	w1, [x0, #0x4]
  ddb288: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb28c: b9400800     	ldr	w0, [x0, #0x8]
  ddb290: 6b00003f     	cmp	w1, w0
  ddb294: 5400022c     	b.gt	0xddb2d8 <MemFile_WriteDataFlushInternal(MemoryFile*)+0x150>
  ddb298: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb29c: 39409000     	ldrb	w0, [x0, #0x24]
  ddb2a0: 7100001f     	cmp	w0, #0x0
  ddb2a4: 540000a0     	b.eq	0xddb2b8 <MemFile_WriteDataFlushInternal(MemoryFile*)+0x130>
  ddb2a8: b00021e0     	adrp	x0, 0x1218000 <NAN+0x3c8>
  ddb2ac: 111d2001     	add	w1, w0, #0x748
  ddb2b0: 52800020     	mov	w0, #0x1                // =1
  ddb2b4: 97ec6c34     	bl	0x8f6384 <Com_Error(int, char*, ...)>
  ddb2b8: b00021e0     	adrp	x0, 0x1218000 <NAN+0x3c8>
  ddb2bc: 111d2001     	add	w1, w0, #0x748
  ddb2c0: 52800020     	mov	w0, #0x1                // =1
  ddb2c4: 97ec74c8     	bl	0x8f85e4 <Com_Printf(int, char*, ...)>
  ddb2c8: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb2cc: 52800021     	mov	w1, #0x1                // =1
  ddb2d0: 39009401     	strb	w1, [x0, #0x25]
  ddb2d4: 1400003a     	b	0xddb3bc <MemFile_WriteDataFlushInternal(MemoryFile*)+0x234>
  ddb2d8: 9100a3e0     	add	x0, sp, #0x28
  ddb2dc: 52840001     	mov	w1, #0x2000             // =8192
  ddb2e0: 97fffa79     	bl	0xdd9cc4 <LargeLocal__LargeLocal(LargeLocal*, int)>
  ddb2e4: 9100a3e0     	add	x0, sp, #0x28
  ddb2e8: 97fffaf1     	bl	0xdd9eac <LargeLocal__GetBuf(LargeLocal*)>
  ddb2ec: b9003fe0     	str	w0, [sp, #0x3c]
  ddb2f0: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb2f4: b9400002     	ldr	w2, [x0]
  ddb2f8: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb2fc: b9400800     	ldr	w0, [x0, #0x8]
  ddb300: 2a0003e1     	mov	w1, w0
  ddb304: 2a0203e0     	mov	w0, w2
  ddb308: 0b000020     	add	w0, w1, w0
  ddb30c: b9003be0     	str	w0, [sp, #0x38]
  ddb310: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb314: b9400800     	ldr	w0, [x0, #0x8]
  ddb318: 11001000     	add	w0, w0, #0x4
  ddb31c: b90037e0     	str	w0, [sp, #0x34]
  ddb320: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb324: b94037e1     	ldr	w1, [sp, #0x34]
  ddb328: b9000801     	str	w1, [x0, #0x8]
  ddb32c: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb330: 1100c000     	add	w0, w0, #0x30
  ddb334: 2a0003e6     	mov	w6, w0
  ddb338: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb33c: b9401000     	ldr	w0, [x0, #0x10]
  ddb340: 2a0003e5     	mov	w5, w0
  ddb344: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb348: b9400001     	ldr	w1, [x0]
  ddb34c: b94037e0     	ldr	w0, [sp, #0x34]
  ddb350: 0b010000     	add	w0, w0, w1
  ddb354: 2a0003e0     	mov	w0, w0
  ddb358: b9403fe4     	ldr	w4, [sp, #0x3c]
  ddb35c: b9403be3     	ldr	w3, [sp, #0x38]
  ddb360: 2a0003e2     	mov	w2, w0
  ddb364: 2a0503e1     	mov	w1, w5
  ddb368: 2a0603e0     	mov	w0, w6
  ddb36c: 97f3d836     	bl	0xad1444 <lzopro_lzo1x_1_11_compress(unsigned char*, unsigned int, unsigned char*, unsigned int*, void*)>
  ddb370: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb374: b900101f     	str	wzr, [x0, #0x10]
  ddb378: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb37c: b9400800     	ldr	w0, [x0, #0x8]
  ddb380: 2a0003e1     	mov	w1, w0
  ddb384: b9403be0     	ldr	w0, [sp, #0x38]
  ddb388: b9400000     	ldr	w0, [x0]
  ddb38c: 0b000020     	add	w0, w1, w0
  ddb390: 2a0003e1     	mov	w1, w0
  ddb394: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb398: b9000801     	str	w1, [x0, #0x8]
  ddb39c: 9100a3e0     	add	x0, sp, #0x28
  ddb3a0: 97fffa98     	bl	0xdd9e00 <LargeLocal__LargeLocal_dtor(LargeLocal*)>
  ddb3a4: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb3a8: b900101f     	str	wzr, [x0, #0x10]
  ddb3ac: 14000004     	b	0xddb3bc <MemFile_WriteDataFlushInternal(MemoryFile*)+0x234>
  ddb3b0: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb3b4: b900101f     	str	wzr, [x0, #0x10]
  ddb3b8: d503201f     	nop
  ddb3bc: a8c47bfd     	ldp	x29, x30, [sp], #0x40
  ddb3c0: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00ddb3c4 <MemFile_WriteDataInternal(MemoryFile*, int, void*)>:
  ddb3c4: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  ddb3c8: 910003fd     	mov	x29, sp
  ddb3cc: b9001fe0     	str	w0, [sp, #0x1c]
  ddb3d0: b9001be1     	str	w1, [sp, #0x18]
  ddb3d4: b90017e2     	str	w2, [sp, #0x14]
  ddb3d8: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb3dc: 97ffff6b     	bl	0xddb188 <MemFile_WriteDataFlushInternal(MemoryFile*)>
  ddb3e0: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb3e4: 39409800     	ldrb	w0, [x0, #0x26]
  ddb3e8: 7100001f     	cmp	w0, #0x0
  ddb3ec: 54000561     	b.ne	0xddb498 <MemFile_WriteDataInternal(MemoryFile*, int, void*)+0xd4>
  ddb3f0: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb3f4: b9400401     	ldr	w1, [x0, #0x4]
  ddb3f8: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb3fc: b9400802     	ldr	w2, [x0, #0x8]
  ddb400: b9401be0     	ldr	w0, [sp, #0x18]
  ddb404: 0b000040     	add	w0, w2, w0
  ddb408: 6b00003f     	cmp	w1, w0
  ddb40c: 5400022a     	b.ge	0xddb450 <MemFile_WriteDataInternal(MemoryFile*, int, void*)+0x8c>
  ddb410: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb414: 39409000     	ldrb	w0, [x0, #0x24]
  ddb418: 7100001f     	cmp	w0, #0x0
  ddb41c: 540000a0     	b.eq	0xddb430 <MemFile_WriteDataInternal(MemoryFile*, int, void*)+0x6c>
  ddb420: b00021e0     	adrp	x0, 0x1218000 <NAN+0x3c8>
  ddb424: 111ca001     	add	w1, w0, #0x728
  ddb428: 52800020     	mov	w0, #0x1                // =1
  ddb42c: 97ec6bd6     	bl	0x8f6384 <Com_Error(int, char*, ...)>
  ddb430: b00021e0     	adrp	x0, 0x1218000 <NAN+0x3c8>
  ddb434: 111ca001     	add	w1, w0, #0x728
  ddb438: 528001e0     	mov	w0, #0xf                // =15
  ddb43c: 97ec746a     	bl	0x8f85e4 <Com_Printf(int, char*, ...)>
  ddb440: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb444: 52800021     	mov	w1, #0x1                // =1
  ddb448: 39009401     	strb	w1, [x0, #0x25]
  ddb44c: 14000047     	b	0xddb568 <MemFile_WriteDataInternal(MemoryFile*, int, void*)+0x1a4>
  ddb450: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb454: b9400002     	ldr	w2, [x0]
  ddb458: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb45c: b9400800     	ldr	w0, [x0, #0x8]
  ddb460: 2a0003e1     	mov	w1, w0
  ddb464: 2a0203e0     	mov	w0, w2
  ddb468: 0b000020     	add	w0, w1, w0
  ddb46c: 2a0003e0     	mov	w0, w0
  ddb470: b9401be2     	ldr	w2, [sp, #0x18]
  ddb474: b94017e1     	ldr	w1, [sp, #0x14]
  ddb478: 97cefef4     	bl	0x19b048 <unsigned char* memcpy<unsigned char*, unsigned char*, int>(unsigned char*, unsigned char*, int)>
  ddb47c: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb480: b9400801     	ldr	w1, [x0, #0x8]
  ddb484: b9401be0     	ldr	w0, [sp, #0x18]
  ddb488: 0b000021     	add	w1, w1, w0
  ddb48c: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb490: b9000801     	str	w1, [x0, #0x8]
  ddb494: 14000034     	b	0xddb564 <MemFile_WriteDataInternal(MemoryFile*, int, void*)+0x1a0>
  ddb498: b9401be0     	ldr	w0, [sp, #0x18]
  ddb49c: b9002fe0     	str	w0, [sp, #0x2c]
  ddb4a0: b9401be0     	ldr	w0, [sp, #0x18]
  ddb4a4: 7100001f     	cmp	w0, #0x0
  ddb4a8: 540005ed     	b.le	0xddb564 <MemFile_WriteDataInternal(MemoryFile*, int, void*)+0x1a0>
  ddb4ac: b9402fe0     	ldr	w0, [sp, #0x2c]
  ddb4b0: b9002be0     	str	w0, [sp, #0x28]
  ddb4b4: b9402fe1     	ldr	w1, [sp, #0x2c]
  ddb4b8: 528fff00     	mov	w0, #0x7ff8             // =32760
  ddb4bc: 6b00003f     	cmp	w1, w0
  ddb4c0: 5400006d     	b.le	0xddb4cc <MemFile_WriteDataInternal(MemoryFile*, int, void*)+0x108>
  ddb4c4: 528fff00     	mov	w0, #0x7ff8             // =32760
  ddb4c8: b9002be0     	str	w0, [sp, #0x28]
  ddb4cc: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb4d0: 1100c000     	add	w0, w0, #0x30
  ddb4d4: 2a0003e2     	mov	w2, w0
  ddb4d8: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb4dc: b9401000     	ldr	w0, [x0, #0x10]
  ddb4e0: 2a0003e1     	mov	w1, w0
  ddb4e4: 2a0203e0     	mov	w0, w2
  ddb4e8: 0b000020     	add	w0, w1, w0
  ddb4ec: 2a0003e3     	mov	w3, w0
  ddb4f0: b9401be1     	ldr	w1, [sp, #0x18]
  ddb4f4: b9402fe0     	ldr	w0, [sp, #0x2c]
  ddb4f8: 4b000021     	sub	w1, w1, w0
  ddb4fc: b94017e0     	ldr	w0, [sp, #0x14]
  ddb500: 0b000020     	add	w0, w1, w0
  ddb504: 2a0003e0     	mov	w0, w0
  ddb508: b9402be2     	ldr	w2, [sp, #0x28]
  ddb50c: 2a0003e1     	mov	w1, w0
  ddb510: 2a0303e0     	mov	w0, w3
  ddb514: 97f89963     	bl	0xc01aa0 <memcpy(unsigned char*, unsigned char*, unsigned long)>
  ddb518: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb51c: b9401000     	ldr	w0, [x0, #0x10]
  ddb520: 2a0003e1     	mov	w1, w0
  ddb524: b9402be0     	ldr	w0, [sp, #0x28]
  ddb528: 0b000020     	add	w0, w1, w0
  ddb52c: 2a0003e1     	mov	w1, w0
  ddb530: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb534: b9001001     	str	w1, [x0, #0x10]
  ddb538: b9402fe1     	ldr	w1, [sp, #0x2c]
  ddb53c: b9402be0     	ldr	w0, [sp, #0x28]
  ddb540: 4b000020     	sub	w0, w1, w0
  ddb544: b9002fe0     	str	w0, [sp, #0x2c]
  ddb548: b9402fe0     	ldr	w0, [sp, #0x2c]
  ddb54c: 7100001f     	cmp	w0, #0x0
  ddb550: 5400008d     	b.le	0xddb560 <MemFile_WriteDataInternal(MemoryFile*, int, void*)+0x19c>
  ddb554: b9401fe0     	ldr	w0, [sp, #0x1c]
  ddb558: 97ffff0c     	bl	0xddb188 <MemFile_WriteDataFlushInternal(MemoryFile*)>
  ddb55c: 17ffffd4     	b	0xddb4ac <MemFile_WriteDataInternal(MemoryFile*, int, void*)+0xe8>
  ddb560: d503201f     	nop
  ddb564: d503201f     	nop
  ddb568: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  ddb56c: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00efb5d0 <SaveMemory_CalculateChecksum(SaveGame*)::'lambda'()::operator()() const>:
  efb5d0: a9be7bfd     	stp	x29, x30, [sp, #-0x20]!
  efb5d4: 910003fd     	mov	x29, sp
  efb5d8: b9001fe0     	str	w0, [sp, #0x1c]
  efb5dc: 97fb7473     	bl	0xdd87a8 <Com_CreateChecksumTable32()>
  efb5e0: a8c27bfd     	ldp	x29, x30, [sp], #0x20
  efb5e4: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00efb5e8 <SaveMemory_CalculateChecksum(SaveGame*)>:
  efb5e8: a9bc7bfd     	stp	x29, x30, [sp, #-0x40]!
  efb5ec: 910003fd     	mov	x29, sp
  efb5f0: b9001fe0     	str	w0, [sp, #0x1c]
  efb5f4: a9027fff     	stp	xzr, xzr, [sp, #0x20]
  efb5f8: b9401fe0     	ldr	w0, [sp, #0x1c]
  efb5fc: b9448000     	ldr	w0, [x0, #0x480]
  efb600: b9003fe0     	str	w0, [sp, #0x3c]
  efb604: 12800000     	mov	w0, #-0x1               // =-1
  efb608: b9003be0     	str	w0, [sp, #0x38]
  efb60c: b9401fe0     	ldr	w0, [sp, #0x1c]
  efb610: b9445c00     	ldr	w0, [x0, #0x45c]
  efb614: b90037e0     	str	w0, [sp, #0x34]
  efb618: b0005040     	adrp	x0, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  efb61c: b94bd400     	ldr	w0, [x0, #0xbd4]
  efb620: 39400000     	ldrb	w0, [x0]
  efb624: 52000000     	eor	w0, w0, #0x1
  efb628: 12001c00     	and	w0, w0, #0xff
  efb62c: 12000000     	and	w0, w0, #0x1
  efb630: 7100001f     	cmp	w0, #0x0
  efb634: 54000080     	b.eq	0xefb644 <SaveMemory_CalculateChecksum(SaveGame*)+0x5c>
  efb638: 910083e0     	add	x0, sp, #0x20
  efb63c: 52800002     	mov	w2, #0x0                // =0
  efb640: 94000020     	bl	0xefb6c0 <void ghidra_detail::reg_capture<SaveMemory_CalculateChecksum(SaveGame*)::'lambda'()>(ghidra_regs&, SaveMemory_CalculateChecksum(SaveGame*)::'lambda'(), long)>
  efb644: b94037e0     	ldr	w0, [sp, #0x34]
  efb648: b9403fe1     	ldr	w1, [sp, #0x3c]
  efb64c: 0b000020     	add	w0, w1, w0
  efb650: b90033e0     	str	w0, [sp, #0x30]
  efb654: 14000013     	b	0xefb6a0 <SaveMemory_CalculateChecksum(SaveGame*)+0xb8>
  efb658: b9403be0     	ldr	w0, [sp, #0x38]
  efb65c: 53087c01     	lsr	w1, w0, #8
  efb660: b9403fe0     	ldr	w0, [sp, #0x3c]
  efb664: 39400000     	ldrb	w0, [x0]
  efb668: 2a0003e2     	mov	w2, w0
  efb66c: b9403be0     	ldr	w0, [sp, #0x38]
  efb670: 4a000040     	eor	w0, w2, w0
  efb674: 12001c00     	and	w0, w0, #0xff
  efb678: f0005022     	adrp	x2, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  efb67c: b9425042     	ldr	w2, [x2, #0x250]
  efb680: 531e7400     	lsl	w0, w0, #2
  efb684: 93407c00     	sxtw	x0, w0
  efb688: b8606840     	ldr	w0, [x2, x0]
  efb68c: 4a000020     	eor	w0, w1, w0
  efb690: b9003be0     	str	w0, [sp, #0x38]
  efb694: b9403fe0     	ldr	w0, [sp, #0x3c]
  efb698: 11000400     	add	w0, w0, #0x1
  efb69c: b9003fe0     	str	w0, [sp, #0x3c]
  efb6a0: b9403fe1     	ldr	w1, [sp, #0x3c]
  efb6a4: b94033e0     	ldr	w0, [sp, #0x30]
  efb6a8: 6b00003f     	cmp	w1, w0
  efb6ac: 54fffd61     	b.ne	0xefb658 <SaveMemory_CalculateChecksum(SaveGame*)+0x70>
  efb6b0: b9403be0     	ldr	w0, [sp, #0x38]
  efb6b4: 2a2003e0     	mvn	w0, w0
  efb6b8: a8c47bfd     	ldp	x29, x30, [sp], #0x40
  efb6bc: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00ff6258 <XAnimLoadAnimTree(DObj*, MemoryFile*)>:
  ff6258: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  ff625c: 910003fd     	mov	x29, sp
  ff6260: b9001fe0     	str	w0, [sp, #0x1c]
  ff6264: b9001be1     	str	w1, [sp, #0x18]
  ff6268: b9401fe0     	ldr	w0, [sp, #0x1c]
  ff626c: b9002fe0     	str	w0, [sp, #0x2c]
  ff6270: b9401fe0     	ldr	w0, [sp, #0x1c]
  ff6274: b9400000     	ldr	w0, [x0]
  ff6278: f100001f     	cmp	x0, #0x0
  ff627c: 54000440     	b.eq	0xff6304 <XAnimLoadAnimTree(DObj*, MemoryFile*)+0xac>
  ff6280: 910073e0     	add	x0, sp, #0x1c
  ff6284: 2a0003e2     	mov	w2, w0
  ff6288: 52800041     	mov	w1, #0x2                // =2
  ff628c: b9401be0     	ldr	w0, [sp, #0x18]
  ff6290: 97f79318     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  ff6294: 14000016     	b	0xff62ec <XAnimLoadAnimTree(DObj*, MemoryFile*)+0x94>
  ff6298: b9401fe0     	ldr	w0, [sp, #0x1c]
  ff629c: 12003c00     	and	w0, w0, #0xffff
  ff62a0: 12800003     	mov	w3, #-0x1               // =-1
  ff62a4: 52800022     	mov	w2, #0x1                // =1
  ff62a8: 2a0003e1     	mov	w1, w0
  ff62ac: b9402fe0     	ldr	w0, [sp, #0x2c]
  ff62b0: 97d67df3     	bl	0x595a7c <XAnimAllocInfoIndex(DObj*, unsigned int, int, int)>
  ff62b4: b9002be0     	str	w0, [sp, #0x28]
  ff62b8: b9402be0     	ldr	w0, [sp, #0x28]
  ff62bc: 531a6401     	lsl	w1, w0, #6
  ff62c0: b0004840     	adrp	x0, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  ff62c4: b94c4800     	ldr	w0, [x0, #0xc48]
  ff62c8: 0b000020     	add	w0, w1, w0
  ff62cc: 2a0003e0     	mov	w0, w0
  ff62d0: b9401be1     	ldr	w1, [sp, #0x18]
  ff62d4: 97d6a3a6     	bl	0x59f16c <XAnimLoadAnimInfo(XAnimInfo*, MemoryFile*)>
  ff62d8: 910073e0     	add	x0, sp, #0x1c
  ff62dc: 2a0003e2     	mov	w2, w0
  ff62e0: 52800041     	mov	w1, #0x2                // =2
  ff62e4: b9401be0     	ldr	w0, [sp, #0x18]
  ff62e8: 97f79302     	bl	0xddaef0 <MemFile_ReadData(MemoryFile*, int, void*)>
  ff62ec: b9401fe0     	ldr	w0, [sp, #0x1c]
  ff62f0: 12003c01     	and	w1, w0, #0xffff
  ff62f4: 529fffe0     	mov	w0, #0xffff             // =65535
  ff62f8: 6b00003f     	cmp	w1, w0
  ff62fc: 54fffce1     	b.ne	0xff6298 <XAnimLoadAnimTree(DObj*, MemoryFile*)+0x40>
  ff6300: d503201f     	nop
  ff6304: d503201f     	nop
  ff6308: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  ff630c: d65f03c0     	ret
